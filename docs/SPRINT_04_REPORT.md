# Sprint 04 — Remediation and release readiness

**December 8, 2026** · `sprint/remediation` · Reviewed base `d48ed42`

M22 approval remains withheld. The branch contains the remediation and local verification evidence for an independent review. Physical Android acceptance, native-speaker review and owner signing remain open.

## Findings and fixes

| Finding | Status | Root cause and remediation |
| --- | --- | --- |
| P1.1 Quiet hours | Implemented. Android power-mode acceptance pending. | Previously stored settings could bypass validation, and time checks happened before Android delivered the alarm. Startup, package replacement and each reapplication clear or filter invalid schedules while preserving preferences. Native delivery checks the current quiet window, the expected occurrence and its age. It suppresses alarms over 60 minutes late, from a different local date or processed in quiet hours. A reminder exactly 60 minutes before quiet start remains invalid. |
| P1.2 Timezone and DST | Implemented and covered on the host JVM. | Dart and Android could use different zone rules, and a fallback lost fractional offsets. Flutter passes wall-clock minutes without converting them to an instant. Android uses its own timezone database and recalculates after each one-shot alarm, reboot, clock change or timezone change. A gap skips that date, and an overlap uses the first occurrence once. Tests cover Casablanca’s Ramadan transitions, New York, Adelaide, Kathmandu and simulated differing offsets. The device’s installed timezone data determines its results. |
| P1.3 Multilingual Coach safety | Confirmed gaps addressed in tests. Language and contextual model review pending. | Missing Arabic and Latin-letter Moroccan Darija variants could fall through to the model, and flagged messages could appear in later prompts. Deterministic rules run before inference, filter detected unsafe turns and their replies from later history, and reject recognized insults, ratings and harmful advice before displaying model output. Controller tests verify no model call, no later prompt leakage and continued support for benign requests. |
| P1.4 Production signing | Fail-closed behavior verified locally. Hosted CI and owner signing pending. | Production release previously fell back to the debug signer. Gradle disables non-release production variants and requires an accessible private key and matching SHA-256 certificate fingerprint for production. Debug certificates are rejected even when their fingerprint matches. Internal debug and release-mode builds have the separate `com.aurenmax.ai.internal` ID and use the development certificate. CI checks the certificate and package of each locally built fixture APK. |
| P2.5 Wellbeing flag integrity | Implemented and tested against encrypted v8 and concurrent writes. | Application-level checks admitted duplicate open rows. Schema v9 enforces one open row per kind with a partial unique index. An atomic upsert keeps the highest severity. The migration retains all existing rows and resolves duplicate open flags, keeping the strongest one open. Equal-severity ties keep the earliest row, then the lowest ID. |
| P2.6 Scan pause | Implemented and tested independently of cooldown. | Dismissal previously cleared the flag but left qualifying attempts behind. One transaction resolves the flag and clears its attempt history. Three new qualifying attempts can reopen the pause. The 24-hour scan-save cooldown remains in force after dismissal and wellbeing-history deletion. |
| P2.7 Sensitive data lifecycle | Implemented and tested locally. Physical recovery and backup checks pending. | Derived records had no expiry or dedicated deletion control. Scan-attempt history and scan flags expire after 24 hours. Coach-derived flags expire after seven days. Startup and resume apply retention, and new flag writes first remove expired flags of that kind. A confirmed, localized Wellbeing action deletes all derived flags and scan-attempt history. Clearing chat atomically deletes Coach-derived flags. Full vault reset removes the encrypted store and photo vault. |
| P3 Spanish safety and supportive advice | Confirmed cases covered by regressions. | Spanish minute counts could be read as appearance ratings, and incidental food, injury or medical terms could cause refusals. The tests preserve Spanish ten-minute walks, supportive meal advice and ordinary habit questions, alongside checks for crisis intent and explicit severe restriction. |
| P3 UI responsiveness and device validation | Reminder interaction regression verified. Hardware checks pending. | Rapid toggles could open simultaneous permission prompts. The settings controls disable while an update is pending, and a failed update shows localized feedback and reloads stored preferences. A widget test verifies that rapid toggles show one prompt. The device checklist distinguishes debug USB testing from release-mode offline acceptance. |

## Changed files

