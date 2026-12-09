#!/bin/bash
# Personal development package only; never uploads or publishes anything.
set -euo pipefail
task_root="$(cd "$(dirname "$0")/.." && pwd)"
task_build="$task_root/build"
task_app="$task_build/Release/Build/Products/Release/WhatsShare.app"
mkdir -p "$task_build/packages"
# Keep explicit sandbox permissions when suppressing Xcode's development/debug grants.
# This generated file affects this package only; Debug signing remains unchanged.
xcrun python3 -c 'import plistlib, sys; plistlib.dump({"com.apple.security.app-sandbox": True, "com.apple.security.files.user-selected.read-only": True}, open(sys.argv[1], "wb"))' \
    "$task_build/Release.entitlements"
xcodebuild -project "$task_root/WhatsShare/WhatsShare.xcodeproj" \
    -scheme WhatsShare -configuration Release -destination 'generic/platform=macOS' \
    -derivedDataPath "$task_build/Release" CODE_SIGN_INJECT_BASE_ENTITLEMENTS=NO \
    CODE_SIGN_ENTITLEMENTS="$task_build/Release.entitlements" \
    build > "$task_build/release-build.log" 2>&1 || {
    tail -n 40 "$task_build/release-build.log"
    exit 1
}
xcrun python3 "$task_root/scripts/verify-release.py" "$task_app"
task_version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$task_app/Contents/Info.plist")
case "$task_version" in
    ''|*[!0-9.]*) echo "Invalid package version" >&2; exit 1 ;;
esac
task_zip="$task_build/packages/WhatsShare-$task_version-local-universal.zip"
/usr/bin/ditto -c -k --sequesterRsrc --keepParent "$task_app" "$task_zip"
(cd "$task_build/packages" && /usr/bin/shasum -a 256 "$(basename "$task_zip")") > "$task_zip.sha256"
echo "Local development package: $task_zip"
echo "Not notarized. Do not publish as an installer for general users. See docs/Distribution.md."
