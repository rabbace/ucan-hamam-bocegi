extends Node

## IOS_GECIS.md: iPhone önizlemesi ve dokunma alanı denetimi (masaüstünde).
## Sahneler ekran dışı bir SubViewport'ta iPhone'un gerçek piksel boyutunda (3x) çizilir; görünür alan
## oranı ve güvenli alan (Dynamic Island, ana ekran çizgisi) taklit edilir, Platform iOS gibi davranır.
## Çıktı: res://store_output/ios_<cihaz>_<ekran>.png (git dışı).
## Her ekranda görünen düğmeler denetlenir: 44 pt'den küçük dokunma alanı ve güvenli alana taşma.
## Kullanım (pencereli; başsız modda çizim olmaz):
##   Godot --path . --resolution 330x715 res://tools/IosPreview.tscn -- iphone15
##   (pencere cihazla aynı oranda olmalı: iphonese 375x667, iphone16promax 330x717)
## Kayıtları korumak için proje köküne geçici override.cfg (custom_user_dir_name) koy.

const DEVICES: Dictionary = {
	# ekran (pt), güvenli alan üst / alt boşluğu (pt)
	"iphone15": {"size": Vector2i(393, 852), "top": 59, "bottom": 34},
	"iphone16promax": {"size": Vector2i(440, 956), "top": 62, "bottom": 34},
	"iphonese": {"size": Vector2i(375, 667), "top": 20, "bottom": 0},
	# Karşılaştırma: tipik Android (20:9, durum çubuğu 24 dp); iOS dalları kapalı
	"android": {"size": Vector2i(360, 800), "top": 24, "bottom": 0},
}
const PIXEL_SCALE: int = 3
const MIN_TOUCH_PT: float = 44.0
const SETTLE_SEC: float = 1.2

var _dev: String = "iphone15"
var _nm: Node = null
var _vp: SubViewport = null
var _issues: int = 0
var _only: String = ""
var _lang: String = ""


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("IosPreview pencereli çalıştırılmalı.")
		get_tree().quit(1)
		return
	for a: String in OS.get_cmdline_user_args():
		if DEVICES.has(a):
			_dev = a
		elif a.begins_with("only="):
			_only = a.trim_prefix("only=")
		elif a.begins_with("lang="):
			_lang = a.trim_prefix("lang=")
	var d: Dictionary = DEVICES[_dev]
	var pt_size: Vector2i = d["size"] as Vector2i
	# Masaüstünde aspect.pc="keep"; telefonlardaki gibi expand olmalı
	get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	Platform.force_ios = _dev != "android"
	ComicUiHelper.sim_window_size = pt_size
	ComicUiHelper.sim_safe_area = Rect2i(0, int(d["top"]), pt_size.x, pt_size.y - int(d["top"]) - int(d["bottom"]))
	get_tree().root.set_meta(GameConfig.NO_TUTORIAL_META, true)
	var holder: Node = Node.new()
	holder.name = "IosPreviewHolder"
	get_tree().root.add_child.call_deferred(holder)
	await get_tree().process_frame
	get_tree().current_scene = holder
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(GameConfig.STORE_OUTPUT_DIR))
	_nm = get_node("/root/NetworkManager")
	var am: Node = get_node("/root/AudioManager")
	am.set("guide_seen", true)
	am.set("intro_seen", true)
	_nm.set("local_player_name", "Böcek")
	if not _lang.is_empty():
		L10n.apply(_lang)
	await _run()
	print("IOS_PREVIEW_DONE cihaz=%s sorun=%d" % [_dev, _issues])
	get_tree().quit(0)


