#!/bin/zsh
# Builds headless-mic on this Mac, fetches the pinned MacUSBIP release and starts both as a login service.
# No administrator password, no driver, no kernel extension. Set HEADLESS_MIC_DIR to install somewhere else.
set -eu
LABEL=io.github.michaelbehle.headless-mic
DIR=${HEADLESS_MIC_DIR:-$HOME/Library/Application Support/headless-mic}
PLIST=$HOME/Library/LaunchAgents/$LABEL.plist
LOG=$HOME/Library/Logs/headless-mic.log
SRC=${0:A:h}
VERSION=0.1.58
URL=https://github.com/tarekwasfy01/MacUSBIP/releases/download/v$VERSION/MacUSBIP-$VERSION-app.zip
SHA=20f7db26328f14b6a7015dba9518f9d01e635b1c56d8a33990a17f543e3bc941
fail() { print -u2 "Error: $1"; exit 1 }

(( EUID )) || fail "please run this without sudo"
autoload -Uz is-at-least
is-at-least 14.2 "$(sw_vers -productVersion)" || fail "macOS 14.2 or newer is required"
xcrun --find swiftc >/dev/null 2>&1 || fail "Apple's command line tools are missing. Run: xcode-select --install"

TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
print "1/4 Building headless-mic"
xcrun swiftc -O -module-cache-path "$TMP/cache" "$SRC"/Sources/*.swift -o "$TMP/headless-mic"
codesign -f -s - -i $LABEL -o runtime "$TMP/headless-mic" 2>/dev/null

print "2/4 Downloading and checking MacUSBIP $VERSION"
curl -fsSL "$URL" -o "$TMP/macusbip.zip"
[[ $(shasum -a 256 "$TMP/macusbip.zip" | cut -d' ' -f1) == $SHA ]] || fail "MacUSBIP checksum does not match"
ditto -x -k "$TMP/macusbip.zip" "$TMP/unpacked"
APP="$TMP/unpacked/USBIP Client.app"
[[ -d $APP ]] || fail "unexpected MacUSBIP archive"
codesign --verify --deep --strict -R '=anchor apple generic and certificate leaf[subject.OU] = "9NND3237CS"' "$APP" || fail "MacUSBIP signature is not valid"

print "3/4 Installing to $DIR"
launchctl bootout gui/$UID/$LABEL 2>/dev/null || true
for i in {1..20}; do launchctl print gui/$UID/$LABEL >/dev/null 2>&1 || break; sleep 0.5; done
mkdir -p "$DIR" "${PLIST:h}" "${LOG:h}"
rm -rf "$DIR/USBIP Client.app"
ditto "$APP" "$DIR/USBIP Client.app"
cp "$TMP/headless-mic" "$DIR/headless-mic.new" && mv -f "$DIR/headless-mic.new" "$DIR/headless-mic"

rm -f "$PLIST"
plutil -create xml1 "$PLIST"
plutil -insert Label -string $LABEL "$PLIST"
plutil -insert ProgramArguments -array "$PLIST"
# The loop waits for the disk in case the folder is on an external drive.
for a in /bin/sh -c 'until [ -x "$0" ]; do sleep 2; done; exec "$0" "$@"' "$DIR/headless-mic" --client "$DIR/USBIP Client.app"; do
  plutil -insert ProgramArguments -string "$a" -append "$PLIST"
done
plutil -insert RunAtLoad -bool true "$PLIST"
plutil -insert KeepAlive -bool true "$PLIST"
plutil -insert ThrottleInterval -integer 10 "$PLIST"
plutil -insert ProcessType -string Interactive "$PLIST"
plutil -insert StandardOutPath -string "$LOG" "$PLIST"
plutil -insert StandardErrorPath -string "$LOG" "$PLIST"
launchctl bootstrap gui/$UID "$PLIST"

print "4/4 Starting the service"
wired() { ioreg -p IOUSB -w0 | grep -qi iphone }
ready() { ioreg -p IOUSB -w0 | grep -q "Virtual Camera" && "$DIR/headless-mic" --list | grep -q "headless-mic (silent)" }
for i in {1..30}; do ready && break; sleep 1; done
ready || fail "the service did not start, see $LOG"
if wired; then
  print "The service is running. Now unplug the iPhone, lock it and leave it near the Mac."
  exit 0
fi
print "The service is running. Waiting up to 60 seconds for the iPhone."
for i in {1..60}; do
  if "$DIR/headless-mic" --has-phone; then print "Done. The iPhone is available as a wireless microphone."; exit 0; fi
  sleep 1
done
print "The iPhone has not appeared yet. Lock it, keep it near the Mac and read the troubleshooting section in README.md."
