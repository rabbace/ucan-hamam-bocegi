class_name GameTutorial
extends Node

## İlk oyunda aşamalı eğitim (yalnızca Tek Başına ve Günün Mutfağı). Mekanikler ilk
## karşılaşıldığı anda tek tek öğretilir:
##   1) Geri sayımdan sonra oyun başlamaz: "Ekrana dokun" balonu, oyuncu dokununca uçuş başlar.
##   2) İlk terlik ekrana girince aralığı gösteren "Arasından geç" ipucu.
##   3) Birkaç çift sonra yetenek hazırsa yetenek düğmesi, sonra KÜÇÜL düğmesi.
##   4) İlk güçlendirme, ilk karanlık evre ve her ani olayın ilk görülüşü.
## Oyun sırasındaki ipuçları karartmaz, dokunuşu kesmez, kısa sürede kendiliğinden kapanır.

## "Eğitimi geç"e basıldı (dokunma beklenirken)
signal skipped

## CI / ekran görüntüsü: başsız çalışmada da açık olsun
static var force_enable: bool = false
## CI: kayıtlı "görüldü" bilgisi okunmaz ve yazılmaz
static var test_mode: bool = false

var world: GameWorld = null
var _coach: CoachMarks = null
var _coach_key: String = ""
var _waiting_flap: bool = false
var _since_hint: float = 0.0
var _local_seen: Dictionary = {}


## Bu maçta eğitim açık mı: çok oyunculu (LAN, çevrimiçi, botlar) maçta hiç gösterilmez.
static func enabled_for_match() -> bool:
	if NetworkManager.is_multiplayer_match:
		return false
	if force_enable:
		return true
	return DisplayServer.get_name() != "headless" and not suppressed()


## Mağaza görüntüsü gibi araçlar kök düğüme meta koyarak turu ve eğitimi kapatır.
static func suppressed() -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	return tree != null and tree.root.has_meta(GameConfig.NO_TUTORIAL_META)


func _seen(key: String) -> bool:
	if _local_seen.has(key):
		return true
	return false if test_mode else AudioManager.has_seen_tip(key)


func _mark(key: String) -> void:
	_local_seen[key] = true
	if not test_mode:
		AudioManager.mark_tip_seen(key)


func needs_flap_step() -> bool:
	return enabled_for_match() and not _seen(GameConfig.TUT_FLAP_KEY)


func is_waiting_flap() -> bool:
	return _waiting_flap


func has_active_hint() -> bool:
	return _coach != null and is_instance_valid(_coach) and _coach.is_running()


func active_hint_key() -> String:
	return _coach_key if has_active_hint() else ""


## 1. adım: böceğin çevresi aydınlık, ekran hafif karanlık; dokunana kadar bekler.
func begin_flap_wait() -> void:
	_waiting_flap = true
	var cid: String = _char_id()
	var step: Dictionary = {
		"target": _player_rect,
		"char": cid,
		"title": "Kanat çırp!",
		"text": "Dokun, kanat çırp. Dokunmazsan düşersin.",
		"wait": true,
		"dim": GameConfig.COACH_GAME_DIM_ALPHA,
	}
	_open(GameConfig.TUT_FLAP_KEY, step, true, false)


## Oyuncu ilk kez dokundu: adım tamam, uçuş başlıyor.
func flap_done() -> void:
	if _waiting_flap:
		LocalStats.bump("tut_flap")
	_waiting_flap = false
	_mark(GameConfig.TUT_FLAP_KEY)
	_close_current()
	_since_hint = 0.0


## Maç başı / ölüm / sahne sıfırlanınca ekrandaki ipucu kapanır.
func clear() -> void:
	_waiting_flap = false
	_close_current()


## Uçuş sürerken her kare: sıradaki ipucunun koşulu oluştu mu?
func tick(delta: float) -> void:
	if world == null or not enabled_for_match() or _waiting_flap:
		return
	_since_hint += delta
	if has_active_hint() or _since_hint < GameConfig.TUT_HINT_GAP_SEC:
		return
	var lp: Area2D = world.local_player
	if lp == null or not is_instance_valid(lp) or lp.state != lp.State.ACTIVE or world.hud.is_end_panel_open():
		return
	if not _seen(GameConfig.TUT_GAP_KEY):
		var obs: Node2D = _first_upcoming_slipper()
		if obs != null:
			_show_gap_hint(obs)
		return
	if not _seen(GameConfig.TUT_ABILITY_KEY) and world.passed_pairs >= GameConfig.TUT_ABILITY_AFTER_PAIRS:
		if _button_ready("ability"):
			_show_button_hint(GameConfig.TUT_ABILITY_KEY, "ability", "aktif1")
		return
	if _seen(GameConfig.TUT_ABILITY_KEY) and not _seen(GameConfig.TUT_SHRINK_KEY) and world.passed_pairs >= GameConfig.TUT_SHRINK_AFTER_PAIRS:
		if _button_ready("shrink"):
			_show_button_hint(GameConfig.TUT_SHRINK_KEY, "shrink", "aktif2")


