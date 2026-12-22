extends Node

## 9.4: Kırıntı ekonomisi, kilitli karakter/kostüm kaydı ve reklam/mağaza servisleri.

signal kirinti_changed(new_amount: int)
signal purchase_completed(product_id: String, ok: bool, msg: String)
signal rewarded_ad_finished(success: bool)
signal store_prices_updated

var kirinti: int = 0
var unlocked_chars: Array[String] = ["klasik", "diva", "duktur", "halaybasi"]
var unlocked_skins: Array[String] = []
var selected_skins: Dictionary = {} # char_id -> skin_id
var trial_char: String = ""
## 1.4.7 kostüm denemesi: böcek -> bir maçlık denenecek kostüm; denenmiş kostümler tekrar denenemez.
var skin_trial_pending: Dictionary = {}
var skin_trials_used: Array[String] = []
## Kostüm etkileri bilgisi (eski sahiplere bir kez gösterilir)
var skin_effect_notice_seen: bool = false
var ad_free: bool = false
var last_daily_date: String = ""
var total_matches: int = 0
var matches_since_interstitial: int = 0
## Faz 11.4: biriken kostüm parçaları (3 parça = 1 kostüm)
var costume_parts: int = 0


## Kayıt dosyası şifreli tutulur (düz metin düzenlemeye karşı caydırıcı; tam koruma değildir).
const SAVE_PASS: String = GameConfig.SAVE_PASS

## Bu maç için kullanılan deneme karakteri (hak maç başında tüketilir, maç bitene kadar geçerli).
var _match_trial_char: String = ""
## Bu maçta denenen kostüm (hak maç başında tüketilir).
var _match_trial_skin: String = ""
## Görülen en ileri tarih: saat geri alınınca günlük ödül/görev yeniden verilmez.
var max_seen_date: String = ""
## Verilmiş Google Play alım jetonları (aynı kese iki kez verilmesin)
var store_granted_tokens: Array[String] = []
## Geçiş reklamı sırası geldi; maçtan çıkarken (menü / tekrar dene) gösterilir
var interstitial_due: bool = false

var _ads: AdService = null
var _store: StoreService = null


func _ready() -> void:
	load_save()
	# Bekleyen deneme artık satılmayan bir kostümse düşer; Sv. 6 böceklerin Ustalık kostümü verilir
	for tc: Variant in skin_trial_pending.keys():
		if is_mastery_skin(str(skin_trial_pending[tc])):
			skin_trial_pending.erase(tc)
	grant_mastery_skins()
	claim_daily_bonus()
	_ads = AdService.new()
	_ads.name = "AdService"
	add_child(_ads)
	_store = StoreService.new()
	_store.name = "StoreService"
	add_child(_store)
	_store.purchase_finished.connect(func(pid: String, ok: bool, msg: String) -> void:
		purchase_completed.emit(pid, ok, msg))
	_store.prices_updated.connect(func() -> void: store_prices_updated.emit())
	# Eklentiler yalnızca Android'de var; masaüstünde ikisi de hiçbir şey yapmaz
	if AdService.ads_enabled() and not ad_free_platform():
		_ads.start()
	_store.start()


## Şifreli kaydı açar; yoksa eski düz metin kaydı okuyup şifreliye taşır.
func _load_cfg() -> ConfigFile:
	var cfg: ConfigFile = ConfigFile.new()
	if not FileAccess.file_exists(GameConfig.SAVE_PATH):
		return cfg
	if cfg.load_encrypted_pass(GameConfig.SAVE_PATH, SAVE_PASS) == OK:
		return cfg
	var plain: ConfigFile = ConfigFile.new()
	if plain.load(GameConfig.SAVE_PATH) == OK:
		SafeSave.save(plain, GameConfig.SAVE_PATH, SAVE_PASS)
		return plain
	# Oyun açıkken bozulduysa yedekten dön; o da yoksa dosya kenara alınır (üzerine yazılmadan önce)
	if SafeSave.protect(GameConfig.SAVE_PATH, SAVE_PASS) == "geri_yuklendi" and cfg.load_encrypted_pass(GameConfig.SAVE_PATH, SAVE_PASS) == OK:
		return cfg
	SaveMigration.backup_unreadable(GameConfig.SAVE_PATH)
	return ConfigFile.new()


func _save_cfg(cfg: ConfigFile) -> void:
	cfg.set_value(SaveMigration.META, "version", SaveMigration.CURRENT)
	SafeSave.save(cfg, GameConfig.SAVE_PATH, SAVE_PASS)


static func _today_str() -> String:
	var d: Dictionary = Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(d["year"]), int(d["month"]), int(d["day"])]


func load_save() -> void:
	var cfg: ConfigFile = _load_cfg()
	if not cfg.has_section("eco"):
		# Hiç kaydı olmayan yeni oyuncu: tek seferlik hoş geldin Kırıntısı (eski kayıtlar almaz).
		kirinti = GameConfig.KIRINTI_WELCOME_GIFT
		save_data()
		LocalStats.bump("kirinti_in", GameConfig.KIRINTI_WELCOME_GIFT)
		return
	kirinti = int(cfg.get_value("eco", "kirinti", 0))
	var uc: Variant = cfg.get_value("eco", "unlocked_chars", ["klasik", "diva", "duktur", "halaybasi"])
	if uc is Array:
		unlocked_chars.clear()
		for c: Variant in (uc as Array):
			unlocked_chars.append(str(c))
	var us: Variant = cfg.get_value("eco", "unlocked_skins", [])
	if us is Array:
		unlocked_skins.clear()
		for s: Variant in (us as Array):
			unlocked_skins.append(str(s))
	selected_skins = cfg.get_value("eco", "selected_skins", {}) as Dictionary
	trial_char = str(cfg.get_value("eco", "trial_char", ""))
	skin_trial_pending = cfg.get_value("eco", "skin_trial_pending", {}) as Dictionary
	skin_trials_used.clear()
	for t: Variant in (cfg.get_value("eco", "skin_trials_used", []) as Array):
		skin_trials_used.append(str(t))
	skin_effect_notice_seen = bool(cfg.get_value("eco", "skin_effect_notice_seen", false))
	ad_free = bool(cfg.get_value("eco", "ad_free", false))
	last_daily_date = str(cfg.get_value("eco", "last_daily_date", ""))
	total_matches = int(cfg.get_value("eco", "total_matches", 0))
	matches_since_interstitial = int(cfg.get_value("eco", "matches_since_interstitial", 0))
	store_granted_tokens.clear()
	var tok: Variant = cfg.get_value("store", "granted_tokens", [])
	if tok is Array:
		for t_v: Variant in (tok as Array):
			store_granted_tokens.append(str(t_v))
	max_seen_date = str(cfg.get_value("eco", "max_seen_date", last_daily_date))
	costume_parts = int(cfg.get_value("eco", "costume_parts", 0))
	free_revive_date = str(cfg.get_value("eco", "free_revive_date", ""))


## Günde bir ücretsiz dirilme (2026-12-12, 3 yapay zekâ kararı). Kullanıldığı gün saklanır;
## saat geri alınarak tekrar kazanılmasın diye görülen en ileri tarihten küçükse de verilmez.
var free_revive_date: String = ""


func free_revive_available() -> bool:
	var today: String = _today_str()
	return today != free_revive_date and today >= max_seen_date


func use_free_revive() -> void:
	free_revive_date = _today_str()
	save_data()


func save_data() -> void:
	# Önce mevcut dosyayı oku: aynı dosyadaki [quests] bölümü silinmesin.
	var cfg: ConfigFile = _load_cfg()
	cfg.set_value("eco", "kirinti", kirinti)
	cfg.set_value("eco", "unlocked_chars", unlocked_chars)
	cfg.set_value("eco", "unlocked_skins", unlocked_skins)
	cfg.set_value("eco", "selected_skins", selected_skins)
	cfg.set_value("eco", "trial_char", trial_char)
	cfg.set_value("eco", "skin_trial_pending", skin_trial_pending)
	cfg.set_value("eco", "skin_trials_used", skin_trials_used)
	cfg.set_value("eco", "skin_effect_notice_seen", skin_effect_notice_seen)
	cfg.set_value("eco", "ad_free", ad_free)
	cfg.set_value("eco", "last_daily_date", last_daily_date)
	cfg.set_value("eco", "total_matches", total_matches)
	cfg.set_value("eco", "matches_since_interstitial", matches_since_interstitial)
	cfg.set_value("eco", "max_seen_date", max_seen_date)
	cfg.set_value("eco", "costume_parts", costume_parts)
	cfg.set_value("eco", "free_revive_date", free_revive_date)
	cfg.set_value("store", "granted_tokens", store_granted_tokens)
	_save_cfg(cfg)


