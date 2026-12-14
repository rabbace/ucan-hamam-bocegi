extends Control

## Çok oyunculu lobi ekranı: oyuncu listesi, karakter seçimi ve maç başlatma.
## Tam ekran güvenli alan kenarlığı içinde dikey yerleşim; karakter şeridi yatay kayar.

const CARD_SCENE: PackedScene = preload("res://scenes/ui/CharacterCard.tscn")

const CHIP_SIZE: Vector2 = Vector2(140.0, 164.0)
const CHIP_ICON: float = 92.0
const CHIP_LOCKED_ALPHA: float = 0.5
const CHIP_STRIP_PAD: float = 8.0
const CONTENT_MAX_WIDTH: float = 720.0
const START_BTN_HEIGHT: float = 80.0
const SECONDARY_BTN_HEIGHT: float = 64.0
const COLOR_CHIP: Color = Color("#FBF6EE")
const COLOR_CHIP_SELECTED: Color = Color("#5A4436")
const COLOR_START: Color = Color("#9CD48C")
const COLOR_LEAVE: Color = Color("#F09A7E")
## Kısa adlar: şeritte yer kaplamasın diye (çevirileri PO'da msgctxt "short_name").
const SHORT_NAMES: Dictionary = {
	"klasik": "Klasik",
	"diva": "Diva",
	"duktur": "Duktur",
	"halaybasi": "Halaybaşı",
	"plaza": "Plaza",
	"usta": "Usta",
	"emlakci": "Emlakçı",
	"siber": "Siber",
	"yurt": "Yurt",
	"dayi": "Dayı",
	"taraftar": "Taraftar",
	"saftirik": "Saftirik",
	"deli": "Deli",
}

@onready var bg_rect: TextureRect = $BgRect
@onready var safe_margin: MarginContainer = $SafeMargin
@onready var header_panel: PanelContainer = $SafeMargin/MainVBox/HeaderPanel
@onready var title_label: Label = $SafeMargin/MainVBox/HeaderPanel/HeaderBox/TitleLabel
@onready var ip_label: Label = $SafeMargin/MainVBox/HeaderPanel/HeaderBox/IpLabel
@onready var status_label: Label = $SafeMargin/MainVBox/HeaderPanel/HeaderBox/StatusLabel
@onready var players_box: VBoxContainer = $SafeMargin/MainVBox/PlayersScroll/PlayersBox
@onready var char_panel: PanelContainer = $SafeMargin/MainVBox/CharPanel
@onready var char_title: Label = $SafeMargin/MainVBox/CharPanel/CharVBox/CharTitle
@onready var char_scroll: ScrollContainer = $SafeMargin/MainVBox/CharPanel/CharVBox/CharScroll
@onready var char_buttons_box: HBoxContainer = $SafeMargin/MainVBox/CharPanel/CharVBox/CharScroll/CharButtonsBox
@onready var start_button: Button = $SafeMargin/MainVBox/ActionBox/StartButton
@onready var secondary_row: HBoxContainer = $SafeMargin/MainVBox/ActionBox/SecondaryRow
@onready var leave_button: Button = $SafeMargin/MainVBox/ActionBox/SecondaryRow/LeaveButton

var _char_buttons: Dictionary = {}
# Faz 11.1: oda sahibine bot ekle/çıkar ve seviye
var _bot_row: HBoxContainer = null
var _bot_add_btn: Button = null
var _bot_remove_btn: Button = null
var _bot_skill_btn: Button = null
# Faz 11.7: oda sahibine "Özel sesler: Açık/Kapalı"
var _voice_btn: Button = null
# Faz 12.4: oda gizliliği (oda sahibi değiştirir) ve "Arkadaş Davet Et"
var _privacy_box: VBoxContainer = null
var _privacy_state: Dictionary = {"p": GameConfig.ROOM_PRIVACY_DEFAULT}
var _friend_invite_btn: Button = null
# Faz 13A: sesli sohbet düğümü, lobi kutusu ve konuşanın kartı (hafif parlama)
var _vc: VoiceChat = null
var _vc_box: VBoxContainer = null
var _cards_by_pid: Dictionary = {}


