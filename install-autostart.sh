#!/bin/zsh
# CorelTeker'i oturum açılışında otomatik başlatır.
# Önce uygulamanın ~/Applications/CorelTeker.app olarak kurulu olması gerekir.
LABEL="${BUNDLE_ID:-dev.corelteker.app}"
P="$HOME/Library/LaunchAgents/$LABEL.plist"
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$P" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>/usr/bin/open</string><string>-g</string><string>$HOME/Applications/CorelTeker.app</string></array>
  <key>RunAtLoad</key><true/>
</dict></plist>
PLIST
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null
launchctl bootstrap "gui/$(id -u)" "$P" && echo "Otomatik başlatma kuruldu: $P"
