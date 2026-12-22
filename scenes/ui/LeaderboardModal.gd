class_name LeaderboardModal
extends RefCounted

## 1.4.9: Sıralama penceresi — kural satırı, kendi kartın (ya da Katıl), ilk 50.
## Yalnız gerçek oyuncular görünür; boş satır, toplam oyuncu sayısı ve sahte kayıt yok.

const ROW_AVATAR: float = 52.0
const RANK_W: float = 64.0


## on_play: "Normal Oyna" (ana menü verir).
static func open(parent: Node, on_play: Callable) -> Control:
	var m: Dictionary = ComicUiHelper.build_modal(parent, "SIRALAMA", GameConfig.COLOR_CREAM, 0.0, true)
	var root: Control = m["root"] as Control
	root.name = "ModalSiralama"
	var body: VBoxContainer = m["body"] as VBoxContainer
	var footer: VBoxContainer = m["footer"] as VBoxContainer

	_label(body, "Android ve iPhone aynı tabloda.", GameConfig.FS_BODY, GameConfig.COLOR_INK, true)
	var rule: Label = _label(body, "Tek Başına · Normal · Yardımcı mod kapalı · İlk can", GameConfig.FS_SMALL, GameConfig.COLOR_BROWN, true)
	rule.name = "RuleLine"
	if AudioManager.assist_mode:
		_label(body, "Yardımcı mod açık: koşuların sıralamaya girmez. Ayarlar'dan kapatabilirsin.", GameConfig.FS_SMALL, GameConfig.COLOR_WARN_RED, true)

	var me: VBoxContainer = VBoxContainer.new()
	me.name = "Me"
	me.add_theme_constant_override("separation", GameConfig.SP_S)
	body.add_child(me)
	var list: VBoxContainer = VBoxContainer.new()
	list.name = "List"
	list.add_theme_constant_override("separation", GameConfig.SP_XS)
	body.add_child(list)
	var tail: VBoxContainer = VBoxContainer.new()
	tail.name = "Tail"
	body.add_child(tail)

	var play_btn: Button = _button("Normal Oyna", GameConfig.COLOR_GREEN_GO)
	play_btn.name = "PlayNormal"
	play_btn.pressed.connect(func() -> void:
		ComicUiHelper.close_modal(root)
		on_play.call()
	)
	footer.add_child(play_btn)
	var close_btn: Button = _button("Kapat", GameConfig.COLOR_BTN_CLOSE)
	close_btn.name = "CloseBtn"
	close_btn.pressed.connect(func() -> void: ComicUiHelper.close_modal(root))
	footer.add_child(close_btn)

	var state: Dictionary = {"board": {}, "loading": false}
	var render: Callable = func() -> void:
		if not is_instance_valid(root) or root.is_queued_for_deletion():
			return
		_render_me(root, me, state["board"] as Dictionary)
		_render_tail(root, tail)
		# Ekranda tek yeşil düğme: katılmamışken Katıl, sonra Normal Oyna
		ComicUiHelper.style_bitten_button(play_btn, GameConfig.COLOR_GREEN_GO if Siralama.joined else GameConfig.COLOR_BTN_SECONDARY, AssetHelper.get_ui_font(), GameConfig.FS_BUTTON)
		close_btn.text = "Kapat" if Siralama.joined else "Şimdilik Geç"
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
		_render_list(root, list, b)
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
	card.theme_type_variation = &"KartPanel"
	me.add_child(card)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", GameConfig.SP_XS)
	card.add_child(v)
	if not Siralama.joined:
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
	_label(v, Siralama.my_name(), GameConfig.FS_BODY, GameConfig.COLOR_INK, true, true).name = "MyName"
	var score: int = int(Siralama.sent.get("s", 0))
	var rank: int = int(board.get("rank", Siralama.last_rank)) if bool(board.get("ok", false)) else Siralama.last_rank
	var line: String = L10n.t("Henüz puanın yok. Normal'de ilk koşunu yap!")
	if score > 0:
		line = L10n.t("Yerin: %s · Puanın: %d") % [BoardRules.rank_text(rank) if rank > 0 else "-", score]
	_label(v, line, GameConfig.FS_SMALL, GameConfig.COLOR_BROWN, true, true).name = "MyLine"
	if Siralama.has_pending() and int(Siralama.best.get("s", 0)) > score:
		_label(v, L10n.t("%d puanlık rekorun bağlantı gelince gönderilecek.") % int(Siralama.best["s"]), GameConfig.FS_SMALL, GameConfig.COLOR_WARN_RED, true, true)
	var ren: Button = _button("Adı değiştir", GameConfig.COLOR_BTN_SECONDARY, 52.0, GameConfig.FS_SMALL)
	ren.name = "RenameBtn"
	ren.pressed.connect(func() -> void:
		_open_name_picker(root, "Bu ad olsun", func(ids: Vector3i) -> void:
			Siralama.rename(ids)
		)
	)
	v.add_child(ren)


