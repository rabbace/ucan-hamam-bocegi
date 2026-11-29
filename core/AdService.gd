class_name AdService
extends Node

## Gerçek AdMob (Poing Studios eklentisi, Google Next-Gen SDK). Yalnızca Android'de eklenti varken çalışır.
## Akış: onay formu (UMP, AB/İngiltere'de zorunlu) -> SDK başlatma -> ödüllü + geçiş reklamını önceden yükleme.
## Ödüllü reklam ASLA kendiliğinden açılmaz: yalnızca oyuncu butona basınca show_rewarded çağrılır.
## Eklenti geri çağrıları ana iş parçacığına ertelenmiş gelir (call_deferred), arayüz güvenle güncellenebilir.

var started: bool = false
var initialized: bool = false

var _rewarded: RewardedAd = null
var _rewarded_loading: bool = false
var _rewarded_loader: RewardedAdLoader = null
var _interstitial: InterstitialAd = null
var _interstitial_loading: bool = false
var _interstitial_loader: InterstitialAdLoader = null


static func plugin_present() -> bool:
	return OS.get_name() == "Android" and Engine.has_singleton("PoingGodotAdMob")


## Debug sürümde daima Google test kimlikleri; yayın sürümünde GameConfig'deki gerçek kimlik (boşsa reklam yok).
static func rewarded_unit_id() -> String:
	return GameConfig.TEST_REWARDED_ID if OS.is_debug_build() else GameConfig.REWARDED_ID


static func interstitial_unit_id() -> String:
	return GameConfig.TEST_INTERSTITIAL_ID if OS.is_debug_build() else GameConfig.INTERSTITIAL_ID


## Ödüllü reklam bu cihazda kullanılabilir mi (kimlik var, eklenti var)?
static func rewarded_configured() -> bool:
	return plugin_present() and not rewarded_unit_id().is_empty()


func start() -> void:
	if started or not plugin_present():
		return
	started = true
	_request_consent()


# --------------------------------------------------------------------------- Onay (UMP)

func _request_consent() -> void:
	var params: ConsentRequestParameters = ConsentRequestParameters.new()
	var info: ConsentInformation = UserMessagingPlatform.consent_information
	info.update(params,
		func() -> void:
			if info.get_is_consent_form_available() and info.get_consent_status() == ConsentInformation.ConsentStatus.REQUIRED:
				UserMessagingPlatform.load_consent_form(
					func(form: ConsentForm) -> void:
						form.show(func(_err: FormError) -> void: _initialize_sdk()),
					func(_err: FormError) -> void: _initialize_sdk())
			else:
				_initialize_sdk(),
		func(_err: FormError) -> void:
			# Onay bilgisi alınamadı (ör. internet yok): SDK yine başlar, Google sınırlı reklam gösterir
			_initialize_sdk())


## Ayarlar'da "Gizlilik seçenekleri" satırı gösterilmeli mi (AB'de onayı geri alabilmek zorunlu)?
func privacy_options_required() -> bool:
	if not started:
		return false
	return UserMessagingPlatform.consent_information.get_privacy_options_requirement_status() == ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED


func show_privacy_options() -> void:
	if started:
		UserMessagingPlatform.show_privacy_options_form(func(_err: FormError) -> void: pass)


# --------------------------------------------------------------------------- SDK

func _initialize_sdk() -> void:
	if initialized:
		return
	initialized = true
	var cfg: RequestConfiguration = RequestConfiguration.new()
	cfg.max_ad_content_rating = GameConfig.AD_MAX_CONTENT_RATING
	MobileAds.set_request_configuration(cfg)
	var listener: OnInitializationCompleteListener = OnInitializationCompleteListener.new()
	listener.on_initialization_complete = func(_status: InitializationStatus) -> void:
		_load_rewarded()
		_load_interstitial()
	MobileAds.initialize(listener)


# --------------------------------------------------------------------------- Ödüllü

