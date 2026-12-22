class_name LeaderboardModal
extends RefCounted

## 1.4.9: Sıralama penceresi — üstte kürsü (ilk 3), altında kart satırları (4-50), en altta sabit kendi kartın.
## Yalnız gerçek oyuncular görünür; sahte kayıt ve toplam oyuncu sayısı yok.

const ROW_AVATAR: float = 60.0
const RANK_W: float = 58.0


## on_play: "Normal Oyna" (ana menü verir).
static func open(parent: Node, on_play: Callable) -> Control:
	var m: Dictionary = ComicUiHelper.build_modal(parent, "DÜNYA SIRALAMASI", GameConfig.COLOR_CREAM, 0.0, true)
	var root: Control = m["root"] as Control
	root.name = "ModalSiralama"
	var body: VBoxContainer = m["body"] as VBoxContainer
	var footer: VBoxContainer = m["footer"] as VBoxContainer

	var rule: Label = _label(body, "Tek Başına · Normal · Yardımcı mod kapalı · İlk can", GameConfig.FS_TINY, GameConfig.COLOR_BROWN, true)
	rule.name = "RuleLine"
	if AudioManager.assist_mode:
		_label(body, "Yardımcı mod açık: koşuların sıralamaya girmez. Ayarlar'dan kapatabilirsin.", GameConfig.FS_SMALL, GameConfig.COLOR_WARN_RED, true)

	var list: VBoxContainer = VBoxContainer.new()
	list.name = "List"
	list.add_theme_constant_override("separation", 6)
	body.add_child(list)
	var tail: HBoxContainer = HBoxContainer.new()
	tail.name = "Tail"
	tail.add_theme_constant_override("separation", GameConfig.SP_XS)
	body.add_child(tail)

	var me: VBoxContainer = VBoxContainer.new()
	me.name = "Me"
	footer.add_child(me)
	var btns: HBoxContainer = HBoxContainer.new()
	btns.add_theme_constant_override("separation", GameConfig.SP_XS)
	footer.add_child(btns)
	var close_btn: Button = _button("Kapat", GameConfig.COLOR_BTN_CLOSE)
	close_btn.name = "CloseBtn"
	close_btn.pressed.connect(func() -> void: ComicUiHelper.close_modal(root))
	btns.add_child(close_btn)
	var play_btn: Button = _button("Normal Oyna", GameConfig.COLOR_GREEN_GO)
	play_btn.name = "PlayNormal"
	play_btn.pressed.connect(func() -> void:
		ComicUiHelper.close_modal(root)
		on_play.call()
	)
	btns.add_child(play_btn)
	for pair: Array in [[close_btn, 1.0], [play_btn, 1.6]]:
		var fb: Button = pair[0] as Button
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.size_flags_stretch_ratio = float(pair[1])
		ComicUiHelper.fit_text(fb, GameConfig.FS_BUTTON)

	var state: Dictionary = {"board": {}, "loading": false, "shown": false}
	var render: Callable = func() -> void:
		if not is_instance_valid(root) or root.is_queued_for_deletion():
			return
		_render_me(root, me, state["board"] as Dictionary)
		_render_tail(root, tail)
		# Ekranda tek yeşil düğme: katılmamışken Katıl, sonra Normal Oyna
		ComicUiHelper.style_bitten_button(play_btn, GameConfig.COLOR_GREEN_GO if Siralama.joined else GameConfig.COLOR_BTN_SECONDARY, AssetHelper.get_ui_font(), GameConfig.FS_BUTTON)
		close_btn.text = "Kapat" if Siralama.joined else "Şimdilik Geç"
		ComicUiHelper.refit(close_btn)
	var reload: Callable = func(force: bool) -> void:
		if bool(state["loading"]):
			return
		state["loading"] = true
		if (state["board"] as Dictionary).is_empty():
			_clear(list)
			_label(list, "Sıralama yükleniyor...", GameConfig.FS_BODY, GameConfig.COLOR_BROWN, true)
		var b: Dictionary = await Siralama.load_board(force)
		state["loading"] = false
		if not is_instance_valid(root) or root.is_queued_for_deletion():
			return
		state["board"] = b
		render.call()
		_render_list(root, list, b, not bool(state["shown"]))
		state["shown"] = bool(b.get("ok", false))
	root.set_meta("reload", reload)
	var on_changed: Callable = func() -> void: render.call()
	var on_rank: Callable = func(_s: int, _r: int, _o: int) -> void: reload.call(true)
	Siralama.changed.connect(on_changed)
	Siralama.rank_confirmed.connect(on_rank)
	root.tree_exiting.connect(func() -> void:
		if Siralama.changed.is_connected(on_changed):
			Siralama.changed.disconnect(on_changed)
		if Siralama.rank_confirmed.is_connected(on_rank):
			Siralama.rank_confirmed.disconnect(on_rank)
	)
	render.call()
	reload.call(false)
	return root


