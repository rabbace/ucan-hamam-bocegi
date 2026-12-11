# iOS Geçiş Planı — Uçan Hamam Böceği

Tarih: 2026-12-07 · Başlangıç: Android 1.4.3 (kod 13), Godot 4.7.2, `gl_compatibility`

**Temel kural:** Android'i bozmamak. iOS'a özel her kod `OS.get_name() == "iOS"` (ya da `OS.has_feature("ios")`)
ile ayrılır; her fazın sonunda `tools/ci_check.gd` + Android AAB derlemesi + telefonda kısa duman testi yapılır.
Bir faz doğrulanmadan sonrakine geçilmez.

---

## Mevcut durum (kod taramasından)

| Konu | Durum | iOS'ta ne olur |
|---|---|---|
| iOS dışa aktarma ön ayarı (preset.5) | Var, Team ID boş, sürüm 1.4.2/12 | Team ID + sürüm eşitlenmeli |
| Uygulama ikonu 1024 | RGB, saydamlık yok | Uygun |
| Doku sıkıştırma | `import_etc2_astc=true` | Uygun |
| Çentik / güvenli alan | `get_display_safe_area` kullanılıyor | Dynamic Island + ana ekran çizgisiyle denenmeli |
| Titreşim | `Input.vibrate_handheld` | iOS'ta çalışır, denenmeli |
| Reklam (AdMob) | `ADS_ENABLED=false` | iOS v1 reklamsız: ATT/SKAdNetwork gerekmez |
| Satın alma | Yalnız Google Play Billing | **StoreKit arka ucu yok** |
| Paylaş | Android JavaClassWrapper | **iOS'ta çalışmaz** |
| Değerlendir | `market://` / Play bağlantısı | **App Store bağlantısı gerekli** |
| Geri tuşu | `NOTIFICATION_WM_GO_BACK_REQUEST` | iOS'ta yok, ekrandaki düğmeler yeterli olmalı |
| Mikrofon izni | Android'e özel istek kodu | iOS sistem penceresi; reddedilme durumu ele alınmalı |
| Wi-Fi'de (LAN) oyun | UDP yayını (255.255.255.255) | **Apple'ın multicast izni (entitlement) gerekli** |
| Deep link eklentisi | Android'e özel | Çevrimiçi kapalı, iOS v1'de gerekmiyor |
| "Google Play" metinleri | 11 yerde (bazıları kullanıcıya görünüyor) | **Apple 2.3.10: başka platform adı geçemez** |

---

## Faz 0 — Ön koşullar (senin yapman gerekenler)

1. **Apple Developer Program**: yıllık 99 USD, bireysel hesap. Team ID gelir.
2. **Mac erişimi** (Xcode yalnız macOS'ta çalışır), seçenekler:
   - a) Kendi Mac'in / ikinci el Mac mini M1 (en sorunsuz, simülatör + hata ayıklama)
   - b) Bulut Mac (MacinCloud vb., aylık kiralama)
   - c) Mac'siz: GitHub Actions macOS + fastlane ile Windows'tan derleyip TestFlight'a gönderme
     (en ucuzu; ama hata ayıklama zor, ilk imza kurulumu uğraştırır)
3. **Test için bir iPhone** (TestFlight ile). iPhone yoksa bir tanıdığın telefonu da TestFlight'la kullanılabilir.
4. App Store Connect: uygulama kaydı (`com.aykut.ucanhamambocegi`), **Ücretli Uygulamalar Sözleşmesi**
   (banka + vergi; satın alma için şart).

## Faz 1 — Ortak kod hazırlığı (Windows'ta, Android'e etkisiz)

1. `core/Platform.gd`: `is_android()`, `is_ios()`, `store_name()`, mağaza/değerlendirme/paylaş bağlantıları.
2. Kullanıcıya görünen "Google Play" metinlerini platforma göre seç ("mağaza" ya da App Store). 13 dil PO dosyası güncellenir.
3. `SupportHelper`: iOS'ta `itms-apps://apps.apple.com/app/id<APP_ID>?action=write-review`.
   `GameConfig.IOS_APP_ID` (App Store Connect kaydından sonra).
