# Architecture: AurenMax

## Overview
Privacy-first AI coach using a layered, feature-first architecture.

## Layers
1. **Presentation**: Flutter widgets, Riverpod controllers.
2. **Application**: Use cases (e.g., `RunFaceScan`).
3. **Domain**: Entities, repository interfaces, and safety rules.
4. **Data**: Drift (SQLite + SQLCipher), AI Providers, secure storage.

## AI Design
- **Measure with Code, Explain with LLM**: Deterministic metrics are calculated on-device; the LLM only interprets those metrics.
- **Provider Abstraction**: `AiProvider` interface allows switching between Ollama (dev), on-device, and cloud providers.

## Data Privacy
- **Encrypted Vault**: Photos and the database are encrypted at rest.
- **Local-First**: The device is the source of truth; cloud sync is opt-in only.

## Onboarding (M4)
- `features/onboarding/domain`: `age_gate.dart` (pure functions), `onboarding_constants.dart` (consent types, goals, policy version).
- `features/onboarding/application`: `OnboardingController` (Notifier holding the form state, `complete()` validates then writes consents + profile in one transaction), `onboardingDoneProvider` (reads `onboardingDone` once from the encrypted DB).
- `features/onboarding/presentation`: `OnboardingScreen` (4 steps with AnimatedSwitcher, plus the 18+ blocked view).
- `app/router.dart`: `routerProvider` with `redirect` driven by `onboardingDoneProvider`, `refreshListenable` updated when it changes.
- `app/app.dart`: waits for `onboardingDoneProvider` before building the router.
- Tests use `test/helpers/pump_app.dart` (in-memory DB + fixed clock).
