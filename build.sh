#!/bin/zsh
# CorelTeker'i derler ve CorelTeker.app paketini üretir.
#
# Ortam değişkenleri (hepsi isteğe bağlı):
#   BUNDLE_ID      uygulama kimliği            (varsayılan: dev.corelteker.app)
#   VERSION        sürüm numarası              (varsayılan: 1.0)
#   OUT_DIR        .app'in yazılacağı klasör   (varsayılan: ~/Applications)
#   UNIVERSAL=1    hem Apple Silicon hem Intel için derle
#   SIGN_IDENTITY  imza kimliği                (varsayılan: varsa "Apple Development", yoksa ad-hoc)
set -e
cd "$(dirname "$0")"

BUNDLE_ID="${BUNDLE_ID:-dev.corelteker.app}"
VERSION="${VERSION:-1.0}"
OUT_DIR="${OUT_DIR:-$HOME/Applications}"
APP="$OUT_DIR/CorelTeker.app"

mkdir -p build
if [[ "$UNIVERSAL" == "1" ]]; then
  swiftc -O -target arm64-apple-macos12  Sources/main.swift -o build/CorelTeker-arm64
  swiftc -O -target x86_64-apple-macos12 Sources/main.swift -o build/CorelTeker-x86_64
  lipo -create build/CorelTeker-arm64 build/CorelTeker-x86_64 -output build/CorelTeker
else
  swiftc -O Sources/main.swift -o build/CorelTeker
fi

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp build/CorelTeker "$APP/Contents/MacOS/CorelTeker"
cp icon/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
  <key>CFBundleName</key><string>CorelTeker</string>
  <key>CFBundleExecutable</key><string>CorelTeker</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSUIElement</key><true/>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
</dict></plist>
PLIST

# Sabit bir imza kimliği varsa onunla imzala (Erişilebilirlik izni güncellemelerde korunur);
# yoksa ad-hoc imza kullan.
ID="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning 2>/dev/null | awk -F\" '/Apple Development/{print $2; exit}')}"
codesign --force --deep -s "${ID:--}" "$APP"
echo "Hazır: $APP (kimlik: ${ID:-ad-hoc})"
