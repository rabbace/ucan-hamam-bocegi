class_name GameLogo
extends Control

## Faz 13B: oyunun tek logosu (açılış, menü ve paylaşım kartlarında aynısı).
## title_logo.png varsa onu çizer; yoksa kodla el yazısı afiş: iki satır "UÇAN / HAMAM BÖCEĞİ",
## krem dolgu, kahve kalın dış çizgi, harfler hafif farklı açılarda.
## "Ç" harfinin üstünde küçük bir böcek oturur ve antenlerini oynatır.

## true: antenler oynar ve logo hafifçe süzülür (paylaşım kartında false)
@export var animated: bool = true
@export var floating: bool = false

const LINE_1: String = "UÇAN"
const LINE_2: String = "HAMAM BÖCEĞİ"
## Türkçe dışında görsel (Türkçe yazılı) yerine oyunun o dildeki adı kodla çizilir (L10n.game_title);
## boşluklu ad en dengeli yerden iki satıra bölünür, satırlar genişliğe sığacak boyda.
## Arap yazısında harfler bitişik olduğu için satır tek parça çizilir (harf harf eğilmez).
const ROW_BASE_Y: Array[float] = [0.36, 0.82]
const ROW_FS: Array[float] = [0.30, 0.42]
const SINGLE_BASE_Y: float = 0.70
const SINGLE_FS: float = 0.50
const FIT_WIDTH: float = 0.96
const FILL: Color = Color("#F6EFE4")
const OUTLINE: Color = Color("#5B3A26")
const SHADOW: Color = Color(0.141, 0.086, 0.055, 0.28)
## Kod logosunda harf başına sabit açı (derece) ve dikey kayma: el yazısı afiş hissi
const TILTS: Array[float] = [-4.0, 3.0, -2.0, 5.0, -3.0, 2.0, -5.0, 4.0, -1.5, 3.5, -2.5, 1.5]
const BOBS: Array[float] = [0.0, -0.05, 0.03, -0.02, 0.04, -0.04, 0.02, 0.0, -0.03, 0.05, -0.01, 0.02]

var _tex: Texture2D = null
## Ana sayfa (yön A): kanatlı logo görseli; verilirse Türkçede onu çizer, "Ç" böceği çizilmez
var texture_override: Texture2D = null
## Diğer dillerde ana sayfa logosu: aynı kanatlar + turuncu/beyaz yazı (taslak A renkleri)
var _home_style: bool = false
var _wing_l: Texture2D = null
var _wing_r: Texture2D = null
var _fill_override: Array[Color] = []
var _t: float = 0.0
var _float_y: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if L10n.current() == L10n.LANG_TR and texture_override != null:
		_tex = texture_override
	elif L10n.current() == L10n.LANG_TR and ResourceLoader.exists(GameConfig.LOGO_TEXTURE_PATH):
		_tex = load(GameConfig.LOGO_TEXTURE_PATH) as Texture2D
	set_process(animated or floating)


## Sahne örneği oluşturur (yoksa betikten).
static func create(p_animated: bool = true, p_floating: bool = false) -> GameLogo:
	var logo: GameLogo = null
	if ResourceLoader.exists(GameConfig.LOGO_SCENE_PATH):
		var ps: PackedScene = load(GameConfig.LOGO_SCENE_PATH) as PackedScene
		if ps != null:
			logo = ps.instantiate() as GameLogo
	if logo == null:
		logo = GameLogo.new()
	logo.animated = p_animated
	logo.floating = p_floating
	return logo


func _process(_delta: float) -> void:
	# Ortak saat: intro'dan menüye geçerken süzülme ve antenler kesintisiz devam eder
	_t = float(Time.get_ticks_msec()) / 1000.0
	_float_y = sin(_t * GameConfig.LOGO_FLOAT_SPEED) * GameConfig.LOGO_FLOAT_AMP if floating else 0.0
	queue_redraw()


## Logonun çizildiği dikdörtgen (en-boy oranı korunur, ortalanır).
func content_rect() -> Rect2:
	var aspect: float = 0.3
	if _tex != null and _tex.get_width() > 0:
		aspect = float(_tex.get_height()) / float(_tex.get_width())
	elif texture_override != null and texture_override.get_width() > 0:
		aspect = float(texture_override.get_height()) / float(texture_override.get_width())
	var w: float = size.x
	var h: float = w * aspect
	if h > size.y:
		h = size.y
		w = h / aspect
	return Rect2((size.x - w) * 0.5, (size.y - h) * 0.5 + _float_y, w, h)


