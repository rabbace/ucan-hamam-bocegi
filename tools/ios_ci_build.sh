#!/usr/bin/env bash
# Codemagic (macOS) iOS derleme hattı: Godot + şablonlar -> HamamIOS yerel köprüsü -> Xcode projesi.
# İmza ve .ipa üretimi codemagic.yaml'daki sonraki adımlarda (xcode-project build-ipa).
# Ortam: GODOT_VERSION (4.7.2), BUILD_NUMBER_OVERRIDE (App Store derleme numarası), TEST_ADS (1 = Google test reklamları).
set -euo pipefail
cd "$(dirname "$0")/.."

GODOT_VERSION="${GODOT_VERSION:-4.7.2}"
REL="${GODOT_VERSION}-stable"
TPL_DIR="$HOME/Library/Application Support/Godot/export_templates/${GODOT_VERSION}.stable"
BASE="https://github.com/godotengine/godot-builds/releases/download/${REL}"
WORK="$HOME/godot_ci"
mkdir -p "$WORK"

# 1) Godot editörü
if [ ! -x "$WORK/Godot.app/Contents/MacOS/Godot" ]; then
  curl -fL --retry 3 -o "$WORK/godot.zip" "$BASE/Godot_v${REL}_macos.universal.zip"
  unzip -q -o "$WORK/godot.zip" -d "$WORK"
fi
GODOT="$WORK/Godot.app/Contents/MacOS/Godot"

# 2) Dışa aktarma şablonları (yalnız iOS şablonu çıkarılır)
if [ ! -f "$TPL_DIR/ios.zip" ]; then
  curl -fL --retry 3 -o "$WORK/templates.tpz" "$BASE/Godot_v${REL}_export_templates.tpz"
  mkdir -p "$TPL_DIR"
  unzip -q -o -j "$WORK/templates.tpz" "templates/ios.zip" "templates/version.txt" -d "$TPL_DIR"
fi

# 3) HamamIOS (StoreKit, paylaş, ATT, ses oturumu)
python3 -m pip install --quiet scons
bash ios_native/build_ios.sh

# 4) Ön ayar: derleme numarası ve TestFlight test reklamları
python3 - <<'PY'
import os, re
p = "export_presets.cfg"
s = open(p, encoding="utf-8").read()
start = s.index('platform="iOS"')
head, ios = s[:start], s[start:]
bn = os.environ.get("BUILD_NUMBER_OVERRIDE", "").strip()
if bn:
    ios = re.sub(r'application/version="[^"]*"', 'application/version="%s"' % bn, ios, count=1)
if os.environ.get("TEST_ADS", "") == "1":
    ios = re.sub(r'custom_features="[^"]*"', 'custom_features="ios_test_ads"', ios, count=1)
open(p, "w", encoding="utf-8").write(head + ios)
print("iOS on ayari: build", bn or "(degismedi)", "test reklam" if os.environ.get("TEST_ADS") == "1" else "")
PY

# 5) İçe aktarma (yeni .gdextension ve sınıf önbelleği), sonra Xcode projesi
"$GODOT" --headless --path . --import || true
"$GODOT" --headless --path . --import
mkdir -p build/ios
"$GODOT" --headless --path . --export-release "iOS" build/ios/UcanHamamBocegi.ipa 2>&1 | tee build/ios/godot_export.log
ls build/ios
test -d build/ios/UcanHamamBocegi.xcodeproj
# HamamIOS projeye girmiş olmalı (yoksa satın alma/paylaş iOS'ta çalışmaz)
grep -q "libhamamios" build/ios/UcanHamamBocegi.xcodeproj/project.pbxproj || { echo "HamamIOS Xcode projesinde yok" >&2; exit 1; }
# 6) İzin metinleri 13 dilde + Türkçe dil dosyası (Godot en.lproj'a Türkçe yazar, tr.lproj üretmez)
python3 tools/ios_infoplist_strings.py build/ios
echo "Xcode projesi hazır."