## İlk güçlendirme: tepsiyi gösterir. true dönerse eski şerit ipucu gösterilmez.
func on_powerup() -> bool:
	if not enabled_for_match() or _seen(GameConfig.TUT_POWERUP_KEY):
		return false
	var step: Dictionary = {
		"target": Callable(world.hud, "tutorial_target").bind("tray"),
		"title": "Güçlendirme kaptın!",
		"text": "Alttaki tepsiden dokunup kullan. Dondurma, Turbo, Mıknatıs seni kurtarır.",
		"auto_sec": GameConfig.TUT_HINT_SEC,
		"dim": GameConfig.COACH_HINT_DIM_ALPHA,
	}
	_open(GameConfig.TUT_POWERUP_KEY, step, false, true)
	return true


## Ani olayın ilk görülüşü: kısa açıklama (Annem Geldi'de KÜÇÜL düğmesi gösterilir).
func on_event(eid: String) -> bool:
	if not enabled_for_match() or _waiting_flap:
		return false
	var def: Dictionary = GameConfig.get_event_def(eid)
	var step: Dictionary = {
		"char": _char_id(),
		"title": str(def.get("name", "")),
		"text": str(def.get("intro", "")),
		"auto_sec": GameConfig.TUT_EVENT_HINT_SEC,
		"dim": GameConfig.COACH_HINT_DIM_ALPHA,
	}
	if eid == "annem":
		step["target"] = Callable(world.hud, "tutorial_target").bind("shrink")
	_open("event_" + eid, step, false, true)
	return true


## İlk karanlık evre: füze çizgisi uyarısı.
func on_dark_phase() -> void:
	if not enabled_for_match() or _waiting_flap or _seen(GameConfig.TUT_DARK_KEY):
		return
	var step: Dictionary = {
		"char": _char_id(),
		"title": "Şuraları aydınlat hele!",
		"text": "Karanlıkta füzeler çapraz gelir. Kırmızı çizgi füzenin yolu; çizgiden uzak dur.",
		"auto_sec": GameConfig.TUT_EVENT_HINT_SEC,
		"dim": GameConfig.COACH_HINT_DIM_ALPHA,
	}
	_open(GameConfig.TUT_DARK_KEY, step, false, true)


## "Eğitimi geç": tüm oyun ipuçları görüldü sayılır.
func skip_all() -> void:
	LocalStats.bump("tut_skip")
	for k: String in GameConfig.TUT_KEYS:
		_mark(k)
	var was_waiting: bool = _waiting_flap
	_waiting_flap = false
	if was_waiting:
		skipped.emit()


# ---------------------------------------------------------------------------
# İç işler
# ---------------------------------------------------------------------------

func _char_id() -> String:
	if world != null and world.local_player != null and is_instance_valid(world.local_player):
		return str(world.local_player.char_id)
	return NetworkManager.selected_char_id


## Yeni ipucu açar. priority: ekrandaki ipucunu kapatıp yerine geçer.
func _open(key: String, step: Dictionary, skippable: bool, priority: bool) -> void:
	if world == null:
		return
	if has_active_hint():
		if not priority:
			return
		_close_current()
	if key != GameConfig.TUT_FLAP_KEY:
		_mark(key)
	var c: CoachMarks = CoachMarks.new()
	c.name = "CoachHint"
	c.game_mode = true
	c.show_counter = false
	c.allow_skip = skippable
	c.skip_text = "Eğitimi geç"
	world.add_child(c)
	c.finished.connect(_on_coach_finished.bind(c))
	_coach = c
	_coach_key = key
	var steps: Array[Dictionary] = [step]
	c.start(steps)


func _close_current() -> void:
	if _coach != null and is_instance_valid(_coach):
		var c: CoachMarks = _coach
		_coach = null
		_coach_key = ""
		c.finish(true)
	_coach = null
	_coach_key = ""


