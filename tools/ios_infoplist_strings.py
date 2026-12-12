#!/usr/bin/env python3
"""iOS izin metinlerini 13 dile çevirir (Godot dışa aktarımından sonra, Codemagic'te çalışır).

Neden: Godot 4.x iOS dışa aktarımı
  - en.lproj/InfoPlist.strings'e ön ayardaki (Türkçe) metni yazar -> İngilizce telefonda Türkçe izin penceresi,
  - Türkçe (yedek dil, .po'su yok) için tr.lproj üretmez -> Türkçe telefonda iOS geliştirme diline (en) düşer,
  - NSLocalNetworkUsageDescription ve NSUserTrackingUsageDescription'ı hiç çevirmez.
Bu betik her dil için InfoPlist.strings'i yeniden yazar, tr.lproj'u ekleyip Xcode projesine bağlar.
Uygulama adı (CFBundleDisplayName) Android'deki gibi her dilde "Uçan Hamam Böceği" kalır (Info.plist'teki değer).

Kullanım: python3 tools/ios_infoplist_strings.py build/ios
"""
import pathlib
import re
import sys

MIC, LAN, ATT = "NSMicrophoneUsageDescription", "NSLocalNetworkUsageDescription", "NSUserTrackingUsageDescription"

TEXTS = {
    "tr": {
        MIC: "Benim Lafım ekranında kendi kısa sesli lafını kaydetmek ve sesli sohbete katıldığında arkadaşlarınla konuşmak için mikrofonu kullanıyoruz. Sohbet sesi saklanmaz.",
        LAN: "Aynı Wi-Fi'deki arkadaşlarının odalarını bulmak için yerel ağı kullanıyoruz.",
        ATT: "Reklamları sana daha uygun göstermek için izin istiyoruz. Vermesen de oyunun tamamı açık kalır.",
    },
    "en": {
        MIC: "We use the microphone to record your own short voice line on the My Line screen and to talk with friends when you join voice chat. Chat audio is not stored.",
        LAN: "We use the local network to find your friends' rooms on the same Wi-Fi.",
        ATT: "We ask for permission to show ads that suit you better. If you say no, the whole game stays open.",
    },
    "az": {
        MIC: "Mikrofondan «Mənim Sözüm» ekranında öz qısa səsli sözünü yazmaq və səsli söhbətə qoşulanda dostlarınla danışmaq üçün istifadə edirik. Söhbət səsi saxlanılmır.",
        LAN: "Eyni Wi-Fi-dakı dostlarının otaqlarını tapmaq üçün yerli şəbəkədən istifadə edirik.",
        ATT: "Reklamları sənə daha uyğun göstərmək üçün icazə istəyirik. İcazə verməsən də oyunun hamısı açıq qalır.",
    },
    "ar": {
        MIC: "نستخدم الميكروفون لتسجيل عبارتك الصوتية القصيرة في شاشة «عبارتي» وللتحدث مع أصدقائك عند الانضمام إلى الدردشة الصوتية. لا يتم حفظ صوت الدردشة.",
        LAN: "نستخدم الشبكة المحلية للعثور على غرف أصدقائك المتصلين بشبكة Wi-Fi نفسها.",
        ATT: "نطلب الإذن لعرض إعلانات أنسب لك. إذا رفضت، تبقى اللعبة كلها متاحة.",
    },
    "fa": {
        MIC: "از میکروفون برای ضبط جملهٔ صوتی کوتاه خودت در صفحهٔ «تیکه من» و صحبت با دوستانت هنگام پیوستن به گفت‌وگوی صوتی استفاده می‌کنیم. صدای گفت‌وگو ذخیره نمی‌شود.",
        LAN: "از شبکهٔ محلی برای پیدا کردن اتاق‌های دوستانت روی همان Wi-Fi استفاده می‌کنیم.",
        ATT: "برای نشان دادن تبلیغات مناسب‌تر اجازه می‌خواهیم. اگر اجازه ندهی هم همهٔ بازی باز می‌ماند.",
    },
    "kk": {
        MIC: "Микрофонды «Менің сөзім» экранында өз қысқа дауыстық сөзіңді жазу және дауыстық чатқа қосылғанда достарыңмен сөйлесу үшін қолданамыз. Чат дыбысы сақталмайды.",
        LAN: "Бір Wi-Fi желісіндегі достарыңның бөлмелерін табу үшін жергілікті желіні қолданамыз.",
        ATT: "Жарнаманы саған лайықтырақ көрсету үшін рұқсат сұраймыз. Рұқсат бермесең де, ойынның бәрі ашық қалады.",
    },
    "ky": {
        MIC: "Микрофонду «Менин сөзүм» экранында өзүңдүн кыска үн сөзүңдү жазуу жана үн чатына кошулганда досторуң менен сүйлөшүү үчүн колдонобуз. Чаттын үнү сакталбайт.",
        LAN: "Бир Wi-Fi тармагындагы досторуңдун бөлмөлөрүн табуу үчүн жергиликтүү тармакты колдонобуз.",
        ATT: "Жарнаманы сага ылайыктуураак көрсөтүү үчүн уруксат сурайбыз. Уруксат бербесең да, оюндун баары ачык калат.",
    },
    "uz": {
        MIC: "Mikrofondan «Mening gapim» ekranida o‘zingning qisqa ovozli gapingni yozib olish va ovozli chatga qo‘shilganingda do‘stlaring bilan gaplashish uchun foydalanamiz. Chat ovozi saqlanmaydi.",
        LAN: "Bir xil Wi-Fi tarmog‘idagi do‘stlaringning xonalarini topish uchun mahalliy tarmoqdan foydalanamiz.",
        ATT: "Reklamalarni senga mosroq ko‘rsatish uchun ruxsat so‘raymiz. Ruxsat bermasang ham, o‘yinning hammasi ochiq qoladi.",
    },
    "tk": {
        MIC: "Mikrofony «Meniň sözüm» ekranynda öz gysga sesli sözüňi ýazga almak we sesli söhbetdeşlige goşulanyňda dostlaryň bilen gürleşmek üçin ulanýarys. Söhbetiň sesi saklanmaýar.",
        LAN: "Şol bir Wi-Fi-daky dostlaryňyň otaglaryny tapmak üçin ýerli tory ulanýarys.",
        ATT: "Mahabatlary saňa has laýyk görkezmek üçin rugsat soraýarys. Rugsat bermeseň hem, oýnuň hemmesi açyk galýar.",
    },
    "ru": {
        MIC: "Мы используем микрофон, чтобы ты мог записать свою короткую фразу на экране «Моя фраза» и говорить с друзьями в голосовом чате. Звук чата не сохраняется.",
        LAN: "Мы используем локальную сеть, чтобы находить комнаты друзей в той же сети Wi-Fi.",
        ATT: "Мы просим разрешение, чтобы показывать более подходящую тебе рекламу. Если откажешься, вся игра останется доступной.",
    },
    "de": {
        MIC: "Wir nutzen das Mikrofon, damit du auf dem Bildschirm „Mein Spruch“ deinen eigenen kurzen Spruch aufnehmen und im Sprachchat mit Freunden reden kannst. Chat-Audio wird nicht gespeichert.",
        LAN: "Wir nutzen das lokale Netzwerk, um die Räume deiner Freunde im selben WLAN zu finden.",
        ATT: "Wir bitten um Erlaubnis, dir passendere Werbung zu zeigen. Auch ohne Erlaubnis bleibt das ganze Spiel offen.",
    },
    "es": {
        MIC: "Usamos el micrófono para grabar tu propia frase corta en la pantalla «Mi frase» y para hablar con tus amigos cuando te unes al chat de voz. El audio del chat no se guarda.",
        LAN: "Usamos la red local para encontrar las salas de tus amigos en la misma red Wi-Fi.",
        ATT: "Pedimos permiso para mostrarte anuncios más adecuados. Si no lo das, todo el juego sigue disponible.",
    },
    "pt": {
        MIC: "Usamos o microfone para gravar a sua própria fala curta na tela «Minha fala» e para conversar com amigos quando você entra no chat de voz. O áudio do chat não é armazenado.",
        LAN: "Usamos a rede local para encontrar as salas dos seus amigos no mesmo Wi-Fi.",
        ATT: "Pedimos permissão para mostrar anúncios mais adequados para você. Se não permitir, o jogo inteiro continua liberado.",
    },
}

