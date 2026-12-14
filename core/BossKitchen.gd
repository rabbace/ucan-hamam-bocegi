class_name BossKitchen
extends RefCounted

## 1.4.5 Haftalık Boss Mutfağı: her hafta herkes için aynı, özel terlik desenli tek başına parkur.
## Terlik aralıkları haftanın desenini (dalga / zikzak / merdiven) izler; desen yine de
## tırmanma/düşme sınırlarının içinde kalır (ObstacleTimeline kırpar), yani her aralık geçilebilir.
## TARGET_PAIRS çift geçilince haftanın koleksiyon rozeti kazanılır (save.cfg [boss]).

const TARGET_PAIRS: int = 40
const REWARD_KIRINTI: int = 25
const PATTERNS: Array[Dictionary] = [
	{"id": "dalga", "name": "Dalga Deseni", "badge": "Dalgalı Terlik Rozeti"},
	{"id": "zikzak", "name": "Zikzak Deseni", "badge": "Zikzak Terlik Rozeti"},
	{"id": "merdiven", "name": "Merdiven Deseni", "badge": "Merdiven Terlik Rozeti"},
]
## Terliklere desen rengi (soft pembe-mor, el yapımı palete uygun)
const TINT: Color = Color(1.0, 0.88, 0.93)


## ISO hafta kimliği "2026-H51" (pazartesi başlar). unix verilmezse şimdi.
static func week_id(unix: int = -1) -> String:
	var t: int = unix if unix >= 0 else int(Time.get_unix_time_from_system())
	var d: Dictionary = Time.get_datetime_dict_from_unix_time(t)
	var wd: int = (int(d["weekday"]) + 6) % 7 # pazartesi = 0
	# Haftanın perşembesi ISO yılını ve haftasını belirler
	var thu: Dictionary = Time.get_datetime_dict_from_unix_time(t + (3 - wd) * 86400)
	var jan1: int = int(Time.get_unix_time_from_datetime_dict({"year": int(thu["year"]), "month": 1, "day": 1, "hour": 0, "minute": 0, "second": 0}))
	var thu_unix: int = int(Time.get_unix_time_from_datetime_dict({"year": int(thu["year"]), "month": int(thu["month"]), "day": int(thu["day"]), "hour": 0, "minute": 0, "second": 0}))
	var week: int = int((thu_unix - jan1) / 86400) / 7 + 1
	return "%04d-H%02d" % [int(thu["year"]), week]


static func seed_for(week: String) -> int:
	return maxi(absi(("boss-" + week).hash()), 1)


static func pattern_for(week: String) -> Dictionary:
	return PATTERNS[posmod(week.hash(), PATTERNS.size())]


## Desenin istediği aralık merkezi (min_y..max_y arasında, idx = çift sırası).
static func desired_y(pattern_id: String, idx: int, min_y: float, max_y: float) -> float:
	var mid: float = (min_y + max_y) * 0.5
	var half: float = (max_y - min_y) * 0.5 * 0.85
	match pattern_id:
		"dalga":
			return mid + half * sin(float(idx) * 0.55)
		"zikzak":
			return mid + half * (1.0 if idx % 2 == 0 else -1.0)
		"merdiven":
			var step: int = (idx / 3) % 4
			return mid + half * (1.0 - 0.66 * float(step))
	return mid
