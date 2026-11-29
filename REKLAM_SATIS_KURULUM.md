# Reklam ve Satın Alma: Yayın Öncesi Kurulum

Kod hazır (gecmis #57). Kalan işler senin hesaplarında yapılır. Sırayla git.

## 1. AdMob hesabını geri açmak

Önce nedenini öğren: AdMob'a (https://admob.google.com) aynı Google hesabıyla gir ve ekrandaki uyarıyı oku. Gmail'de "AdMob" ya da "AdSense" diye ara; kapatma e-postası gelmiş olabilir.

| Ekranda / e-postada ne yazıyor | Ne yapmalı |
| :--- | :--- |
| Hesap **devre dışı bırakıldı (deaktive)**: 6 ay hiç reklam gösterilmedi | AdMob'a gir, kutuyu işaretle, **Reactivate account**'a bas, telefon doğrulaması yap. Genelde 24 saat içinde açılır. "Geri yüklenemez" diyorsa aynı e-postayla **yeni** AdMob hesabı açabilirsin. |
| **Geçersiz trafik** (invalid traffic) yüzünden kapatıldı | Tek yol itiraz: https://support.google.com/adsense/troubleshooter/2707037 . Google'ın kuralına göre bu durumda yeni hesap açmak **yasak** (başka Google hesabıyla da). İtiraz sonucu kesindir, tekrar itiraz genelde dikkate alınmaz. |
| **Politika ihlali** yüzünden kapatıldı | İtiraz formu: https://support.google.com/admob/contact/appeal_account_disable . Önce ihlali düzelttiğini açıkça yaz. |
| Hesabı **kendin kapattıysan** | AdMob'a girip yeniden kaydolmayı dene. Olmazsa yeni hesap açabilirsin (bir kişinin aynı anda tek AdMob hesabı olabilir). |

Not: AdMob, AdSense kurallarına bağlıdır; AdSense hesabın kapalıysa AdMob da açılmaz.

**Hesap açılamazsa bile oyun yayına çıkabilir.** Gerçek kimlik girilmedikçe yayın sürümünde reklam yüklenmez: ödüllü butonlar gizlenir, geçiş reklamı hiç çıkmaz. Satın almalar ise AdMob'dan bağımsız çalışır.

## 2. AdMob'da uygulama ve reklam birimleri

1. AdMob > Uygulamalar > Uygulama ekle > Android > "Uygulama Google Play'de listelendi mi?" Uygulama üretimde yayında değilse **Hayır** de. Paket adı: `com.aykut.ucanhamambocegi`.
2. Uygulama ayarlarında **App ID** görünür (`ca-app-pub-XXXXXXXX~YYYYYYYY`).
3. Reklam birimleri: **Ödüllü** (adı: odullu) ve **Geçiş** (adı: gecis). Her birinin kimliği `ca-app-pub-XXXXXXXX/ZZZZZZZZ` biçimindedir.
4. Ödeme bilgilerini ve kimlik doğrulamasını tamamla; doğrulanmayan hesapta uygulamalar "Hazırlanıyor" durumunda bekler.
5. **app-ads.txt** (yeni uygulamalar için zorunlu): AdMob sana bir satır verir. Bu satırı geliştirici web sitenin köküne `app-ads.txt` olarak koy, aynı siteyi Play Console > Mağaza ayarları > İletişim bilgileri > Web sitesi alanına yaz. GitHub Pages kullanıyorsan site kökü `https://rabbace.github.io/` olmalı (ayrı bir `rabbace.github.io` deposu gerekir; proje alt klasörü sayılmaz).
6. Uygulama üretimde yayınlanınca AdMob'da mağazaya bağla, sonra "inceleme iste". İnceleme genelde 2-3 gün sürer, bu sürede reklam sınırlı gösterilir.

## 3. Kimlikleri koda yazmak (3 yer)

- `data/GameConfig.gd`:
  - `ADMOB_APP_ID` = App ID
  - `REWARDED_ID` = ödüllü birim kimliği
  - `INTERSTITIAL_ID` = geçiş birim kimliği
- `project.godot` > `[admob]` bölümüne: `general/android/app_id="ca-app-pub-...~..."` (manifest buradan üretilir; Godot editöründe Proje Ayarları > Admob > General > Android > App Id).

Debug sürüm her zaman Google'ın **test** reklamlarını kullanır. **Kendi gerçek reklamına asla tıklama**: hesabın tekrar kapanmasının en sık nedeni budur.

## 4. Play Console: uygulama içi ürünler

Play Console > Para kazanma > Ürünler > Uygulama içi ürünler. Kimlikler kodla **birebir** aynı olmalı:

| Ürün kimliği | Tür | Verdiği | Önerilen fiyat |
| :--- | :--- | :--- | :--- |
| `kirinti_kesesi_kucuk` | Tüketilebilir | +1.500 Kırıntı | ~₺49,99 |
| `kirinti_kesesi_orta` | Tüketilebilir | +4.000 Kırıntı | ~₺99,99 |
| `kirinti_kesesi_buyuk` | Tüketilebilir | +10.000 Kırıntı | ~₺199,99 |
| `reklamsiz` | Kalıcı (tek sefer) | Maç arası reklamlar kalkar | ~₺79,99 |

Fiyatlar öneridir; kararı sen verirsin. Ürünleri "Etkin" yap.

Böcek ve kostümler her zaman Kırıntıyla alınır. Kırıntı yetmeyince Pazar kendiliğinden Paketler sekmesini açar.

Ürün oluşturabilmek için Play Console'da bir **ödeme profili** (merchant) bağlı olmalı: Ayarlar > Ödeme profili.

**Test:** Play Console > Ayarlar > Lisans testi'ne kendi Gmail'ini ekle. Kapalı test kanalından yüklediğin sürümde satın alma "test kartı" ile ücretsiz denenir. Ürünler ancak Play'e en az bir kez yüklenmiş bir AAB varken görünür.

## 5. Play Console formları (reklam + satın alma eklenince)

- **Reklam içeriyor mu?** > Evet (Uygulama içeriği > Reklamlar).
- **Veri güvenliği**: AdMob SDK nedeniyle "Cihaz veya diğer kimlikler (reklam kimliği)", "Uygulama etkileşimleri", "Hata kayıtları/tanılama", "Yaklaşık konum" toplanır ve **reklam / analiz** amacıyla Google ile paylaşılır. Satın alma geçmişi Google Play tarafından işlenir.
- **Reklam kimliği beyanı**: Evet, reklam için kullanılıyor.
- **Hedef kitle**: 13+ ya da 16+ (çocukları kapsamıyor). Gizlilik sayfası 16+ diyor; ikisi tutarlı olsun.
- **Gizlilik politikası**: `docs/gizlilik.html` reklam ve satın alma bölümleriyle güncellendi. Yayınlamak için push gerekiyor (GitHub Pages).

## 6. AB onay penceresi (GDPR)

AdMob > Gizlilik ve mesajlaşma > **Avrupa yönetmelikleri** mesajı oluştur ve yayınla. Oyun açılışta bu formu kendisi gösterir (yalnızca AB/İngiltere/İsviçre'deki oyuncular görür). Mesaj yayınlanmazsa form çıkmaz ve AB'de reklam geliri düşer.
