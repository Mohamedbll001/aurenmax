# Sprint 09 · A clearer offline appearance report

**18 December 2026** · `sprint/advanced-report-09` from `sprint/camera-hotfix` at `6048d3f`.

The owner confirmed camera capture and report generation on the **base** APK. Sprint 09 still needs physical acceptance. M22 and production approval remain withheld.

## What changed

- The first screen pairs an illustrated shape estimate with coverage, then shows face ratio, eye spacing, side difference and lower width. A missing legacy value reads “Not saved”. An uncertain result uses open corners in place of a guessed silhouette.
- Short captions explain the numbers. Pose sensitivity, natural variation and the single-photo limitation stay visible. “View details” contains the measurement method, coverage and a proportional brow-to-chin graphic with two text labels when available.
- Tapping a hairstyle, beard or glasses example opens a visual picker. Defaults offer softer lines for square or diamond, fuller sides for oblong and more defined lines for round or heart. Oval and uncertain cases get a general starting set. Users can skip beard or glasses and choose home or salon grooming. The plan always contains three actions. No beard offers the existing skincare routine. Choices last for this report visit and leave saved data unchanged.
- The category drawings are original Flutter paths. The nine illustrative portraits are an original generated sheet packaged in `assets/style_examples.webp`. They use no scan photos. Examples demonstrate styles, with no simulated transformations or predictions. The app adds no model, dependency, network service, billing, subscription or recurring inference cost.

## Pipeline audit

Reviewed [decisions including D27](DECISIONS.md), [Sprint 08](SPRINT_08_REPORT.md), [private report proposal](PRIVATE_APPEARANCE_REPORT_PROPOSAL.md) and [calibration protocol](SCAN_CALIBRATION_PROTOCOL.md) against the Android capture bridge, Dart decoding, geometry, storage, history and report views.

### Capture and concurrent work

The route checks eligibility and permission and requests secure-window protection. CameraX uses the activity lifecycle, front selector, `COMPATIBLE` PreviewView, surface provider and a stream-state gate in a Flutter AndroidView. The foreground preview watchdog covers startup. The hotfix's release shrinker rules retain ML Kit registrar constructors.

A single pending channel result guards the native shutter. The hotfix's 12-second timeout completed this result even though CameraX or detection might still finish later. The 15-second Dart timeout is a separate fallback. The previous UI could immediately submit another capture on that view. This was a code-review finding. No device failure was attributed to it.

A timed-out native view now refuses captures. Either timeout takes Flutter to a fresh preview retry, rechecking eligibility and permission, keeping the accepted front photo in memory and waiting for streaming again. A busy check covers two taps before Flutter rebuilds. A synchronous CameraX start exception also clears the pending request. Late callbacks still check request identity, so they cannot complete a later request. A timeout does not guarantee immediate cancellation of detector work. Logs contain no photo or measurement payloads.

### Input and arithmetic

An upright capture passes single-face, size, centering, pose, lighting and focus gates. Front face size must reach 200 × 200 pixels. The front yaw limit is 11°, side yaw magnitude is 28–55°, pitch is limited to 14° and roll to 12°. The second, front-only contour pass supplies 36 outline points and two eye centres. The optional brow reference averages the two lower eyebrow contour means. The nose base is a separate optional landmark. The side photo remains a visual reference.

`FaceGeometry` v2 validates the polygon, centres on the eye midpoint, levels the eye line and scales eye distance to one. Horizontal intersections at 28%, 42%, 55%, 67% and 77% of outline height give signed endpoints L and R, with width w = R − L. W is the greatest of the three middle widths. H spans outline top to chin.

| Display | Existing calculation | Interpretation |
| --- | --- | --- |
| Face ratio | H / W | Outline height relative to sampled middle width |
| Eye spacing | 1 / W | Distance between eye centres as a share of W |
| Side difference | Mean of abs(R + L) / w over five sections | Difference between left and right extents in this photo |
| Lower width | w at 77% / W | Relative width of the lower outline |
| Details only | (nose y − brow y) / (chin y − brow y) and its complement | Shares of the brow-to-chin span, excluding hairline |

The optional references must be finite, inside the contour and in the expected order. Percentages for the two spans round together to 100%. Shape uses existing height, upper and lower width heuristics. It requires one matching rule and agreement when replacing W with the median middle width. Coverage counts available fields. It cannot establish accuracy. The synthetic suite checks known ratios, transformations and reflection, ambiguous shape, invalid contours and missing landmarks.

