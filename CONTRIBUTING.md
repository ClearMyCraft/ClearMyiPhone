# Contributing to ClearMyiPhone

Thanks for helping make **ClearMyiPhone** a fast, honest, privacy-first iOS cleaner! Bug reports, feature ideas, translations, docs, and Swift pull requests are welcome.

## Local Setup

Requirements: **Xcode 16.2+** (or Xcode 26, Swift 6+) on macOS. No CocoaPods or third-party packages required.

```bash
git clone https://github.com/ClearMyCraft/ClearMyiPhone.git
cd ClearMyiPhone

# Run unit tests for ClearMyiPhoneCore
swift test --parallel

# Build both the Simulator .app and Device .ipa
./scripts/build_ios.sh

# Preview in a booted iOS Simulator with synthetic demo data
xcrun simctl install booted build/ClearMyiPhone-Sim.app
xcrun simctl launch booted com.clearmycraft.ClearMyiPhone --demo
```

## Project Layout

| Path | Purpose |
| --- | --- |
| `Sources/ClearMyiPhoneCore` | Platform-agnostic Swift 6 engines (perceptual hashing, burst clustering, contact/calendar rules, EXIF scrubber, diagnostics, localization) |
| `App/` | iOS 17+ SwiftUI views and Apple framework bridges (Photos, Files, EventKit, Contacts, Shortcuts) |
| `Tests/ClearMyiPhoneCoreTests` | Deterministic unit tests that run via `swift test` on macOS |
| `scripts/` | Build and release packaging scripts |

## Safety Rules

Every PR must follow these rules:

1. **100% on-device & offline.** Never add analytics, crash beacons, remote flags, or cloud uploads.
2. **Stay honest about iOS.** Never add fake "RAM cleaner" or "battery calibration" features. Stick to real Apple APIs.
3. **Keep removals recoverable.** Photo/video deletions must go through Apple's native confirmation sheet into *Recently Deleted*, Contacts merges must save a `.vcf` backup first, and Best Shots / Protected Vault items must never be pre-selected. The full list is in [`.claude/rules/safety.md`](.claude/rules/safety.md).
4. **Keep core logic unit-tested.** Add tests in `Tests/ClearMyiPhoneCoreTests/` for new heuristics, and use `--demo` mode for any committed screenshots.

## Pull Requests

1. Fork the repo and branch from `main`.
2. Verify `swift test --parallel` and `./scripts/build_ios.sh` pass cleanly under Swift 6 strict concurrency.
3. Add a line under **Unreleased** in `CHANGELOG.md` for user-facing changes.
4. Follow our [Code of Conduct](https://github.com/ClearMyCraft/.github/blob/main/CODE_OF_CONDUCT.md).

## License

ClearMyiPhone is licensed under [**GPL-3.0-or-later**](LICENSE). By submitting a contribution, you agree to license it under the same terms.
