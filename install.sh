#!/bin/bash
set -e
cd "$(dirname "$0")"
echo "Building notchlet, this can take a minute..."
xcodebuild -project notchlet.xcodeproj -scheme notchlet -configuration Release -derivedDataPath /tmp/notchlet -quiet build
killall notchlet 2>/dev/null || true
sleep 1
rm -rf /Applications/notchlet.app
ditto /tmp/notchlet/Build/Products/Release/notchlet.app /Applications/notchlet.app
open /Applications/notchlet.app
echo "Done. notchlet is in your Applications folder."
