# Yapılacaklar — Uçan Hamam Böceği

Yeni istekler buraya eklenir; yapılınca `gecmis.md`'ye taşınır.

## Oyun / arayüz

- ✅ (1.4.5) Kaldığın yerden devam: tek oyunculu koşu arka plana alınınca/kapanınca/güncellemede kaybolmaz; kayıt dosyalarına sürüm + göç (2026-12-14, kullanıcı isteği)

- ✅ (1.4.5) Paylaşım/çizgi roman görselinin alt şeridi (logo + "Google Play: Uçan Hamam Böceği") eski uygulama adını kullanıyor; yeni ad "Uçan Hamam Böceği: Terlik Kaç" ve iOS/App Store bilgisi ile güncelle. Aynı eski adın geçtiği diğer yerleri de tara: paylaşım kartı, intro, menü, mağaza görselleri (2026-12-12, kullanıcı isteği)
- ✅ (1.4.5: ortak "Oyuncu Sv." + kartta ayrı "Böcek Sv.") Hangi böceği seçersem seçeyim seviye aynı kalıyor: seviye/ilerleme karakterden bağımsız görünüyor; karakter başına seviye mi olsun yoksa ortak mı, karar verip ekranlarda tutarlı göster (2026-12-12, kullanıcı isteği)
- ✅ (1.4.5: ui/KeyboardAvoider; telefonda denenecek) Ekran klavyesi yazı alanını kapatıyor: Ana menüde isim yazarken isim alanı (MainMenu.gd name_input) klavyenin altında kalıyor. Kodda DisplayServer.virtual_keyboard_get_height() kullanan hiçbir yer yok; FriendsUi.gd'deki kod/isim alanları ve MainMenu'deki ip/kod/host alanları da aynı sorunu yaşayabilir. Çözüm: odaklanan LineEdit için klavye yüksekliğini her karede okuyan tek bir yardımcı (ör. ui/KeyboardAvoider) yaz; alan klavyenin üstünde kalacak kadar ilgili paneli yukarı kaydır, klavye kapanınca geri al. Android ve iOS'ta test et. Bir sonraki büyük güncellemeyle yayınlanacak (Ölüm Karesi kostüm/dondurma düzeltmesi de o güncellemede iOS 1.4.5 olarak çıkacak). (2026-12-14, kullanıcı isteği)
- ✅ (1.4.5: rozet portre ile ad arasında kendi satırında) Böcekler sayfasında (1.4.5 test APK'sı) kart üstündeki yazılar karakteri kapatıyor: mor "Böcek Sv. N" rozeti böceğin başının/yüzünün üstüne biniyor, "ARANIYOR"/"SEÇİLİ!" damgalarıyla üst üste yığılıyor (Klasik, Duktur, Halay Başı kartlarında belirgin). Rozeti karakterin dışına al (ör. kartın alt köşesi ya da isim satırının yanı), damgayla çakışmasın; CharacterCard.gd _stamp_layer / BugLevelBadge. Lobi ve diğer kart kullanımlarına da bak. (2026-12-14, kullanıcı isteği, ekran görüntüsüyle)
- ✅ (1.4.5: logo en küçük boyu sıfırlandı + boşluk) Ölüm Karesi alt şeridinde logo "Google Play: Uçan Hamam Böceği: Terlik Kaç" yazısının üstüne biniyor (1.4.5 test APK'sı). Neden bulundu: Logo.tscn'de custom_minimum_size = 480x144; DeathComicCard._add_strip logoya genişliğin %34'ünü (~340 px) veriyor ama en küçük boy yüzünden logo 480 px çiziliyor. Çözüm: _add_strip'te logo.custom_minimum_size = Vector2.ZERO (+ logo ile yazı arasına küçük boşluk); ci_check'e logo sağ kenarı ≤ bağlantı yazısı sol kenarı testi. Hud paylaşım kartı 800 px verdiği için etkilenmiyor. (2026-12-14, kullanıcı isteği, ekran görüntüsüyle)

## 1.4.7 (2026-12-21, Claude + ChatGPT tasarım/pazarlama kararı)
- ~~Kostümlerin farklı yetenekleri olsun~~ **1. adım 1.4.7'de yapıldı** (13 Pazar kostümü süre/bekleme takası, kostüm denemesi, yetenek açıklamaları düzeltildi). Tasarım: ChatGPT P4 "Ucan-Hamam-Bocegi-1.4.7-Kostum-Yetenekleri.md".
- **Sonraki sürüm (1.4.8'e girmedi): 13 Ustalık kostümü varyantı** (ChatGPT P4 tablo 5: Klasik Altın kıl payı iadesi, Diva Erik tek temas, Duktur Lavanta temiz geçiş iadesi, Halay Fıstık erken kapatma, Plaza Altın iki geçit %15, Usta Okyanus çift kırma, Emlakçı Kömür geçit merkezine %50/90 px, Siber Gece kutu çekimi 140 px, Yurt Gül tek darbe kısa kalkan, Dayı Zeytin erken bitiş, Taraftar Mercan iki çift koruma, Saftirik Okyanus 0,35 sn gecikme, Deli Zümrüt iki pencere). Ustalık edinimi o böcekle Sv. 6. Önce 1.4.7 Pazar takasının denge verisi (LocalStats) okunur; Plaza Mercan'ın geçit genişletme sürümü de burada. Kalkan kaynağı ayrımı + ölüm temizliği testleri şart. [L]
- Kostüm sistemi: her böceğe 1 Pazar (Kırıntı/parça/seviye hediyesiyle, oyuncu seçer) + 1 Ustalık kostümü (o böcekle Böcek Sv. 6'da kazanılır, satılmaz); kazanılan kostüm lobide/elenme kartında/paylaşımda rozetle. Parça, hesap seviyesi ve Gümüş Albüm ödülü oyuncunun seçtiği Pazar kostümüne gider. Kayıt göçü (eski 26 anahtar korunur). Sv. 4'ten erken açma koşulları sonraki adım. [L]
- Unvan seçimi ve görünürlüğü (lobi, elenme kartı, paylaşım). [M]
- Böcek seçiminde bilgi bandı (Sv., zorluk bazlı rekor, sıradaki hedef); rakip kartında yerel seviyenin gösterilmemesi (E2). [M]
- Seviye atlama kutlamasını güçlendir (çerçeve/ödül görünür). [M]
- Sistem puan istemi: Play In-App Review + StoreKit, 3 maç günü + 15 maç sonrası sakin menü anı. [L]
- Birleşik elenme kartı + "Arkadaşıma meydan oku" önizlemesi; share_card görevi "paylaşmaya hazırla" (E8). [L]
- Görev çeşitliliği: son 2 günün görevleri tekrar gelmez, en az 2 solo görev, reklamsız 1 değişim. [M]
- İsteğe bağlı akşam seri hatırlatması (yerel bildirim pilotu, Android + iOS eklenti). [L]

## Pazarlama (2026-12-21)
- Play ikonunu iOS'taki yeni ikonla değiştir (Play'de hâlâ eski; Antigravity API düzenlemesi taslağı ezdi).
- İlk 3 mağaza görseli: "Bir dokunuş. Kıl payı!" / "Annem geldi. Küçül!" / "Aynı parkur. 38'i geçebilir misin?"; 22 sn Play videosu; haftalık WhatsApp Durumu.
- "Diğer uygulamalarımız": iOS'ta Secde gizle (App Store'da yok), 4 metni 12 dile çevir, Secde adını Play'deki adla eşitle.

## Bağlılık (2026-12-12, Claude + ChatGPT + Gemini, 2. tur)
- ✅ Dirilme skora bağlı: 1. = clamp(⌈skor×0,5⌉; 5; 40), 2. = clamp(⌈skor×0,8⌉; 20; 100), günde 1 ücretsiz (ChatGPT evet, Gemini "reklam gelirini keser" dedi; reklam henüz kapalı, sonra izlenir).
1. ✅ (1.4.5) Arkadaşına Meydan Oku: paylaşılabilir parkur kodu (tohum), farklı cihaz ve zamanda aynı parkur; elenme kartında "kodu gönder". [M] (ChatGPT)
2. ✅ (1.4.5) Maç içi mikro hedef: isteğe bağlı küçük hedefler (art arda 3 yakın kaçış vb.), unvan/ustalık ilerlemesi. [S] (ChatGPT, Gemini "yakın kaçış hedefi")
3. ✅ (1.4.5) Haftalık Boss Mutfağı: özel terlik desenli haftalık parkur, bitirince koleksiyon rozeti. [M] (ChatGPT)
4. ✅ (1.4.5) Günün Mutfağı'na bronz/gümüş/altın hedef (15/30/50 Kırıntı). [S] (ChatGPT 1. tur)
5. ✅ (1.4.5) Wi-Fi rakip karnesi: kişiye karşı galibiyet geçmişi, rövanş serisi (Böcek Ligi'nin küçük hali). [M] (ikisi de)
- ✅ (1.4.5) Kişisel istatistik: toplam yakın kaçış sayacı, en iyi seri çizgisi. [S] (Gemini)

## Rekabet (2026-12-12, Claude + ChatGPT + Gemini ortak karar)

1. ✅ Böcek gelişiminin bekleme süresi avantajı çok oyunculuda kapalı (üçü de "adaletsiz" dedi). [S]
2. ✅ Şampiyonun Tacı: önceki maçın kazananı lobide ve maçta taç taşır, herkesin hedefi olur. [S]
3. ✅ Unvanları genişlet: mevcut 5 unvana (Mahallenin Kralı, Çığlık Ustası, Baş Belası, Terlik Mıknatısı, İntikam Meleği) Ezeli Düşman, Kıl Payı Kurtulan vb. [S]
4. ✅ Seri şampiyonası: lobi oturum puanını 3/5/7 maçlık kupaya çevir, son maçta kupa töreni. [S–M]
5. ✅ Sataşma tepkileri: sataşma yiyen böcekte komik yüz/ses + kısa sarsıntı. [M]
6. Kalıcı Böcek Ligi (2. güncelleme): 30 günlük arkadaş ligi, rakip karnesi; maç ID'siyle cihazlar arası senkron, botlar sayılmaz (1.+5, 2.+3, 3.+1). Sunucusuz hile tamamen önlenemez. [L]
- Ayrışanlar: intikam bonusu (Gemini evet, ChatGPT hayır), tahmin bahsi, rövanşta böcek değişim zorunluluğu (ChatGPT itiraz), 2'ye 2 takım (Gemini: 2-4 kişide takılır).
- Play Games / Game Center skor tabloları iOS–Android ortak değil; yalnız tek oyunculu rekor için düşünülebilir.

## iOS (IOS_GECIS.md'den)

- TestFlight: test bilgileri + 2 dış test kişisi eklendi (2026-12-11); derleme #2'nin beta incelemesi ve iPhone'da duman testi.
- App Store Connect: Ücretli Uygulamalar Sözleşmesi, 4 uygulama içi ürün, sandbox satın alma denemesi.
- Mağaza metinleri, 6.9" ekran görüntüleri, yaş derecesi ve gizlilik formları.

## Ses
- Veo hakkı açılınca viral tarzda sesleri Gemini'ye ürettir, sentezle üretilen 22 efektin yerine koy.

## Android
- Play üretim onayı (başvuru 2026-12-07).
- Boyut (2026-12-11 ölçüm): oyun verisi (.pck) ~60 MB, Play AAB indirmesi tahmini ~90 MB (sınır 200 MB, sorun yok). 231 MB yalnız debug + iki mimarili test APK'sıydı; test APK artık yalnız arm64. İstenirse büyük arka planlar kayıplı WebP'ye çevrilerek ~20 MB daha kazanılabilir (görsel kontrol gerekir).
