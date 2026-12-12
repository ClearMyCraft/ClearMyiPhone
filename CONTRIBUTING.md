# Contributing to ClearMyiPhone

Thanks for helping make **ClearMyiPhone** a fast, honest, privacy-first iOS storage cleaner!

## Core Principles

1. **100% On-Device & Offline** — Never add analytics SDKs, telemetry pings, remote feature flags, or cloud photo uploads. Every photo and file stays strictly on the user's iPhone.
2. **Honest iOS Capabilities** — Respect Apple's iOS sandbox. Never add fake "RAM cleaner", "battery calibration", or background cache-clearing claims. Use official `PhotoKit`, security-scoped `Files` bookmarks, and `URLResourceKey` volume APIs.
3. **Safety First** — Photo and video removals must go through `PHPhotoLibrary.shared().performChanges` (`PHAssetChangeRequest.deleteAssets`) so iOS shows its native confirmation sheet and places items in **Recently Deleted (30-day recovery)**. Best Shots and `ProtectedVaultStore` items must never be pre-selected for deletion.
4. **Pure Swift 6 & Zero External Build Dependencies** — Keep `ClearMyiPhoneCore` platform-agnostic and covered by `swift test --parallel`, and keep `./scripts/build_ios.sh` dependency-free on macOS with Xcode 26+.

## Local Development Workflow

```bash
# 1. Run the Swift 6 core unit test suite on macOS
swift test --parallel

# 2. Build both the iOS Simulator .app and iOS Device .ipa
./scripts/build_ios.sh

# 3. Install and preview in a booted iOS Simulator with synthetic Demo data
xcrun simctl install booted build/ClearMyiPhone-Sim.app
xcrun simctl launch booted com.clearmycraft.ClearMyiPhone --demo
```

## Pull Request Checklist

- `swift test --parallel` passes with zero warnings under Swift 6 strict concurrency.
- `./scripts/build_ios.sh` succeeds for both `iphonesimulator` and `iphoneos` SDKs.
- New scanning heuristics include deterministic unit tests in `Tests/ClearMyiPhoneCoreTests/`.
- UI changes preserve the obsidian `#090a14` Aurora-Glass aesthetic and clean geometric SF Pro typography.

## License

By contributing, you agree that your contributions will be licensed under [**GPL-3.0-or-later**](LICENSE).
