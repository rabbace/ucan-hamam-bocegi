class_name TitleRibbon
extends Control

## Başlık etiketinin arkasına, yazının genişliğine göre uzayan kurdele çizer.
## Etiketin çocuğudur ve show_behind_parent ile yazının altında kalır; yerleşimi değiştirmez.
## Görsel: assets/sprites/ui/kurdele.png (sol/sağ uçlar sabit, orta şerit uzar).

const TEX_PATH: String = "res://assets/sprites/ui/kurdele.png"
## Doku genişliğine oranla uç bölgeleri (katlanan kuyruklar burada)
const CAP_RATIO: float = 0.155
const HEIGHT_MULT: float = 1.75
const SIDE_PAD_MULT: float = 0.55

static var _tex: Texture2D = null


static func texture() -> Texture2D:
	if _tex == null and ResourceLoader.exists(TEX_PATH):
		_tex = load(TEX_PATH) as Texture2D
	return _tex


func _ready() -> void:
	show_behind_parent = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lbl: Label = get_parent() as Label
	if lbl != null:
		lbl.resized.connect(queue_redraw)
		lbl.draw.connect(queue_redraw)


func _draw() -> void:
	var lbl: Label = get_parent() as Label
	var tex: Texture2D = texture()
	if lbl == null or tex == null or not lbl.visible:
		return
	var font: Font = lbl.get_theme_font("font")
	var fs: int = lbl.get_theme_font_size("font_size")
	var shown: String = tr(lbl.text) if lbl.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED else lbl.text
	if lbl.uppercase:
		shown = shown.to_upper()
	var text_w: float = minf(font.get_string_size(shown, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, size.x)
	var tw: float = float(tex.get_width())
	var th: float = float(tex.get_height())
	var h: float = float(fs) * HEIGHT_MULT
	var scale: float = h / th
	var cap_src: float = tw * CAP_RATIO
	var cap_w: float = cap_src * scale
	var mid_w: float = text_w + float(fs) * SIDE_PAD_MULT * 2.0 - cap_w * 0.6
	var total: float = mid_w + cap_w * 2.0
	var x0: float
	if lbl.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT:
		x0 = -cap_w * 0.7
	else:
		x0 = (size.x - total) * 0.5
	var y0: float = (size.y - h) * 0.5 + float(fs) * 0.06
	draw_texture_rect_region(tex, Rect2(x0, y0, cap_w, h), Rect2(0.0, 0.0, cap_src, th))
	draw_texture_rect_region(tex, Rect2(x0 + cap_w, y0, mid_w, h), Rect2(cap_src, 0.0, tw - cap_src * 2.0, th))
	draw_texture_rect_region(tex, Rect2(x0 + cap_w + mid_w, y0, cap_w, h), Rect2(tw - cap_src, 0.0, cap_src, th))
