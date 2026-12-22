extends Node

## 1.4.9: Ortak sıralama (Android + iPhone tek tablo). Firebase REST; SDK yok.
## - Tabloya bakmak kimlik istemez. "Katıl" denince anonim kimlik açılır; e-posta, cihaz kimliği, konum yok.
## - Yalnız koşunun İLK elenme anındaki puan sayılır (kurallar: core/BoardRules.gd, sunucu: server/firestore.rules).
## - İnternet yoksa en iyi uygun puan cihazda bekler, bağlantı gelince bir kez gönderilir.
## - "Sıralamadan ayrıl" sunucudaki puanı ve kimliği siler.
## Cihaz rekoru (settings.cfg [records]) ayrıdır ve buradan hiç değiştirilmez.

signal changed
## Yeni puan sunucuda onaylandı. old_rank 0: ilk kez sıralamada.
signal rank_confirmed(score: int, rank: int, old_rank: int)
## Puan gönderilemedi, cihazda bekliyor.
signal submit_waiting(score: int)

const PATH: String = "user://siralama.cfg"
const SECTION: String = "siralama"
const TIMEOUT_SEC: float = 12.0
const CACHE_MS: int = 180000
const TOKEN_SLACK_MS: int = 120000
const STARTUP_FLUSH_SEC: float = 4.0
## Aynı oyuncunun iki yazması arasında sunucu en az 5 sn ister
const WRITE_GAP_MS: int = 6000

var joined: bool = false
var name_ids: Vector3i = Vector3i(-1, -1, 0)
## Bu cihazdaki en iyi UYGUN koşu: {s, p, t, c}. Katılmadan önce de tutulur, katılınca gönderilir.
var best: Dictionary = {}
## Sunucunun onayladığı koşu ve ad
var sent: Dictionary = {}
var sent_name: Vector3i = Vector3i(-1, -1, 0)
var last_rank: int = 0

var _uid: String = ""
var _refresh_token: String = ""
var _id_token: String = ""
var _token_until_ms: int = 0
## Sunucunun kabul etmediği puan (tekrar tekrar denenmez)
var _rejected_score: int = 0
var _flushing: bool = false
var _flush_again: bool = false
var _last_write_ms: int = -WRITE_GAP_MS
var _cache: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## CI: Firebase öykünücüsü adresi (yalnız hata ayıklama derlemesinde, "--siralama-emu=127.0.0.1")
var _emu: String = ""


func _ready() -> void:
	_rng.randomize()
	if OS.is_debug_build():
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--siralama-emu="):
				_emu = a.get_slice("=", 1)
	SafeSave.protect(PATH, GameConfig.SAVE_PASS)
	_load()
	if DisplayServer.get_name() != "headless" and enabled():
		get_tree().create_timer(STARTUP_FLUSH_SEC).timeout.connect(flush)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED and has_pending():
		flush()


## Anahtar yoksa özellik hiçbir yerde görünmez.
func enabled() -> bool:
	return not GameConfig.FIREBASE_API_KEY.is_empty() or not _emu.is_empty()


func my_name() -> String:
	return BoardRules.display_name(name_ids)


func my_uid() -> String:
	return _uid


func has_pending() -> bool:
	if not joined or best.is_empty():
		return false
	if int(best["s"]) == _rejected_score:
		return false
	return int(best["s"]) > int(sent.get("s", 0)) or (not sent.is_empty() and sent_name != name_ids)


## Elenme anında çağrılır (ilk can). Uygun ve bu cihazın sıralama rekoruysa saklar, katılmışsa gönderir.
## Döner: "" (bir şey yok), "yeni" (yeni sıralama rekoru saklandı).
func note_run(run: Dictionary) -> String:
	if not enabled() or not BoardRules.ineligible_reason(run).is_empty():
		return ""
	var s: int = int(run.get("score", 0))
	var p: int = int(run.get("pairs", 0))
	var t: int = ceili(float(run.get("seconds", 0.0)))
	if s <= int(best.get("s", 0)) or not BoardRules.plausible(s, p, t):
		return ""
	best = {"s": s, "p": p, "t": t, "c": str(run.get("char", "klasik"))}
	_save()
	changed.emit()
	if joined:
		flush()
	return "yeni"


# ---------------------------------------------------------------------------
# Katılma, ad, ayrılma
# ---------------------------------------------------------------------------

func suggest_name() -> Vector3i:
	return BoardRules.random_name_ids(_rng)


func join(ids: Vector3i) -> void:
	joined = true
	name_ids = ids
	_save()
	changed.emit()
	flush()


