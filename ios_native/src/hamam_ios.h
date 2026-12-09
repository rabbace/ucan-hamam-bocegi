// Uçan Hamam Böceği — iOS yerel köprüsü (GDExtension, godot-cpp).
// StoreKit satın alma, paylaş penceresi, ATT (reklam takip izni), mikrofon izni ve ses oturumu.
// Yalnız iOS'ta derlenir (Codemagic, ios_native/build_ios.sh). GDScript tarafı: core/AppleBridge.gd.
// Tüm sinyaller ana iş parçacığında, call_deferred ile yayılır.

#pragma once

#include <godot_cpp/classes/object.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <godot_cpp/variant/packed_string_array.hpp>
#include <godot_cpp/variant/string.hpp>

namespace godot {

class HamamIOS : public Object {
	GDCLASS(HamamIOS, Object)

	static HamamIOS *singleton;
	void *observer = nullptr; // HamamStoreObserver (Objective-C, köprülenmiş)

protected:
	static void _bind_methods();

public:
	static HamamIOS *get_singleton();

	// --- StoreKit ---
	bool can_make_payments() const;
	void request_products(const PackedStringArray &p_ids);
	bool purchase(const String &p_product_id);
	void restore_purchases();
	void finish_transaction(const String &p_transaction_id);
	Array pending_transactions() const; // kuyrukta bekleyen (ödülü verilmemiş) alımlar

	// --- Paylaş ---
	bool share(const String &p_text, const String &p_image_path);

	// --- ATT ---
	int tracking_status() const; // 0 belirsiz, 1 kısıtlı, 2 reddedildi, 3 izin verildi, -1 desteklenmiyor
	void request_tracking();

	// --- Mikrofon / ses oturumu ---
	int record_permission() const; // 0 belirsiz, 1 reddedildi, 2 izin verildi
	void request_record_permission();
	bool set_audio_session(bool p_record);

	// Objective-C tarafından çağrılır (ana iş parçacığı dışından da gelebilir)
	void _emit_deferred(const String &p_signal, const Variant &p_a, const Variant &p_b = Variant(), int p_argc = 1);

	HamamIOS();
	~HamamIOS();
};

} // namespace godot
