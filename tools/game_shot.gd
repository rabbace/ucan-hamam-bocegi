extends Node
## Oyun içinden kareler alır (store_output/oyunici_*.png). Basit otomatik pilotla uçar.

var _gw: Node = null


func _ready() -> void:
	get_tree().root.set_meta(GameConfig.NO_TUTORIAL_META, true)
	NetworkManager.prepare_single_player_seed(777)
	NetworkManager.set("selected_char_id", "klasik")
	AudioManager.set("intro_seen", true)
	_gw = (load("res://scenes/game/GameWorld.tscn") as PackedScene).instantiate()
	get_tree().root.add_child.call_deferred(_gw)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://store_output"))
	var times: Array[float] = [3.0, 5.5, 8.0]
	var t: float = 0.0
	var shot: int = 0
	while shot < times.size():
		await get_tree().process_frame
		t += get_process_delta_time()
		_pilot()
		if t >= times[shot]:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("res://store_output/oyunici_%d.png" % shot)
			shot += 1
	get_tree().quit()


func _pilot() -> void:
	if _gw == null or not is_instance_valid(_gw):
		return
	var p: Node2D = _gw.get("local_player") as Node2D
	if p == null:
		return
	var target: float = GameConfig.PLAYER_START_Y
	for o: Node2D in (_gw.get("active_slippers") as Array):
		if is_instance_valid(o) and o.position.x > GameConfig.PLAYER_X - 60.0:
			target = float(o.get("gap_y")) + o.position.y
			break
	if (p.position.y > target + 25.0 and float(p.get("velocity_y")) > -50.0) or bool(_gw.get("_waiting_first_flap")):
		for pressed: bool in [true, false]:
			var ev: InputEventScreenTouch = InputEventScreenTouch.new()
			ev.position = get_viewport().get_visible_rect().size * Vector2(0.5, 0.6)
			ev.pressed = pressed
			Input.parse_input_event(ev)
