#!/bin/zsh
# Builds, signs and packs a release: Headless-Mic.dmg
#   SIGN_IDENTITY   Developer ID Application certificate (required)
#   NOTARY_PROFILE  notarytool keychain profile. Without it the disk image is for local testing only.
# Needs dmgbuild: pip install dmgbuild
set -eu
SRC=${0:A:h:h}; export BUILD_DIR=${BUILD_DIR:-$SRC/build}
: ${SIGN_IDENTITY:?set SIGN_IDENTITY to a Developer ID Application certificate}
if [[ -n ${NOTARY_PROFILE:-} ]] && grep -q 'vendor = 0x1209, product = 0x0001' "$SRC/Sources/CLI/VirtualCamera.swift"; then
  print -u2 "Error: 1209:0001 is a test ID. Set your own USB product ID before publishing a prebuilt app."; exit 1
fi
zsh "$SRC/build.sh"
APP="$BUILD_DIR/Headless Mic.app"; DMG="$BUILD_DIR/Headless-Mic.dmg"
if [[ -n ${NOTARY_PROFILE:-} ]]; then
  ditto -c -k --keepParent "$APP" "$BUILD_DIR/tmp/notarize.zip"
  xcrun notarytool submit "$BUILD_DIR/tmp/notarize.zip" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$APP"
fi
rm -f "$DMG"
${DMGBUILD:-dmgbuild} -s "$SRC/packaging/dmg.py" -D app="$APP" -D src="$SRC" "Headless Mic" "$DMG" >/dev/null
codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG"
if [[ -n ${NOTARY_PROFILE:-} ]]; then
  xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple "$DMG"
fi
SHA=$(shasum -a 256 "$DMG" | cut -d' ' -f1)
sed -i '' "s/sha256 \".*\"/sha256 \"$SHA\"/; s/version \".*\"/version \"$(plutil -extract CFBundleShortVersionString raw "$SRC/Resources/Info.plist")\"/" "$SRC/Casks/headless-mic.rb"
print "Built: $DMG"
print "Updated: Casks/headless-mic.rb"
