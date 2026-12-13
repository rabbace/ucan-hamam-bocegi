class_name DeathFrameRecorder
extends Node

## Faz 11.3: Ölüm Karesi için hafif durum tamponu. Yerel oyuncu hayattayken belirli aralıkla
## yalnızca hafif sahne durumu (konum/engel/arka plan sözlüğü) bellekte tutar; oynanış sırasında
## GPU ekran görüntüsü alınmaz (kasma/FPS düşüşü oluşmaz). İki kare, oyuncu öldükten sonra
## Ölüm Karesi açıldığında DeathComicCard'ın offscreen SubViewport'unda tek seferde çizilir.

var active: bool = false
var interval: float = GameConfig.DEATH_CARD_CAPTURE_SEC
## Ölüm anı ve ~0.75 sn önceki kare (eski arayüzle uyumluluk için korunur; oynanışta null)
var death_frame: Image = null
var before_frame: Image = null
## Ölüm anı ve ~0.75 sn önceki sahne durumu (DeathComicCard offscreen çizimi için)
var death_state: Dictionary = {}
var before_state: Dictionary = {}
var has_death: bool = false
## Böceğin karedeki konumu (0..1); kart kareyi buna göre ortalar
var death_focus: Vector2 = Vector2(0.5, 0.5)
var before_focus: Vector2 = Vector2(0.5, 0.5)
## Böceğin ekrandaki konumunu (görünür alana oranla 0..1) veren işlev
var focus_source: Callable = Callable()
## Oynanış anındaki hafif sahne durumunu (Dictionary) döndüren işlev
var state_source: Callable = Callable()

var _timer: float = 0.0
var _time: float = 0.0
var _frames: Array[Dictionary] = [] # {t: float, state: Dictionary, focus: Vector2}


## Bu cihazda ölüm karesi kaydı yapılabilir mi (görüntü var ve ayar açık)?
static func capture_supported() -> bool:
	return DisplayServer.get_name() != "headless" and AudioManager.death_card_enabled


## Yeni maç: tamponu temizler, ayar açıksa hafif durum kaydına başlar.
func start() -> void:
	_frames.clear()
	death_frame = null
	before_frame = null
	death_state = {}
	before_state = {}
	has_death = false
	_time = 0.0
	_timer = 0.0
	interval = GameConfig.DEATH_CARD_CAPTURE_SEC
	active = AudioManager.death_card_enabled


## Kaydı durdurur ve tampon belleğini boşaltır (ölüm anı durumu korunur).
func stop() -> void:
	active = false
	_frames.clear()


func _process(delta: float) -> void:
	if not active:
		return
	_time += delta
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = interval
	if not capture_supported() or not state_source.is_valid():
		return
	var st: Dictionary = state_source.call() as Dictionary
	if st.is_empty():
		return
	_frames.append({"t": _time, "state": st, "focus": _frame_focus()})
	while _frames.size() > GameConfig.DEATH_CARD_BUFFER_FRAMES:
		_frames.pop_front()


## Ölüm anı: o anki sahne durumunu kaydeder ve ~0.75 sn önceki durumu seçer (GPU okuması yok).
func capture_death() -> void:
	if not active:
		return
	active = false
	has_death = true
	death_frame = null
	before_frame = null
	death_state = (state_source.call() as Dictionary) if (capture_supported() and state_source.is_valid()) else {}
	death_focus = _frame_focus()
	before_state = death_state
	before_focus = death_focus
	var want_t: float = _time - GameConfig.DEATH_CARD_BEFORE_SEC
	var best_d: float = INF
	for f: Dictionary in _frames:
		var d: float = absf(float(f["t"]) - want_t)
		if d < best_d:
			best_d = d
			before_state = f["state"] as Dictionary
			before_focus = f["focus"] as Vector2
	_frames.clear()


## Böceğin ekrandaki konumu (0..1).
func _frame_focus() -> Vector2:
	var r: Vector2 = Vector2(0.5, 0.5)
	if focus_source.is_valid():
		r = focus_source.call() as Vector2
	return r.clamp(Vector2.ZERO, Vector2.ONE)