static func _render_list(root: Control, list: VBoxContainer, board: Dictionary) -> void:
	_clear(list)
	if not bool(board.get("ok", false)):
		_label(list, "Sıralama yüklenemedi. İnternetini kontrol edip tekrar dene.", GameConfig.FS_BODY, GameConfig.COLOR_BROWN, true)
		var again: Button = _button("Tekrar Dene", GameConfig.COLOR_BTN_SECONDARY, 56.0)
		again.pressed.connect(func() -> void: (root.get_meta("reload") as Callable).call(true))
		list.add_child(again)
		return
	var rows: Array = board["rows"] as Array
	if rows.is_empty():
		_label(list, "Mahalle henüz uyanmadı! İlk rekoru sen bırak.", GameConfig.FS_BODY, GameConfig.COLOR_INK, true)
		return
	for r_v: Variant in rows:
		list.add_child(_row(r_v as Dictionary))
	ComicUiHelper.enable_touch_scroll(list.get_parent().get_parent() as ScrollContainer)


static func _row(r: Dictionary) -> Control:
	var mine: bool = not Siralama.my_uid().is_empty() and str(r["uid"]) == Siralama.my_uid()
	var p: PanelContainer = PanelContainer.new()
	p.name = "Row"
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = GameConfig.COLOR_GOLD if mine else Color(GameConfig.COLOR_BTN_SECONDARY, 0.55)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	if mine:
		sb.border_color = GameConfig.COLOR_INK
		sb.set_border_width_all(2)
	p.add_theme_stylebox_override("panel", sb)
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", GameConfig.SP_S)
	p.add_child(h)
	var rank_l: Label = _cell(h, BoardRules.rank_text(int(r["rank"])), GameConfig.FS_BODY, true)
	rank_l.custom_minimum_size.x = RANK_W
	rank_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var av: TextureRect = TextureRect.new()
	av.custom_minimum_size = Vector2(ROW_AVATAR, ROW_AVATAR)
	av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	av.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var cid: String = str(r["char"])
	av.texture = CharacterData.portrait_texture(cid if CharacterData.ALL_ORDER.has(cid) else "klasik")
	h.add_child(av)
	var name_l: Label = _cell(h, BoardRules.display_name(r["ids"] as Vector3i), GameConfig.FS_SMALL, false)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cell(h, str(int(r["score"])), GameConfig.FS_BODY, true)
	return p


static func _render_tail(root: Control, tail: VBoxContainer) -> void:
	_clear(tail)
	if not Siralama.joined:
		return
	var b: Button = _button("Sıralamadan ayrıl", GameConfig.COLOR_BTN_CLOSE, 52.0, GameConfig.FS_SMALL)
	b.name = "LeaveBtn"
	b.pressed.connect(func() -> void: _open_leave_confirm(root))
	tail.add_child(b)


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
