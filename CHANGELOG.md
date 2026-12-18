# Changelog

All notable changes to **ClearMyiPhone** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.3.0] - 2026-12-18

### Added
- **TestFlight & Xcode project** — Added `ClearMyiPhone.xcodeproj`, app icon asset catalog, privacy manifest (`PrivacyInfo.xcprivacy`), and `scripts/testflight.sh` for App Store Connect / TestFlight uploads.
- **Accessibility pass (VoiceOver & Reduce Motion)** — Named selection buttons in Declutter, Similar, and Files with selected states; added VoiceOver *Keep* / *Stage for Trash* actions on Swipe Declutter cards; disabled pulsing and fly-off animations when Reduce Motion is enabled.

### Fixed
- **Shortcuts App Intents metadata** — `scripts/build_ios.sh` now extracts `Metadata.appintents` (`scripts/extract_appintents_metadata.sh`) so Shortcuts, Spotlight, and Action Button actions register reliably in swiftc-built `.ipa`s (`APPINTENTS=0` disables it).

## [0.2.2] - 2026-12-18

### Changed
- Rewrote `README.md` and `CONTRIBUTING.md` for clarity and readability.
- Added GitHub issue templates, pull request template, release-notes categories, and Dependabot configuration.

## [0.2.1] - 2026-12-13

### Changed
- **100% Whole-App Live Localization Across All 6 Languages (`en`, `es`, `de`, `fr`, `ja`, `zh-Hans`)** — Eliminated every remaining hardcoded English string across all tabs, sheets (`SwipeDeclutterView`, `MediaOptimizerSheet`, `CleanupHistorySheet`, `ProtectedVaultSheet`), alerts, toast notifications, `AppIntents` shortcuts, and Core domain models (`SystemDataExplainer`, `ScanScheduleConfig`, `CalendarSpamScanner`, `ContactsDeclutterEngine`, `PrivacyHygieneEngine`, `CleanupHistoryStore`, `StorageTrendStore`, `SwipeDeclutterEngine`, and `DemoLibrary`), with live root `.environment(\.locale, ...)` synchronization and 6-locale `.lproj` bundle strings.

## [0.2.0] - 2026-12-12

### Added
- **6-Language Localization & Live In-App Language Switcher (`AppLocalizer`)** — Complete built-in translations for English (`en`), Spanish (`es`), German (`de`), French (`fr`), Japanese (`ja`), and Simplified Chinese (`zh-Hans`), `CFBundleLocalizations` bundle registration, automatic `Locale.preferredLanguages` detection on first launch, `UserDefaults` (`clearmyiphone.locale_override`) persistence, and an instant live Language Picker in `HealthTabView`.
- **On-Device Oversized Photo, Screenshot & Document Squeezer (`ImageSqueezer`)** — Detects > 4 MB uncompressed or bloated PNG, TIFF, BMP, HEIC, and JPEG Photo Library assets and `On My iPhone` image files and compresses them locally via `ImageIO` into space-efficient HEIC/JPEG while preserving full pixel dimensions and moving originals to iOS *Recently Deleted* or local *File Quarantine* for 1-tap restore.

## [0.1.0] - 2026-12-12

### Added
- **Scheduled Scan Reminders, Low-Storage Alerts & Apple Shortcuts (`ScanScheduleManager` + `ClearMyShortcuts`)** — Configurable Weekly / Monthly local notification scan reminders (strictly preview-only, never deletes unattended), `5 GB` / `10 GB` / `20 GB` low-storage alerts, and native `AppIntents` (`AppShortcutsProvider`) actions (*Check iPhone Storage Health*, *Open Swipe Declutter*, *Find Large Videos to Compress*) for Shortcuts, Action Button, and Back Tap.
- **Plain-Language iOS `"System Data"` Explainer & Known-Bug Detector (`SystemDataExplainer`)** — Splits iPhone's opaque grey `"System Data"` storage bar into 6 plain-language named components (with clear *Cleanable in App* vs. *Requires iOS Settings* badges) and detects 35–60 GB+ runaway System Data / OTA staging cache bugs with a 3-step remediation guide.
- **Cleanup History, 1-Tap File Quarantine Restore & `.txt` Log Export (`CleanupHistoryStore`)** — Persistent JSON cleanup ledger tracking every batch with 30-day iOS *Recently Deleted* countdowns, local File Quarantine with 1-tap restore for `On My iPhone` Downloads, inline *"Why this is safe"* (`safetyReason`) explanations on every rule, and `ShareLink` plain-text `.txt` audit log export.
- **Storage Trend History — `"What Grew Since Last Scan"` (`StorageTrendStore`)** — Records compact scan snapshots over time to surface per-category growth/shrink deltas (`+1.8 GB in 4K Videos`, `-940 MB in Screenshots`) and a multi-scan Free Space trend chart.
- **Swipe Declutter Fast Photo Mode (`SwipeDeclutterEngine` + `SwipeDeclutterView`)** — Fluid 60/120fps card-swipe photo review filtered by Month, Recent, Similar & Bursts, or Screenshots with 1-tap Undo, live Staged Savings counter, haptics, and batch commit to iOS Recently Deleted.
- **Hardware HEVC Video Compressor & Live Photo → Still Converter (`MediaOptimizerEngine` + `MediaOptimizerService`)** — Local `AVAssetExportSession` re-encoding (`1080p HEVC Balanced` & `4K HEVC High Efficiency`, 50–80% smaller) and `PHAssetResourceManager` full-resolution still extraction preserving original `creationDate` and GPS `location`.
- **Calendar Spam Shield, Contacts `.vcf` Merger & EXIF / Link Hygiene (`CalendarSpamScanner`, `ContactsDeclutterEngine`, `PrivacyHygieneEngine`)** — Local `EventKit` rogue subscription & phishing scanner, `Contacts` duplicate merger enforcing a mandatory `.vcf` backup snapshot before any `CNSaveRequest`, `ImageIO` / `PDFKit` metadata scrubber, and 1-tap clipboard tracking-URL sanitizer.
