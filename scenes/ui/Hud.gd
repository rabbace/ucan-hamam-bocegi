extends CanvasLayer

## Oyun içi HUD: üst çubuk, bildirim yığını, alt kontrol şeridi ve maç sonu panelleri.

signal retry_requested
## Dirilme teklifine cevap: "kirinti", "reklam" ya da "" (vazgeçti / süre doldu)
signal revive_chosen(choice: String)
signal menu_requested
signal ability_pressed
signal ability2_pressed
signal replay_match_requested
signal return_lobby_requested
signal finish_victory_lap_requested
signal powerup_slot_pressed(slot_idx: int)
signal quick_chat_sent(text: String)
signal ghost_slipper_requested(y: float)
signal taunt_target_chosen(slot_idx: int, target_id: int)
## Faz 11.2: tek oyunculu "Aynı Parkur" ve çok oyunculu rövanş
signal same_course_requested
signal rematch_requested
signal rematch_force_requested

const ABILITY_BTN_SCENE: PackedScene = preload("res://scenes/ui/AbilityButton.tscn")
const PORTRAIT_SCENE: PackedScene = preload("res://scenes/ui/CharacterPortrait.tscn")

# Faz 10.3: sinirli büyük yüz
var _death_portrait: CharacterPortrait = null
var _death_share_btn: Button = null
var _death_char_id: String = "klasik"
var _death_line: String = ""
var _death_score: int = 0
var _pulse_tween: Tween = null
# Faz 11.2: rövanş arayüzü
var _same_course_btn: Button = null
var _rematch_btn: Button = null
var _rematch_label: Label = null
var _rematch_force_btn: Button = null
var _rematch_portrait: CharacterPortrait = null
var _rematch_pressed: bool = false
# Faz 11.3: Ölüm Karesi
var _death_card_data: Dictionary = {}
var _death_card_img: Image = null
var _death_card_btn: Button = null
## 1.4.5 Meydan Oku: elenme kartındaki "Kodu gönder"
var _challenge_btn: Button = null
var _challenge_code: String = ""
## 1.4.6: elenme kartındaki tek "kıl payı" satırı (madalya önceliklidir; GameWorld verir)
var _near_miss_line: String = ""
var _challenge_score: int = 0
var _death_card_busy: bool = false
# Faz 11.4: maç içi görev bildirimi
var _quest_notice: Label = null
var _phase_tween: Tween = null
var _quest_notice_tween: Tween = null
var _quest_notice_last_ms: int = -100000

# --- HUD yerleşim sabitleri (HUD'a özel; ileride GameConfig'e taşınabilir) ---
const TOP_BLOCK_MAX_W: float = 260.0      # sol üst blok (isim + seviye) en fazla genişlik
const LEVEL_BAR_W: float = 150.0          # seviye ilerleme çubuğu genişliği
const LEVEL_BAR_H: float = 16.0           # seviye ilerleme çubuğu yüksekliği
const SCORE_BOX_W: float = 200.0          # skor etiketi kutusu
const SCORE_BOX_H: float = 80.0
const SCORE_CHIPS_H: float = 64.0           # skorun altındaki seri + hedef satırları
const SCORE_OUTLINE: int = 10
const PAUSE_BTN_SIZE: float = GameConfig.TOUCH_MIN_SIZE   # duraklat dokunma alanı (iOS 44 pt)
const PAUSE_BAR_W: float = 9.0            # duraklat ikonundaki çubuklar
const PAUSE_BAR_H: float = 26.0
const PAUSE_BAR_GAP: float = 8.0
const CHAT_BTN_SIZE: Vector2 = Vector2(104.0, 52.0)
const STACK_MAX_W: float = 640.0          # üst bildirim yığını en fazla genişlik
const STACK_GAP: int = 8
const EVENT_FEED_MAX: int = 3
const EVENT_FEED_LIFE: float = 2.4
const SLOT_SIZE: float = 108.0            # güçlendirme yuvası (~58 pt; 88 px parmakla zor tutturuluyordu)
const SLOT_GAP: float = 10.0
const SLOT_RADIUS: int = 24
const SLOT_ICON_SIZE: float = 44.0
## Sıralama ekranındaki yerel oyuncu portresinin boyu.
const RESULTS_PORTRAIT_SIZE: float = 200.0
const SLOT_NUM_SIZE: float = 26.0
const TRAY_PAD: float = 8.0
const TRAY_MIN_SCALE: float = 0.72        # dar ekranda tepsinin küçülebileceği alt sınır
const ABILITY_GAP: float = 12.0           # iki yetenek butonu arası
const STRIP_MID_GAP: float = 16.0         # tepsi ile yetenek butonları arası en az boşluk
const STRIP_BOTTOM_MIN: float = 8.0
const DEATH_PANEL_MAX_W: float = 600.0
const DEATH_PORTRAIT_MAX: float = 300.0
const DEATH_PORTRAIT_MIN: float = 140.0
const KIRINTI_COUNT_SEC: float = 0.8
const SKILL_CARD_MAX_W: float = 600.0
const WINNER_PANEL_MAX_W: float = 560.0
const TARGET_PANEL_MAX_W: float = 600.0
const RESULTS_ROW_H: float = 108.0
const AUNT_PANEL_SIZE: Vector2 = Vector2(310.0, 110.0)
const GHOST_STRIP_W: float = 88.0
## Hayalet terlik: ince ray üstünde kayan yuvarlak düğme (dokun = o hizaya at, sürükle-bırak = nişan)
const GHOST_KNOB_SIZE: float = 84.0
const GHOST_RAIL_W: float = 6.0
const GHOST_AIM_H: float = 3.0
const HUD_ANIM_SEC: float = 0.2
const HUD_PANEL_BG: Color = Color(0.965, 0.937, 0.894, 0.84)   # yarı saydam krem
const HUD_BAR_BG: Color = Color(0.141, 0.086, 0.055, 0.70)     # çubuk koyu zemini
const HUD_TIP_BG: Color = Color("#FBEFC4")
const ICON_LINE_W: float = 2.5

var _ability2_btn: Control = null
var _skill_summary_card: PanelContainer = null
var _victory_banner: PanelContainer = null
var _finish_lap_btn: Button = null
var _results_panel: Control = null
var _bw_rect: ColorRect = null
var _bw_tween: Tween = null
var _revive_overlay: Control = null
var _tip_banner: PanelContainer = null
var _pause_btn: Button = null
var _pause_overlay: Control = null
var _resuming: bool = false
## Maçın zorluğu: rekor zorluğa göre ayrı tutulur (GameWorld atar)
var match_difficulty: String = GameConfig.DIFFICULTY_NORMAL
var _resume_seq: int = 0
var _resume_prev_text: String = ""
var _resume_prev_visible: bool = false

var _talk_remaining: float = 0.0
var _talk_elapsed: float = 0.0
var _using_angry_portrait: bool = false

var _tray_items: Array[String] = []
var _tray_cooldown: float = 0.0
var _counter_strip: Panel = null
var _powerup_tray: Panel = null
var _slot_buttons: Array[Button] = []
var _slot_cd_overlays: Array[Panel] = []

var _equip_toast: Label = null
var _left_block: PanelContainer = null
var _level_badge: Label = null
var _level_bar: Control = null
var _level_ratio: float = 0.0
var _alive_pill: PanelContainer = null
# Faz 13A: sesli sohbet (sol üstte mikrofon ikonu, Bas-Konuş: maçta küçük, izlerken/sıralamada büyük)
var _vc: VoiceChat = null
var _vc_mic: VoiceChatUi.MicIcon = null
var _vc_ptt: VoiceChatUi.PttButton = null
var _vc_big: bool = false
var _vc_anchor: Dictionary = {}
var _notice_stack: VBoxContainer = null
# Faz 11.5/11.6: olay tanıtım şeridi ve albüm bildirimi
var _event_banner: PanelContainer = null
var _event_banner_title: Label = null
var _event_banner_sub: Label = null
var _event_banner_tween: Tween = null
var _level_banner: PanelContainer = null
var _level_banner_title: Label = null
var _level_banner_sub: Label = null
var _edge_glow: ColorRect = null

var _chat_btn: Button = null
var _chat_popup: VBoxContainer = null
var _chat_cooldown: float = 0.0
var _event_feed_vbox: VBoxContainer = null
var _target_panel: PanelContainer = null
var _target_box: HFlowContainer = null
var _pending_taunt_slot: int = -1
var _pending_taunt_timer: float = 0.0
var _taunt_warn_label: Label = null
var _immune_badge: Label = null
var _immune_remaining: float = 0.0
var _stink_overlay: ColorRect = null
var _aunt_panel: PanelContainer = null
var _ghost_strip: Panel = null
var _ghost_cd_remaining: float = 0.0
var _ghost_label: Label = null
var _ghost_knob: Panel = null
var _ghost_rail: ColorRect = null
var _ghost_aim: ColorRect = null
var _ghost_knob_ratio: float = 0.5
var _ghost_dragging: bool = false
var _awards_label: Label = null

var _death_dim: ColorRect = null
var _death_host: MarginContainer = null
var _winner_host: MarginContainer = null
var _record_label: Label = null
## 1.4.9: rekor satırının altındaki sıralama notu (sunucu yanıtı panelden önce ya da sonra gelebilir)
var _record_base: String = ""
var _board_note: String = ""
var _kirinti_label: Label = null
var _quest_label: Label = null
var _quest_bar: ProgressBar = null

@onready var score_label: Label = $ScoreLabel
var _big_score_label: Label = null
## Temiz seri çarpanı rozeti (skorun altında) ve ölüm panelindeki XP / bonus satırı
var _clean_chip: Label = null
var _xp_label: Label = null
var _bonus_text: String = ""
@onready var countdown_label: Label = $CountdownLabel
@onready var seed_label: Label = $SeedLabel
@onready var char_badge_label: Label = $CharBadgeLabel
@onready var alive_label: Label = $AliveLabel
@onready var spectator_label: Label = $SpectatorLabel
@onready var phase_label: Label = $PhaseLabel
@onready var death_panel: PanelContainer = $DeathPanel
@onready var angry_char_rect: TextureRect = $DeathPanel/VBox/AngryCharRect
@onready var face_overlay: Control = $DeathPanel/VBox/AngryCharRect/FaceOverlay
@onready var death_title: Label = $DeathPanel/VBox/DeathTitle
@onready var final_score_label: Label = $DeathPanel/VBox/FinalScoreLabel
@onready var retry_button: Button = $DeathPanel/VBox/RetryButton
@onready var menu_button: Button = $DeathPanel/VBox/MenuButton
@onready var ability_button: Control = $AbilityButton
@onready var winner_panel: PanelContainer = $WinnerPanel
@onready var winner_title: Label = $WinnerPanel/VBox/WinnerTitle
@onready var winner_summary: Label = $WinnerPanel/VBox/WinnerSummary
@onready var wait_label: Label = $WinnerPanel/VBox/WaitLabel
@onready var replay_button: Button = $WinnerPanel/VBox/ReplayButton
@onready var lobby_button: Button = $WinnerPanel/VBox/LobbyButton


func _ready() -> void:
	_apply_styles()
	death_panel.visible = false
	winner_panel.visible = false
	countdown_label.visible = false
	phase_label.visible = false
	spectator_label.visible = false
	alive_label.visible = true
	ability_button.visible = false
	seed_label.visible = GameConfig.DEBUG
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	replay_button.pressed.connect(func() -> void: replay_match_requested.emit())
	lobby_button.pressed.connect(func() -> void: return_lobby_requested.emit())
	ability_button.ability_pressed.connect(func() -> void: ability_pressed.emit())
	face_overlay.draw.connect(_on_face_overlay_draw)
	_connect_button_tween(retry_button)
	_connect_button_tween(menu_button)
	_connect_button_tween(replay_button)
	_connect_button_tween(lobby_button)
	_build_top_bar()
	_build_notice_stack()
	_build_bottom_strip()
	_build_overlays()
	_build_death_extras()
	_build_same_course_button()
	Monetization.quest_progressed.connect(_on_quest_progressed)
	get_viewport().size_changed.connect(_relayout_hud)
	_relayout_hud()
	_relayout_hud.call_deferred()


# ---------------------------------------------------------------------------
# Genel API
# ---------------------------------------------------------------------------

