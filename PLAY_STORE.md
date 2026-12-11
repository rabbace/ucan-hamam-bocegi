# Play Console — Kapalı Test Kılavuzu

Bu sürüm: **1.0 (sürüm kodu 1)** · Paket: `com.aykut.ucanhamambocegi` · Çevrimdışı sürüm (sunucu, hesap, reklam, satın alma yok).

## Yüklenecek dosyalar (`play_teslim/` klasörü, git dışı)

| Dosya | Play Console'da nereye |
|---|---|
| `ucan_hamam_bocegi.aab` | Test → Kapalı test → Yeni sürüm oluştur → App bundle |
| `ikon_512.png` | Ana mağaza girişi → Uygulama simgesi (512x512) |
| `tanitim_1024x500.png` | Ana mağaza girişi → Öne çıkan grafik |
| `ekran_1.png` … `ekran_6.png` | Ana mağaza girişi → Telefon ekran görüntüleri (1080x1920) |

**İmza:** AAB, upload anahtarıyla imzalı. İlk yüklemede Play "Play Uygulama İmzalama"yı açmanı ister: **Google'ın oluşturduğu anahtarı kullan** seçeneğini kabul et.
Upload anahtarı ve şifresi: `%APPDATA%\Godot\keystores\ucan_hamam_upload.keystore` ve yanındaki `ucan_hamam_upload_SIFRE.txt`. **İkisini de yedekle** (USB/bulut). Kaybedersen Play'den upload anahtarı sıfırlama istenebilir ama günler sürer.

## Mağaza metinleri (ASO, 2026-12-01 — tester raporu önerisiyle yenilendi)

Play'de **Türkçe (tr-TR)** varsayılan giriş, **İngilizce (en-US)** ek çeviri olarak girilir (Ana mağaza girişi → Çevirileri yönet → Kendi çevirilerini ekle). Oyun içi dil cihaz diline göre seçildiği için İngilizce giriş artık yanıltıcı değil.

Anahtar kelime notu: Google Play ayrı anahtar kelime alanı tutmaz; ad, kısa açıklama ve tam açıklamadaki kelimelere bakar. Kelimeleri doğal cümlede 2–4 kez geçir, alt alta kelime listesi yapma (Play bunu "keyword stuffing" sayıp reddedebilir). Başka oyunların adını (ör. Flappy Bird) **kullanma**: marka ihlali sayılır.
Hedef kelimeler TR: hamam böceği, uçan böcek, terlik, tek dokunuş, refleks oyunu, zor oyun, komik oyun, internetsiz / çevrimdışı oyun, arkadaşla oyna, aynı Wi-Fi.
Hedef kelimeler EN: cockroach, flying bug, slipper, one tap, tap to fly, arcade, reflex game, hard game, funny, offline game, play with friends, local multiplayer.

### Türkçe (tr-TR)

**Uygulama adı (30):** Uçan Hamam Böceği: Terlik Kaç
(Eski ad "Uçan Hamam Böceği" de olur; ek kısım arama için. 29 karakter.)

**Kısa açıklama (80):**
Tek dokunuşla uç, terliklerden kaç! İnternetsiz oynanan komik böcek oyunu.

