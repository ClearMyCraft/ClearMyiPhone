#!/bin/bash
# Generates Metadata.appintents for a bundle built with plain swiftc, so the
# app's App Intents (ClearMyShortcuts.swift) appear in Shortcuts, Spotlight,
# Siri and the Action Button. Xcode does this in its "Extract App Intents
# Metadata" phase; build_ios.sh has no Xcode project, so it calls this.
#
#   scripts/extract_appintents_metadata.sh <app dir> <binary> <target triple> <sdk path> <deployment target> <const values file> <sources>...
#
# Set APPINTENTS_REQUIRED=1 to fail the build when no metadata is produced.
set -uo pipefail

APP="$1"; BIN="$2"; TRIPLE="$3"; SDK="$4"; DEPLOY="$5"; CONSTS="$6"; shift 6
MODULE="ClearMyiPhone"

fail() {
    echo "    App Intents metadata: SKIPPED ($1)" >&2
    if [ "${APPINTENTS_REQUIRED:-0}" = "1" ]; then exit 1; fi
    exit 0
}

PROCESSOR="$(xcrun --find appintentsmetadataprocessor 2>/dev/null)" || fail "appintentsmetadataprocessor not found; install Xcode"
TOOLCHAIN="$(cd "$(dirname "$PROCESSOR")/../.." && pwd)"
XCODE_BUILD="$(xcodebuild -version 2>/dev/null | awk '/Build version/ {print $3}')"
[ -f "$CONSTS" ] || fail "no $CONSTS"

ARGS=(
    --toolchain-dir "$TOOLCHAIN"
    --sdk-root "$SDK"
    --deployment-target "$DEPLOY"
    --target-triple "$TRIPLE"
    --module-name "$MODULE"
    --output "$APP"
    --binary-file "$BIN"
    --compile-time-extraction
    --swift-const-vals "$CONSTS"
)
[ -n "$XCODE_BUILD" ] && ARGS+=(--xcode-version "$XCODE_BUILD")
for src in "$@"; do
    ARGS+=(--source-files "$PWD/$src")
done

rm -rf "$APP/Metadata.appintents"
"$PROCESSOR" "${ARGS[@]}" || fail "appintentsmetadataprocessor exited with an error"
ACTIONS="$APP/Metadata.appintents/extract.actionsdata"
[ -f "$ACTIONS" ] || fail "processor ran but wrote no extract.actionsdata"
echo "    App Intents metadata: OK ($(grep -o '[A-Za-z]*Intent"' "$ACTIONS" | sort -u | wc -l | tr -d ' ') intent names)"
