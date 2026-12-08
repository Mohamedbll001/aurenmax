# Sprint 05B — Face analysis and commercial quality

**December 8, 2026** · `sprint/scan-review` · Base `b1a565e`

Sprint 05A at `fd1501e` was reviewed as context from the dedicated scan worktree. Its changes were not integrated into this branch. M22 approval remains withheld.

## Technical audit and changes

| Area | Finding and outcome |
| --- | --- |
| Capture and orientation | CameraX binds a front preview and in-memory JPEG capture to the activity lifecycle. The app closes each `ImageProxy` and applies its reported rotation to the bitmap before inference. The two passes remain because contour mode can return just the dominant face. The first pass no longer requests unused landmarks. Measured latency, preview-versus-still framing on OEM cameras, sensor rotation and recovery from stalled callbacks need hardware checks. [CameraX rotation](https://developer.android.com/media/camera/camerax/orientation-rotation) · [ML Kit Android face detection](https://developers.google.com/ml-kit/vision/face-detection/android) |
| Quality and head pose | Both dimensions must meet ML Kit's published 200×200 pixel recommendation for front-face contours. The existing framing, lighting, blur and pose limits are carried forward as heuristics. Frontal measurement rejects non-finite pose and rechecks pose on the contour pass. A timed-out shutter retains its in-flight guard until native work concludes or the view closes. Host tests cover dark, bright, clipping, low detail, valid samples and pose boundaries. RGB brightness and the edge proxy still need calibration across devices and skin tones. [ML Kit input guidance](https://developers.google.com/ml-kit/vision/face-detection/android) |
| Geometry | The former measurement helper mixed pixel minima with geometry. The new helper uses an eye-centred and eye-scaled coordinate frame, checks polygon integrity and verifies eyes are inside the contour. It levels roll and expresses height, eye-centre distance and lower contour width relative to the detected midface width. Left/right contour difference uses each slice's own width as the denominator. The lower slice samples 77% of the outline height, as in the original classifier. It describes a silhouette width, not a jawbone angle. |
| Confidence and missing points | Leaving out the widest middle section must preserve a single heuristic shape match. Overlapping rules and unstable matches produce an uncertain label. Optional brow-line and nose-base landmarks enable two vertical spans relative to brow-to-chin height. A missing or inconsistent optional point leaves both spans unavailable. The report communicates landmark coverage and retains distances for a usable contour even when shape is uncertain. No calibrated confidence percentage, hairline estimate or 3D reconstruction is offered. |
| Encrypted photos and saved reports | Capture, transfer and review use memory. A user-confirmed save writes two AES-256-GCM files to the no-backup app vault with a separate Android Keystore key and authenticated filenames. The vault now refuses key creation if it cannot check for existing files. Existing pending-row recovery, deletion and scan cooldown remain active. V2 geometry is stored in the existing encrypted JSON column. V1 saved results remain readable and are labelled as using the original method. Raw points are not stored with the derived ratios. |
| Local recommendations | The appearance report keeps conditional hairstyle, beard, and glasses experiments. It now lets the user choose a focus, including an option based on their own beard growth, a grooming habit or a skincare step. The skincare action opens the existing morning/evening routine. Photos are not used to infer skin conditions, beard growth or fit. The four supported locales show the new coverage and guidance copy. |

The ratios describe one accepted image. Eye-line leveling does not correct perspective, head yaw or pitch. The side photo is for visual comparison. A closer photograph or another lens can change projected proportions independently of the subject. [Short-distance portrait projection study](https://pmc.ncbi.nlm.nih.gov/articles/PMC5876805/)

## Actual verification

| Check | Result |
| --- | --- |
| Formatting and localization | Formatted changed handwritten Dart. Regenerated en/fr/ar/es localizations. |
| `flutter analyze --no-pub` | Zero issues. |
| `flutter test --no-pub --reporter expanded` | **249 passed, 0 failed.** Includes seven new geometry/adapter tests and three new report widget tests. |
| `tool/test_capture_checks.sh` | **16 Android capture assertions passed** on the host JVM. |
| `tool/test_reminder_clock.sh` | **23 host assertions passed** from the scan branch's Sprint 04 base. Sprint 05A's additional assertions live on its own branch. |
| `flutter build apk --flavor internal --debug --no-pub` | Built `build/app/outputs/flutter-apk/app-internal-debug.apk` (229,353,667 bytes). The APK declares `com.aurenmax.ai.internal`. |
| Android hardware | ADB listed no connected devices. CameraX, ML Kit inference, Keystore recovery, screen-capture protection and repeatability still need physical verification. |

The synthetic geometry tests cover known ratios, asymmetry, reflection, scale, translation, in-plane rotation, degenerate contours, eye placement, missing landmarks, uncertainty and stored payload versions. They establish deterministic behavior on fixtures. They do not establish the accuracy of the detector or the meaning of small changes between photos.

## Changed files

- `lib/features/scan/domain/face_geometry.dart`, `lib/features/scan/data/android_face_capture.dart` and `test/features/scan/face_geometry_test.dart` cover geometry and the channel contract.
- `android/app/src/main/{java,kotlin}/com/aurenmax/ai/scan/` contains the native capture, quality and vault changes. `tool/android/CaptureChecksTest.java` and `tool/test_capture_checks.sh` exercise the native heuristics.
- `lib/features/scan/presentation/appearance_cards.dart`, `test/features/scan/appearance_report_test.dart` and `lib/l10n/` cover the report and translations.
- Updated the device checklist and project records. Added the sprint handoff, calibration protocol and private report proposal.

## Remaining issues and next steps

1. Run the internal APK on several Android phones. Record repeatability, accept/reject rates, practical latency and vault behavior. Review low-light, motion and perspective cases before tuning thresholds or presenting any measurement trend. [Physical calibration protocol](SCAN_CALIBRATION_PROTOCOL.md)
2. Review the new Arabic, French and Spanish copy with native speakers. In hardware testing include RTL, large text and accessibility.
3. Review a richer private report with the owner. Prioritize fitting and style experiments, user-authored preferences, and habit progress. The proposal covers Beauty Score feasibility and wellbeing risks. Numerical attractiveness rankings require an explicit specification revision and product approval. [Commercial proposal](PRIVATE_APPEARANCE_REPORT_PROPOSAL.md)