## Günlük ödül yalnızca tarih İLERİ gittiğinde verilir (ISO tarih dizgeleri sözlük sırasıyla
## karşılaştırılır). Saat geri alınıp yeniden ileri alınsa da görülen en ileri tarih aşılmadıkça ödül yok.
func claim_daily_bonus() -> int:
	var today: String = _today_str()
	if today > last_daily_date and today > max_seen_date:
		last_daily_date = today
		max_seen_date = today
		add_kirinti(GameConfig.KIRINTI_DAILY_BONUS)
		return GameConfig.KIRINTI_DAILY_BONUS
	return 0


func add_kirinti(amount: int) -> void:
	if amount <= 0:
		return
	kirinti += amount
	save_data()
	kirinti_changed.emit(kirinti)
	LocalStats.bump("kirinti_in", amount)


func spend_kirinti(amount: int) -> bool:
	if kirinti < amount:
		return false
	kirinti -= amount
	save_data()
	kirinti_changed.emit(kirinti)
	LocalStats.bump("kirinti_out", amount)
	return true


func is_char_unlocked(char_id: String) -> bool:
	if char_id.is_empty():
		return false
	return unlocked_chars.has(char_id) or trial_char == char_id or _match_trial_char == char_id


## Maç başında çağrılır: seçili karakter gerçekten oynanabilir mi kontrol eder, değilse
## "klasik"e düşer. Deneme karakteriyse hak HEMEN tüketilir (maç ortası çıkış/kapatma
## hakkı geri vermez) ama karakter bu maç bitene kadar oynanabilir kalır.
func begin_match_character(char_id: String) -> String:
	var cid: String = char_id
	if not CharacterData.CHARACTERS.has(cid):
		return "klasik"
	if unlocked_chars.has(cid):
		_match_trial_char = ""
		return cid
	if trial_char == cid:
		_match_trial_char = cid
		trial_char = ""
		save_data()
		return cid
	_match_trial_char = ""
	return "klasik"


## Maç bittiğinde (ölüm/sonuç/menüye dönüş) deneme karakterinin geçici iznini kapatır.
func end_match_character() -> void:
	_match_trial_char = ""
	_match_trial_skin = ""


## Maç başında: bu böcek için bekleyen kostüm denemesi varsa hakkı tüketir, kostüm bu maç giyilir.
func begin_match_skin(char_id: String) -> void:
	_match_trial_skin = ""
	var k: String = str(skin_trial_pending.get(char_id, ""))
	if k.is_empty():
		return
	skin_trial_pending.erase(char_id)
	if not unlocked_skins.has(k) and can_buy_skin(k) and k.begins_with(char_id + "_kostum_"):
		_match_trial_skin = k
		if not skin_trials_used.has(k):
			skin_trials_used.append(k)
	save_data()


## Kilitli kostüm bir maç denenebilir mi? (Böcek kalıcı açık, kostüm alınmamış, daha önce denenmemiş.)
func can_trial_skin(skin_key: String) -> bool:
	return can_buy_skin(skin_key) and not unlocked_skins.has(skin_key) and not skin_trials_used.has(skin_key)


func grant_skin_trial(skin_key: String) -> bool:
	if not can_trial_skin(skin_key):
		return false
	var cid: String = skin_key.rsplit("_kostum_", true, 1)[0]
	skin_trial_pending[cid] = skin_key
	save_data()
	return true


## Devam kaydındaki kostüm geri yüklenebilir mi? (Alınmış ya da daha önce denenmiş olmalı.)
func resume_skin_ok(cid: String, skin_key: String) -> bool:
	if skin_key.is_empty() or not skin_key.begins_with(cid + "_kostum_") or CharacterData.skin_info(skin_key).is_empty():
		return false
	if unlocked_skins.has(skin_key):
		return true
	if skin_trials_used.has(skin_key):
		_match_trial_skin = skin_key
		return true
	return false


func cancel_skin_trial(cid: String) -> void:
	if skin_trial_pending.erase(cid):
		save_data()


func skin_trial_for(cid: String) -> String:
	return str(skin_trial_pending.get(cid, ""))


## Takılı kostümlerden etkisi olan var mı? (1.4.7 bilgilendirmesi için)
func equipped_effect_skins() -> Array[String]:
	var out: Array[String] = []
	for cid: Variant in selected_skins.keys():
		var k: String = equipped_skin(str(cid))
		if CharacterData.skin_has_effect(str(cid), k):
			out.append(k)
	return out


func unlock_char_with_kirinti(char_id: String, price: int) -> bool:
	if unlocked_chars.has(char_id):
		return true
	if not spend_kirinti(price):
		return false
	unlocked_chars.append(char_id)
	save_data()
	LocalStats.bump("unlock")
	return true


func grant_trial(char_id: String) -> void:
	trial_char = char_id
	save_data()


## Hak artık maç başında tüketiliyor (begin_match_character); burada yalnızca maçlık izin kapanır.
func consume_trial() -> void:
	end_match_character()


## Böceğin giydiği kostüm ("" = varsayılan). Yalnız açılmış kostüm döner.
func equipped_skin(cid: String) -> String:
	if not _match_trial_skin.is_empty() and _match_trial_skin.begins_with(cid + "_kostum_"):
		return _match_trial_skin
	var pend: String = str(skin_trial_pending.get(cid, ""))
	if not pend.is_empty():
		return pend
	var k: String = str(selected_skins.get(cid, ""))
	return k if unlocked_skins.has(k) else ""


func set_equipped_skin(cid: String, skin_key: String) -> void:
	skin_trial_pending.erase(cid)
	if skin_key.is_empty():
		selected_skins.erase(cid)
	elif unlocked_skins.has(skin_key):
		selected_skins[cid] = skin_key
	save_data()


func unlock_skin_with_kirinti(skin_key: String) -> bool:
	if unlocked_skins.has(skin_key):
		return true
	# Kostüm yalnız kalıcı olarak açılmış böceğe alınır (deneme böceği ya da kilitli böcek olmaz).
	if not can_buy_skin(skin_key):
		return false
	if not spend_kirinti(GameConfig.SKIN_COST):
		return false
	unlocked_skins.append(skin_key)
	save_data()
	return true


## 1.4.8: Ustalık kostümü satılmaz; o böcekle Böcek Sv. 6 olunca kazanılır. Eski sahiplerinde kalır.
static func is_mastery_skin(skin_key: String) -> bool:
	return not CharacterData.skin_info(skin_key).is_empty() and not CharacterData.SKIN_ACTIVE1_MULT.has(skin_key)


static func mastery_skin_of(cid: String) -> String:
	for i: int in range(1, 3):
		var k: String = "%s_kostum_%d" % [cid, i]
		if is_mastery_skin(k):
			return k
	return ""


## Sv. 6 olmuş böceklerin Ustalık kostümünü dolaba koyar. Yeni verilenleri döner.
func grant_mastery_skins() -> Array[String]:
	var out: Array[String] = []
	for cid: String in CharacterData.ALL_ORDER:
		var k: String = mastery_skin_of(cid)
		if not k.is_empty() and not unlocked_skins.has(k) and bug_level(cid) >= GameConfig.BUG_MASTERY_XP.size():
			unlocked_skins.append(k)
			out.append(k)
	if not out.is_empty():
		save_data()
	return out


## Kostümün sahibi böcek kalıcı olarak açık mı, anahtar geçerli mi ve satılan bir kostüm mü?
func can_buy_skin(skin_key: String) -> bool:
	var parts: PackedStringArray = skin_key.rsplit("_kostum_", true, 1)
	if parts.size() != 2 or CharacterData.skin_info(skin_key).is_empty() or is_mastery_skin(skin_key):
		return false
	return unlocked_chars.has(parts[0])


## Sahte servisler yalnızca geliştirme sürümünde ve gerçek eklenti YOKKEN çalışır (masaüstü editör).
## Yayın sürümünde gerçek eklenti yoksa ödül ya da satın alma VERİLMEZ.
func uses_fake_ads() -> bool:
	return OS.is_debug_build() and not AdService.plugin_present()