func rename(ids: Vector3i) -> void:
	if not BoardRules.name_ids_ok(ids) or ids == name_ids:
		return
	name_ids = ids
	_save()
	changed.emit()
	flush()


## Sunucudaki puanı ve kimliği siler. İnternet yoksa false döner, hiçbir şey değişmez.
func leave() -> bool:
	while _flushing:
		await get_tree().process_frame
	if not _refresh_token.is_empty():
		var tok: String = await _token(false)
		if tok.is_empty() and not _refresh_token.is_empty():
			return false
		if not tok.is_empty():
			var r: Dictionary = await _http(HTTPClient.METHOD_DELETE, _docs_url() + "/skorlar/" + _uid, _bearer(tok), "")
			if not bool(r["ok"]):
				return false
			# Kimlik silinemese de puan silindi; kimliğin arkasında veri kalmaz
			await _http(HTTPClient.METHOD_POST, _auth_url("accounts:delete"), [], JSON.stringify({"idToken": tok}))
	joined = false
	_forget_identity()
	name_ids = Vector3i(-1, -1, 0)
	_cache = {}
	_save()
	changed.emit()
	return true


func _forget_identity() -> void:
	_uid = ""
	_refresh_token = ""
	_id_token = ""
	_token_until_ms = 0
	sent = {}
	sent_name = Vector3i(-1, -1, 0)
	last_rank = 0
	_rejected_score = 0


# ---------------------------------------------------------------------------
# Gönderme
# ---------------------------------------------------------------------------

## Bekleyen puanı ya da adı gönderir. Aynı anda tek gönderim; arada yenisi gelirse bir tur daha döner.
func flush() -> void:
	if not enabled() or not has_pending():
		return
	if _flushing:
		_flush_again = true
		return
	_flushing = true
	while true:
		_flush_again = false
		await _flush_once()
		if not (_flush_again and has_pending()):
			break
	_flushing = false


func _flush_once() -> void:
	var run: Dictionary = best.duplicate()
	var ids: Vector3i = name_ids
	var score: int = int(run["s"])
	var new_score: bool = score > int(sent.get("s", 0))
	var wait_ms: int = WRITE_GAP_MS - (Time.get_ticks_msec() - _last_write_ms)
	if wait_ms > 0:
		await get_tree().create_timer(float(wait_ms) / 1000.0).timeout
	var tok: String = await _token(true)
	if tok.is_empty():
		if new_score:
			submit_waiting.emit(score)
		return
	var res: Dictionary = await _write(tok, run, ids)
	if int(res["code"]) == 403:
		# Sunucuda daha yüksek puan olabilir (ör. yedekten dönen cihaz): onu benimse, yoksa bu puanı bir daha deneme
		var mine: Dictionary = await _fetch_mine()
		if int(mine.get("score", 0)) >= score:
			sent = {"s": int(mine["score"]), "p": int(run["p"]), "t": int(run["t"]), "c": str(mine["char"])}
			sent_name = ids
		elif not mine.has("error"):
			_rejected_score = score
		_save()
		changed.emit()
		return
	if not bool(res["ok"]):
		if new_score:
			submit_waiting.emit(score)
		return
	sent = run
	sent_name = ids
	_cache = {}
	_save()
	changed.emit()
	if not new_score:
		return
	var rank: int = await _count_rank(score)
	if rank > 0:
		var old: int = last_rank
		last_rank = rank
		_save()
		rank_confirmed.emit(score, rank, old)
		changed.emit()


func _write(tok: String, run: Dictionary, ids: Vector3i) -> Dictionary:
	_last_write_ms = Time.get_ticks_msec()
	var body: Dictionary = {"writes": [{
		"update": {
			"name": "%s/skorlar/%s" % [_db_path(), _uid],
			"fields": BoardRules.encode_fields(int(run["s"]), int(run["p"]), int(run["t"]), ids, str(run["c"])),
		},
		"updateTransforms": [{"fieldPath": "z", "setToServerValue": "REQUEST_TIME"}],
	}]}
	return await _http(HTTPClient.METHOD_POST, _docs_url() + ":commit", _bearer(tok), JSON.stringify(body))


func _fetch_mine() -> Dictionary:
	var r: Dictionary = await _http(HTTPClient.METHOD_GET, _docs_url() + "/skorlar/" + _uid, [], "")
	if bool(r["ok"]):
		return BoardRules.parse_doc(r["data"])
	return {} if int(r["code"]) == 404 else {"error": true}


# ---------------------------------------------------------------------------
# Okuma
# ---------------------------------------------------------------------------

