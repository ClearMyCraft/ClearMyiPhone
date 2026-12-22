<div align="center">

<a href="https://clearmycraft.com/clearmyiphone">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/banners/clearmyiphone-hero-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/brand/banners/clearmyiphone-hero-light.png">
    <img alt="ClearMyiPhone — Free, open-source iOS photo declutterer, video compressor & privacy shield" src="docs/brand/banners/clearmyiphone-hero-dark.png" width="100%">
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

**ClearMyiPhone** is a free, open-source iOS storage cleaner, photo declutterer, video compressor, and privacy toolkit written in native Swift and SwiftUI for iOS 17+.

- **100% on-device** — Zero telemetry, cloud uploads, or network calls. Your photos and contacts never leave your iPhone.
- **Honest about iOS** — No fake "RAM boosters" or "battery calibrators". Uses official Apple Photos, Files, Calendar, and Contacts APIs.
- **Recoverable by default** — Deleted photos go to iOS *Recently Deleted* (30-day recovery), cleaned Downloads go to a 1-tap Quarantine, and Contacts always save a `.vcf` backup before merging (iOS does not let apps read contact notes, so those are not in it).
- **6 languages** — Switch live between English, Spanish, German, French, Japanese, and Simplified Chinese.

<table>
  <tr>
    <td width="25%">
      <img src="docs/screenshots/declutter.png" alt="ClearMyiPhone Declutter tab" width="100%">
      <sub><b>Declutter</b> — Smart scan, swipe deck, and video/photo squeezer.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/similar.png" alt="ClearMyiPhone Similar photos tab" width="100%">
      <sub><b>Similar</b> — Keeps your sharpest shot and highlights burst duplicates.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/shield.png" alt="ClearMyiPhone Shield tab" width="100%">
      <sub><b>Shield</b> — Calendar spam, Contacts backup &amp; merge, and EXIF scrubber.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/health.png" alt="ClearMyiPhone Health tab" width="100%">
      <sub><b>Health</b> — "System Data" explainer, storage trends, and schedules.</sub>
    </td>
  </tr>
</table>

## What It Does

- **Smart Declutter & Fast Swipe Deck** — Scans your photo library locally with plain-English safety reasons, plus a swipe-card deck filtered by month, recent photos, similar shots, or screenshots with 1-tap undo.
- **Similar & Burst Photos** — Groups near-identical shots and automatically keeps your sharpest photo locked as **Best Shot** so you only review the extras. Each scan covers your newest 1,800 photos and videos.
- **Video, Photo & Live Photo Squeezer** — Compresses large videos into smaller HEVC files on-device, shrinks oversized PNG/JPEG images without resizing dimensions, and converts Live Photos to full-resolution stills while keeping dates and GPS metadata.
- **On My iPhone Files** — Finds exact duplicate downloads and large stale files inside folders you choose, with 1-tap restore from Quarantine.
- **Privacy Shield** — Spots spam Calendar subscriptions and phishing invites, merges duplicate Contacts after creating a `.vcf` backup, strips GPS/EXIF metadata from photos and PDFs before sharing, and cleans tracking links from your clipboard.
- **"System Data" Explainer & Cleanup History** — Breaks down iPhone's grey "System Data" bar in plain English, shows how much purgeable space iOS reports, tracks what grew since your last scan, and exports cleanup logs.
- **Reminders & Apple Shortcuts** — Optional weekly or monthly reminder notifications, low-storage alerts, and Shortcuts support for the Action Button or Back Tap (never deletes anything unattended).

## Install

1. Download the latest `ClearMyiPhone-*.ipa` (or rolling [**Nightly**](https://github.com/ClearMyCraft/ClearMyiPhone/releases/tag/nightly)) from [**GitHub Releases**](https://github.com/ClearMyCraft/ClearMyiPhone/releases).
2. Install it on your iPhone using **Xcode** (`Window → Devices and Simulators`) or a personal Apple ID `.ipa` signing tool.
3. On first launch, grant **Photo Library** access — or tap **Try Demo Library** to explore every screen safely with sample data first.

## Build from Source

Requires **Xcode 16.2+** (or **Xcode 26**, Swift 6+) on macOS with zero external dependencies:

```bash
git clone https://github.com/ClearMyCraft/ClearMyiPhone.git
cd ClearMyiPhone
swift test --parallel
./scripts/build_ios.sh
```

This builds `build/ClearMyiPhone-Sim.app` (Simulator) and `dist/ClearMyiPhone.ipa` (Device). To launch in a booted iPhone Simulator with synthetic demo data:

```bash
xcrun simctl install booted build/ClearMyiPhone-Sim.app
xcrun simctl launch booted com.clearmycraft.ClearMyiPhone --demo
```

## Documentation & Community

- [Architecture & safety guarantees](docs/ARCHITECTURE.md)
- [Contributing](CONTRIBUTING.md) · [Issues](https://github.com/ClearMyCraft/ClearMyiPhone/issues)
- **Clear My Craft family:** [Mac](https://github.com/ClearMyCraft/ClearMyMac) · [Windows](https://github.com/ClearMyCraft/ClearMyWindows) · [iPhone](https://github.com/ClearMyCraft/ClearMyiPhone) · [Android](https://github.com/ClearMyCraft/ClearMyAndroid) · [clearmycraft.com](https://clearmycraft.com)

Licensed under [**GPL-3.0-or-later**](LICENSE).
