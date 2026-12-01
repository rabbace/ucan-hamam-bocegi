class_name LanguagePicker
extends RefCounted

## İlk açılışta dil seçimi: iki büyük düğme (Türkçe / English), cihaz diline uyan önde ve yeşil.
## Yazılar iki dilde birden ve çevrilmeden görünür. Android Geri tuşu kapatmasın diye kök adı "Modal" ile başlamaz.

const ROOT_NAME: String = "LanguagePicker"


## Pencereyi açar; seçim kaydedilir, sonra on_done(dil) çağrılır.
static func open(parent: Node, on_done: Callable) -> Control:
	var m: Dictionary = ComicUiHelper.build_modal(parent, "Dil seç · Choose language", GameConfig.COLOR_CREAM, 0.0, false)
	var root: Control = m["root"] as Control
	root.name = ROOT_NAME
	root.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	var body: VBoxContainer = m["body"] as VBoxContainer

	var hint: Label = Label.new()
	hint.text = "Sonra Ayarlar'dan değiştirebilirsin.\nYou can change it later in Settings."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(hint, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN)
	body.add_child(hint)

	var suggested: String = L10n.device_language()
	var order: Array[String] = [suggested]
	for lang: String in L10n.LANGUAGES:
		if lang != suggested:
			order.append(lang)
	var footer: VBoxContainer = m["footer"] as VBoxContainer
	for lang: String in order:
		var btn: Button = Button.new()
		btn.name = "Lang_" + lang
		btn.text = L10n.display_name(lang)
		btn.custom_minimum_size = Vector2(0.0, 84.0 if lang == suggested else 72.0)
		var col: Color = GameConfig.COLOR_GREEN_GO if lang == suggested else GameConfig.COLOR_PEACH
		var fs: int = GameConfig.FS_H2 if lang == suggested else GameConfig.FS_BUTTON
		ComicUiHelper.style_bitten_button(btn, col, AssetHelper.get_title_font() if lang == suggested else AssetHelper.get_ui_font(), fs)
		btn.pressed.connect(func() -> void:
			if root.has_meta("chosen"):
				return
			root.set_meta("chosen", true)
			AudioManager.set_language(lang)
			ComicUiHelper.close_modal(root)
			if on_done.is_valid():
				on_done.call(lang)
		)
		footer.add_child(btn)
	return root
