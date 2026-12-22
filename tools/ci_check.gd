extends Node

## CI ve yerel kontrol: tüm GDScript dosyalarını derler, ardından oyun sahnesini
## tek oyunculu modda birkaç saniye çalıştırır. Hata varsa çıkış kodu 1 olur.
## Kullanım: godot --headless res://tools/CiCheck.tscn

var _errors: int = 0


## Faz 12: gönderilen mesajları yakalayan Mahalle katmanı (ağsız birim testi)
class CiHub extends MahalleHub:
	var sent: Array = []

	func _send(_c: Dictionary, payload: Dictionary) -> void:
		sent.append(payload)

	## Son istek yanıtı (anlık bildirimler atlanır)
	func last() -> Dictionary:
		for i: int in range(sent.size() - 1, -1, -1):
			if str((sent[i] as Dictionary).get("op", "")) == "res":
				return sent[i] as Dictionary
		return {}


func _ready() -> void:
	_check_dir("res://")
	print("Script derleme kontrolü bitti. Hata sayısı: %d" % _errors)
	if _errors > 0:
		get_tree().quit(1)
		return
	_run_smoke_test.call_deferred()


func _check_dir(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name: String = dir.get_next()
	while not name.is_empty():
		if name.begins_with("."):
			name = dir.get_next()
			continue
		var full: String = path.path_join(name)
		if dir.current_is_dir():
			if name != "build" and name != "addons":
				_check_dir(full)
		elif name.ends_with(".gd"):
			var scr: Script = ResourceLoader.load(full) as Script
			if scr == null or not scr.can_instantiate():
				push_error("Derlenemedi: " + full)
				_errors += 1
		name = dir.get_next()
	dir.list_dir_end()


func _run_smoke_test() -> void:
	var packed: PackedScene = load("res://scenes/game/GameWorld.tscn") as PackedScene
	if packed == null:
		push_error("GameWorld sahnesi yüklenemedi")
		get_tree().quit(1)
		return
	var world: Node = packed.instantiate()
	get_tree().root.add_child(world)
	# Geri sayım + birkaç saniye uçuş
	for i: int in range(60 * 8):
		await get_tree().process_frame
	print("Duman testi bitti: GameWorld 8 sn hatasız çalıştı.")
	await _feature_checks(world)
	if is_instance_valid(world):
		world.queue_free()
		await get_tree().process_frame
	await _tour_checks(packed)
	_data_translation_checks()
	_ui_translation_checks()
	_l10n_po_checks()
	await _l10n_infra_checks()
	await _rtl_align_checks()
	await _audit64_checks()
	_ios_checks()
	await _v145_checks()
	get_tree().quit(0)


## #58: tanıtım turu (CoachMarks), menü turu ve ilk oyun eğitimi
func _tour_checks(game_packed: PackedScene) -> void:
	var keys: Array[String] = GameConfig.tour_reset_keys()
	if not keys.has(GameConfig.TOUR_MENU_KEY) or not keys.has(GameConfig.TUT_FLAP_KEY) or not keys.has("event_annem"):
		push_error("Tur sıfırlama anahtarları eksik")

	# CoachMarks: hedef bulunur, balon ekranda ve hedefle çakışmaz, bulunamayan hedef atlanır
	var holder: Control = Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_tree().root.add_child(holder)
	var vis: Rect2 = Rect2(Vector2.ZERO, holder.get_viewport().get_visible_rect().size)
	var btn: Button = Button.new()
	btn.position = Vector2(100.0, vis.size.y - 300.0)
	btn.size = Vector2(200.0, 80.0)
	holder.add_child(btn)
	var cm: CoachMarks = CoachMarks.new()
	get_tree().root.add_child(cm)
	var results: Array[bool] = []
	cm.finished.connect(func(c: bool) -> void: results.append(c))
	var steps: Array[Dictionary] = [
		{"target": func() -> Control: return btn, "title": "Bir", "text": "Hedefli adım"},
		{"target": func() -> Control: return null, "title": "İki", "text": "Hedefi olmayan adım atlanmalı"},
		{"title": "Üç", "text": "Hedefsiz ortada duran adım"},
	]
	cm.start(steps)
	for i: int in range(30):
		await get_tree().process_frame
	var br: Rect2 = cm.bubble_rect()
	if cm.current_index() != 0 or not cm.current_hole().intersects(btn.get_global_rect()):
		push_error("Spot ışığı hedefi bulamadı")
	if not vis.grow(1.0).encloses(br) or br.intersects(btn.get_global_rect()) or br.end.y > btn.position.y:
		push_error("Tur balonu ekrandan taşıyor ya da hedefin üstüne biniyor: %s" % str(br))
	cm.advance()
	await get_tree().create_timer(GameConfig.COACH_TARGET_WAIT_SEC + 0.4).timeout
	if cm.current_index() != 2:
		push_error("Hedefi bulunamayan tur adımı atlanmadı (adım %d)" % cm.current_index())
	cm.advance()
	await get_tree().process_frame
	if results != [true]:
		push_error("Tur bitiş sinyali hatalı: %s" % str(results))
	holder.queue_free()
	await get_tree().create_timer(GameConfig.COACH_FADE_SEC + 0.1).timeout

	# Menü turu: 8 adımın hepsi gerçek düğümü bulur, sonunda mod penceresi kapalı ve Ana Sayfa'dayız
	var menu: Control = (load(GameConfig.MENU_SCENE_PATH) as PackedScene).instantiate() as Control
	menu.set("tour_persist", false)
	get_tree().root.add_child(menu)
	for i: int in range(10):
		await get_tree().process_frame
	# Ayarlar'da satır var; tur Rehber'deki düğmeyle başlatılır
	menu.call("_open_settings_modal")
	await get_tree().process_frame
	var st_modal: Node = menu.find_child("ModalSettings", true, false)
	if st_modal == null or not _has_text(st_modal, "Tanıtım turunu tekrar oynat"):
		push_error("Ayarlar'da 'Tanıtım turunu tekrar oynat' yok")
	if st_modal != null:
		st_modal.queue_free()
	menu.call("_open_guide")
	await get_tree().process_frame
	var replay_btn: Button = menu.find_child("TourReplay", true, false) as Button
	if replay_btn == null:
		push_error("Rehberde tur düğmesi yok")
		menu.call("start_tour")
	else:
		replay_btn.pressed.emit()
	await get_tree().process_frame
	var tour: CoachMarks = menu.get("_tour") as CoachMarks
	if tour == null:
		push_error("Menü turu başlamadı")
	else:
		var found: int = 0
		var total: int = tour.step_count()
		for s: int in range(total):
			await get_tree().create_timer(0.45).timeout
			if not is_instance_valid(tour) or tour.current_index() != s:
				push_error("Menü turu %d. adımda kaydı" % (s + 1))
				break
			if tour.current_hole().size.x > 0.0:
				found += 1
			else:
				push_error("Menü turu %d. adımın hedefi bulunamadı" % (s + 1))
			tour.advance()
		await get_tree().create_timer(0.4).timeout
		if bool(menu.call("is_tour_running")) or str(menu.call("current_tab")) != "home":
			push_error("Menü turu düzgün bitmedi")
		var sheet: Node = menu.find_child("ModalPlay", true, false)
		if sheet != null and not sheet.has_meta("_closing"):
			push_error("Tur bitince mod penceresi açık kaldı")
		print("Menü turu: %d / %d adımın hedefi bulundu." % [found, total])
	menu.queue_free()
	await get_tree().process_frame

	# İlk oyun eğitimi: geri sayımdan sonra dokunma beklenir, kaplama dokunuşu oyuna geçirir
	GameTutorial.force_enable = true
	GameTutorial.test_mode = true
	NetworkManager.is_multiplayer_match = false
	var gw: GameWorld = game_packed.instantiate() as GameWorld
	get_tree().root.add_child(gw)
	await get_tree().create_timer(GameConfig.COUNTDOWN_STEP_SEC * 4.0 + 0.8).timeout
	if not bool(gw.get("_waiting_first_flap")) or gw.match_active:
		push_error("Eğitim: ilk dokunuş beklenmiyor")
	if gw.tutorial.active_hint_key() != GameConfig.TUT_FLAP_KEY:
		push_error("Eğitim: 'Ekrana dokun' balonu yok")
	var hint: Node = gw.find_child("CoachHint", true, false)
	if hint == null or (hint.get_node("CoachRoot") as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE:
		push_error("Eğitim kaplaması dokunuşu kesiyor")
	# Ekranın ortasına sol tık: kaplamadan geçip uçuşu başlatmalı
	var press: InputEventMouseButton = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = vis.get_center()
	press.global_position = vis.get_center()
	Input.parse_input_event(press)
	var release: InputEventMouseButton = press.duplicate() as InputEventMouseButton
	release.pressed = false
	Input.parse_input_event(release)
	for i: int in range(6):
		await get_tree().process_frame
	if not gw.match_active or bool(gw.get("_waiting_first_flap")):
		push_error("Eğitim: dokunuş uçuşu başlatmadı")
	# Solak / sağlak: yetenek düğmesi hedefi doğru yarıda
	var hud_node: CanvasLayer = gw.hud
	var prev_left: bool = AudioManager.left_handed
	for lefty: bool in [true, false]:
		AudioManager.left_handed = lefty
		hud_node.call("_relayout_hud")
		var ab: Control = hud_node.call("tutorial_target", "ability") as Control
		if ab == null or (ab.get_global_rect().get_center().x < vis.size.x * 0.5) != lefty:
			push_error("Eğitim hedefi el ayarına uymuyor (solak=%s)" % str(lefty))
	AudioManager.left_handed = prev_left
	hud_node.call("_relayout_hud")
	# Ani olay ve güçlendirme ipuçları bir kez çıkar
	if not gw.tutorial.on_event("annem") or gw.tutorial.active_hint_key() != "event_annem":
		push_error("Eğitim: ani olay açıklaması çıkmadı")
	if not gw.tutorial.on_powerup() or gw.tutorial.on_powerup():
		push_error("Eğitim: güçlendirme ipucu bir kez çıkmalı")
	# Çok oyunculuda eğitim yok
	NetworkManager.is_multiplayer_match = true
	if GameTutorial.enabled_for_match():
		push_error("Eğitim çok oyunculu maçta açık")
	NetworkManager.is_multiplayer_match = false
	gw.queue_free()
	GameTutorial.force_enable = false
	GameTutorial.test_mode = false
	await get_tree().process_frame
	print("Tanıtım turu kontrolleri bitti.")


## Faz 10 özelliklerini doğrudan çağırarak çalışma zamanı hatası olup olmadığını dener.
func _feature_checks(world: Node) -> void:
	# 10.1: tüm ikonlar (dosyadan ve yedek çizimden) üretilebiliyor mu
	var ids: Array[String] = []
	for k: Variant in GameConfig.POWERUP_DEFS.keys():
		ids.append(str(k))
	for k: Variant in GameConfig.TAUNT_DEFS.keys():
		ids.append(str(k))
	for k: Variant in GameConfig.SIGNATURE_DEFS.keys():
		ids.append(str(k))
	ids.append(GameConfig.MYSTERY_ITEM_ID)
	for id: String in ids:
		if IconFactory.item_icon(id) == null:
			push_error("İkon yok: " + id)
		if IconFactory._draw_icon(id) == null:
			push_error("Yedek ikon çizilemedi: " + id)
	for cid: String in CharacterData.ALL_ORDER:
		if GameConfig.get_signature_for(cid).is_empty():
			push_error("İmza ödülü yok: " + cid)

	# 10.2: her imza ödülünü yerel oyuncuyla kullan
	var hud: Node = world.get("hud") as Node
	var player: Node = world.get("local_player") as Node
	if hud != null and player != null:
		for cid: String in CharacterData.ALL_ORDER:
			player.call("load_character", cid)
			var sig: String = GameConfig.get_signature_for(cid)
			player.set("state", 1)
			player.set("position", Vector2(GameConfig.PLAYER_X, 600.0))
			world.set("match_active", true)
			hud.call("add_powerup", sig)
			world.call("_on_powerup_slot_pressed", 0)
			for i: int in range(20):
				await get_tree().process_frame
		print("İmza ödülleri denendi: %d karakter" % CharacterData.ALL_ORDER.size())

		# 10.3: ölüm paneli, mini portre, sıralama
		hud.call("show_death_panel", 12, "plaza", "ust_engel")
		hud.call("show_mini_portrait", "deli")
		var results: Array = [
			{"rank": 1, "peer_id": 1, "name": "Ben", "char_id": "diva", "score": 9, "display_time": 70.0},
			{"rank": 2, "peer_id": 2, "name": "Sen", "char_id": "usta", "score": 4, "display_time": 50.0},
		]
		hud.call("show_results_ranking", results, 1, true)
		for i: int in range(60):
			await get_tree().process_frame
		print("Portre ekranları denendi.")
		hud.call("update_rematch", [1, -1], 3, GameConfig.REMATCH_STATE_TIMEOUT, 0.0, 1, true)
	_faz11_checks()
	await _faz11b_checks(world)
	await _faz11c_checks(world)
	await _faz11d_checks(world)
	await _faz12_checks()
	await _faz12cd_checks()
	await _faz13a_checks()
	await _faz13b_checks()
	_online_flag_checks()
	_difficulty_checks()


## Çevrimiçi kapalıyken: davet görevi hiç çıkmaz, Mahalle bağlantı açmaz.
func _online_flag_checks() -> void:
	if GameConfig.ONLINE_ENABLED:
		return
	for d_i: int in range(60):
		var day: String = "2026-%02d-%02d" % [1 + d_i / 28, 1 + d_i % 28]
		for t: Dictionary in GameConfig.pick_daily_tasks(day):
			if str(t["id"]) == "davet":
				push_error("Çevrimiçi kapalıyken davet görevi çıktı: " + day)
	var mh: Node = get_node_or_null("/root/Mahalle")
	if mh != null:
		mh.call("activate")
		if int(mh.get("link_state")) != 0:
			push_error("Çevrimiçi kapalıyken Mahalle bağlantı açmaya çalıştı")
	print("Çevrimiçi kapalı kontrolleri bitti.")


## Zorluk: Normal eski değerlerle aynı, Kolay/Zor beklenen yönde, aralık tabanın altına inmez.
func _difficulty_checks() -> void:
	for lv: int in [1, 3, 6, 9]:
		var base: Dictionary = GameConfig.get_level_config(lv)
		var n: Dictionary = GameConfig.get_level_config_for(lv, GameConfig.DIFFICULTY_NORMAL)
		var e: Dictionary = GameConfig.get_level_config_for(lv, GameConfig.DIFFICULTY_EASY)
		var h: Dictionary = GameConfig.get_level_config_for(lv, GameConfig.DIFFICULTY_HARD)
		if n != base:
			push_error("Zorluk: Normal seviye %d ayarı değişmiş" % lv)
		if not (float(e["speed"]) < float(n["speed"]) and float(h["speed"]) > float(n["speed"])):
			push_error("Zorluk: hız sırası yanlış (seviye %d)" % lv)
		if not (float(e["gap"]) > float(n["gap"]) and float(h["gap"]) <= float(n["gap"])):
			push_error("Zorluk: aralık sırası yanlış (seviye %d)" % lv)
		if float(h["gap"]) < minf(float(n["gap"]), GameConfig.DIFFICULTY_GAP_FLOOR) - 0.01:
			push_error("Zorluk: zor aralık tabanın altında (seviye %d)" % lv)
	var tn: ObstacleTimeline = ObstacleTimeline.new()
	tn.generate(424242, false)
	var th: ObstacleTimeline = ObstacleTimeline.new()
	th.difficulty = GameConfig.DIFFICULTY_HARD
	th.generate(424242, false)
	if th.distance_at(60.0) <= tn.distance_at(60.0):
		push_error("Zorluk: zor parkur daha hızlı akmıyor")
	print("Zorluk kontrolleri bitti.")


## Faz 11A: bot planı deterministik mi, beceri seviyeleri mantıklı mı, ters mesafe hesabı doğru mu.
func _faz11_checks() -> void:
	var tl: ObstacleTimeline = ObstacleTimeline.new()
	tl.generate(123456, true)
	var t_probe: float = 42.0
	if absf(tl.time_at_distance(tl.distance_at(t_probe)) - t_probe) > 0.01:
		push_error("time_at_distance ters hesap hatalı")
	var tl2: ObstacleTimeline = ObstacleTimeline.new()
	tl2.generate(123456, true)
	for bi: int in range(1, 5):
		var a: BotPlanner = BotPlanner.new()
		a.setup(tl, 123456, bi, "mahalleli", 0)
		var b: BotPlanner = BotPlanner.new()
		b.setup(tl2, 123456, bi, "mahalleli", 0)
		if a.death_pair != b.death_pair or absf(a.death_time - b.death_time) > 0.0001 or absf(a.y_at(10.0) - b.y_at(10.0)) > 0.0001:
			push_error("Bot planı deterministik değil (bot %d)" % bi)
	var sums: Dictionary = {}
	for sk: String in GameConfig.BOT_SKILLS:
		var total: float = 0.0
		for sd: int in range(40):
			var tlx: ObstacleTimeline = ObstacleTimeline.new()
			tlx.generate(1000 + sd, true)
			var pl: BotPlanner = BotPlanner.new()
			pl.setup(tlx, 1000 + sd, 1 + sd % 4, sk, 0)
			total += float(pl.death_level())
		sums[sk] = total / 40.0
	print("Bot ortalama ölüm seviyesi: %s" % str(sums))
	if not (float(sums["acemi"]) < float(sums["mahalleli"]) and float(sums["mahalleli"]) < float(sums["usta"])):
		push_error("Bot beceri sıralaması bozuk")
	var capped: BotPlanner = BotPlanner.new()
	capped.setup(tl, 123456, 1, "usta", GameConfig.BOT_NEWBIE_CAP_LEVEL)
	if capped.death_level() > GameConfig.BOT_NEWBIE_CAP_LEVEL:
		push_error("Yeni oyuncu sınırı çalışmıyor")
	print("Faz 11 bot kontrolleri bitti.")


## Faz 11B: görev seed'i (aynı tarih = aynı 3 görev), havuz, seri tarihleri, ölüm karesi (headless yedek).
func _faz11b_checks(world: Node) -> void:
	var known_events: Array[String] = ["scare", "pass", "close", "combo", "shrink", "mystery", "box", "missile_survive",
		"level", "taunt", "invite", "share_card", "play", "play_mp", "win", "ability", "play_char", "survive",
		"powerup_use", "signature", "daily_kitchen", "same_course", "rematch", "chat", "ghost_slipper", "annem_escape"]
	if GameConfig.DAILY_TASKS.size() < 25:
		push_error("Görev havuzu 25'ten az: %d" % GameConfig.DAILY_TASKS.size())
	var seen_ids: Array[String] = []
	for d: Dictionary in GameConfig.DAILY_TASKS:
		var tid: String = str(d["id"])
		if seen_ids.has(tid):
			push_error("Görev kimliği tekrar: " + tid)
		seen_ids.append(tid)
		if not known_events.has(str(d["event"])):
			push_error("Bilinmeyen görev olayı: " + str(d["event"]))
		if (d["n"] as Array).size() != (d["rewards"] as Array).size():
			push_error("Görev n/ödül sayısı uyuşmuyor: " + tid)
		for r: Variant in (d["rewards"] as Array):
			if int(r) < 30 or int(r) > 80:
				push_error("Görev ödülü 30-80 dışında: " + tid)
	# Aynı tarih her zaman aynı 3 görevi vermeli
	var a: Array[Dictionary] = GameConfig.pick_daily_tasks("2026-11-17")
	var b: Array[Dictionary] = GameConfig.pick_daily_tasks("2026-11-17")
	if a.size() != GameConfig.DAILY_TASK_COUNT or str(a) != str(b):
		push_error("Görev seed'i deterministik değil: %s / %s" % [str(a), str(b)])
	var distinct_days: Dictionary = {}
	for day: int in range(1, 29):
		var ds: String = "2026-02-%02d" % day
		var lst: Array[Dictionary] = GameConfig.pick_daily_tasks(ds)
		if lst.size() != GameConfig.DAILY_TASK_COUNT:
			push_error("Gün %s için 3 görev çıkmadı" % ds)
		var ids: Array[String] = []
		for t: Dictionary in lst:
			if ids.has(str(t["id"])):
				push_error("Aynı gün aynı görev iki kez: " + ds)
			ids.append(str(t["id"]))
		ids.sort()
		distinct_days[",".join(ids)] = true
		if str(GameConfig.pick_daily_surprise(ds)) != str(GameConfig.pick_daily_surprise(ds)):
			push_error("Günün Sürprizi deterministik değil")
	if distinct_days.size() < 10:
		push_error("Görevler günden güne yeterince değişmiyor: %d farklı liste" % distinct_days.size())
	print("Görev seed'i: 2026-11-17 -> %s" % str(a))
	# Gün farkı (ay ve yıl geçişi)
	if GameConfig.date_to_day_number("2026-03-01") - GameConfig.date_to_day_number("2026-02-28") != 1:
		push_error("Gün farkı hesabı hatalı (ay geçişi)")
	if GameConfig.date_to_day_number("2027-01-01") - GameConfig.date_to_day_number("2026-12-31") != 1:
		push_error("Gün farkı hesabı hatalı (yıl geçişi)")
	# Ses efekti yazısı ölüm sebebine göre
	if GameConfig.death_card_sfx("fuze") != "BUMM!" or GameConfig.death_card_sfx("tavan") != "DONK!" or GameConfig.death_card_sfx("hayalet_terlik") != "İNTİKAM!":
		push_error("Ölüm Karesi ses efekti eşlemesi hatalı")
	# Ölüm Karesi: headless'ta yakalama yok, kart yedek kareyle kurulabiliyor
	var rec: DeathFrameRecorder = DeathFrameRecorder.new()
	world.add_child(rec)
	rec.start()
	for i: int in range(20):
		await get_tree().process_frame
	rec.capture_death()
	if AudioManager.death_card_enabled and not rec.has_death:
		push_error("Ölüm Karesi ölüm kaydı yok")
	if DisplayServer.get_name() == "headless" and rec.death_frame != null:
		push_error("Headless'ta ekran yakalanmamalıydı")
	var maker: DeathComicCard = DeathComicCard.new()
	world.add_child(maker)
	var holder: Control = Control.new()
	maker.add_child(holder)
	maker.build_into(holder, {"before": null, "death": null, "cause": "terlik", "char_id": "diva", "line": "Ayy!", "score": 7, "narration": "Gece 03:12. Mutfak sessiz…"})
	var img: Image = await maker.render({"cause": "zemin", "char_id": "klasik", "score": 3})
	if DisplayServer.get_name() == "headless" and img != null:
		push_error("Headless'ta kart PNG'si üretilmemeliydi")
	# Durumdan çizim: kostüm rengi, sprite ofseti ve dondurulmuş aralık (tek kez genişlemeli)
	var skin_k: String = "klasik_kostum_1"
	if CharacterData.skin_info(skin_k).is_empty():
		push_error("Test kostümü tanımsız: " + skin_k)
	var fake_state: Dictionary = {
		"vis_size": Vector2(720.0, 1280.0),
		"bg_id": NetworkManager.selected_bg_id,
		"obstacles": [{"x": 300.0, "gap_y": 640.0, "gap_size": 390.0, "base_gap_size": 300.0,
			"top_y": 10.0, "bot_y": 20.0, "is_frozen": true}],
		"players": [{"pos": Vector2(200.0, 600.0), "player_scale": Vector2(2.0, 2.0), "sprite_scale": Vector2(0.5, 0.5),
			"sprite_pos": Vector2(4.0, -6.0), "skin_key": skin_k, "char_id": "klasik"}],
	}
	var st_holder: Control = Control.new()
	st_holder.size = Vector2(360.0, 360.0)
	maker.add_child(st_holder)
	maker._fill_from_state(st_holder, fake_state, Vector2(0.5, 0.5))
	var st_world: Node2D = st_holder.get_child(0) as Node2D
	var st_obs: Node = null
	var st_psp: Sprite2D = null
	for c: Node in st_world.get_children():
		if c.has_method("set_frozen"):
			st_obs = c
		elif c.get_node_or_null("Sprite") != null:
			st_psp = c.get_node("Sprite") as Sprite2D
	if st_obs == null or not bool(st_obs.get("is_frozen")):
		push_error("Ölüm Karesi durum çizimi: dondurulmuş engel yok")
	elif absf(float(st_obs.get("_base_gap_size")) - 300.0) > 0.01:
		push_error("Ölüm Karesi dondurma aralığı iki kez genişledi: taban %.1f" % float(st_obs.get("_base_gap_size")))
	if st_psp == null:
		push_error("Ölüm Karesi durum çizimi: oyuncu sprite'ı yok")
	else:
		var want: Vector2 = Vector2(200.0, 600.0) + Vector2(4.0, -6.0) * 2.0
		if st_psp.global_position.distance_to(st_world.global_position + want * st_world.scale) > 0.5:
			push_error("Ölüm Karesi sprite ofseti hatalı: %s" % str(st_psp.global_position))
		if not skin_k.is_empty() and st_psp.material == null:
			push_error("Ölüm Karesi kostüm rengi uygulanmadı: " + skin_k)
		if st_psp.get_parent().get_node_or_null("CharacterRig") == null:
			push_error("Ölüm Karesi kanat/bacak iskeleti yok")
	maker.queue_free()
	rec.queue_free()
	var hud: Node = world.get("hud") as Node
	if hud != null:
		hud.call("_on_quest_progressed", "Görev: 7/10 kişi korkutuldu", false)
		hud.call("_on_quest_progressed", "Görev: 10/10 kişi korkutuldu", true)
	print("Faz 11B kontrolleri bitti.")


## Faz 11C: insan tipleri ve ani olaylar (aynı seed = aynı çıktı; 45 sn, füze çakışmaması, seviye kuralları),
## sis duvarlı bot planı determinizmi, albüm eşikleri ve olay oynatıcısının çalışma zamanı.
func _faz11c_checks(world: Node) -> void:
	var counts: Dictionary = {}
	var fog_deaths: int = 0
	var types_seen: Dictionary = {}
	for sd: int in range(1, 41):
		var a: ObstacleTimeline = ObstacleTimeline.new()
		a.generate(5000 + sd * 7, true)
		var b: ObstacleTimeline = ObstacleTimeline.new()
		b.generate(5000 + sd * 7, true)
		if _event_sig(a) != _event_sig(b):
			push_error("Olay zamanlaması deterministik değil (seed %d)" % (5000 + sd * 7))
		var prev_end: float = -1000.0
		var prev_ev_start: float = -1000.0
		var boss_levels: Array[int] = []
		for ev: Dictionary in a.events:
			var eid: String = str(ev["id"])
			var st: float = float(ev["start_time"])
			var en: float = float(ev["end_time"])
			counts[eid] = int(counts.get(eid, 0)) + 1
			if st - prev_ev_start < GameConfig.EVENT_MIN_GAP_SEC - 0.001:
				push_error("İki olayın başlangıçları arası 45 sn'den kısa: %.1f -> %.1f" % [prev_ev_start, st])
			if st - prev_end < GameConfig.EVENT_MIN_END_GAP_SEC - 0.001:
				push_error("Olay bitişinden sonra nefes payı kısa: %.1f -> %.1f" % [prev_end, st])
			prev_end = en
			prev_ev_start = st
			for ph: Dictionary in a.dark_phases:
				if st < float(ph["end_time"]) and en > float(ph["start_time"]):
					push_error("Olay füze evresiyle çakışıyor: %s %.1f" % [eid, st])
			var lv: int = a._level_at_time(st)
			if eid != "belediye" and lv < int(GameConfig.get_event_def(eid)["min_level"]):
				push_error("Olay seviyesi düşük: %s seviye %d" % [eid, lv])
			if eid == "belediye":
				boss_levels.append(int(ev["level"]))
				if not GameConfig.is_boss_level(int(ev["level"])):
					push_error("Belediye yanlış seviyede: %d" % int(ev["level"]))
		if not boss_levels.has(GameConfig.EVENT_BOSS_FIRST_LEVEL):
			push_error("Seviye 5'te Belediye İlaçlıyor yok (seed %d)" % (5000 + sd * 7))
		# Sis duvarları: delik sınırlar içinde, art arda erişilebilir, bölgede normal engel yok
		var prev_hole: float = -1.0
		var prev_start: float = -1.0
		for w: Dictionary in a.fog_walls:
			var hy: float = float(w["hole_y"])
			var hole_lo: float = GameConfig.GAP_TOP_EDGE_MIN + GameConfig.EVENT_FOG_HOLE * 0.5
			var hole_hi: float = GameConfig.GAP_BOTTOM_EDGE_MAX - GameConfig.EVENT_FOG_HOLE * 0.5
			if hy < hole_lo - 0.01 or hy > hole_hi + 0.01:
				push_error("Sis deliği ekran dışında: %.1f" % hy)
			if float(w["event_start"]) == prev_start and absf(hy - prev_hole) > GameConfig.EVENT_FOG_MAX_DELTA_Y + 0.01:
				push_error("Sis delikleri arası fazla dik")
			prev_hole = hy
			prev_start = float(w["event_start"])
			for s: Dictionary in a.slippers:
				if absf(float(s["distance"]) - float(w["distance"])) < GameConfig.EVENT_FOG_CLEAR_BEFORE_PX - 1.0:
					push_error("Sis duvarının yanında normal engel var")
					break
		# Elektrik: o sırada gelen engellerin aralığı +40 (parkurda birden çok elektrik olayı olabilir)
		for i: int in range(a.slippers.size()):
			var sl: Dictionary = a.slippers[i]
			var inside: bool = false
			for ev: Dictionary in a.events:
				if str(ev["id"]) == "elektrik" and float(sl["distance"]) >= float(ev["start_dist"]) and float(sl["distance"]) <= float(ev["end_dist"]):
					inside = true
					break
			if inside != bool(sl.get("elec", false)) or (inside and absf(float(sl["gap_size"]) - float(b.slippers[i]["gap_size"])) > 0.001):
				push_error("Elektrik aralık bonusu tutarsız (seed %d, engel %d)" % [5000 + sd * 7, i])
		# İnsan tipleri: seviyeye uygun ve herkeste aynı
		for i: int in range(a.slippers.size()):
			var sl: Dictionary = a.slippers[i]
			for k: String in ["top_type", "bottom_type"]:
				var tid: String = str(sl[k])
				types_seen[tid] = true
				if int(GameConfig.get_person(tid)["level"]) > int(sl["level"]):
					push_error("İnsan tipi seviyesinden önce çıktı: %s" % tid)
				if tid != str(b.slippers[i][k]):
					push_error("İnsan tipi deterministik değil")
		# Bot planı sis duvarlarıyla da aynı (sunucu ve istemci aynı listeyi kurar)
		for bi: int in range(1, 5):
			var pa: BotPlanner = BotPlanner.new()
			pa.setup(a, a.seed_value, bi, "usta", 0)
			var pb: BotPlanner = BotPlanner.new()
			pb.setup(b, b.seed_value, bi, "usta", 0)
			if pa.death_pair != pb.death_pair or absf(pa.death_time - pb.death_time) > 0.0001 or pa.death_cause != pb.death_cause:
				push_error("Sis duvarlı bot planı deterministik değil")
			if pa.death_cause == "belediye":
				fog_deaths += 1
	if types_seen.size() != GameConfig.PEOPLE.size():
		push_error("Tüm insan tipleri görülmedi: %d" % types_seen.size())
	for eid: String in GameConfig.EVENT_ORDER:
		if int(counts.get(eid, 0)) == 0:
			push_error("Olay hiç çıkmadı: " + eid)
	print("Ani olay sayıları (40 seed): %s · sis duvarında ölen usta bot: %d" % [str(counts), fog_deaths])

	# Zorla tetikleme (ekran görüntüsü aracı) ve zaman sorgusu
	for eid: String in GameConfig.EVENT_ORDER:
		ObstacleTimeline.debug_force_event = eid
		var f: ObstacleTimeline = ObstacleTimeline.new()
		f.generate(777, false)
		var ev0: Dictionary = f.event_at_time(GameConfig.EVENT_DEBUG_START_SEC + 0.5)
		if str(ev0.get("id", "")) != eid:
			push_error("Zorla tetiklenen olay yok: " + eid)
	ObstacleTimeline.debug_force_event = ""

	# Albüm eşikleri ve metinler
	if GameConfig.album_tier_for(0) != 0 or GameConfig.album_tier_for(1) != 1 or GameConfig.album_tier_for(9) != 1 \
			or GameConfig.album_tier_for(10) != 2 or GameConfig.album_tier_for(49) != 2 or GameConfig.album_tier_for(50) != 3:
		push_error("Albüm kart eşikleri hatalı")
	if GameConfig.level_hint_text(4) != "Aşama 4'te ortaya çıkar" or GameConfig.level_hint_text(6) != "Aşama 6'da ortaya çıkar":
		push_error("Seviye ipucu eki hatalı")
	if GameConfig.PEOPLE.size() != 12:
		push_error("Albüm 12 kart olmalı")
	for p: Dictionary in GameConfig.PEOPLE:
		if (p["scream_lines"] as Array).size() != 3:
			push_error("Çığlık lafı 3 olmalı: " + str(p["id"]))

	# Olay oynatıcısı: her olayı çalışan dünyada başlat / ilerlet / bitir (çalışma zamanı hatası olmasın)
	var gw: GameWorld = world as GameWorld
	if gw != null and gw.events_dir != null:
		var hud: Node = gw.hud
		# Tanıtım şeridi "görüldü" bayrakları test sonrası eski haline döner
		var seen_bak: Dictionary = (AudioManager.get("_seen_tips") as Dictionary).duplicate()
		for eid: String in GameConfig.EVENT_ORDER:
			var t0: float = gw.match_time
			var ev: Dictionary = {"index": 99, "id": eid, "start_time": t0, "end_time": t0 + 3.0, "level": 5, "start_dist": 0.0, "end_dist": 0.0}
			gw.events_dir._start_event(ev)
			for i: int in range(10):
				await get_tree().process_frame
			gw.events_dir._tick_active(t0 + GameConfig.EVENT_ANNEM_WARN_SEC + 0.05)
			gw.events_dir.queue_redraw()
			for i: int in range(5):
				await get_tree().process_frame
			gw.events_dir._end_active()
		AudioManager.set("_seen_tips", seen_bak)
		var scfg: ConfigFile = ConfigFile.new()
		scfg.load(GameConfig.SETTINGS_PATH)
		scfg.set_value("guide", "seen_tips", seen_bak)
		scfg.save(GameConfig.SETTINGS_PATH)
		if hud != null:
			hud.call("show_event_banner", "Yeni komşu: Çığlıkçı Teyze!", "Mahalle Albümü'ne eklendi")
			hud.call("flash_ability2")
		# Albüm penceresi ve büyük kart kurulabiliyor mu
		var holder: Control = Control.new()
		gw.add_child(holder)
		var album: Control = AlbumModal.open(holder)
		var detail: Control = AlbumModal.open_detail(holder, "teyze")
		for i: int in range(5):
			await get_tree().process_frame
		if album.get_node_or_null("Margin") == null and album.find_child("AlbumGrid", true, false) == null:
			push_error("Albüm ızgarası kurulmadı")
		elif (album.find_child("AlbumGrid", true, false) as GridContainer).get_child_count() != 12:
			push_error("Albüm ızgarasında 12 kart yok")
		detail.queue_free()
		holder.queue_free()
	print("Faz 11C kontrolleri bitti.")


func _event_sig(t: ObstacleTimeline) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for ev: Dictionary in t.events:
		parts.append("%s@%.4f-%.4f" % [str(ev["id"]), float(ev["start_time"]), float(ev["end_time"])])
	for w: Dictionary in t.fog_walls:
		parts.append("w%.3f/%.3f" % [float(w["distance"]), float(w["hole_y"])])
	return ",".join(parts)


## Faz 11D: "Benim Lafım" kayıt yolu sentetik PCM ile (mikrofon yok): kırpma, normalize, 16 kHz,
## WAV yaz/oku, ağ paketi ≤ 48 KB, sınır aşımı reddi, Hızlı Oyun kapısı, kayıt penceresi.
func _faz11d_checks(world: Node) -> void:
	# Mikrofon bus'ı oyun başlarken kurulmamalı (yalnızca kayıt ekranında, butona basınca)
	if AudioServer.get_bus_index(GameConfig.VOICE_MIC_BUS) >= 0:
		push_error("Mic bus'ı kayıt ekranı dışında kurulmuş")
	var rate: int = GameConfig.VOICE_STORE_RATE
	var wav: AudioStreamWAV = _ci_synth_wav(44100, 0.3, 1.0, 0.4, 0.2, true)
	var out: PackedFloat32Array = VoiceClip.process_recording(wav)
	var secs: float = float(out.size()) / float(rate)
	if secs < 0.98 or secs > 1.0 + GameConfig.VOICE_TRIM_PAD_SEC * 2.0 + 0.02:
		push_error("Sessizlik kırpma hatalı: %.3f sn" % secs)
	var peak: float = 0.0
	for v: float in out:
		peak = maxf(peak, absf(v))
	if absf(peak - GameConfig.VOICE_NORMALIZE_PEAK) > 0.02:
		push_error("Normalize hatalı: tepe %.3f" % peak)
	# 16 kHz'e indirmede frekans korunuyor mu (440 Hz → saniyede ~880 sıfır geçişi)
	var zc: int = 0
	for i: int in range(1, out.size()):
		if (out[i - 1] < 0.0) != (out[i] < 0.0):
			zc += 1
	# Kırpma payı (baş/son) sessiz; yalnızca ton süresine böl
	var zc_rate: float = float(zc) / maxf(0.1, secs - GameConfig.VOICE_TRIM_PAD_SEC * 2.0)
	if absf(zc_rate - 880.0) > 60.0:
		push_error("16 kHz'e indirme frekansı bozdu: %.0f geçiş/sn" % zc_rate)
	var long_out: PackedFloat32Array = VoiceClip.process_recording(_ci_synth_wav(48000, 0.0, 2.6, 0.0, 0.5, false))
	if long_out.size() > int(float(rate) * GameConfig.VOICE_MAX_SEC):
		push_error("2.0 sn sınırı aşıldı: %d örnek" % long_out.size())
	if not VoiceClip.process_recording(_ci_synth_wav(44100, 1.0, 0.0, 0.0, 0.0, true)).is_empty():
		push_error("Sessiz kayıt reddedilmedi")
	# WAV yaz / oku (gerçek yuvalara dokunmadan)
	var test_path: String = "user://ci_ses_testi.wav"
	if VoiceClip.make_stream(out, rate).save_to_wav(test_path) != OK:
		push_error("WAV kaydedilemedi")
	var back: AudioStreamWAV = VoiceClip.load_wav_file(test_path)
	if back == null or back.mix_rate != rate or back.stereo or back.data.size() != out.size() * 2:
		push_error("WAV geri okunamadı")
	DirAccess.remove_absolute(test_path)
	if VoiceClip.save_slot("bilinmeyen", out) == OK:
		push_error("Geçersiz yuva adı kabul edildi")
	# Ağ paketi: 11025 Hz 16 bit + ZSTD, ≤ 48 KB; en kötü durum (2 sn gürültü) de sığmalı
	var noise: PackedFloat32Array = PackedFloat32Array()
	var nrng: RandomNumberGenerator = RandomNumberGenerator.new()
	nrng.seed = 11
	noise.resize(int(float(rate) * GameConfig.VOICE_MAX_SEC))
	for i: int in range(noise.size()):
		noise[i] = nrng.randf_range(-0.9, 0.9)
	for src: PackedFloat32Array in [out, noise]:
		var pkt: Dictionary = VoiceClip.encode_for_net(VoiceClip.make_stream(src, rate))
		if pkt.is_empty():
			push_error("Ağ paketi üretilemedi")
			continue
		var data: PackedByteArray = pkt["data"] as PackedByteArray
		if data.size() > GameConfig.VOICE_NET_MAX_BYTES:
			push_error("Ağ paketi 48 KB'yi aştı: %d" % data.size())
		var dec: AudioStreamWAV = VoiceClip.decode_from_net(int(pkt["raw_size"]), data)
		if dec == null or dec.mix_rate != GameConfig.VOICE_NET_RATE or dec.data.size() != int(pkt["raw_size"]):
			push_error("Ağ paketi açılamadı")
		if VoiceClip.decode_from_net(int(pkt["raw_size"]) - 2, data) != null:
			push_error("Yanlış boyutlu paket kabul edildi")
		print("Ses paketi: %d bayt PCM -> %d bayt ZSTD" % [int(pkt["raw_size"]), data.size()])
	var big: PackedByteArray = PackedByteArray()
	big.resize(GameConfig.VOICE_NET_MAX_BYTES + 1)
	if VoiceClip.decode_from_net(40000, big) != null or VoiceClip.is_net_size_ok(GameConfig.VOICE_NET_MAX_RAW + 2, 1000):
		push_error("Sınırı aşan ses paketi reddedilmedi")
	var bomb: PackedByteArray = PackedByteArray()
	bomb.resize(400000)
	var bomb_z: PackedByteArray = bomb.compress(FileAccess.COMPRESSION_ZSTD)
	if VoiceClip.decode_from_net(GameConfig.VOICE_NET_MAX_RAW, bomb_z) != null:
		push_error("Açılınca büyüyen paket reddedilmedi")
	# Hızlı sohbet indeksi ve Hızlı Oyun kapısı
	if NetworkManager._quick_chat_index_for(GameConfig.VOICE_LAF_MENU_TEXT, "klasik") != GameConfig.NET_QUICK_CHAT_CUSTOM_INDEX:
		push_error("Benim Lafım hızlı sohbet indeksi yanlış")
	var bak_mp: bool = NetworkManager.is_multiplayer_match
	var bak_ded: bool = NetworkManager.is_dedicated_mode
	var bak_pub: bool = NetworkManager.is_public_room
	NetworkManager.is_multiplayer_match = true
	NetworkManager.is_dedicated_mode = true
	NetworkManager.is_public_room = true
	if NetworkManager.custom_voices_active() or NetworkManager.voice_sharing_allowed():
		push_error("Hızlı Oyun'da özel ses açık görünüyor")
	NetworkManager.is_public_room = false
	if not NetworkManager.custom_voices_active():
		push_error("Özel odada özel ses kapalı görünüyor")
	NetworkManager.is_multiplayer_match = bak_mp
	NetworkManager.is_dedicated_mode = bak_ded
	NetworkManager.is_public_room = bak_pub
	# Kayıt penceresi: sentetik kayıt taslak olur, mikrofon açılmaz
	var holder: Control = Control.new()
	world.add_child(holder)
	var modal: Control = VoiceRecorderModal.open(holder)
	await get_tree().process_frame
	var rec: VoiceRecorderModal = modal.get_node_or_null("Recorder") as VoiceRecorderModal
	if rec == null:
		push_error("Benim Lafım penceresi kurulmadı")
	else:
		if not rec.finish_recording_with(wav):
			push_error("Sentetik kayıt taslak olmadı")
		var st: Label = modal.find_child("Status", true, false) as Label
		if st == null or not st.text.begins_with("Yeni kayıt"):
			push_error("Taslak durumu görünmüyor")
		if modal.find_child("MicPlayer", true, false) != null:
			push_error("Mikrofon akışı butona basılmadan açıldı")
		rec._select_slot("zafer")
		rec._select_slot("laf")
	var players_modal: Control = PlayerSafetyUi.open_players_modal(holder)
	for i: int in range(3):
		await get_tree().process_frame
	if players_modal == null:
		push_error("Oyuncular penceresi kurulmadı")
	holder.queue_free()
	if AudioServer.get_bus_index(GameConfig.VOICE_MIC_BUS) >= 0:
		push_error("Mic bus'ı kayıt başlamadan kuruldu")
	print("Faz 11D kontrolleri bitti.")


## Sentetik kayıt: sessizlik + sinüs (440 Hz) + sessizlik, 16 bit.
func _ci_synth_wav(src_rate: int, pre_sec: float, tone_sec: float, post_sec: float, amp: float, stereo: bool) -> AudioStreamWAV:
	var n_pre: int = int(float(src_rate) * pre_sec)
	var n_tone: int = int(float(src_rate) * tone_sec)
	var n_post: int = int(float(src_rate) * post_sec)
	var total: int = n_pre + n_tone + n_post
	var ch: int = 2 if stereo else 1
	var data: PackedByteArray = PackedByteArray()
	data.resize(total * ch * 2)
	for i: int in range(total):
		var v: float = 0.0
		if i >= n_pre and i < n_pre + n_tone:
			v = sin(TAU * 440.0 * float(i - n_pre) / float(src_rate)) * amp
		for c: int in range(ch):
			data.encode_s16((i * ch + c) * 2, int(v * 32767.0))
	var w: AudioStreamWAV = AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = src_rate
	w.stereo = stereo
	w.data = data
	return w


## Faz 12A-B: kimlik biçimi, güvenli saklama, yedek budama, arkadaşlık sınırları, hız sınırları, kurtarma.
func _faz12_checks() -> void:
	if GameConfig.normalize_account_id("#7k3m-qx9p") != "7K3MQX9P":
		push_error("Kimlik normalleştirme (küçük harf, #, tire) hatalı")
	if GameConfig.normalize_account_id("https://x.io/arkadas.html?k=7K3MQX9P&a=1") != "7K3MQX9P":
		push_error("Bağlantıdan kimlik çıkarılamadı")
	if GameConfig.normalize_account_id("ucanbocek://arkadas/7K3MQX9P") != "7K3MQX9P":
		push_error("Uygulama bağlantısından kimlik çıkarılamadı")
	if not GameConfig.normalize_account_id("7K3M-QX9").is_empty() or not GameConfig.normalize_account_id("OOOO0000").is_empty():
		push_error("Geçersiz kimlik kabul edildi")
	if GameConfig.format_account_id("7K3MQX9P") != "#7K3M-QX9P":
		push_error("Kimlik biçimi hatalı")
	if GameConfig.normalize_recovery_code("abcd-efgh-jkmn-pqrs") != "ABCDEFGHJKMNPQRS":
		push_error("Kurtarma kodu normalleştirme hatalı")
	if not UserStore.secure_equals("abc", "abc") or UserStore.secure_equals("abc", "abd") or UserStore.secure_equals("", ""):
		push_error("Sabit zamanlı karşılaştırma hatalı")

	# Güvenli yazım ve yedek budama (geçici klasör)
	var tmp_dir: String = ProjectSettings.globalize_path("user://ci_mahalle_tmp")
	DirAccess.make_dir_recursive_absolute(tmp_dir)
	for i: int in range(9):
		var bf: FileAccess = FileAccess.open(tmp_dir.path_join("users_2020010%d.json" % (i + 1)), FileAccess.WRITE)
		bf.store_string("{}")
		bf.close()
	var store: UserStore = UserStore.new(tmp_dir)
	store.load_all()
	var made: Dictionary = store.create_user("Deneme", "klasik")
	var token: String = str(made.get("token", ""))
	if token.length() != GameConfig.ACCOUNT_TOKEN_BYTES * 2 or str(made.get("id", "")).length() != GameConfig.ACCOUNT_ID_LEN:
		push_error("Kimlik/anahtar üretimi hatalı")
	if not store.flush() or FileAccess.file_exists(store.users_path() + ".tmp"):
		push_error("users.json güvenli yazımı başarısız")
	if FileAccess.get_file_as_string(store.users_path()).contains(token):
		push_error("Gizli anahtar düz metin saklanmış")
	if not store.daily_backup() or store.list_backups().size() != GameConfig.MM_USERS_BACKUP_KEEP:
		push_error("Günlük yedek / son 7 budaması hatalı: %d" % store.list_backups().size())
	var reload: UserStore = UserStore.new(tmp_dir)
	reload.load_all()
	if not reload.check_token(str(made["id"]), token) or reload.check_token(str(made["id"]), token + "x"):
		push_error("Yeniden yüklenen kayıtta anahtar doğrulaması hatalı")
	var da: DirAccess = DirAccess.open(tmp_dir)
	for f: String in da.get_files():
		DirAccess.remove_absolute(tmp_dir.path_join(f))
	DirAccess.remove_absolute(tmp_dir)

	# Mahalle katmanı (bellekte, ağsız)
	var mem: UserStore = UserStore.new(tmp_dir)
	var hub: CiHub = CiHub.new(mem, {})
	var cl: Array[Dictionary] = []
	for i: int in range(3):
		var c: Dictionary = {"peer": StreamPeerTCP.new(), "ip": "10.0.0.%d" % i, "local": false, "session": false}
		hub.handle_hello(c, {"op": "hello", "version": GameConfig.NET_VERSION, "name": "Ci%d" % i})
		cl.append(c)
	var a_id: String = str(cl[0].get("uid", ""))
	var b_id: String = str(cl[1].get("uid", ""))
	var c_id: String = str(cl[2].get("uid", ""))
	if a_id.is_empty() or b_id.is_empty() or c_id.is_empty() or not bool(cl[0]["session"]):
		push_error("hello ile kimlik/oturum oluşmadı")
		return
	var a_token: String = str((hub.sent[0] as Dictionary).get("token", ""))
	# Ret sonrası 24 saat
	hub.handle_session_message(cl[1], {"op": "friend_request", "rid": 1, "id": c_id})
	hub.handle_session_message(cl[2], {"op": "friend_respond", "rid": 2, "id": b_id, "accept": false})
	hub.handle_session_message(cl[1], {"op": "friend_request", "rid": 3, "id": c_id})
	if bool(hub.last().get("ok", true)) or not str(hub.last().get("reason", "")).contains("24 saat"):
		push_error("Reddedilene 24 saat kuralı çalışmadı: %s" % str(hub.last()))
	(mem.get_user(b_id)["rejected_by"] as Dictionary)[c_id] = int(Time.get_unix_time_from_system()) - GameConfig.FRIEND_REJECT_COOLDOWN_SEC - 1
	hub.handle_session_message(cl[1], {"op": "friend_request", "rid": 4, "id": c_id})
	if not bool(hub.last().get("ok", false)):
		push_error("24 saat sonra istek gönderilemedi: %s" % str(hub.last()))
	hub.handle_session_message(cl[2], {"op": "friend_respond", "rid": 5, "id": b_id, "accept": true})
	if not (mem.get_user(b_id)["friends"] as Array).has(c_id) or not (mem.get_user(c_id)["friends"] as Array).has(b_id):
		push_error("Arkadaşlık karşılıklı değil")
	# Günde 30 istek
	var extra: Array[String] = []
	for i: int in range(GameConfig.FRIEND_REQUESTS_PER_DAY + 1):
		extra.append(str(mem.create_user("Ek%d" % i, "klasik")["id"]))
	var ok_n: int = 0
	for i: int in range(extra.size()):
		hub.handle_session_message(cl[0], {"op": "friend_request", "rid": 10 + i, "id": extra[i]})
		if bool(hub.last().get("ok", false)):
			ok_n += 1
	if ok_n != GameConfig.FRIEND_REQUESTS_PER_DAY or not str(hub.last().get("reason", "")).contains("Bugünlük"):
		push_error("Günlük istek sınırı hatalı: %d" % ok_n)
	# 100 arkadaş sınırı
	var full: Array = []
	for i: int in range(GameConfig.FRIENDS_MAX):
		full.append("X%07d" % i)
	mem.get_user(c_id)["friends"] = full
	mem.get_user(c_id)["req_count"] = 0
	hub.handle_session_message(cl[2], {"op": "friend_request", "rid": 60, "id": a_id})
	if bool(hub.last().get("ok", true)) or not str(hub.last().get("reason", "")).contains("dolu"):
		push_error("100 arkadaş sınırı çalışmadı: %s" % str(hub.last()))
	# Kimlik başına en fazla 2 bağlantı: üçüncüsü gelince en eskisi kapanır
	var extra_sessions: Array[Dictionary] = []
	for i: int in range(2):
		var c2: Dictionary = {"peer": StreamPeerTCP.new(), "ip": "10.0.1.%d" % i, "local": false, "session": false}
		hub.handle_hello(c2, {"op": "hello", "version": GameConfig.NET_VERSION, "id": a_id, "token": a_token})
		extra_sessions.append(c2)
	if not bool(cl[0].get("close", false)) or (hub.sessions.get(a_id, []) as Array).size() != GameConfig.MM_SESSIONS_PER_ID:
		push_error("Kimlik başına bağlantı sınırı çalışmadı")
	# Kurtarma: yanlış kodla kaba kuvvet kimlik başına sınırlı, doğru kod da sınırdan sonra reddedilir
	var a_live: Dictionary = extra_sessions[1]
	hub.handle_session_message(a_live, {"op": "recovery_new", "rid": 70})
	var code: String = str(hub.last().get("code", ""))
	if code.length() != GameConfig.RECOVERY_CODE_LEN:
		push_error("Kurtarma kodu üretilemedi")
	var restored_ok: bool = false
	for i: int in range(GameConfig.MM_RECOVER_PER_HOUR_PER_ID + 1):
		var rc: Dictionary = {"peer": StreamPeerTCP.new(), "ip": "10.0.2.%d" % i, "local": false, "session": false}
		var use_code: String = code if i == GameConfig.MM_RECOVER_PER_HOUR_PER_ID else "AAAAAAAAAAAAAAAA"
		if hub.handle_hello(rc, {"op": "hello", "version": GameConfig.NET_VERSION, "id": a_id, "recovery": use_code}):
			restored_ok = true
	if restored_ok:
		push_error("Kurtarma denemesi sınırı aşıldığı hâlde geri yükleme kabul edildi")
	hub._rate_log.erase(a_id + "|recover")
	var good: Dictionary = {"peer": StreamPeerTCP.new(), "ip": "10.0.3.1", "local": false, "session": false}
	if not hub.handle_hello(good, {"op": "hello", "version": GameConfig.NET_VERSION, "id": a_id, "recovery": code}):
		push_error("Doğru kurtarma koduyla geri yüklenemedi")
	if mem.check_token(a_id, a_token) or not bool(a_live.get("close", false)):
		push_error("Geri yüklemeden sonra eski anahtar geçerli kaldı")
	# Dakikada 60 mesaj: aşan kimliğin bağlantısı kapanır ve 5 dk bekletilir
	var kept: bool = true
	for i: int in range(GameConfig.MM_SESSION_MSG_PER_MIN + 1):
		kept = hub.handle_session_message(cl[1], {"op": "ping"})
	if kept or not hub._banned_until.has(b_id):
		push_error("Mesaj hız sınırı çalışmadı")
	# Arayüz: Arkadaşlar, profil kartı ve Hesabım pencereleri kurulabiliyor mu
	var holder: Control = Control.new()
	get_tree().root.add_child(holder)
	var fm: Control = FriendsUi.open_friends(holder)
	var pm: Control = FriendsUi.open_profile(holder, "7K3MQX9P", "Deneme", "diva")
	var am: Control = FriendsUi.open_account(holder)
	var adm: Control = FriendsUi.open_add_friend(holder, "7K3MQX9P")
	for i: int in range(5):
		await get_tree().process_frame
	if fm == null or pm == null or am == null or adm == null:
		push_error("Faz 12 pencereleri kurulamadı")
	if fm != null and fm.find_child("Tab_2", true, false) == null:
		push_error("Arkadaşlar ekranında 3 sekme yok")
	holder.queue_free()
	print("Faz 12A-B kontrolleri bitti.")


## Faz 12C-D: giriş bileti, oda gizliliği, davet, otomatik katılma, engelleme, moderasyon, hesap silme, HTTP ucu.
func _faz12cd_checks() -> void:
	var now: int = int(Time.get_unix_time_from_system())
	var key: PackedByteArray = Crypto.new().generate_random_bytes(32)
	# Giriş bileti: geçerli / başka oda / süresi geçmiş / sahte imza / başka anahtar / boş
	var t: String = RoomTicket.issue(key, "7K3MQX9P", "KTRB", false, now)
	if str(RoomTicket.verify(key, t, "KTRB", now).get("uid", "")) != "7K3MQX9P":
		push_error("Geçerli bilet doğrulanmadı")
	if not RoomTicket.verify(key, t, "ABCD", now).has("error"):
		push_error("Başka odanın bileti kabul edildi")
	if not RoomTicket.verify(key, t, "KTRB", now + GameConfig.TICKET_TTL_SEC + 1).has("error"):
		push_error("Süresi geçmiş bilet kabul edildi")
	var forged: String = t.substr(0, t.rfind(".") + 1) + "0".repeat(64)
	if not RoomTicket.verify(key, forged, "KTRB", now).has("error"):
		push_error("Sahte imzalı bilet kabul edildi")
	var body_swap: String = Marshalls.utf8_to_base64(JSON.stringify({"u": "AAAAAAAA", "c": "KTRB", "e": now + 30, "n": "x", "m": 0})) + t.substr(t.rfind("."))
	if not RoomTicket.verify(key, body_swap, "KTRB", now).has("error"):
		push_error("İçeriği değiştirilmiş bilet kabul edildi")
	if not RoomTicket.verify(Crypto.new().generate_random_bytes(32), t, "KTRB", now).has("error") or not RoomTicket.verify(key, "", "KTRB", now).has("error"):
		push_error("Başka anahtarla / biletsiz doğrulama geçti")
	# Oda sunucusu tarafı: tek kullanımlık
	var old_key: PackedByteArray = NetworkManager.room_ticket_key
	var old_code: String = NetworkManager.room_code
	NetworkManager.room_ticket_key = key
	NetworkManager.room_code = "KTRB"
	var t2: String = RoomTicket.issue(key, "7K3MQX9P", "KTRB", true, now)
	var first: Dictionary = NetworkManager.verify_join_ticket(t2)
	if first.has("error") or not bool(first.get("masked", false)) or not NetworkManager.verify_join_ticket(t2).has("error"):
		push_error("Bilet tek kullanımlık değil ya da ad gizleme bayrağı taşınmadı")
	NetworkManager.room_ticket_key = old_key
	NetworkManager.room_code = old_code
	NetworkManager._used_ticket_nonces.clear()

	# Mahalle katmanı: 4 kullanıcı (A oda sahibi, B arkadaşı, C yabancı, D sonra engelleyen)
	var tmp_dir: String = ProjectSettings.globalize_path("user://ci_mahalle_cd")
	DirAccess.make_dir_recursive_absolute(tmp_dir)
	var mem: UserStore = UserStore.new(tmp_dir)
	var rooms: Dictionary = {}
	var hub: CiHub = CiHub.new(mem, rooms)
	hub.ticket_key = key
	hub.report_path = tmp_dir.path_join("reports.log")
	var cl: Array[Dictionary] = []
	for i: int in range(4):
		var c: Dictionary = {"peer": StreamPeerTCP.new(), "ip": "10.1.0.%d" % i, "local": false, "session": false}
		hub.handle_hello(c, {"op": "hello", "version": GameConfig.NET_VERSION, "name": "Cd%d" % i})
		cl.append(c)
	var a: String = str(cl[0]["uid"])
	var b: String = str(cl[1]["uid"])
	var c_id: String = str(cl[2]["uid"])
	var d: String = str(cl[3]["uid"])
	hub.handle_session_message(cl[0], {"op": "friend_request", "rid": 1, "id": b})
	hub.handle_session_message(cl[1], {"op": "friend_respond", "rid": 2, "id": a, "accept": true})
	hub.handle_session_message(cl[0], {"op": "friend_request", "rid": 3, "id": d})
	hub.handle_session_message(cl[3], {"op": "friend_respond", "rid": 4, "id": a, "accept": true})
	var room: Dictionary = {"code": "KTRB", "public": false, "privacy": GameConfig.ROOM_PRIVACY_FRIENDS, "owner_uid": a,
		"allow": {}, "players": 1, "in_match": false, "uids": [a], "reservations": []}
	rooms[7801] = room
	# Gizlilik: arkadaşlarım / davetliler / kodla açık
	if not hub.entry_denied(room, b).is_empty() or hub.entry_denied(room, c_id).is_empty():
		push_error("'Sadece arkadaşlarım' izni hatalı")
	hub.handle_session_message(cl[2], {"op": "room_join_code", "rid": 5, "code": "ktrb"})
	if bool(hub.last().get("ok", true)) or not bool(hub.last().get("denied", false)):
		push_error("İzinsiz kişi kodla 'Sadece arkadaşlarım' odasına girdi: %s" % str(hub.last()))
	room["privacy"] = GameConfig.ROOM_PRIVACY_INVITE
	if hub.entry_denied(room, b).is_empty():
		push_error("'Sadece davetliler' odasına davetsiz arkadaş girebildi")
	# Davet: yalnızca oda sahibi (davetliler), arkadaşa; anlık bildirim ve izin listesi
	hub.handle_session_message(cl[0], {"op": "invite", "rid": 6, "id": c_id})
	if bool(hub.last().get("ok", true)):
		push_error("Arkadaş olmayana davet gönderildi")
	hub.sent.clear()
	hub.handle_session_message(cl[0], {"op": "invite", "rid": 7, "id": b})
	var pushed: bool = false
	for m_v: Variant in hub.sent:
		if str((m_v as Dictionary).get("op", "")) == "invite" and str((((m_v as Dictionary).get("invite", {}) as Dictionary).get("from", {}) as Dictionary).get("id", "")) == a:
			pushed = true
	if not bool(hub.last().get("ok", false)) or not pushed or not hub.entry_denied(room, b).is_empty():
		push_error("Davet gönderilemedi / bildirim gitmedi / izin verilmedi: %s" % str(hub.last()))
	hub.handle_session_message(cl[1], {"op": "invites", "rid": 8})
	if (hub.last().get("invites", []) as Array).size() != 1:
		push_error("Bekleyen davet listesi hatalı")
	hub.handle_session_message(cl[1], {"op": "invite_accept", "rid": 9, "from": a})
	var tk: String = str(hub.last().get("ticket", ""))
	if not bool(hub.last().get("ok", false)) or str(RoomTicket.verify(key, tk, "KTRB", now).get("uid", "")) != b:
		push_error("Davet kabulünde bilet alınamadı: %s" % str(hub.last()))
	# Maç sürerken arkadaşının odasına katılma ve "maç bitince otomatik katıl"
	room["privacy"] = GameConfig.ROOM_PRIVACY_FRIENDS
	room["in_match"] = true
	hub.handle_session_message(cl[3], {"op": "join_friend", "rid": 10, "id": a})
	if bool(hub.last().get("ok", true)) or not bool(hub.last().get("in_match", false)):
		push_error("Maçtaki arkadaşa katılma 'maç sürüyor' demedi")
	hub.handle_session_message(cl[3], {"op": "join_friend", "rid": 11, "id": a, "wait": true})
	if not bool(hub.last().get("waiting", false)):
		push_error("Otomatik katılma kaydı açılmadı")
	room["in_match"] = false
	hub.sent.clear()
	hub.on_room_match_end(7801)
	var auto_ok: bool = false
	for m_v: Variant in hub.sent:
		if str((m_v as Dictionary).get("op", "")) == "auto_join" and not str((m_v as Dictionary).get("ticket", "")).is_empty():
			auto_ok = true
	if not auto_ok:
		push_error("Maç bitince otomatik katılma bileti gitmedi")
	# Engelleme: istek, davet, aynı oda (kodla açık dahil) ve Hızlı Oyun
	room["privacy"] = GameConfig.ROOM_PRIVACY_CODE
	if not hub.entry_denied(room, c_id).is_empty():
		push_error("'Kodla açık' odasına girilemedi")
	hub.handle_session_message(cl[3], {"op": "block", "rid": 12, "id": a})
	if (mem.get_user(a)["friends"] as Array).has(d) or hub.entry_denied(room, d).is_empty():
		push_error("Engelleme arkadaşlığı silmedi ya da odaya girişi engellemedi")
	hub.handle_session_message(cl[0], {"op": "friend_request", "rid": 13, "id": d})
	if bool(hub.last().get("ok", true)):
		push_error("Engellenen kişi istek gönderebildi")
	hub.handle_session_message(cl[0], {"op": "invite", "rid": 14, "id": d})
	if bool(hub.last().get("ok", true)):
		push_error("Engellenen kişiye davet gidebildi")
	var quick: Dictionary = {"code": "QQQQ", "public": true, "players": 1, "in_match": false, "uids": [a], "reservations": [], "allow": {}}
	if hub.entry_denied(quick, d).is_empty() or not hub.entry_denied(quick, c_id).is_empty():
		push_error("Hızlı Oyun engelleme ayrımı hatalı")
	hub.handle_session_message(cl[3], {"op": "get_profile", "rid": 15, "id": a})
	if not bool(hub.last().get("blocked", false)):
		push_error("Profil kartında engel durumu yok")
	# Moderasyon: gizli ad başkalarına "Böcek #XXXX"
	hub.hidden_names[c_id] = true
	if hub.display_name(c_id) != GameConfig.masked_name(c_id) or not bool(RoomTicket.verify(key, hub._grant_payload(c_id, 7801)["ticket"], "KTRB", now)["masked"]):
		push_error("Moderasyonla ad gizleme çalışmadı")
	# Bildir: reports.log'a satır
	hub.handle_session_message(cl[1], {"op": "report", "rid": 16, "id": c_id, "reason": 2})
	if not bool(hub.last().get("ok", false)) or not FileAccess.get_file_as_string(hub.report_path).contains("sebep=Hile"):
		push_error("Profil bildirimi yazılmadı")
	# Hesap silme: kimliği yazarak onay; tüm izler silinir, kimlik bir daha verilmez
	hub.handle_session_message(cl[1], {"op": "recovery_new", "rid": 17})
	var b_code: String = str(hub.last().get("code", ""))
	hub.handle_session_message(cl[0], {"op": "delete_account", "rid": 18, "confirm": b})
	if bool(hub.last().get("ok", true)):
		push_error("Başkasının kimliğiyle hesap silme onayı kabul edildi")
	hub.handle_session_message(cl[0], {"op": "invite", "rid": 19, "id": b})
	hub.handle_session_message(cl[0], {"op": "delete_account", "rid": 20, "confirm": GameConfig.format_account_id(a).to_lower()})
	var clean: bool = not mem.has_user(a) and mem.deleted_ids.has(a) and bool(cl[0].get("close", false))
	for u_v: Variant in mem.users.values():
		var u: Dictionary = u_v as Dictionary
		for f: String in ["friends", "requests_in", "requests_out", "blocked"]:
			if (u[f] as Array).has(a):
				clean = false
		if (u["rejected_by"] as Dictionary).has(a):
			clean = false
	if not clean or hub._live_invites(b).size() != 0 or FileAccess.get_file_as_string(mem.users_path()).contains(a):
		push_error("Hesap silme izleri temizlemedi")
	var reload: UserStore = UserStore.new(tmp_dir)
	reload.load_all()
	if reload.has_user(a) or not reload.deleted_ids.has(a):
		push_error("Silinmiş kimlik listesi kalıcı değil")
	# Web ucu: kimlik + kurtarma kodu
	if bool(hub.delete_with_recovery(b, "AAAAAAAAAAAAAAAA", "10.9.9.9")["ok"]) or not bool(hub.delete_with_recovery(GameConfig.format_account_id(b), b_code, "10.9.9.9")["ok"]) or mem.has_user(b):
		push_error("Web hesap silme ucu hatalı")
	# HTTP ayrıştırma: yalnızca POST /hesap-sil, boyut sınırı
	var req_ok: String = "POST /hesap-sil HTTP/1.1\r\nHost: x\r\nContent-Type: application/x-www-form-urlencoded\r\nContent-Length: 38\r\n\r\nid=%237K3M-QX9P&recovery=ABCD+EFGH%2D1"
	var pr: Dictionary = DeleteHttp.parse_request(req_ok.to_utf8_buffer())
	if str((pr.get("form", {}) as Dictionary).get("id", "")) != "#7K3M-QX9P" or str((pr.get("form", {}) as Dictionary).get("recovery", "")) != "ABCD EFGH-1":
		push_error("HTTP form ayrıştırma hatalı: %s" % str(pr))
	if int(DeleteHttp.parse_request("GET /hesap-sil HTTP/1.1\r\n\r\n".to_utf8_buffer()).get("status", 0)) != 405 \
			or int(DeleteHttp.parse_request("POST /x HTTP/1.1\r\nContent-Length: 0\r\n\r\n".to_utf8_buffer()).get("status", 0)) != 404 \
			or int(DeleteHttp.parse_request("POST /hesap-sil HTTP/1.1\r\nContent-Length: 99999\r\n\r\n".to_utf8_buffer()).get("status", 0)) != 413:
		push_error("HTTP yöntem/yol/boyut kontrolü hatalı")
	if DeleteHttp.build_response(200, "<b>").get_string_from_utf8().contains("<b>") or DeleteHttp.build_response(200, "x").get_string_from_utf8().contains("Access-Control"):
		push_error("HTTP yanıtı kaçışsız ya da CORS başlıklı")
	var da: DirAccess = DirAccess.open(tmp_dir)
	for f: String in da.get_files():
		DirAccess.remove_absolute(tmp_dir.path_join(f))
	DirAccess.remove_absolute(tmp_dir)
	# Arayüz: davet penceresi, arkadaş davet listesi, engelle, bildir, hesap silme onayı
	var holder: Control = Control.new()
	get_tree().root.add_child(holder)
	var pop: Control = Mahalle.show_invite_popup({"from": {"id": "7K3MQX9P", "name": "Ayşe", "char": "diva"}, "code": "KTRB", "n": 2, "max": 5, "exp": now + 600})
	var wins: Array = [
		pop,
		FriendsUi.open_invite_friends(holder),
		FriendsUi.open_block_confirm(holder, "7K3MQX9P", "Ayşe"),
		FriendsUi.open_report_profile(holder, "7K3MQX9P", "Ayşe"),
		FriendsUi.open_delete_account(holder),
		FriendsUi.open_offline_share(holder, "Ayşe"),
	]
	for i: int in range(5):
		await get_tree().process_frame
	for w_v: Variant in wins:
		if w_v == null or not is_instance_valid(w_v):
			push_error("Faz 12C-D penceresi kurulamadı")
	if pop != null and (pop.find_child("InviteText", true, false) as Label).text != "Ayşe seni mutfağa çağırıyor! (Oda: KTRB, 2/5)":
		push_error("Davet penceresi metni hatalı")
	if is_instance_valid(pop):
		pop.queue_free()
	holder.queue_free()
	print("Faz 12C-D kontrolleri bitti.")


## Faz 13A: sesli sohbet paketi, titreşim tamponu, kip/eşik, istemci kapısı, ducking, pencereler.
## Eklenti yokken her şey sessizce kapalı olmalı.
func _faz13a_checks() -> void:
	# Paket biçimi: [bayrak][sıra LE][Opus]; boyut ve bayrak doğrulaması
	var payload: PackedByteArray = PackedByteArray([7, 8, 9])
	var pkt: PackedByteArray = VoiceChat.build_packet(0x1234, payload, false)
	var parsed: Dictionary = VoiceChat.parse_packet(pkt)
	if pkt.size() != 6 or int(parsed.get("seq", -1)) != 0x1234 or bool(parsed.get("end", true)) or (parsed.get("payload", PackedByteArray()) as PackedByteArray) != payload:
		push_error("Sesli sohbet paketi bozuk: %s" % str(parsed))
	if not bool(VoiceChat.parse_packet(VoiceChat.build_packet(5, PackedByteArray(), true)).get("end", false)):
		push_error("Bitiş işareti okunamadı")
	var big: PackedByteArray = PackedByteArray()
	big.resize(GameConfig.VOICE_CHAT_MAX_BYTES + 1)
	var bad_flag: PackedByteArray = PackedByteArray([0x80, 0, 0, 1])
	if not VoiceChat.parse_packet(big).is_empty() or not VoiceChat.parse_packet(PackedByteArray([0, 1])).is_empty() or not VoiceChat.parse_packet(bad_flag).is_empty():
		push_error("Geçersiz sesli sohbet paketi kabul edildi")
	# Titreşim tamponu: ~100 ms bekleme, sıralama, geç gelen atılır, kayıp atlanır, bitişte kapanır
	var jb: VoiceJitterBuffer = VoiceJitterBuffer.new()
	for sq: int in [100, 101, 102]:
		jb.push(sq, PackedByteArray([sq & 0xFF]), false, 0)
	if not jb.pop_ready(50).is_empty():
		push_error("Titreşim tamponu 100 ms beklemedi")
	if jb.pop_ready(GameConfig.VOICE_CHAT_JITTER_MS).size() != 3:
		push_error("Titreşim tamponu 100 ms sonra çalmadı")
	jb.push(104, PackedByteArray([104]), false, 120)
	jb.push(103, PackedByteArray([103]), false, 121)
	var ordered: Array[PackedByteArray] = jb.pop_ready(122)
	if ordered.size() != 2 or ordered[0][0] != 103 or ordered[1][0] != 104:
		push_error("Titreşim tamponu sıralamadı")
	jb.push(102, PackedByteArray([102]), false, 130)
	if jb.late_dropped != 1:
		push_error("Geç gelen parça atılmadı")
	jb.push(106, PackedByteArray([106]), false, 140)
	if not jb.pop_ready(141).is_empty():
		push_error("Kayıp parça için hiç beklenmedi")
	jb.push(107, PackedByteArray([107]), false, 160)
	var after_gap: Array[PackedByteArray] = jb.pop_ready(161)
	if jb.skipped != 1 or after_gap.size() != 2 or after_gap[0][0] != 106:
		push_error("Kayıp parça atlanmadı (atlanan %d, çıkan %d)" % [jb.skipped, after_gap.size()])
	jb.push(108, PackedByteArray(), true, 180)
	jb.pop_ready(181)
	if jb.is_open():
		push_error("Bitiş işaretiyle akış kapanmadı")
	if VoiceJitterBuffer.seq_diff(2, 65534) != 4 or VoiceJitterBuffer.seq_diff(65534, 2) != -4:
		push_error("Sıra numarası taşması hatalı")
	# Kip: Hızlı Oyun / eklentisiz / Hayır = kapalı; izinsiz Katıl = Sadece Dinle
	if VoiceChat.compute_mode(false, true, GameConfig.VOICE_CHOICE_JOIN, true) != GameConfig.VOICE_MODE_OFF 			or VoiceChat.compute_mode(true, false, GameConfig.VOICE_CHOICE_JOIN, true) != GameConfig.VOICE_MODE_OFF 			or VoiceChat.compute_mode(true, true, GameConfig.VOICE_CHOICE_JOIN, false) != GameConfig.VOICE_MODE_LISTEN 			or VoiceChat.compute_mode(true, true, GameConfig.VOICE_CHOICE_JOIN, true) != GameConfig.VOICE_MODE_TALK 			or VoiceChat.compute_mode(true, true, GameConfig.VOICE_CHOICE_NO, true) != GameConfig.VOICE_MODE_OFF 			or VoiceChat.compute_mode(true, true, GameConfig.VOICE_CHOICE_UNSET, true) != GameConfig.VOICE_MODE_OFF:
		push_error("Sesli sohbet kipi hatalı")
	if not is_equal_approx(VoiceChat.effective_threshold(0.1, true), 0.1 * GameConfig.VOICE_CHAT_ECHO_MULT) or not is_equal_approx(VoiceChat.effective_threshold(0.1, false), 0.1):
		push_error("Yankı önleme eşiği hatalı")
	if not is_equal_approx(VoiceChat.peak_of(PackedVector2Array([Vector2(0.1, -0.4), Vector2(0.2, 0.0)])), 0.4):
		push_error("Tepe ölçümü hatalı")
	# İstemci kapısı: ağ yokken (ve tek oyunculuda) asla gönderilmez
	if NetworkManager.voice_chat_can_send() or NetworkManager.send_voice_frame(pkt) or NetworkManager.voice_chat_room_allowed():
		push_error("Ağsız ortamda sesli sohbet kapısı açık")
	# Eklenti yokken: hiçbir arayüz görünmez, düğüm hatasız eklenip çıkarılır
	if not VoiceChat.is_supported() and VoiceChat.ui_available():
		push_error("Eklenti yokken sesli sohbet arayüzü açık")
	var holder: Control = Control.new()
	get_tree().root.add_child(holder)
	var vc: VoiceChat = VoiceChat.new()
	holder.add_child(vc)
	var box: VBoxContainer = VoiceChatUi.build_lobby_box(vc, 64.0)
	holder.add_child(box)
	for i: int in range(3):
		await get_tree().process_frame
	if box.visible or vc.mic_open() or vc.local_mode() != GameConfig.VOICE_MODE_OFF:
		push_error("Sesli sohbet tek oyunculuda / eklentisiz açık")
	# Önizleme: pencereler ve ayar bölümü kurulabiliyor
	VoiceChat.ui_preview = true
	var settings_body: VBoxContainer = VBoxContainer.new()
	holder.add_child(settings_body)
	VoiceChatUi.build_settings_section(settings_body, holder)
	var join: Control = VoiceChatUi.open_join_modal(holder, vc)
	var peer: Control = VoiceChatUi.open_peer_modal(holder, 2)
	for i: int in range(3):
		await get_tree().process_frame
	if join.find_child("JoinButton", true, false) == null or join.find_child("ListenButton", true, false) == null or join.find_child("NoButton", true, false) == null:
		push_error("Katılma penceresi düğmeleri eksik")
	if settings_body.find_child("VoiceLevelBar", true, false) == null or peer == null:
		push_error("Sesli sohbet ayarları / kişi penceresi kurulamadı")
	VoiceChat.ui_preview = false
	holder.queue_free()
	await get_tree().process_frame
	# Ducking: müzik -6 dB, efekt -3 dB; bitince geri
	var m_idx: int = AudioServer.get_bus_index("Music")
	var base_db: float = AudioServer.get_bus_volume_db(m_idx)
	AudioManager.set_voice_duck(true)
	await get_tree().create_timer(0.35).timeout
	var ducked: float = AudioServer.get_bus_volume_db(m_idx)
	AudioManager.set_voice_duck(false)
	await get_tree().create_timer(0.7).timeout
	if absf(ducked - (base_db + GameConfig.VOICE_CHAT_DUCK_MUSIC_DB)) > 0.3 or absf(AudioServer.get_bus_volume_db(m_idx) - base_db) > 0.05:
		push_error("Ducking hatalı: %.2f -> %.2f" % [ducked, AudioServer.get_bus_volume_db(m_idx)])
	# Konuşan alt bus'ı kalmamalı
	for i: int in range(AudioServer.bus_count):
		if AudioServer.get_bus_name(i).begins_with(GameConfig.VOICE_CHAT_PEER_BUS_PREFIX):
			push_error("Artık sesli sohbet bus'ı: " + AudioServer.get_bus_name(i))
	print("Faz 13A kontrolleri bitti.")


## Metni verilen bir Label/Button alt düğümde var mı?
func _has_text(n: Node, text: String) -> bool:
	if (n is Label and (n as Label).text == text) or (n is Button and (n as Button).text == text):
		return true
	for c: Node in n.get_children():
		if _has_text(c, text):
			return true
	return false


## Faz 13B: açılış atlama kuralları, gece saatleri, tema/yazı tipi ve ana menü giriş noktaları.
func _faz13b_checks() -> void:
	# Sunucu kipinde ve başsız çalışmada intro atlanır
	if IntroScene.skip_reason(PackedStringArray(["--room"]), "Windows") != "server" 			or IntroScene.skip_reason(PackedStringArray(["--matchmaker"]), "headless") != "server":
		push_error("Sunucu kipinde intro atlanmıyor")
	if IntroScene.skip_reason(PackedStringArray([]), "headless") != "headless" or IntroScene.skip_reason(PackedStringArray([]), "Windows") != "":
		push_error("Başsız/pencereli intro kararı hatalı")
	if IntroScene.pick_kind(true, false) != "full" or IntroScene.pick_kind(true, true) != "short" or IntroScene.pick_kind(false, false) != "logo":
		push_error("Intro türü seçimi hatalı")
	for p: String in IntroScene.preload_paths():
		if not ResourceLoader.exists(p):
			push_error("Ön yükleme yolu yok: " + p)
	if str(ProjectSettings.get_setting("application/run/main_scene")) != GameConfig.INTRO_SCENE_PATH:
		push_error("Ana sahne Intro olmalı")
	# Gece modu sınırları (22:00-06:00)
	if not KitchenScene.is_night_hour(22) or not KitchenScene.is_night_hour(5) or KitchenScene.is_night_hour(6) or KitchenScene.is_night_hour(21):
		push_error("Gece saati sınırları hatalı")
	# Tema ve Türkçe harfler
	var th: Theme = load(GameConfig.THEME_PATH) as Theme
	if th == null or str(ProjectSettings.get_setting("gui/theme/custom")) != GameConfig.THEME_PATH:
		push_error("Tema yüklenemedi ya da proje ayarına bağlı değil")
	elif not CreditsModal.font_has_all(th.default_font, CreditsModal.TURKISH_TEST):
		push_error("Tema yazı tipinde Türkçe harf eksik")
	if not CreditsModal.font_has_all(AssetHelper.get_ui_font(), CreditsModal.TURKISH_TEST):
		push_error("Arayüz yazı tipinde Türkçe harf eksik")
	# Yerleşim: üst çubuk < logo < OYNA < alt menü, hepsi ekranda
	for vis: Vector2 in [Vector2(720.0, 1280.0), Vector2(720.0, 1600.0), Vector2(960.0, 1280.0)]:
		var lay: Dictionary = KitchenScene.menu_layout(vis, {"top": 40.0, "bottom": 24.0})
		var tb: Rect2 = lay["top_bar"] as Rect2
		var lg: Rect2 = lay["logo"] as Rect2
		var pl: Rect2 = lay["play"] as Rect2
		var nv: Rect2 = lay["nav"] as Rect2
		if not (tb.end.y <= lg.position.y and lg.end.y < pl.position.y and pl.end.y <= nv.position.y and nv.end.y <= vis.y):
			push_error("Menü yerleşimi üst üste biniyor: %s" % str(vis))
	# Logo ve paylaşım kartı aynı sahneyi kullanır
	var logo: GameLogo = GameLogo.create(false, false)
	if logo == null:
		push_error("Logo sahnesi oluşturulamadı")
	else:
		logo.free()

	# Ana menü: tüm giriş noktaları
	var packed: PackedScene = load(GameConfig.MENU_SCENE_PATH) as PackedScene
	var menu: Control = packed.instantiate() as Control
	get_tree().root.add_child(menu)
	for i: int in range(10):
		await get_tree().process_frame
	for path: String in ["Kitchen", "Ui/TopBar/ProfileCard", "Ui/TopBar/CrumbPill", "Ui/TopBar/StreakPill",
			"Ui/Pages/Page_home/PlayButton", "Ui/Pages/Page_home/GearButton", "Ui/Pages/Page_home/Logo"]:
		if menu.find_child(path.get_file(), true, false) == null:
			push_error("Menü öğesi yok: " + path)
	for t: String in ["shop", "bugs", "home", "quests", "friends"]:
		if menu.find_child("Nav_" + t, true, false) == null:
			push_error("Alt menü sekmesi yok: " + t)
	var expect_tab: Dictionary = {"shop": "ShopPage", "bugs": "SkillsButton", "quests": "DailyRewardLink", "friends": "FriendsPage"}
	for t: String in expect_tab.keys():
		menu.call("_switch_tab", t)
		for i: int in range(8):
			await get_tree().process_frame
		if menu.find_child(str(expect_tab[t]), true, false) == null:
			push_error("Sekme içeriği eksik: %s/%s" % [t, str(expect_tab[t])])
	var owned_n: int = (menu.call("_owned_char_ids") as Array).size()
	menu.call("_switch_tab", "bugs")
	await get_tree().process_frame
	var bug_grid: Node = menu.find_child("CharGrid", true, false)
	if bug_grid == null or bug_grid.get_child_count() != CharacterData.ALL_ORDER.size() or bug_grid.find_children("Locked_*", "", false, false).size() != CharacterData.ALL_ORDER.size() - owned_n:
		_fail("Böcekler sekmesi 13 böceği (kilitliler dahil) göstermiyor")
	# Günlük Ödül ayrı pencere (Görevler'den farklı)
	menu.call("_open_daily_modal")
	await get_tree().process_frame
	var daily_m: Node = menu.find_child("ModalDaily", true, false)
	if daily_m == null or daily_m.find_child("StreakCard", true, false) == null:
		push_error("Günlük Ödül penceresi ya da seri kartı yok")
	elif daily_m is Control:
		ComicUiHelper.close_modal(daily_m as Control)
	menu.call("_switch_tab", "home")
	for i: int in range(8):
		await get_tree().process_frame
	# OYNA → mod kartı
	menu.call("_open_mode_sheet")
	await get_tree().process_frame
	var play_sheet: Node = menu.find_child("ModalPlay", true, false)
	if play_sheet == null:
		push_error("Mod seçim kartı açılmadı")
	else:
		var want_modes: Array[String] = ["Mode_solo", "Mode_daily", "Mode_bots", "Mode_lan"]
		if GameConfig.ONLINE_ENABLED:
			want_modes.append("Mode_online")
		for m: String in want_modes:
			if play_sheet.find_child(m, true, false) == null:
				push_error("Mod eksik: " + m)
		# 1.4.6: kapalı özellik için "Yakında" kartı gösterilmez
		if not GameConfig.ONLINE_ENABLED and play_sheet.find_child("Mode_online", true, false) != null:
			_fail("Çevrimiçi kapalıyken 'Yakında' kartı görünüyor")
		play_sheet.queue_free()
		await get_tree().process_frame
	# Profil kartı ve dişli menüsü: aynı bağlantılar
	for opener: String in ["_open_profile_sheet", "_open_more_sheet"]:
		menu.call(opener)
		await get_tree().process_frame
		var sheet: Node = menu.find_child("ModalProfile" if opener == "_open_profile_sheet" else "ModalMore", true, false)
		if sheet == null:
			push_error("Pencere açılmadı: " + opener)
			continue
		var want_links: Array[String] = ["Link_settings", "Link_album", "Link_guide", "Link_credits"]
		if GameConfig.ONLINE_ENABLED:
			want_links.append("Link_account")
		for l: String in want_links:
			if sheet.find_child(l, true, false) == null:
				push_error("%s içinde bağlantı yok: %s" % [opener, l])
		if opener == "_open_profile_sheet" and (sheet.find_child("NameInput", true, false) == null or sheet.find_child("IdRow", true, false) == null):
			push_error("Profil kartında ad/kimlik yok")
		sheet.queue_free()
		await get_tree().process_frame
	# Ayarlar: yeni anahtarlar
	menu.call("_open_settings_modal")
	await get_tree().process_frame
	var st: Node = menu.find_child("ModalSettings", true, false)
	if st == null or not _has_text(st, "Buton tık ve titreşimi") or not _has_text(st, "Açılış animasyonunu göster"):
		push_error("Ayarlarda tık/titreşim veya açılış anahtarı yok")
	if st == null or not _has_text(st, "Geri bildirim gönder") or not _has_text(st, "Bizi değerlendir") or not _has_text(st, "Yazı boyutu"):
		push_error("Ayarlarda Destek / Yazı boyutu satırı yok")
	_support_checks()
	if st != null:
		st.queue_free()
		await get_tree().process_frame
	# Emeği Geçenler: harf testi satırı
	var cr: Control = CreditsModal.open(menu)
	if cr == null or cr.find_child("TurkishTest", true, false) == null:
		push_error("Emeği Geçenler harf testi yok")
	if cr != null:
		cr.queue_free()
	# Botlar ve LAN pencereleri
	menu.call("_open_bots_modal")
	menu.call("_open_lan_sheet")
	await get_tree().process_frame
	if menu.find_child("BotsStartButton", true, false) == null or menu.find_child("LanHost", true, false) == null:
		push_error("Botlar / Wi-Fi penceresi eksik")
	menu.queue_free()
	await get_tree().process_frame
	print("Faz 13B kontrolleri bitti.")


## #59: geri bildirim adresi, değerlendirme kartı sabitleri ve yazı ölçeği
func _support_checks() -> void:
	if GameConfig.STORE_SHARE_URL != GameConfig.STORE_WEB_URL % GameConfig.ANDROID_PACKAGE_NAME:
		push_error("STORE_SHARE_URL Play sayfasıyla aynı değil")
	if not GameConfig.FEEDBACK_EMAIL.contains("@") or GameConfig.ANDROID_PACKAGE_NAME.is_empty():
		push_error("FEEDBACK_EMAIL / ANDROID_PACKAGE_NAME geçersiz")
	var mail: String = SupportHelper.feedback_mailto()
	if not mail.begins_with("mailto:" + GameConfig.FEEDBACK_EMAIL + "?subject=") or mail.contains(" ") or mail.contains("
"):
		push_error("mailto adresi kodlanmamış: " + mail.left(80))
	if GameConfig.RATE_PROMPT_MIN_MATCHES < 1 or GameConfig.RATE_PROMPT_MAX_SHOWS < 1 or GameConfig.RATE_PROMPT_REPEAT_GAP < 1:
		push_error("RATE_PROMPT sabitleri geçersiz")
	if GameConfig.FONT_SCALE_FACTORS.size() != GameConfig.FONT_SCALE_NAMES.size():
		push_error("FONT_SCALE_FACTORS / NAMES boyu farklı")
	var keep: int = GameConfig.font_scale_level
	GameConfig.apply_font_scale(GameConfig.FONT_SCALE_XLARGE)
	if GameConfig.FS_BODY <= GameConfig.FS_BASE_BODY or GameConfig.FS_HERO > roundi(GameConfig.FS_BASE_HERO * 1.1):
		push_error("Yazı ölçeği uygulanmadı ya da FS_HERO fazla büyüdü")
	GameConfig.apply_font_scale(GameConfig.FONT_SCALE_NORMAL)
	if GameConfig.FS_TINY != GameConfig.FS_BASE_TINY or GameConfig.FS_HERO != GameConfig.FS_BASE_HERO:
		push_error("Normal yazı ölçeği taban değerlere dönmedi")
	GameConfig.apply_font_scale(keep)


## #61: oyun verisi İngilizce çevirisi (translations/data_en.po) ve İngilizce argo süzgeci
## #60: arayüz çevirisi (ui_en.po), dil seçimi ve proje ayarı
func _ui_translation_checks() -> void:
	var fallback: String = str(ProjectSettings.get_setting("internationalization/locale/fallback", "en"))
	if fallback != L10n.LANG_TR:
		push_error("locale/fallback 'tr' olmalı (yoksa Türkçede İngilizce görünür): " + fallback)
	var po: Translation = ResourceLoader.load("res://translations/ui_en.po", "", ResourceLoader.CACHE_MODE_IGNORE) as Translation
	if po == null:
		push_error("ui_en.po yüklenemedi")
		return
	var count: int = 0
	for id: String in po.get_message_list():
		# Bağlamlı (msgctxt) girdiler "bağlammetin" olarak listelenir; onlar aşağıda ayrıca denenir
		if id.is_empty() or id.contains(char(4)):
			continue
		count += 1
	if count < 600:
		push_error("ui_en.po çok az girdi: %d" % count)
	# Cihaz diline göre öneri: listedeki dil kendisi, diğerleri İngilizce
	var sugg: Dictionary = {"tr": "tr", "az": "az", "de": "de", "ar": "ar", "fa": "fa", "ru": "ru", "pt_BR": "pt", "es-MX": "es", "ja": "en", "xx": "en"}
	for os_lang: String in sugg.keys():
		if L10n.suggested_for(os_lang) != str(sugg[os_lang]):
			push_error("Cihaz diline göre dil önerisi hatalı: %s -> %s" % [os_lang, L10n.suggested_for(os_lang)])
	if L10n.resolve("en") != L10n.LANG_EN or L10n.resolve("xx") != L10n.device_language():
		push_error("Kayıtlı dil çözümlemesi hatalı")
	var old_locale: String = TranslationServer.get_locale()
	TranslationServer.add_translation(po)
	L10n.apply(L10n.LANG_EN)
	var expect: Dictionary = {"Ayarlar": "Settings", "Pazar": "Market", "Görevler": "Quests", "Tek Başına": "Solo"}
	for k: String in expect.keys():
		if L10n.t(k) != str(expect[k]):
			push_error("Arayüz çevirisi hatalı: %s -> %s" % [k, L10n.t(k)])
	if String(TranslationServer.translate("Usta", "short_name")) != "Mechanic":
		push_error("Bağlamlı çeviri (short_name) çalışmıyor")
	if L10n.t("+%d Kırıntı") % 5 != "+5 Crumb":
		push_error("Biçimli çeviri hatalı")
	# #64: Kırıntı sayısı dilin çoğul kuralıyla
	if GameConfig.crumbs_text("+%d Kırıntı", 1) != "+1 Crumb" or GameConfig.crumbs_text("+%d Kırıntı", 5) != "+5 Crumbs":
		push_error("İngilizce Kırıntı çoğulu hatalı: " + GameConfig.crumbs_text("+%d Kırıntı", 1))
	if GameConfig.crumbs_text("%s Kırıntı", 2500, "2.500") != "2.500 Crumbs":
		push_error("Fiyat biçimli Kırıntı çoğulu hatalı")
	L10n.apply(L10n.LANG_TR)
	if L10n.t("Ayarlar") != "Ayarlar":
		push_error("Türkçede kaynak metin görünmeli (fallback)")
	TranslationServer.set_locale(old_locale)
	TranslationServer.remove_translation(po)
	print("Arayüz çevirisi kontrolleri bitti: %d girdi." % count)


func _data_translation_checks() -> void:
	var po_path: String = "res://translations/data_en.po"
	# Önbelleği atla: proje ayarından yüklenen örneği kaldırmayalım
	var po: Translation = ResourceLoader.load(po_path, "", ResourceLoader.CACHE_MODE_IGNORE) as Translation
	if po == null:
		push_error("data_en.po yüklenemedi")
		return
	var count: int = 0
	for id: String in po.get_message_list():
		if not id.is_empty():
			count += 1
	if count < 700:
		push_error("data_en.po çok az girdi: %d" % count)
	var old_locale: String = TranslationServer.get_locale()
	TranslationServer.add_translation(po)
	TranslationServer.set_locale("en")
	var expect: Dictionary = {
		GameConfig.translated(str(CharacterData.get_character("diva")["display_name"])): "Diva Bug",
		GameConfig.translated(str(GameConfig.get_event_def("annem")["name"])): "Mom's Home!",
		GameConfig.translated(str(GameConfig.POWERUP_DEFS["turbo"]["name"])): "Turbo Wings",
		str(GameConfig.get_level_config(8)["name"]): "Legendary Bug +2",
		GameConfig.level_hint_text(4): "Appears at stage 4",
		GameConfig.daily_task_text("karakter_mac", 2, "duktur"): "Play 2 runs as Doctor Bug",
		GameConfig.last_seen_text(1000, 1000 + 7200): "Last seen: 2 h ago",
	}
	for got: String in expect.keys():
		if got != str(expect[got]):
			push_error("İngilizce veri çevirisi hatalı: '%s' (beklenen '%s')" % [got, str(expect[got])])
	var cause: String = GameConfig.get_random_death_cause_line("tavan", "Ali")
	if not cause.begins_with("Ali ") or not (cause.contains("lamp") or cause.contains("chandelier")):
		push_error("Ölüm sebebi çevrilmedi: " + cause)
	var lose_tr: Array = CharacterData.LOSE_LINES["klasik"] as Array
	var lose_en: String = CharacterData.get_random_lose_line("klasik")
	if lose_tr.has(lose_en) or lose_en.is_empty():
		push_error("Sinirli portre repliği çevrilmedi: " + lose_en)
	# İngilizce süzgeç: küfür yıldızlanır, "am"/"sick" gibi sıradan kelimeler dokunulmaz
	var en_cases: Dictionary = {
		"Holy shit, you bastard!": "Holy s***, you b******!",
		"Piss off, smartass.": "P*** off, s*******.",
		"I am sick of this hell.": "I am sick of this h***.",
		"Hello, classic assistant.": "Hello, classic assistant.",
	}
	for src: String in en_cases.keys():
		var got_en: String = GameConfig.censor_for(src, "en")
		if got_en != str(en_cases[src]):
			push_error("İngilizce argo süzgeci hatalı: '%s' -> '%s'" % [src, got_en])
	if GameConfig.censor_for("Hassiktir, amına koyim!", "tr") != "H********, a**** k****!":
		push_error("Türkçe argo süzgeci bozuldu: " + GameConfig.censor_for("Hassiktir, amına koyim!", "tr"))
	TranslationServer.set_locale(old_locale)
	TranslationServer.remove_translation(po)
	if GameConfig.translated("Klasik Böcek") != "Klasik Böcek" and not old_locale.begins_with("en"):
		push_error("Dil geri alınamadı")
	print("Veri çevirisi kontrolleri bitti: %d girdi." % count)


## #62: kayıtlı tüm PO dosyaları en ile karşılaştırılır: msgid kümesi aynı (eksik/fazla yok), boş msgstr yok,
## %d/%s sayısı ve sırası aynı, örnek değerlerle biçimleme çökmez, {yer_tutucu} kaynakta var, Language başlığı
## doğru. İngilizce her zaman sıkı (push_error); diğer diller GameConfig.L10N_STRICT false iken UYARI (print).
func _l10n_po_checks() -> void:
	var registered: PackedStringArray = ProjectSettings.get_setting("internationalization/locale/translations", PackedStringArray()) as PackedStringArray
	var files: Array[String] = L10n.po_files()
	if files.size() != (L10n.codes().size() - 1) * L10n.PO_PREFIXES.size():
		push_error("PO dosya listesi eksik: %d" % files.size())
	for p: String in files:
		if not registered.has(p):
			push_error("Çeviri dosyası proje ayarında kayıtlı değil: " + p)
		if not ResourceLoader.exists(p):
			push_error("Çeviri dosyası yok: " + p)
	var fmt: RegEx = RegEx.new()
	fmt.compile("%(?:\\d+\\$)?[-+0]?\\d*(?:\\.\\d+)?[sdifcxXov]")
	var brace: RegEx = RegEx.new()
	brace.compile("\\{[a-z_]+\\}")
	var ctx_sep: String = char(4)
	var warned: int = 0
	for prefix: String in L10n.PO_PREFIXES:
		var en_po: Translation = ResourceLoader.load(L10n.po_path(prefix, L10n.LANG_EN), "", ResourceLoader.CACHE_MODE_IGNORE) as Translation
		if en_po == null:
			push_error("%s_en.po yüklenemedi" % prefix)
			continue
		var en_ids: Dictionary = {}
		for id: String in en_po.get_message_list():
			if not id.is_empty():
				en_ids[id] = true
		# Bağlamlı girdi biçimi (L10n._install_en_fill buna dayanır): "bağlam" + char(4) + "metin"
		if prefix == "ui" and not en_ids.has("short_name" + ctx_sep + "Usta"):
			push_error("Bağlamlı PO girdisi beklenen biçimde listelenmiyor (short_name/Usta)")
		for code: String in L10n.codes():
			if code == L10n.LANG_TR:
				continue
			var strict: bool = code == L10n.LANG_EN or GameConfig.L10N_STRICT
			var fname: String = "%s_%s.po" % [prefix, code]
			var po: Translation = en_po if code == L10n.LANG_EN else ResourceLoader.load(L10n.po_path(prefix, code), "", ResourceLoader.CACHE_MODE_IGNORE) as Translation
			if po == null:
				push_error(fname + " yüklenemedi")
				continue
			var issues: Array[String] = []
			if po.locale.get_slice("_", 0) != code:
				issues.append("Language başlığı '%s'" % po.locale)
			var have: Dictionary = {}
			for id: String in po.get_message_list():
				if not id.is_empty():
					have[id] = true
			var missing: int = 0
			for id: String in en_ids.keys():
				if not have.has(id):
					missing += 1
					if missing <= 3:
						issues.append("eksik: " + id.replace(ctx_sep, " | "))
					continue
				var is_ctx: bool = id.contains(ctx_sep)
				var src: String = id.get_slice(ctx_sep, 1) if is_ctx else id
				var msg: String = String(po.get_message(src, id.get_slice(ctx_sep, 0))) if is_ctx else String(po.get_message(id))
				var bad: String = _l10n_entry_issue(src, msg, fmt, brace)
				if not bad.is_empty():
					issues.append(bad + ": " + src)
			if missing > 3:
				issues.append("... toplam %d eksik girdi" % missing)
			for id: String in have.keys():
				if not en_ids.has(id):
					issues.append("en'de olmayan girdi: " + id.replace(ctx_sep, " | "))
			if issues.is_empty():
				continue
			if strict:
				for i: int in range(mini(issues.size(), 25)):
					push_error("%s: %s" % [fname, issues[i]])
			else:
				warned += 1
				print("UYARI (L10N_STRICT kapalı) %s: %d/%d girdi, %d eksik, %d sorun. İlk: %s" % [fname, have.size(), en_ids.size(), missing, issues.size(), issues[0]])
	print("Çeviri dosyası kontrolleri bitti: %d dosya, %d uyarılı (L10N_STRICT=%s)." % [files.size(), warned, str(GameConfig.L10N_STRICT)])


## Tek girdinin sorunu ("" = yok): boş çeviri, biçim belirteci farkı, biçimleme, kaynakta olmayan yer tutucu.
func _l10n_entry_issue(src: String, msg: String, fmt: RegEx, brace: RegEx) -> String:
	if msg.strip_edges().is_empty():
		return "boş çeviri"
	var ta: String = ""
	var tb: String = ""
	for m: RegExMatch in fmt.search_all(src.replace("%%", "")):
		ta += m.get_string().right(1)
	for m: RegExMatch in fmt.search_all(msg.replace("%%", "")):
		tb += m.get_string().right(1)
	# Sayı ve sıra aynı olmalı (yoksa % biçimleme çöker ya da yanlış yere yazar)
	if ta != tb or src.count("%%") != msg.count("%%"):
		return "biçim belirteçleri farklı"
	if not ta.is_empty():
		var vals: Array = []
		for ch: String in ta:
			vals.append("x" if ch == "s" else 1)
		var _probe: String = msg % vals
	for m: RegExMatch in brace.search_all(msg):
		if not src.contains(m.get_string()):
			return "kaynakta olmayan yer tutucu " + m.get_string()
	return ""


## #62: dil tablosu, cihaz dili, İngilizce dolgu, font kapsamı, RTL, logo adı, dil seçici, argo süzgeci.
func _l10n_infra_checks() -> void:
	var codes: Array[String] = L10n.codes()
	var expect_codes: Array[String] = ["tr", "en", "az", "ar", "fa", "kk", "uz", "tk", "ky", "ru", "de", "es", "pt"]
	if codes != expect_codes:
		push_error("Dil tablosu beklenenden farklı: " + str(codes))
	var ts: TextServer = TextServerManager.get_primary_interface()
	for code: String in codes:
		if L10n.display_name(code) == code or L10n.game_title(code).strip_edges().is_empty():
			push_error("Dil adı/oyun adı eksik: " + code)
		if L10n.is_rtl(code) != ts.is_locale_right_to_left(code):
			push_error("RTL bayrağı TextServer ile uyuşmuyor: " + code)
		if code != L10n.LANG_TR and L10n.game_title(code) == L10n.TITLE_KEY:
			push_error("Logo adı Türkçe kaldı: " + code)
	# Font kapsamı: her dilin adı, oyun adı ve özel harfleri üç fonttan en az birinde olmalı
	var font_files: Array[FontFile] = []
	for p: String in [AssetHelper.UI_FONT_PATH, AssetHelper.CYRILLIC_FONT_PATH, AssetHelper.ARABIC_FONT_PATH]:
		var ff: FontFile = load(p) as FontFile
		if ff == null:
			push_error("Font yüklenemedi: " + p)
		else:
			font_files.append(ff)
	var samples: Dictionary = {
		"tr": "çğıİöşüÇĞÖŞÜâî", "az": "əƏçğıİöşü", "tk": "ňŇžŽýÝäÄçşü", "uz": "ʻʼOʻGʻoʻgʻ‘’",
		"de": "äöüßÄÖÜ„“", "es": "ñÑáéíóú¿¡", "pt": "ãõçêôàÃÕ",
		"ru": "абвгдеёжзийклмнопрстуфхцчшщъыьэюяЁЯ«»", "kk": "әғқңөұүһіӘҒҚҢӨҰҮҺІ", "ky": "ңөүҢӨҮ",
		"ar": "ابتثجحخدذرزسشصضطظعغفقكلمنهويءآأؤإئةى٠١٢٣٤٥٦٧٨٩،؟", "fa": "پچژگکی۰۱۲۳۴۵۶۷۸۹",
	}
	for code: String in codes:
		var text: String = L10n.display_name(code) + L10n.game_title(code) + str(samples.get(code, "")) + "0123456789%+·…"
		var miss: String = ""
		for ch: String in text:
			var cp: int = ch.unicode_at(0)
			if ch == " ":
				continue
			var ok: bool = false
			for ff: FontFile in font_files:
				if ff.has_char(cp):
					ok = true
					break
			if not ok:
				miss += ch
		if not miss.is_empty():
			push_error("Fontlarda olmayan harf (%s): %s" % [code, miss])
	var old_lang: String = L10n.current()
	# Arapça/Farsça birincil font Baloo Bhaijaan 2; diğerlerinde Baloo 2 + Nunito/Bhaijaan yedek
	var ar_font: FontVariation = AssetHelper.font_for_language("ar") as FontVariation
	if ar_font == null or ar_font.base_font == null or ar_font.base_font.resource_path != AssetHelper.ARABIC_FONT_PATH:
		push_error("Arapça birincil font Baloo Bhaijaan 2 değil")
	var ru_font: FontVariation = AssetHelper.font_for_language("ru") as FontVariation
	if ru_font == null or ru_font.fallbacks.size() < 2:
		push_error("Kiril/Arap yedek fontları eklenmemiş")
	AssetHelper.get_ui_font()
	var theme: Theme = ThemeDB.get_project_theme()
	if theme != null and theme.default_font != null and theme.default_font.fallbacks.is_empty():
		push_error("Tema fontuna yedek fontlar eklenmemiş")
	# Eksik girdi İngilizceye düşer (Türkçe görünmez)
	L10n.apply("de")
	if L10n.current() != "de" or L10n.t("Ayarlar") == "Ayarlar" or String(TranslationServer.translate("Usta", "short_name")) == "Usta":
		push_error("Türkçe dışı dilde eksik girdi Türkçe görünüyor (İngilizce dolgu çalışmıyor): " + L10n.t("Ayarlar"))
	if L10n.t("+%d Kırıntı") % 3 == "+3 Kırıntı":
		push_error("Dolgu biçimli metni çevirmedi")
	# RTL: arayüz Arapça/Farsçada aynalanır, Türkçede aynalanmaz
	var probe: Control = Control.new()
	get_tree().root.add_child(probe)
	var boxed: VBoxContainer = VBoxContainer.new()
	L10n.follow_locale_direction(boxed)
	probe.add_child(boxed)
	if int(ProjectSettings.get_setting("internationalization/rendering/root_node_layout_direction", 0)) != 1:
		push_error("Kök arayüz yönü LTR'ye sabit değil (elle konumlanan öğeler RTL'de kayar)")
	L10n.apply("ar")
	probe.notification(Control.NOTIFICATION_LAYOUT_DIRECTION_CHANGED)
	boxed.notification(Control.NOTIFICATION_LAYOUT_DIRECTION_CHANGED)
	if probe.is_layout_rtl() or not boxed.is_layout_rtl():
		push_error("Arapçada kök LTR, kap tabanlı alt ağaç RTL olmalı: %s / %s" % [str(probe.is_layout_rtl()), str(boxed.is_layout_rtl())])
	if L10n.current() != "ar" or (AssetHelper.get_ui_font() as FontVariation).base_font.resource_path != AssetHelper.ARABIC_FONT_PATH:
		push_error("Arapçada etkin font Baloo Bhaijaan 2 değil")
	if L10n.game_title() != L10n.game_title("ar") or L10n.game_title().is_empty():
		push_error("Arapça logo adı İngilizceye düştü: " + L10n.game_title())
	L10n.apply(L10n.LANG_TR)
	boxed.notification(Control.NOTIFICATION_LAYOUT_DIRECTION_CHANGED)
	if boxed.is_layout_rtl():
		push_error("Türkçede arayüz sağdan sola kaldı")
	if L10n.t("Ayarlar") != "Ayarlar" or L10n.en_fill_count() != 0:
		push_error("Türkçeye dönünce İngilizce dolgu kaldırılmadı")
	probe.free()
	L10n.apply(old_lang)
	# Logo: oyun adı iki satıra dengeli bölünür, Türkçe/Azerice i → İ
	var cases: Dictionary = {"Flying Cockroach|en": "FLYING/COCKROACH", "Uçan Tarakan|az": "UÇAN/TARAKAN",
		"Летающий таракан|ru": "ЛЕТАЮЩИЙ/ТАРАКАН", "Kakerlake|de": "KAKERLAKE", "الصرصور الطائر|ar": "الصرصور/الطائر"}
	for k: String in cases.keys():
		var got: String = "/".join(GameLogo.title_lines(k.get_slice("|", 0), k.get_slice("|", 1)))
		if got != str(cases[k]):
			push_error("Logo satırları hatalı: %s -> %s" % [k, got])
	# Dil seçici: 13 düğme, cihaz dili en üstte
	var host: Control = Control.new()
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	get_tree().root.add_child(host)
	var picker: Control = LanguagePicker.open(host, Callable(), true)
	var n_btn: int = picker.find_children("Lang_*", "Button", true, false).size()
	if n_btn != codes.size():
		push_error("Dil seçicide %d düğme var (%d olmalı)" % [n_btn, codes.size()])
	if picker.find_child("Lang_" + L10n.device_language(), true, false) == null or picker.name != LanguagePicker.ROOT_NAME_SETTINGS:
		push_error("Dil seçicide cihaz dili yok ya da Ayarlar kökü yanlış adlı")
	for i: int in range(3):
		await get_tree().process_frame
	host.queue_free()
	await get_tree().process_frame
	# Argo süzgeci: Türkçe dışı dillerde kısa Türkçe kalıplar ("am", "sik") sıradan kelimelere takılmaz
	for loc: String in ["de", "es", "pt", "az", "ru", "ar"]:
		if GameConfig.censor_for("Ich am Sikh, Siko.", loc) != "Ich am Sikh, Siko.":
			push_error("Argo süzgeci %s dilinde sıradan kelimeyi yıldızladı: %s" % [loc, GameConfig.censor_for("Ich am Sikh, Siko.", loc)])
		if GameConfig.censor_for("Hassiktir, amına koyim!", loc) != "H********, a**** k****!":
			push_error("Argo süzgeci %s dilinde Türkçe küfrü kaçırdı: %s" % [loc, GameConfig.censor_for("Hassiktir, amına koyim!", loc)])
	if GameConfig.censor_for("Sik", "tr") == "Sik":
		push_error("Türkçe kısa kalıplar Türkçede uygulanmalı")
	print("Çok dil altyapısı kontrolleri bitti: %d dil." % codes.size())


## Arapça/Farsça yazı hizası (gecmis #63): kök LTR kalırken yazılar sağa yaslanır, dil dönünce geri alınır.
func _rtl_align_checks() -> void:
	var old_lang: String = L10n.current()
	L10n.apply("ar")
	# Örnek ekran: Rehber penceresi + elle konumlanan (kap dışı) sola yaslı yazı
	var host: Control = Control.new()
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	get_tree().root.add_child(host)
	var gm: GuideModal = GuideModal.new()
	host.add_child(gm)
	var manual: Label = Label.new()
	manual.text = "Ayarlar"
	manual.position = Vector2(20.0, 40.0)
	manual.size = Vector2(300.0, 40.0)
	host.add_child(manual)
	var late: Label = Label.new()
	host.add_child(late)
	late.text = "Pazar"
	late.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var keep: Label = Label.new()
	L10n.keep_ltr(keep)
	host.add_child(keep)
	var pinned_pos: Vector2 = manual.position
	for i: int in 3:
		await get_tree().process_frame
	var bad: Array[String] = []
	for n: Node in host.find_children("*", "Label", true, false):
		var l: Label = n as Label
		if l == keep or not l.is_visible_in_tree():
			continue
		if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT and not l.is_layout_rtl():
			bad.append(str(host.get_path_to(l)))
		if L10n.has_arabic(l.atr(l.text)) and l.text_direction != Control.TEXT_DIRECTION_RTL:
			bad.append("yön:" + str(host.get_path_to(l)))
	if not bad.is_empty():
		push_error("Arapçada sola yaslı / soldan sağa yazı kaldı: " + ", ".join(bad))
	if manual.horizontal_alignment != HORIZONTAL_ALIGNMENT_RIGHT or late.horizontal_alignment != HORIZONTAL_ALIGNMENT_RIGHT:
		push_error("Elle konumlanan yazı Arapçada sağa yaslanmadı")
	if manual.position != pinned_pos or host.is_layout_rtl():
		push_error("RTL hizası konumu kaydırdı: %s" % str(manual.position))
	if keep.horizontal_alignment != HORIZONTAL_ALIGNMENT_LEFT:
		push_error("keep_ltr yazısı çevrildi")
	if GameConfig.level_hint_text(4).contains("'"):
		push_error("Arapçada seviye ipucuna Türkçe ek eklendi: " + GameConfig.level_hint_text(4))
	L10n.apply(L10n.LANG_TR)
	await get_tree().process_frame
	if manual.horizontal_alignment != HORIZONTAL_ALIGNMENT_LEFT or manual.text_direction != Control.TEXT_DIRECTION_AUTO:
		push_error("Türkçeye dönünce yazı hizası geri alınmadı")
	host.free()
	L10n.apply(old_lang)
	print("RTL hizalama kontrolleri bitti")


## #64: denetim düzeltmeleri — kısa adlar, sığdırma, Kırıntı çoğulu, varsayılan ad
func _audit64_checks() -> void:
	var old_lang: String = L10n.current()
	var old_scale: int = GameConfig.font_scale_level
	var font: Font = AssetHelper.get_title_font()
	# Lobi kısa adları: 13 böceğin hepsi, her dilde boş değil, Normal yazıda şeride (128 px) sığar
	var lobby: Script = load("res://scenes/ui/Lobby.gd") as Script
	var shorts: Dictionary = lobby.get_script_constant_map().get("SHORT_NAMES", {}) as Dictionary
	var chip_w: float = (lobby.get_script_constant_map().get("CHIP_SIZE", Vector2(128.0, 0.0)) as Vector2).x
	for cid: String in CharacterData.ALL_ORDER:
		if not shorts.has(cid):
			push_error("Lobi kısa adı eksik: " + cid)
	GameConfig.apply_font_scale(GameConfig.FONT_SCALE_NORMAL)
	for code: String in L10n.codes():
		L10n.apply(code)
		for cid: String in shorts.keys():
			var s: String = String(TranslationServer.translate(str(shorts[cid]), "short_name"))
			var w: float = font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, GameConfig.FS_SMALL).x
			if s.strip_edges().is_empty() or w > chip_w - 4.0:
				push_error("Kısa ad sığmıyor (%s): %s %.0f px" % [code, s, w])
	# Kırıntı çoğulu: Rusça 1 / 3 / 5 / 21, Arapça 6 biçimli kural çökmeden
	L10n.apply("ru")
	var ru_expect: Dictionary = {1: "+1 крошка", 3: "+3 крошки", 5: "+5 крошек", 21: "+21 крошка", 12: "+12 крошек"}
	for n: int in ru_expect.keys():
		if GameConfig.crumbs_text("+%d Kırıntı", n) != str(ru_expect[n]):
			push_error("Rusça Kırıntı çoğulu hatalı: %d -> %s" % [n, GameConfig.crumbs_text("+%d Kırıntı", n)])
	L10n.apply("ar")
	for n: int in [0, 1, 2, 5, 11, 100]:
		if not GameConfig.crumbs_text("Ödül: %d Kırıntı", n).contains(str(n)):
			push_error("Arapça Kırıntı çoğulu hatalı: %d" % n)
	# Varsayılan ad yerelde çevrilir, başka ad olduğu gibi kalır; ağa giden ad Türkçe
	L10n.apply("ru")
	if GameConfig.shown_name(GameConfig.DEFAULT_PLAYER_NAME) == GameConfig.DEFAULT_PLAYER_NAME or GameConfig.shown_name("Aykut") != "Aykut":
		push_error("Varsayılan oyuncu adı çevrilmiyor")
	if NetworkManager.NAME_FILTER.DEFAULT_NAME != GameConfig.DEFAULT_PLAYER_NAME:
		push_error("Varsayılan ad sabitleri ayrıştı")
	if GameConfig.get_random_death_cause_line("terlik", GameConfig.DEFAULT_PLAYER_NAME).contains(GameConfig.DEFAULT_PLAYER_NAME):
		push_error("Ölüm cümlesinde varsayılan ad Türkçe kaldı")
	# Sığdırma: dar etikette yazı küçülür (en az 18), genişleyince geri büyür; iki satır izni
	L10n.apply(L10n.LANG_TR)
	GameConfig.apply_font_scale(GameConfig.FONT_SCALE_XLARGE)
	var host: Control = Control.new()
	get_tree().root.add_child(host)
	# Kap dışı denetim en küçük boyuna (yazı genişliği) büyür; önce kısaltma açılır, sonra boyut verilir
	var lbl: Label = Label.new()
	lbl.text = "Autowerkstatt"
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	host.add_child(lbl)
	lbl.size = Vector2(110.0, 40.0)
	ComicUiHelper.style_label(lbl, GameConfig.FS_TINY, GameConfig.COLOR_INK)
	ComicUiHelper.fit_text(lbl, GameConfig.FS_TINY, 2, GameConfig.FS_BASE_TINY)
	var fs1: int = lbl.get_theme_font_size("font_size")
	if fs1 >= GameConfig.FS_TINY or fs1 < GameConfig.FS_BASE_TINY:
		push_error("fit_text dar etikette küçültmedi: %d" % fs1)
	lbl.size = Vector2(400.0, 40.0)
	await get_tree().process_frame
	if lbl.get_theme_font_size("font_size") != GameConfig.FS_TINY:
		push_error("fit_text genişleyince taban boyuta dönmedi")
	var two: Button = Button.new()
	two.text = "Bot Ekle Bot Ekle Bot Ekle"
	two.clip_text = true
	host.add_child(two)
	two.size = Vector2(150.0, 70.0)
	ComicUiHelper.fit_text(two, GameConfig.FS_SMALL, 2)
	if two.autowrap_mode == TextServer.AUTOWRAP_OFF:
		push_error("fit_text iki satıra bölmedi")
	host.free()
	# Böcek replikleri fontta olmayan yıldız içermez
	for d: String in ["★", "☆"]:
		for lines: Variant in CharacterData.CHARACTERS.values():
			if str(lines).contains(d):
				push_error("Fontta olmayan yıldız karakteri böcek repliğinde")
				break
	GameConfig.apply_font_scale(old_scale)
	L10n.apply(old_lang)
	print("Denetim (#64) kontrolleri bitti: %d kısa ad" % shorts.size())


## IOS_GECIS.md Faz 1: iOS dalları Android'i değiştirmemeli; iOS dışa aktarma ve ses oturumu ayarları.
func _ios_checks() -> void:
	# Android (varsayılan) davranışı aynı kalmalı
	Platform.force_ios = false
	if not Platform.lan_available() or Platform.share_url() != GameConfig.STORE_SHARE_URL or Platform.store_name() != "Google Play":
		push_error("Platform: Android/masaüstü davranışı değişti")
	if GuideModal._visible_pages().size() != GuideModal.PAGES.size():
		push_error("Rehber: iOS dışında sayfa eksik")
	# iOS görünümü
	Platform.force_ios = true
	if Platform.lan_available() != GameConfig.IOS_LAN_ENABLED or Platform.custom_voice_available() != GameConfig.IOS_LAN_ENABLED:
		push_error("Platform: iOS'ta Wi-Fi/özel ses durumu IOS_LAN_ENABLED ile uyuşmuyor")
	if Platform.store_name() != "App Store" or Platform.share_url().contains("play.google"):
		push_error("Platform: iOS mağaza adı/bağlantısı Google Play gösteriyor")
	if GameConfig.IOS_APP_ID.is_empty():
		if SupportHelper.can_rate():
			push_error("iOS: App Store kimliği yokken değerlendirme açık")
		print("UYARI: GameConfig.IOS_APP_ID boş (App Store Connect kaydından sonra doldurulacak).")
	elif not GameConfig.IOS_APP_ID.is_valid_int():
		push_error("iOS: IOS_APP_ID yalnız rakam olmalı")
	if not GameConfig.IOS_LAN_ENABLED:
		for pg: Dictionary in GuideModal._visible_pages():
			if str(pg.get("kind", "")) in ["multi", "voice"]:
				push_error("Rehber: iOS'ta Wi-Fi sayfası görünüyor")
	Platform.force_ios = false
	# Oyuncuya görünen "Google Play" / "Play'de" metni yalnız Platform.pick içinde olabilir (Apple 2.3.10)
	var leak_re: RegEx = RegEx.create_from_string("\"[^\"]*(Google Play|Play'de|Play Store)[^\"]*\"")
	for path: String in _gd_files("res://scenes") + _gd_files("res://core") + _gd_files("res://autoload") + _gd_files("res://data"):
		if path.ends_with("StoreService.gd") or path.ends_with("Platform.gd") or path.ends_with("Monetization.gd"):
			continue  # Android'e özel faturalama metinleri ve platform yardımcısı
		var lines: PackedStringArray = FileAccess.get_file_as_string(path).split("
")
		for i: int in range(lines.size()):
			var ln: String = lines[i].strip_edges()
			if ln.begins_with("#") or ln.contains("Platform.pick") or ln.contains("STORE_SHARE_URL") or ln.contains("STORE_WEB_URL"):
				continue
			if leak_re.search(ln) != null and not lines[maxi(i - 1, 0)].contains("Platform.pick"):
				push_error("iOS'ta görünecek mağaza adı (Platform.pick kullan): %s:%d" % [path, i + 1])
	# Ses oturumu: mikrofon (Benim Lafım) iOS'ta da açık; oyun sesi AppleBridge ile Ambient'e alınır
	# (sessiz tuşu), kayıt sırasında PlayAndRecord. Bu çağrılar kaybolursa sessiz tuşu yok sayılır.
	if not bool(ProjectSettings.get_setting("audio/driver/enable_input.ios", ProjectSettings.get_setting("audio/driver/enable_input", false))):
		push_error("project.godot: iOS'ta mikrofon girişi kapalı (Benim Lafım çalışmaz)")
	if int(ProjectSettings.get_setting("audio/general/ios/session_category", 0)) != 0:
		push_error("project.godot: audio/general/ios/session_category Ambient (0) olmalı")
	if not FileAccess.get_file_as_string("res://autoload/AudioManager.gd").contains("AppleBridge.set_audio_session(false)"):
		push_error("AudioManager: iOS ses oturumu açılışta Ambient'e alınmıyor")
	var rec_src: String = FileAccess.get_file_as_string("res://scenes/ui/VoiceRecorderModal.gd")
	if not rec_src.contains("AppleBridge.set_audio_session(true)") or not rec_src.contains("_ask_ios_permission"):
		push_error("VoiceRecorderModal: iOS mikrofon izni / ses oturumu geçişi yok")
	# AdMob iOS: eklenti açık (reklam altyapısı hazır), App ID GameConfig ile aynı. Reklam IOS_ADS_ENABLED ile açılır.
	# Varsayılan değerler project.godot'a yazılmaz (eklentinin varsayılanı: açık, Google test App ID)
	if not bool(ProjectSettings.get_setting("admob/general/ios/enabled", true)):
		push_error("AdMob iOS eklentisi kapalı")
	if str(ProjectSettings.get_setting("admob/general/ios/app_id", "ca-app-pub-3940256099942544~1458002511")) != GameConfig.IOS_ADMOB_APP_ID:
		push_error("project.godot admob/general/ios/app_id ile GameConfig.IOS_ADMOB_APP_ID farklı")
	if GameConfig.IOS_ADS_ENABLED and (GameConfig.IOS_REWARDED_ID.is_empty() or GameConfig.IOS_ADMOB_APP_ID.contains("3940256099942544")):
		push_error("iOS reklam açık ama gerçek AdMob kimlikleri yok")
	# iOS'ta Android'deki her özellik olmalı: satın alma, paylaş, Wi-Fi, Benim Lafım
	Platform.force_ios = true
	if not Platform.lan_available() or not Platform.custom_voice_available():
		push_error("iOS: Wi-Fi / Benim Lafım kapalı (Android ile aynı olmalı)")
	Platform.force_ios = false
	for need: Array in [["res://core/StoreService.gd", "_start_apple"], ["res://core/ShareHelper.gd", "AppleBridge.share"],
			["res://core/AdService.gd", "AppleBridge.request_tracking"], ["res://net/LanDiscovery.gd", "_answer_probes"]]:
		if not FileAccess.get_file_as_string(str(need[0])).contains(str(need[1])):
			push_error("iOS karşılığı eksik: %s (%s)" % [need[0], need[1]])
	if LanDiscovery.get_probe_targets().size() > 3 * 254:
		push_error("LanDiscovery: sorgu hedefi çok fazla")
	# iOS dışa aktarma ön ayarı
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load("res://export_presets.cfg") != OK:
		push_error("export_presets.cfg okunamadı")
		return
	var ios_sec: String = ""
	var aab_name: String = ""
	for sec: String in cfg.get_sections():
		if sec.ends_with(".options") or not sec.begins_with("preset."):
			continue
		if str(cfg.get_value(sec, "platform", "")) == "iOS":
			ios_sec = sec + ".options"
		elif str(cfg.get_value(sec, "name", "")).contains("AAB"):
			aab_name = str(cfg.get_value(sec + ".options", "version/name", ""))
	if ios_sec.is_empty():
		push_error("iOS dışa aktarma ön ayarı yok")
		return
	var proj_ver: String = str(ProjectSettings.get_setting("application/config/version", ""))
	var ios_ver: String = str(cfg.get_value(ios_sec, "application/short_version", ""))
	if ios_ver != proj_ver or ios_ver != aab_name:
		push_error("Sürüm uyuşmuyor: iOS %s, proje %s, AAB %s" % [ios_ver, proj_ver, aab_name])
	if str(cfg.get_value(ios_sec, "application/min_ios_version", "")) != "15.0":
		push_error("iOS: min_ios_version 15.0 olmalı")
	if int(cfg.get_value(ios_sec, "application/targeted_device_family", 2)) != 0:
		push_error("iOS: yalnız iPhone (targeted_device_family=0) olmalı")
	if str(cfg.get_value(ios_sec, "application/bundle_identifier", "")) != GameConfig.ANDROID_PACKAGE_NAME:
		push_error("iOS paket kimliği Android ile aynı olmalı")
	if str(cfg.get_value(ios_sec, "privacy/microphone_usage_description", "")).is_empty():
		push_error("iOS: mikrofon açıklaması boş (Godot ikili dosyası mikrofon API'sine bağlı, Apple ister)")
	var plist: String = str(cfg.get_value(ios_sec, "application/additional_plist_content", ""))
	if plist.contains("NSBonjourServices") or plist.contains("ITSAppUsesNonExemptEncryption") or plist.contains("UIRequiresFullScreen"):
		push_error("iOS ek plist: NSBonjourServices kullanılmıyor; ITSAppUsesNonExemptEncryption ve UIRequiresFullScreen Godot tarafından zaten ekleniyor (çift anahtar)")
	if bool(cfg.get_value(ios_sec, "privacy/tracking_enabled", false)) and not GameConfig.IOS_ADS_ENABLED:
		push_error("iOS: izleme (ATT) açık ama reklam yok")
	if not plist.contains("NSLocalNetworkUsageDescription"):
		push_error("iOS: yerel ağ izin metni yok (Wi-Fi'de oda arama)")
	# Bu işte eklenen metinler İngilizce PO'da olmalı (diğer diller _l10n_po_checks ile eşitlenir)
	var en_po: Translation = ResourceLoader.load("res://translations/ui_en.po", "", ResourceLoader.CACHE_MODE_IGNORE) as Translation
	var must: Array[String] = [GameConfig.ONLINE_SOON_TEXT_NO_LAN, "App Store'da puan ver, mahalle büyüsün",
		"Arkadaşlarla · Yakında", "Aynı Wi-Fi'de oynama iPhone'a yakında geliyor.", "YENİ REKOR!"]
	for t_v: Variant in GameConfig.DEATH_TITLES.values():
		must.append(str(t_v))
	for m_txt: String in must:
		if en_po == null or String(en_po.get_message(m_txt)).is_empty():
			push_error("ui_en.po'da yok: " + m_txt)
	# Elenme kartı: Tekrar Dene en büyük, diğer düğmeler en az dokunma boyutunda
	if GameConfig.DEATH_RETRY_H <= GameConfig.TOUCH_MIN_SIZE:
		push_error("Tekrar Dene diğer düğmelerden büyük olmalı")
	print("iOS kontrolleri bitti.")


func _gd_files(dir_path: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return out
	for f: String in dir.get_files():
		if f.ends_with(".gd"):
			out.append(dir_path.path_join(f))
	for d: String in dir.get_directories():
		out.append_array(_gd_files(dir_path.path_join(d)))
	return out


# ---------------------------------------------------------------------------
# 1.4.5 kontrolleri. Hata "TEST HATASI" ile başlar; CI bu satırı görünce düşer.
# ---------------------------------------------------------------------------

func _fail(msg: String) -> void:
	push_error("TEST HATASI: " + msg)


func _v145_checks() -> void:
	_save_migration_checks()
	await _resume_checks()
	_store_title_checks()
	await _level_label_checks()
	await _keyboard_checks()
	await _challenge_checks()
	await _goal_stats_checks()
	_daily_medal_checks()
	await _boss_checks()
	_rival_checks()
	await _surprise_reveal_checks()
	_v146_checks()
	_v147_checks()
	_safe_save_checks()
	_v148_checks()
	_v149_checks()
	print("1.4.5 kontrolleri bitti.")


## Eski sürüm (1.4.4, [meta] yok) kaydı: göçten sonra hiçbir ilerleme kaybolmamalı.
func _save_migration_checks() -> void:
	var path: String = "user://ci_eski_save.cfg"
	var spath: String = "user://ci_eski_settings.cfg"
	for p: String in [path, spath, "user://ci_eski_save_yedek_v0.cfg", "user://ci_eski_settings_yedek_v0.cfg"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	var old: ConfigFile = ConfigFile.new()
	old.set_value("eco", "kirinti", 1234)
	old.set_value("eco", "unlocked_chars", ["klasik", "plaza", "deli"]) # temel böceklerden bazıları eksik
	old.set_value("eco", "unlocked_skins", ["plaza_kostum_1"])
	old.set_value("eco", "selected_skins", {"plaza": "plaza_kostum_1"})
	old.set_value("eco", "last_daily_date", "2026-12-01")
	old.set_value("streak", "count", 9)
	old.set_value("streak", "best", 4) # bozuk: en iyi < güncel
	old.set_value("level", "xp", 2500)
	old.set_value("bugs", "xp", {"plaza": 340, "deli": "70"})
	old.set_value("album", "counts", {"anne": 3})
	old.set_value("quests", "date", "2026-12-01")
	old.save_encrypted_pass(path, GameConfig.SAVE_PASS)
	if SaveMigration.run_save_file(path, GameConfig.SAVE_PASS) != 0:
		_fail("Eski kayıt sürümü 0 okunmadı")
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load_encrypted_pass(path, GameConfig.SAVE_PASS) != OK:
		_fail("Göç sonrası kayıt açılamadı")
		return
	if SaveMigration.version_of(cfg) != SaveMigration.CURRENT:
		_fail("Göç sonrası sürüm yazılmadı")
	if int(cfg.get_value("eco", "kirinti", 0)) != 1234 or int(cfg.get_value("level", "xp", 0)) != 2500:
		_fail("Göçte Kırıntı/seviye kayboldu")
	var uc: Array = cfg.get_value("eco", "unlocked_chars", []) as Array
	for c: String in ["klasik", "plaza", "deli", "diva", "duktur", "halaybasi"]:
		if not uc.has(c):
			_fail("Göçte böcek kayboldu: " + c)
	if not (cfg.get_value("eco", "unlocked_skins", []) as Array).has("plaza_kostum_1") or str((cfg.get_value("eco", "selected_skins", {}) as Dictionary).get("plaza", "")) != "plaza_kostum_1":
		_fail("Göçte kostüm kayboldu")
	if int(cfg.get_value("streak", "count", 0)) != 9 or int(cfg.get_value("streak", "best", 0)) != 9:
		_fail("Göçte seri düzeltilmedi")
	var bx: Dictionary = cfg.get_value("bugs", "xp", {}) as Dictionary
	if int(bx.get("plaza", 0)) != 340 or int(bx.get("deli", 0)) != 70:
		_fail("Göçte böcek gelişimi kayboldu")
	if int((cfg.get_value("album", "counts", {}) as Dictionary).get("anne", 0)) != 3 or str(cfg.get_value("quests", "date", "")) != "2026-12-01":
		_fail("Göçte albüm/görev kayboldu")
	if not FileAccess.file_exists("user://ci_eski_save_yedek_v0.cfg"):
		_fail("Göç öncesi yedek alınmadı")
	# İkinci açılış: zaten güncel, dokunulmaz
	if SaveMigration.run_save_file(path, GameConfig.SAVE_PASS) != SaveMigration.CURRENT:
		_fail("Güncel kayıt yeniden göç etti")
	# Ayarlar/rekorlar
	var st: ConfigFile = ConfigFile.new()
	st.set_value("records", "best_score", 88.0)
	st.set_value("records", "best_score_zor", 41)
	st.set_value("game", "best_score", 120)
	st.set_value("audio", "muted", true)
	st.save(spath)
	SaveMigration.run_plain_file(spath)
	st = ConfigFile.new()
	st.load(spath)
	if int(st.get_value("records", "best_score", 0)) != 120 or int(st.get_value("records", "best_score_zor", 0)) != 41 or not bool(st.get_value("audio", "muted", false)):
		_fail("Ayar/rekor göçü hatalı")
	if SaveMigration.version_of(st) != SaveMigration.CURRENT:
		_fail("Ayar dosyasına sürüm yazılmadı")
	for p: String in [path, spath, "user://ci_eski_save_yedek_v0.cfg", "user://ci_eski_settings_yedek_v0.cfg"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	print("Kayıt göçü kontrolleri bitti.")


## Kaldığın yerden devam: kayıt/okuma, geçerlilik, GameWorld'ün kalınan saniyeye atlaması, ölünce silinme.
func _resume_checks() -> void:
	RunResume.clear()
	var base: Dictionary = {
		"seed": 4242, "time": 30.0, "score": 17, "pairs": 15, "level": 2, "char": "klasik", "bg": "mutfak",
		"difficulty": GameConfig.DIFFICULTY_NORMAL, "kaos": "", "daily": false, "date": Time.get_date_string_from_system(),
		"revives": 0, "ad_revives": 0, "clean": 1, "tray": ["turbo", "kalkan"], "y": 600.0,
	}
	RunResume.save(base)
	var d: Dictionary = RunResume.load_saved()
	if d.is_empty() or int(d["seed"]) != 4242 or int(d["score"]) != 17:
		_fail("Devam kaydı okunamadı")
		return
	if not RunResume.load_saved(int(Time.get_unix_time_from_system()) + 8 * 24 * 3600).is_empty():
		_fail("Çok eski devam kaydı geçerli sayıldı")
	var daily_old: Dictionary = d.duplicate()
	daily_old["daily"] = true
	daily_old["date"] = "2000-01-01"
	if RunResume.is_valid(daily_old):
		_fail("Dünkü Günün Mutfağı kaydı geçerli sayıldı")
	var short: Dictionary = d.duplicate()
	short["time"] = 1.0
	if RunResume.is_valid(short):
		_fail("Çok kısa koşu devam kaydı sayıldı")
	# Oyunda devam
	NetworkManager.prepare_single_player_seed(4242)
	NetworkManager.selected_char_id = "klasik"
	RunResume.pending = d
	var world: Node = (load("res://scenes/game/GameWorld.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(world)
	await get_tree().process_frame
	if RunResume.has_saved():
		_fail("Devam başlayınca eski kayıt silinmedi")
	if float(world.get("match_time")) < 30.0 or int(world.get("score")) != 17 or int(world.get("passed_pairs")) != 15:
		_fail("Devam: süre/skor geri yüklenmedi")
	var hud: Node = world.get("hud") as Node
	if str(hud.call("get_powerup_at", 0)) != "turbo" or str(hud.call("get_powerup_at", 1)) != "kalkan":
		_fail("Devam: güçlendiriciler geri yüklenmedi")
	var tl: ObstacleTimeline = world.get("timeline") as ObstacleTimeline
	var idx: int = int(world.get("next_slipper_idx"))
	if idx <= 0 or idx >= tl.slippers.size() or float(tl.slippers[idx]["distance"]) < tl.distance_at(30.0):
		_fail("Devam: geçilmiş engeller atlanmadı")
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 6000:
		await get_tree().process_frame
		if bool(world.get("match_active")):
			break
	var lp: Node = world.get("local_player") as Node
	if not bool(world.get("match_active")) or lp == null:
		_fail("Devam: geri sayım sonrası uçuş başlamadı")
	elif float(lp.get("_post_invuln_remaining")) <= 0.0:
		_fail("Devam: koruma verilmedi")
	# Arka plana alınma bildirimi kaydı yazar, ölüm siler
	world.set("match_time", 31.0)
	world.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	if not RunResume.has_saved():
		_fail("Arka plana alınınca koşu kaydedilmedi")
	if lp != null:
		lp.call("die", "ci")
	await get_tree().process_frame
	if RunResume.has_saved():
		_fail("Ölünce devam kaydı silinmedi")
	get_tree().paused = false
	world.queue_free()
	await get_tree().process_frame
	RunResume.clear()
	print("Kaldığın yerden devam kontrolleri bitti.")


## B1: paylaşım görsellerinde yeni mağaza adı, platforma göre mağaza.
func _store_title_checks() -> void:
	if L10n.store_title(false, L10n.LANG_TR) != "Uçan Hamam Böceği: Terlik Kaç" or L10n.store_title(true, L10n.LANG_EN) != "Uçan Hamam Böceği: Terlik Kaç":
		_fail("Mağaza adı (Terlik Kaç) yanlış")
	var line: String = Platform.store_line()
	if not line.begins_with(Platform.store_name() + ": "):
		_fail("Paylaşım mağaza satırı hatalı: " + line)
	for path: String in ["res://scenes/ui/DeathComicCard.gd", "res://scenes/ui/Hud.gd"]:
		var src: String = FileAccess.get_file_as_string(path)
		if src.contains("store_name() + \": \" + L10n.game_title()") or not src.contains("Platform.store_line()"):
			_fail("Eski uygulama adı paylaşım şeridinde: " + path)
	var lbl: Label = Label.new()
	lbl.size = Vector2(200.0, 40.0)
	lbl.text = "App Store: Uçan Hamam Böceği: Terlik Kaç"
	Platform.fit_label_font(lbl, AssetHelper.get_ui_font(), 34)
	if lbl.get_theme_font_size("font_size") >= 34:
		_fail("Uzun mağaza adı şeride sığdırılmadı")
	lbl.free()
	print("Mağaza adı kontrolleri bitti.")


## B2: "Oyuncu Sv." ortak, "Böcek Sv." böceğe özel ve kartta ayrı görünür.
func _level_label_checks() -> void:
	for path: String in ["res://scenes/ui/MainMenu.gd", "res://scenes/ui/Hud.gd"]:
		var src: String = FileAccess.get_file_as_string(path)
		if src.contains("tr(\"SEV. %d\")") or not src.contains("OYUNCU SV. %d"):
			_fail("Oyuncu seviyesi 'Oyuncu Sv.' olarak etiketlenmemiş: " + path)
	if not FileAccess.get_file_as_string("res://scenes/ui/Lobby.gd").contains("tr(\"Böcek Sv. %d\")"):
		_fail("Lobi böcek seviyesini 'Böcek Sv.' göstermiyor")
	var holder: Control = Control.new()
	get_tree().root.add_child(holder)
	var card: Node = (load("res://scenes/ui/CharacterCard.tscn") as PackedScene).instantiate()
	holder.add_child(card)
	card.call("setup", "klasik")
	card.call("set_compact_wanted", true)
	await get_tree().process_frame
	var badge: Label = card.find_child("BugLevelBadge", true, false) as Label
	if badge == null or not badge.visible or badge.text != tr("Böcek Sv. %d") % Monetization.bug_level("klasik"):
		_fail("Karakter kartında Böcek Sv. rozeti yok")
	# Rozet karakterin yüzüne ve ARANIYOR/SEÇİLİ damgasına binmemeli (Böcekler sayfası, 1.4.5 testi)
	for sel: bool in [false, true]:
		card.call("set_selected", sel)
		for i: int in range(3):
			await get_tree().process_frame
		if badge == null:
			break
		var icon: Control = card.get("icon_rect") as Control
		var stamp: Control = card.find_child("WantedStamp", true, false) as Control
		var b_rect: Rect2 = badge.get_global_rect()
		if badge.get_parent().name != "CompactVBox" or b_rect.position.y < icon.get_global_rect().end.y - 1.0:
			_fail("Böcek Sv. rozeti karakter portresinin üstüne biniyor")
		if stamp != null and stamp.visible != sel:
			_fail("Damga yalnız seçili böcekte görünmeli")
		if stamp != null and stamp.visible and b_rect.intersects(stamp.get_global_rect().grow(4.0)):
			_fail("Böcek Sv. rozeti ARANIYOR/SEÇİLİ damgasıyla çakışıyor")
		if not Rect2(Vector2.ZERO, card.size).grow(1.0).encloses(Rect2(b_rect.position - card.global_position, b_rect.size)):
			_fail("Böcek Sv. rozeti kartın dışına taşıyor")
	holder.queue_free()
	# Ölüm Karesi alt şeridi: logo mağaza satırının üstüne binmemeli (logo sahnesinin en küçük boyu 480 px)
	var strip_root: Control = Control.new()
	get_tree().root.add_child(strip_root)
	var dcc: DeathComicCard = DeathComicCard.new()
	strip_root.add_child(dcc)
	dcc.call("_add_strip", strip_root, Rect2(40.0, 1220.0, 1000.0, 120.0), 56)
	await get_tree().process_frame
	var s_logo: Control = strip_root.find_child("StripLogo", true, false) as Control
	var s_link: Label = strip_root.find_child("StoreLink", true, false) as Label
	if s_logo == null or s_link == null:
		_fail("Ölüm Karesi şeridi: logo ya da mağaza satırı bulunamadı")
	else:
		var font: Font = AssetHelper.get_ui_font()
		var fs: int = s_link.get_theme_font_size("font_size")
		var text_w: float = font.get_string_size(s_link.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var text_left: float = s_link.position.x + s_link.size.x - text_w
		if s_logo.get_rect().end.x > s_link.position.x or s_logo.get_rect().end.x > text_left:
			_fail("Ölüm Karesi şeridinde logo mağaza satırının üstüne biniyor: logo %s, yazı solu %.0f" % [s_logo.get_rect(), text_left])
	strip_root.queue_free()
	print("Seviye etiketi kontrolleri bitti.")


## B3: ekran klavyesi açılınca odaktaki yazı alanı klavyenin üstüne kayar, kapanınca geri gelir.
func _keyboard_checks() -> void:
	if KeyboardAvoider.needed_shift(Rect2(0, 1100, 300, 60), 1280.0, 500.0) <= 0.0:
		_fail("Klavye kaydırma hesabı: alttaki alan kaydırılmıyor")
	if KeyboardAvoider.needed_shift(Rect2(0, 200, 300, 60), 1280.0, 500.0) != 0.0:
		_fail("Klavye kaydırma hesabı: üstteki alan boşuna kaydırılıyor")
	var root: Control = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().root.add_child(root)
	var vis_h: float = root.get_viewport().get_visible_rect().size.y
	var le: LineEdit = LineEdit.new()
	le.position = Vector2(40.0, vis_h - 120.0)
	le.size = Vector2(300.0, 60.0)
	root.add_child(le)
	await get_tree().process_frame
	le.grab_focus()
	KeyboardAvoider.debug_kb_height = vis_h * 0.4
	for i: int in range(90):
		await get_tree().process_frame
	var kb_top: float = vis_h - KeyboardAvoider.debug_kb_height
	if le.get_global_rect().end.y > kb_top + 1.0:
		_fail("Klavye açıkken yazı alanı klavyenin altında kaldı (%.0f > %.0f)" % [le.get_global_rect().end.y, kb_top])
	KeyboardAvoider.debug_kb_height = 0.0
	for i: int in range(90):
		await get_tree().process_frame
	if absf(root.position.y) > 0.5:
		_fail("Klavye kapanınca ekran yerine dönmedi")
	KeyboardAvoider.debug_kb_height = -1.0
	root.queue_free()
	await get_tree().process_frame
	print("Klavye kaçınma kontrolleri bitti.")


## B5: Meydan Oku kodu: tohum/zorluk/ısınma taşınır, yazım hatası yakalanır, parkur birebir aynı.
func _challenge_checks() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 77
	for i: int in range(200):
		var sd: int = int(rng.randi()) | 1
		var df: String = ChallengeCode.DIFFS[i % ChallengeCode.DIFFS.size()]
		var nc: bool = i % 3 == 0
		var code: String = ChallengeCode.encode(sd, df, nc)
		var back: Dictionary = ChallengeCode.decode(code.to_lower().replace("0", "o"))
		if back.is_empty() or int(back["seed"]) != sd or str(back["difficulty"]) != df or bool(back["newcomer"]) != nc:
			_fail("Meydan Oku kodu geri çözülmedi: %s" % code)
			return
	var caught: int = 0
	for i: int in range(100):
		var c: String = ChallengeCode.encode(1000 + i * 7919, "normal")
		var pos: int = [0, 1, 2, 3, 5, 6, 7, 8][i % 8]
		var ch: String = c[pos]
		var rep: String = ChallengeCode.ALPHABET[(ChallengeCode.ALPHABET.find(ch) + 1 + i % 5) % 32]
		if ChallengeCode.decode(c.substr(0, pos) + rep + c.substr(pos + 1)).is_empty():
			caught += 1
	if caught < 80:
		_fail("Meydan Oku kodu yazım hatalarını yakalamıyor (%d/100)" % caught)
	if not ChallengeCode.decode("ABC").is_empty() or not ChallengeCode.decode("!!!!-!!!!").is_empty():
		_fail("Geçersiz kod kabul edildi")
	# Aynı kod = aynı parkur (iki ayrı üretim)
	var a: ObstacleTimeline = ObstacleTimeline.new()
	var b: ObstacleTimeline = ObstacleTimeline.new()
	for t: ObstacleTimeline in [a, b]:
		t.difficulty = "zor"
		t.warmup_pairs = GameConfig.WARMUP_PAIR_COUNT
		t.generate(123456789, false)
	for i: int in range(mini(a.slippers.size(), 40)):
		if not is_equal_approx(float(a.slippers[i]["gap_y"]), float(b.slippers[i]["gap_y"])) or not is_equal_approx(float(a.slippers[i]["distance"]), float(b.slippers[i]["distance"])):
			_fail("Aynı tohum farklı parkur üretti")
			break
	# Oyunda: kodla açılan koşu zorluğu ve ısınmayı koddan alır, elenme kartında kod gönderilir
	var code2: String = ChallengeCode.encode(987654, "kolay", true)
	var info: Dictionary = ChallengeCode.decode(code2)
	NetworkManager.prepare_single_player_seed(987654)
	info["code"] = code2
	NetworkManager.challenge = info
	var world: Node = (load("res://scenes/game/GameWorld.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(world)
	await get_tree().process_frame
	if str(world.get("match_difficulty")) != "kolay" or (world.get("timeline") as ObstacleTimeline).warmup_pairs != GameConfig.NEWCOMER_WARMUP_PAIRS:
		_fail("Meydan Oku koşusu kodun zorluk/ısınmasını almadı")
	if str(world.call("challenge_code")) != code2:
		_fail("Meydan Oku: koşunun kodu farklı (%s != %s)" % [str(world.call("challenge_code")), code2])
	var hud: Node = world.get("hud") as Node
	hud.call("set_challenge_code", code2, 42)
	if not str(hud.call("challenge_share_text")).contains(code2):
		_fail("Meydan Oku paylaşım metninde kod yok")
	hud.call("show_death_panel", 42, "klasik", "ust_engel")
	for i: int in range(5):
		await get_tree().process_frame
	var send: Button = hud.find_child("ChallengeSend", true, false) as Button
	if send == null or not send.visible:
		_fail("Elenme kartında 'Kodu gönder' yok")
	world.queue_free()
	NetworkManager.prepare_single_player_seed()
	await get_tree().process_frame
	print("Meydan Oku kontrolleri bitti.")


## B6 + B10: mikro hedef, ustalık unvanı ve kişisel istatistik (yakın kaçış toplamı, en iyi seri).
func _goal_stats_checks() -> void:
	var g1: MicroGoals = MicroGoals.for_seed(555)
	var g2: MicroGoals = MicroGoals.for_seed(555)
	if g1.def != g2.def:
		_fail("Mikro hedef aynı tohumda farklı")
	var seen: Dictionary = {}
	for sd: int in range(1, 60):
		seen[str(MicroGoals.for_seed(sd).def["id"])] = true
	if seen.size() < MicroGoals.DEFS.size():
		_fail("Mikro hedeflerin bazıları hiç çıkmıyor")
	var g: MicroGoals = MicroGoals.new()
	g.def = MicroGoals.DEFS[0] # art arda 3 kıl payı
	if g.on_event("combo", 2) or g.progress != 2 or g.on_event("box") or not g.on_event("combo", 3) or not g.done or g.on_event("combo", 4):
		_fail("Mikro hedef ilerlemesi hatalı")
	if MicroGoals.title_for(0) != "" or MicroGoals.title_for(3) != "Çaylak Kaçak" or MicroGoals.title_for(1000) != "Mahalle Efsanesi" or MicroGoals.next_title_at(4) != 10:
		_fail("Ustalık unvan eşikleri hatalı")
	# Kalıcı istatistik: koşu sonu tek seferde eklenir
	var close0: int = Monetization.stats_close_total_value()
	var best0: int = Monetization.stats_best_combo_value()
	Monetization.add_run_stats(7, best0 + 2)
	if Monetization.stats_close_total_value() != close0 + 7 or Monetization.stats_best_combo_value() != best0 + 2:
		_fail("Kişisel istatistik eklenmedi")
	Monetization.add_run_stats(1, 1)
	if Monetization.stats_best_combo_value() != best0 + 2:
		_fail("En iyi seri düşük değerle ezildi")
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load_encrypted_pass(GameConfig.SAVE_PATH, GameConfig.SAVE_PASS)
	if int(cfg.get_value("stats", "close_total", -1)) != close0 + 8:
		_fail("İstatistik kayda yazılmadı")
	# Oyunda: hedef satırı görünür, tamamlanınca Kırıntı + ustalık
	NetworkManager.prepare_single_player_seed(31337)
	var world: Node = (load("res://scenes/game/GameWorld.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(world)
	await get_tree().process_frame
	var chip: Label = (world.get("hud") as Node).find_child("MicroGoalChip", true, false) as Label
	if chip == null or not chip.visible or not chip.text.contains("0/"):
		_fail("Mikro hedef satırı HUD'da yok")
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 6000 and not bool(world.get("match_active")):
		await get_tree().process_frame
	var goal: MicroGoals = world.get("_goal") as MicroGoals
	goal.def = MicroGoals.DEFS[0]
	goal.progress = 0
	var k0: int = Monetization.kirinti
	var m0: int = Monetization.mastery_done_value()
	world.call("_goal_event", "combo", 3)
	if not goal.done or Monetization.kirinti != k0 + MicroGoals.REWARD_KIRINTI or Monetization.mastery_done_value() != m0 + 1:
		_fail("Mikro hedef tamamlanınca ödül/ustalık verilmedi")
	if not FileAccess.get_file_as_string("res://scenes/ui/MainMenu.gd").contains("_build_stats_card(body)"):
		_fail("Profilde istatistik kartı yok")
	world.queue_free()
	await get_tree().process_frame
	RunResume.clear()
	print("Mikro hedef ve istatistik kontrolleri bitti.")


## B8: Günün Mutfağı bronz/gümüş/altın (15/30/50 Kırıntı); gün başına en iyisi, düşüş yazılmaz.
func _daily_medal_checks() -> void:
	var cases: Dictionary = {0: 0, 14: 0, 15: 1, 29: 1, 30: 2, 49: 2, 50: 3, 400: 3}
	for k: int in cases.keys():
		if Monetization.daily_medal_for(k) != int(cases[k]):
			_fail("Madalya eşiği hatalı: %d Kırıntı" % k)
	var day: String = "2099-ci-%d" % Time.get_ticks_usec()
	var tot0: Array[int] = Monetization.daily_medal_totals()
	if not Monetization.record_daily_medal(day, 2) or Monetization.daily_medal(day) != 2:
		_fail("Günün madalyası yazılmadı")
	if Monetization.record_daily_medal(day, 1) or Monetization.daily_medal(day) != 2:
		_fail("Daha düşük madalya iyisini ezdi")
	if not Monetization.record_daily_medal(day, 3) or Monetization.daily_medal_totals()[2] != tot0[2] + 1:
		_fail("Altına yükseltme sayılmadı")
	if Monetization.daily_medal_line().is_empty():
		_fail("Madalya menü satırı boş")
	print("Günün Mutfağı madalya kontrolleri bitti.")


## B7: Haftalık Boss Mutfağı: ISO hafta, desenli ama geçilebilir parkur, haftalık rozet.
func _boss_checks() -> void:
	var mk: Callable = func(y: int, m: int, d: int) -> int:
		return int(Time.get_unix_time_from_datetime_dict({"year": y, "month": m, "day": d, "hour": 12, "minute": 0, "second": 0}))
	var weeks: Dictionary = {"2026-H51": mk.call(2026, 12, 14), "2026-H53": mk.call(2027, 1, 1), "2027-H01": mk.call(2027, 1, 4), "2026-H01": mk.call(2026, 1, 1)}
	for w: String in weeks.keys():
		if BossKitchen.week_id(int(weeks[w])) != w:
			_fail("Boss haftası yanlış: %s != %s" % [BossKitchen.week_id(int(weeks[w])), w])
	if BossKitchen.seed_for("2026-H51") != BossKitchen.seed_for("2026-H51") or BossKitchen.seed_for("2026-H51") == BossKitchen.seed_for("2026-H52"):
		_fail("Boss tohumu haftaya bağlı değil")
	for pat: Dictionary in BossKitchen.PATTERNS:
		var t: ObstacleTimeline = ObstacleTimeline.new()
		t.pattern = str(pat["id"])
		t.generate(BossKitchen.seed_for("2026-H51"), false)
		var plain: ObstacleTimeline = ObstacleTimeline.new()
		plain.generate(BossKitchen.seed_for("2026-H51"), false)
		var differs: bool = false
		for i: int in range(1, mini(t.slippers.size(), 60)):
			var a: Dictionary = t.slippers[i - 1]
			var b: Dictionary = t.slippers[i]
			if absf(float(b["gap_y"]) - float(a["gap_y"])) > GameConfig.GAP_MAX_DELTA_Y + 0.5:
				_fail("Boss deseni geçilemez sıçrama yaptı (%s)" % pat["id"])
				break
			var gs: float = float(b["gap_size"])
			if str(b.get("surprise_type", "")).is_empty() and float(b["gap_y"]) - gs * 0.5 < GameConfig.GAP_TOP_EDGE_MIN - 0.5 or str(b.get("surprise_type", "")).is_empty() and float(b["gap_y"]) + gs * 0.5 > GameConfig.GAP_BOTTOM_EDGE_MAX + 0.5:
				_fail("Boss deseni aralığı ekrandan taşırdı (%s)" % pat["id"])
				break
			if i < plain.slippers.size() and not is_equal_approx(float(b["gap_y"]), float(plain.slippers[i]["gap_y"])):
				differs = true
		if not differs:
			_fail("Boss deseni parkuru değiştirmedi (%s)" % pat["id"])
	# Oyunda: desen uygulanır, hedefte rozet bir kez verilir
	NetworkManager.prepare_single_player_seed(BossKitchen.seed_for("2099-H01"))
	NetworkManager.boss_week = "2099-H01"
	var world: Node = (load("res://scenes/game/GameWorld.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(world)
	await get_tree().process_frame
	if (world.get("timeline") as ObstacleTimeline).pattern.is_empty():
		_fail("Boss Mutfağı'nda desen uygulanmadı")
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 6000 and not bool(world.get("match_active")):
		await get_tree().process_frame
	var had: bool = Monetization.has_boss_badge("2099-H01")
	var k0: int = Monetization.kirinti
	world.call("_on_boss_cleared")
	if not Monetization.has_boss_badge("2099-H01"):
		_fail("Boss rozeti kaydedilmedi")
	if not had and Monetization.kirinti != k0 + BossKitchen.REWARD_KIRINTI:
		_fail("Boss ödülü verilmedi")
	var k1: int = Monetization.kirinti
	world.call("_on_boss_cleared")
	if Monetization.kirinti != k1:
		_fail("Boss ödülü aynı haftada iki kez verildi")
	world.queue_free()
	NetworkManager.prepare_single_player_seed()
	await get_tree().process_frame
	RunResume.clear()
	print("Boss Mutfağı kontrolleri bitti.")


## B9: Wi-Fi rakip karnesi: kişi başı galibiyet/yenilgi, rövanş serisi, bot sayılmaz.
func _rival_checks() -> void:
	var key: String = Monetization.rival_key("", "CI Rakip %d" % Time.get_ticks_usec())
	var r: Dictionary = Monetization.record_rival_result(key, "Ayşe", true)
	r = Monetization.record_rival_result(key, "Ayşe", true)
	if int(r["w"]) != 2 or int(r["l"]) != 0 or int(r["streak"]) != 2 or int(r["best"]) != 2:
		_fail("Rakip karnesi galibiyet serisi hatalı")
	r = Monetization.record_rival_result(key, "Ayşe", false)
	r = Monetization.record_rival_result(key, "Ayşe", false)
	if int(r["l"]) != 2 or int(r["streak"]) != -2 or int(r["best"]) != 2:
		_fail("Rakip karnesi yenilgi serisi hatalı")
	if not Monetization.rival_line(r).contains("2-2"):
		_fail("Rakip karnesi satırı hatalı: " + Monetization.rival_line(r))
	if not Monetization.rival_book().has(key):
		_fail("Rakip karnesi kaydedilmedi")
	# Oyunda: arkadaş maçı sonucu insan rakiplere yazılır, botlar sayılmaz
	var gw: Node = (load("res://scenes/game/GameWorld.gd") as GDScript).new() as Node
	var mp0: bool = NetworkManager.is_multiplayer_match
	var bots0: bool = NetworkManager.is_offline_bots
	NetworkManager.is_multiplayer_match = true
	NetworkManager.is_offline_bots = false
	var res: Array = [
		{"rank": 1, "peer_id": 1, "name": "Ben"},
		{"rank": 2, "peer_id": 77, "name": "CI Kanka %d" % Time.get_ticks_usec()},
		{"rank": 3, "peer_id": -1, "name": "Bot"},
	]
	var lines: Array = gw.call("rival_updates", res, 1)
	if lines.size() != 1 or not str(lines[0]).contains("1-0"):
		_fail("Maç sonu rakip karnesi hatalı: %s" % str(lines))
	NetworkManager.is_multiplayer_match = mp0
	NetworkManager.is_offline_bots = bots0
	gw.free()
	if Monetization.rival_key("7K3MQX9P", "x") != "7K3MQX9P":
		_fail("Rakip anahtarı Böcek Kimliğini kullanmıyor")
	print("Rakip karnesi kontrolleri bitti.")


## Günün Sürprizi Görevler sekmesinde açılınca ne kazanıldığı pencerede görünmeli
## (eskiden yazı ana sayfadaki etikete gidiyordu, kutu "boş çıktı" sanılıyordu).
## 1.4.6: üç görev bitmiş ama ödüller alınmamışken tek dokunuş hem görev ödüllerini hem kutuyu verir.
func _surprise_reveal_checks() -> void:
	Monetization.get_daily_quests()
	var saved_tasks: Array[Dictionary] = []
	for t: Dictionary in Monetization.quest_tasks:
		saved_tasks.append(t.duplicate())
	var saved_claimed: bool = Monetization.quest_surprise_claimed
	var saved_k: int = Monetization.kirinti
	var saved_parts: int = Monetization.costume_parts
	var expect_q: int = 0
	for i: int in range(Monetization.quest_tasks.size()):
		var t: Dictionary = Monetization.quest_tasks[i]
		t["progress"] = int(t["n"])
		# ilki alınmış, diğerleri alınmamış
		t["claimed"] = i == 0
		if i > 0:
			expect_q += int(t["reward"])
	Monetization.quest_surprise_claimed = false
	if not Monetization.all_quests_done() or Monetization.unclaimed_quest_total() != expect_q:
		_fail("Görev bitiş/alınmamış toplamı hatalı")
	var menu: Control = (load(GameConfig.MENU_SCENE_PATH) as PackedScene).instantiate() as Control
	menu.set("tour_persist", false)
	get_tree().root.add_child(menu)
	for i: int in range(6):
		await get_tree().process_frame
	menu.call("_switch_tab", "quests")
	await get_tree().process_frame
	var open_b: Button = null
	for n: Node in menu.find_children("SurpriseOpen", "Button", true, false):
		if (n as Button).is_visible_in_tree():
			open_b = n as Button
	if open_b == null or open_b.disabled or open_b.text != "Ödülleri al ve kutuyu aç":
		_fail("Görevler sekmesinde 'Ödülleri al ve kutuyu aç' düğmesi yok")
	else:
		var before: int = Monetization.kirinti
		open_b.pressed.emit()
		await get_tree().process_frame
		var modal: Node = menu.find_child("ModalReward", true, false)
		var lbl: Label = null if modal == null else modal.find_child("RewardText", true, false) as Label
		if lbl == null or lbl.text.strip_edges().is_empty():
			_fail("Günün Sürprizi açılınca ödül penceresi görünmüyor ya da boş")
		if not Monetization.quest_surprise_claimed:
			_fail("Günün Sürprizi açıldı olarak işaretlenmedi")
		for t: Dictionary in Monetization.quest_tasks:
			if not bool(t["claimed"]):
				_fail("Tek dokunuşta görev ödülü alınmadı")
		if Monetization.kirinti - before < expect_q:
			_fail("Tek dokunuşta görev Kırıntısı eksik")
		# İkinci dokunuş hiçbir şey vermez
		if not Monetization.claim_all_and_surprise().is_empty():
			_fail("Kutu iki kez açılabildi")
	menu.queue_free()
	await get_tree().process_frame
	Monetization.quest_tasks = saved_tasks
	Monetization.quest_surprise_claimed = saved_claimed
	Monetization.kirinti = saved_k
	Monetization.costume_parts = saved_parts


## 1.4.6: seri koruması, yarın sözü, kostüm satın alma kontrolü, kod ayıklama, kasa ve puan kartı.
func _v146_checks() -> void:
	# Özel "Oyunu sevdin mi?" kartı yok (mağaza kuralları)
	var mm_src: String = FileAccess.get_file_as_string("res://scenes/ui/MainMenu.gd")
	if mm_src.contains("ModalRatePrompt") or mm_src.contains("Pek değil, yazayım"):
		_fail("Özel puan kartı hâlâ menüde")
	# Satış kapalıyken kasa yok
	if not GameConfig.STORE_SALES_ENABLED and Monetization.is_store_available() and not Monetization.uses_fake_store():
		_fail("Satış kapalıyken kasa açık görünüyor")
	for pk: Array in GameConfig.STORE_PACKS:
		if str(pk[2]).contains("kostüm eder"):
			_fail("Paket açıklamasında yanlış kostüm karşılığı")
	# Kostüm yalnız kalıcı açık böceğe
	var saved_chars: Array[String] = Monetization.unlocked_chars.duplicate()
	var saved_trial: String = Monetization.trial_char
	Monetization.unlocked_chars.erase("deli")
	Monetization.trial_char = "deli"
	if Monetization.can_buy_skin("deli_kostum_1"):
		_fail("Deneme böceğine kostüm satılabiliyor")
	if not Monetization.can_buy_skin("klasik_kostum_2"):
		_fail("Açık böceğe kostüm satılamıyor")
	if Monetization.can_buy_skin("klasik_kostum_1"):
		_fail("Ustalık kostümü satılıyor")
	if Monetization.can_buy_skin("klasik_kostum_9") or Monetization.can_buy_skin("yok"):
		_fail("Geçersiz kostüm anahtarı kabul edildi")
	Monetization.unlocked_chars = saved_chars
	Monetization.trial_char = saved_trial
	# Kod ayıklama: uzun mesajdan tek geçerli kod
	var code: String = ChallengeCode.encode(123456, "normal", false)
	var msg: String = "%s · 38 puan. Sıra sende!\nUçan Hamam Böceği → Meydan Oku\nAndroid: https://play.google.com/x" % code
	if ChallengeCode.extract(msg) != code:
		_fail("Mesajdan kod ayıklanamadı")
	if not ChallengeCode.extract("ABCD-EFGH merhaba").is_empty() and ChallengeCode.decode("ABCD-EFGH").is_empty():
		_fail("Geçersiz kod ayıklandı")
	# Seri koruması: tek boş gün affedilir, 7 gün içinde ikinci kez değil
	Monetization._ensure_streak()
	var sv: Array = [Monetization.streak_count, Monetization.streak_last_play, Monetization.streak_save_day, Monetization.streak_best, Monetization.streak_reward_date]
	var today_n: int = GameConfig.date_to_day_number(Time.get_date_string_from_system())
	var two_ago: String = Time.get_datetime_string_from_unix_time((today_n - 2) * 86400).substr(0, 10)
	Monetization.streak_count = 6
	Monetization.streak_last_play = two_ago
	Monetization.streak_save_day = today_n - 30
	if not Monetization.streak_shield_available() or Monetization.get_streak() != 6:
		_fail("Ücretsiz seri koruması hazır görünmüyor")
	Monetization.record_streak_play()
	if Monetization.streak_count != 7 or Monetization.streak_save_day != today_n:
		_fail("Seri koruması seriyi sürdürmedi")
	Monetization.streak_last_play = two_ago
	Monetization.streak_save_day = today_n - 6
	if Monetization.streak_shield_available():
		_fail("Seri koruması 7 günden önce tekrar verildi")
	Monetization.streak_last_play = Time.get_datetime_string_from_unix_time((today_n - 3) * 86400).substr(0, 10)
	Monetization.streak_save_day = today_n - 30
	if Monetization.streak_shield_available():
		_fail("İki boş günde seri korundu")
	# Yarın sözü: 2/3 parça + yarın 7. gün → son parça; 1/3 → yalnız parça
	var saved_parts: int = Monetization.costume_parts
	Monetization.streak_last_play = Time.get_date_string_from_system()
	# 13 gün oynandı: yarın 14. gün = takvimin 7. hücresi (parça), 7/30/100 eşiği değil
	Monetization.streak_count = 13
	Monetization.costume_parts = GameConfig.COSTUME_PARTS_PER_SKIN - 1
	var p_last: String = Monetization.tomorrow_promise()
	Monetization.costume_parts = 0
	var p_one: String = Monetization.tomorrow_promise()
	if not Monetization._next_locked_skin().is_empty() and (p_last == p_one or p_last.is_empty() or p_one.is_empty()):
		_fail("Yarın sözü parça sayısına göre değişmiyor")
	Monetization.streak_count = 3
	if not Monetization.tomorrow_promise().is_empty() and GameConfig.STREAK_REWARDS[3] > 0 and not GameConfig.STREAK_MILESTONES.has(4):
		_fail("Kırıntı gününde gereksiz yarın sözü")
	Monetization.costume_parts = saved_parts
	Monetization.streak_count = int(sv[0])
	Monetization.streak_last_play = str(sv[1])
	Monetization.streak_save_day = int(sv[2])
	Monetization.streak_best = int(sv[3])
	Monetization.streak_reward_date = str(sv[4])
	print("1.4.6 kontrolleri bitti.")


# 1.4.7: kostüm takası sınırları, deneme hakkı, dürüst yetenek açıklamaları.
func _v147_checks() -> void:
	var per_char: Dictionary = {}
	for k: String in CharacterData.SKIN_ACTIVE1_MULT.keys():
		var cid: String = k.rsplit("_kostum_", true, 1)[0]
		if CharacterData.skin_info(k).is_empty():
			_fail("Etkili kostüm anahtarı geçersiz: " + k)
		per_char[cid] = int(per_char.get(cid, 0)) + 1
		var base: Dictionary = CharacterData.get_skill(cid, "aktif1")
		var mod: Dictionary = CharacterData.get_active1(cid, k)
		var bd: float = float(base["duration"])
		var bc: float = float(base["cooldown"])
		var md: float = float(mod["duration"])
		var mc: float = float(mod["cooldown"])
		# Açık kalma payı (süre/bekleme) %3'ten fazla artmaz; değişim ±%25 içinde
		if md / mc > bd / bc * 1.03:
			_fail("Kostüm yeteneği güçlendiriyor: " + k)
		if absf(md / bd - 1.0) > 0.2501 or absf(mc / bc - 1.0) > 0.2501 or is_equal_approx(md, bd):
			_fail("Kostüm takası sınır dışı ya da etkisiz: " + k)
		for key: Variant in base.keys():
			if str(key) != "duration" and str(key) != "cooldown" and base[key] != mod[key]:
				_fail("Kostüm süre/bekleme dışında bir değeri değiştiriyor: " + k)
		if CharacterData.skin_effect_text(cid, k).is_empty():
			_fail("Kostüm etkisi Pazar'da yazmıyor: " + k)
	for cid: String in CharacterData.ALL_ORDER:
		if int(per_char.get(cid, 0)) != 1:
			_fail("Her böceğin tam bir Pazar kostümü etkili olmalı: " + cid)
		if CharacterData.get_active1(cid, "") != CharacterData.get_skill(cid, "aktif1"):
			_fail("Varsayılan renk yeteneği değiştiriyor: " + cid)
	if CharacterData.get_active1("diva", "klasik_kostum_2") != CharacterData.get_skill("diva", "aktif1"):
		_fail("Başka böceğin kostümü etki veriyor")
	if CharacterData.get_skill("diva", "aktif1")["duration"] != 2.5:
		_fail("Paylaşılan yetenek sözlüğü değişti")
	# Kalkan böceklerinin açıklaması gerçekte olmayan davranış vaat etmesin
	for cid2: String in ["plaza", "usta", "emlakci", "taraftar", "yurt"]:
		var d: String = str(CharacterData.get_skill(cid2, "aktif1")["desc"]) + " " + str(CharacterData.get_character(cid2)["ability_text"])
		for bad: String in ["ışınlan", "%30", "şutlanır", "ilk engeli", "minik böcek", "ilk ölümcül", "ilk çarpışma"]:
			if d.contains(bad):
				_fail("Yetenek açıklaması gerçek davranışla uyuşmuyor: " + cid2)
	# Deneme hakkı
	var s_chars: Array[String] = Monetization.unlocked_chars.duplicate()
	var s_skins: Array[String] = Monetization.unlocked_skins.duplicate()
	var s_sel: Dictionary = Monetization.selected_skins.duplicate()
	var s_pend: Dictionary = Monetization.skin_trial_pending.duplicate()
	var s_used: Array[String] = Monetization.skin_trials_used.duplicate()
	Monetization.unlocked_skins.erase("klasik_kostum_2")
	Monetization.selected_skins.erase("klasik")
	Monetization.skin_trials_used.clear()
	Monetization.skin_trial_pending.clear()
	if not Monetization.can_trial_skin("klasik_kostum_2"):
		_fail("Kilitli kostüm denenemiyor")
	Monetization.unlocked_chars.erase("deli")
	if Monetization.can_trial_skin("deli_kostum_1"):
		_fail("Kalıcı açık olmayan böceğin kostümü denenebiliyor")
	Monetization.grant_skin_trial("klasik_kostum_2")
	if Monetization.equipped_skin("klasik") != "klasik_kostum_2":
		_fail("Denenecek kostüm lobide görünmüyor")
	Monetization.begin_match_skin("klasik")
	if Monetization.equipped_skin("klasik") != "klasik_kostum_2" or not Monetization.skin_trial_pending.is_empty():
		_fail("Deneme maç başında başlamadı")
	if Monetization.can_trial_skin("klasik_kostum_2"):
		_fail("Kostüm ikinci kez denenebiliyor")
	Monetization.end_match_character()
	Monetization.begin_match_skin("klasik")
	if Monetization.equipped_skin("klasik") != "":
		_fail("Deneme kostümü maçtan sonra kalıcı oldu")
	Monetization.skin_trials_used.clear()
	Monetization.grant_skin_trial("klasik_kostum_2")
	Monetization.set_equipped_skin("klasik", "")
	if not Monetization.skin_trial_pending.is_empty():
		_fail("Kostüm değişince bekleyen deneme kalmadı sanılıyor")
	# Devam kaydı: alınmamış ve denenmemiş kostüm geri gelmez
	Monetization.skin_trials_used.clear()
	Monetization.unlocked_skins.erase("diva_kostum_1")
	if Monetization.resume_skin_ok("diva", "diva_kostum_1") or Monetization.resume_skin_ok("diva", "klasik_kostum_1"):
		_fail("Devam kaydı kostümü izinsiz geri getiriyor")
	Monetization.end_match_character()
	# Bot maçında oyuncunun kostümü maça taşınır
	var nm_src: String = FileAccess.get_file_as_string("res://autoload/NetworkManager.gd")
	if not nm_src.contains('"skin": Monetization.equipped_skin(selected_char_id)'):
		_fail("Bot maçı kostümü aktarmıyor")
	Monetization.unlocked_chars = s_chars
	Monetization.unlocked_skins = s_skins
	Monetization.selected_skins = s_sel
	Monetization.skin_trial_pending = s_pend
	Monetization.skin_trials_used = s_used
	Monetization.end_match_character()
	print("1.4.7 kontrolleri bitti.")


# 1.4.8: kayıt yarım yazılsa, boşalsa ya da silinse bile ilerleme yedekten döner.
func _safe_save_checks() -> void:
	var path: String = "user://ci_guvenli.cfg"
	var pw: String = GameConfig.SAVE_PASS
	for suf: String in ["", SafeSave.NEW_EXT, SafeSave.BACKUP_EXT]:
		if FileAccess.file_exists(path + suf):
			DirAccess.remove_absolute(path + suf)
	if SafeSave.protect(path, pw) != "yok":
		_fail("Yeni oyuncu 'yok' sayılmadı")
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("eco", "kirinti", 4321)
	SafeSave.save(cfg, path, pw)
	if FileAccess.file_exists(path + SafeSave.NEW_EXT):
		_fail("Geçici kayıt dosyası kaldı")
	if SafeSave.protect(path, pw) != "saglam" or not FileAccess.file_exists(path + SafeSave.BACKUP_EXT):
		_fail("Sağlam kaydın yedeği alınmadı")
	var full: PackedByteArray = FileAccess.get_file_as_bytes(path)
	for kind: String in ["kesik", "bos", "silinmis"]:
		if kind == "silinmis":
			DirAccess.remove_absolute(path)
		else:
			var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
			if kind == "kesik":
				f.store_buffer(full.slice(0, full.size() / 2))
			f.close()
		if SafeSave.protect(path, pw) != "geri_yuklendi":
			_fail("Kayıt yedekten dönmedi: " + kind)
		var r: ConfigFile = ConfigFile.new()
		if r.load_encrypted_pass(path, pw) != OK or int(r.get_value("eco", "kirinti", 0)) != 4321:
			_fail("Yedekten dönen kayıt yanlış: " + kind)
	var d: DirAccess = DirAccess.open("user://")
	for fn: String in d.get_files():
		if fn.begins_with("ci_guvenli"):
			d.remove(fn)
	# İlerleme yazan hiçbir yer doğrudan (yarım kalabilen) yazmaya dönmesin
	for src: String in ["res://autoload/Monetization.gd", "res://autoload/AudioManager.gd", "res://autoload/NetworkManager.gd", "res://core/LocalStats.gd", "res://core/SupportHelper.gd", "res://scenes/ui/Hud.gd", "res://scenes/ui/MainMenu.gd"]:
		var code: String = FileAccess.get_file_as_string(src)
		if code.contains("cfg.save(GameConfig.SETTINGS_PATH)") or code.contains("cfg.save_encrypted_pass(") or code.contains("cfg.save(PATH)"):
			_fail("Güvensiz kayıt yazımı: " + src)
	print("1.4.8 kayıt güvenliği kontrolleri bitti.")


# 1.4.8: Ustalık kostümü kazanımı, görev bildirimi seyrekliği, metin dili, ters arka plan.
func _v148_checks() -> void:
	var s_skins: Array[String] = Monetization.unlocked_skins.duplicate()
	var s_xp: int = Monetization.bug_xp("plaza")
	for cid: String in CharacterData.ALL_ORDER:
		var mk: String = Monetization.mastery_skin_of(cid)
		if mk.is_empty() or Monetization.can_buy_skin(mk) or Monetization.can_trial_skin(mk):
			_fail("Ustalık kostümü tanımı/satışı hatalı: " + cid)
	Monetization.unlocked_skins.erase(Monetization.mastery_skin_of("plaza"))
	var top: int = GameConfig.BUG_MASTERY_XP[GameConfig.BUG_MASTERY_XP.size() - 1]
	Monetization._bug_xp["plaza"] = 0
	Monetization.add_bug_xp("plaza", top - 1)
	if Monetization.unlocked_skins.has(Monetization.mastery_skin_of("plaza")):
		_fail("Ustalık kostümü Sv. 6'dan önce verildi")
	Monetization.add_bug_xp("plaza", 1)
	if not Monetization.unlocked_skins.has(Monetization.mastery_skin_of("plaza")):
		_fail("Sv. 6'da Ustalık kostümü verilmedi")
	Monetization._bug_xp["plaza"] = s_xp
	Monetization.unlocked_skins = s_skins
	Monetization.last_bug_level_up = {}
	Monetization._save_xp()
	Monetization.save_data()
	for cid: String in CharacterData.ALL_ORDER:
		var txt: String = str(CharacterData.get_character(cid)["passive_text"])
		for sk_v: Variant in (CharacterData.get_character(cid).get("skills", []) as Array):
			txt += str((sk_v as Dictionary).get("desc", ""))
		if txt.to_lower().contains("hitbox"):
			_fail("Oyuncu metninde 'hitbox' geçiyor: " + cid)
	for bg: String in ["mutfak", "kahvehane"]:
		if GameConfig.bg_mirror_texture(GameConfig.get_bg_theme(bg)) == null:
			_fail("Ters arka plan yok: " + bg)
	print("1.4.8 arayüz kontrolleri bitti.")


## 1.4.9: ortak sıralama kuralları, takma ad, kayıt ve pencere (ağsız).
func _v149_checks() -> void:
	var ok_run: Dictionary = {"difficulty": "normal", "warmup": GameConfig.WARMUP_PAIR_COUNT, "score": 30, "pairs": 20, "seconds": 40.0, "char": "klasik"}
	if not BoardRules.ineligible_reason(ok_run).is_empty():
		_fail("Sıralama: normal koşu sayılmadı")
	for bad: Dictionary in [{"multiplayer": true}, {"bots": true}, {"difficulty": "kolay"}, {"difficulty": "zor"}, {"difficulty": "kaos_ay"},
			{"daily": true}, {"boss": "x"}, {"kaos": "ay"}, {"challenge": true}, {"assist": true}, {"resumed": true}, {"revives": 1},
			{"warmup": GameConfig.NEWCOMER_WARMUP_PAIRS}]:
		var r: Dictionary = ok_run.duplicate()
		r.merge(bad, true)
		if BoardRules.ineligible_reason(r).is_empty():
			_fail("Sıralama: sayılmaması gereken koşu sayıldı: " + str(bad))
	# Gerçek parkurun hız profili sınırın içinde kalmalı (her çift 8 puan bile olsa)
	var tl: ObstacleTimeline = ObstacleTimeline.new()
	tl.difficulty = GameConfig.DIFFICULTY_NORMAL
	tl.generate(4242, false)
	for sec: int in range(4, 400, 3):
		var dist: float = tl.distance_at(float(sec))
		var pairs: int = int(maxf(dist - GameConfig.FIRST_OBSTACLE_DIST, 0.0) / GameConfig.OBSTACLE_SPACING) + (1 if dist > GameConfig.FIRST_OBSTACLE_DIST else 0)
		if pairs > 0 and (not BoardRules.plausible(pairs * BoardRules.MAX_POINTS_PER_PAIR, pairs, sec) or not BoardRules.plausible(pairs, pairs, sec)):
			_fail("Sıralama: gerçek koşu sınırı aşıyor (%d sn, %d çift)" % [sec, pairs])
			break
	if BoardRules.plausible(161, 20, 40) or BoardRules.plausible(100, 100, 20) or BoardRules.plausible(5, 10, 60):
		_fail("Sıralama: imkânsız puan kabul edildi")
	# Sunucu kuralları oyundakiyle aynı sayıları kullanmalı
	if FileAccess.file_exists("res://server/firestore.rules"):
		var rules: String = FileAccess.get_file_as_string("res://server/firestore.rules")
		for needle: String in ["d.p <= %d" % BoardRules.MAX_PAIRS, "d.t <= %d" % BoardRules.MAX_SECONDS, "d.s <= d.p * %d" % BoardRules.MAX_POINTS_PER_PAIR,
				"d.p * 100 <= d.t * %d + %d" % [BoardRules.PAIRS_PER_100_SEC, BoardRules.PAIRS_SLACK * 100],
				"request.query.limit <= %d" % BoardRules.RANK_COUNT_LIMIT, "d.n >= %d && d.n <= %d" % [BoardRules.NAME_NUM_MIN, BoardRules.NAME_NUM_MAX]]:
			if not rules.contains(needle):
				_fail("Sıralama: sunucu kuralı oyundan farklı: " + needle)
	for cid: String in CharacterData.ALL_ORDER:
		if RegEx.create_from_string("^[a-z0-9_]{1,24}$").search(cid) == null:
			_fail("Sıralama: böcek kimliği sunucu biçimine uymuyor: " + cid)
	# Takma ad: her ad geçerli, bilinmeyen kelime çökmez
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	for i: int in range(200):
		if not BoardRules.name_ids_ok(BoardRules.random_name_ids(rng)):
			_fail("Sıralama: geçersiz takma ad")
	if BoardRules.display_name(Vector3i(60, 100, 321)).is_empty():
		_fail("Sıralama: bilinmeyen takma ad boş")
	# Eşit puan aynı sırayı alır, önce ulaşan üstte
	var rk: Array[Dictionary] = [{"uid": "a", "score": 5, "at": "2"}, {"uid": "b", "score": 9, "at": "1"}, {"uid": "c", "score": 5, "at": "1"}, {"uid": "d", "score": 1, "at": "1"}]
	rk = BoardRules.ranked(rk)
	if str(rk[1]["uid"]) != "c" or int(rk[1]["rank"]) != 2 or int(rk[2]["rank"]) != 2 or int(rk[3]["rank"]) != 4:
		_fail("Sıralama: sıra numaraları yanlış")
	if not BoardRules.parse_doc({"fields": {"s": 3}}).is_empty() or not BoardRules.parse_doc(null).is_empty():
		_fail("Sıralama: bozuk kayıt ayıklanmadı")
	# Yerel kayıt: katılmadan saklanır, düşük puan ezmez, cihaz rekoruna dokunmaz
	var keep: Dictionary = {"j": Siralama.joined, "b": Siralama.best, "s": Siralama.sent, "e": Siralama._emu}
	Siralama._emu = "127.0.0.9"
	Siralama.joined = false
	Siralama.best = {}
	Siralama.sent = {}
	if Siralama.note_run(ok_run) != "yeni" or int(Siralama.best.get("s", 0)) != 30 or Siralama.has_pending():
		_fail("Sıralama: ilk koşu saklanmadı ya da katılmadan gönderilecek göründü")
	var low: Dictionary = ok_run.duplicate()
	low["score"] = 25
	if not Siralama.note_run(low).is_empty() or int(Siralama.best["s"]) != 30:
		_fail("Sıralama: düşük puan en iyiyi ezdi")
	Siralama.best = {}
	Siralama._load()
	if int(Siralama.best.get("s", 0)) != 30:
		_fail("Sıralama: kayıt geri okunmadı")
	Siralama.joined = bool(keep["j"])
	Siralama.best = keep["b"] as Dictionary
	Siralama.sent = keep["s"] as Dictionary
	Siralama._save()
	Siralama._emu = str(keep["e"])
