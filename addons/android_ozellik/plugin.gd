@tool
extends EditorPlugin

## Android: Play, screenOrientation="portrait" ve Wi-Fi izinlerinden bu özellikleri zorunlu sayıyor;
## tabletler / masaüstü / Wi-Fi'siz cihazlar oyunu yükleyemiyordu. Açıkça isteğe bağlı beyan edilir.
## iOS: yerel köprünün (ios_native/, HamamIOS) istediği sistem çerçeveleri ve izin metinleri.

var _export_plugin: AndroidFeatureExport = null
var _ios_plugin: IosNativeExport = null


func _enter_tree() -> void:
	_export_plugin = AndroidFeatureExport.new()
	add_export_plugin(_export_plugin)
	_ios_plugin = IosNativeExport.new()
	add_export_plugin(_ios_plugin)


func _exit_tree() -> void:
	if _export_plugin != null:
		remove_export_plugin(_export_plugin)
	_export_plugin = null
	if _ios_plugin != null:
		remove_export_plugin(_ios_plugin)
	_ios_plugin = null


class AndroidFeatureExport extends EditorExportPlugin:
	func _get_name() -> String:
		return "AndroidOzellikBeyani"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform is EditorExportPlatformAndroid

	func _get_android_manifest_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
		return "\n    <uses-feature android:name=\"android.hardware.screen.portrait\" android:required=\"false\" />\n    <uses-feature android:name=\"android.hardware.wifi\" android:required=\"false\" />\n"


## HamamIOS durağan kütüphanesi (StoreKit, paylaş, ATT, ses oturumu) bu çerçevelere bağlanır.
## İzin metinleri iOS ön ayarında olmayanlar (ATT); mikrofon ve yerel ağ metinleri ön ayarda.
class IosNativeExport extends EditorExportPlugin:
	const FRAMEWORKS: Array[String] = ["StoreKit.framework", "AppTrackingTransparency.framework", "AVFoundation.framework"]
	const TRACKING_TEXT: String = "Reklamları sana daha uygun göstermek için izin istiyoruz. Vermesen de oyunun tamamı açık kalır."

	func _get_name() -> String:
		return "HamamIosYerel"

	func _supports_platform(platform: EditorExportPlatform) -> bool:
		return platform.get_os_name() == "iOS"

	func _export_begin(features: PackedStringArray, _is_debug: bool, _path: String, _flags: int) -> void:
		if not features.has("ios"):
			return
		for fw: String in FRAMEWORKS:
			if has_method("add_apple_embedded_platform_framework"):
				call("add_apple_embedded_platform_framework", fw)
			else:
				call("add_ios_framework", fw)
		# ATT izin metni yalnız reklam açıkken (test reklamlı derleme ya da IOS_ADS_ENABLED): reklamsız mağaza
		# derlemesinde bu anahtar olursa App Store "takip izni istiyor" deyip gizlilik etiketiyle çelişir.
		if not (features.has("ios_test_ads") or GameConfig.IOS_ADS_ENABLED):
			return
		var plist: String = "<key>NSUserTrackingUsageDescription</key><string>%s</string>\n" % TRACKING_TEXT
		if has_method("add_apple_embedded_platform_plist_content"):
			call("add_apple_embedded_platform_plist_content", plist)
		else:
			call("add_ios_plist_content", plist)
