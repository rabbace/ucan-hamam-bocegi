extends PanelContainer

## Karakter seçim ve lobi gösterim kartı.

signal card_selected(char_id: String)

## Kompakt (menü şeridi) kart boyutu
const COMPACT_SIZE: Vector2 = Vector2(150.0, 172.0)
const COMPACT_ICON: Vector2 = Vector2(88.0, 88.0)
## Dokunma ile kaydırmayı ayırmak için en fazla parmak kayması (px)
const TAP_SLOP_PX: float = 18.0
## Lobi satırı (brief) yüksekliği ve ikonu
const BRIEF_HEIGHT: float = 84.0
const BRIEF_ICON: Vector2 = Vector2(64.0, 64.0)

var char_id: String = "klasik"
var _is_selected: bool = false
var _compact_mode: bool = false
var _stamp_layer: Control = null
var _stamp_label: Label = null
var _press_pos: Vector2 = Vector2.ZERO
var _pressing: bool = false

@onready var icon_rect: TextureRect = $HBox/IconRect
@onready var name_label: Label = $HBox/InfoBox/NameLabel
@onready var desc_label: Label = $HBox/InfoBox/DescLabel


func _ready() -> void:
	# PASS: kaydırılabilir şeritte sürükleme üst ScrollContainer'a da ulaşsın
	mouse_filter = Control.MOUSE_FILTER_PASS
	gui_input.connect(_on_gui_input)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Sağdan sola dilde ikon sağda, yazılar sağa yaslı (damga katmanı serbest konumlu, etkilenmez)
	L10n.follow_locale_direction($HBox as Control)
	_ensure_stamp()
	_apply_style()


## 1.4.5: böceğe özel gelişim seviyesi rozeti (Böcek Sv. 1-6). Oyuncu seviyesinden ayrı ve
## her böcekte farklıdır; kilitli böcekte gösterilmez.
func _refresh_bug_badge(show: bool) -> void:
	_ensure_stamp()
	var badge: Label = _bug_badge()
	if badge == null:
		badge = Label.new()
		badge.name = "BugLevelBadge"
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		ComicUiHelper.style_label(badge, GameConfig.FS_TINY, Color.WHITE, true)
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = Color("#6B4F8C")
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 7.0
		sb.content_margin_right = 7.0
		badge.add_theme_stylebox_override("normal", sb)
		_stamp_layer.add_child(badge)
	var lv: int = Monetization.bug_level(char_id)
	badge.text = tr("Böcek Sv. %d") % lv
	badge.tooltip_text = Monetization.bug_mastery_text(char_id)
	badge.visible = show
	if not show:
		# Kilitli böcek: seviye yerine fiyat; portre soluk
		badge.text = ShopModal.price_text(int(CharacterData.get_character(char_id).get("price", 0)))
		badge.tooltip_text = ""
		badge.visible = true
		var lock_sb: StyleBoxFlat = badge.get_theme_stylebox("normal") as StyleBoxFlat
		lock_sb.bg_color = Color("#8A6A3E")
		icon_rect.modulate.a = 0.45
		name_label.modulate.a = 0.8
	_place_bug_badge()


func _bug_badge() -> Label:
	var holder: Node = get_node_or_null("CompactVBox")
	if holder != null and holder.get_node_or_null("BugLevelBadge") != null:
		return holder.get_node("BugLevelBadge") as Label
	return null if _stamp_layer == null else _stamp_layer.get_node_or_null("BugLevelBadge") as Label


## Kompakt kartta (Böcekler sayfası) rozet portre ile ad arasında kendi satırındadır: karakterin
## yüzünü ve SEÇİLİ damgasını kapatmaz. Geniş kartta sağ üst köşede durur.
func _place_bug_badge() -> void:
	var badge: Label = _bug_badge()
	if badge == null:
		return
	var vbox: VBoxContainer = get_node_or_null("CompactVBox") as VBoxContainer
	if _compact_mode and vbox != null:
		if badge.get_parent() != vbox:
			badge.reparent(vbox, false)
		vbox.move_child(badge, icon_rect.get_index() + 1)
		badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		badge.position = Vector2.ZERO
		return
	badge.reset_size()
	badge.position = Vector2(maxf(size.x - badge.size.x - 6.0, 0.0), 4.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and not _compact_mode:
		_place_bug_badge()


func _ensure_stamp() -> void:
	if _stamp_label != null:
		return
	# Damga, kap yerleşiminden etkilenmeyen ayrı bir katmanda serbest konumlanır
	_stamp_layer = Control.new()
	_stamp_layer.name = "StampLayer"
	_stamp_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stamp_layer)

	_stamp_label = Label.new()
	_stamp_label.name = "WantedStamp"
	_stamp_label.text = "SEÇİLİ!"
	_stamp_label.visible = false
	_stamp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ComicUiHelper.style_label(_stamp_label, GameConfig.FS_TINY, Color("#C93B32"), true)
	# Lastik damga görünümü: krem zemin + renkli çerçeve, her kart renginde okunur
	var stamp_sb: StyleBoxFlat = StyleBoxFlat.new()
	stamp_sb.bg_color = Color(1.0, 0.98, 0.94, 0.92)
	stamp_sb.set_border_width_all(2)
	stamp_sb.set_corner_radius_all(6)
	stamp_sb.content_margin_left = 6.0
	stamp_sb.content_margin_right = 6.0
	stamp_sb.content_margin_top = 0.0
	stamp_sb.content_margin_bottom = 0.0
	_stamp_label.add_theme_stylebox_override("normal", stamp_sb)
	_stamp_label.rotation = deg_to_rad(-10.0)
	_stamp_label.position = Vector2(-6.0, -4.0)
	_stamp_layer.add_child(_stamp_label)