func _on_coach_finished(completed: bool, c: CoachMarks) -> void:
	if c == _coach:
		_coach = null
		_coach_key = ""
		_since_hint = 0.0
	# Yalnızca "Eğitimi geç" düğmesi tamamlanmadan bitirir
	if not completed:
		skip_all()


func _player_rect() -> Variant:
	var lp: Area2D = world.local_player if world != null else null
	if lp == null or not is_instance_valid(lp):
		return null
	var c: Vector2 = lp.get_global_transform_with_canvas().origin
	var s: float = GameConfig.COACH_PLAYER_BOX
	return Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s))


## Oyuncunun önündeki, ekrana girmiş ilk terlik çifti.
func _first_upcoming_slipper() -> Node2D:
	var vis_w: float = world.get_viewport().get_visible_rect().size.x
	for obs: Node2D in world.active_slippers:
		if not is_instance_valid(obs) or bool(obs.get("passed")):
			continue
		var sx: float = obs.get_global_transform_with_canvas().origin.x
		if sx > GameConfig.PLAYER_X + GameConfig.COACH_PLAYER_BOX and sx < vis_w * GameConfig.TUT_GAP_SHOW_X_RATIO:
			return obs
	return null


func _show_gap_hint(obs: Node2D) -> void:
	var ref: WeakRef = weakref(obs)
	var step: Dictionary = {
		"target": _gap_rect.bind(ref),
		"until": _gap_passed.bind(ref),
		"place": "bottom",
		"char": _char_id(),
		"title": "Arasından geç!",
		"text": "Terliklerin arasından geç. Ne kadar yakından, o kadar çok puan.",
		"auto_sec": GameConfig.TUT_HINT_SEC,
		"dim": GameConfig.COACH_HINT_DIM_ALPHA,
	}
	_open(GameConfig.TUT_GAP_KEY, step, false, false)


func _button_ready(id: String) -> bool:
	var b: Control = world.hud.tutorial_target(id)
	if b == null or not b.is_visible_in_tree():
		return false
	return float(b.get("cooldown_remaining")) <= 0.0 and not bool(b.get("is_ability_active"))


func _show_button_hint(key: String, id: String, slot: String) -> void:
	var sk: Dictionary = CharacterData.get_skill(_char_id(), slot)
	var swipe: bool = AudioManager.control_scheme == "swipe"
	var how: String = ""
	if id == "ability":
		how = "Düğmeye dokun ya da yukarı kaydır." if swipe else "Düğmeye dokun ve dene."
	else:
		how = "Küçülüp dar aralıktan sıyrıl. Düğmeye dokun ya da aşağı kaydır." if swipe else "Küçülüp dar aralıktan sıyrıl. Düğmeye dokun ve dene."
	var title: String = "Yeteneğin hazır!" if id == "ability" else "KÜÇÜL"
	var skill_name: String = str(sk.get("name", ""))
	var text: String = tr(how) if skill_name.is_empty() else "%s: %s" % [tr(skill_name), tr(how)]
	var step: Dictionary = {
		"target": Callable(world.hud, "tutorial_target").bind(id),
		"until": _button_used.bind(id),
		"char": _char_id(),
		"title": title,
		"text": text,
		"auto_sec": GameConfig.TUT_HINT_SEC,
		"dim": GameConfig.COACH_HINT_DIM_ALPHA,
	}
	_open(key, step, false, false)


## İlk terlik çiftinin aralığı (ekran koordinatı); terlik yok olduysa null.
func _gap_rect(ref: WeakRef) -> Variant:
	var o: Node2D = ref.get_ref() as Node2D
	if o == null or not o.is_inside_tree():
		return null
	var gy: float = float(o.get("gap_y"))
	var gs: float = float(o.get("gap_size"))
	var top: Vector2 = o.get_global_transform_with_canvas() * Vector2(0.0, gy - gs * 0.5)
	var w: float = float(GameConfig.SLIPPER_SIZE.x)
	return Rect2(top.x - w * 0.5, top.y, w, gs)


func _gap_passed(ref: WeakRef) -> bool:
	var o: Node2D = ref.get_ref() as Node2D
	return o == null or bool(o.get("passed"))


## Düğme kullanıldı mı (yetenek açıldı ya da beklemeye girdi).
func _button_used(id: String) -> bool:
	var b: Control = world.hud.tutorial_target(id)
	if b == null or not is_instance_valid(b):
		return true
	return bool(b.get("is_ability_active")) or float(b.get("cooldown_remaining")) > 0.0
