class_name RunResume
extends RefCounted

## 1.4.5 "Kaldığın yerden devam": tek oyunculu koşunun hafif durumu.
## Parkur tohumdan deterministik üretildiği için engellerin kendisi değil, tohum + süre saklanır;
## devamda aynı tohumla parkur yeniden üretilir ve kalınan saniyeye atlanır.
## Dosya: user://devam.dat (store_var sözlüğü). Ölünce, yeni koşuya başlayınca ya da menüye
## bilerek dönünce silinir. Çok oyunculu ve Botlarla maçta hiç yazılmaz.

const PATH: String = "user://devam.dat"
const FORMAT: int = 1
## Bu kadar saniyeden kısa koşu kaydedilmez (geri sayım/ilk engel)
const MIN_TIME_SEC: float = 4.0
## Devamdan sonra dokunulmazlık
const PROTECT_SEC: float = 3.0
## Devam edilen noktanın önünde boş bırakılan mesafe (piksel)
const CLEAR_AHEAD_PX: float = 260.0
## Bu kadar gün eski kayıt teklif edilmez
const MAX_AGE_SEC: int = 7 * 24 * 3600

## Menüden "Devam et" seçilince GameWorld bunu okur (bir kez).
static var pending: Dictionary = {}


static func save(d: Dictionary) -> void:
	var data: Dictionary = d.duplicate(true)
	data["format"] = FORMAT
	data["saved_at"] = int(Time.get_unix_time_from_system())
	data["app"] = str(ProjectSettings.get_setting("application/config/version", ""))
	var f: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_var(data)
	f.close()


static func clear() -> void:
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)


## Geçerli kayıt varsa sözlük, yoksa {}.
static func load_saved(now_unix: int = -1) -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var f: FileAccess = FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return {}
	var v: Variant = f.get_var(false)
	f.close()
	if not (v is Dictionary):
		return {}
	var d: Dictionary = v as Dictionary
	if not is_valid(d, now_unix):
		return {}
	return d


static func is_valid(d: Dictionary, now_unix: int = -1) -> bool:
	if int(d.get("format", 0)) != FORMAT or int(d.get("seed", 0)) == 0:
		return false
	if float(d.get("time", 0.0)) < MIN_TIME_SEC:
		return false
	if not CharacterData.CHARACTERS.has(str(d.get("char", ""))):
		return false
	var now: int = now_unix if now_unix >= 0 else int(Time.get_unix_time_from_system())
	if now - int(d.get("saved_at", 0)) > MAX_AGE_SEC:
		return false
	# Günün Mutfağı yalnız aynı gün devam eder (ertesi gün parkur değişir)
	if bool(d.get("daily", false)) and str(d.get("date", "")) != Time.get_date_string_from_system():
		return false
	return true


static func has_saved() -> bool:
	return not load_saved().is_empty()
