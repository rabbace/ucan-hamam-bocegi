# Yapılacaklar — Uçan Hamam Böceği

Yeni istekler buraya eklenir; yapılınca `gecmis.md`'ye taşınır.

## Oyun / arayüz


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