static func _render_me(root: Control, me: VBoxContainer, board: Dictionary) -> void:
	_clear(me)
	var card: PanelContainer = PanelContainer.new()
	card.name = "MyCard"
	card.add_theme_stylebox_override("panel", _card_box(GameConfig.COLOR_GOLD if Siralama.joined else Color("#FFF9EE"), Color("#5A2A14"), 3, 20))
	me.add_child(card)
	if not Siralama.joined:
		var v: VBoxContainer = VBoxContainer.new()
		v.add_theme_constant_override("separation", GameConfig.SP_XS)
		card.add_child(v)
		if int(NetworkManager.get_local_profile().y) > 0:
			_label(v, "Eski rekorun sende kalıyor. Sıralamaya herkes eşit başlıyor!", GameConfig.FS_SMALL, GameConfig.COLOR_INK, true)
		_label(v, "Katılırsan hazır takma adın, böceğin ve en iyi puanın herkese görünür. Gerçek adın istenmez.", GameConfig.FS_SMALL, GameConfig.COLOR_BROWN, true)
		var join_btn: Button = _button("Katıl", GameConfig.COLOR_GREEN_GO)
		join_btn.name = "JoinBtn"
		join_btn.pressed.connect(func() -> void:
			_open_name_picker(root, "Katıl", func(ids: Vector3i) -> void: Siralama.join(ids))
		)
		v.add_child(join_btn)
		return
	var score: int = int(Siralama.sent.get("s", 0))
	var ok: bool = bool(board.get("ok", false))
	var rank: int = int(board.get("rank", Siralama.last_rank)) if ok else Siralama.last_rank
	card.custom_minimum_size.y = 112.0
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", GameConfig.SP_S)
	card.add_child(h)
	h.add_child(_avatar(str(Siralama.sent.get("c", NetworkManager.selected_char_id)), 84.0, Color("#FFF3CF")))
	var mid: VBoxContainer = VBoxContainer.new()
	mid.add_theme_constant_override("separation", 0)
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(mid)
	_label(mid, Siralama.my_name(), GameConfig.FS_BODY, GameConfig.COLOR_INK, false, true).name = "MyName"
	_label(mid, goal_text(board["rows"] as Array if ok else [], rank, score), GameConfig.FS_SMALL, GameConfig.COLOR_BROWN_STRONG, false, true).name = "MyLine"
	if Siralama.has_pending() and int(Siralama.best.get("s", 0)) > score:
		_label(mid, L10n.t("%d puanlık rekorun bağlantı gelince gönderilecek.") % int(Siralama.best["s"]), GameConfig.FS_TINY, Color("#A8322B"), false, true)
	if score > 0:
		var side: VBoxContainer = VBoxContainer.new()
		side.add_theme_constant_override("separation", -4)
		side.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(side)
		var rk: Label = _cell(side, "#%s" % BoardRules.rank_text(rank) if rank > 0 else "-", GameConfig.FS_H2, true)
		rk.name = "MyRank"
		rk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var ps: Label = _cell(side, L10n.t("%d puan") % score, GameConfig.FS_SMALL, false)
		ps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


## Kartın hedef cümlesi. Eşit puan aynı sırayı paylaştığı için bir üstteki puana yetişmek sıra kazandırır.
static func goal_text(rows: Array, rank: int, score: int) -> String:
	if score <= 0:
		return L10n.t("İlk puanını al, sıralamaya gir!")
	if rank == 1:
		return L10n.t("Zirve senin! Mahalle peşinde.")
	if rank <= 0 or rows.is_empty():
		return L10n.t("Puanın kayıtlı.")
	var above: int = 0
	for r_v: Variant in rows:
		var s: int = int((r_v as Dictionary)["score"])
		if s > score:
			above = s
	if rank > BoardRules.TOP_LIMIT and rows.size() >= BoardRules.TOP_LIMIT:
		return L10n.t("İlk 50'ye girmene %d puan kaldı!") % (above - score + 1)
	if above == 0:
		return L10n.t("Puanın kayıtlı.")
	return L10n.t("Bir sıra yükselmene %d puan kaldı!") % (above - score)


