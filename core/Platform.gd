class_name Platform
extends RefCounted

## iOS geçişi (IOS_GECIS.md Faz 1): platform farkları tek yerde. Mağaza adı ve bağlantıları,
## iOS'ta henüz kapalı özellikler. Android davranışı değişmez: her iOS dalı is_ios() ile ayrılır.

## Masaüstünde iOS görünümünü denemek için (ci_check, ekran görüntüsü araçları). Oyunda hiç açılmaz.
static var force_ios: bool = false


static func is_ios() -> bool:
	return force_ios or OS.get_name() == "iOS"


static func is_android() -> bool:
	return not force_ios and OS.get_name() == "Android"


## Paylaş kartlarındaki mağaza adı (marka adı, çevrilmez).
static func store_name() -> String:
	return "App Store" if is_ios() else "Google Play"


## Paylaşım görsellerinin alt satırı: "Google Play: <ad>" / "App Store: Uçan Hamam Böceği: Terlik Kaç".
static func store_line() -> String:
	return store_name() + ": " + L10n.store_title(is_ios())


## Etiket yazısı genişliğe sığana kadar puntoyu küçültür (uzun mağaza adı şeritten taşmasın).
static func fit_label_font(lbl: Label, font: Font, max_size: int, min_size: int = 14) -> void:
	var fs: int = max_size
	while fs > min_size and font.get_string_size(lbl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > lbl.size.x - 4.0:
		fs -= 1
	lbl.add_theme_font_size_override("font_size", fs)


## Aynı Wi-Fi'de oyun: iOS'ta Apple'ın multicast izni (com.apple.developer.networking.multicast) gelene kadar kapalı.
static func lan_available() -> bool:
	return not is_ios() or GameConfig.IOS_LAN_ENABLED


## Kendi sesini kaydetme: kayıtlar yalnız Wi-Fi odalarında çalar; iOS'ta ses oturumu da Ambient
## (sessiz tuşuna uyar, mikrofon açmaz). LAN açılınca birlikte açılır.
static func custom_voice_available() -> bool:
	return lan_available()


## Paylaş metinlerindeki bağlantı.
static func share_url() -> String:
	if is_ios():
		if GameConfig.IOS_APP_ID.is_empty():
			return GameConfig.IOS_SHARE_FALLBACK_URL
		return GameConfig.IOS_STORE_WEB_URL % GameConfig.IOS_APP_ID
	return GameConfig.STORE_SHARE_URL


## 1.4.6: Davet metni için iki mağaza bağlantısı birlikte (Android gönderen iPhone'lu arkadaşa da ulaşsın).
static func both_store_lines() -> String:
	var lines: Array[String] = ["Android: " + GameConfig.STORE_SHARE_URL]
	if not GameConfig.IOS_APP_ID.is_empty():
		lines.append("iPhone: " + GameConfig.IOS_STORE_WEB_URL % GameConfig.IOS_APP_ID)
	return "\n".join(lines)


## Mağazadaki oyun sayfasını açar (değerlendirme için). Açılamazsa false.
static func open_store_page() -> bool:
	if is_ios():
		if GameConfig.IOS_APP_ID.is_empty():
			return false
		if OS.shell_open(GameConfig.IOS_REVIEW_URL % GameConfig.IOS_APP_ID) == OK:
			return true
		return OS.shell_open(GameConfig.IOS_STORE_WEB_URL % GameConfig.IOS_APP_ID) == OK
	var pkg: String = GameConfig.ANDROID_PACKAGE_NAME
	if is_android() and OS.shell_open(GameConfig.STORE_MARKET_URL % pkg) == OK:
		return true
	return OS.shell_open(GameConfig.STORE_WEB_URL % pkg) == OK


## Diğer uygulamalarımızdan birinin mağaza sayfasını açar (Android: Play, iOS: App Store).
static func open_other_app(android_pkg: String, ios_id: String) -> bool:
	if is_ios():
		if ios_id.is_empty():
			return false
		return OS.shell_open(GameConfig.IOS_STORE_WEB_URL % ios_id) == OK
	if android_pkg.is_empty():
		return false
	if is_android() and OS.shell_open(GameConfig.STORE_MARKET_URL % android_pkg) == OK:
		return true
	return OS.shell_open(GameConfig.STORE_WEB_URL % android_pkg) == OK


## Aynı anlamın Android ve iOS metni (ikisi de Türkçe kaynak; çeviri çağıran tarafta).
static func pick(android_text: String, ios_text: String) -> String:
	return ios_text if is_ios() else android_text
