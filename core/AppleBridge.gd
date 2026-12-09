class_name AppleBridge
extends RefCounted

## iOS yerel köprüsüne (ios_native/, GDExtension "HamamIOS") erişim. Köprü yalnız iOS dışa aktarımında
## bulunur (Codemagic'te derlenir); başka her yerde native() null döner ve çağıranlar eski yoluna gider.
## Sınıfa statik tipli başvuru yok: köprü yokken de betik derlenir.

const SINGLETON: String = "HamamIOS"


static func native() -> Object:
	if OS.get_name() != "iOS" or not Engine.has_singleton(SINGLETON):
		return null
	return Engine.get_singleton(SINGLETON)


static func available() -> bool:
	return native() != null


## Paylaş penceresi (UIActivityViewController). image_user_path boş olabilir. Açıldıysa true.
static func share(text: String, image_user_path: String = "") -> bool:
	var n: Object = native()
	if n == null:
		return false
	var abs_path: String = ""
	if not image_user_path.is_empty() and FileAccess.file_exists(image_user_path):
		abs_path = ProjectSettings.globalize_path(image_user_path)
	return bool(n.call("share", text, abs_path))


## Ses oturumu: record=true mikrofon için (PlayAndRecord, ana hoparlör), false oyun için (Ambient: sessiz tuşuna uyar).
static func set_audio_session(record: bool) -> void:
	var n: Object = native()
	if n != null:
		n.call("set_audio_session", record)


## Mikrofon izni: 0 sorulmadı, 1 reddedildi, 2 verildi. Köprü yoksa 2 (izin sistemi yok sayılır).
static func record_permission() -> int:
	var n: Object = native()
	if n == null:
		return 2
	return int(n.call("record_permission"))


## Mikrofon iznini sorar; sonuç cb(granted). Daha önce reddedildiyse iOS tekrar sormaz, hemen false döner.
static func request_record_permission(cb: Callable) -> void:
	var n: Object = native()
	if n == null:
		cb.call(true)
		return
	var st: int = int(n.call("record_permission"))
	if st != 0:
		cb.call(st == 2)
		return
	n.connect("record_permission_finished", func(granted: bool) -> void: cb.call(granted), CONNECT_ONE_SHOT)
	n.call("request_record_permission")


## Reklam takip izni (ATT). Sonuç cb(status): 3 izin verildi, diğerleri izin yok. Zaten sorulduysa hemen döner.
static func request_tracking(cb: Callable) -> void:
	var n: Object = native()
	if n == null:
		cb.call(-1)
		return
	var st: int = int(n.call("tracking_status"))
	if st != 0:
		cb.call(st)
		return
	n.connect("tracking_finished", func(status: int) -> void: cb.call(status), CONNECT_ONE_SHOT)
	n.call("request_tracking")