4. Paylaş metni: iOS'ta App Store bağlantısı (`STORE_SHARE_URL` platforma göre).
5. Mikrofon: iOS'ta izin reddedilirse kayıt ekranı sessiz kalmasın, uyarı göstersin.
6. Geri tuşu bağımlılığı: her pencerenin ekranda kapat düğmesi olduğunu ve oyunda duraklat düğmesinin
   her yerden erişilebilir olduğunu denetle (ci_check'e kural).
7. Ses oturumu: `audio/general/ios/session_category` = Ambient (sessize alma tuşuna uyar, başka müzikle karışır)
   — karar: oyun sesi sessiz modda da çalsın mı?
8. `ci_check.gd`'ye iOS kuralları: platform adı sızıntısı yok, iOS preset sürümü = Android sürümü, plist anahtarları var.

Doğrulama: ci_check yeşil → Android AAB (kod 14) → telefonda menü, satın alma, paylaş, değerlendir.

## Faz 2 — iOS'a özel servisler

1. **StoreKit satın alma**: Godot 4.7 uyumlu iOS satın alma eklentisi seçilir (godot-ios-plugins `inappstore`
   ya da StoreKit 2 GDExtension; Faz 2 başında güncel durum araştırılır). `StoreService` aynı sinyal arayüzüyle
   iOS arka ucu kazanır; ürün kimlikleri aynı kalır.
   - **"Satın Alımları Geri Yükle" düğmesi zorunlu** (Apple 3.1.1).
   - iOS v1'de reklam yoksa **"Reklamsız" ürünü iOS'ta satılmaz** (işlevsiz ürün = ret).
   - Verilmiş işlem kimlikleri `store_granted_tokens` mantığıyla saklanır.
2. **Paylaş**: UIActivityViewController eklentisi; uygun eklenti yoksa iOS v1'de paylaş düğmesi gizlenir.
3. **Wi-Fi'de oyun**: Apple'a multicast entitlement başvurusu (onay günler/haftalar sürebilir).
   Onay gelene kadar iOS'ta LAN kartı "Yakında". Kullanılmayan `NSBonjourServices` girdisi temizlenir.
4. AdMob iOS eklentisi iOS dışa aktarımına **girmez** (yoksa reklam çerçeveleri gelir, ATT/izin sorunları çıkar).

## Faz 3 — Dışa aktarma ayarları

- Team ID, sürüm 1.4.3 / build 1 (iOS kendi build numarası), minimum iOS 14 (gözden geçir: 15 önerilir).
- Cihaz ailesi: **yalnız iPhone** (iPad ekran görüntüsü ve iPad incelemesi yükü olmasın) — karar.
- Gizlilik bildirimi (PrivacyInfo.xcprivacy): Godot 4.7 preset `privacy/*` alanları; toplanan veri: yok.
- İzin metinleri (mikrofon, yerel ağ) 13 dile çevrilir (InfoPlist.strings).
- `ITSAppUsesNonExemptEncryption=false` (kayıt dosyası şifrelemesi muafiyet kapsamında).
- Açılış ekranı rengi + ikon seti.

## Faz 4 — İlk derleme ve cihaz testi

Godot → Xcode projesi → simülatör → TestFlight (dahili test). Kontrol listesi:
- 13 dil, Arapça/Farsça sağdan sola, büyük yazı ayarı
- Çentik / Dynamic Island / ana ekran çizgisi, 4.7"–6.9" ekranlar (SE, 15, 16 Pro Max)
- Dokunma gecikmesi, 60/120 Hz, ısınma, bellek, açılış süresi
- Arka plana alma / geri dönme, telefon araması, sessiz tuşu, kulaklık takma/çıkarma
- Mikrofon izni (ver / reddet / ayarlardan sonradan aç)
- Sandbox hesabıyla Kırıntı kesesi alma, geri yükleme, iptal, internet yokken
- Botlarla oyun, Günün Mutfağı, tanıtım turu, kayıt dosyası kalıcılığı (silip yeniden kurma)

## Faz 5 — App Store Connect ve inceleme

- Mağaza metinleri: `store_listings/<dil>.md` uyarlanır (Apple: ad 30, alt başlık 30, anahtar kelime 100 karakter).
- Ekran görüntüleri: 6.9" (1320×2868), ChatGPT ile iOS tarzında yeniden düzenlenir (aşağıya bak).
- **Destek URL'si zorunlu**: `docs/destek.html`. Gizlilik sayfasına iOS bölümü.
- Yaş derecelendirmesi: argo/küfür → "sık kaba mizah/küfür" işaretlenir (dürüst beyan; 13+/16+ beklenir).
- Gizlilik etiketi: "Veri toplanmıyor" (reklam kapalı, analitik yok; geri bildirim kullanıcının kendi e-postası).
- İnceleme notu: argo modu varsayılan kapalı, satın alımların nerede olduğu, LAN durumu.
- Kademeli yayın (phased release).

## Faz 6 — Sonra (AdMob hesabı açılınca)
ATT izin penceresi, SKAdNetwork listesi, UMP onay formu, gizlilik etiketinin güncellenmesi, iOS'ta "Reklamsız".

---

## Tasarım iyileştirmeleri (ChatGPT, Chrome üzerinden)

1. App Store ekran görüntüleri (iPhone 6.9" kompozit; mevcut `tools/magaza_kompozit.py` hattına girdi).
2. iOS ikonunun köşe maskesinde ve küçük boyutta okunurluğu.
3. Arayüz eleştirisi: ana menü, mağaza, ölüm kartı ekran görüntüleri ChatGPT'ye verilir, öneriler
   `el-yapimi-arayuz` çizgisiyle süzülür; uygulanacaklar ayrı ayrı onaya sunulur.
Kural: ChatGPT'ye yalnız oyun görselleri/ekran görüntüleri gider; kişisel bilgi, anahtar, kod gitmez.

## Kararlar (2026-12-07, kullanıcı)
- Derleme: **Codemagic** (bulut macOS). Godot dışa aktarımı + Xcode derlemesi + imza (App Store Connect API anahtarı)
  + TestFlight yüklemesi `codemagic.yaml` ile. Simülatörde açılış/ekran görüntüsü de Codemagic'te alınabilir.
- Apple Developer hesabı **var**; **iPhone yok** → gerçek cihaz testi için TestFlight'a bir tanıdığın iPhone'u
  eklenmeli (yayın öncesi en az bir gerçek cihaz şart; simülatör dokunma/titreşim/ses/satın almayı tam göstermez).
- LAN: iOS v1'de **"Yakında"**, multicast izni paralelde istenir.
- Yalnız iPhone, minimum iOS 15, sessiz tuşunda ses çıkmasın (Ambient).

## Durum (2026-12-07, gecmis #74)
- [x] Faz 1 kod hazırlığı (Platform.gd, App Store metinleri, LAN/Benim Lafım iOS'ta kapalı, ses oturumu, iOS ön ayarı, ci_check iOS kuralları)
- [x] Faz 3'ün bir kısmı: min iOS 15, yalnız iPhone, sürüm 1.4.3/1, plist çift anahtar temizliği; Xcode projesi Windows'ta dışa aktarılıp doğrulandı
- [x] Tasarım 1: 44 pt dokunma alanı + güvenli alan denetimi (`tools/ios_preview.gd`, üç iPhone'da 0 sorun)
- [x] Tasarım 2: yeni elenme kartı
- [ ] Android telefonda duman testi (debug APK 2026-12-08 play_teslim'de) → sonra AAB kod 14
- [x] Bundle ID `com.aykut.ucanhamambocegi` kaydı, App Store Connect kaydı (ad "Uçan Hamam Böceği: Terlik Kaç", birincil dil Türkçe, SKU ucanhamambocegi) → `IOS_APP_ID=6844635156`, Team ID `LA555S3S4T` (2026-12-08)
- [ ] Codemagic kurulumu (Faz 0/4): App Store Connect API anahtarı (kullanıcı oluşturur), kategori/yaş derecesi/gizlilik formları, AB tüccar (DSA) bilgisi
- [x] Faz 2 (gecmis #76, 2026-12-09): kendi yerel köprümüz `ios_native/` (StoreKit, paylaş, ATT, mikrofon/ses oturumu);
  Wi-Fi'de oyun iOS'ta açık (multicast izni yerine alt ağ sorgusu); Benim Lafım açık; AdMob iOS hazır ama kapalı
  (`IOS_ADS_ENABLED`), TestFlight test derlemesinde Google test reklamları; `codemagic.yaml`
- [ ] App Store Connect: Ücretli Uygulamalar Sözleşmesi (banka/vergi), uygulama içi ürünler
  (kirinti_kesesi_kucuk/orta/buyuk = Tüketilebilir, reklamsiz = Tüketilemez), iPhone'da sandbox satın alma denemesi
- [x] Faz 3 kalan (2026-12-11): izin metinleri (mikrofon, yerel ağ, ATT) 13 dilde — `tools/ios_infoplist_strings.py`, Codemagic'te
  dışa aktarmadan sonra çalışır, `tr.lproj`'u ekleyip Xcode projesine bağlar (Godot `en.lproj`'a Türkçe yazıyor, `tr.lproj` üretmiyordu).
  Ana ekran adı Android'deki gibi her dilde "Uçan Hamam Böceği". Destek URL'si: `docs/destek.html`; gizlilik sayfasına iPhone bölümü.

## ChatGPT arayüz denetimi (2026-12-07) — süzülmüş öneriler
Kaynak: ana menü, oyun, pazar, elenme kartı ekran görüntüleri. Uygulanmadı; onay bekliyor.
Puanlar (ChatGPT): kimlik 9, renk 8, hiyerarşi 6, okunurluk 6, dokunma 6, karakter sunumu 5, sonuç ekranı 5.

Uygulamaya değer (önerdiğim sıra):
1. **Ortak güvenli alan + 44 pt dokunma kuralı** — iOS için zaten gerekli (Faz 1'e eklenir). ci_check'e en küçük
   dokunma alanı kuralı.
2. **Elenme kartı**: üstteki boşluğa böceğin elenme görseli + elenme nedenine göre esprili başlık; skor büyük,
   Rekor ve Kırıntı yan yana kutu; "Tekrar Dene" tam genişlik ve en büyük düğme; Paylaş + Ana Menü altta ikincil;
   görev ilerlemesi çubukla.
3. **HUD**: skor daha büyük ve kalın dış çizgili; "Yeni komşu" bildirimi daha ince bant ve kısa süre
   (oyun alanını kapatmasın); KÜÇÜL/YETENEK düğmeleri en az 56–64 pt, aralarında boşluk, bekleme halkası.
4. **Ana menü**: seçili böcek daha büyük; "Basılı tut: Arkadaşlarla" gizli etkileşimi yerine görünür ikincil düğme;
   üstteki "Çevrimiçi mod yakında" yazısı Arkadaşlar'a taşınır.
5. **Pazar**: karakter görselleri büyük, durumlar (seçili / sahip / alınabilir / kilitli) belirgin, kısa yetenek
   satırı; Kırıntı yalnız üst panelde; "Alımları Geri Yükle" Paketler sekmesine (iOS'ta erişilebilir kalmalı).

Almadıklarım: ChatGPT'nin verdiği hex paleti (mevcut GameConfig renkleri korunur, yalnız elenme kırmızısı
koyulaştırılabilir), arka planın doygunluğunu düşürme (önce oyun içinde denenmeli), analitik/KPI önerileri
(analitik yok, gizlilik etiketi "veri toplanmıyor" kalsın).

## Codemagic (2026-12-09)
- Repo: GitHub rabbace/ucan-hamam-bocegi, `codemagic.yaml` kökte. İş akışları: `ios-testflight` (test reklamlı, incelemeye
  gönderilmez), `ios-appstore` (mağaza).
- Gerekenler (Codemagic arayüzü): Team integrations > Developer Portal'da App Store Connect API anahtarı; adı yaml'daki
  `integrations.app_store_connect` ile aynı olmalı ("Ucan Hamam ASC"). Code signing identities: App Store dağıtım
  sertifikası + com.aykut.ucanhamambocegi App Store profili (Codemagic API anahtarıyla oluşturup çekebilir).
- Derleme: Godot 4.7.2 macOS + iOS şablonu indirilir, `ios_native/build_ios.sh` (scons + godot-cpp), Godot dışa aktarma,
  `xcode-project use-profiles`, `build-ipa`, TestFlight yüklemesi. Derleme numarası TestFlight'taki son + 1.
