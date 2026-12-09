# Sprint 08 internal integration report

**December 9, 2026 · `sprint/integration-08` · Internal Android testing**

Sprint 08 integrates the Sprint 07B UI and commercial work into the Sprint 07A acceptance base. The integrated Flutter suite passed **276 tests**. Physical acceptance is pending. **M22 and production release remain withheld.**

## Source review and merge

| Sprint | Verified origin tip | Evidence carried forward |
| --- | --- | --- |
| 07A acceptance and remediation | `origin/sprint/acceptance-07` at `ff87d10` | Onboarding transaction rollback and retry, shared local-day rollover, lazy private scan history, legacy and v2 report reads, unreadable scan erasure, and complete-response Coach validation. The source suite reported 270 passes. [Sprint 07 report](SPRINT_07_REPORT.md) · [Acceptance handoff](ACCEPTANCE_HANDOFF.md) |
| 07B UI and commercial acceptance | `origin/sprint/ui-acceptance-07` at `e17b1ae` | Shared UI and semantics, navigation and rank presentation, habit-only score, appearance report limitations, Free/Premium preview, RTL and reduced-motion checks, and the marketing asset plan. The source suite reported 270 passes. [Sprint 07B report](SPRINT_07B_REPORT.md) · [UI handoff](OPENCODE_07_HANDOFF.md) · [Marketing plan](MARKETING_ASSETS_PLAN.md) |

The common ancestor was `e90a480` from Sprint 06. The merge retains both Sprint 07 tips as parents. Both changelog entries and both decisions entries were kept verbatim. The shared architecture and progress documents include both lines of work. The reports, handoffs and marketing plan remain in the tree.

The ARBs merged without text conflicts. A three-way comparison against both sources verified that the French, Arabic, Spanish and English files retained every valid message, translation, and English metadata entry without duplicate keys. Each locale has **418 messages**, including both Sprint 07A additions and all eight additions from Sprint 07B. `flutter gen-l10n` regenerated the shared localization interface and all four locale bundles.

## Regression review

| Integration boundary | Evidence |
| --- | --- |
| Onboarding and date behind the shared UI | The Sprint 07A state and transaction code carries forward byte-for-byte. The suite exercises a failed setup write and retry, Progress and water rollover, and completing a task that was opened on the previous day. |
| Photo history and redesigned appearance report | Saved reports still resolve by record ID. Both geometry versions, optional measurements, lazy decryption, confirmed deletion for unreadable geometry and secure-window enter/exit calls are covered by the integrated suite. The report shows localized single-photo and styling caveats. |
| Encrypted data, permissions and secure window | The merge retains the Android scan bridge, vault, Keystore, backup rules, and reminder code from the acceptance branch. Host tests exercise encrypted database migration and individual photo deletion. Android screenshot and Recents behavior, Keystore and restore require the physical run. |
| Coach and the app shell | Existing Coach buffering and cancellation tests cover split unsafe output, stopping before completion, and filtered history. The release-mode manifest provides a separate check of the network permission boundary. |
| Commercial UI and accessibility | All six 07B acceptance tests ran, covering narrow navigation targets, Arabic RTL, large text, reduced motion, contrast and the Premium return action. Habit-only sharing and the Free/Premium availability copy carry forward. Physical TalkBack, insets, native sharing and rendering performance are pending. |

The repository comparison verified every file changed by just one source branch against that source. The integration required documentation resolution and localization regeneration. The dependency manifest, lockfile and Android build configuration match Sprint 07A. Scope remained internal, with billing, backend, paid services, Gemini and Beauty Score outside this sprint.

## Host verification

Flutter 3.47.7, Dart 3.13.5, Android Studio JBR 25.0.4.1 and Android Build Tools 36.0.0 were used on this host.

| Check | Actual result |
| --- | --- |
| `flutter pub get --offline --enforce-lockfile` | Passed using the existing lockfile. |
| `flutter gen-l10n` and ARB comparison | Passed. 418 matching message keys in en, fr, ar and es. |
| `dart format --output=none --set-exit-if-changed lib test` | 190 files checked, 0 changes. |
| `flutter analyze --no-pub` | No issues found. |
| `flutter test --no-pub --reporter expanded` | **276 passed, 0 failed, 0 skipped.** |
| `tool/test_capture_checks.sh` | 16 capture assertions passed. |
| `tool/test_reminder_clock.sh` | 30 reminder-clock assertions passed. |
| `adb devices -l` | 0 connected devices. |

## APK and signing evidence

The internal APKs are in `build/app/outputs/flutter-apk/` in the integration workspace. Use the SHA-256 of the exact file supplied for a device run.

| Variant | File | Size (bytes) | APK SHA-256 |
| --- | --- | ---: | --- |
| Internal debug | `app-internal-debug.apk` | 202,560,029 | `5c14241317b5753f31b4bd49c2e2b62e03bf54fdb308e1439aca4ec76d1b63e6` |
| Internal release mode | `app-internal-release.apk` | 95,344,194 | `f4b3353aa29998871d7bc64801ad22f7d58973102fca55055076cddd72e57597` |

Both APKs verified as `com.aurenmax.ai.internal`, version `1.0.0+1`, using APK Signature Scheme v2 and one Android development certificate. The signer’s SHA-256 fingerprint is `9cbe6fb1b3361450aef28439b13871c6dbb7f57df473ec4517de2cab03bcaa45`. The release-mode manifest disables Android backup, points to both backup and transfer exclusion resources, and omits `INTERNET` and `debuggable`. The minimum Android API is 24.

`tool/check_android_signing.sh` exited 0. It rejected missing credentials, a mismatched certificate fingerprint and a matching debug certificate. The matching disposable non-debug fixture signed and verified as `com.aurenmax.ai`, then the script removed the fixture APK and key.

## Outstanding acceptance

| Item | Status |
| --- | --- |
| Android device run | Blocked until an authorized physical device is available. Includes install and upgrade, camera calibration, vault/Keystore and backup, screenshot and Recents protection, alarms, release-mode airplane use, TalkBack and RTL, native sharing and runtime traces. [Owner guide and checklist](FINAL_INTEGRATION_HANDOFF.md) |
| Locale and wellbeing review | Native-speaker review, including Moroccan Darija for Coach, and qualified wellbeing review are pending. Independent acceptance evidence is required for M22. |
| Production and marketing | Owner upload signing and hosted signing CI acceptance are pending, along with approved marketing captures and device-dependent claims. Production release remains withheld. [Marketing plan](MARKETING_ASSETS_PLAN.md) |
