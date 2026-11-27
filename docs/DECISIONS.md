# Decisions: AurenMax

## D1: Technical Stack
- **Framework**: Flutter (Android focus).
- **State Management**: Riverpod (testability and modularity).
- **Database**: Drift + SQLCipher (type safety and encryption).
- **Navigation**: go_router (standard for Flutter).
- **Decision Date**: 2026-10-16

## D2: AI Provider Strategy
- **Decision**: Use an interface (`AiProvider`) to decouple the UI from the specific LLM implementation.
- **Reasoning**: Ensures we can prototype with Ollama on PC and switch to on-device or cloud models without rewriting the app.
- **Decision Date**: 2026-10-16

## D3: Free MVP Budget
- **Decision**: Defer Firebase, RevenueCat, and cloud LLMs until post-launch or specific approval.
- **Reasoning**: Maintain $0 overhead during the MVP phase.
- **Decision Date**: 2026-10-16

## D4: Bundled fonts
- Plus Jakarta Sans (body) and Space Grotesk (headings, numbers) are bundled in assets/fonts, not loaded via google_fonts.
- Reason: app must work offline and tests must not need the network. OFL licenses are kept in assets/fonts/licenses.
