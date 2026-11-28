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

## D5: Database encryption with SQLite3MultipleCiphers
- The blueprint said SQLCipher. sqlcipher_flutter_libs is end-of-life, and drift 2.32+ with sqlite3 3.x supports SQLite3MultipleCiphers through build hooks (pubspec.yaml: hooks.user_defines.sqlite3.source: sqlite3mc).
- The key is 256-bit random, stored in the Android Keystore (flutter_secure_storage). The app refuses to open an unencrypted database.
- android:allowBackup is false so the encrypted database is never restored without its key.

## D6: Age gate uses birth year only
- We store only the birth year (privacy). Rule: current year - birth year >= 18.
- Trade-off: someone turning 18 later in the year can pass up to 12 months early. Accepted for privacy.
- Nothing is written to the database if the user is under 18 or consents are missing.
- Onboarding completion writes 3 consents + the profile in one transaction.

## D7: Daily plan is rule-based and fixed per day
- The plan has 3-5 tasks from templates (lib/features/today/domain), always including water. No AI until M12.
- It is deterministic (goals + date) and rotates daily so the plan does not repeat.
- It is created once per day in `daily_tasks` (UNIQUE date + taskKey). Changing goals affects the next day, not today.
- Template keys are stored in the DB: never rename a key, add a new one instead.
- Schema v2 adds `daily_tasks` (migration `from < 2`).
