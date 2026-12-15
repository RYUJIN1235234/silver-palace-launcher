#!/bin/bash
# Packages build/Silver Palace Launcher.app for release:
#   build/SilverPalaceLauncher.dmg  install image (the app + a link to Applications)
#   build/SilverPalaceLauncher.zip  what the in-app updater downloads (silverctl.sh self-update);
#                                   "Silver Palace Launcher.app" must be at the top of the zip
# Usage: ./build-app.sh && ./make-dmg.sh
set -euo pipefail
cd "$(dirname "$0")"
APP="build/Silver Palace Launcher.app"
DMG="build/SilverPalaceLauncher.dmg"
ZIP="build/SilverPalaceLauncher.zip"
[ -d "$APP" ] || { echo "Build the app first: ./build-app.sh" >&2; exit 1; }

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE" "$STAGE.dmg"' EXIT
ditto --norsrc --noextattr "$APP" "$STAGE/Silver Palace Launcher.app"
ln -s /Applications "$STAGE/Applications"
rm -f "$DMG"
hdiutil create -volname "Silver Palace Launcher" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG" >/dev/null
# On macOS 27 hdiutil create can write a launcher DMG that hdiutil itself rejects ("image not recognized",
# "chunk 1 data starts beyond end of data fork"; seen with v0.3.30 and v0.3.31), and older macOS may not open it.
# Re-encoding the same image with diskutil gives one that both tools read.
if ! hdiutil verify -quiet "$DMG" 2>/dev/null; then
  echo "hdiutil cannot read $DMG: re-encoding it with diskutil"
  fixed="$STAGE.dmg"
  rm -f "$fixed"
  diskutil image create from --format UDZO "$DMG" "$fixed" >/dev/null
  mv -f "$fixed" "$DMG"
  hdiutil verify -quiet "$DMG" 2>/dev/null || { echo "$DMG still fails hdiutil verify: not usable" >&2; exit 1; }
fi
echo "Created $DMG (hdiutil verify ok)"

rm -f "$ZIP"
ditto -c -k --norsrc --noextattr --keepParent "$APP" "$ZIP"
echo "Created $ZIP"
