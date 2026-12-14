extends Node

## 1.4.5: ekran klavyesi yazı alanını kapatmasın.
## Her karede odaklanan LineEdit/TextEdit'e bakar; ekran klavyesi açıksa ve alan klavyenin
## altında kalıyorsa alanın en üstteki Control atasını (sahne kökü ya da pencere/modal kökü)
## yeterince yukarı kaydırır. Klavye kapanınca ya da odak gidince eski yerine koyar.
## Autoload olarak yüklenir (project.godot); oyun sırasında odak olmadığı için iş yapmaz.

## Alanın altı ile klavyenin üstü arasında bırakılan boşluk (görünüm pikseli)
const MARGIN: float = 24.0
## Kaydırma yumuşatması (sn başına yaklaşma)
const EASE_SPEED: float = 18.0

## Test/masaüstü için: >= 0 ise gerçek klavye yüksekliği yerine bu (görünüm pikseli) kullanılır.
var debug_kb_height: float = -1.0

var _target: Control = null
var _base_y: float = 0.0
var _shift: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Alanı klavyenin üstünde tutmak için gereken yukarı kaydırma (0 = gerek yok).
static func needed_shift(field_rect: Rect2, visible_h: float, kb_h: float, margin: float = MARGIN) -> float:
	if kb_h <= 0.0:
		return 0.0
	var kb_top: float = visible_h - kb_h
	var over: float = field_rect.end.y + margin - kb_top
	if over <= 0.0:
		return 0.0
	# Alanın üstü ekranın dışına çıkmasın
	return minf(over, maxf(field_rect.position.y - margin, 0.0))


## Klavye yüksekliği görünüm pikseli cinsinden (pencere pikselinden ölçeklenir).
func keyboard_height() -> float:
	if debug_kb_height >= 0.0:
		return debug_kb_height
	if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return 0.0
	var kb_px: int = DisplayServer.virtual_keyboard_get_height()
	if kb_px <= 0:
		return 0.0
	var win_h: float = float(DisplayServer.window_get_size().y)
	# Sistem pencereyi zaten klavye kadar küçülttüyse (adjustResize) ayrıca kaydırma gerekmez
	if win_h <= float(DisplayServer.screen_get_size().y - kb_px) + 8.0:
		return 0.0
	var vis_h: float = get_viewport().get_visible_rect().size.y
	return float(kb_px) * (vis_h / maxf(win_h, 1.0))


func _process(delta: float) -> void:
	var focus: Control = get_viewport().gui_get_focus_owner()
	var is_text: bool = focus != null and (focus is LineEdit or focus is TextEdit) and focus.is_visible_in_tree()
	var kb_h: float = keyboard_height() if is_text else 0.0
	if not is_text or kb_h <= 0.0:
		_release(delta)
		return
	var root: Control = _top_control(focus)
	if root != _target:
		_restore_now()
		_target = root
		_base_y = root.position.y
		_shift = 0.0
	# Alanın kaydırılmamış konumu üzerinden hesapla (sallanma olmasın)
	var rect: Rect2 = focus.get_global_rect()
	rect.position.y += _shift
	var want: float = needed_shift(rect, get_viewport().get_visible_rect().size.y, kb_h)
	_shift = move_toward(_shift, want, maxf(absf(want - _shift) * minf(EASE_SPEED * delta, 1.0), 1.0))
	if is_instance_valid(_target):
		_target.position.y = _base_y - _shift


func _release(delta: float) -> void:
	if _target == null:
		return
	if not is_instance_valid(_target):
		_target = null
		_shift = 0.0
		return
	_shift = move_toward(_shift, 0.0, maxf(_shift * minf(EASE_SPEED * delta, 1.0), 1.0))
	_target.position.y = _base_y - _shift
	if _shift <= 0.0:
		_target = null


func _restore_now() -> void:
	if _target != null and is_instance_valid(_target):
		_target.position.y = _base_y
	_target = null
	_shift = 0.0


## Şu anki kaydırma (test için).
func current_shift() -> float:
	return _shift


static func _top_control(c: Control) -> Control:
	var top: Control = c
	var p: Node = c.get_parent()
	while p is Control:
		top = p as Control
		p = p.get_parent()
	return top
