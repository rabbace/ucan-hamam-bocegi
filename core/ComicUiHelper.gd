class_name ComicUiHelper
extends RefCounted

## Hızlı, önbellekli, ısırılmış ve çizgi-roman konturlu UI stil yardımcısı.

const INK_COLOR: Color = Color("#24160E")

static var _tex_normal: Texture2D = null
static var _tex_pressed: Texture2D = null
static var _tex_panel: ImageTexture = null


## Düğmenin en küçük boyutunu GameConfig.TOUCH_MIN_SIZE'a çıkarır (iOS 44 pt / Android ~48 dp yönergesi).
static func enforce_touch_size(btn: Control) -> void:
	if btn == null or not is_instance_valid(btn):
		return
	var m: float = GameConfig.TOUCH_MIN_SIZE
	btn.custom_minimum_size = Vector2(maxf(btn.custom_minimum_size.x, m), maxf(btn.custom_minimum_size.y, m))


static func style_bitten_button(btn: Button, bg: Color, font: Font, font_size: int = 24, _seed_val: int = 1) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	btn.add_theme_font_override("font", font)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", INK_COLOR)
	btn.add_theme_color_override("font_hover_color", INK_COLOR)
	btn.add_theme_color_override("font_pressed_color", INK_COLOR)
	btn.add_theme_color_override("font_hover_pressed_color", INK_COLOR)
	btn.add_theme_color_override("font_focus_color", INK_COLOR)
	btn.add_theme_color_override("font_disabled_color", Color(0.42, 0.38, 0.35, 0.75))
	btn.add_theme_color_override("font_outline_color", Color(1.0, 0.97, 0.90, 0.55))
	btn.add_theme_constant_override("outline_size", 2)

	var normal: StyleBoxTexture = make_bitten_stylebox(bg, 18, 14, false)
	var hover: StyleBoxTexture = make_bitten_stylebox(bg.lightened(0.06), 18, 14, false)
	var pressed: StyleBoxTexture = make_bitten_stylebox(bg.darkened(0.08), 18, 14, true)
	var disabled_sb: StyleBoxTexture = make_bitten_stylebox(Color(0.80, 0.77, 0.74, 0.88), 18, 14, false)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("hover_pressed", pressed)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_stylebox_override("disabled", disabled_sb)
	# En küçük dokunma alanı: boyut çoğu zaman bu çağrıdan sonra verildiği için ağaca girince uygulanır
	if btn.is_node_ready():
		enforce_touch_size(btn)
	elif not btn.ready.is_connected(enforce_touch_size.bind(btn)):
		btn.ready.connect(enforce_touch_size.bind(btn), CONNECT_ONE_SHOT)


static func style_bitten_panel(panel: PanelContainer, bg: Color, _seed_val: int = 17, pad: int = 24) -> void:
	var sb: StyleBoxTexture = make_panel_stylebox(bg)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad + 4
	panel.add_theme_stylebox_override("panel", sb)


static func make_bitten_stylebox(
	bg: Color,
	margin_x: int,
	margin_y: int,
	is_pressed: bool
) -> StyleBoxTexture:
	_ensure_master_textures()
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = _tex_pressed if is_pressed else _tex_normal
	sb.modulate_color = bg
	sb.texture_margin_left = margin_x
	sb.texture_margin_right = margin_x
	sb.texture_margin_top = margin_y
	sb.texture_margin_bottom = margin_y
	if _gloss:
		# Taslak A düğmesi (parlak, altın çerçeveli); renk modülasyonla, pastel renkler biraz canlanır
		sb.modulate_color = vivid(bg)
		sb.texture_margin_left = 30
		sb.texture_margin_right = 30
		sb.texture_margin_top = 30
		sb.texture_margin_bottom = 32
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12 if not is_pressed else 15
	sb.content_margin_bottom = 14 if not is_pressed else 11
	return sb


## Panel zemini: düğmeden farklı olarak alt "dudak" yok; ince kontur, üstte ışık, yumuşak gölge.
static func make_panel_stylebox(bg: Color) -> StyleBoxTexture:
	_ensure_master_textures()
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = _tex_panel
	sb.modulate_color = bg
	sb.texture_margin_left = 22
	sb.texture_margin_right = 22
	sb.texture_margin_top = 18
	sb.texture_margin_bottom = 18
	return sb


