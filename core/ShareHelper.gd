class_name ShareHelper
extends RefCounted

## Android'in kendi paylaş penceresini açar (WhatsApp, Instagram, ...). Ayrı eklenti yok:
## Godot'un AndroidRuntime + JavaClassWrapper köprüsüyle androidx ShareCompat çağrılır.
## Resim, Godot'un hazır FileProvider'ı (<paket>.fileprovider, "filesRoot" = user://) ile verilir.
## Eskiden "GodotShare" eklentisi bekleniyordu ama projede hiç yoktu; telefonda Paylaş yalnızca
## yazıyı panoya kopyalıyordu (2026-11-29).
## iOS: AppleBridge (UIActivityViewController) ile aynı davranış.

const CHOOSER_TITLE: String = "Paylaş"


static func _activity() -> Object:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return null
	var rt: Object = Engine.get_singleton("AndroidRuntime")
	return rt.call("getActivity") as Object


## user:// altındaki bir PNG'yi yazıyla birlikte paylaşır. Paylaş penceresi açıldıysa true.
static func share_image(user_path: String, text: String) -> bool:
	if AppleBridge.available():
		return AppleBridge.share(text, user_path)
	var activity: Object = _activity()
	if activity == null:
		return false
	var rel: String = user_path.trim_prefix("user://")
	var pkg: String = str(activity.call("getPackageName"))
	var uri_cls: Object = JavaClassWrapper.wrap("android.net.Uri")
	if uri_cls == null:
		return false
	var uri: Object = uri_cls.call("parse", "content://%s.fileprovider/filesRoot/%s" % [pkg, rel]) as Object
	return _start(activity, "image/png", text, uri)


## Yalnız yazı paylaşır (oda daveti vb.).
static func share_text(text: String) -> bool:
	if AppleBridge.available():
		return AppleBridge.share(text)
	var activity: Object = _activity()
	if activity == null:
		return false
	return _start(activity, "text/plain", text, null)


static func _start(activity: Object, mime: String, text: String, stream: Object) -> bool:
	var builder_cls: Object = JavaClassWrapper.wrap("androidx.core.app.ShareCompat$IntentBuilder")
	if builder_cls == null:
		return false
	var b: Object = builder_cls.call("from", activity) as Object
	if b == null:
		return false
	b.call("setType", mime)
	b.call("setText", text)
	if stream != null:
		b.call("setStream", stream)
	b.call("setChooserTitle", CHOOSER_TITLE)
	var rt: Object = Engine.get_singleton("AndroidRuntime")
	var start: Callable = func() -> void: b.call("startChooser")
	activity.call("runOnUiThread", rt.call("createRunnableFromGodotCallable", start))
	return true
