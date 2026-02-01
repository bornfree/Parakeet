#!/bin/bash
set -e

APP_NAME="Parakeet"
APP_DIR="/Applications/${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"

echo "Building Parakeet (release)..."
swift build -c release

echo "Creating app bundle at ${APP_DIR}..."
mkdir -p "${MACOS_DIR}"

cp .build/release/Parakeet "${MACOS_DIR}/Parakeet"

cat > "${CONTENTS_DIR}/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>Parakeet</string>
    <key>CFBundleIdentifier</key>
    <string>com.parakeet.app</string>
    <key>CFBundleName</key>
    <string>Parakeet</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSMicrophoneUsageDescription</key>
    <string>Parakeet needs microphone access to record audio for transcription.</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
</dict>
</plist>
EOF

echo "Done! Parakeet.app installed to /Applications"
echo ""
echo "To launch:  open /Applications/Parakeet.app"
echo "To auto-start at login: System Settings → General → Login Items → add Parakeet"