func _ready() -> void:
	# Deneme hakkı bitmiş karakterle lobiye dönüldüyse varsayılana geç.
	Monetization.end_match_character()
	ComicUiHelper.enable_touch_scroll(char_scroll)
	# Böcek seçici en üstte (başlığın hemen altında): oyuncu listesi uzasa da hep görünür
	char_panel.get_parent().move_child(char_panel, header_panel.get_index() + 1)
	# Sağdan sola dilde karakter şeridi ve düğme satırı sağdan başlar (kap tabanlı, kayma yok)
	L10n.follow_locale_direction(char_scroll)
	L10n.follow_locale_direction(secondary_row)
	ComicUiHelper.enable_touch_scroll($SafeMargin/MainVBox/PlayersScroll as ScrollContainer)
	if not Monetization.is_char_unlocked(NetworkManager.selected_char_id):
		NetworkManager.request_char_change("klasik")
	var bg_theme: Dictionary = GameConfig.get_bg_theme(NetworkManager.selected_bg_id)
	bg_rect.texture = AssetHelper.texture(str(bg_theme["path"]), str(bg_theme["kind"]), GameConfig.BG_SIZE)

	ip_label.text = tr("Yerel IP: %s (Port %d)") % [LanDiscovery.get_local_ipv4(), GameConfig.NET_PORT]
	NetworkManager.players_updated.connect(_refresh_players)

	start_button.pressed.connect(_on_start_pressed)
	leave_button.pressed.connect(_on_leave_pressed)

	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()
	_apply_styles()
	_build_bot_row()
	_build_series_row()
	_build_voice_row()
	_build_privacy_row()
	if not NetworkManager.is_offline_bots:
		_build_voice_chat_box()
	_build_char_buttons()
	_apply_offline_mode()
	NetworkManager.send_my_skin()
	_refresh_players()


## Botlarla Oyna lobisi (maç sonu dönüş): Wi-Fi bilgisi ve davet yok, "Lobiden Çık" ana menüye döner.
func _apply_offline_mode() -> void:
	if not NetworkManager.is_offline_bots:
		return
	title_label.text = "Botlarla Oyna"
	ip_label.visible = false
	leave_button.text = "Menüye Dön"
	var inv: Node = secondary_row.get_node_or_null("InviteButton")
	if inv != null:
		(inv as Control).visible = false


## Çentik / jest çubuğu boşluklarını kenar boşluğuna ekler.
func _apply_safe_area() -> void:
	var ins: Dictionary = ComicUiHelper.safe_insets(self)
	var g: float = GameConfig.SCREEN_GUTTER
	# Tablette içerik fazla yayılmasın: genişliği sınırla, ortala.
	var vs: Vector2 = ComicUiHelper.visible_size(self)
	var used_w: float = vs.x - float(ins["left"]) - float(ins["right"]) - g * 2.0
	var extra: float = maxf(0.0, (used_w - CONTENT_MAX_WIDTH) * 0.5)
	safe_margin.add_theme_constant_override("margin_top", int(float(ins["top"]) + g))
	safe_margin.add_theme_constant_override("margin_bottom", int(float(ins["bottom"]) + g))
	safe_margin.add_theme_constant_override("margin_left", int(float(ins["left"]) + g + extra))
	safe_margin.add_theme_constant_override("margin_right", int(float(ins["right"]) + g + extra))


## Şeritteki böcekler: önce seçilebilenler (satın alınmış / deneme), sonra kilitliler (soluk, bilgi için).
func _strip_chars() -> Array[String]:
	var res: Array[String] = []
	var locked: Array[String] = []
	for cid: String in CharacterData.ALL_ORDER:
		if Monetization.is_char_unlocked(cid):
			res.append(cid)
		else:
			locked.append(cid)
	res.append_array(locked)
	return res


