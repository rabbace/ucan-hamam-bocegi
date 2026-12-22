class_name CoachMarks
extends CanvasLayer

## Etkileşimli tanıtım katmanı: ekranı karartır, hedefin çevresinde nabız atan yumuşak kenarlı
## bir boşluk açar ve yanında çizgi roman balonu gösterir. Spot ışığı adımlar arasında kayar,
## hedef hareket ederse onu izler. Menüde (game_mode = false) dokunuşu keser, boşluğa dokunmak
## da "İleri" sayılır. Oyunda (game_mode = true) her şey MOUSE_FILTER_IGNORE'dur, dokunuş oyuna
## geçer; yalnızca "Geç" düğmesi dokunuş alır. Oyun duraklayınca katman gizlenir.
##
## Adım sözlüğü:
##   target: Callable -> Control | Rect2 | null (yoksa balon hedefsiz durur)
##   title, text: String     char: String (konuşan böcek; boşsa portre yok)
##   on_enter: Callable      adım açılırken çağrılır
##   wait: bool              İleri düğmesi yok, ilerleme dışarıdan advance() ile
##   auto_sec: float         > 0 ise bu süre sonra kendiliğinden geçer
##   until: Callable -> bool true dönünce adım kendiliğinden geçer
##   dim: float              karartma (yoksa varsayılan)
##   place: "bottom"         balon hedefin yanında değil altta durur (oyun alanını kapatmasın)
##   extra_text, extra_cb    son adımda ek düğme (tur biter, sonra cb çağrılır)

signal finished(completed: bool)
signal step_shown(index: int)

const PORTRAIT_SCENE: PackedScene = preload("res://scenes/ui/CharacterPortrait.tscn")

const SHADER_CODE: String = """
shader_type canvas_item;
uniform vec2 rect_size = vec2(720.0, 1280.0);
uniform vec4 hole = vec4(0.0);
uniform float radius = 24.0;
uniform float soft = 16.0;
uniform float dim_alpha = 0.6;
uniform vec3 dim_rgb = vec3(0.1, 0.06, 0.04);
uniform vec4 ring_color : source_color = vec4(0.95, 0.79, 0.42, 1.0);
uniform float ring_w = 5.0;
uniform float hole_on = 0.0;

float sd_round_rect(vec2 p, vec2 c, vec2 hs, float r) {
	vec2 q = abs(p - c) - hs + vec2(r);
	return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 p = UV * rect_size;
	vec2 hs = max(hole.zw * 0.5, vec2(1.0));
	float r = min(radius, min(hs.x, hs.y));
	float d = sd_round_rect(p, hole.xy + hs, hs, r);
	float outside = mix(1.0, smoothstep(0.0, soft, d), hole_on);
	float ring = hole_on * (1.0 - smoothstep(ring_w * 0.5, ring_w * 0.5 + 1.5, abs(d - ring_w)));
	vec3 col = mix(dim_rgb, ring_color.rgb, ring);
	COLOR = vec4(col, max(dim_alpha * outside, ring * ring_color.a));
}
"""

## Eklemeden (add_child) önce ayarlanır: kurulum _ready'de buna göre yapılır.
var game_mode: bool = false
var allow_skip: bool = true
var show_counter: bool = true
var skip_text: String = "Geç"

var _steps: Array[Dictionary] = []
var _idx: int = -1
var _done: bool = false
var _root: Control = null
var _dim: ColorRect = null
var _mat: ShaderMaterial = null
var _bubble: PanelContainer = null
var _tail: Control = null
var _portrait: CharacterPortrait = null
var _portrait_char: String = ""
var _title_lbl: Label = null
var _text_lbl: Label = null
var _count_lbl: Label = null
var _btn_row: HBoxContainer = null
var _next_btn: Button = null
var _skip_btn: Button = null
var _extra_btn: Button = null