func _draw() -> void:
	var r: Rect2 = content_rect()
	if r.size.x <= 1.0:
		return
	if _tex != null:
		draw_texture_rect(_tex, r, false)
	elif texture_override != null:
		_draw_home_logo(r)
	else:
		_draw_code_logo(r)
	if texture_override != null and _tex == texture_override:
		return
	if _home_style:
		return
	var anchor: Vector2 = r.position + r.size * GameConfig.LOGO_C_ANCHOR
	_draw_bug(anchor, r.size.x * GameConfig.LOGO_BUG_SIZE_RATIO)


## Türkçe dışı ana sayfa logosu: üstte iki kanat, altında turuncu + beyaz iki satır.
func _draw_home_logo(r: Rect2) -> void:
	_home_style = true
	if _wing_l == null:
		_wing_l = load("res://assets/sprites/home/kanat_sol.png") as Texture2D
		_wing_r = load("res://assets/sprites/home/kanat_sag.png") as Texture2D
	var ww: float = r.size.x * 0.27
	if _wing_l != null:
		var wh: float = ww * float(_wing_l.get_height()) / float(_wing_l.get_width())
		draw_texture_rect(_wing_l, Rect2(r.position + Vector2(0.0, r.size.y * 0.02), Vector2(ww, wh)), false)
		draw_texture_rect(_wing_r, Rect2(r.position + Vector2(r.size.x - ww, r.size.y * 0.02), Vector2(ww, wh)), false)
	_fill_override = [Color("#FFB52E"), Color("#F3F6FA")]
	_draw_code_logo(Rect2(r.position + Vector2(r.size.x * 0.04, r.size.y * 0.12), r.size * Vector2(0.92, 0.88)))
	_fill_override = []


## Görsel yoksa: iki satır, harf harf eğik, kahve dış çizgi + gölge.
func _draw_code_logo(r: Rect2) -> void:
	var font: Font = AssetHelper.get_title_font()
	var idx: int = 0
	var lang: String = L10n.current()
	var lines: PackedStringArray = PackedStringArray([LINE_1, LINE_2]) if lang == L10n.LANG_TR else title_lines(L10n.game_title(), lang)
	var joined: bool = L10n.script_of(lang) == L10n.SCRIPT_ARABIC
	for li: int in range(lines.size()):
		var text: String = lines[li]
		var single: bool = lines.size() == 1
		var fs: int = int(r.size.y * (SINGLE_FS if single else ROW_FS[mini(li, 1)]))
		var w1: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if w1 > r.size.x * FIT_WIDTH:
			fs = maxi(8, int(float(fs) * r.size.x * FIT_WIDTH / w1))
		var total_w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var x: float = r.position.x + (r.size.x - total_w) * 0.5
		var base_y: float = r.position.y + r.size.y * (SINGLE_BASE_Y if single else ROW_BASE_Y[mini(li, 1)])
		if joined:
			_draw_logo_piece(font, text, Vector2(x + total_w * 0.5, base_y), deg_to_rad(TILTS[li] * 0.5), total_w, fs, li)
			continue
		for ch: String in text:
			var cw: float = font.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if ch != " ":
				var tilt: float = deg_to_rad(TILTS[idx % TILTS.size()])
				var bob: float = BOBS[idx % BOBS.size()] * float(fs)
				_draw_logo_piece(font, ch, Vector2(x + cw * 0.5, base_y + bob), tilt, cw, fs, li)
				idx += 1
			x += cw
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Bir harf (ya da bitişik yazıda tüm satır): pivot çevresinde eğik, gölge + kahve dış çizgi + krem dolgu.
func _draw_logo_piece(font: Font, text: String, pivot: Vector2, tilt: float, w: float, fs: int, line: int = 0) -> void:
	draw_set_transform(pivot, tilt, Vector2.ONE)
	var o: Vector2 = Vector2(-w * 0.5, 0.0)
	var fill: Color = FILL
	var outline: Color = OUTLINE
	var ow: int = maxi(6, fs / 7)
	if not _fill_override.is_empty():
		fill = _fill_override[mini(line, _fill_override.size() - 1)]
		outline = Color("#7A3A12")
		ow = maxi(8, fs / 5)
	draw_string(font, o + Vector2(0.0, float(fs) * 0.07), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, SHADOW)
	draw_string_outline(font, o, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ow, outline)
	draw_string(font, o, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, fill)


