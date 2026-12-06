# Sprint 03 — Security, safety and stability

**December 6, 2026** · `sprint/commercial-mvp` · Base `83a7007`

Sprint 03 closes M22 wellbeing guardrails and the two reminder defects found in
the pre-sprint review. It also prepares owner-supplied release signing without
creating or committing credentials. Physical Android acceptance and
native-speaker review remain open; no device test result is claimed.

## Delivered

| Area | What changed | Tests |
| --- | --- | ---: |
| M22 scan guardrails | Schema v8 `wellbeing_flags`; blocked scan attempts recorded locally; three distinct attempts in 24 hours raise one `scan_frequency` flag; Scan shows a pause card instead of the start action until dismissed | 12 |
| M22 coach guardrails | New `distress` concern; broader crisis, distress, restrictive, appearance, rating and medical phrases for en/fr/ar/es and Latin-letter Darija; local flags for matched concerns | 5 |
| Wellbeing support | Offline, localized support screen reachable from Scan, Me and Coach; crisis reply and coach footer link to it | 2 |
| Reminder quiet hours | A reminder exactly 60 minutes before quiet start is rejected; default wind-down moves to 20:30 to stay valid with 22:00 quiet hours | 2 updated |
| Reminder timezone | The next phone-local instant is preserved with `TZDateTime.from`; failed IANA lookup falls back to the device's whole-hour offset instead of UTC | 7 |
| Release signing | Gradle reads owner-supplied `android/key.properties`; otherwise release keeps the debug signer for internal builds and is explicitly not publishable | build check |
| Documentation | README rewritten; handoff, progress, blockers, changelog, decisions, architecture and a physical device checklist updated | n/a |

## Wellbeing design

- `WellbeingFlagKind` has stable storage keys: `scan_frequency`,
  `restrictive_language`, `distress`. Severity is 1–3 and is never shown as a
  number. The table has a check constraint on both values.
- `WellbeingDao.ensureOpen` keeps at most one unresolved flag per kind.
  `resolve` dismisses the scan check-in. Flags live in the encrypted database
  and do not affect XP, streaks, ranks or any score.
- Scan attempts are deduplicated by 30 minutes and bounded to ten. The attempt
  log and threshold logic are pure functions in
  `features/wellbeing/domain/wellbeing_rules.dart`.
- The coach records a flag for crisis (distress, severity 3), distress (2),
  appearance distress (1) and restrictive language (2). The immediate
  safeguard remains the deterministic reply and the local resources screen;
  the flags preserve context for future follow-up without sending data away.
- The resources screen contains emergency, trusted-person, professional, food
  and body-image, and everyday guidance. It is static and works offline. It
  does not claim to diagnose or treat anything.

## Reminder fixes

- **Quiet hours:** `QuietHours.blocks` now rejects `untilStart <= 60`. An
  inexact alarm scheduled exactly one hour before quiet start could arrive at
  the first quiet minute. The default wind-down time is 20:30 so the default
  configuration remains valid.
- **Timezone:** `resolveLocalTimeZone` uses the FlutterTimezone identifier when
  valid, then a whole-hour `Etc/GMT±N` zone from the device offset, then UTC.
  `nextZonedInstant` converts the phone-local `DateTime` with
  `TZDateTime.from`, which preserves the absolute instant even if the bundled
  timezone database disagrees. Fractional-offset zones without an identifier
  still fall back to UTC; this is documented as a limitation.

## Release signing

- `android/app/build.gradle.kts` loads `android/key.properties` when present
  and creates a `release` signing config. Without the file it uses
  `signingConfigs.getByName("debug")`, preserving local release builds.
- `android/key.properties.example` contains placeholders only.
  `android/key.properties`, `*.jks` and `*.keystore` are git-ignored.
- No keystore, password or key was generated, read from the owner, or
  committed. The release APK built in this sprint is debug-signed:
  `apksigner` reports `CN=Android Debug`. It is not publishable.

## Encryption, migration and vault review

- The database key is validated as 64 hex characters before use. The executor
  applies `PRAGMA key`, refuses to continue if SQLite3MultipleCiphers is not
  active, then authenticates with a `sqlite_master` query before Drift
  migrates. Wrong or missing keys leave the original file untouched. No key or
  user data is logged.
- Schema v8 is additive. A v7 database opens, keeps existing settings and
  gains `wellbeing_flags`; a DAO migration test covers this path.
- The photo vault uses AES-256-GCM with a dedicated Keystore alias, a
  versioned header and a 12-byte nonce, filename AAD, bounded file sizes,
  strict 32-hex IDs, `AtomicFile` writes and deletion checks. Interrupted
  writes are recovered by removing pending rows and files. Key creation is
  refused when vault files already exist without a key. No change was needed.
- Files remain under `noBackupFilesDir`; Android backup is disabled. Physical
  Keystore behavior is still unverified on hardware.

## Final verification

- `dart format` ran on changed handwritten Dart files.
- `flutter analyze --no-pub` → no issues.
- `flutter test --no-pub` → **223 passed, 0 failed** (baseline 197, +26).
- `flutter build apk --debug --no-pub` → `app-debug.apk`, 231,159,872 bytes.
- `flutter build apk --release --no-pub` → `app-release.apk`, 96,325,050 bytes,
  built in 54.0 s with the debug fallback signer. `apksigner` confirms
  `CN=Android Debug`.
- `adb devices` had no connected device. No camera, Keystore, notification,
  share-target or RTL acceptance was performed on hardware.

## Tests added or updated

- `test/features/wellbeing/wellbeing_rules_test.dart`: flag keys, attempt
  threshold, dedupe, rolling window, log bound, serialization.
- `test/core/database/wellbeing_dao_test.dart`: one open flag per kind,
  resolving one kind, re-raising after resolution, v7→v8 migration.
- `test/features/wellbeing/wellbeing_screen_test.dart`: offline content and
  Arabic RTL.
- `test/features/scan/face_scan_test.dart`: three blocked scans raise one
  check-in flag; Scan shows the pause card and restores the start action after
  dismissal.
- `test/features/coach/coach_rules_test.dart`: multilingual crisis, distress,
  restrictive, rating output and ordinary-question tables.
- `test/features/coach/coach_controller_test.dart`: safety replies create one
  local flag and never call the model.
- `test/features/reminders/local_time_zone_test.dart`: identifier, offset
  fallback, UTC and instant preservation.
- `test/features/reminders/reminder_models_test.dart`: inclusive quiet-hours
  boundary.

## Open items

1. **Physical Android acceptance** — run
   [the device checklist](DEVICE_TEST_CHECKLIST.md) on at least one phone.
   Nothing in section 4 or the camera/Keystore sections has been verified.
2. **Native-speaker and specialist review** — the new wellbeing, emergency and
   distress copy is assistant-written. Review en/fr/ar/es and Darija before
   release, with a qualified reviewer for the crisis and food text.
3. **Production signing** — the owner must supply an upload keystore and
   `android/key.properties`. Until then the release APK is debug-signed.
4. **Production AI, billing and accounts** — deliberately not implemented.
   Release builds continue to use template fallbacks.
5. **Physical reminder delivery** — timezone changes, Doze, reboot and
   quiet-hours delivery still need a phone.

## Recommendation

The scan check-in, coach safety paths and reminder fixes are ready for the
physical acceptance pass. Do not publish or start closed testing until section
4 of the device checklist, native-speaker review and owner-supplied signing are
complete.
