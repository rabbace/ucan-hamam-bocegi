class_name PodiumView
extends Control

## 1.4.9: Sıralama kürsüsü. Mutfak sahnesinde ilk üç böcek (2 · 1 · 3), birincide süzgeç taç.
## Boş basamakta yalnız sıra numarası ve soluk siluet durur; ad ya da puan uydurulmaz.

const STAGE_H: float = 426.0
const CORNER: float = 22.0
const LIP_H: float = 16.0
const BADGE_R: float = 19.0
## Soldan sağa: listedeki sıra (0 = birinci)
const ORDER: Array[int] = [1, 0, 2]
const BLOCK_H: Array[float] = [196.0, 178.0, 168.0]
const BUG_H: Array[float] = [188.0, 150.0, 150.0]
const FACE: Array[Color] = [Color("#F6C64B"), Color("#CBD3DB"), Color("#DE9A62")]
const LIP: Array[Color] = [Color("#FFE08A"), Color("#EEF2F5"), Color("#F2BE8D")]
const EDGE: Color = Color("#5A2A14")
## Görselin alt kenarında ayak boşluğu yok; böcek basamağın üst yüzünün ortasında durur
const FOOT_IN: float = 9.0
const BG_REGION: Rect2 = Rect2(0.0, 300.0, 720.0, 477.0)
## Tacın oturacağı yer: 256 px'lik portrede başın tepesi (orta x, üst y)
const HEAD: Dictionary = {
	"dayi": Vector2(120, 64), "deli": Vector2(121, 50), "diva": Vector2(134, 48), "duktur": Vector2(118, 60),
	"emlakci": Vector2(135, 60), "halaybasi": Vector2(157, 53), "klasik": Vector2(119, 66), "plaza": Vector2(121, 68),
	"saftirik": Vector2(116, 45), "siber": Vector2(133, 66), "taraftar": Vector2(120, 59), "usta": Vector2(117, 34),
	"yurt": Vector2(142, 45),
}
const RISE_SEC: float = 0.30
const RISE_STEP: float = 0.125

var _cols: Array[Control] = []
var _bg: Texture2D = load("res://assets/sprites/bg_mutfak.png") as Texture2D


## rows: sıralı kayıtlar (ilk üçü kullanılır). my_uid: kendi basamağı yeşil çerçevelenir.
func setup(rows: Array, my_uid: String, animate: bool) -> void:
	name = "Podium"
	custom_minimum_size.y = STAGE_H
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_PASS
	# Kürsü her dilde 2-1-3 durur
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	for i: int in ORDER:
		var r: Dictionary = rows[i] as Dictionary if i < rows.size() else {}
		var c: Control = _column(i, r, not my_uid.is_empty() and str(r.get("uid", "")) == my_uid)
		add_child(c)
		_cols.append(c)
	# Çerçeve basamakların önünde çizilir
	var frame: Control = Control.new()
	frame.name = "Frame"
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.draw.connect(func() -> void:
		var fp: PackedVector2Array = _round_rect(Rect2(Vector2(2.0, 2.0), frame.size - Vector2(4.0, 4.0)), CORNER)
		fp.append(fp[0])
		frame.draw_polyline(fp, EDGE, 4.0, true)
	)
	add_child(frame)
	resized.connect(_place)
	_place()
	if animate:
		_rise()


func _place() -> void:
	var gap: float = 6.0
	var w: float = (size.x - 28.0 - gap * 2.0) / 3.0
	for k: int in range(_cols.size()):
		_cols[k].size = Vector2(w, STAGE_H)
		_cols[k].position.x = 14.0 + float(k) * (w + gap)
	queue_redraw()


## Basamaklar 3 · 2 · 1 sırasıyla yerine çıkar (toplam ~0,55 sn), sonra durur.
func _rise() -> void:
	var delay: float = 0.0
	for k: int in [2, 0, 1]:
		var c: Control = _cols[k]
		c.position.y = STAGE_H
		var tw: Tween = c.create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_interval(GameConfig.MENU_SHEET_SLIDE_SEC + delay)
		tw.tween_property(c, "position:y", 0.0, RISE_SEC).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		delay += RISE_STEP


func _draw() -> void:
	var r: Rect2 = Rect2(Vector2(2.0, 2.0), size - Vector2(4.0, 4.0))
	var pts: PackedVector2Array = _round_rect(r, CORNER)
	var uvs: PackedVector2Array = PackedVector2Array()
	# Oran korunur: genişlik dolar, fazla yükseklik kırpılır
	var src_h: float = BG_REGION.size.x * r.size.y / maxf(r.size.x, 1.0)
	for p: Vector2 in pts:
		var q: Vector2 = (p - r.position) / r.size
		uvs.append(Vector2(q.x * BG_REGION.size.x, BG_REGION.position.y + q.y * src_h) / _bg.get_size())
	draw_colored_polygon(pts, Color.WHITE, uvs, _bg)
	draw_colored_polygon(pts, Color(GameConfig.COLOR_CREAM, 0.34))
	# Birincinin arkasında duran, yumuşak ışık
	var mid: Vector2 = Vector2(size.x * 0.5, STAGE_H - BLOCK_H[0] - BUG_H[0] * 0.5)
	for i: int in range(6):
		draw_circle(mid, 128.0 - float(i) * 15.0, Color(1.0, 0.95, 0.72, 0.085), true, -1.0, true)


