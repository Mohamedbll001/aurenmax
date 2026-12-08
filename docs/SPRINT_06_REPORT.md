# Sprint 06 — Integration and product validation

**December 8, 2026** · `sprint/integration-06` · Common Sprint 04 base `b1a565e`

The integrated app is an account-free Android preview for local habits and private appearance reports. M22 remains withheld pending physical Android acceptance and review of the wellbeing copy. Production release approval is withheld.

## Integrated commits

| Order | Input commits | Integration result |
| --- | --- | --- |
| 1 · Sprint 05A security | `d2cec78`, `6493302`, `bb54ff5`, `fd1501e` | Fast-forwarded to `fd1501e`. |
| 2 · Sprint 05B scan | `0d46a13`, `2f870bf`, `7a2befb`, `5c720d6` | Merge `ccebd9f`. |
| 3 · Sprint 05C UI | `04d46c4` | Merge `1c66145`. |

Verified the input tips against GitHub and checked that each descends from `b1a565e`. The original reviews contain branch-specific evidence. [Security review](SPRINT_05A_REPORT.md) · [Scan review](SPRINT_05B_REPORT.md) · [UI review](SPRINT_05C_REPORT.md)

## Source review and conflict resolutions

| Area | Independent findings and integration result |
| --- | --- |
| Coach and wellbeing | Traced the encrypted chat restriction, crisis priority, exclusion of recognized unsafe turns from model context, reply filtering and deletion. The under-18 pattern treated a time under 18 seconds as an age disclosure, which could persist for that chat. Added a duration exclusion and regression case. Phrase coverage remains limited, and ordinary model replies can be shown incrementally before final validation in debug. |
| Signing, retention and reminders | Reviewed the production verification task, separate internal identity, release permission override, version 9 migration, unique open-flag index, retention cutoffs and reminder scheduling. Sprint 05A's additional host coverage and CI platform package identifier survived integration. |
| Capture and vault | Reviewed both detection passes, normalized geometry, the channel payload, save journal and fail-closed vault key creation. Geometry v2 is backward-compatible with v1 rows. A timed-out native operation keeps its in-flight guard until the callback finishes. Closing and reopening the camera remains the recovery path for a stalled callback. |
| Appearance report | Kept the premium hero, badges, spacing, pills and expansion layout. Combined them with legacy and v2 labels, available landmark coverage, optional vertical spans and session-local focus chips. The next action routes to Today or the existing skincare screen according to the selected focus. |
| Appearance report tests and localization | Kept the test cases from both parents. The combined test expands a v2 report in Arabic at 320 logical pixels and 200% text size. Separate tests verify the legacy label, absent vertical spans and the skincare route. Regenerated all four locale bundles from the ARB sources. |
| UI regressions | Restored the Today task row's accessibility tap action and exercised it through Flutter semantics. Improved contrast for primary button labels and tertiary text. Removed the Android `drawable-v21` override that selected a blank splash on supported pre-Android-12 devices. |
| Shared project records | Kept the review history in Architecture, Changelog, Decisions and Progress. Assigned D25 to the Coach restriction and D26 to the UI system. Preserved the security device procedures and scan calibration protocol. |

## Verification

Host toolchain was Flutter 3.47.7, Dart 3.13.5, Android build-tools 36.0.0 and the installed Android Studio JDK. The results below come from the integration worktree.

| Check | Actual result |
| --- | --- |
| `flutter pub get --offline --enforce-lockfile` | Resolved cached dependencies with the committed lockfile. |
| `flutter gen-l10n` | Regenerated English, French, Arabic and Spanish. All four ARBs contain the same 408 message keys. |
| `dart format --output=none --set-exit-if-changed lib test` | 186 files checked, 0 changed. |
| `flutter analyze --no-pub` | 0 issues. |
| `flutter test --no-pub --reporter expanded` | **264 passed, 0 failed.** The final run took 33 seconds on this host. |
| Focused regression suite | **158 passed** across database, Coach, wellbeing, reminders, scan and onboarding. This rerun overlaps the full-suite total. |
| `tool/test_capture_checks.sh` | **16 assertions passed** on the host JVM, including lighting, blur, face size and finite pose. |
| `tool/test_reminder_clock.sh` | **30 assertions passed** on the host JVM, including quiet-hours and late-delivery boundaries, DST gaps and repeated times, and fractional offsets. |
| `tool/check_android_signing.sh` | Exit 0. Verified both internal builds, the three production rejection cases and a matching disposable production signer. |
| Encrypted migration and retention | The production opener upgraded the encrypted v8 fixture to v9. All seeded rows in the 12 pre-existing non-wellbeing tables and all five seeded wellbeing records survived. Duplicate open flags were resolved deterministically. Tests covered concurrent escalation, wrong or missing keys, database/WAL/journal encryption, exact 24-hour and seven-day retention cutoffs, and local deletion. |
| Wellbeing and privacy regressions | Tests exercised cooldown and dismissal, local support, multilingual Coach responses, context exclusion, age-restriction persistence and clearing, unsafe generated reply fallback, and confirmed vault reset. |
| Physical Android | ADB listed zero devices. No hardware result is recorded. |