## Skoru günceller ve artışta kısa pop animasyonu uygular.
## Temiz seri çarpanı: 1.0'da gizli; artınca altın rozet zıplar, sıfırlanınca kısa titrer.
func set_clean_mult(mult: float, animate: bool) -> void:
	if _clean_chip == null or not is_instance_valid(_clean_chip):
		_clean_chip = Label.new()
		_clean_chip.name = "CleanChip"
		_clean_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_clean_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ComicUiHelper.style_label(_clean_chip, GameConfig.FS_SMALL, Color("#FFF6D8"), true)
		_clean_chip.add_theme_color_override("font_outline_color", Color("#6B3410"))
		_clean_chip.add_theme_constant_override("outline_size", 8)
		score_label.add_child(_clean_chip)
	var was_visible: bool = _clean_chip.visible
	_clean_chip.visible = mult > 1.001
	_clean_chip.text = tr("Temiz seri ×%s") % _fmt_mult(mult)
	_clean_chip.size = Vector2(score_label.size.x, 34.0)
	_clean_chip.position = Vector2(0.0, score_label.size.y - 6.0)
	_clean_chip.pivot_offset = _clean_chip.size * 0.5
	if not animate:
		return
	if _clean_chip.visible:
		_clean_chip.scale = Vector2(1.35, 1.35)
		create_tween().tween_property(_clean_chip, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioManager.play_sfx("res://assets/sounds/kutu_al.ogg", 1.05, 1.1)
	elif was_visible:
		push_event_feed(tr("Temiz seri bozuldu!"))


## 1.4.5: skorun altında isteğe bağlı mikro hedef satırı ("" = gizli). Yalnız değişince çağrılır.
var _goal_chip: Label = null


func set_micro_goal(text: String, progress: int, target: int, done: bool) -> void:
	if _goal_chip == null or not is_instance_valid(_goal_chip):
		_goal_chip = Label.new()
		_goal_chip.name = "MicroGoalChip"
		_goal_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_goal_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ComicUiHelper.style_label(_goal_chip, GameConfig.FS_TINY, Color("#FFF6E8"), true)
		_goal_chip.add_theme_color_override("font_outline_color", Color("#4A3426"))
		_goal_chip.add_theme_constant_override("outline_size", 6)
		score_label.add_child(_goal_chip)
	_goal_chip.visible = not text.is_empty()
	if text.is_empty():
		return
	_goal_chip.text = (tr("Hedef tamam: %s!") % tr(text)) if done else (tr("Hedef: %s") % tr(text)) + "  %d/%d" % [progress, target]
	_goal_chip.modulate = Color(0.85, 1.0, 0.8) if done else Color(1, 1, 1, 0.92)
	_goal_chip.size = Vector2(maxf(score_label.size.x, 420.0), 30.0)
	_goal_chip.position = Vector2((score_label.size.x - _goal_chip.size.x) * 0.5, score_label.size.y + 26.0)
	if done:
		_goal_chip.pivot_offset = _goal_chip.size * 0.5
		_goal_chip.scale = Vector2(1.2, 1.2)
		create_tween().tween_property(_goal_chip, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func _fmt_mult(m: float) -> String:
	var t: String = "%.2f" % m
	t = t.rstrip("0").rstrip(".")
	return t


## Maç sonu Kırıntısını büyüten bonuslar (ölüm panelinde gösterilir).
func set_bonus_note(clean_mult: float, home_turf: bool) -> void:
	var parts: PackedStringArray = []
	if clean_mult > 1.001:
		parts.append(tr("Temiz seri ×%s") % _fmt_mult(clean_mult))
	if home_turf:
		parts.append(tr("Mekân uyumu +%25"))
	_bonus_text = " · ".join(parts)


## Ölüm panelindeki XP satırı: kazanılan XP, hesap seviyesi ve seviye atlama.
func _refresh_xp_line() -> void:
	if _xp_label == null:
		return
	var lv: int = Monetization.account_level()
	var pr: Vector2i = Monetization.level_progress()
	var line: String = tr("+%d XP") % Monetization.last_match_xp
	if Monetization.pending_level_ups.size() > 0:
		line += "  ·  " + tr("SEVİYE ATLADIN!") + " " + (tr("OYUNCU SV. %d") % lv)
	elif pr.y > 0:
		line += "  ·  " + (tr("OYUNCU SV. %d") % lv) + " (%d/%d)" % [pr.x, pr.y]
	if not Monetization.last_bug_level_up.is_empty():
		var bcid: String = str(Monetization.last_bug_level_up["char"])
		var bname: String = tr(str(CharacterData.get_character(bcid)["display_name"]))
		line += "\n" + (tr("%s güçlendi! Böcek Sv. %d") % [bname, int(Monetization.last_bug_level_up["level"])])
		if bool(Monetization.last_bug_level_up.get("skin", false)):
			line += "\n" + tr("Ustalık kostümü dolapta!")
	if not _bonus_text.is_empty():
		line += "\n" + _bonus_text
	_xp_label.text = line
	_xp_label.visible = Monetization.last_match_xp > 0 or not _bonus_text.is_empty()


func set_score(value: int) -> void:
	score_label.text = str(value)
	if value > 0:
		score_label.pivot_offset = score_label.size * 0.5
		score_label.scale = Vector2(1.28, 1.28)
		var tw: Tween = create_tween()
		tw.tween_property(score_label, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Çok oyunculu modda hayatta kalan sayacını günceller.
func set_alive_count(alive: int, total: int) -> void:
	_alive_pill.visible = NetworkManager.is_multiplayer_match
	alive_label.text = tr("Hayatta: %d / %d") % [alive, total]
	_alive_pill.offset_left = _alive_pill.offset_right - _alive_pill.get_combined_minimum_size().x


## Çok oyunculu modda izleyici bandını açar veya kapatır.
func set_spectator_mode(active: bool) -> void:
	spectator_label.visible = active
	if _ghost_strip != null:
		_ghost_strip.visible = active and NetworkManager.is_multiplayer_match
		_relayout_hud()
	if active:
		ability_button.visible = false
		_counter_strip.visible = false
		_close_target_picker()


## Çok oyunculu maç sonu kazanan ve halay özet ekranını gösterir.
func show_winner_panel(title_text: String, scared_count: int, is_host: bool) -> void:
	spectator_label.visible = false
	ability_button.visible = false
	winner_title.text = title_text
	winner_summary.text = tr("Bugün %d kişiyi sandalyeye çıkardın!") % scared_count
	wait_label.visible = not is_host
	replay_button.visible = false
	lobby_button.visible = false
	winner_panel.visible = true
	_layout_center_panel(_winner_host, winner_panel, WINNER_PANEL_MAX_W)

	if is_host:
		await get_tree().create_timer(GameConfig.WINNER_WAIT_BTN_SEC).timeout
		if is_instance_valid(winner_panel) and winner_panel.visible:
			replay_button.visible = true
			lobby_button.visible = true


## Debug modunda mevcut seed bilgisini gösterir.
func set_seed_text(seed_val: int) -> void:
	seed_label.visible = GameConfig.DEBUG
	seed_label.text = tr("Seed: %d") % seed_val


## Oynanan oyuncu ve karakter adını sol üst blokta gösterir.
func set_character_badge(player_name: String, char_name: String) -> void:
	# Ad varsayılansa ("Böcek") "Böcek (Klasik Böcek)" tekrarı yerine yalnız böceğin adı
	if player_name == GameConfig.DEFAULT_PLAYER_NAME:
		char_badge_label.text = tr(char_name)
	else:
		char_badge_label.text = "%s (%s)" % [player_name, tr(char_name)]


## Füze evresi başlangıç yazısını pop animasyonuyla gösterir.
func show_phase_banner(text: String) -> void:
	phase_label.text = text
	phase_label.visible = true
	phase_label.modulate.a = 1.0
	_play_phase_label(GameConfig.DARK_BANNER_DURATION)


## Böcek ilacı uyarısını ortada kısa süre gösterir.
func show_spray_warning() -> void:
	phase_label.text = "ÖHÖ ÖHÖ! BÖCEK İLACI!"
	phase_label.visible = true
	phase_label.modulate.a = 1.0
	_play_phase_label(0.75)


## 1.4.8: duyuru yazısı böceğin ve aralığın üstünde değil, üst bildirim yığınında belirir ve söner.
func _play_phase_label(hold_sec: float) -> void:
	if _phase_tween != null and _phase_tween.is_valid():
		_phase_tween.kill()
	phase_label.modulate.a = 0.0
	_phase_tween = create_tween()
	_phase_tween.tween_property(phase_label, "modulate:a", 1.0, 0.12)
	_phase_tween.tween_interval(hold_sec)
	_phase_tween.tween_property(phase_label, "modulate:a", 0.0, 0.25)
	_phase_tween.tween_callback(func() -> void:
		phase_label.visible = false
	)


## Geri sayım metnini pop animasyonuyla gösterir.
func show_countdown(text: String) -> void:
	countdown_label.text = text
	countdown_label.visible = true
	countdown_label.pivot_offset = countdown_label.size * 0.5
	countdown_label.scale = Vector2(0.6, 0.6)
	var tw: Tween = create_tween()
	# Duraklatmadan dönüş geri sayımı ağaç duraklıyken de oynasın
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(countdown_label, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Geri sayımı gizler.
func hide_countdown() -> void:
	countdown_label.visible = false


## Elenme panelini açar: sinirli portre, replik, rekor, kazanılan kırıntı ve günlük görev.
func show_death_panel(final_score: int, char_id: String = "klasik", death_cause: String = "", earned_kirinti: int = -1, cause_suffix: String = "") -> void:
	ability_button.visible = false
	_counter_strip.visible = false
	_close_target_picker()
	hide_match_skill_summary()
	# Faz 10.3: tek görselli yüz yerine önden, sinirli, etkileşimli portre (boyu _layout_death_panel verir)
	_using_angry_portrait = true
	angry_char_rect.texture = null
	angry_char_rect.modulate = Color.WHITE
	angry_char_rect.rotation = 0.0
	angry_char_rect.scale = Vector2.ONE
	face_overlay.visible = false
	_talk_remaining = 0.0
	_talk_elapsed = 0.0
	if _death_portrait == null or not is_instance_valid(_death_portrait):
		_death_portrait = PORTRAIT_SCENE.instantiate() as CharacterPortrait
		_death_portrait.bubble_inside = true
		angry_char_rect.add_child(_death_portrait)
		_death_portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_death_portrait.one_more_requested.connect(func() -> void:
			_pulse_button(retry_button)
		)
	_death_portrait.setup(char_id, CharacterPortrait.EXPR_ANGRY)
	CharacterData.apply_skin(_death_portrait, Monetization.equipped_skin(char_id))
	_death_char_id = char_id
	_death_score = final_score

	var best: int = _load_best_score()
	var is_new_record: bool = final_score > best
	if is_new_record:
		best = final_score
		_save_best_score(best)

	var death_entry: Dictionary = CharacterData.get_random_death_entry(char_id)
	_death_line = str(death_entry["text"])
	death_title.text = str(GameConfig.DEATH_TITLES.get(death_cause, "ELENDİN!"))
	_big_score_label.text = str(final_score)
	var cause_line: String = ""
	if not death_cause.is_empty():
		cause_line = "\n" + GameConfig.get_random_death_cause_line(death_cause, NetworkManager.local_player_name) + cause_suffix
	final_score_label.text = (tr("Bugün %d kişiyi sandalyeye çıkardın!") % final_score) + cause_line

	# Rekor satırı (yeni rekorda vurgulu altın şerit)
	if is_new_record and final_score > 0:
		SupportHelper.note_new_record()
		_record_label.text = tr("YENİ REKOR!") + "\n" + tr("Rekor%s: %d") % [_difficulty_tag(), best]
		_record_label.add_theme_stylebox_override("normal", _pill_style(GameConfig.COLOR_GOLD, GameConfig.COLOR_INK))
		_record_label.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	else:
		_record_label.text = tr("Rekor%s: %d") % [_difficulty_tag(), best]
		# 1.4.6 kıl payı: madalya satırı yoksa rekora 1–3 puan kaldıysa söyle (eşitlikte 1 puan)
		var near: String = _near_miss_line
		var to_beat: int = best - final_score + 1
		if near.is_empty() and final_score > 0 and to_beat >= 1 and to_beat <= GameConfig.NEAR_MISS_RECORD_MAX:
			near = tr("Yeni rekora %d puan kaldı") % to_beat
		var has_near: bool = not near.is_empty()
		if has_near:
			_record_label.text += "\n" + near
		_record_label.add_theme_stylebox_override("normal", _pill_style(GameConfig.COLOR_GOLD if has_near else Color(0.48, 0.36, 0.29, 0.12), GameConfig.COLOR_INK if has_near else Color(0.0, 0.0, 0.0, 0.0)))
		_record_label.add_theme_color_override("font_color", GameConfig.COLOR_INK if has_near else GameConfig.COLOR_BROWN)
	_near_miss_line = ""
	_record_base = _record_label.text
	_apply_board_note()

	# Kırıntı satırı (0 -> N sayarak)
	_kirinti_label.visible = earned_kirinti >= 0
	_kirinti_label.text = "+0 Kırıntı"

	# Günlük görev ilerlemesi
	var quest_text: String = _quest_progress_text()
	_quest_label.visible = not quest_text.is_empty()
	_quest_label.text = quest_text
	var q_ratio: float = _quest_progress_ratio()
	_quest_bar.visible = _quest_label.visible and q_ratio >= 0.0
	_quest_bar.value = clampf(q_ratio, 0.0, 1.0) * 100.0

	_refresh_xp_line()

	_death_dim.visible = true
	_death_dim.modulate.a = 0.0
	death_panel.visible = true
	_death_host.modulate.a = 0.0
	_layout_death_panel(DEATH_PORTRAIT_MAX)
	# Satır kaydırmalı yazılar ölçülsün diye iki kare bekle, sığmazsa portreyi küçült
	# (bu arada sahne değiştiyse — ör. çok hızlı Tekrar Dene — yarıda bırak)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_fit_death_portrait()
	_death_host.modulate.a = 1.0
	_death_host.pivot_offset = _death_host.size * 0.5
	_death_host.scale = Vector2(0.85, 0.85)

	var tw: Tween = create_tween()
	tw.tween_property(_death_host, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_death_dim, "modulate:a", 1.0, 0.2)
	if earned_kirinti > 0:
		var target: float = float(earned_kirinti)
		tw.tween_method(func(v: float) -> void:
			_kirinti_label.text = GameConfig.crumbs_text("+%d Kırıntı", int(roundf(v)))
		, 0.0, target, KIRINTI_COUNT_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func() -> void:
			_kirinti_label.pivot_offset = _kirinti_label.size * 0.5
			_kirinti_label.scale = Vector2(1.15, 1.15)
			var ptw: Tween = create_tween()
			ptw.tween_property(_kirinti_label, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)

	_death_portrait.pop_in()
	_death_portrait.say(_death_line, 2.6)
	AudioManager.play_sfx(str(death_entry["sound"]), 0.96, 1.05)
	_ensure_death_share_button()


## Yetenek butonlarının görünürlüğünü ayarlar.
func set_ability_visible(vis: bool) -> void:
	ability_button.visible = vis
	if _ability2_btn != null:
		_ability2_btn.visible = vis


## İlk oyun eğitiminin hedeflediği düğme: "ability", "shrink", "tray", "pause".
## Solak modunda da gerçek düğümü döndürdüğü için spot ışığı doğru yere düşer.
func tutorial_target(id: String) -> Control:
	match id:
		"ability":
			return ability_button
		"shrink":
			return _ability2_btn
		"tray":
			return _powerup_tray
		"pause":
			return _pause_btn
	return null


## Ölüm/sonuç paneli açık mı (eğitim ipuçları bu sırada gösterilmez).
func is_end_panel_open() -> bool:
	return death_panel.visible or winner_panel.visible or _revive_overlay != null


## Yetenek bekleme göstergesini günceller.
func update_ability_cooldown(remaining: float, total: float) -> void:
	ability_button.set_cooldown(remaining, total)


## Yetenek aktif durumunu günceller.
func update_ability_active(active: bool) -> void:
	ability_button.set_active(active)


func set_ability2_cooldown(remaining: float, total: float) -> void:
	if _ability2_btn != null:
		_ability2_btn.call("set_cooldown", remaining, total)


func set_ability2_active(active: bool) -> void:
	if _ability2_btn != null:
		_ability2_btn.call("set_active", active)


## Halay Başı yeteneğinde yalnızca sol ve sağ kenar şeritlerinde konfeti yağdırır.
func spawn_edge_confetti() -> void:
	var vis_w: float = ComicUiHelper.visible_size(score_label).x
	var half_w: float = GameConfig.HALAY_CONFETTI_STRIP_WIDTH * 0.5
	var x_positions: Array[float] = [half_w, vis_w - half_w]
	for x_pos: float in x_positions:
		var p: CPUParticles2D = CPUParticles2D.new()
		p.position = Vector2(x_pos, -10.0)
		p.emitting = true
		p.one_shot = true
		p.lifetime = GameConfig.HALAY_CONFETTI_DURATION
		p.explosiveness = 0.25
		p.amount = 24
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(half_w - 8.0, 10.0)
		p.direction = Vector2(0.0, 1.0)
		p.spread = 22.0
		p.gravity = Vector2(0.0, 420.0)
		p.initial_velocity_min = 180.0
		p.initial_velocity_max = 360.0
		p.angular_velocity_min = -180.0
		p.angular_velocity_max = 180.0
		p.scale_amount_min = 10.0
		p.scale_amount_max = 18.0
		p.color = GameConfig.COLOR_WARN_RED
		add_child(p)
		# Sahne değişirse zamanlayıcı serbest bırakılmış düğümü yakalamasın
		p.finished.connect(p.queue_free)


func _process(delta: float) -> void:
	if _tray_cooldown > 0.0:
		_tray_cooldown = maxf(_tray_cooldown - delta, 0.0)
		_refresh_tray_cooldown_visuals()
	if _chat_cooldown > 0.0:
		_chat_cooldown = maxf(_chat_cooldown - delta, 0.0)
		if _chat_btn != null:
			_chat_btn.disabled = _chat_cooldown > 0.0
	if _immune_remaining > 0.0:
		_immune_remaining = maxf(_immune_remaining - delta, 0.0)
		if _immune_badge != null:
			_immune_badge.visible = _immune_remaining > 0.0
	if _ghost_cd_remaining > 0.0:
		_ghost_cd_remaining = maxf(_ghost_cd_remaining - delta, 0.0)
		if _ghost_label != null:
			_ghost_label.text = tr("Bekle\n%ds") % ceili(_ghost_cd_remaining) if _ghost_cd_remaining > 0.0 else "Terlik\nAt!"
	if _pending_taunt_slot >= 0:
		_pending_taunt_timer -= delta
		if _pending_taunt_timer <= 0.0:
			var slot: int = _pending_taunt_slot
			_close_target_picker()
			var auto_target: int = _pick_leader_opponent()
			if auto_target > 0:
				taunt_target_chosen.emit(slot, auto_target)
	if _vc != null:
		var big: bool = death_panel.visible or spectator_label.visible or (_results_panel != null and is_instance_valid(_results_panel))
		if big != _vc_big:
			_vc_big = big
			_layout_voice_ui()
	if not death_panel.visible:
		return
	_talk_elapsed += delta
	if _talk_remaining > 0.0:
		_talk_remaining = maxf(_talk_remaining - delta, 0.0)
		angry_char_rect.rotation = sin(_talk_elapsed * 22.0) * deg_to_rad(5.5)
		var bounce: float = 1.0 + absf(sin(_talk_elapsed * 16.0)) * 0.06
		angry_char_rect.scale = Vector2(bounce, 2.0 - bounce)
	else:
		angry_char_rect.rotation = lerpf(angry_char_rect.rotation, 0.0, clampf(delta * 10.0, 0.0, 1.0))
		angry_char_rect.scale = angry_char_rect.scale.lerp(Vector2.ONE, clampf(delta * 10.0, 0.0, 1.0))
	face_overlay.queue_redraw()


func _on_face_overlay_draw() -> void:
	if _using_angry_portrait:
		return
	var w: float = face_overlay.size.x
	var h: float = face_overlay.size.y
	if w <= 0.0 or h <= 0.0:
		return
	var k: float = w / 340.0

	# Çatık sinirli kaşlar (V biçiminde)
	var brow_y: float = h * 0.34 + sin(_talk_elapsed * 14.0) * (2.5 if _talk_remaining > 0.0 else 0.0)
	var brow_col: Color = GameConfig.COLOR_DARK_TEXT
	face_overlay.draw_line(Vector2(w * 0.33, brow_y - 6.0 * k), Vector2(w * 0.47, brow_y + 7.0 * k), brow_col, 6.0 * k, true)
	face_overlay.draw_line(Vector2(w * 0.67, brow_y - 6.0 * k), Vector2(w * 0.53, brow_y + 7.0 * k), brow_col, 6.0 * k, true)

	# Sağ üstte sinir işareti
	var anger_c: Vector2 = Vector2(w * 0.80, h * 0.20)
	var r_col: Color = GameConfig.COLOR_WARN_RED
	var a: float = 8.0 * k
	face_overlay.draw_arc(anger_c - Vector2(a, a), 7.0 * k, 0.0, PI * 0.5, 8, r_col, 3.0)
	face_overlay.draw_arc(anger_c + Vector2(a, -a), 7.0 * k, PI * 0.5, PI, 8, r_col, 3.0)
	face_overlay.draw_arc(anger_c + Vector2(a, a), 7.0 * k, PI, PI * 1.5, 8, r_col, 3.0)
	face_overlay.draw_arc(anger_c + Vector2(-a, a), 7.0 * k, PI * 1.5, TAU, 8, r_col, 3.0)

	# Konuşma sırasında açılıp kapanan ağız
	if _talk_remaining > 0.0:
		var open_amt: float = (sin(_talk_elapsed * 26.0) + 1.0) * 0.5
		var mouth_h: float = lerpf(3.0, 14.0, open_amt) * k
		var mouth_center: Vector2 = Vector2(w * 0.5, h * 0.49)
		var pts: PackedVector2Array = PackedVector2Array([
			mouth_center + Vector2(-14.0 * k, 0.0),
			mouth_center + Vector2(0.0, -mouth_h),
			mouth_center + Vector2(14.0 * k, 0.0),
			mouth_center + Vector2(0.0, mouth_h),
		])
		face_overlay.draw_colored_polygon(pts, Color(0.22, 0.05, 0.05, 0.92))
		face_overlay.draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), GameConfig.COLOR_DARK_TEXT, 2.5)


func _on_retry_pressed() -> void:
	retry_requested.emit()


func _on_menu_pressed() -> void:
	menu_requested.emit()


# ---------------------------------------------------------------------------
# Kurulum
# ---------------------------------------------------------------------------

func _apply_styles() -> void:
	var font: Font = AssetHelper.get_ui_font()
	var title_font: Font = AssetHelper.get_title_font()

	score_label.add_theme_font_override("font", title_font)
	score_label.add_theme_font_size_override("font_size", GameConfig.FS_HERO)
	# Faz 14: açık dolgu + kalın koyu kontur + gölge; açık terlik kolunda da koyu mekânda da okunur
	score_label.add_theme_color_override("font_color", GameConfig.COLOR_CREAM)
	score_label.add_theme_color_override("font_outline_color", GameConfig.COLOR_INK)
	score_label.add_theme_constant_override("outline_size", SCORE_OUTLINE + 4)
	score_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.45))
	score_label.add_theme_constant_override("shadow_offset_x", 0)
	score_label.add_theme_constant_override("shadow_offset_y", 5)
	score_label.add_theme_constant_override("shadow_outline_size", SCORE_OUTLINE + 4)
	score_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	countdown_label.add_theme_font_override("font", title_font)
	countdown_label.add_theme_font_size_override("font_size", GameConfig.FS_HERO)
	countdown_label.add_theme_color_override("font_color", GameConfig.COLOR_WARN_RED)
	countdown_label.add_theme_color_override("font_outline_color", GameConfig.COLOR_CREAM)
	countdown_label.add_theme_constant_override("outline_size", 12)
	countdown_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	seed_label.add_theme_font_override("font", font)
	seed_label.add_theme_font_size_override("font_size", GameConfig.FS_TINY)
	seed_label.add_theme_color_override("font_color", GameConfig.COLOR_DARK_TEXT)
	seed_label.add_theme_color_override("font_outline_color", GameConfig.COLOR_CREAM)
	seed_label.add_theme_constant_override("outline_size", 4)
	seed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seed_label.modulate.a = 0.75
	seed_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	char_badge_label.add_theme_font_override("font", font)
	# Üst çubuk dar: büyük yazıda isim en fazla gövde boyuna çıkar
	char_badge_label.add_theme_font_size_override("font_size", mini(GameConfig.FS_SMALL, GameConfig.FS_BASE_BODY))
	char_badge_label.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	char_badge_label.clip_text = true
	char_badge_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	char_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	phase_label.add_theme_font_override("font", title_font)
	phase_label.add_theme_font_size_override("font_size", GameConfig.FS_H2)
	phase_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	phase_label.add_theme_color_override("font_color", GameConfig.COLOR_PEACH)
	phase_label.add_theme_color_override("font_outline_color", GameConfig.COLOR_INK)
	phase_label.add_theme_constant_override("outline_size", 10)
	phase_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ComicUiHelper.style_bitten_panel(death_panel, GameConfig.COLOR_CREAM, 21, GameConfig.SP_L)

	death_title.add_theme_font_override("font", title_font)
	death_title.add_theme_font_size_override("font_size", GameConfig.FS_H1)
	death_title.add_theme_color_override("font_color", GameConfig.COLOR_WARN_RED)
	death_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	final_score_label.add_theme_font_override("font", font)
	final_score_label.add_theme_font_size_override("font_size", GameConfig.FS_BODY)
	final_score_label.add_theme_color_override("font_color", GameConfig.COLOR_DARK_TEXT)
	final_score_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	retry_button.custom_minimum_size = Vector2(0.0, GameConfig.DEATH_RETRY_H)
	menu_button.custom_minimum_size = Vector2(0.0, GameConfig.TOUCH_MIN_SIZE)
	menu_button.text = "Ana Menü"
	ComicUiHelper.style_bitten_button(retry_button, GameConfig.COLOR_GREEN_GO, title_font, GameConfig.FS_H2, 31)
	ComicUiHelper.style_bitten_button(menu_button, GameConfig.COLOR_BTN_CLOSE, font, GameConfig.FS_BUTTON, 32)
	ComicUiHelper.style_bitten_button(replay_button, GameConfig.COLOR_GREEN_GO, font, GameConfig.FS_BUTTON, 33)
	ComicUiHelper.style_bitten_button(lobby_button, GameConfig.COLOR_BTN_CLOSE, font, GameConfig.FS_BUTTON, 34)

	ComicUiHelper.style_bitten_panel(winner_panel, GameConfig.COLOR_CREAM, 22, GameConfig.SP_L)
	winner_title.add_theme_font_override("font", title_font)
	winner_title.add_theme_font_size_override("font_size", GameConfig.FS_H1)
	winner_title.add_theme_color_override("font_color", GameConfig.COLOR_WARN_RED)
	winner_summary.add_theme_font_override("font", font)
	winner_summary.add_theme_font_size_override("font_size", GameConfig.FS_BUTTON)
	winner_summary.add_theme_color_override("font_color", GameConfig.COLOR_DARK_TEXT)
	wait_label.add_theme_font_override("font", font)
	wait_label.add_theme_font_size_override("font_size", GameConfig.FS_SMALL)
	wait_label.add_theme_color_override("font_color", GameConfig.COLOR_BROWN)

	alive_label.add_theme_font_override("font", font)
	alive_label.add_theme_font_size_override("font_size", GameConfig.FS_SMALL)
	alive_label.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	alive_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alive_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	spectator_label.add_theme_font_override("font", title_font)
	spectator_label.add_theme_font_size_override("font_size", GameConfig.FS_BODY)
	spectator_label.add_theme_color_override("font_color", GameConfig.COLOR_WARN_RED)
	spectator_label.add_theme_color_override("font_outline_color", GameConfig.COLOR_CREAM)
	spectator_label.add_theme_constant_override("outline_size", 6)
	spectator_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	spectator_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Sahne düğümlerini elle yerleştirmek için sol üst çapaya al
	for c: Control in [score_label, seed_label]:
		c.set_anchors_preset(Control.PRESET_TOP_LEFT)


## Sol üst blok (isim + Sv + ilerleme), ortada skor, sağda duraklat / hayatta kalan.
func _build_top_bar() -> void:
	var font: Font = AssetHelper.get_ui_font()

	_left_block = PanelContainer.new()
	_left_block.name = "LeftBlock"
	_left_block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_block.add_theme_stylebox_override("panel", _hud_panel_style(14, 10, 6))
	add_child(_left_block)

	var lv: VBoxContainer = VBoxContainer.new()
	lv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lv.add_theme_constant_override("separation", 2)
	# Sağdan sola dilde blok yerinde kalır, içi (ad, seviye rozeti + çubuk) dilin yönünde
	L10n.follow_locale_direction(lv)
	_left_block.add_child(lv)

	char_badge_label.reparent(lv, false)
	char_badge_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	char_badge_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# "Ad (Böcek adı)" uzun dillerde kesilmesin: önce küçülür (en az 18)
	ComicUiHelper.fit_text(char_badge_label, mini(GameConfig.FS_SMALL, GameConfig.FS_BASE_BODY), 1, GameConfig.FS_BASE_TINY)

	var row: HBoxContainer = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", GameConfig.SP_XS)
	lv.add_child(row)

	_level_badge = Label.new()
	_level_badge.text = tr("Aşama %d") % 1
	_level_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_level_badge.add_theme_font_override("font", AssetHelper.get_title_font())
	_level_badge.add_theme_font_size_override("font_size", mini(GameConfig.FS_SMALL, GameConfig.FS_BASE_BODY))
	_level_badge.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	row.add_child(_level_badge)

	_level_bar = Control.new()
	_level_bar.name = "LevelBar"
	_level_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_level_bar.custom_minimum_size = Vector2(LEVEL_BAR_W, LEVEL_BAR_H)
	_level_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_level_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_level_bar.draw.connect(_draw_level_bar)
	row.add_child(_level_bar)

	# Sağ: çoklu oyuncuda hayatta kalan hapı
	_alive_pill = PanelContainer.new()
	_alive_pill.name = "AlivePill"
	_alive_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_alive_pill.add_theme_stylebox_override("panel", _hud_panel_style(14, 12, 8))
	_alive_pill.visible = NetworkManager.is_multiplayer_match
	add_child(_alive_pill)
	alive_label.reparent(_alive_pill, false)
	alive_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	# Faz 11.7: hapa dokununca oyuncular penceresi (Sustur / Bildir); botlu internetsiz maçta kapalı
	if NetworkManager.is_multiplayer_match and not NetworkManager.is_offline_bots:
		alive_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_alive_pill.mouse_filter = Control.MOUSE_FILTER_STOP
		_alive_pill.gui_input.connect(func(ev: InputEvent) -> void:
			var mb: InputEventMouseButton = ev as InputEventMouseButton
			if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_alive_pill.accept_event()
				open_players_modal()
		)

	# Sağ: tek oyunculuda duraklat butonu (çizilmiş iki çubuk)
	if not NetworkManager.is_multiplayer_match:
		_pause_btn = Button.new()
		_pause_btn.name = "PauseButton"
		_pause_btn.text = ""
		_pause_btn.custom_minimum_size = Vector2(PAUSE_BTN_SIZE, PAUSE_BTN_SIZE)
		_pause_btn.size = Vector2(PAUSE_BTN_SIZE, PAUSE_BTN_SIZE)
		ComicUiHelper.style_bitten_button(_pause_btn, GameConfig.COLOR_CREAM, font, GameConfig.FS_BODY, 601)
		_pause_btn.draw.connect(_draw_pause_icon)
		_pause_btn.pressed.connect(_open_pause_menu)
		# Devam geri sayımı sırasında (ağaç duraklı) da basılabilsin
		_pause_btn.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(_pause_btn)

	# Laf butonu: sol bloğun altında ayrı satır (yalnızca çoklu)
	_chat_btn = Button.new()
	_chat_btn.name = "ChatButton"
	_chat_btn.text = "Laf At"
	_chat_btn.custom_minimum_size = CHAT_BTN_SIZE
	_chat_btn.size = CHAT_BTN_SIZE
	_chat_btn.visible = NetworkManager.is_multiplayer_match
	ComicUiHelper.style_bitten_button(_chat_btn, GameConfig.COLOR_PEACH, font, GameConfig.FS_SMALL, 602)
	_chat_btn.pressed.connect(_toggle_chat_popup)
	add_child(_chat_btn)


func _draw_level_bar() -> void:
	var r: Rect2 = Rect2(Vector2.ZERO, _level_bar.size)
	var bg: StyleBoxFlat = StyleBoxFlat.new()
	bg.bg_color = HUD_BAR_BG
	bg.border_color = GameConfig.COLOR_INK
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(int(r.size.y * 0.5))
	_level_bar.draw_style_box(bg, r)
	if _level_ratio > 0.0:
		var inner: Rect2 = r.grow(-3.0)
		inner.size.x = maxf(inner.size.y, inner.size.x * _level_ratio)
		var fill: StyleBoxFlat = StyleBoxFlat.new()
		fill.bg_color = GameConfig.COLOR_GREEN_GO
		fill.set_corner_radius_all(int(inner.size.y * 0.5))
		_level_bar.draw_style_box(fill, inner)
		_level_bar.draw_line(inner.position + Vector2(4.0, 2.0), Vector2(inner.end.x - 4.0, inner.position.y + 2.0), Color(1.0, 0.97, 0.88, 0.5), 2.0)


func _draw_pause_icon() -> void:
	var s: Vector2 = _pause_btn.size
	var cy: float = s.y * 0.5 - 2.0
	var bar: StyleBoxFlat = StyleBoxFlat.new()
	bar.bg_color = GameConfig.COLOR_INK
	bar.set_corner_radius_all(int(PAUSE_BAR_W * 0.5))
	var x0: float = s.x * 0.5 - PAUSE_BAR_GAP * 0.5 - PAUSE_BAR_W
	var x1: float = s.x * 0.5 + PAUSE_BAR_GAP * 0.5
	_pause_btn.draw_style_box(bar, Rect2(x0, cy - PAUSE_BAR_H * 0.5, PAUSE_BAR_W, PAUSE_BAR_H))
	_pause_btn.draw_style_box(bar, Rect2(x1, cy - PAUSE_BAR_H * 0.5, PAUSE_BAR_W, PAUSE_BAR_H))


## Üst çubuğun altında, sırayla dizilen bildirim yığını (birbirine binmez).
func _build_notice_stack() -> void:
	var font: Font = AssetHelper.get_ui_font()
	_notice_stack = VBoxContainer.new()
	_notice_stack.name = "NoticeStack"
	_notice_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice_stack.add_theme_constant_override("separation", STACK_GAP)
	add_child(_notice_stack)

	# 1) Laf menüsü (Laf butonunun hemen altında açılır)
	_chat_popup = VBoxContainer.new()
	_chat_popup.name = "ChatPopup"
	_chat_popup.visible = false
	_chat_popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chat_popup.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_chat_popup.add_theme_constant_override("separation", 6)
	var lines: Array[String] = GameConfig.QUICK_CHAT_LINES.duplicate()
	var cdata: Dictionary = CharacterData.get_character(NetworkManager.selected_char_id)
	var c_line: String = str(cdata.get("taunt_line", ""))
	if not c_line.is_empty():
		lines.append(c_line)
	# Faz 11.7: kendi kaydın varsa ve oda izin veriyorsa 8. seçenek "Benim Lafım"
	if NetworkManager.can_send_custom_laf():
		lines.append(GameConfig.VOICE_LAF_MENU_TEXT)
	for line: String in lines:
		var b: Button = Button.new()
		b.text = line
		b.custom_minimum_size = Vector2(0.0, 48.0)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var is_custom: bool = line == GameConfig.VOICE_LAF_MENU_TEXT
		ComicUiHelper.style_bitten_button(b, GameConfig.COLOR_GOLD if is_custom else GameConfig.COLOR_CREAM, font, GameConfig.FS_SMALL, 603)
		var captured: String = line
		b.pressed.connect(func() -> void:
			_chat_popup.visible = false
			_chat_cooldown = GameConfig.QUICK_CHAT_COOLDOWN
			quick_chat_sent.emit(captured)
		)
		_chat_popup.add_child(b)
	_notice_stack.add_child(_chat_popup)

	# 2) İzleyici bandı
	spectator_label.reparent(_notice_stack, false)
	spectator_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# 3) Zafer bandı + Bitir butonu yuvası (show_victory_lap_banner doldurur)

	# 4) Sataşma uyarısı
	_taunt_warn_label = Label.new()
	_taunt_warn_label.name = "TauntWarn"
	_taunt_warn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_taunt_warn_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_taunt_warn_label.visible = false
	_taunt_warn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_taunt_warn_label.add_theme_font_override("font", AssetHelper.get_title_font())
	_taunt_warn_label.add_theme_font_size_override("font_size", GameConfig.FS_H2)
	_taunt_warn_label.add_theme_color_override("font_color", GameConfig.COLOR_WARN_RED)
	_taunt_warn_label.add_theme_color_override("font_outline_color", GameConfig.COLOR_CREAM)
	_taunt_warn_label.add_theme_constant_override("outline_size", 8)
	_notice_stack.add_child(_taunt_warn_label)

	# 5) Seviye atlama şeridi
	_level_banner = PanelContainer.new()
	_level_banner.name = "LevelBanner"
	_level_banner.visible = false
	_level_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ComicUiHelper.style_bitten_panel(_level_banner, GameConfig.COLOR_PEACH, 604, GameConfig.SP_M)
	var lb_vbox: VBoxContainer = VBoxContainer.new()
	lb_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	lb_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_level_banner.add_child(lb_vbox)
	_level_banner_title = Label.new()
	_level_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_banner_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_level_banner_title, GameConfig.FS_H2, GameConfig.COLOR_INK, true)
	lb_vbox.add_child(_level_banner_title)
	_level_banner_sub = Label.new()
	_level_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_banner_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_level_banner_sub, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN)
	lb_vbox.add_child(_level_banner_sub)
	_notice_stack.add_child(_level_banner)

	# 5b) Faz 11.6: ani olay tanıtım şeridi / Faz 11.5: "Yeni komşu" bildirimi
	_event_banner = PanelContainer.new()
	_event_banner.name = "EventBanner"
	_event_banner.visible = false
	_event_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ComicUiHelper.style_bitten_panel(_event_banner, GameConfig.COLOR_GOLD, 606, GameConfig.SP_S)
	var eb_vbox: VBoxContainer = VBoxContainer.new()
	eb_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	eb_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	eb_vbox.add_theme_constant_override("separation", 0)
	_event_banner.add_child(eb_vbox)
	_event_banner_title = Label.new()
	_event_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_banner_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_event_banner_title, GameConfig.FS_H2, GameConfig.COLOR_INK, true)
	eb_vbox.add_child(_event_banner_title)
	_event_banner_sub = Label.new()
	_event_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_banner_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_event_banner_sub, GameConfig.FS_SMALL, GameConfig.COLOR_INK)
	eb_vbox.add_child(_event_banner_sub)
	_notice_stack.add_child(_event_banner)

	# 6) İlk kez ipucu şeridi
	_tip_banner = PanelContainer.new()
	_tip_banner.name = "TipBanner"
	_tip_banner.visible = false
	_tip_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ComicUiHelper.style_bitten_panel(_tip_banner, HUD_TIP_BG, 605, GameConfig.SP_S)
	var tip_lbl: Label = Label.new()
	tip_lbl.name = "TipLabel"
	tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(tip_lbl, GameConfig.FS_SMALL, GameConfig.COLOR_INK)
	_tip_banner.add_child(tip_lbl)
	_notice_stack.add_child(_tip_banner)

	# 7) Olay akışı (son 3 olay)
	_event_feed_vbox = VBoxContainer.new()
	_event_feed_vbox.name = "EventFeed"
	_event_feed_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_feed_vbox.add_theme_constant_override("separation", 4)
	# Sağdan sola dilde olay hapları sağa yaslanır (yığının yeri değişmez)
	L10n.follow_locale_direction(_event_feed_vbox)
	_notice_stack.add_child(_event_feed_vbox)

	# 8) Faz 11.4: küçük görev ilerleme bildirimi
	_quest_notice = Label.new()
	_quest_notice.name = "QuestNotice"
	_quest_notice.visible = false
	_quest_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_quest_notice.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_quest_notice.add_theme_font_override("font", AssetHelper.get_ui_font())
	_quest_notice.add_theme_font_size_override("font_size", GameConfig.FS_TINY)
	_quest_notice.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	_quest_notice.add_theme_stylebox_override("normal", _pill_style(Color(GameConfig.COLOR_GOLD, 0.92), GameConfig.COLOR_INK))
	_notice_stack.add_child(_quest_notice)

	# 9) 1.4.8: evre duyurusu (karanlık, ilaç, ani olay) yığının en üstünde
	phase_label.reparent(_notice_stack, false)
	_notice_stack.move_child(phase_label, 0)


