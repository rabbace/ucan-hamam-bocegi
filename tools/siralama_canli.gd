extends Node

## 1.4.9: Gerçek Firebase'de kısa deneme (.github/workflows/siralama-canli.yml). 2 puanlık tek kayıt açar ve siler.

var _bad: int = 0


func _ready() -> void:
	_run.call_deferred()


func _ok(cond: bool, what: String) -> void:
	print(("  tamam  " if cond else "  HATA   ") + what)
	if not cond:
		_bad += 1


func _settle() -> void:
	for i: int in range(1200):
		if not Siralama._flushing:
			return
		await get_tree().create_timer(0.05).timeout


func _run() -> void:
	var b0: Dictionary = await Siralama.load_board(true)
	_ok(bool(b0["ok"]), "tablo okunur")
	print("  kayıt sayısı: ", (b0["rows"] as Array).size())
	Siralama.join(Vector3i(0, 0, 100))
	await _settle()
	Siralama.note_run({"difficulty": "normal", "warmup": GameConfig.WARMUP_PAIR_COUNT, "score": 2, "pairs": 2, "seconds": 10.0, "char": "plaza"})
	await _settle()
	_ok(int(Siralama.sent.get("s", 0)) == 2, "puan gider")
	var b1: Dictionary = await Siralama.load_board(true)
	_ok(int(b1["rank"]) >= 1, "sıram okunur: %d" % int(b1["rank"]))
	_ok((b1["rows"] as Array).size() >= mini(50, (b0["rows"] as Array).size() + 1), "tabloda görünür")
	_ok(await Siralama.leave(), "ayrılınca kayıt ve kimlik silinir")
	var b2: Dictionary = await Siralama.load_board(true)
	_ok((b2["rows"] as Array).size() == (b0["rows"] as Array).size(), "tablo eski hâline döner")
	print("CANLI SONUÇ: %d hata" % _bad)
	get_tree().quit(1 if _bad > 0 else 0)