const GLOSS_PATH: String = "res://assets/sprites/ui/btn_gloss.png"
const GLOSS_PRESSED_PATH: String = "res://assets/sprites/ui/btn_gloss_pressed.png"
static var _gloss: bool = false


## Pastel düğme rengini taslak A'daki canlılığa yaklaştırır (gri/krem tonlara dokunmaz).
static func vivid(c: Color) -> Color:
	if c.s < 0.12:
		return c
	return Color.from_hsv(c.h, minf(1.0, c.s * 1.55 + 0.05), minf(1.0, c.v * 1.03), c.a)


static func _ensure_master_textures() -> void:
	if _tex_normal == null and ResourceLoader.exists(GLOSS_PATH) and ResourceLoader.exists(GLOSS_PRESSED_PATH):
		_tex_normal = load(GLOSS_PATH) as Texture2D
		_tex_pressed = load(GLOSS_PRESSED_PATH) as Texture2D
		_gloss = _tex_normal != null and _tex_pressed != null
	if _tex_normal == null:
		_tex_normal = _build_master_texture(false)
	if _tex_pressed == null:
		_tex_pressed = _build_master_texture(true)
	if _tex_panel == null:
		_tex_panel = _build_panel_texture()


## Yuvarlatılmış dikdörtgenin işaretli uzaklık alanı (içeride negatif).
static func _rr_sdf(px: float, py: float, cx: float, cy: float, hw: float, hh: float, r: float) -> float:
	var qx: float = absf(px - cx) - (hw - r)
	var qy: float = absf(py - cy) - (hh - r)
	return Vector2(maxf(qx, 0.0), maxf(qy, 0.0)).length() + minf(maxf(qx, qy), 0.0) - r


## Beyaz tonlu ana düğme dokusu (modulate ile renklenir): kenar yumuşatmalı kontur,
## üstte parlak bant, aşağı doğru koyulaşan gövde, altta 3B "dudak" ve yumuşak gölge.
## Tüm katmanlar 9-patch köşe bölgelerine (yatay 18, dikey 14 px) göre yerleştirilir.
static func _build_master_texture(is_pressed: bool) -> ImageTexture:
	var w: int = 96
	var h: int = 48
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var ink: Color = Color(0.20, 0.13, 0.09, 1.0)
	var top: float = 3.0 if is_pressed else 0.5
	var bottom: float = 43.0
	var lip: float = 2.5 if is_pressed else 6.0
	var radius: float = 13.0
	var cx: float = float(w) * 0.5
	var cy: float = (top + bottom) * 0.5
	var hw: float = float(w) * 0.5 - 0.5
	var hh: float = (bottom - top) * 0.5
	var face_bottom: float = bottom - lip
	for y: int in range(h):
		for x: int in range(w):
			var px: float = float(x) + 0.5
			var py: float = float(y) + 0.5
			var d: float = _rr_sdf(px, py, cx, cy, hw, hh, radius)
			var out_c: Color = Color(0.0, 0.0, 0.0, 0.0)
			# Yumuşak gölge (basılıyken yok)
			if not is_pressed:
				var ds: float = _rr_sdf(px, py, cx, cy + 3.5, hw - 1.0, hh, radius)
				var sa: float = clampf(1.0 - (ds + 0.5) / 3.5, 0.0, 1.0) * 0.30
				if sa > 0.0:
					out_c = Color(ink.r, ink.g, ink.b, sa)
			var cov: float = clampf(0.5 - d, 0.0, 1.0)
			if cov > 0.0:
				var col: Color
				if d > -2.4:
					col = ink
				elif py > face_bottom:
					# Alt dudak: koyu bant, üstünde ince koyu çizgi
					var b: float = 0.62 if py < face_bottom + 1.2 else 0.70
					col = Color(b, b, b, 1.0)
				else:
					var t: float = clampf((py - top) / maxf(face_bottom - top, 1.0), 0.0, 1.0)
					var b2: float = lerpf(0.95, 0.80, t)
					# Üst parlak bant: içeriden 4 px, yüzün üst %42'si
					var gloss_bottom: float = top + (face_bottom - top) * 0.42
					var dg: float = _rr_sdf(px, py, cx, (top + 3.0 + gloss_bottom) * 0.5, hw - 5.0, (gloss_bottom - top - 3.0) * 0.5, 8.0)
					var g: float = clampf(0.5 - dg, 0.0, 1.0)
					b2 = lerpf(b2, 1.0, g * 0.9)
					# Kontur içi ince ışık çizgisi
					if d > -3.6 and py < top + 6.0:
						b2 = 1.0
					col = Color(b2, b2, b2, 1.0)
				# Gövdeyi gölgenin üstüne yumuşak kenarla bindir
				var a: float = cov + out_c.a * (1.0 - cov)
				if a > 0.0:
					var rr: float = (col.r * cov + out_c.r * out_c.a * (1.0 - cov)) / a
					var gg: float = (col.g * cov + out_c.g * out_c.a * (1.0 - cov)) / a
					var bb: float = (col.b * cov + out_c.b * out_c.a * (1.0 - cov)) / a
					out_c = Color(rr, gg, bb, a)
			if out_c.a > 0.0:
				img.set_pixel(x, y, out_c)
	return ImageTexture.create_from_image(img)


