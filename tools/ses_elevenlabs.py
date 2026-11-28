"""ElevenLabs replik seslerini oyuna hazırlar: temiz + bip'li Ogg ve data/VoiceLines.gd.

Akış (tools/elevenlabs_replikler.py listesindeki her replik için):
  1. Küfür (BIP_PATTERNS) içeren replikte harf zamanı gerekir: ses_kaynak/hizalama/<ad>.json yoksa
     replik ElevenLabs "with-timestamps" ile yeniden seslendirilir (mp3 + json birlikte yazılır,
     böylece temiz ve bip'li sürüm aynı kayıttan çıkar). Anahtar: ELEVENLABS_API_KEY ortam değişkeni.
  2. mp3 -> seviye eşitleme (loudnorm -16 LUFS, tepe -1 dB) -> 44.1 kHz mono Ogg Vorbis.
  3. Küfürlü replikte <ad>_bip.ogg: küfür kelimesinin süresince konuşma susar, yerine kısık
     (konuşmadan ~5 dB alçak) 1 kHz bip çalar; bip kelime uzunluğundadır.
  4. data/VoiceLines.gd yeniden yazılır (repliğin metni, ses yolu, bip eşlemesi, sansür kalıpları).

Hedefler: <böcek>__<klip> -> assets/sounds/chars/<oyun_id>/<klip>.ogg
          ortak havuz (kufur_N, gahpe, sevinc_N, makara_N) -> assets/sounds/ortak/<ad>.ogg
          teyze_ayyy -> assets/sounds/teyze_ayyy.ogg; diğer olay sesleri şimdilik oyuna girmez.
Kullanım: set ELEVENLABS_API_KEY=sk_... ; python tools/ses_elevenlabs.py
Sonra Godot'yu bir kez açıp (ya da --headless --import) yeni .ogg dosyalarını içe aktar.
"""
import base64
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import elevenlabs_replikler as R  # noqa: E402

SRC = ROOT / "ses_kaynak"
ALIGN_DIR = SRC / "hizalama"
SOUNDS = ROOT / "assets" / "sounds"
OUT_GD = ROOT / "data" / "VoiceLines.gd"

# Bip'lenen (Argo modu kapalıyken susturulan) kelimeler. Kelime başından eşleşir, sonuna ek gelebilir.
# Hafif argo (lan, ulan, şerefsiz, dangalak, hıyar, eşşek...) bip'lenmez.
BIP_PATTERNS = [
    r"[aA]mına", r"[aA]mk", r"[aA]mı", r"[aA]m", r"[aA]mcık\w*", r"[kK]oyim", r"[kK]oyayım", r"[kK]oduğumun",
    r"[sS]ik\w*", r"[hH]assiktir", r"[aA]nanı", r"[aA]vradını", r"[oO]rospu\w*", r"[iİ]bne\w*",
    r"[pP]ezevenk\w*", r"[yY]avşak\w*", r"[gG]öt\w*", r"[gG]ahpe\w*", r"[kK]ahpe\w*", r"[pP]iç\w*", r"[oO]ç",
]
# Büyük/küçük harf duyarsız arama KULLANILMAZ: Türkçede "sık" ile "sik" karışır; ilk harf iki biçimiyle yazılır.
_BIP_RX = re.compile(r"(?<!\w)(?:" + "|".join(BIP_PATTERNS) + r")(?!\w)")

# Böcek önekinden oyundaki karakter kimliğine
CHAR_MAP = {
    "diva": "diva", "klasik": "klasik", "duktur": "duktur", "halay": "halaybasi", "plaza": "plaza",
    "sanayi": "usta", "emlakci": "emlakci", "siber": "siber", "yurt": "yurt", "kahvehane": "dayi",
    "taraftar": "taraftar", "saftirik": "saftirik", "deli": "deli",
}
# Klip adı oyunda farklıysa
CLIP_MAP = {"durt": "durtme"}
SHARED_RX = re.compile(r"^(kufur_\d+|gahpe|sevinc_\d+|makara_\d+)$")
ROOT_SOUNDS = {"teyze_ayyy"}

BIP_FREQ = 1000.0
BIP_AMP = 0.12          # tepe genlik; konuşma -16 LUFS'ta, bip ortalaması ~5 dB alçak
                        # (ffmpeg sine kaynağı 1/8 genlikte üretir, bu yüzden x8 uygulanır)
