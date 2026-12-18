#!/bin/bash
# Builds BOTH the iOS Simulator bundle (build/ClearMyiPhone-Sim.app)
# AND the ad-hoc signed iOS Device archive (build/Payload/ClearMyiPhone.app -> dist/ClearMyiPhone.ipa)
# directly with Xcode's Swift 6 toolchain — zero XcodeGen, Ruby, or Homebrew dependencies.
#
#   ./scripts/build_ios.sh
#   ./scripts/build_ios.sh debug
#   VERSION=0.2.1 BUILD_NUMBER=3 ./scripts/build_ios.sh
set -euo pipefail
cd "$(dirname "$0")/.."

CONFIG="${1:-release}"
OPT_FLAGS=(-O)
if [ "$CONFIG" = "debug" ]; then
    OPT_FLAGS=(-Onone -g)
fi

HOST_ARCH="$(uname -m)"
SIM_TARGET="${HOST_ARCH}-apple-ios17.0-simulator"
IOS_TARGET="arm64-apple-ios17.0"

SIM_SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
IOS_SDK="$(xcrun --sdk iphoneos --show-sdk-path)"

mkdir -p build/icons build/modules-sim build/modules-ios dist

# 1. Ensure opaque 1024x1024 iOS AppIcon1024.png exists and generate bundle icon sizes.
if [ ! -f Resources/AppIcon1024.png ] || [ Resources/LogoSource.png -nt Resources/AppIcon1024.png ] || [ Tools/MakeIcon.swift -nt Resources/AppIcon1024.png ]; then
    swiftc -parse-as-library Tools/MakeIcon.swift -o build/makeicon
    build/makeicon Resources/LogoSource.png Resources/AppIcon1024.png
fi

sips -z 120 120 Resources/AppIcon1024.png --out build/icons/AppIcon60x60@2x.png >/dev/null
sips -z 180 180 Resources/AppIcon1024.png --out build/icons/AppIcon60x60@3x.png >/dev/null
sips -z 152 152 Resources/AppIcon1024.png --out build/icons/AppIcon76x76@2x.png >/dev/null

