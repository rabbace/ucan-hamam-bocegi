"""ikon_kaynak/ikon_chatgpt_1254.png'den uygulama ikonlarini uretir.
Cikti: assets/icon/icon_192.png, adaptive_bg_432.png, adaptive_fg_432.png (seffaf),
assets/sprites/app_icon.png (1024, opak RGB: iOS ve Windows), play_teslim/ikon_512.png.
monochrome_432.png ve splash.png degismez (IconMaker ciktilari).
Kullanim: python tools/ikon_uret.py"""
import os
from PIL import Image, ImageFilter, ImageDraw

KOK = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KAYNAK = os.path.join(KOK, "ikon_kaynak", "ikon_chatgpt_1254.png")
# Adaptive ikonda 108 dp'nin ortadaki 72 dp'si gorunur (432'de 288 px).
# Gorunen alanda resmin %88'i kalsin: antenler ve terlik maskeyle fazla kesilmesin.
GORUNEN_ORAN = 0.88


def kaydet(im, yol):
    os.makedirs(os.path.dirname(yol), exist_ok=True)
    im.save(yol, optimize=True)
    print("ok", os.path.relpath(yol, KOK), im.size, im.mode)


def adaptive_bg(src):
    n = 432
    sanat = round(288 / GORUNEN_ORAN)
    # Kenarlar: resmin kendisi buyutulup bulaniklastirilir, renk gecisi dikis vermez.
    taban = src.resize((n, n), Image.LANCZOS).filter(ImageFilter.GaussianBlur(24))
    on = src.resize((sanat, sanat), Image.LANCZOS)
    maske = Image.new("L", (sanat, sanat), 0)
    pay = 14
    ImageDraw.Draw(maske).rectangle([pay, pay, sanat - pay, sanat - pay], fill=255)
    maske = maske.filter(ImageFilter.GaussianBlur(pay / 2))
    ofs = (n - sanat) // 2
    taban.paste(on, (ofs, ofs), maske)
    return taban


def main():
    src = Image.open(KAYNAK).convert("RGB")
    kaydet(src.resize((192, 192), Image.LANCZOS), os.path.join(KOK, "assets/icon/icon_192.png"))
    kaydet(adaptive_bg(src), os.path.join(KOK, "assets/icon/adaptive_bg_432.png"))
    kaydet(Image.new("RGBA", (432, 432), (0, 0, 0, 0)), os.path.join(KOK, "assets/icon/adaptive_fg_432.png"))
    kaydet(src.resize((1024, 1024), Image.LANCZOS), os.path.join(KOK, "assets/sprites/app_icon.png"))
    kaydet(src.resize((512, 512), Image.LANCZOS), os.path.join(KOK, "play_teslim/ikon_512.png"))


if __name__ == "__main__":
    main()