func uses_fake_store() -> bool:
	return OS.is_debug_build() and not StoreService.plugin_present()


## Reklamın hiç gösterilmediği platformlar: Steam / masaüstü yayın sürümü.
func ad_free_platform() -> bool:
	return OS.has_feature("steam") or (OS.has_feature("pc") and not OS.is_debug_build())


## Ödüllü reklam bu platformda kullanılabilir mi?
func is_rewarded_ad_available() -> bool:
	if not AdService.ads_enabled() or ad_free_platform():
		return false
	if AdService.rewarded_configured():
		return _ads != null and _ads.initialized
	return uses_fake_ads()


## Mağaza (uygulama içi satın alma) bu platformda kullanılabilir mi?
func is_store_available() -> bool:
	# Satış ürün kararıyla kapalıyken (vergi/ödeme kurulumu yok) kasa hiçbir platformda görünmez.
	if not GameConfig.STORE_SALES_ENABLED:
		return uses_fake_store()
	return StoreService.plugin_present() or uses_fake_store()


## Google Play'den gelen fiyat ("₺49,99"); bilinmiyorsa boş.
func get_product_price(product_id: String) -> String:
	return _store.price_of(product_id) if _store != null else ""


## Ödüllü reklam (otomatik açılmaz, sadece kullanıcı basınca). on_done(ödül_kazanıldı).
func show_rewarded_ad(on_done: Callable) -> void:
	var finish: Callable = func(ok: bool) -> void:
		rewarded_ad_finished.emit(ok)
		if on_done.is_valid():
			on_done.call(ok)
	if not is_rewarded_ad_available():
		finish.call(false)
		return
	if AdService.rewarded_configured():
		_ads.show_rewarded(finish)
		return
	# Geliştirme sürümü sahte servis: kısa bekleme sonrası ödül verir
	await get_tree().create_timer(1.2).timeout
	finish.call(true)


## Maç bitti: geçiş reklamı kuralı. İlk 2 maçta yok, Reklamsız alındıysa yok, en fazla 3 maçta bir.
## Sırası gelirse interstitial_due açılır; reklam maçtan ÇIKARKEN gösterilir (show_interstitial_if_due).
func record_match_end_and_check_interstitial() -> bool:
	total_matches += 1
	matches_since_interstitial += 1
	if not AdService.ads_enabled() or ad_free or ad_free_platform() or total_matches <= 2 or matches_since_interstitial < 3:
		save_data()
		return false
	matches_since_interstitial = 0
	interstitial_due = true
	save_data()
	return true


## Sırası gelmiş geçiş reklamını gösterir; sonra (ya da reklam yoksa hemen) then çağrılır.
func show_interstitial_if_due(then: Callable) -> void:
	if not interstitial_due or ad_free or _ads == null or not _ads.interstitial_ready():
		then.call()
		return
	interstitial_due = false
	_ads.show_interstitial(then)


## AB/İngiltere'de oyuncu reklam onayını Ayarlar'dan değiştirebilmeli.
func privacy_options_required() -> bool:
	return _ads != null and _ads.privacy_options_required()


func show_privacy_options() -> void:
	if _ads != null:
		_ads.show_privacy_options()


func store_token_granted(token: String) -> bool:
	return store_granted_tokens.has(token)


## Ürünü verir (gerçek mağaza ya da sahte). Dönüş: oyuncuya gösterilecek mesaj.
func grant_store_product(product_id: String, token: String = "") -> String:
	var already: bool = not token.is_empty() and store_granted_tokens.has(token)
	if not token.is_empty() and not already:
		store_granted_tokens.append(token)
	var msg: String = ""
	if GameConfig.CONSUMABLE_KIRINTI.has(product_id):
		var amt: int = int(GameConfig.CONSUMABLE_KIRINTI[product_id])
		if not already:
			kirinti += amt
			kirinti_changed.emit(kirinti)
		msg = GameConfig.crumbs_text("+%d Kırıntı eklendi!", amt)
	elif product_id == "reklamsiz":
		ad_free = true
		interstitial_due = false
		msg = "Geçiş reklamları kaldırıldı!"
	save_data()
	return msg


## Satın alma: gerçek Google Play ya da (yalnız geliştirmede) sahte kasa.
func purchase_product(product_id: String) -> void:
	if StoreService.plugin_present():
		_store.purchase(product_id)
		return
	if not uses_fake_store():
		purchase_completed.emit(product_id, false, "Mağaza şu an kapalı, birazdan tekrar dene.")
		return
	purchase_completed.emit(product_id, true, grant_store_product(product_id))


func restore_purchases() -> void:
	if StoreService.plugin_present():
		_store.restore()
		return
	save_data()
	purchase_completed.emit("restore", true, "Satın alımlar kontrol edildi.")


# --- Faz 11.4: Günlük görevler (tarih seed'li), Günün Sürprizi, seri ve kostüm parçası ---

## Görev ilerledi (maç içi küçük bildirim için). completed: görev bu olayla bitti.
signal quest_progressed(text: String, completed: bool)
signal streak_changed(count: int)

const QUEST_SAVE_VERSION: int = 2

var quest_date: String = ""
## Bugünün görevleri: {id, n, reward, char, progress, claimed}
var quest_tasks: Array[Dictionary] = []
var quest_rerolls_used: int = 0
var quest_surprise_claimed: bool = false
## Bir sonraki maçın etiketi (ör. "gunun_mutfagi"); maç başında okunur
var next_match_tag: String = ""
var _match_tag: String = ""
var _in_match: bool = false
var _quest_dirty: bool = false
## "match" kipindeki görevler için bu maçtaki sayaçlar (görev kimliği -> sayı)
var _quest_match_counts: Dictionary = {}

var streak_count: int = 0
var streak_best: int = 0
var streak_last_play: String = ""
var streak_reward_date: String = ""
var streak_save_day: int = -100000
var streak_celebrated: int = 0
var _streak_loaded: bool = false


func _ensure_daily_quests() -> void:
	var today: String = _today_str()
	# Aynı gün ya da saat geri alındı: mevcut liste geçerli (sıfırlanmaz)
	if quest_date != "" and today <= quest_date:
		return
	var cfg: ConfigFile = _load_cfg()
	var saved_date: String = str(cfg.get_value("quests", "date", ""))
	var ver: int = int(cfg.get_value("quests", "version", 1))
	if saved_date != "" and today < saved_date:
		today = saved_date
	if saved_date == today and ver == QUEST_SAVE_VERSION:
		quest_date = today
		quest_tasks.clear()
		var raw: Variant = cfg.get_value("quests", "tasks", [])
		if raw is Array:
			for t_v: Variant in (raw as Array):
				if t_v is Dictionary and not GameConfig.get_daily_task_def(str((t_v as Dictionary).get("id", ""))).is_empty():
					quest_tasks.append(t_v as Dictionary)
		quest_rerolls_used = int(cfg.get_value("quests", "rerolls", 0))
		quest_surprise_claimed = bool(cfg.get_value("quests", "surprise_claimed", false))
		if quest_tasks.size() == GameConfig.DAILY_TASK_COUNT:
			return
	# Yeni gün (veya eski biçimli kayıt): tarihten seçilen 3 görev
	quest_date = today
	quest_tasks.clear()
	for t: Dictionary in GameConfig.pick_daily_tasks(today):
		var row: Dictionary = t.duplicate()
		row["progress"] = 0
		row["claimed"] = false
		quest_tasks.append(row)
	quest_rerolls_used = 0
	quest_surprise_claimed = false
	_quest_match_counts.clear()
	_save_quests()


func _save_quests() -> void:
	var cfg: ConfigFile = _load_cfg()
	# Eski (v1) anahtarlar temizlenir
	for k: String in ["progress", "claimed"]:
		if cfg.has_section_key("quests", k):
			cfg.erase_section_key("quests", k)
	cfg.set_value("quests", "version", QUEST_SAVE_VERSION)
	cfg.set_value("quests", "date", quest_date)
	cfg.set_value("quests", "tasks", quest_tasks)
	cfg.set_value("quests", "rerolls", quest_rerolls_used)
	cfg.set_value("quests", "surprise_claimed", quest_surprise_claimed)
	_save_cfg(cfg)
	_quest_dirty = false


