class_name L10n
extends RefCounted

## Dil desteği (Türkçe kaynak, İngilizce çeviri). Çeviriler gettext PO dosyalarında:
## msgid = koddaki Türkçe metin, msgstr = İngilizce. Kaynak dil Türkçe olduğu için "tr" dosyası yok.
## Ayar settings.cfg [ui] language: "" = hiç seçilmedi (cihaz diline göre geçici), "tr", "en".

const LANG_TR: String = "tr"
const LANG_EN: String = "en"
const LANGUAGES: Array[String] = [LANG_TR, LANG_EN]
## Dil adları her dilde kendi yazımıyla görünür (çevrilmez)
const LANGUAGE_NAMES: Dictionary = {LANG_TR: "Türkçe", LANG_EN: "English"}
## Türkçeye düşen cihaz dilleri (Azerice konuşan için Türkçe daha anlaşılır)
const TURKISH_DEVICE_LANGS: Array[String] = ["tr", "az"]
const PO_FILES: Array[String] = ["res://translations/ui_en.po", "res://translations/data_en.po"]


## Statik bağlamda (tr() yok) çeviri.
static func t(text: String) -> String:
	return String(TranslationServer.translate(text))


## Cihaz diline göre önerilen dil.
static func device_language() -> String:
	return suggested_for(OS.get_locale_language())


static func suggested_for(os_lang: String) -> String:
	return LANG_TR if TURKISH_DEVICE_LANGS.has(os_lang.to_lower()) else LANG_EN


## Kayıtlı seçim boşsa cihaz dili. Geçersiz değer de cihaz diline düşer.
static func resolve(saved: String) -> String:
	return saved if LANGUAGES.has(saved) else device_language()


static func apply(lang: String) -> void:
	TranslationServer.set_locale(lang if LANGUAGES.has(lang) else LANG_TR)


static func current() -> String:
	return LANG_EN if TranslationServer.get_locale().begins_with(LANG_EN) else LANG_TR


static func is_english() -> bool:
	return current() == LANG_EN


static func display_name(lang: String) -> String:
	return str(LANGUAGE_NAMES.get(lang, lang))


## Sıradaki dil (Ayarlar'daki satır için).
static func next_language(lang: String) -> String:
	var i: int = LANGUAGES.find(lang)
	return LANGUAGES[(i + 1) % LANGUAGES.size()]
