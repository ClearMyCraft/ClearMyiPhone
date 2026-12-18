## Summary

<!-- Briefly describe what this PR changes and why. Link related issues (e.g. "Closes #12"). -->

## Testing

- [ ] `swift test --parallel` passes with zero warnings
- [ ] `./scripts/build_ios.sh` succeeds for Simulator and Device
- [ ] Verified in `--demo` mode on Simulator (or on an iPhone running iOS ___)

## Screenshots

<!-- For UI changes, add before/after screenshots taken in `--demo` mode. -->

## Safety Checklist

- [ ] Photo/video deletions use iOS Recently Deleted confirmation, and Contacts merges save a `.vcf` backup first
- [ ] Best Shots and Protected Vault items are never pre-selected for deletion
- [ ] 100% on-device — no analytics, telemetry, or network calls were added
- [ ] `CHANGELOG.md` updated under **Unreleased** (if user-facing)
- [ ] I agree to license my contribution under GPL-3.0-or-later
