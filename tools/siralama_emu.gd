extends Node

## 1.4.9: Ortak sıralamanın uçtan uca testi (Firebase öykünücüsüyle; .github/workflows/siralama-testi.yml).
## Oyunun kendi ağ koduyla katıl / gönder / sırala / ad değiştir / ayrıl; ardından kural ihlali denemeleri.
## Kullanım: godot --headless res://tools/SiralamaEmu.tscn -- --siralama-emu=127.0.0.1

var _bad: int = 0
var _confirmed: Array = []


func _ready() -> void:
	_run.call_deferred()


func _ok(cond: bool, what: String) -> void:
	print(("  tamam  " if cond else "  HATA   ") + what)
	if not cond:
		_bad += 1


func _run_of(score: int, pairs: int, sec: float) -> Dictionary:
	return {"difficulty": "normal", "warmup": GameConfig.WARMUP_PAIR_COUNT, "score": score, "pairs": pairs, "seconds": sec, "char": "plaza"}


func _settle() -> void:
	for i: int in range(3000):
		if not Siralama._flushing:
			return
		await get_tree().create_timer(0.05).timeout


func _run() -> void:
	Siralama.rank_confirmed.connect(func(s: int, r: int, o: int) -> void: _confirmed.append([s, r, o]))
	var b0: Dictionary = await Siralama.load_board(true)
	_ok(bool(b0["ok"]) and (b0["rows"] as Array).is_empty(), "katılmadan boş tablo okunur")
	_ok(Siralama.my_uid().is_empty(), "bakmak kimlik açmaz")

	# 60 rakip (her biri kendi kimliğiyle)
	var toks: Array = []
	for i: int in range(60):
		var id: Array = await _signup()
		toks.append(id)
		var c: int = await _raw_write(str(id[0]), str(id[1]), _fields(10 + i, 10 + i, 200))
		if c != 200:
			_ok(false, "rakip yazılamadı: %d" % c)
	_ok(true, "60 rakip yazıldı")

	Siralama.note_run(_run_of(50, 40, 60.0))
	_ok(Siralama.my_uid().is_empty(), "katılmadan puan gönderilmez")
	Siralama.join(Vector3i(4, 0, 482))
	await _settle()
	_ok(int(Siralama.sent.get("s", 0)) == 50, "katılınca bekleyen puan gider")
	_ok(_confirmed.size() == 1 and int(_confirmed[0][1]) == 20 and int(_confirmed[0][2]) == 0, "sıra doğru (20): %s" % str(_confirmed))
	var b1: Dictionary = await Siralama.load_board(true)
	_ok((b1["rows"] as Array).size() == 50 and int(b1["rank"]) == 20, "ilk 50 ve kendi sıram")
	_ok(int(((b1["rows"] as Array)[0] as Dictionary)["score"]) == 69, "birinci en yüksek puan")

	Siralama.note_run(_run_of(45, 40, 60.0))
	_ok(not Siralama.has_pending(), "düşük puan gönderilmez")
	Siralama.note_run(_run_of(80, 50, 70.0))
	await _settle()
	_ok(_confirmed.size() == 2 and int(_confirmed[1][1]) == 1 and int(_confirmed[1][2]) == 20, "yeni rekor: 20 -> 1")

	Siralama.rename(Vector3i(0, 1, 777))
	await _settle()
	var b2: Dictionary = await Siralama.load_board(true)
	var top: Dictionary = (b2["rows"] as Array)[0] as Dictionary
	_ok((top["ids"] as Vector3i) == Vector3i(0, 1, 777) and int(top["score"]) == 80, "ad değişir, puan kalır")

	# Uygulama yeniden açılmış gibi: anahtar süresi dolu, yenileme ile sürer
	Siralama._id_token = ""
	Siralama._load()
	Siralama.note_run(_run_of(90, 60, 80.0))
	await _settle()
	_ok(int(Siralama.sent.get("s", 0)) == 90, "yeniden açılışta kimlik sürer")

	# Bağlantı yokken bekler, gelince tek sefer gider
	var emu: String = Siralama._emu
	Siralama._emu = "127.0.0.9"
	Siralama._id_token = ""
	Siralama.note_run(_run_of(95, 60, 80.0))
	await _settle()
	_ok(Siralama.has_pending() and int(Siralama.sent["s"]) == 90, "çevrimdışı puan bekler")
	Siralama._emu = emu
	await Siralama.flush()
	_ok(int(Siralama.sent["s"]) == 95 and not Siralama.has_pending(), "bağlantı gelince gider")

	# --- Kural ihlalleri: hepsi reddedilmeli ---
	var me: Array = await _signup()
	var tok: String = str(me[0])
	var uid: String = str(me[1])
	_ok(await _raw_write(tok, uid, _fields(900, 100, 200)) == 403, "çift başına 8'den çok puan")
	_ok(await _raw_write(tok, uid, _fields(100, 100, 20)) == 403, "imkânsız hız")
	_ok(await _raw_write(tok, uid, _fields(5, 10, 60)) == 403, "çiftten az puan")
	_ok(await _raw_write(tok, str((toks[0] as Array)[1]), _fields(300, 100, 200)) == 403, "başkasının kaydı")
	_ok(await _raw_write("", uid, _fields(20, 20, 60)) == 403, "kimliksiz yazma")
	var ek: Dictionary = _fields(20, 20, 60)
	ek["ad"] = {"stringValue": "serbest yazı"}
	_ok(await _raw_write(tok, uid, ek) == 403, "fazladan alan / serbest yazı")
	_ok(await _raw_write(tok, uid, _fields(20, 20, 60), false) == 403, "sunucu zamanı olmadan")
	_ok(await _raw_write(tok, uid, _fields(20, 20, 60)) == 200, "geçerli kayıt kabul")
	_ok(await _raw_write(tok, uid, _fields(21, 20, 60)) == 403, "5 sn dolmadan ikinci yazma")
	await get_tree().create_timer(5.5).timeout
	_ok(await _raw_write(tok, uid, _fields(19, 19, 60)) == 403, "puan düşürme")
	_ok(await _raw_write(tok, uid, _fields(21, 20, 60)) == 200, "puan yükseltme")
	_ok(await _raw_delete(tok, str((toks[1] as Array)[1])) == 403, "başkasını silme")
	_ok(await _list_code(1001) == 403, "1000'den uzun liste")
	_ok(await _list_code(0) == 403, "sınırsız liste")

	# Ayrılma: puan ve kimlik sunucudan silinir
	var old_uid: String = Siralama.my_uid()
	_ok(await Siralama.leave(), "ayrıl")
	_ok(not Siralama.joined and Siralama.my_uid().is_empty(), "yerel kimlik silindi")
	_ok(int(Siralama.best.get("s", 0)) == 95, "cihazdaki en iyi kalır")
	var g: Dictionary = await Siralama._http(HTTPClient.METHOD_GET, Siralama._docs_url() + "/skorlar/" + old_uid, [], "")
	_ok(int(g["code"]) == 404, "sunucudaki kayıt silindi")

	print("SIRALAMA TESTİ: %d hata" % _bad)
	get_tree().quit(1 if _bad > 0 else 0)


