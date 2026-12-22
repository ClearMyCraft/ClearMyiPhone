#!/bin/bash
# Packages versioned release assets into dist/:
#   dist/ClearMyiPhone-<version>.ipa
#   dist/ClearMyiPhone-<version>-Simulator.zip
#   dist/SHA256SUMS.txt
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:-$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/Info.plist)}"

if [ ! -d build/ClearMyiPhone-Sim.app ] || [ ! -f dist/ClearMyiPhone.ipa ]; then
    VERSION="${VERSION%%-*}" ./scripts/build_ios.sh release
fi

mkdir -p dist
rm -f "dist/ClearMyiPhone-${VERSION}.ipa" "dist/ClearMyiPhone-${VERSION}-Simulator.zip" dist/SHA256SUMS.txt

cp dist/ClearMyiPhone.ipa "dist/ClearMyiPhone-${VERSION}.ipa"
rm -f dist/ClearMyiPhone.ipa

(
    cd build
    ditto -c -k --sequesterRsrc --keepParent ClearMyiPhone-Sim.app "../dist/ClearMyiPhone-${VERSION}-Simulator.zip"
)

(
    cd dist
    shasum -a 256 "ClearMyiPhone-${VERSION}.ipa" "ClearMyiPhone-${VERSION}-Simulator.zip" > SHA256SUMS.txt
)

echo "Packaged release artifacts in dist/:"
ls -lh dist/
cat dist/SHA256SUMS.txt
