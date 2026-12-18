# Appearance scoring review

**Sprint 09 • Owner review only • No scoring change approved**

## Decision for this release

Keep [D27](DECISIONS.md#d27--ui-acceptance-and-honest-commercial-claims-sprint-07b). Auren Score measures habits. The appearance report describes a single front photo and offers styling ideas. Each percentage names its denominator. Coverage counts the available primary measurements. A larger value carries no reward. There is no hidden composite, public comparison, ranking, percentile, target face or improvement delta.

## What could be measured

| Candidate | Method | Decision |
| --- | --- | --- |
| Data availability | Count valid saved primary fields. V1 has three, v2 has four. Describe optional vertical coverage separately. | Show the count with the word “measures”. It says nothing about accuracy or appearance. |
| Capture reliability | In a separate evaluation, record which quality gates pass and how much each ratio varies under repeat capture. | Keep this as internal aggregate QA. A compliant photo can still be distorted. |
| Personal style fit | A user could mark each suggested look as useful or skip it. Evaluate usefulness only among explicit responses, with no value for missing answers. | Possible future usability study. Current choices simply change examples and steps for this visit. |
| Distance from an “ideal” | A weighted sum of deviations from chosen reference ratios would depend on targets, scaling and arbitrary weights. A percentile would also depend on the reference sample. | Reject. No validated target, population, weights or relationship to personal preference exists for these inputs. |
| Learned ratings | A predictor trained on human ratings would inherit rater, cultural, sampling and image-quality effects. | Reject. No dataset, model, labels, external inference or consent pathway is introduced. |

## Evidence boundaries

The Android bridge sends two eye centres and an outline, with optional brow and nose references. ML Kit exposes 16 points per eye in separate contours. The two centre landmarks alone cannot define the angle between the inner and outer corners of either eye. An experimental projected tilt would need consistent corner identification on both sides, roll correction and explicit rejection for ambiguous corners, occlusion and pose. [ML Kit landmarks](https://developers.google.com/android/reference/com/google/mlkit/vision/face/FaceLandmark) and [contour map](https://developers.google.com/ml-kit/vision/face-detection/face-detection-concepts).

The 36 outline points permit 2D slopes between chosen samples. The outline does not identify the jaw joint, bony jaw corner or depth. A different sample choice, beard or camera position could change an apparent angle. Keep lower contour width and omit jaw angles. Neither angle can be recovered from saved v1 or v2 ratios. The side photo is for visual review only.

Before even considering a new descriptive metric, identify a practical styling decision it improves. Require a named reference frame, reliable extracted points, known-answer synthetic tests for signed angles, mirror swaps, rotation, translation, scale, missing or coincident points and bounded perturbations. Validate on held-out devices against independently marked consenting adult images. A synthetic pass tests arithmetic only.

## Repeatability and fairness

1. Predefine acceptable missingness, within-person variation and subgroup differences for the intended use before seeing results. No such thresholds have been validated for an appearance score.
2. Follow the [calibration protocol](SCAN_CALIBRATION_PROTOCOL.md) across eligible days, retaining the 24-hour limit. Hold device, distance, light, expression and pose constant, then vary one condition at a time. Separate measurement versions.
3. For each ratio report the median absolute within-person difference and the 95th percentile of absolute differences, with sample sizes and participant-level uncertainty intervals. Report shape switches, missing optional data and rejection rates including unsuccessful attempts. Do not convert variation into a person’s progress.
4. Include varied devices, lighting, age ranges among adults, skin tones, face shapes, facial hair, eyewear and hair textures. Use voluntary study information, never infer demographic traits from scans. Compare rejection, coverage and spread within groups. Suppress small cells. Missing or unstable groups block broad claims.
5. Keep identity, photos and raw landmarks out of logs and source control. Use separate consent, retention and deletion rules for any study. No study telemetry ships here.

## Wellbeing and owner decision

Idealized images and social comparison can contribute to body dissatisfaction. The [systematic review of experimental social-media studies](https://link.springer.com/article/10.1007/s40894-022-00179-4) studied other experiences and cannot quantify the effect of this app. In user testing, look for pressure to rescan, shame, interpreting ratios as grades and treating style examples as goals. Stop the experiment if these occur. Keep natural variation visible, allow styles to be skipped and retain check-ins, deletion and cooldown.

**Separate proposal for owner approval** — Authorize a small, voluntary study of whether people understand the report and find their chosen styles useful. Ask what the numbers describe after ten seconds and which next step they would try. Record aggregate answers only. This proposal adds no runtime features or D27 changes. Any future change to D27 would require a separate written decision, product rationale, safety and fairness review, explicit owner approval and a new implementation review. The recommendation remains to exclude attractiveness scoring and public rankings.
