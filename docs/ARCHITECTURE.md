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
