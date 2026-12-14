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
	_install_rtl_hook()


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


## --- Sağdan sola yazı hizası (ar, fa) ---
## Kök yön LTR olduğu için elle konumlanan alanlardaki yazılar (HUD, ölüm paneli, balonlar, menü
## ana sayfası) sola yaslı kalıyordu. Konumlara dokunmadan yalnız yazı hizası çevrilir: Label,
## RichTextLabel, Button ve LineEdit'te sola hiza sağa, Button'da sol ikon sağa; Arap harfi içeren
## yazının paragraf yönü sağdan sola. Ortalı yazılar değişmez. Zaten dilin yönündeki kaplarda
## (is_layout_rtl) Godot hizayı kendisi aynaladığı için dokunulmaz. Sahneye eklenen her yazı
## denetimine kendiliğinden uygulanır (SceneTree.node_added); dil değişince geri alınır.
const RTL_FLIP_META: StringName = &"l10n_rtl_flip"
const RTL_ICON_META: StringName = &"l10n_rtl_icon"
const RTL_DIR_META: StringName = &"l10n_rtl_dir"
## Bu metaya sahip denetim çevrilmez (ör. harf testi, sayı alanı): keep_ltr()
const RTL_KEEP_META: StringName = &"l10n_keep_ltr"
const RTL_WATCH_META: StringName = &"l10n_rtl_watch"

static var _rtl_now: bool = false
static var _hooked: bool = false


## Denetim sağdan sola hizadan muaf (soldan sağa kalır).
static func keep_ltr(c: Control) -> void:
	c.set_meta(RTL_KEEP_META, true)
	align_label(c)


## Tek bir yazı denetimini etkin dilin yönüne göre hizalar (geri alınabilir, tekrar çağrılabilir).
static func align_label(c: Control) -> void:
	if c == null or not is_instance_valid(c):
		return
	if not (c is Label or c is RichTextLabel or c is Button or c is LineEdit):
		return
	var want: bool = _rtl_now and c.is_inside_tree() and not c.is_layout_rtl() and not c.has_meta(RTL_KEEP_META)
	var align_prop: String = "alignment" if (c is Button or c is LineEdit) else "horizontal_alignment"
	var cur: int = int(c.get(align_prop))
	if want:
		if cur == HORIZONTAL_ALIGNMENT_LEFT:
			c.set(align_prop, HORIZONTAL_ALIGNMENT_RIGHT)
			c.set_meta(RTL_FLIP_META, true)
		if c is Button and (c as Button).icon_alignment == HORIZONTAL_ALIGNMENT_LEFT and (c as Button).icon != null:
			(c as Button).icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			c.set_meta(RTL_ICON_META, true)
	else:
		if c.has_meta(RTL_FLIP_META):
			if cur == HORIZONTAL_ALIGNMENT_RIGHT:
				c.set(align_prop, HORIZONTAL_ALIGNMENT_LEFT)
			c.remove_meta(RTL_FLIP_META)
		if c.has_meta(RTL_ICON_META):
			if (c as Button).icon_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
				(c as Button).icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			c.remove_meta(RTL_ICON_META)
	# Paragraf yönü kap yönünden bağımsız: sağdan sola kapta da "Aykut (الصرصور)" sağdan başlamalı
	_apply_paragraph_direction(c, _rtl_now and c.is_inside_tree() and not c.has_meta(RTL_KEEP_META))


## Arap harfi içeren yazı sağdan sola paragraf: "Aykut (الصرصور)" sağdan başlar. Yalnız Latin/sayı
## içeren yazı (oyuncu adı, "2 / 8", skor) kendi yönünde (AUTO) kalır, sayılar ters dönmez.
static func _apply_paragraph_direction(c: Control, want: bool) -> void:
	if c is Button or c is LineEdit:
		return
	var td: int = int(c.get("text_direction"))
	if want and td == Control.TEXT_DIRECTION_AUTO and has_arabic(_shown_text(c)):
		c.set("text_direction", Control.TEXT_DIRECTION_RTL)
		c.set_meta(RTL_DIR_META, true)
	elif c.has_meta(RTL_DIR_META) and (not want or not has_arabic(_shown_text(c))):
		if td == Control.TEXT_DIRECTION_RTL:
			c.set("text_direction", Control.TEXT_DIRECTION_AUTO)
		c.remove_meta(RTL_DIR_META)


static func _shown_text(c: Control) -> String:
	if c is RichTextLabel:
		return (c as RichTextLabel).get_parsed_text()
	return c.atr(str(c.get("text")))


## Metinde Arap yazısı harfi var mı (Arapça, Farsça).
static func has_arabic(s: String) -> bool:
	for i: int in s.length():
		var u: int = s.unicode_at(i)
		if (u >= 0x0600 and u <= 0x06FF) or (u >= 0x0750 and u <= 0x077F) or (u >= 0xFB50 and u <= 0xFDFF) or (u >= 0xFE70 and u <= 0xFEFF):
			return true
	return false


## Alt ağaçtaki tüm yazı denetimlerini hizalar.
static func apply_rtl_tree(n: Node) -> void:
	if n == null:
		return
	if n is Control:
		_watch(n as Control)
		align_label(n as Control)
	for ch: Node in n.get_children(true):
		apply_rtl_tree(ch)


## Dil uygulanınca: kanca bir kez kurulur, ağaçtaki mevcut yazılar yeni dile göre hizalanır.
static func _install_rtl_hook() -> void:
	_rtl_now = current_is_rtl()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	if not _hooked:
		tree.node_added.connect(_on_node_added)
		_hooked = true
	if tree.root != null:
		apply_rtl_tree(tree.root)


static func _on_node_added(n: Node) -> void:
	if not _rtl_now:
		return
	if n is Label or n is RichTextLabel or n is Button or n is LineEdit:
		_watch(n as Control)
		# Hiza çoğu yerde add_child'dan sonra verilir: kare sonunda uygula
		_align_by_id.call_deferred(n.get_instance_id())


## Yazı ya da hiza sonradan değişirse (kod LEFT verir, metin değişir) çizimde yeniden denetlenir.
static func _watch(c: Control) -> void:
	if c.has_meta(RTL_WATCH_META) or not (c is Label or c is RichTextLabel or c is Button or c is LineEdit):
		return
	c.set_meta(RTL_WATCH_META, true)
	c.draw.connect(_on_watched_draw.bind(c.get_instance_id()))


static func _on_watched_draw(id: int) -> void:
	var c: Control = instance_from_id(id) as Control
	if c == null:
		return
	if _rtl_now or c.has_meta(RTL_FLIP_META) or c.has_meta(RTL_ICON_META) or c.has_meta(RTL_DIR_META):
		# Çizim sırasındaki değişiklik yeniden çizim istemez: kare sonunda uygula
		_align_by_id.call_deferred(id)


static func _align_by_id(id: int) -> void:
	var c: Control = instance_from_id(id) as Control
	if c != null:
		align_label(c)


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


## 1.4.5: mağazadaki tam ad. App Store'da (tek, Türkçe kayıt) ve Türkçede her zaman
## "Uçan Hamam Böceği: Terlik Kaç"; Google Play'in yerel dillerdeki kaydı o dilin adını taşır.
const STORE_TITLE: String = "Uçan Hamam Böceği: Terlik Kaç"


static func store_title(ios: bool = false, lang: String = "") -> String:
	var code: String = current() if lang.is_empty() else lang
	if ios or code == LANG_TR:
		return STORE_TITLE
	return game_title(code)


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