static func _render_list(root: Control, list: VBoxContainer, board: Dictionary, animate: bool) -> void:
	_clear(list)
	if not bool(board.get("ok", false)):
		_label(list, "Sıralama yüklenemedi. İnternetini kontrol edip tekrar dene.", GameConfig.FS_BODY, GameConfig.COLOR_BROWN, true)
		var again: Button = _button("Tekrar Dene", GameConfig.COLOR_BTN_SECONDARY, 56.0)
		again.pressed.connect(func() -> void: (root.get_meta("reload") as Callable).call(true))
		list.add_child(again)
		return
	var rows: Array = board["rows"] as Array
	var podium: PodiumView = PodiumView.new()
	podium.setup(rows, Siralama.my_uid(), animate)
	list.add_child(podium)
	if rows.is_empty():
		_label(list, "Mahalle meydanı senin! İlk rekoru sen bırak.", GameConfig.FS_BODY, GameConfig.COLOR_INK, true)
	for i: int in range(3, rows.size()):
		list.add_child(_row(rows[i] as Dictionary))
	ComicUiHelper.enable_touch_scroll(list.get_parent().get_parent() as ScrollContainer)


static func _card_box(bg: Color, border: Color, bw: int, rad: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.border_width_bottom = bw + 3
	sb.set_corner_radius_all(rad)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 8.0
	return sb


## Yuvarlak zeminli böcek portresi
static func _avatar(cid: String, side: float, bg: Color) -> Control:
	var tex: Texture2D = CharacterData.portrait_texture(cid if CharacterData.ALL_ORDER.has(cid) else "klasik")
	var c: Control = Control.new()
	c.name = "Avatar"
	c.custom_minimum_size = Vector2(side, side)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var mid: Vector2 = Vector2(side, side) * 0.5
		c.draw_circle(mid, side * 0.5, Color("#5A2A14"), true, -1.0, true)
		c.draw_circle(mid, side * 0.5 - 2.5, bg, true, -1.0, true)
		# Yüz ve gövde: görselin üst bölümü daireye sığar
		var ts: Vector2 = tex.get_size()
		var d: float = side * 0.86
		c.draw_texture_rect_region(tex, Rect2(mid.x - d * 0.5, side * 0.045, d, d), Rect2(ts.x * 0.18, 0.0, ts.x * 0.64, ts.y * 0.64))
	)
	return c


static func _row(r: Dictionary) -> Control:
	var mine: bool = not Siralama.my_uid().is_empty() and str(r["uid"]) == Siralama.my_uid()
	var p: PanelContainer = PanelContainer.new()
	p.name = "Row"
	p.custom_minimum_size.y = 78.0
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_theme_stylebox_override("panel", _card_box(Color("#FFF0C2"), Color("#3E8E3A"), 4, 18) if mine else _card_box(Color("#FFF9EE"), Color("#DCC6A6"), 2, 18))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", GameConfig.SP_S)
	p.add_child(h)
	var rank_l: Label = _cell(h, BoardRules.rank_text(int(r["rank"])), GameConfig.FS_BODY, true)
	rank_l.custom_minimum_size.x = RANK_W
	rank_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var pill: StyleBoxFlat = StyleBoxFlat.new()
	pill.bg_color = Color("#7A4A2A") if not mine else Color("#3E8E3A")
	pill.set_corner_radius_all(14)
	pill.content_margin_top = 3.0
	pill.content_margin_bottom = 3.0
	rank_l.add_theme_stylebox_override("normal", pill)
	rank_l.add_theme_color_override("font_color", GameConfig.COLOR_CREAM)
	h.add_child(_avatar(str(r["char"]), ROW_AVATAR, Color("#F7D9A8")))
	var name_l: Label = _cell(h, BoardRules.display_name(r["ids"] as Vector3i), GameConfig.FS_SMALL, false)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cell(h, str(int(r["score"])), GameConfig.FS_BUTTON, true)
	return p


static func _render_tail(root: Control, tail: BoxContainer) -> void:
	_clear(tail)
	if not Siralama.joined:
		return
	var ren: Button = _button("Adı değiştir", GameConfig.COLOR_BTN_SECONDARY, 56.0, GameConfig.FS_SMALL)
	ren.name = "RenameBtn"
	ren.pressed.connect(func() -> void:
		_open_name_picker(root, "Bu ad olsun", func(ids: Vector3i) -> void: Siralama.rename(ids))
	)
	tail.add_child(ren)
	var b: Button = _button("Sıralamadan ayrıl", GameConfig.COLOR_BTN_CLOSE, 56.0, GameConfig.FS_SMALL)
	b.name = "LeaveBtn"
	b.pressed.connect(func() -> void: _open_leave_confirm(root))
	tail.add_child(b)
	for x: Button in [ren, b] as Array[Button]:
		x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ComicUiHelper.fit_text(x, GameConfig.FS_SMALL)