static func _round_rect(r: Rect2, rad: float) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var cs: Array[Vector2] = [r.position + Vector2(rad, rad), Vector2(r.end.x - rad, r.position.y + rad), r.end - Vector2(rad, rad), Vector2(r.position.x + rad, r.end.y - rad)]
	for c: int in range(4):
		for s: int in range(9):
			var a: float = PI + float(c) * PI * 0.5 + float(s) / 8.0 * PI * 0.5
			out.append(cs[c] + Vector2(cos(a), sin(a)) * rad)
	return out


func _column(i: int, r: Dictionary, mine: bool) -> Control:
	var filled: bool = not r.is_empty()
	var rank: int = int(r["rank"]) if filled else i + 1
	var tone: int = clampi(rank - 1, 0, 2)
	var top: float = STAGE_H - BLOCK_H[i]
	var col: Control = Control.new()
	col.name = "Step%d" % (i + 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bug: TextureRect = TextureRect.new()
	bug.name = "Bug"
	var cid: String = str(r.get("char", "klasik"))
	bug.texture = CharacterData.portrait_texture(cid if CharacterData.ALL_ORDER.has(cid) else "klasik")
	bug.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bug.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bug.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bug.anchor_right = 1.0
	bug.offset_top = top + FOOT_IN - BUG_H[i]
	bug.offset_bottom = top + FOOT_IN
	if not filled:
		bug.self_modulate = Color(0.16, 0.09, 0.05, 0.30)

	var block: Control = Control.new()
	block.name = "Block"
	block.set_anchors_preset(Control.PRESET_FULL_RECT)
	block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	block.draw.connect(func() -> void: _draw_block(block, top, tone, filled, mine))
	col.add_child(block)
	col.add_child(bug)

	if filled and rank == 1:
		var crown: TextureRect = TextureRect.new()
		crown.name = "Crown"
		crown.texture = load("res://assets/sprites/ui/suzgec_tac.png") as Texture2D
		crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var k: float = BUG_H[i] / 256.0
		var cs: Vector2 = Vector2(112.0, 64.0) * k
		var head: Vector2 = HEAD.get(cid, HEAD["klasik"]) as Vector2
		var cx: float = (head.x - 128.0) * k
		crown.anchor_left = 0.5
		crown.anchor_right = 0.5
		crown.offset_left = cx - cs.x * 0.5
		crown.offset_right = cx + cs.x * 0.5
		crown.offset_top = bug.offset_top + (head.y + 15.0) * k - cs.y
		crown.offset_bottom = crown.offset_top + cs.y
		crown.pivot_offset = cs * 0.5
		crown.rotation = -0.07
		col.add_child(crown)

	var num: Label = _text(col, str(rank), GameConfig.FS_BASE_BODY, true, top + LIP_H - 3.0, BADGE_R * 2.0)
	num.name = "Num"
	if filled:
		var sc: Label = _text(col, str(int(r["score"])), GameConfig.FS_BASE_H2 + 4, true, top + LIP_H + 32.0, 42.0)
		sc.name = "Score"
		var nm: Label = _text(col, BoardRules.display_name(r["ids"] as Vector3i), GameConfig.FS_BASE_SMALL, false, top + LIP_H + 74.0, BLOCK_H[i] - LIP_H - 78.0)
		nm.name = "Name"
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nm.add_theme_constant_override("line_spacing", -5)
		ComicUiHelper.fit_text(nm, GameConfig.FS_BASE_SMALL, 2, GameConfig.FS_BASE_TINY)
	return col


func _text(col: Control, t: String, fs: int, title: bool, y: float, h: float) -> Label:
	var l: Label = Label.new()
	l.text = t
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER if title else VERTICAL_ALIGNMENT_TOP
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ComicUiHelper.style_label(l, fs, GameConfig.COLOR_INK, title)
	l.anchor_right = 1.0
	l.offset_left = 8.0
	l.offset_right = -8.0
	l.offset_top = y
	l.offset_bottom = y + h
	col.add_child(l)
	return l


static func _draw_block(c: Control, top: float, tone: int, filled: bool, mine: bool) -> void:
	var w: float = c.size.x
	var face: StyleBoxFlat = StyleBoxFlat.new()
	face.bg_color = FACE[tone] if filled else FACE[tone].lerp(GameConfig.COLOR_CREAM, 0.55)
	face.border_color = Color("#3E8E3A") if mine else EDGE
	face.set_border_width_all(5 if mine else 3)
	face.corner_radius_top_left = 10
	face.corner_radius_top_right = 10
	c.draw_style_box(face, Rect2(3.0, top + 6.0, w - 6.0, STAGE_H - top + 12.0))
	# Yan gölge: basamak düz bir kutu gibi durmasın
	c.draw_rect(Rect2(w - 20.0, top + LIP_H + 4.0, 11.0, STAGE_H), Color(EDGE, 0.10))
	c.draw_rect(Rect2(11.0, top + LIP_H + 6.0, 6.0, STAGE_H), Color(1.0, 1.0, 1.0, 0.28))
	var lip: StyleBoxFlat = StyleBoxFlat.new()
	lip.bg_color = LIP[tone] if filled else LIP[tone].lerp(GameConfig.COLOR_CREAM, 0.55)
	lip.border_color = face.border_color
	lip.set_border_width_all(3)
	lip.set_corner_radius_all(8)
	c.draw_style_box(lip, Rect2(0.0, top, w, LIP_H + 4.0))
	var bc: Vector2 = Vector2(w * 0.5, top + LIP_H + BADGE_R - 3.0)
	c.draw_circle(bc, BADGE_R, EDGE, true, -1.0, true)
	c.draw_circle(bc, BADGE_R - 3.0, GameConfig.COLOR_CREAM, true, -1.0, true)
