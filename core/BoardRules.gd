class_name BoardRules
extends RefCounted

## 1.4.9: Ortak sıralamanın saf kuralları (ağ yok, kayıt yok): hangi koşu sayılır, puan tutarlı mı,
## hazır kelimelerden takma ad ve sunucudaki kaydın biçimi.
## Sınırlar server/firestore.rules içindekilerle AYNI olmalı (CI ikisini karşılaştırır).

## Takma ad = unvan + ad + üç rakam (ör. "Kaptan Kanat 482"). Sunucuya yalnız sıra numaraları gider,
## her oyuncu kendi dilinde görür. Listeye yalnız SONA ekle: sıra değişirse herkesin adı değişir.
const NAME_TITLES: Array[String] = [
	"Turbo", "Mega", "Süper", "Ninja", "Kaptan", "Profesör", "Doktor", "Pilot", "Şef", "Roket", "Baron", "Efsane",
]
const NAME_NOUNS: Array[String] = [
	"Kanat", "Anten", "Terlik", "Kırıntı", "Bıyık", "Fırtına", "Şimşek", "Simit",
	"Zeytin", "Ceviz", "Limon", "Turşu", "Börek", "Çaydanlık", "Karpuz", "Bulut",
]
const NAME_NUM_MIN: int = 100
const NAME_NUM_MAX: int = 999

const TOP_LIMIT: int = 50
## Kendi sıran bu sayıya kadar tam yazılır, fazlası "1000+" görünür (sayım tek okuma sayılır)
const RANK_COUNT_LIMIT: int = 1000

## Bir terlik çifti en fazla 8 puan: ekmekli yakın geçiş (4) x Misafir Var (2)
const MAX_POINTS_PER_PAIR: int = 8
const MAX_PAIRS: int = 5000
const MAX_SECONDS: int = 7200
## En yüksek hız 520 px/sn, çift aralığı 420 px: saniyede 1,24 çift; pay ile 1,25 + 3
const PAIRS_PER_100_SEC: int = 125
const PAIRS_SLACK: int = 3


## Koşu ortak sıralamaya girer mi? Boş dönerse girer; dolu dönerse nedeni (CI ve hata ayıklama için).
static func ineligible_reason(run: Dictionary) -> String:
	if bool(run.get("multiplayer", false)) or bool(run.get("bots", false)):
		return "coklu"
	if str(run.get("difficulty", "")) != GameConfig.DIFFICULTY_NORMAL:
		return "zorluk"
	if bool(run.get("daily", false)) or not str(run.get("boss", "")).is_empty() or not str(run.get("kaos", "")).is_empty():
		return "mod"
	if bool(run.get("challenge", false)):
		return "kod"
	if bool(run.get("assist", false)):
		return "yardimci"
	if bool(run.get("resumed", false)):
		return "devam"
	if int(run.get("revives", 0)) > 0:
		return "dirilme"
	if int(run.get("warmup", GameConfig.WARMUP_PAIR_COUNT)) != GameConfig.WARMUP_PAIR_COUNT:
		return "isinma"
	return ""


## Puan, geçilen çift ve süreyle tutarlı mı (sunucudaki kuralın aynısı)?
static func plausible(score: int, pairs: int, seconds: int) -> bool:
	if score < 1 or pairs < 1 or seconds < 1 or pairs > MAX_PAIRS or seconds > MAX_SECONDS:
		return false
	if score < pairs or score > pairs * MAX_POINTS_PER_PAIR:
		return false
	return pairs * 100 <= seconds * PAIRS_PER_100_SEC + PAIRS_SLACK * 100


static func random_name_ids(rng: RandomNumberGenerator) -> Vector3i:
	return Vector3i(
		rng.randi_range(0, NAME_TITLES.size() - 1),
		rng.randi_range(0, NAME_NOUNS.size() - 1),
		rng.randi_range(NAME_NUM_MIN, NAME_NUM_MAX)
	)


static func name_ids_ok(ids: Vector3i) -> bool:
	return ids.x >= 0 and ids.x < NAME_TITLES.size() and ids.y >= 0 and ids.y < NAME_NOUNS.size() \
		and ids.z >= NAME_NUM_MIN and ids.z <= NAME_NUM_MAX


## Oyuncunun kendi dilinde ad. Yeni sürümün eklediği (bu sürümün bilmediği) kelimede genel ad.
static func display_name(ids: Vector3i) -> String:
	if not name_ids_ok(ids):
		return "%s %d" % [L10n.t("Böcek"), clampi(ids.z, 0, NAME_NUM_MAX)]
	return "%s %s %d" % [L10n.t(NAME_TITLES[ids.x]), L10n.t(NAME_NOUNS[ids.y]), ids.z]


## Firestore REST alanları. z (gönderme zamanı) sunucuda yazılır, burada yok.
static func encode_fields(score: int, pairs: int, seconds: int, ids: Vector3i, char_id: String) -> Dictionary:
	return {
		"s": {"integerValue": str(score)},
		"p": {"integerValue": str(pairs)},
		"t": {"integerValue": str(seconds)},
		"a": {"integerValue": str(ids.x)},
		"b": {"integerValue": str(ids.y)},
		"n": {"integerValue": str(ids.z)},
		"c": {"stringValue": char_id},
	}


## Sunucu belgesi -> {uid, score, ids, char, at}. Bozuk belge {} döner.
static func parse_doc(doc: Variant) -> Dictionary:
	if not doc is Dictionary:
		return {}
	var f: Variant = (doc as Dictionary).get("fields", null)
	if not f is Dictionary:
		return {}
	var score: int = _int_field(f as Dictionary, "s")
	if score < 1:
		return {}
	var c: Variant = (f as Dictionary).get("c", {})
	var z: Variant = (f as Dictionary).get("z", {})
	return {
		"uid": str((doc as Dictionary).get("name", "")).get_file(),
		"score": score,
		"ids": Vector3i(_int_field(f as Dictionary, "a"), _int_field(f as Dictionary, "b"), _int_field(f as Dictionary, "n")),
		"char": str((c as Dictionary).get("stringValue", "")) if c is Dictionary else "",
		"at": str((z as Dictionary).get("timestampValue", "")) if z is Dictionary else "",
	}


static func _int_field(f: Dictionary, key: String) -> int:
	var v: Variant = f.get(key, {})
	return int(str((v as Dictionary).get("integerValue", "-1"))) if v is Dictionary else -1


## Puana göre sıralar; eşitlikte önce ulaşan üstte durur ama ikisi aynı sırayı alır (1, 2, 2, 4).
static func ranked(rows: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = rows.duplicate()
	out.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		if int(x["score"]) != int(y["score"]):
			return int(x["score"]) > int(y["score"])
		return str(x["at"]) < str(y["at"])
	)
	for i: int in range(out.size()):
		var same: bool = i > 0 and int(out[i]["score"]) == int(out[i - 1]["score"])
		out[i]["rank"] = int(out[i - 1]["rank"]) if same else i + 1
	return out


static func rank_text(rank: int) -> String:
	return "%d+" % RANK_COUNT_LIMIT if rank > RANK_COUNT_LIMIT else str(rank)
