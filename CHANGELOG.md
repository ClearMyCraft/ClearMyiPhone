# Changelog

All notable changes to **ClearMyiPhone** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- **Scheduled Scan Reminders, Low-Storage Alerts & Apple Shortcuts (`ScanScheduleManager` + `ClearMyShortcuts`)** — Configurable Weekly / Monthly local notification scan reminders (strictly preview-only, never deletes unattended), `5 GB` / `10 GB` / `20 GB` low-storage alerts, and native `AppIntents` (`AppShortcutsProvider`) actions (*Check iPhone Storage Health*, *Open Swipe Declutter*, *Find Large Videos to Compress*) for Shortcuts, Action Button, and Back Tap.
- **Plain-Language iOS `"System Data"` Explainer & Known-Bug Detector (`SystemDataExplainer`)** — Splits iPhone's opaque grey `"System Data"` storage bar into 6 plain-language named components (with clear *Cleanable in App* vs. *Requires iOS Settings* badges) and detects 35–60 GB+ runaway System Data / OTA staging cache bugs with a 3-step remediation guide.
- **Cleanup History, 1-Tap File Quarantine Restore & `.txt` Log Export (`CleanupHistoryStore`)** — Persistent JSON cleanup ledger tracking every batch with 30-day iOS *Recently Deleted* countdowns, local File Quarantine with 1-tap restore for `On My iPhone` Downloads, inline *"Why this is safe"* (`safetyReason`) explanations on every rule, and `ShareLink` plain-text `.txt` audit log export.
- **Storage Trend History — `"What Grew Since Last Scan"` (`StorageTrendStore`)** — Records compact scan snapshots over time to surface per-category growth/shrink deltas (`+1.8 GB in 4K Videos`, `-940 MB in Screenshots`) and a multi-scan Free Space trend chart.
- **Swipe Declutter Fast Photo Mode (`SwipeDeclutterEngine` + `SwipeDeclutterView`)** — Fluid 60/120fps card-swipe photo review filtered by Month, Recent, Similar & Bursts, or Screenshots with 1-tap Undo, live Staged Savings counter, haptics, and batch commit to iOS Recently Deleted.
- **Hardware HEVC Video Compressor & Live Photo → Still Converter (`MediaOptimizerEngine` + `MediaOptimizerService`)** — Local `AVAssetExportSession` re-encoding (`1080p HEVC Balanced` & `4K HEVC High Efficiency`, 50–80% smaller) and `PHAssetResourceManager` full-resolution still extraction preserving original `creationDate` and GPS `location`.
- **Calendar Spam Shield, Contacts `.vcf` Merger & EXIF / Link Hygiene (`CalendarSpamScanner`, `ContactsDeclutterEngine`, `PrivacyHygieneEngine`)** — Local `EventKit` rogue subscription & phishing scanner, `Contacts` duplicate merger enforcing a mandatory `.vcf` backup snapshot before any `CNSaveRequest`, `ImageIO` / `PDFKit` metadata scrubber, and 1-tap clipboard tracking-URL sanitizer.
