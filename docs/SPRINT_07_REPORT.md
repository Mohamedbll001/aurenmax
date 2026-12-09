# Sprint 07 — Physical acceptance and remediation

**December 9, 2026** · `sprint/acceptance-07` · Verified integration base `e90a480`

Software remediation is complete. ADB listed no devices on both checks. The internal APKs are for an authorized disposable acceptance run. **M22 remains withheld**, and the branch is pending physical acceptance, language and wellbeing review, and owner signing.

## Fixes and regression evidence

| Area | Change and evidence |
| --- | --- |
| Onboarding writes | Final setup now handles database open/write errors with a localized inline retry message. The form keeps its selections and disables edits and duplicate submission while the write is in flight. A SQLite trigger fails the final settings write after consent/profile inserts, and the widget regression verifies complete rollback followed by a retry that saves one set of consents and routes to Today. |
| Midnight rollover | The app root refreshes the shared local day at midnight and on resume, with a bounded foreground recheck for device time shifts. Progress, routines, trackers, and Today share that date. A task already opened retains its original day for completion. Widget tests cross midnight with Progress active and with a Today detail open. |
| Timeline and photo loading | The history query reads IDs and dates in increments of 25 and the list builds visible rows lazily. Selecting Load older scans expands the metadata window while preserving the scrollable. The comparison picker offers dates in the loaded window and decrypts the two selected front photos. A saved report loads its two angles when photo review opens. Tests use a populated synthetic history and verify that browsing or choosing dates alone does not decrypt photos. |
| Unreadable scan removal | History includes ready records even when their geometry fails to parse. A report selected by ID gives an error message and a confirmed individual delete action. Erase still uses the existing pending-record protocol, removes the target's two files, and leaves other scans and the scan cooldown intact. Widget coverage cancels and confirms deletion of a malformed record. Repository coverage reads both v1 and v2 payloads by ID. |
| Coach output | Plain and structured model output is buffered in memory until the entire reply can be checked. Known unsafe output is replaced locally before display, storage or later prompt assembly. Thinking, Stop, retry, timeouts and the response size cap remain. Stopping discards incomplete output and leaves the question retryable. Controller and widget tests cover partial output, split unsafe replies, cancellation, normal advice and context exclusion. The phrase rules remain a limited safety net. |

The integrated premium components and accessibility paths remain covered by the full suite. A validated scan report still uses the version stored with its original photos. No database schema or dependency update was needed.

## Host verification

| Check | Actual result |
| --- | --- |
| Dependencies and localization | `flutter pub get --offline --enforce-lockfile` succeeded. Localization regenerated and all four locales have the same 410 message keys. |
| Dart formatting | `dart format --output=none --set-exit-if-changed lib test` checked 186 files, 0 changes. |
| Flutter analysis | `flutter analyze --no-pub` reported zero issues. |
| Flutter suite | `flutter test --no-pub --reporter expanded` finished with **270 passed, 0 failed**. |
| JVM assertions | `tool/test_capture_checks.sh` passed 16 assertions. `tool/test_reminder_clock.sh` passed 30. |

## APK and signing evidence

| Build | APK | Bytes | SHA-256 |
| --- | --- | ---: | --- |
| Internal debug | `build/app/outputs/flutter-apk/app-internal-debug.apk` | 202,547,893 | `4475e9f7d878a576ae4fa5825e414b09f494b0fb160706806b3575e749709267` |
| Internal release mode | `build/app/outputs/flutter-apk/app-internal-release.apk` | 95,311,006 | `f9b02f93f10db60fe724420beceda02cf439fd8122e5fce1d96b307db93929cb` |

Both built as `com.aurenmax.ai.internal` and passed package and signer verification with the Android development certificate with SHA-256 fingerprint `9cbe6fb1b3361450aef28439b13871c6dbb7f57df473ec4517de2cab03bcaa45`. The release-mode manifest omits `INTERNET`, disables backup, and references both exclusion rule resources.

`tool/check_android_signing.sh` exited 0. Production builds rejected missing credentials, a mismatched fingerprint and a matching debug certificate. A matching disposable non-debug fixture signed and verified as `com.aurenmax.ai`. The fixture APK was removed after verification.

## Physical checks and release readiness

| Check | Status |
| --- | --- |
| Camera acceptance | Blocked on an authorized phone. Record capture latency, quality rejection, landmark coverage and repeatability with consented captures across devices. [Scan calibration](SCAN_CALIBRATION_PROTOCOL.md) |
| Privacy and Keystore | Blocked. Exercise encrypted upgrade, reboot, recovery, backup/device transfer, screenshot protection, individual erasure and full reset using a disposable test profile. |
| Reminders and offline mode | Blocked. Run quiet hours, DST and power-mode cases, then exercise the release-mode app in airplane mode. |
| TalkBack, RTL and runtime performance | Blocked. Run the focus and scaling checks, measure cold start and profile scrolling, comparison and camera on physical low-end and mid-range phones. |
| Owner and reviewer evidence | Native-speaker and qualified wellbeing review, owner upload signing and hosted signing CI are pending. |

ADB was never used to write to or erase device data. Use the new device-run section to record traceable results by device model, APK hash, locale and text scale. Keep photos and keys on the disposable phone. The branch is ready for an internal device run. M22 and production release remain withheld. [Device checklist](DEVICE_TEST_CHECKLIST.md)

## Changed files

- Onboarding and calendar — `lib/features/onboarding/`, `lib/app/app.dart`, `lib/features/today/` and `lib/features/trackers/application/trackers_providers.dart`.
- Scan history and privacy — `lib/features/progress/presentation/photo_timeline_screen.dart`, `lib/features/scan/{application,data,presentation}/` and the saved-report route in `lib/app/router.dart`.
- Coach and localization — `lib/features/coach/{application,presentation}/` and the four ARBs with generated localized bundles under `lib/l10n/`.
- Regressions — onboarding, Today, trackers through the rollover widget, scan and Coach suites under `test/features/`, plus the shared test harness.
- Acceptance — this report, `docs/ACCEPTANCE_HANDOFF.md`, `docs/DEVICE_TEST_CHECKLIST.md` and project records.
