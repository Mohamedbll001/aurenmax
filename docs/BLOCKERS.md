# Sprint blockers

## Publishing `sprint/ai-core`

- **Affected path and operation** `.git/config` houses the HTTPS `origin` remote. `git push --set-upstream origin sprint/ai-core` needs an authenticated GitHub session.
- **Expected** Git publishes the local development branch and sets its upstream.
- **Actual** The authenticated operation could not start. Git reported `fatal: could not read Username for 'https://github.com': terminal prompts disabled` and exited 128. The commits are present locally.
- **Attempted** Ran the push with noninteractive Git. The GitHub CLI is unavailable in this environment.
- **Next step** Run the following from the repository in a terminal with GitHub credentials.

```bash
git push --set-upstream origin sprint/ai-core
```

## Physical Android acceptance and camera calibration

- **Affected code** `android/app/src/main/kotlin/com/aurenmax/ai/scan/FaceCaptureView.kt` (`capture`), `FaceCaptureQuality.kt` (`photoQuality`, `frontGeometry`), and `PhotoVault.kt` (`store`, `read`, `erase`). Flutter coverage uses a simulated camera and photo vault in `test/features/scan/face_scan_test.dart`.
- **Expected** An authorized Android phone appears in `adb devices -l` and can complete the scan and vault checklist under real lighting, camera optics and Android Keystore behavior.
- **Actual** `adb devices -l` printed `List of devices attached` with no entries. The host has no `/dev/kvm`. There was no on-device result to report.
- **Attempted** Compiled CameraX and bundled ML Kit with `:app:compileDebugKotlin`. Exercised rejected and accepted input through Dart and widget tests. Host verification cannot establish camera accuracy, consistency across skin tones, or real Keystore behavior.
- **Next step** Connect authorized Android phones and follow the scan checklist in `SPRINT_02_REPORT.md`. Ask Claude to help calibrate device- and lighting-dependent thresholds against consented test captures if the checklist reveals systematic rejections or unstable geometry.

## Contextual Latin-letter Darija and local inference performance

- **Affected code** `lib/features/coach/domain/darija_reply.dart` (`hasRomanizedDarijaIntent`, `readRomanizedDarijaReply`) and `lib/features/coach/application/coach_controller.dart` (`_reply`).
- **Expected** A practical grounded response or an explicit localized rephrase prompt, with cancellation available throughout.
- **Actual** A previous synthetic contextual sample on `qwen3:8b` hit `TimeoutException after 0:01:05.000000: Future not completed` in the smoke script. The owner confirmed a separate Linux OOM kill of `llama-server`. The smaller model has yet to receive native-speaker evaluation.
- **Attempted** Added an absolute turn deadline and retry, local replies for two clearly matched intents, and rejection of ungrounded, echoed, or off-topic structured replies. Unit and widget tests cover the app behavior. The app treats host failures as inference failures.
- **Next step** Ask Claude and a Moroccan Darija speaker to review contextual cases and alternative spellings with a local 1.7B or 4B model over USB. Use synthetic messages unless the test subject consents.

## Production release signing credentials (Sprint 04)

- **Affected path and operation** `android/app/build.gradle.kts`, task `verifyProductionSigning`, command `flutter build apk --flavor production --release --no-pub`.
- **Expected** A production build requires the owner's upload keystore and its expected SHA-256 fingerprint. The internal flavor remains available for device tests.
- **Actual** The missing-key case fails with `Production signing requires an upload keystore, credentials and SHA-256 certificate fingerprint.` A mismatched fingerprint and a matching debug certificate both fail with `Production signing certificate is debug-signed or does not match the expected SHA-256 fingerprint.` Owner credentials are unavailable in this session.
- **Attempted** The local signing matrix used a disposable test key for the positive case and verified the APK certificate and package. Both separately identified internal builds use the development signer.
- **Next step** When the owner authorizes production work, supply the upload key outside Git and verify the intended signing fingerprint. [Device checklist](DEVICE_TEST_CHECKLIST.md#8-release-and-signing)

## Physical reminder acceptance (Sprint 04)

- **Affected code** `ReminderReceiver.kt` (`onReceive`, `DeviceReminders.deliver`) and `ReminderClock.java` (`next`, `canDeliver`).
- **Reproduction** Run `/home/goblin/Android/Sdk/platform-tools/adb devices -l`, then follow section 5 of the device checklist on an authorized phone.
- **Expected** Reboot, time or timezone changes, DST, and delayed alarms follow the documented wall-time and suppression policy on a device.
- **Actual** ADB printed `List of devices attached` with no devices. Notification delivery under Doze, battery saver or OEM scheduling policies remains unverified on hardware.
- **Attempted** Ran host-JVM clock cases and Flutter tests for legacy settings, native payload and the permission flow. Built Android APKs and inspected their signing and manifest.
- **Next step** Repeat the specified cases on a disposable internal installation and record missed, delayed and suppressed occurrences. [Device checklist](DEVICE_TEST_CHECKLIST.md#5-reminders-and-timezone)

## M22 wellbeing acceptance and native-speaker review

- **Affected code** `lib/features/wellbeing/`, `lib/features/coach/domain/coach_safety.dart`, `lib/features/scan/data/scan_repository.dart`, and the four ARB files.
- **Expected** The scan check-in, distress/restrictive paths and support screen behave correctly with real users and reviewed translations.
- **Actual** Logic and widget tests pass, including multilingual phrase tables. The copy was written by the assistant; no native speaker or clinician has reviewed it. No physical-device run has been performed.
- **Attempted** Added deterministic regression tests for en/fr/ar/es and Latin-letter Darija, encrypted flag storage, scan-attempt thresholds and the offline support screen.
- **Next step** Run section 4 of the [device checklist](DEVICE_TEST_CHECKLIST.md#4-m22-wellbeing-guardrails), then ask native speakers and a qualified reviewer to check the emergency, food and distress copy before release.

## Publishing `sprint/commercial-mvp`

- **Affected operation** Push the development branch through the HTTPS `origin` configured in `.git/config`.
- **Expected** An authorized Git session can publish the branch and set upstream tracking.
- **Actual** The authenticated push probe exited 128 with `fatal: could not read Username for 'https://github.com': terminal prompts disabled`.
- **Attempted** Ran a noninteractive `git push --dry-run origin HEAD:refs/heads/sprint/commercial-mvp`. The local milestone commits remain available.
- **Next step** Run the command below from an authenticated terminal.

```bash
git push --set-upstream origin sprint/commercial-mvp
```

## Publishing `sprint/remediation`

- **Affected operation** HTTPS push to the repository's `origin`.
- **Reproduction** `GIT_TERMINAL_PROMPT=0 git push --dry-run origin HEAD:refs/heads/sprint/remediation`.
- **Expected** An authenticated terminal can publish the remediation branch and set upstream tracking.
- **Actual** Exit 128 with `fatal: could not read Username for 'https://github.com': terminal prompts disabled`.
- **Attempted** Noninteractive dry-run. The remediation commits remain local.
- **Next step** Publish from an authenticated terminal with the command below.

```bash
git push --set-upstream origin sprint/remediation
```