## Panel dokusu: kalın yuvarlak köşe, 2 px kontur, üstte hafif ışık, altta yumuşak gölge.
static func _build_panel_texture() -> ImageTexture:
	var w: int = 96
	var h: int = 48
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	var ink: Color = Color(0.20, 0.13, 0.09, 1.0)
	var top: float = 0.5
	var bottom: float = 44.5
	var radius: float = 16.0
	var cx: float = float(w) * 0.5
	var cy: float = (top + bottom) * 0.5
	var hw: float = float(w) * 0.5 - 0.5
	var hh: float = (bottom - top) * 0.5
	for y: int in range(h):
		for x: int in range(w):
			var px: float = float(x) + 0.5
			var py: float = float(y) + 0.5
			var d: float = _rr_sdf(px, py, cx, cy, hw, hh, radius)
			var ds: float = _rr_sdf(px, py, cx, cy + 2.5, hw - 1.0, hh, radius)
			var sa: float = clampf(1.0 - (ds + 0.5) / 3.0, 0.0, 1.0) * 0.22
			var out_c: Color = Color(ink.r, ink.g, ink.b, sa)
			var cov: float = clampf(0.5 - d, 0.0, 1.0)
			if cov > 0.0:
				var col: Color
				if d > -2.0:
					col = ink
				else:
					var t: float = clampf((py - top) / (bottom - top), 0.0, 1.0)
					var b: float = lerpf(1.0, 0.95, t)
					if d > -4.0 and py < top + 7.0:
						b = 1.0
					col = Color(b, b, b, 1.0)
				var a: float = cov + out_c.a * (1.0 - cov)
				out_c = Color(
					(col.r * cov + out_c.r * out_c.a * (1.0 - cov)) / a,
					(col.g * cov + out_c.g * out_c.a * (1.0 - cov)) / a,
					(col.b * cov + out_c.b * out_c.a * (1.0 - cov)) / a,
					a)
			if out_c.a > 0.0:
				img.set_pixel(x, y, out_c)
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------------------
# Ortak yerleşim yardımcıları (her telefona uyum)
# ---------------------------------------------------------------------------

## Masaüstünde iPhone güvenli alanını denemek için (tools/ios_preview.gd). Pencere pikseli; boşsa gerçek cihaz değeri.
static var sim_safe_area: Rect2i = Rect2i()
## sim_safe_area ile birlikte: taklit edilen pencere boyutu (pt).
static var sim_window_size: Vector2i = Vector2i()


## Cihazın güvenli alan boşluklarını (çentik, kamera deliği, alt jest çubuğu)
## kanvas birimine çevirip döner: {top, bottom, left, right}. Masaüstünde 0'dır.
static func safe_insets(node: CanvasItem) -> Dictionary:
	var res: Dictionary = {"top": 0.0, "bottom": 0.0, "left": 0.0, "right": 0.0}
	if node == null or not node.is_inside_tree():
		return res
	var vis: Rect2 = node.get_viewport().get_visible_rect()
	var win: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if sim_safe_area.size.x > 0:
		safe = sim_safe_area
		win = sim_window_size
	if win.x <= 0 or win.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		return res
	# Güvenli alan tüm pencereyle aynıysa (masaüstü) boşluk yok.
	if safe.size.x >= win.x and safe.size.y >= win.y:
		return res
	var sx: float = vis.size.x / float(win.x)
	var sy: float = vis.size.y / float(win.y)
	res["top"] = maxf(0.0, float(safe.position.y)) * sy
	res["bottom"] = maxf(0.0, float(win.y - (safe.position.y + safe.size.y))) * sy
	res["left"] = maxf(0.0, float(safe.position.x)) * sx
	res["right"] = maxf(0.0, float(win.x - (safe.position.x + safe.size.x))) * sx
	return res


