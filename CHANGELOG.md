# Changelog

All notable changes to **ClearMyiPhone** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.4.0] - 2026-12-22

### Fixed
- **Squeezing a file with "Move originals" turned off deleted the original for good.** The original now stays exactly as it was, and the smaller copy is saved next to it.
- **Photos stored only in iCloud could be grouped as duplicates and preselected** because their thumbnails could not be read. They are now left out of duplicate groups, and so are featureless photos (clear skies, blank pages) taken on different days.
- **Trying demo mode could overwrite the real cleanup history**, and with it the only record of where quarantined files belong. Demo mode no longer writes anything to disk.
- **Restoring a quarantined file could overwrite a newer file** with the same name. The restored file is now saved next to it.
- **Merging contacts** no longer joins different people who share a phone number, and it keeps labels, addresses, birthdays, web pages, photos and short numbers. Restoring a backup adds only the contacts that are missing instead of a second copy of everyone.
- Removing empty contacts no longer touches cards that hold a phone number, address, birthday or photo.
- Moving and restoring files in folders outside the app now opens the folder first, and says so when it does not work.
- Compressed photos and videos stay in the albums of the original and keep its favorite and hidden state. They are not added to shared albums again.
- Compressing a video that would come out larger now stops and keeps the original.
- Everyday calendar events that mention a word like "virus" are no longer flagged as spam.
- Low free space alone is no longer reported as a "System Data bug". Only space that iOS lets the app measure is shown.

### Added
- Confirmation before deleting calendar events, merging or removing contacts, and restoring a contacts backup.
- **Empty Quarantine** in Cleanup History, which is what actually frees the space of removed files.
- The scan says when it covered only the newest photos of a larger library.

### Changed
- Similar photos are preselected only when they were taken within 10 seconds of the one that is kept. Others are listed for you to decide.
- Only screenshots older than 30 days are preselected. Screen recordings and favorites never are.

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