CORE_SOURCES=(Sources/ClearMyiPhoneCore/*.swift)
APP_SOURCES=(App/*.swift)

assemble_bundle() {
    local app_dir="$1"
    local platform_name="$2"

    cp Resources/Info.plist "$app_dir/Info.plist"
    printf "APPL????" > "$app_dir/PkgInfo"
    cp build/icons/AppIcon*.png "$app_dir/"
    cp Resources/AppIcon1024.png "$app_dir/AppIcon1024.png"
    cp Resources/LogoMark.png "$app_dir/LogoMark.png"
    for lproj in Resources/*.lproj; do
        if [ -d "$lproj" ]; then
            cp -R "$lproj" "$app_dir/"
        fi
    done

    /usr/libexec/PlistBuddy -c "Add :DTPlatformName string ${platform_name}" "$app_dir/Info.plist" 2>/dev/null || \
        /usr/libexec/PlistBuddy -c "Set :DTPlatformName ${platform_name}" "$app_dir/Info.plist"

    if [ -n "${VERSION:-}" ]; then
        /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${VERSION}" "$app_dir/Info.plist"
    fi
    if [ -n "${BUILD_NUMBER:-}" ]; then
        /usr/libexec/PlistBuddy -c "Set :CFBundleVersion ${BUILD_NUMBER}" "$app_dir/Info.plist"
    fi
}

# App Intents: compile the app module whole-module with const values so
# scripts/extract_appintents_metadata.sh can write Metadata.appintents.
# APPINTENTS=0 skips it; a toolchain that rejects the flags falls back to a plain build.
intent_flags() {
    if [ "${APPINTENTS:-1}" = "1" ]; then
        echo "-wmo -emit-const-values-path $1 -Xfrontend -const-gather-protocols-file -Xfrontend $PWD/scripts/appintents_const_protocols.json"
    fi
}

compile_app() {
    local consts="$1"; shift
    # shellcheck disable=SC2046
    if ! "$@" $(intent_flags "$consts"); then
        if [ "${APPINTENTS:-1}" != "1" ]; then return 1; fi
        echo "warning: build with App Intents const values failed; retrying without them" >&2
        rm -f "$consts"
        "$@"
    fi
}

# 2. Build iOS Simulator .app (build/ClearMyiPhone-Sim.app)
echo "==> Compiling ClearMyiPhone for iOS Simulator (${SIM_TARGET})..."
SIM_APP="build/ClearMyiPhone-Sim.app"
rm -rf "$SIM_APP" build/modules-sim/*
mkdir -p "$SIM_APP"

xcrun --sdk iphonesimulator swiftc \
    -swift-version 6 "${OPT_FLAGS[@]}" \
    -target "$SIM_TARGET" -sdk "$SIM_SDK" \
    -parse-as-library -module-name ClearMyiPhoneCore \
    -emit-module -emit-module-path build/modules-sim/ClearMyiPhoneCore.swiftmodule \
    -emit-library -static -o build/modules-sim/libClearMyiPhoneCore.a \
    "${CORE_SOURCES[@]}"

compile_app build/modules-sim/ClearMyiPhone.swiftconstvalues \
xcrun --sdk iphonesimulator swiftc \
    -swift-version 6 "${OPT_FLAGS[@]}" \
    -target "$SIM_TARGET" -sdk "$SIM_SDK" \
    -parse-as-library -module-name ClearMyiPhone \
    -I build/modules-sim -L build/modules-sim -lClearMyiPhoneCore \
    -framework SwiftUI -framework UIKit -framework Photos -framework PhotosUI \
    -framework AVFoundation -framework EventKit -framework Contacts -framework PDFKit -framework ImageIO \
    -framework AppIntents -framework UserNotifications \
    -o "$SIM_APP/ClearMyiPhone" \
    "${APP_SOURCES[@]}"

assemble_bundle "$SIM_APP" "iphonesimulator"
if [ "${APPINTENTS:-1}" = "1" ]; then
    scripts/extract_appintents_metadata.sh "$SIM_APP" "$SIM_APP/ClearMyiPhone" "$SIM_TARGET" "$SIM_SDK" "17.0" \
        build/modules-sim/ClearMyiPhone.swiftconstvalues "${APP_SOURCES[@]}"
fi
codesign --force --sign - "$SIM_APP"
echo "    Built $SIM_APP"

# 3. Build iOS Device .app & package dist/ClearMyiPhone.ipa
echo "==> Compiling ClearMyiPhone for iOS Device (${IOS_TARGET})..."
DEV_APP="build/Payload/ClearMyiPhone.app"
rm -rf build/Payload build/modules-ios/* dist/ClearMyiPhone.ipa
mkdir -p "$DEV_APP"

xcrun --sdk iphoneos swiftc \
    -swift-version 6 "${OPT_FLAGS[@]}" \
    -target "$IOS_TARGET" -sdk "$IOS_SDK" \
    -parse-as-library -module-name ClearMyiPhoneCore \
    -emit-module -emit-module-path build/modules-ios/ClearMyiPhoneCore.swiftmodule \
    -emit-library -static -o build/modules-ios/libClearMyiPhoneCore.a \
    "${CORE_SOURCES[@]}"

compile_app build/modules-ios/ClearMyiPhone.swiftconstvalues \
xcrun --sdk iphoneos swiftc \
    -swift-version 6 "${OPT_FLAGS[@]}" \
    -target "$IOS_TARGET" -sdk "$IOS_SDK" \
    -parse-as-library -module-name ClearMyiPhone \
    -I build/modules-ios -L build/modules-ios -lClearMyiPhoneCore \
    -framework SwiftUI -framework UIKit -framework Photos -framework PhotosUI \
    -framework AVFoundation -framework EventKit -framework Contacts -framework PDFKit -framework ImageIO \
    -framework AppIntents -framework UserNotifications \
    -o "$DEV_APP/ClearMyiPhone" \
    "${APP_SOURCES[@]}"

assemble_bundle "$DEV_APP" "iphoneos"
if [ "${APPINTENTS:-1}" = "1" ]; then
    scripts/extract_appintents_metadata.sh "$DEV_APP" "$DEV_APP/ClearMyiPhone" "$IOS_TARGET" "$IOS_SDK" "17.0" \
        build/modules-ios/ClearMyiPhone.swiftconstvalues "${APP_SOURCES[@]}"
fi

if [ -n "${SIGN_IDENTITY:-}" ]; then
    codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DEV_APP"
else
    codesign --force --sign - "$DEV_APP"
fi

(
    cd build
    ditto -c -k --sequesterRsrc --keepParent Payload "../dist/ClearMyiPhone.ipa"
)
echo "    Built dist/ClearMyiPhone.ipa"