func set_compact_wanted(enabled: bool) -> void:
	_compact_mode = enabled
	if _compact_mode and get_node_or_null("CompactVBox") == null:
		custom_minimum_size = COMPACT_SIZE
		var hbox: HBoxContainer = $HBox as HBoxContainer
		var compact_vbox: VBoxContainer = VBoxContainer.new()
		compact_vbox.name = "CompactVBox"
		compact_vbox.alignment = BoxContainer.ALIGNMENT_END
		compact_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		compact_vbox.add_theme_constant_override("separation", 2)
		add_child(compact_vbox)
		move_child(compact_vbox, 0)
		icon_rect.reparent(compact_vbox)
		icon_rect.custom_minimum_size = COMPACT_ICON
		icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_rect.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
		name_label.reparent(compact_vbox)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		name_label.custom_minimum_size = Vector2(0.0, 52.0)
		hbox.visible = false
		desc_label.visible = false
		_place_bug_badge()
	_apply_style()


## Kostüm rengini portreye uygular ("" = varsayılan).
func set_skin(skin_key: String) -> void:
	CharacterData.apply_skin(icon_rect, skin_key)


## Kartı verilen karakter verisiyle doldurur. brief: lobi satırı (yetenek metni yok, küçük ikon).
func setup(p_char_id: String, extra_line: String = "", brief: bool = false) -> void:
	char_id = p_char_id
	var data: Dictionary = CharacterData.get_character(char_id)
	icon_rect.texture = CharacterData.portrait_texture(char_id)
	name_label.text = str(data["display_name"])
	if brief:
		custom_minimum_size = Vector2(0.0, BRIEF_HEIGHT)
		icon_rect.custom_minimum_size = BRIEF_ICON
		desc_label.text = tr(extra_line)
		_apply_style()
		return

	var desc: String = tr(str(data["ability_name"])) + ": " + tr(str(data["ability_text"]))
	var passive: String = tr(str(data["passive_text"]))
	if not passive.is_empty():
		desc = passive + "\n" + desc
	if not extra_line.is_empty():
		desc += "\n" + tr(extra_line)
	desc_label.text = desc
	_refresh_bug_badge(Monetization.is_char_unlocked(char_id))
	_apply_style()


## Kartın seçili görünümünü günceller.
func set_selected(selected: bool) -> void:
	_is_selected = selected
	_apply_style()


func _on_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if mb.pressed:
		_pressing = true
		_press_pos = mb.global_position
		return
	# Bırakınca seç: parmak kaydıysa bu bir kaydırmadır, seçim yapma
	if _pressing and mb.global_position.distance_to(_press_pos) <= TAP_SLOP_PX:
		var idx: int = (Time.get_ticks_msec() % 3) + 1
		AudioManager.play_character_voice(char_id, "dokun_%d" % idx)
		_pop()
		card_selected.emit(char_id)
		accept_event()
	_pressing = false


func _pop() -> void:
	pivot_offset = size * 0.5
	var tw: Tween = create_tween()
	tw.tween_property(self, "scale", Vector2(1.06, 1.06), 0.08)
	tw.tween_property(self, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK)


func _apply_style() -> void:
	if name_label == null:
		return
	ComicUiHelper.style_label(name_label, GameConfig.FS_SMALL if _compact_mode else GameConfig.FS_BODY, GameConfig.COLOR_DARK_TEXT, false)
	if _compact_mode:
		# Dar kartta uzun ad (Vortänzer-Käfer) sözcük ortasından bölünmesin: küçülür, en çok üç satır
		ComicUiHelper.fit_text(name_label, GameConfig.FS_SMALL, 3, GameConfig.FS_BASE_TINY)
	ComicUiHelper.style_label(desc_label, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN, false)

	var bg: Color = Color("#C4E2BA") if _is_selected else GameConfig.COLOR_CREAM
	ComicUiHelper.style_bitten_panel(self, bg, char_id.hash() % 97 + 40, GameConfig.SP_S)
	if _stamp_label != null:
		_stamp_label.text = "SEÇİLİ!"
		var stamp_col: Color = Color("#2B7A3D")
		_stamp_label.add_theme_color_override("font_color", stamp_col)
		var sb: StyleBoxFlat = _stamp_label.get_theme_stylebox("normal") as StyleBoxFlat
		if sb != null:
			sb.border_color = stamp_col
		# 1.4.8: damga yalnız seçili böcekte ("ARANIYOR" sahip olunanı kilitli sandırıyordu)
		_stamp_label.visible = _is_selected
