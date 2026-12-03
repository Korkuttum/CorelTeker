#!/bin/zsh
# CorelTeker'i tamamen kaldırır: uygulama, otomatik başlatma ve Erişilebilirlik izni.
LABEL="${BUNDLE_ID:-dev.corelteker.app}"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
pkill -x CorelTeker
rm -rf "$HOME/Applications/CorelTeker.app"
tccutil reset Accessibility "$LABEL" >/dev/null 2>&1
echo "CorelTeker kaldırıldı."
