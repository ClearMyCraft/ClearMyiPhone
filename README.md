<div align="center">

<a href="https://clearmycraft.com/clearmyiphone">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/banners/clearmyiphone-hero-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/brand/banners/clearmyiphone-hero-light.png">
    <img alt="ClearMyiPhone — Free, open-source iOS photo declutterer, HEVC video compressor & privacy shield in Swift 6" src="docs/brand/banners/clearmyiphone-hero-dark.png" width="100%">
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

**ClearMyiPhone** is a free, open-source iOS photo declutterer, hardware HEVC video compressor, perceptual burst deduplicator, `On My iPhone` Downloads cleaner, and privacy hygiene shield written in pure **Swift 6** and **SwiftUI** for **iOS 17+**.

Every scan runs **100% locally on-device** with zero network calls or cloud uploads, keeps your sharpest **Best Shot** untouched, backs up Contacts to `.vcf` before merging, and moves cleaned media safely into **iOS Recently Deleted (30-day recovery)**.

## What's Inside

- **Smart Declutter & Fast Swipe Deck** — One-tap local `PhotoKit` scan plus a silky 60/120fps card-swipe mode filtered by **Month**, **Recent**, **Similar & Bursts**, or **Screenshots** with 1-tap **Undo**, live **Staged Savings** math, haptics, and batch commit to *Recently Deleted*.
- **Hardware HEVC Video Compressor & Live Photo → Still Converter** — On-device `AVAssetExportSession` re-encoding (`1080p HEVC Balanced` & `4K HEVC High Efficiency`, 50–80% smaller) and `PHAssetResourceManager` full-resolution still extraction preserving `creationDate` and GPS `location`.
- **Perceptual Similarity & Best Shot Engine** — Computes fast 64-bit horizontal gradient difference hashes (`dHash`) with hardware `POPCNT` Hamming clustering and 2D Laplacian edge-variance sharpness ranking so your sharpest frame stays locked as **Best Shot · Kept**.
- **Calendar Spam Shield & Contacts `.vcf` Safe Merger** — Local `EventKit` scanner flagging rogue subscribed spam calendars, scareware alerts, and phishing links (plus Safari Web Push hygiene steps), alongside a `Contacts` duplicate merger & incomplete-shell cleaner that **mandatorily saves a timestamped `.vcf` snapshot** before any edit.
- **Privacy EXIF / GPS Scrubber & Tracking-Link Sanitizer** — Local `ImageIO` (`{GPS}`, `{Exif}`, `{TIFF}`, `{MakerApple}`) photo scrubber and `PDFKit` document metadata stripper paired with `ShareLink`, plus 1-tap clipboard URL sanitizer removing `utm_*`, `fbclid`, `gclid`, `igshid`, `si`, `mc_eid`, `_hsenc`, and `mkt_tok`.
- **Downloads Cleaner, Protected Vault & Storage Health** — Security-scoped 3-stage `SHA-256` exact file deduplicator, persistent exclusion vault, and live APFS **iOS Purgeable System Cache** & thermal telemetry.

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
      <img src="docs/screenshots/health.png" alt="Storage Health tab" width="100%">
      <sub><b>Health</b> — APFS purgeable cache &amp; thermal telemetry.</sub>
    </td>
  </tr>
</table>

## Install (.ipa or Simulator)

1. Download the latest `ClearMyiPhone-*.ipa` (or rolling [**Nightly**](https://github.com/ClearMyCraft/ClearMyiPhone/releases/tag/nightly)) from [**GitHub Releases**](https://github.com/ClearMyCraft/ClearMyiPhone/releases).
2. Install onto your iPhone via **Xcode** (`Window → Devices and Simulators`) or any personal Apple ID `.ipa` signing utility.
3. On first launch, grant **Photo Library** access (or tap **Try Demo Library** to explore every tool with synthetic sample data first).

## Build from Source

Requires **Xcode 26** (Swift 6.2+) on macOS — zero external build dependencies:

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

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for perceptual `dHash`, HEVC optimization, `.vcf` contact safety, and `ImageIO` EXIF scrubbing architecture.

## Contributing & License

Contributions, bug reports, and new on-device decluttering heuristics are welcome — check out [`CONTRIBUTING.md`](CONTRIBUTING.md) or open an issue.

Part of [**Clear My Craft**](https://clearmycraft.com) · Licensed under [**GPL-3.0-or-later**](LICENSE).
