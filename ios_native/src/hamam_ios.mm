// Uçan Hamam Böceği — iOS yerel köprüsü. Açıklama: hamam_ios.h

#include "hamam_ios.h"

#include <godot_cpp/classes/engine.hpp>
#include <godot_cpp/core/class_db.hpp>

#import <AVFoundation/AVFoundation.h>
#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import <Foundation/Foundation.h>
#import <StoreKit/StoreKit.h>
#import <UIKit/UIKit.h>

using namespace godot;

static NSString *to_ns(const String &s) {
	NSString *r = [NSString stringWithUTF8String:s.utf8().get_data()];
	return r ? r : @"";
}

static String to_gd(NSString *s) {
	if (s == nil) {
		return String();
	}
	return String::utf8([s UTF8String]);
}

// ---------------------------------------------------------------------------- StoreKit gözlemcisi

@interface HamamStoreObserver : NSObject <SKPaymentTransactionObserver, SKProductsRequestDelegate>
@property(nonatomic, strong) NSMutableDictionary<NSString *, SKProduct *> *products;
@property(nonatomic, strong) NSMutableDictionary<NSString *, SKPaymentTransaction *> *unfinished;
@property(nonatomic, strong) NSMutableSet<SKProductsRequest *> *requests;
@end

@implementation HamamStoreObserver

- (instancetype)init {
	self = [super init];
	if (self) {
		_products = [NSMutableDictionary dictionary];
		_unfinished = [NSMutableDictionary dictionary];
		_requests = [NSMutableSet set];
	}
	return self;
}

+ (NSString *)formatPrice:(SKProduct *)p {
	NSNumberFormatter *f = [[NSNumberFormatter alloc] init];
	f.numberStyle = NSNumberFormatterCurrencyStyle;
	f.locale = p.priceLocale;
	NSString *s = [f stringFromNumber:p.price];
	return s ? s : @"";
}

+ (Dictionary)describe:(SKPaymentTransaction *)t {
	Dictionary d;
	d["product_id"] = to_gd(t.payment.productIdentifier);
	d["transaction_id"] = to_gd(t.transactionIdentifier);
	NSString *orig = t.originalTransaction ? t.originalTransaction.transactionIdentifier : t.transactionIdentifier;
	d["original_id"] = to_gd(orig);
	String state = "purchasing";
	switch (t.transactionState) {
		case SKPaymentTransactionStatePurchased:
			state = "purchased";
			break;
		case SKPaymentTransactionStateRestored:
			state = "restored";
			break;
		case SKPaymentTransactionStateDeferred:
			state = "deferred";
			break;
		case SKPaymentTransactionStateFailed:
			state = "failed";
			break;
		default:
			break;
	}
	d["state"] = state;
	d["cancelled"] = t.error != nil && t.error.code == SKErrorPaymentCancelled;
	d["error"] = t.error ? to_gd(t.error.localizedDescription) : String();
	d["error_code"] = t.error ? (int64_t)t.error.code : (int64_t)0;
	return d;
}

- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response {
	Array list;
	for (SKProduct *p in response.products) {
		self.products[p.productIdentifier] = p;
		Dictionary d;
		d["id"] = to_gd(p.productIdentifier);
		d["price"] = to_gd([HamamStoreObserver formatPrice:p]);
		d["title"] = to_gd(p.localizedTitle);
		list.append(d);
	}
	PackedStringArray invalid;
	for (NSString *s in response.invalidProductIdentifiers) {
		invalid.append(to_gd(s));
	}
	HamamIOS *h = HamamIOS::get_singleton();
	if (h) {
		h->_emit_deferred("products_received", list, invalid, 2);
	}
}

- (void)request:(SKRequest *)request didFailWithError:(NSError *)error {
	HamamIOS *h = HamamIOS::get_singleton();
	if (h) {
		h->_emit_deferred("products_failed", to_gd(error.localizedDescription));
	}
}