## Oyun adını büyük harfe çevirip (Türkçe/Azerice i → İ) en dengeli boşluktan iki satıra böler.
static func title_lines(title: String, lang: String) -> PackedStringArray:
	var t: String = title.strip_edges()
	if L10n.script_of(lang) != L10n.SCRIPT_ARABIC:
		if lang == L10n.LANG_TR or lang == "az":
			t = t.replace("i", "İ")
		t = t.to_upper()
	var words: PackedStringArray = t.split(" ", false)
	if words.size() < 2:
		return PackedStringArray([t])
	var best: int = 1
	var best_diff: int = 1 << 30
	for cut: int in range(1, words.size()):
		var a: String = " ".join(words.slice(0, cut))
		var b: String = " ".join(words.slice(cut))
		var diff: int = absi(a.length() - b.length())
		if diff < best_diff:
			best_diff = diff
			best = cut
	return PackedStringArray([" ".join(words.slice(0, best)), " ".join(words.slice(best))])


## "Ç" üstündeki küçük böcek: yan duran gövde, kanat çizgisi, bacaklar, iri göz ve oynayan antenler.
func _draw_bug(at: Vector2, s: float) -> void:
	var ink: Color = GameConfig.COLOR_INK
	var lw: float = maxf(1.5, s * 0.07)
	var breathe: float = 1.0 + (sin(_t * 3.1) * 0.04 if animated else 0.0)
	var body: Vector2 = at + Vector2(-s * 0.08, -s * 0.36)
	# Bacaklar harfin üstüne basar
	for i: int in range(3):
		var lx: float = body.x - s * 0.34 + float(i) * s * 0.3
		draw_line(Vector2(lx, body.y + s * 0.18), Vector2(lx - s * 0.08, at.y + s * 0.02), ink, lw * 0.8, true)
	# Gövde: yatık oval + kanat ayrımı
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(28):
		var a: float = TAU * float(i) / 28.0
		pts.append(body + Vector2(cos(a) * s * 0.55, sin(a) * s * 0.30 * breathe))
	draw_colored_polygon(pts, GameConfig.COLOR_BROWN)
	pts.append(pts[0])
	draw_polyline(pts, ink, lw, true)
	draw_line(body + Vector2(-s * 0.50, -s * 0.02), body + Vector2(s * 0.18, -s * 0.10), Color(1.0, 0.92, 0.8, 0.7), lw * 0.7, true)
	# Kafa (sağda) ve iri göz
	var head: Vector2 = body + Vector2(s * 0.60, -s * 0.08)
	draw_circle(head, s * 0.20, GameConfig.COLOR_BROWN.darkened(0.25))
	draw_arc(head, s * 0.20, 0.0, TAU, 18, ink, lw, true)
	draw_circle(head + Vector2(s * 0.07, -s * 0.04), s * 0.085, FILL)
	draw_circle(head + Vector2(s * 0.09, -s * 0.03), s * 0.04, ink)
	# Antenler: iki ayrı ritimde sallanır
	var a1: float = sin(_t * 5.2) * 0.28 if animated else 0.0
	var a2: float = sin(_t * 4.1 + 1.3) * 0.28 if animated else 0.0
	_antenna(head + Vector2(s * 0.04, -s * 0.16), 0.25 + a1, s, ink, lw)
	_antenna(head + Vector2(s * 0.10, -s * 0.12), 0.75 + a2, s, ink, lw)


## Anten: kafadan yukarı-ileri iki parça kavis, ucunda küçük top.
func _antenna(from: Vector2, ang: float, s: float, ink: Color, lw: float) -> void:
	var mid: Vector2 = from + Vector2.from_angle(-PI * 0.5 + ang) * s * 0.42
	var tip: Vector2 = mid + Vector2.from_angle(-PI * 0.5 + ang * 1.6 + 0.35) * s * 0.36
	draw_polyline(PackedVector2Array([from, mid, tip]), ink, lw * 0.75, true)
	draw_circle(tip, lw * 0.7, ink)
