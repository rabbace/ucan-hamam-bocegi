class_name LanDiscovery
extends Node

## Aynı Wi-Fi / LAN ağında UDP 7778 üzerinden oda yayınlama ve bulma.
## Yayın hem 255.255.255.255'e hem de her arayüzün /24 yönlendirilmiş yayın adresine gider
## (Windows'ta çok bağdaştırıcılı makinelerde genel yayın tek arayüzden çıkar).
## Ek olarak sorgu yolu: istemci 2 sn'de bir alt ağdaki (/24) her adrese küçük bir sorgu yollar, oda sahibi
## DISCOVERY_PROBE_PORT'tan aynı oda bilgisiyle cevap verir. iOS yayın gönderemez/alamaz (Apple multicast
## izni), ama tek adrese giden paket yerel ağ izniyle serbest: iPhone hem oda bulur hem oda açar.

signal rooms_updated(rooms: Array[Dictionary])

const NAME_FILTER := preload("res://net/NameFilter.gd")
const BROADCAST_INTERVAL: float = 1.0
const ROOM_EXPIRE_SEC: float = 3.5
## Sorgu: en çok bu kadar alt ağ taranır; bir karede en çok bu kadar sorguya cevap verilir.
const PROBE_MAX_SUBNETS: int = 3
const PROBE_REPLY_MAX: int = 16

var _udp_sender: PacketPeerUDP = null
var _udp_listener: PacketPeerUDP = null
var _is_broadcasting: bool = false
var _is_listening: bool = false
var _broadcast_timer: float = 0.0
var _broadcast_payload: Dictionary = {}
var _discovered_rooms: Dictionary = {} # oda kimliği -> {data, last_seen}
var _broadcast_targets: PackedStringArray = PackedStringArray()
var _probe_responder: PacketPeerUDP = null
var _probe_timer: float = 0.0
var _probe_targets: PackedStringArray = PackedStringArray()


func _process(delta: float) -> void:
	if _is_broadcasting and _udp_sender != null:
		_broadcast_timer += delta
		if _broadcast_timer >= BROADCAST_INTERVAL:
			_broadcast_timer = 0.0
			_send_broadcast()

	if _is_broadcasting and _probe_responder != null:
		_answer_probes()

	if _is_listening and _udp_listener != null:
		_probe_timer += delta
		if _probe_timer >= GameConfig.DISCOVERY_PROBE_INTERVAL:
			_probe_timer = 0.0
			_send_probes()
		_poll_listener()


## Host olarak saniyede 1 kez oda bilgisini ağa yayınlamaya başlar.
func start_broadcast(host_name: String, player_count: int, in_match: bool) -> void:
	stop_all()
	_udp_sender = PacketPeerUDP.new()
	_udp_sender.set_broadcast_enabled(true)
	# iOS yayın gönderemez (izin hatası); odası yalnız sorgulara cevapla bulunur
	_broadcast_targets = PackedStringArray() if OS.get_name() == "iOS" else get_broadcast_targets()
	_probe_responder = PacketPeerUDP.new()
	if _probe_responder.bind(GameConfig.DISCOVERY_PROBE_PORT) != OK:
		push_warning("LAN sorgu portu açılamadı")
		_probe_responder = null
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.randomize()
	_broadcast_payload = {
		"game": "hamam_bocegi",
		"version": GameConfig.NET_VERSION,
		"room_id": "%08x" % rng.randi(),
		"host_name": host_name,
		"players": player_count,
		"in_match": in_match,
	}
	_is_broadcasting = true
	_broadcast_timer = BROADCAST_INTERVAL


## Yayınlanan oyuncu sayısı ve maç durumunu günceller.
func update_broadcast_info(player_count: int, in_match: bool) -> void:
	_broadcast_payload["players"] = player_count
	_broadcast_payload["in_match"] = in_match


## İstemci olarak yerel ağdaki oda yayınlarını dinlemeye başlar.
func start_listening() -> void:
	stop_all()
	_udp_listener = PacketPeerUDP.new()
	var err: Error = _udp_listener.bind(GameConfig.DISCOVERY_PORT)
	if err != OK:
		push_warning("LAN dinleme portu açılamadı: %d" % err)
		return
	_is_listening = true
	_discovered_rooms.clear()
	_probe_targets = get_probe_targets()
	_probe_timer = GameConfig.DISCOVERY_PROBE_INTERVAL


## Tüm UDP soketlerini kapatır.
func stop_all() -> void:
	_is_broadcasting = false
	_is_listening = false
	if _udp_sender != null:
		_udp_sender.close()
		_udp_sender = null
	if _udp_listener != null:
		_udp_listener.close()
		_udp_listener = null
	if _probe_responder != null:
		_probe_responder.close()
		_probe_responder = null
	_discovered_rooms.clear()


func _send_broadcast() -> void:
	var data: PackedByteArray = JSON.stringify(_broadcast_payload).to_utf8_buffer()
	for target: String in _broadcast_targets:
		_udp_sender.set_dest_address(target, GameConfig.DISCOVERY_PORT)
		_udp_sender.put_packet(data)


