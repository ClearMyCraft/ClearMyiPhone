# ClearMyiPhone Architecture

**ClearMyiPhone** separates platform-agnostic scanning, perceptual hashing, deduplication, contact/calendar heuristics, and metadata scrubbing (`ClearMyiPhoneCore`) from the iOS 17+ SwiftUI + Apple-framework presentation layer (`App/`).

```
ClearMyiPhone/
├── Package.swift                      # Swift 6 package for ClearMyiPhoneCore & unit tests
├── Sources/ClearMyiPhoneCore/         # Pure Swift 6 core (runs on both iOS 17+ and macOS 14+)
│   ├── Models.swift                   # Sendable value types, byte formatting & cluster models
│   ├── PerceptualHasher.swift         # 64-bit dHash (9x8 BT.709 luminance) + 2D Laplacian sharpness
│   ├── PhotoDeclutterEngine.swift     # Union-Find burst clustering, Best Shot ranking & categorization
│   ├── SwipeDeclutterEngine.swift     # Fast card-swipe state machine, Month buckets, Undo & Staged Savings
│   ├── MediaOptimizerEngine.swift     # Hardware HEVC compression & Live Photo -> Still savings math
│   ├── CalendarSpamScanner.swift      # Scareware keyword, phishing TLD & rogue subscription detector
│   ├── ContactsDeclutterEngine.swift  # Phone/email/name normalization, merge preview & .vcf Backup Vault
│   ├── PrivacyHygieneEngine.swift     # ImageIO EXIF/GPS scrubber, PDFKit cleaner & tracking-URL sanitizer
│   ├── FilesScanner.swift             # 3-stage SHA-256 exact file deduplicator & stale/large detector
│   ├── ProtectedVaultStore.swift      # Persistent JSON exclusion vault for asset IDs & file paths
│   ├── StorageHealthMonitor.swift     # APFS important vs. opportunistic purgeable cache & thermal monitor
│   └── DemoLibrary.swift              # Deterministic synthetic iPhone dataset for --demo mode
├── App/                               # Native iOS 17+ SwiftUI + Apple-framework app sources
│   ├── ClearMyiPhoneApp.swift         # @main entry point & translucent dark tab chrome
│   ├── AuroraTheme.swift              # #090a14 obsidian canvas, section aurora glows & glass bento cards
│   ├── PhotoLibraryScanner.swift      # Local PHAsset / PHAssetResource / PHCachingImageManager bridge
│   ├── MediaOptimizerService.swift    # AVAssetExportSession HEVC encoder & PHAssetResourceManager still extractor
│   ├── CalendarSpamService.swift      # EventKit full-access scanner & batch spam event remover
│   ├── ContactsDeclutterService.swift # Contacts scanner enforcing mandatory .vcf snapshot before CNSaveRequest
│   ├── ProceduralThumbnailView.swift  # Live PhotoKit thumbnails + vector scenes for --demo mode
│   ├── AppViewModel.swift             # @MainActor @Observable coordinator & security-scoped bookmarks
│   ├── RootTabView.swift              # 5-tab layout (Declutter, Similar, Files, Shield, Health)
│   ├── DeclutterTabView.swift         # Hero reclaim summary, Swipe & HEVC bento cards, category list
│   ├── SwipeDeclutterView.swift       # 60/120fps drag-swipe photo deck with haptics & 1-tap Undo
│   ├── MediaOptimizerSheet.swift      # HEVC preset compressor & batch Live Photo -> Still converter
│   ├── SimilarTabView.swift           # Side-by-side Best Shot (Kept) vs. duplicate burst cards
│   ├── FilesTabView.swift             # On My iPhone folder importer & SHA-256 duplicate reviewer
│   ├── ShieldTabView.swift            # Calendar shield, Contacts .vcf merger, EXIF scrubber & link cleaner
│   ├── HealthTabView.swift            # APFS used / purgeable / free bar, thermal & power telemetry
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
Each photo is rasterized locally via `PHCachingImageManager` (`isNetworkAccessAllowed = false`) into a `48×48` RGBA buffer, downsampled into a `9×8` BT.709 luminance grid, and converted into a 64-bit horizontal gradient bitmask. Pairwise comparison uses hardware `POPCNT` (`(lhs ^ rhs).nonzeroBitCount`), while `BlurAnalyzer` convolves interior pixels with a discrete 2D Laplacian kernel to flag out-of-focus captures (`< 18.0`) and lock each burst cluster's sharpest image as **Best Shot · Kept**.

`SwipeDeclutterEngine` drives the fast card-swipe review loop with O(1) Undo stack restoration and deferred staging so zero deletions occur until the user explicitly commits staged cards to **iOS Recently Deleted**.

### 2. Hardware HEVC Video Compression & Live Photo → Still Extraction
`MediaOptimizerService` re-encodes large 4K60/ProRes videos locally via `AVAssetExportSession` (`AVAssetExportPresetHEVC1920x1080` / `AVAssetExportPresetHEVCHighestQuality`), preserving `PHAsset.creationDate` and `location` on the newly created asset. For Live Photos, `PHAssetResourceManager` streams the primary full-resolution still photo resource without the paired motion video clip, saving ~68% per Live Photo.

### 3. Calendar Spam Shield & Contacts Mandatory `.vcf` Merger
- **Calendar Shield (`EventKit`)**: Inspects subscribed calendars, event titles, notes, URLs, and daily recurrence rules against on-device scareware keywords and high-abuse TLDs, batch-removing writable spam series and guiding unsubscription of read-only external `.ics` feeds.
- **Contacts Merger (`Contacts`)**: Clusters contacts by normalized 10-digit phone numbers, lowercased emails, and folded full names. Before executing any `CNSaveRequest`, `ContactsDeclutterService` serializes all contacts via `CNContactVCardSerialization` and persists a verified `.vcf` recovery snapshot in `ContactsBackupVault`.

### 4. ImageIO EXIF / GPS Scrubber, PDF Cleaner & Tracking-URL Sanitizer
`PrivacyHygieneEngine` writes decoded `CGImage` pixels into a fresh `CGImageDestination` container with `{GPS}`, `{Exif}`, `{ExifAux}`, `{TIFF}`, `{IPTCDictionary}`, and `{MakerApple}` explicitly nulled out, strips `PDFDocument` author/creator attributes, and strips `utm_*`, `fbclid`, `gclid`, `igshid`, `si`, `mc_eid`, `_hsenc`, and `mkt_tok` parameters from copied URLs.
