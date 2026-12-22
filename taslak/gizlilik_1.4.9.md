# 1.4.9 gizlilik metni taslağı (YAYINLANMADI, kullanıcı onayı bekliyor)

## "Hesap yoktur, oyun sunucusu yoktur" cümlesinin yerine
Oyunu oynamak için hesap açman gerekmez. İstersen ortak sıralamaya katılabilirsin; katılmazsan sıralama için hiçbir veri gönderilmez.

## Yeni bölüm: Ortak sıralama (isteğe bağlı)
- "Katıl"a bastığında Google Firebase senin için rastgele, anonim bir kimlik oluşturur. Ad, e-posta, telefon istenmez.
- Sunucuda şunlar saklanır: anonim kimlik, oyunun ürettiği takma ad, en iyi puanın, geçtiğin engel sayısı, koşu süresi, kullandığın böcek, oyun sürümü ve kayıt zamanı.
- Takma adın ve puanın diğer oyunculara görünür.
- Firebase, güvenlik için bağlantı sırasında IP adresini işleyebilir.
- Amaç yalnızca sıralamayı göstermek ve hileyi azaltmaktır; reklam için kullanılmaz.
- Veriler Google'ın Avrupa bölgesindeki (eur3) veritabanında durur. Anonim giriş hizmeti Google'ın diğer bölgelerinde de işlenebilir.
- "Sıralamadan ayrıl"a bastığında sunucudaki kaydın ve anonim kimliğin silinir. Oyunu silmeden önce ayrılmazsan bize yazabilirsin; takma adını belirtmen yeterli.

## Mağaza veri formları (öneri)
- Google Play: Kullanıcı kimlikleri + Uygulama etkileşimleri (oyun puanı); toplanır, isteğe bağlı, amaç uygulama işlevi, aktarımda şifreli, silme isteği var.
- App Store: User ID + Gameplay Content; kullanıcıya bağlı, izleme yok, amaç App Functionality.