- (void)requestDidFinish:(SKRequest *)request {
	if ([request isKindOfClass:[SKProductsRequest class]]) {
		[self.requests removeObject:(SKProductsRequest *)request];
	}
}

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray<SKPaymentTransaction *> *)transactions {
	HamamIOS *h = HamamIOS::get_singleton();
	for (SKPaymentTransaction *t in transactions) {
		switch (t.transactionState) {
			case SKPaymentTransactionStatePurchasing:
				continue;
			case SKPaymentTransactionStateFailed:
				// Başarısız işlem hemen kapatılmalı; ödül yok
				[queue finishTransaction:t];
				break;
			case SKPaymentTransactionStatePurchased:
			case SKPaymentTransactionStateRestored:
				// Ödül verilene kadar açık kalır: oyun çökse bile bir sonraki açılışta yeniden gelir
				if (t.transactionIdentifier) {
					self.unfinished[t.transactionIdentifier] = t;
				}
				break;
			default:
				break;
		}
		if (h) {
			h->_emit_deferred("transaction_updated", [HamamStoreObserver describe:t]);
		}
	}
}

- (void)paymentQueueRestoreCompletedTransactionsFinished:(SKPaymentQueue *)queue {
	HamamIOS *h = HamamIOS::get_singleton();
	if (h) {
		h->_emit_deferred("restore_finished", true, String(), 2);
	}
}

- (void)paymentQueue:(SKPaymentQueue *)queue restoreCompletedTransactionsFailedWithError:(NSError *)error {
	HamamIOS *h = HamamIOS::get_singleton();
	if (h) {
		bool cancelled = error.code == SKErrorPaymentCancelled;
		h->_emit_deferred("restore_finished", false, cancelled ? String("cancelled") : to_gd(error.localizedDescription), 2);
	}
}

@end

// ---------------------------------------------------------------------------- Yardımcılar

static UIViewController *top_view_controller() {
	UIWindow *window = nil;
	for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
		if (![scene isKindOfClass:[UIWindowScene class]]) {
			continue;
		}
		for (UIWindow *w in ((UIWindowScene *)scene).windows) {
			if (w.isKeyWindow) {
				window = w;
				break;
			}
		}
		if (window == nil && ((UIWindowScene *)scene).windows.count > 0) {
			window = ((UIWindowScene *)scene).windows.firstObject;
		}
		if (window) {
			break;
		}
	}
	UIViewController *vc = window.rootViewController;
	while (vc.presentedViewController) {
		vc = vc.presentedViewController;
	}
	return vc;
}

// ---------------------------------------------------------------------------- HamamIOS

HamamIOS *HamamIOS::singleton = nullptr;

HamamIOS *HamamIOS::get_singleton() {
	return singleton;
}

HamamIOS::HamamIOS() {
	singleton = this;
	HamamStoreObserver *obs = [[HamamStoreObserver alloc] init];
	observer = (__bridge_retained void *)obs;
	[[SKPaymentQueue defaultQueue] addTransactionObserver:obs];
}

HamamIOS::~HamamIOS() {
	if (observer) {
		HamamStoreObserver *obs = (__bridge_transfer HamamStoreObserver *)observer;
		[[SKPaymentQueue defaultQueue] removeTransactionObserver:obs];
		observer = nullptr;
	}
	if (singleton == this) {
		singleton = nullptr;
	}
}

void HamamIOS::_emit_deferred(const String &p_signal, const Variant &p_a, const Variant &p_b, int p_argc) {
	if (p_argc >= 2) {
		call_deferred("emit_signal", p_signal, p_a, p_b);
	} else {
		call_deferred("emit_signal", p_signal, p_a);
	}
}

bool HamamIOS::can_make_payments() const {
	return [SKPaymentQueue canMakePayments];
}