## Görünür alan boyutu (aspect=expand olduğu için 720x1280'den farklı olabilir).
static func visible_size(node: CanvasItem) -> Vector2:
	if node == null or not node.is_inside_tree():
		return Vector2(GameConfig.VIEWPORT_WIDTH, GameConfig.VIEWPORT_HEIGHT)
	return node.get_viewport().get_visible_rect().size


## Ekranın ortasında (ya da sheet=true ise altta) açılan, güvenli alana ve ekran boyuna uyan
## standart pencere kurar. İçerik uzunsa otomatik kaydırılır. Dönen sözlük:
##   root (Control, tam ekran), panel (PanelContainer), body (VBoxContainer: içerik buraya),
##   footer (VBoxContainer: kaydırılmayan alt butonlar), title (Label)
## max_height <= 0 ise panel içeriğe göre büyür (ekrana sığdığı sürece).
## Faz 13B: alttan kayarak açılır, arka plan %35 kararır; kapatılabilir pencereler (close_on_dim)
## tutamaçtan ya da başlıktan aşağı kaydırılarak da kapanır. Ebeveyn bir menü sekmesiyse
## (meta "embed_page") karartmasız, sekmeyi dolduran gömülü sayfa olarak kurulur (alt butonlar
## gizlenir); gömülü sayfanın içinden açılan pencereler sekmenin "modal_host"una (ana menü) eklenir.
static func build_modal(
	parent: Node,
	title_text: String,
	bg: Color = GameConfig.COLOR_CREAM,
	max_height: float = 0.0,
	close_on_dim: bool = false,
	sheet: bool = false
) -> Dictionary:
	var embed: bool = parent is Control and parent.has_meta("embed_page")
	if not embed:
		parent = modal_host_for(parent)
	var root: Control = Control.new()
	root.name = "Modal"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	# #62: pencereler tamamen kap tabanlı; sağdan sola dillerde içerik aynalanır
	L10n.follow_locale_direction(root)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE if embed else Control.MOUSE_FILTER_STOP
	root.z_index = 0 if embed else 95

	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.10, 0.06, 0.04, GameConfig.MENU_SHEET_DIM)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.visible = not embed
	root.add_child(dim)
	if close_on_dim:
		dim.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
				close_modal(root)
		)

	var margin: MarginContainer = MarginContainer.new()
	margin.name = "ModalMargin"
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(margin)

	var holder: Container = null
	if embed:
		holder = MarginContainer.new()
	elif sheet:
		var vb: VBoxContainer = VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_END
		holder = vb
	else:
		holder = CenterContainer.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(holder)

	var panel: PanelContainer = PanelContainer.new()
	panel.name = "ModalPanel"
	if sheet:
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = INK_COLOR
		sb.border_width_left = 3
		sb.border_width_top = 3
		sb.border_width_right = 3
		sb.corner_radius_top_left = 30
		sb.corner_radius_top_right = 28
		sb.corner_detail = 8
		sb.shadow_color = Color(INK_COLOR, 0.10)
		sb.shadow_size = 10
		sb.content_margin_left = GameConfig.SP_L
		sb.content_margin_right = GameConfig.SP_L
		sb.content_margin_top = GameConfig.SP_S
		sb.content_margin_bottom = GameConfig.SP_L
		panel.add_theme_stylebox_override("panel", sb)
		panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	else:
		style_bitten_panel(panel, bg, 1, GameConfig.SP_L)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	holder.add_child(panel)

	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", GameConfig.SP_S)
	panel.add_child(outer)

	# Kapatılabilir pencerelerde tutamaç: aşağı kaydırınca kapanır
	var grab: Control = null
	if close_on_dim and not embed:
		grab = Control.new()
		grab.name = "GrabHandle"
		grab.custom_minimum_size = Vector2(0.0, 14.0)
		grab.mouse_filter = Control.MOUSE_FILTER_STOP
		grab.draw.connect(func() -> void:
			var cx: float = grab.size.x * 0.5
			grab.draw_line(Vector2(cx - 28.0, 6.0), Vector2(cx + 28.0, 6.0), Color(INK_COLOR, 0.35), 6.0, true)
		)
		outer.add_child(grab)

	var title: Label = Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	style_label(title, GameConfig.FS_H2, GameConfig.COLOR_DARK_TEXT, true)
	title.visible = not title_text.is_empty()
	outer.add_child(title)
	add_title_ribbon(title)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	enable_touch_scroll(scroll)
	outer.add_child(scroll)

	var body: VBoxContainer = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", GameConfig.SP_S)
	scroll.add_child(body)

	var footer: VBoxContainer = VBoxContainer.new()
	footer.add_theme_constant_override("separation", GameConfig.SP_S)
	footer.visible = not embed
	outer.add_child(footer)

	parent.add_child(root)

	if embed:
		return {"root": root, "panel": panel, "body": body, "footer": footer, "title": title, "scroll": scroll}

	var relayout: Callable = func() -> void:
		if not is_instance_valid(root) or not root.is_inside_tree():
			return
		var vs: Vector2 = visible_size(root)
		var ins: Dictionary = safe_insets(root)
		var side: float = GameConfig.MODAL_SIDE_MARGIN
		margin.add_theme_constant_override("margin_top", int(float(ins["top"]) + side))
		margin.add_theme_constant_override("margin_bottom", 0 if sheet else int(float(ins["bottom"]) + side))
		margin.add_theme_constant_override("margin_left", int(float(ins["left"]) + side))
		margin.add_theme_constant_override("margin_right", int(float(ins["right"]) + side))
		var avail_w: float = vs.x - float(ins["left"]) - float(ins["right"]) - side * 2.0
		var avail_h: float = vs.y - float(ins["top"]) - float(ins["bottom"]) - side * 2.0
		var w: float = minf(GameConfig.MODAL_MAX_WIDTH, avail_w)
		panel.custom_minimum_size.x = w
		if sheet:
			# Alt boşluk (jest çubuğu) panelin içinde kalsın
			var psb: StyleBox = panel.get_theme_stylebox("panel")
			if psb != null:
				psb.content_margin_bottom = float(GameConfig.SP_L) + float(ins["bottom"])
		# Kaydırma alanı: içeriğin doğal yüksekliği kadar, ama ekrana sığacak şekilde sınırlı.
		var grab_h: float = grab.get_combined_minimum_size().y + float(GameConfig.SP_S) if grab != null else 0.0
		var chrome_h: float = title.get_combined_minimum_size().y + footer.get_combined_minimum_size().y \
			+ float(GameConfig.SP_S * 2) + float(GameConfig.SP_L * 2) + 8.0 + grab_h
		# #64: tahmin yerine ölçülen çerçeve (panel kenar boşlukları, sarılan başlık) daha büyükse o
		# (büyük yazıda Albüm'ün Kapat düğmesi ekranın altından taşıyordu)
		var measured: float = panel.get_combined_minimum_size().y - scroll.get_combined_minimum_size().y
		chrome_h = maxf(chrome_h, measured)
		var content_h: float = body.get_combined_minimum_size().y
		var cap_h: float = avail_h - chrome_h
		if max_height > 0.0:
			cap_h = minf(cap_h, max_height - chrome_h)
		scroll.custom_minimum_size = Vector2(0.0, clampf(content_h, 0.0, maxf(cap_h, 120.0)))
		# İlk kurulumda (kaydırma sınırı verilmeden) uzun içerik kenar boşluğunu ekrandan büyütmüş
		# olabilir; çapalı düğüm en küçük boy küçülünce kendiliğinden daralmaz, pencere aşağı kayar.
		margin.set_deferred("size", Vector2(margin.size.x, root.size.y))
	root.get_viewport().size_changed.connect(relayout)
	body.resized.connect(relayout)
	footer.resized.connect(relayout)
	title.resized.connect(relayout)
	relayout.call_deferred()

	_animate_open(root, dim, margin)
	if grab != null:
		_attach_swipe_close(root, margin, grab)
		_attach_swipe_close(root, margin, title)
	return {"root": root, "panel": panel, "body": body, "footer": footer, "title": title, "scroll": scroll}


