# UÇAN HAMAM BÖCEĞİ — Değişiklik Geçmişi

Her büyük adımdan sonra geriye dönülebilmesi için `#` ile numaralandırılmış kayıt tutulur.

## #1 — Faz 1–5 Temel Oyun, Çok Oyunculu ve Türkçe TTS Seslendirme
- **Kapsam:** Godot 4.7.2 proje iskeleti (`MainMenu`, `Lobby`, `GameWorld`, `Player`, `SlipperObstacle`, `Missile`, `MissileWarning`, `Hud`, `AbilityButton`, `SpeechBubble`, `CharacterCard`, `ObstacleTimeline`, `NetworkManager`, `AudioManager`, `AssetHelper`, `GameConfig`, `CharacterData`).
- **Karakterler:** Klasik, Diva, Duktur, Halay Başı (yan profil `128x128` ve ön portre `256x256` PNG'ler).
- **Sesler:** Google Cloud TTS ile argo/bipli ölüm, sevinç, yetenek ve böcek ilacı `.wav` dosyaları (`assets/sounds/`).
- **Çok Oyunculu:** ENet + LAN keşif, deterministik engel zaman çizelgesi, bitişte senkronize halay dansı.

## #2 — Komedi Sesleri ve Sürpriz Engeller
- **Tarih:** 2026-11-15
- **Dosyalar:** `autoload/AudioManager.gd`, `data/CharacterData.gd`, `scenes/game/ObstacleTimeline.gd`, `scenes/entities/SlipperObstacle.gd`, `scenes/game/GameWorld.gd`
- **Eklenenler:**
  - Yeni `.wav` sesleri: `sopa.wav`, `makara_1.wav`, `makara_2.wav`, `lululu.wav`, `gahpe.wav`, `duktur_yok_mu.wav`.
  - Süpürge sapı (`sopa`) ve açılan dolap kapağı (`dolap`) sürpriz engelleri.
  - Yakın geçişte `"Lülülülü"`, sopa gelişinde `"Zopayı getür seni bi hışır ediyim"` tetiklenmesi.

## #3 — Böcek İlacı Sis Bulutu, Yırtık Logo ve Sinirli Ölüm Portreleri
- **Tarih:** 2026-11-15
- **Dosyalar:** `scenes/entities/SlipperObstacle.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Hud.gd`, `data/CharacterData.gd`, `assets/sprites/title_logo.png`, `assets/sprites/char_*_angry.png`
- **Eklenenler:**
  - Böcek ilacı için 7 katmanlı zehirli yeşil sis bulutu ve yükselen parçacıklar.
  - Ana menüde yağ lekeli, yırtık pırtık ve ısırılmış `"UÇAN HAMAM BÖCEĞİ"` logosu (`title_logo.png`).
  - Kaybetme ekranı için 4 karaktere özel öfkeli/diş sıkan portreler (`char_*_angry.png`).

## #4 — Faz 6: Seviyeler, Kombo, Güçlendirmeler ve Tek Oyunculu Ekleri
- **Tarih:** 2026-11-15
- **Dosyalar:** `data/GameConfig.gd`, `scenes/game/ObstacleTimeline.gd`, `scenes/entities/SlipperObstacle.gd`, `scenes/entities/Player.gd`, `scenes/game/GameWorld.gd`, `scenes/ui/Hud.gd`, `scenes/ui/MainMenu.gd`
- **Eklenenler:**
  - Alt `180 px` mutfak tezgâhı şeridi (`FLOOR_Y = 1100`), 3 yuvalı güçlendirme tepsisi ve `1/2/3` kısayolları.
  - Seviye tablosu (`Sv 1..7+`), `0.05 sn` adımlı deterministik hız profili, seviye atlama şeridi ve renk geçişi.
  - `< 18 px` yakın kaçış kombo sistemi ve unvanlar.
  - Güçlendirmeler: `dondurma`, `turbo`, `yedek_bacak`, `miknatis`, `ozel_yetenek` (Tavşan Kanı).
  - `user://settings.cfg` rekor kaydı, komik ölüm sebepleri ve ana menüde **"Günün Mutfağı"** modu.

## #5 — Canlı Mekan Arka Planları, Uzuv Animasyonu ve Geçmiş Kaydı
- **Tarih:** 2026-11-15
- **Dosyalar:** `gecmis.md`, `data/GameConfig.gd`, `scenes/entities/Player.gd`, `assets/sprites/bg_mutfak.png`, `assets/sprites/bg_pavyon.png`, `assets/sprites/bg_banyo.png`, `assets/sprites/bg_sokak.png`
- **Eklenenler:**
  - `720x1280` canlı karikatür mekan arka planları üretildi: **Mutfak**, **Pavyon**, **Banyo**, **Gece Sokağı**.
  - `Player.gd` içine uçuş/kaçış sırasında hıza ve zıplamaya göre hareket eden 6 eklemli bacak ve 2 esnek anten (`LimbOverlay`) eklendi.
  - Her adımdan sonra geriye dönülebilmesi için `gecmis.md` başlatıldı.

## #6 — Oyun Başlığı Kontrast ve Okunabilirlik Düzeltmesi
- **Tarih:** 2026-11-15
- **Dosyalar:** `assets/sprites/title_logo.png`, `scenes/ui/MainMenu.gd`
- **Eklenenler:**
  - `title_logo.png` üzerine parlak krem sticker dış konturu (`#FFF8E8`) ve daha canlı altın-turuncu harf dolgusu eklendi.
  - [MainMenu.gd](file:///C:/Users/aykut/Desktop/Claude_Uygulamalar/hamam_bocegi/scenes/ui/MainMenu.gd) içinde arka plan üzerine hafif karartma katmanı (`BgScrim`) eklendi.

## #7 — Oyun Sonu Yazısı ile Seslendirme Birebir Eşleştirildi
- **Tarih:** 2026-11-15
- **Dosyalar:** `data/CharacterData.gd`, `scenes/ui/Hud.gd`, `scenes/entities/Player.gd`, `scenes/game/GameWorld.gd`
- **Eklenenler:**
  - `CharacterData.get_random_death_entry()` ve `get_random_win_entry()` ile her `.wav` dosyası kendi birebir metniyle eşleştirildi.
  - Kaybetme panelinde (`Hud.show_death_panel`), uzak oyuncu elenmesinde (`Player.play_remote_death`) ve maç sonu halayında (`GameWorld._on_winner_announced`) artık ekranda yazan cümle ile çalan ses birebir aynı.

## #8 — Faz 7: Çoklu Oyunda Sataşma, Laf Atma, Hayalet Terlik ve Ödüller
- **Tarih:** 2026-11-15
- **Dosyalar:** `data/GameConfig.gd`, `data/CharacterData.gd`, `scenes/game/ObstacleTimeline.gd`, `autoload/NetworkManager.gd`, `scenes/entities/Player.gd`, `scenes/ui/Hud.gd`, `scenes/game/GameWorld.gd`, `scenes/ui/Lobby.gd`
- **Eklenenler:**
  - Sataşma güçlendirmeleri (`buz_kalibi`, `turk_kahvesi`, `kirli_corap`, `komsu_teyze`, `ayna`) yalnızca çoklu oyunda üretilir.
  - Hedef seçici (2 sn sonra otomatik lider), `0.6 sn` uyarı, `4 sn` bağışıklık, Ayna geri yansıtma ve sol üst 3 satırlık olay akışı eklendi.
  - 6 hazır laf + karaktere özel 7. laf (`taunt_line`) ile `3 sn` bekleme süreli hızlı mesaj eklendi.
  - Elenen oyuncular için sağ kenarda `8 sn` bekleme süreli **Hayalet Terlik** atma şeridi eklendi (`1.2 sn` uyarı + isim etiketli dönen terlik).
  - Maç sonu 5 ödül (*Mahallenin Kralı*, *Çığlık Ustası*, *Baş Belası*, *Terlik Mıknatısı*, *İntikam Meleği*) ve lobi unvan sayacı eklendi.

## #9 — Uygulama İkonu (`app_icon.png`)
- **Tarih:** 2026-11-15
- **Dosyalar:** `assets/sprites/app_icon.png`, `project.godot`
- **Eklenenler:**
  - `512x512` kare mobil oyun ikonu (terlikten kaçan uçan hamam böceği) üretildi ve `project.godot` içinde `config/icon` olarak atandı.

## #10 — Yeni Komedi Sesleri ve Erken Karanlık Evre
- **Tarih:** 2026-11-15
- **Dosyalar:** `assets/sounds/ocuz.wav`, `assets/sounds/aydinlat.wav`, `assets/sounds/agucuk.wav`, `data/CharacterData.gd`, `data/GameConfig.gd`, `scenes/game/ObstacleTimeline.gd`, `scenes/game/GameWorld.gd`
- **Eklenenler:**
  - `"Oçuz abi, piçiz abi!"` (`ocuz.wav`) ölüm ses/metin havuzuna eklendi.
  - `"Agucuk bugucuk hele!"` (`agucuk.wav`) yakın geçiş seslerine eklendi.
  - Karanlık evre (ışıkların sönmesi) Seviye 1–2'de de zorluk için aktif edildi; `DARK_BANNER_TEXT` ve `aydinlat.wav` *"İki gözüm şuraları bir aydınlat hele!"* olarak güncellendi.


## #11 — Android APK Dışa Aktarımı
- **Tarih:** 2026-11-15
- **Dosyalar:** `export_presets.cfg`, `project.godot`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - `project.godot` içinde Android için zorunlu `textures/vram_compression/import_etc2_astc=true` ayarı açıldı.
  - `Godot 4.7.2` dışa aktarma şablonları ve imzalı debug keystore ile Android APK (`build/ucan_hamam_bocegi.apk`, `73.904.502` bayt) derlenip `apksigner` ile imzalanarak doğrulandı.

## #12 — Kompakt Yuvarlak Tepsi Butonları (1, 2, 3) ve İnce Alt Şerit
- **Tarih:** 2026-11-15
- **Dosyalar:** `data/GameConfig.gd`, `scenes/ui/AbilityButton.gd`, `scenes/ui/Hud.gd`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - Alt tezgâh şeridi `180 px`'den `116 px`'e küçültüldü (`FLOOR_Y = 1164`), yetenek butonu `94 px`, güçlendirme yuvaları `74 px` yuvarlak butonlara küçültüldü.
  - 3 güçlendirme yuvası yuvarlak kenarlı `PowerupTray` tepsi konteyneri içine yerleştirildi; her yuvaya temaya uygun farklı pastel renkler (Şeftali `#F5C9A6`, Adaçayı Yeşili `#B8D4B0`, Toz Mavi `#B2C9DF`), yuvarlak bekleme süresi katmanı, anlık basış/dokunuş tepkisi (`ACTION_MODE_BUTTON_PRESS` + ölçek animasyonu) ve ortalı ikon/numara rozeti eklendi.
  - Güncel `build/ucan_hamam_bocegi.apk` yeniden derlenip imzalandı.

## #13 — Şeffaf Alt Kontrol Alanı ve Isırılmış Çizgi-Roman Menü Tasarımı
- **Tarih:** 2026-11-15
- **Dosyalar:** `core/ComicUiHelper.gd`, `data/GameConfig.gd`, `scenes/ui/Hud.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Lobby.gd`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - Alt şerit (`_counter_strip`) tamamen şeffaf yapıldı (`StyleBoxEmpty`, `MOUSE_FILTER_IGNORE`), opak tezgâh arka planı kaldırıldı ve `COUNTER_STRIP_HEIGHT = 104` (`FLOOR_Y = 1176`) ile arka plan tamamen görünür hale getirildi.
  - `PowerupTray` yarı şeffaf buzlu kapsül görünümüne alındı; içindeki 3 farklı pastel renkli yuvarlak buton ve sağdaki `YETENEK` butonu arka plan üzerinde yüzer şekilde konumlandırıldı.
  - `ComicUiHelper` (`core/ComicUiHelper.gd`) eklendi: gerçek şeffaf kenar ısırıkları (`alpha = 0`), el çizimi koyu mürekkep konturu (`#24160E`), sert çizgi-roman alt gölgesi, yağ lekeleri ve pençe çizikleri üreten önbellekli `StyleBoxTexture` stili `MainMenu`, `Lobby`, `DeathPanel` ve `WinnerPanel` buton/kartlarına uygulandı.
  - Güncel `build/ucan_hamam_bocegi.apk` yeniden derlenip imzalandı.

## #14 — Menü Cilası (Sabıka Kartları, Bantlı Not, Canlı Böcek/Terlik) ve Karakter Görünürlüğü
- **Tarih:** 2026-11-15
- **Dosyalar:** `scenes/ui/CharacterCard.gd`, `scenes/ui/MainMenu.gd`, `scenes/game/GameWorld.gd`, `scenes/entities/Player.gd`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - Oyun içinde `BgScrim` (`Color(0.06, 0.05, 0.06, 0.36)`) arka plan perdesi ve `Player.back_aura` parlak sıcak kontur halesi (`62 px`, `alpha = 0.42` + altın halka) ile karakterin tüm mekanlarda net görünmesi sağlandı.
  - `CharacterCard` içine kırmızı `"ARANIYOR"` / yeşil `"SEÇİLİ!"` damgalı kompakt 4'lü sabıka kartı modu eklendi.
  - `MainMenu` içinde `FormCard` hafif eğilip sarı koli bandı şeritleriyle "Buzdolabı Notu" görünümüne alındı; `"HEMEN UÇ!"` ana butonu büyütülüp çoklu oyun ve ayarlar kompakt alt sıralara toplandı.
  - Menü böceğine dokunma tepkisi (ses + konuşma balonu + zıplama) ve sağ kenardan gizlice uzanan terlik animasyonu eklendi.
  - Güncel `build/ucan_hamam_bocegi.apk` yeniden derlenip imzalandı.

## #15 — Buton Focus / Hover Yazı Kaybolma Hatası Düzeltmesi
- **Tarih:** 2026-11-15
- **Dosyalar:** `core/ComicUiHelper.gd`, `scenes/ui/Hud.gd`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - `ComicUiHelper.style_bitten_button` ve `Hud.gd` yuvarlak yuva butonlarına `focus_mode = Control.FOCUS_NONE`, `focus` (`StyleBoxEmpty`), `hover_pressed` ve `font_focus_color` / `font_hover_pressed_color` geçersiz kılmaları eklendi; böylece dokunulan/basılan butonun yazısı asla kaybolmuyor.
  - Güncel `build/ucan_hamam_bocegi.apk` yeniden derlenip imzalandı.

## #16 — Açılış Hızı ve Buton Tepki Performans Düzeltmesi
- **Tarih:** 2026-11-16
- **Dosyalar:** `core/ComicUiHelper.gd`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - `ComicUiHelper` içindeki her buton/kart için ayrı ayrı üretilen ağır piksel döngüleri (`~45 milyon` işlem) kaldırıldı; bunun yerine başlangıçta yalnızca 2 küçük `96x48` 9-patch ana doku (`_tex_normal`, `_tex_pressed`) üretilip `StyleBoxTexture.modulate_color` ile renklendirmeye geçildi (~2.500 kat daha hızlı açılış).
  - Tüm menü ve panel butonlarına `ACTION_MODE_BUTTON_PRESS` verilerek mobilde anlık tepki sağlandı.
  - Güncel `build/ucan_hamam_bocegi.apk` yeniden derlenip imzalandı.

## #17 — Faz 8.1–8.8: Denge, 3 Yetenekli Karakterler, Rehber, Zafer Turu, Sıralama, Sansür ve Ölüm Müziği
- **Tarih:** 2026-11-16
- **Dosyalar:** `data/GameConfig.gd`, `data/CharacterData.gd`, `autoload/AudioManager.gd`, `autoload/NetworkManager.gd`, `scenes/game/ObstacleTimeline.gd`, `scenes/entities/SlipperObstacle.gd`, `scenes/entities/Player.gd`, `scenes/ui/AbilityButton.gd`, `scenes/ui/SpeechBubble.gd`, `scenes/ui/SkillsModal.gd`, `scenes/ui/GuideModal.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/Hud.gd`, `scenes/game/GameWorld.gd`, `project.godot`
- **Eklenenler:**
  - **8.1:** Çok oyunculuda ölüm oyunu durdurmaz; son kalan 15 sn'lik **Zafer Turu**'na çıkar ("Bitir" butonu dahil), bitince sıralamaya geçilir.
  - **8.2:** `LEVELS` kolaylaştırıldı; ilk 5 çift +40 px ısınma, `sopa` yalnızca Sv 5+, sürprizler arası en az 3 normal çift, füze evresi çevresi korumalı, `firlayan_terlik` ve ilk kez yeni engel tanıtım şeridi eklendi.
  - **8.3:** 4 karakterin tamamına **1 pasif + 2 aktif (2.'si özel küçülme + 0.3 sn büyüme dokunulmazlığı)** ve alt şeritte 2. yetenek butonu (`Q`) eklendi.
  - **8.4:** Ortada açılan **Yetenekler ekranı** (`SkillsModal`, canlı mini önizleme) ve maç başı `3-2-1` yetenek özet kartı + tek oyunculuda duraklatma menüsü eklendi.
  - **8.5:** 7 sayfalık **"Nasıl Oynanır?"** rehberi (`GuideModal`, ilk açılışta otomatik) ve cihaz başına tek seferlik oyun içi ipuçları eklendi.
  - **8.6:** Sondan başa animasyonlu **"MAHALLE SONUÇLARI"** sıralama ekranı (beraberlik, `(kaçtı)`, `+5/+3/+2/+1/0` puan, rozetler) ve puan sıralı lobi tablosu eklendi.
  - **8.7:** Turbo (`"Bas bas kökle amk kökleeee"`) ve sataşma (`"Özür dilerim pıttığım"`) replikleri + `show_item_fx` RPC ve menüde **Argo Sansürü** (`GameConfig.censor`) eklendi.
  - **8.8:** `olum_muzigi.ogg` (yerel 6 sn, uzak 2 sn -10 dB) ve 2.5 sn siyah-beyaz ölüm shader efekti eklendi.

## #18 — Faz 8.9: Çevrimiçi Sunucu Modu (Matchmaker + RoomServer)
- **Tarih:** 2026-11-16
- **Dosyalar:** `autoload/Boot.gd`, `autoload/NetworkManager.gd`, `data/GameConfig.gd`, `server/Matchmaker.gd`, `server/Matchmaker.tscn`, `server/RoomServer.gd`, `server/RoomServer.tscn`, `server/SUNUCU_KURULUM.md`, `server/run_local.sh`, `server/run_local.bat`, `scenes/ui/MainMenu.gd`, `scenes/ui/Lobby.gd`, `scenes/game/GameWorld.gd`, `export_presets.cfg`, `project.godot`
- **Eklenenler:**
  - `Boot.gd` (`--matchmaker` / `--room` komut satırı ayrımı) ve TCP `7700` Eşleştirici + UDP `7801..7850` Oda Sunucusu süreçleri eklendi.
  - Ayrılmış sunucu desteği (`is_dedicated_server()`, `is_room_owner()`, oda sahibi devri, 60 sn boş oda kapanışı, Hızlı Oyun 2+ kişi 25 sn otomatik başlatma, isim temizleme, arka plan 10 sn kuralı).
  - Ana menüde **"Çevrimiçi"** penceresi (*Hızlı Oyun*, *Özel Oda Kur*, *Kodla Katıl*, sunucu adresi ayarı) ve lobide oda kodu gösterimi eklendi.
  - `export_presets.cfg` içine Linux `Server` ön ayarı ve `server/SUNUCU_KURULUM.md` + `run_local.sh` / `run_local.bat` eklendi.

## #19 — Faz 9A: Parçalı Karakter Animasyonu, Tam Ekran Uyumu ve Dokun-Kaydır Kontrolleri
- **Tarih:** 2026-11-16
- **Dosyalar:** `scenes/entities/CharacterRig.gd`, `assets/sprites/chars/PARCA_REHBERI.md`, `scenes/entities/Player.gd`, `scenes/game/GameWorld.gd`, `scenes/ui/Hud.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/GuideModal.gd`, `data/GameConfig.gd`, `autoload/AudioManager.gd`
- **Eklenenler:**
  - **9.1:** `CharacterRig` (`AnimationPlayer`, yaylı anten, 2–5 sn göz kırpma, tehlikeye bakan göz bebekleri, kanat motion-blur izi) eklendi; uçuşta gövde dönmesi kaldırıldı (`BODY_TILT_MAX = 0.0`), yalnızca ölümde döner.
  - **9.2:** `cover` arka plan ölçekleme, dinamik görünür alan yerleşimi (`size_changed`), `DisplayServer.get_display_safe_area()` alt boşluk uyumu ve `F9` 5 çözünürlük test geçişi eklendi.
  - **9.3:** "Dokun ve Kaydır" kontrolleri (dokun = uç, yukarı kaydır = Aktif 1, aşağı kaydır = Aktif 2, iki parmak = güçlendirme, `0.2 sn` girdi tamponu, ok izi) + Kontrol Ayarları penceresi (Solak modu, Buton boyutu `%80–%130`, Yardımcı Mod) ve rehberde *"Kontroller"* sayfası eklendi.

## #20 — Faz 9B: Voice Ses Kanalı, Karakter Sesleri ve Dürtme Şakası
- **Tarih:** 2026-11-16
- **Dosyalar:** `autoload/AudioManager.gd`, `data/CharacterData.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/CharacterCard.gd`
- **Eklenenler:**
  - `AudioManager` içine `Voice` bus'ı (`AudioEffectPitchShift`, `Compressor`, `EQ`), `voice_volume` ve `play_character_voice()` eklendi.
  - `CharacterData` içine her karakter için `voice_pitch`, `tap_lines` (3 replik), `poke_line` ve `flee_line` eklendi.
  - Ana menü böceğine dokununca rastgele (tekrarsız) karakter lafı + balon, 1.5 sn içinde 3. dokunuşta *"Dürtme beni!"*, 10. dokunuşta *"Tamam, ben kaçtım!"* diyerek ekrandan kaçıp 2 sn sonra dönme şakası eklendi.

## #21 — Faz 9C: 7 Yeni Karakter, Kırıntı Ekonomisi, Böcek Pazarı ve Monetization
- **Tarih:** 2026-11-16
- **Dosyalar:** `autoload/Monetization.gd`, `data/CharacterData.gd`, `data/GameConfig.gd`, `scenes/ui/ShopModal.gd`, `scenes/ui/MainMenu.gd`, `scenes/entities/Player.gd`, `scenes/game/GameWorld.gd`, `project.godot`
- **Eklenenler:**
  - `Monetization` (`user://save.cfg`): Kırıntı ekonomisi (günlük +25, geçilen engel +1, sıralama +30/+20/+12/+6/+3), `1 Maç Dene` ödüllü reklam akışı, sahte/gerçek mağaza satın alma (`paket_bocekler`, `kirinti_kesesi_*`, `reklamsiz`), geçiş reklamı sıklık kuralı eklendi.
  - 7 yeni karakter (`plaza`, `usta`, `emlakci`, `siber`, `yurt`, `dayi`, `taraftar`) 1 pasif + 2 aktif yetenek, replikler ve 2'şer kostümle eklendi.
  - **"Böcek Pazarı"** (`ShopModal`: *Böcekler*, *Kostümler*, *Paketler*) ana menüye eklendi.

## #22 — Faz 9D: Oda Daveti, Derin Bağlantı Web Sayfası, Skor Paylaşımı ve Etkinlikler
- **Tarih:** 2026-11-16
- **Dosyalar:** `data/GameConfig.gd`, `web/oda.html`, `web/README.md`, `server/events.json`, `server/Matchmaker.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/Hud.gd`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - Lobide **"Arkadaşını Davet Et"** butonu (çevrimiçi link veya LAN Wi-Fi daveti), `web/oda.html` (`ucanbocek://oda/KOD` yönlendirmesi) ve `web/README.md` (GitHub Pages rehberi) eklendi.
  - Sıralama ekranına **"Paylaş"** butonu (`user://paylas.png` ekran görüntüsü + pano / Android paylaşım) eklendi.
  - `server/events.json` ve `Matchmaker` `get_event` desteği eklendi.
  - Tüm Faz 8 ve Faz 9 (9A–9D) güncellemeleriyle `build/ucan_hamam_bocegi.apk` derlenip imzalandı.

## #23 — 5 Yeni Karakter Sprite'ı (Dayı, Emlakçı, Plaza, Taraftar, Saftirik) ve Gerçek Terlik Görseli
- **Tarih:** 2026-11-16
- **Dosyalar:** `assets/sprites/char_dayi.png`, `assets/sprites/char_emlakci.png`, `assets/sprites/char_plaza.png`, `assets/sprites/char_taraftar.png`, `assets/sprites/char_saftirik.png`, `assets/sprites/terlik.png`, `assets/sprites/terlik_ust.png`, `data/CharacterData.gd`, `scenes/entities/Player.gd`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - Kullanıcının bıraktığı `dayi`, `emlakci`, `plaza`, `taraftar` ve yeni `saftirik` (*Saftirik Böcek*) karakterleri için arka plansız `256x256` oyun içi PNG sprite'ları üretilip `CharacterData` + `Player.gd` ile bağlandı.
  - Dikdörtgen terlik yerine gerçek karikatür Türk ev terliği (`terlik.png` ve el/kol tutuşlu `terlik_ust.png`) üretildi.
  - Güncel `build/ucan_hamam_bocegi.apk` derlenip imzalandı.

## #24 — Yüksek Kontrastlı Logo ve GitHub Deposu
- **Tarih:** 2026-11-16
- **Dosyalar:** `assets/sprites/title_logo.png`, `.gitignore`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - `title_logo.png` okunurluğu artırıldı: harflerin üzerindeki koyu lekeler kaldırılarak parlak sarı-turuncu gradyan dolgu, kalın koyu mürekkep konturu ve parlak krem sticker dış çerçevesi uygulandı.
  - `.gitignore` eklenerek proje GitHub üzerinde `ucan-hamam-bocegi` reposuna yüklendi.

## #25 — İsim Alanı Okunurluğu, Karakter Boyut Normalizasyonu, Deli/İşçi/Klasik Sprite'ları ve 4 Yeni Arka Plan
- **Tarih:** 2026-11-16
- **Dosyalar:** `scenes/ui/MainMenu.gd`, `scenes/entities/Player.gd`, `data/CharacterData.gd`, `data/GameConfig.gd`, `assets/sprites/char_deli.png`, `assets/sprites/char_isci.png`, `assets/sprites/char_klasik.png`, `assets/sprites/bg_kahvehane.png`, `assets/sprites/bg_otobus.png`, `assets/sprites/bg_sanayi.png`, `assets/sprites/bg_dugun.png`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - `MainMenu.gd` içinde isim giriş alanı (`name_input` ve `name_label`) tam beyaz zemin + yüksek kontrastlı koyu yazı/imleç ile okunaklı hale getirildi.
  - `Player.gd` ve `MainMenu.gd` içinde sprite boyutu doku çözünürlüğüne göre `128 px` referansına normalize edildi; yeni eklenen büyük çözünürlüklü böceklerin oyunda dev görünmesi düzeltildi.
  - `deli` (*Deli Böcek*), `usta` (`char_isci.png`) ve güncellenen `klasik` (`char_klasik.png`) için `128x128` şeffaf PNG sprite'lar üretilip bağlandı.
  - 4 yeni arka plan eklendi (*Kahvehane*, *Belediye Otobüsü*, *Oto Sanayi*, *Kır Düğünü* — toplam 8 mekan).
  - Güncel APK derlenip GitHub (`main`) deposuna yüklendi.

## #26 — Siber/Yurt Sprite'ları, Gerçek Alt Engel (Sandalyedeki İnsan), Mekâna Özel Engeller, Günlük Görevler ve AAB Ön Ayarı
- **Tarih:** 2026-11-16
- **Dosyalar:** `assets/sprites/char_siber.png`, `assets/sprites/char_yurt.png`, `assets/sprites/terlik_alt.png`, `data/CharacterData.gd`, `scenes/entities/SlipperObstacle.gd`, `autoload/AudioManager.gd`, `autoload/Monetization.gd`, `scenes/game/GameWorld.gd`, `scenes/ui/MainMenu.gd`, `export_presets.cfg`, `build/ucan_hamam_bocegi.apk`
- **Eklenenler:**
  - `siber` (`char_siber.png`), `yurt` (`char_yurt.png`) ve alt engel (`terlik_alt.png` — sandalyeye çıkmış bağıran insan) görselleri eklendi.
  - `SlipperObstacle.gd` içinde sürpriz çubuk engeli seçili mekâna göre özelleştirildi (*Kahvehane* okey ıstakası, *Oto Sanayi* İngiliz anahtarı, *Otobüs* sarı tutunma borusu, *Düğün* takı kurdelesi, *Pavyon* neon çubuk, *Banyo* paspas sapı).
  - `Monetization.gd` içine **Günlük Görevler** (`20 Engel Geç`, `Tek Maçta 3 Yakın Kaçış`, `2 Maç Oyna` → Kırıntı ödülü) + `MainMenu` **"Görevler"** penceresi ve Android `PoingGodotAdMob` / `GodotGooglePlayBilling` köprüleri eklendi.
  - `export_presets.cfg` içine `Android Release (AAB)` ön ayarı eklendi; `AudioManager.play_character_voice()` `.ogg` ve `.wav` destekli hale getirildi.
  - Güncel APK derlenip GitHub (`main`) deposuna yüklendi.

## #27 — Faz 10: Gerçek İkonlar, Karaktere Özel İmza Ödülleri ve Sinirli Büyük Yüz
- **Tarih:** 2026-11-17
- **Yapan:** Claude (telefondan, GitHub üzerinden; Antigravity yerine)
- **Dosyalar:** `core/IconFactory.gd` (yeni), `assets/sprites/items/*.png` (yeni, Noto Emoji), `assets/sprites/items/LICENSE_NOTO_EMOJI.txt`, `data/GameConfig.gd`, `data/CharacterData.gd`, `scenes/entities/Player.gd`, `scenes/entities/SlipperObstacle.gd`, `scenes/game/GameWorld.gd`, `scenes/game/ObstacleTimeline.gd`, `scenes/ui/Hud.gd`, `scenes/ui/SkillsModal.gd`, `scenes/ui/GuideModal.gd`, `scenes/ui/CharacterPortrait.gd/.tscn` (yeni), `tools/ci_check.gd`, `tools/CiCheck.tscn` (yeni), `export_presets.cfg`, `assets/sprites/chars/PARCA_REHBERI.md`
- **10.1 İkonlar:**
  - Harf ikonları ("D", "M"…) tamamen kaldırıldı. 24 ikon Google Noto Emoji setinden (Apache 2.0) `assets/sprites/items/<item_id>.png` olarak eklendi; lisans dosyası yanında.
  - `IconFactory`: dosya yoksa harf değil, kodla çizilmiş şekil (dondurma külahı, mıknatıs, kahve fincanı…) üretir; ikonlar pastel "kırıntı tabağı" üstünde durur.
  - İsim değişikliği: "Tavşan Kanı" → **Kum Saati** (iç kimlik `ozel_yetenek` aynı kaldı), "Türk Kahvesi" → **Şeker Bombası** (iç kimlik `turk_kahvesi` aynı kaldı; ağ uyumluluğu için).
- **10.2 İmza ödülleri:**
  - Kutuların %30'u 🎁 gizemli kutu (`SIGNATURE_DROP_RATE`). Yeri herkeste aynı, içeriği toplayanın karakterine göre açılır.
  - 13 karakterin imza ödülü: Klasik Bayat Ekmek, Diva Ruj Tazeleme, Duktur Aşı, Halay Başı Davul, Plaza Filtre Kahve, Usta İngiliz Anahtarı, Emlakçı Yedek Anahtar, Siber Pil, Yurt Gece Eriştesi, Dayı Demlik Çay, Taraftar Top, Saftirik Balon (prompt'ta yoktu, eklendi), Deli Acı Biber.
  - Yetenekler ekranına "İMZA ÖDÜLÜ" satırı eklendi; ekran artık 13 karakterin hepsini geziyor, kilitli karakter seçilemiyor.
- **10.3 Sinirli büyük yüz:**
  - `CharacterPortrait`: sinirli / çok sinirli / gururlu / küs ifadeleri, buhar, titreme, kızarma, anten yayı, dokunulan yere bakan gözler, replik balonu.
  - Tek oyunculu ölüm panelinde portre fırlıyor ve küfür repliğini (sesle birebir) söylüyor; 5 dokunuşta "Tamam! Bi el daha!" diyor, Tekrar Dene butonu nabız atıyor. Panele "Paylaş" butonu eklendi.
  - Sıralama ekranında yerel oyuncunun portresi (1. gururlu, 2. küs, diğerleri sinirli). Çok oyunculu elenmede köşede 1.5 sn küçük portre.
  - Paylaşım kartı: 1080x1350 dikey, logo + replik balonu + portre + skor.
  - Yeni 9 karakter başka böceklerin sinirli görselini ödünç alıyordu; kaldırıldı, kendi yüzleri görsel eklenene kadar kodla çiziliyor.
- **Test:** `godot --headless res://tools/CiCheck.tscn` → tüm scriptler derleniyor, oyun 8 sn duman testi, 13 imza ödülü ve portre ekranları hatasız.

## #28 — Arayüz Yenilemesi: Font, Her Telefona Uyum, Sade Ana Menü ve Okunur HUD
- **Tarih:** 2026-11-16
- **Dosyalar:** `assets/fonts/Baloo2.ttf`, `assets/fonts/Baloo2_OFL.txt`, `core/AssetHelper.gd`, `core/ComicUiHelper.gd`, `data/GameConfig.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/MainMenu.tscn`, `scenes/ui/CharacterCard.gd`, `scenes/ui/Hud.gd`, `scenes/ui/AbilityButton.gd`, `scenes/ui/AbilityButton.tscn`, `scenes/ui/SpeechBubble.gd`, `scenes/ui/ShopModal.gd`, `scenes/ui/SkillsModal.gd`, `scenes/ui/GuideModal.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/Lobby.tscn`
- **Eklenenler:**
  - **Font:** Baloo 2 (OFL, Türkçe destekli) eklendi; `get_ui_font()` (SemiBold) ve `get_title_font()` (ExtraBold). Eski klasör taraması APK'da fontu bulamıyordu, artık açık yol ile yükleniyor.
  - **Tema:** `GameConfig` içine yazı ölçeği (`FS_TINY 18` … `FS_HERO 64`, 18 altı yok), boşluk ölçeği (`SP_*`) ve ortak renkler eklendi.
  - **Ortak yardımcılar (`ComicUiHelper`):** `safe_insets` (çentik/jest çubuğu), `visible_size`, `build_modal` (ortalanan, güvenli alana uyan, kayan pencere), `style_tab`, `style_label`, `set_badge_dot`. Isırık izleri 9-patch köşelerine alındı (geniş butonlarda uzamıyor).
  - **Ana menü:** Üst çubuk (kırıntı bakiyesi + Ayarlar), logo, isim notu, sahip olunan tüm böceklerin yatay şeridi, tek baskın "HEMEN UÇ!", "Günün Mutfağı" / "Arkadaşlarla Oyna", ikonlu alt gezinme (Pazar · Görevler · Yetenekler · Rehber), Görevler'de bildirim rozeti. Ses/Titreşim/Sansür/Mekan (önizlemeli ızgara)/Kontroller tek **Ayarlar** penceresinde. İsim kartını sarı kaplayan koli bandı hatası ve 6'lı buton sırasının ekrandan taşması giderildi.
  - **HUD:** Üst üste binen sol üst öğeler tek üst çubukta toplandı (güvenli alana uyumlu); bildirimler tek dikey yığında; uzun ekranda kesilen YETENEK butonu düzeltildi; KÜÇÜL butonu Aktif 1 ile aynı boyda; güçlendirme yuvalarında harfler yerine çizilmiş ikonlar; dokunmatikte klavye yerine kaydırma/buton ipuçları; ölüm panelinde "+N Kırıntı" sayacı ve görev ilerlemesi; duraklatma/sonuç/kazanan pencereleri ortalı.
  - **Pazar / Yetenekler / Rehber / Lobi:** Ortalı ve güvenli alana uyumlu; Pazar'da aktif sekme belli, butonlar alt satırda (taşma yok); lobide satın alınmış tüm böcekler seçilebiliyor; Yetenekler/Rehber'de kaydırma (swipe) gerçekten çalışır hale geldi; lobide olmayan `update_my_character` çağrısı düzeltildi.
  - 360x640, 405x900, 390x844, 360x800 ve 600x800 (tablet) çözünürlüklerinde ekran görüntüsüyle doğrulandı.

## #29 — Fizik ve Ekonomi Düzeltmeleri
- **Tarih:** 2026-11-16
- **Dosyalar:** `autoload/Monetization.gd`, `scenes/entities/SlipperObstacle.gd`, `scenes/entities/Player.gd`, `scenes/entities/CharacterRig.gd`, `scenes/game/GameWorld.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/ShopModal.gd`, `scenes/ui/Hud.gd`, `data/GameConfig.gd`, `project.godot`
- **Eklenenler:**
  - **Alt engel:** Çarpışma kutusu görselin boş üst kısmını da kapsıyordu (adamın başının ~340 px üstünde görünmez duvar) ve zemine inmiyordu (alttan geçiş kanalı). Kafa artık aralığın alt kenarına hizalı, kutu kafadan zemine kadar; sandalyenin altına zemine inen ahşap kaide çizildi. Üst engel kutusu tavanın üstüne uzatıldı.
  - **Player:** 256 px karakterlerin her karede 2 kat büyük çizilmesi (nefes animasyonu ölçeği eziyordu), dokunulmazlık/hayalet biterken engel içinde kalanın ölmemesi, Dayı "Çay Molası"nda kanat çırpmanın tavana çakması, Siber bekleme göstergesi ve rig çift gövde hataları düzeltildi; fırlayan terlik dönüşü kare hızından bağımsız.
  - **GameWorld:** Kare süresi sınırı (`MAX_FRAME_DELTA`), tek oyunculuda arka plana alınınca / Android Geri tuşunda otomatik duraklatma, kutu/hayalet terlik doğma konumları görünür alana bağlı, tek oyunculu kırıntı tasarıma uygun (= skor).
  - **Ekonomi:** `save_data()` görev bölümünü siliyordu (görev ödülü tekrar alınabiliyordu) — düzeltildi. Günlük ödül/görev yalnızca tarih ileri gidince (saat geri alma istismarı kapandı). Kayıt dosyası şifreli (eski düz kayıt otomatik taşınır). Sahte reklam/satın alma yalnızca debug sürümde; yayında gerçek eklenti yoksa ödül verilmez, Pazar'da ilgili butonlar gizlenir; Steam'de reklam yok. Deneme hakkı maç başında tüketiliyor, kilitli karakterle oynanamıyor.
  - `DEBUG` yalnızca editörde açık (dışa aktarılmış sürümde seed etiketi / tek kişilik LAN maçı kapalı). `quit_on_go_back=false` + menüde Geri tuşu önce pencereyi kapatır.
  - **Ertelendi:** Hız profilinin karanlık evrelerde gerçek seviyeden önde gitmesi (O2) — karanlık evre zamanlaması ile döngüsel bağlı, oyun testiyle ayrıca ele alınacak.

## #30 — Ağ ve Sunucu Güvenliği
- **Tarih:** 2026-11-16
- **Dosyalar:** `autoload/NetworkManager.gd`, `server/Matchmaker.gd`, `server/RoomServer.gd`, `server/SUNUCU_KURULUM.md`, `net/LanDiscovery.gd`, `net/NameFilter.gd` (yeni), `data/GameConfig.gd` (`NET_VERSION` 2 + "Ağ güvenliği" sabitleri), `scenes/game/GameWorld.gd`, `scenes/ui/MainMenu.gd`
- **Eklenenler:**
  - Oda sunucusu maç başında kendi sahnesini siliyordu (süreç sızıntısı, port karışıklığı) — sunucu artık sahne değiştirmiyor; maç saati/zaman aşımı/zafer turu sahneden bağımsız.
  - Matchmaker: `room_*` mesajları yalnızca 127.0.0.1'den, IP başına oda açma ve kod deneme hız sınırı, en fazla 10 oda / 64 bağlantı, 5 sn boşta kapanma, 4 KB tampon; oda yeniden kayıt (RoomServer geri çekilmeli yeniden bağlanma, `KillMode=process` notu).
  - Hile önlemleri: ölüm zamanı ve skor sunucu saatiyle sınırlı, hayalet terlik/sataşma doğrulaması, LAN'da yalnızca host maç başlatır, reddedilen/kayıt olmayan eş atılır, tüm RPC'lerde üyelik + hız sınırı, hızlı sohbet serbest metin yerine indeks.
  - Geri sayım tüm oyuncular yüklenince başlar (geç yüklenen istemci de yakalar); kazanan sunucu saatine göre; ENet zaman aşımı 5–8 sn; arka planda kalan oyuncu yerelde de ölür.
  - İsim filtresi (Türkçe İ/ı, kelime sınırı, gizli karakterler), LAN'da farklı sürüm odaları işaretlenir, her arayüze yönlendirilmiş yayın.
  - Yerel uçtan uca testler: ayrılmış oda ile 2 tam maç, LAN host+istemci, Matchmaker hız sınırı/127.0.0.1 kısıtı.

## #31 — Steam ve iOS Dışa Aktarımı, Android Derleme Ortamı
- **Tarih:** 2026-11-16
- **Dosyalar:** `export_presets.cfg`, `project.godot`, `autoload/Boot.gd`, `build/ucan_hamam_bocegi.apk`, `build/steam/windows/UcanHamamBocegi.exe`, `build/steam/linux/UcanHamamBocegi.x86_64`
- **Eklenenler:**
  - Godot dışa aktarma şablonları gerçek `AppData\Roaming\Godot\export_templates\4.7.2.stable` klasörüne kuruldu (önceden yalnızca Antigravity'nin geçici klasöründeydi); Java SDK yolu editör ayarına yazıldı.
  - Debug keystore kalıcı yere taşındı: `AppData\Roaming\Godot\keystores\ucan_hamam_debug.keystore`.
  - Yeni ön ayarlar: **Windows (Steam)**, **Linux (Steam Deck)** (tek dosya, `server/` hariç, `steam` özelliği) ve **iOS** (Xcode projesi, yerel ağ izni metni).
  - Masaüstünde 540x960 boyutlandırılabilir pencere + yanlarda bant (`keep`); F11 / Alt+Enter tam ekran. Mobil ayarlar değişmedi.
  - Debug APK derlendi ve imzası doğrulandı (v2+v3); Windows ve Linux sürümleri derlendi, Windows paketi çalıştırılarak denendi. iOS için Apple Ekip Kimliği (Team ID) bekleniyor.

## #32 — Faz 11A: Botlar ve Rövanş
- **Tarih:** 2026-11-17
- **Dosyalar:** `core/BotPlanner.gd` (yeni), `autoload/NetworkManager.gd`, `server/RoomServer.gd`, `data/GameConfig.gd` (`NET_VERSION` 3, `ROOM_QUICK_START_SEC` 15, "Faz 11" sabitleri), `scenes/game/ObstacleTimeline.gd`, `scenes/game/GameWorld.gd`, `scenes/entities/Player.gd`, `scenes/ui/Hud.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/CharacterPortrait.gd`, `tools/ci_check.gd`
- **Eklenenler:**
  - **Botlar:** Seed'den deterministik plan (`BotPlanner`): ölüm anı engel çiftine göre beceri olasılığıyla (acemi/mahalleli/usta), görsel yol boşluklardan geçer, ölüm anında engele sapar; sohbet, yetenek, imza ve sataşma zamanları da seed'den. Negatif kimlikler (-1..-4), `BOT_NAMES`'ten isim, gri "BOT" rozeti, sonuç satırında "· BOT". Botlar Kırıntı/görev/albüm ilerletmez. Yeni oyuncuya (ilk 3 maç) botlar en fazla 3. seviyeye kadar gider; son 5 maç ortalamasına göre seviye otomatik.
  - **Sunucu yetkisi:** Bot ölümlerini sunucu kendi `ObstacleTimeline`'ıyla hesaplar; istemciden gelen bot ölümü/skoru kabul edilmez, istemci bot ekleyemez. Gerçek oyuncular ölünce botlar 4 sn içinde planlarına göre biter.
  - **Hızlı Oyun:** 15 sn sonunda en az 1 gerçek oyuncu varsa oda botlarla 4'e tamamlanır; gerçek oyuncu gelirse bot yerini ona bırakır.
  - **Özel oda / LAN:** Oda sahibine lobide "Bot Ekle / Bot Çıkar / Seviye" satırı.
  - **Botlarla Oyna (internetsiz):** "Arkadaşlarla Oyna" penceresinde yeni bölüm; bot sayısı (1–4) ve seviye seçimi, `OfflineMultiplayerPeer` ile aynı kod yolu (sataşma, rövanş dahil).
  - **Rövanş:** Sonuç ekranında herkese büyük "RÖVANŞ!" butonu ve "Rövanş: a / t · sn" sayacı; basınca portre ciddileşip "Bi daha!" der. Herkes kabul edince lobisiz yeni maç (2 sn). 15 sn kuralı: Hızlı Oyun'da kabul edenlerle otomatik başlar (kimse kabul etmezse oda lobiye döner), özel oda/LAN'da sahibine "Kabul edenlerle başlat"; kabul etmeyenler "Rövanş seni beklemeden başladı." ile ayrılır.
  - **Taç:** Önceki maçın birincisi taçla başlar, banner "{isim}'i tahtından indirin!"; 3 seri galibiyette büyük taç + "Mahalle Muhtarı" unvanı, devrilince özel duyuru.
  - **Tek oyunculu "Aynı Parkur":** Ölüm panelinde "Tekrar Dene" yanında; aynı seed ile yeniden başlar ve önceki deneme gri "Önceki sen" hayaleti olarak uçar (`user://son_deneme.dat`).
  - Küçük düzeltmeler: sahne değişince serbest kalan düğümü yakalayan zamanlayıcı lambdaları (`Lambda capture ... freed`) giderildi.
- **Testler:** İçe aktarma, load_all (`CHECKED 49 BAD 0`), CI (0 hata; yeni bot determinizm / beceri sıralaması / yeni oyuncu sınırı kontrolleri — ortalama ölüm seviyesi acemi 1.65, mahalleli 2.65, usta 4.6). Ekran görüntüleri 390x844 ve 360x640 (menü, bot penceresi, lobi bot satırı, oyun içi BOT rozeti, taç banner'ı, sonuç + RÖVANŞ, ölüm paneli + Aynı Parkur, hayalet). Headless Botlarla Oyna: 2 maç + rövanş + reddedip menüye dönüş. Ayrılmış oda + 1 istemci: 15 sn bot tamamlama, rövanş turu, kimse kabul etmeyince lobiye dönüş ve yeniden bot tamamlama. LAN host + istemci: bot ekle/çıkar/seviye, istemcinin bot ekleme denemesi reddedildi, rövanş, zaman aşımında "Kabul edenlerle başlat".
- **Yapılmadı / not:** Bot beceri olasılıkları gerçek oyunla kalibre edilmedi. İnternetsiz bot maçında sıralama Kırıntı bonusu verilmiyor (bilinçli). Rövanşı kabul etmeyen oyuncu odadan çıkarılıyor (lobide bekletilmiyor).

## #33 — Faz 11B: Ölüm Karesi, Günlük Görevler ve Seri
- **Tarih:** 2026-11-17
- **Dosyalar:** `core/DeathFrameRecorder.gd` (yeni), `scenes/ui/DeathComicCard.gd` (yeni), `autoload/Monetization.gd`, `autoload/AudioManager.gd`, `data/GameConfig.gd` ("Faz 11.3" / "Faz 11.4" sabitleri, `DAILY_TASKS`), `scenes/game/GameWorld.gd`, `scenes/ui/Hud.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Lobby.gd`, `scenes/entities/Player.gd`, `tools/ci_check.gd`
- **Eklenenler:**
  - **Ölüm Karesi:** Yerel oyuncu hayattayken her 0.25 sn'de ekran 9:16 kırpılıp 360x640'a küçültülür, son 8 kare yalnızca bellekte tutulur (diske yazılmaz). Yakalama art arda 1 kareden (16.7 ms) uzun sürerse aralık 0.5 sn'ye çıkar. Ölüm anında siyah-beyaz efektten önce son kare alınır. Headless/görüntüsüz ortamda yakalama atlanır, kart mekan + böcek yedek karesiyle kurulur.
  - 1080x1350 çizgi roman (`SubViewport`): 1. kare ~0.75 sn önce + sarı anlatı kutusu (saate göre "Gece 03:12. Mutfak sessiz…", rekora yakınsa "Rekor kapıdaydı…", kısa maçta "Her şey yolunda gidiyordu…"); 2. kare ölüm anı, böceğin üstünde yakınlaştırılmış ve eğik, patlama yıldızında ses efekti (terlik/üst/alt engel ŞAPP!, füze BUMM!, zemin PIRT!, tavan DONK!, sürpriz FIŞŞŞ!, hayalet terlik İNTİKAM!); 3. kare Faz 10 `CharacterPortrait` sinirli yüz + sinir repliği balonu. Kalın, köşeleri birkaç piksel oynayan el çizimi çerçeveler, beyaz boşluk, pastel nokta deseni, altta logo + "{n} kişiyi korkuttu" + bağlantı. Kareler böceğin konumuna göre ortalanır.
  - Ölüm panelinde (Paylaş ile yan yana) ve çok oyunculu sıralama ekranında "Ölüm Karesi" butonu → büyük önizleme, Paylaş (GodotShare görsel + "Böyle öldüm. Sen daha iyisini yapabilir misin? {link}", yoksa panoya) ve Kapat. Kart `user://olum_karesi.png` (yalnızca sonuncusu). Ayarlar'da "Ölüm Karesi" aç/kapat (kapalıysa yakalama yok, buton yok).
  - **Günlük görevler:** Tarihten üretilen seed ile 3 görev (herkes aynı gün aynı görevler), 28 parametreli görev havuzu (`GameConfig.DAILY_TASKS`; {n}, {karakter}; sum / tek maç / ulaşılan değer kipleri; günde en fazla 1 çok oyunculu ve 1 sosyal görev), ödül 30–80 Kırıntı. Olaylar yalnızca yerel insan oyuncudan gelir (botlar görev ilerletmez; Botlarla Oyna'da oyuncunun sataşması sayılır). Maç içi ilerleme HUD bildirim yığınında küçük hap ("Görev: 7/10 kişi korkutuldu"), sık güncellemeler 2 sn'de bir.
  - Günde 1 kez ödüllü reklamla görev değiştirme (yalnızca `is_rewarded_ad_available()` ise buton görünür). 3 görev bitince **Günün Sürprizi** (tarih seed'li; 100/150/200 Kırıntı veya 1 kostüm parçası; olası içerik ekranda yazılı, satın alınamaz).
  - **Kostüm parçası:** Ayrı kostüm sistemi kurulmadı; 3 parça = Pazar'daki sıradaki kilitli kostüm (`unlocked_skins`) açılır, hepsi açıksa parça başına 200 Kırıntı.
  - **Seri:** O gün ilk maç bitince seri 1 artar, gün kaçarsa 1'den başlar; 7 günlük takvim 20 → 30 → 40 → 50 → 60 → 80 Kırıntı → 7. gün kostüm parçası (döngü, sayı artmaya devam eder). Tam 1 gün kaçırıldıysa haftada 1 "Seriyi Kurtar" (ödüllü reklam). Saat geri alınırsa görev listesi sıfırlanmaz, seri artmaz.
  - Ana menü üst çubuğunda kanat çırpan böcek ikonu + seri sayısı (dokununca Görevler). Seri 7 / 30 / 100 olunca konfetili kutlama penceresi. Görevler ekranı: seri başlığı, takvim + günlük ödül, Seriyi Kurtar, 3 görev kartı (ilerleme, ödül, Al, Değiştir), Günün Sürprizi kutusu. Görevler rozeti: alınabilir ödül sayısı, yoksa bitmemiş görev için nokta.
  - Eski kayıt uyumu: v1 `[quests]` (pass/scare/play) aynı gün açılırsa yeni biçime (version 2) taşınır; `max_seen_date` / günlük bonus mantığı aynen korundu.
  - **İsim etiketleri (11A'dan):** 3+ botta etiketler üst üste biniyordu. Etiketler dikeyde sıralanıp çakışanlar yukarı kaydırılıyor, gövdeyle birlikte dönmüyor ve tüm böceklerin üstünde çiziliyor.
- **Testler:** İçe aktarma, load_all (`CHECKED 51 BAD 0`), CI (0 hata; yeni: aynı tarih = aynı 3 görev, 28 günde ≥10 farklı liste, havuz ≥25 / ödül 30–80 / bilinen olaylar, sürpriz determinizmi, ay-yıl geçişinde gün farkı, ses efekti eşlemesi, headless'ta yakalama atlanıyor ve kart yedek kareyle kuruluyor, HUD görev bildirimi). Görev/seri mantık betiği (v1 kayıt taşıma, olaylar, ödül bir kez, sürpriz, reklamla değiştirme, seri artışı / aynı gün / saat geri alma / Seriyi Kurtar haftada 1 / sıfırlanma / 7 kutlaması, kostüm parçası) hatasız. Pencereli çalıştırmada gerçek yakalamalı kart PNG'si üretildi ve incelendi. Ekran görüntüleri 360x640 ve 390x844: ölüm paneli, kart önizlemesi, sıralama + Ölüm Karesi, menü seri hapı, Görevler ekranı, tehlikedeki seri, 7 gün kutlaması, maç içi görev bildirimi, 4 botlu isim etiketleri. Headless Botlarla Oyna: 2 maç + rövanş hatasız.
- **Yapılmadı / not:** "Annem Geldi olayında yakalanma" görevi 11.6 ani olaylar gelince (11C) havuza eklenecek. Orta seviye telefonda FPS ölçümü yapılamadı (yavaş yakalama koruması var; masaüstünde yakalama ~1 kare altında). Kostüm parçasıyla açılan kostümler mevcut Pazar kostüm kayıtlarıdır; kostümlerin oyunda görünümü bu fazın konusu değil.

## #34 — Faz 11C: Mahalle Albümü ve Ani Olaylar
- **Tarih:** 2026-11-17
- **Dosyalar:** `core/PeopleArt.gd` (yeni), `scenes/entities/FogWall.gd` (yeni), `scenes/game/EventDirector.gd` (yeni), `scenes/ui/AlbumModal.gd` (yeni), `data/GameConfig.gd` ("Faz 11.5" / "Faz 11.6" sabitleri, `PEOPLE`, `EVENTS`, `DAILY_TASKS`, `NET_VERSION` 4), `scenes/game/ObstacleTimeline.gd`, `core/BotPlanner.gd`, `scenes/entities/SlipperObstacle.gd`, `scenes/entities/Player.gd`, `scenes/game/GameWorld.gd`, `scenes/ui/Hud.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/GuideModal.gd`, `autoload/Monetization.gd`, `autoload/NetworkManager.gd`, `autoload/AudioManager.gd`, `tools/ci_check.gd`
- **Eklenenler:**
  - **İnsan tipleri (11.5):** 12 tip (`GameConfig.PEOPLE`: ad, açılış seviyesi, açıklama, 3 çığlık lafı, renk, aksesuar, ses perdesi). Her engelin üst/alt tipi zaman çizelgesinde seed'den seçilir (ayrı RNG akışı; terlik/füze dizisi değişmedi), yeni tipler seviyeyle havuza girer. `insanlar/<id>_alt|ust.png` varsa o görsel, yoksa mevcut alt/üst görselin üstüne tipe özel yedek çizim (başörtüsü, bigudi, kasket, kask, kulaklık, gözlük, önlük, maske, kuşak; üst kolda yen rengi/deseni + bilek aksesuarı). Kafa hizası, kaide ve kafadan zemine çarpışma kutusu aynen kaldı (`--debug-collisions` görüntüsüyle bakıldı). Korkutma balonunda tipin çığlık lafı; üst engel korkutması da sayılır.
  - **Mahalle Albümü:** Bir tipin yanından ilk kıl payı geçişte kart açılır ("Yeni komşu: X!" şeridi + çığlık). 1 / 10 / 50 korkutmada Bronz / Gümüş / Altın. Yalnızca yerel insan oyuncu ilerletir (botlar ilerletmez; Botlarla Oyna ve çok oyunculuda ilerler). Kayıt şifreli `save.cfg` `[album]`; maç içinde kademe değişince, maç sonunda/yarıda kalınca yazılır. Ödüller: hepsi Bronz → 500 Kırıntı, hepsi Gümüş → `unlocked_skins`'e sıradaki kilitli kostüm (kalmadıysa 1000 Kırıntı), hepsi Altın → "Mahallenin Kâbusu" unvanı. Unvan isim etiketinin altında görünür; çok oyunculuda yeni `report_title` RPC'si (`_rpc_guard` + beyaz liste) ile yayılır.
  - Ana menü üst çubuğunda Ayarlar'ın yanında "Albüm" düğmesi (alt gezinme değişmedi). `ModalAlbum`: 3 sütun 12 kart (kademe renginde çerçeve, kilitliyse silüet + "Seviye N'de ortaya çıkar"), tamamlama ödülleri satırları. Karta dokununca `ModalAlbumCard`: büyük görsel, ad, açıklama, korkutma sayısı, sonraki kademeye kalan, çığlık sesi (tipin perdesiyle).
  - **Ani olaylar (11.6):** `GameConfig.EVENTS`; zamanlama `ObstacleTimeline` içinde seed'den (ağ mesajı yok; çok oyunculu, LAN ve Botlarla Oyna'da herkes aynı anda görür). Aynı anda tek olay, füze evresine ±2 sn yaklaşmaz, bir olayın bitişiyle sonrakinin başlangıcı arasında en az 45 sn. Her olayın ilk görülüşünde tanıtım şeridi.
    - **Annem Geldi (Sv 3+):** anahtar sesi, "ANAHTAR SESİ! KÜÇÜL!", soldan sarı ışık şeridi; Aktif-2 bekleme süresi dolar ve düğme parlar. 1.2 sn sonra ışık (beyaz parlama + sıcak ton): küçülmemiş / kalkan / hayalet fazında olmayan böcek 1 sn donar ("Yakalandım!"), diğerleri +1 kombo ve "Sıvıştın!" (görev olayı `annem_escape`). Botlar seed'li görsel küçülme + balon.
    - **Belediye İlaçlıyor (Sv 5'e girişte, sonra her 3 seviyede):** siren, ilaçlama kamyoneti, 6+ sn normal engel yok, deliği seed'li 5 sis duvarı; her duvar ekrana girmeden 0.9 sn önce sağ kenarda delik hizasında yanıp sönen ok. Sis öldürür (ölüm sebebi `belediye`); Diva kalkanı, Halay hayalet fazı ve Yurt pasifi korur. Hayatta kalana +40 Kırıntı ve akışta "{isim} belediyeyi atlattı!". `BotPlanner` sis duvarlarını da engel listesine katar (sunucu ve istemci aynı planı kurar).
    - **Elektrik Kesildi (Sv 4+):** 6 sn neredeyse tam karanlık (dünya üstü katman); yalnızca böcek gözleri ve engellerin soluk konturu görünür, o sırada gelen engellerde aralık +40 px. Bitince "Elektrik geldi!" + buzdolabı sesi.
    - **Misafir Var (Sv 2+):** 8 sn Ödü Kopan puanı x2, kutu sıklığı x1.5, engellerde misafir kılığı (şapka, papyon, çay tepsisi), ölüm satırına "…hem de misafirin önünde!". Sunucunun skor sınırı misafir engellerinde iki katı.
    - Olay sesleri dosya yoksa sentezlenir (anahtar, siren, klik, buzdolabı, kapı zili, çığlık).
  - Günlük görev havuzuna "Annem Geldi olayında {n} kez yakalanma" (`annem_kac`). Rehber'e "Ani Olaylar" sayfası (her olay için çizim ikon + tek cümle). `NET_VERSION` 3 → 4.
- **Testler:** İçe aktarma, load_all (`CHECKED 55 BAD 0`), CI (0 hata; yeni: 40 seed'de aynı seed = aynı olaylar/sis duvarları, olaylar arası ≥45 sn, füze evresiyle çakışma yok, seviye alt sınırları, her seed'de Sv 5'te Belediye, sis deliği sınırları ve art arda erişilebilirlik, sis bölgesinde normal engel yok, Elektrik aralık bonusu, insan tipi seviye kuralı ve determinizmi, sis duvarlı bot planı determinizmi, albüm eşikleri/metinleri, zorla tetikleme, 4 olayın çalışan dünyada başlat/ilerlet/bitir akışı, albüm penceresi 12 kart). Zorla tetiklenen olay ekran görüntüleri 360x640 ve 390x844 (Annem Geldi, Belediye ok uyarısı + duvarlar, Elektrik Kesildi, Misafir Var), `--debug-collisions` görüntüsü, menü, albüm, büyük kart ve Rehber sayfası görüntüleri. Headless Botlarla Oyna: 2 maç + rövanş hatasız; zorla Belediye ile botlar sis duvarında `belediye` sebebiyle elendi.
- **Yapılmadı / not:** İnsan tipleri için gerçek görsel yok; hepsi aynı temel figür + tipe özel aksesuar/renk yedek çizimi (`assets/sprites/insanlar/<id>_alt.png` / `_ust.png` eklenince otomatik kullanılır). Olay ses dosyaları yok (sentez). Belediye her 3 seviyede ve 45 sn kuralı birlikte uygulanınca Sv 5'ten sonra araya başka olay nadiren sığıyor (40 seed'de Annem 7, Elektrik 7 kez); sıklık istenirse kural "başlangıçlar arası 45 sn" yapılabilir. Annem Geldi'de botların küçülmesi yalnızca görsel (bot ölüm planı değişmez). Elektrik karanlığı PointLight yerine çizim katmanı (gözler + kontur). Betikten `draw_texture` ile çizilen doku bu sürücüde beyaz çıktığı için albüm görselleri `TextureRect` + aksesuar katmanıyla gösteriliyor.

## #35 — Faz 11D: Kendi Lafını Kaydet (Benim Lafım)
- **Tarih:** 2026-11-18
- **Dosyalar:** `core/VoiceClip.gd` (yeni), `scenes/ui/VoiceRecorderModal.gd` (yeni), `scenes/ui/PlayerSafetyUi.gd` (yeni), `web/gizlilik.html` (yeni), `autoload/NetworkManager.gd`, `autoload/AudioManager.gd`, `data/GameConfig.gd` ("Faz 11.7" sabitleri, `NET_VERSION` 5), `scenes/ui/MainMenu.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/Hud.gd`, `scenes/game/GameWorld.gd`, `project.godot` (`audio/driver/enable_input`), `export_presets.cfg`, `.gitignore`, `tools/ci_check.gd`
- **Eklenenler:**
  - **Kayıt ekranı:** Ayarlar → "Benim Lafım" → "Aç" (`ModalBenimLafim`). 3 yuva sekmesi (Laf atma / Sataşma / Zafer), büyük mikrofon butonu: basılı tut = kaydet (en fazla 2.0 sn, süre dolunca kendisi durur), kayıtta kırmızı canlı dalga formu (`AudioEffectCapture`) ve ilerleme çizgisi. `AudioStreamMicrophone` yalnızca buton basılıyken oluşturulur; `Mic` bus'ı (sessiz, Capture + `AudioEffectRecord`) ilk kayıtta kurulur, pencere kapanınca akış kapatılır.
  - Kayıttan sonra otomatik: mono → 2.0 sn sınırı → 16 kHz (pencere ortalamalı indirme) → baş/son sessizlik kırpma (eşik 0.04, 40 ms pay) → normalize (tepe 0.89). Çok kısa/sessiz kayıt reddedilir ("Ses duyulmadı..."). Taslak önce dinlenir: "Dinle" (ham, SFX bus) ve "Böcek Sesiyle Dinle" (Voice bus, seçili karakterin `voice_pitch` x 1.2 + mevcut kompresör/EQ). "Kaydet" → `user://benim_lafim_<yuva>.wav` (`save_to_wav`), "Sil" dosyayı ve taslağı siler. WAV okuma için küçük RIFF okuyucu (yalnızca 16 bit PCM, boyut sınırlı).
  - **Android izni:** `permissions/record_audio=true` (Android ve Android Release AAB). İzin yalnızca mikrofon butonuna ilk basışta `OS.request_permission("android.permission.RECORD_AUDIO")` ile istenir, sonuç `on_request_permissions_result` ile gelir; reddedilirse açıklayıcı mesaj, mikrofon butonu "Mikrofon kapalı" olur, oyunun geri kalanı etkilenmez. **iOS:** `privacy/microphone_usage_description` Türkçe metin.
  - **Kullanım:** Laf menüsünde 8. seçenek "Benim Lafım (sesli)" (yalnızca kayıt varsa ve oda izin veriyorsa; yeni hızlı sohbet indeksi 98, balon "(sesli laf)"; sunucu yalnızca gönderenin sesi kendisine ulaşmışsa yayınlar). Sataşma eşyasında "Özür dilerim pıttığım" sesinin yerine gönderenin "Sataşma" sesi, sıralama ekranında kazananın "Zafer" sesi (yoksa eski sesler). Çalma her zaman gönderenin karakter perdesiyle Voice bus'tan.
  - **Ağ paylaşımı:** Yalnızca Özel Oda ve LAN. İstemci kendini oyuncu listesinde ilk gördüğünde (kayıt tamamlanınca, lobide) yuva başına bir kez `upload_custom_voice` (ayrı güvenilir kanal 2): 11025 Hz 16 bit PCM + ZSTD, yuva başına ≤ 48 KB sıkıştırılmış ve ≤ 44200 bayt açılmış (2 sn). Sunucu: `_rpc_guard` + üyelik, Hızlı Oyun'da ve maç sırasında ret, yuva başına oturumda tek kabul, boyut ve açılma doğrulaması (açılınca büyüyen paket reddi); sesi yalnızca bellekte tutup diğer üyelere `relay_custom_voice` ile aktarır, yeni gelene odadaki sesleri bir kez gönderir, oyuncu çıkınca siler; diske yazmaz, loglamaz. LAN host da oyuncu olduğundan kendi seslerini önbelleğe koyar, gelenleri doğrudan belleğe alır. Alıcı da doğrular ve yalnızca bellekte tutar. **Hızlı Oyun'da** istemci kod seviyesinde göndermez, sunucu reddeder, alıcı kabul etmez, hiçbir yerde çalınmaz.
  - **Kontrol ve güvenlik:** Ayarlar'da "Arkadaşların özel seslerini çal" (settings.cfg `[audio] friend_voices`). Lobide oda sahibine "Özel sesler: Açık/Kapalı" (yalnızca Özel Oda/LAN; kapalıyken sunucu aktarmaz, kimse çalmaz, lobide "· Özel sesler kapalı"). Lobide her diğer gerçek oyuncunun kartı altında "Bu oyuncuyu sustur" / "Bildir"; maç içinde "Hayatta" hapına dokununca "OYUNCULAR" penceresi (aynı düğmeler). Susturma oturum boyu: o kişinin özel sesleri, hızlı sohbet balonları ve sataşma lafı çalmaz/görünmez.
  - **Bildir:** Sebep seçimi (Rahatsız edici ses / Küfür-hakaret / Uygunsuz isim / Diğer); ayrılmış sunucuya oyuncu, oda kodu ve sebep gider, sunucu `server/reports.log`'a tek satır yazar (dışa aktarılmış sunucuda çalıştırılabilir dosyanın yanında `reports.log`). Ses verisi gönderilmez. Kişi başına aynı hedefe 1, oturumda en fazla 5 bildirim; sunucuda eş başına üst sınır. **LAN'da** sunucu olmadığı için (host da oyuncu, bildirilen kişi olabilir) bildirim cihazda `user://bildirim_kuyrugu.cfg` kuyruğuna yazılır (en fazla 10) ve bir sonraki çevrimiçi odaya katılınca `submit_queued_report` ile iletilip silinir (log satırında `oda=LAN`).
  - `web/gizlilik.html`: oda.html üslubunda gizlilik taslağı; mikrofon bölümü (yalnızca basılı tutarken açılır, ilk basışta izin, cihazda saklanır, yalnızca davetli oda üyelerine iletilir, Hızlı Oyun'da asla, sunucuda saklanmaz/loglanmaz, alıcıda yalnızca bellekte), susturma ve bildirim maddeleri.
  - `NET_VERSION` 4 → 5. `server/reports.log` .gitignore'da.
- **Testler:** İçe aktarma, load_all (`CHECKED 58 BAD 0`), CI (0 hata; yeni 11D: sentetik PCM ile sessizlik kırpma süresi, normalize tepe, 16 kHz'e indirmede 440 Hz korunuyor (~880 geçiş/sn), 2.6 sn kaydın 2.0 sn'ye kesilmesi, sessiz kaydın reddi, WAV yaz/oku, geçersiz yuva reddi, ağ paketi (1.4 sn: 23808 → 4452 bayt; en kötü durum 2 sn gürültü: 44100 → 44110 bayt ≤ 48 KB), yanlış boyut / 48 KB üstü / açılınca büyüyen paket reddi, hızlı sohbet indeksi 98, Hızlı Oyun kapısı, kayıt penceresinin sentetik kayıtla taslak oluşturması ve mikrofon akışı/`Mic` bus'ının kayıt başlamadan açılmaması, oyuncular penceresi). Ayrılmış oda (Özel) + 2 istemci: iki taraf da karşı tarafın 3 yuvasını aldı (11025 Hz; yeni gelene önbellekten, sonra gelenin yüklemesi aktarımla), tekrar / 48 KB üstü / geçersiz yuva yüklemeleri reddedildi (alıcıda yeni olay yok), sesli laf iletildi, susturunca çalmıyor, bildirim `reports.log`'a yazıldı (ikinci bildirim engellendi), LAN kuyruğu çevrimiçi odada iletildi, oda sahibi sesleri kapatınca sesli laf iletilmedi, sahip olmayanın açma isteği yok sayıldı. Hızlı Oyun odası + 2 istemci: otomatik gönderim yok, zorla gönderilen ses ve sesli laf sunucuda reddedildi, alıcıda hiç ses yok. LAN host + istemci: karşılıklı 3'er yuva, host'un sesli lafı istemcide, LAN bildirimi yerel kuyrukta. Ekran görüntüleri 360x640 ve 390x844: Benim Lafım (taslak dalga formu, canlı kayıt görünümü), Ayarlar bölümü, lobi Sustur/Bildir + Özel sesler düğmesi, Bildir penceresi, maç içi Oyuncular penceresi, 8 seçenekli laf menüsü. Headless Botlarla Oyna hatasız.
- **Yapılmadı / not:** Gerçek mikrofon kaydı headless ortamda denenemedi (kayıt yolu sentetik PCM ile birim testli; `AudioEffectRecord` / `AudioStreamMicrophone` bağlantısı gerçek cihazda denenmeli). Android izin akışı cihazda denenmedi. Ayrılmış sunucu bildirim günlüğü UTC zaman damgalı; Eşleştirici'ye ayrı bildirim kanalı eklenmedi (kuyruk oda sunucusu üzerinden gider). Maç içinde oyuncu kartı olarak "Hayatta" hapı kullanıldı (dokunmak uçuşu tetiklemez); sıralama satırları dokunulabilir yapılmadı.


## #36 — Faz 12A-B: Böcek Kimliği, Mahalle bağlantısı ve arkadaşlık
- **Tarih:** 2026-11-18
- **Dosyalar:** `autoload/Mahalle.gd` (yeni autoload), `server/UserStore.gd` (yeni), `server/MahalleHub.gd` (yeni), `scenes/ui/FriendsUi.gd` (yeni), `web/arkadas.html` (yeni), `server/Matchmaker.gd`, `server/RoomServer.gd`, `autoload/NetworkManager.gd`, `data/GameConfig.gd` ("Faz 12.1–12.3" sabitleri, `NET_VERSION` 6, `MM_MAX_CONNECTIONS` 128), `scenes/ui/MainMenu.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/Hud.gd`, `project.godot`, `server/SUNUCU_KURULUM.md`, `web/README.md`, `.gitignore` (`server/data/`), `tools/ci_check.gd`
- **Eklenenler:**
  - **Böcek Kimliği (12.1):** İlk çevrimiçi girişte (Çevrimiçi / Arkadaşlar ekranı) `hello` kimliksiz gider, sunucu `#XXXX-XXXX` kimlik (karışmayan 32 karakter, `Crypto` rastgele, benzersiz) + 32 baytlık gizli anahtar verir. Cihazda `user://hesap.cfg` şifreli (`save_encrypted_pass`); sunucu yalnızca SHA-256 özetini tutar, karşılaştırma sabit zamanlı. Anahtar ve kurtarma kodu hiçbir yerde loglanmaz. Ad değişebilir, kimlik değişmez.
  - **Kurtarma Kodu:** Ayarlar → Hesabım → "Kurtarma Kodu" (16 karakter, sunucuda özeti; yenisi eskisini geçersiz kılar; kimlik başına saatte 5). "Kimliğimi Geri Yükle": kimlik + kod; doğruysa yeni anahtar üretilir, eski cihazın açık oturumu "Kimliğin başka bir cihazda geri yüklendi" ile kapanır ve eski anahtar artık geçmez ("Bu cihaza yeni kimlik al" seçeneği). Kaba kuvvete karşı: geri yükleme IP başına saatte 10, kimlik başına saatte 5 (sınır dolunca doğru kod da reddedilir), hatalı kimlik doğrulama IP başına saatte 30, yeni kimlik IP başına saatte 10.
  - **users.json:** `{id: {name, char, title, token_hash, recovery_hash, created, last_seen, friends, requests_in, requests_out, blocked, rejected_by, req_day, req_count, stats{matches, wins, muhtar, album}}}`; bellekte, değişiklik en geç 5 sn içinde diske (`.tmp` + yeniden adlandırma), açılışta bozuksa `.tmp` / en yeni yedek. Günlük `users_YYYYMMDD.json`, son 7 tutulur. Veri klasörü `--data-dir=` ile değiştirilebilir (dışa aktarılmış sunucuda çalıştırılabilir dosyanın yanındaki `data/`). `blocked` alanı 12D için hazır.
  - **Kalıcı Mahalle bağlantısı (12.2):** Aynı TCP 7700; `hello` sonrası bağlantı kalıcı oturuma yükselir, kısa bağlantı kuralları (5 sn boşta, IP başına 4, yanıt sonrası kapanma) aynen kaldı. Oturum kuralları: boşta 60 sn (istemci 20 sn'de ping), kimlik başına 2 bağlantı (yenisi gelince en eskisi kapanır), kimlik başına dakikada 60 mesaj (aşınca bağlantılar kapanır, 5 dk bekletilir), IP başına 16, toplam 2000 oturum. İstek/yanıt `rid` ile, sunucu itmeleri ayrı `op` (`presence`, `friend_request`, `friend_added`, `friend_removed`, `request_gone`, `kicked`); 12C davetleri aynı kanala yeni `op` olarak eklenecek.
  - İstemci (`Mahalle.gd`): kopunca 2, 4, 8 … 60 sn geri çekilme; arka planda 30 sn sonra kapanır, öne gelince açılır; bağlanamazsa "Arkadaşlar" girişi ve "Çevrimiçi Oyna" gri (tek oyunculu, LAN, Botlarla Oyna etkilenmez). Oda kodu, ad/karakter/unvan ve istatistikler (toplam maç, Muhtar sayısı, albüm) değişince sunucuya gider.
  - **Durum:** Oda sunucusu 2 sn'lik `room_status` mesajına odadaki kimlikleri (`uids`) ekler, maç sonunda `room_result` (kazananın kimliği) gönderir; galibiyet yalnızca buradan sayılır. Oyuncu kimliği odaya yeni `report_user_id` RPC'siyle bildirilir (`_rpc_guard`, biçim kontrolü, odada tekrar yok; `register_player` imzası değişmedi). 12C'deki giriş biletine kadar doğrulanmadığı için eşleştirici, kullanıcının kendi oturumunun bildirdiği oda koduyla oda listesini karşılaştırır (uyuşmazsa durum/galibiyet sayılmaz). Durum değişince çevrimiçi arkadaşlara anında `presence`: Çevrimiçi (yeşil) / Odada (3/5) (sarı) / Maçta (turuncu) / Son görülme (gri).
  - **Arkadaşlık (12.3):** Kimlikle (# ve tire isteğe bağlı, küçük harf, bağlantı yapıştırma), paylaşım bağlantısıyla (`ucanbocek://arkadas/<ID>` → "İstek gönderilsin mi?"), Son Oynadıkların sekmesinden (çevrimiçi/LAN maç sonucundan son 20 gerçek oyuncu, botlar hariç) ve lobi/sıralama kartından profil kartı → "Arkadaş Ekle". Karşılıklı istek otomatik arkadaşlık. Sınırlar: 100 arkadaş, günde 30 istek, reddedilene 24 saat. Bağlantı yokken gönderilen istek sıraya alınır (en fazla 10), bağlanınca gider.
  - **Arayüz:** Ana menüde isim kutusunun altında "Böcek Kimliğin: #XXXX-XXXX" + Kopyala / Paylaş (paylaşım metni + `arkadas.html?k=`). Alt gezinmeye "Arkadaşlar" (Görevler ile Yetenekler arası, gelen istek sayısı rozeti). Arkadaşlar ekranı: Arkadaşlar / İstekler / Son Oynadıkların sekmeleri, sıralama odada → maçta → çevrimiçi → çevrimdışı (son görülmeye göre); satırda ikon, ad, kimlik, durum noktası ve yazısı; maçtakinde "Maç bitince katılabilirsin"; dokun = profil, uzun bas = Profil / Arkadaşlıktan Çıkar. Profil kartı: `CharacterPortrait` (gururlu), ad, kimlik, unvan, durum, toplam maç / galibiyet / Mahalle Muhtarı / albüm. Gelen istek bildirim şeridi ([Kabul] [Reddet], maç sırasında bekletilir). Lobide ve sıralama ekranında gerçek oyuncu kartında kimlik (botlarda yok), dokununca profil kartı. Ayarlar → Hesabım.
  - `web/arkadas.html` (`oda.html` mantığı, kimlik alfabesiyle doğrulama), `SUNUCU_KURULUM.md`'ye yedekleme / SQLite notu ve oturum sınırları, `web/README.md`'ye Android intent-filter adımları.
- **Testler:** İçe aktarma, load_all (`CHECKED 62 BAD 0`), CI (0 hata; yeni 12A-B: kimlik/kod normalleştirme ve biçim, sabit zamanlı karşılaştırma, güvenli yazım ve `.tmp` kalmaması, dosyada düz anahtar olmaması, 9 eski yedekten 7'ye budama, yeniden yüklemede anahtar doğrulama, ret sonrası 24 saat ve süre dolunca izin, karşılıklı arkadaşlık, günde 30 istek, 100 arkadaş sınırı, kimlik başına 2 bağlantı, kurtarma deneme sınırı (sınırdan sonra doğru kod da ret), geri yüklemede eski anahtarın geçersizleşmesi, dakikada 60 mesaj ve 5 dk bekletme, pencerelerin kurulması). Yerel eşleştirici + 3 headless istemci: kimlik alındı; küçük harf/tireli kimlikle ve bağlantıyla istek; kendine / olmayan kimliğe ret; kabul iki tarafta görünür; ret sonrası 24 saat mesajı; karşı istek kabulü. A özel oda kurup maç oynadı, B ve C anında Odada (1/5) → Maçta → Odada → Çevrimiçi → Son görülme gördü; galibiyet `room_result` ile 1. Eşleştirici öldürülüp açıldı: 3 kullanıcı ve arkadaşlıklar yerinde, istemciler aynı kimlikle bağlandı; günlük yedek oluştu, eski yedekler 7'ye budandı. Kurtarma: yanlış kodla ret (yeni kimlik açılmadı), doğru kodla yeni cihaz aynı kimlik ve arkadaşları aldı, eski cihaz anında atıldı, yeniden açılınca "Kimlik doğrulanamadı". Arka planda 30 sn kapanma ve öne gelince yeniden bağlanma; sunucusuzken geri çekilme ve gri görünüm. Kısa bağlantı regresyonu (oda açma / hız sınırı / yerel kısıtı / 5 sn boşta / 4 KB tampon) değişmedi. Ekran görüntüleri 360x640 ve 390x844: ana menü (kimlik satırı, 5'li alt gezinme + rozet), Arkadaşlar 3 sekme, profil kartı, Hesabım, bildirim şeridi, lobi kimlikleri, çevrimdışı gri görünüm.
- **Yapılmadı / not:** Android'de `ucanbocek://` bağlantısının oyunu açması için Android derleme şablonu (`android/build/`) + intent-filter ve bağlantıyı ileten küçük eklenti gerekiyor (adımlar `web/README.md`'de; `Mahalle` `UcanBocekDeepLink` tekilini ve komut satırını okuyor). O zamana kadar bağlantı/kimlik "Arkadaş Ekle" kutusuna yapıştırılabiliyor. "Davet Et" / "Oda Kur ve Davet Et" / "Katıl" düğmeleri ve Engelle 12C/12D'ye bırakıldı (gizli). Oyuncu kimliği oda sunucusunda henüz doğrulanmıyor (12C giriş bileti). Arkadaşlar ekranı sekme değişince içerik kadar büyüyüp küçülüyor. Toplam maç ve Muhtar sayısı istemci beyanı; yalnızca galibiyet sunucu hesabı.


## #37 — Faz 12C-D: Davet, oda gizliliği, giriş bileti, engelle/bildir, hesap silme ve TLS
- **Tarih:** 2026-11-18
- **Dosyalar:** `net/RoomTicket.gd` (yeni), `net/NetStream.gd` (yeni), `server/DeleteHttp.gd` (yeni), `server/moderation.json` (yeni), `web/hesap-silme.html` (yeni), `server/MahalleHub.gd`, `server/Matchmaker.gd`, `server/RoomServer.gd`, `server/UserStore.gd`, `autoload/Mahalle.gd`, `autoload/NetworkManager.gd`, `data/GameConfig.gd` ("Faz 12.4–12.5" sabitleri, `NET_VERSION` 7, `USE_TLS`), `scenes/ui/FriendsUi.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Lobby.gd`, `server/SUNUCU_KURULUM.md` (bölüm 8–10), `web/gizlilik.html`, `web/README.md`, `tools/ci_check.gd`
- **Eklenenler:**
  - **Giriş bileti:** Oda açma/katılma artık yalnızca kimliği doğrulanmış Mahalle oturumundan (`room_quick`, `room_create`, `room_join_code`, `join_friend`, `invite_accept`); eski kısa istekler "Önce Mahalle'ye bağlan (oyunu güncelle)" ile reddedilir. Eşleştirici `{kimlik, oda kodu, 60 sn, tek kullanımlık rastgele, gizli ad bayrağı}` + HMAC-SHA256 bilet verir; oda sunucusu `register_player(..., bilet)` ile imzayı, kodu, süreyi doğrular, aynı bileti ikinci kez kabul etmez, aynı kimliği iki kez almaz. `players[pid].uid` biletten gelir; `report_user_id` ayrılmış odada yok sayılır (yalnızca LAN), Mahalle oturumundaki oda kodu çapraz kontrolü kaldırıldı (durum oda sunucusunun doğrulanmış listesinden). Anahtar `UCAN_BOCEK_TICKET_KEY` ortam değişkeniyle oda süreçlerine geçer (komut satırında yok, oda okuyunca siler; verilmezse rastgele). Oda yerleri bilet verilince 60 sn ayrılır (dolu oda yarışı yok).
  - **Oda gizliliği:** Kodla açık / Sadece arkadaşlarım (varsayılan) / Sadece davetliler; Çevrimiçi Oyun penceresinde oda kurmadan önce ve lobide oda sahibi (maç dışında) değiştirebilir (`request_room_privacy`, oda durumu anında eşleştiriciye). Kodla girişte gizliliğe göre "Bu oda sadece oda sahibinin arkadaşlarına açık." / "Bu oda sadece davetlilere açık." Lobide sahip olmayanlara gizlilik adı.
  - **Davet:** Lobide "Arkadaş Davet Et" (sahibe; Kodla açık / Arkadaşlarım odalarında herkese) ve arkadaş satırı menüsünde "Odama Davet Et". Davet popup'ı (karakter portresi + balon "Ayşe seni mutfağa çağırıyor! (Oda: KTRB, 2/5)", [Katıl] [Sonra], 30 sn geri sayım); maçtaysa popup maç bitene kadar bekler. Arkadaşlar ekranında "Bekleyen davetler" (Katıl / Sil, kalan dakika); davet 10 dk geçerli, kişi başına 10 bekleyen, dakikada 10 davet; alt gezinme rozeti istek + davet. Çevrimdışı arkadaşa "Arkadaşın çevrimdışı. Bağlantıyı WhatsApp'tan gönder?" (oda bağlantısı paylaşımı). Arkadaş satırında Odada / Maçta için "Katıl"; oda maçtaysa "Maç bitince otomatik katıl" (15 dk tutulur, Vazgeç), maç bitince eşleştirici otomatik bilet iter ve istemci lobiye geçer.
  - **Engelle:** Profil kartında ve arkadaş menüsünde (onaylı); arkadaşlık, istekler ve davetler iki yönde silinir; engellenen istek/davet gönderemez, profili göremez, aynı odaya (kodla açık dahil, ayrılmış yerler sayılır) giremez, Hızlı Oyun'da aynı odaya düşmez. Hesabım → Güvenlik → Engellenenler (Engeli Kaldır), en fazla 200.
  - **Bildir (profil kartı):** Uygunsuz isim / Taciz / Hile / Diğer → `reports.log`'a `kaynak=profil` satırı, kimlik başına saatte 10. `moderation.json` `hide_names` listesindeki kimliklerin adı başkalarına ve oda sunucusunda "Böcek #XXXX" görünür; dosya 60 sn'de bir değişirse yeniden yüklenir. Dakikada 60 mesaj sınırı 12A-B'deki gibi.
  - **Hesabımı Sil:** Hesabım → Güvenlik → Hesabımı Sil; kimliği yazınca "Kalıcı Olarak Sil" açılır. Sunucu kaydı, diğerlerinin arkadaş/istek/engel/ret listelerindeki izleri, davetler ve bekleyen otomatik katılımlar silinir; günlük yedeklerdeki kopyalar da temizlenir; kimlik `deleted_ids.json`'a girer ve bir daha verilmez. Cihazda `hesap.cfg` silinir (Kırıntı, karakterler, satın alımlar kalır); arkadaşlara anında `friend_removed`.
  - **Web hesap silme:** `web/hesap-silme.html` (kimlik + kurtarma kodu formu, onay kutusu, kodu yoksa `{DESTEK_EPOSTA}`) → eşleştiricideki küçük HTTP ucu `POST /hesap-sil` (port 7701): yalnızca POST (diğerleri 405), başlık 4 KB, gövde 1 KB, 5 sn zaman aşımı, 16 bağlantı, IP başına dakikada 20 istek + saatte 10 silme denemesi, kimlik başına saatte 5; CORS yok, güvenlik başlıkları, yanıt kaçışlı HTML; logda kimlik/kod yok.
  - **TLS:** `GameConfig.USE_TLS` (yerelde `--tls`); eşleştirici 7700 ve HTTP ucu `StreamPeerTLS` + `TLSOptions.server()` (sertifika `--tls-cert=`/`--tls-key=` ya da `data/tls/`), istemci ve oda süreçleri TLS istemci. Sertifika yüklenemezse sunucu şifresiz açılmaz. Yayın derlemesinde TLS kapalıysa konsola büyük uyarı. Debug derlemede `--tls-trust=<pem> --tls-cn=` ile kendinden imzalı sertifikaya güvenme. `SUNUCU_KURULUM.md`: alan adı, certbot, yenileme kancası, sertifika yolları, bilet anahtarı (systemd `Environment=`), 7701 portu, moderasyon ve silme.
  - `web/gizlilik.html`: "Böcek Kimliği ve arkadaşlar" bölümü (ne tutulur, neden, kişisel bilgi toplanmaz, kim görür, nasıl silinir), profil bildirimi maddesi.
- **Testler:** İçe aktarma, CI (`CiCheck.tscn`, 0 hata; yeni 12C-D: bilet geçerli / başka oda / süresi geçmiş / sahte imza / gövde değiştirme / başka anahtar / boş, tek kullanım ve gizli ad, hub gizlilik-davet-kabul-otomatik katılım-engel-Hızlı Oyun-profil-moderasyon-bildirim-silme, silinen kimliklerin kalıcılığı, web silme, HTTP ayrıştırma/405/404/413/kaçış/CORS yok, pencereler). Yerel eşleştirici + 4 headless istemci uçtan uca: davetliler/arkadaşlarım odasına yabancının ve arkadaşın kodla girişi reddedildi, kodla açıkta kabul; arkadaşlarım odasına "Katıl" biletle (uid kayıtlı); davet popup'ı + Katıl; arkadaş olmayana davet reddi; biletsiz / süresi geçmiş / sahte / başka oda bileti bağlantıyı kesti; engel sonrası kodla açık odaya ve isteğe ret; maçtaki odaya Katıl → "Maç sürüyor" → otomatik katılım maç bitince (oda 2 kişi); maçtayken gelen davet popup'ı maç bitince açıldı; Hızlı Oyun'da engelli iki kişi farklı odalara düştü; Hesabımı Sil (yanlış onay reddi, hesap.cfg silindi, arkadaş listeleri güncellendi); web ucu GET 405, yanlış kod reddi, doğru kodla silme ("Hesabın silindi" ile oturum kapandı). TLS: kendinden imzalı sertifikayla eşleştirici, güvenen istemci bağlandı ve Hızlı Oyun bileti aldı (oda süreci de TLS ile bağlı), güvenmeyen istemci ve düz TCP istemci reddedildi, HTTPS silme ucu yanıt verdi. Ekran görüntüleri 360x640 ve 390x844: davet popup'ı, Çevrimiçi Oyun gizlilik seçici, lobi gizlilik + Arkadaş Davet Et, Bekleyen davetler, davet edilecek arkadaşlar, Hesabım, Hesabımı Sil onayı. Kullanıcı verisi testlerden önce yedeklendi, sonra geri yüklendi.
- **Yapılmadı / not:** Gerçek alan adı + Let's Encrypt sertifikası ve `USE_TLS = true` yayın öncesi yapılacak (adımlar `SUNUCU_KURULUM.md` bölüm 9); `{DESTEK_EPOSTA}` ve `hesap-silme.html` içindeki `SILME_UCU` yer tutucu. Oyun içi ENet trafiği şifresiz (kişisel veri yok). Bilet anahtarı ortamda verilmezse eşleştirici yeniden başladığında açık odalara yeni giriş olmaz. Bildirimler incelemesi elle (`reports.log` + `moderation.json`). 360x640'ta lobi kalabalık ama kesilme yok.

## #38 — Faz 13A: Sesli sohbet
- **Tarih:** 2026-11-18
- **Dosyalar:** `net/VoiceChat.gd` (yeni), `net/VoiceJitterBuffer.gd` (yeni), `scenes/ui/VoiceChatUi.gd` (yeni), `autoload/NetworkManager.gd`, `autoload/AudioManager.gd`, `autoload/Mahalle.gd`, `data/GameConfig.gd` ("Faz 13A" sabitleri, `NET_VERSION` 8), `scenes/ui/Lobby.gd`, `scenes/ui/Hud.gd`, `scenes/game/GameWorld.gd`, `scenes/entities/Player.gd`, `scenes/ui/PlayerSafetyUi.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/GuideModal.gd`, `export_presets.cfg` (iOS mikrofon açıklaması), `web/gizlilik.html`, `web/README.md`, `tools/ci_check.gd`
- **Eklenenler:**
  - **Eklenti kapısı:** Opus kodlama/çözme TwoVoip GDExtension'ından (`TwovoipOpusEncoder`, `AudioStreamOpus`); sınıflar `ClassDB.class_exists` ile aranır, statik tip yok, çağrılar dinamik. Eklenti yoksa sesli sohbet seçenekleri (Ayarlar bölümü, lobi kutusu, HUD ikonu, "Ses" butonu, katılma penceresi) hiç görünmez; oyun hatasız çalışır.
  - **Ağ:** Paket = [bayrak (bit0 konuşma sonu)][16 bit sıra][Opus]. Kanal 3, `unreliable_ordered` (kanal 2 Faz 11D Benim Lafım güvenilir aktarımında, çakışmasın diye ayrı kanal). İstemci -> sunucu `send_voice_chat`, sunucu/LAN host -> dinleyenler `relay_voice_chat`; sunucu çözmez, saklamaz, loglamaz. Sunucu oyuncu başına saniyede 60 paket (fazlası atılır, 240 üstü odadan atılır), 3..400 bayt, oda izinli + açık + gönderen "Katıl" denetler. Hızlı Oyun'da (ve internetsiz botlarda) kod seviyesinde kapalı: kip 0'a zorlanır, paket reddedilir, alıcı da düşürür. Kip (`players[pid].vc`: 0 kapalı / 1 dinliyor / 2 konuşabilir) sunucuya bildirilir, oyuncu listesiyle eşlenir.
  - **Oda sahibi:** Lobide "Sesli Sohbet: Açık/Kapalı" ve "Herkes Böcek Sesiyle: Açık/Kapalı" (yalnızca sahip değiştirebilir; yeni gelenlere eşlenir). Böcek sesi zorunluyken lobi paneli sarı şeride döner ("Herkes böcek sesiyle!" + antenli dalga).
  - **Katılma:** Sesli sohbetli odaya ilk girişte "Katıl / Sadece Dinle / Hayır" penceresi (kulaklık önerisi, yankı uyarısı); seçim `settings.cfg [voice_chat]`. Mikrofon izni yalnızca Katıl'da istenir, reddedilirse Sadece Dinle.
  - **Konuşma:** Otomatik (eşik + 500 ms bekleme) ve Bas-Konuş; 20 ms kare, 10 kbps, RNNoise gürültü bastırma (eklentide varsa). Yankı önleme: başkası konuşurken yerel eşik yükselir (yarı çift yönlü kapı). Uygulama arka plana geçince mikrofon anında kapanır.
  - **Çalma:** Konuşan başına `VoiceChat_<peer>` alt bus (+ `PitchShift` böcek sesi için, perde = karakter sesi x 1.2) ve titreşim tamponu (~100 ms birikim, sıralama, geç gelen atılır, kayıp parça atlanır, kuyruk 300 ms'yi geçerse kırpılır). Biri konuşurken müzik -6 dB, efektler -3 dB (yumuşak geçiş).
  - **Arayüz:** HUD sol üstte "Laf At"ın yanında mikrofon ikonu (kapalı = üstü çizili, açık = gri, konuşuyor = yeşil dalga; dokununca sustur/aç); Bas-Konuş küçük buton yanında, ölüm paneli / izleyici / sıralamada büyük olarak sol altta. Konuşan böceğin ağzı oynar, isminin yanında dalga ikonu; lobide kartı parlar. Kişi menüsünde "Ses": sustur + kişiye özel ses seviyesi; "Herkesi sustur". Engellenen kişi (Faz 12D listesi, `Mahalle.blocked_ids`) otomatik susturulur.
  - **Ayarlar → Sesli Sohbet:** Katılım, Konuşma şekli, eşik çubuğu + "Dene", eşik ve ses seviyesi kaydırıcıları, Yankı önleme, "Arkadaşları böcek sesiyle duy", hoparlör uyarısı. Rehber'e "Sesli Sohbet" sayfası. `web/gizlilik.html` sesli sohbet bölümü, `web/README.md` Play Console notu ("aktarılan ama saklanmayan") ve TwoVoip kurulum adımları.
- **Testler:** İçe aktarma, `load_all` (68 betik, 0 hata), CI (0 hata; yeni 13A: paket kur/ayrıştır, titreşim tamponu sıralama/geç/kayıp/bitiş, kip hesabı, eşik + yankı, tepe ölçümü, ağsız kapılar, eklentisiz UI gizli, önizleme pencereleri, ducking, artık bus kalmaması). Eklentili (DLL engelli, bkz. not) ve eklentisiz iki durumda da load_all + CI temiz; eklenti kaldırılınca `extension_list.cfg` temizlendi. Headless sentetik bayt istemcileriyle (mikrofon yok): Özel Oda + 3 istemci (sahip konuşur, biri dinler, biri katılmadı): 50/50 paket sırayla dinleyene ulaştı, katılmayana 0; 150 paket selinde 57 aktarıldı (saniye sınırı), 401 baytlık paketler aktarılmadı; susturma ve engelde 0 çalındı (düşürüldü); dinleyicinin zorla gönderdiği 0 ulaştı; sahip olmayanın kapatma isteği yok sayıldı; sahip "Herkes Böcek Sesiyle"yi açtı ve sohbeti kapattı, kapalı odada 0. Hızlı Oyun odası: izinli=false, tüm kipler 0, normal gönderim 0/20, zorla 20 paket 0 ulaştı. LAN host + istemci: iki yönde 30/30 sıralı, istemcinin seli/büyük paketleri host'ta reddedildi. Maçta mikrofon ikonuna, Bas-Konuş'a ve Laf At'a dokunmak zıplatmadı (boş alana dokunmak zıplattı). Ekran görüntüleri 360x640 ve 390x844: katılma penceresi, lobi anahtarları + böcek sesi şeridi, HUD mikrofon ikonu (üst çubukla çakışmıyor), ölüm panelinde büyük Bas-Konuş, Ayarlar → Sesli Sohbet. Kullanıcı verisi testlerden önce yedeklendi, sonra geri yüklendi.
- **Yapılmadı / not:** TwoVoip v6.6.2 (MIT, Godot 4.6+) indirildi ve incelendi ama **projeye eklenmedi**: bu bilgisayarda Windows Akıllı Uygulama Denetimi imzasız `libtwovoip` DLL'ini engelledi ("Error 4551"), eklenti yüklenemedi. Bu yüzden gerçek Opus kodlama/çözme, mikrofon, eşik, yankı ve ducking'in kulakla doğruluğu denenmedi; eklenti API'si sürümün yardımcı betiğinden okundu. Kurulum adımları `web/README.md`'de. Gerçek iki telefonla test yapılamadı. ENet ses trafiği şifresiz (Opus, oda içi). Sunucu çıkışındaki "1 resources still in use" uyarısı önceden de vardı.

## #39 — Faz 13B: Profesyonel açılış ve ana menü
- **Tarih:** 2026-11-18
- **Dosyalar:** `scenes/ui/MainMenu.gd` (yeniden yazıldı), `scenes/ui/MainMenu.tscn`, `scenes/ui/KitchenScene.gd` (yeni), `scenes/ui/Intro.gd` + `Intro.tscn` (yeni, ana sahne), `scenes/ui/Logo.gd` + `Logo.tscn` (yeni), `scenes/ui/CreditsModal.gd` (yeni), `core/UiFeel.gd` (yeni), `ui/tema.tres` (yeni, `gui/theme/custom`), `core/ComicUiHelper.gd` (`build_modal` alttan kayan kart / gömülü sayfa / kaydırarak kapatma), `scenes/ui/ShopModal.gd` (gömülü kip), `scenes/ui/Hud.gd` ve `scenes/ui/DeathComicCard.gd` (paylaşım kartında ortak logo), `autoload/AudioManager.gd`, `autoload/Boot.gd`, `data/GameConfig.gd` ("Faz 13B" sabitleri), `project.godot` (açılış ekranı, ikon, tema, ana sahne), `export_presets.cfg` (Android uyarlanır ikonlar, lisans .txt dahil), `tools/IconMaker.tscn` + `icon_maker.gd`, `tools/StoreShots.tscn` + `store_shots.gd`, `assets/icon/*`, `.gitignore` (`store_output/`), `tools/ci_check.gd`
- **Eklenenler:**
  - **Tema:** Baloo 2 (600, başlık 800) varsayılan yazı; krem kâğıt, 3 px mürekkep kenar, düzensiz köşe, yumuşak gölge; tür varyasyonları BaslikLabel 64 / AltBaslikLabel 44 / GovdeLabel 24 / KucukLabel 21, BirincilButton, KartPanel, SayfaPanel, SheetPanel. Boyutlar mevcut `GameConfig.FS_*` ölçeğine eşlendi (720 px genişlikte 30 px gövde fazla büyük; 64/44/24/21 korundu).
  - **Yaşayan mutfak:** Katmanlı sahne, yavaş otomatik kaydırma (ön katman 1.45x), perde salınımı, gerçek saati gösteren duvar saati, buzdolabı motor titremesi, çaydanlık ve çay bardağı buharı, 20-40 sn'de bir şaka (duvarda böcek, terlik bakışı, buzdolabı aralanması), 22:00-06:00 gece (ay ışığı, dolap altı ve tezgâh lambası). Tezgâhta seçili böcek; dokununca tepki verir.
  - **Ana menü:** Üst çubuk (portre + ad + kimlik kartı, Kırıntı, seri), büyük OYNA → alttan kayan mod kartı (Tek Başına + ikinci satır Günün Mutfağı, Botlarla Oyna, Arkadaşlarla (Aynı Wi-Fi), Çevrimiçi); son mod işaretli, basılı tutunca son mod doğrudan başlar. 5 sekmeli alt menü (Pazar · Böcekler · Ana Sayfa · Görevler · Arkadaşlar) rozetlerle; sekme geçişi 0.2 sn yatay kayma. Profil kartı ve dişli: Ayarlar, Albüm, Nasıl Oynanır, Emeği Geçenler, Hesabım. Pencereler %35 karartma üstünde alttan kayar, aşağı kaydırınca kapanır. Her buton basınca 0.95'e iner, tık sesi + kısa titreşim (Ayarlar'dan kapatılabilir). Android Geri: pencere → sekme → Ana Sayfa → çıkış.
  - **Logo:** `Logo.tscn` `title_logo.png`'yi çizer, "Ç" üstünde antenleri oynayan böcek; menü, intro, açılış görseli ve paylaşım kartlarında aynı logo.
  - **Açılış:** Krem (#F6EFE4) önyükleme ekranı + logo (Godot yazısı yok). `Intro.tscn`: ilk açılışta ~3 sn (karanlık mutfak, buzdolabı aralığı, ışık, terlik, ŞAPP!, logo, böcek "kaçtım"), sonra 1 sn kısa sürüm, dokununca geçilir, Ayarlar'da kapatılabilir; arka planda `load_threaded_request` + ilerleme çizgisi, logo yerinde kalarak menüye kesintisiz geçiş. Sunucu kipinde (`--room`/`--matchmaker`) ve başsız çalışmada intro atlanır.
  - **Emeği Geçenler:** Baloo 2 (OFL) ve Noto Emoji (OFL) lisans metinleri, Godot (MIT), "ĞÜŞİÖÇ ğüşıöç" harf testi.
  - **Araçlar:** `IconMaker` → `assets/icon/` icon_192, adaptive_fg/bg_432, monochrome_432, splash.png (export ayarlarına bağlı). `StoreShots` → `store_output/` 1024x500 tanıtım + 6 adet 1080x1920 başlıklı görsel (gerçek sahneler SubViewport'ta 720x1280 tasarım boyutunda çizilir). `store_output/` üretilen çıktı olduğu için .gitignore'da.
- **Testler:** İçe aktarma, CI (derleme 0 hata; 11-13A kontrolleri temiz; yeni 13B: intro atlama kuralları, intro türü, ön yükleme yolları, ana sahne, gece saat sınırları, tema + Türkçe harfler, 3 boyutta menü yerleşimi, logo, tüm menü giriş noktaları/sekme içerikleri/mod kartı/profil ve dişli bağlantıları/yeni ayar anahtarları/Emeği Geçenler/Botlar ve Wi-Fi pencereleri). Başsız Botlarla Oyna duman testi: 2 maç + rövanş + menüye dönüş hatasız. Başsız açılışta Intro doğrudan MainMenu'ye geçti; pencereli tam intro ~3.1 sn'de menüye geçti. Ekran görüntüleri: 360x640, 405x900, 390x844, 360x800, 600x800 gündüz ve gece; mod kartı, profil, menü, dört sekme, intro kareleri; IconMaker ve StoreShots çıktıları Read ile incelendi. Kullanıcı verisi testlerden önce yedeklendi, sonra geri yüklendi.
- **Yapılmadı / not:** Faz 9.7 "etkinlik şeridi" projede bulunmadığı için menüye taşınacak bir şey yoktu. Menü arka planı her zaman mutfak; Ayarlar'daki Mekan teması yalnızca oyunu etkiler. Gerçek telefonda titreşim ve geri tuşu denenmedi. Ekran görüntüsü aracı intro yüklemesi sürerken kapanınca çıkışta yarım yükleme uyarıları basıyor (yalnızca araçta, oyunda değil). Mağaza görsellerindeki oyun kareleri test botlarıyla otomatik alındı; yayın öncesi elle seçilmiş karelerle değiştirilebilir.

## #40 — Çevrimiçi Mod Şimdilik Kapalı ("Yakında")
- **Tarih:** 2026-11-20
- **Dosyalar:** `data/GameConfig.gd`, `autoload/Mahalle.gd`, `scenes/ui/MainMenu.gd`, `tools/ci_check.gd`
- **Eklenenler:**
  - Sunucu alınana kadar çevrimiçi özellikler tek ayarla kapatıldı: `GameConfig.ONLINE_ENABLED = false`. Açmak için `true` yapmak, `DEFAULT_SERVER_HOST`'u sunucu adresine çevirmek ve TLS'yi kurmak (`server/SUNUCU_KURULUM.md`) yeterli; Faz 12–13 kodu olduğu gibi duruyor.
  - Kapalıyken `Mahalle` sunucuya hiç bağlanmaz (`activate()` ve arka plan dönüşü etkisiz, derin bağlantı işlenmez).
  - Mod kartında **"Çevrimiçi · Yakında"** soluk kart (dokununca kısa bildirim); Arkadaşlar sekmesinde "Çevrimiçi mod yakında!" sayfası + Botlarla Oyna / Aynı Wi-Fi'de Oyna kısayolları; profil kartında kimlik yerine "Çevrimiçi mod yakında"; profil penceresindeki kimlik satırı, menüdeki ve Ayarlar'daki **Hesabım** gizli.
  - Günlük görev havuzundan çevrimiçi gerektiren "Bir arkadaşını davet et" kapalıyken çıkmaz.
  - Tek Başına, Günün Mutfağı, Botlarla Oyna ve Aynı Wi-Fi (LAN) aynen çalışıyor.
  - Hesap oluşturulmadığı için bu sürümde Play Store'un hesap silme şartı geçerli değil.
- **Testler:** load_all `CHECKED 79 BAD 0`, CI 0 hata (tüm faz kontrolleri + yeni "çevrimiçi kapalı" kontrolleri: 60 günde davet görevi çıkmıyor, Mahalle bağlantı açmıyor). 360x640 ve 390x844 ekran görüntüleri: mod kartı, Arkadaşlar sekmesi, profil. Kullanıcı kaydı testten önce yedeklenip geri yüklendi.
- **Not:** Alan adısız kurulum için denenen "oyuna gömülü sertifika" (sabitleme) yöntemi bu makinede TLS el sıkışmasında hata verdi (mbedtls -0x6c00, istemci durum 4); geri alındı, sunucu alınınca yeniden ele alınacak.

## #41 — Ani Olay Aralığı: Başlangıçtan Başlangıca 45 sn
- **Tarih:** 2026-11-20
- **Dosyalar:** `data/GameConfig.gd` (`EVENT_MIN_END_GAP_SEC`, `NET_VERSION` 8 → 9), `scenes/game/ObstacleTimeline.gd`, `tools/ci_check.gd`
- **Eklenenler:**
  - İki olayın **başlangıçları** arası en az 45 sn; bir olay bittikten sonra en az 15 sn nefes payı. Eski kural (bitişten başlangıca 45 sn) Belediye'nin her 3 seviyedeki gelişiyle birleşince diğer olayları çok seyreltiyordu.
  - 40 seed'de olay sayıları: Annem 7 → 35, Elektrik 7 → 30, Misafir 27 → 95 (Belediye değişmedi).
  - Olay zamanlaması her cihazda seed'den hesaplandığı için `NET_VERSION` artırıldı (eski sürümle LAN'da karışmasın).
- **Testler:** CI 0 hata (başlangıç arası 45 sn ve bitiş sonrası 15 sn kontrolleri, füze evresiyle çakışmama, seviye alt sınırları).

## #42 — Kod ve Arayüz Taraması
- **Tarih:** 2026-11-20
- **Dosyalar:** `scenes/ui/Hud.gd`, `scenes/ui/MainMenu.gd`, `tools/ci_check.gd`
- **Tarama:** load_all (79 betik, 0 hata), tam CI, oyun içi (oyun, elenme, sonuçlar, duraklat) ve menü (ana sayfa, pazar, böcekler, görevler, ayarlar) ekranları 360x640 ve 768x1024'te; çalışma sırasında hata/uyarı yok. Eksik görsel/ses dosyalarının hepsinin kodla çizilen ya da sessiz yedeği var.
- **Düzeltilenler:**
  - Duraklatınca maç başı yetenek kartı duraklatma panelinin altından taşıyordu; artık kapanıyor.
  - Ayarlar'daki "arkadaşların özel sesleri" açıklaması çevrimiçi kapalıyken kapalı modlardan (Özel Oda, Hızlı Oyun) bahsetmiyor.
  - CI: elektrik aralık kontrolü yalnızca tek elektrik olayı varsayıyordu; #41'den sonra parkurda birden çok elektrik olayı olunca yanlış hata veriyordu (oyun kodu doğruydu). "Hesabım" bağlantısı beklentisi `ONLINE_ENABLED`'a bağlandı.
- **Not:** #40 ve #41 kayıtlarında "CI 0 hata" yazıyordu; bu iki CI kontrol hatası o sırada gözden kaçmıştı, burada giderildi.

## #43 — Eksik Görsel Listesi ve Portre Adlandırma Kuralı
- **Tarih:** 2026-11-20
- **Dosyalar:** `PROMPT_GORSELLER.md` (yeni), `scenes/ui/CharacterPortrait.gd`
- **Eklenenler:**
  - `PROMPT_GORSELLER.md`: Gemini / Antigravity için eksik görsellerin tam listesi (dosya adı, klasör, boyut, tarz, örnek istem, ajan talimatı). 19 önden portre (Klasik önden + 9 karakterin önden/sinirli hali), 12 mahalle insanı × üst/alt şerit, füze ve kopan bacak.
  - Portre: `CharacterData`'da `front_path`/`angry_path` boşsa `assets/sprites/char_<id>_front.png` / `_angry.png` aranır; görseller klasöre bırakılınca kod değişmeden kullanılır.
- **Testler:** load_all 79/0, CI 0 hata (portre ekranları dahil).


## #44 — Görseller
- **Tarih:** 2026-11-20
- **Dosyalar:** `assets/sprites/char_klasik_front.png`, `assets/sprites/char_plaza_front.png`, `assets/sprites/char_plaza_angry.png`, `assets/sprites/char_usta_front.png`, `assets/sprites/char_usta_angry.png`, `assets/sprites/char_emlakci_front.png`, `assets/sprites/char_emlakci_angry.png`, `assets/sprites/char_siber_front.png`, `assets/sprites/char_siber_angry.png`, `assets/sprites/char_yurt_front.png`, `assets/sprites/char_yurt_angry.png`, `assets/sprites/char_dayi_front.png`, `assets/sprites/char_dayi_angry.png`, `assets/sprites/char_taraftar_front.png` (ve `.import` dosyaları)
- **Eklenenler:**
  - `PROMPT_GORSELLER.md` Bölüm 1'den `256x256` şeffaf arka planlı 14 önden/sinirli karakter portresi üretilip içe aktarıldı (`Godot --headless --path . --import` hatasız).
- **Not:** Kalan 31 görsel (5 önden portre, 24 mahalle insanı şeridi, `fuze.png`, `bacak.png`) `gemini-3.1-flash-image` kota sınırı (429 RESOURCE_EXHAUSTED) nedeniyle kota yenilenince üretilmek üzere bırakıldı.

## #45 — Görseller
- **Tarih:** 2026-11-20
- **Dosyalar:** `assets/sprites/char_taraftar_angry.png`, `assets/sprites/char_saftirik_front.png`, `assets/sprites/char_saftirik_angry.png`, `assets/sprites/char_deli_front.png`, `assets/sprites/char_deli_angry.png`, `assets/sprites/fuze.png`, `assets/sprites/bacak.png`, `assets/sprites/insanlar/anne_ust.png`, `assets/sprites/insanlar/anne_alt.png`, `assets/sprites/insanlar/amca_ust.png`, `assets/sprites/insanlar/teyze_alt.png`, `assets/sprites/insanlar/kapici_ust.png`, `assets/sprites/insanlar/misafir_ust.png` (ve `.import` dosyaları)
- **Eklenenler:**
  - `PROMPT_GORSELLER.md` Bölüm 1'in kalan 5 önden/sinirli karakter portresi (`256x256`, şeffaf arka planlı PNG) tamamlandı.
  - Bölüm 3'teki `fuze.png` (`96x48`) ve `bacak.png` (`28x28`) üretilip içe aktarıldı.
  - Bölüm 2'deki mahalle insanlarından 6 şerit (`anne_ust`, `anne_alt`, `amca_ust`, `teyze_alt`, `kapici_ust`, `misafir_ust`, `120x600`) üretilip içe aktarıldı (`Godot --headless --path . --import` hatasız).
- **Not:** Kalan 18 mahalle insanı şeridi (`amca_alt`, `teyze_ust`, `kapici_alt`, `misafir_alt`, `ev_arkadasi`, `kurye`, `yonetici`, `bakkal`, `kayinvalide`, `belediye`, `muhtar`) `gemini-3.1-flash-image` kota sınırı (429 RESOURCE_EXHAUSTED, sıfırlanma ~21:29 TRT) nedeniyle bir sonraki kota penceresine bırakıldı.

## #46 — Antigravity görsellerinin kontrolü, üst şerit hizası
- **Tarih:** 2026-11-20
- **Dosyalar:** `scenes/entities/SlipperObstacle.gd`, `PROMPT_GORSELLER.md`
- **Kontrol:** #44–#45'teki 19 portre, `fuze.png`, `bacak.png` ve 6 insan şeridi incelendi: boyutlar doğru (256x256 / 96x48 / 28x28 / 120x600), arka planlar şeffaf, tarz mevcut portrelerle uyumlu.
- **Bulunan hata:** Yeni üst şeritlerde (`*_ust.png`) terlik görselin y≈350–398'inde bitiyor, altı boş; çarpışma kutusu ise görselin tamamını kaplıyordu → oyuncu terliğin ~200 px altında, boşlukta ölüyordu (eski `terlik_ust.png` alta kadar dolu olduğu için daha önce görünmüyordu; tarifteki "alt kısım boş" maddesi yanlıştı).
- **Düzeltme:** `_measure_top_blank()` üst görselin altındaki boşluğu ölçer (önbellekli), özel üst görsel o kadar aşağı kaydırılır; üstte açılan yer kolun en üst piksel satırı tavana kadar uzatılarak doldurulur. Varsayılan terlik ve yedek çizim değişmedi. `PROMPT_GORSELLER.md` üst şerit tarifi düzeltildi.
- **Test:** 5 farklı üst/alt tip çifti çarpışma kutularıyla render edildi (terlikler kutunun alt kenarına oturuyor, alt şeritlerde kafa aralığın alt kenarında); `CiCheck` derleme hatası 0, GameWorld duman testi hatasız.
- **Kalan görseller:** 18 insan şeridi (`amca_alt`, `teyze_ust`, `kapici_alt`, `misafir_alt` ve 7 tipin ikisi de). Görseli olmayan yarılar kodla çizilmiş yedeği kullanıyor (aynı engelde iki tarz yan yana görünebilir).

## #47 — Görseller
- **Tarih:** 2026-11-20
- **Dosyalar:** `assets/sprites/insanlar/amca_alt.png`, `assets/sprites/insanlar/teyze_ust.png`, `assets/sprites/insanlar/kapici_alt.png`, `assets/sprites/insanlar/kurye_ust.png`, `assets/sprites/insanlar/kurye_alt.png`, `assets/sprites/insanlar/yonetici_ust.png`, `assets/sprites/insanlar/kayinvalide_ust.png`, `assets/sprites/insanlar/kayinvalide_alt.png`, `assets/sprites/insanlar/belediye_ust.png`, `assets/sprites/insanlar/belediye_alt.png`, `assets/sprites/insanlar/muhtar_ust.png` (ve `.import` dosyaları)
- **Eklenenler:**
  - `PROMPT_GORSELLER.md` Bölüm 2'deki mahalle insanlarından 11 şerit (`120x600`, şeffaf arka planlı PNG) üretilip Godot ile içe aktarıldı (`Godot --headless --path . --import` hatasız).
- **Not:** Kalan 7 mahalle insanı şeridi (`misafir_alt`, `ev_arkadasi_ust`, `ev_arkadasi_alt`, `yonetici_alt`, `bakkal_ust`, `bakkal_alt`, `muhtar_alt`) `gemini-3.1-flash-image` kota sınırı (`429 RESOURCE_EXHAUSTED`) nedeniyle bir sonraki kota penceresine bırakıldı.

## #48 — Saftirik ikonu, kart üstünden kaydırma, devam geri sayımı, ses listesi
- **Tarih:** 2026-11-20
- **Dosyalar:** `tools/icon_maker.gd`, `assets/icon/*`, `assets/sprites/app_icon.png`, `core/ComicUiHelper.gd`, `scenes/ui/ShopModal.gd`, `scenes/ui/SkillsModal.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/Hud.gd`, `data/GameConfig.gd`, `PROMPT_SESLER.md` (yeni)
- **Eklenenler:**
  - **İkon:** Uygulama ikonu Saftirik Böcek'in önden portresi (`char_saftirik_front.png`, baş + el sallayan kol kırpılır). Eski ikon (192), adaptif ön plan (şeftali daire içinde, güvenli bölgeye kırpılmış), tema ikonu (konturlar saydam, yüz okunuyor) ve `app_icon.png` (512, Windows/iOS) IconMaker ile yeniden üretildi. 48 px'te yüz seçiliyor. Açılış görseli (logo) değişmedi.
  - **Kaydırma:** `ComicUiHelper.enable_touch_scroll()`: kaydırma içeriğindeki STOP Control'ler PASS yapılır (kaydırıcı/yazı kutusu hariç), içerik değişince yeniden uygulanır, `TOUCH_SCROLL_DEADZONE_PX` = 12. `build_modal` (ayarlar, görevler, böcekler, albüm, rehber, arkadaşlar), Pazar listesi, Yetenekler, Lobi karakter/oyuncu listeleri. Parmak deadzone'u aşınca motor buton basışını iptal ediyor.
  - **Devam geri sayımı:** Duraklatmada "Devam Et" → panel kapanır, ağaç duraklı kalır, 3-2-1 (`RESUME_COUNTDOWN_FROM` / `RESUME_COUNTDOWN_STEP_SEC` 0.6), sonra oyun sürer. Sayım sırasında duraklat butonu / Geri tuşu / arka plana alınma sayımı iptal edip menüyü yeniden açar; maç başı sayımının ortasında duraklatıldıysa onun yazısı geri konur. Çok oyunculuda duraklatma yok (değişmedi).
  - `PROMPT_SESLER.md`: Antigravity / AI Studio / Flow için eksik ses listesi — 13 karakter × 3 dokunma repliği (`assets/sounds/chars/<id>/dokun_N.ogg`), 3 sesli replik, 19 efekt, 3 müzik; teslim biçimi, araç önerisi (Gemini TTS, Veo/Flow sesi, Lyria), hazır viral videolardan ses kesmeme kuralı.
- **Testler:** load_all 79/0, CI hata 0 (duman testi dahil). Oyunda duraklat → devam: sayım boyunca `paused=true`, oyuncu kıpırdamıyor, 1.8 sn sonra oyun sürüyor; sayım sırasında yeniden duraklatma sayımı iptal ediyor. Dokunmatik öykünmesiyle (720x1280): modal ve Pazar listesi butonun üstünden sürüklenince 238 px kaydı, buton basılmadı; 4 px titremeli dokunuş butonu bastı. Debug APK alındı.

## #49 — Zorluk seviyesi (Kolay / Normal / Zor)
- **Tarih:** 2026-11-20
- **Dosyalar:** `data/GameConfig.gd`, `scenes/game/ObstacleTimeline.gd`, `scenes/game/GameWorld.gd`, `scenes/ui/Hud.gd`, `scenes/ui/MainMenu.gd`, `autoload/AudioManager.gd`, `autoload/NetworkManager.gd`, `tools/ci_check.gd`
- **Eklenenler:**
  - `GameConfig.DIFFICULTIES` + `get_level_config_for(level, zorluk)`: Kolay hız ×0.88, aralık ×1.15, salınım/sürpriz/füze ×0.6; Zor hız ×1.12, aralık ×0.9 (taban 225 px), salınım ×1.3, sürpriz ×1.4, füze ×1.35, kırıntı ×1.25. Normal birebir eski değerler.
  - `ObstacleTimeline.difficulty`: hız profili, terlik aralığı, sürpriz ve füzeler zorluğa göre üretilir.
  - Yalnızca Tek Başına'da geçerli; Günün Mutfağı (`NetworkManager.is_daily_match`) ve çok oyunculu/botlu maç hep Normal.
  - Seçim: "Nasıl oynayalım?" ekranında Tek Başına kartında Kolay · Normal · Zor; ayarlarda (`game/difficulty`) saklanır, "Basılı tut" hızlı başlatma da kullanır.
  - Rekor zorluğa göre ayrı (`best_score` Normal'de eski anahtar, `best_score_kolay` / `best_score_zor`); elenme panelinde "Rekor (Zor): N".
- **Testler:** load_all 79/0, CI hata 0 (yeni "Zorluk kontrolleri": Normal değişmemiş, sıralama doğru, taban korunuyor, zor parkur daha hızlı), mod ekranı 360x640 görüntüsü.

## #50 — Öldüğün yerden dirilme (kırıntı ya da reklam)
- **Tarih:** 2026-11-20
- **Dosyalar:** `data/GameConfig.gd`, `scenes/entities/Player.gd`, `scenes/game/GameWorld.gd`, `scenes/ui/Hud.gd`
- **Eklenenler:**
  - Tek Başına'da elenince 0.9 sn sonra "DİRİLMEK İSTER MİSİN?" penceresi: "Diril · 100 Kırıntı", "Reklam İzle, Diril" (ödüllü reklam varsa), "Hayır, Bitir"; 6 sn içinde cevap yoksa vazgeçilmiş sayılır. Kırıntı yetmezse buton pasif ve "Kırıntın yetmiyor (N / 100)" yazar.
  - Koşullar (`GameConfig.REVIVE_*`): maç başına 1 kez, skor en az 5, kırıntı yetiyor ya da reklam kullanılabilir. Günün Mutfağı ve çok oyunculu/botlu maçta yok.
  - Dirilince: dünya öldüğün mesafede donmuş beklemişti; oyuncu önündeki ilk terlik aralığının ortasına düz konur, siyah-beyaz efekt ve ölüm müziği kesilir, 3-2-1 (duraklatma sayımıyla aynı), sonra 3 sn dokunulmazlık (yanıp söner). Skor, seviye ve süre kaldığı yerden sürer.
  - Maç sonu işleri (istatistik, hayalet kayıt, kırıntı ödülü, görevler, deneme hakkı, elenme paneli) artık yalnızca gerçek bitişte (`_finish_single_death`) yapılır; dirilen maç iki kez sayılmaz.
  - Reklam yüklenemezse kısa uyarı ve normal bitiş (kırıntı düşmez).
- **Testler:** load_all 79/0, CI hata 0. Oyunda: kırıntıyla dirilme (−100, sayım boyunca duraklı, sonra oyun sürüyor, dokunulmazlık işliyor, ikinci ölümde teklif yok, elenme paneli açılıyor); sahte reklamla dirilme (kırıntı düşmüyor); süre dolunca normal bitiş ve ödül. 360x640 ekran görüntüleri.
- **Not:** Yayın sürümünde gerçek AdMob bağlanana kadar reklam butonu görünmez (`is_rewarded_ad_available` false); yalnızca kırıntıyla dirilme çalışır.

## #51 — Sesler
- **Tarih:** 2026-11-20
- **Dosyalar:** `tools/ses_uret.py`, `assets/sounds/ozur_dilerim.ogg`, `assets/sounds/chars/klasik/dokun_1.ogg`, `assets/sounds/chars/klasik/dokun_2.ogg`, `assets/sounds/chars/klasik/dokun_3.ogg`, `assets/sounds/chars/diva/dokun_1.ogg`, `assets/sounds/chars/diva/dokun_2.ogg`, `assets/sounds/chars/diva/dokun_3.ogg`, `assets/sounds/chars/duktur/dokun_1.ogg`, `assets/sounds/chars/duktur/dokun_2.ogg`, `assets/sounds/chars/duktur/dokun_3.ogg` (ve `.import` dosyaları)
- **Eklenenler:**
  - `PROMPT_SESLER.md` Bölüm 1–2 için `tools/ses_uret.py` güncellendi (RPM 429 bekleyip yeniden deneme eklendi).
  - Gemini TTS (`gemini-2.5-flash-preview-tts`) + `ffmpeg` (`silenceremove`, `loudnorm=I=-16:TP=-1.0`, 44.1 kHz mono `.ogg`) ile 10 replik üretilip Godot ile içe aktarıldı (`Godot --headless --path . --import` hatasız):
    - `ozur_dilerim.ogg` (`Puck`)
    - `klasik/dokun_1..3.ogg` (`Puck`)
    - `diva/dokun_1..3.ogg` (`Aoede`)
    - `duktur/dokun_1..3.ogg` (`Charon`)
- **Not:** Ücretsiz katman günlük kota sınırı (`gemini-2.5-flash-tts` günde 10 istek; `gemini-2.5-pro-tts` limit 0) nedeniyle kalan 32 replik (`halaybasi`..`deli`, `teyze_ayyy.ogg`, `kahve_hupletme.ogg`) bir sonraki kota penceresine bırakıldı. Bölüm 3–4 (efektler ve müzik) ortamda Veo/Flow/Lyria veya CC0 ses kaynağı olmadığı için yapılamadı.


## #52 — Görseller
- **Tarih:** 2026-11-22
- **Dosyalar:** `assets/sprites/insanlar/misafir_alt.png`, `assets/sprites/insanlar/ev_arkadasi_ust.png`, `assets/sprites/insanlar/ev_arkadasi_alt.png`, `assets/sprites/insanlar/yonetici_alt.png`, `assets/sprites/insanlar/bakkal_ust.png`, `assets/sprites/insanlar/bakkal_alt.png`, `assets/sprites/insanlar/muhtar_alt.png` (ve `.import` dosyaları)
- **Eklenenler:**
  - `PROMPT_GORSELLER.md` Bölüm 2'de eksik kalan son 7 mahalle insanı şeridi (`120x600`, şeffaf arka planlı RGBA PNG) üretilip Godot ile içe aktarıldı (`Godot --headless --path . --import` hatasız). Böylece `PROMPT_GORSELLER.md` içindeki tüm görseller tamamlanmış oldu.

## #53 — Play teslim düzeltmeleri ve videodan viral sesler
- **Tarih:** 2026-11-22 / 2026-11-23
- **Play:** Dikey ekran ve Wi-Fi manifestte isteğe bağlı (`addons/android_ozellik/` dışa aktarma eklentisi); AAB sürüm kodu 2, ardından sesli test için 3 (`play_teslim/ucan_hamam_bocegi.aab`).
- **Ses hattı:** `ses_kaynak/` (videolar git dışı), `ses_kaynak/LISTE.md` (adlar), `kaynaklar.csv` (aralık, link, isteğe bağlı `video` sütunu), `tools/ses_ayikla.py` (kesme, sessizlik kırpma, -16 LUFS, 44.1 kHz mono ogg), `ses_kaynak/EFEKT_ARAMA.md` (efekt/müzik arama terimleri).
- **Bağlanan sesler:** `duktur_yok_mu.ogg` (elenme), `lululu.ogg` (kıl payı, 4 sn bekleme), `agucuk_bugucuk.ogg` (kıl payı, 10 sn bekleme), `fuze_inis.ogg` (füze yağmuru, 5 sn bekleme), `ocuz.ogg` (elenme havuzu), `ocuz_abi.ogg` (kazanma), `diva_ben_divayim.ogg` (Diva kazanma) + `chars/diva/dokun_4.ogg` (menü), `chars/usta/dokun_1.ogg` ve `yetenek.ogg` ("Abi motor inecek").
- **Kod:** Yetenek kullanınca `chars/<id>/yetenek.ogg` çalar (yalnız yerel oyuncu). `GameConfig.NATURAL_VOICE_CLIPS`: gerçek kayıtlar karakter ses tonundan (voice_pitch) geçmez.
- **Bekleyen:** `aydinlat.mp4` için saniye aralığı (konuşma sürekli, arkada müzik var).

## #54 — ElevenLabs karakter sesleri, küfürler ve Argo modu (bip)
- **Tarih:** 2026-11-28
- **Sesler:** 13 böcek + ortak havuz için 219 replik ElevenLabs (`eleven_multilingual_v2`, 4 kadın + 7 erkek ses kimliği) ile seslendirildi; kullanıcının ve Claude'un küfürlü replik listeleri birleştirildi (`tools/elevenlabs_replikler.py`, API anahtarı dosyada yok). `tools/ses_elevenlabs.py`: küfürlü 49 repliği harf zamanlı (`with-timestamps`) yeniden seslendirir, mp3 → -16 LUFS mono ogg, küfür kelimesi süresince konuşmayı susturup konuşmadan ~3–6 dB alçak 1 kHz bip koyan `<ad>_bip.ogg` üretir ve `data/VoiceLines.gd`'yi (klip metinleri, ortak havuz, bip eşlemesi, sansür kalıpları) yazar. Hizalama dosyaları `ses_kaynak/hizalama/` (git dışı).
- **Yerleşim:** `assets/sounds/chars/<id>/` (dokun_N, durtme, yetenek, kucul, satasma, sinir_N, kufur_N, sevinc_N), `assets/sounds/ortak/` (kufur_1..22, gahpe, sevinc_1..5, makara_1..2), `teyze_ayyy.ogg`. Eski Google TTS ölüm/kazanma .wav'ları (20 dosya) silindi; diva/duktur/klasik dokun_1..3 yenilendi. Videodan gelen kayıtlar (diva dokun_4, usta dokun_1/yetenek, ocuz, duktur_yok_mu…) yerinde.
- **Kod:** `CharacterData` ölüm/kazanma/sinir havuzları `VoiceLines`'tan (karakterin kendi klibi %50, kalanı ortak; Diva yalnız kendi sesi); balon yazıları (dokunma, dürtme, yetenek, küçülme, sataşma) söylenenle birebir. Küçülmede `kucul`, sataşma lafında `satasma`, sinirli portrede `sinir_N` sesi çalar. Karakter klasöründeki tüm kayıtlar kendi sesi olduğu için ton kaydırma kalktı (`NATURAL_VOICE_CLIPS` silindi).
- **Argo modu:** Ayarlar'daki "Argo sansürü" → "Argo modu", varsayılan **kapalı** (yeni anahtar `audio/argo_mode`; eski `censor` okunmaz). Kapalıyken `AudioManager.voice_path` bip'li sürümü çalar, `GameConfig.censor` küfürleri baş harfi kalacak şekilde yıldızlar (Türkçe "sık/sik" karışmasın diye harf duyarlı kalıplar); bip'li sürümü olmayan küfürlü kayıt (ör. "piçiz abi") havuzdan çıkar. Açıp kapatınca örnek replik (`ortak/kufur_10`) çalar. Rehbere 2. sayfa "Argo Modu" + aç/kapa düğmesi.
- **Mağaza/gizlilik:** `PLAY_STORE.md` kaba dil "güçlü", hedef kitle 16+; `docs/` ve `web/gizlilik.html` metni güncellendi (Pages'e push edilince yayına girer). `.gitignore`: `tum_sesleri_uret*.py*` (anahtar içerir).
- **Bağlanmayan:** olay replikleri (bos_gectik, kiz_isteme, ayran_ictik, abi_uyuyor_musun…) ve ElevenLabs `aydinlat` — `ses_kaynak/` içinde duruyor; aydinlat için video kaydı bekleniyor.

## #55 — Dokunmatik çift basış, zorluk eğrisi, terlik dizilimi, dirilme ve paylaş
- **Tarih:** 2026-11-29
- **Ayarlar (dokunmatik):** Godot 4.7'de buton hem dokunuşu hem ondan üretilen fare tıklamasını işliyordu; her dokunuş iki basış oluyor, Açık/Kapalı ayarları açılıp hemen kapanıyordu. `UiFeel` tüm butonlarda fare taklidi açıkken ScreenTouch'ı tüketir; `AbilityButton` dokunuş dalını atlar (ayrı commit 478579b).
- **Zorluk:** `LEVELS` Flappy Bird temposuna çekildi: 1. seviye 260 hız / 300 aralık (ısınma +40, 3 çift), seviyeler 7/15/25/36/50. çiftte; en dar aralığa (~232 px) ~85 sn'de, 240 px'e ~60 sn'de inilir (eskiden 360 px ile başlıyor, en dara ~3 dk'da iniliyordu). 6. seviye sonrası değerler tablodan türetilir (`LEVEL_EXTRA_EVERY_PAIRS`).
- **Terlik dizilimi:** Aralık kenarı HUD'un altına (`GAP_TOP_EDGE_MIN` 215) ve tezgâha (`GAP_BOTTOM_EDGE_MAX` 1010) girmez; ardışık yükseklik farkı çiftler arası süreye bağlı (tırmanma 260 px/sn, düşme 420 px/sn); iki rastgelenin ortalamasıyla ortaya yakın aralıklar daha sık. 5 tohumda 3.255 çiftin yalnızca ~%1'inde üst kenar 300 px'in üstünde. Sis duvarı delikleri de aynı sınırlarda.
- **Seviye şeridi:** 2 sn yerine 1,1 sn ekranda, %86 opak (`LEVEL_BANNER_SEC`, `LEVEL_BANNER_ALPHA`).
- **Dirilme:** 2. dirilme 250 kırıntı ve yalnız skor rekorun %80'ini geçtiyse; reklamla dirilme maçta en fazla 1 kez.
- **Hızlı yeniden başlama:** Tekrar Dene / Aynı Parkur sonrası geri sayım "1, UÇ!" (0,45 sn adım, ~0,9 sn).
- **Paylaş:** Projede hiç olmayan "GodotShare" eklentisi bekleniyordu, telefonda Paylaş yalnız yazıyı panoya kopyalıyordu. `core/ShareHelper.gd`: eklentisiz, Godot `AndroidRuntime` + `JavaClassWrapper` ile androidx `ShareCompat` paylaş penceresi; resim Godot'un hazır FileProvider'ından (`<paket>.fileprovider/filesRoot/`). Skor kartı, Ölüm Karesi, oda daveti ve arkadaş daveti buna bağlandı; açılamazsa eskisi gibi panoya kopyalar. **Telefonda denenmedi.**
- **Ölüm Karesi:** Kart her seferinde yeniden kaydedilir (eskiden dosya varsa önceki maçın karesi paylaşılıyordu); kart balonundaki replik Argo modu kapalıyken sansürlenir.

## #56 — Görev tutarlılığı, kolay mekan seçimi, kompakt Terlik At
- **Tarih:** 2026-11-29
- **Dosyalar:** `data/GameConfig.gd`, `autoload/Monetization.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Hud.gd`
- **Görevler:** Kayıt/okuma, gün değişimi ve alma mantığı test edildi, doğru. Tutarsız görünen yerler düzeltildi: `DAILY_TASK_EVENT_FAMILY` (yakın kaçış + kombo, maç + karakterle maç tek aile) ile aynı gün benzer iki görev çıkmaz; "Değiştir (reklam)" artık değiştirilen görevin ailesinden görev vermez (84 denemede 0 hata). Görev sayfası: alınabilirler üstte, alınmışlar soluk ve en altta ("Ödül alındı… Yarın yeni görev."), başlıkta yeni görevlere kalan süre, "Bir maçta…" görevlerinde "En iyi maçın sayılır" notu.
- **Mekan:** OYNA penceresinin en üstünde yatay kaydırılan mekan şeridi (tek dokunuş, seçili olan görünür kaydırılır, başlık "Mekan: …"). MENÜ'ye "Mekan" kısayolu. Ayarlar'daki ızgara yerinde.
- **Terlik At (izleyici):** Boydan boya kırmızı şerit yerine sağ kenarda soluk ince ray + 84 px yuvarlak düğme. Dokun = o hizaya atar; sürükle = düğme kayar, ekran boyunca nişan çizgisi, bırakınca atar. Çift olay (dokunuş + fare taklidi) tek atış.

## #57 — Gerçek AdMob reklamı ve Google Play satın alma
- **Tarih:** 2026-11-29
- **Eklentiler:** `addons/admob` (Poing Studios AdMob 5.1.0, Google Next-Gen Ads SDK 1.4.0, Godot 4.7.2 Android şablonu; C#, örnek sahne ve iOS ikilileri alınmadı, iOS `.gitignore`'da) ve `addons/GodotGooglePlayBilling` (3.3.0, Billing Library 9.1.0). İkisi de Gradle derleme ister: Android (APK) ön ayarında `use_gradle_build=true`. Manifestte AdMob App ID, AD_ID izni, BILLING izni ve tüm eklenti girdileri doğrulandı (aapt2).
- **`core/AdService.gd`:** Açılışta UMP onay formu (AB/İngiltere'de zorunlu) → SDK başlatma (içerik sınırı T) → ödüllü + geçiş reklamını önceden yükleme; yüklenemezse 30 sn'de bir tekrar. Ödüllü reklam yalnızca butonla açılır, hazır değilse 6 sn bekler; ödül yalnızca `on_user_earned_reward` gelirse verilir. Debug sürüm daima Google test kimliklerini kullanır; yayın sürümünde `GameConfig.REWARDED_ID/INTERSTITIAL_ID` boşsa reklam yok (ödüllü butonlar gizli).
- **`core/StoreService.gd`:** Play Billing bağlantısı, fiyat sorgusu (Pazar'da ₺ fiyat görünür), satın alma, tüketme (keseler), onaylama (Reklamsız), geri yükleme, bekleyen ödeme mesajı, kopunca 20 sn'de yeniden bağlanma. Verilen her alım jetonu kayıtta (`[store] granted_tokens`) tutulur: aynı kese iki kez verilmez, yarıda kalan tüketme açılışta tamamlanır.
- **Ekonomi (kullanıcı kararı):** Böcek ve kostüm her zaman Kırıntıyla; gerçek parayla yalnızca Küçük (1.500), Orta (4.000, yeni), Büyük (10.000) Kırıntı kesesi ve Reklamsız. "Böcek Paketi" kaldırıldı. Kırıntı yetmeyince Pazar kendiliğinden Paketler sekmesini açar.
- **Geçiş reklamı:** Kural (ilk 2 maç yok, en fazla 3 maçta bir, Reklamsız'da yok) artık çalışıyor; reklam yalnız tek başına ve bot maçlarında, maçtan çıkarken (Tekrar Dene / Aynı Parkur / Ana Menü) gösterilir. Wi-Fi maçlarında gösterilmez.
- **Ayarlar:** AB'de "Gizlilik > Reklam gizlilik seçenekleri" satırı (UMP gerektiriyorsa).
- **Gizlilik politikası** (`docs/gizlilik.html`): reklam (AdMob verileri, onay, reklam kimliği) ve satın alma bölümleri eklendi; yayınlanması push bekliyor.
- **`REKLAM_SATIS_KURULUM.md`:** AdMob hesabını geri açma (deaktive / geçersiz trafik / politika), birim kimlikleri, kimliklerin yazılacağı 3 yer, Play ürünleri ve önerilen fiyatlar, lisans testi, Veri güvenliği formu, app-ads.txt, AB mesajı.
- **Telefonda denenmedi:** test reklamları, onay formu, test kartıyla satın alma.

## #58 — Etkileşimli tanıtım turu
- **Tarih:** 2026-12-01
- **Dosyalar:** `scenes/ui/CoachMarks.gd` (yeni), `scenes/game/GameTutorial.gd` (yeni), `scenes/ui/MainMenu.gd`, `scenes/ui/GuideModal.gd`, `scenes/ui/Hud.gd`, `scenes/ui/CharacterPortrait.gd`, `scenes/game/GameWorld.gd`, `scenes/game/EventDirector.gd`, `autoload/AudioManager.gd`, `data/GameConfig.gd`, `tools/ci_check.gd`, `tools/store_shots.gd`
- **Neden:** Tester: "Tanıtım basit, mekanikleri iyi anlatmıyor; etkileşimli, görsel ve aşamalı olsun."
- **CoachMarks:** Kodla kurulan CanvasLayer (katman 60). Ekranı shader ile karartır, hedefin çevresinde yumuşak kenarlı, nabız atan altın halkalı boşluk açar; spot ışığı adımlar arasında kayar ve hareket eden hedefi izler. Yanında el yapımı çizgi roman balonu (Baloo 2, krem zemin, mürekkep kontur, hedefe dönük kuyruk), konuşan böcek portresi (`CharacterPortrait`, yeni `talk()`), adım sayacı ("2 / 8"), Geç / İleri. Balon güvenli alanda kalır; hedef üst yarıdaysa altına, alt yarıdaysa üstüne geçer; halka ekran kenarından taşmaz. Hedef bulunamazsa (0,9 sn) adım çökmeden atlanır; kaydırılan listedeki hedef görünür yapılır. Menüde dokunuşu keser (boşluğa dokunmak = İleri); oyunda tüm katman `MOUSE_FILTER_IGNORE`, dokunuş oyuna geçer, oyun duraklayınca gizlenir.
- **Menü turu (8 adım, ilk açılışta bir kez):** OYNA (dokun / basılı tut) → mod penceresi açılır: Tek Başına + zorluk + Günün Mutfağı kartı → Mekan şeridi → Böcekler sekmesi → Böcekler sayfasında "Yeteneklerine Bak" → Pazar → Görevler → dişli (Ayarlar ve Rehber; son adımda "Rehberi Aç"). Gerçek düğümler hedeflenir. Eski ilk açılış rehberi (GuideModal) artık kendiliğinden açılmaz: tur biter → rehber isteğe bağlı → seri kutlaması (`_check_streak_celebration`) turdan sonra. Paylaşım bağlantısıyla açılışta tur ertelenir. Android Geri tuşu turu kapatır. Başsız çalışmada (CI) ve mağaza görüntüsü aracında (`NO_TUTORIAL_META`) tur ve eğitim açılmaz.
- **İlk oyun eğitimi (`GameTutorial`, yalnız Tek Başına / Günün Mutfağı; LAN, çevrimiçi, botlu maçta hiç yok):** Geri sayımdan sonra dünya durur, böceğin çevresi aydınlık: "Kanat çırp!" — oyuncu düğmelere değmeyen ilk dokunuşu yapınca uçuş başlar ve böcek kanat çırpar ("Eğitimi geç" düğmesi var). Sonra, ilk karşılaşıldığı anda tek seferlik ve karartmasız ipuçları: ilk terlik ekrana girince aralığı gösteren "Arasından geç!" (balon alt şeritte, oyun alanını kapatmaz), 2 çift sonra yetenek hazırsa YETENEK düğmesi (yetenek adı + dokun/kaydır), 4 çift sonra KÜÇÜL, ilk güçlendirmede tepsi, ilk karanlıkta füze çizgisi, her ani olayın ilk görülüşünde açıklama (Annem Geldi'de KÜÇÜL gösterilir; şerit kısa kalır). Kullanılınca ya da 4,5 sn sonra kapanır, ölünce silinir. Solak modunda gerçek düğüm hedeflendiği için halka doğru tarafa düşer.
- **Tekrar oynat:** Ayarlar > Yardım > "Tanıtım turunu tekrar oynat" ve Rehber'in altındaki düğme; menü turu, oyun ipuçları ve ani olay tanıtımları sıfırlanır (`AudioManager.reset_tips`, `GameConfig.tour_reset_keys()`).
- **Ayarlar:** Tüm ölçü/süre/anahtarlar `GameConfig` (`COACH_*`, `TOUR_*`, `TUT_*`). Yazılar Türkçe düz metin (çeviriye taşınacak).
- **Test:** içe aktarma; tüm betikler `CHECKED 85 BAD 0`; CiCheck yeni kontroller hatasız (CoachMarks hedef/balon yerleşimi/hedefsiz adım atlama, menü turu 8/8 hedef bulundu, Ayarlar satırı ve Rehber düğmesi, eğitimde dokunuşun kaplamadan geçip uçuşu başlatması, solak/sağlak hedef, ani olay ve güçlendirme ipucu, çok oyunculuda kapalı). CiCheck'te "Sis deliği ekran dışında" hataları bu değişiklikten önce de vardı (#55 sis deliği sınırları; CI kontrolü güncellenmemiş). Ekran görüntüleri 360x640 ve 390x844 (menü 1/2/3/4/5/8. adım, oyunda dokunma adımı, aralık ipucu, yetenek ipucu sağ ve solak).
- **Yapılmayan:** Telefonda dokunmatikle denenmedi.

## #59 — Geri bildirim ve büyük yazı
- **Tarih:** 2026-12-01
- **Dosyalar:** `core/SupportHelper.gd` (yeni), `data/GameConfig.gd`, `autoload/AudioManager.gd`, `core/ComicUiHelper.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Hud.gd`, `tools/ci_check.gd`
- **Destek (Ayarlar):** Yeni "Destek" bölümü. "Geri bildirim gönder" e-posta taslağı açar (`mailto:` + `uri_encode`; konu "Uçan Hamam Böceği geri bildirim", gövdede boş "Ne oldu? / Ne bekliyordun?" satırları, sürüm, cihaz modeli, sistem sürümü, dil); açılamazsa adres ana menü bildiriminde yazar. "Bizi değerlendir" Android'de `market://details?id=…`, açılmazsa/masaüstünde Play web sayfası. Sabitler: `FEEDBACK_EMAIL`, `FEEDBACK_SUBJECT`, `STORE_MARKET_URL`, `STORE_WEB_URL`, `GAME_VERSION_FALLBACK` (proje ayarında `application/config/version` yoksa).
- **"Oyunu sevdin mi?" kartı:** Tekli maçta rekor kırılınca (`Hud.show_death_panel`) bayrak konur; ölüm/sonuç akışı bozulmaz, kart ana menüye dönüşte 0,8 sn sonra, başka pencere açık değilse çıkar. Koşul: en az 15 maç (`RATE_PROMPT_MIN_MATCHES`), en fazla 2 kez (`RATE_PROMPT_MAX_SHOWS`), iki gösterim arası en az 25 maç (`RATE_PROMPT_REPEAT_GAP`). "Evet" → mağaza, "Pek değil" → e-posta (ikisi de kartı kalıcı kapatır), "Sonra" → kapat. Koşul tutmazsa rekor bayrağı silinir (sonraki rekoru bekler). Durum `settings.cfg [support]`.
- **Yazı boyutu:** Ayarlar > Okunabilirlik > "Yazı boyutu: Normal / Büyük / Çok büyük" (×1 / ×1,15 / ×1,3). `FS_*` artık `static var`; taban değerler `FS_BASE_*`. `GameConfig.apply_font_scale` AudioManager ayarları yüklerken (ilk sahneden önce) çağrılır; FS_H2 en fazla ×1,15, FS_H1 ×1,1, FS_HERO (skor, geri sayım) büyümez. Ayar değişince ana menü yeniden kurulur ve Ayarlar yeniden açılır. HUD üst çubuğundaki isim/Sv rozetleri en fazla gövde boyuna çıkar (taşmasın).
- **Karşıtlık:** Büyük yazı açıkken `style_label` ile çizilen soluk kahverengi ikincil yazılar biraz koyulaşır (`COLOR_BROWN_STRONG`).
- **Test:** içe aktarma, betik yükleme `CHECKED 84 BAD 0`, CiCheck derleme hatası 0 ve yeni kontroller (mailto kodlaması, sabitler, ölçek uygula/geri al) temiz. CiCheck'teki "Sis deliği ekran dışında" hataları bu değişiklikten önce de var (#55'te sis deliği sınırları değişti, kontrol eski `GAP_MIN_Y/GAP_MAX_Y`'ye bakıyor). Ekran görüntüleri 360x640 ve 390x844, Normal ve Çok büyük: ana menü, Ayarlar (Destek bölümü), Pazar, Görevler, HUD, ölüm paneli, sonuç ekranı, değerlendirme kartı — taşma yok.
- **Telefonda denenmedi:** e-posta uygulamasının açılması, `market://` bağlantısı.

## #60 — Dil desteği: altyapı ve arayüz (TR/EN)
- **Tarih:** 2026-12-01
- **Dosyalar:** `core/L10n.gd` (yeni), `scenes/ui/LanguagePicker.gd` (yeni), `translations/ui_en.po` (yeni), `project.godot`, `autoload/AudioManager.gd`, `scenes/ui/Intro.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Logo.gd`, `tools/ci_check.gd` ve metin birleştiren tüm arayüz betikleri (`Hud`, `GameWorld`, `EventDirector`, `GameTutorial`, `ShopModal`, `SkillsModal`, `AlbumModal`, `GuideModal`, `Lobby`, `FriendsUi`, `VoiceChatUi`, `VoiceRecorderModal`, `PlayerSafetyUi`, `CharacterCard`, `CharacterPortrait`, `SpeechBubble`, `DeathComicCard`, `AbilityButton`, `Player`, `Mahalle`, `Monetization`, `StoreService`, `SupportHelper`)
- **Yöntem:** Gettext PO, msgid = koddaki Türkçe metin, msgstr İngilizce; kaynak dil Türkçe (tr dosyası yok). `project.godot [internationalization]`: `ui_en.po` + `data_en.po` (#61) kayıtlı, **`locale/fallback="tr"`** (varsayılan "en" iken Türkçede İngilizce görünüyordu). Düz `label.text = "..."` otomatik çevrilir; biçimli/birleştirilen metinler `tr()` (statik işlevlerde `L10n.t()`), `draw_string`, tooltip, ölçülen etiket (AbilityButton), paylaşım/e-posta metinleri de sarıldı. Veriden gelip birleştirilen adlar (yetenek, mekan, zorluk, olay, albüm kademesi, oda gizliliği, bot seviyesi) kullanım yerinde `tr()`. `GameConfig.censor(tr(text))` sırası: SpeechBubble, CharacterPortrait.say, HUD bildirim/ipucu/akış, Ölüm Karesi. Maç sonu ödül başlıkları ağda Türkçe anahtar olarak gider, gösterilirken çevrilir. Lobi kısa adları `msgctxt "short_name"` ile ("Usta" bot seviyesi Pro, kısa ad Mechanic). Oyuncu adı etiketi (`Player`) çevrilmez.
- **Dil yönetimi:** `settings.cfg [ui] language` ("" seçilmedi / "tr" / "en"). AudioManager ayarları yüklerken (ilk sahneden önce) uygular; seçilmemişse cihaz dili: tr/az → Türkçe, diğerleri → İngilizce (`L10n.device_language`).
- **İlk açılış dil penceresi (`LanguagePicker`):** Intro bitip yükleme tamamlanınca, menüye (ve tanıtım turuna) geçmeden önce: "Dil seç · Choose language", iki büyük düğme; cihaz diline uyan önde, yeşil ve büyük. Yazılar iki dilde ve çevrilmeden; Android Geri tuşu kapatmaz (kök adı "Modal" değil). Intro atlanırsa menü açılışında sorulur; dil değişirse menü yeniden kurulur, tur sonra başlar. Başsız çalışmada açılmaz.
- **Ayarlar:** En üstte "Dil / Language" satırı (Türkçe ↔ English); değişince menü yeniden kurulur ve Ayarlar yeniden açılır (yazı boyutundaki yöntem).
- **Logo:** İngilizcede Türkçe yazılı görsel yerine kodla çizilen "FLYING / COCKROACH" (aynı el yazısı afiş stili, böcek üstte).
- **Çeviri:** `ui_en.po` 712 girdi + 3 bağlamlı (#58 tur/eğitim, #59 Destek/Okunabilirlik/değerlendirme kartı dahil). Ad sözlüğü mağaza metniyle ve #61 ile aynı (Crumbs, Market, Quests, Daily Kitchen, Slang mode, Knockout Card, Quick Match, Private Room, Bug ID, Lv). Ses repliği olup koddaki metinle aynı olan 7 dizge #61'in çevirisine bırakıldı (çakışma yok).
- **CI (`_ui_translation_checks`):** fallback "tr" ve iki PO kayıtlı; ui_en.po boş çeviri yok, `%d/%s/%.1f` belirteçlerinin sayısı **ve sırası** aynı, örnek değerlerle biçimleme çökmüyor; en: Ayarlar/Pazar/Görevler/+%d Kırıntı/Tek Başına ve bağlamlı "Usta" doğru; tr'de kaynak metin; cihaz dili önerisi (tr, az → tr; de → en).
- **Test:** içe aktarma; betik yükleme `CHECKED 88 BAD 0`; CiCheck hata 0 ("Arayüz çevirisi kontrolleri bitti: 712 girdi", veri 754). İngilizce tarama betiği (ana menü, 4 sekme, Ayarlar, Yetenekler, Albüm, Rehber, Krediler, Profil, Menü, mod seçimi, Wi-Fi, Botlar, değerlendirme kartı, Mekan, Kontroller, Görevler, Pazar, tanıtım turu 8 adım, HUD geri sayım/eğitim/şeritler, duraklat, yetenek özeti, dirilme, ölüm paneli, sonuç ekranı, ödüller, Ölüm Karesi, Lobi): 1595 yazıda kalan Türkçe yalnızca harf testi (Krediler, bilerek) ve oyuncu adı. Ekran görüntüleri 360x640 ve 390x844 (İngilizce ana menü, Ayarlar, dil penceresi, HUD, ölüm paneli; Türkçe ana menü) — taşma yok.
- **Bilinçli çevrilmeyenler:** sunucu/araçlar, iç hata kodları (`RoomTicket`), node/bus/sınıf adları, "BOT", "LAN", Krediler'deki Türkçe harf testi. Ağ üzerinden gelen metinler (bot adı, hızlı sohbet) alıcının Label otomatik çevirisine bağlı.
- **Telefonda denenmedi:** cihaz dili algılama (Android `OS.get_locale_language`).

## #61 — Dil desteği: oyun verisi çevirisi (EN)
- **Tarih:** 2026-12-01
- **Dosyalar:** `translations/data_en.po` (yeni), `data/GameConfig.gd`, `data/CharacterData.gd`, `tools/ci_check.gd`, `PLAY_STORE.md`
- **Yöntem:** Gettext PO; msgid = `data/*.gd`'deki Türkçe metnin birebir aynısı, msgstr İngilizce. Üç veri dosyasındaki oyuncuya görünen dizgeler Python çıkarıcıyla toplandı (kimlik, yol, renk, ses dosyası, regex, ağ sabitleri hariç): **754 girdi**. Kapsam: 13 böceğin adı, tagline, pasif/aktif/küçülme ad-açıklama-replikleri, dokunma/dürtme/sataşma/ölüm/kazanma/sinirli portre yazıları, VoiceLines altyazıları (karakter klipleri + ortak havuz), güçlendirmeler, sataşmalar, imza ödülleri, ani olaylar (ad/tanıtım/rehber), seviye adları ve alt yazıları, kombo unvanları, ölüm sebepleri, Ölüm Karesi ses efekti ve anlatıları, günlük görevler (metin + HUD), Albüm insanları ve çığlıkları, bot adları/becerileri, hızlı sohbet, Pazar paketleri, oda gizliliği, bildirim sebepleri, paylaşım metinleri, mağaza görsel yazıları.
- **İngilizce adlar:** Classic Bug, Diva Bug, Doctor Bug, Dance Leader Bug, Office Bug, Master Mechanic, Realtor Bug, Cyber Bug, Dorm Bug, Tea House Uncle, Fan Bug, Silly Bug, Nutty Bug. Olaylar Mom's Home! / Power Cut! / Guests Are Coming! / Bug Spray Day!; güçlendirmeler Ice Cream, Turbo Wings, Spare Leg, Crumb Magnet, Hourglass; mekanlar Kitchen, Night Club, Bathroom, Night Street, Tea House, City Bus, Car Repair Shop, Village Wedding; Kırıntı = Crumbs, Günün Mutfağı = Daily Kitchen. `PLAY_STORE.md` English bölümü bu adlara göre düzeltildi.
- **Ton:** Birebir değil, kısa ve doğal İngilizce mahalle mizahı. Ses Türkçe kalır, yazı altyazıdır. TR'de yıldızlanan küfürler EN'de yıldızlanan kaba kelimelerle (shit, damn, hell, crap, ass, bastard, bitch, piss, screw), yıldızlanmayan hafif hakaretler (hıyar, dangalak, salak, eşşek, şerefsiz) hafif kelimelerle (dimwit, numbskull, idiot, donkey, lowlife) karşılandı. "İbne" gibi aşağılayıcı/cinsel ifadeler İngilizcede argo-küfre çevrildi (ırkçı/cinsel saldırgan kelime yok).
- **Argo süzgeci:** `GameConfig.CENSOR_PATTERNS_EN` (büyük/küçük harf duyarsız) eklendi; `censor()` etkin dile göre çalışır (`censor_for(text, locale)`): `en*` → İngilizce kalıplar + İngilizcede yanlış eşleşmeyen Türkçe kalıplar (`CENSOR_TR_SKIP_IN_EN`: "am", "sik*" İngilizcede "am/sick"e takılıyordu); diğer diller → eski Türkçe kalıplar. `CharacterData._censor_filter` ses Türkçe olduğu için her dilde Türkçe kalıplarla süzer. Kalıplar VoiceLines yerine GameConfig'te (VoiceLines otomatik üretiliyor).
- **Birleştirme yerleri:** `GameConfig.translated()` (static'te `tr` yok → `TranslationServer.translate`). Çevrilmiş metinle çalışanlar: `get_level_config` ("Efsane Böcek +%d" biçimlemeden önce), `get_random_death_cause_line`, `get_combo_title`, `death_card_sfx`, `death_card_narration`, `daily_task_text` (görev + böcek adı), `level_hint_text` (şablon "Seviye {n}{ek} ortaya çıkar"; Türkçe ek yalnız Türkçede), `title_text`, `last_seen_text`. `CharacterData` ölüm/kazanma/sinirli replik kaydı artık çevrilmiş metinli kopya döner (`_localized`; ses yolu aynı).
- **CI (`_data_translation_checks`):** PO önbelleksiz yüklenir; boş msgstr yok, `%d/%s` sayısı eşit, msgstr'deki `{yer_tutucu}` kaynakta var, en az 700 girdi; locale "en" ile Diva Bug / Mom's Home! / Turbo Wings / Legendary Bug +2 / Appears at level 4 / görev metni / son görülme / ölüm sebebi / sinirli replik çevriliyor; İngilizce süzgeç küfrü yıldızlıyor, "am/sick/hello/classic/assistant"a dokunmuyor; Türkçe süzgeç bozulmadı; dil ve çeviri eski haline döner.
- **Test:** içe aktarma; betik yükleme `CHECKED 86 BAD 0`; CiCheck hata 0 ("Veri çevirisi kontrolleri bitti: 754 girdi"). Geçici sahneyle locale "en": böcek adları, yetenek açıklamaları, ölüm/kazanma/sinirli replikler ve ortak havuz altyazıları gözle kontrol edildi, süzgeç "holy s***", "p*** off", "son of a b****" veriyor.
- **Önemli (altyapı):** Godot'un `internationalization/locale/fallback` varsayılanı "en". Yalnız `data_en.po` yüklüyken Türkçe locale'de bile İngilizce görünüyor; `project.godot`'ta fallback "tr" olmalı (override.cfg ile denendi: "tr" iken Türkçe doğru).
- **Bilinçli çevrilmeyenler:** `masked_name` ("Böcek #7K3M": ağda başka oyunculara giden gizli ad, sunucu dilinde kalır), dosya/ağ/e-posta sabitleri, regex kalıpları, `BANNED_NAME_WORDS`, `LEVEL_SUFFIX_DE` (Türkçe ek). Bot adları çevrildi ama botlar ağda adla gidiyorsa karşı tarafta Label otomatik çevirisine bağlı. Birden çok anlamlı kısa adlar tek çeviriyle: "Anahtar" (İngiliz Anahtarı ve Yedek Anahtar kısa adı) → "Key".

## #62 — Çok dil altyapısı: 13 dil, RTL, fontlar
- **Tarih:** 2026-12-02
- **Dosyalar:** `core/L10n.gd`, `core/AssetHelper.gd`, `core/ComicUiHelper.gd`, `scenes/ui/LanguagePicker.gd`, `scenes/ui/Logo.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/CoachMarks.gd`, `scenes/ui/ShopModal.gd`, `scenes/ui/SkillsModal.gd`, `scenes/ui/CreditsModal.gd`, `autoload/AudioManager.gd`, `data/GameConfig.gd`, `tools/ci_check.gd`, `project.godot`, `translations/ui_en.po`, `translations/{ui,data}_<kod>.po` (22 yer tutucu), `assets/fonts/Nunito.ttf` + `Nunito_OFL.txt`, `assets/fonts/BalooBhaijaan2.ttf` + `BalooBhaijaan2_OFL.txt` (yeni)
- **Diller:** Türkçe, English, Azərbaycanca, العربية, فارسی, Қазақша, Oʻzbekcha, Türkmençe, Кыргызча, Русский, Deutsch, Español, Português. `L10n.TABLE` tek tablo (kod, kendi adı, rtl, yazı sistemi, logodaki oyun adı); `codes()`, `po_files()`, `has_language()`, `is_rtl()`, `script_of()`, `game_title()`. Eski `LANGUAGES`/`PO_FILES`/`next_language` kalktı.
- **Proje ayarı:** `locale/translations` 24 dosya (her dil için `ui_<kod>.po` + `data_<kod>.po`), fallback "tr" aynı. Yeni diller için girdisiz, geçerli başlıklı yer tutucu PO'lar (`Language: <kod>`); çeviri ajanlarının dosyaları birleştirmede bunların yerine geçer. Dosya yoksa oyun çökmez (yalnız Godot uyarısı), CI hata verir.
- **Eksik girdi İngilizceye düşer:** Godot tek fallback dili destekliyor ("tr"). `L10n.apply` Türkçe/İngilizce dışındaki dilde, o dilin PO'larında olmayan ya da boş msgid'ler için İngilizce metinli ek bir `Translation` (aynı locale) kurar; TranslationServer bir çeviride bulamayınca aynı dildeki diğerine baktığı için dilin kendi çevirisi hep önce gelir. Bağlamlı girdiler (`msgctxt`) dahil. Dil değişince kaldırılır. Logodaki ad (`"Uçan Hamam Böceği"`, ui_en.po'ya yeni anahtar) İngilizceye düşmez, tablodaki ad kullanılır.
- **Cihaz dili:** `OS.get_locale_language()` tabloda varsa o dil (az artık kendi dili; `pt_BR` → pt), yoksa İngilizce.
- **Dil seçici (`LanguagePicker`):** İlk açılışta ve Ayarlar'daki "Dil / Language" satırından (artık döngü değil) aynı pencere: cihaz dili en üstte geniş yeşil düğme, diğer 12 dil iki sütunlu ızgarada; her ad kendi yazısıyla ve kendi fontuyla (Arapça/Farsça sağdan sola). Ayarlar'dan açılınca kapatılabilir (`ModalLanguage`, Geri tuşu kapatır), şu anki dil altın renkli; aynı dil seçilirse yalnız kapanır, farklıysa menü yeniden kurulur ve Ayarlar yeniden açılır. 360x640'ta kaydırmadan sığıyor.
- **Fontlar (Google Fonts, SIL OFL 1.1):** Baloo 2 Latin'deki tüm harfleri kapsıyor (ə, ň ž ý ä, oʻ gʻ, ß, ñ, ã — kontrol edildi), Kiril ve Arap harflerini kapsamıyor. Kiril için **Nunito** (yuvarlak, değişken ağırlık; Baloo'dan ince çizdiği için +200 ağırlık: arayüz 800, başlık 1000), Arapça/Farsça için **Baloo Bhaijaan 2** (aynı aile, 600/800). `AssetHelper.get_ui_font()/get_title_font()` Baloo 2'yi korur, `fallbacks` ile ikisini ekler; Arapça/Farsça etkin dilde birincil font Baloo Bhaijaan 2 (yedekler Baloo 2 + Nunito). Proje temasındaki (ui/tema.tres) Baloo kesimlerine ve temel FontFile'a da yedekler eklenir (yalnız temadan font alan yazılar için). `font_for_language()` dil seçicide kullanılır. Krediler'e iki font ve lisansları eklendi. Dil başına yazı ölçeği gerekmedi (Bhaijaan, Baloo ölçüsünde).
- **Sağdan sola (ar, fa):** Denemede Godot'un RTL'de Control konumunu sağ kenardan ölçtüğü görüldü: kodla `position` sonra `size` verilen ya da sonradan büyüyen öğeler kayıyordu (ana menü üst çubuğu −104 px kaydı, seri hapı ekran dışına çıktı, dişli ikonu kayboldu, HUD yetenek şeridi bozuldu). Çözüm: kök arayüz yönü LTR'ye sabit (`internationalization/rendering/root_node_layout_direction=1`), kap tabanlı alt ağaçlar `L10n.follow_locale_direction()` ile dilin yönünde: tüm `build_modal` pencereleri (Ayarlar, mod seçimi, sekme sayfaları, Lobi vb.), `ShopModal`, `SkillsModal`, ana menü üst çubuğu (profil sağda) ve alt gezinme (sıra aynalı), tanıtım turu balonunun içi (portre sağda, yazı sağa yaslı). Üst çubukta boyut artık konumdan önce veriliyor. Tur sayacı ("2 / 8") hep soldan sağa. Oyun alanı, HUD üst çubuğu/şeritleri, ölüm paneli, bildirimler, konuşma balonu, logo ve menüdeki elle yerleşen öğeler her dilde aynı yerde (aynalanmaz); bu alanlardaki Arapça yazı doğru şekillenir ama paragraf yönü soldan sağa.
- **Logo:** Türkçe dışındaki her dilde kodla çizilen başlık oyunun o dildeki adı (`L10n.game_title`: PO'da `"Uçan Hamam Böceği"` çevirisi varsa o, yoksa tablodaki ad: Flying Cockroach, Uçan Tarakan, الصرصور الطائر, سوسک پرنده, Ұшқыш тарақан, Uchar suvarak, Uçýan tarakan, Учкан таракан, Летающий таракан, Fliegende Kakerlake, Cucaracha voladora, Barata voadora). Büyük harfe çevrilir (Türkçe/Azerice i → İ), en dengeli boşluktan iki satıra bölünür, satır genişliğe sığacak boyda; Arap yazısında harfler bitişik olduğu için satır tek parça çizilir (harf harf eğilmez). Türkçede görsel logo aynı.
- **Argo süzgeci:** `CENSOR_TR_SKIP_IN_EN` → `CENSOR_TR_SKIP_NON_TR`; kısa Türkçe kalıplar ("am", "sik*") yalnız Türkçede uygulanır, diğer tüm dillerde uzun Türkçe kalıplar (ses Türkçe), İngilizcede ek olarak İngilizce kalıplar.
- **CI:** `_l10n_po_checks`: her kayıtlı PO var ve proje ayarında; her dilin msgid kümesi en ile aynı (eksik/fazla yok), boş msgstr yok, `%d/%s` sayısı ve sırası aynı, örnek değerlerle biçimleme çökmüyor, `{yer_tutucu}` kaynakta var, `Language` başlığı doğru. İngilizce her zaman sıkı (push_error); diğer diller **`GameConfig.L10N_STRICT := false`** iken UYARI (print). Çeviriler birleştirilince `L10N_STRICT` true yapılmalı. `_l10n_infra_checks`: dil tablosu, RTL bayrağı TextServer ile aynı, her dilin adı/oyun adı/özel harfleri üç fonttan birinde, Arapça birincil font, tema yedekleri, Almancada (yer tutucu) "Ayarlar" ve bağlamlı "Usta" İngilizceye düşüyor, kök LTR + kap RTL, logo satır bölme, dil seçicide 13 düğme, Türkçe dışı dillerde süzgeç "am/Sikh" dokunmuyor ama "Hassiktir/amına" yıldızlanıyor. Eski en'e özel kontroller korunup genel kontrole taşındı.
- **Test:** içe aktarma hatasız; betik yükleme `CHECKED 88 BAD 0`; CiCheck push_error 0 (22 yer tutucu PO için beklenen UYARI). Ekran görüntüleri 360x640 ve 390x844: dil seçici (ilk açılış, Ayarlar'dan), ar ve ru için ana menü, Ayarlar, Pazar, HUD, tanıtım turu adımı, oyun eğitimi; Arapça/Kiril örnek yazı basılmış Ayarlar/menü/HUD (font kapsamı ve RTL). Çeviriler henüz olmadığı için ar/ru'da yazılar İngilizce (dolgu).
- **Bilinen/yapılmayan:** Elle yerleşen alanlarda (HUD, ölüm paneli, menü ana sayfası) Arapça paragraflar soldan sağa yaslı. "%d / %d" gibi sayı çiftleri RTL pencerelerde ters okunabilir (çevirmen biçimi değiştirebilir; tur sayacı düzeltildi). `GuideModal` LTR kaldı (içinde elle konumlanan animasyonlu sprite'lar var). Telefonda denenmedi: Android'de cihaz dili ve RTL.

## #63 — Arapça/Farsça sağdan sola hizalama
- **Tarih:** 2026-12-02
- **Dosyalar:** `core/L10n.gd`, `scenes/ui/Hud.gd`, `scenes/ui/GuideModal.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/CharacterCard.gd`, `scenes/ui/PlayerSafetyUi.gd`, `scenes/ui/MainMenu.gd`, `data/GameConfig.gd`, `tools/ci_check.gd`
- **Yöntem:** Kök arayüz yönü #62'deki gibi LTR kalır (elle konumlanan öğeler kaymaz). Yeni ortak yardımcı `L10n.align_label(c)` / `L10n.apply_rtl_tree(node)`: Arapça/Farsçada Label, RichTextLabel, Button ve LineEdit'te sola hiza sağa, Button'da sol ikon sağa çevrilir; ortalı yazılar değişmez; zaten dilin yönündeki kaplarda (`is_layout_rtl`, Godot kendisi aynalar) hizaya dokunulmaz. Arap harfi içeren yazının paragraf yönü sağdan sola (`text_direction = RTL`): "Aykut (الصرصور الكلاسيكي)" sağdan başlar; yalnız Latin/sayı içeren yazı (oyuncu adı, skor, "2 / 8") AUTO kalır, sayılar ters dönmez. Değişiklikler meta ile işaretlenir ve dil Türkçeye dönünce geri alınır. Kanca: `L10n.apply` bir kez `SceneTree.node_added`'a bağlanır; eklenen her yazı denetimi kare sonunda hizalanır ve `draw` sinyaliyle sonradan değişen hiza/metin de yakalanır (ek çağrı gerekmez). Muafiyet: `L10n.keep_ltr(c)`.
- **Kap aynalama (yalnız kap içi, konum değişmez):** HUD sol üst bloğun içi (ad + seviye rozeti/çubuğu), olay akışı hapları sağa yaslı (bildirim yığınının yeri aynı), ölüm paneli Tekrar Dene/Aynı Parkur ve Paylaş/Ölüm Karesi satırları; Rehber (`GuideModal`) düğme satırı ("İleri" solda), sayfa noktaları, Ani Olaylar satırları (ikon sağda, yazı sağa yaslı); mini sahne ve animasyonlu sprite'lar aynalanmaz; sağdan sola dilde kaydırma yönü ters. Lobi: karakter şeridi, alt düğme satırı, bot satırı, oyuncu kartı (`CharacterCard` iç HBox, damga katmanı serbest) ve Sustur/Bildir satırı. Ana menü sekme geçiş kayması alt gezinmeyle aynı yönde.
- **Kayma düzeltmesi:** Sonuç ekranındaki satırlar `position:y` ile kayıyordu; RTL pencerede `position` yatayı sağ kenardan ölçüp ikinci satırı sola taşırıyordu → `offset_top/offset_bottom` tween.
- **Ek düzeltme:** `GameConfig.level_hint_text` Türkçe eki ('de/'te) yalnız Türkçede ekler; Arapça Albüm'de "يظهر في المستوى de'2" görünüyordu (çeviriler `{ek}`'i bırakmış).
- **CI (`_rtl_align_checks`):** ar'da Rehber penceresi + elle konumlanan ve sonradan LEFT verilen yazı: sola yaslı yazı kalmıyor, Arapça yazılar RTL paragraf, elle konumlanan yazının konumu değişmiyor, `keep_ltr` korunuyor, seviye ipucunda Türkçe ek yok; Türkçeye dönünce hiza ve yön geri alınıyor.
- **Test:** içe aktarma; betik yükleme `CHECKED 88 BAD 0`; CiCheck push_error 0 ("RTL hizalama kontrolleri bitti"). Ekran görüntüleri ar ve tr, 360x640 ve 390x844: menu, settings, picker, shop, hud, death, results, tour:2, tut, guide, guide:8 (Ani Olaylar), Lobi; ar 390x844 ek: Böcekler/Görevler/Arkadaşlar sekmeleri, duraklat, dirilme, Albüm, Krediler, Profil, mod seçimi, Wi-Fi, Botlar, değerlendirme kartı, Menü, Kontroller; fa 390x844: menu, hud, death, results, guide:8, Lobi. Taşma/kayma yok, Türkçe düzen aynı.
- **Bilinen/yapılmayan:** Oyun alanı, HUD blok/düğme konumları, güçlendirme tepsisi, logo bilinçli olarak aynalanmaz. Arapça cümle içindeki "%d / %d" (ör. "الثأر: 0 / 2") Unicode bidi kuralıyla görünür (sayılar sağdan okunur); düzeltmek çeviri biçimiyle ilgili. Ölüm Karesi kartı (kayıt gerektiriyor) ve maç içi yetenek özeti görüntüde denenmedi; yazıları kancayla aynı şekilde sağa yaslanır. Telefonda denenmedi.

## #64 — 13 dil denetimi bulgularının düzeltilmesi
- **Tarih:** 2026-12-03
- **Dosyalar:** `core/ComicUiHelper.gd`, `data/GameConfig.gd`, `data/CharacterData.gd`, `scenes/ui/Lobby.gd`, `scenes/ui/MainMenu.gd`, `scenes/ui/Hud.gd`, `scenes/ui/CharacterCard.gd`, `scenes/ui/AlbumModal.gd`, `scenes/ui/ShopModal.gd`, `scenes/ui/FriendsUi.gd`, `scenes/ui/PlayerSafetyUi.gd`, `scenes/ui/VoiceChatUi.gd`, `scenes/entities/Player.gd`, `scenes/game/GameWorld.gd`, `scenes/game/EventDirector.gd`, `autoload/Mahalle.gd`, `autoload/Monetization.gd`, `tools/ci_check.gd`, `translations/ui_*.po` (12), `translations/data_*.po` (12)
- **Neden:** 13 dil × 360x640/390x844 × Normal/Çok büyük denetiminde (an4) çıkan çeviri ve yerleşim hataları.
- **Varsayılan ad:** `GameConfig.DEFAULT_PLAYER_NAME` + `shown_name()`: ad "Böcek" ise ekranda `tr("Böcek")` (Bug, Таракан…); ağa ve kayda hep Türkçe ad gider. Uygulandığı yerler: HUD rozeti, ölüm cümlesi (`get_random_death_cause_line`), oyuncu üstü ad, sonuç satırları, hedef seçici, oyun içi akış/afişler, profil kartı, arkadaş satırları/profil/menü, bildirim ve davet metinleri, susturma/bildirme pencereleri. HUD rozeti ad varsayılansa "Böcek (Klasik Böcek)" tekrarı yerine yalnız böceğin adını gösterir.
- **Sığdırma yardımcısı:** `ComicUiHelper.fit_text(c, base, max_lines, min_size)`: Label/Button yazısı sığmazsa boyutu adım adım küçültür (en az `min_size`, verilmezse FS_TINY; hiçbir zaman 18 altı değil), tek satır için 2 pikselden fazla küçülmek gerekiyorsa izin verilen satır sayısına böler (tireden sonra da), o da yetmezse "…". Boyut/metin değişince (`resized`, `draw`) kendini yeniden ölçer; başka yer boyutu ezerse fark eder. Kullanıldığı yerler: Lobi böcek adları ve bot düğmeleri (Bot Çıkar / Bot Ekle / Seviye: …), alt gezinme etiketleri, profil kartı iki satırı, Günün Mutfağı düğmesi, mekan şeridi ve Ayarlar mekan adları, Görevler 7. gün "Kostüm", "Pazar'da daha fazla böcek" kartı, Böcekler sekmesi kart adları (en çok 3 satır), Botlarla Oyna seviye düğmeleri, Pazar sekmeleri, Albüm kart adları, HUD ad rozeti.
- **Lobi kısa adları:** `SHORT_NAMES` 13 böceğin hepsi (Klasik, Diva, Duktur, Halaybaşı, Plaza, Usta, Emlakçı, Siber, Yurt, Dayı, Taraftar, Saftirik, Deli); çevirileri 12 dilin `ui_<kod>.po` dosyasında `msgctxt "short_name"` (ör. ru Классик/Дива/Дохтур/Заводила/Офисный/Мастер/Риелтор/Кибер/Студент/Дядька/Фанат/Простачок/Чокнутый). Etiket bağlamsız yeniden çevrilmesin diye `auto_translate_mode` kapalı. Türkçe ek silen eski yedek kod yalnız tabloda olmayan böcek için kaldı.
- **Mod kartı:** `MODE_CARD_H` artık en küçük yükseklik; içerik (sarılan başlık + iki satır açıklama) büyürse kart uzar (çapalı içerik kutusunun en küçük boyu izlenir). Sarılan başlık ve açıklama birbirine/karta binmiyor.
- **Alt gezinme:** Büyük yazıda etiket uzadıkça ikon küçülür (`NAV_ICON_FONT_SHRINK`); seçili "Ana Sayfa" çubuğun içinde. Profil kartı yazıları üst sınırlı (`PROFILE_NAME_FS_MAX` 26, `PROFILE_ID_FS_MAX` 19), iki satır üst çubuğa sığıyor. Kazakça "Görevler" → "Тапсырма" (dar sekmeye 18 punto ile bile sığmıyordu).
- **Pencere yüksekliği (`build_modal`):** Çerçeve yüksekliği tahminden büyükse ölçülen değer kullanılır, başlık yeniden boyutlanınca da yeniden hesaplanır; ilk kurulumda uzun içeriğin büyüttüğü kenar boşluğu düğümü ekrana geri daraltılır (çapalı düğüm kendiliğinden daralmıyor, pencere aşağı kayıyordu). Albüm (de, 360x640, Çok büyük) "Schließen" artık ekranda.
- **Ölüm paneli:** Panel en küçük boyu değişince (uzun dil, büyük yazı, görev satırı) portre yeniden küçültülüp panel ekrana sığdırılıyor (kk Çok büyük'te "Басты мәзір" ekran dışına çıkıyordu).
- **Kırıntı çoğulu:** `GameConfig.crumbs_text(msgid, n, shown)` → `TranslationServer.translate_plural`; 12 sayılı Kırıntı metni (ödül, ölüm paneli, olay ödülü, görev ödülü/alındı, dirilme, Pazar fiyatı/eksik, dolap dolu, eklendi, Albüm ödülleri) PO'da `msgid_plural` + dilin Plural-Forms'una göre `msgstr[n]`: en Crumb/Crumbs, es Migaja/Migajas, pt Migalha/Migalhas, ru крошка/крошки/крошек (çekimsiz "Крошки: %d" olanlar aynen), ar 6 biçim (فتات toplu ad, aynı), diğerleri tekil=çoğul. `ui_en.po`'ya Plural-Forms başlığı eklendi (yoksa Godot dosyayı yüklemiyor).
- **Diğer çeviri:** "Bu ne biçim terlik be ★★★!" → "***" (fontta ★ yok; 13 dilin data PO msgid'i de güncellendi). Anlam çakışmaları: fa "RÖVANŞ!" → "یه دست دیگه!" (İNTİKAM! انتقام! kaldı), fa Atla/Geç → "پرش" (Reddet "رد کن", Kabul Et "قبول کن" ile çift), es Açık/Kapalı → "Activado/Desactivado" (ekranda sığıyor), uz Sustur → "Ovozsiz qilish", Susturuldu → "Ovozsiz" (Sil "Oʻchirish" kaldı).
- **CI (`_audit64_checks`):** 13 böceğin kısa adı var, 13 dilde boş değil ve Normal yazıda şeride sığıyor; ru Kırıntı çoğulu 1/3/5/12/21, ar 6 biçimli kural; en "+1 Crumb / +5 Crumbs", fiyat biçimi; varsayılan adın çevrilmesi, ölüm cümlesinde Türkçe kalmaması, NameFilter ile aynı sabit; `fit_text` dar etikette küçültür, genişleyince taban boya döner, iki satıra böler; böcek repliklerinde ★/☆ yok.
- **Test:** içe aktarma hatasız; betik yükleme `CHECKED 88 BAD 0`; CiCheck push_error 0 (L10N_STRICT=true, 24 dosya 0 uyarı). Denetim (audit.gd, 13 dil × 2 boyut × Normal/Çok büyük = 52 koşu, hepsi bitti): gruplanmış taşma satırı 324 → 65; ERROR/WARNING 0, tofu 0, artık Türkçe metin listesi aynı (219). Kalan 65: 60'ı portre konuşma balonu (balon bilinçli olarak portrenin üstüne taşar, denetimden önce de vardı), 5'i tireli adlar ("Таракан-классик", "Vortänzer-Käfer"; Godot tireden kırıyor, görüntüde doğru — denetim yalnız boşluktan bölüyor). Duman testi 13 dilde + dil değiştirme: SCRIPT ERROR/ERROR yok. ar/fa görüntüleri (Lobi, mod seçimi, ana sayfa, Görevler, Böcekler, Botlar) RTL bozulmadan.
- **Bilinen/yapılmayan:** Uzun gerçek ad + uzun böcek adı HUD rozetinde 18 puntoda da sığmazsa "…" ile kısalır. Paralel denetim koşuları aynı test kullanıcı klasörünü paylaştığı için ara sıra save.cfg okuma hatası görülebiliyor (yalnız test düzeni; son koşuda yok). Arapça "مع الأصدقاء (نفس Wi-Fi)" başlığındaki parantez bidi görünümü çeviri biçimiyle ilgili, değişmedi. Telefonda denenmedi.

## #65 — Arapça/Farsça Wi-Fi yazımı ve AAB 1.3 (kod 8)
- ar/fa çevirilerinde Latin "Wi-Fi" yerel yazımla değişti (ar "واي فاي", fa "وای‌فای"); "مع الأصدقاء (نفس Wi-Fi)" başlığı satır kırılınca parantezler karışıyordu.
- Denetimin gerçek kullanıcı klasörüne yazdığı kayıtlar (rekor, ölüm karesi) 1 Aralık yedeğinden geri yüklendi.
- export_presets: version/code=8, version/name="1.3"; imzalı AAB üretildi.

## #66 — Faz 14: Oynanış cilası (his, okunurluk, ilk deneyim, elenme, hızlı tekrar)
Dal: `faz14-oynanis-cilasi` (main'e birleştirilmedi). Önce mevcut durum incelendi; zaten var olanlar yeniden yazılmadı.
- **Zaten vardı (dokunulmadı):** dokunuşta kanat hızlanması + toz + uçuş sesi; skor artışında ölçek zıplaması; yakın geçiş (Ödü Kopan) tespiti, kombo unvanları ve sesleri; böceğin arkasında aydınlık hale ve gölge; arka plan perdesi; tek tek öğreten, atlanabilir ilk oyun eğitimi; ilk 3 çiftte geniş aralık; "Tekrar Dene" sonrası kısa geri sayım (1, UÇ!); sonuç panelinde rekor şeridi, kırıntı sayacı, paylaş ve ölüm karesi.
- **Uçuş:** dokunuşta squash'tan sonra yukarı uzama (0.86×1.16) ve yaylanarak oturma (TRANS_BACK). Yalnız `Sprite2D.scale`; hitbox ve fizik aynı.
- **Geçiş:** normal geçişte kısa, hafif "tık" (`GameConfig.PASS_SFX`, dosya yoksa AudioManager sentezler). Kombo unvanı olmayan ilk yakın geçişte böceğin yanında "KIL PAYI!" (engel başına bir kez; mevcut yakın geçiş tespiti kullanıldı, puan/ekonomi/zaman ölçeği değişmedi).
- **Oyun içi rekor:** tek başına maçta skor maç başındaki rekoru geçince bir kez: skor altında "YENİ REKOR!", skor altın renge döner, kenarda kısa altın parıltı, böcek balonla sevinç repliği söyler (sesiyle).
- **Okunurluk:** HUD skoru açık dolgu + kalın koyu kontur + gölge (önce koyu yazı açık konturdu; açık terlik kolunun üstünde kayboluyordu). Arka plan perdesi mekâna göre: Pavyon 0.46, Kahvehane 0.42, diğerleri 0.36 (`BG_THEMES[].scrim`, `BG_SCRIM_ALPHA`). Arka planlar değişmedi.
- **İlk deneyim:** hiç maç oynamamış oyuncu ilk OYNA'da doğrudan Tek Başına'ya girer (tanıtım turu sürerken değil). İlk 3 tek başına maçta geniş aralıklı ısınma 3 yerine 6 çift (`NEWCOMER_*`; Günün Mutfağı ve çok oyunculu aynı). Eğitimin iki uzun metni kısaldı (13 dilde çevrildi).
- **Ana menü:** tezgâhtaki böcek 184 → 212 px, arkasında gündüz de hafif sıcak hale.
- **Elenme tepkileri (`GameConfig.DEATH_STYLES`):** klasik/deli takla; Diva ve Dayı dramatik bayılma (yan yatıp süzülür); Duktur irkilme + "!"; Halay Başı ve Taraftar sallanarak düşer; Plaza ve Emlakçı bezgin süzülme; Usta ve Siber arıza sarsıntısı + duman; Yurt ve Saftirik şaşkın "?" ile yavaş dönüş. Hepsinde başın üstünde dönen yıldızlar (~1 sn). Yerel ve uzak (çok oyunculu, bot) elenmede çalışır; panel gecikmesi değişmedi.
- **Sonuç paneli:** başlığın altında büyük skor; "Tekrar Dene" 84 px ve "Aynı Parkur"dan geniş (1.7 oran). Panel açılırken sahne değişirse (çok hızlı Tekrar Dene) yarıda kalan bekleme artık hata vermiyor.
- **Ses:** aynı ölüm/sevinç repliği art arda gelmez; oyun içi yetenek/sataşma repliği aynı karakterde 8 sn içinde tekrar çalmaz. Argo/bip kuralları aynı.
- **Test:** içe aktarma hatasız; betik yükleme `CHECKED 88 BAD 0`; CiCheck push_error 0 (L10N_STRICT). 20 ardışık Tekrar Dene: tıklamadan uçuşa ort. 0.91 sn, düğüm sayısı sabit (196), bellek +0.6 MB. 13 karakterin hepsi: uçuş, 2 yetenek, elenme hatasız. 13 dil duman testi + dil değiştirme hatasız. Eski kayıt (1 Aralık yedeği, test klasöründe): rekor 37, 46 maç, 225 kırıntı aynen okunuyor, ısınma 3. Sıfır kurulum: ısınma 6. 8 mekân ve elenme görüntüleri kontrol edildi (PC, 540×960).
- **Bilinen:** başsız bot maçında "Lambda capture at index 0 was freed" hatası bir kez çıkıyor; değişiklikten önce de var. Telefonda (FPS, titreşim, gerçek dokunma gecikmesi, Android paylaşım) denenmedi. Çevrimiçi/LAN çok oyunculu ve reklam/satın alma akışları elle denenmedi (kodlarına dokunulmadı). Otobüs mekânının arka planı düz bloklardan oluşuyor; görsel üretimi bu fazın dışında.
- export_presets: version/code=9, version/name="1.4".

## #67 — Bot maçında "Lambda capture at index 0 was freed" hatası
- Neden: botlar aynı anda elenince olay akışına 3'ten fazla satır geliyor; `push_event_feed` en eski satırı silerken onun kaybolma tween'i Hud'a bağlı kalıyor, 2,7 sn sonra silinmiş etiketi yakalayan lambda çağrılıyordu.
- Düzeltme (`Hud.gd`): tween etiketin kendisine bağlandı (`lbl.create_tween()`), geri çağrı doğrudan `lbl.queue_free`; etiket erken silinirse tween de biter. Aynı kalıp yetenek özeti kartında (`hide_match_skill_summary`) ve kaydırma okunda (`show_swipe_arrow`) da düzeltildi.
- export_presets: version/code=10, version/name="1.4.1".
- Test: bot maçı 4 koşuda hatasız (önce her koşuda 1 hata); betik yükleme 88/88; CiCheck 0 hata; 20 ardışık Tekrar Dene ort. 0,95 sn, düğüm sayısı sabit; tr/ar/ru duman testi hatasız.

## #68 — Yeni uygulama ikonu (ChatGPT) ve iOS ön hazırlığı
- İkon: ChatGPT ile çizildi (sarı-turuncu zemin, yakın plan sırıtan Klasik Böcek, sol üstte pembe terlik). Kaynak `ikon_kaynak/ikon_chatgpt_1254.png` (.gdignore). Turkuaz zeminli ikinci deneme seçilmedi.
- `tools/ikon_uret.py`: icon_192, adaptive_bg_432 (resim görünen alanın %88'ini dolduruyor, kenarlar resmin bulanık hali), adaptive_fg_432 (şeffaf), `assets/sprites/app_icon.png` 1024 opak RGB (iOS alfa kabul etmez; Windows da bunu kullanır), `play_teslim/ikon_512.png`. monochrome_432 ve splash değişmedi (IconMaker).
- Önizleme: yuvarlak maskede yüz tam, terlik köşede kısmen kesiliyor; 36 px'te okunur.
- iOS preset: sürüm 1.4.1 / derleme 10, `ITSAppUsesNonExemptEncryption=false` (ihracat uyumluluğu sorusu çıkmasın).

## #69 — Yerel istatistik, hoş geldin Kırıntısı, mağaza görselleri; AAB 1.4.2 (kod 11)
- `core/LocalStats.gd`: cihazda kalan sayaçlar (`user://istatistik.cfg`, SDK/sunucu yok): açılış, oynanan gün, tek başına maç ve skor toplamı, ilk gün maçı, Tekrar Dene, çok oyunculu maç, kazanılan/harcanan Kırıntı, açılan böcek, eğitim (ilk kanat / geç). Geri bildirim e-postasının sonuna tek satır `stats: ...` eklenir (çevrilmez). Kancalar: Boot, Monetization (add/spend/unlock), GameWorld (tek/çok maç sonu, Tekrar Dene), GameTutorial.
- Ekonomi: tahmini günlük gelir ~300 Kırıntı, ilk ücretli böcek (Saftirik 2000) 6.–7. günde açılıyordu. Kullanıcı kararı: `KIRINTI_WELCOME_GIFT = 1000`, yalnız hiç kaydı olmayan yeni kurulumda bir kez (eski kayıtlar almaz). Fiyatlar değişmedi.
- Mağaza: `StoreShots` + `magaza_kompozit.py` ile 6 ekran + tanıtım görseli güncel arayüzle yeniden üretildi (play_teslim). Eskileri yalnız scratchpad'de yedeklendi.
- Tester raporu (uan_feedback.pdf) yeniden okundu: ASO, etkileşimli eğitim, dil, geri bildirim, yazı boyutu maddeleri #58–#62'de karşılanmıştı; yeni madde yok.
- `project.godot` `config/version="1.4.2"` (geri bildirimde sürüm artık 1.0 görünmüyor). export_presets: Android kod 11 / 1.4.2, iOS 1.4.2 / 11.
- Test: CiCheck 0 hata; boş kayıtla iki açılış: hediye bir kez (1000 + günlük 25). İmzalı AAB `jar verified`, play_teslim'e kopyalandı. Telefonda denenmedi.

## #70 — Paylaş bağlantısı Play sayfasına; AAB 1.4.2 (kod 12)
- Paylaş metinleri (solo skor, Mahallenin Kralı, ölüm kartı) var olmayan aykut.github.io yerine `GameConfig.STORE_SHARE_URL` (Play sayfası) veriyor. Paylaşılan görsellerdeki yazı (ölüm kartı şeridi, portre kartı) "Google Play: <oyunun o dildeki adı>".
- Çevrimiçi oda/arkadaş davet bağlantıları (oda.html, arkadas.html) değişmedi; yalnız ONLINE_ENABLED açıkken kullanılıyor.
- CiCheck: STORE_SHARE_URL == STORE_WEB_URL % paket adı. 
- Test: CiCheck 0 hata; ölüm kartı tr/ar çizildi, şerit yazısı sığıyor. AAB kod 12 imzalı, AD_ID izni var, play_teslim'de (kod 11 yerine bunu yükle).

## #71 — Play üretim başvurusu (2026-12-06)
- Kullanıcı üretime başvurdu: AAB 1.4.2 (kod 12), sürüm notları 13 dilde (`play_teslim/SURUM_NOTU_1.4.2.txt`, PLAY_STORE.md).
- Reklam kimliği beyanı: Evet; amaçlar Analiz, Reklam veya pazarlama, Sahtekarlığı önleme/güvenlik. AD_ID izni AdMob kütüphanesinden manifeste geliyor (kod 12'de doğrulandı). Play'in "AD_ID içermeyen etkin yapı" uyarısı AdMob öncesi eski sürümlerden (kod ≤5); eski sürümler kanallardan kalkınca biter. Sürüm engelleme hatalarını kapatma kutusu işaretlenmemeli.
- Mağaza: yeni ikon (ikon_512), 6 ekran + tanıtım görseli (oyuncu adı "Böcek").
- Sıradaki AAB kodu 13. Kod 12 telefonda henüz denenmedi (ikon, paylaş bağlantısı, hoş geldin Kırıntısı).

## #72 — Üretim sürümü incelemeye gönderildi (2026-12-07)

- Üretim erişimi onaylandı. Play Console'da üretim kanalına AAB 1.4.2 (kod 12) yüklendi, 12 dilde sürüm notu eklendi (Özbekçe `uz` Play sürüm notunda desteklenmiyor; dosyadan çıkarıldı) ve incelemeye gönderildi. Tam kullanıma sunum, 178 ülke, yönetilen yayınlama kapalı (onaylanınca hemen yayında).
- "Etkin yapıda AD_ID izni yok" hatasının kaynağı dahili test kanalındaki kod 1 (1.0, reklam öncesi) idi; dahili test kanalı duraklatıldı. Kod 12 manifestinde `com.google.android.gms.permission.AD_ID` var (doğrulandı).
- Kalan uyarılar (hata ayıklama sembolü ve kod gösterme dosyası yok) yayını engellemiyor.

## #73 — Reklamlar geçici olarak kapatıldı; AAB 1.4.3 (kod 13) (2026-12-07)

- AdMob hesabı Google tarafından kapatılmış (gerekçe bilinmiyor). `GameConfig.ADS_ENABLED = false`: reklam SDK'sı ve UMP onay formu başlamaz, ödüllü reklam düğmeleri (dirilme, seri kurtarma, görev değiştirme, Pazar'da dene) görünmez, geçiş reklamı yok, Pazar'da "Reklamsız" satılmaz (önceden alan "Alındı" görür; ürün kimliği geri yükleme için listede kalır).
- AdMob eklentisi ve AD_ID izni pakette duruyor (Play'deki reklam kimliği beyanı değişmesin diye).
- İtiraz taslağı: `play_teslim/ADMOB_ITIRAZ.md` (git dışı). Hesap açılınca: ADS_ENABLED=true, gerçek ADMOB_APP_ID / REWARDED_ID / INTERSTITIAL_ID + project.godot admob app_id, app-ads.txt.
- Test: CiCheck 0 hata, 13 dil; reklam/Pazar kontrolü (rewarded_available=false, SDK başlamadı, Reklamsız gizli, sahibi için görünür).

## #74 — iOS geçişi Faz 1 + dokunma alanları + yeni elenme kartı (2026-12-07)

- **Plan:** `IOS_GECIS.md` (Faz 0–6, kararlar: Codemagic, yalnız iPhone, iOS 15, LAN iOS'ta "Yakında", sessiz tuşuna uy; ChatGPT arayüz denetimi özeti).
- **Platform:** yeni `core/Platform.gd` (is_ios, mağaza adı/bağlantıları, `lan_available`, `custom_voice_available`, `pick`). `Platform.force_ios` yalnız masaüstü denemesi için. GameConfig: `IOS_APP_ID` (boş; App Store Connect'ten sonra doldur), `IOS_STORE_WEB_URL`, `IOS_REVIEW_URL`, `IOS_SHARE_FALLBACK_URL`, `IOS_LAN_ENABLED=false`, `ONLINE_SOON_TEXT_NO_LAN`.
- **iOS'ta:** paylaş metni/kartı App Store adını ve bağlantısını kullanır; "Bizi değerlendir" ve "Oyunu sevdin mi?" App Store'u açar (kimlik boşken gizli); Wi-Fi modu kartı "Arkadaşlarla · Yakında", Wi-Fi penceresi açılmaz, Arkadaşlar sayfasında Wi-Fi düğmesi yok; Benim Lafım ve arkadaş sesleri ayarı gizli; rehberde çok oyunculu/sesli sohbet sayfaları yok; kayıtlı son mod "lan" ise "solo" sayılır. Android davranışı değişmedi (CiCheck doğruluyor).
- **Ses oturumu:** `audio/general/ios/session_category=0` (Ambient: sessiz tuşunda ses çıkmaz, başka müzikle karışır), `audio/driver/enable_input.ios=false` (açık kalırsa Godot PlayAndRecord'a geçer ve sessiz tuşu yok sayılır). Android'de mikrofon açık.
- **Dışa aktarma (iOS):** sürüm 1.4.3 / build 1, min iOS 15.0, yalnız iPhone (`targeted_device_family=0` → Xcode `TARGETED_DEVICE_FAMILY=1`), kullanılmayan `NSBonjourServices` kaldırıldı, Godot'un zaten eklediği `ITSAppUsesNonExemptEncryption`/`UIRequiresFullScreen` ek plist'ten çıkarıldı (çift anahtar). `project.godot config/version` 1.4.2 → 1.4.3 (geri bildirim e-postasındaki sürüm). Windows'ta geçici sahte Team ID ile Xcode projesi dışa aktarılıp doğrulandı: plist geçerli, PrivacyInfo.xcprivacy var, AdMob çerçevesi pakete girmiyor.
- **Dokunma alanı (tasarım 1):** `GameConfig.TOUCH_MIN_SIZE=86` (en dar iPhone SE'de 44,8 pt); `ComicUiHelper.style_bitten_button` her düğmeye ağaca girince uygular (`enforce_touch_size`). Ayarlar dişlisi ve duraklat düğmesi 64 → 86.
- **Güvenli alan denemesi:** `ComicUiHelper.sim_safe_area/sim_window_size` (yalnız araç). Yeni araç `tools/ios_preview.gd` + `IosPreview.tscn`: iPhone 15 / 16 Pro Max / SE / Android görünümünü 3x çizer (`store_output/ios_*.png`), 44 pt altı düğmeleri ve güvenli alana taşmayı raporlar. Sonuç: üç iPhone'da 0 sorun.
- **Elenme kartı (tasarım 2):** ölüm sebebine göre başlık (`GameConfig.DEATH_TITLES`: TERLİK KAZANDI!, TEZGÂHA ÇAKILDIN!, …), Rekor ve Kırıntı yan yana kutu, görev satırının altında ilerleme çubuğu (RTL'de sağdan dolar), Tekrar Dene tek başına ve en büyük (108), altında Aynı Parkur + Ölüm Karesi, en altta Paylaş + Ana Menü. Yeni rekor kutusu: "YENİ REKOR!" + rekor.
- **Çeviri:** 12 yeni metin × 12 dil (`ui_*.po`).
- **CiCheck:** yeni `_ios_checks` (Android/iOS platform dalları, mağaza adı sızıntısı taraması, ses oturumu, iOS ön ayarı, yeni metinler İngilizce PO'da).
- **Test:** CiCheck 0 hata (yalnız IOS_APP_ID boş uyarısı); IosPreview iPhone 15/SE/16 Pro Max 0 sorun; elenme kartı tr/de/ar SE'de çizildi. Telefonda (Android) henüz denenmedi; APK/AAB üretilmedi.


## #75 — Apple kaydı: Bundle ID + App Store Connect (2026-12-08)
- **Apple Developer:** `com.aykut.ucanhamambocegi` App ID kaydedildi (Team ID `LA555S3S4T`, bireysel hesap).
- **App Store Connect:** yeni uygulama "Uçan Hamam Böceği: Terlik Kaç" (iOS, Türkçe, SKU ucanhamambocegi), Apple ID `6844635156`.
- **Kod:** `GameConfig.IOS_APP_ID`, `export_presets.cfg` iOS `app_store_team_id`. iOS'ta Bizi Değerlendir artık görünür, paylaş linki App Store sayfası.
- **CiCheck:** Pazar kartı denetimi kayıtta tüm böcekler alınmışsa atlanıyor (önceden bu bilgisayarın kaydına bağlı yanlış hata veriyordu).
- **Test:** CiCheck 0 hata; iOS Xcode projesi gerçek Team ID ile dışa aktarıldı (DEVELOPMENT_TEAM, iOS 15, yalnız iPhone). Debug APK `play_teslim/` içinde (Android telefonda denenecek).

## #76 — iOS Faz 2: Android ile aynı özellikler + Codemagic hattı (2026-12-09)
- **Kullanıcı isteği:** iOS sürümü Android'le birebir aynı olsun, eksik olmasın; reklam iOS'ta olmalı ("hazır kur, kapalı başlat": AdMob hesabı kapalı, itiraz sürüyor). Android'deki "reklam hatası" oyun hatası değil: AdMob hesabı kapalı.
- **Yerel köprü `ios_native/`** (GDExtension, godot-cpp godot-4.5-stable, Objective-C++): `HamamIOS` tekili. StoreKit (ürün/fiyat, satın alma, geri yükleme, işlem ödül verildikten sonra kapatılır, açılışta bekleyenler `pending_transactions`), paylaş penceresi (UIActivityViewController, resim + yazı), ATT izni, mikrofon izni, ses oturumu (Ambient / PlayAndRecord + hoparlör). Yalnız macOS'ta derlenir: `ios_native/build_ios.sh` (xcframework + `.gdextension` dosyasını o an yazar; Android/masaüstünde uzantı yok).
- **GDScript:** yeni `core/AppleBridge.gd`. `StoreService` iOS arka ucu (aynı ürün kimlikleri, çift verme koruması `apple:<işlem>` jetonu), `ShareHelper` iOS dalı, `AdService` iOS (Poing iOS + onay formu → ATT → SDK), `AdService.ads_enabled()` (Android `ADS_ENABLED`, iOS `IOS_ADS_ENABLED` ya da `ios_test_ads` özelliği). GameConfig: `IOS_ADS_ENABLED=false`, iOS test/ gerçek reklam kimlikleri.
- **Wi-Fi'de oyun iOS'ta açık** (`IOS_LAN_ENABLED=true`): `LanDiscovery` yayına ek olarak alt ağa (/24) tek tek sorgu atar, oda sahibi `DISCOVERY_PROBE_PORT` (7779) ile cevap verir. Apple multicast izni gerekmez (yalnız yerel ağ izni). iPhone oda bulur ve açar; eski Android sürümlerinin odaları iPhone'da görünmez.
- **Benim Lafım iOS'ta açık:** `enable_input.ios=false` kaldırıldı; oyun sesi açılışta Ambient (sessiz tuşuna uyar), kayıt sırasında PlayAndRecord. iOS mikrofon izni penceresi ve reddedilme mesajı.
- **Dışa aktarma:** `addons/android_ozellik` iOS'a StoreKit / AppTrackingTransparency / AVFoundation ve ATT izin metnini ekler; AdMob iOS açık (test App ID), çekirdek ikilileri (`addons/admob/ios/bin/ads`) artık depoda.
- **Codemagic:** `codemagic.yaml` iki iş akışı: `ios-testflight` (Google test reklamlı, yalnız deneme) ve `ios-appstore` (mağaza). `tools/ios_ci_build.sh`: Godot 4.7.2 + iOS şablonu, HamamIOS, derleme numarası (TestFlight'taki son + 1), Xcode projesi; sonra imza + IPA + TestFlight.
- **Çeviri:** 2 yeni satın alma mesajı × 12 dil.
- **CiCheck:** iOS kuralları güncellendi (Wi-Fi/Benim Lafım açık olmalı, ses oturumu geçişi, AdMob iOS kimliği, Android karşılığı olan iOS dalları).
- **Test:** CiCheck hatasız; Windows'ta iOS Xcode projesi dışa aktarıldı (plist: ATT, GAD kimliği, SKAdNetwork, yerel ağ, mikrofon; çerçeveler: StoreKit, ATT, AVFoundation, AdMob). Yerel köprü henüz derlenmedi (ilk Codemagic çalışmasında); iPhone'da denenmedi.

## #77 — Görsel yenileme: Gemini (Nano Banana) ile karakterler, ikon, logo, arka planlar (2026-12-10)
- **Dal:** `gorsel-yenileme` (main'e dokunulmadı). Kod değişmedi; yalnız görsel dosyalar aynı ad ve boyutla değiştirildi.
- **Karakterler (13 × 3):** `char_<id>.png` (128, yandan uçuş; usta → `char_isci.png`), `char_<id>_front.png` ve `char_<id>_angry.png` (256, alta hizalı, belden yukarı). Hepsi tek stil: parlak bakır kabuk, iri gözler, kalın koyu kontur, 2.5D ışık.
- **Kesim:** beyaz zemin, kenardan dolgu + rembg (isnet) maskesi birleşimi; beyaz önlük/atlet delinmez. Portrelerde alt kenardan dolgu yapılmaz.
- **Logo/ikon:** `title_logo.png` (960x300, "UÇAN / HAMAM BÖCEĞİ"), `app_icon.png` (1024, iOS), `icon_192.png`, uyarlanabilir `adaptive_fg_432` (böcek) + `adaptive_bg_432` (turuncu ışık geçişi). `monochrome_432` ve `splash` aynı kaldı.
- **Arka planlar:** yeni `bg_banyo`, `bg_otobus` (eskisi düz taslaktı), `bg_pavyon`, `bg_sanayi`. `bg_mutfak` BİLEREK eski: KitchenScene perde/buzdolabı/saat/buhar bölgelerini bu görselin koordinatlarından kesiyor. `bg_kahvehane`, `bg_sokak` (tema "Gece Sokağı"), `bg_dugun` (tema "Kır Düğünü") eskisi daha uygun olduğu için korundu.
- **Test:** GitHub Actions CiCheck: derleme 0 hata, GameWorld 8 sn duman testi hatasız; hata listesi main ile birebir aynı. APK adımı main'de de olduğu gibi "Android build template not installed" ile düşüyor (önceden var olan sorun). Telefonda denenmedi.

## #78 — Menü görünümü: parlak düğmeler, 3B ikonlar, kurdele başlıklar, portreler; müzikler (2026-12-10)
- **Düğme/panel dokusu (ComicUiHelper):** kenar yumuşatmalı kontur, üstte parlak bant, aşağı koyulaşan gövde, 3B alt dudak ve yumuşak gölge; paneller için ayrı dudaksız doku (`make_panel_stylebox`). 129 çağrı noktası kod değişmeden yenilendi.
- **İkonlar:** Gemini ile 18 renkli 3B ikon (`assets/sprites/ui/icon_<tür>.png`); `MenuIcon` dosya varsa onu çizer, yoksa eski çizgi ikon. Seri sayacı (StreakBugIcon) aynı böcek ikonuyla zıplayıp sallanır.
- **Kurdele başlıklar:** yeni `core/TitleRibbon.gd` (etiketin arkasına `show_behind_parent` ile, yazı genişliğine göre uzayan kurdele; uçlar sabit). `build_modal` başlıkları ve Böcek Pazarı başlığı beyaz, koyu konturlu yazı.
- **Portreler:** kartlar, pazar satırları ve profil yuvarlağı önden portre kullanır (`CharacterData.portrait_texture`); kompakt kart ikonu 96, pazar satırı 88.
- **OYNA:** biraz daha canlı yeşil, beyaz yazı + kalın kontur + gölge. Seçili alt sekme parlak dokuyla.
- **Müzik:** `muzik_oyun.ogg` (oyun içi, önceden yoktu) ve üç menü seçeneği (`muzik_menu_mahalle/yesilcam/kovalamaca.ogg`, Gemini Müzik, kesintisiz döngü). Ayarlar > Menü müziği (Klasik = Veo, varsayılan) kaydedilir ve hemen çalar. Yeni metinler 12 dilde.
- **Araç:** `tools/ios_preview.gd` Böcekler ve Görevler sekmelerini de çizer.
- **Test:** CiCheck 0 derleme hatası, duman testi ve çeviri kontrolleri geçti; IosPreview tüm menü ekranları kontrol edildi. Telefonda denenmedi.

## #79 — Ana menü "Aksiyon" yönü (Brawl Stars tarzı)
- Üst bar koyu hap şeritler, yan kısayol karoları (Görevler, Albüm, Pazar, Ayarlar), turuncu büyük OYNA + mod seçici çip.
- Ana sayfada seçili böcek büyük uçuş görseliyle platform üstünde (KitchenScene hero modu, assets/sprites/hero, ui/platform.png).
- Alt gezinme tam genişlik koyu bar, aktif sekme altın ve yükseltilmiş. Mutfak arka planı hafif karartıldı.
- Yeni özellik eklenmedi; sadece mevcut özellikler. CiCheck: 0 hata, duman testi OK.

## #80 — Ana sayfa birebir Gemini "A" taslağına göre yeniden yapıldı
- Arka plan: yumuşak odaklı sıcak mutfak + ahşap masa (assets/sprites/home); mutfak artık baskın değil.
- Kanatlı logo, logonun altında açık cam profil (seri çubuklu) ve kırıntı kartları.
- Karakter taslaktaki gibi ayakta, ışıklı kaidenin üstünde (klasik/siber/taraftar tam boy; diğerleri kaidenin üstünde süzülür).
- Yan karolar: Görevler, Günlük Ödül, Pazar, Ayarlar (taslak ikonları). Açık cam mod çipi + altın OYNA.
- Alt çubuk arduvaz renk, Ana Sayfa'da kanatlı yıldız amblemi. Diğer sekmelerin üst çubuğu da açık cam.
- Yeni metinler: "Günlük Ödül", "Kırıntı" (12 dil). CiCheck: 0 hata, duman testi OK.

## #81 — Ana sayfa taslak A ile birebir
- Arka plan: taslağın arayüzsüz hali (Gemini ile UI ve böcek silindi) — aynı mutfak, masa ve ışıklı kaide (home_bg_A.jpg).
- Klasik böcek taslaktaki böceğin kendisi; diğer 12 böcek aynı poz/stilde Gemini ile yeniden çizildi (hero/stand_*.png). Ana sayfada seçili böcek görünür.
- OYNA ve mod çipi taslaktaki düğme görselleri (yazısı silinmiş 9-patch); profil/kırıntı/karo kartları buzlu cam (bulanıklaştırma shader'ı).
- Profil rozeti, yeşil +, kırıntı simgesi, kanatlı yıldız amblemi taslaktan kesildi. Ölçü ve konumlar taslak pikselinden hesaplanır.
- Seviye göstergesi yok (oyunda seviye yok): yerinde ad + seri çubuğu. CiCheck: 0 hata, duman testi OK.

## #82 — Tema bütünlüğü, sesler, CI APK onarımı
- Tüm düğmeler (Pazar, Görevler, modlar, ayarlar, oyun sonu) taslak A'nın parlak düğme dokusuyla (btn_gloss.png, renk modülasyonla; pastel renkler canlandırıldı).
- Türkçe dışı dillerde ana sayfa logosu: aynı kanatlar + turuncu/beyaz yazı. Uzun kelimeler (Almanca) karo içinde bölünmüyor.
- "Menü müziği: Klasik" çevirisi eklendi (12 dil). Ana sayfa kartları ve mod çipi en az parmak boyunda.
- Eksik 22 efekt sesi (ucus, terlik_at, terlik_kirildi, ciglik, fuze, siren, odul, seviye, kapi_zili, olum_muzigi...) sentezle üretildi (ses kopyası/telif yok); eskiden yerine basit bip çalıyordu.
- CI: Android derleme şablonu export öncesi kuruluyor; APK derlemesi yeniden çalışıyor (main'de 6 Aralık'tan beri kırıktı).

## #83 — Seviye sistemi ve 5 bağlılık özelliği, yeni açılış
- Hesap seviyesi (XP): maç 10 + 2 sn başına 1 (en çok 60), görev +30, seri günü +20; adım 100 + 25×(n−1). Ödüller: Kırıntı (40→150), Sv 5/15/25 çerçeve (bronz/gümüş/altın), Sv 10/20/30 kostüm, Sv 8/12/18 Saftirik/Emlakçı/Siber kendiliğinden açılır. Ana sayfada "SEV. N" + XP çubuğu, ölüm panelinde +XP satırı, menüde seviye kutlaması.
- Maç içi zorluk adımları artık "Aşama" (rozet, şerit, görev, rehber; 12 dil).
- Temiz seri çarpanı: aşamayı darbesiz geçince Kırıntı ×1,1 → ×1,5; kalkan/bacak/dirilme sıfırlar. Skorun altında rozet.
- Günün Mutfağı'nda kendi en iyi koşunun altın hayaleti ("Rekorun").
- Hafta sonu Kaos Mutfağı: Ay Mutfağı (düşük yerçekimi) / Turbo Mutfak (+%20 hız) / Elektrik Kesik (hep karanlık), haftaya göre döner, Kırıntı ×1,5.
- Ölüm Karesi'nde "Espriyi değiştir": karakterin başka repliğiyle kart yeniden çizilir.
- Mekân-böcek uyumu: 13 böceğin kendi mekânı, +%25 Kırıntı + "Burası benim mekânım!"; mekân kartında rozet.
- Açılış (splash + intro) yeni ana sayfa sahnesiyle; oyunda böcek %19 küçük; sütun/kaideler 3B gölgeli.

## #84 — main birleştirme, iOS dil dosyaları, destek sayfası (2026-12-11)
- `gorsel-yenileme` main'e birleştirildi (fast-forward, a46e09e); test APK kullanıcı tarafından onaylandı.
- **iOS izin metinleri:** yeni `tools/ios_infoplist_strings.py` (Codemagic, `ios_ci_build.sh` 6. adım). Godot 4.x `en.lproj`'a ön ayardaki Türkçe metni yazıyor ve Türkçe için `tr.lproj` üretmiyordu; yerel ağ ve ATT metinleri hiç çevrilmiyordu. Betik 13 dilin `InfoPlist.strings`'ini (mikrofon, yerel ağ, ATT) yazar, `tr.lproj`'u pbxproj'a ekler, `knownRegions`'ı tamamlar. Godot şablonundan üretilen sahte projede denendi (pbxproj ayrıştırılıyor, 13 dosya). Ana ekran adı her dilde "Uçan Hamam Böceği".
- **Web:** `docs/destek.html` (App Store Destek URL'si: e-posta + SSS, İngilizce kısa bölüm), `docs/index.html`'e destek bağlantısı, `docs/gizlilik.html`'e iPhone bölümü (StoreKit, iOS'ta reklam yok, ATT).

## #85 — Davet metni, lobi, Botlarla lobiye dönüş, Kalkan, böcek gelişimi, Hayalet Terlik görseli (2026-12-11)
- **Davet Et (LAN):** oyun adı, nasıl katılınacağı, oda sahibinin adı ve mağaza bağlantısı (`Platform.share_url`); 13 dil.
- **Botlarla Oyna lobiye döner:** maç sonu "Lobiye Dön" (eskiden "Menüye Dön" ana menüye atıyordu). Lobide böcek/bot/seviye değişir, puan tablosu sürer; Wi-Fi bilgisi ve davet gizli, alt düğme "Menüye Dön". `start_offline_bot_match(..., start_now)`.
- **Lobi yerleşimi:** böcek şeridi başlığın hemen altında, kartlar 140x164; kilitli böcekler soluk ("kilitli", dokununca yetenekler), seçiliye tekrar dokununca yetenekler; başlıkta "Böceğin: X". Oyuncu kartları tek satır (`CharacterCard.setup(..., brief)`), kendi kartın en üstte.
- **Kalkan güçlendiricisi:** `POWERUP_DEFS["kalkan"]`, 4 sn terlik/füze kırar, yetenek kalkanıyla çakışmaz (`Player._item_shield_remaining`). Ağırlık erken 8 / orta 14 / geç 18. İkon `items/kalkan.png` (cairo, Noto tarzı). Rehber metnine eklendi.
- **Böcek gelişimi:** böcek başına XP (`Monetization.add_bug_xp`, kayıt `bugs/xp`): maç XP'si + birincilikte 15. Sv. 1–6 (eşik 0/60/160/320/560/900), her seviye yetenek bekleme süresi −%4 (en çok −%20, yalnız yerel oyuncu). Lobi şeridinde "Sv. N", Yetenekler ekranında satır, maç sonu "X güçlendi!".
- **Hayalet Terlik:** kırmızı ColorRect yerine `terlik.png` (124 px, gölge, beyaz hare, iz), saniyede 11 rad döner (eski kod ColorRect'i Node2D sanıp hiç döndürmüyordu), yuvarlak çarpışma r=30.
- **Araç:** `ios_preview.gd` `only=lobby`, `only=terlik`. CiCheck (tr yerel) hatasız.

## #86 — Ayarlar sekmeleri, ana ekranda ses, çapraz yetenek düğmeleri (2026-12-11, Gemini ile tartışıldı)
- **Ayarlar:** üç sekme (Ses ve Oyun / Kontroller / Hesap ve Destek), sekmeler kaydırma dışında sabit, son sekme hatırlanır. Sesli Sohbet ve Benim Lafım ayrı alt pencere (`_open_voice_settings_modal`). Mekan ızgarası Ayarlar'dan çıktı (menüde ayrı "Mekan" penceresi var).
- **Ses düğmesi:** ana ekranda Ayarlar'ın altında, cam karo (0.8x), `icon_sound_on/off.png` (cairo); Duraklat menüsünde "Ses: Açık/Kapalı".
- **Yetenek düğmeleri:** çapraz dizilim — YETENEK köşede 132 px (~72 pt), KÜÇÜL iç-üst çaprazında 104 px (~56 pt), arada 18 px; solakta aynalı; yuvarlak dokunma alanı +10 px (`AbilityButton._has_point`). Basış yalnız yeteneği tetikler (zıplatmaz).

## #87 — NET_VERSION 10 (2026-12-12)
- Kalkan güçlendiricisi `POWERUP_WEIGHTS_*`'ı değiştirdi; kutu içerikleri ortak tohumdan `ObstacleTimeline._pick_weighted_powerup` ile seçildiği için 1.4.2 (NET_VERSION 9) ile yeni sürüm aynı odada farklı kutu görürdü. NET_VERSION 9 → 10: eski sürüm odaya alınmaz ("Sürüm uyuşmazlığı"), LAN listesinde "farklı sürüm".
- Kural: zaman çizelgesini, kutu/engel üretimini veya RPC imzalarını değiştiren her işte NET_VERSION artırılır.

## #88 — Günlük Ödül ayrı pencere, gerçek kostümler, rekabet ilk 5 (2026-12-12)
- **Görevler / Günlük Ödül:** ana sayfadaki GÜNLÜK ÖDÜL kutucuğu ve seri rozeti artık `_open_daily_modal` ("ModalDaily": 7 günlük seri kartı + otomatik bonus bilgisi + "Bugünün görevlerine git"). Görevler sekmesinde seri kartı yerine küçük `DailyRewardLink` düğmesi.
- **Kostümler:** eski "Kostüm #1/#2" hiçbir şey değiştirmiyordu. Yeni: `assets/shaders/skin_recolor.gdshader` (kahverengi gövde tonlarında HSV kaydırma), `GameConfig.SKIN_PALETTES` (13 renk) + `CHAR_SKINS` (her böceğe 2). Mağazada renkli önizleme, Giy/Çıkar; satın alınca otomatik giyilir. Maçta, lobide, HUD'da, mutfakta görünür; `request_skin` RPC ile herkes görür.
- **Rekabet:** böcek gelişimi arkadaş/çok oyunculu maçlarda kapalı (`Monetization.bug_mastery_active`); lobide "TAÇ xN"; yeni unvanlar "Kıl Payı İkinci", "Taç Avcısı"; seri şampiyonası (oda sahibi 3/5/7 maç seçer, sonunda "SERİ ŞAMPİYONU"); sataşma tepkileri (konuşma balonu + ezilme + kısa sarsıntı).
- `tools/ios_preview.gd`: kostumler, ana_kostum, gunluk_odul çekimleri.

## #89 — Açılış logosu kayması, görev noktası, büyük güçlendirme yuvaları (2026-12-12)
- **Logo sağda başlayıp ortaya kayıyordu:** Intro ekran boyutunu yalnız `_ready`'de ölçüyordu; telefonda ilk kare geçici (daha geniş) boyutla geliyor. Intro artık `size_changed` ile `_relayout` yapıyor (logo, mutfak, ilerleme çizgisi, kapak logosu); logo-only akışında kapak logosu hedefi her adımda güncel yerleşimden okunuyor; animasyon bitince logo menüdeki yerine oturtuluyor.
- **Görevler kırmızı noktası:** bitmemiş görev varken de yanıyordu (hep ödül varmış gibi). Artık yalnız alınacak ödül (biten görev, seri ödülü, sürpriz kutu) varken.
- **1-2-3 güçlendirme yuvaları:** 88 → 108 px (~59 pt), aralık 10 px; yuvaların arası/kenarı ölü bölge değil, tepsiye dokunuş en yakın yuvaya gider; Ayarlar'daki düğme boyutu tepsiyi de büyütür.

## #90 — Dirilme skora bağlı + günde 1 bedava, iOS'ta kasa kapalı (2026-12-12)
- Oyuncu: dirilme ücreti (100/250) maçta kazanılandan fazla, baştan başlamak mantıklı. 3 yapay zekâ (2 tur) sonucu: `GameConfig.revive_cost_for` → 1. dirilme clamp(⌈skor×0,5⌉; 5; 40), 2. clamp(⌈skor×0,8⌉; 20; 100); günde ilk dirilme ücretsiz (`Monetization.free_revive_available/use_free_revive`, `free_revive_date`, saat geri alınırsa verilmez). Düğme: "Bedava Diril (günde 1 hak)".
- `GameConfig.IOS_IAP_ENABLED=false`: Ücretli Uygulamalar Sözleşmesi imzalanana kadar iOS'ta StoreService kapalı → Paketler "Kasa şimdilik kapalı", Geri Yükle gizli. App Store 1.0 ücretsiz, reklamsız, satın almasız gider; DSA: kullanıcı "tüccar değilim" seçti (reklam/satın alma açılınca güncellenecek).
- Diğer öneriler BACKLOG "Bağlılık" bölümünde.
- App Store "Unable to Add for Review": reklamsız derlemede NSUserTrackingUsageDescription vardı (gizlilik "veri toplanmıyor" ile çelişir). `addons/android_ozellik/plugin.gd` ATT anahtarını yalnız `ios_test_ads` özelliği ya da `IOS_ADS_ENABLED` varken ekler; `tools/ios_infoplist_strings.py` Info.plist'te anahtar yoksa ATT çevirisini yazmaz.
- App Store Connect (2026-12-12): sürüm 1.4.3, TR metinler, 6 ekran görüntüsü (1206×2622, Gemini başlıkları + oyun mutfağı zemini, `/home/claude/scripts/appstore_kompozit.py`), kategori Oyun/Gündelik+Aksiyon + Eğlence, yaş 16+ (hesaplanan 13+, Play IARC 16 ile uyum), gizlilik "veri toplanmıyor", ücretsiz, Çin anakarası ve Kore hariç 173 ülke, Mac/Vision Pro kapalı, onay sonrası otomatik yayın.

## #91 — 1.4.5: Kaldığın yerden devam, kayıt göçü ve BACKLOG'un 9 maddesi (2026-12-14)
- **Kayıt sürümü/göç (`core/SaveMigration.gd`):** Oyun ilerlemeyi `user://save.cfg` (şifreli: Kırıntı, böcekler, kostümler, görevler, seri, albüm, hesap XP'si, böcek gelişimi), `user://settings.cfg` (ayarlar + `[records]` rekorlar) ve `user://istatistik.cfg`'de tutuyor; hepsi anahtar-değer olduğu için güncellemede silinmiyordu ama sürüm alanı yoktu. Artık `[meta] version` (CURRENT=2), açılışta Boot bir kez göç çalıştırır, önce `_yedek_v<N>.cfg` yedeği alır, hiçbir değeri silmez (tür düzeltme, temel böcekler, seri en iyi, eski rekor anahtarı). Okunamayan şifreli kayıt üzerine yazılmadan `_bozuk_<zaman>.cfg` olarak kenara alınır. `SAVE_PASS` GameConfig'te (DEĞİŞTİRME). Kural: kayıt biçimi değişirse CURRENT artırılır, `_save_step_<n>` eklenir.
- **Kaldığın yerden devam (`core/RunResume.gd`):** Parkur tohumdan deterministik olduğu için engeller değil tohum + süre + skor + geçilen çift + aşama + böcek/mekân/zorluk/Kaos/Günün/Meydan Oku/Boss + tepsi + dirilme + mikro hedef `user://devam.dat`'a yazılır: 5 sn'de bir ve arka plana alınma / odak kaybı / kapatma isteğinde. Ölünce, yeni koşuda ve menüye bilerek dönünce silinir; çok oyunculu/botlu maçta yazılmaz; 7 günden eski ve dünkü Günün Mutfağı kaydı teklif edilmez. Menü açılışında "Yarım kalan koşu" penceresi + mod sayfasında kart. Devamda kalınan saniyeye atlanır, önü 260 px boş, 3-2-1 + 3 sn koruma. Deneme (trial) böceğiyle yarım kalan koşu uygulama kapanınca o böcekle devam etmez (deneme hakkı zaten tüketilmişti).
- **B1 mağaza adı:** `L10n.store_title` / `Platform.store_line`: App Store ve Türkçede "Uçan Hamam Böceği: Terlik Kaç", Google Play yerel dillerde o dilin kayıtlı adı; Ölüm Karesi şeridi ve çizgi roman kartı, uzun ad sığana kadar punto küçülür. docs/ ve web/ başlıkları yeni adla. Oyun içi davet cümlelerindeki "Uçan Hamam Böceği" (marka) olduğu gibi bırakıldı.
- **B2 seviye:** Ortak seviye her yerde "Oyuncu Sv."; böcek gelişimi "Böcek Sv. 1-6" Böcekler kartında mor rozet ve lobide her zaman; Böcekler sayfasında fark açıklaması.
- **B3 klavye:** `ui/KeyboardAvoider` (autoload) odaktaki LineEdit/TextEdit klavyenin altında kalacaksa en üst Control atasını yukarı kaydırır, kapanınca geri alır; sistem pencereyi zaten küçültüyorsa dokunmaz.
- **B5 Meydan Oku:** `core/ChallengeCode` "XXXX-XXXX" (tohum + zorluk/Kaos + ısınma + 4 bit sağlama). Elenme kartında "Kodu gönder", mod sayfasında kod penceresi.
- **B6 + B10:** Tohumdan seçilen mikro hedef (6 tür), +5 Kırıntı + ustalık; 3/10/25/50/100'de unvan. Toplam kıl payı / en iyi seri / koşu sayısı koşu sonunda tek seferde `[stats]`'a; profilde "İstatistiklerin" kartı.
- **B7 Boss Mutfağı:** `core/BossKitchen` ISO haftası, haftalık tohum ve desen (dalga/zikzak/merdiven, tırmanma sınırında kırpılır), 40 çiftte haftanın rozeti + haftada bir +25 Kırıntı.
- **B8 madalya:** Günün Mutfağı'nda kazanılan 15/30/50 Kırıntı = bronz/gümüş/altın (ek Kırıntı yok), gün başına en iyisi.
- **B9 rakip karnesi:** Arkadaş maçında her insan rakibe G-M ve seri `[rivals]`'a; maç sonu olay şeridi + profil. Ağ protokolü değişmedi, NET_VERSION 10 kaldı.
- **CI:** `tools/ci_check.gd` `_v145_checks` (11 test grubu); hatalar "TEST HATASI" ile, iş akışı bunu görünce düşer. Önceden var olan 4 ERROR satırı (Ölüm Karesi ses eşlemesi, seviye ipucu eki, taslak durumu, davet metni) değişmedi, CI'yi düşürmüyor.
- **Çeviri:** 73 yeni metin × 12 dil.
- **Sürüm:** 1.4.5 (iOS short_version, Android Release version/name 1.4.5, version/code 14). Mağazaya yüklenmedi. CLAUDE.md depoda yok.

## #92 — 1.4.5 test APK'sı düzeltmeleri: rozet ve Ölüm Karesi şeridi (2026-12-15)
- Böcekler sayfası: "Böcek Sv." rozeti karakterin yüzüne ve ARANIYOR/SEÇİLİ damgasına biniyordu; kompakt kartta artık portre ile ad arasında kendi satırında (portre 96→88 px, kart boyu aynı). Geniş kartta sağ üstte kalıyor.
- Ölüm Karesi alt şeridi: Logo.tscn'nin en küçük boyu (480x144) şeride ayrılan ~340 px'i eziyordu; logo yeni uzun mağaza adının ("…: Terlik Kaç") üstüne biniyordu. Şeritte en küçük boy sıfırlanıyor, boyut ağaca eklendikten sonra veriliyor, logo ile yazı arasında 16 px boşluk var.
- ci_check: rozet portreye/damgaya binmez ve kartın içinde kalır; şeritte logo mağaza satırının solunda biter. İki test de eski kodda hata veriyor. Sürüm 1.4.5'te kaldı.

## #93 — 1.4.5 mağaza yayınları ve 12 dil Play Store güncellemesi (2026-12-19, Antigravity notu)
- **Google Play (`com.aykut.ucanhamambocegi`):** `1.4.5` (sürüm kodu `14`, imzalı `ucan_hamam_bocegi_1.4.5.aab`) resmi Google Play Developer API ile `production` kanalına yüklendi ve incelemeye gönderildi (`editId: 16057692824640843309`).
- **Google Play 12 dil mağaza girişi:** `PLAY_STORE.md` (İngilizce) ve `store_listings/*.md` dosyaları kullanılarak 11 yeni dil (`en-US`, `de-DE`, `es-ES`, `es-419`, `pt-BR`, `ru-RU`, `ar`, `az-AZ`, `fa`, `kk`, `ky-KG`) Play API üzerinden `tr-TR` yanına eklenip incelemeye gönderildi (`editId: 05432395408487475566`). `tk` ve `uz` Play Console'un desteklediği mağaza dilleri arasında olmadığı için mağaza girişi olarak eklenemedi (oyun içi çeviri aktif).
- **App Store (`6844635156`):** Codemagic `ios-appstore` Build `#6` (`561b698`, `1.4.5`, Build `10`) derlendi ve App Store Connect'te `iOS 1.4.5` olarak `Waiting for Review` durumuna gönderildi (Submission ID: `4c648a21-54b3-457e-a558-940062ae2bc0`, otomatik yayın açık).
- Kod değişikliği yapılmadı; yalnız mağaza durumu ve Claude için devir notu kaydedildi.

## #94 — Diğer uygulamalarımız çapraz tanıtımı ve 77 yerelleştirilmiş Play görseli (2026-12-19, Antigravity notu)
- **Çapraz tanıtım ("Diğer uygulamalarımız"):** `data/GameConfig.gd` (`OTHER_APPS`), `core/Platform.gd` (`open_other_app`) ve `scenes/ui/MainMenu.gd` (`Ayarlar → Hesap ve Destek`) içine açılır reklamsız "Diğer uygulamalarımız" bölümü eklendi: `Secde: Namaz Vakitleri & Rehber` (`app.secde.namaz` / iOS `6843108430`). `Pawnhop` (`com.rabbace.pawnhop` / `6848793216`) mağazada yayına geçince yorum kaldırılarak açılacak.
- **Play Store 77 yerelleştirilmiş görsel:** 11 uluslararası dilde (`en-US`, `de-DE`, `es-ES`, `es-419`, `pt-BR`, `ru-RU`, `az-AZ`, `kk`, `ky-KG`, `ar`, `fa`) her biri `1` öne çıkan grafik + `6` ekran görüntüsü olmak üzere `77` görsel Play Developer API ile yüklendi (`editId: 00926982753906925487`).
- Sürüm `1.4.5`'te bırakıldı (aktif `1.4.5` incelemeleri bozulmasın diye; sonraki güncellemede derlenecek).

## #95 — 1.4.6: Güven düzeltmeleri + bağlılık paketi (2026-12-21, Claude + ChatGPT 6.3 Astra tasarım/pazarlama incelemesi)
- **Günün Sürprizi "boş çıkıyor" şikâyeti:** Ödül yazısı ana sayfadaki etikete gidiyordu, Görevler sekmesinde görünmüyordu. Artık her sekmede `_show_reward_modal` penceresi; Günlük Ödül de aynı pencereyi kullanır.
- **Tek dokunuşla ödül + kutu:** Kutu artık 3 ödül tek tek alınınca değil, 3 görev bitince açılabilir. "Ödülleri al ve kutuyu aç" kalan görev ödüllerini ve kutuyu birlikte verir (`Monetization.claim_all_and_surprise`), sonuç "Görevlerden … / Kutudan …". Kutu o gün ilk hazır olduğunda bir kez kıpırdar.
- **Ücretsiz seri koruması:** Reklamlar kapalıyken "Seriyi Kurtar" hiç çıkmıyordu. 7 günde bir, tek boş gün sonrası bitirilen ilk maç seriyi sürdürür (`streak_shield_available`, `save_day` kaydını kullanır; kaçan güne ödül/XP yazılmaz).
- **Kıl payı satırı:** Elenme kartında rekora 1–3 puan kaldıysa "Yeni rekora N puan kaldı"; Günün Mutfağı'nda sıradaki madalyayı 1–5 Kırıntıyla kaçırdıysa madalya satırı (öncelikli).
- **Yarının sözü / koruma bilgisi:** Ana sayfada günde en fazla bir kez, bilgi tonunda tek satır (`tomorrow_promise`: 7/30/100 eşiği, son parça, parça, dolu dolapta Kırıntı; yanlış söz yok).
- **Görev "Git":** Bitmemiş görevde "Devam ediyor" yerine "Git" (Günün Mutfağı / Böcekler / Arkadaşlar / mod seçimi; karakter sessizce değişmez).
- **Pencere sırası:** Yarım kalan koşu teklifi önce; vazgeçilirse ardından seviye/seri kutlaması.
- **Mağaza kuralı:** Özel "Oyunu sevdin mi?" kartı (memnunsa mağazaya, değilse e-postaya) kaldırıldı (Apple 5.6.1 / Google). Puan yalnız Ayarlar'daki bağlantıyla.
- **Kapalı kapılar:** `STORE_SALES_ENABLED=false` (Paketler sekmesi ve "kese al" yönlendirmesi gizli), "Çevrimiçi · Yakında" kartı ve "yakında" metinleri kaldırıldı; Arkadaşlar sekmesi Meydan Oku + Wi-Fi + botlar. Paket metnindeki "3 kostüm eder" yanlışı silindi.
- **Kod paylaşımı:** Boss/Kaos/Günün Mutfağı/çok oyunculu koşuda kod verilmez (aynı parkuru üretmiyordu). Davet metni kod ilk satırda + Android ve iPhone bağlantısı; Meydan Oku kutusuna mesajın tamamı yapıştırılırsa kod ayıklanır (`ChallengeCode.extract`).
- **Kostüm satın alma:** Yalnız kalıcı açık böceğe (`can_buy_skin`); kilitli/deneme böceğinde "Böcekler" düğmesi.
- **Ekonomi sayacı:** Dolu dolapta parça→Kırıntı dönüşümü `add_kirinti` yolundan (gelir sayacı + `part_converted`).
- **Çeviri:** 15 yeni arayüz + 3 veri metni × 12 dil. **CI:** `_v146_checks` ve güncellenmiş `_surprise_reveal_checks`.
- **Sürüm:** 1.4.6 (Android kod 15, iOS short_version 1.4.6). Bildirim hatırlatması pilotu 1.4.7'ye kaldı (iki platformda yerel eklenti gerekiyor).
- **Yayın (2026-12-21):** iOS 1.4.6 (Codemagic #7, build 11) App Store incelemesinde ("Waiting for Review", onay sonrası otomatik yayın). Android 1.4.6 (kod 15, `ucan_hamam_bocegi_1.4.6.aab`, sha256 abb6ea65…) üretim kanalına yüklendi, 12 dilde sürüm notuyla incelemeye gönderildi; aynı gönderimde Play ikonu iOS'taki yeni ikonla değiştirildi. Play'deki yapay zekâ etiketi beyanı boş bırakıldı (kullanıcı kararı bekliyor).

## #96 — 1.4.7: Kostüm yetenekleri 1. adım + dürüst yetenek açıklamaları (2026-12-21, Claude + ChatGPT 6.3 Astra P4)

- **Yetenek açıklamaları gerçek davranışa uyduruldu:** 1.4.6 kodunda Plaza, Usta, Emlakçı, Taraftar, Saftirik ve Deli'nin Aktif 1'i süreli kalkan (çarptığı parçayı kırar); açıklamalar "%30 aralık açar", "ilk engeli söker", "aralığın ortasına ışınlanır", "ileri şutlanır" diyordu. Yurt'taki "ilk çarpışmayı üstlenir" de süreli kalkanla uyuşmuyordu. Davranış değişmedi, metinler düzeldi (12 dil).
- **13 Pazar kostümü takası:** `CharacterData.SKIN_ACTIVE1_MULT` + `get_active1(char, skin)`. Yalnız Aktif 1'in süresi ve beklemesi aynı oranla değişir (uzun/seyrek ×1.2, Duktur/Yurt ×1.25; kısa/sık ×0.8, Dayı ×0.75), açık kalma payı aynı. Fizik, çarpışma alanı, puan, Kırıntı, Aktif 2 ve pasifler değişmez. Player'daki 4 okuma noktası kostümlü değeri kullanır; Wi‑Fi'de rakibin kostümü zaten senkronlu olduğundan süre iki tarafta aynı. Plaza Mercan bu adımda geçit genişletme değil kısa/sık kalkan (geometri işi 1.4.8).
- **Ustalık kostümleri** (diğer yuva) 1.4.8'e kadar varsayılan yetenekle oynar.
- **Pazar satırı:** "Etki: Süre 2,5 → 2 sn · Bekleme 12 → 9,6 sn". Yetenekler ekranı takılı kostümün değerlerini ve iki ondalığı gösterir (eskiden bekleme tam sayıya kesiliyordu).
- **Kostüm denemesi:** Kalıcı açık böceğin kilitli her kostümü bir maç ücretsiz (reklamsız). "Bir maç dene" → sonraki maçta giyilir, hak maç başında tüketilir (`begin_match_skin`), maç sonunda kalıcı olmaz; "Vazgeç" ile iptal; başka kostüm giyilince bekleyen deneme silinir.
- **Eski sahipler:** Takılı etkili kostümü olan oyuncuya ilk açılışta bir kez "KOSTÜMLERİN YETENEĞİ VAR" penceresi (etkiler + "Böyle kalsın" / "Varsayılan renge dön"). Yarım koşu teklifi varsa önce o.
- **CI `_v147_checks`:** açık kalma payı %3'ten fazla artmaz, değişim ±%25, süre/bekleme dışı alan değişmez, her böcekte tam bir etkili kostüm, varsayılan = temel, başka böceğin kostümü etkisiz, paylaşılan sözlük bozulmaz, yanlış vaat kelimeleri yok, deneme akışı.
- **Sürüm:** 1.4.7 (Android kod 16, iOS short_version 1.4.7).
- **ChatGPT P5 denetimi (koşullu onay) düzeltmeleri:** Bot maçında oyuncu kostümü maça aktarılmıyordu (deneme hakkı boşa gidiyordu) → `start_offline_bot_match` "skin" alanı. Wi‑Fi/bot rövanşında eski deneme rengi kalmasın diye maç sonunda `send_my_skin`. Yetenekler ekranı maçla aynı bekleme hesabı (Siber ×0.85 + böcek seviyesi, `active1_cooldown_solo`) ve "Kostümle: …" satırı. Devam kaydı kostümü taşır (yalnız alınmış ya da o koşuda denenmiş). CI sınırı ±%25. "Toplam güç aynı" iddiası metinden kaldırıldı.
- **Yayın (2026-12-21/22):** Android 1.4.7 (kod 16, `ucan_hamam_bocegi_1.4.7.aab`, 118.238.058 bayt, sha256 df922f78…) yerel çalışma kopyası satır sonu farkları yüzünden ayrı `hamam_bocegi_147` worktree'den derlendi (fark: yalnız Android'de kullanılmayan iOS ikon PNG'leri yok), üretime yüklendi, 11 dilde sürüm notuyla incelemeye gönderildi. iOS 1.4.7 Codemagic #8 (commit 7978ae8) App Store Connect'e gönderildi; kullanıcı kararıyla 1.4.6 onaylanınca incelemeye gönderilecek.
- **Yayın sonucu (2026-12-22 gece):** Android 1.4.7 (16) üretimde yayında, 178 ülke. iOS 1.4.6 onaylandı (Ready for Distribution); ardından iOS 1.4.7 (build 12, Codemagic #8) oluşturuldu, Türkçe "What's New" girildi, "Waiting for Review" (otomatik yayın açık).

## #97 — 1.4.8 (hazırlık): Kayıt güvenliği (2026-12-22, kullanıcı: "her güncellemede kazanılanlar sıfırlanıyor")

- **İnceleme:** Gerçek 1.4.4 → 1.4.5 → 1.4.6 → 1.4.7 sürümleri aynı kayıtla sırayla çalıştırıldı, ilerleme korunuyor. Güncelleme kodu suçsuz.
- **Neden 1 (en olası):** Test APK'sı ile Play sürümü aynı paket adını (`com.aykut.ucanhamambocegi`) ama farklı imza anahtarını kullanıyordu; biri diğerinin üstüne kurulamaz, kaldırıp kurmak gerekir, kaldırınca kayıt silinir. Android yedeği de kapalıydı (`allowBackup=false`). → Test APK ayrı uygulama: `com.aykut.ucanhamambocegi.test`, adı "Böcek TEST". `user_data_backup/allow=true` (Google yedeği).
- **Neden 2 (kesin hata):** Kayıt yerinde yazılıyordu; yazarken kapanırsa dosya yarım/boş kalıyor, oyun sıfırdan başlıyordu. → `core/SafeSave.gd`: önce `.yeni`, sonra tek adımda taşıma; açılışta `.yedek`; yarım/boş/silinmiş dosya yedekten döner. save, settings (rekorlar), istatistik, hesap dosyaları.
- **CI:** `_safe_save_checks`.

## #98 — 1.4.8: Arayüz düzeltmeleri (2026-12-22, tam değerlendirme bulguları)

- **Karanlık duyurusu:** Ekranı kaplayan "İKİ GÖZÜM ŞURALARI…" yazısı küçüldü, bildirim yığınına alındı.
- **HUD:** Skor altındaki "Temiz seri" ve "Hedef" satırlarına yer ayrıldı; görev bildirimi yalnız çeyreklerde ve bitişte çıkar.
- **Böcekler:** 13 böceğin tamamı (kilitliler soluk + fiyatlı), "ARANIYOR" damgası kalktı, "Yeteneklerine Bak" sayfanın altında sabit.
- **Düğme renkleri:** yeşil = ana eylem, altın = satın alma/ödül, krem = ikincil, gri-bej = kapat/geri.
- **Ustalık kostümleri:** Satılmaz, denenmez, parçayla çıkmaz; o böcekle Böcek Sv. 6 olunca verilir. Eski sahiplerde kalır.
- **Görsel:** Boss ve meydan okuma ikonları; mutfak ve kahvehane için yazıları ve bayrağı doğru okunan ters arka plan (`bg_*_ters.jpg`).
- **Metin:** "Hitbox" → "Çarpma alanı"; telefonda klavye harfi yok. **Lobi:** seviye yazısı sığar. **Arkadaşlar:** üç kart + Rakip karnesi.
- **CI:** `_v148_checks`. **Sürüm:** 1.4.8 (Android kod 17). Yayın aşağıda.
- **Yayın (2026-12-22):** Android 1.4.8 (kod 17, `ucan_hamam_bocegi_1.4.8.aab`, 120.692.446 bayt, sha256 36ba9963…) ayrı `hamam_bocegi_148` worktree'den derlendi, 11 dilde sürüm notuyla üretim incelemesine gönderildi. iOS 1.4.8 Codemagic #9 (commit 368d266) App Store Connect'te işlendi; build 13 olarak 2026-12-22 12:29'da App Store incelemesine gönderildi ("Waiting for Review", otomatik yayın açık). iOS 1.4.7 onaylandı ve yayında. Codemagic'teki "post-processing failed" yalnız harici TestFlight iletişim bilgisi eksikliğinden.
- **Firebase (1.4.9 sıralaması için):** Proje `ucan-hamam-bocegi`, ücretsiz Spark planı; Firestore (default) eur3, üretim kuralları (dışarıya kapalı); Anonim giriş açık, otomatik temizlik kapalı; Analytics ve Gemini kapalı. Oyuna henüz bağlı değil. İlk sürüm kapsamı (ChatGPT P7): anonim kimlik + filtreli takma ad, tek Normal rekor tablosu (ilk 50 + kendi sıran), ilk ölüm skoru + sunucu tutarlılık kuralları, çevrimdışı skoru sonra tek sefer gönderme.

## #99 — 1.4.9 (test dalı): Ortak sıralama ve kullanılmayan kodun silinmesi (2026-12-22)

- **Sıralama:** Android + iPhone tek tablo (Firebase, SDK yok, yalnız HTTPS). `core/BoardRules.gd` (kurallar, takma ad), `autoload/Siralama.gd` (ağ, bekleyen skor), `scenes/ui/LeaderboardModal.gd`, menüde kupa karosu, elenme notu. Yalnız Tek Başına Normal, ilk ölüm skoru. "Katıl" denmeden veri gitmez; "Ayrıl" sunucudaki kaydı siler.
- **Açık (yalnız test dalında):** Firebase uygulama kaydı ve `server/firestore.rules` 2026-12-22 20:36 yayınlandı (kullanıcı onayı). Anahtar gizli değildir. `FIREBASE_API_KEY` boşaltılırsa özellik hiç görünmez.
- **Görünüm (kullanıcı: "çok basit"; ChatGPT P9):** `scenes/ui/PodiumView.gd` mutfakta 2-1-3 kürsü, birincide süzgeç taç, 4-50 kart satırı, altta sabit altın kart ve "Bir sıra yükselmene X puan kaldı!". Boş basamak = siluet.
- **Test:** `.github/workflows/siralama-testi.yml` öykünücüde 32 kontrol; `_v149_checks`.
- **Silinenler:** Mahalle, FriendsUi, eşleştirici/oda sunucusu, giriş bileti, hesap silme ucu, 78 ayar (~6000 satır). Aynı Wi-Fi ve botlar duruyor; RPC listesi ve NET_VERSION 10 değişmedi, 1.4.8 ile aynı odada oynanabilir (cihazda denenmedi).
- **Gizlilik:** Taslak `taslak/gizlilik_1.4.9.md`; yayımlanan sayfa değişmedi, sıralama açılmadan önce güncellenmeli.
- **Yayın (2026-12-22):** Android 1.4.9 (kod 18, `ucan_hamam_bocegi_1.4.9.aab`, 120.611.515 bayt, sha256 710f5029…) ayrı `hamam_bocegi_149` worktree'den (4109795) derlendi, Play üretim kanalına 12 dilde notla kaydedildi; incelemeye GÖNDERİLMEDİ. Veri güvenliği formu taslak: Kullanıcı kimlikleri + Diğer işlemler (isteğe bağlı; uygulama işlevi, sahtekarlık önleme), silme bağlantısı `gizlilik.html#silme`. Yeni gizlilik sayfası `claude/gizlilik-1.4.9` dalında, kullanıcı onayı bekliyor.
