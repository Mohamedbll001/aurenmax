# Sprint 12 integration handoff

**20 December 2026 · `sprint/integration-12` · Internal QA only**

This branch combines Sprint 11A (`d2f118a`) and Sprint 11B (`1696a04`) in a
two-parent merge from the Sprint 09 base (`46e5d1a`). It retains the camera
hotfix, offline report, four tabs, Coach from Home, onboarding and encrypted
Profile settings. See the [Sprint 12 report](SPRINT_12_REPORT.md) for the
verification commands, APK evidence and [21 synthetic captures](screenshots/sprint-12/).
The previous two handoffs describe their individual branches before integration.

## Behavior to verify

1. Complete a task in Today and its corresponding Routine, undo it and reopen
   the app. The plan and score follow current checkboxes. One eligible task
   earns 10 XP once per local date. Rank and weekly XP retain that credit.
2. In Profile check lifetime XP, credited days and both remaining amounts.
   Legend is the final tier in all four languages. Progress and the share
   preview distinguish lifetime rank from the 28-day Auren Score. Sharing
   excludes the nickname, avatar, banner, scan data and measurements.
3. In Community check that the weekly total changes on local Monday. Only
   personal device totals are shown. The proposed server week starts Monday
   at 00:00 UTC and has no live connection or local credit import.
4. Upgrade a disposable encrypted installation on a consenting adult's
   Android device. Check vault access and existing scans, identity presets,
   streak, achievements, reminders, onboarding and navigation after restart.
   Repeat the [camera checks](SPRINT_09_REPORT.md) and verify the native
   share target, TalkBack, reduced motion, large text and Arabic RTL.

## Release status

Host formatting, analysis, 310 Flutter tests, the five encrypted checks,
16 native capture assertions, 30 reminder assertions and four screenshot
tests passed. The internal release APK verified against the expected
development signer for `com.aurenmax.ai.internal`. Compare its
[SHA-256](SPRINT_12_REPORT.md#internal-apk-verification) before device tests.
Physical Android, native-speaker and wellbeing review remain
open under the [device checklist](DEVICE_TEST_CHECKLIST.md). M22 and
production release remain unapproved. Keep public competition, appearance
scoring, billing and Gemini disabled. No merge into `main` is authorized.

---

# Sprint 06 integration handoff

**December 8, 2026** · `sprint/integration-06` · Sprint 04 base `b1a565e`

## Intake

- The integration worktree started clean at the verified common ancestor. Input refs are `origin/sprint/security-review` at `fd1501e`, `origin/sprint/scan-review` at `5c720d6`, and `origin/sprint/ui-polish` at `04d46c4`. The first live GitHub probe failed DNS resolution. These SHAs come from the local remote-tracking refs.
- Read all three Sprint 05 reports and handoffs, `CLAUDE.md`, the blueprint, blockers, device checklist and the private appearance report proposal. Code review and environment setup are underway.
- M22 approval remains withheld. Device acceptance, native-speaker review and owner production signing remain open.

## Review and integration checkpoint

- Reviewed the branch diffs against `b1a565e` and traced Coach safety history, the native capture lifecycle, encrypted photo storage and the updated interaction paths. The risk areas include limited phrase matching, capture calibration and narrow layouts with large text.
- Fast-forwarded `sprint/integration-06` to `fd1501e`. The scan merge overlapped in the changelog. Both Sprint 05 entries were retained, and the device checklist includes the security procedures and scan calibration protocol.
- Resolved Flutter dependencies offline with the committed lockfile. ADB listed zero devices.

## Integrated UI checkpoint

- Reconciled the scan report with the premium panels, legacy and v2 measurement coverage, focus chips, and distinct Today and skincare actions. Kept both branches' widget coverage and exercised the v2 report in Arabic RTL at 320 logical pixels and 200% text scale.
- Resolved all four shared documentation conflicts and assigned separate decision IDs for the Coach restriction and UI system. Regenerated the four localization bundles from the integrated ARB files.
- The focused scan report and UI suite passed 10 tests. Host capture passed 16 assertions and reminder clock passed 30. Full-suite, signing and APK evidence is pending.

## Verification checkpoint

- Recorded the scan merge at `ccebd9f` and the UI merge at `1c66145`. A live GitHub read later confirmed all three source SHAs and `main` at `4f6b191`. The integration branch was absent remotely at that check.
- Fixed the Today task semantics action, the legacy Android splash resource override, and low contrast in shared controls. Added a Coach age-matching counterexample for durations expressed in seconds.
- The first full run found zero analyzer issues and completed with 263 passes and one failure. The new Today accessibility test queried the first task before the lazy list built it. Updated the test to scroll to a specific task before invoking its accessibility action. The signing matrix is running.

## Host verification complete

- The final full run passed 264 Flutter tests with zero analyzer issues. The Today test now scrolls to an identified task, invokes its accessibility action, and closes the test semantics handle. The format check passed on all 186 files.
- The internal debug APK built, declares `com.aurenmax.ai.internal`, and passed the development certificate check. AAPT2 shows one default splash drawable after removal of the Android v21 override. Release-mode verification is running.
- Drafted the commercial findings and expanded the hardware checklist. Device, native-speaker and qualified wellbeing evidence is still pending. [Sprint 06 report](SPRINT_06_REPORT.md)

## Artifact checkpoint

- The focused regression rerun passed 158 tests. The generated localization bundles match all 408 source keys across the four locales.
- Both internal APKs built and had their application ID and development signer verified. The release-mode manifest omits internet permission and retains both backup-exclusion resources. APK sizes and SHA-256 hashes are in the [report](SPRINT_06_REPORT.md).
- The signing script passed the missing-credentials, wrong-fingerprint and matching-debug rejection cases. The matching disposable production signer verified under `com.aurenmax.ai`, and the fixture APK was removed from the output paths. Source, test and artifact checks are complete for publication to `origin/sprint/integration-06`.
- Physical acceptance remains open. Use the internal APKs and record phone, Android version, build hash, locale, text scale and results in the [device checklist](DEVICE_TEST_CHECKLIST.md). M22 and production release remain withheld.