## Gömülü bir menü sekmesinin içinden açılan pencere, sekmenin sahibine (ana menü) eklenir.
static func modal_host_for(parent: Node) -> Node:
	var n: Node = parent
	while n != null:
		if n.has_meta("embed_page"):
			var host: Variant = n.get_meta("modal_host", null)
			if host is Node and is_instance_valid(host):
				return host as Node
			return parent
		n = n.get_parent()
	return parent


## Alttan kayarak açılış + karartmanın yumuşakça gelmesi (oyun duraklatılmışken de çalışır).
static func _animate_open(root: Control, dim: ColorRect, margin: Control) -> void:
	var vs: Vector2 = visible_size(root)
	margin.position.y = vs.y * 0.6
	dim.modulate.a = 0.0
	var tw: Tween = root.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(margin, "position:y", 0.0, GameConfig.MENU_SHEET_SLIDE_SEC).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(dim, "modulate:a", 1.0, GameConfig.MENU_SHEET_SLIDE_SEC)


## Tutamaç / başlıktan aşağı sürükleyince pencere iner; eşiği geçerse kapanır, geçmezse geri oturur.
static func _attach_swipe_close(root: Control, margin: Control, handle: Control) -> void:
	handle.mouse_filter = Control.MOUSE_FILTER_STOP
	var st: Dictionary = {"down": false, "y0": 0.0}
	handle.gui_input.connect(func(ev: InputEvent) -> void:
		if not is_instance_valid(root):
			return
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb.pressed:
				st["down"] = true
				st["y0"] = mb.global_position.y
			elif bool(st["down"]):
				st["down"] = false
				if margin.position.y > GameConfig.MENU_SHEET_SWIPE_CLOSE_PX:
					close_modal(root)
				else:
					var back: Tween = root.create_tween()
					back.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
					back.tween_property(margin, "position:y", 0.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		elif ev is InputEventMouseMotion and bool(st["down"]):
			var mm: InputEventMouseMotion = ev as InputEventMouseMotion
			margin.position.y = maxf(0.0, mm.global_position.y - float(st["y0"]))
	)


## Pencereyi aşağı kaydırarak kapatır (ağaçtan çıkınca bağlı temizlikler çalışır).
static func close_modal(root: Control) -> void:
	if not is_instance_valid(root) or root.is_queued_for_deletion() or root.has_meta("_closing"):
		return
	root.set_meta("_closing", true)
	var margin: Control = root.get_node_or_null("ModalMargin") as Control
	if margin == null or not root.is_inside_tree():
		root.queue_free()
		return
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw: Tween = root.create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(margin, "position:y", visible_size(root).y, 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_callback(root.queue_free)


## Etikete font, boyut ve renk uygular (başlıklar için kalın kesim).
## Başlığı kurdele üstünde beyaz, koyu konturlu yazı yapar (kurdele görseli yoksa dokunmaz).
static func add_title_ribbon(lbl: Label) -> void:
	if TitleRibbon.texture() == null or lbl.get_node_or_null("TitleRibbon") != null:
		return
	lbl.add_theme_color_override("font_color", Color("#FFFDF5"))
	lbl.add_theme_color_override("font_outline_color", INK_COLOR)
	lbl.add_theme_constant_override("outline_size", 9)
	lbl.custom_minimum_size.y = maxf(lbl.custom_minimum_size.y, float(lbl.get_theme_font_size("font_size")) * 1.9)
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var rb: TitleRibbon = TitleRibbon.new()
	rb.name = "TitleRibbon"
	lbl.add_child(rb)


static func style_label(lbl: Control, size: int, color: Color = GameConfig.COLOR_DARK_TEXT, is_title: bool = false) -> void:
	lbl.add_theme_font_override("font", AssetHelper.get_title_font() if is_title else AssetHelper.get_ui_font())
	lbl.add_theme_font_size_override("font_size", size)
	# Büyük yazıda soluk kahverengi ikincil yazılar biraz koyulaşır
	var c: Color = GameConfig.secondary_text_color() if color == GameConfig.COLOR_BROWN else color
	lbl.add_theme_color_override("font_color", c)


## Sekme butonu: seçili sekme koyu mürekkep zemin + krem yazı, diğerleri soluk krem.
static func style_tab(btn: Button, active: bool, font_size: int = GameConfig.FS_BUTTON) -> void:
	var font: Font = AssetHelper.get_ui_font()
	if active:
		style_bitten_button(btn, Color("#5A4436"), font, font_size)
		var light: Color = GameConfig.COLOR_CREAM
		for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
			btn.add_theme_color_override(k, light)
		btn.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.0))
	else:
		style_bitten_button(btn, Color("#EDE3D6"), font, font_size)


