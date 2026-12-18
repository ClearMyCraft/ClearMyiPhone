#!/bin/bash
# Archives ClearMyiPhone with Xcode and uploads it to App Store Connect (TestFlight).
# Needs Xcode signed in to the Apple Developer team, and an app record for the
# bundle ID in App Store Connect. Every upload needs a new BUILD_NUMBER.
#
#   BUILD_NUMBER=4 ./scripts/testflight.sh
#   VERSION=0.3.0 BUILD_NUMBER=5 ./scripts/testflight.sh
#   EXPORT_ONLY=1 ./scripts/testflight.sh      # signed .ipa in build/export, no upload
set -euo pipefail
cd "$(dirname "$0")/.."

ARCHIVE="build/ClearMyiPhone.xcarchive"
PLIST="$ARCHIVE/Products/Applications/ClearMyiPhone.app/Info.plist"
OPTIONS="scripts/ExportOptions.plist"

# The asset catalog needs its own copy of the icon that build_ios.sh generates.
cp Resources/AppIcon1024.png Resources/Assets.xcassets/AppIcon.appiconset/AppIcon1024.png

rm -rf "$ARCHIVE" build/export
xcodebuild archive \
    -project ClearMyiPhone.xcodeproj -scheme ClearMyiPhone -configuration Release \
    -destination 'generic/platform=iOS' \
    -archivePath "$ARCHIVE" -derivedDataPath build/DerivedData \
    -allowProvisioningUpdates -quiet

# Stamped into both the app Info.plist and the xcarchive Info.plist before export.
if [ -n "${VERSION:-}" ]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$PLIST"
    /usr/libexec/PlistBuddy -c "Set :ApplicationProperties:CFBundleShortVersionString $VERSION" "$ARCHIVE/Info.plist"
fi
if [ -n "${BUILD_NUMBER:-}" ]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD_NUMBER" "$PLIST"
    /usr/libexec/PlistBuddy -c "Set :ApplicationProperties:CFBundleVersion $BUILD_NUMBER" "$ARCHIVE/Info.plist"
fi

if [ "${EXPORT_ONLY:-0}" = "1" ]; then
    OPTIONS="build/ExportOptions-local.plist"
    cp scripts/ExportOptions.plist "$OPTIONS"
    /usr/libexec/PlistBuddy -c "Set :destination export" "$OPTIONS"
fi

xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportPath build/export \
    -exportOptionsPlist "$OPTIONS" -allowProvisioningUpdates