func _open_skills(cid: String, allow_select: bool) -> void:
	var sm: SkillsModal = SkillsModal.new()
	add_child(sm)
	sm.open_for(cid, allow_select)
	if allow_select:
		sm.character_chosen.connect(func(new_cid: String) -> void:
			NetworkManager.request_char_change(new_cid)
			_build_char_buttons()
		)


func _short_name(cid: String) -> String:
	if SHORT_NAMES.has(cid):
		return tr(str(SHORT_NAMES[cid]), "short_name")
	var n: String = tr(str(CharacterData.get_character(cid)["display_name"]))
	return n.replace(" Böceği", "").replace(" Böcek", "")


func _build_char_buttons() -> void:
	for child: Node in char_buttons_box.get_children():
		char_buttons_box.remove_child(child)
		child.queue_free()
	_char_buttons.clear()

	for cid: String in _strip_chars():
		var unlocked: bool = Monetization.is_char_unlocked(cid)
		var cdata: Dictionary = CharacterData.get_character(cid)
		var btn: Button = Button.new()
		btn.custom_minimum_size = CHIP_SIZE
		btn.tooltip_text = tr(str(cdata["display_name"]))

		var v: VBoxContainer = VBoxContainer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_top = CHIP_STRIP_PAD
		v.offset_bottom = -CHIP_STRIP_PAD - 4.0
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 0)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(v)

		var icon: TextureRect = TextureRect.new()
		icon.name = "Icon"
		icon.custom_minimum_size = Vector2(CHIP_ICON, CHIP_ICON)
		icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.texture = AssetHelper.texture(str(cdata["sprite_path"]), str(cdata["fallback_kind"]), GameConfig.PLAYER_SPRITE_SIZE)
		CharacterData.apply_skin(icon, Monetization.equipped_skin(cid))
		v.add_child(icon)

		var lbl: Label = Label.new()
		lbl.name = "Name"
		# Zaten bağlamıyla çevrildi; etiket bağlamsız yeniden çevirmesin
		lbl.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		lbl.text = _short_name(cid)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(lbl)

		var trial_lbl: Label = Label.new()
		trial_lbl.name = "Trial"
		var on_trial: bool = not Monetization.unlocked_chars.has(cid) and Monetization.trial_char == cid
		var blv: int = Monetization.bug_level(cid)
		trial_lbl.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		if not unlocked:
			trial_lbl.text = tr("kilitli")
		elif on_trial:
			trial_lbl.text = tr("deneme")
		else:
			trial_lbl.text = tr("Böcek Sv. %d") % blv
		trial_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		trial_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		trial_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(trial_lbl)

		if not unlocked:
			icon.modulate.a = CHIP_LOCKED_ALPHA
			lbl.modulate.a = 0.75
		btn.pressed.connect(func() -> void:
			# Kilitli: yeteneklerini göster (seçilemez). Seçiliye tekrar dokunmak: yetenekler.
			if not unlocked:
				_open_skills(cid, false)
				return
			if NetworkManager.selected_char_id == cid:
				_open_skills(cid, true)
				return
			AudioManager.play_character_voice(cid, "dokun_1")
			NetworkManager.request_char_change(cid)
			_refresh_char_buttons()
		)
		char_buttons_box.add_child(btn)
		# Kaydırılabilir şeritte parmak kaydırması düğmeye takılmasın.
		btn.mouse_filter = Control.MOUSE_FILTER_PASS
		_char_buttons[cid] = btn
	_refresh_char_buttons()
	_scroll_to_selected.call_deferred()