## İlk 50 + kendi sıran. Döner: {ok, rows: Array[Dictionary], rank, score}. Kısa süre bellekten gelir.
func load_board(force: bool = false) -> Dictionary:
	if has_pending():
		await flush()
	if not force and not _cache.is_empty() and Time.get_ticks_msec() - int(_cache["ms"]) < CACHE_MS:
		return _cache
	var q: Dictionary = {"structuredQuery": {
		"from": [{"collectionId": "skorlar"}],
		"orderBy": [{"field": {"fieldPath": "s"}, "direction": "DESCENDING"}],
		"limit": BoardRules.TOP_LIMIT,
	}}
	var r: Dictionary = await _http(HTTPClient.METHOD_POST, _docs_url() + ":runQuery", [], JSON.stringify(q))
	if not bool(r["ok"]) or not r["data"] is Array:
		return {"ok": false, "rows": [] as Array[Dictionary], "rank": last_rank, "score": int(sent.get("s", 0))}
	var rows: Array[Dictionary] = []
	for item: Variant in r["data"] as Array:
		if item is Dictionary and (item as Dictionary).has("document"):
			var d: Dictionary = BoardRules.parse_doc((item as Dictionary)["document"])
			if not d.is_empty():
				rows.append(d)
	rows = BoardRules.ranked(rows)
	var rank: int = 0
	if not sent.is_empty():
		for row: Dictionary in rows:
			if str(row["uid"]) == _uid:
				rank = int(row["rank"])
		if rank == 0:
			rank = await _count_rank(int(sent["s"]))
		if rank > 0 and rank != last_rank:
			last_rank = rank
			_save()
			changed.emit()
	_cache = {"ok": true, "rows": rows, "rank": rank, "score": int(sent.get("s", 0)), "ms": Time.get_ticks_msec()}
	return _cache


## Benden yüksek puanlı kaç kişi var + 1 (tek okuma). Okunamazsa 0.
func _count_rank(score: int) -> int:
	var q: Dictionary = {"structuredAggregationQuery": {
		"structuredQuery": {
			"from": [{"collectionId": "skorlar"}],
			"where": {"fieldFilter": {"field": {"fieldPath": "s"}, "op": "GREATER_THAN", "value": {"integerValue": str(score)}}},
			"limit": BoardRules.RANK_COUNT_LIMIT,
		},
		"aggregations": [{"alias": "n", "count": {}}],
	}}
	var r: Dictionary = await _http(HTTPClient.METHOD_POST, _docs_url() + ":runAggregationQuery", [], JSON.stringify(q))
	if not bool(r["ok"]) or not r["data"] is Array or (r["data"] as Array).is_empty():
		return 0
	var first: Variant = (r["data"] as Array)[0]
	if not first is Dictionary:
		return 0
	var fields: Dictionary = ((first as Dictionary).get("result", {}) as Dictionary).get("aggregateFields", {}) as Dictionary
	if not fields.has("n"):
		return 0
	return int(str((fields["n"] as Dictionary).get("integerValue", "0"))) + 1


# ---------------------------------------------------------------------------
# Kimlik ve HTTP
# ---------------------------------------------------------------------------

## Geçerli kimlik anahtarı; create ise ilk kez anonim kimlik açar. Başarısızsa "".
func _token(create: bool) -> String:
	if not _id_token.is_empty() and Time.get_ticks_msec() < _token_until_ms:
		return _id_token
	if not _refresh_token.is_empty():
		var r: Dictionary = await _http(HTTPClient.METHOD_POST, _token_url(), ["Content-Type: application/x-www-form-urlencoded"],
			"grant_type=refresh_token&refresh_token=" + _refresh_token.uri_encode())
		if bool(r["ok"]) and r["data"] is Dictionary:
			var d: Dictionary = r["data"] as Dictionary
			_accept_token(str(d.get("id_token", "")), str(d.get("refresh_token", _refresh_token)), str(d.get("user_id", _uid)), str(d.get("expires_in", "3600")))
			return _id_token
		if int(r["code"]) != 400:
			return ""
		# Kimlik sunucuda silinmiş: yeni kimlikle baştan
		_forget_identity()
		_save()
	if not create:
		return ""
	var s: Dictionary = await _http(HTTPClient.METHOD_POST, _auth_url("accounts:signUp"), [], JSON.stringify({"returnSecureToken": true}))
	if not bool(s["ok"]) or not s["data"] is Dictionary:
		return ""
	var sd: Dictionary = s["data"] as Dictionary
	_accept_token(str(sd.get("idToken", "")), str(sd.get("refreshToken", "")), str(sd.get("localId", "")), str(sd.get("expiresIn", "3600")))
	return _id_token


