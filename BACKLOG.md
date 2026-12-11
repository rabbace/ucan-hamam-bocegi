# Yapılacaklar — Uçan Hamam Böceği

Yeni istekler buraya eklenir; yapılınca `gecmis.md`'ye taşınır.

## Oyun / arayüz


## iOS (IOS_GECIS.md'den)

- TestFlight: test bilgileri + 2 dış test kişisi eklendi (2026-12-11); derleme #2'nin beta incelemesi ve iPhone'da duman testi.
- App Store Connect: Ücretli Uygulamalar Sözleşmesi, 4 uygulama içi ürün, sandbox satın alma denemesi.
- Mağaza metinleri, 6.9" ekran görüntüleri, yaş derecesi ve gizlilik formları.

## Ses
- Veo hakkı açılınca viral tarzda sesleri Gemini'ye ürettir, sentezle üretilen 22 efektin yerine koy.

## Android
- Play üretim onayı (başvuru 2026-12-07).
- Boyut (2026-12-11 ölçüm): oyun verisi (.pck) ~60 MB, Play AAB indirmesi tahmini ~90 MB (sınır 200 MB, sorun yok). 231 MB yalnız debug + iki mimarili test APK'sıydı; test APK artık yalnız arm64. İstenirse büyük arka planlar kayıplı WebP'ye çevrilerek ~20 MB daha kazanılabilir (görsel kontrol gerekir).