BIP_PAD_BEFORE = 0.04   # kelime öncesi pay (sn)
BIP_PAD_AFTER = 0.06
MODEL_ID = "eleven_multilingual_v2"


def bip_spans_chars(text: str) -> list[tuple[int, int]]:
    return [(m.start(), m.end()) for m in _BIP_RX.finditer(text)]


def target_for(name: str) -> tuple[Path, str, str] | None:
    """(çıkış dosyası, res:// yol, karakter kimliği ya da '') döner; oyuna girmeyecekse None."""
    if "__" in name:
        pre, clip = name.split("__", 1)
        cid = CHAR_MAP[pre]
        clip = CLIP_MAP.get(clip, clip)
        rel = f"chars/{cid}/{clip}.ogg"
        return SOUNDS / rel, "res://assets/sounds/" + rel, cid
    if SHARED_RX.match(name):
        rel = f"ortak/{name}.ogg"
        return SOUNDS / rel, "res://assets/sounds/" + rel, ""
    if name in ROOT_SOUNDS:
        return SOUNDS / f"{name}.ogg", f"res://assets/sounds/{name}.ogg", ""
    return None


def tts_with_timestamps(name: str, profil: str, text: str, key: str) -> None:
    import requests
    p = R.PROFILLER[profil]
    url = f"https://api.elevenlabs.io/v1/text-to-speech/{p['id']}/with-timestamps"
    body = {
        "text": text, "model_id": MODEL_ID,
        "voice_settings": {"stability": p["stability"], "similarity_boost": 0.75,
                           "style": p["style"], "use_speaker_boost": True},
    }
    for attempt in range(4):
        r = requests.post(url, json=body, headers={"xi-api-key": key}, timeout=60)
        if r.status_code == 200:
            break
        if r.status_code == 429:
            time.sleep(3 + attempt * 3)
            continue
        raise RuntimeError(f"{name}: {r.status_code} {r.text[:300]}")
    else:
        raise RuntimeError(f"{name}: hız sınırı aşılamadı")
    j = r.json()
    (SRC / f"{name}.mp3").write_bytes(base64.b64decode(j["audio_base64"]))
    ALIGN_DIR.mkdir(parents=True, exist_ok=True)
    (ALIGN_DIR / f"{name}.json").write_text(
        json.dumps({"text": text, "alignment": j["alignment"]}, ensure_ascii=False), encoding="utf-8")


def time_spans(name: str, text: str) -> list[tuple[float, float]]:
    a = json.loads((ALIGN_DIR / f"{name}.json").read_text(encoding="utf-8"))
    if a.get("text") != text:
        raise RuntimeError(f"{name}: hizalama metni güncel değil, json'u sil")
    al = a["alignment"]
    starts, ends = al["character_start_times_seconds"], al["character_end_times_seconds"]
    if len(al["characters"]) != len(text):
        raise RuntimeError(f"{name}: hizalama harf sayısı metinle uyuşmuyor")
    out = []
    for c0, c1 in bip_spans_chars(text):
        out.append((max(0.0, starts[c0] - BIP_PAD_BEFORE), ends[c1 - 1] + BIP_PAD_AFTER))
    # Çakışan / bitişik aralıkları birleştir
    out.sort()
    merged: list[tuple[float, float]] = []
    for s, e in out:
        if merged and s <= merged[-1][1] + 0.05:
            merged[-1] = (merged[-1][0], max(merged[-1][1], e))
        else:
            merged.append((s, e))
    return merged


def ffmpeg(*args: str) -> None:
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", *args], check=True)


OGG = ["-c:a", "libvorbis", "-q:a", "5", "-ac", "1", "-ar", "44100"]


def encode(src_mp3: Path, dst: Path, spans: list[tuple[float, float]]) -> Path | None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as td:
        norm = Path(td) / "norm.wav"
        ffmpeg("-i", str(src_mp3), "-af", "loudnorm=I=-16:TP=-1:LRA=11", "-ac", "1", "-ar", "44100", str(norm))
        ffmpeg("-i", str(norm), *OGG, str(dst))
        if not spans:
            return None
        cond = "+".join(f"between(t,{s:.3f},{e:.3f})" for s, e in spans)
        graph = (
            f"[0:a]volume=0:enable='{cond}'[v];"
            f"sine=f={BIP_FREQ}:sample_rate=44100,volume={BIP_AMP * 8.0:.3f},volume=0:enable='not({cond})'[s];"
            "[v][s]amix=inputs=2:duration=first:normalize=0[o]"
        )
        bip = dst.with_name(dst.stem + "_bip.ogg")
        ffmpeg("-i", str(norm), "-filter_complex", graph, "-map", "[o]", *OGG, str(bip))
        return bip


