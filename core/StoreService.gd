class_name StoreService
extends Node

## Google Play satın alma (godot-google-play-billing 3.3.0, Billing Library 9.1). Yalnızca Android'de eklenti varken.
## iOS'ta aynı arayüz StoreKit ile çalışır (AppleBridge / ios_native HamamIOS): ürün kimlikleri aynı,
## işlem ödül verildikten SONRA kapatılır (finish_transaction), yarıda kalan alım sonraki açılışta yeniden gelir.
## Kırıntı keseleri tüketilir (tekrar alınabilir); Reklamsız kalıcıdır (onaylanır, geri yüklenir).
## Çift verme koruması: verilen her alımın jetonu kayda yazılır (Monetization.store_granted_tokens);
## tüketme yarıda kalsa bile açılışta query_purchases ile tamamlanır, ödül ikinci kez verilmez.

## Satın alma sonucu: Monetization bunu purchase_completed'a çevirir.
signal purchase_finished(product_id: String, ok: bool, msg: String)
signal prices_updated

var _client: BillingClient = null
## ürün kimliği -> biçimli fiyat ("₺49,99")
var prices: Dictionary = {}
var _queried: bool = false
var _restore_requested: bool = false
## iOS: HamamIOS köprüsü (yoksa null)
var _apple: Object = null
var _apple_restored_any: bool = false


static func plugin_present() -> bool:
	if AppleBridge.available():
		# Ücretli Uygulamalar Sözleşmesi imzalanıp ürünler incelemeye girene kadar iOS'ta kasa kapalı
		return GameConfig.IOS_IAP_ENABLED
	return OS.get_name() == "Android" and Engine.has_singleton("GodotGooglePlayBilling")


func start() -> void:
	if _client != null or _apple != null or not plugin_present():
		return
	if AppleBridge.available():
		_start_apple()
		return
	_client = BillingClient.new()
	add_child(_client)
	_client.connected.connect(_on_connected, CONNECT_DEFERRED)
	_client.disconnected.connect(_on_disconnected, CONNECT_DEFERRED)
	_client.connect_error.connect(func(_code: int, _msg: String) -> void: _on_disconnected(), CONNECT_DEFERRED)
	_client.query_product_details_response.connect(_on_product_details, CONNECT_DEFERRED)
	_client.query_purchases_response.connect(_on_query_purchases, CONNECT_DEFERRED)
	_client.on_purchase_updated.connect(_on_purchase_updated, CONNECT_DEFERRED)
	_client.consume_purchase_response.connect(func(_r: Dictionary) -> void: pass, CONNECT_DEFERRED)
	_client.acknowledge_purchase_response.connect(func(_r: Dictionary) -> void: pass, CONNECT_DEFERRED)
	_client.start_connection()


func is_ready() -> bool:
	if _apple != null:
		return bool(_apple.call("can_make_payments"))
	return _client != null and _client.is_ready()


func price_of(product_id: String) -> String:
	return str(prices.get(product_id, ""))


func _on_connected() -> void:
	_client.query_product_details(PackedStringArray(GameConfig.PRODUCT_IDS), BillingClient.ProductType.INAPP)
	# Açılışta bekleyen / tüketilmemiş alımları tamamla, Reklamsız'ı geri yükle
	_client.query_purchases(BillingClient.ProductType.INAPP)


func _on_disconnected() -> void:
	if _client == null:
		return
	var t: SceneTreeTimer = get_tree().create_timer(GameConfig.STORE_RECONNECT_SEC, true)
	t.timeout.connect(func() -> void:
		if _client != null and not _client.is_ready():
			_client.start_connection()
	)


func _on_product_details(resp: Dictionary) -> void:
	if int(resp.get("response_code", -99)) != BillingClient.BillingResponseCode.OK:
		return
	_queried = true
	for d_v: Variant in (resp.get("product_details", []) as Array):
		var d: Dictionary = d_v as Dictionary
		var offers: Variant = d.get("one_time_purchase_offer_details_list", null)
		if offers is Array and not (offers as Array).is_empty():
			prices[str(d.get("product_id", ""))] = str(((offers as Array)[0] as Dictionary).get("formatted_price", ""))
	prices_updated.emit()


