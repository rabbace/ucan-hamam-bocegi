class_name LanguagePicker
extends RefCounted

## Dil seçimi (ilk açılış ve Ayarlar): L10n.TABLE'daki tüm diller, her biri kendi adıyla ve kendi
## fontuyla. Cihaz diline uyan en üstte, geniş ve yeşil; diğerleri iki sütunlu ızgarada (kayar).
## Yazılar çevrilmez. İlk açılışta Android Geri tuşu kapatmasın diye kök adı "Modal" ile başlamaz;
## Ayarlar'dan açılınca kapatılabilir ("ModalLanguage").

const ROOT_NAME: String = "LanguagePicker"
const ROOT_NAME_SETTINGS: String = "ModalLanguage"
const GRID_COLUMNS: int = 2
const SUGGESTED_H: float = 84.0
const CELL_H: float = 68.0


## Pencereyi açar; seçim kaydedilir, sonra on_done(dil) çağrılır.
## from_settings: kapatılabilir, şu anki dil altın renkle işaretli; aynı dil seçilirse yalnız kapanır.
static func open(parent: Node, on_done: Callable, from_settings: bool = false) -> Control:
	var m: Dictionary = ComicUiHelper.build_modal(parent, "Dil · Language", GameConfig.COLOR_CREAM, 0.0, from_settings)
	var root: Control = m["root"] as Control
	root.name = ROOT_NAME_SETTINGS if from_settings else ROOT_NAME
	root.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var body: VBoxContainer = m["body"] as VBoxContainer

	if not from_settings:
		var hint: Label = Label.new()
		hint.text = "Sonra Ayarlar'dan değiştirebilirsin.\nYou can change it later in Settings."
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ComicUiHelper.style_label(hint, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN)
		body.add_child(hint)

	var suggested: String = L10n.device_language()
	var current: String = L10n.current()
	var pick: Callable = func(lang: String) -> void:
		if root.has_meta("chosen"):
			return
		root.set_meta("chosen", true)
		if lang != current or not from_settings:
			AudioManager.set_language(lang)
		ComicUiHelper.close_modal(root)
		if on_done.is_valid():
			on_done.call(lang)

	body.add_child(_lang_button(suggested, true, from_settings and suggested == current, pick))

	var grid: GridContainer = GridContainer.new()
	grid.name = "LanguageGrid"
	grid.columns = GRID_COLUMNS
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", GameConfig.SP_S)
	grid.add_theme_constant_override("v_separation", GameConfig.SP_S)
	for lang: String in L10n.codes():
		if lang != suggested:
			grid.add_child(_lang_button(lang, false, from_settings and lang == current, pick))
	body.add_child(grid)
	return root


static func _lang_button(lang: String, big: bool, is_current: bool, pick: Callable) -> Button:
	var btn: Button = Button.new()
	btn.name = "Lang_" + lang
	btn.text = L10n.display_name(lang)
	btn.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.clip_text = true
	btn.custom_minimum_size = Vector2(0.0, SUGGESTED_H if big else CELL_H)
	# Ad, dilin kendi yönünde ve kendi fontuyla (Arapça/Farsça Baloo Bhaijaan 2)
	btn.text_direction = Control.TEXT_DIRECTION_RTL if L10n.is_rtl(lang) else Control.TEXT_DIRECTION_LTR
	var col: Color = GameConfig.COLOR_GREEN_GO if big else (GameConfig.COLOR_GOLD if is_current else GameConfig.COLOR_PEACH)
	var fs: int = GameConfig.FS_H2 if big else GameConfig.FS_BUTTON
	ComicUiHelper.style_bitten_button(btn, col, AssetHelper.font_for_language(lang, big), fs)
	btn.pressed.connect(func() -> void: pick.call(lang))
	return btn