EN_REF = "D0BCFE4518AEBDA2004A7AAE"   # Godot şablonundaki en.lproj/InfoPlist.strings dosya kimliği
TR_REF = "D0BCFE4518AEBDA2004AE7E7"   # tr için eklediğimiz kimlik (Godot'un ürettiği 004A0000.. ile çakışmaz)


def esc(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')


HAS_ATT = True   # main() Info.plist'e bakıp ayarlar: reklamsız derlemede ATT anahtarı yoksa çevirisi de yazılmaz


def write_strings(lproj: pathlib.Path, lang: str) -> None:
    lproj.mkdir(parents=True, exist_ok=True)
    lines = ["/* Localized versions of Info.plist keys */", ""]
    lines += ['%s = "%s";' % (k, esc(v)) for k, v in TEXTS[lang].items() if k != ATT or HAS_ATT]
    (lproj / "InfoPlist.strings").write_text("\n".join(lines) + "\n", encoding="utf-8")


def patch_pbxproj(pbx: pathlib.Path) -> None:
    s = pbx.read_text(encoding="utf-8")
    if TR_REF in s:
        return
    m = re.search(r"^(\s*)%s /\* en \*/ = \{[^\n]*\n" % EN_REF, s, re.M)
    if not m:
        sys.exit("pbxproj: en.lproj dosya kaydı bulunamadı (Godot şablonu değişmiş olabilir)")
    ind = m.group(1)
    fileref = ('%s%s /* tr */ = {isa = PBXFileReference; lastKnownFileType = text.plist.strings; name = tr; '
               'path = tr.lproj/InfoPlist.strings; sourceTree = "<group>"; };\n') % (ind, TR_REF)
    s = s[:m.end()] + fileref + s[m.end():]
    m = re.search(r"^(\s*)%s /\* en \*/,\n" % EN_REF, s, re.M)
    if not m:
        sys.exit("pbxproj: InfoPlist.strings dil grubunda en bulunamadı")
    s = s[:m.end()] + "%s%s /* tr */,\n" % (m.group(1), TR_REF) + s[m.end():]
    # knownRegions: tüm diller (Xcode uyarısız ve App Store dil listesi doğru)
    m = re.search(r"knownRegions = \((.*?)\);", s, re.S)
    if m:
        have = set(re.findall(r"[\w-]+", m.group(1)))
        ind2 = re.search(r"\n(\s*)\S", m.group(1))
        ind2 = ind2.group(1) if ind2 else "\t\t\t\t"
        add = "".join("%s%s,\n" % (ind2, l) for l in TEXTS if l not in have)
        body = m.group(1).rstrip() + "\n" + add + ind2[:-1]
        s = s[:m.start(1)] + body + s[m.end(1):]
    pbx.write_text(s, encoding="utf-8")


def main() -> None:
    out = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "build/ios")
    projs = list(out.glob("*.xcodeproj"))
    if len(projs) != 1:
        sys.exit("Xcode projesi bulunamadı: %s" % out)
    en_dirs = [p for p in out.rglob("en.lproj") if p.is_dir() and ".xcodeproj" not in str(p)]
    if len(en_dirs) != 1:
        sys.exit("en.lproj bulunamadı ya da birden fazla: %s" % en_dirs)
    res = en_dirs[0].parent
    global HAS_ATT
    plists = [p for p in out.rglob("*Info.plist") if ".xcodeproj" not in str(p)]
    HAS_ATT = any(ATT in p.read_text(encoding="utf-8", errors="ignore") for p in plists)
    print("ATT anahtarı Info.plist'te:", HAS_ATT)
    for lang in TEXTS:
        write_strings(res / ("%s.lproj" % lang), lang)
    patch_pbxproj(projs[0] / "project.pbxproj")
    missing = [l for l in TEXTS if not (res / ("%s.lproj" % l) / "InfoPlist.strings").is_file()]
    if missing:
        sys.exit("Eksik dil dosyası: %s" % missing)
    print("InfoPlist.strings: %d dil yazıldı (%s)" % (len(TEXTS), res))


if __name__ == "__main__":
    main()