void HamamIOS::request_products(const PackedStringArray &p_ids) {
	HamamStoreObserver *obs = (__bridge HamamStoreObserver *)observer;
	NSMutableSet *set = [NSMutableSet set];
	for (int i = 0; i < p_ids.size(); i++) {
		[set addObject:to_ns(p_ids[i])];
	}
	SKProductsRequest *req = [[SKProductsRequest alloc] initWithProductIdentifiers:set];
	req.delegate = obs;
	[obs.requests addObject:req];
	[req start];
}

bool HamamIOS::purchase(const String &p_product_id) {
	HamamStoreObserver *obs = (__bridge HamamStoreObserver *)observer;
	SKProduct *p = obs.products[to_ns(p_product_id)];
	if (p == nil || ![SKPaymentQueue canMakePayments]) {
		return false;
	}
	[[SKPaymentQueue defaultQueue] addPayment:[SKPayment paymentWithProduct:p]];
	return true;
}

void HamamIOS::restore_purchases() {
	[[SKPaymentQueue defaultQueue] restoreCompletedTransactions];
}

void HamamIOS::finish_transaction(const String &p_transaction_id) {
	HamamStoreObserver *obs = (__bridge HamamStoreObserver *)observer;
	NSString *key = to_ns(p_transaction_id);
	SKPaymentTransaction *t = obs.unfinished[key];
	if (t == nil) {
		// Gözlemci kaydından önce gelmiş olabilir: kuyrukta ara
		for (SKPaymentTransaction *q in [SKPaymentQueue defaultQueue].transactions) {
			if ([q.transactionIdentifier isEqualToString:key]) {
				t = q;
				break;
			}
		}
	}
	if (t != nil && t.transactionState != SKPaymentTransactionStatePurchasing) {
		[[SKPaymentQueue defaultQueue] finishTransaction:t];
	}
	[obs.unfinished removeObjectForKey:key];
}

Array HamamIOS::pending_transactions() const {
	Array out;
	for (SKPaymentTransaction *t in [SKPaymentQueue defaultQueue].transactions) {
		if (t.transactionState == SKPaymentTransactionStatePurchased || t.transactionState == SKPaymentTransactionStateRestored) {
			out.append([HamamStoreObserver describe:t]);
		}
	}
	return out;
}

bool HamamIOS::share(const String &p_text, const String &p_image_path) {
	UIViewController *root = top_view_controller();
	if (root == nil) {
		return false;
	}
	NSMutableArray *items = [NSMutableArray array];
	if (!p_image_path.is_empty()) {
		UIImage *img = [UIImage imageWithContentsOfFile:to_ns(p_image_path)];
		if (img) {
			[items addObject:img];
		}
	}
	if (!p_text.is_empty()) {
		[items addObject:to_ns(p_text)];
	}
	if (items.count == 0) {
		return false;
	}
	UIActivityViewController *vc = [[UIActivityViewController alloc] initWithActivityItems:items applicationActivities:nil];
	vc.completionWithItemsHandler = ^(UIActivityType type, BOOL completed, NSArray *returned, NSError *error) {
		HamamIOS *h = HamamIOS::get_singleton();
		if (h) {
			h->_emit_deferred("share_finished", (bool)completed);
		}
	};
	if (vc.popoverPresentationController) {
		vc.popoverPresentationController.sourceView = root.view;
		vc.popoverPresentationController.sourceRect = CGRectMake(CGRectGetMidX(root.view.bounds), CGRectGetMidY(root.view.bounds), 1, 1);
		vc.popoverPresentationController.permittedArrowDirections = 0;
	}
	[root presentViewController:vc animated:YES completion:nil];
	return true;
}

int HamamIOS::tracking_status() const {
	if (@available(iOS 14, *)) {
		return (int)[ATTrackingManager trackingAuthorizationStatus];
	}
	return -1;
}

void HamamIOS::request_tracking() {
	if (@available(iOS 14, *)) {
		[ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
			HamamIOS *h = HamamIOS::get_singleton();
			if (h) {
				h->_emit_deferred("tracking_finished", (int)status);
			}
		}];
		return;
	}
	_emit_deferred("tracking_finished", -1);
}