func _run() -> void:
	if _only.is_empty() or _only == "menu":
		var menu: Node = await _open_scene(GameConfig.MENU_SCENE_PATH)
		await _shot(menu, "ana")
		menu.call("_open_mode_sheet")
		await _shot(menu, "modlar")
		ComicUiHelper.close_modal(menu.get_node_or_null("ModalPlay") as Control)
		await _wait(0.5)
		menu.call("_switch_tab", "shop")
		await _shot(menu, "pazar")
		# Kostümler: klasik böceğe bir kostüm alınmış ve giyilmiş gibi
		var mon: Node = get_node("/root/Monetization")
		var cid0: String = str(_nm.get("selected_char_id"))
		var sk0: String = "%s_kostum_1" % cid0
		if not (mon.get("unlocked_skins") as Array).has(sk0):
			(mon.get("unlocked_skins") as Array).append(sk0)
		mon.call("set_equipped_skin", cid0, sk0)
		var shp: Node = menu.find_child("ShopPage", true, false)
		if shp != null:
			shp.call("_open_tab", "kostumler")
			await _shot(menu, "kostumler")
		menu.call("_switch_tab", "home")
		await _shot(menu, "ana_kostum")
		mon.call("set_equipped_skin", cid0, "")
		menu.call("_open_daily_modal")
		await _shot(menu, "gunluk_odul")
		ComicUiHelper.close_modal(menu.get_node_or_null("ModalDaily") as Control)
		await _wait(0.5)
		menu.call("_switch_tab", "friends")
		await _shot(menu, "arkadaslar")
		menu.call("_switch_tab", "bugs")
		await _shot(menu, "bocekler")
		menu.call("_switch_tab", "quests")
		await _shot(menu, "gorevler")
		menu.call("_switch_tab", "home")
		# Ana sayfada seçili böcek değişince kahraman da değişir
		var prev_char: String = str(_nm.get("selected_char_id"))
		_nm.set("selected_char_id", "diva")
		menu.call("_refresh_profile")
		await _shot(menu, "ana_diva")
		_nm.set("selected_char_id", prev_char)
		menu.call("_refresh_profile")
		menu.call("_open_settings_modal")
		await _shot(menu, "ayarlar")
	if _only.is_empty() or _only == "lobby":
		# Botlarla Oyna lobisi (maç sonu dönüş) — 3 bot
		_nm.call("start_offline_bot_match", 3, GameConfig.BOT_DEFAULT_SKILL, false)
		var lob: Node = await _open_scene("res://scenes/ui/Lobby.tscn")
		await _shot(lob, "lobi")
		_nm.call("leave_game")
	if _only == "terlik":
		# Hayalet Terlik görseli (ekran ortasına yerleştirilip dönerken)
		_nm.set("selected_char_id", "klasik")
		_nm.call("prepare_single_player_seed", 777)
		var gw2: Node = await _open_scene("res://scenes/game/GameWorld.tscn")
		gw2.call("_spawn_ghost_slipper_projectile", 1, 560.0)
		var arr: Array = gw2.get("_active_ghost_slippers")
		(arr[arr.size() - 1] as Node2D).position.x = 470.0
		await _shot(gw2, "hayalet_terlik")
		_nm.call("leave_game")
	if _only.is_empty() or _only == "game":
		_nm.set("selected_char_id", "duktur")
		_nm.call("prepare_single_player_seed", 777)
		var gw: Node = await _open_scene("res://scenes/game/GameWorld.tscn")
		await _wait(4.0)
		await _shot(gw, "oyun")
		gw.set("score", 3)
		(gw.get("local_player") as Node).call("die", "terlik")
		await _wait(3.2)
		await _shot(gw, "elenme")
		_nm.call("leave_game")


## Sahneyi aç ve iPhone boyutlu SubViewport'a taşı (görünür alan = 720 genişlik, boy ekran oranından).
func _open_scene(path: String) -> Node:
	get_tree().change_scene_to_file(path)
	var sc: Node = null
	for i: int in range(600):
		await get_tree().process_frame
		sc = get_tree().current_scene
		if sc != null and sc.name != "IosPreviewHolder" and sc.is_node_ready():
			break
	var pt_size: Vector2i = DEVICES[_dev]["size"] as Vector2i
	if _vp != null and is_instance_valid(_vp):
		_vp.queue_free()
	_vp = SubViewport.new()
	_vp.size = pt_size * PIXEL_SCALE
	var w: float = float(GameConfig.VIEWPORT_WIDTH)
	_vp.size_2d_override = Vector2i(int(w), roundi(w * float(pt_size.y) / float(pt_size.x)))
	_vp.size_2d_override_stretch = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vp.disable_3d = true
	add_child(_vp)
	sc.get_parent().remove_child(sc)
	_vp.add_child(sc)
	for c: Node in sc.get_children():
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("GuideModal.gd"):
			c.queue_free()
	await _wait(SETTLE_SEC)
	return sc


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _shot(scene: Node, name: String) -> void:
	await _wait(SETTLE_SEC)
	for i: int in range(2):
		await RenderingServer.frame_post_draw
	var img: Image = _vp.get_texture().get_image()
	var file: String = "ios_%s_%s%s.png" % [_dev, name, "" if _lang.is_empty() else "_" + _lang]
	img.save_png(ProjectSettings.globalize_path(GameConfig.STORE_OUTPUT_DIR + file))
	_audit(scene, name)


