# Changelog

All notable changes to **ClearMyiPhone** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- **Swipe Declutter Fast Photo Mode (`SwipeDeclutterEngine` + `SwipeDeclutterView`)** — Fluid 60/120fps card-swipe photo review filtered by Month, Recent, Similar & Bursts, or Screenshots with 1-tap Undo, live Staged Savings counter, haptics, and batch commit to iOS Recently Deleted.
- **Hardware HEVC Video Compressor & Live Photo → Still Converter (`MediaOptimizerEngine` + `MediaOptimizerService`)** — Local `AVAssetExportSession` re-encoding (`1080p HEVC Balanced` & `4K HEVC High Efficiency`, 50–80% smaller) and `PHAssetResourceManager` full-resolution still extraction preserving original `creationDate` and GPS `location`.
- **Calendar Spam & Phishing Shield (`CalendarSpamScanner` + `CalendarSpamService`)** — Local `EventKit` scanner detecting rogue subscribed calendars, scareware/phishing event keywords & TLDs, and high-frequency daily spam alerts, paired with 1-tap removable spam purge and Safari Web Push hygiene guidance.
- **Smart Contacts Declutter & Safe Merger (`ContactsDeclutterEngine` + `ContactsDeclutterService`)** — Normalized phone/email/name duplicate clustering and incomplete-shell detection with a mandatory timestamped `.vcf` vCard backup snapshot saved before any `CNSaveRequest` executes, plus 1-tap `.vcf` export and restore.
- **Privacy EXIF / GPS Scrubber & Tracking-Link Sanitizer (`PrivacyHygieneEngine`)** — Local `ImageIO` photo metadata scrubber removing `{GPS}`, `{Exif}`, `{TIFF}`, and `{MakerApple}` dictionaries, `PDFKit` document metadata cleaner, `ShareLink` export, and 1-tap clipboard tracking-URL sanitizer (`utm_*`, `fbclid`, `gclid`, `igshid`, `si`, `mc_eid`, `_hsenc`, `mkt_tok`).
- **Smart Declutter & Perceptual Similarity (`PhotoDeclutterEngine` + `PerceptualHasher`)** — 64-bit `dHash` Hamming clustering and 2D Laplacian edge-variance sharpness ranking locking the sharpest frame as **Best Shot · Kept**.
- **On My iPhone & Downloads Scanner (`FilesScanner`)** — Security-scoped folder picker with 3-stage `SHA-256` exact file deduplication, large file (`>= 25 MB`), and stale download (`>= 60 days`) detection.
- **Protected Vault & Storage Health (`ProtectedVaultStore` + `StorageHealthMonitor`)** — Persistent exclusion vault and APFS Used / Purgeable System Cache / Available breakdown.