## Alt kontrol şeridi: güçlendirme tepsisi + iki yetenek butonu.
func _build_bottom_strip() -> void:
	var font: Font = AssetHelper.get_ui_font()

	_counter_strip = Panel.new()
	_counter_strip.name = "CounterStrip"
	_counter_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_counter_strip.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	add_child(_counter_strip)
	move_child(_counter_strip, 0)

	_powerup_tray = Panel.new()
	_powerup_tray.name = "PowerupTray"
	_powerup_tray.size = _tray_natural_size()
	_powerup_tray.mouse_filter = Control.MOUSE_FILTER_STOP
	var tray_style: StyleBoxFlat = StyleBoxFlat.new()
	tray_style.bg_color = Color(0.14, 0.10, 0.08, 0.38)
	tray_style.border_color = Color(0.965, 0.937, 0.894, 0.5)
	tray_style.set_border_width_all(2)
	tray_style.set_corner_radius_all(SLOT_RADIUS + int(TRAY_PAD))
	_powerup_tray.add_theme_stylebox_override("panel", tray_style)
	# Yuvaların arası/kenarı ölü bölge olmasın: tepsiye dokunuş en yakın yuvaya gider
	_powerup_tray.gui_input.connect(_on_tray_gui_input)
	_counter_strip.add_child(_powerup_tray)

	_slot_buttons.clear()
	_slot_cd_overlays.clear()
	for i: int in range(GameConfig.POWERUP_SLOTS):
		var slot_btn: Button = Button.new()
		slot_btn.name = "PowerupSlot_%d" % i
		slot_btn.position = Vector2(TRAY_PAD + float(i) * (SLOT_SIZE + SLOT_GAP), TRAY_PAD)
		slot_btn.size = Vector2(SLOT_SIZE, SLOT_SIZE)
		slot_btn.pivot_offset = slot_btn.size * 0.5
		slot_btn.focus_mode = Control.FOCUS_NONE
		slot_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		slot_btn.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		slot_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var captured_i: int = i
		slot_btn.pressed.connect(func() -> void:
			_on_powerup_slot_clicked(captured_i)
		)
		_powerup_tray.add_child(slot_btn)
		_slot_buttons.append(slot_btn)

		var cd_panel: Panel = Panel.new()
		cd_panel.name = "Cooldown"
		cd_panel.size = slot_btn.size
		cd_panel.visible = false
		cd_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cd_panel.z_index = 2
		var cd_sb: StyleBoxFlat = StyleBoxFlat.new()
		cd_sb.bg_color = Color(0.18, 0.16, 0.14, 0.55)
		cd_sb.set_corner_radius_all(SLOT_RADIUS)
		cd_panel.add_theme_stylebox_override("panel", cd_sb)
		slot_btn.add_child(cd_panel)
		_slot_cd_overlays.append(cd_panel)

	# Aktif 1 (YETENEK)
	ability_button.reparent(_counter_strip, false)
	ability_button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ability_button.set("base_color", GameConfig.COLOR_SAGE)
	ability_button.set("icon_kind", "star")

	# Aktif 2 (KÜÇÜL) — aynı boy, farklı renk ve ikon
	_ability2_btn = ABILITY_BTN_SCENE.instantiate() as Control
	_ability2_btn.name = "Ability2Button"
	_ability2_btn.visible = false
	_ability2_btn.ability_pressed.connect(func() -> void:
		ability2_pressed.emit()
	)
	_counter_strip.add_child(_ability2_btn)
	_ability2_btn.set("default_label_text", "KÜÇÜL")
	_ability2_btn.set("base_color", GameConfig.COLOR_DUST_BLUE)
	_ability2_btn.set("icon_kind", "shrink")

	_equip_toast = Label.new()
	_equip_toast.text = "Kuşanıldı!"
	_equip_toast.visible = false
	_equip_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_equip_toast.add_theme_font_override("font", AssetHelper.get_title_font())
	_equip_toast.add_theme_font_size_override("font_size", GameConfig.FS_SMALL)
	_equip_toast.add_theme_color_override("font_color", HUD_TIP_BG)
	_equip_toast.add_theme_color_override("font_outline_color", GameConfig.COLOR_INK)
	_equip_toast.add_theme_constant_override("outline_size", 6)
	_counter_strip.add_child(_equip_toast)

	_immune_badge = Label.new()
	_immune_badge.text = "Bağışık"
	_immune_badge.visible = false
	_immune_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_immune_badge.add_theme_font_override("font", font)
	_immune_badge.add_theme_font_size_override("font_size", GameConfig.FS_SMALL)
	_immune_badge.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	_immune_badge.add_theme_stylebox_override("normal", _pill_style(GameConfig.COLOR_SAGE, GameConfig.COLOR_INK))
	add_child(_immune_badge)

	# Sataşma hedef seçici (tepsi üstünde, ortalı)
	_target_panel = PanelContainer.new()
	_target_panel.name = "TargetPicker"
	_target_panel.visible = false
	_target_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_panel.add_theme_stylebox_override("panel", _hud_panel_style(18, 12, 10))
	add_child(_target_panel)
	var tv: VBoxContainer = VBoxContainer.new()
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_theme_constant_override("separation", GameConfig.SP_XS)
	_target_panel.add_child(tv)
	var t_title: Label = Label.new()
	t_title.text = "Kime atalım?"
	t_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ComicUiHelper.style_label(t_title, GameConfig.FS_SMALL, GameConfig.COLOR_INK, true)
	tv.add_child(t_title)
	_target_box = HFlowContainer.new()
	_target_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_box.alignment = FlowContainer.ALIGNMENT_CENTER
	_target_box.add_theme_constant_override("h_separation", GameConfig.SP_XS)
	_target_box.add_theme_constant_override("v_separation", GameConfig.SP_XS)
	tv.add_child(_target_box)

	_refresh_tray_visuals()


## Efekt katmanları, teyze paneli, hayalet terlik şeridi, ödül etiketi.
func _build_overlays() -> void:
	var font: Font = AssetHelper.get_ui_font()

	_stink_overlay = ColorRect.new()
	_stink_overlay.color = Color(0.32, 0.56, 0.24, 0.58)
	_stink_overlay.visible = false
	_stink_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stink_overlay)

	_aunt_panel = PanelContainer.new()
	_aunt_panel.size = AUNT_PANEL_SIZE
	_aunt_panel.visible = false
	_aunt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ComicUiHelper.style_bitten_panel(_aunt_panel, GameConfig.COLOR_DUST_PINK, 606, GameConfig.SP_M)
	var ap_lbl: Label = Label.new()
	ap_lbl.text = "Ayyy bu ne böcek!"
	ap_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ap_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ComicUiHelper.style_label(ap_lbl, GameConfig.FS_BODY, GameConfig.COLOR_INK, true)
	_aunt_panel.add_child(ap_lbl)
	add_child(_aunt_panel)

	# Hayalet terlik: görünen kısım küçük bir düğme; dokunma alanı sağ kenar boyunca ince bir ray
	_ghost_strip = Panel.new()
	_ghost_strip.visible = false
	_ghost_strip.mouse_filter = Control.MOUSE_FILTER_STOP
	_ghost_strip.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_ghost_strip.gui_input.connect(_on_ghost_strip_input)
	_ghost_rail = ColorRect.new()
	_ghost_rail.color = Color(GameConfig.COLOR_CREAM, 0.28)
	_ghost_rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ghost_strip.add_child(_ghost_rail)
	_ghost_knob = Panel.new()
	_ghost_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ghost_knob.size = Vector2(GHOST_KNOB_SIZE, GHOST_KNOB_SIZE)
	var gs_sb: StyleBoxFlat = StyleBoxFlat.new()
	gs_sb.bg_color = Color(0.85, 0.38, 0.35, 0.92)
	gs_sb.border_color = GameConfig.COLOR_INK
	gs_sb.set_border_width_all(3)
	gs_sb.set_corner_radius_all(int(GHOST_KNOB_SIZE * 0.5))
	_ghost_knob.add_theme_stylebox_override("panel", gs_sb)
	_ghost_strip.add_child(_ghost_knob)
	_ghost_label = Label.new()
	_ghost_label.text = "Terlik
