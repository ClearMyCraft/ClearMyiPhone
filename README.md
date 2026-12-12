<div align="center">

<a href="https://clearmycraft.com/clearmyiphone">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/banners/clearmyiphone-hero-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/brand/banners/clearmyiphone-hero-light.png">
    <img alt="ClearMyiPhone — Free, open-source iOS photo declutterer, HEVC video compressor, System Data explainer & privacy shield in Swift 6" src="docs/brand/banners/clearmyiphone-hero-dark.png" width="100%">
  </picture>
</a>

<p>
  <a href="https://github.com/ClearMyCraft/ClearMyiPhone/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/ClearMyCraft/ClearMyiPhone/actions/workflows/ci.yml/badge.svg?style=flat-square"></a>
  <a href="https://github.com/ClearMyCraft/ClearMyiPhone/releases"><img alt="Release" src="https://img.shields.io/github/v/release/ClearMyCraft/ClearMyiPhone?include_prereleases&sort=semver&style=flat-square&color=8b5cf6"></a>
  <img alt="Swift 6 · iOS 17+" src="https://img.shields.io/badge/Swift%206-iOS%2017%2B-F05138?style=flat-square&logo=swift&logoColor=white">
  <a href="LICENSE"><img alt="License: GPL-3.0" src="https://img.shields.io/badge/license-GPL--3.0-2563eb?style=flat-square"></a>
</p>

<p>
  <a href="https://github.com/ClearMyCraft/ClearMyiPhone/releases"><b>Download (.ipa)</b></a> ·
  <a href="https://clearmycraft.com/clearmyiphone"><b>Website</b></a> ·
  <a href="docs/ARCHITECTURE.md"><b>Architecture</b></a> ·
  <a href="CONTRIBUTING.md"><b>Contributing</b></a>
</p>

</div>

**ClearMyiPhone** is a free, open-source iOS photo declutterer, hardware HEVC video compressor, perceptual burst deduplicator, `On My iPhone` Downloads cleaner, `"System Data"` explainer, and privacy hygiene shield written in pure **Swift 6** and **SwiftUI** for **iOS 17+**.

Every scan runs **100% locally on-device** with zero network calls or cloud uploads, explains **why every category is safe**, keeps your sharpest **Best Shot** untouched, backs up Contacts to `.vcf` before merging, quarantines cleaned Downloads for **1-tap restore**, and moves cleaned media into **iOS Recently Deleted (30-day recovery)**.

## What's Inside

- **Smart Declutter & Fast Swipe Deck** — One-tap local `PhotoKit` scan with inline *"Why this is safe"* reasons plus a silky 60/120fps card-swipe mode filtered by **Month**, **Recent**, **Similar & Bursts**, or **Screenshots** with 1-tap **Undo**, live **Staged Savings** math, haptics, and batch commit to *Recently Deleted*.
- **Hardware HEVC Video Compressor, ImageIO Photo Squeezer & Live Photo → Still Converter** — On-device `AVAssetExportSession` re-encoding (`1080p HEVC Balanced` & `4K HEVC High Efficiency`, 50–80% smaller), `ImageIO` oversized `> 4 MB` PNG/TIFF/BMP/HEIC/JPEG photo, screenshot, and `On My iPhone` document squeezer preserving full pixel dimensions, and `PHAssetResourceManager` full-resolution still extraction preserving `creationDate` and GPS `location`.
- **Perceptual Similarity & Best Shot Engine** — Computes fast 64-bit horizontal gradient difference hashes (`dHash`) with hardware `POPCNT` Hamming clustering and 2D Laplacian edge-variance sharpness ranking so your sharpest frame stays locked as **Best Shot · Kept**.
- **Calendar Spam Shield, Contacts `.vcf` Merger & EXIF / Link Hygiene** — Local `EventKit` rogue subscription & phishing scanner (plus Safari Web Push hygiene steps), `Contacts` duplicate merger that **mandatorily saves a `.vcf` snapshot** before editing, `ImageIO` (`{GPS}`, `{Exif}`, `{TIFF}`, `{MakerApple}`) & `PDFKit` metadata scrubber with `ShareLink`, and 1-tap clipboard tracking-URL sanitizer (`utm_*`, `fbclid`, `gclid`, `igshid`, `si`, `mc_eid`, `_hsenc`, `mkt_tok`).
- **Unmasking iOS `"System Data"`, Storage Trends & Cleanup History** — Plain-language breakdown of iPhone's grey `"System Data"` bar + **Known iOS Storage-Bug Detector** (35–60 GB runaway cache bloat & staged OTA packages), **"What Grew Since Last Scan"** category delta tracker, and a persistent **Cleanup History & Recovery** ledger with 1-tap File Quarantine restore and plain-text `.txt` log export.
- **Scheduled Reminders, Low-Storage Alerts & Apple Shortcuts** — Weekly / Monthly local notification reminders (never deletes unattended), `5 GB` / `10 GB` / `20 GB` low-storage alerts, and native `AppIntents` actions for the **Shortcuts** app, **Action Button**, and **Back Tap**.
- **6-Language Native Localization & Live In-App Switcher** — Complete built-in support for **English (`en`)**, **Español (`es`)**, **Deutsch (`de`)**, **Français (`fr`)**, **日本語 (`ja`)**, and **简体中文 (`zh-Hans`)**, with automatic first-launch system language detection and 1-tap live UI switching in the **Health** tab.