## Butonun sağ üst köşesine kırmızı bildirim noktası (●) ekler / kaldırır.
static func set_badge_dot(btn: Control, show_dot: bool, count: int = 0) -> void:
	var existing: Node = btn.get_node_or_null("BadgeDot")
	if not show_dot:
		if existing != null:
			existing.queue_free()
		return
	var dot: Label = existing as Label
	if dot == null:
		dot = Label.new()
		dot.name = "BadgeDot"
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dot.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dot.custom_minimum_size = Vector2(28.0, 28.0)
		dot.size = Vector2(28.0, 28.0)
		var sb: StyleBoxFlat = StyleBoxFlat.new()
		sb.bg_color = GameConfig.COLOR_BADGE_RED
		sb.border_color = GameConfig.COLOR_CREAM
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(14)
		dot.add_theme_stylebox_override("normal", sb)
		style_label(dot, GameConfig.FS_TINY, GameConfig.COLOR_CREAM, true)
		dot.anchor_left = 1.0
		dot.anchor_right = 1.0
		dot.anchor_top = 0.0
		dot.anchor_bottom = 0.0
		dot.offset_left = -22.0
		dot.offset_right = 6.0
		dot.offset_top = -10.0
		dot.offset_bottom = 18.0
		dot.z_index = 2
		btn.add_child(dot)
	dot.text = str(count) if count > 0 else ""


