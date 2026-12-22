---
paths:
  - "Sources/**"
  - "App/**"
  - "Tests/**"
---

# Safety rules

The family-wide standard is [SAFETY.md](https://github.com/ClearMyCraft/.github/blob/main/SAFETY.md). This is how it applies on iOS.

## Preselecting

An item may be selected before the person has looked at it only when losing it would cost nothing.

- Similar photos: only copies that match the kept photo directly and were taken within 10 seconds of it. Groups can chain, so "same group" is not enough.
- A photo without a readable thumbnail (`hasReliableHash == false`) is never a duplicate of anything.
- Never preselect favorites, Protected Vault items, screen recordings, screenshots under 30 days old, videos, blurry shots or Live Photos.

## Removing

- Every change to photos, files, contacts or calendars needs an explicit yes. Photos get Apple's own prompt; everything else needs an alert that says what cannot be undone.
- Photos go to Recently Deleted. Files go to the Recovery Quarantine, which stays on disk until the person empties it.
- When an option to remove originals is off, the originals stay exactly as they were.
- Never replace an original with a copy that is not smaller.
- iOS grants access to a picked folder, not to the files in it. Wrap file work in `withPickedFolderAccess`.

## Contacts

- Save the `.vcf` backup first. It cannot hold notes, because Apple does not let the app read them, so say so before merging.
- A shared phone or email is not proof of the same person; the names must fit too.
- Carry every field over with its label. Restore only the contacts that are missing.

## Restoring

- Never overwrite a file that already exists at the original path.
- Mark an entry as restored only when all of its files came back.

## Demo mode

Demo mode shows sample data and must leave no trace: no writes to the history, trends, contact backups, reminders or settings of the real app.

## Honest numbers

- Count space as freed only after the original is gone.
- Never present a guess as a measurement. iOS does not tell apps the size of System Data.
- If a scan covers only part of the library, say how much.

Every rule above has a test in `ClearMyiPhoneSafetyRegressionTests.swift` where Core can check it. Add one when you add a rule.