func _refresh_char_buttons() -> void:
	var font: Font = AssetHelper.get_ui_font()
	char_title.text = tr("Böceğin: %s · bilgi için tekrar dokun") % _short_name(NetworkManager.selected_char_id)
	for cid: String in _char_buttons.keys():
		var btn: Button = _char_buttons[cid] as Button
		var on: bool = cid == NetworkManager.selected_char_id
		ComicUiHelper.style_bitten_button(btn, COLOR_CHIP_SELECTED if on else COLOR_CHIP, font, GameConfig.FS_SMALL, 310)
		btn.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
		var lbl: Label = _find_child_label(btn, "Name")
		var trial_lbl: Label = _find_child_label(btn, "Trial")
		if lbl != null:
			ComicUiHelper.style_label(lbl, GameConfig.FS_SMALL, GameConfig.COLOR_CREAM if on else GameConfig.COLOR_DARK_TEXT, true)
			ComicUiHelper.fit_text(lbl, GameConfig.FS_SMALL)
		if trial_lbl != null:
			ComicUiHelper.style_label(trial_lbl, GameConfig.FS_TINY, GameConfig.COLOR_GOLD if on else GameConfig.COLOR_BROWN)


func _find_child_label(btn: Button, n: String) -> Label:
	var found: Node = btn.find_child(n, true, false)
	return found as Label


func _scroll_to_selected() -> void:
	var cid: String = NetworkManager.selected_char_id
	if _char_buttons.has(cid):
		char_scroll.ensure_control_visible(_char_buttons[cid] as Control)


func _refresh_players() -> void:
	for child: Node in players_box.get_children():
		players_box.remove_child(child)
		child.queue_free()

	var ids: Array = NetworkManager.players.keys()
	ids.sort_custom(func(a: Variant, b: Variant) -> bool:
		if int(a) == multiplayer.get_unique_id() or int(b) == multiplayer.get_unique_id():
			return int(a) == multiplayer.get_unique_id()
		var pa: int = int((NetworkManager.players[int(a)] as Dictionary).get("total_points", 0))
		var pb: int = int((NetworkManager.players[int(b)] as Dictionary).get("total_points", 0))
		if pa != pb:
			return pa > pb
		return int(a) < int(b)
	)
	var local_uid: int = multiplayer.get_unique_id()
	_cards_by_pid.clear()
	for pid_v: Variant in ids:
		var pid: int = int(pid_v)
		var pdata: Dictionary = NetworkManager.players[pid] as Dictionary
		var card: PanelContainer = CARD_SCENE.instantiate() as PanelContainer
		players_box.add_child(card)
		if NetworkManager.is_bot_id(pid):
			# Botlar oturum tablosunda gri ve "BOT" etiketli görünür
			var skill_name: String = tr(str(GameConfig.BOT_SKILL_NAMES.get(str(pdata.get("bot_skill", "")), "")))
			card.setup(str(pdata["char_id"]), tr("BOT · %s · %s · Puan: %d") % [str(pdata["name"]), skill_name, int(pdata.get("total_points", 0))], true)
			card.set_selected(false)
			card.modulate = Color(0.72, 0.72, 0.72, 0.9)
			continue
		var prefix: String = tr("[Oda sahibi] ") if pid == NetworkManager._owner_peer_id() and not NetworkManager.is_offline_bots else ""
		var pts: int = int(pdata.get("total_points", 0))
		var wins: int = int(pdata.get("wins", 0))
		var extra: String = tr("%s%s · Puan: %d · Birincilik: %d") % [prefix, str(pdata["name"]), pts, wins]
		# Şampiyonun Tacı: önceki maçın kazananı lobide de görünsün
		var crown_n: int = int(pdata.get("crown", 0))
		if crown_n > 0:
			extra = (tr("TAÇ x%d") % crown_n) + " · " + extra
		# Faz 12.1: gerçek oyuncunun Böcek Kimliği (botlarda yok)
		var p_uid: String = str(pdata.get("uid", ""))
		if not p_uid.is_empty():
			extra += " · %s" % GameConfig.format_account_id(p_uid)
		var c_id: String = str(pdata["char_id"])
		card.setup(c_id, extra, true)
		card.set_skin(str(pdata.get("skin", "")))
		card.set_selected(pid == local_uid)
		_cards_by_pid[pid] = card
		_apply_card_glow(pid)
		# Faz 11.7: diğer oyuncular için Sustur / Bildir
		if pid != local_uid:
			players_box.add_child(PlayerSafetyUi.build_actions_row(self, pid))
		var cap_pid: int = pid
		var cap_cid: String = c_id
		var cap_name: String = str(pdata["name"])
		card.card_selected.connect(func(_cid: String) -> void:
			# Faz 12.3: diğer oyuncunun kartı profil kartını açar (altında "Arkadaş Ekle")
			if cap_pid != local_uid and not p_uid.is_empty():
				FriendsUi.open_profile(self, p_uid, cap_name, cap_cid)
				return
			_open_skills(cap_cid, cap_pid == local_uid)
		)

	_refresh_char_buttons()

	var is_host: bool = NetworkManager.is_room_owner()
	start_button.visible = is_host and not (NetworkManager.is_dedicated_mode and NetworkManager.is_public_room)
	_refresh_bot_row(is_host)
	_refresh_voice_row(is_host)
	_refresh_privacy_row(is_host)
	if _vc_box != null:
		(_vc_box.get_meta("refresh") as Callable).call()
	var min_players: int = 1 if GameConfig.DEBUG else 2
	start_button.disabled = NetworkManager.players.size() < min_players
	start_button.text = "Oyunu Başlat" if not start_button.disabled else "Bir kişi daha lazım"
	if NetworkManager.is_dedicated_mode and not NetworkManager.room_code.is_empty():
		status_label.text = tr("Oda Kodu: %s · Oyuncular: %d / %d") % [NetworkManager.room_code, NetworkManager.players.size(), GameConfig.NET_MAX_CLIENTS + 1]
	else:
		status_label.text = tr("Oyuncular: %d / %d") % [NetworkManager.players.size(), GameConfig.NET_MAX_CLIENTS + 1]
	if NetworkManager.voice_sharing_allowed() and not NetworkManager.room_voices_enabled:
		status_label.text += tr(" · Özel sesler kapalı")
	if NetworkManager.is_dedicated_mode and not NetworkManager.is_public_room and not is_host:
		status_label.text += " · %s" % tr(str(GameConfig.ROOM_PRIVACY_NAMES.get(NetworkManager.room_privacy, "")))


