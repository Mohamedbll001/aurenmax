# Physical Android scan calibration

**Sprint 05B · Pending device acceptance**

Use a disposable internal install and adults who consent to the test. Keep real photos on the test phone. Record only the build hash, conditions, rejection reasons and aggregated measurements. Keep participant identities, raw landmarks and individual photos out of Git, issue trackers and logs.

## Setup

```bash
adb devices -l
flutter build apk --flavor internal --debug --no-pub
sha256sum build/app/outputs/flutter-apk/app-internal-debug.apk
adb install -r build/app/outputs/flutter-apk/app-internal-debug.apk
adb shell pm path com.aurenmax.ai.internal
```

Record the device model and Android version, front-camera lens, orientation, approximate camera-to-subject distance, lighting setup and whether glasses or facial hair obscure landmarks. If possible, keep the phone at eye level on a stand and mark distance on the floor or table. Lock the lighting arrangement and expression for the reference captures. Run with network disabled to exercise the bundled detector.

## Capture and quality matrix

| Case | Procedure | Evidence |
| --- | --- | --- |
| Permission and lifecycle | Deny once, grant in system settings, reopen, background during capture, and enter again. Rotate the device before the front and side shutters. | Preview comes back, each shutter completes or reports a recoverable failure, pixel orientation is correct, and a timeout does not start competing captures. Closing and reopening the scan view should recover from a stuck camera callback. |
| Front and side reference | Use even light, neutral expression and the guide. Save a frontal photo and a guided turn. | In memory review precedes saving. Only the front photo provides measurements. The side photo remains a visual reference. |
| Framing and face count | Try off-centre, too close, too far, then one other consenting adult entering the frame. | The flow rejects inadequate framing or multiple detected faces. Record the actual reason, including a generic detection failure when appropriate. |
| Light and focus | Change only one condition at a time using dim light, direct glare, backlight or deliberate motion. Restore even lighting between cases. | A rejected photo supplies no measurements. Record false accepts and false rejects under each condition. Do not infer quality across skin tones from a single device or person. |
| Pose and occlusion | Tilt in plane, turn left and right, pitch up and down, cover the brow or nose, or wear reflective glasses. Repeat the frontal reference. | Frontal yaw/pitch can fail the pose gate. A missing required contour or eyes rejects the capture. A supported outline with unavailable optional landmarks omits the vertical spans. The app explains the available coverage. |
| Stability | Use the same consenting adult, same phone, distance, light and expression. Repeat on subsequent eligible days. Repeat this setup on each test phone before varying one condition. | Record accepted report version, contours/vertical-landmark coverage, shape category, ratios and shutter-to-result time. Compare per-person variation across sessions and devices. Retain the app's normal scan cooldown. |

## Vault and privacy checks

- Review captures, then leave without saving. No report should appear in history and no new app-vault photo files should exist.
- Save a full capture, reopen the report and reboot. Verify both angles, coverage, and the before/after screen when two saved dates exist. Try a screen capture on each sensitive view.
- Confirm a debug-only app-sandbox inspection shows two encrypted files per saved scan. Use the display and file counts as evidence. Keep file contents, identifiers and keys off the host.

  ```bash
  adb shell run-as com.aurenmax.ai.internal ls no_backup/scan-photos | wc -l
  ```

- Cancel deletion and verify the photos remain. Confirm deletion and verify both files and the history entry disappear. Repeat a complete local vault reset with disposable app data and verify the old photos are unavailable.
- Exercise actual Android backup or device transfer using the separate privacy checklist. The APK manifest and host tests are only supporting evidence. [Device checklist](DEVICE_TEST_CHECKLIST.md)

## Reporting repeatability

Record accepted and rejected attempts, landmark coverage, within-person spread of each ratio, change in shape category, and time from shutter to result. Review results across devices, lighting conditions and a varied group of adult participants before tuning any gate. Record opt-in test conditions separately from aggregate numbers. Device-specific failure patterns or unstable results should block claims about precision or accuracy until the thresholds and repeatability have been independently reviewed.

| Date / APK hash | Device / OS | Conditions | Acceptance / reason | Coverage / ratio spread | Latency | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| | | | | | | |
