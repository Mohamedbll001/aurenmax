# Sprint 08 owner handoff

**December 9, 2026 · `sprint/integration-08` · Internal Android testing**

Start with `app-internal-release.apk` for the everyday offline acceptance run. Use `app-internal-debug.apk` for USB-only local Coach tests and for the debug-to-release-mode upgrade. Both show up as **AurenMax Internal** and use the same internal application ID and development signing certificate. [APK sizes, hashes and signing evidence](SPRINT_08_REPORT.md#apk-and-signing-evidence)

## Install on a test phone

1. Use an authorized Android phone at API 24 or newer with a disposable profile. Choose the APK in `build/app/outputs/flutter-apk/` and check its SHA-256 against the Sprint 08 report before transferring it to the phone.
2. Open the APK in the phone’s Files app. If Android asks, temporarily allow that file manager to install unknown apps, then tap **Install** or **Update**. Turn off that permission afterward.
3. Open **AurenMax Internal**. Complete setup with a synthetic adult profile. Grant camera and notification permissions only for the relevant cases below.
4. For the upgrade test, install debug first, create test data, then install release mode as an update. If Android reports a signature conflict, stop and check the installed build and signer. Uninstalling or clearing app data erases the local test data.

With USB debugging enabled on the test phone, the same installation can be done from the workspace. Use the serial printed by `adb devices -l` and select the APK for the run.

```bash
adb devices -l
sha256sum build/app/outputs/flutter-apk/app-internal-*.apk
adb -s DEVICE_SERIAL install -r build/app/outputs/flutter-apk/app-internal-debug.apk
adb -s DEVICE_SERIAL install -r build/app/outputs/flutter-apk/app-internal-release.apk
```

## Physical-device acceptance checklist

**Status at handoff:** pending. The Sprint 08 ADB listing returned no attached devices. Run the checklist on a small or low-end Android phone and a mid-range phone. Include Android 11 and Android 12 or newer for splash and startup checks where available. Use synthetic data, consented captures and disposable fixtures. Keep photos, private data and keys on the test device. Record skipped or blocked cases with the reason and keep the production installation separate.

### Install, onboarding and daily flows

- [ ] **A1 · Fresh install and startup.** Open each APK from the launcher. Check the internal label, icon and splash in system light and dark modes. Measure cold start and time to the usable Today screen separately.
- [ ] **A2 · Onboarding and rollback.** Check a birth date just below the 18+ cutoff, then complete setup with an eligible date, choices and consents. With a prepared disposable write-failure fixture, confirm the localized retry preserves choices, a second tap cannot duplicate writes and retry creates one setup record and opens Today. Record fixture-dependent evidence separately.
- [ ] **A3 · Midnight and resume.** Set local time to 23:59 on the disposable phone. Leave Progress or the skincare routine open until midnight, then open Today. Verify the date, refreshed daily plan and water total. Repeat while backgrounded and resume. Leave a task detail open over midnight and verify marking it done credits the original date once. Restore automatic time settings.
- [ ] **A4 · Upgrade.** Create a plan, routine, water/sleep history, XP, chat and a saved scan in debug. Install release mode as an update and verify those records, locale, consent and reminder settings. Separately run the encrypted v8-to-v9 fixture upgrade with a matching internal ID and signer, and verify legacy duplicate flags leave the strongest active. [Encrypted-upgrade procedure](DEVICE_TEST_CHECKLIST.md#encrypted-v8-upgrade)

### Camera, photo history and privacy

- [ ] **B1 · Capture quality.** Deny camera permission, then allow it in Android settings. Try low light, glare, motion, near/far framing, multiple faces and incorrect poses. Check rejection without measurements, front-camera rotation, recovery after rejection and successful front and side capture. Record shutter-to-result time and threshold observations. [Scan calibration protocol](SCAN_CALIBRATION_PROTOCOL.md)
- [ ] **B2 · Saved reports and repeatability.** Open legacy and v2 saved reports; check coverage labels, optional spans, localized numbers, the one-photo scope, measurement caution and styling notes. Use the styling and skincare focus actions. Repeat consented captures across skin tones and phones under controlled pose, lighting and distance on eligible days. Record landmark availability, ratio spread and uncertainty wording. [Scan calibration protocol](SCAN_CALIBRATION_PROTOCOL.md)
- [ ] **B3 · Photo history.** On a disposable fixture with over 25 scans, scroll through the first page, tap **Load older scans**, verify the scroll position and select a pair across batches. Check the slider and both saved angles. Confirm the timeline stays responsive before opening a report’s photo review or selecting a comparison. The host fixture verifies lazy vault reads and legacy/v2 compatibility.
- [ ] **B4 · Secure window.** Attempt an Android screenshot, screen recording and Recents preview while capture, the saved photo view and comparison display private images. Verify content is protected. Back out to a nonsensitive screen and confirm normal screenshot behavior returns. Repeat after rapid navigation and background/resume.
- [ ] **B5 · Individual erasure.** Cancel a scan deletion and confirm it remains. Confirm deletion and verify both encrypted angles are gone, other saved scans still open and the cooldown persists. With a disposable malformed-geometry fixture, verify the report still offers the confirmed erase action for that scan.
- [ ] **B6 · Keystore, backup and reset.** Reboot with saved chat and scans and verify the encrypted data reopens. On a disposable fixture, check missing-key recovery and cancellation. Exercise device transfer and backup restore with test data. Confirm an explicitly approved disposable reset returns to setup and clears database files and sidecars, photos, photo key, scan history, wellbeing signals and scheduled reminders. [Privacy and recovery procedures](DEVICE_TEST_CHECKLIST.md#2-privacy-encryption-and-recovery) · [Reproducible security procedures](DEVICE_TEST_CHECKLIST.md#sprint-05a-reproducible-security-procedures)

### Reminders, offline use and Coach

- [ ] **C1 · Reminder timing.** Test permission granted, denied and re-enabled. With quiet hours starting at 22:00, confirm 21:00 is rejected and 20:30 is accepted. An older enabled 21:00 reminder should retain its setting, show as paused and stop its old alarm after upgrade. Verify quiet-hours suppression, late delivery handling, airplane mode, battery saver, Doze and rescheduling after reboot. Record scheduled local time, actual time and disposition for every occurrence.
- [ ] **C2 · Timezone and DST.** Change the clock and time zone while closed and repeat with the app open. Test DST gap and overlap in New York and Casablanca, plus fractional offsets in Adelaide and Kathmandu. Confirm the gap skips the missing time and the overlap uses the first occurrence once. Check Arabic layout and English fallback for an unsupported OS language. [Reminder boundary and power-mode steps](DEVICE_TEST_CHECKLIST.md#reminder-boundaries-zone-switches-and-power-modes)
- [ ] **C3 · Offline release mode.** Enable airplane mode, disable Wi-Fi and unplug USB. Exercise Today, trackers, routines, Progress, photo history, Scan, appearance advice, Wellbeing and Free/Premium. The app should work locally and show the unavailable Coach composer with access to offline support.
- [ ] **C4 · Debug Coach over USB.** With an approved local Ollama setup and synthetic prompts, check normal reply, Thinking, Stop before completion, Retry, timeout, chat clear and draft preservation across tabs. Confirm incomplete text never appears or enters history. Use the existing host fixtures for deliberately split unsafe output and confirm it is replaced before display, storage or later model context. [Local Coach procedure](DEVICE_TEST_CHECKLIST.md#local-coach-safety)
- [ ] **C5 · Wellbeing and data lifecycle.** Run the guarded scan-attempt and cooldown checks, pause/dismissal/expiry, support routes, synthetic multilingual Coach and local flag lifecycle on disposable data. Verify that clearing chat removes only its derived flags and that clearing wellbeing history preserves existing scans and the cooldown. Have native speakers and a qualified wellbeing reviewer check the guidance. Record evidence for M22 review. [Wellbeing cases and synthetic prompts](DEVICE_TEST_CHECKLIST.md#4-m22-wellbeing-guardrails)

### Accessibility, commercial UI and performance

- [ ] **D1 · Locales and layout.** Open English, French, Arabic and Spanish. On a narrow screen, check 160% and 200% text, Arabic RTL, gesture and three-button navigation, keyboard insets and system font rendering. Exercise setup, Today, Progress, Scan, saved report and comparison, Coach, Me, theme preview and Premium preview. Verify five reachable tab targets and selected states.
- [ ] **D2 · TalkBack and reduced motion.** Check focus order and announcements for task completion, tab selection, loading, metrics, progress, photo review, compare slider, confirmed deletion, achievements, share and support. Check focus return from sheets and the keyboard. Enable reduced motion and verify that the score ring and progress bars update without animation.
- [ ] **D3 · Habits, sharing and Premium.** Check XP, streak, rank, completion badges, achievements and the empty state. Confirm scans leave the habit score unchanged. Share a synthetic habit card to a disposable local target and inspect the PNG for the intended habit fields and the absence of photos, measurements and nickname. Check the Free current-plan badge, Premium unavailable label and return action, with no price or purchasing entry point.
- [ ] **D4 · Runtime.** Measure cold launch, time to usable Today, shutter-to-result, and frame timings for scrolling, paging and comparison on both phones. Record memory before opening history, during comparison and after closing. Use a separate internal profile-mode run for Flutter frame traces. [Runtime procedure](DEVICE_TEST_CHECKLIST.md#runtime-measurements)
- [ ] **D5 · Marketing gate.** After device acceptance and owner review, prepare consented or synthetic demo captures consistent with the privacy policy and secure-window behavior. Keep claims about offline use, camera and accessibility tied to recorded evidence. [Sprint 07B marketing plan](MARKETING_ASSETS_PLAN.md)

## Result record

Copy a row for each case and variant. Capture date, phone model and Android build, APK SHA-256, app locale, text scale, observed result, and redacted timing or notes. Use **Pass**, **Fail** or **Blocked** and include reproduction steps for failures.

| Case | Date | Phone / Android | APK SHA-256 | Locale / text scale | Result | Observation / measurement |
| --- | --- | --- | --- | --- | --- | --- |
| | | | | | | |

**M22 and production release remain withheld.** This handoff covers internal testing. Owner upload signing, hosted signing evidence, language and qualified wellbeing reviews, and device-dependent marketing claims remain pending. [Sprint 08 report](SPRINT_08_REPORT.md)