## Arayüz için görev listesi (başlık, hedef, ödül, ilerleme, alındı mı).
func get_daily_quests() -> Array[Dictionary]:
	_ensure_daily_quests()
	var out: Array[Dictionary] = []
	for t: Dictionary in quest_tasks:
		var tid: String = str(t["id"])
		out.append({
			"id": tid,
			"title": GameConfig.daily_task_text(tid, int(t["n"]), str(t.get("char", ""))),
			"goal": int(t["n"]),
			"reward": int(t["reward"]),
			"progress": int(t.get("progress", 0)),
			"claimed": bool(t.get("claimed", false)),
			"char": str(t.get("char", "")),
			"mode": str(GameConfig.get_daily_task_def(tid).get("mode", "sum")),
		})
	return out


## Yeni görevlere kalan süre (yerel gece yarısına), saniye.
func seconds_to_new_quests() -> int:
	var t: Dictionary = Time.get_time_dict_from_system()
	return maxi(86400 - (int(t["hour"]) * 3600 + int(t["minute"]) * 60 + int(t["second"])), 0)


## Oyunun bildirdiği görev olayı. YALNIZCA yerel insan oyuncu için çağrılır (botlar ilerletmez).
func quest_event(event: String, amount: int = 1, char_id: String = "") -> void:
	if amount <= 0:
		return
	_ensure_daily_quests()
	var changed: bool = false
	for t: Dictionary in quest_tasks:
		var d: Dictionary = GameConfig.get_daily_task_def(str(t["id"]))
		if str(d.get("event", "")) != event:
			continue
		var t_char: String = str(t.get("char", ""))
		if not t_char.is_empty() and t_char != char_id:
			continue
		var goal: int = int(t["n"])
		var before: int = int(t.get("progress", 0))
		if before >= goal or bool(t.get("claimed", false)):
			continue
		var after: int = before
		match str(d.get("mode", "sum")):
			"match":
				var key: String = str(t["id"])
				var cnt: int = int(_quest_match_counts.get(key, 0)) + amount
				_quest_match_counts[key] = cnt
				after = maxi(before, mini(cnt, goal))
			"max":
				after = maxi(before, mini(amount, goal))
			_:
				after = mini(before + amount, goal)
		if after == before:
			continue
		t["progress"] = after
		changed = true
		var hud_txt: String = tr(str(d.get("hud", "{p}/{n}"))).replace("{p}", str(after)).replace("{n}", str(goal))
		# 1.4.8: her adımda değil, çeyreklerde ve bitince haber ver (ekran sakin kalsın)
		if after >= goal or before * 4 / goal != after * 4 / goal:
			quest_progressed.emit(tr("Görev: ") + hud_txt, after >= goal)
	if changed:
		if _in_match:
			_quest_dirty = true
		else:
			_save_quests()


## Maç başı: maçlık sayaçlar sıfırlanır.
func quest_match_begin() -> void:
	_ensure_daily_quests()
	_in_match = true
	_quest_match_counts.clear()
	last_match_xp = 0
	last_bug_level_up = {}
	_match_tag = next_match_tag
	next_match_tag = ""


## Maç bitti (ölüm / sonuç). info: char, mp, won, survive (sn), level. Seriyi de işler.
func quest_match_end(info: Dictionary) -> void:
	if not _in_match:
		return
	var cid: String = str(info.get("char", ""))
	quest_event("play", 1, cid)
	quest_event("play_char", 1, cid)
	if bool(info.get("mp", false)):
		quest_event("play_mp", 1, cid)
		if bool(info.get("won", false)):
			quest_event("win", 1, cid)
	quest_event("survive", int(info.get("survive", 0)), cid)
	quest_event("level", int(info.get("level", 0)), cid)
	if _match_tag == "gunun_mutfagi":
		quest_event("daily_kitchen", 1, cid)
	_in_match = false
	_match_tag = ""
	_save_quests()
	album_flush()
	record_streak_play()
	# Hesap seviyesi: her maç 10 XP + 2 sn hayatta kalma başına 1 XP (maç başı en çok 60)
	var surv: int = maxi(int(info.get("survive", 0)), 0)
	var match_xp: int = mini(GameConfig.XP_MATCH_BASE + surv / GameConfig.XP_SURVIVE_SEC_PER_POINT, GameConfig.XP_MATCH_CAP)
	add_xp(match_xp)
	# Böcek gelişimi: aynı XP + birincilik bonusu o maçın böceğine
	if not cid.is_empty():
		add_bug_xp(cid, match_xp + (GameConfig.BUG_MASTERY_WIN_XP if bool(info.get("won", false)) else 0))


## Maç yarıda bırakıldı (menüye dönüş): ilerleme kaydedilir, maç sayılmaz.
func quest_match_abort() -> void:
	if not _in_match:
		return
	_in_match = false
	_match_tag = ""
	if _quest_dirty:
		_save_quests()
	album_flush()


func claim_quest_reward(q_id: String) -> int:
	_ensure_daily_quests()
	for t: Dictionary in quest_tasks:
		if str(t["id"]) == q_id and not bool(t.get("claimed", false)) and int(t.get("progress", 0)) >= int(t["n"]):
			t["claimed"] = true
			_save_quests()
			var rew: int = int(t["reward"])
			add_kirinti(rew)
			add_xp(GameConfig.XP_QUEST)
			return rew
	return 0


## 1.4.6: Üç görev de bittiyse (ödülleri alınmış olsun ya da olmasın) kutu açılabilir duruma gelir.
func all_quests_done() -> bool:
	_ensure_daily_quests()
	if quest_tasks.is_empty():
		return false
	for t: Dictionary in quest_tasks:
		if int(t.get("progress", 0)) < int(t["n"]):
			return false
	return true


## Alınmamış görev ödüllerinin toplamı (bitmiş görevler).
func unclaimed_quest_total() -> int:
	_ensure_daily_quests()
	var sum: int = 0
	for t: Dictionary in quest_tasks:
		if not bool(t.get("claimed", false)) and int(t.get("progress", 0)) >= int(t["n"]):
			sum += int(t["reward"])
	return sum


## 1.4.6 tek dokunuş: kalan görev ödüllerini al, ardından Günün Sürprizi'ni aç.
## Dönüş: {quests: int (görevlerden Kırıntı), surprise: {kind, amount, text}} ya da boş sözlük.
## Gün değiştiyse ya da görevler bitmediyse hiçbir şey vermez.
func claim_all_and_surprise() -> Dictionary:
	_ensure_daily_quests()
	if quest_surprise_claimed or not all_quests_done():
		return {}
	var q_sum: int = 0
	for t: Dictionary in quest_tasks.duplicate():
		if not bool(t.get("claimed", false)):
			q_sum += claim_quest_reward(str(t["id"]))
	var got: Dictionary = claim_surprise()
	if got.is_empty():
		return {}
	return {"quests": q_sum, "surprise": got}


## Günde 1 kez, ödüllü reklam varsa, bitmemiş bir görev değiştirilebilir.
func can_reroll_quest(q_id: String) -> bool:
	_ensure_daily_quests()
	if quest_rerolls_used >= GameConfig.DAILY_TASK_REROLLS_PER_DAY or not is_rewarded_ad_available():
		return false
	for t: Dictionary in quest_tasks:
		if str(t["id"]) == q_id:
			return not bool(t.get("claimed", false)) and int(t.get("progress", 0)) < int(t["n"])
	return false


## Görevi tarih seed'inden sıradaki uygun görevle değiştirir (reklam izlendikten sonra çağrılır).
func reroll_quest(q_id: String) -> bool:
	if not can_reroll_quest(q_id):
		return false
	var cur_ids: Array[String] = []
	var other_events: Array[String] = []
	var mp_n: int = 0
	var social_n: int = 0
	for t: Dictionary in quest_tasks:
		cur_ids.append(str(t["id"]))
		var od: Dictionary = GameConfig.get_daily_task_def(str(t["id"]))
		# Değiştirilen görevin ailesi de yasak: "korkut" yerine yine "korkut" gelmesin
		other_events.append(GameConfig.daily_task_family(str(od.get("event", ""))))
		if str(t["id"]) == q_id:
			continue
		if str(od.get("group", "")) == "mp":
			mp_n += 1
		elif str(od.get("group", "")) == "social":
			social_n += 1
	var candidates: Array[Dictionary] = GameConfig.pick_daily_tasks(quest_date, GameConfig.DAILY_TASKS.size(), cur_ids)
	for c: Dictionary in candidates:
		var cd: Dictionary = GameConfig.get_daily_task_def(str(c["id"]))
		if other_events.has(GameConfig.daily_task_family(str(cd.get("event", "")))):
			continue
		var grp: String = str(cd.get("group", ""))
		if grp == "mp" and mp_n >= GameConfig.DAILY_TASK_MAX_MP:
			continue
		if grp == "social" and social_n >= GameConfig.DAILY_TASK_MAX_SOCIAL:
			continue
		for i: int in range(quest_tasks.size()):
			if str(quest_tasks[i]["id"]) == q_id:
				var row: Dictionary = c.duplicate()
				row["progress"] = 0
				row["claimed"] = false
				quest_tasks[i] = row
		quest_rerolls_used += 1
		_save_quests()
		return true
	return false