func _accept_token(id_token: String, refresh: String, uid: String, expires: String) -> void:
	_id_token = id_token
	_refresh_token = refresh
	_uid = uid
	_token_until_ms = Time.get_ticks_msec() + maxi(int(expires) * 1000 - TOKEN_SLACK_MS, 0)
	_save()


func _db_path() -> String:
	return "projects/%s/databases/(default)/documents" % GameConfig.FIREBASE_PROJECT


func _docs_url() -> String:
	return ("https://firestore.googleapis.com/v1/" if _emu.is_empty() else "http://%s:8080/v1/" % _emu) + _db_path()


func _auth_url(method: String) -> String:
	var base: String = "https://identitytoolkit.googleapis.com/v1/" if _emu.is_empty() else "http://%s:9099/identitytoolkit.googleapis.com/v1/" % _emu
	return base + method + "?key=" + _key()


func _token_url() -> String:
	return ("https://securetoken.googleapis.com/v1/token?key=" if _emu.is_empty() else "http://%s:9099/securetoken.googleapis.com/v1/token?key=" % _emu) + _key()


func _key() -> String:
	return GameConfig.FIREBASE_API_KEY if _emu.is_empty() else "emu"


func _bearer(tok: String) -> Array:
	return ["Authorization: Bearer " + tok]


## Döner: {ok, code, data}. code 0: bağlantı kurulamadı.
func _http(method: HTTPClient.Method, url: String, headers: Array, body: String) -> Dictionary:
	var req: HTTPRequest = HTTPRequest.new()
	req.timeout = TIMEOUT_SEC
	req.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(req)
	var hs: PackedStringArray = PackedStringArray(headers)
	var typed: bool = false
	for h: String in hs:
		typed = typed or h.begins_with("Content-Type")
	if not typed and not body.is_empty():
		hs.append("Content-Type: application/json")
	if req.request(url, hs, method, body) != OK:
		req.queue_free()
		return {"ok": false, "code": 0, "data": null}
	var out: Array = await req.request_completed
	req.queue_free()
	var code: int = int(out[1]) if int(out[0]) == HTTPRequest.RESULT_SUCCESS else 0
	var text: String = (out[3] as PackedByteArray).get_string_from_utf8()
	var data: Variant = JSON.parse_string(text) if not text.is_empty() else null
	return {"ok": code >= 200 and code < 300, "code": code, "data": data}


# ---------------------------------------------------------------------------
# Kayıt
# ---------------------------------------------------------------------------

func _load() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load_encrypted_pass(PATH, GameConfig.SAVE_PASS) != OK:
		return
	joined = bool(cfg.get_value(SECTION, "joined", false))
	name_ids = _as_ids(cfg.get_value(SECTION, "name", null))
	best = _as_run(cfg.get_value(SECTION, "best", {}))
	sent = _as_run(cfg.get_value(SECTION, "sent", {}))
	sent_name = _as_ids(cfg.get_value(SECTION, "sent_name", null))
	last_rank = maxi(int(cfg.get_value(SECTION, "rank", 0)), 0)
	_uid = str(cfg.get_value(SECTION, "uid", ""))
	_refresh_token = str(cfg.get_value(SECTION, "refresh", ""))
	_rejected_score = int(cfg.get_value(SECTION, "rejected", 0))


func _save() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value(SECTION, "joined", joined)
	cfg.set_value(SECTION, "name", name_ids)
	cfg.set_value(SECTION, "best", best)
	cfg.set_value(SECTION, "sent", sent)
	cfg.set_value(SECTION, "sent_name", sent_name)
	cfg.set_value(SECTION, "rank", last_rank)
	cfg.set_value(SECTION, "uid", _uid)
	cfg.set_value(SECTION, "refresh", _refresh_token)
	cfg.set_value(SECTION, "rejected", _rejected_score)
	SafeSave.save(cfg, PATH, GameConfig.SAVE_PASS)


static func _as_ids(v: Variant) -> Vector3i:
	return v as Vector3i if v is Vector3i else Vector3i(-1, -1, 0)


static func _as_run(v: Variant) -> Dictionary:
	if not v is Dictionary:
		return {}
	var d: Dictionary = v as Dictionary
	if int(d.get("s", 0)) < 1 or int(d.get("p", 0)) < 1 or int(d.get("t", 0)) < 1:
		return {}
	return {"s": int(d["s"]), "p": int(d["p"]), "t": int(d["t"]), "c": str(d.get("c", "klasik"))}
