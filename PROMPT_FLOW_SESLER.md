# Google Flow (Veo) ses tarifleri — viral tonlar

Viral videoların sesleri ölçülerek (perde Hz, perde aralığı, konuşma hızı) ve videodaki karakter
görülerek çıkarıldı. Flow'a **ses örneği yüklenemez**; ses yalnızca tarifle belirlenir.

## Kullanım

1. Flow → **Text-to-Video**, 9:16, ses açık (en yüksek kalite ses seçeneği).
2. Aşağıdaki promptu kopyala; yalnızca `"..."` içindeki Türkçe repliği değiştir.
3. **SES TARİFİ satırını kelimesi kelimesine aynı bırak** — sesin her seferinde benzer çıkması buna bağlı.
4. Her replik için 2–4 deneme yap, en iyisini `ses_kaynak/<ad>.mp4` olarak kaydet, `kaynaklar.csv`'ye satır ekle.
5. Bir karakterin sesini çok beğenirsen: o kaydı ElevenLabs'te **Instant Voice Clone** yap, kalan replikleri
   oradan üret (birebir aynı ses). Klonu yalnızca **kendi Flow çıktından** yap.

Her promptun sonunda `No background music` var: oyunda müzik ayrı çalıyor, temiz ses gerekiyor.

---

## 1. Duktur yok mu — ağlayan böcek (elenince)

Ölçüm: orta-yüksek erkek sesi (~180 Hz), cümle başında 260 Hz'e çıkan çığlık, çok geniş perde aralığı
(18 yarım ton), 12 sn boyunca kesintisiz — uzatılmış, ağlamaklı yakarış.

```
Black-and-white cinematic shot, 9:16 vertical. A cartoon cockroach kneels on a dirty cobblestone
street, crying with its mouth wide open, looking up at the sky in despair.
SES TARİFİ: a melodramatic male voice, high and strained, sobbing and wailing, stretching every
vowel, voice cracking at the start of each sentence, exaggerated village-style lament.
The cockroach cries out in Turkish: "Duktur yok mu duktur?"
No background music, no subtitles, no on-screen text.
```

## 2. Lülülü — sevinçten uçan böcek (kıl payı kurtulunca)

Ölçüm: çok ince (~470 Hz, 570'ten 400'e inen), kısa ve titrek — falseto zılgıt/kahkaha.

```
Bright daylight, 9:16 vertical. A cartoon cockroach in a white shirt leaps in the air in front of an
old apartment building, arms spread wide, ecstatic.
SES TARİFİ: a very high-pitched squeaky falsetto, a fast joyful trilling ululation that slides
downward, like a wedding celebration cry, breathless and euphoric.
The cockroach shouts in Turkish: "Lülülülülü!"
No background music, no subtitles, no on-screen text.
```

## 3. Oçuz abi / Makarayız — taraftar böcek (kazanınca)

Ölçüm: genç erkek, yüksekçe (~240 Hz, zirve 350), canlı perde oyunu (12 yarım ton), kısa kesik
cümleler arasında boşluklar — şımarık, gülerek konuşan sokak delikanlısı.

```
Sunny street, 9:16 vertical, close-up. A cartoon cockroach wearing black sunglasses and a red-white
football jersey, holding a football, grins at the camera.
SES TARİFİ: a cocky young male voice, slightly high, playful and laughing between words, fast
Istanbul street slang, punchy short phrases with pauses, hype energy.
The cockroach says in Turkish: "Makarayız abi. Oçuz abi. Komiğiz abi."
No background music, no subtitles, no on-screen text.
```

## 4. Agucuk bugucuk — telsizli böcek (kıl payı geçiş)

Ölçüm güvenilir değil (telsiz cızırtısı ölçümü bozuyor). Kareye göre: kocaman gözlü, sevimli böcek,
telsize konuşuyor.

```
Black-and-white shot, 9:16 vertical. A cute cartoon cockroach with huge round eyes holds a
walkie-talkie close to its mouth, sitting on a lace tablecloth.
SES TARİFİ: a cute babyish voice spoken through a crackling walkie-talkie, radio static and
squelch beeps, whispering then giggling, baby-talk tone.
The cockroach whispers into the radio in Turkish: "Agucuk bugucuk, tamam."
No background music, no subtitles, no on-screen text.
```

## 5. Motor inecek — Usta

Ölçüm: orta yaş erkek (~145 Hz), dar perde aralığı (6 yarım ton), kısa ve düz — kayıtsız, bilmiş,
"durum vahim" diyen tamirci.

```
Dim workshop, 9:16 vertical. A cartoon cockroach mechanic in a denim work shirt holds a wrench next
to a bicycle and looks at the camera with raised eyebrows.
SES TARİFİ: a gruff middle-aged male tradesman voice, flat and deadpan, low energy, matter-of-fact,
slight sigh before speaking, as if giving bad news casually.
The cockroach says in Turkish: "Abi motor inecek."
No background music, no subtitles, no on-screen text.
```

## 6. Ben divayım aşkım — Diva

Ölçüm: kadın sesi (~250 Hz), başta 300'e çıkıp sonda 180'e inen kontur — kendinden emin,
cilveli, son kelimeyi aşağı doğru uzatan, sonda hafif hırıltılı (vocal fry).

```
Bright shopping mall, 9:16 vertical. A glamorous cartoon female cockroach with sunglasses on her head,
a floral mini dress and a necklace struts toward the camera.
SES TARİFİ: a confident flirty female voice, sassy and spoiled, rising on the first word then
sliding down and stretching the last word with a lazy vocal fry.
She says in Turkish: "Ben divayım aşkım."
No background music, no subtitles, no on-screen text.
```

## 7. Aydınlat — mutfaktaki böcek (ışık gelince)

Ölçüm güvenilir değil (arkadaki müzik perdeyi bastırıyor). Kareye göre: mutfakta, elinde telefon ve
tava. "Kurban olduğum" Doğu ağzı bir hitap. **Konuşanın kadın mı erkek mi, yaşlı mı genç mi olduğunu
kullanıcı doğrulamalı** — tarif şimdilik yaşlıca bir kadın varsayıyor.

```
Warm kitchen, 9:16 vertical. A cartoon cockroach stands at the stove holding a frying pan and a phone,
the room is dark and only a little light comes in.
SES TARİFİ: an older woman's voice with a thick Eastern Anatolian accent, warm and pleading, singsong
rhythm, rolling the r sounds.
She says in Turkish: "Kurban olduğum, şuraları aydınlat hele."
No background music, no subtitles, no on-screen text.
```

---

## Listede olup henüz sesi olmayan replikler

Aynı kalıpla üretilebilir (karakter ve tarif seçip repliği değiştir): `bos_gectik`, `babanin_soyu`,
`makara_reels`, `abi_uyuyor_musun`, `kiz_isteme`, `kiz_isteme_cevap`, `ayran_ictik`, `soz_alacagim`,
`elimi_tut`, `kis_kisligini`, `teyze_ayyy`, `ozur_dilerim` (bkz. `ses_kaynak/LISTE.md`).