func all_quests_claimed() -> bool:
	_ensure_daily_quests()
	for t: Dictionary in quest_tasks:
		if not bool(t.get("claimed", false)):
			return false
	return not quest_tasks.is_empty()


func can_claim_surprise() -> bool:
	return all_quests_claimed() and not quest_surprise_claimed


## Günün Sürprizi'ni açar. Dönüş: {kind, amount, text}; açılamazsa boş sözlük.
func claim_surprise() -> Dictionary:
	if not can_claim_surprise():
		return {}
	quest_surprise_claimed = true
	_save_quests()
	var s: Dictionary = GameConfig.pick_daily_surprise(quest_date)
	return _grant_reward(str(s["kind"]), int(s["amount"]))


## Ödülü verir: "kirinti" doğrudan, "part" kostüm parçası. Dönüş metni arayüz içindir.
func _grant_reward(kind: String, amount: int) -> Dictionary:
	if kind == "part":
		var txt: String = grant_costume_parts(amount)
		return {"kind": kind, "amount": amount, "text": txt}
	add_kirinti(amount)
	return {"kind": "kirinti", "amount": amount, "text": GameConfig.crumbs_text("+%d Kırıntı", amount)}


## Kostüm parçası ekler; yeterli parça birikince Pazar'daki sıradaki kilitli kostüm açılır.
## Tüm kostümler açıksa parça Kırıntıya döner.
func grant_costume_parts(amount: int) -> String:
	costume_parts += maxi(amount, 0)
	var msgs: Array[String] = [tr("+%d kostüm parçası") % amount]
	while costume_parts >= GameConfig.COSTUME_PARTS_PER_SKIN:
		var key: String = _next_locked_skin()
		if key.is_empty():
			break
		costume_parts -= GameConfig.COSTUME_PARTS_PER_SKIN
		unlocked_skins.append(key)
		msgs.append(tr("Yeni kostüm dolapta!"))
	if _next_locked_skin().is_empty() and costume_parts > 0:
		var k: int = costume_parts * GameConfig.COSTUME_PART_KIRINTI
		costume_parts = 0
		# 1.4.6: normal gelir yolu (bakiye + kaynak sayacı birlikte; ayrıca dönüşüm sayacı)
		add_kirinti(k)
		LocalStats.bump("part_converted", 1)
		msgs = [GameConfig.crumbs_text("Dolap dolu: +%d Kırıntı", k)]
	save_data()
	return ", ".join(msgs)


func _next_locked_skin() -> String:
	for cid: String in CharacterData.ALL_ORDER:
		for sk_idx: int in range(1, 3):
			var key: String = "%s_kostum_%d" % [cid, sk_idx]
			if not unlocked_skins.has(key) and not is_mastery_skin(key):
				return key
	return ""


# --- Seri ---

func _ensure_streak() -> void:
	if _streak_loaded:
		return
	_streak_loaded = true
	var cfg: ConfigFile = _load_cfg()
	streak_count = int(cfg.get_value("streak", "count", 0))
	streak_best = int(cfg.get_value("streak", "best", streak_count))
	streak_last_play = str(cfg.get_value("streak", "last_play", ""))
	streak_reward_date = str(cfg.get_value("streak", "reward_date", ""))
	streak_save_day = int(cfg.get_value("streak", "save_day", -100000))
	streak_celebrated = int(cfg.get_value("streak", "celebrated", 0))


func _save_streak() -> void:
	var cfg: ConfigFile = _load_cfg()
	cfg.set_value("streak", "count", streak_count)
	cfg.set_value("streak", "best", streak_best)
	cfg.set_value("streak", "last_play", streak_last_play)
	cfg.set_value("streak", "reward_date", streak_reward_date)
	cfg.set_value("streak", "save_day", streak_save_day)
	cfg.set_value("streak", "celebrated", streak_celebrated)
	_save_cfg(cfg)


## Son oynanan günden bugüne kaç gün geçti (hiç oynanmadıysa -1).
func _streak_gap_days() -> int:
	if streak_last_play.is_empty():
		return -1
	return GameConfig.date_to_day_number(_today_str()) - GameConfig.date_to_day_number(streak_last_play)


## O gün ilk maç bitince seri 1 artar; bir gün kaçtıysa 1'den başlar. Saat geri alınırsa sayılmaz.
func record_streak_play() -> void:
	_ensure_streak()
	var today: String = _today_str()
	if not streak_last_play.is_empty() and today <= streak_last_play:
		return
	var gap: int = _streak_gap_days()
	if gap == 1 or streak_last_play.is_empty():
		streak_count += 1
	elif streak_shield_available():
		# 1.4.6 ücretsiz seri koruması: tek boş gün affedilir, hak bugün harcanır.
		# Kaçan güne ödül/XP/oyun günü yazılmaz; yalnız bugün sayılır.
		streak_save_day = GameConfig.date_to_day_number(today)
		streak_count += 1
	else:
		streak_count = 1
		# Yeni seri: 7/30/100 kutlamaları yeniden kazanılabilir
		streak_celebrated = 0
	streak_last_play = today
	streak_best = maxi(streak_best, streak_count)
	_save_streak()
	streak_changed.emit(streak_count)
	# Günün ilk maçı (seri günü) +20 XP
	add_xp(GameConfig.XP_STREAK_DAY)


## Ekranda gösterilecek seri (tehlikedeyse hâlâ sayı; daha çok gün kaçtıysa 0).
func get_streak() -> int:
	_ensure_streak()
	var gap: int = _streak_gap_days()
	if gap > GameConfig.STREAK_SAVE_MAX_GAP_DAYS or (gap == GameConfig.STREAK_SAVE_MAX_GAP_DAYS and not can_save_streak() and not streak_shield_available()):
		return 0
	return streak_count


func played_today() -> bool:
	_ensure_streak()
	return streak_last_play == _today_str()


## Seri tehlikede mi (tam 1 gün kaçırıldı, bugün henüz oynanmadı)?
func streak_at_risk() -> bool:
	_ensure_streak()
	return streak_count > 0 and _streak_gap_days() == GameConfig.STREAK_SAVE_MAX_GAP_DAYS


## 1.4.6: Reklamsız seri koruması. Tek gün kaçtıysa ve son korumadan bu yana en az 7 gün geçtiyse,
## bugün bitirilen ilk maç seriyi sürdürür. Reklamlı kurtarmayla aynı bekleme kaydını (save_day) kullanır.
func streak_shield_available() -> bool:
	if not streak_at_risk():
		return false
	var today_n: int = GameConfig.date_to_day_number(_today_str())
	return today_n - streak_save_day >= GameConfig.STREAK_SAVE_COOLDOWN_DAYS


## Seriyi Kurtar: tehlikedeyse, haftada 1 kez, ödüllü reklam varsa.
func can_save_streak() -> bool:
	if not streak_at_risk() or not is_rewarded_ad_available():
		return false
	var today_n: int = GameConfig.date_to_day_number(_today_str())
	return today_n - streak_save_day >= GameConfig.STREAK_SAVE_COOLDOWN_DAYS


## Reklam izlendikten sonra: kaçan gün "oynanmış" sayılır, seri korunur.
func save_streak() -> bool:
	if not can_save_streak():
		return false
	var today_n: int = GameConfig.date_to_day_number(_today_str())
	streak_save_day = today_n
	streak_last_play = Time.get_datetime_string_from_unix_time((today_n - 1) * 86400).substr(0, 10)
	_save_streak()
	streak_changed.emit(streak_count)
	return true


## Takvimde bugünün hücresi (0..6). Bugün oynandıysa bugünkü gün, değilse oynanınca gelecek gün.
func streak_calendar_index() -> int:
	_ensure_streak()
	if played_today():
		return (streak_count - 1) % GameConfig.STREAK_REWARDS.size()
	# Tehlikedeki seri kurtarılmadıkça (koruma yoksa) bir sonraki maç 1. günden başlar
	if streak_at_risk() and not streak_shield_available():
		return 0
	return get_streak() % GameConfig.STREAK_REWARDS.size()


