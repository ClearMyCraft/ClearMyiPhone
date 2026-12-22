# ClearMyiPhone Architecture

**ClearMyiPhone** separates platform-agnostic scanning, perceptual hashing, deduplication, contact/calendar heuristics, metadata scrubbing, storage diagnostics, and trend ledgers (`ClearMyiPhoneCore`) from the iOS 17+ SwiftUI + Apple-framework presentation layer (`App/`).

```
ClearMyiPhone/
├── Package.swift                      # Swift 6 package for ClearMyiPhoneCore & unit tests
├── Sources/ClearMyiPhoneCore/         # Pure Swift 6 core (runs on both iOS 17+ and macOS 14+)
│   ├── AppLocalizer.swift             # 6-language localizer (en, es, de, fr, ja, zh-Hans) & live switcher
│   ├── Models.swift                   # Sendable value types, byte formatting, safetyReason & cluster models
│   ├── PerceptualHasher.swift         # 64-bit dHash (9x8 BT.709 luminance) + 2D Laplacian sharpness
│   ├── PhotoDeclutterEngine.swift     # Union-Find burst clustering, Best Shot ranking & categorization
│   ├── SwipeDeclutterEngine.swift     # Fast card-swipe state machine, Month buckets, Undo & Staged Savings
│   ├── MediaOptimizerEngine.swift     # Hardware HEVC compression, ImageIO photo squeezer & Live -> Still math
│   ├── CalendarSpamScanner.swift      # Scareware keyword, phishing TLD & rogue subscription detector
│   ├── ContactsDeclutterEngine.swift  # Phone/email/name normalization, merge preview & .vcf Backup Vault
│   ├── PrivacyHygieneEngine.swift     # ImageIO EXIF/GPS scrubber, PDFKit cleaner & tracking-URL sanitizer
│   ├── SystemDataExplainer.swift      # Named iOS "System Data" buckets & purgeable-space check
│   ├── CleanupHistoryStore.swift      # Persistent cleanup ledger, 1-tap File Quarantine & .txt log exporter
│   ├── StorageTrendStore.swift        # Multi-scan category growth deltas ("What Grew Since Last Scan")
│   ├── ScanScheduleConfig.swift       # Reminder cadences & low-storage threshold evaluation math
│   ├── FilesScanner.swift             # 3-stage SHA-256 exact file deduplicator & stale/large detector
│   ├── ProtectedVaultStore.swift      # Persistent JSON exclusion vault for asset IDs & file paths
│   ├── StorageHealthMonitor.swift     # APFS important vs. opportunistic purgeable cache & thermal monitor
│   └── DemoLibrary.swift              # Deterministic synthetic iPhone dataset for --demo mode
├── App/                               # Native iOS 17+ SwiftUI + Apple-framework app sources
│   ├── ClearMyiPhoneApp.swift         # @main entry point & dark translucent tab bar configuration
│   ├── AuroraTheme.swift              # #090a14 obsidian canvas, section aurora glows & glass bento cards
│   ├── PhotoLibraryScanner.swift      # Local PHAsset / PHAssetResource / PHCachingImageManager bridge
│   ├── MediaOptimizerService.swift    # AVAssetExportSession HEVC encoder & PHAssetResourceManager still extractor
│   ├── CalendarSpamService.swift      # EventKit full-access scanner & batch spam event remover
│   ├── ContactsDeclutterService.swift # Contacts scanner enforcing mandatory .vcf snapshot before CNSaveRequest
│   ├── ScanScheduleManager.swift      # UNUserNotificationCenter calendar reminders & low-storage alerts
│   ├── ClearMyShortcuts.swift         # AppIntents & AppShortcutsProvider for Shortcuts / Action Button
│   ├── ProceduralThumbnailView.swift  # Live PhotoKit thumbnails + vector scenes for --demo mode
│   ├── AppViewModel.swift             # @MainActor @Observable coordinator & security-scoped bookmarks
│   ├── RootTabView.swift              # 5-tab layout (Declutter, Similar, Files, Shield, Health)
│   ├── DeclutterTabView.swift         # Hero reclaim summary, Swipe & HEVC bento cards, category list
│   ├── SwipeDeclutterView.swift       # 60/120fps drag-swipe photo deck with haptics & 1-tap Undo
│   ├── MediaOptimizerSheet.swift      # HEVC preset compressor & batch Live Photo -> Still converter
│   ├── SimilarTabView.swift           # Side-by-side Best Shot (Kept) vs. duplicate burst cards
│   ├── FilesTabView.swift             # On My iPhone folder importer & SHA-256 duplicate reviewer
│   ├── ShieldTabView.swift            # Calendar shield, Contacts .vcf merger, EXIF scrubber & link cleaner
│   ├── HealthTabView.swift            # System Data explainer, growth trends, schedules & APFS telemetry
│   ├── CleanupHistorySheet.swift      # Cleanup ledger, 1-tap Quarantine restore & .txt ShareLink export
│   └── ProtectedVaultSheet.swift      # Exclusions vault & Demo Library toggle
├── Tools/
│   ├── MakeIcon.swift                 # Composites LogoSource.png onto opaque #0b0c18 AppIcon1024.png
│   └── MakeHeroBanners.swift          # Generates dark & light README hero banners from real screenshots
└── scripts/
    ├── build_ios.sh                   # Compiles Simulator .app and ad-hoc signed Device .ipa via swiftc
    └── package.sh                     # Produces versioned .ipa, Simulator .zip, and SHA256SUMS.txt
```

