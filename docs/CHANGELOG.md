# Changelog: AurenMax

## [1.0.0] - 2026-10-16
### Added
- Initial project setup (M0).
- Project documentation: BLUEPRINT, CLAUDE, PROGRESS, ARCHITECTURE, DECISIONS.
- Base Flutter application structure.

## M4: Onboarding, age gate, consent
- Onboarding flow (Welcome, birth year, 3 consents, nickname + goals) in `lib/features/onboarding`.
- Age gate: birth year only, under 18 sees the "18+ only" screen and nothing is saved.
- Consents are written to `consent_log` (append-only) with `policyVersion` 1.0, in one transaction with the profile.
- `routerProvider` (Riverpod) with `redirect`: onboarding not done goes to `/onboarding`.
- `AurenMaxApp` shows the logo until `onboardingDoneProvider` is known (no flash of /today).
- Tests: age gate, controller, redirect, full UI flow (23 tests total).