## Oyuncu "Satın Al"a bastı.
func purchase(product_id: String) -> void:
	if _apple != null:
		_apple_purchase(product_id)
		return
	if not is_ready():
		purchase_finished.emit(product_id, false, "Google Play'e bağlanılamadı. İnterneti kontrol edip tekrar dene.")
		if _client != null:
			_client.start_connection()
		return
	if not prices.has(product_id):
		# Ürün henüz sorgulanmadıysa (ya da Play Console'da yoksa) satın alma başlatılamaz
		_client.query_product_details(PackedStringArray(GameConfig.PRODUCT_IDS), BillingClient.ProductType.INAPP)
		purchase_finished.emit(product_id, false, "Bu paket şu an kasada yok, birazdan tekrar dene.")
		return
	var res: Dictionary = _client.purchase(product_id)
	var code: int = int(res.get("response_code", BillingClient.BillingResponseCode.OK))
	if code != BillingClient.BillingResponseCode.OK:
		purchase_finished.emit(product_id, false, _error_text(code))


func restore() -> void:
	if _apple != null:
		_restore_requested = true
		_apple_restored_any = false
		_apple.call("restore_purchases")
		return
	if not is_ready():
		purchase_finished.emit("restore", false, "Google Play'e bağlanılamadı, birazdan tekrar dene.")
		return
	_restore_requested = true
	_client.query_purchases(BillingClient.ProductType.INAPP)


func _on_purchase_updated(resp: Dictionary) -> void:
	var code: int = int(resp.get("response_code", -99))
	if code == BillingClient.BillingResponseCode.OK:
		for p_v: Variant in (resp.get("purchases", []) as Array):
			_handle_purchase(p_v as Dictionary, true)
		return
	if code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED:
		# Örn. Reklamsız zaten alınmış ya da kese tüketilmemiş kalmış: bekleyenleri işle
		_client.query_purchases(BillingClient.ProductType.INAPP)
	purchase_finished.emit("", false, _error_text(code))


func _on_query_purchases(resp: Dictionary) -> void:
	if int(resp.get("response_code", -99)) != BillingClient.BillingResponseCode.OK:
		if _restore_requested:
			_restore_requested = false
			purchase_finished.emit("restore", false, "Alımlar okunamadı, birazdan tekrar dene.")
		return
	var restored_any: bool = false
	for p_v: Variant in (resp.get("purchases", []) as Array):
		if _handle_purchase(p_v as Dictionary, false):
			restored_any = true
	if _restore_requested:
		_restore_requested = false
		purchase_finished.emit("restore", true, "Alımların geri yüklendi." if restored_any or Monetization.ad_free else "Geri yüklenecek alım bulunamadı.")


## Tek bir alımı işler. Dönüş: bir şey verildi / geri yüklendi mi.
func _handle_purchase(p: Dictionary, fresh: bool) -> bool:
	var state: int = int(p.get("purchase_state", 0))
	var token: String = str(p.get("purchase_token", ""))
	var ids: Array = Array(p.get("product_ids", PackedStringArray()))
	var pid: String = str(ids[0]) if not ids.is_empty() else ""
	if token.is_empty() or pid.is_empty():
		return false
	if state == BillingClient.PurchaseState.PENDING:
		if fresh:
			purchase_finished.emit(pid, false, "Ödeme onay bekliyor. Onaylanınca Kırıntıların gelecek.")
		return false
	if state != BillingClient.PurchaseState.PURCHASED:
		return false
	var granted: bool = false
	if GameConfig.CONSUMABLE_KIRINTI.has(pid):
		if not Monetization.store_token_granted(token):
			var msg: String = Monetization.grant_store_product(pid, token)
			purchase_finished.emit(pid, true, msg)
			granted = true
		_client.consume_purchase(token)
	else:
		# Kalıcı ürün: her sorguda yeniden verilir (geri yükleme), 3 gün içinde onaylanmazsa Google iade eder
		var already: bool = Monetization.store_token_granted(token)
		var msg2: String = Monetization.grant_store_product(pid, token)
		if not already:
			purchase_finished.emit(pid, true, msg2)
		granted = true
		if not bool(p.get("is_acknowledged", false)):
			_client.acknowledge_purchase(token)
	return granted


static func _error_text(code: int) -> String:
	match code:
		BillingClient.BillingResponseCode.USER_CANCELED:
			return "Vazgeçtin, kasa seni bekler."
		BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED:
			return "Bu zaten sende. Alımlar geri yükleniyor."
		BillingClient.BillingResponseCode.NETWORK_ERROR, BillingClient.BillingResponseCode.SERVICE_UNAVAILABLE, BillingClient.BillingResponseCode.SERVICE_DISCONNECTED:
			return "Bağlantı koptu, satın alma olmadı. Tekrar dene."
		BillingClient.BillingResponseCode.BILLING_UNAVAILABLE:
			return "Bu cihazda Google Play ödemesi kullanılamıyor."
		BillingClient.BillingResponseCode.ITEM_UNAVAILABLE:
			return "Bu paket şu an satışta değil."
	return L10n.t("Satın alma tamamlanamadı (%d). Para çekilmediyse tekrar deneyebilirsin.") % code