<table>
  <tr>
    <td width="25%">
      <img src="docs/screenshots/declutter.png" alt="Smart Declutter tab" width="100%">
      <sub><b>Declutter</b> — Smart scan, Swipe deck &amp; HEVC optimizer.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/similar.png" alt="Similar burst clusters tab" width="100%">
      <sub><b>Similar</b> — Best Shot (Kept) vs. duplicate burst copies.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/shield.png" alt="Privacy & Hygiene Shield tab" width="100%">
      <sub><b>Shield</b> — Calendar spam, Contacts .vcf &amp; EXIF scrubber.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/health.png" alt="Storage Health & System Data tab" width="100%">
      <sub><b>Health</b> — System Data explainer, trends &amp; schedules.</sub>
    </td>
  </tr>
</table>

## Install (.ipa or Simulator)

1. Download the latest `ClearMyiPhone-*.ipa` (or rolling [**Nightly**](https://github.com/ClearMyCraft/ClearMyiPhone/releases/tag/nightly)) from [**GitHub Releases**](https://github.com/ClearMyCraft/ClearMyiPhone/releases).
2. Install onto your iPhone via **Xcode** (`Window → Devices and Simulators`) or any personal Apple ID `.ipa` signing utility.
3. On first launch, grant **Photo Library** access (or tap **Try Demo Library** to explore every tool with synthetic sample data first).

## Build from Source

Requires **Xcode 16.2+** or **Xcode 26** (Swift 6+) on macOS — zero external build dependencies:

```bash
git clone https://github.com/ClearMyCraft/ClearMyiPhone.git
cd ClearMyiPhone
swift test --parallel
./scripts/build_ios.sh
```

This builds both `build/ClearMyiPhone-Sim.app` (`iphonesimulator`) and `dist/ClearMyiPhone.ipa` (`iphoneos`). To preview in a booted iPhone Simulator with synthetic Demo data:

```bash
xcrun simctl install booted build/ClearMyiPhone-Sim.app
xcrun simctl launch booted com.clearmycraft.ClearMyiPhone --demo
```

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for perceptual `dHash`, HEVC optimization, `.vcf` contact safety, `System Data` diagnostics, and `ImageIO` EXIF scrubbing details.

## Contributing & License

Contributions, bug reports, and new on-device decluttering heuristics are welcome — check out [`CONTRIBUTING.md`](CONTRIBUTING.md) or open an issue.

Part of [**Clear My Craft**](https://clearmycraft.com) · Licensed under [**GPL-3.0-or-later**](LICENSE).