def gd_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def write_gd(clips: dict, shared: dict, bip: dict) -> None:
    L = ["class_name VoiceLines", "extends RefCounted", "",
         "## OTOMATİK ÜRETİLDİ: tools/ses_elevenlabs.py. Elle düzenleme; replikleri",
         "## tools/elevenlabs_replikler.py içinde değiştirip aracı yeniden çalıştır.", "",
         "## Karakter klipleri: oyun_id -> {klip: söylenen metin}. Ses: res://assets/sounds/chars/<id>/<klip>.ogg",
         "const CLIPS: Dictionary = {"]
    for cid in sorted(clips):
        L.append(f"\t{gd_str(cid)}: {{")
        for clip in sorted(clips[cid], key=_natural_key):
            L.append(f"\t\t{gd_str(clip)}: {gd_str(clips[cid][clip])},")
        L.append("\t},")
    L.append("}")
    L += ["", "## Ortak havuz (erkek sesi): ad -> {text, sound}", "const SHARED: Dictionary = {"]
    for name in sorted(shared, key=_natural_key):
        t, p = shared[name]
        L.append(f"\t{gd_str(name)}: {{\"text\": {gd_str(t)}, \"sound\": {gd_str(p)}}},")
    L.append("}")
    L += ["", "## Argo modu kapalıyken çalınacak bip'li sürüm: temiz yol -> bip'li yol",
          "const BIP: Dictionary = {"]
    for k in sorted(bip):
        L.append(f"\t{gd_str(k)}: {gd_str(bip[k])},")
    L.append("}")
    L += ["", "## Bip'lenen kelime kalıpları (yazıda yıldızlanır). Kelime başından eşleşir.",
          "const CENSOR_PATTERNS: Array[String] = ["]
    for p in BIP_PATTERNS:
        L.append(f"\t{gd_str(p.replace(chr(92) + 'w', chr(92) + 'p{L}'))},")
    L.append("]")
    OUT_GD.write_text("\n".join(L) + "\n", encoding="utf-8")


def _natural_key(s: str):
    return [int(t) if t.isdigit() else t for t in re.split(r"(\d+)", s)]


def main() -> None:
    key = os.environ.get("ELEVENLABS_API_KEY", "")
    clips: dict[str, dict[str, str]] = {}
    shared: dict[str, tuple[str, str]] = {}
    bip: dict[str, str] = {}
    n_tts = n_bip = 0
    for name, profil, text in R.REPLIKLER:
        tgt = target_for(name)
        if tgt is None:
            continue
        dst, res, cid = tgt
        spans: list[tuple[float, float]] = []
        if bip_spans_chars(text):
            if not (ALIGN_DIR / f"{name}.json").exists():
                if not key:
                    sys.exit("ELEVENLABS_API_KEY yok; küfürlü replik için harf zamanı gerekiyor: " + name)
                tts_with_timestamps(name, profil, text, key)
                n_tts += 1
                time.sleep(0.3)
            spans = time_spans(name, text)
        mp3 = SRC / f"{name}.mp3"
        if not mp3.exists():
            sys.exit(f"Eksik ses: {mp3}")
        b = encode(mp3, dst, spans)
        if b is not None:
            bip[res] = res.replace(".ogg", "_bip.ogg")
            n_bip += 1
        if cid:
            clips.setdefault(cid, {})[dst.stem] = text
        elif SHARED_RX.match(name):
            shared[name] = (text, res)
        print(f"OK {name} -> {res}" + (f"  (bip x{len(spans)})" if spans else ""))
    write_gd(clips, shared, bip)
    print(f"BITTI: yeniden seslendirilen {n_tts}, bip'li {n_bip}, {OUT_GD.relative_to(ROOT)} yazıldı")


if __name__ == "__main__":
    main()