## 1.4.6 "yarının vaadi": bugün oynandıysa yarınki takvim ödülünü gerçek veriden anlatan tek cümle
## (yanlış söz yok: parça sayısı, dolu dolap ve 7/30/100 eşikleri kontrol edilir). Söylenecek bir şey yoksa boş.
func tomorrow_promise() -> String:
	_ensure_streak()
	if not played_today():
		return ""
	var next_count: int = streak_count + 1
	if GameConfig.STREAK_MILESTONES.has(next_count):
		return tr("Yarın bir maçla %d günlük seriye ulaşırsın!") % next_count
	var next_idx: int = streak_count % GameConfig.STREAK_REWARDS.size()
	if GameConfig.STREAK_REWARDS[next_idx] > 0:
		return ""
	if _next_locked_skin().is_empty():
		return GameConfig.crumbs_text("Yarın bir maçla %d Kırıntı alabilirsin.", GameConfig.COSTUME_PART_KIRINTI)
	if costume_parts + 1 >= GameConfig.COSTUME_PARTS_PER_SKIN:
		return tr("Yarın bir maçla son kostüm parçanı alabilirsin!")
	return tr("Yarın bir maçla kostüm parçası kazanırsın.")


func can_claim_streak_reward() -> bool:
	_ensure_streak()
	return played_today() and streak_reward_date != _today_str()


## Takvim ödülü (20..80 Kırıntı, 7. gün kostüm parçası).
func claim_streak_reward() -> Dictionary:
	if not can_claim_streak_reward():
		return {}
	streak_reward_date = _today_str()
	_save_streak()
	var amount: int = GameConfig.STREAK_REWARDS[streak_calendar_index()]
	if amount <= 0:
		return _grant_reward("part", 1)
	return _grant_reward("kirinti", amount)


## Kutlanmamış seri eşiği (7/30/100), yoksa 0.
func pending_streak_milestone() -> int:
	_ensure_streak()
	var cur: int = get_streak()
	var found: int = 0
	for m: int in GameConfig.STREAK_MILESTONES:
		if cur >= m and streak_celebrated < m:
			found = m
	return found


func mark_streak_milestone(m: int) -> void:
	_ensure_streak()
	streak_celebrated = maxi(streak_celebrated, m)
	_save_streak()


## Ana menü rozeti: alınabilir ödül sayısı (görev + takvim + sürpriz).
func pending_reward_count() -> int:
	var n: int = 0
	for q: Dictionary in get_daily_quests():
		if not bool(q["claimed"]) and int(q["progress"]) >= int(q["goal"]):
			n += 1
	if can_claim_streak_reward():
		n += 1
	if all_quests_done() and not quest_surprise_claimed:
		n += 1
	return n


func has_unfinished_quests() -> bool:
	for q: Dictionary in get_daily_quests():
		if int(q["progress"]) < int(q["goal"]):
			return true
	return false


# ---------------------------------------------------------------------------
# Faz 11.5: Mahalle Albümü (yalnızca yerel insan oyuncu ilerletir; botlar ilerletmez)
# ---------------------------------------------------------------------------

## type_id -> korkutma sayısı
var album_counts: Dictionary = {}
## Alınmış tamamlama ödülleri: "bronz", "gumus", "altin"
var album_rewards: Array[String] = []
var _album_loaded: bool = false
var _album_dirty: bool = false


func _ensure_album() -> void:
	if _album_loaded:
		return
	_album_loaded = true
	var cfg: ConfigFile = _load_cfg()
	var c: Variant = cfg.get_value("album", "counts", {})
	album_counts.clear()
	if c is Dictionary:
		for k: Variant in (c as Dictionary).keys():
			var key: String = str(k)
			if str(GameConfig.get_person(key)["id"]) == key:
				album_counts[key] = maxi(int((c as Dictionary)[k]), 0)
	album_rewards.clear()
	var r: Variant = cfg.get_value("album", "rewards", [])
	if r is Array:
		for x: Variant in (r as Array):
			album_rewards.append(str(x))


func _save_album() -> void:
	var cfg: ConfigFile = _load_cfg()
	cfg.set_value("album", "counts", album_counts)
	cfg.set_value("album", "rewards", album_rewards)
	_save_cfg(cfg)
	_album_dirty = false


## Maç sonunda / yarıda bırakınca bekleyen albüm sayaçlarını yazar.
func album_flush() -> void:
	if _album_dirty:
		_save_album()


func album_count(type_id: String) -> int:
	_ensure_album()
	return int(album_counts.get(type_id, 0))


func album_tier(type_id: String) -> int:
	return GameConfig.album_tier_for(album_count(type_id))


## Tüm kartlar en az bu seviyede mi (1 Bronz, 2 Gümüş, 3 Altın)?
func album_all_at_least(tier: int) -> bool:
	for p: Dictionary in GameConfig.PEOPLE:
		if album_tier(str(p["id"])) < tier:
			return false
	return true


## Kaç kart açık (en az Bronz).
func album_open_count() -> int:
	var n: int = 0
	for p: Dictionary in GameConfig.PEOPLE:
		if album_tier(str(p["id"])) >= 1:
			n += 1
	return n


## Yakın kaçışla bir insan tipi korkutuldu. Dönüş: {new_card, tier_up, tier, rewards: [metin]}.
func album_record_scare(type_id: String) -> Dictionary:
	_ensure_album()
	var out: Dictionary = {"new_card": false, "tier_up": false, "tier": 0, "rewards": []}
	if str(GameConfig.get_person(type_id)["id"]) != type_id:
		return out
	var before: int = GameConfig.album_tier_for(int(album_counts.get(type_id, 0)))
	var cnt: int = int(album_counts.get(type_id, 0)) + 1
	album_counts[type_id] = cnt
	var after: int = GameConfig.album_tier_for(cnt)
	out["tier"] = after
	out["new_card"] = before == 0 and after >= 1
	out["tier_up"] = after > before and before >= 1
	if after != before:
		out["rewards"] = _album_check_rewards()
		_save_album()
	else:
		_album_dirty = true
	return out


## Tamamlama ödüllerini (bir kez) verir; verilenlerin metinlerini döner.
func _album_check_rewards() -> Array[String]:
	var msgs: Array[String] = []
	if not album_rewards.has("bronz") and album_all_at_least(1):
		album_rewards.append("bronz")
		add_kirinti(GameConfig.ALBUM_BRONZE_REWARD)
		msgs.append(GameConfig.crumbs_text("Albüm tamam (Bronz): +%d Kırıntı!", GameConfig.ALBUM_BRONZE_REWARD))
	if not album_rewards.has("gumus") and album_all_at_least(2):
		album_rewards.append("gumus")
		var key: String = _next_locked_skin()
		if key.is_empty():
			add_kirinti(GameConfig.ALBUM_SILVER_FALLBACK_KIRINTI)
			msgs.append(GameConfig.crumbs_text("Albüm Gümüş: dolap dolu, +%d Kırıntı!", GameConfig.ALBUM_SILVER_FALLBACK_KIRINTI))
		else:
			unlocked_skins.append(key)
			save_data()
			msgs.append("Albüm Gümüş: özel kostüm dolapta!")
	if not album_rewards.has("altin") and album_all_at_least(3):
		album_rewards.append("altin")
		msgs.append(tr("Albüm Altın: \"%s\" unvanı senin!") % GameConfig.title_text(GameConfig.ALBUM_GOLD_TITLE_ID))
	return msgs


## İsim etiketinin altında görünen unvan kimliği (yoksa boş).
func album_title_id() -> String:
	_ensure_album()
	return GameConfig.ALBUM_GOLD_TITLE_ID if album_rewards.has("altin") else ""


# --- Böcek gelişimi (böcek başına XP ve seviye) ---

## Son maçta seviye atlayan böcek: {char, level} (yoksa boş). Ölüm panelinde gösterilir.
var last_bug_level_up: Dictionary = {}
var _bug_xp: Dictionary = {}
var _bug_xp_loaded: bool = false


func _ensure_bug_xp() -> void:
	if _bug_xp_loaded:
		return
	_bug_xp_loaded = true
	var cfg: ConfigFile = _load_cfg()
	var d: Variant = cfg.get_value("bugs", "xp", {})
	_bug_xp = (d as Dictionary).duplicate() if d is Dictionary else {}