# --------------------------------------------------------------------------- iOS (StoreKit)

func _start_apple() -> void:
	_apple = AppleBridge.native()
	_apple.connect("products_received", _on_apple_products, CONNECT_DEFERRED)
	_apple.connect("products_failed", func(_msg: String) -> void: _retry_apple_products(), CONNECT_DEFERRED)
	_apple.connect("transaction_updated", _on_apple_transaction, CONNECT_DEFERRED)
	_apple.connect("restore_finished", _on_apple_restore_finished, CONNECT_DEFERRED)
	_apple.call("request_products", PackedStringArray(GameConfig.PRODUCT_IDS))
	# Önceki açılışta ödülü verilmeden kalan alımlar (çökme, kapanma)
	for t_v: Variant in (_apple.call("pending_transactions") as Array):
		_on_apple_transaction(t_v as Dictionary)


func _retry_apple_products() -> void:
	var t: SceneTreeTimer = get_tree().create_timer(GameConfig.STORE_RECONNECT_SEC, true)
	t.timeout.connect(func() -> void:
		if _apple != null and prices.is_empty():
			_apple.call("request_products", PackedStringArray(GameConfig.PRODUCT_IDS))
	)


func _on_apple_products(products: Array, _invalid: PackedStringArray) -> void:
	for p_v: Variant in products:
		var p: Dictionary = p_v as Dictionary
		prices[str(p.get("id", ""))] = str(p.get("price", ""))
	_queried = true
	prices_updated.emit()
	if prices.is_empty():
		_retry_apple_products()


func _apple_purchase(product_id: String) -> void:
	if not bool(_apple.call("can_make_payments")):
		purchase_finished.emit(product_id, false, "Bu cihazda satın alma kapalı (Ekran Süresi kısıtlaması olabilir).")
		return
	if not prices.has(product_id):
		_apple.call("request_products", PackedStringArray(GameConfig.PRODUCT_IDS))
		purchase_finished.emit(product_id, false, "Bu paket şu an kasada yok, birazdan tekrar dene.")
		return
	if not bool(_apple.call("purchase", product_id)):
		purchase_finished.emit(product_id, false, "App Store'a bağlanılamadı. İnterneti kontrol edip tekrar dene.")


func _on_apple_transaction(t: Dictionary) -> void:
	var pid: String = str(t.get("product_id", ""))
	var state: String = str(t.get("state", ""))
	var tid: String = str(t.get("transaction_id", ""))
	match state:
		"purchased", "restored":
			if pid.is_empty() or tid.is_empty():
				return
			if GameConfig.CONSUMABLE_KIRINTI.has(pid):
				var token: String = "apple:" + tid
				if not Monetization.store_token_granted(token):
					purchase_finished.emit(pid, true, Monetization.grant_store_product(pid, token))
			else:
				# Kalıcı ürün: asıl işlem kimliğiyle tek kez sayılır, geri yüklemede yeniden verilir
				var token2: String = "apple:" + str(t.get("original_id", tid))
				var already: bool = Monetization.store_token_granted(token2)
				var msg: String = Monetization.grant_store_product(pid, token2)
				if not already:
					purchase_finished.emit(pid, true, msg)
				_apple_restored_any = true
			_apple.call("finish_transaction", tid)
		"deferred":
			purchase_finished.emit(pid, false, "Ödeme onay bekliyor. Onaylanınca Kırıntıların gelecek.")
		"failed":
			if bool(t.get("cancelled", false)):
				purchase_finished.emit(pid, false, "Vazgeçtin, kasa seni bekler.")
			else:
				purchase_finished.emit(pid, false, "Bağlantı koptu, satın alma olmadı. Tekrar dene.")


func _on_apple_restore_finished(ok: bool, msg: String) -> void:
	if not _restore_requested:
		return
	_restore_requested = false
	if ok:
		purchase_finished.emit("restore", true, "Alımların geri yüklendi." if _apple_restored_any or Monetization.ad_free else "Geri yüklenecek alım bulunamadı.")
	elif msg == "cancelled":
		purchase_finished.emit("restore", false, "Vazgeçtin, kasa seni bekler.")
	else:
		purchase_finished.emit("restore", false, "Alımlar okunamadı, birazdan tekrar dene.")
