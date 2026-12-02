class_name L10n
extends RefCounted

## Dil desteği (Türkçe kaynak, 12 çeviri dili). Çeviriler gettext PO dosyalarında:
## msgid = koddaki Türkçe metin, msgstr = o dildeki metin. Kaynak dil Türkçe olduğu için "tr" dosyası yok.
## Ayar settings.cfg [ui] language: "" = hiç seçilmedi (cihaz diline göre geçici) ya da TABLE'daki bir kod.
## Bir dilde eksik/boş girdi Türkçe yerine İngilizce görünür (apply → _install_en_fill).

const LANG_TR: String = "tr"
const LANG_EN: String = "en"
## Yazı sistemi: fontu seçer (AssetHelper). Baloo 2 Latin'i (ə ň ž ý ä ʻ dahil) kapsar,
## Kiril Nunito'dan, Arap harfleri Baloo Bhaijaan 2'den gelir.
const SCRIPT_LATIN: String = "latin"
const SCRIPT_CYRILLIC: String = "cyrillic"
const SCRIPT_ARABIC: String = "arabic"

## Tek dil tablosu (sıra = dil seçicideki sıra). name: kendi yazımıyla ad (çevrilmez);
## rtl: sağdan sola arayüz; title: logodaki oyun adı (PO'da "Uçan Hamam Böceği" yoksa kullanılır).
const TABLE: Array[Dictionary] = [
	{"code": "tr", "name": "Türkçe", "rtl": false, "script": SCRIPT_LATIN, "title": "Uçan Hamam Böceği"},
	{"code": "en", "name": "English", "rtl": false, "script": SCRIPT_LATIN, "title": "Flying Cockroach"},
	{"code": "az", "name": "Azərbaycanca", "rtl": false, "script": SCRIPT_LATIN, "title": "Uçan Tarakan"},
	{"code": "ar", "name": "العربية", "rtl": true, "script": SCRIPT_ARABIC, "title": "الصرصور الطائر"},
	{"code": "fa", "name": "فارسی", "rtl": true, "script": SCRIPT_ARABIC, "title": "سوسک پرنده"},
	{"code": "kk", "name": "Қазақша", "rtl": false, "script": SCRIPT_CYRILLIC, "title": "Ұшқыш тарақан"},
	{"code": "uz", "name": "Oʻzbekcha", "rtl": false, "script": SCRIPT_LATIN, "title": "Uchar suvarak"},
	{"code": "tk", "name": "Türkmençe", "rtl": false, "script": SCRIPT_LATIN, "title": "Uçýan tarakan"},
	{"code": "ky", "name": "Кыргызча", "rtl": false, "script": SCRIPT_CYRILLIC, "title": "Учкан таракан"},
	{"code": "ru", "name": "Русский", "rtl": false, "script": SCRIPT_CYRILLIC, "title": "Летающий таракан"},
	{"code": "de", "name": "Deutsch", "rtl": false, "script": SCRIPT_LATIN, "title": "Fliegende Kakerlake"},
	{"code": "es", "name": "Español", "rtl": false, "script": SCRIPT_LATIN, "title": "Cucaracha voladora"},
	{"code": "pt", "name": "Português", "rtl": false, "script": SCRIPT_LATIN, "title": "Barata voadora"},
]
## Logodaki oyun adının çeviri anahtarı
const TITLE_KEY: String = "Uçan Hamam Böceği"
## Çeviri dosyası adları: res://translations/<önek>_<kod>.po (Türkçe hariç her dil için ikisi de)
const PO_PREFIXES: Array[String] = ["ui", "data"]

static var _en_fill: Translation = null


## Tablodaki tüm dil kodları (sıralı).
static func codes() -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in TABLE:
		out.append(str(row["code"]))
	return out


static func has_language(code: String) -> bool:
	return not _row(code).is_empty()


static func _row(code: String) -> Dictionary:
	for row: Dictionary in TABLE:
		if str(row["code"]) == code:
			return row
	return {}


## Proje ayarına kayıtlı olması gereken PO dosyaları (Türkçe kaynak olduğu için onun dosyası yok).
static func po_files() -> Array[String]:
	var out: Array[String] = []
	for code: String in codes():
		if code != LANG_TR:
			for prefix: String in PO_PREFIXES:
				out.append(po_path(prefix, code))
	return out


static func po_path(prefix: String, code: String) -> String:
	return "res://translations/%s_%s.po" % [prefix, code]


## Statik bağlamda (tr() yok) çeviri.
static func t(text: String) -> String:
	return String(TranslationServer.translate(text))


