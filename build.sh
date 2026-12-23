#!/bin/zsh
# Builds "Headless Mic.app" from source. Needs only Apple's command line tools.
#   zsh build.sh            build into ./build
#   zsh build.sh --install  build, copy to /Applications and turn it on
# SIGN_IDENTITY signs with a Developer ID certificate, otherwise the app is signed for this Mac only.
# APPS_DIR installs into a different folder.
set -eu
SRC=${0:A:h}; OUT=${BUILD_DIR:-$SRC/build}; APP="$OUT/Headless Mic.app"
APPS=${APPS_DIR:-/Applications}; SIGN=${SIGN_IDENTITY:--}
VERSION=0.1.58
URL=https://github.com/tarekwasfy01/MacUSBIP/releases/download/v$VERSION/MacUSBIP-$VERSION-app.zip
SHA=20f7db26328f14b6a7015dba9518f9d01e635b1c56d8a33990a17f543e3bc941
fail() { print -u2 "Error: $1"; exit 1 }

(( EUID )) || fail "please run this without sudo"
xcrun --find swiftc >/dev/null 2>&1 || fail "Apple's command line tools are missing. Run: xcode-select --install"
mkdir -p "$OUT/tmp"

print "1/3 Compiling"
jobs=()
rm -rf "$APP"; mkdir -p "$APP/Contents/"{MacOS,Helpers,Resources,Library/LaunchAgents}
# Both programs for both architectures, compiled at the same time.
for arch in arm64 x86_64; do
  flags=(-O -swift-version 5 -target $arch-apple-macos14.2 -module-cache-path "$OUT/tmp/cache")
  xcrun swiftc $flags "$SRC"/Sources/{Core,CLI}/*.swift -o "$OUT/tmp/cli-$arch" & jobs+=($!)
  xcrun swiftc $flags -parse-as-library "$SRC"/Sources/{Core,App}/*.swift -o "$OUT/tmp/app-$arch" & jobs+=($!)
done
for job in $jobs; do wait $job || fail "compiling failed"; done
lipo -create "$OUT"/tmp/cli-{arm64,x86_64} -output "$APP/Contents/MacOS/headless-mic"
lipo -create "$OUT"/tmp/app-{arm64,x86_64} -output "$APP/Contents/MacOS/Headless Mic"
cp "$SRC/Resources/Info.plist" "$APP/Contents/"
cp "$SRC/Resources/agent.plist" "$APP/Contents/Library/LaunchAgents/io.github.michaelbehle.headless-mic.agent.plist"
cp -R "$SRC"/Resources/{en.lproj,de.lproj,AppIcon.icns,Assets.car,Licenses.txt} "$APP/Contents/Resources/"

print "2/3 Adding MacUSBIP $VERSION"
ZIP="$OUT/tmp/MacUSBIP-$VERSION.zip"
[[ -f $ZIP ]] || { curl -fsSL "$URL" -o "$ZIP.part" && mv "$ZIP.part" "$ZIP" }
[[ $(shasum -a 256 "$ZIP" | cut -d' ' -f1) == $SHA ]] || { rm -f "$ZIP"; fail "MacUSBIP checksum does not match" }
ditto -x -k "$ZIP" "$APP/Contents/Helpers"
codesign --verify --deep --strict -R '=anchor apple generic and certificate leaf[subject.OU] = "9NND3237CS"' \
  "$APP/Contents/Helpers/USBIP Client.app" || fail "MacUSBIP signature is not valid"

print "3/3 Signing"
xattr -cr "$APP"
flags=(--force --options runtime); [[ $SIGN == - ]] || flags+=(--timestamp)
codesign $flags --sign "$SIGN" --identifier io.github.michaelbehle.headless-mic.agent "$APP/Contents/MacOS/headless-mic"
codesign $flags --sign "$SIGN" "$APP"
codesign --verify --deep --strict "$APP"
print "Built: $APP"

[[ ${1:-} == --install ]] || exit 0
[[ ! -x "$APPS/Headless Mic.app/Contents/MacOS/headless-mic" ]] || "$APPS/Headless Mic.app/Contents/MacOS/headless-mic" off >/dev/null || true
rm -rf "$APPS/Headless Mic.app"; ditto "$APP" "$APPS/Headless Mic.app"
"$APPS/Headless Mic.app/Contents/MacOS/headless-mic" on