var _t: float = 0.0
var _step_t: float = 0.0
var _seek_t: float = 0.0
var _hole: Rect2 = Rect2()
var _target_rect: Rect2 = Rect2()
var _hole_on: float = 0.0
var _has_target: bool = false
var _snap_hole: bool = true
var _dim_alpha: float = 0.0
var _dim_goal: float = 0.0
var _fade: float = 0.0
var _scrolled_for: Object = null
var _tail_tip: Vector2 = Vector2.ZERO
var _tail_base: Vector2 = Vector2.ZERO
var _tail_up: bool = false
var _tail_on: bool = false


func _init() -> void:
	layer = GameConfig.COACH_LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_build()


# ---------------------------------------------------------------------------
# Genel API
# ---------------------------------------------------------------------------

## Adımları baştan başlatır.
func start(steps: Array[Dictionary]) -> void:
	_steps = steps
	_idx = -1
	_done = false
	if _root == null:
		_build()
	_go_to(0)


## Bir sonraki adıma geçer (sonuncudaysa turu tamamlar).
func advance() -> void:
	if _done:
		return
	_go_to(_idx + 1)


## Turu bitirir: completed = sona kadar gidildi mi (Geç / Geri tuşu false).
func finish(completed: bool) -> void:
	if _done:
		return
	_done = true
	if _root != null:
		_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_buttons_enabled(false)
	finished.emit(completed)
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_method(func(v: float) -> void: _fade = v, _fade, 0.0, GameConfig.COACH_FADE_SEC)
	tw.tween_callback(queue_free)


func is_running() -> bool:
	return not _done and _idx >= 0


func current_index() -> int:
	return _idx


func step_count() -> int:
	return _steps.size()


## Şu anki boşluğun ekran dikdörtgeni (hedef yoksa boş).
func current_hole() -> Rect2:
	return _hole if _has_target else Rect2()


func bubble_rect() -> Rect2:
	return _bubble.get_global_rect() if _bubble != null else Rect2()


# ---------------------------------------------------------------------------
# Kurulum
# ---------------------------------------------------------------------------

