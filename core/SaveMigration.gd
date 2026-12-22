class_name SaveMigration
extends RefCounted

## Kalıcı kayıtların sürümü ve göçü (1.4.5).
## Oyun ilerlemesi iki dosyada durur:
##  - user://save.cfg (şifreli): Kırıntı, böcekler, kostümler, görevler, seri, albüm, hesap XP'si, böcek gelişimi
##  - user://settings.cfg (düz): ayarlar ve rekorlar ([records])
##  - user://istatistik.cfg (düz): kişisel sayaçlar
## Her dosyaya [meta] version yazılır. Açılışta (Boot) bir kez göç çalışır; değişiklik varsa
## önce eski dosyanın yedeği alınır (…_yedek_v<N>.cfg). Göç hiçbir zaman değer silmez,
## yalnız eksik/yanlış türdeki alanları düzeltir ve eski anahtarları yenisine taşır.
## Kural: kayıt biçimini değiştiren her güncellemede CURRENT artırılır ve _step_<n> eklenir.

const CURRENT: int = 2
const META: String = "meta"
const BASE_CHARS: Array[String] = ["klasik", "diva", "duktur", "halaybasi"]


## Kayıttaki sürüm (alan yoksa 0 = 1.4.4 ve öncesi).
static func version_of(cfg: ConfigFile) -> int:
	return int(cfg.get_value(META, "version", 0))


## save.cfg içeriğini yerinde günceller. Değiştiyse true.
static func migrate_save(cfg: ConfigFile) -> bool:
	var v: int = version_of(cfg)
	if v >= CURRENT:
		return false
	if v < 1:
		_save_step_1(cfg)
	if v < 2:
		_save_step_2(cfg)
	cfg.set_value(META, "version", CURRENT)
	cfg.set_value(META, "from_version", v)
	return true


## settings.cfg içeriğini yerinde günceller. Değiştiyse true.
static func migrate_settings(cfg: ConfigFile) -> bool:
	var v: int = version_of(cfg)
	if v >= CURRENT:
		return false
	if v < 1:
		# Rekorlar her zaman tam sayı; eski sürümlerde ondalık/metin yazılmış olabilir
		if cfg.has_section("records"):
			for k: String in cfg.get_section_keys("records"):
				cfg.set_value("records", k, maxi(int(cfg.get_value("records", k, 0)), 0))
		# Çok eski "game/best_score" anahtarı rekora taşınır (büyük olan kalır)
		if cfg.has_section_key("game", "best_score"):
			var old_best: int = int(cfg.get_value("game", "best_score", 0))
			cfg.set_value("records", "best_score", maxi(old_best, int(cfg.get_value("records", "best_score", 0))))
	cfg.set_value(META, "version", CURRENT)
	return true


## 0 → 1: 1.4.4 ve öncesi kayıt (sürüm alanı yok). Türleri düzeltir, hiçbir şeyi silmez.
static func _save_step_1(cfg: ConfigFile) -> void:
	if cfg.has_section("eco"):
		cfg.set_value("eco", "kirinti", maxi(int(cfg.get_value("eco", "kirinti", 0)), 0))
		var uc: Array[String] = _string_array(cfg.get_value("eco", "unlocked_chars", []))
		for c: String in BASE_CHARS:
			if not uc.has(c):
				uc.append(c)
		cfg.set_value("eco", "unlocked_chars", uc)
		cfg.set_value("eco", "unlocked_skins", _string_array(cfg.get_value("eco", "unlocked_skins", [])))
		var sel: Variant = cfg.get_value("eco", "selected_skins", {})
		cfg.set_value("eco", "selected_skins", sel if sel is Dictionary else {})
	if cfg.has_section("streak"):
		var cnt: int = maxi(int(cfg.get_value("streak", "count", 0)), 0)
		cfg.set_value("streak", "count", cnt)
		cfg.set_value("streak", "best", maxi(int(cfg.get_value("streak", "best", cnt)), cnt))
	if cfg.has_section("level"):
		cfg.set_value("level", "xp", maxi(int(cfg.get_value("level", "xp", 0)), 0))
	if cfg.has_section("bugs"):
		var bx: Variant = cfg.get_value("bugs", "xp", {})
		var clean: Dictionary = {}
		if bx is Dictionary:
			for k: Variant in (bx as Dictionary).keys():
				clean[str(k)] = maxi(int((bx as Dictionary)[k]), 0)
		cfg.set_value("bugs", "xp", clean)


## 1 → 2 (1.4.5): yeni bölümler (meydan okuma, mikro hedef, boss rozetleri, rakip karnesi, madalyalar)
## boş başlar; eski "bugs/xp" anahtarı olmayan kayıtta böcek gelişimi 0'dan başlar.
static func _save_step_2(cfg: ConfigFile) -> void:
	if not cfg.has_section_key("bugs", "xp") and cfg.has_section("eco"):
		cfg.set_value("bugs", "xp", {})


static func _string_array(v: Variant) -> Array[String]:
	var out: Array[String] = []
	if v is Array:
		for x: Variant in (v as Array):
			var s: String = str(x)
			if not s.is_empty() and not out.has(s):
				out.append(s)
	return out


## Şifreli kayıt okunamıyorsa (bozuk) üzerine yazılmadan önce kenara alınır; ilerleme kaybolmasın.
static func backup_unreadable(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var dst: String = path.get_basename() + "_bozuk_%d.cfg" % int(Time.get_unix_time_from_system())
	DirAccess.copy_absolute(path, dst)


static func _backup(path: String, from_v: int) -> void:
	if FileAccess.file_exists(path):
		DirAccess.copy_absolute(path, path.get_basename() + "_yedek_v%d.cfg" % from_v)


## Şifreli save dosyasını açar, gerekirse göç eder ve yazar. Döner: göçten önceki sürüm (-1 = dosya yok).
static func run_save_file(path: String, pass_phrase: String) -> int:
	if not FileAccess.file_exists(path):
		return -1
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load_encrypted_pass(path, pass_phrase) != OK:
		cfg = ConfigFile.new()
		if cfg.load(path) != OK:
			backup_unreadable(path)
			return -1
	var before: int = version_of(cfg)
	if migrate_save(cfg):
		_backup(path, before)
		SafeSave.save(cfg, path, pass_phrase)
	return before


static func run_plain_file(path: String) -> int:
	if not FileAccess.file_exists(path):
		return -1
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(path) != OK:
		return -1
	var before: int = version_of(cfg)
	if migrate_settings(cfg):
		_backup(path, before)
		SafeSave.save(cfg, path)
	return before


## Açılışta (Boot) bir kez: tüm kalıcı dosyalar güncel sürüme.
static func run_startup() -> void:
	# 1.4.8: önce yarım/bozuk dosya yedekten döner, sağlam dosyanın yedeği yenilenir
	SafeSave.protect(GameConfig.SAVE_PATH, GameConfig.SAVE_PASS)
	SafeSave.protect(GameConfig.SETTINGS_PATH)
	SafeSave.protect(LocalStats.PATH)
	SafeSave.protect(GameConfig.ACCOUNT_PATH, GameConfig.ACCOUNT_SAVE_PASS)
	run_save_file(GameConfig.SAVE_PATH, GameConfig.SAVE_PASS)
	run_plain_file(GameConfig.SETTINGS_PATH)
	run_plain_file(LocalStats.PATH)
