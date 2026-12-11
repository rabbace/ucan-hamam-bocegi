extends Node
## Açılış animasyonundan kareler alır (store_output/intro_*.png). Elle önizleme aracı.

func _ready() -> void:
	AudioManager.set("intro_enabled", true)
	AudioManager.set("intro_seen", false)
	var intro: Node = (load("res://scenes/ui/Intro.tscn") as PackedScene).instantiate()
	get_tree().root.add_child.call_deferred(intro)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://store_output"))
	var times: Array[float] = [0.1, 0.6, 1.1, 1.6, 2.2, 3.0, 4.5, 6.0]
	var last: float = 0.0
	for i: int in range(times.size()):
		await get_tree().create_timer(times[i] - last).timeout
		last = times[i]
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://store_output/intro_%d.png" % i)
	get_tree().quit()