func _build() -> void:
	if _root != null:
		return
	var font: Font = AssetHelper.get_ui_font()
	var pass_through: int = Control.MOUSE_FILTER_IGNORE

	_root = Control.new()
	_root.name = "CoachRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = pass_through if game_mode else Control.MOUSE_FILTER_STOP
	_root.gui_input.connect(_on_root_input)
	add_child(_root)

	_dim = ColorRect.new()
	_dim.name = "CoachDim"
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim.color = Color.WHITE
	var sh: Shader = Shader.new()
	sh.code = SHADER_CODE
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.set_shader_parameter("dim_rgb", Vector3(GameConfig.COACH_DIM_COLOR.r, GameConfig.COACH_DIM_COLOR.g, GameConfig.COACH_DIM_COLOR.b))
	_mat.set_shader_parameter("ring_color", GameConfig.COLOR_GOLD)
	_mat.set_shader_parameter("radius", GameConfig.COACH_HOLE_RADIUS)
	_mat.set_shader_parameter("soft", GameConfig.COACH_HOLE_SOFT)
	_mat.set_shader_parameter("ring_w", GameConfig.COACH_RING_W)
	_dim.material = _mat
	_root.add_child(_dim)

	# El yapımı balon: düzensiz köşeler, mürekkep kontur, hafif gölge
	_bubble = PanelContainer.new()
	_bubble.name = "CoachBubble"
	_bubble.mouse_filter = pass_through if game_mode else Control.MOUSE_FILTER_STOP
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = GameConfig.COLOR_CREAM
	sb.border_color = GameConfig.COLOR_INK
	sb.set_border_width_all(3)
	sb.corner_radius_top_left = 26
	sb.corner_radius_top_right = 20
	sb.corner_radius_bottom_right = 28
	sb.corner_radius_bottom_left = 22
	sb.corner_detail = 8
	sb.shadow_color = Color(GameConfig.COLOR_INK, 0.18)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0.0, 4.0)
	sb.content_margin_left = GameConfig.SP_M
	sb.content_margin_right = GameConfig.SP_M
	sb.content_margin_top = GameConfig.SP_S
	sb.content_margin_bottom = GameConfig.SP_S
	_bubble.add_theme_stylebox_override("panel", sb)
	_root.add_child(_bubble)

	var v: VBoxContainer = VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", GameConfig.SP_XS)
	# #62: balon içi (portre, yazı, düğmeler) sağdan sola dillerde aynalanır; balonun konumu kodla
	L10n.follow_locale_direction(v)
	_bubble.add_child(v)

	var h: HBoxContainer = HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", GameConfig.SP_S)
	v.add_child(h)

	var p_side: float = GameConfig.COACH_PORTRAIT_GAME if game_mode else GameConfig.COACH_PORTRAIT
	_portrait = PORTRAIT_SCENE.instantiate() as CharacterPortrait
	_portrait.name = "CoachPortrait"
	_portrait.interactive = false
	_portrait.custom_minimum_size = Vector2(p_side, p_side)
	_portrait.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait.visible = false
	h.add_child(_portrait)

	var tv: VBoxContainer = VBoxContainer.new()
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 0)
	h.add_child(tv)

	_title_lbl = Label.new()
	_title_lbl.name = "CoachTitle"
	_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_title_lbl, GameConfig.FS_BUTTON if game_mode else GameConfig.FS_H2, GameConfig.COLOR_WARN_RED, true)
	tv.add_child(_title_lbl)

	_text_lbl = Label.new()
	_text_lbl.name = "CoachText"
	_text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_text_lbl, GameConfig.FS_SMALL if game_mode else GameConfig.FS_BODY, GameConfig.COLOR_DARK_TEXT)
	tv.add_child(_text_lbl)

	_btn_row = HBoxContainer.new()
	_btn_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_btn_row.add_theme_constant_override("separation", GameConfig.SP_XS)
	_btn_row.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(_btn_row)

	_count_lbl = Label.new()
	_count_lbl.name = "CoachCount"
	_count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_count_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# "2 / 8" sağdan sola paragrafta "8 / 2" okunmasın: sayaç hep soldan sağa, kenarı dilin yönünde
	_count_lbl.text_direction = Control.TEXT_DIRECTION_LTR
	if L10n.current_is_rtl():
		_count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ComicUiHelper.style_label(_count_lbl, GameConfig.FS_TINY, GameConfig.COLOR_BROWN, true)
	_btn_row.add_child(_count_lbl)

	_skip_btn = _make_button("CoachSkip", skip_text, GameConfig.COLOR_BTN_CLOSE, font, 801)
	_skip_btn.pressed.connect(func() -> void: finish(false))
	_btn_row.add_child(_skip_btn)

	_extra_btn = _make_button("CoachExtra", "", GameConfig.COLOR_GOLD, font, 803)
	_extra_btn.visible = false
	_extra_btn.pressed.connect(_on_extra_pressed)
	_btn_row.add_child(_extra_btn)

	_next_btn = _make_button("CoachNext", "İleri", GameConfig.COLOR_GREEN_GO, font, 802)
	_next_btn.pressed.connect(advance)
	_btn_row.add_child(_next_btn)

	# Balon kuyruğu balonun üstüne çizilir ki kontur kuyruğun dibinde kesilsin
	_tail = Control.new()
	_tail.name = "CoachTail"
	_tail.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tail.draw.connect(_draw_tail)
	_root.add_child(_tail)

	_apply_fade()


func _make_button(n: String, txt: String, col: Color, font: Font, seed_val: int) -> Button:
	var b: Button = Button.new()
	b.name = n
	b.text = txt
	b.custom_minimum_size = Vector2(0.0, GameConfig.COACH_BTN_H)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ComicUiHelper.style_bitten_button(b, col, font, GameConfig.FS_SMALL if game_mode else GameConfig.FS_BUTTON, seed_val)
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	return b


func _set_buttons_enabled(on: bool) -> void:
	for b: Button in [_next_btn, _skip_btn, _extra_btn]:
		if b != null:
			b.disabled = not on


