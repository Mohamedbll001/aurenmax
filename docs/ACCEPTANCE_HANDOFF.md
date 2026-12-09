# Sprint 07 acceptance handoff

**December 9, 2026** · Branch `sprint/acceptance-07` · Base `e90a480`

- Started a clean, separate acceptance worktree from the verified integration commit. Read the integration report and handoff, device checklist and scan calibration protocol.
- ADB listed no connected devices. Physical acceptance is blocked. M22 remains withheld.
- Reviewing onboarding writes, calendar rollover, photo history and Coach output before implementing targeted fixes.

## Remediation checkpoint

- Onboarding now returns a localized retryable storage failure after its transaction rolls back. The app refreshes its local date at foreground midnight and resume independently of the selected tab.
- Timeline reads limited batches of IDs and dates, builds visible rows lazily and reads encrypted images only on explicit photo review or comparison. Saved reports remain selectable by ID when their geometry is unreadable, so the existing confirmed delete path can erase them.
- Coach buffers complete replies before display or storage. The thinking state, cancellation, retry, deadline and response-size cap remain active.
- Running regression coverage for database rollback, midnight, lazy history and deletion, and Coach buffering.

## Test and device checkpoint

- Live origin confirmed the integration base at e90a480. No device is attached.
- The first focused run passed the midnight, paginated timeline and unreadable-record deletion cases. It exposed a retry-message placement issue and an outdated Coach test assumption. Moved retry feedback inline and updated the test to close the simulated stream before expecting a reply.
- Added a reproducible device run for every acceptance area to the device checklist. Full Flutter verification and the signing matrix are running.

## Software verification checkpoint

- The full suite passed 269 tests after the retry-message fix. Added a direct v1/v2 reader regression and reran analysis, formatting and the complete suite.
- Both host scripts passed, with 16 capture and 30 reminder assertions. The signing matrix rejected missing credentials and built the internal debug APK. Continuing the internal release-mode and disposable signing checks.
- A second ADB listing found zero devices. Camera, runtime, notification, accessibility and on-device privacy checks remain blocked.

## Final verification

- Formatting checked 186 files with no changes. Final analysis reported zero issues and all 270 Flutter tests passed. The v1 and v2 records remain compatible with the new reader.
- Both internal APKs built and passed package and certificate verification. Release mode omits internet permission and keeps backup exclusions. The production signing matrix passed all rejection cases and verified a disposable positive fixture, which was removed.
- The [Sprint 07 report](SPRINT_07_REPORT.md) records exact APK hashes and results. The [device checklist](DEVICE_TEST_CHECKLIST.md) has reproducible steps for the blocked physical run. M22 remains withheld.
