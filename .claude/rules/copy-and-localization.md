---
paths:
  - "App/**"
  - "Resources/**"
  - "Sources/ClearMyiPhoneCore/AppLocalizer.swift"
  - "Sources/ClearMyiPhoneCore/DemoLocalization.swift"
  - "README.md"
---

# Text and localization

- Every visible string is an `L10nKey` with a value in all six tables (`en`, `es`, `de`, `fr`, `ja`, `zh-Hans`) and the same `{0}` placeholders. Tests fail on a missing key or a string literal in a view.
- Write what happens to the person's things, in plain words. "The files cannot be restored afterwards" rather than "irreversible operation".
- Buttons name the action ("Backup & Merge"), never "OK".
- Alarm is not a feature. No "threat", "bug" or "critical" unless the app measured it.
- Mark machine-written translations in the pull request so a native speaker can check them.
- Give icon-only buttons an accessibility label, and respect Reduce Motion.
