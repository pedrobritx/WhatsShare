#!/bin/bash
# Personal development DMG. This is NOT a public, notarized distribution.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
bash "$root/scripts/package-local.sh"
app="$root/build/Release/Build/Products/Release/WhatsShare.app"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")
case "$version" in ''|*[!0-9.]*) echo "Invalid version" >&2; exit 1;; esac
packages="$root/build/packages"
name="WhatsShare-$version-local-universal.dmg"
stage="$(mktemp -d "$packages/.dmg-stage.XXXXXX")"
trap 'rm -rf -- "$stage"' EXIT
/usr/bin/ditto "$app" "$stage/WhatsShare.app"
/bin/ln -s /Applications "$stage/Applications"
/usr/bin/hdiutil create -volname "WhatsShare" -srcfolder "$stage" -format UDZO -ov "$packages/$name"
/usr/bin/hdiutil verify "$packages/$name"
(cd "$packages" && /usr/bin/shasum -a 256 "$name") > "$packages/$name.sha256"
echo "Local DMG: $packages/$name"
echo "Development-signed only. Not notarized; do not publish as a public installer."