At!"
	_ghost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ghost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_ghost_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ghost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ghost_label.add_theme_font_override("font", AssetHelper.get_title_font())
	_ghost_label.add_theme_font_size_override("font_size", GameConfig.FS_TINY)
	_ghost_label.add_theme_constant_override("line_spacing", -6)
	_ghost_label.add_theme_color_override("font_color", GameConfig.COLOR_CREAM)
	_ghost_label.add_theme_color_override("font_outline_color", GameConfig.COLOR_INK)
	_ghost_label.add_theme_constant_override("outline_size", 5)
	_ghost_knob.add_child(_ghost_label)
	add_child(_ghost_strip)
	_ghost_aim = ColorRect.new()
	_ghost_aim.visible = false
	_ghost_aim.color = Color(GameConfig.COLOR_CREAM, 0.45)
	_ghost_aim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ghost_aim)

	_awards_label = Label.new()
	_awards_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_awards_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_awards_label.visible = false
	_awards_label.add_theme_font_override("font", font)
	_awards_label.add_theme_font_size_override("font_size", GameConfig.FS_SMALL)
	_awards_label.add_theme_color_override("font_color", GameConfig.COLOR_DARK_TEXT)
	$WinnerPanel/VBox.add_child(_awards_label)
	$WinnerPanel/VBox.move_child(_awards_label, 2)

	_edge_glow = ColorRect.new()
	_edge_glow.color = Color(1.0, 0.94, 0.72, 0.0)
	_edge_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_edge_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_edge_glow)

	# Siyah-beyaz ölüm efekti katmanı
	_bw_rect = ColorRect.new()
	_bw_rect.name = "BwDeathOverlay"
	_bw_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bw_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bw_rect.visible = false
	var sh: Shader = Shader.new()
	sh.code = "shader_type canvas_item;\nuniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;\nuniform float mix_amt : hint_range(0.0, 1.0) = 1.0;\nvoid fragment() {\n\tvec4 c = texture(screen_tex, SCREEN_UV);\n\tfloat g = dot(c.rgb, vec3(0.299, 0.587, 0.114));\n\tCOLOR = vec4(mix(c.rgb, vec3(g), mix_amt), c.a);\n}"
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	_bw_rect.material = mat
	add_child(_bw_rect)


## Faz 11.2: "Tekrar Dene" (yeni parkur) ile yan yana "Aynı Parkur" (aynı seed + önceki denemenin hayaleti).
func _build_same_course_button() -> void:
	var vbox: VBoxContainer = retry_button.get_parent() as VBoxContainer
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "RetryRow"
	row.add_theme_constant_override("separation", GameConfig.SP_S)
	L10n.follow_locale_direction(row)
	vbox.add_child(row)
	vbox.move_child(row, retry_button.get_index())
	retry_button.reparent(row, false)
	retry_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Tasarım denetimi (IOS_GECIS.md): Tekrar Dene tek başına, tam genişlik, en büyük düğme
	var second: HBoxContainer = HBoxContainer.new()
	second.name = "SecondaryRow"
	second.add_theme_constant_override("separation", GameConfig.SP_S)
	L10n.follow_locale_direction(second)
	vbox.add_child(second)
	vbox.move_child(second, row.get_index() + 1)
	_same_course_btn = Button.new()
	_same_course_btn.name = "SameCourseButton"
	_same_course_btn.text = "Aynı Parkur"
	_same_course_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_same_course_btn.custom_minimum_size = Vector2(0.0, GameConfig.TOUCH_MIN_SIZE)
	ComicUiHelper.style_bitten_button(_same_course_btn, GameConfig.COLOR_BTN_SECONDARY, AssetHelper.get_ui_font(), GameConfig.FS_BUTTON, 645)
	_same_course_btn.pressed.connect(func() -> void: same_course_requested.emit())
	_connect_button_tween(_same_course_btn)
	second.add_child(_same_course_btn)


## Ölüm paneline rekor, kırıntı ve görev satırlarını ve arka karartmayı ekler.
func _build_death_extras() -> void:
	var vbox: VBoxContainer = $DeathPanel/VBox
	vbox.add_theme_constant_override("separation", GameConfig.SP_S)
	death_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	_death_dim = ColorRect.new()
	_death_dim.name = "DeathDim"
	_death_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death_dim.color = Color(0.10, 0.06, 0.04, 0.45)
	_death_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_death_dim.z_index = 59
	_death_dim.visible = false
	add_child(_death_dim)
	move_child(_death_dim, death_panel.get_index())
	_death_host = _make_center_host(death_panel, 60)
	_winner_host = _make_center_host(winner_panel, 60)
	# #64: yazılar sonradan uzayınca (uzun dil, büyük yazı, görev satırı) panel ekrana yeniden sığdırılır
	death_panel.minimum_size_changed.connect(func() -> void:
		if death_panel.visible:
			_fit_death_portrait.call_deferred()
	)

	# Faz 14: büyük skor (panelin ilk okunan bilgisi), başlığın hemen altında
	_big_score_label = Label.new()
	_big_score_label.name = "BigScoreLabel"
	_big_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_big_score_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_big_score_label.add_theme_font_override("font", AssetHelper.get_title_font())
	_big_score_label.add_theme_font_size_override("font_size", GameConfig.FS_HERO + 16)
	_big_score_label.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	_big_score_label.add_theme_color_override("font_outline_color", GameConfig.COLOR_GOLD.lightened(0.3))
	_big_score_label.add_theme_constant_override("outline_size", 10)
	_big_score_label.add_theme_constant_override("line_spacing", -12)
	vbox.add_child(_big_score_label)
	vbox.move_child(_big_score_label, death_title.get_index() + 1)

	var insert_at: int = final_score_label.get_index() + 1

	# Rekor ve kazanılan Kırıntı yan yana iki kutu (biri yoksa diğeri tam genişlik)
	var stats_row: HBoxContainer = HBoxContainer.new()
	stats_row.name = "StatsRow"
	stats_row.add_theme_constant_override("separation", GameConfig.SP_S)
	L10n.follow_locale_direction(stats_row)
	vbox.add_child(stats_row)
	vbox.move_child(stats_row, insert_at)

	_record_label = Label.new()
	_record_label.name = "RecordLabel"
	_record_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_record_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_record_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_record_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_record_label.custom_minimum_size = Vector2(0.0, GameConfig.DEATH_STAT_BOX_H)
	_record_label.add_theme_font_override("font", AssetHelper.get_title_font())
	_record_label.add_theme_font_size_override("font_size", GameConfig.FS_BODY)
	stats_row.add_child(_record_label)

	_kirinti_label = Label.new()
	_kirinti_label.name = "KirintiLabel"
	_kirinti_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kirinti_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_kirinti_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kirinti_label.custom_minimum_size = Vector2(0.0, GameConfig.DEATH_STAT_BOX_H)
	_kirinti_label.add_theme_font_override("font", AssetHelper.get_title_font())
	_kirinti_label.add_theme_font_size_override("font_size", GameConfig.FS_H2)
	_kirinti_label.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	_kirinti_label.add_theme_stylebox_override("normal", _pill_style(GameConfig.COLOR_GOLD.lightened(0.25), GameConfig.COLOR_BROWN))
	stats_row.add_child(_kirinti_label)

	_quest_label = Label.new()
	_quest_label.name = "QuestLabel"
	_quest_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_quest_label, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN)
	vbox.add_child(_quest_label)
	vbox.move_child(_quest_label, insert_at + 1)

	_quest_bar = ProgressBar.new()
	_quest_bar.name = "QuestBar"
	_quest_bar.show_percentage = false
	_quest_bar.custom_minimum_size = Vector2(0.0, GameConfig.DEATH_QUEST_BAR_H)
	_quest_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar_bg: StyleBoxFlat = StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.48, 0.36, 0.29, 0.16)
	bar_bg.set_corner_radius_all(int(GameConfig.DEATH_QUEST_BAR_H * 0.5))
	var bar_fill: StyleBoxFlat = bar_bg.duplicate() as StyleBoxFlat
	bar_fill.bg_color = GameConfig.COLOR_GREEN_GO.darkened(0.1)
	_quest_bar.add_theme_stylebox_override("background", bar_bg)
	_quest_bar.add_theme_stylebox_override("fill", bar_fill)
	if L10n.current_is_rtl():
		_quest_bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
	vbox.add_child(_quest_bar)
	vbox.move_child(_quest_bar, insert_at + 2)

	_xp_label = Label.new()
	_xp_label.name = "XpLabel"
	_xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_xp_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_xp_label, GameConfig.FS_SMALL, GameConfig.COLOR_INK, true)
	vbox.add_child(_xp_label)
	vbox.move_child(_xp_label, insert_at + 1)


# ---------------------------------------------------------------------------
# Yerleşim (görünür alan + güvenli alan)
# ---------------------------------------------------------------------------

func _relayout_hud() -> void:
	if _counter_strip == null or not score_label.is_inside_tree():
		return
	var vs: Vector2 = ComicUiHelper.visible_size(score_label)
	var ins: Dictionary = ComicUiHelper.safe_insets(score_label)
	var gut: float = GameConfig.SCREEN_GUTTER
	var left_x: float = float(ins["left"]) + gut
	var right_x: float = vs.x - float(ins["right"]) - gut
	var top_y: float = float(ins["top"]) + gut

	# --- Üst çubuk ---
	score_label.size = Vector2(SCORE_BOX_W, SCORE_BOX_H)
	score_label.position = Vector2((vs.x - SCORE_BOX_W) * 0.5, top_y - 8.0)
	score_label.pivot_offset = score_label.size * 0.5

	var block_w: float = minf(TOP_BLOCK_MAX_W, (vs.x - SCORE_BOX_W) * 0.5 - left_x - GameConfig.SP_XS)
	_left_block.custom_minimum_size = Vector2(block_w, 0.0)
	_left_block.position = Vector2(left_x, top_y)
	_left_block.size = Vector2(block_w, 0.0)
	_left_block.reset_size()
	var bar_bottom: float = maxf(_left_block.position.y + _left_block.size.y, score_label.position.y + SCORE_BOX_H)

	if _pause_btn != null:
		_pause_btn.size = Vector2(PAUSE_BTN_SIZE, PAUSE_BTN_SIZE)
		_pause_btn.position = Vector2(right_x - PAUSE_BTN_SIZE, top_y)
		bar_bottom = maxf(bar_bottom, top_y + PAUSE_BTN_SIZE)
	# Sağ üst köşeye çapalı; yazı uzarsa sola doğru büyür
	_alive_pill.anchor_left = 1.0
	_alive_pill.anchor_right = 1.0
	_alive_pill.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_alive_pill.offset_right = -(vs.x - right_x)
	_alive_pill.offset_left = _alive_pill.offset_right - _alive_pill.get_combined_minimum_size().x
	_alive_pill.offset_top = top_y
	_alive_pill.offset_bottom = top_y + _alive_pill.get_combined_minimum_size().y

	var below_y: float = _left_block.position.y + _left_block.size.y + GameConfig.SP_XS
	if _chat_btn.visible:
		_chat_btn.size = CHAT_BTN_SIZE
		_chat_btn.position = Vector2(left_x, below_y)
		bar_bottom = maxf(bar_bottom, below_y + CHAT_BTN_SIZE.y)
	_vc_anchor["left_x"] = left_x
	_vc_anchor["row_y"] = below_y

	# --- Bildirim yığını (üst çubuğun altından aşağı) ---
	# 1.4.8: skorun altındaki "Temiz seri" ve "Hedef" satırlarının yeri ayrılır, bildirim üstlerine binmez
	if not NetworkManager.is_multiplayer_match:
		bar_bottom = maxf(bar_bottom, score_label.position.y + maxf(SCORE_BOX_H, score_label.size.y) + SCORE_CHIPS_H)
	var stack_right: float = right_x
	if _ghost_strip != null and _ghost_strip.visible:
		stack_right = right_x - GHOST_STRIP_W - GameConfig.SP_XS
	var stack_w: float = minf(STACK_MAX_W, stack_right - left_x)
	_notice_stack.custom_minimum_size = Vector2(stack_w, 0.0)
	_notice_stack.size = Vector2(stack_w, 0.0)
	_notice_stack.position = Vector2(left_x + (stack_right - left_x - stack_w) * 0.5, bar_bottom + GameConfig.SP_S)

	# --- Alt şerit ---
	var bottom_pad: float = maxf(STRIP_BOTTOM_MIN, float(ins["bottom"]) + 4.0)
	var strip_h: float = GameConfig.COUNTER_STRIP_HEIGHT
	_counter_strip.size = Vector2(vs.x, strip_h)
	_counter_strip.position = Vector2(0.0, vs.y - strip_h - bottom_pad)

	# Çapraz dizilim: YETENEK köşede büyük, KÜÇÜL onun iç-üst çaprazında küçük (solakta aynalı)
	var bsc: float = clampf(AudioManager.button_scale, 0.8, 1.3)
	var ab: float = GameConfig.ABILITY_MAIN_SIZE * bsc
	var ab2: float = GameConfig.ABILITY_SECOND_SIZE * bsc
	ability_button.call("set_button_size", ab)
	_ability2_btn.call("set_button_size", ab2)
	var diag: float = (ab * 0.5 + ab2 * 0.5 + GameConfig.ABILITY_DIAG_GAP) * 0.7071
	var abil_w: float = ab * 0.5 + diag + ab2 * 0.5
	var tray_nat: Vector2 = _tray_natural_size()
	var free_w: float = (right_x - left_x) - abil_w - STRIP_MID_GAP
	var tsc: float = clampf(free_w / tray_nat.x, TRAY_MIN_SCALE, maxf(1.0, bsc))
	_powerup_tray.size = tray_nat
	_powerup_tray.scale = Vector2(tsc, tsc)
	var tray_w: float = tray_nat.x * tsc
	var tray_y: float = strip_h - tray_nat.y * tsc - 2.0
	var ab_y: float = strip_h - ab - 2.0
	var c1_y: float = ab_y + ab * 0.5
	var c2_y: float = c1_y - diag
	if AudioManager.left_handed:
		ability_button.position = Vector2(left_x, ab_y)
		_ability2_btn.position = Vector2(left_x + ab * 0.5 + diag - ab2 * 0.5, c2_y - ab2 * 0.5)
		_powerup_tray.position = Vector2(right_x - tray_w, tray_y)
	else:
		_powerup_tray.position = Vector2(left_x, tray_y)
		ability_button.position = Vector2(right_x - ab, ab_y)
		_ability2_btn.position = Vector2(right_x - ab * 0.5 - diag - ab2 * 0.5, c2_y - ab2 * 0.5)

	var top_btn_y: float = minf(ab_y, c2_y - ab2 * 0.5)
	var strip_top: float = _counter_strip.position.y + minf(0.0, top_btn_y)
	_vc_anchor["strip_top"] = strip_top
	_layout_voice_ui()
	_immune_badge.reset_size()
	_immune_badge.position = Vector2(_counter_strip.position.x + _powerup_tray.position.x, _counter_strip.position.y + tray_y - _immune_badge.size.y - GameConfig.SP_XS)
	seed_label.size = Vector2(260.0, 26.0)
	seed_label.position = Vector2((vs.x - 260.0) * 0.5, strip_top - 30.0)

	# --- Diğer katmanlar ---
	_stink_overlay.size = Vector2(vs.x, vs.y * 0.5)
	_aunt_panel.position.y = vs.y * 0.28
	if not _aunt_panel.visible:
		_aunt_panel.position.x = vs.x
	var ghost_top: float = _notice_stack.position.y + 60.0
	_ghost_strip.position = Vector2(right_x - GHOST_STRIP_W, ghost_top)
	_ghost_strip.size = Vector2(GHOST_STRIP_W, maxf(200.0, strip_top - GameConfig.SP_L - ghost_top))
	_ghost_rail.size = Vector2(GHOST_RAIL_W, _ghost_strip.size.y)
	_ghost_rail.position = Vector2((GHOST_STRIP_W - GHOST_RAIL_W) * 0.5, 0.0)
	_place_ghost_knob()

	if _target_panel.visible:
		_layout_target_picker()
	if _skill_summary_card != null and is_instance_valid(_skill_summary_card):
		_layout_skill_card()
	if death_panel.visible:
		_layout_death_panel(angry_char_rect.custom_minimum_size.x)
		_fit_death_portrait.call_deferred()
	_layout_center_panel(_winner_host, winner_panel, WINNER_PANEL_MAX_W)


func _tray_natural_size() -> Vector2:
	var n: float = float(GameConfig.POWERUP_SLOTS)
	return Vector2(TRAY_PAD * 2.0 + SLOT_SIZE * n + SLOT_GAP * (n - 1.0), SLOT_SIZE + TRAY_PAD * 2.0)


## Güvenli alanın içinde kalan kullanılabilir dikdörtgen.
func _safe_rect() -> Rect2:
	var vs: Vector2 = ComicUiHelper.visible_size(score_label)
	var ins: Dictionary = ComicUiHelper.safe_insets(score_label)
	var gut: float = GameConfig.SCREEN_GUTTER
	var pos: Vector2 = Vector2(float(ins["left"]) + gut, float(ins["top"]) + gut)
	var end: Vector2 = Vector2(vs.x - float(ins["right"]) - gut, vs.y - float(ins["bottom"]) - gut)
	return Rect2(pos, end - pos)


## Paneli tam ekran, güvenli alana uyan bir orta kapsayıcıya taşır (kendi ölçer, ortalar).
func _make_center_host(panel: Control, z: int) -> MarginContainer:
	var host: MarginContainer = MarginContainer.new()
	host.name = "%sHost" % panel.name
	host.set_anchors_preset(Control.PRESET_FULL_RECT)
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.z_index = z
	add_child(host)
	move_child(host, panel.get_index())
	var cc: CenterContainer = CenterContainer.new()
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(cc)
	panel.reparent(cc, false)
	return host


## Orta kapsayıcının kenar boşluklarını güvenli alana, panel genişliğini ekrana uydurur.
func _layout_center_panel(host: MarginContainer, panel: Control, max_w: float) -> void:
	if host == null or not is_instance_valid(panel):
		return
	var ins: Dictionary = ComicUiHelper.safe_insets(score_label)
	var gut: float = GameConfig.SCREEN_GUTTER
	host.add_theme_constant_override("margin_top", int(float(ins["top"]) + gut))
	host.add_theme_constant_override("margin_bottom", int(float(ins["bottom"]) + gut))
	host.add_theme_constant_override("margin_left", int(float(ins["left"]) + gut))
	host.add_theme_constant_override("margin_right", int(float(ins["right"]) + gut))
	var sr: Rect2 = _safe_rect()
	panel.custom_minimum_size = Vector2(minf(max_w, sr.size.x), 0.0)


func _layout_death_panel(portrait: float) -> void:
	angry_char_rect.custom_minimum_size = Vector2(portrait, portrait)
	angry_char_rect.pivot_offset = Vector2(portrait, portrait) * 0.5
	_layout_center_panel(_death_host, death_panel, DEATH_PANEL_MAX_W)


## Panel güvenli alana sığmıyorsa portreyi aradaki fark kadar küçültür.
func _fit_death_portrait() -> void:
	var sr: Rect2 = _safe_rect()
	var h: float = death_panel.get_combined_minimum_size().y
	var cur: float = angry_char_rect.custom_minimum_size.x
	var want: float = cur
	if h > sr.size.y:
		want = maxf(DEATH_PORTRAIT_MIN, cur - (h - sr.size.y))
	elif cur < DEATH_PORTRAIT_MAX:
		want = minf(DEATH_PORTRAIT_MAX, cur + (sr.size.y - h))
	if absf(want - cur) >= 1.0:
		_layout_death_panel(want)


## _quest_progress_text ile aynı görevin doluluk oranı (0..1); gösterilecek görev yoksa -1.
func _quest_progress_ratio() -> float:
	var best_ratio: float = -1.0
	for q: Dictionary in Monetization.get_daily_quests():
		if bool(q.get("claimed", false)):
			continue
		var goal: int = maxi(int(q.get("goal", 1)), 1)
		var ratio: float = float(int(q.get("progress", 0))) / float(goal)
		if ratio >= 1.0:
			return 1.0
		best_ratio = maxf(best_ratio, ratio)
	return best_ratio


## Günlük görev satırı: önce alınmamış ödül, yoksa en yakın tamamlanmamış görev.
func _quest_progress_text() -> String:
	var quests: Array[Dictionary] = Monetization.get_daily_quests()
	var best_q: Dictionary = {}
	var best_ratio: float = -1.0
	for q: Dictionary in quests:
		if bool(q.get("claimed", false)):
			continue
		var goal: int = maxi(int(q.get("goal", 1)), 1)
		var prog: int = int(q.get("progress", 0))
		if prog >= goal:
			return tr("Görev tamamlandı! Menüde ödülünü al.")
		var ratio: float = float(prog) / float(goal)
		if ratio > best_ratio:
			best_ratio = ratio
			best_q = q
	if best_q.is_empty():
		return ""
	return tr("Görev: %s  %d/%d") % [tr(str(best_q.get("title", ""))), int(best_q.get("progress", 0)), int(best_q.get("goal", 1))]