| Area | Files and commits |
| --- | --- |
| Reminders | `android/app/src/main/{java,kotlin}/com/aurenmax/ai/reminders/`, `MainActivity.kt`, `AndroidManifest.xml`, `lib/features/reminders/`, `test/features/reminders/`, `tool/android/ReminderClockTest.java`, `tool/test_reminder_clock.sh`, `pubspec.yaml` and `pubspec.lock`. `f03f7e4`, `d0db222`. |
| Coach | `lib/features/coach/application/coach_controller.dart`, `lib/features/coach/domain/coach_{rules,safety}.dart`, `test/features/coach/coach_{controller,rules}_test.dart`. `67ef8f6`, `20182a1`, `7d5d5bc`. |
| Android signing | `android/app/build.gradle.kts`, `android/key.properties.example`, `android/.gitignore`, `.github/workflows/android-signing.yml`, `tool/check_android_signing.sh`, `tool/verify_android_signer.sh`, `README.md`. Begins at `bc45fde`. |
| Wellbeing, scan and vault | `lib/core/database/`, `lib/features/wellbeing/`, `lib/features/scan/data/scan_repository.dart`, `lib/app/database_gate.dart`, `lib/main.dart`, and database, scan and wellbeing tests under `test/`. `e2bcaee` through `b115caa`. |
| Localization and documentation | The four `lib/l10n/app_*.arb` files and generated localizations, `docs/{HANDOFF,PROGRESS,CHANGELOG,DECISIONS,ARCHITECTURE,BLOCKERS,DEVICE_TEST_CHECKLIST,SPRINT_04_REPORT}.md`. `git diff --name-only d48ed42..HEAD` lists every changed path. |

## Automated verification

| Check | Actual result |
| --- | --- |
| Dart formatting | Checked 32 changed handwritten Dart files. Zero changed. |
| `flutter analyze --no-pub` | No issues found. |
| `flutter test --no-pub --reporter expanded` | **239 passed, 0 failed.** The pre-sprint suite had 223 tests. Host JVM assertions replace the former Dart timezone adapter checks. |
| `tool/test_reminder_clock.sh` | **23 assertions passed.** Includes quiet-hours boundaries, stale and late alarms, four named zones, DST and fractional offsets. |
| Encrypted schema v8 → v9 | A file-backed fixture recreated the v8 layout and preserved exact seeded rows in all 12 existing non-wellbeing tables. The three seeded wellbeing rows survived, with only the severity-3 row left open. Direct duplicate insertion failed. Separate tests verified concurrent escalation, wrong-key file preservation, and database, WAL and rollback-journal encryption. |
| Internal debug APK | Built `build/app/outputs/flutter-apk/app-internal-debug.apk` (229,310,614 bytes). `apksigner` and `aapt2` verified the development signer and `com.aurenmax.ai.internal`. |
| Internal release-mode APK | Built `build/app/outputs/flutter-apk/app-internal-release.apk` (95,063,226 bytes). It uses the same internal application ID and development signer. The packaged manifest disables backup, references both backup-exclusion rules and omits `INTERNET`. |
| Production signing matrix | Missing credentials, a mismatched fingerprint and a matching debug certificate were rejected. A matching disposable non-debug fixture built and verified as `com.aurenmax.ai`. The fixture APK was removed from build outputs. No owner keystore was used. The scripts passed locally. A hosted GitHub Actions run is pending. |

## Remaining acceptance and blockers

- **Physical Android.** `adb devices -l` listed no connected devices. Run the internal APKs through the device checklist. Prioritize reminders under Doze and battery saver, clock and timezone changes while the app is closed, v8 upgrade with matching test ID and signer, backup and transfer exclusions, Keystore recovery, and camera, accessibility and RTL checks. The receiver checks the time before it posts a notification. Android can still delay or omit delivery. [Device checklist](DEVICE_TEST_CHECKLIST.md)
- **Native-speaker and specialist review.** Review Arabic, Moroccan Darija in both scripts, French and Spanish safety and privacy wording. Include contextual Darija with the development model, as spelling and meaning vary. Have a qualified reviewer assess distress, crisis and restrictive-eating responses. Deterministic tests cover known examples. Broader language understanding and safety performance remain unmeasured. [Blockers](BLOCKERS.md)
- **Owner credentials and hosted CI.** Real upload-key verification and the first GitHub Actions run remain pending. The authenticated push probe exited 128 with `fatal: could not read Username for 'https://github.com': terminal prompts disabled`. The branch can be published with `git push --set-upstream origin sprint/remediation` from an authenticated terminal. [Blockers](BLOCKERS.md#publishing-sprintremediation)

## Evidence for M22 re-review

Review the encrypted migration, uniqueness and deletion tests, the fail-closed signing matrix, the clock policy and the Coach controller regressions against the original findings. Confirm the 24-hour and seven-day retention windows, the skip/first-occurrence DST policy and the physical acceptance gate. No dependent feature work, closed testing or production distribution was started.
