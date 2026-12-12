# Changelog

All notable changes to **ClearMyiPhone** are documented in this file.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- **Smart Declutter** — 100% on-device PhotoKit scanner categorizing similar & burst shots, screenshots & screen recordings, oversized 4K/60fps videos, blurry/accidental shots, and heavy Live Photos.
- **Perceptual Similarity & Sharpness Engine (`ClearMyiPhoneCore`)** — 64-bit horizontal gradient difference hash (`dHash`) with hardware `POPCNT` Hamming distance clustering and 2D Laplacian edge-variance blur detection, automatically keeping the sharpest highest-resolution **Best Shot** untouched.
- **On My iPhone & Downloads Scanner (`FilesScanner`)** — Security-scoped folder picker with 3-stage SHA-256 exact file deduplication, large file (`>= 25 MB`), and stale download (`>= 60 days`) detection.
- **Protected Vault (`ProtectedVaultStore`)** — Persistent exclusion store for `PHAsset.localIdentifier`s and file paths so sensitive IDs, receipts, and keepsakes are never flagged again.
- **Storage & Device Health (`StorageHealthMonitor`)** — Live APFS volume breakdown including Used capacity, Immediately Available space, iOS Purgeable System Cache (`important - opportunistic`), Thermal State, and Low Power Mode status.
- **Synthetic Demo Library (`--demo`)** — Procedural photographic scenes and simulated removals for instant evaluation without Photo Library permissions.
- **Zero-XcodeGen Swift 6 Build & Release Pipeline** — `swift test --parallel` + `./scripts/build_ios.sh` building both `ClearMyiPhone-Sim.app` and sideload-ready `ClearMyiPhone.ipa`.