# ---------------------------------------------------------------------------
# Güçlendirme tepsisi
# ---------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if death_panel.visible or winner_panel.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.keycode == KEY_1:
			_on_powerup_slot_clicked(0)
		elif key_ev.keycode == KEY_2:
			_on_powerup_slot_clicked(1)
		elif key_ev.keycode == KEY_3:
			_on_powerup_slot_clicked(2)


func _on_tray_gui_input(ev: InputEvent) -> void:
	var mb: InputEventMouseButton = ev as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var n: int = _slot_buttons.size()
	if n == 0:
		return
	var idx: int = clampi(int(floor((mb.position.x - TRAY_PAD + SLOT_GAP * 0.5) / (SLOT_SIZE + SLOT_GAP))), 0, n - 1)
	_powerup_tray.accept_event()
	_on_powerup_slot_clicked(idx)


func _on_powerup_slot_clicked(slot_idx: int) -> void:
	if _tray_cooldown > 0.0 or slot_idx < 0 or slot_idx >= _tray_items.size():
		return
	var btn: Button = _slot_buttons[slot_idx]
	btn.pivot_offset = btn.size * 0.5
	btn.scale = Vector2(0.88, 0.88)
	var tw: Tween = create_tween()
	tw.tween_property(btn, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	powerup_slot_pressed.emit(slot_idx)


## Tepsiye yeni güçlendirme ekler (3 doluysa en soldakini kaydırarak atar).
func add_powerup(item_id: String) -> void:
	if _tray_items.size() >= GameConfig.POWERUP_SLOTS:
		_tray_items.remove_at(0)
	_tray_items.append(item_id)
	_refresh_tray_visuals()
	var target_idx: int = _tray_items.size() - 1
	var btn: Button = _slot_buttons[target_idx]
	btn.pivot_offset = btn.size * 0.5
	btn.scale = Vector2(1.18, 1.18)
	var tw: Tween = create_tween()
	tw.tween_property(btn, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var tsc: float = _powerup_tray.scale.x
	_equip_toast.visible = true
	_equip_toast.modulate.a = 1.0
	var start_y: float = _powerup_tray.position.y - 34.0
	_equip_toast.position = Vector2(_powerup_tray.position.x + btn.position.x * tsc, start_y)
	var t_tw: Tween = create_tween()
	t_tw.tween_property(_equip_toast, "position:y", start_y - 24.0, 0.6)
	t_tw.parallel().tween_property(_equip_toast, "modulate:a", 0.0, 0.6)


func get_powerup_at(slot_idx: int) -> String:
	if slot_idx < 0 or slot_idx >= _tray_items.size():
		return ""
	return _tray_items[slot_idx]


func consume_powerup_at(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _tray_items.size():
		return
	_tray_items.remove_at(slot_idx)
	_tray_cooldown = GameConfig.POWERUP_GLOBAL_COOLDOWN
	_refresh_tray_visuals()
	_refresh_tray_cooldown_visuals()


func trigger_leftmost_powerup() -> void:
	_on_powerup_slot_clicked(0)


func _slot_style(bg: Color, border: Color, border_w: int, shadow: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(SLOT_RADIUS)
	if shadow:
		sb.shadow_color = Color(0.14, 0.09, 0.05, 0.35)
		sb.shadow_size = 1
		sb.shadow_offset = Vector2(0.0, 3.0)
	return sb


func _refresh_tray_visuals() -> void:
	for i: int in range(_slot_buttons.size()):
		var btn: Button = _slot_buttons[i]
		for child: Node in btn.get_children():
			if child != _slot_cd_overlays[i]:
				child.queue_free()
		btn.text = ""
		var filled: bool = i < _tray_items.size()
		if filled:
			var item_id: String = _tray_items[i]
			var def: Dictionary = GameConfig.get_item_def(item_id)
			var tint: Color = def.get("color", GameConfig.COLOR_PEACH) as Color
			var bg: Color = GameConfig.COLOR_CREAM.lerp(tint, 0.22)
			btn.add_theme_stylebox_override("normal", _slot_style(bg, GameConfig.COLOR_INK, 3, true))
			btn.add_theme_stylebox_override("hover", _slot_style(bg.lightened(0.06), GameConfig.COLOR_INK, 3, true))
			btn.add_theme_stylebox_override("pressed", _slot_style(bg.darkened(0.08), GameConfig.COLOR_INK, 3, false))
			btn.add_theme_stylebox_override("hover_pressed", _slot_style(bg.darkened(0.08), GameConfig.COLOR_INK, 3, false))

			# Faz 10.1: pastel tabak üstünde gerçek ikon görseli (harf yok)
			var plate_px: float = SLOT_ICON_SIZE + 6.0
			var plate: TextureRect = TextureRect.new()
			plate.name = "Icon"
			plate.texture = IconFactory.plate_texture(int(plate_px))
			plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			plate.size = Vector2(plate_px, plate_px)
			plate.position = Vector2((SLOT_SIZE - plate_px) * 0.5, 5.0)
			plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
			btn.add_child(plate)

			var icon_rect: TextureRect = TextureRect.new()
			icon_rect.texture = IconFactory.item_icon(item_id)
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_rect.size = Vector2(plate_px - 12.0, plate_px - 12.0)
			icon_rect.position = Vector2(6.0, 6.0)
			icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			plate.add_child(icon_rect)

			if bool(def.get("is_signature", false)):
				# İmza ödülü: tabağın kenarında hafif altın parıltı
				var glow: Panel = Panel.new()
				glow.size = Vector2(plate_px + 4.0, plate_px + 4.0)
				glow.position = Vector2(-2.0, -2.0)
				glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var glow_sb: StyleBoxFlat = StyleBoxFlat.new()
				glow_sb.bg_color = Color(0, 0, 0, 0)
				glow_sb.border_color = GameConfig.COLOR_GOLD
				glow_sb.set_border_width_all(3)
				glow_sb.set_corner_radius_all(int(plate_px * 0.5) + 2)
				glow.add_theme_stylebox_override("panel", glow_sb)
				plate.add_child(glow)
				plate.move_child(glow, 0)

			var name_lbl: Label = Label.new()
			name_lbl.text = str(def.get("short_name", item_id))
			name_lbl.position = Vector2(-4.0, SLOT_SIZE - 32.0)
			name_lbl.size = Vector2(SLOT_SIZE + 8.0, 26.0)
			name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			name_lbl.add_theme_font_override("font", AssetHelper.get_ui_font())
			name_lbl.add_theme_font_size_override("font_size", GameConfig.FS_TINY)
			name_lbl.add_theme_color_override("font_color", GameConfig.COLOR_INK)
			name_lbl.add_theme_color_override("font_outline_color", GameConfig.COLOR_CREAM)
			name_lbl.add_theme_constant_override("outline_size", 4)
			btn.add_child(name_lbl)

			# Sol üstte numara rozeti
			var num_lbl: Label = Label.new()
			num_lbl.text = "%d" % (i + 1)
			num_lbl.position = Vector2(-7.0, -7.0)
			num_lbl.size = Vector2(SLOT_NUM_SIZE, SLOT_NUM_SIZE)
			num_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			num_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			num_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			num_lbl.z_index = 3
			var num_sb: StyleBoxFlat = StyleBoxFlat.new()
			num_sb.bg_color = GameConfig.COLOR_INK
			num_sb.border_color = GameConfig.COLOR_CREAM
			num_sb.set_border_width_all(2)
			num_sb.set_corner_radius_all(int(SLOT_NUM_SIZE * 0.5))
			num_lbl.add_theme_stylebox_override("normal", num_sb)
			num_lbl.add_theme_font_override("font", AssetHelper.get_title_font())
			num_lbl.add_theme_font_size_override("font_size", GameConfig.FS_TINY)
			num_lbl.add_theme_color_override("font_color", GameConfig.COLOR_CREAM)
			btn.add_child(num_lbl)
		else:
			var empty_bg: Color = Color(0.965, 0.937, 0.894, 0.22)
			var empty_border: Color = Color(0.965, 0.937, 0.894, 0.55)
			for st: String in ["normal", "hover", "pressed", "hover_pressed"]:
				btn.add_theme_stylebox_override(st, _slot_style(empty_bg, empty_border, 2, false))
			var ghost_num: Label = Label.new()
			ghost_num.text = "%d" % (i + 1)
			ghost_num.set_anchors_preset(Control.PRESET_FULL_RECT)
			ghost_num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ghost_num.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ghost_num.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ghost_num.add_theme_font_override("font", AssetHelper.get_title_font())
			ghost_num.add_theme_font_size_override("font_size", GameConfig.FS_H2)
			ghost_num.add_theme_color_override("font_color", Color(0.965, 0.937, 0.894, 0.6))
			btn.add_child(ghost_num)


func _refresh_tray_cooldown_visuals() -> void:
	for i: int in range(_slot_cd_overlays.size()):
		var ov: Panel = _slot_cd_overlays[i]
		ov.visible = _tray_cooldown > 0.0 and i < _tray_items.size()


## Sol üst seviye rozetini ve ilerleme çubuğunu günceller.
func set_level_progress(level_num: int, passed_pairs: int) -> void:
	_level_badge.text = tr("Aşama %d") % level_num
	var cur_cfg: Dictionary = GameConfig.get_level_config(level_num)
	var next_cfg: Dictionary = GameConfig.get_level_config(level_num + 1)
	var start_p: int = int(cur_cfg["start_pairs"])
	var end_p: int = int(next_cfg["start_pairs"])
	var span: int = maxi(end_p - start_p, 1)
	_level_ratio = clampf(float(passed_pairs - start_p) / float(span), 0.0, 1.0)
	_level_bar.queue_redraw()


## Seviye atlama şeridini bildirim yığınında gösterir ve kenar parlaması oynatır.
func show_level_up_banner(level_num: int, level_name: String) -> void:
	_level_banner_title.text = tr("AŞAMA %d: %s!") % [level_num, tr(level_name).to_upper()]
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	var sub_idx: int = rng.randi_range(0, GameConfig.LEVEL_SUBTITLES.size() - 1)
	_level_banner_sub.text = tr(GameConfig.LEVEL_SUBTITLES[sub_idx])
	_level_banner.visible = true
	_level_banner.modulate.a = 0.0

	# Kısa ve yarı saydam: oyun akarken böceği ve engelleri uzun süre örtmesin
	var tw: Tween = create_tween()
	tw.tween_property(_level_banner, "modulate:a", GameConfig.LEVEL_BANNER_ALPHA, HUD_ANIM_SEC)
	tw.tween_interval(GameConfig.LEVEL_BANNER_SEC)
	tw.tween_property(_level_banner, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func() -> void:
		_level_banner.visible = false
	)

	_edge_glow.color.a = 0.28
	var g_tw: Tween = create_tween()
	g_tw.tween_property(_edge_glow, "color:a", 0.0, 0.3)
	AudioManager.play_sfx("res://assets/sounds/seviye.ogg")


## Faz 14: maç sırasında kişisel rekor geçildi. Skor altında kısa "YENİ REKOR!" etiketi,
## kenarda altın parıltı; skor maç boyunca altın renkte kalır. Böceği ve engelleri örtmez.
func show_record_flash() -> void:
	score_label.add_theme_color_override("font_color", GameConfig.COLOR_GOLD)
	var lbl: Label = Label.new()
	lbl.name = "RecordFlash"
	lbl.text = "YENİ REKOR!"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", AssetHelper.get_title_font())
	lbl.add_theme_font_size_override("font_size", GameConfig.FS_H2)
	lbl.add_theme_color_override("font_color", GameConfig.COLOR_GOLD)
	lbl.add_theme_color_override("font_outline_color", GameConfig.COLOR_INK)
	lbl.add_theme_constant_override("outline_size", 10)
	add_child(lbl)
	var w: float = maxf(lbl.get_combined_minimum_size().x, 220.0)
	lbl.size = Vector2(w, lbl.get_combined_minimum_size().y)
	lbl.position = Vector2(score_label.position.x + (score_label.size.x - w) * 0.5, score_label.position.y + score_label.size.y - 4.0)
	lbl.pivot_offset = lbl.size * 0.5
	lbl.scale = Vector2(0.4, 0.4)
	var tw: Tween = create_tween()
	tw.tween_property(lbl, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.1)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.3)
	tw.tween_callback(lbl.queue_free)
	score_label.pivot_offset = score_label.size * 0.5
	score_label.scale = Vector2(1.5, 1.5)
	var s_tw: Tween = create_tween()
	s_tw.tween_property(score_label, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_edge_glow.color = Color(1.0, 0.85, 0.35, 0.3)
	var g_tw: Tween = create_tween()
	g_tw.tween_property(_edge_glow, "color:a", 0.0, 0.45)


## Normal'in anahtarı eski kayıtlarla aynı kalır.
func _best_score_key() -> String:
	if match_difficulty == GameConfig.DIFFICULTY_NORMAL:
		return "best_score"
	return "best_score_" + match_difficulty


## Normal dışında rekor satırına " (Zor)" gibi ek.
func _difficulty_tag() -> String:
	if match_difficulty == GameConfig.DIFFICULTY_NORMAL:
		return ""
	return " (%s)" % tr(str(GameConfig.get_difficulty(match_difficulty)["name"]))


## Yeni sıralama rekoru gönderilirken çağrılır; satır yeri baştan ayrılır, yanıt gelince yazı değişir.
func begin_board_note() -> void:
	_board_note = tr("Sıralamaya gönderiliyor...")
	if not Siralama.rank_confirmed.is_connected(_on_board_rank):
		Siralama.rank_confirmed.connect(_on_board_rank)
		Siralama.submit_waiting.connect(_on_board_waiting)


## Yeni koşu başlarken: önceki koşunun notu görünmesin.
func clear_board_note() -> void:
	_board_note = ""
	_record_base = ""


func _on_board_rank(_score: int, rank: int, old_rank: int) -> void:
	_board_note = tr("Sıralamadaki yerin: %s") % BoardRules.rank_text(rank)
	if old_rank > rank and old_rank <= BoardRules.RANK_COUNT_LIMIT:
		_board_note += "  " + tr("(%d sıra yükseldin)") % (old_rank - rank)
	_apply_board_note()


func _on_board_waiting(_score: int) -> void:
	_board_note = tr("Rekorun bağlantı gelince gönderilecek.")
	_apply_board_note()


func _apply_board_note() -> void:
	if _record_label == null or _record_base.is_empty():
		return
	_record_label.text = _record_base if _board_note.is_empty() else _record_base + "\n" + _board_note


func _load_best_score() -> int:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(GameConfig.SETTINGS_PATH) != OK:
		return 0
	return int(cfg.get_value("records", _best_score_key(), 0))


func _save_best_score(val: int) -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(GameConfig.SETTINGS_PATH)
	cfg.set_value("records", _best_score_key(), val)
	SafeSave.save(cfg, GameConfig.SETTINGS_PATH)


# ---------------------------------------------------------------------------
# Çok oyunculu: laf, olay akışı, sataşma, teyze, hayalet terlik
# ---------------------------------------------------------------------------

func _toggle_chat_popup() -> void:
	if _chat_cooldown > 0.0:
		return
	_chat_popup.visible = not _chat_popup.visible


## Olay akışına kısa süreli bir satır ekler (en fazla 3 satır, sonra solar).
func push_event_feed(text: String) -> void:
	if _event_feed_vbox == null or text.is_empty():
		return
	while _event_feed_vbox.get_child_count() >= EVENT_FEED_MAX:
		var oldest: Node = _event_feed_vbox.get_child(0)
		_event_feed_vbox.remove_child(oldest)
		oldest.queue_free()
	var lbl: Label = Label.new()
	lbl.text = GameConfig.censor(tr(text))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lbl.add_theme_font_override("font", AssetHelper.get_ui_font())
	lbl.add_theme_font_size_override("font_size", GameConfig.FS_TINY)
	lbl.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	lbl.add_theme_stylebox_override("normal", _hud_panel_style(12, 10, 3))
	_event_feed_vbox.add_child(lbl)
	# Tween etikete bağlı: satır sınırı yüzünden erken silinirse tween de onunla biter
	# (Hud'a bağlı lambda silinmiş etiketi yakalayıp "Lambda capture was freed" hatası veriyordu)
	var tw: Tween = lbl.create_tween()
	tw.tween_interval(EVENT_FEED_LIFE)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.3)
	tw.tween_callback(lbl.queue_free)


## Sataşma güçlendirmesi seçilince rakip hedef butonlarını açar (süre dolunca lideri seçer).
func open_taunt_target_picker(slot_idx: int) -> void:
	if _target_box == null:
		return
	for ch: Node in _target_box.get_children():
		ch.queue_free()
	var my_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 1
	var font: Font = AssetHelper.get_ui_font()
	var has_any: bool = false
	for pid_v: Variant in NetworkManager.players.keys():
		var pid: int = int(pid_v)
		if pid == my_id:
			continue
		var pdata: Dictionary = NetworkManager.players[pid] as Dictionary
		if not bool(pdata.get("is_alive", false)):
			continue
		has_any = true
		var immune: bool = NetworkManager.is_player_immune(pid)
		var btn: Button = Button.new()
		btn.text = GameConfig.shown_name(str(pdata.get("name", "Böcek")))
		btn.disabled = immune
		btn.custom_minimum_size = Vector2(120.0, 56.0)
		ComicUiHelper.style_bitten_button(btn, GameConfig.COLOR_DEAD_GRAY if immune else GameConfig.COLOR_PEACH, font, GameConfig.FS_BODY, 650)
		var cap_pid: int = pid
		btn.pressed.connect(func() -> void:
			_close_target_picker()
			taunt_target_chosen.emit(slot_idx, cap_pid)
		)
		_target_box.add_child(btn)
	if not has_any:
		return
	_pending_taunt_slot = slot_idx
	_pending_taunt_timer = GameConfig.TAUNT_TARGET_TIMEOUT
	_target_panel.visible = true
	_layout_target_picker()
	_layout_target_picker.call_deferred()


func _layout_target_picker() -> void:
	var sr: Rect2 = _safe_rect()
	var w: float = minf(TARGET_PANEL_MAX_W, sr.size.x)
	_target_panel.custom_minimum_size = Vector2(w, 0.0)
	_target_panel.size = Vector2(w, 0.0)
	_target_panel.reset_size()
	var strip_top: float = _counter_strip.position.y + minf(0.0, ability_button.position.y)
	_target_panel.position = Vector2(sr.position.x + (sr.size.x - w) * 0.5, strip_top - _target_panel.size.y - GameConfig.SP_M)


func _close_target_picker() -> void:
	_pending_taunt_slot = -1
	if _target_panel != null:
		_target_panel.visible = false


func _pick_leader_opponent() -> int:
	var my_id: int = multiplayer.get_unique_id() if multiplayer.multiplayer_peer != null else 1
	var best_id: int = 0
	var best_score: int = -1
	for pid_v: Variant in NetworkManager.players.keys():
		var pid: int = int(pid_v)
		if pid == my_id:
			continue
		var pdata: Dictionary = NetworkManager.players[pid] as Dictionary
		if not bool(pdata.get("is_alive", false)):
			continue
		var sc: int = int(pdata.get("score", 0))
		if sc > best_score:
			best_score = sc
			best_id = pid
	return best_id


## Faz 11.7: maç içi oyuncu kartları (Sustur / Bildir).
## Faz 13A: GameWorld'ün sesli sohbet düğümünü bağlar (eklenti yoksa hiçbir şey görünmez).
func attach_voice_chat(vc: VoiceChat) -> void:
	_vc = vc
	_vc_mic = VoiceChatUi.MicIcon.new(vc, GameConfig.VOICE_HUD_ICON)
	_vc_mic.z_index = 90
	add_child(_vc_mic)
	_vc_ptt = VoiceChatUi.PttButton.new(vc, Vector2(GameConfig.VOICE_HUD_PTT_SMALL, GameConfig.VOICE_HUD_PTT_SMALL), false)
	_vc_ptt.z_index = 90
	add_child(_vc_ptt)
	vc.state_changed.connect(_layout_voice_ui)
	_layout_voice_ui()


## Mikrofon ikonu "Laf At" butonunun sağında (üst çubuğun altı, sol üst); Bas-Konuş onun yanında,
## izlerken / sıralamada büyük olarak sol alt köşede (alt şeridin üstünde).
func _layout_voice_ui() -> void:
	if _vc == null or _vc_mic == null or not _vc_anchor.has("strip_top"):
		return
	var talk: bool = _vc.room_active() and _vc.local_mode() == GameConfig.VOICE_MODE_TALK
	_vc_mic.visible = talk
	_vc_ptt.visible = talk and _vc.is_ptt_mode() and not _vc.self_muted
	var left_x: float = float(_vc_anchor["left_x"])
	var row_y: float = float(_vc_anchor["row_y"])
	var icon: float = GameConfig.VOICE_HUD_ICON
	var x: float = left_x + (CHAT_BTN_SIZE.x + GameConfig.SP_XS if _chat_btn.visible else 0.0)
	_vc_mic.size = Vector2(icon, icon)
	_vc_mic.position = Vector2(x, row_y + (CHAT_BTN_SIZE.y - icon) * 0.5)
	if _vc_big:
		var big: float = GameConfig.VOICE_HUD_PTT_BIG
		_vc_ptt.size = Vector2(big, big)
		_vc_ptt.position = Vector2(left_x, float(_vc_anchor["strip_top"]) - big - GameConfig.SP_M)
	else:
		var small: float = GameConfig.VOICE_HUD_PTT_SMALL
		_vc_ptt.size = Vector2(small, small)
		_vc_ptt.position = Vector2(x + icon + GameConfig.SP_XS, row_y + (CHAT_BTN_SIZE.y - small) * 0.5)


func open_players_modal() -> void:
	if get_node_or_null("ModalPlayers") != null:
		return
	PlayerSafetyUi.open_players_modal(self)


## Kurbanın ekranında sataşma uyarısı gösterir (bildirim yığınında).
func show_taunt_warning(sender_name: String, item_name: String) -> void:
	_taunt_warn_label.text = tr("%s SANA %s ATTI!") % [sender_name.to_upper(), tr(item_name).to_upper()]
	_taunt_warn_label.visible = true
	_taunt_warn_label.modulate.a = 1.0
	AudioManager.play_sfx("res://assets/sounds/satasma_geldi.ogg")
	var tw: Tween = create_tween()
	tw.tween_interval(GameConfig.TAUNT_WARN_DELAY + 0.4)
	tw.tween_property(_taunt_warn_label, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func() -> void:
		_taunt_warn_label.visible = false
	)


func activate_taunt_immunity() -> void:
	_immune_remaining = GameConfig.TAUNT_IMMUNITY_SEC


func show_dirty_sock_cloud(top_half: bool) -> void:
	var vs: Vector2 = ComicUiHelper.visible_size(score_label)
	_stink_overlay.size = Vector2(vs.x, vs.y * 0.5)
	_stink_overlay.position.y = 0.0 if top_half else vs.y * 0.5
	_stink_overlay.visible = true
	_stink_overlay.modulate.a = 1.0
	var tw: Tween = create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(_stink_overlay, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func() -> void:
		_stink_overlay.visible = false
	)


func show_aunt_popup() -> void:
	var vs: Vector2 = ComicUiHelper.visible_size(score_label)
	var ins: Dictionary = ComicUiHelper.safe_insets(score_label)
	var shown_x: float = vs.x - float(ins["right"]) - AUNT_PANEL_SIZE.x - GameConfig.SCREEN_GUTTER
	_aunt_panel.visible = true
	_aunt_panel.position = Vector2(vs.x, vs.y * 0.28)
	AudioManager.play_sfx("res://assets/sounds/teyze_ayyy.ogg")
	var tw: Tween = create_tween()
	tw.tween_property(_aunt_panel, "position:x", shown_x, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.1)
	tw.tween_property(_aunt_panel, "position:x", vs.x, 0.2)
	tw.tween_callback(func() -> void:
		_aunt_panel.visible = false
	)


func _on_ghost_strip_input(event: InputEvent) -> void:
	# Dokunmatikte fare taklidi de gelebilir: bırakmada yalnızca ilk olay atar (_ghost_dragging söner)
	var local_y: float = -1.0
	var is_press: bool = false
	var is_release: bool = false
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		local_y = (event as InputEventMouseButton).position.y
		is_press = event.pressed
		is_release = not event.pressed
	elif event is InputEventScreenTouch:
		local_y = (event as InputEventScreenTouch).position.y
		is_press = event.pressed
		is_release = not event.pressed
	elif event is InputEventMouseMotion and _ghost_dragging:
		local_y = (event as InputEventMouseMotion).position.y
	elif event is InputEventScreenDrag and _ghost_dragging:
		local_y = (event as InputEventScreenDrag).position.y
	if local_y < 0.0 and not is_release:
		return
	if is_press:
		_ghost_dragging = true
	if _ghost_dragging and local_y >= 0.0:
		_set_ghost_knob_y(local_y)
	if is_release and _ghost_dragging:
		_ghost_dragging = false
		_ghost_aim.visible = false
		if _ghost_cd_remaining <= 0.0:
			_ghost_cd_remaining = GameConfig.GHOST_SLIPPER_COOLDOWN
			_ghost_label.text = "Bekle
%ds" % ceili(_ghost_cd_remaining)
			ghost_slipper_requested.emit(_ghost_strip.position.y + _ghost_knob.position.y + GHOST_KNOB_SIZE * 0.5)


## Düğmeyi raydaki dokunma yüksekliğine taşır (merkezi parmakta) ve nişan çizgisini gösterir.
func _set_ghost_knob_y(local_y: float) -> void:
	var span: float = maxf(_ghost_strip.size.y - GHOST_KNOB_SIZE, 1.0)
	_ghost_knob_ratio = clampf((local_y - GHOST_KNOB_SIZE * 0.5) / span, 0.0, 1.0)
	_place_ghost_knob()
	_ghost_aim.visible = _ghost_dragging


func _place_ghost_knob() -> void:
	if _ghost_knob == null:
		return
	var span: float = maxf(_ghost_strip.size.y - GHOST_KNOB_SIZE, 0.0)
	_ghost_knob.position = Vector2((GHOST_STRIP_W - GHOST_KNOB_SIZE) * 0.5, span * _ghost_knob_ratio)
	var cy: float = _ghost_strip.position.y + _ghost_knob.position.y + GHOST_KNOB_SIZE * 0.5
	_ghost_aim.size = Vector2(maxf(_ghost_strip.position.x, 0.0), GHOST_AIM_H)
	_ghost_aim.position = Vector2(0.0, cy - GHOST_AIM_H * 0.5)


## Maç sonu ödül kartlarını WinnerPanel içinde gösterir.
func show_awards_summary(awards: Array) -> void:
	if _awards_label == null or awards.is_empty():
		return
	var lines: Array[String] = []
	for a: Variant in awards:
		var d: Dictionary = a as Dictionary
		lines.append("%s: %s" % [tr(str(d.get("title", ""))), str(d.get("name", ""))])
	_awards_label.text = "\n".join(lines)
	_awards_label.visible = true
	AudioManager.play_sfx("res://assets/sounds/odul.ogg")


# ---------------------------------------------------------------------------
# Duraklatma, yetenek özeti, ipucu, efektler
# ---------------------------------------------------------------------------

## Dışarıdan (arka plana alınma / Geri tuşu) duraklatma menüsünü açar.
func open_pause_menu() -> void:
	if _pause_btn == null or not _pause_btn.visible:
		return
	_open_pause_menu()


func _open_pause_menu() -> void:
	if death_panel.visible or _pause_overlay != null:
		return
	_cancel_resume_countdown()
	get_tree().paused = true
	# Maç başı yetenek kartı duraklatma panelinin altından taşmasın (oyun durduğu için animasyonsuz)
	if _skill_summary_card != null and is_instance_valid(_skill_summary_card):
		_skill_summary_card.queue_free()
		_skill_summary_card = null
	var font: Font = AssetHelper.get_ui_font()
	var modal: Dictionary = ComicUiHelper.build_modal(self, "DURAKLATILDI", GameConfig.COLOR_CREAM, 0.0, false)
	_pause_overlay = modal["root"] as Control
	_pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	var body: VBoxContainer = modal["body"] as VBoxContainer
	var footer: VBoxContainer = modal["footer"] as VBoxContainer

	var sub: Label = Label.new()
	sub.text = "Terlik de bekliyor, acele etme."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(sub, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN)
	body.add_child(sub)

	var resume_btn: Button = Button.new()
	resume_btn.text = "Devam Et"
	resume_btn.custom_minimum_size = Vector2(0.0, 72.0)
	ComicUiHelper.style_bitten_button(resume_btn, GameConfig.COLOR_GREEN_GO, AssetHelper.get_title_font(), GameConfig.FS_BUTTON + 2, 611)
	resume_btn.pressed.connect(_close_pause_menu)
	footer.add_child(resume_btn)

	var sk_btn: Button = Button.new()
	sk_btn.text = "Yetenekler"
	sk_btn.custom_minimum_size = Vector2(0.0, 60.0)
	ComicUiHelper.style_bitten_button(sk_btn, GameConfig.COLOR_BTN_SECONDARY, font, GameConfig.FS_BUTTON, 612)
	sk_btn.pressed.connect(func() -> void:
		var sm: SkillsModal = SkillsModal.new()
		sm.process_mode = Node.PROCESS_MODE_ALWAYS
		_pause_overlay.add_child(sm)
		sm.open_for(NetworkManager.selected_char_id, false)
	)
	footer.add_child(sk_btn)

	# Hızlı ses aç/kapa (Ayarlar'a gitmeden)
	var snd_btn: Button = Button.new()
	snd_btn.name = "PauseSoundButton"
	snd_btn.custom_minimum_size = Vector2(0.0, 60.0)
	var snd_refresh: Callable = func() -> void:
		snd_btn.text = tr("Ses: %s") % (tr("Kapalı") if AudioManager.is_muted else tr("Açık"))
		ComicUiHelper.style_bitten_button(snd_btn, Color("#E6DACB") if AudioManager.is_muted else GameConfig.COLOR_SAGE, font, GameConfig.FS_BUTTON, 614)
	snd_refresh.call()
	snd_btn.pressed.connect(func() -> void:
		AudioManager.set_muted(not AudioManager.is_muted)
		snd_refresh.call()
	)
	footer.add_child(snd_btn)

	var m_btn: Button = Button.new()
	m_btn.text = "Ana Menü"
	m_btn.custom_minimum_size = Vector2(0.0, 60.0)
	ComicUiHelper.style_bitten_button(m_btn, GameConfig.COLOR_CREAM.darkened(0.04), font, GameConfig.FS_BUTTON, 613)
	m_btn.pressed.connect(func() -> void:
		get_tree().paused = false
		menu_requested.emit()
	)
	footer.add_child(m_btn)


func _close_pause_menu() -> void:
	if _pause_overlay != null and is_instance_valid(_pause_overlay):
		_pause_overlay.queue_free()
	_pause_overlay = null
	if get_tree().paused:
		_run_resume_countdown()


## "Devam Et" sonrası ağaç duraklı kalır, 3-2-1 sayılır, sonra oyun sürer.
## Sayım sırasında yeniden duraklatılırsa (buton, Geri tuşu, arka plan) sayım iptal olur.
func _run_resume_countdown() -> void:
	_resume_seq += 1
	var seq: int = _resume_seq
	_resuming = true
	_resume_prev_text = countdown_label.text
	_resume_prev_visible = countdown_label.visible
	for n: int in range(GameConfig.RESUME_COUNTDOWN_FROM, 0, -1):
		show_countdown(str(n))
		await get_tree().create_timer(GameConfig.RESUME_COUNTDOWN_STEP_SEC, true).timeout
		if seq != _resume_seq or not is_inside_tree():
			return
	_resuming = false
	_restore_countdown_label()
	get_tree().paused = false


func _cancel_resume_countdown() -> void:
	if not _resuming:
		return
	_resuming = false
	_resume_seq += 1
	_restore_countdown_label()


## Maç başı geri sayımının ortasında duraklatıldıysa onun yazısını geri koyar.
func _restore_countdown_label() -> void:
	countdown_label.text = _resume_prev_text
	countdown_label.visible = _resume_prev_visible
	countdown_label.scale = Vector2.ONE


## Dokunmatik cihazda kontrol şemasına göre, masaüstünde klavyeye göre yetenek ipucu.
func _skill_key_hint(slot: String) -> String:
	if slot == "pasif":
		return tr("Pasif")
	var is_touch: bool = DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	if not is_touch:
		return tr("E / Sağ") if slot == "aktif1" else tr("Q / Küçül")
	if AudioManager.control_scheme == "buttons":
		return tr("Yetenek butonu") if slot == "aktif1" else tr("Küçül butonu")
	return tr("Yukarı kaydır") if slot == "aktif1" else tr("Aşağı kaydır")


## Maç başı geri sayım sırasında yetenek özet kartı gösterir.
func show_match_skill_summary(char_id: String) -> void:
	hide_match_skill_summary()
	var cdata: Dictionary = CharacterData.get_character(char_id)
	_skill_summary_card = PanelContainer.new()
	_skill_summary_card.name = "SkillSummary"
	_skill_summary_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ComicUiHelper.style_bitten_panel(_skill_summary_card, GameConfig.COLOR_CREAM, 620, GameConfig.SP_M)
	add_child(_skill_summary_card)

	var v: VBoxContainer = VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", GameConfig.SP_XS)
	_skill_summary_card.add_child(v)

	var hdr: Label = Label.new()
	hdr.text = tr("%s: Yeteneklerin") % tr(str(cdata["display_name"]))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(hdr, GameConfig.FS_BODY, GameConfig.COLOR_WARN_RED, true)
	v.add_child(hdr)

	var skills: Array = cdata.get("skills", []) as Array
	for sk_v: Variant in skills:
		var sk: Dictionary = sk_v as Dictionary
		var sl: String = str(sk.get("slot", "pasif"))
		var row: VBoxContainer = VBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 0)
		v.add_child(row)
		var name_lbl: Label = Label.new()
		name_lbl.text = "%s  ·  %s" % [tr(str(sk.get("name", ""))), _skill_key_hint(sl)]
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ComicUiHelper.style_label(name_lbl, GameConfig.FS_SMALL, GameConfig.COLOR_INK, true)
		row.add_child(name_lbl)
		var desc_lbl: Label = Label.new()
		desc_lbl.text = str(sk.get("desc", ""))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ComicUiHelper.style_label(desc_lbl, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN)
		row.add_child(desc_lbl)

	_skill_summary_card.modulate.a = 0.0
	_layout_skill_card()
	_layout_skill_card.call_deferred()
	var tw: Tween = create_tween()
	tw.tween_property(_skill_summary_card, "modulate:a", 1.0, HUD_ANIM_SEC)


func _layout_skill_card() -> void:
	if _skill_summary_card == null or not is_instance_valid(_skill_summary_card):
		return
	var sr: Rect2 = _safe_rect()
	var w: float = minf(SKILL_CARD_MAX_W, sr.size.x)
	_skill_summary_card.custom_minimum_size = Vector2(w, 0.0)
	_skill_summary_card.size = Vector2(w, 0.0)
	_skill_summary_card.reset_size()
	var h: float = _skill_summary_card.size.y
	var strip_top: float = _counter_strip.position.y + minf(0.0, ability_button.position.y)
	# Geri sayımın altına, alt şeridin üstüne
	var y: float = sr.get_center().y + 110.0
	y = minf(y, strip_top - h - GameConfig.SP_M)
	y = maxf(y, _notice_stack.position.y)
	_skill_summary_card.position = Vector2(sr.position.x + (sr.size.x - w) * 0.5, y)


func hide_match_skill_summary() -> void:
	if _skill_summary_card != null and is_instance_valid(_skill_summary_card):
		var card: PanelContainer = _skill_summary_card
		_skill_summary_card = null
		var tw: Tween = card.create_tween()
		tw.tween_property(card, "modulate:a", 0.0, 0.25)
		tw.parallel().tween_property(card, "position:y", card.position.y + 60.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(card.queue_free)


## Cihaz başına bir kez gösterilen 2 sn'lik ipucu.
## Dirilince siyah-beyaz ölüm efektini hemen kaldırır.
func cancel_bw_death_effect() -> void:
	if _bw_tween != null and _bw_tween.is_valid():
		_bw_tween.kill()
	if _bw_rect != null:
		_bw_rect.visible = false


## Dirilme teklifi: kırıntıyla, reklamla ya da vazgeç. Süre dolarsa vazgeçilmiş sayılır.
func show_revive_offer(cost: int, can_afford: bool, ad_available: bool) -> void:
	_close_revive_offer()
	var font: Font = AssetHelper.get_ui_font()
	var modal: Dictionary = ComicUiHelper.build_modal(self, "DİRİLMEK İSTER MİSİN?", GameConfig.COLOR_CREAM, 0.0, false)
	_revive_overlay = modal["root"] as Control
	_revive_overlay.name = "ModalRevive"
	var body: VBoxContainer = modal["body"] as VBoxContainer
	var footer: VBoxContainer = modal["footer"] as VBoxContainer

	var sub: Label = Label.new()
	sub.text = "Terlik seni yakaladı ama mutfak bitmedi. Kaldığın yerden devam et."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(sub, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN)
	body.add_child(sub)
	var timer_lbl: Label = Label.new()
	timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ComicUiHelper.style_label(timer_lbl, GameConfig.FS_H2, GameConfig.COLOR_DARK_TEXT, true)
	body.add_child(timer_lbl)

	var k_btn: Button = Button.new()
	k_btn.name = "ReviveKirinti"
	if cost <= 0:
		k_btn.text = tr("Bedava Diril (günde 1 hak)")
	else:
		k_btn.text = GameConfig.crumbs_text("Diril · %d Kırıntı", cost) if can_afford else (tr("Kırıntın yetmiyor (%d / %d)") % [Monetization.kirinti, cost])
	k_btn.disabled = not can_afford
	k_btn.custom_minimum_size = Vector2(0.0, 68.0)
	ComicUiHelper.style_bitten_button(k_btn, GameConfig.COLOR_GOLD if can_afford else GameConfig.COLOR_CREAM.darkened(0.08), AssetHelper.get_title_font(), GameConfig.FS_BUTTON, 621)
	k_btn.pressed.connect(_answer_revive.bind("kirinti"))
	footer.add_child(k_btn)
	if ad_available:
		var a_btn: Button = Button.new()
		a_btn.name = "ReviveAd"
		a_btn.text = "Reklam İzle, Diril"
		a_btn.custom_minimum_size = Vector2(0.0, 60.0)
		ComicUiHelper.style_bitten_button(a_btn, GameConfig.COLOR_GREEN_GO, font, GameConfig.FS_BUTTON, 622)
		a_btn.pressed.connect(_answer_revive.bind("reklam"))
		footer.add_child(a_btn)
	var n_btn: Button = Button.new()
	n_btn.name = "ReviveNo"
	n_btn.text = "Hayır, Bitir"
	n_btn.custom_minimum_size = Vector2(0.0, 56.0)
	ComicUiHelper.style_bitten_button(n_btn, GameConfig.COLOR_CREAM.darkened(0.04), font, GameConfig.FS_BUTTON, 623)
	n_btn.pressed.connect(_answer_revive.bind(""))
	footer.add_child(n_btn)

	# Geri sayım: süre dolunca vazgeçilmiş sayılır
	var overlay: Control = _revive_overlay
	var left: int = int(ceilf(GameConfig.REVIVE_OFFER_SEC))
	while left > 0:
		if not is_instance_valid(overlay) or overlay != _revive_overlay:
			return
		timer_lbl.text = str(left)
		await get_tree().create_timer(1.0).timeout
		left -= 1
	if is_instance_valid(overlay) and overlay == _revive_overlay:
		_answer_revive("")


func _answer_revive(choice: String) -> void:
	if _revive_overlay == null:
		return
	_close_revive_offer()
	revive_chosen.emit(choice)


func _close_revive_offer() -> void:
	if _revive_overlay != null and is_instance_valid(_revive_overlay):
		ComicUiHelper.close_modal(_revive_overlay)
	_revive_overlay = null


## Dirildikten sonra: ağaç durur, 3-2-1, sonra oyun sürer (duraklatma geri sayımıyla aynı).
func start_revive_countdown() -> void:
	get_tree().paused = true
	_run_resume_countdown()


## Kısa bilgi şeridi (ipucu bandını kullanır, "görüldü" kaydı tutmaz).
func show_toast(text: String) -> void:
	if _tip_banner == null:
		return
	var lbl: Label = _tip_banner.get_node_or_null("TipLabel") as Label
	if lbl != null:
		lbl.text = GameConfig.censor(tr(text))
	_tip_banner.visible = true
	_tip_banner.modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.tween_property(_tip_banner, "modulate:a", 1.0, HUD_ANIM_SEC)
	tw.tween_interval(2.0)
	tw.tween_property(_tip_banner, "modulate:a", 0.0, 0.3)


func show_first_time_tip(tip_key: String, text: String) -> void:
	if _tip_banner == null or AudioManager.has_seen_tip(tip_key):
		return
	AudioManager.mark_tip_seen(tip_key)
	var lbl: Label = _tip_banner.get_node_or_null("TipLabel") as Label
	if lbl != null:
		lbl.text = GameConfig.censor(tr(text))
	_tip_banner.visible = true
	_tip_banner.modulate.a = 0.0
	var tw: Tween = create_tween()
	tw.tween_property(_tip_banner, "modulate:a", 1.0, HUD_ANIM_SEC)
	tw.tween_interval(2.0)
	tw.tween_property(_tip_banner, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_tip_banner):
			_tip_banner.visible = false
	)


## Yerel ölümde 2.5 sn siyah-beyaz efekt (dünya akmaya devam eder).
func play_bw_death_effect() -> void:
	if _bw_rect == null:
		return
	_bw_rect.visible = true
	var mat: ShaderMaterial = _bw_rect.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("mix_amt", 1.0)
	var tw: Tween = create_tween()
	_bw_tween = tw
	tw.tween_interval(2.0)
	if mat != null:
		tw.tween_method(func(v: float) -> void:
			mat.set_shader_parameter("mix_amt", v)
		, 1.0, 0.0, 0.5)
	tw.tween_callback(func() -> void:
		if is_instance_valid(_bw_rect):
			_bw_rect.visible = false
	)


func show_swipe_arrow(from_pos: Vector2, to_pos: Vector2) -> void:
	var arrow: Line2D = Line2D.new()
	arrow.width = 7.0
	arrow.default_color = HUD_TIP_BG
	arrow.add_point(from_pos)
	arrow.add_point(to_pos)
	add_child(arrow)
	var tw: Tween = arrow.create_tween()
	tw.tween_property(arrow, "modulate:a", 0.0, 0.28)
	tw.tween_callback(arrow.queue_free)


# ---------------------------------------------------------------------------
# Maç sonu: zafer turu ve sıralama
# ---------------------------------------------------------------------------

## Zafer turu bandı ve kazanan için "Bitir" butonu (bildirim yığınında).
func show_victory_lap_banner(is_winner: bool, winner_name: String) -> void:
	if _victory_banner != null and is_instance_valid(_victory_banner):
		_victory_banner.queue_free()
	_victory_banner = PanelContainer.new()
	_victory_banner.name = "VictoryBanner"
	_victory_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ComicUiHelper.style_bitten_panel(_victory_banner, HUD_TIP_BG, 630, GameConfig.SP_S)
	_notice_stack.add_child(_victory_banner)
	_notice_stack.move_child(_victory_banner, spectator_label.get_index() + 1)

	var lbl: Label = Label.new()
	if is_winner:
		lbl.text = "KAZANDIN! Zafer turu: bakalım daha ne kadar gidebilirsin"
	else:
		lbl.text = tr("%s kazandı! Zafer turu izleniyor...") % winner_name
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(lbl, GameConfig.FS_BODY, GameConfig.COLOR_INK, true)
	_victory_banner.add_child(lbl)

	if _finish_lap_btn != null and is_instance_valid(_finish_lap_btn):
		_finish_lap_btn.queue_free()
		_finish_lap_btn = null
	if is_winner:
		_finish_lap_btn = Button.new()
		_finish_lap_btn.text = "Bitir"
		_finish_lap_btn.custom_minimum_size = Vector2(200.0, 60.0)
		_finish_lap_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ComicUiHelper.style_bitten_button(_finish_lap_btn, GameConfig.COLOR_BTN_CLOSE, AssetHelper.get_ui_font(), GameConfig.FS_BUTTON, 631)
		_finish_lap_btn.pressed.connect(func() -> void:
			finish_victory_lap_requested.emit()
		)
		_notice_stack.add_child(_finish_lap_btn)
		_notice_stack.move_child(_finish_lap_btn, _victory_banner.get_index() + 1)


## "MAHALLE SONUÇLARI" sıralama ekranını sondan başa animasyonla açar.
func show_results_ranking(results: Array, local_pid: int, _is_host: bool) -> void:
	spectator_label.visible = false
	ability_button.visible = false
	if _ability2_btn != null:
		_ability2_btn.visible = false
	_counter_strip.visible = false
	_close_target_picker()
	if _ghost_strip != null:
		_ghost_strip.visible = false
		_ghost_aim.visible = false
		_ghost_dragging = false
	if _victory_banner != null and is_instance_valid(_victory_banner):
		_victory_banner.queue_free()
	if _finish_lap_btn != null and is_instance_valid(_finish_lap_btn):
		_finish_lap_btn.queue_free()
	if _results_panel != null and is_instance_valid(_results_panel):
		_results_panel.queue_free()

	var font: Font = AssetHelper.get_ui_font()
	var modal: Dictionary = ComicUiHelper.build_modal(self, "MAHALLE SONUÇLARI", GameConfig.COLOR_CREAM, 0.0, false)
	_results_panel = modal["root"] as Control
	_results_panel.z_index = 80
	var title_lbl: Label = modal["title"] as Label
	title_lbl.add_theme_color_override("font_color", GameConfig.COLOR_WARN_RED)
	var rows_v: VBoxContainer = modal["body"] as VBoxContainer
	var footer: VBoxContainer = modal["footer"] as VBoxContainer

	# Faz 10.3: yerel oyuncunun önden portresi (1. gururlu, 2. küs, diğerleri sinirli)
	var my_row: Dictionary = {}
	for r_v: Variant in results:
		var rd: Dictionary = r_v as Dictionary
		if int(rd.get("peer_id", -1)) == local_pid:
			my_row = rd
	var portrait_box: CenterContainer = CenterContainer.new()
	portrait_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows_v.add_child(portrait_box)
	var rank_portrait: CharacterPortrait = PORTRAIT_SCENE.instantiate() as CharacterPortrait
	rank_portrait.custom_minimum_size = Vector2(RESULTS_PORTRAIT_SIZE, RESULTS_PORTRAIT_SIZE)
	portrait_box.add_child(rank_portrait)
	var my_cid: String = str(my_row.get("char_id", NetworkManager.selected_char_id))
	var my_rank: int = int(my_row.get("rank", 3))
	var my_expr: String = CharacterPortrait.EXPR_ANGRY
	var my_line: String = CharacterData.get_random_lose_line(my_cid)
	if my_rank == 1:
		my_expr = CharacterPortrait.EXPR_PROUD
		my_line = CharacterData.get_random_win_line(my_cid)
	elif my_rank == 2:
		my_expr = CharacterPortrait.EXPR_SULK
		my_line = "Az kalmıştı…"
	rank_portrait.setup(my_cid, my_expr)
	CharacterData.apply_skin(rank_portrait, Monetization.equipped_skin(my_cid))
	rank_portrait.pop_in()
	rank_portrait.say(my_line, 2.4)
	_rematch_portrait = rank_portrait
	_rematch_pressed = false

	# Yer tutucu boş satırlar oluşturup sondan başa doğru doldur
	var row_slots: Array[Control] = []
	for _i: int in range(results.size()):
		var slot_box: Control = Control.new()
		slot_box.custom_minimum_size = Vector2(0.0, RESULTS_ROW_H)
		slot_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rows_v.add_child(slot_box)
		row_slots.append(slot_box)

	# Faz 11.2: herkeste büyük RÖVANŞ! butonu + sayaç
	_rematch_label = Label.new()
	_rematch_label.name = "RematchLabel"
	_rematch_label.text = tr("Rövanş: 0 / %d") % results.size()
	_rematch_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rematch_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(_rematch_label, GameConfig.FS_BODY, GameConfig.COLOR_INK, true)
	footer.add_child(_rematch_label)

	_rematch_btn = Button.new()
	_rematch_btn.name = "RematchButton"
	_rematch_btn.text = "RÖVANŞ!"
	_rematch_btn.custom_minimum_size = Vector2(0.0, 76.0)
	ComicUiHelper.style_bitten_button(_rematch_btn, GameConfig.COLOR_GREEN_GO, AssetHelper.get_title_font(), GameConfig.FS_H2, 646)
	_rematch_btn.pressed.connect(_on_rematch_pressed)
	_connect_button_tween(_rematch_btn)
	footer.add_child(_rematch_btn)

	_rematch_force_btn = Button.new()
	_rematch_force_btn.name = "RematchForceButton"
	_rematch_force_btn.text = "Kabul edenlerle başlat"
	_rematch_force_btn.custom_minimum_size = Vector2(0.0, 60.0)
	_rematch_force_btn.visible = false
	ComicUiHelper.style_bitten_button(_rematch_force_btn, GameConfig.COLOR_GOLD, font, GameConfig.FS_BODY, 647)
	_rematch_force_btn.pressed.connect(func() -> void:
		_rematch_force_btn.disabled = true
		rematch_force_requested.emit()
	)
	footer.add_child(_rematch_force_btn)

	var footer_h: HBoxContainer = HBoxContainer.new()
	footer_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer_h.add_theme_constant_override("separation", GameConfig.SP_S)
	footer.add_child(footer_h)

	var share_btn: Button = Button.new()
	share_btn.text = "Paylaş"
	share_btn.custom_minimum_size = Vector2(130.0, 60.0)
	ComicUiHelper.style_bitten_button(share_btn, GameConfig.COLOR_BTN_SECONDARY, font, GameConfig.FS_BODY, 643)
	share_btn.pressed.connect(func() -> void:
		var my_scare: int = int(my_row.get("score", 0))
		var txt: String = tr(GameConfig.SHARE_TEXT_KING).replace("{n}", str(my_scare)).replace("{link}", Platform.share_url())
		share_portrait_card(my_cid, my_expr, my_line, tr("%d. oldum · %d kişiyi korkuttum") % [my_rank, my_scare], txt, share_btn)
	)
	footer_h.add_child(share_btn)
	if has_death_card():
		footer_h.add_child(_make_death_card_button(font))

	rank_portrait.one_more_requested.connect(func() -> void:
		if _rematch_btn != null and is_instance_valid(_rematch_btn) and not _rematch_btn.disabled:
			_pulse_button(_rematch_btn)
	)

	var lob_btn: Button = Button.new()
	lob_btn.text = "Lobiye Dön"
	lob_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lob_btn.custom_minimum_size = Vector2(0.0, 60.0)
	ComicUiHelper.style_bitten_button(lob_btn, GameConfig.COLOR_BTN_CLOSE, font, GameConfig.FS_BODY, 642)
	lob_btn.pressed.connect(func() -> void:
		return_lobby_requested.emit()
	)
	footer_h.add_child(lob_btn)

	# Sondan başa doğru 0.4 sn arayla kayarak gelsin
	for idx: int in range(results.size() - 1, -1, -1):
		var row_data: Dictionary = results[idx] as Dictionary
		var row_card: PanelContainer = _build_result_row(row_data, local_pid, font)
		row_slots[idx].add_child(row_card)
		row_card.anchor_left = 0.0
		row_card.anchor_right = 1.0
		row_card.offset_left = 0.0
		row_card.offset_right = 0.0
		row_card.offset_top = 60.0
		row_card.offset_bottom = 60.0 + RESULTS_ROW_H - 6.0
		row_card.modulate.a = 0.0
		var delay: float = float(results.size() - 1 - idx) * 0.4
		var rtw: Tween = create_tween()
		rtw.tween_interval(delay)
		# position yerine kenar payları: sağdan sola pencerede position yatayı sağ kenardan ölçüp kaydırıyordu
		rtw.tween_property(row_card, "offset_top", 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		rtw.parallel().tween_property(row_card, "offset_bottom", RESULTS_ROW_H - 6.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		rtw.parallel().tween_property(row_card, "modulate:a", 1.0, 0.22)
		if idx == 0:
			rtw.tween_callback(func() -> void:
				var w_cid: String = str(row_data.get("char_id", "klasik"))
				# Faz 11.7: kazananın "Zafer" sesi varsa (ve çalınabiliyorsa) o çalar
				if not NetworkManager.play_custom_voice_for(int(row_data.get("peer_id", 0)), "zafer"):
					AudioManager.play_win_sfx(w_cid)
			)



## Faz 11.2: RÖVANŞ! basıldı: portre ciddileşir, "Bi daha!" der; buton bekleme durumuna geçer.
func _on_rematch_pressed() -> void:
	if _rematch_pressed:
		return
	_rematch_pressed = true
	if _rematch_btn != null and is_instance_valid(_rematch_btn):
		_rematch_btn.disabled = true
		_rematch_btn.text = "Bi daha!"
	if _rematch_portrait != null and is_instance_valid(_rematch_portrait):
		_rematch_portrait.set_expression(CharacterPortrait.EXPR_SERIOUS)
		_rematch_portrait.say("Bi daha!", 2.0)
	rematch_requested.emit()


## Rövanş sayacını ve oda sahibi seçeneklerini günceller.
func update_rematch(accepted: Array, total: int, state: int, seconds_left: float, local_pid: int, is_owner: bool) -> void:
	if _rematch_label == null or not is_instance_valid(_rematch_label):
		return
	var txt: String = tr("Rövanş: %d / %d") % [accepted.size(), total]
	if state == GameConfig.REMATCH_STATE_STARTING:
		txt += tr("  ·  Yeni maç başlıyor!")
		if _rematch_btn != null and is_instance_valid(_rematch_btn):
			_rematch_btn.disabled = true
	elif state == GameConfig.REMATCH_STATE_TIMEOUT:
		txt += tr("  ·  Herkes gelmedi")
	elif seconds_left > 0.0:
		txt += tr("  ·  %d sn") % ceili(seconds_left)
	_rematch_label.text = txt
	if accepted.has(local_pid) and not _rematch_pressed and _rematch_btn != null and is_instance_valid(_rematch_btn):
		_rematch_pressed = true
		_rematch_btn.disabled = true
		_rematch_btn.text = "Bi daha!"
	if _rematch_force_btn != null and is_instance_valid(_rematch_force_btn):
		_rematch_force_btn.visible = is_owner and state == GameConfig.REMATCH_STATE_TIMEOUT


func _build_result_row(row: Dictionary, local_pid: int, font: Font) -> PanelContainer:
	var rank: int = int(row.get("rank", 1))
	var pid: int = int(row.get("peer_id", 0))
	var p_name: String = GameConfig.shown_name(str(row.get("name", "Böcek")))
	var row_is_bot: bool = bool(row.get("is_bot", false))
	if row_is_bot:
		p_name += tr(" · BOT")
	if bool(row.get("left", false)):
		p_name += tr(" (kaçtı)")
	var cid: String = str(row.get("char_id", "klasik"))
	var cdata: Dictionary = CharacterData.get_character(cid)
	var disp_t: float = float(row.get("display_time", 0.0))
	var mins: int = int(disp_t) / 60
	var secs: int = int(disp_t) % 60
	var scares: int = int(row.get("score", 0))
	var pts: int = int(row.get("points", 0))
	var badges: Array = row.get("badges", []) as Array

	var card: PanelContainer = PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color("#FBF6EC") if pid != local_pid else Color("#EAF2E2")
	if row_is_bot:
		sb.bg_color = Color("#ECE8E2")
	sb.border_color = GameConfig.COLOR_WARN_RED if pid == local_pid else GameConfig.COLOR_INK
	sb.set_border_width_all(4 if pid == local_pid else 2)
	sb.set_corner_radius_all(16)
	sb.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", sb)

	var h: HBoxContainer = HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 10)
	card.add_child(h)

	var rank_col: Color = GameConfig.COLOR_DARK_TEXT
	if rank == 1:
		rank_col = Color("#C8930F")
	elif rank == 2:
		rank_col = Color("#7D8790")
	elif rank == 3:
		rank_col = Color("#B87333")

	var rank_lbl: Label = Label.new()
	rank_lbl.text = "%d." % rank
	rank_lbl.custom_minimum_size = Vector2(44.0, 0.0)
	rank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rank_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ComicUiHelper.style_label(rank_lbl, GameConfig.FS_H2, rank_col, true)
	h.add_child(rank_lbl)

	var icon_r: TextureRect = TextureRect.new()
	icon_r.custom_minimum_size = Vector2(60.0, 60.0)
	icon_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_r.texture = AssetHelper.texture(str(cdata["sprite_path"]), str(cdata["fallback_kind"]), GameConfig.PLAYER_SPRITE_SIZE)
	h.add_child(icon_r)

	var info_v: VBoxContainer = VBoxContainer.new()
	info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_v.alignment = BoxContainer.ALIGNMENT_CENTER
	info_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_v.add_theme_constant_override("separation", 0)
	h.add_child(info_v)

	var name_lbl: Label = Label.new()
	name_lbl.text = tr("%s  (+%d Puan)") % [p_name, pts]
	name_lbl.clip_text = true
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.add_theme_font_override("font", AssetHelper.get_title_font())
	name_lbl.add_theme_font_size_override("font_size", GameConfig.FS_SMALL)
	name_lbl.add_theme_color_override("font_color", GameConfig.COLOR_INK)
	info_v.add_child(name_lbl)

	var stats_lbl: Label = Label.new()
	stats_lbl.text = tr("Süre: %02d:%02d  ·  Ödü Kopan: %d") % [mins, secs, scares]
	# Faz 12.1: gerçek oyuncunun kimliği; dokununca profil kartı (altında "Arkadaş Ekle")
	var row_uid: String = "" if row_is_bot else str(row.get("uid", ""))
	if not row_uid.is_empty():
		stats_lbl.text += "  ·  %s" % GameConfig.format_account_id(row_uid)
		if pid != local_pid:
			card.mouse_filter = Control.MOUSE_FILTER_STOP
			var raw_name: String = str(row.get("name", "Böcek"))
			card.gui_input.connect(func(ev: InputEvent) -> void:
				if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
					FriendsUi.open_profile(self, row_uid, raw_name, cid)
			)
	stats_lbl.clip_text = true
	stats_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	stats_lbl.add_theme_font_override("font", font)
	stats_lbl.add_theme_font_size_override("font_size", GameConfig.FS_TINY)
	stats_lbl.add_theme_color_override("font_color", GameConfig.COLOR_BROWN)
	info_v.add_child(stats_lbl)

	if not badges.is_empty():
		var b_lbl: Label = Label.new()
		b_lbl.text = ", ".join(badges)
		b_lbl.clip_text = true
		b_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b_lbl.add_theme_font_override("font", font)
		b_lbl.add_theme_font_size_override("font_size", GameConfig.FS_TINY)
		b_lbl.add_theme_color_override("font_color", Color("#9E4B3A"))
		info_v.add_child(b_lbl)

	return card


func share_current_screen(share_text: String, btn: Button = null) -> void:
	var img: Image = get_viewport().get_texture().get_image()
	if img != null:
		img.save_png("user://paylas.png")
	if not ShareHelper.share_image("user://paylas.png", share_text):
		DisplayServer.clipboard_set(share_text)
		if btn != null:
			btn.text = "Panoya kopyalandı"


# ---------------------------------------------------------------------------
# Küçük stil yardımcıları
# ---------------------------------------------------------------------------

## Yarı saydam krem HUD zemini (ince mürekkep kontur).
func _hud_panel_style(radius: int, pad_x: int, pad_y: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = HUD_PANEL_BG
	sb.border_color = Color(0.141, 0.086, 0.055, 0.85)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


## Etiket arkası için yuvarlak hap zemini.
func _pill_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2 if border.a > 0.0 else 0)
	sb.set_corner_radius_all(18)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 4
	sb.content_margin_bottom = 6
	return sb


func _connect_button_tween(btn: Button) -> void:
	btn.button_down.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2(GameConfig.BUTTON_PRESS_SCALE, GameConfig.BUTTON_PRESS_SCALE), GameConfig.BUTTON_PRESS_DURATION)
	)
	btn.button_up.connect(func() -> void:
		btn.pivot_offset = btn.size * 0.5
		var tw: Tween = create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, GameConfig.BUTTON_PRESS_DURATION)
	)