## APKs and release restrictions

| Build | Workspace path | Exact bytes | APK SHA-256 |
| --- | --- | ---: | --- |
| Internal debug | `build/app/outputs/flutter-apk/app-internal-debug.apk` | 202,543,873 | `71689a57ef5f50ca7d1a821fd58f2138bbb5c53a9950c2fe4b0d3ee2ab9447fc` |
| Internal release mode | `build/app/outputs/flutter-apk/app-internal-release.apk` | 95,294,622 | `deba3cc4ac0edfc4b1c7f9d7fd80e77c826e4ce9fa2880229cd77030f41eb7f3` |

- `apksigner` and `aapt2` verified both APKs as `com.aurenmax.ai.internal`, signed by `C=US, O=Android, CN=Android Debug` with certificate SHA-256 `9cbe6fb1b3361450aef28439b13871c6dbb7f57df473ec4517de2cab03bcaa45`.
- The packaged release-mode manifest omits `android.permission.INTERNET`, sets `allowBackup=false`, and references both backup exclusion resources. `ACCESS_NETWORK_STATE` remains in the packaged permissions. The Coach provider code returns the unavailable provider outside debug mode. The debug manifest includes `INTERNET` for developer inference. Device-level offline behavior and backup and transfer tests remain pending.
- The production signing check rejected missing credentials, a mismatched certificate fingerprint and a debug certificate with a matching fingerprint. It verified the matching disposable non-debug fixture under `com.aurenmax.ai`. The script cleaned up the fixture APK. Owner signing and hosted CI remain open.

## Commercial readiness

Priorities describe impact on an external pilot. P1 gates acceptance, P2 affects a core user flow or trust, and P3 limits refinement or conversion.

| Area | Severity | Evidence and commercial impact |
| --- | --- | --- |
| Onboarding | P2 | Four short steps and local consent support a low-friction first run. The gate checks the full entered birth date, persists the year and an adult-confirmation bit, and handles borderline legacy profiles. A failed database write during profile completion can leave the finish action busy. Recovery at this point needs a user-facing error and retry. The age check relies on self-report. |
| Today dashboard | P2 | The offline plan, water action, task details and completion/XP loop are testable without a model. Date refresh is triggered on app resume. Keeping the app open across midnight can leave Today, routine progress and challenges on the prior day. |
| Face scan and private report | P1 | The two-shot flow has consent, quality checks, a save decision and encrypted storage. Real-camera acceptance, latency, repeatability and lighting or skin-tone bias still need consented device runs. Weak performance here blocks a reliable scan-led pilot. |
| Styling and grooming | P3 | Conditional hair, beard and glasses advice, personal focus and a skincare shortcut give the user a next step. Suggestions are broad and focus resets when a report is reopened. Pilot feedback should establish whether the guidance is specific enough to act on. |
| Rank, XP and challenges | P3 | The ledger and day buckets reward habits. Score and rank use daily plan completion and active days. Day and month boundaries need device validation when the clock or timezone changes. Pair the score with its habit-only description in product copy so users can distinguish it from the private report. |
| Progress and comparison | P2 | The slider uses two actually saved front photos and a secure-window call. Pose, framing and lighting can dominate visual changes. The timeline loads all report rows and eagerly constructs row widgets. A row with unreadable stored geometry is silently omitted and cannot be deleted individually through the timeline. The full vault reset remains available. |
| Premium preview | P3 | Free is the current tier. The planned tier describes value and explains purchase availability. Conversion can be studied through qualitative feedback about richer styling and export before any sales claims. |
| Localization and accessibility | P1 for safety copy, P2 for usability | English, French, Arabic and Spanish bundles are generated. Widget evidence includes narrow RTL, 200% report text and the Today accessibility action. TalkBack, text scaling across device settings, real fonts, right-to-left navigation and human review of privacy and wellbeing wording remain open. |
| Coach and M22 | P1 | Device acceptance must exercise distress, restriction, scan cooldown, support access and derived-data deletion. Synthetic regressions cover known phrases. Human review must assess phrasing and false positives. Release-mode Coach composition is disabled, so the offline product promise should emphasize the habits, style guidance and private report available there. |
| Startup and runtime performance | P2 | Encrypted open and a launch-count write precede the first routed screen. Reports use bounded day ranges, while the history list and comparison image decoding need profiling with a populated vault. No cold-start, frame-time, memory or power measurements on a physical phone are available. |
| Release operations | P1 | Physical upgrade, backup and Keystore results, hardware reminder delivery, and owner upload signing are outstanding. These are required before approval. |