static func _inside_rounded_rect(px: float, py: float, w: float, h: float, r: float) -> bool:
	if px < 0.0 or py < 0.0 or px >= w or py >= h:
		return false
	var cx: float = clampf(px, r, w - 1.0 - r)
	var cy: float = clampf(py, r, h - 1.0 - r)
	var dx: float = px - cx
	var dy: float = py - cy
	return dx * dx + dy * dy <= r * r


## Kaydırma içeriğindeki kart/panel/butonlar dokunmayı yutmasın: parmak kartın üstünden de
## listeyi kaydırsın. STOP olan Control'ler PASS yapılır (kaydırıcı, yazı kutusu hariç);
## içerik sonradan değişince yeniden uygulanır. Parmak deadzone'u aşınca motor butonun
## basışını kendisi iptal eder, yanlışlıkla Seç/Al tetiklenmez.
static func enable_touch_scroll(scroll: ScrollContainer) -> void:
	scroll.scroll_deadzone = GameConfig.TOUCH_SCROLL_DEADZONE_PX
	var apply: Callable = func() -> void:
		if is_instance_valid(scroll):
			_make_scroll_children_pass(scroll)
	scroll.sort_children.connect(apply)
	scroll.child_entered_tree.connect(func(_n: Node) -> void: apply.call_deferred())


static func _make_scroll_children_pass(node: Node) -> void:
	for child: Node in node.get_children():
		if child is Range or child is LineEdit or child is TextEdit:
			continue
		if child is Control and (child as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_PASS
		_make_scroll_children_pass(child)


# --- Sığdırma: uzun çeviri ya da büyük yazı ayarında yazı kutusuna sığsın ---
const FIT_META: String = "_fit_text"
## Tek satır için bundan fazla piksel küçülmek gerekiyorsa satıra bölmek tercih edilir
const FIT_WRAP_GAIN: int = 2


## Yazı denetimin genişliğine sığmazsa font boyutunu base_size'dan adım adım küçültür (en az
## min_size; verilmezse FS_TINY, hiçbir zaman 18'in altı değil), yine sığmazsa max_lines kadar
## satıra böler; o da yetmezse "…". Boyut ya da metin (çeviri) değişince kendini yeniden hesaplar.
## Label ve Button için; denetimin genişliği kabından gelmeli (yazı kısaltma açılır, en küçük
## genişlik yazıya bağlı kalmaz).
static func fit_text(c: Control, base_size: int, max_lines: int = 1, min_size: int = -1) -> void:
	if not (c is Label or c is Button):
		return
	var floor_size: int = maxi(mini(base_size, GameConfig.FS_TINY if min_size < 0 else min_size), GameConfig.FS_BASE_TINY)
	var first: bool = not c.has_meta(FIT_META)
	c.set_meta(FIT_META, {"base": base_size, "lines": maxi(max_lines, 1), "floor": floor_size, "key": ""})
	if c is Label:
		var l: Label = c as Label
		if l.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING:
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	else:
		var b: Button = c as Button
		if b.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING:
			b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	if first:
		c.resized.connect(func() -> void: _refit(c))
		# Metin sonradan değişirse (sinyali yok) çizimde yakalanır; anahtar aynıysa iş yapmaz
		c.draw.connect(func() -> void: _refit.call_deferred(c))
	_refit(c)


## Kaydedilmiş sığdırma ayarı varsa yazıyı hemen yeniden ölçer (metin kodla değiştiğinde).
static func refit(c: Control) -> void:
	if is_instance_valid(c) and c.has_meta(FIT_META):
		(c.get_meta(FIT_META) as Dictionary)["key"] = ""
		_refit(c)


## Sığdırma için kullanılabilir yazı genişliği (kutu iç boşlukları ve ikon düşülmüş).
static func _fit_avail(c: Control) -> float:
	var sb: StyleBox = c.get_theme_stylebox("normal")
	var w: float = c.size.x
	if sb != null:
		w -= sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)
	if c is Button and (c as Button).icon != null:
		var b: Button = c as Button
		var iw: float = float(b.icon.get_width())
		if b.expand_icon:
			iw = minf(iw, b.size.y)
		w -= iw + float(b.get_theme_constant("h_separation"))
	return w