## Oda sahibi (Özel Oda / LAN): özel sesleri aç-kapat. Hızlı Oyun'da hiç görünmez.
func _refresh_voice_row(is_host: bool) -> void:
	if _voice_btn == null:
		return
	_voice_btn.visible = is_host and NetworkManager.voice_sharing_allowed()
	if not _voice_btn.visible:
		return
	var on: bool = NetworkManager.room_voices_enabled
	_voice_btn.text = tr("Özel sesler: %s") % (tr("Açık") if on else tr("Kapalı"))
	ComicUiHelper.style_bitten_button(_voice_btn, GameConfig.COLOR_GREEN_GO if on else Color("#E6DACB"), AssetHelper.get_ui_font(), GameConfig.FS_SMALL, 333)


## Faz 12.4: Özel Oda gizliliği (yalnızca oda sahibi) ve "Arkadaş Davet Et" (sahip; gizlilik "Sadece davetliler"
## değilse odadaki herkes).
func _refresh_privacy_row(is_host: bool) -> void:
	if _privacy_box == null:
		return
	var private_online: bool = NetworkManager.is_dedicated_mode and not NetworkManager.is_public_room
	_privacy_box.visible = private_online and is_host and not NetworkManager.in_match
	if _privacy_box.visible and str(_privacy_state["p"]) != NetworkManager.room_privacy:
		_privacy_state["p"] = NetworkManager.room_privacy
		(_privacy_state["refresh"] as Callable).call()
	_friend_invite_btn.visible = private_online and Mahalle.has_account() \
		and (is_host or NetworkManager.room_privacy != GameConfig.ROOM_PRIVACY_INVITE)