func bug_xp(cid: String) -> int:
	_ensure_bug_xp()
	return maxi(int(_bug_xp.get(cid, 0)), 0)


static func bug_level_for_xp(xp: int) -> int:
	var lv: int = 1
	while lv < GameConfig.BUG_MASTERY_XP.size() and xp >= GameConfig.BUG_MASTERY_XP[lv]:
		lv += 1
	return lv


func bug_level(cid: String) -> int:
	return bug_level_for_xp(bug_xp(cid))


## Böcek gelişimi avantajı bu maçta geçerli mi: tek oyunculu ve botlarla evet, arkadaşlarla (LAN/çevrimiçi) hayır.
func bug_mastery_active() -> bool:
	return not NetworkManager.is_multiplayer_match or NetworkManager.is_offline_bots


## Yerel oyuncunun yetenek bekleme süresi çarpanı (Sv. 1 = 1.0, Sv. 6 = 0.8).
func bug_cooldown_mult(cid: String) -> float:
	return 1.0 - GameConfig.BUG_MASTERY_CD_STEP * float(bug_level(cid) - 1)


## Bu seviyede biriken ve sonrakine gereken XP (en üstte 0/0).
func bug_progress(cid: String) -> Vector2i:
	var lv: int = bug_level(cid)
	if lv >= GameConfig.BUG_MASTERY_XP.size():
		return Vector2i(0, 0)
	var base: int = GameConfig.BUG_MASTERY_XP[lv - 1]
	return Vector2i(bug_xp(cid) - base, GameConfig.BUG_MASTERY_XP[lv] - base)


func add_bug_xp(cid: String, amount: int) -> void:
	last_bug_level_up = {}
	if amount <= 0 or not CharacterData.CHARACTERS.has(cid):
		return
	_ensure_bug_xp()
	var before: int = bug_level(cid)
	_bug_xp[cid] = bug_xp(cid) + amount
	var cfg: ConfigFile = _load_cfg()
	cfg.set_value("bugs", "xp", _bug_xp)
	_save_cfg(cfg)
	var after: int = bug_level(cid)
	if after > before:
		last_bug_level_up = {"char": cid, "level": after}
		if not grant_mastery_skins().is_empty():
			last_bug_level_up["skin"] = true


## Yetenekler ekranı / lobi için kısa açıklama.
func bug_mastery_text(cid: String) -> String:
	var lv: int = bug_level(cid)
	var pct: int = roundi((1.0 - bug_cooldown_mult(cid)) * 100.0)
	var txt: String = tr("Böcek Sv. %d") % lv
	if pct > 0:
		txt += " · " + (tr("yetenek %%%d hızlı dolar") % pct) + " " + tr("(arkadaş maçlarında herkes eşit)")
	var pr: Vector2i = bug_progress(cid)
	if pr.y > 0:
		txt += " · " + (tr("sonraki: %d/%d") % [pr.x, pr.y])
	return txt


# --- Hesap seviyesi (XP) ---
# Maç içindeki zorluk adımları "Aşama"dır; burası oyuncunun kalıcı "Seviye"si.

signal xp_changed(level: int, xp_in_level: int, xp_step: int)
signal level_up(new_level: int, rewards: Array)

var xp_total: int = 0
## Menüde gösterilecek, henüz kutlanmamış seviye atlamaları: {level, rewards}
var pending_level_ups: Array[Dictionary] = []
## Son maçta kazanılan XP (ölüm panelinde gösterilir)
var last_match_xp: int = 0
var _xp_loaded: bool = false


func _ensure_xp() -> void:
	if _xp_loaded:
		return
	_xp_loaded = true
	var cfg: ConfigFile = _load_cfg()
	xp_total = maxi(int(cfg.get_value("level", "xp", 0)), 0)


func _save_xp() -> void:
	var cfg: ConfigFile = _load_cfg()
	cfg.set_value("level", "xp", xp_total)
	_save_cfg(cfg)


## n. seviyeye ulaşmak için gereken toplam XP (Seviye 1 = 0).
static func xp_for_level(n: int) -> int:
	if n <= 1:
		return 0
	var k: int = n - 1
	return k * GameConfig.XP_STEP_BASE + GameConfig.XP_STEP_GROW * k * (k - 1) / 2


static func level_for_xp(xp: int) -> int:
	var lv: int = 1
	while lv < GameConfig.LEVEL_MAX and xp >= xp_for_level(lv + 1):
		lv += 1
	return lv


func account_level() -> int:
	_ensure_xp()
	return level_for_xp(xp_total)


## Bu seviyede biriken XP ve bir sonrakine gereken adım (en üst seviyede adım 0).
func level_progress() -> Vector2i:
	var lv: int = account_level()
	if lv >= GameConfig.LEVEL_MAX:
		return Vector2i(0, 0)
	var base: int = xp_for_level(lv)
	return Vector2i(xp_total - base, xp_for_level(lv + 1) - base)


func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	_ensure_xp()
	var before: int = level_for_xp(xp_total)
	xp_total += amount
	last_match_xp += amount
	var after: int = level_for_xp(xp_total)
	_save_xp()
	for lv: int in range(before + 1, after + 1):
		var rewards: Array = _grant_level_rewards(lv)
		pending_level_ups.append({"level": lv, "rewards": rewards})
		level_up.emit(lv, rewards)
	var pr: Vector2i = level_progress()
	xp_changed.emit(after, pr.x, pr.y)


## Seviye ödülü: Kırıntı + (bazı seviyelerde) çerçeve, kostüm ya da böcek. Ekranda gösterilecek satırları döner.
func _grant_level_rewards(lv: int) -> Array:
	var lines: Array = []
	var k: int = level_kirinti_reward(lv)
	add_kirinti(k)
	lines.append(GameConfig.crumbs_text("+%d Kırıntı", k))
	if GameConfig.LEVEL_FRAMES.has(lv):
		lines.append(tr("Profil çerçevesi: %s") % tr(str(GameConfig.LEVEL_FRAMES[lv])))
	if GameConfig.LEVEL_COSTUMES.has(lv):
		var key: String = _next_locked_skin()
		if not key.is_empty():
			unlocked_skins.append(key)
			save_data()
			lines.append(tr("Yeni kostüm dolapta!"))
	if GameConfig.LEVEL_CHAR_UNLOCKS.has(lv):
		var cid: String = str(GameConfig.LEVEL_CHAR_UNLOCKS[lv])
		if not unlocked_chars.has(cid):
			unlocked_chars.append(cid)
			save_data()
			lines.append(tr("%s artık senin!") % tr(str(CharacterData.get_character(cid).get("display_name", cid))))
	return lines


static func level_kirinti_reward(lv: int) -> int:
	return mini(GameConfig.LEVEL_KIRINTI_BASE + GameConfig.LEVEL_KIRINTI_GROW * (lv - 2), GameConfig.LEVEL_KIRINTI_MAX)


## Hesap seviyesine göre profil çerçevesi ("" = yok, "bronz", "gumus", "altin").
func profile_frame() -> String:
	var lv: int = account_level()
	var best: String = ""
	for f_lv: int in GameConfig.LEVEL_FRAMES.keys():
		if lv >= f_lv:
			best = str(GameConfig.LEVEL_FRAME_IDS[f_lv])
	return best


## Seviyeyle açılan böceğin açılacağı seviye (yoksa 0).
static func char_unlock_level(char_id: String) -> int:
	for lv: int in GameConfig.LEVEL_CHAR_UNLOCKS.keys():
		if str(GameConfig.LEVEL_CHAR_UNLOCKS[lv]) == char_id:
			return lv
	return 0


func pop_pending_level_ups() -> Array[Dictionary]:
	var out: Array[Dictionary] = pending_level_ups.duplicate()
	pending_level_ups.clear()
	return out



# --- 1.4.5: kişisel istatistik ve ustalık (save.cfg [stats], [mastery]) ---
# Maç sırasında dosyaya yazılmaz; koşu bitince tek seferde eklenir (oynanış akıcı kalsın).

var stats_close_total: int = 0
var stats_best_combo: int = 0
var stats_runs: int = 0
var mastery_done: int = 0
var _stats_loaded: bool = false


