# ClearMyiPhone

iOS 17+ storage cleaner and photo declutterer. Swift 6, SwiftUI, no third-party packages. Part of [Clear My Craft](https://clearmycraft.com), alongside ClearMyMac, ClearMyWindows and ClearMyAndroid.

People trust this app with photos and contacts they cannot get back. When speed, polish or a bigger "space found" number competes with safety, safety wins.

## Commands

```bash
swift test --parallel        # core unit tests, runs on macOS
./scripts/build_ios.sh       # Simulator .app and device .ipa
xcrun simctl launch booted com.clearmycraft.ClearMyiPhone --demo   # sample data only
```

Run both the tests and the build before opening a pull request: `swift test` never compiles `App/`.

## Where things live

- `Sources/ClearMyiPhoneCore/`: decisions. What counts as a duplicate, what is preselected, what is restorable. No UIKit, PhotoKit, Contacts or EventKit here, so all of it can be tested on macOS.
- `App/`: SwiftUI views, `AppViewModel`, and thin bridges to Apple frameworks (`*Service.swift`, `PhotoLibraryScanner.swift`).
- `docs/ARCHITECTURE.md`: how the pieces fit together.

Put a new decision in Core with a test, and keep the bridge in `App/` free of judgement.

## Rules

Read these before touching the matching code:

- `.claude/rules/safety.md`: selecting, removing, restoring, demo mode.
- `.claude/rules/copy-and-localization.md`: any text a person can see.

## Finishing a change

- Add a line under **Unreleased** in `CHANGELOG.md` when a user would notice the change.
- `CFBundleShortVersionString` in `Resources/Info.plist` must equal the newest release in `CHANGELOG.md`; a test checks it.
- Take screenshots in `--demo` mode, never from a real library.
