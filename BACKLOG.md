# Yapılacaklar — Uçan Hamam Böceği

Yeni istekler buraya eklenir; yapılınca `gecmis.md`'ye taşınır.

## Oyun / arayüz (2026-12-11, kullanıcı)

1. **Lobide "Davet Et" metni zayıf.** Şu an yalnızca: "Aynı Wi-Fi'ye bağlan, 'Arkadaşlarla' ekranında odamı göreceksin."
   (`scenes/ui/Lobby.gd` `_on_invite_pressed`). Oyunu olmayan arkadaş ne olduğunu ve nereden indireceğini bilmiyor.
   - Oyun adı + kısa davet cümlesi + platforma göre mağaza bağlantısı (`Platform` / `STORE_SHARE_URL`), 13 dile çeviri.
   - İstenirse elenme kartı gibi görselli paylaşım.
2. **Kalkan.** Şu an yalnızca Diva'nın yeteneği. Herkes için toplanabilir kalkan (bir çarpmayı affeder) düşünülecek:
   ne sıklıkla çıkacağı, çok oyunculuda adalet, görsel/ses.
3. **Karakterler kazandıkça güçlensin.** Böcek başına ilerleme (ör. yetenek süresi/bekleme kısalır, küçük bonus);
   yeni Seviye sistemi ve mekân-böcek uyumuyla çakışmadan, çok oyunculu dengeyi bozmadan.
4. **Maç sonunda lobiye dönüp devam etme.** Arkadaşlarla oyunda maç bitince oda dağılmadan lobiye dönülsün, aynı
   oyuncularla yeni maç başlatılabilsin.
5. **Lobide böcek seçimi daha kolay.** Lobiden çıkmadan, tek dokunuşla böcek değiştirme (ör. alt şeritte kaydırılan
   böcek listesi), seçim diğer oyunculara anında görünsün.

## iOS (IOS_GECIS.md'den)

- TestFlight: test bilgileri + 2 dış test kişisi eklendi (2026-12-11); derleme #2'nin beta incelemesi ve iPhone'da duman testi.
- App Store Connect: Ücretli Uygulamalar Sözleşmesi, 4 uygulama içi ürün, sandbox satın alma denemesi.
- Mağaza metinleri, 6.9" ekran görüntüleri, yaş derecesi ve gizlilik formları.

## Ses
- Veo hakkı açılınca viral tarzda sesleri Gemini'ye ürettir, sentezle üretilen 22 efektin yerine koy.

## Android
- Play üretim onayı (başvuru 2026-12-07).
- APK 231 MB: sesleri ve görselleri sıkıştırarak boyutu küçült (AAB indirme boyutu 200 MB sınırına dikkat).
