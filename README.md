<div align="center">

<a href="https://clearmycraft.com/clearmyiphone">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/banners/clearmyiphone-hero-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="docs/brand/banners/clearmyiphone-hero-light.png">
    <img alt="ClearMyiPhone — Free, open-source iOS photo declutterer, burst deduplicator & Downloads cleaner in Swift 6" src="docs/brand/banners/clearmyiphone-hero-dark.png" width="100%">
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

**ClearMyiPhone** is a free, open-source iOS photo declutterer, perceptual burst deduplicator, and `On My iPhone` Downloads cleaner written in pure **Swift 6** and **SwiftUI** for **iOS 17+**.

Every scan runs **100% locally on-device** with zero network calls or cloud uploads, keeps your sharpest **Best Shot** untouched, and moves cleaned photos safely into **iOS Recently Deleted (30-day recovery)**.

## What's Inside

- **Smart Declutter** — One-tap local `PhotoKit` scan across similar & burst photos, forgotten screenshots & screen recordings, oversized 4K/ProRes clips, blurry/accidental captures, and heavy Live Photos.
- **Perceptual Similarity & Best Shot Engine** — Computes fast 64-bit horizontal gradient difference hashes (`dHash`) with hardware `POPCNT` Hamming clustering and 2D Laplacian edge-variance sharpness ranking so your sharpest frame stays locked as **Best Shot · Kept**.
- **On My iPhone & Downloads Cleaner** — Security-scoped folder scanner with a flash-friendly 3-stage `SHA-256` exact file deduplicator, large archive/media filter (`>= 25 MB`), and stale download detector (`>= 60 days`).
- **Protected Vault** — Persistent exclusion store for `PHAsset` identifiers and file paths so sensitive IDs, boarding passes, receipts, and keepsakes are never flagged again.
- **Honest Storage & Device Health** — Live APFS breakdown of Used space, Immediately Available space, and **iOS Purgeable System Cache** (`important` vs. `opportunistic` capacity), plus Thermal State and Low Power telemetry — zero fake "RAM cleaner" claims.

<table>
  <tr>
    <td width="25%">
      <img src="docs/screenshots/declutter.png" alt="Smart Declutter tab" width="100%">
      <sub><b>Declutter</b> — 5-category media breakdown &amp; glowing scan ring.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/similar.png" alt="Similar burst clusters tab" width="100%">
      <sub><b>Similar</b> — Best Shot (Kept) vs. duplicate burst copies.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/files.png" alt="On My iPhone Files tab" width="100%">
      <sub><b>Files</b> — Downloads &amp; 3-stage SHA-256 deduplicator.</sub>
    </td>
    <td width="25%">
      <img src="docs/screenshots/health.png" alt="Storage Health tab" width="100%">
      <sub><b>Health</b> — APFS purgeable cache &amp; thermal telemetry.</sub>
    </td>
  </tr>
</table>

## Install (.ipa Sideload or Simulator)

1. Download the latest `ClearMyiPhone-*.ipa` (or rolling [**Nightly**](https://github.com/ClearMyCraft/ClearMyiPhone/releases/tag/nightly)) from [**GitHub Releases**](https://github.com/ClearMyCraft/ClearMyiPhone/releases).
2. Install onto your iPhone using [**AltStore**](https://altstore.io), [**SideStore**](https://sidestore.io), [**Sideloadly**](https://sideloadly.io), or **Xcode** (`Window → Devices and Simulators`) signed with your free personal Apple ID.
3. On first launch, grant **Photo Library** access (or tap **Try Demo Library** to explore with synthetic sample data first).

## Build from Source

Requires **Xcode 26** (Swift 6.2+) on macOS — zero XcodeGen, Ruby, or Homebrew dependencies:

```bash
git clone https://github.com/ClearMyCraft/ClearMyiPhone.git
cd ClearMyiPhone
swift test --parallel
./scripts/build_ios.sh
```

This builds both `build/ClearMyiPhone-Sim.app` (`iphonesimulator`) and `dist/ClearMyiPhone.ipa` (`iphoneos`). To launch in a booted iPhone Simulator with synthetic Demo data:

```bash
xcrun simctl install booted build/ClearMyiPhone-Sim.app
xcrun simctl launch booted com.clearmycraft.ClearMyiPhone --demo
```

See [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) for perceptual `dHash`, Laplacian sharpness, and 3-stage `SHA-256` design details.

## Contributing & License

Contributions, bug reports, and new on-device decluttering heuristics are welcome — check out [`CONTRIBUTING.md`](CONTRIBUTING.md) or open an issue.

Part of [**Clear My Craft**](https://clearmycraft.com) · Licensed under [**GPL-3.0-or-later**](LICENSE).