func _load_rewarded() -> void:
	if not initialized or _rewarded != null or _rewarded_loading or rewarded_unit_id().is_empty():
		return
	_rewarded_loading = true
	var cb: RewardedAdLoadCallback = RewardedAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: RewardedAd) -> void:
		_rewarded_loading = false
		_rewarded = ad
	cb.on_ad_failed_to_load = func(_err: LoadAdError) -> void:
		_rewarded_loading = false
		_retry_later(_load_rewarded)
	if _rewarded_loader == null:
		_rewarded_loader = RewardedAdLoader.new()
	_rewarded_loader.load(rewarded_unit_id(), AdRequest.new(), cb)


## Oyuncu butona bastı: reklam hazır değilse kısa bir süre yüklenmesini bekler. on_done(ödül_kazanıldı).
func show_rewarded(on_done: Callable) -> void:
	if not initialized:
		on_done.call(false)
		return
	_load_rewarded()
	var waited: float = 0.0
	while _rewarded == null and waited < GameConfig.AD_LOAD_WAIT_SEC:
		await get_tree().create_timer(0.25, true).timeout
		waited += 0.25
	if _rewarded == null:
		on_done.call(false)
		return
	var ad: RewardedAd = _rewarded
	_rewarded = null
	var earned: Array[bool] = [false]
	var finished: Array[bool] = [false]
	var finish: Callable = func() -> void:
		if finished[0]:
			return
		finished[0] = true
		ad.destroy()
		_load_rewarded()
		on_done.call(earned[0])
	var fsc: FullScreenContentCallback = FullScreenContentCallback.new()
	fsc.on_ad_dismissed_full_screen_content = finish
	fsc.on_ad_failed_to_show_full_screen_content = func(_err: AdError) -> void: finish.call()
	ad.full_screen_content_callback = fsc
	var reward: OnUserEarnedRewardListener = OnUserEarnedRewardListener.new()
	reward.on_user_earned_reward = func(_item: RewardedItem) -> void: earned[0] = true
	ad.show(reward)


# --------------------------------------------------------------------------- Geçiş

func _load_interstitial() -> void:
	if not initialized or _interstitial != null or _interstitial_loading or interstitial_unit_id().is_empty():
		return
	_interstitial_loading = true
	var cb: InterstitialAdLoadCallback = InterstitialAdLoadCallback.new()
	cb.on_ad_loaded = func(ad: InterstitialAd) -> void:
		_interstitial_loading = false
		_interstitial = ad
	cb.on_ad_failed_to_load = func(_err: LoadAdError) -> void:
		_interstitial_loading = false
		_retry_later(_load_interstitial)
	if _interstitial_loader == null:
		_interstitial_loader = InterstitialAdLoader.new()
	_interstitial_loader.load(interstitial_unit_id(), AdRequest.new(), cb)


func interstitial_ready() -> bool:
	return _interstitial != null


## Hazırsa geçiş reklamını gösterir; kapanınca (ya da hiç gösterilemezse hemen) on_closed çağrılır.
func show_interstitial(on_closed: Callable) -> void:
	if _interstitial == null:
		_load_interstitial()
		on_closed.call()
		return
	var ad: InterstitialAd = _interstitial
	_interstitial = null
	var finished: Array[bool] = [false]
	var finish: Callable = func() -> void:
		if finished[0]:
			return
		finished[0] = true
		ad.destroy()
		_load_interstitial()
		on_closed.call()
	var fsc: FullScreenContentCallback = FullScreenContentCallback.new()
	fsc.on_ad_dismissed_full_screen_content = finish
	fsc.on_ad_failed_to_show_full_screen_content = func(_err: AdError) -> void: finish.call()
	ad.full_screen_content_callback = fsc
	ad.show()


func _retry_later(fn: Callable) -> void:
	var t: SceneTreeTimer = get_tree().create_timer(GameConfig.AD_RETRY_SEC, true)
	t.timeout.connect(fn)