## Oda sahibi: gelen sorgulara oda bilgisiyle, sorgunun geldiği adrese cevap verir.
func _answer_probes() -> void:
	var reply: PackedByteArray = PackedByteArray()
	var answered: int = 0
	while _probe_responder.get_available_packet_count() > 0:
		var pkt: PackedByteArray = _probe_responder.get_packet()
		var ip: String = _probe_responder.get_packet_ip()
		var port: int = _probe_responder.get_packet_port()
		if pkt.size() > 128 or answered >= PROBE_REPLY_MAX or not _is_private_ipv4(ip):
			continue
		var parsed: Variant = JSON.parse_string(pkt.get_string_from_utf8())
		if not (parsed is Dictionary) or str((parsed as Dictionary).get("probe", "")) != "hamam_bocegi":
			continue
		if reply.is_empty():
			reply = JSON.stringify(_broadcast_payload).to_utf8_buffer()
		_probe_responder.set_dest_address(ip, port)
		_probe_responder.put_packet(reply)
		answered += 1


## İstemci: alt ağdaki her adrese sorgu (kendi adresi hariç). Cevaplar dinleme soketine gelir.
func _send_probes() -> void:
	if _probe_targets.is_empty():
		return
	var data: PackedByteArray = JSON.stringify({"probe": "hamam_bocegi"}).to_utf8_buffer()
	for target: String in _probe_targets:
		_udp_listener.set_dest_address(target, GameConfig.DISCOVERY_PROBE_PORT)
		_udp_listener.put_packet(data)


## Her özel IPv4 arayüzünün /24 alt ağındaki adresler (1..254, kendi adresi hariç).
static func get_probe_targets() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var own: PackedStringArray = PackedStringArray()
	var prefixes: PackedStringArray = PackedStringArray()
	for iface: Dictionary in IP.get_local_interfaces():
		for addr_v: Variant in iface.get("addresses", []) as Array:
			var addr: String = str(addr_v)
			if not _is_private_ipv4(addr):
				continue
			own.append(addr)
			var parts: PackedStringArray = addr.split(".")
			var prefix: String = "%s.%s.%s." % [parts[0], parts[1], parts[2]]
			if not prefixes.has(prefix) and prefixes.size() < PROBE_MAX_SUBNETS:
				prefixes.append(prefix)
	for prefix: String in prefixes:
		for i: int in range(1, 255):
			var a: String = prefix + str(i)
			if not own.has(a):
				out.append(a)
	return out


## Genel yayın + her özel IPv4 arayüzü için /24 yönlendirilmiş yayın adresleri.
static func get_broadcast_targets() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray(["255.255.255.255"])
	for iface: Dictionary in IP.get_local_interfaces():
		for addr_v: Variant in iface.get("addresses", []) as Array:
			var addr: String = str(addr_v)
			if not _is_private_ipv4(addr):
				continue
			var parts: PackedStringArray = addr.split(".")
			var directed: String = "%s.%s.%s.255" % [parts[0], parts[1], parts[2]]
			if not out.has(directed):
				out.append(directed)
	return out


static func _is_private_ipv4(addr: String) -> bool:
	var parts: PackedStringArray = addr.split(".")
	if parts.size() != 4:
		return false
	if addr.begins_with("192.168.") or addr.begins_with("10."):
		return true
	if addr.begins_with("172."):
		var second: int = int(parts[1])
		return second >= 16 and second <= 31
	return false


func _poll_listener() -> void:
	var now: float = Time.get_ticks_msec() * 0.001
	var changed: bool = false

	while _udp_listener.get_available_packet_count() > 0:
		var pkt: PackedByteArray = _udp_listener.get_packet()
		var sender_ip: String = _udp_listener.get_packet_ip()
		if pkt.size() > 1024:
			continue
		var parsed: Variant = JSON.parse_string(pkt.get_string_from_utf8())
		if not (parsed is Dictionary):
			continue
		var d: Dictionary = parsed as Dictionary
		if str(d.get("game", "")) != "hamam_bocegi":
			continue
		# Ağdan gelen veri güvenilmez: alanları temizle, sürümü işaretle
		var version: int = int(d.get("version", -1))
		var room: Dictionary = {
			"game": "hamam_bocegi",
			"ip": sender_ip,
			"host_name": NAME_FILTER.sanitize(str(d.get("host_name", "Oda"))),
			"players": clampi(int(d.get("players", 1)), 0, GameConfig.NET_MAX_CLIENTS + 1),
			"in_match": bool(d.get("in_match", false)),
			"version": version,
			"version_ok": version == GameConfig.NET_VERSION,
		}
		# Aynı oda birden çok arayüzden (genel + yönlendirilmiş yayın) gelebilir
		var room_key: String = str(d.get("room_id", sender_ip)).substr(0, 16)
		_discovered_rooms[room_key] = {"data": room, "last_seen": now}
		changed = true

	var expired: Array[String] = []
	for key: String in _discovered_rooms.keys():
		var entry: Dictionary = _discovered_rooms[key] as Dictionary
		if now - float(entry["last_seen"]) > ROOM_EXPIRE_SEC:
			expired.append(key)
	for key: String in expired:
		_discovered_rooms.erase(key)
		changed = true

	if changed:
		var list: Array[Dictionary] = []
		for key: String in _discovered_rooms.keys():
			var entry: Dictionary = _discovered_rooms[key] as Dictionary
			list.append(entry["data"] as Dictionary)
		rooms_updated.emit(list)


## Cihazın yerel Wi-Fi / LAN IPv4 adresini döner.
static func get_local_ipv4() -> String:
	for addr: String in IP.get_local_addresses():
		if addr.begins_with("192.168.") or addr.begins_with("10."):
			return addr
		if addr.begins_with("172."):
			var parts: PackedStringArray = addr.split(".")
			if parts.size() >= 2:
				var second: int = int(parts[1])
				if second >= 16 and second <= 31:
					return addr
	return "127.0.0.1"
