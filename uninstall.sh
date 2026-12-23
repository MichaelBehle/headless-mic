#!/bin/zsh
# Stops headless-mic and removes everything install.sh created.
set -eu
LABEL=io.github.michaelbehle.headless-mic
DIR=${HEADLESS_MIC_DIR:-$HOME/Library/Application Support/headless-mic}
launchctl bootout gui/$UID/$LABEL 2>/dev/null || true
for i in {1..20}; do launchctl print gui/$UID/$LABEL >/dev/null 2>&1 || break; sleep 0.5; done
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist" "$HOME/Library/Logs/headless-mic.log" "$DIR/headless-mic"
rm -rf "$DIR/USBIP Client.app"
rmdir "$DIR" 2>/dev/null || true
print "headless-mic has been removed."