func _build_privacy_row() -> void:
	var action_box: Node = start_button.get_parent()
	_privacy_box = VBoxContainer.new()
	_privacy_box.name = "PrivacyBox"
	_privacy_box.add_theme_constant_override("separation", 2)
	var hint: Label = Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(hint, GameConfig.FS_TINY, GameConfig.COLOR_BROWN, false)
	_privacy_state["p"] = NetworkManager.room_privacy
	var row: Control = FriendsUi.build_privacy_selector(_privacy_state, hint, func(p: String) -> void:
		NetworkManager.request_room_privacy.rpc_id(1, p)
	)
	_privacy_box.add_child(row)
	_privacy_box.add_child(hint)
	action_box.add_child(_privacy_box)
	action_box.move_child(_privacy_box, start_button.get_index())
	_friend_invite_btn = Button.new()
	_friend_invite_btn.name = "FriendInviteButton"
	_friend_invite_btn.text = "Arkadaş Davet Et"
	_friend_invite_btn.custom_minimum_size = Vector2(0.0, SECONDARY_BTN_HEIGHT)
	ComicUiHelper.style_bitten_button(_friend_invite_btn, GameConfig.COLOR_GREEN_GO, AssetHelper.get_ui_font(), GameConfig.FS_BODY, 334)
	_friend_invite_btn.pressed.connect(func() -> void: FriendsUi.open_invite_friends(self))
	action_box.add_child(_friend_invite_btn)
	action_box.move_child(_friend_invite_btn, start_button.get_index())


## Faz 13A: sesli sohbet (eklenti yoksa kutu hiç görünmez; Hızlı Oyun'da da gizli).
func _build_voice_chat_box() -> void:
	_vc = VoiceChat.new()
	_vc.prompt_enabled = true
	_vc.ui_parent = self
	add_child(_vc)
	_vc.speaking_changed.connect(func(pid: int, _active: bool) -> void: _apply_card_glow(pid))
	var action_box: Node = start_button.get_parent()
	_vc_box = VoiceChatUi.build_lobby_box(_vc, SECONDARY_BTN_HEIGHT)
	action_box.add_child(_vc_box)
	action_box.move_child(_vc_box, 0)


func _apply_card_glow(pid: int) -> void:
	var card: Control = _cards_by_pid.get(pid) as Control
	if card == null or not is_instance_valid(card) or _vc == null:
		return
	card.self_modulate = Color(1.18, 1.16, 0.92) if _vc.is_speaking(pid) else Color.WHITE


func _build_voice_row() -> void:
	var action_box: Node = start_button.get_parent()
	_voice_btn = Button.new()
	_voice_btn.name = "RoomVoicesButton"
	_voice_btn.custom_minimum_size = Vector2(0.0, SECONDARY_BTN_HEIGHT)
	_voice_btn.clip_text = true
	action_box.add_child(_voice_btn)
	action_box.move_child(_voice_btn, start_button.get_index())
	_voice_btn.pressed.connect(func() -> void:
		NetworkManager.request_room_voices.rpc_id(1, not NetworkManager.room_voices_enabled)
	)


## Bot satırı: yalnızca oda sahibinde ve Hızlı Oyun odası değilse görünür (0–4 bot, seviye).
func _refresh_bot_row(is_host: bool) -> void:
	if _bot_row == null:
		return
	var allowed: bool = is_host and not (NetworkManager.is_dedicated_mode and NetworkManager.is_public_room)
	_bot_row.visible = allowed
	if not allowed:
		return
	var n_bots: int = NetworkManager.bot_ids().size()
	_bot_add_btn.disabled = n_bots >= GameConfig.BOT_MAX or NetworkManager.players.size() >= GameConfig.NET_MAX_CLIENTS + 1
	_bot_remove_btn.disabled = n_bots == 0
	_bot_skill_btn.text = tr("Seviye: %s") % tr(str(GameConfig.BOT_SKILL_NAMES.get(NetworkManager.room_bot_skill, "")))