int HamamIOS::record_permission() const {
	AVAudioSessionRecordPermission p = [[AVAudioSession sharedInstance] recordPermission];
	if (p == AVAudioSessionRecordPermissionGranted) {
		return 2;
	}
	if (p == AVAudioSessionRecordPermissionDenied) {
		return 1;
	}
	return 0;
}

void HamamIOS::request_record_permission() {
	[[AVAudioSession sharedInstance] requestRecordPermission:^(BOOL granted) {
		HamamIOS *h = HamamIOS::get_singleton();
		if (h) {
			h->_emit_deferred("record_permission_finished", (bool)granted);
		}
	}];
}

bool HamamIOS::set_audio_session(bool p_record) {
	AVAudioSession *s = [AVAudioSession sharedInstance];
	NSError *err = nil;
	BOOL ok;
	if (p_record) {
		// Kayıt sırasında ses kulaklık hoparlörüne değil ana hoparlöre gitsin
		ok = [s setCategory:AVAudioSessionCategoryPlayAndRecord
						mode:AVAudioSessionModeDefault
					 options:AVAudioSessionCategoryOptionDefaultToSpeaker | AVAudioSessionCategoryOptionMixWithOthers | AVAudioSessionCategoryOptionAllowBluetoothA2DP
					   error:&err];
	} else {
		// Sessiz tuşuna uyar, başka uygulamanın müziğiyle karışır
		ok = [s setCategory:AVAudioSessionCategoryAmbient error:&err];
	}
	if (ok) {
		[s setActive:YES error:nil];
	}
	return ok;
}

void HamamIOS::_bind_methods() {
	ClassDB::bind_method(D_METHOD("can_make_payments"), &HamamIOS::can_make_payments);
	ClassDB::bind_method(D_METHOD("request_products", "ids"), &HamamIOS::request_products);
	ClassDB::bind_method(D_METHOD("purchase", "product_id"), &HamamIOS::purchase);
	ClassDB::bind_method(D_METHOD("restore_purchases"), &HamamIOS::restore_purchases);
	ClassDB::bind_method(D_METHOD("finish_transaction", "transaction_id"), &HamamIOS::finish_transaction);
	ClassDB::bind_method(D_METHOD("pending_transactions"), &HamamIOS::pending_transactions);
	ClassDB::bind_method(D_METHOD("share", "text", "image_path"), &HamamIOS::share);
	ClassDB::bind_method(D_METHOD("tracking_status"), &HamamIOS::tracking_status);
	ClassDB::bind_method(D_METHOD("request_tracking"), &HamamIOS::request_tracking);
	ClassDB::bind_method(D_METHOD("record_permission"), &HamamIOS::record_permission);
	ClassDB::bind_method(D_METHOD("request_record_permission"), &HamamIOS::request_record_permission);
	ClassDB::bind_method(D_METHOD("set_audio_session", "record"), &HamamIOS::set_audio_session);

	ADD_SIGNAL(MethodInfo("products_received", PropertyInfo(Variant::ARRAY, "products"), PropertyInfo(Variant::PACKED_STRING_ARRAY, "invalid_ids")));
	ADD_SIGNAL(MethodInfo("products_failed", PropertyInfo(Variant::STRING, "message")));
	ADD_SIGNAL(MethodInfo("transaction_updated", PropertyInfo(Variant::DICTIONARY, "transaction")));
	ADD_SIGNAL(MethodInfo("restore_finished", PropertyInfo(Variant::BOOL, "ok"), PropertyInfo(Variant::STRING, "message")));
	ADD_SIGNAL(MethodInfo("share_finished", PropertyInfo(Variant::BOOL, "completed")));
	ADD_SIGNAL(MethodInfo("tracking_finished", PropertyInfo(Variant::INT, "status")));
	ADD_SIGNAL(MethodInfo("record_permission_finished", PropertyInfo(Variant::BOOL, "granted")));
}