V1 stores the first three measurements and shape. Its side differences use a common width. The app reads the saved values directly and identifies the earlier method. V2 requires lower width and permits missing vertical data. Neither version stores raw coordinates. No schema migration or recomputation occurs. Neither canthal tilt nor anatomical jaw angles have adequate supporting landmarks in the current payload. See [feasibility and separate owner proposal](BEAUTY_SCORE_SPEC.md). Auren Score remains habit-based.

### Storage and presentation

`ScanRepository` serializes writes and rechecks the 24-hour saved-scan cooldown inside the reservation transaction. A pending row becomes ready after encrypted vault storage. Recovery handles incomplete rows. History requests metadata by batch and decodes the selected report by ID. `SavedScanScreen` retains secure-window handling, delayed photo reads on review, memory-image eviction and deletion of unreadable reports. The updated `AppearanceCards` and `AppearanceMeasurements` consume saved geometry alone. Encrypted database, vault, deletion, check-ins and comparison logic are unchanged.

## Verification

| Check | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 192 files checked, 0 changes |
| `flutter analyze --no-pub` | No issues |
| `flutter test --no-pub --concurrency=2 --reporter expanded` | Final run passed all 284 tests, 0 failures, 0 skipped |
| `tool/test_capture_checks.sh` | 16 native assertions passed |
| `tool/test_reminder_clock.sh` | 30 native assertions passed |

The initial full run caught an unlocalized multiplier and a literal image path in presentation code. The multiplier now comes from the translations and the atlas uses an AssetImage. The localization baseline was unchanged.

The report tests cover v1, partial and full v2, rounded complementary spans, shape uncertainty, all four preferences, three actions and the skincare destination. The picker passed Flutter's labeled and Android tap-target guidelines at 320 logical pixels with 200% text in English, French, Arabic and Spanish. Arabic directionality is asserted. A separate synthetic render at 375 logical pixels was inspected with the bundled fonts, icons and illustrations. These checks do not measure reading speed or physical TalkBack behavior. Camera widget tests use a fake platform view. Native scripts exercise quality gates and reminder time logic, outside the CameraX runtime.

## Internal release

`flutter build apk --flavor internal --release --no-pub` succeeded. Use the final rebuild after the translation fix.

| Artifact | Verified value |
| --- | --- |
| Local APK | `build/app/outputs/flutter-apk/app-internal-release.apk` |
| Application | `com.aurenmax.ai.internal` · `1.0.0+1` |
| Size | 95,918,944 bytes · 95.92 MB · 91.48 MiB |
| APK SHA-256 | `a33566f32afeceeddf21cc52852223133a7aab4755bc4da4681df4f7ada89bad` |
| Internal development signer SHA-256 | `9cbe6fb1b3361450aef28439b13871c6dbb7f57df473ec4517de2cab03bcaa45` |

`tool/verify_android_signer.sh` confirmed the expected internal certificate and application ID. Manifest inspection confirmed backup disabled, both exclusion resources present and no INTERNET permission or debuggable flag. The APK contains the 215,034-byte sheet and the existing face detector libraries. DEX inspection confirmed public no-argument constructors for CommonComponentRegistrar, VisionCommonRegistrar and FaceRegistrar after shrinking. The Java native-access warning during the build and signature check was nonfatal. These are static artifact checks. The existing internal version number is unchanged, so identify this build by SHA-256.

## Physical acceptance still required

1. On a consenting adult's test phone, upgrade the internal installation with `adb install -r build/app/outputs/flutter-apk/app-internal-release.apk`. Keep the previous app data. Verify the build hash. Open v1 and v2 reports offline, expand details, review both photos, restart and check the same reports again.
2. After the normal cooldown, verify front preview, permission recovery, pause and resume, quick double taps, side capture, review and save. If a timeout occurs, check that Retry creates a working preview and preserves the accepted front photo. Confirm the next save is blocked for 24 hours.
3. Test screenshot blocking and Recents, deletion of a disposable test report and offline use. Keep real photos and landmarks off issue trackers. If camera problems recur, collect only filtered camera status lines and the build hash.
4. Check all four languages with native speakers, including Arabic reading order, TalkBack, large text, narrow screens, sheet dismissal and all style changes. In a ten-second first-use check, ask what the shape means, what one percentage measures and which action the participant would try. Watch for confusion between coverage and ratings.
5. Follow the calibration protocol across phones and eligible days before making repeatability claims. Shape rules and style examples are broad heuristics. A single front projection cannot establish depth, clinical accuracy, hair texture, growth, fit or attractiveness.