## Seri şampiyonası: oda sahibi 3/5/7 maç seçer; herkes ilerlemeyi görür.
var _series_btn: Button = null


func _build_series_row() -> void:
	var font: Font = AssetHelper.get_ui_font()
	var action_box: Node = start_button.get_parent()
	_series_btn = Button.new()
	_series_btn.name = "SeriesButton"
	_series_btn.custom_minimum_size = Vector2(0.0, SECONDARY_BTN_HEIGHT)
	_series_btn.clip_text = true
	action_box.add_child(_series_btn)
	action_box.move_child(_series_btn, start_button.get_index())
	ComicUiHelper.style_bitten_button(_series_btn, GameConfig.COLOR_CREAM, font, GameConfig.FS_SMALL, 336)
	_series_btn.pressed.connect(func() -> void:
		if not NetworkManager.is_room_owner():
			return
		var opts: Array[int] = GameConfig.SERIES_LENGTHS
		var i: int = opts.find(NetworkManager.series_len)
		NetworkManager.request_series_change(opts[(i + 1) % opts.size()])
	)
	NetworkManager.series_updated.connect(_refresh_series)
	_refresh_series()


func _refresh_series() -> void:
	if _series_btn == null or not is_instance_valid(_series_btn):
		return
	var owner: bool = NetworkManager.is_room_owner()
	var t: String
	if NetworkManager.series_len <= 0:
		t = tr("Seri: serbest maç")
	else:
		t = tr("Seri: %d maç · %d/%d oynandı") % [NetworkManager.series_len, mini(NetworkManager.series_played, NetworkManager.series_len), NetworkManager.series_len]
	if owner:
		t += "  ·  " + tr("değiştir")
	_series_btn.text = t
	_series_btn.disabled = not owner
	ComicUiHelper.fit_text(_series_btn, GameConfig.FS_SMALL, 2)


func _build_bot_row() -> void:
	var font: Font = AssetHelper.get_ui_font()
	var action_box: Node = start_button.get_parent()
	_bot_row = HBoxContainer.new()
	L10n.follow_locale_direction(_bot_row)
	_bot_row.name = "BotRow"
	_bot_row.add_theme_constant_override("separation", GameConfig.SP_S)
	action_box.add_child(_bot_row)
	action_box.move_child(_bot_row, start_button.get_index())
	_bot_remove_btn = Button.new()
	_bot_remove_btn.text = "Bot Çıkar"
	_bot_add_btn = Button.new()
	_bot_add_btn.text = "Bot Ekle"
	_bot_skill_btn = Button.new()
	_bot_skill_btn.text = "Seviye"
	for b: Button in [_bot_remove_btn, _bot_add_btn, _bot_skill_btn]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0.0, SECONDARY_BTN_HEIGHT)
		b.clip_text = true
		_bot_row.add_child(b)
	ComicUiHelper.style_bitten_button(_bot_remove_btn, GameConfig.COLOR_DUST_PINK, font, GameConfig.FS_SMALL, 330)
	ComicUiHelper.style_bitten_button(_bot_add_btn, GameConfig.COLOR_SAGE, font, GameConfig.FS_SMALL, 331)
	ComicUiHelper.style_bitten_button(_bot_skill_btn, GameConfig.COLOR_GOLD, font, GameConfig.FS_SMALL, 332)
	# Uzun dillerde / büyük yazıda küçülür, gerekirse iki satır
	for b: Button in [_bot_remove_btn, _bot_add_btn, _bot_skill_btn]:
		ComicUiHelper.fit_text(b, GameConfig.FS_SMALL, 2)
	_bot_add_btn.pressed.connect(func() -> void:
		NetworkManager.request_bot_change.rpc_id(1, true, NetworkManager.room_bot_skill)
	)
	_bot_remove_btn.pressed.connect(func() -> void:
		NetworkManager.request_bot_change.rpc_id(1, false, "")
	)
	_bot_skill_btn.pressed.connect(func() -> void:
		var idx: int = GameConfig.BOT_SKILLS.find(NetworkManager.room_bot_skill)
		var next_skill: String = GameConfig.BOT_SKILLS[(idx + 1) % GameConfig.BOT_SKILLS.size()]
		NetworkManager.room_bot_skill = next_skill
		NetworkManager.request_bot_change.rpc_id(1, false, next_skill)
		_refresh_bot_row(NetworkManager.is_room_owner())
	)


