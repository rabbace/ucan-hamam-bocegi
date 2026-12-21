class_name ChallengeCode
extends RefCounted

## 1.4.5 "Arkadaşına Meydan Oku": paylaşılabilir parkur kodu.
## Parkur tohumdan deterministik üretilir; kod tohumu, zorluğu ve ısınma uzunluğunu taşır,
## böylece başka cihazda ve başka zamanda birebir aynı parkur açılır. Sunucu gerekmez.
## Biçim: "XXXX-XXXX" (Crockford base32, 40 bit: 32 tohum + 3 zorluk + 1 ısınma + 4 sağlama).
## O/I/L harfleri 0/1 sayılır, küçük harf ve boşluk/tire önemsizdir.

const ALPHABET: String = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
const DIFFS: Array[String] = ["normal", "kolay", "zor", "kaos_ay", "kaos_hizli", "kaos_karanlik"]


static func encode(seed_val: int, difficulty: String = "normal", newcomer_warmup: bool = false) -> String:
	var d: int = maxi(DIFFS.find(difficulty), 0)
	var body: int = (seed_val & 0xFFFFFFFF) | (d << 32) | ((1 if newcomer_warmup else 0) << 35)
	var v: int = body | (_check(body) << 36)
	var out: String = ""
	for i: int in range(8):
		out = ALPHABET[v & 31] + out
		v >>= 5
	return out.substr(0, 4) + "-" + out.substr(4, 4)


## Çözer: {"seed", "difficulty", "newcomer"}; geçersizse {}.
## 1.4.6: Yapıştırılan uzun mesajdan (WhatsApp vb.) geçerli tek kodu ayıklar. Yoksa boş.
static func extract(text: String) -> String:
	var re: RegEx = RegEx.new()
	re.compile("(?i)\\b([A-Z0-9]{4})[- ]?([A-Z0-9]{4})\\b")
	for m: RegExMatch in re.search_all(text):
		var cand: String = (m.get_string(1) + "-" + m.get_string(2)).to_upper()
		if not decode(cand).is_empty():
			return cand
	return ""


static func decode(code: String) -> Dictionary:
	var clean: String = code.to_upper().replace("-", "").replace(" ", "").replace("O", "0").replace("I", "1").replace("L", "1")
	if clean.length() != 8:
		return {}
	var v: int = 0
	for ch: String in clean:
		var idx: int = ALPHABET.find(ch)
		if idx < 0:
			return {}
		v = (v << 5) | idx
	var body: int = v & 0xFFFFFFFFF
	if (v >> 36) & 0xF != _check(body):
		return {}
	var d: int = (body >> 32) & 7
	var seed_val: int = body & 0xFFFFFFFF
	if d >= DIFFS.size() or seed_val == 0:
		return {}
	return {"seed": seed_val, "difficulty": DIFFS[d], "newcomer": ((body >> 35) & 1) == 1}


static func _check(body: int) -> int:
	var h: int = 7
	for i: int in range(9):
		h = (h * 31 + ((body >> (i * 4)) & 0xF)) & 0xFFFF
	return (h ^ (h >> 4) ^ (h >> 8)) & 0xF