# ---------------------------------------------------------------- Faz 10.3 yardımcıları

## Butonu dikkat çekmek için büyütüp nabız gibi attırır.
func _pulse_button(btn: Button) -> void:
	if btn == null or not is_instance_valid(btn) or not btn.visible:
		return
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()
	btn.pivot_offset = btn.size * 0.5
	_pulse_tween = create_tween().set_loops(6)
	_pulse_tween.tween_property(btn, "scale", Vector2(1.12, 1.12), 0.22).set_trans(Tween.TRANS_SINE)
	_pulse_tween.tween_property(btn, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_SINE)


## 1.4.6: Günün Mutfağı madalya kıl payı (ölüm paneli açılmadan önce GameWorld çağırır).
func set_near_miss_line(text: String) -> void:
	_near_miss_line = text


## 1.4.5: bu koşunun parkur kodu (elenme kartında "Kodu gönder" ile paylaşılır).
func set_challenge_code(code: String, final_score: int) -> void:
	_challenge_code = code
	_challenge_score = final_score
	if _challenge_btn != null and is_instance_valid(_challenge_btn):
		_challenge_btn.visible = not code.is_empty()


## Meydan okuma mesajı: skor, kod, mağaza adı ve bağlantı.
func challenge_share_text() -> String:
	# 1.4.6: kod ilk satırda (görsel iletilip açıklama düşse de okunsun), altında iki mağaza adresi
	return "%s · %s\n%s\n%s" % [_challenge_code, tr("%d puan. Terlik beni burada yakaladı. Sıra sende!") % _challenge_score,
		tr("%s → Meydan Oku → Kodu yaz") % L10n.store_title(Platform.is_ios()), Platform.both_store_lines()]