**Tam açıklama:**
```
Mutfakta ışık yandı, terlikler havada! Uçan Hamam Böceği, tek dokunuşla oynanan, refleks isteyen komik bir uçma oyunu. Ekrana dokun, kanat çırp, terliklerin arasından süzül ve mahallenin en inatçı hamam böceği sen ol.

KOLAY ÖĞREN, BIRAKAMA
• Tek parmakla oynanır: dokun ve uç. İlk oyunda adım adım öğreten etkileşimli tanıtım var.
• Her terlik çifti bir puan. Hız ve zorluk yavaş yavaş artar; rekorunu kırmak için "bir el daha" dersin.
• Kolay, Normal, Zor: kendine göre zorluk seç. Zor'da daha çok kırıntı kazanırsın.

13 KOMİK BÖCEK, 13 FARKLI YETENEK
• Diva, Duktur, Halay Başı, Plaza Böceği, Sanayi Ustası, Emlakçı, Kahvehane Dayısı, Saftirik ve diğerleri.
• Her böceğin bir pasif yeteneği, bir aktif yeteneği ve bir küçülme hareketi var: kalkan aç, havada asılı kal, engeli sök, terliklerin arasına sığ.
• Her böceğin kendine has lafları ve sesleri: mahalle mizahı tam gaz.

OYUNU KARIŞTIRAN ANİ OLAYLAR
• Annem Geldi, Elektrik Kesildi, Misafir Var, Belediye İlaçlıyor: oyun ortasında her şey değişir.
• Füzeler, sallanan terlikler, karanlıkta uçuş ve sürpriz güçlendirmeler: Dondurma, Turbo Kanat, Yedek Bacak, Kum Saati.
• 8 mekan: Mutfak, Banyo, Kahvehane, Gece Sokağı, Belediye Otobüsü, Oto Sanayi, Kır Düğünü ve daha fazlası.

ARKADAŞLARINLA OYNA
• Aynı Wi-Fi'deki arkadaşlarınla oda kur, aynı parkurda yarış, son kalan böcek kazanır.
• Arkadaşın yoksa botlarla oyna.
• Günün Mutfağı: bugün herkes aynı parkurda; kim daha uzağa gidecek?

HER GÜN YENİ BİR SEBEP
• Günlük görevler, seri ödülleri, böcek albümü.
• Kırıntı topla, yeni böcekleri ve kostümleri aç.
• Ölünce çizgi roman tadında elenme kartı: sinirlen, arkadaşına gönder, rövanş iste.

İNTERNETSİZ OYNA
Uçan Hamam Böceği internet olmadan da oynanır; otobüste, sırada, molada.

Not: Oyun küfürlü mahalle mizahı içerir. Argo modu başta kapalıdır (küfürler bip'lenir); Ayarlar'dan açabilirsin. Oyunda isteğe bağlı reklam ve uygulama içi satın alma (Kırıntı kesesi, Reklamsız) vardır.

Görüşün bizim için önemli: Ayarlar → Destek → Geri bildirim gönder.
```

### English (en-US)

**App name (30):** Flying Cockroach: Slipper Dash

**Short description (80):**
Tap to fly, dodge the slippers! A funny one-tap bug game you can play offline.

**Full description:**
```
The kitchen light is on and the slippers are flying! Flying Cockroach is a funny one-tap arcade game that tests your reflexes. Tap the screen, flap your wings, slip between the slippers and become the most stubborn cockroach in the neighbourhood.

EASY TO LEARN, HARD TO PUT DOWN
• One finger is all you need: tap to fly. An interactive tutorial teaches you step by step in your first run.
• Every pair of slippers is a point. Speed and difficulty rise slowly, so you always want "just one more run".
• Easy, Normal, Hard: pick your challenge. Hard mode pays more crumbs.

13 FUNNY BUGS, 13 UNIQUE ABILITIES
• Diva Bug, Doctor Bug, Dance Leader Bug, Office Bug, Master Mechanic, Realtor Bug, Tea House Uncle, Silly Bug and more.
• Every bug has a passive skill, an active skill and a shrink move: raise a shield, hover in mid-air, rip out an obstacle, squeeze through the gap.
• Every bug has its own lines and voice: loud, cheeky neighbourhood humour.

SURPRISE EVENTS THAT SHAKE UP THE RUN
• Mom's Home, Power Cut, Guests Are Coming, Bug Spray Day: everything changes in the middle of a run.
• Missiles, swinging slippers, flying in the dark and surprise power-ups: Ice Cream, Turbo Wings, Spare Leg, Hourglass.
• 8 places: Kitchen, Night Club, Bathroom, Night Street, Tea House, City Bus, Car Repair Shop and Village Wedding.

PLAY WITH FRIENDS
• Create a room with friends on the same Wi-Fi, race on the same course, the last bug flying wins.
• No friends around? Play against bots.
• Daily Kitchen: everyone gets the same course today. Who goes the farthest?

A NEW REASON EVERY DAY
• Daily quests, streak rewards and a bug album.
• Collect crumbs to unlock new bugs and costumes.
• A comic-strip knockout card when you fall: get annoyed, send it to a friend, ask for a rematch.

PLAY OFFLINE
Flying Cockroach works without internet: on the bus, in a queue, on your break.

Note: The game contains rude, slang-heavy humour. Slang mode is off by default (swear words are bleeped); you can turn it on in Settings. Voice lines are in Turkish with subtitles in your language. The game has optional ads and in-app purchases (crumb packs, Remove Ads).

We read every message: Settings → Support → Send feedback.
```