## Cihaz diline göre önerilen dil.
static func device_language() -> String:
	return suggested_for(OS.get_locale_language())


## Cihaz dili tabloda varsa o; yoksa İngilizce.
static func suggested_for(os_lang: String) -> String:
	var l: String = os_lang.to_lower().get_slice("_", 0).get_slice("-", 0)
	return l if has_language(l) else LANG_EN


## Kayıtlı seçim boşsa cihaz dili. Geçersiz değer de cihaz diline düşer.
static func resolve(saved: String) -> String:
	return saved if has_language(saved) else device_language()


static func apply(lang: String) -> void:
	var code: String = lang if has_language(lang) else LANG_TR
	TranslationServer.set_locale(code)
	_install_en_fill(code)
	AssetHelper.on_language_changed()


static func current() -> String:
	var l: String = TranslationServer.get_locale().get_slice("_", 0)
	return l if has_language(l) else LANG_TR


static func is_english() -> bool:
	return current() == LANG_EN


static func display_name(lang: String) -> String:
	return str(_row(lang).get("name", lang))


static func is_rtl(lang: String) -> bool:
	return bool(_row(lang).get("rtl", false))


static func current_is_rtl() -> bool:
	return is_rtl(current())


## Sağdan sola (ar, fa): kök arayüz yönü project.godot'ta LTR'ye sabit
## (internationalization/rendering/root_node_layout_direction=1). Godot RTL'de Control konumunu sağ
## kenardan ölçer; konumu/boyutu kodla verilen menü, HUD, tur balonu ve oyun alanı böylece her dilde
## aynı yerde kalır. Kap tabanlı alt ağaçlar (pencereler, sekme sayfaları, üst çubuk, alt gezinme,
## tur balonunun içi) bununla dilin yönüne geçer: sıra aynalanır, yazılar sağa yaslanır.
static func follow_locale_direction(c: Control) -> void:
	c.layout_direction = Control.LAYOUT_DIRECTION_APPLICATION_LOCALE


static func script_of(lang: String) -> String:
	return str(_row(lang).get("script", SCRIPT_LATIN))


## Logodaki oyun adı: PO'da çevirisi varsa o, yoksa tablodaki ad.
static func game_title(lang: String = "") -> String:
	var code: String = current() if lang.is_empty() else lang
	if code == current() and code != LANG_TR:
		var got: String = t(TITLE_KEY)
		if got != TITLE_KEY and not got.strip_edges().is_empty():
			return got
	return str(_row(code).get("title", TITLE_KEY))


## Godot tek fallback dili destekler (proje ayarında "tr"). Türkçe ve İngilizce dışındaki dillerde
## eksik ya da boş girdiler Türkçe görünmesin diye o dilin kodlu ek çevirisi kurulur: yalnız o dilde
## olmayan msgid'ler İngilizce metinle. TranslationServer bir çeviride bulamayınca aynı dildeki
## diğerine bakar, bu yüzden dilin kendi çevirisi her zaman önce gelir.
static func _install_en_fill(code: String) -> void:
	if _en_fill != null:
		TranslationServer.remove_translation(_en_fill)
		_en_fill = null
	if code == LANG_TR or code == LANG_EN:
		return
	var have: Dictionary = {}
	for prefix: String in PO_PREFIXES:
		var own: Translation = _load_po(po_path(prefix, code))
		if own == null:
			continue
		for id: String in own.get_message_list():
			if not String(own.get_message(id)).strip_edges().is_empty():
				have[id] = true
	var fill: Translation = Translation.new()
	fill.locale = code
	var n: int = 0
	for prefix: String in PO_PREFIXES:
		var en: Translation = _load_po(po_path(prefix, LANG_EN))
		if en == null:
			continue
		for id: String in en.get_message_list():
			# Logodaki ad İngilizceye düşmez; dilin kendi adı tablodan gelir (game_title)
			if id.is_empty() or have.has(id) or id == TITLE_KEY:
				continue
			var parts: PackedStringArray = id.split(char(4))
			if parts.size() == 2:
				fill.add_message(parts[1], en.get_message(parts[1], parts[0]), parts[0])
			else:
				fill.add_message(id, en.get_message(id))
			n += 1
	if n > 0:
		_en_fill = fill
		TranslationServer.add_translation(fill)


static func _load_po(path: String) -> Translation:
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Translation


## Dolgu çevirisindeki girdi sayısı (CI ve tanı için; 0 = dilin tüm girdileri var).
static func en_fill_count() -> int:
	return 0 if _en_fill == null else _en_fill.get_message_list().size()