## Beauty Score proposal

The current scan measures projected proportions in one accepted image. Pose, distance and lighting can affect those proportions. A weighted score would encode a subjective preference, with a risk of encouraging repeated appearance checks. The current specification permits descriptive geometry and keeps rank and XP tied to habits. Retain optional proportions, uncertainty and private styling experiments. Any numerical attractiveness ranking would require a separately approved specification and wellbeing, privacy and fairness review. [Private appearance report proposal](PRIVATE_APPEARANCE_REPORT_PROPOSAL.md) · [Blueprint wellbeing rules](BLUEPRINT.md#42-wellbeing-this-protects-your-users-and-your-store-listing)

## Physical-device acceptance checklist

ADB listed zero devices. Record the APK SHA-256, phone model and Android version, locale, text scale, result and reproduction notes for each item. The detailed device checklist defines the expected results. [Device checklist](DEVICE_TEST_CHECKLIST.md)

- [ ] Install both internal modes on a disposable profile. Verify fresh onboarding, exact age boundary, same-ID and same-signer encrypted v8 to v9 upgrade, and retained settings and scans.
- [ ] Test lost-key recovery, reboot, backup and device transfer, secure-window screenshots and recents, scan deletion and full reset using disposable data.
- [ ] On at least two phones including a low-end device, run consented front and side captures across light, pose, motion, occlusion, rotation and diverse skin tones. Record repeatability, coverage, rejection rate and latency. Keep participant photos on their devices. [Calibration protocol](SCAN_CALIBRATION_PROTOCOL.md)
- [ ] Open v1 and v2 saved reports, use each focus action, and compare two saved dates at large text and in RTL. Check slider direction, labels and cleanup when dismissed.
- [ ] Exercise cooldown, check-in, crisis and restrictive-language flows, clear chat and wellbeing history, and confirm the localized offline support paths. Obtain native-speaker and qualified safety review.
- [ ] Test Android 12 and newer notification permissions, quiet-hours boundaries, time and timezone changes, reboot, Doze and battery saver. Record delivered, delayed and suppressed reminders.
- [ ] Check splash below and above Android 12, cold launch, gesture and three-button navigation, keyboard behavior, 48 dp targets, TalkBack and reduced motion. Run Today task and water actions, challenge and XP boundaries, and the Premium preview return action.
- [ ] Measure cold start, frame timing, memory and shutter-to-report latency on low-end and mid-range devices with a populated local vault. Use a profile build and the blueprint's two-second mid-range cold-start target.
- [ ] Install the internal release-mode APK in airplane mode. Confirm offline core flows, disabled Coach composer, unavailable purchasing, and the expected network restrictions.

## Recommended next sprint

Run a physical acceptance and remediation sprint on the internal artifacts. Start with encrypted upgrade and reset, camera repeatability, wellbeing language and TalkBack, then record startup, comparison and alarm behavior on a low-end phone. Triage the observable onboarding, date rollover and vault history issues from those runs. Review M22 only when the named evidence is complete.

## Learning notes

A merge commit records the input branch and the exact result of overlapping changes. An APK can use release-mode compilation while carrying a separate internal package ID and development signer. Host tests establish deterministic behavior for synthetic geometry, time rules and encrypted schema migration. Device runs cover Android lifecycle, camera optics and Keystore behavior.