## Sözcük sözcük yerleştirince kaç satır gerektiğini döner (tek başına sığmayan sözcük varsa 99).
static func _fit_lines_needed(font: Font, fs: int, text: String, avail: float) -> int:
	var lines: int = 0
	var space_w: float = font.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	for para: String in text.split("\n"):
		lines += 1
		if font.get_string_size(para, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= avail:
			continue
		var cur: float = -1.0
		# Tireden sonra da satır kırılabilir (Таракан-классик); ölçüde tire bir boşluk gibi sayılır
		for word: String in para.replace("-", "- ").split(" ", false):
			var ww: float = font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if ww > avail:
				return 99
			if cur < 0.0:
				cur = ww
			elif cur + space_w + ww > avail:
				lines += 1
				cur = ww
			else:
				cur += space_w + ww
	return lines


static func _refit(c: Control) -> void:
	if not is_instance_valid(c) or not c.has_meta(FIT_META) or not c.is_inside_tree():
		return
	var cfg: Dictionary = c.get_meta(FIT_META) as Dictionary
	var raw: String = str(c.get("text"))
	var text: String = c.atr(raw) if c.can_auto_translate() else raw
	if c is Label and (c as Label).uppercase:
		text = text.to_upper()
	var avail: float = _fit_avail(c)
	var key: String = "%s|%d|%d|%d" % [text, int(cfg["base"]), int(cfg["lines"]), roundi(avail)]
	# Aynı yazı/genişlik ve boyut başka yerden (ör. style_label) değiştirilmemişse iş yok
	if str(cfg["key"]) == key and c.get_theme_font_size("font_size") == int(cfg.get("applied", -1)):
		return
	cfg["key"] = key
	if avail < 8.0 or text.strip_edges().is_empty():
		return
	var font: Font = c.get_theme_font("font")
	var base: int = int(cfg["base"])
	var floor_size: int = mini(int(cfg["floor"]), base)
	var max_lines: int = int(cfg["lines"])
	var chosen: int = -1
	var lines: int = 1
	# Önce tek satırda küçült; çok satıra izin varsa ve tek satır için yazı belirgin biçimde
	# (FIT_WRAP_GAIN pikselden fazla) küçülecekse satıra bölmek seçilir
	for fs: int in range(base, floor_size - 1, -1):
		if _fit_lines_needed(font, fs, text, avail) <= 1:
			chosen = fs
			break
	if max_lines > 1 and chosen < base:
		for fs: int in range(base, floor_size - 1, -1):
			var n: int = _fit_lines_needed(font, fs, text, avail)
			if n <= max_lines:
				if chosen < 0 or fs > chosen + FIT_WRAP_GAIN:
					chosen = fs
					lines = n
				break
	if chosen < 0:
		chosen = floor_size
		lines = max_lines
	c.add_theme_font_size_override("font_size", chosen)
	cfg["applied"] = chosen
	if max_lines > 1:
		var wrap: TextServer.AutowrapMode = TextServer.AUTOWRAP_WORD_SMART if lines > 1 else TextServer.AUTOWRAP_OFF
		if c is Label:
			(c as Label).autowrap_mode = wrap
			(c as Label).max_lines_visible = max_lines if lines > 1 else -1
		else:
			(c as Button).autowrap_mode = wrap

