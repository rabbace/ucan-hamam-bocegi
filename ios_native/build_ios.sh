#!/usr/bin/env bash
# HamamIOS yerel köprüsünü iOS (arm64) için derler ve Godot'un okuyacağı xcframework'leri üretir.
# Yalnız macOS (Codemagic). Çıktı: ios_native/bin/*.xcframework + ios_native/hamam_ios.gdextension
# Android/masaüstü dışa aktarımı etkilenmesin diye .gdextension dosyası depoda değil, burada yazılır.
set -euo pipefail
cd "$(dirname "$0")"

GODOT_CPP_REF="${GODOT_CPP_REF:-godot-4.5-stable}"
if [ ! -d godot-cpp ]; then
  git clone --depth 1 --branch "$GODOT_CPP_REF" https://github.com/godotengine/godot-cpp.git godot-cpp
fi
# Godot bu klasörleri içe aktarmasın (godot-cpp/test içinde başka .gdextension var)
touch godot-cpp/.gdignore

JOBS=$(sysctl -n hw.ncpu)
rm -rf bin build
mkdir -p bin build
touch build/.gdignore

for TARGET in template_debug template_release; do
  scons platform=ios arch=arm64 target="$TARGET" ios_min_version=15.0 -j"$JOBS"
  xcodebuild -create-xcframework \
    -library "build/libhamamios.ios.$TARGET.a" \
    -output "bin/libhamamios.ios.$TARGET.xcframework"
  CPP_LIB=$(ls godot-cpp/bin/libgodot-cpp.ios.$TARGET.arm64*.a | head -1)
  xcodebuild -create-xcframework \
    -library "$CPP_LIB" \
    -output "bin/libgodot-cpp.ios.$TARGET.xcframework"
done

cat > hamam_ios.gdextension <<'GDX'
[configuration]

entry_symbol = "hamam_ios_init"
compatibility_minimum = "4.5"
reloadable = false

[libraries]

ios.debug = "res://ios_native/bin/libhamamios.ios.template_debug.xcframework"
ios.release = "res://ios_native/bin/libhamamios.ios.template_release.xcframework"

[dependencies]

ios.debug = {
    "res://ios_native/bin/libgodot-cpp.ios.template_debug.xcframework": ""
}
ios.release = {
    "res://ios_native/bin/libgodot-cpp.ios.template_release.xcframework": ""
}
GDX
echo "HamamIOS hazir:"
ls -la bin