func _send_challenge_code() -> void:
	if _challenge_code.is_empty():
		return
	Monetization.quest_event("challenge_share")
	var txt: String = challenge_share_text()
	if not ShareHelper.share_text(txt):
		DisplayServer.clipboard_set(txt)
		show_toast(tr("Kod kopyalandı: %s") % _challenge_code)


func _ensure_challenge_button(vbox: Node, font: Font) -> void:
	if _challenge_btn != null and is_instance_valid(_challenge_btn):
		_challenge_btn.visible = not _challenge_code.is_empty() and not NetworkManager.is_multiplayer_match
		return
	_challenge_btn = Button.new()
	_challenge_btn.name = "ChallengeSend"
	_challenge_btn.text = "Kodu gönder: arkadaşına meydan oku"
	_challenge_btn.custom_minimum_size = Vector2(0.0, GameConfig.TOUCH_MIN_SIZE)
	ComicUiHelper.style_bitten_button(_challenge_btn, GameConfig.COLOR_BTN_SECONDARY, font, GameConfig.FS_SMALL, 733)
	_challenge_btn.clip_text = true
	_challenge_btn.pressed.connect(_send_challenge_code)
	vbox.add_child(_challenge_btn)
	vbox.move_child(_challenge_btn, menu_button.get_parent().get_index() + 1 if menu_button.get_parent() != vbox else menu_button.get_index())
	_connect_button_tween(_challenge_btn)
	_challenge_btn.visible = not _challenge_code.is_empty() and not NetworkManager.is_multiplayer_match


