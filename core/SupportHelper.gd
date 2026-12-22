class_name SupportHelper
extends RefCounted

## Destek: geri bildirim e-postası, mağazada değerlendirme ve "Oyunu sevdin mi?" kartının
## ne zaman çıkacağı. Durum settings.cfg [support] bölümünde tutulur.

const CFG_SECTION: String = "support"


## Oyun sürümü: proje ayarı varsa o, yoksa GameConfig yedeği.
static func game_version() -> String:
	var v: String = str(ProjectSettings.get_setting("application/config/version", ""))
	return v if not v.is_empty() else GameConfig.GAME_VERSION_FALLBACK


## E-posta gövdesi: cihaz bilgisi + oyuncunun dolduracağı boş satırlar.
static func feedback_body() -> String:
	var lines: PackedStringArray = PackedStringArray([
		L10n.t("Ne oldu?"),
		"",
		"",
		L10n.t("Ne bekliyordun?"),
		"",
		"",
		"-----",
		L10n.t("Sürüm: %s") % game_version(),
		L10n.t("Cihaz: %s") % OS.get_model_name(),
		L10n.t("Sistem: %s %s") % [OS.get_name(), OS.get_version()],
		L10n.t("Dil: %s") % OS.get_locale(),
		LocalStats.summary_line(),
	])
	return "\n".join(lines)


static func feedback_mailto() -> String:
	return "mailto:%s?subject=%s&body=%s" % [
		GameConfig.FEEDBACK_EMAIL,
		L10n.t(GameConfig.FEEDBACK_SUBJECT).uri_encode(),
		feedback_body().uri_encode(),
	]


## E-posta uygulamasında taslak açar. Açılamazsa false.
static func open_feedback_email() -> bool:
	return OS.shell_open(feedback_mailto()) == OK


## Mağazadaki oyun sayfası (Android: Play, iOS: App Store; ayrıntı Platform.gd).
static func open_store_page() -> bool:
	return Platform.open_store_page()


## Değerlendirme açılabilir mi? (iOS'ta App Store kimliği girilmeden hayır)
static func can_rate() -> bool:
	return not Platform.is_ios() or not GameConfig.IOS_APP_ID.is_empty()


## Tekli maçta rekor kırılınca çağrılır; kart bir sonraki ana menüde değerlendirilir.
static func note_new_record() -> void:
	_set_value("record_pending", true)


## Ana menüye dönüşte: kart şimdi gösterilmeli mi? (rekor bekleniyor + maç sayısı + sınırlar)
static func should_show_rate_prompt(total_matches: int) -> bool:
	if not can_rate():
		return false
	var cfg: ConfigFile = _load()
	if not bool(cfg.get_value(CFG_SECTION, "record_pending", false)):
		return false
	if bool(cfg.get_value(CFG_SECTION, "rate_done", false)):
		return false
	var shows: int = int(cfg.get_value(CFG_SECTION, "rate_shows", 0))
	if shows >= GameConfig.RATE_PROMPT_MAX_SHOWS:
		return false
	if total_matches < GameConfig.RATE_PROMPT_MIN_MATCHES:
		return false
	var last_at: int = int(cfg.get_value(CFG_SECTION, "rate_last_match", -GameConfig.RATE_PROMPT_REPEAT_GAP))
	return total_matches - last_at >= GameConfig.RATE_PROMPT_REPEAT_GAP


## Kart gösterildi: sayaç artar, bekleyen rekor bayrağı silinir.
static func mark_rate_prompt_shown(total_matches: int) -> void:
	var cfg: ConfigFile = _load()
	cfg.set_value(CFG_SECTION, "rate_shows", int(cfg.get_value(CFG_SECTION, "rate_shows", 0)) + 1)
	cfg.set_value(CFG_SECTION, "rate_last_match", total_matches)
	cfg.set_value(CFG_SECTION, "record_pending", false)
	SafeSave.save(cfg, GameConfig.SETTINGS_PATH)


## Oyuncu "Evet" ya da "Pek değil" dedi: kart bir daha çıkmaz.
static func mark_rate_done() -> void:
	_set_value("rate_done", true)


## Rekor bayrağını temizler (kart koşulları tutmadıysa bayrak sonraki rekoru beklesin).
static func clear_record_pending() -> void:
	var cfg: ConfigFile = _load()
	if bool(cfg.get_value(CFG_SECTION, "record_pending", false)):
		cfg.set_value(CFG_SECTION, "record_pending", false)
		SafeSave.save(cfg, GameConfig.SETTINGS_PATH)


static func _load() -> ConfigFile:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(GameConfig.SETTINGS_PATH)
	return cfg


static func _set_value(key: String, value: Variant) -> void:
	var cfg: ConfigFile = _load()
	cfg.set_value(CFG_SECTION, key, value)
	SafeSave.save(cfg, GameConfig.SETTINGS_PATH)
