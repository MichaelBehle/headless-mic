#!/bin/zsh
# Builds and packs a release: Headless-Mic.dmg
#   zsh packaging/release.sh          for publishing
#   zsh packaging/release.sh --local  for testing on this Mac only
# Needs dmgbuild: pip install dmgbuild
set -eu
SRC=${0:A:h:h}; export BUILD_DIR=${BUILD_DIR:-$SRC/build}
if [[ ${1:-} != --local ]] && grep -q 'vendor = 0x1209, product = 0x0001' "$SRC/Sources/CLI/VirtualCamera.swift"; then
  print -u2 "Error: 1209:0001 is a test ID. Set your own USB product ID before publishing a prebuilt app."; exit 1
fi
zsh "$SRC/build.sh"
APP="$BUILD_DIR/Headless Mic.app"; DMG="$BUILD_DIR/Headless-Mic.dmg"
rm -f "$DMG"
${DMGBUILD:-dmgbuild} -s "$SRC/packaging/dmg.py" -D app="$APP" -D src="$SRC" "Headless Mic" "$DMG" >/dev/null
print "Built: $DMG"
[[ ${1:-} != --local ]] || exit 0
SHA=$(shasum -a 256 "$DMG" | cut -d' ' -f1)
sed -i '' "s/sha256 \".*\"/sha256 \"$SHA\"/; s/version \".*\"/version \"$(plutil -extract CFBundleShortVersionString raw "$SRC/Resources/Info.plist")\"/" "$SRC/Casks/headless-mic.rb"
print "Updated: Casks/headless-mic.rb"
