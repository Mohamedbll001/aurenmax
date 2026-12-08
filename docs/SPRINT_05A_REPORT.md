# Sprint 05A — Security and validation

**December 8, 2026** · `sprint/security-review` · Base `b1a565e`

M22 approval remains withheld. The dedicated security worktree started clean. This review covers all 16 remediation commits from `d48ed42` through `b1a565e` against the Sprint 03 findings and Sprint 04 remediation scope.

## Review findings and changes

| Area and commits reviewed | Independent result |
| --- | --- |
| Quiet hours, timezone and reminder settings — `f03f7e4`, `d0db222` | Flutter sends a wall time and quiet-hours policy. Android uses device timezone rules, skips gaps and takes the first occurrence in an overlap. Reapplication filters invalid schedules without rewriting stored choices. The receiver rejects stale dates, second-overlap instants and disallowed delivery times. Added host tests that isolate lateness from quiet hours, midnight rollover, equal endpoints and daytime boundaries. No reminder scheduling code changed. |
| Coach safety — `67ef8f6`, `20182a1`, `7d5d5bc` | **High — fixed.** Common explicit under-18 disclosures missed the local rule. A later neutral prompt could reach inference after an adults-only reply. Added English, French, Spanish, Arabic and Moroccan Darija variants with counterexamples for ages of other people, adult ages and quantities. A one-bit restriction stays in the encrypted chat settings until the chat is cleared. A crisis response retains priority. Legacy chats can activate the restriction from a recognized disclosure in the existing recent-history window. |
| Context and harmful replies — same Coach commits | **Medium — fixed for reproduced cases.** Filtering now consumes the user turn after its first assistant message so an extra or orphaned reply cannot enter context under that turn. Added validation for direct harmful eating imperatives and one direct appearance-rating form, plus a streamed regression for a harmful continuation. Tests preserve ordinary meal and habit advice and keep recognized unsafe turns out of later requests. These phrase checks cover known cases. |
| Signing — `bc45fde`, `d737aa3` | Production release requires a private key and the expected SHA-256 certificate fingerprint. Internal variants use the separate `com.aurenmax.ai.internal` ID and a development certificate. **Medium — CI setup fixed.** The platform at API 37 is packaged as `platforms;android-37.0`, as verified in the installed SDK metadata. The workflow now requests that identifier. |
| Encrypted v9 and simultaneous writes — `e2bcaee`, `47d7ad6`, `5630402`, `95a242e` | Verified the SQLite partial unique index and atomic maximum-severity upsert. The strengthened encrypted migration fixture uses the app's production opener, checks seeded rows in all 12 pre-existing non-wellbeing tables, retains all five seeded wellbeing records and verifies that severity, age and ID decide which row remains open. A direct duplicate insert fails. Simultaneous DAO requests at expiry create one fresh flag and retain its highest new severity. The runtime uses a single app database executor. |
| Scan dismissal and cooldown — `dcaddb6`, `79ad641`, `b115caa` | Tests confirm dismissal consumes the old qualifying attempts, three new qualifying attempts can reopen a check-in and the 24-hour scan-save cooldown survives dismissal. Scan algorithms were outside the scope of this review's changes. |
| Retention, deletion and encryption — `8a43340` | Confirmed the 24-hour scan and seven-day Coach flag retention limits at their exact cutoffs. Startup and resume apply retention. Clear chat removes Coach-derived flags and the new chat restriction. Delete wellbeing history leaves the scan cooldown intact. The host suite again exercised wrong-key preservation, database/WAL/journal encryption and the confirmed vault reset. The retention policy runs at startup and resume using the device clock. A clock rollback can postpone expiry of future-dated flags. |
| Sprint evidence — `b1a565e` | Reproduced the Sprint 04 baseline and replaced general device instructions with repeatable release/internal install, upgrade, timezone, power and Coach procedures. [Device checklist](DEVICE_TEST_CHECKLIST.md) |

## Automated verification

| Check | Result |
| --- | --- |
| Clean base, before changes | Flutter analysis found zero issues. All **239** Flutter tests passed. |
| Final Dart formatting | Seven changed Dart files checked, zero required reformatting. |
| Final `flutter analyze --no-pub` | Zero issues. |
| Final `flutter test --no-pub --reporter expanded` | **248 passed, 0 failed.** Includes nine new tests across Coach and wellbeing. |
| Focused database tests | **14 passed**, including the encrypted upgrade, exact cutoff and concurrent escalation. |
| `tool/test_reminder_clock.sh` | **30 assertions passed** on the host JVM, including Casablanca, New York, Adelaide and Kathmandu. |
| Internal debug and release-mode APKs | Both built and passed certificate and package checks as `com.aurenmax.ai.internal`. Debug APK was 202,487,441 bytes. Release-mode APK was 95,063,226 bytes. The release-mode manifest has backup disabled, both backup exclusion rules and no internet permission. |
| `tool/check_android_signing.sh` | Exit 0. Production rejected missing credentials, the wrong fingerprint and a debug certificate with a matching fingerprint. A matching disposable non-debug certificate signed the production fixture under `com.aurenmax.ai`. The fixture APK was removed after verification. |

## Changed files

- Coach rules and controller — `lib/features/coach/{application/coach_controller,domain/coach_rules,domain/coach_safety}.dart` and `test/features/coach/coach_{controller,rules}_test.dart`.
- Database and reminder verification — `test/core/database/{wellbeing_dao,wellbeing_migration}_test.dart` and `tool/android/ReminderClockTest.java`.
- CI and acceptance — `.github/workflows/android-signing.yml`, `docs/DEVICE_TEST_CHECKLIST.md`, `docs/CODEX_HANDOFF.md` and this report. Project records document the scoped Coach restriction and M22 status.

## Remaining evidence for M22

- ADB listed no connected devices. The encrypted in-place upgrade, Keystore behavior, backup and device transfer, scheduled reminder delivery under Android power modes, and device-specific camera and scan acceptance still need a physical run.
- Native speakers should review Arabic, Darija in both scripts, French and Spanish, with a qualified reviewer for the crisis and restrictive-eating copy. Explicit self-disclosure is a limited local signal. The chat restriction is not independent age verification, and deleting a chat removes that local state.
- Owner upload-key verification and a hosted run of the signing workflow remain pending.
- A GitHub dry-run push returned exit 128, `fatal: could not read Username for 'https://github.com': terminal prompts disabled`. From an authenticated terminal, run `git push --set-upstream origin sprint/security-review`.