func _on_start_pressed() -> void:
	if NetworkManager.is_dedicated_mode:
		NetworkManager.request_start_match.rpc_id(1)
	else:
		NetworkManager.host_start_match()


func _on_leave_pressed() -> void:
	NetworkManager.leave_game()
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")


func _apply_styles() -> void:
	var font: Font = AssetHelper.get_ui_font()
	ComicUiHelper.style_bitten_panel(header_panel, GameConfig.COLOR_CREAM, 305, GameConfig.SP_M)
	ComicUiHelper.style_bitten_panel(char_panel, GameConfig.COLOR_CREAM, 306, GameConfig.SP_M)
	ComicUiHelper.style_label(title_label, GameConfig.FS_H2, GameConfig.COLOR_WARN_RED, true)
	ComicUiHelper.style_label(status_label, GameConfig.FS_BODY, GameConfig.COLOR_DARK_TEXT, true)
	ComicUiHelper.style_label(ip_label, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN)
	ComicUiHelper.style_label(char_title, GameConfig.FS_BODY, GameConfig.COLOR_DARK_TEXT, true)

	start_button.custom_minimum_size.y = START_BTN_HEIGHT
	leave_button.custom_minimum_size.y = SECONDARY_BTN_HEIGHT
	_style_button(start_button, COLOR_START, font, GameConfig.FS_H2 - 4)
	_style_button(leave_button, COLOR_LEAVE, font, GameConfig.FS_BODY)

	if secondary_row.get_node_or_null("InviteButton") == null:
		var inv_btn: Button = Button.new()
		inv_btn.name = "InviteButton"
		inv_btn.text = "Kodu Paylaş" if NetworkManager.is_dedicated_mode else "Davet Et"
		inv_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inv_btn.custom_minimum_size = Vector2(0.0, SECONDARY_BTN_HEIGHT)
		_style_button(inv_btn, GameConfig.COLOR_DUST_BLUE, font, GameConfig.FS_BODY)
		inv_btn.pressed.connect(_on_invite_pressed)
		secondary_row.add_child(inv_btn)


func _on_invite_pressed() -> void:
	# Faz 11.4: "Bir arkadaşını davet et" görevi
	Monetization.quest_event("invite")
	# Oyunu olmayan arkadaş da ne olduğunu ve nereden indireceğini görsün
	var host_name: String = GameConfig.shown_name(str(NetworkManager.players.get(NetworkManager._owner_peer_id(), {}).get("name", "")))
	var msg: String = tr("Uçan Hamam Böceği'nde oda kurdum, gel kapışalım! Aynı Wi-Fi'ye bağlan, oyunu aç, 'Arkadaşlarla'ya dokun, odalarda %s adını göreceksin. Oyunun yoksa buradan indir: %s") % [host_name, Platform.share_url()]
	if NetworkManager.is_dedicated_mode and not NetworkManager.room_code.is_empty():
		var link: String = "%s/oda.html?k=%s" % [GameConfig.SHARE_SITE_URL, NetworkManager.room_code]
		msg = tr("Mutfakta yer açtım! Uçan Hamam Böceği odama gel. Oda kodu: %s  %s") % [NetworkManager.room_code, link]
	if not ShareHelper.share_text(msg):
		DisplayServer.clipboard_set(msg)
		status_label.text = "Davet yazısı panoda, yapıştır gönder."


func _style_button(btn: Button, bg: Color, font: Font, font_size: int) -> void:
	ComicUiHelper.style_bitten_button(btn, bg, font, font_size, btn.get_index() + 310)