# ---------------------------------------------------------------------------
# Adım akışı
# ---------------------------------------------------------------------------

func _go_to(i: int) -> void:
	if _done:
		return
	if i >= _steps.size():
		finish(true)
		return
	_idx = i
	_step_t = 0.0
	_seek_t = 0.0
	_scrolled_for = null
	var st: Dictionary = _steps[i]
	var enter: Variant = st.get("on_enter", null)
	if enter is Callable and (enter as Callable).is_valid():
		(enter as Callable).call()
	_title_lbl.text = str(st.get("title", ""))
	_title_lbl.visible = not _title_lbl.text.is_empty()
	_text_lbl.text = str(st.get("text", ""))
	var cid: String = str(st.get("char", ""))
	_portrait.visible = not cid.is_empty()
	if not cid.is_empty():
		if cid != _portrait_char:
			_portrait_char = cid
			_portrait.setup(cid, CharacterPortrait.EXPR_SERIOUS)
		_portrait.talk(minf(1.6, 0.05 * float(_text_lbl.text.length())))
	var last: bool = i == _steps.size() - 1
	var waits: bool = bool(st.get("wait", false)) or float(st.get("auto_sec", 0.0)) > 0.0
	_next_btn.visible = not waits and not game_mode
	_next_btn.text = "Bitir" if last else "İleri"
	_skip_btn.visible = allow_skip and not (last and not waits)
	_skip_btn.text = skip_text
	var extra: String = str(st.get("extra_text", ""))
	_extra_btn.visible = not extra.is_empty() and not game_mode
	_extra_btn.text = extra
	_count_lbl.visible = show_counter and _steps.size() > 1
	_count_lbl.text = "%d / %d" % [i + 1, _steps.size()]
	_btn_row.visible = _next_btn.visible or _skip_btn.visible or _extra_btn.visible or _count_lbl.visible
	_set_buttons_enabled(true)
	var default_dim: float = GameConfig.COACH_GAME_DIM_ALPHA if game_mode else GameConfig.COACH_DIM_ALPHA
	_dim_goal = float(st.get("dim", default_dim))
	_has_target = false
	_resolve_target()
	_pop_bubble()
	step_shown.emit(i)


func _on_extra_pressed() -> void:
	var st: Dictionary = _steps[_idx] if _idx >= 0 and _idx < _steps.size() else {}
	var cb: Variant = st.get("extra_cb", null)
	finish(true)
	if cb is Callable and (cb as Callable).is_valid():
		(cb as Callable).call()


func _pop_bubble() -> void:
	if _bubble == null:
		return
	_bubble.pivot_offset = _bubble.size * 0.5
	_bubble.scale = Vector2(GameConfig.COACH_POP_SCALE, GameConfig.COACH_POP_SCALE)
	_bubble.modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.set_parallel(true)
	tw.tween_property(_bubble, "scale", Vector2.ONE, GameConfig.COACH_FADE_SEC).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_bubble, "modulate:a", 1.0, GameConfig.COACH_FADE_SEC * 0.7)


## Adımın hedefini ekran dikdörtgenine çevirir; bulunamazsa false.
func _resolve_target() -> bool:
	if _idx < 0 or _idx >= _steps.size():
		return false
	var st: Dictionary = _steps[_idx]
	var tgt: Variant = st.get("target", null)
	if not (tgt is Callable) or not (tgt as Callable).is_valid():
		_has_target = false
		return true
	var v: Variant = (tgt as Callable).call()
	var r: Rect2 = Rect2()
	if v is Control:
		var c: Control = v as Control
		if not is_instance_valid(c) or not c.is_inside_tree() or not c.is_visible_in_tree():
			return false
		if _scrolled_for != c:
			_scrolled_for = c
			_scroll_into_view(c)
		r = c.get_global_rect()
	elif v is Rect2:
		r = v as Rect2
	else:
		return false
	var vis: Rect2 = Rect2(Vector2.ZERO, ComicUiHelper.visible_size(_root))
	r = r.intersection(vis)
	if r.size.x < 2.0 or r.size.y < 2.0:
		return false
	# Pay eklenir ama halka ekran kenarından taşmaz
	var edge: float = GameConfig.COACH_RING_W * 2.0 + GameConfig.COACH_PULSE_PX
	r = r.grow(GameConfig.COACH_HOLE_PAD).intersection(vis.grow(-edge))
	if not _has_target and (_snap_hole or _hole_on < 0.05):
		_hole = r
	_snap_hole = false
	_has_target = true
	_target_rect = r
	return true