func _fields(s: int, p: int, t: int) -> Dictionary:
	return BoardRules.encode_fields(s, p, t, Vector3i(1, 2, 300), "klasik")


func _signup() -> Array:
	var r: Dictionary = await Siralama._http(HTTPClient.METHOD_POST, Siralama._auth_url("accounts:signUp"), [], JSON.stringify({"returnSecureToken": true}))
	var d: Dictionary = r["data"] as Dictionary
	return [str(d["idToken"]), str(d["localId"])]


func _raw_write(tok: String, uid: String, fields: Dictionary, stamp: bool = true) -> int:
	var w: Dictionary = {"update": {"name": "%s/skorlar/%s" % [Siralama._db_path(), uid], "fields": fields}}
	if stamp:
		w["updateTransforms"] = [{"fieldPath": "z", "setToServerValue": "REQUEST_TIME"}]
	var h: Array = [] if tok.is_empty() else Siralama._bearer(tok)
	return int((await Siralama._http(HTTPClient.METHOD_POST, Siralama._docs_url() + ":commit", h, JSON.stringify({"writes": [w]})))["code"])


func _raw_delete(tok: String, uid: String) -> int:
	return int((await Siralama._http(HTTPClient.METHOD_DELETE, Siralama._docs_url() + "/skorlar/" + uid, Siralama._bearer(tok), ""))["code"])


func _list_code(limit: int) -> int:
	var q: Dictionary = {"from": [{"collectionId": "skorlar"}]}
	if limit > 0:
		q["limit"] = limit
	return int((await Siralama._http(HTTPClient.METHOD_POST, Siralama._docs_url() + ":runQuery", [], JSON.stringify({"structuredQuery": q})))["code"])