## Core On-Device Subsystems

### 1. 64-Bit Perceptual Difference Hash (`dHash`), Laplacian Blur & Swipe Deck
Each photo is rasterized locally via `PHCachingImageManager` (`isNetworkAccessAllowed = false`) into a `48×48` RGBA buffer, downsampled into a `9×8` BT.709 luminance grid, and converted into a 64-bit horizontal gradient bitmask. Pairwise comparison uses hardware `POPCNT`, while `BlurAnalyzer` convolves interior pixels with a discrete 2D Laplacian kernel to flag out-of-focus captures (`< 18.0`) and lock each burst cluster's sharpest image as **Best Shot · Kept**.

### 2. Hardware HEVC Video Compression & Live Photo → Still Extraction
`MediaOptimizerService` re-encodes large 4K60/ProRes videos locally via `AVAssetExportSession` (using async `export(to:as:)` on iOS 18+ with an automatic iOS 17 `exportAsynchronously` fallback), preserving `PHAsset.creationDate` and `location`. For Live Photos, `PHAssetResourceManager` streams the primary full-resolution still photo resource without the paired motion video clip.

### 3. Plain-Language `"System Data"` Diagnostics, Trends & Cleanup Recovery Ledger
- **System Data Explainer (`SystemDataExplainer`)**: Separates iOS's opaque grey storage bucket into 6 transparent components (*Cleanable in App* vs. *Requires iOS Settings*) and points out `>= 12 GB` of measured purgeable space with 3-step remediation. iOS gives apps no way to read the size of System Data, so the app never estimates it; the `>= 35 GB` state appears only with the sample data in demo mode.
- **Cleanup History & Quarantine (`CleanupHistoryStore`)**: Logs every batch locally, moves `On My iPhone` file cleanups into a local Recovery Quarantine directory for 1-tap restoration, tracks 30-day iOS *Recently Deleted* windows, and exports `.txt` audit logs.
- **Storage Trends (`StorageTrendStore`)**: Compares category byte snapshots across scans to compute *"What Grew Since Last Scan"* deltas.
- **Schedules & Shortcuts (`ScanScheduleManager` + `ClearMyShortcuts`)**: Schedules strictly non-destructive `UNCalendarNotificationTrigger` reminders and exposes native `AppIntents` actions to the iOS Shortcuts ecosystem.