## Hedef kaydırılan bir listedeyse görünür yapılır.
func _scroll_into_view(c: Control) -> void:
	var n: Node = c.get_parent()
	while n != null:
		if n is ScrollContainer:
			(n as ScrollContainer).ensure_control_visible(c)
			return
		n = n.get_parent()


# ---------------------------------------------------------------------------
# Kare güncellemesi: hedef izleme, spot kayması, nabız, balon yerleşimi
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	if _root == null:
		return
	if game_mode:
		var paused: bool = get_tree().paused
		visible = not paused
		if paused:
			return
	_t += delta
	if not _done and _idx >= 0:
		_step_t += delta
		var st: Dictionary = _steps[_idx]
		var has_tgt_def: bool = st.get("target", null) is Callable
		if _resolve_target():
			_seek_t = 0.0
		elif has_tgt_def:
			_has_target = false
			_seek_t += delta
			if _seek_t >= GameConfig.COACH_TARGET_WAIT_SEC:
				# Hedef yok: adım çökmeden atlanır
				advance()
				return
		var auto: float = float(st.get("auto_sec", 0.0))
		if auto > 0.0 and _step_t >= auto:
			advance()
			return
		var until: Variant = st.get("until", null)
		if until is Callable and (until as Callable).is_valid() and bool((until as Callable).call()):
			advance()
			return
		if _fade < 1.0:
			_fade = minf(1.0, _fade + delta / GameConfig.COACH_FADE_SEC)

	var k: float = clampf(delta * GameConfig.COACH_SLIDE_SPEED, 0.0, 1.0)
	if _has_target:
		_hole = Rect2(_hole.position.lerp(_target_rect.position, k), _hole.size.lerp(_target_rect.size, k))
	_hole_on = move_toward(_hole_on, 1.0 if _has_target else 0.0, delta / GameConfig.COACH_FADE_SEC)
	_dim_alpha = move_toward(_dim_alpha, _dim_goal, delta / GameConfig.COACH_FADE_SEC)
	_apply_fade()
	_layout_bubble()


func _apply_fade() -> void:
	if _mat == null:
		return
	var vis: Vector2 = ComicUiHelper.visible_size(_root)
	var pulse: float = (0.5 + 0.5 * sin(_t * GameConfig.COACH_PULSE_SPEED)) * GameConfig.COACH_PULSE_PX
	var hr: Rect2 = _hole.grow(pulse)
	_mat.set_shader_parameter("rect_size", vis)
	_mat.set_shader_parameter("hole", Vector4(hr.position.x, hr.position.y, hr.size.x, hr.size.y))
	_mat.set_shader_parameter("hole_on", _hole_on)
	_mat.set_shader_parameter("dim_alpha", _dim_alpha)
	_root.modulate.a = _fade
	_tail.modulate.a = _bubble.modulate.a


