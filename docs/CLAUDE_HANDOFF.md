# Face-analysis handoff — Sprint 05B

**December 8, 2026** · `sprint/scan-review` · Base `b1a565e`

- Confirmed the dedicated `~/aurenmax-claude` worktree is clean. Sprint 05A at `fd1501e` belongs to a separate worktree and was reviewed as context. No branch integration is required for this work.
- Traced CameraX through two offline ML Kit passes, the Flutter channel, geometry, consent, report, timeline and encrypted photo vault. Pixel minima currently live in both capture and geometry. The eye line levels roll, but a frontal capture cannot correct yaw, pitch or perspective reliably. The existing result has no brow/nose spans or measurement coverage metadata.
- Planned work covers normalized contour geometry and backwards-compatible result serialization, native capture checks, grounded styling/routine choices, synthetic fixtures and calibration procedures. The Beauty Score proposal is research only. M22 remains withheld.

## Geometry checkpoint

- Added dimensionless eye-line alignment and contour validation. Width differences are normalized per section and the shape label must survive removal of the single widest middle section.
- Saved geometry JSON has a v2 format without a database schema change. V1 remains readable. V2 can carry lower contour width and optional visible brow-to-nose and nose-to-chin measurements. The hairline is unavailable.
- Native extraction, report copy and regression tests are next.

## Native and report checkpoint

- The native quality gate now owns the ML Kit contour pixel minimum, rejects non-finite pose, and rechecks the pose on the contour pass. The first face-count pass skips unused landmarks. A timeout no longer permits overlapping captures on the same view.
- The camera build compiled. The focused geometry suite passed seven tests and the native synthetic quality gate passed sixteen assertions. There is no connected physical device.
- The report labels landmark coverage and regional proportions in all four locales. Chosen appearance focus is session-local and skincare opens the existing routine. Final report widget tests and full verification are underway.

## Verification complete

- Final analysis reported zero issues. All 249 Flutter tests, 16 native capture assertions and 23 baseline reminder assertions passed. The internal debug APK built at 229,353,667 bytes and declares the internal application ID.
- The [report](SPRINT_05B_REPORT.md) covers the audit and remaining OEM, lighting, Keystore and repeatability risks. Use the [physical protocol](SCAN_CALIBRATION_PROTOCOL.md) on authorized test devices before accepting camera thresholds. No physical device was attached.
- The [commercial proposal](PRIVATE_APPEARANCE_REPORT_PROPOSAL.md) is ready for product review. It recommends descriptive, private reports and discusses the Beauty Score concept without implementing it. M22 remains withheld.