> İngilizce böcek, olay, güçlendirme ve mekan adları `translations/data_en.po` ile aynıdır (gecmis #61). Adlar değişirse ikisini birlikte güncelle.

**Sürüm notu (bu güncelleme):**
```
tr-TR
• Yeni: adım adım öğreten etkileşimli tanıtım turu.
• Yeni: İngilizce dil desteği; dil cihazına göre seçilir, Ayarlar'dan değiştirilebilir.
• Yeni: Büyük yazı seçeneği, geri bildirim ve değerlendirme düğmeleri.

en-US
• New: interactive step-by-step tutorial.
• New: English language support, picked from your device language and changeable in Settings.
• New: larger text option, feedback and rating buttons.
```

**Sürüm notu — 1.4 (kod 9, Faz 14 oynanış cilası; telefonda denendikten sonra kullan):**
```
tr-TR
• Her böcek artık kendi tarzında elenir: Diva bayılır, Duktur irkilir, Halay Başı son kez sallanır.
• "KIL PAYI!" anı, geçişte kısa ses, oyun içinde yeni rekor kutlaması.
• Elenme ekranında skor büyük, Tekrar Dene öne çıktı; skor her mekânda daha okunur.
• İlk maçlar biraz daha rahat; eğitim yazıları kısaldı.

en-US
• Every bug now gets knocked out in its own style: Diva faints, Duktur jumps, Halay Başı dances one last time.
• "CLOSE CALL!" moments, a short pass sound and an in-run new record celebration.
• Bigger score and a bolder Try Again on the knockout screen; the score reads better in every venue.
• Your first matches are a bit gentler, and tutorial tips are shorter.
```

## Uygulama içeriği formları

| Form | Cevap |
|---|---|
| Gizlilik politikası | https://rabbace.github.io/ucan-hamam-bocegi/gizlilik.html |
| Uygulama erişimi | Tüm işlevler özel erişim gerektirmez (giriş yok) |
| Reklamlar | Hayır, reklam içermiyor |
| Hedef kitle | 16–17, 18+ (13–15 ve altını **seçme**; ağır küfür var) · Çocuklara hitap ediyor mu: Hayır |
| Kategori | Oyun → Arcade |
| İletişim e-postası | aykutdiren2@gmail.com |
| Haber uygulaması / COVID / devlet / finans / sağlık | Hayır |

**İçerik derecelendirmesi (anket) — önerilen cevaplar:**
- Şiddet: **Evet, çizgi film/fantastik** (terlikle böcek kovalama; kan yok, gerçekçi değil).
- Küfür / kaba dil: **Evet, güçlü** (ağır küfür ve cinsel argo içeren sesli replikler). Argo modu varsayılan kapalı ve bip'liyor, ama derecelendirme uygulamada *bulunan* içeriğe göre verilir; ayar beyanı düşürmez.
- Cinsellik, uyuşturucu, kumar: Hayır. (Repliklerde "sigara, içki, kumar" lafı ses dosyaları gelince eklenecek; o zaman anketi güncelle.)
- Kullanıcılar etkileşim kurabilir mi: **Evet** (aynı Wi-Fi'de sesli sohbet ve hazır laflar).
- Konum paylaşımı: Hayır. Dijital satın alma: **Evet** (Kırıntı keseleri, Reklamsız — Google Play Billing açık).
- Kaba mizah: **Evet** (tuvalet/argo esprileri). Kumar: Hayır (Gizemli Kutu oyunda toplanır, parayla satılmaz).
- Beklenen sonuç: PEGI 16 / USK 16 / ESRB Teen–Mature civarı.
- **2026-12-11:** Üretim incelemesi reddedildi — IARC derecelendirmeyi değiştirdi (kanıt: Ayarlar'daki "Argo modu"). Eski anket dil ve dijital satın almayı eksik beyan ediyordu; anket yukarıdaki cevaplarla yeniden doldurulacak.

**Veri güvenliği (Data safety) — temkinli öneri:**
Oyun bize hiçbir veri göndermez. Ama aynı Wi-Fi'de ses ve oyuncu adı başka cihazlara gittiği için şu şekilde beyan etmek en güvenlisi:
- Veri topluyor veya paylaşıyor mu: **Evet**
- Aktarım sırasında şifreleniyor mu: **Hayır** (yerel ağ bağlantısı şifresiz)
- Silme talebi: Sunucuda veri yok; "uygulamayı kaldırınca silinir" açıklaması.
- **Ses ve sesli kayıtlar → Ses kayıtları:** Toplanıyor · Paylaşılmıyor · **Geçici işleniyor** · İsteğe bağlı · Amaç: Uygulama işlevselliği
- **Uygulama etkinliği → Diğer kullanıcı içeriği** (oyuncu adı): Toplanıyor · Paylaşılmıyor · Geçici işleniyor · İsteğe bağlı · Amaç: Uygulama işlevselliği
- Diğer tüm kategoriler: Hayır.

> Bu yorum Google'ın tanımlarına göre benim en iyi tahminim; form ekranındaki açıklamalarla bir kez karşılaştır.

## Kapalı test kuralı (yeni kişisel hesaplar)

2023'ten sonra açılan kişisel geliştirici hesaplarında üretime çıkmadan önce **en az 12 test kullanıcısının 14 gün kesintisiz** kapalı testte kalması gerekiyor. Test kullanıcılarını Gmail adresleriyle bir e-posta listesine ekle; Play'in verdiği katılma bağlantısını onlara gönder.

## Bilinen eksikler (test kullanıcılarına söyle)

- Seslerin çoğu henüz yok (Flow videoları bekleniyor).
- Çevrimiçi mod "Yakında"; aynı Wi-Fi ve botlar çalışıyor.
- 7 mahalle insanı görselinin bir yarısı kodla çizilmiş yedek.

**Sürüm notu — 1.4.2 (kod 11):** Play Console'a yapıştırmaya hazır, dil etiketli tam metin `play_teslim/SURUM_NOTU_1.4.2.txt` içinde (12 dil; Türkmence ve Özbekçe Play sürüm notunda desteklenmediği için yok).
```
<tr-TR>
• Yeni uygulama ikonu.
• Yeni oyunculara hoş geldin hediyesi: 1000 Kırıntı.
• Küçük düzeltmeler ve iyileştirmeler.
</tr-TR>
<en-US>
• New app icon.
• Welcome gift for new players: 1000 Crumbs.
• Minor fixes and improvements.
</en-US>
<az-AZ>
• Yeni tətbiq ikonu.
• Yeni oyunçulara xoş gəldin hədiyyəsi: 1000 Qırıntı.
• Kiçik düzəlişlər və təkmilləşdirmələr.
</az-AZ>
<ar>
• أيقونة جديدة للتطبيق.
• هدية ترحيب للاعبين الجدد: 1000 فتات.
• إصلاحات وتحسينات بسيطة.
</ar>
<fa>
• آیکون جدید برنامه.
• هدیهٔ خوشامد برای بازیکنان تازه: ۱۰۰۰ خرده‌نان.
• رفع اشکالات و بهبودهای جزئی.
</fa>
<kk>
• Қосымшаның жаңа белгішесі.
• Жаңа ойыншыларға сәлемдеме сыйлық: 1000 үгінді.
• Шағын түзетулер мен жақсартулар.
</kk>
<ky-KG>
• Колдонмонун жаңы сүрөтчөсү.
• Жаңы оюнчуларга куттуктоо белеги: 1000 күкүм.
• Майда оңдоолор жана жакшыртуулар.
</ky-KG>
<ru-RU>
• Новая иконка приложения.
• Приветственный подарок новым игрокам: 1000 крошек.
• Небольшие исправления и улучшения.
</ru-RU>
<de-DE>
• Neues App-Symbol.
• Willkommensgeschenk für neue Spieler: 1000 Krümel.
• Kleinere Fehlerbehebungen und Verbesserungen.
</de-DE>
<es-ES>
• Nuevo icono de la app.
• Regalo de bienvenida para nuevos jugadores: 1000 Migajas.
• Pequeñas correcciones y mejoras.
</es-ES>
<es-419>
• Nuevo ícono de la app.
• Regalo de bienvenida para nuevos jugadores: 1000 Migajas.
• Pequeñas correcciones y mejoras.
</es-419>
<pt-BR>
• Novo ícone do app.
• Presente de boas-vindas para novos jogadores: 1000 Migalhas.
• Pequenas correções e melhorias.
</pt-BR>
```
