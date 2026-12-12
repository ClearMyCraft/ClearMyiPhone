# ClearMyiPhone Architecture

**ClearMyiPhone** separates platform-agnostic scanning, perceptual hashing, and deduplication math (`ClearMyiPhoneCore`) from the iOS SwiftUI + PhotoKit presentation layer (`App/`).

```
ClearMyiPhone/
├── Package.swift                      # Swift 6 package for ClearMyiPhoneCore & unit tests
├── Sources/ClearMyiPhoneCore/         # Pure Swift 6 core (runs on both iOS 17+ and macOS 14+)
│   ├── Models.swift                   # Sendable value types, byte formatting & cluster models
│   ├── PerceptualHasher.swift         # 64-bit dHash (9x8 BT.709 luminance) + 2D Laplacian sharpness
│   ├── PhotoDeclutterEngine.swift     # Union-Find burst clustering, Best Shot ranking & categorization
│   ├── FilesScanner.swift             # 3-stage SHA-256 exact file deduplicator & stale/large detector
│   ├── ProtectedVaultStore.swift      # Persistent JSON exclusion vault for asset IDs & file paths
│   ├── StorageHealthMonitor.swift     # APFS important vs. opportunistic purgeable cache & thermal monitor
│   └── DemoLibrary.swift              # Deterministic synthetic iPhone 16 Pro dataset for --demo mode
├── App/                               # Native iOS 17+ SwiftUI + PhotoKit app sources
│   ├── ClearMyiPhoneApp.swift         # @main entry point & translucent dark tab chrome
│   ├── AuroraTheme.swift              # #090a14 obsidian canvas, section aurora glows & glass bento cards
│   ├── PhotoLibraryScanner.swift      # Local PHAsset / PHAssetResource / PHCachingImageManager bridge
│   ├── ProceduralThumbnailView.swift  # Live PhotoKit thumbnails + vector scenes for --demo mode
│   ├── AppViewModel.swift             # @MainActor @Observable coordinator & security-scoped bookmarks
│   ├── RootTabView.swift              # 4-tab layout (Declutter, Similar, Files, Health)
│   ├── DeclutterTabView.swift         # Hero reclaim summary, animated Scan orb & category bento list
│   ├── SimilarTabView.swift           # Side-by-side Best Shot (Kept) vs. duplicate burst cards
│   ├── FilesTabView.swift             # On My iPhone folder importer & SHA-256 duplicate reviewer
│   ├── HealthTabView.swift            # APFS used / purgeable / free bar, thermal & power telemetry
│   └── ProtectedVaultSheet.swift      # Exclusions vault & Demo Library toggle
├── Tools/
│   └── MakeIcon.swift                 # Composites LogoSource.png onto opaque #0b0c18 AppIcon1024.png
└── scripts/
    ├── build_ios.sh                   # Compiles Simulator .app and ad-hoc signed Device .ipa via swiftc
    └── package.sh                     # Produces versioned .ipa, Simulator .zip, and SHA256SUMS.txt
```

## On-Device Algorithms

### 1. 64-Bit Perceptual Difference Hash (`dHash`) & Union-Find Burst Clustering
Each photo is rasterized locally via `PHCachingImageManager` (`isNetworkAccessAllowed = false`) into a small `48×48` RGBA buffer, downsampled into a `9×8` BT.709 luminance grid, and converted into a 64-bit horizontal gradient bitmask (`left > right`). Pairwise comparison uses a single hardware `POPCNT` instruction (`(lhs ^ rhs).nonzeroBitCount`).

`PhotoDeclutterEngine` groups photos via Union-Find when either:
- **Burst / Visual Similarity**: Hamming distance `<= 10` bits within a `4-hour` capture window, or
- **Saved / Re-shared Duplicate**: Hamming distance `<= 3` bits across arbitrary timestamps.

Within each cluster, every member is scored by `qualityRankScore` (2D Laplacian sharpness + megapixel bonus + Live Photo bonus). The top-ranked photo is locked as **Best Shot · Kept** and excluded from default cleanup selections.

### 2. 2D Laplacian Edge-Variance Blur Detection
`BlurAnalyzer` convolves interior luminance pixels with the discrete 2D Laplacian kernel `[0, 1, 0; 1, -4, 1; 0, 1, 0]` and measures response variance. Focused edges yield high variance (`30–98`), whereas pocket triggers and motion-smeared shots collapse below `18.0` and surface for opt-in review.

### 3. Flash-Friendly 3-Stage SHA-256 File Deduplication
To avoid hashing multi-gigabyte unique videos inside `On My iPhone`, `FilesScanner` filters candidates in three stages:
1. **Exact Byte Size**: Files with unique sizes are eliminated in `O(1)` metadata time.
2. **16 KB Head + Tail Pre-Fingerprint**: Same-size files hash only their first `8 KB` and final `8 KB`.
3. **Full Streaming SHA-256**: Only pre-fingerprint collisions stream full `64 KB` chunks through `CryptoKit.SHA256`, keeping the earliest-modified file untouched and flagging only redundant copies.

## Safety & Privacy Guarantees

- **Zero Network Calls**: No `URLSession`, sockets, WebViews, or third-party dependencies exist anywhere in the codebase.
- **iOS Recently Deleted (30-Day Recovery)**: Media cleanup calls `PHAssetChangeRequest.deleteAssets`, which always triggers Apple's system-level confirmation sheet and moves items to **Recently Deleted** rather than permanently erasing them.
- **Protected Vault**: Any asset ID or file path added to `ProtectedVaultStore` is filtered out before clustering or file reporting runs.