## Balon hedefin karşı yarısına yerleşir, güvenli alanın içinde kalır.
func _layout_bubble() -> void:
	var vis: Vector2 = ComicUiHelper.visible_size(_root)
	var ins: Dictionary = ComicUiHelper.safe_insets(_root)
	var g: float = GameConfig.SCREEN_GUTTER
	var area: Rect2 = Rect2(float(ins["left"]) + g, float(ins["top"]) + g,
		vis.x - float(ins["left"]) - float(ins["right"]) - g * 2.0,
		vis.y - float(ins["top"]) - float(ins["bottom"]) - g * 2.0)
	var w: float = minf(GameConfig.COACH_BUBBLE_MAX_W, area.size.x)
	_bubble.custom_minimum_size.x = w
	var h: float = _bubble.get_combined_minimum_size().y
	_bubble.size = Vector2(w, h)
	_bubble.pivot_offset = _bubble.size * 0.5
	var pos: Vector2 = Vector2.ZERO
	_tail_on = false
	# "place": "bottom" → oyun alanını kapatmasın diye alt şeridin üstünde, kuyruksuz
	var at_bottom: bool = _idx >= 0 and _idx < _steps.size() and str(_steps[_idx].get("place", "")) == "bottom"
	if at_bottom:
		pos = Vector2(area.position.x + (area.size.x - w) * 0.5, area.end.y - h - GameConfig.COACH_GAME_BOTTOM_PAD)
	elif _hole_on > 0.05 and _has_target:
		var hc: Vector2 = _hole.get_center()
		var below: bool = hc.y < vis.y * 0.5
		var gap: float = GameConfig.COACH_BUBBLE_GAP + GameConfig.COACH_PULSE_PX
		pos.x = clampf(hc.x - w * 0.5, area.position.x, area.end.x - w)
		if below:
			pos.y = minf(_hole.end.y + gap, area.end.y - h)
		else:
			pos.y = maxf(_hole.position.y - gap - h, area.position.y)
		# Kuyruk yalnızca balon hedefle çakışmıyorsa çizilir
		var free_gap: float = (pos.y - _hole.end.y) if below else (_hole.position.y - (pos.y + h))
		if free_gap > GameConfig.COACH_TAIL_W * 0.4:
			_tail_on = true
			_tail_up = below
			var bx: float = clampf(hc.x, pos.x + GameConfig.COACH_TAIL_INSET, pos.x + w - GameConfig.COACH_TAIL_INSET)
			_tail_base = Vector2(bx, pos.y if below else pos.y + h)
			var reach: float = minf(free_gap - GameConfig.COACH_PULSE_PX, GameConfig.COACH_BUBBLE_GAP)
			_tail_tip = Vector2(lerpf(bx, hc.x, 0.35), _tail_base.y + (-reach if below else reach))
	elif game_mode:
		pos = Vector2(area.position.x + (area.size.x - w) * 0.5, area.end.y - h - GameConfig.COACH_GAME_BOTTOM_PAD)
	else:
		pos = area.position + (area.size - Vector2(w, h)) * 0.5
	_bubble.position = pos
	_tail.queue_redraw()


func _draw_tail() -> void:
	if not _tail_on:
		return
	var half: float = GameConfig.COACH_TAIL_W * 0.5
	var dir: float = 1.0 if _tail_up else -1.0
	# Taban balonun içine 4 px girer: balon konturu kuyruk dibinde örtülür
	var a: Vector2 = _tail_base + Vector2(-half, dir * 4.0)
	var b: Vector2 = _tail_base + Vector2(half, dir * 4.0)
	var pts: PackedVector2Array = PackedVector2Array([a, b, _tail_tip])
	_tail.draw_colored_polygon(pts, GameConfig.COLOR_CREAM)
	_tail.draw_line(a + Vector2(0.0, -dir * 3.0), _tail_tip, GameConfig.COLOR_INK, 3.0, true)
	_tail.draw_line(b + Vector2(0.0, -dir * 3.0), _tail_tip, GameConfig.COLOR_INK, 3.0, true)


# ---------------------------------------------------------------------------
# Girdi
# ---------------------------------------------------------------------------

## Menüde boşluğa (hedefe) dokunmak da ileri götürür; başka yere dokunuş yutulur.
func _on_root_input(event: InputEvent) -> void:
	if game_mode or _done:
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_root.accept_event()
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		_root.accept_event()
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _has_target and _hole.has_point(mb.position):
			var st: Dictionary = _steps[_idx] if _idx >= 0 and _idx < _steps.size() else {}
			if not bool(st.get("wait", false)):
				advance()
