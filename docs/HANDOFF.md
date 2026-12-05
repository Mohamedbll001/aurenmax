# AurenMax — AI Collaboration

Last updated: 2026-12-05

**Roles.** Claude = main developer (writes code, runs milestones, updates docs). ChatGPT = second collaborator: architecture review, planning, security audits, business strategy. ChatGPT cannot see the repo: the owner pastes this file (plus docs/DECISIONS.md when needed). Claude updates this file after every session.
**Project.** Privacy-first AI self-improvement coach, Android only, Flutter. applicationId `com.aurenmax.ai`, v1.0.0+1. Spec: `docs/BLUEPRINT.md`. Rules: `CLAUDE.md`.
**Hard rule.** Free MVP: $0 until launch. No Firebase, RevenueCat, cloud or servers (M25-M27 skipped). Play account ($25) only at M30-M31.

## Current milestone
M10.5 (localization en/fr/ar/es) is committed. Next planned: M11 Coach memory. Nothing new started yet.

## Completed work
- M0-M7: setup, dark theme, navigation (5 tabs), bundled fonts, encrypted Drift DB, onboarding + 18+ age gate + consent log, Today plan, streaks/XP/levels/achievements, water and sleep trackers (schema v4).
- M8: local reminders (max 2/day, quiet hours, inexact alarms, permission primer). Emulator-tested only.
- M9: AI provider abstraction + Ollama (dev AI on the PC).
- M10: coach chat with encrypted history and safety rules.
- M10.5: localization setup and language picker (en, fr, ar, es).
- Design mockups (Home, Scan, Results, Coach) exist as a Claude artifact.

## Remaining tasks
1. M11 coach memory, M12 AI plan generation.
2. Face scan (M13-M17), progress and skin (M18-M21), wellbeing guardrails (M22), nutrition/workouts/body (M23-M24).
3. Before launch: native-speaker review of translations (consents and safety texts first); decide the production AI path after real-phone tests.
4. M29 polish and accessibility, M30 store assets and legal, M31 closed testing, M32 production.

## Technical decisions
- Flutter, Riverpod 2.6, go_router 14 (StatefulShellRoute), Drift 2.35. Feature-first folders, pure Dart logic in domain/ with unit tests.
- DB encryption: SQLite3MultipleCiphers via build hooks (SQLCipher package is end-of-life). Random 256-bit key in Android Keystore. App refuses an unencrypted DB. allowBackup=false.
- Fonts bundled (offline-first): Plus Jakarta Sans, Space Grotesk. Dark-first design, violet accent.
- Reminders: inexact alarms, max 2/day, quiet hours 22:00-08:00, all OFF by default.
- compileSdk 37 (needed by flutter_local_notifications 23).
- Reminders can arrive up to ~1 h late (inexact): times less than 60 min before quiet hours are rejected; wind down defaults to 21:00.
- AI: provider interface. Ollama is dev-only (debug builds, local/private addresses only, cloud models refused). Default model `qwen3:8b`, thinking off. Production AI is undecided.
- Coach chat: history encrypted on the phone. The crisis check does not depend on the model (a safety net, not a full detector).
- Languages: en, fr, ar (RTL), es. Darija is not a UI language. Unsupported phone language falls back to English. Arabic uses the system font.
- Full list: `docs/DECISIONS.md` (D1-D13).

## Known bugs
- Android emulator (Pixel_7, API 35 `sdk gphone16k`) often turns off or loses connection: start with `flutter emulators --launch Pixel_7 --cold`.
- Notifications and coach-over-LAN not tested on a real phone (phone is at home).
- Harmless warning in builds: "SDK XML version 4" (Android tools versions).
- Darija in Latin letters is unreliable with the local models (qwen3:8b, gemma4:12b).
- gemma4:12b is OOM-killed on the 14 GB dev laptop next to the emulator.
- `timezone` package data can differ from the phone (seen with Morocco's 2026 GMT change): reminders use the phone clock.
- Translations (en/fr/ar/es) were written by the assistant and are not reviewed by native speakers.

## Latest test results
- `flutter analyze`: No issues found.
- `flutter test`: 134 passed.
- `flutter build apk --debug`: OK.

## Questions for ChatGPT
1. DB encryption design (Keystore key, hex PRAGMA key, no backup): any gaps?
2. Coach safety rules (M10): are they enough for a body-image app (minors, eating-disorder signals, medical claims)?
3. Ollama on the dev PC reached from the phone/emulator: security of exposing it on the LAN, and what the production AI path should be at $0.
4. Face scan (M13+): consent, retention and Play Data safety declarations for face data.
5. Arabic (RTL) and French/Spanish quality: how to review translations cheaply.
6. Google Play policy risks for an appearance/wellness app with AI advice.
7. When to add monetization given the $0 backend rule.

## ChatGPT feedback
_(empty. Paste feedback here; Claude triages it before coding.)_

## Next approved task
None approved yet. Proposed: ChatGPT reviews D10-D13 and the coach safety rules; then M11 (Coach memory).