## Hazır kelimelerden ad: "Başka ad" zar atar, onaylanınca on_ok(ids).
static func _open_name_picker(parent: Control, ok_text: String, on_ok: Callable) -> void:
	var m: Dictionary = ComicUiHelper.build_modal(parent, "TAKMA ADIN", GameConfig.COLOR_CREAM, 0.0, true)
	var root: Control = m["root"] as Control
	root.name = "ModalTakmaAd"
	var body: VBoxContainer = m["body"] as VBoxContainer
	var state: Dictionary = {"ids": Siralama.suggest_name()}
	var name_l: Label = _label(body, BoardRules.display_name(state["ids"] as Vector3i), GameConfig.FS_H2, GameConfig.COLOR_INK, true, true)
	name_l.name = "NamePreview"
	name_l.custom_minimum_size.y = 96.0
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var dice: Button = _button("Başka ad", GameConfig.COLOR_BTN_SECONDARY)
	dice.name = "DiceBtn"
	dice.pressed.connect(func() -> void:
		state["ids"] = Siralama.suggest_name()
		name_l.text = BoardRules.display_name(state["ids"] as Vector3i)
	)
	body.add_child(dice)
	var ok: Button = _button(ok_text, GameConfig.COLOR_GREEN_GO)
	ok.name = "OkBtn"
	ok.pressed.connect(func() -> void:
		on_ok.call(state["ids"] as Vector3i)
		ComicUiHelper.close_modal(root)
	)
	(m["footer"] as VBoxContainer).add_child(ok)
	var cancel: Button = _button("Vazgeç", GameConfig.COLOR_BTN_CLOSE)
	cancel.pressed.connect(func() -> void: ComicUiHelper.close_modal(root))
	(m["footer"] as VBoxContainer).add_child(cancel)


static func _open_leave_confirm(parent: Control) -> void:
	var m: Dictionary = ComicUiHelper.build_modal(parent, "SIRALAMADAN AYRIL", GameConfig.COLOR_CREAM, 0.0, true)
	var root: Control = m["root"] as Control
	root.name = "ModalAyril"
	var info: Label = _label(m["body"] as VBoxContainer, "Takma adın ve puanın sıralamadan tamamen silinir. Cihazındaki rekorun ve ilerlemen kalır.", GameConfig.FS_BODY, GameConfig.COLOR_INK, true)
	var stay: Button = _button("Vazgeç", GameConfig.COLOR_GREEN_GO)
	stay.pressed.connect(func() -> void: ComicUiHelper.close_modal(root))
	var go: Button = _button("Sil ve ayrıl", GameConfig.COLOR_BTN_CLOSE)
	go.name = "LeaveOk"
	go.pressed.connect(func() -> void:
		go.disabled = true
		var ok: bool = await Siralama.leave()
		if not is_instance_valid(root) or root.is_queued_for_deletion():
			return
		if ok:
			ComicUiHelper.close_modal(root)
			if is_instance_valid(parent) and parent.has_meta("reload"):
				(parent.get_meta("reload") as Callable).call(true)
		else:
			go.disabled = false
			info.text = "Silmek için internet gerekli. Bağlanıp tekrar dene."
	)
	(m["footer"] as VBoxContainer).add_child(stay)
	(m["footer"] as VBoxContainer).add_child(go)


static func _clear(box: Node) -> void:
	for c: Node in box.get_children():
		box.remove_child(c)
		c.queue_free()


## raw: metin zaten çevrildi (oyuncu adı, sayı içeren satır); yeniden çevrilmesin
static func _label(parent: Node, text: String, fs: int, col: Color, center: bool, raw: bool = false) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if raw:
		l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ComicUiHelper.style_label(l, fs, col, fs >= GameConfig.FS_BODY)
	parent.add_child(l)
	return l


static func _cell(parent: Node, text: String, fs: int, title: bool) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ComicUiHelper.style_label(l, fs, GameConfig.COLOR_INK, title)
	parent.add_child(l)
	return l


static func _button(text: String, color: Color, height: float = 64.0, fs: int = GameConfig.FS_BUTTON) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0.0, height)
	ComicUiHelper.style_bitten_button(b, color, AssetHelper.get_ui_font(), fs)
	return b