func _ensure_stats() -> void:
	if _stats_loaded:
		return
	_stats_loaded = true
	var cfg: ConfigFile = _load_cfg()
	stats_close_total = maxi(int(cfg.get_value("stats", "close_total", 0)), 0)
	stats_best_combo = maxi(int(cfg.get_value("stats", "best_combo", 0)), 0)
	stats_runs = maxi(int(cfg.get_value("stats", "runs", 0)), 0)
	mastery_done = maxi(int(cfg.get_value("mastery", "done", 0)), 0)


func _save_stats() -> void:
	var cfg: ConfigFile = _load_cfg()
	cfg.set_value("stats", "close_total", stats_close_total)
	cfg.set_value("stats", "best_combo", stats_best_combo)
	cfg.set_value("stats", "runs", stats_runs)
	cfg.set_value("mastery", "done", mastery_done)
	_save_cfg(cfg)


## Koşu sonu: yakın kaçış sayısı ve koşunun en iyi kıl payı serisi. En iyi seri yükseldiyse true.
func add_run_stats(closes: int, best_combo: int) -> bool:
	_ensure_stats()
	stats_close_total += maxi(closes, 0)
	stats_runs += 1
	var record: bool = best_combo > stats_best_combo
	stats_best_combo = maxi(stats_best_combo, best_combo)
	_save_stats()
	return record


## Mikro hedef tamamlandı: ustalık +1. Yeni unvan açıldıysa unvanı, yoksa "" döner.
func add_mastery_goal() -> String:
	_ensure_stats()
	var before: String = MicroGoals.title_for(mastery_done)
	mastery_done += 1
	_save_stats()
	var after: String = MicroGoals.title_for(mastery_done)
	return after if after != before else ""


func mastery_title() -> String:
	_ensure_stats()
	return MicroGoals.title_for(mastery_done)


func stats_close_total_value() -> int:
	_ensure_stats()
	return stats_close_total


func stats_best_combo_value() -> int:
	_ensure_stats()
	return stats_best_combo


func mastery_done_value() -> int:
	_ensure_stats()
	return mastery_done



# --- 1.4.5: Günün Mutfağı madalyaları (save.cfg [medals]) ---
# Bronz/gümüş/altın: o günkü koşuda kazanılan Kırıntı 15/30/50. Gün başına en iyisi saklanır.

const DAILY_MEDAL_KIRINTI: Array[int] = [15, 30, 50]
const DAILY_MEDAL_NAMES: Array[String] = ["Bronz", "Gümüş", "Altın"]


static func daily_medal_for(kirinti_earned: int) -> int:
	var tier: int = 0
	for i: int in range(DAILY_MEDAL_KIRINTI.size()):
		if kirinti_earned >= DAILY_MEDAL_KIRINTI[i]:
			tier = i + 1
	return tier


func daily_medal(date: String) -> int:
	var cfg: ConfigFile = _load_cfg()
	return int((cfg.get_value("medals", "days", {}) as Dictionary).get(date, 0))


## Günün madalyası yükseldiyse true (yalnız iyileşme yazılır; son 60 gün tutulur).
func record_daily_medal(date: String, tier: int) -> bool:
	if tier <= 0:
		return false
	var cfg: ConfigFile = _load_cfg()
	var days: Dictionary = (cfg.get_value("medals", "days", {}) as Dictionary).duplicate()
	if int(days.get(date, 0)) >= tier:
		return false
	days[date] = tier
	var keys: Array = days.keys()
	keys.sort()
	while keys.size() > 60:
		days.erase(keys.pop_front())
	var totals: Dictionary = (cfg.get_value("medals", "totals", {}) as Dictionary).duplicate()
	totals[str(tier)] = int(totals.get(str(tier), 0)) + 1
	cfg.set_value("medals", "days", days)
	cfg.set_value("medals", "totals", totals)
	_save_cfg(cfg)
	return true


## Toplam kazanılan madalya sayıları [bronz, gümüş, altın] (yükseltmeler ayrı sayılır).
func daily_medal_totals() -> Array[int]:
	var t: Dictionary = _load_cfg().get_value("medals", "totals", {}) as Dictionary
	return [int(t.get("1", 0)), int(t.get("2", 0)), int(t.get("3", 0))]


## Menü için: bugünkü madalya durumu satırı.
func daily_medal_line() -> String:
	var tier: int = daily_medal(_today_str())
	if tier >= DAILY_MEDAL_KIRINTI.size():
		return tr("Bugün: %s madalya!") % tr(DAILY_MEDAL_NAMES[tier - 1])
	var next_k: int = DAILY_MEDAL_KIRINTI[tier]
	var next_name: String = tr(DAILY_MEDAL_NAMES[tier])
	if tier == 0:
		return tr("Hedef: %d Kırıntı ile %s madalya") % [next_k, next_name]
	return (tr("Bugün: %s madalya") % tr(DAILY_MEDAL_NAMES[tier - 1])) + " · " + (tr("%s için %d Kırıntı") % [next_name, next_k])



# --- 1.4.5: Haftalık Boss Mutfağı rozet koleksiyonu (save.cfg [boss]) ---

## Haftanın rozeti ilk kez alındıysa true. {hafta: desen}
func record_boss_badge(week: String, pattern_id: String) -> bool:
	var cfg: ConfigFile = _load_cfg()
	var b: Dictionary = (cfg.get_value("boss", "badges", {}) as Dictionary).duplicate()
	if b.has(week):
		return false
	b[week] = pattern_id
	cfg.set_value("boss", "badges", b)
	_save_cfg(cfg)
	return true


func boss_badges() -> Dictionary:
	return (_load_cfg().get_value("boss", "badges", {}) as Dictionary).duplicate()


func has_boss_badge(week: String) -> bool:
	return boss_badges().has(week)



# --- 1.4.5: Wi-Fi / arkadaş rakip karnesi (save.cfg [rivals]) ---
# Bot maçları sayılmaz. Anahtar: rakibin Böcek Kimliği varsa o, yoksa adı ("n:<ad>").
# Kayıt: {name, w, l, streak (+ art arda galibiyet, - art arda yenilgi), best (en uzun galibiyet serisi), last}

const RIVALS_MAX: int = 40


static func rival_key(uid: String, rival_name: String) -> String:
	return uid if not uid.is_empty() else "n:" + rival_name.strip_edges().to_lower()


## Bir rakibe karşı sonuç (won: ondan önde bitirdin). Güncel kaydı döner.
func record_rival_result(key: String, rival_name: String, won: bool, now_unix: int = -1) -> Dictionary:
	var cfg: ConfigFile = _load_cfg()
	var all: Dictionary = (cfg.get_value("rivals", "book", {}) as Dictionary).duplicate(true)
	var r: Dictionary = (all.get(key, {}) as Dictionary).duplicate()
	r["name"] = rival_name
	r["w"] = int(r.get("w", 0))
	r["l"] = int(r.get("l", 0))
	var st: int = int(r.get("streak", 0))
	if won:
		r["w"] = int(r.get("w", 0)) + 1
		st = st + 1 if st > 0 else 1
	else:
		r["l"] = int(r.get("l", 0)) + 1
		st = st - 1 if st < 0 else -1
	r["streak"] = st
	r["best"] = maxi(int(r.get("best", 0)), st)
	r["last"] = now_unix if now_unix >= 0 else int(Time.get_unix_time_from_system())
	all[key] = r
	# En eski karşılaşmalar atılır
	while all.size() > RIVALS_MAX:
		var oldest: String = ""
		var oldest_t: int = 1 << 62
		for k: Variant in all.keys():
			var t: int = int((all[k] as Dictionary).get("last", 0))
			if t < oldest_t:
				oldest_t = t
				oldest = str(k)
		all.erase(oldest)
	cfg.set_value("rivals", "book", all)
	_save_cfg(cfg)
	return r


func rival_book() -> Dictionary:
	return (_load_cfg().get_value("rivals", "book", {}) as Dictionary).duplicate(true)


## Kısa karne satırı: "Ayşe: 3-1 · 2 maçtır yeniyorsun"
func rival_line(r: Dictionary) -> String:
	var line: String = tr("%s ile karne: %d-%d") % [str(r.get("name", "?")), int(r.get("w", 0)), int(r.get("l", 0))]
	var st: int = int(r.get("streak", 0))
	if st >= 2:
		line += " · " + (tr("%d maçtır sen kazanıyorsun") % st)
	elif st <= -2:
		line += " · " + (tr("%d maçtır o kazanıyor, rövanş!") % -st)
	return line