func _ensure_death_share_button() -> void:
	if _death_share_btn != null and is_instance_valid(_death_share_btn):
		if _death_card_btn != null and is_instance_valid(_death_card_btn):
			_death_card_btn.visible = has_death_card()
		_ensure_challenge_button(_death_share_btn.get_parent().get_parent(), AssetHelper.get_ui_font())
		return
	var font: Font = AssetHelper.get_ui_font()
	_death_share_btn = Button.new()
	_death_share_btn.text = "Paylaş"
	_death_share_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_death_share_btn.custom_minimum_size = Vector2(0.0, GameConfig.TOUCH_MIN_SIZE)
	ComicUiHelper.style_bitten_button(_death_share_btn, GameConfig.COLOR_BTN_SECONDARY, font, GameConfig.FS_BUTTON, 644)
	_death_share_btn.pressed.connect(func() -> void:
		var txt: String = tr(GameConfig.SHARE_TEXT_SOLO).replace("{skor}", str(_death_score)).replace("{link}", Platform.share_url())
		share_portrait_card(_death_char_id, CharacterPortrait.EXPR_ANGRY, _death_line, tr("%d kişiyi sandalyeye çıkardım") % _death_score, txt, _death_share_btn)
	)
	var vbox: Node = menu_button.get_parent()
	# Faz 11.3: Paylaş + Ölüm Karesi yan yana
	var share_row: HBoxContainer = HBoxContainer.new()
	share_row.name = "ShareRow"
	share_row.add_theme_constant_override("separation", GameConfig.SP_S)
	L10n.follow_locale_direction(share_row)
	vbox.add_child(share_row)
	vbox.move_child(share_row, menu_button.get_index())
	share_row.add_child(_death_share_btn)
	_connect_button_tween(_death_share_btn)
	# Ana Menü Paylaş'ın yanına (ikincil satır); Ölüm Karesi Aynı Parkur'un yanına
	menu_button.reparent(share_row, false)
	menu_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_death_card_btn = _make_death_card_button(font)
	var second: Node = vbox.get_node_or_null("SecondaryRow")
	(second if second != null else share_row).add_child(_death_card_btn)
	_death_card_btn.visible = has_death_card()
	_ensure_challenge_button(vbox, font)


## Çok oyunculu elenme anında köşede kısa süre küçük sinirli portre gösterir (izlemeyi engellemez).
func show_mini_portrait(char_id: String) -> void:
	var vis: Rect2 = get_viewport().get_visible_rect()
	var side: float = vis.size.x * 0.4
	var mini: CharacterPortrait = PORTRAIT_SCENE.instantiate() as CharacterPortrait
	mini.interactive = false
	mini.size = Vector2(side, side)
	mini.position = Vector2(12.0, vis.size.y - side - GameConfig.COUNTER_STRIP_HEIGHT - 20.0)
	mini.z_index = 70
	add_child(mini)
	mini.setup(char_id, CharacterPortrait.EXPR_ANGRY)
	mini.pop_in()
	var tw: Tween = create_tween()
	tw.tween_interval(1.5)
	tw.tween_property(mini, "modulate:a", 0.0, 0.3)
	tw.tween_callback(mini.queue_free)


## Faz 10.3: Sinirli büyük yüz + replik balonu + skor ile 1080x1350 dikey paylaşım kartı üretip paylaşır.
func share_portrait_card(char_id: String, expression: String, line: String, stat_text: String, share_text: String, btn: Button = null) -> void:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(1080, 1350)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)

	var font: Font = AssetHelper.get_ui_font()
	var bg: ColorRect = ColorRect.new()
	bg.color = GameConfig.COLOR_CREAM
	bg.size = Vector2(1080.0, 1350.0)
	vp.add_child(bg)
	var dots: Control = Control.new()
	dots.size = bg.size
	dots.draw.connect(func() -> void:
		for yy: int in range(0, 1350, 36):
			for xx: int in range(0, 1080, 36):
				var off: float = 18.0 if (yy / 36) % 2 == 1 else 0.0
				dots.draw_circle(Vector2(float(xx) + off, float(yy)), 3.0, Color(0.95, 0.79, 0.66, 0.45))
	)
	vp.add_child(dots)

	# Faz 13B: menü ve açılışla aynı logo (Ç üstünde böcek)
	var logo: GameLogo = GameLogo.create(false, false)
	logo.position = Vector2(140.0, 30.0)
	logo.size = Vector2(800.0, 220.0)
	vp.add_child(logo)

	var portrait: CharacterPortrait = PORTRAIT_SCENE.instantiate() as CharacterPortrait
	portrait.interactive = false
	portrait.size = Vector2(660.0, 660.0)
	portrait.position = Vector2(210.0, 470.0)
	vp.add_child(portrait)
	portrait.setup(char_id, expression)

	# Replik balonu (kartta sabit konumlu; portrenin kendi balonu kullanılmaz)
	var bubble: PanelContainer = PanelContainer.new()
	var b_sb: StyleBoxFlat = StyleBoxFlat.new()
	b_sb.bg_color = Color(1.0, 1.0, 0.98)
	b_sb.border_color = GameConfig.COLOR_DARK_TEXT
	b_sb.set_border_width_all(5)
	b_sb.set_corner_radius_all(32)
	b_sb.set_content_margin_all(26)
	bubble.add_theme_stylebox_override("panel", b_sb)
	bubble.position = Vector2(110.0, 270.0)
	bubble.custom_minimum_size = Vector2(860.0, 0.0)
	var b_lbl: Label = Label.new()
	b_lbl.text = GameConfig.censor(tr(line))
	b_lbl.custom_minimum_size = Vector2(800.0, 0.0)
	b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b_lbl.add_theme_font_override("font", font)
	b_lbl.add_theme_font_size_override("font_size", 46)
	b_lbl.add_theme_color_override("font_color", GameConfig.COLOR_DARK_TEXT)
	bubble.add_child(b_lbl)
	vp.add_child(bubble)
	var tail: Polygon2D = Polygon2D.new()
	tail.polygon = PackedVector2Array([Vector2(500.0, 0.0), Vector2(580.0, 0.0), Vector2(520.0, 60.0)])
	tail.color = GameConfig.COLOR_DARK_TEXT
	tail.position = Vector2(0.0, 380.0)
	vp.add_child(tail)

	var stat: Label = Label.new()
	stat.text = stat_text
	stat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stat.position = Vector2(40.0, 1150.0)
	stat.size = Vector2(1000.0, 70.0)
	stat.add_theme_font_override("font", font)
	stat.add_theme_font_size_override("font_size", 52)
	stat.add_theme_color_override("font_color", GameConfig.COLOR_DARK_TEXT)
	vp.add_child(stat)

	var cta: Label = Label.new()
	cta.text = tr("Sıra sende!  ") + Platform.store_line()
	cta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cta.position = Vector2(40.0, 1240.0)
	cta.size = Vector2(1000.0, 60.0)
	cta.add_theme_font_override("font", font)
	Platform.fit_label_font(cta, font, 34)
	cta.add_theme_color_override("font_color", GameConfig.COLOR_BROWN)
	vp.add_child(cta)

	await get_tree().process_frame
	tail.position = Vector2(0.0, bubble.position.y + bubble.size.y - 4.0)
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image() if vp.get_texture() != null else null
	vp.queue_free()
	if img == null or img.is_empty():
		share_current_screen(share_text, btn)
		return
	img.save_png("user://paylas.png")
	if not ShareHelper.share_image("user://paylas.png", share_text):
		DisplayServer.clipboard_set(share_text)
		if btn != null:
			btn.text = "Panoya kopyalandı"


# ---------------------------------------------------------------- Faz 11.3: Ölüm Karesi

## GameWorld ölüm anında çağırır: yakalanan kareler + bilgiler (kart butona basınca çizilir).
func set_death_card_data(recorder: DeathFrameRecorder, cause: String, char_id: String, score_val: int, run_sec: float) -> void:
	_death_card_img = null
	if recorder == null or not recorder.has_death:
		_death_card_data = {}
		return
	var t: Dictionary = Time.get_time_dict_from_system()
	var best: int = _load_best_score()
	_death_card_data = {
		"before": recorder.before_frame,
		"death": recorder.death_frame,
		"before_state": recorder.before_state,
		"death_state": recorder.death_state,
		"before_focus": recorder.before_focus,
		"death_focus": recorder.death_focus,
		"cause": cause,
		"char_id": char_id,
		"score": score_val,
		"line": "",
		"bg_id": NetworkManager.selected_bg_id,
		"narration": GameConfig.death_card_narration(int(t["hour"]), int(t["minute"]), score_val, best, run_sec),
	}


func has_death_card() -> bool:
	return not _death_card_data.is_empty()


func _make_death_card_button(font: Font) -> Button:
	var b: Button = Button.new()
	b.name = "DeathCardButton"
	b.text = "Ölüm Karesi"
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(0.0, GameConfig.TOUCH_MIN_SIZE)
	ComicUiHelper.style_bitten_button(b, GameConfig.COLOR_BTN_SECONDARY, font, GameConfig.FS_BUTTON, 648)
	b.pressed.connect(open_death_card_preview)
	_connect_button_tween(b)
	return b


## Kartı (gerekirse) çizer ve büyük önizleme + Paylaş / Kapat penceresini açar.
func open_death_card_preview() -> void:
	if not has_death_card() or _death_card_busy:
		return
	var font: Font = AssetHelper.get_ui_font()
	var m: Dictionary = ComicUiHelper.build_modal(self, "ÖLÜM KARESİ", GameConfig.COLOR_CREAM, 0.0, true)
	var root: Control = m["root"] as Control
	root.name = "ModalDeathCard"
	root.z_index = 96
	var body: VBoxContainer = m["body"] as VBoxContainer
	var footer: VBoxContainer = m["footer"] as VBoxContainer
	var status: Label = Label.new()
	status.text = "Çizer böcek çiziyor…"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ComicUiHelper.style_label(status, GameConfig.FS_BODY, GameConfig.COLOR_BROWN, false)
	body.add_child(status)
	var preview: TextureRect = TextureRect.new()
	preview.name = "DeathCardPreview"
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var sr: Rect2 = _safe_rect()
	var pw: float = minf(GameConfig.DEATH_CARD_PREVIEW_MAX_W, sr.size.x - float(GameConfig.SP_L) * 3.0)
	var ph: float = pw * float(GameConfig.DEATH_CARD_SIZE.y) / float(GameConfig.DEATH_CARD_SIZE.x)
	# Kısa ekranda önizleme yüksekliği sığsın (başlık + butonlar payı)
	var max_h: float = sr.size.y - GameConfig.DEATH_CARD_PREVIEW_CHROME_H
	if ph > max_h and max_h > 200.0:
		ph = max_h
		pw = ph * float(GameConfig.DEATH_CARD_SIZE.x) / float(GameConfig.DEATH_CARD_SIZE.y)
	preview.custom_minimum_size = Vector2(pw, ph)
	preview.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	preview.visible = false
	body.add_child(preview)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", GameConfig.SP_S)
	footer.add_child(row)
	var share_b: Button = Button.new()
	share_b.text = "Paylaş"
	share_b.disabled = true
	share_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	share_b.custom_minimum_size = Vector2(0.0, 64.0)
	ComicUiHelper.style_bitten_button(share_b, GameConfig.COLOR_GREEN_GO, font, GameConfig.FS_BUTTON, 649)
	row.add_child(share_b)
	var close_b: Button = Button.new()
	close_b.text = "Kapat"
	close_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_b.custom_minimum_size = Vector2(0.0, 64.0)
	ComicUiHelper.style_bitten_button(close_b, GameConfig.COLOR_BTN_CLOSE, font, GameConfig.FS_BUTTON, 650)
	close_b.pressed.connect(root.queue_free)
	row.add_child(close_b)
	share_b.pressed.connect(func() -> void:
		_share_death_card(share_b)
	)
	# Espri balonu: tek dokunuşla karakterin başka bir repliğine geçip kart yeniden çizilir
	var joke_b: Button = Button.new()
	joke_b.name = "JokeButton"
	joke_b.text = "Espriyi değiştir"
	joke_b.disabled = true
	joke_b.custom_minimum_size = Vector2(0.0, 64.0)
	ComicUiHelper.style_bitten_button(joke_b, GameConfig.COLOR_GOLD, font, GameConfig.FS_BUTTON, 651)
	footer.add_child(joke_b)
	footer.move_child(joke_b, 0)
	joke_b.pressed.connect(func() -> void:
		if _death_card_busy:
			return
		joke_b.disabled = true
		share_b.disabled = true
		_death_line = _next_death_joke(str(_death_card_data.get("char_id", "klasik")))
		_death_card_img = null
		await _render_death_card()
		if is_instance_valid(preview) and _death_card_img != null:
			preview.texture = ImageTexture.create_from_image(_death_card_img)
		if is_instance_valid(joke_b):
			joke_b.disabled = false
		if is_instance_valid(share_b):
			share_b.disabled = _death_card_img == null
	)

	if _death_card_img == null:
		await _render_death_card()
	if not is_instance_valid(root):
		return
	(root.find_child("JokeButton", true, false) as Button).disabled = false
	if _death_card_img == null:
		status.text = "Bu cihazda kart çizilemedi."
		return
	status.visible = false
	preview.texture = ImageTexture.create_from_image(_death_card_img)
	preview.visible = true
	share_b.disabled = false


## Ölüm karesini _death_line ile çizer (_death_card_img'e yazar).
func _render_death_card() -> void:
	_death_card_busy = true
	var data: Dictionary = _death_card_data.duplicate()
	var line: String = _death_line
	if line.is_empty() or NetworkManager.is_multiplayer_match:
		line = str(CharacterData.get_random_death_entry(str(data.get("char_id", "klasik")))["text"])
		_death_line = line
	data["line"] = GameConfig.censor(tr(line))
	var maker: DeathComicCard = DeathComicCard.new()
	add_child(maker)
	_death_card_img = await maker.render(data)
	if is_instance_valid(maker):
		maker.queue_free()
	_death_card_busy = false


## Karakterin ölüm repliklerinden şimdikinden farklı birini seçer.
func _next_death_joke(char_id: String) -> String:
	for _i: int in range(12):
		var t: String = str(CharacterData.get_random_death_entry(char_id)["text"])
		if t != _death_line:
			return t
	return _death_line


## Kartı görsel + metin olarak paylaşır (eklenti yoksa metni panoya kopyalar). Görev olayı sayılır.
func _share_death_card(btn: Button) -> void:
	if _death_card_img == null:
		return
	# Her seferinde yazılır: eskiden dosya varsa yazılmıyor, önceki maçın karesi paylaşılıyordu
	_death_card_img.save_png(GameConfig.DEATH_CARD_PATH)
	var txt: String = tr(GameConfig.SHARE_TEXT_DEATH_CARD).replace("{link}", Platform.share_url())
	if not ShareHelper.share_image(GameConfig.DEATH_CARD_PATH, txt):
		DisplayServer.clipboard_set(txt)
		if btn != null:
			btn.text = "Panoya kopyalandı"
	Monetization.quest_event("share_card")


# ---------------------------------------------------------------- Faz 11.4: görev bildirimi

## Maç içinde küçük görev bildirimi: sık güncellemeler seyreltilir, tamamlanma hemen gösterilir.
func _on_quest_progressed(text: String, completed: bool) -> void:
	if _quest_notice == null or not is_instance_valid(_quest_notice):
		return
	var now: int = Time.get_ticks_msec()
	var gap_ms: int = int(GameConfig.QUEST_NOTICE_MIN_GAP_SEC * 1000.0)
	if not completed and now - _quest_notice_last_ms < gap_ms:
		if _quest_notice.visible:
			_quest_notice.text = text
		return
	_quest_notice_last_ms = now
	_quest_notice.text = (text + tr("  Tamam!")) if completed else text
	_quest_notice.visible = true
	_quest_notice.modulate.a = 1.0
	if _quest_notice_tween != null and _quest_notice_tween.is_valid():
		_quest_notice_tween.kill()
	_quest_notice_tween = create_tween()
	_quest_notice_tween.tween_interval(GameConfig.QUEST_NOTICE_LIFE_SEC)
	_quest_notice_tween.tween_property(_quest_notice, "modulate:a", 0.0, 0.3)
	_quest_notice_tween.tween_callback(func() -> void:
		if is_instance_valid(_quest_notice):
			_quest_notice.visible = false
	)


# ---------------------------------------------------------------- Faz 11.5 / 11.6

## Bildirim yığınında olay / albüm şeridi: başlık + (varsa) kısa açıklama.
func show_event_banner(title: String, sub: String, hold_sec: float = 2.2, bg: Color = GameConfig.COLOR_GOLD) -> void:
	if _event_banner == null or not is_instance_valid(_event_banner):
		return
	ComicUiHelper.style_bitten_panel(_event_banner, bg, 606, GameConfig.SP_S)
	_event_banner_title.text = title
	_event_banner_sub.text = sub
	_event_banner_sub.visible = not sub.is_empty()
	_event_banner.visible = true
	_event_banner.modulate.a = 0.0
	if _event_banner_tween != null and _event_banner_tween.is_valid():
		_event_banner_tween.kill()
	_event_banner_tween = create_tween()
	_event_banner_tween.tween_property(_event_banner, "modulate:a", 1.0, HUD_ANIM_SEC)
	_event_banner_tween.tween_interval(hold_sec)
	_event_banner_tween.tween_property(_event_banner, "modulate:a", 0.0, 0.3)
	_event_banner_tween.tween_callback(func() -> void:
		if is_instance_valid(_event_banner):
			_event_banner.visible = false
	)


## Annem Geldi: küçülme butonu parlar (bekleme süresi doldu).
func flash_ability2() -> void:
	if _ability2_btn == null or not is_instance_valid(_ability2_btn):
		return
	_ability2_btn.pivot_offset = _ability2_btn.size * 0.5
	var tw: Tween = create_tween()
	for i: int in range(3):
		tw.tween_property(_ability2_btn, "modulate", Color(1.6, 1.45, 0.7, 1.0), 0.16)
		tw.parallel().tween_property(_ability2_btn, "scale", Vector2(1.18, 1.18), 0.16)
		tw.tween_property(_ability2_btn, "modulate", Color.WHITE, 0.16)
		tw.parallel().tween_property(_ability2_btn, "scale", Vector2.ONE, 0.16)
