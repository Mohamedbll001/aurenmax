# Sprint 09 handoff

**18 December 2026** · `sprint/advanced-report-09` from camera hotfix `6048d3f`.

Owner confirmed capture and report generation on a physical Android phone for the base build. Sprint 09 device review is pending.

## Audit checkpoint

The front contour and eye centres support four primary ratios in v2. V1 has three. Brow and nose data are optional. The base report hid the numbers and repeated style advice. A timeout could allow another capture on the old native view. See [Sprint 09](SPRINT_09_REPORT.md) for the audit, formulas and device checklist.

## Implementation checkpoint

Implemented the report, four translations, style picker and fresh camera retry. Preferences are session-only. Synthetic preview reviewed with bundled fonts and art. No photo or raw landmark is needed for the report. The [scoring review](BEAUTY_SCORE_SPEC.md) keeps D27 and separates the proposed owner study. No added angles, attractiveness score, new models, service calls or schema changes.

## Verification checkpoint

Formatting checked 192 files. Analysis was clean. After localizing the multiplier and using AssetImage, the final full suite passed all 284 tests. Native scripts passed 16 capture and 30 reminder assertions. The internal release rebuild passed signer, manifest and ML Kit registrar checks.

## Resume here

Use `sprint/advanced-report-09` and the [Sprint 09 device checklist](SPRINT_09_REPORT.md#physical-acceptance-still-required). The local APK is `build/app/outputs/flutter-apk/app-internal-release.apk`, 95,918,944 bytes. SHA-256 is `a33566f32afeceeddf21cc52852223133a7aab4755bc4da4681df4f7ada89bad`. The local synthetic layout preview is `build/sprint09-synthetic-report.png`. Both are build artifacts outside Git.

Owner review is pending for physical acceptance, TalkBack, translation quality, ten-second comprehension and calibration. Keep the cooldown during checks. Do not merge into main or mark M22 or production approved.

---

# Codex handoff — Sprint 05A

**December 8, 2026** · `sprint/security-review` · Base `b1a565e`

- Confirmed the dedicated `~/aurenmax-codex` worktree is clean and contains all 16 remediation commits since `d48ed42`.
- Read `CLAUDE.md`, the Sprint 04 report, blockers and device checklist. Reviewing the native reminder path, encrypted v9 schema, Coach protections and signing from source. Baseline verification is being run from this worktree.
- M22 remains withheld. Physical device and native-speaker results are pending.

## Review and implementation checkpoint

- Reproduced the clean baseline with 239 Flutter tests and zero analyzer issues.
- Coach could miss explicit age disclosures in common forms and send later prompts after an adults-only response. The fix adds bounded multilingual phrase matching, an encrypted chat-local restriction cleared with chat, and keeps crisis guidance ahead of the restriction. Context and output regressions are in progress.
- ADB listed no connected devices. Device acceptance procedures will be provided for a disposable internal install.

## Validation checkpoint

- The focused Coach suite passed 40 tests after the first implementation. Added further age counterexamples and reran the full suite.
- Reused the production encrypted opening path in the v8 fixture and added tie-breaking, simultaneous escalation after expiry and exact retention-cutoff tests. Added JVM checks for late delivery, crossing midnight and the second DST overlap.
- Corrected the Android SDK platform identifier in signing CI to match the SDK package metadata. The local signing matrix is running. The branch push probe returned GitHub authentication error 128.
- Added device procedures for APK identity, a disposable encrypted v8 upgrade, civil-time and power changes, and multilingual Coach flows. Hardware acceptance remains pending.

## Final verification

- Seven Dart files passed the format check. Flutter analysis found zero issues. All 248 Flutter tests, 14 focused database tests and 30 host reminder assertions passed.
- Both internal APKs built and passed their certificate and application ID checks. The signing script rejected the three invalid production cases and verified a disposable matching production signer. The internal release-mode manifest disables backup and omits internet permission.
- The [sprint report](SPRINT_05A_REPORT.md) maps evidence to all 16 commits. The [device checklist](DEVICE_TEST_CHECKLIST.md) records the physical tests that remain. M22 remains withheld pending the required evidence.
