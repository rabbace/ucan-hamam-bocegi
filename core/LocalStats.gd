class_name LocalStats
extends RefCounted

## Cihazda kalan basit sayaçlar (sunucu ve SDK yok, hiçbir yere kendiliğinden gönderilmez).
## Oyuncu geri bildirim e-postası yazarsa gövdenin sonuna tek satır özet eklenir.
## Dosya ayrı: user://istatistik.cfg — bozulursa ya da silinirse oyun etkilenmez.

const PATH: String = "user://istatistik.cfg"
const SECTION: String = "stats"


## Uygulama açıldı: açılış sayısı, ilk gün ve oynanan farklı gün sayısı.
static func note_open() -> void:
	var cfg: ConfigFile = _load()
	var today: String = Time.get_date_string_from_system()
	if str(cfg.get_value(SECTION, "first_day", "")).is_empty():
		cfg.set_value(SECTION, "first_day", today)
	if str(cfg.get_value(SECTION, "last_day", "")) != today:
		cfg.set_value(SECTION, "last_day", today)
		cfg.set_value(SECTION, "days", int(cfg.get_value(SECTION, "days", 0)) + 1)
	cfg.set_value(SECTION, "opens", int(cfg.get_value(SECTION, "opens", 0)) + 1)
	SafeSave.save(cfg, PATH)


## Sayaç artır (ör. "retry", "unlock", "tut_flap").
static func bump(key: String, amount: int = 1) -> void:
	if amount == 0:
		return
	var cfg: ConfigFile = _load()
	cfg.set_value(SECTION, key, int(cfg.get_value(SECTION, key, 0)) + amount)
	SafeSave.save(cfg, PATH)


## Tek başına maç bitti: maç sayısı, skor toplamı ve ilk gün maç sayısı.
static func note_solo_match(score: int) -> void:
	var cfg: ConfigFile = _load()
	cfg.set_value(SECTION, "solo", int(cfg.get_value(SECTION, "solo", 0)) + 1)
	cfg.set_value(SECTION, "score_sum", int(cfg.get_value(SECTION, "score_sum", 0)) + maxi(score, 0))
	if str(cfg.get_value(SECTION, "first_day", "")) == Time.get_date_string_from_system():
		cfg.set_value(SECTION, "solo_day1", int(cfg.get_value(SECTION, "solo_day1", 0)) + 1)
	SafeSave.save(cfg, PATH)


static func get_value(key: String) -> Variant:
	return _load().get_value(SECTION, key, 0)


## Geri bildirim e-postası için tek satır (çevrilmez, teknik özet).
static func summary_line() -> String:
	var cfg: ConfigFile = _load()
	var solo: int = int(cfg.get_value(SECTION, "solo", 0))
	var avg: float = float(cfg.get_value(SECTION, "score_sum", 0)) / float(maxi(solo, 1))
	return "stats: gun=%d acilis=%d solo=%d ilkgun=%d ort=%.1f tekrar=%d coklu=%d kazanilan=%d harcanan=%d acilan=%d egitim=%d/%d" % [
		int(cfg.get_value(SECTION, "days", 0)),
		int(cfg.get_value(SECTION, "opens", 0)),
		solo,
		int(cfg.get_value(SECTION, "solo_day1", 0)),
		avg,
		int(cfg.get_value(SECTION, "retry", 0)),
		int(cfg.get_value(SECTION, "mp", 0)),
		int(cfg.get_value(SECTION, "kirinti_in", 0)),
		int(cfg.get_value(SECTION, "kirinti_out", 0)),
		int(cfg.get_value(SECTION, "unlock", 0)),
		int(cfg.get_value(SECTION, "tut_flap", 0)),
		int(cfg.get_value(SECTION, "tut_skip", 0)),
	]


static func _load() -> ConfigFile:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(PATH)
	return cfg