## Görünen düğmelerin dokunma alanı (pt) ve güvenli alan taşması.
func _audit(scene: Node, screen: String) -> void:
	var vis: Vector2 = Vector2(_vp.size_2d_override)
	var d: Dictionary = DEVICES[_dev]
	var pt: float = float((d["size"] as Vector2i).x) / vis.x   # 1 kanvas birimi kaç pt
	var top: float = float(d["top"]) / pt
	var bottom: float = vis.y - float(d["bottom"]) / pt
	var seen: Dictionary = {}
	for n: Node in _all_nodes(scene):
		if not (n is BaseButton) or not (n as Control).is_visible_in_tree():
			continue
		var c: Control = n as Control
		if c.mouse_filter == Control.MOUSE_FILTER_IGNORE or _faded(c):
			continue
		var r: Rect2 = _clipped_rect(c)
		if r.size.x < 2.0 or r.size.y < 2.0:
			continue  # kaydırma alanının dışında / ekran dışı
		var full: Rect2 = c.get_global_rect()
		var label: String = _label_of(c)
		var key: String = "%s|%d|%d" % [label, int(full.position.x), int(full.position.y)]
		if seen.has(key):
			continue
		seen[key] = true
		var w_pt: float = full.size.x * pt
		var h_pt: float = full.size.y * pt
		var probs: PackedStringArray = []
		if w_pt < MIN_TOUCH_PT - 0.5 or h_pt < MIN_TOUCH_PT - 0.5:
			probs.append("küçük %dx%d pt" % [roundi(w_pt), roundi(h_pt)])
		if r.position.y < top - 0.5:
			probs.append("üst güvenli alana %d pt taşıyor" % roundi((top - r.position.y) * pt))
		if r.end.y > bottom + 0.5:
			probs.append("alt güvenli alana %d pt taşıyor" % roundi((r.end.y - bottom) * pt))
		if not probs.is_empty():
			_issues += 1
			print("SORUN [%s/%s] %s (%s): %s" % [_dev, screen, label, _short_path(c), ", ".join(probs)])


## Görünmez (saydam) dalda mı?
func _faded(c: Control) -> bool:
	var n: Node = c
	while n != null and n is CanvasItem:
		if (n as CanvasItem).modulate.a < 0.05 or (n as CanvasItem).self_modulate.a < 0.05:
			return true
		n = n.get_parent()
	return false


## Kırpan atalarla (ScrollContainer, clip_contents) kesişen görünür dikdörtgen.
func _clipped_rect(c: Control) -> Rect2:
	var r: Rect2 = c.get_global_rect()
	var vis: Rect2 = Rect2(Vector2.ZERO, Vector2(_vp.size_2d_override))
	r = r.intersection(vis)
	var n: Node = c.get_parent()
	while n != null:
		if n is Control and ((n as Control).clip_contents or n is ScrollContainer):
			r = r.intersection((n as Control).get_global_rect())
		n = n.get_parent()
	return r


func _label_of(c: Control) -> String:
	if c is Button and not (c as Button).text.is_empty():
		return (c as Button).text.replace("\n", " ")
	return str(c.name)


func _short_path(c: Control) -> String:
	var parts: PackedStringArray = []
	var n: Node = c
	while n != null and parts.size() < 4:
		if not str(n.name).begins_with("@"):
			parts.insert(0, str(n.name))
		n = n.get_parent()
	return "/".join(parts)


func _all_nodes(root: Node) -> Array[Node]:
	var out: Array[Node] = []
	for ch: Node in root.get_children():
		out.append(ch)
		out.append_array(_all_nodes(ch))
	return out
