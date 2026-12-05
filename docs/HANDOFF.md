# AurenMax — AI Collaboration

Last updated: 2026-12-05

**Roles.** Codex implements the sprint. ChatGPT is the architect and final technical reviewer. Claude handles unresolved specialist issues.
**Project.** Privacy-first AI self-improvement coach, Android only, Flutter. applicationId `com.aurenmax.ai`, v1.0.0+1. Spec: `docs/BLUEPRINT.md`. Rules: `CLAUDE.md`.
**Hard rule.** Free MVP: $0 until launch. No Firebase, RevenueCat, cloud or servers (M25-M27 skipped). Play account ($25) only at M30-M31.

## Current milestone
M10.5b and M10.6 are complete on `sprint/ai-core`. M11 coach memory is next in the authorized sprint. [Batch 0 audit](AUDIT_M10_5b.md)

## Completed work
- M0-M7: setup, dark theme, navigation (5 tabs), bundled fonts, encrypted Drift DB, onboarding + 18+ age gate + consent log, Today plan, streaks/XP/levels/achievements, water and sleep trackers (schema v4).
- M8: local reminders (max 2/day, quiet hours, inexact alarms, permission primer). Emulator-tested only.
- M9: AI provider abstraction + Ollama (dev AI on the PC).
- M10: coach chat with encrypted history and safety rules.
- M10.6: full-date adult gate, legacy age recheck, confirmed vault reset, debug loopback Ollama and deterministic multilingual coach safety.
- M10.5 and M10.5b: localized UI, consent, reminder notifications and deterministic crisis copy for en, fr, ar and es. Arabic direction, localized year input and locale persistence are covered by tests.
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
- AI: provider interface. Ollama is dev-only (debug builds, USB loopback or emulator host alias only, cloud models refused). Default model `qwen3:8b`, thinking off. Production AI is undecided.
- Coach chat: history encrypted on the phone. The crisis check does not depend on the model (a safety net, not a full detector).
- Languages: en, fr, ar (RTL), es. Darija is not a UI language. Unsupported phone language falls back to English. Arabic uses the system font.
- Full list: `docs/DECISIONS.md` (D1-D13).

## Known bugs
- Android emulator (Pixel_7, API 35 `sdk gphone16k`) often turns off or loses connection: start with `flutter emulators --launch Pixel_7 --cold`.
- Notifications and USB Ollama remain to be tested on a physical phone.
- Harmless warning in builds: "SDK XML version 4" (Android tools versions).
- Darija in Latin letters is unreliable with the local models (qwen3:8b, gemma4:12b).
- gemma4:12b is OOM-killed on the 14 GB dev laptop next to the emulator.
- `timezone` package data can differ from the phone (seen with Morocco's 2026 GMT change): reminders use the phone clock.
- Translations (en/fr/ar/es) were written by the assistant and are not reviewed by native speakers.

## Latest test results
- `flutter analyze --no-pub` passed with no issues.
- `flutter test --no-pub --reporter expanded` passed all 153 tests for M10.6, including missing key, incorrect key, encrypted WAL and rollback journal, and confirmed reset.
- The previous `flutter build apk --debug` passed. The sprint includes a fresh build after M12.

## Questions for ChatGPT
1. DB encryption design (Keystore key, hex PRAGMA key, no backup): any gaps?
2. Coach safety rules (M10): are they enough for a body-image app (minors, eating-disorder signals, medical claims)?
3. Ollama on the dev PC reached from the phone/emulator: security of exposing it on the LAN, and what the production AI path should be at $0.
4. Face scan (M13+): consent, retention and Play Data safety declarations for face data.
5. Arabic (RTL) and French/Spanish quality: how to review translations cheaply.
6. Google Play policy risks for an appearance/wellness app with AI advice.
7. When to add monetization given the $0 backend rule.

## ChatGPT feedback
### Review 001 (ChatGPT) and Claude triage
Accepted:
1. DB: test wrong-key and missing-key; verify WAL/journal files are encrypted; never log keys or user data; add key-loss recovery (the gate only shows "Try again" today: add an explicit "erase local data and start over" with confirmation).
2. Age gate: birth year alone can admit 17-year-olds. Fix: ask the full date, store only birth year plus an "adult confirmed" flag, discard the day. It stays self-declared, so no "verified" wording. Do this before M11.
3. Safety: deterministic multilingual input and output checks (rankings, extreme diets, diagnoses, appearance-shaming); in-app "report this AI answer" button; schedule before any release (M22 or earlier).
4. Ollama: dev-only. Use `adb reverse tcp:11434 tcp:11434` (localhost over USB) for phone tests; never expose it on the LAN. Retracts the earlier `OLLAMA_HOST=0.0.0.0` tip.
5. Face scan, Play (privacy policy, Data safety, Health apps declaration, AI content reporting), monetization ($0 until the core product is validated, never promise unlimited AI): agreed, already in the plan (M13-M17, M30).
6. Localization: ChatGPT is right. CHANGELOG says "part 1" while PROGRESS said done (Claude marked it from the commit message). Status is UNVERIFIED until every screen is checked in en/fr/ar/es (RTL, overflow, persistence, safety phrases).
Disagreements: none material. Only ordering: age-gate and key-loss fixes go before M11, because M11 stores more user data.

### M10.6 Android device verification

Keep Ollama listening on the development computer's loopback address. Use a local model and connect an authorized Android device by USB.

```bash
adb reverse tcp:11434 tcp:11434
flutter run --debug --dart-define=OLLAMA_URL=http://127.0.0.1:11434
```

On the emulator use the default host alias. On a disposable install, verify recovery confirmation and the age recheck, then verify reminder delivery in each locale. Use the device's backup and transfer test workflow to verify nothing is restored.

### Proposed M11 Coach memory (not started)
- Local, encrypted (same DB), editable, deletable. Schema v5: `coach_memories(id, category, text, enabled, created_at, updated_at)`. Max 30 items, 200 chars each. Hard delete.
- Created only by the user: an "Add memory" form, or "Remember this" on a user message that opens an editable confirmation. No automatic or inferred saving, no LLM extraction in M11.
- Never offer to save crisis, self-harm, eating-disorder or minor-related content. Health items (allergy, condition) only if the user types them; shown with a "sensitive" label; no medical advice.
- Prompt: up to 10 enabled items (max 800 chars) inserted as quoted data in a fixed block, newlines stripped, never as instructions. Chat safety checks still run.
- UI: Me > Coach memory: list, add, edit, per-item "use in chat" switch, delete, delete all (confirm). Included in any "delete all my data" action (to verify it exists). Strings in en/fr/ar/es.
- Tests: DAO, limits, migration v4 to v5, prompt builder with injection strings, delete all, UI flow, RTL.
- Out of scope: embeddings, cloud sync, auto-extraction.
Owner decisions needed: (1) approve manual-only v1; (2) allow user-typed health items.

### Verification results (Claude, read-only checks)
- Localization: each .arb file (en, fr, ar, es) has only 3 keys. About 41 hardcoded `Text('...')` remain in 10 files (me_screen 10, reminders_card 7, coach_screen 7, water_card 4, today_screen 3, onboarding_screen 3, others 1-2), plus snackbars and dialogs. PROGRESS.md was wrong to mark M10.5 done.
- Age gate confirmed weak: `isAdult` is `now.year - birthYear >= minimumAge`, so some 17-year-olds pass.
- No logging of keys, PRAGMA or passwords found in lib/.
- Tests unchanged: analyze clean, 134 tests passed.

### M10.5b Batch 1

- Added four checks for ARB message key parity, nonempty translations, and placeholder names and definitions in English, French, Arabic, and Spanish. Locales can inherit placeholder metadata from English. Supplied definitions must agree on formatting and types. Fixtures exercise nested ICU arguments, escaping, and mismatches. [ARB contract tests](../test/features/localization/arb_contract_test.dart)
- Added two checks covering literal copy in presentation code, common display arguments, and the existing task, achievement, crisis, and notification copy sources. The temporary baseline records 205 occurrences across 19 files by path, text, and count. Additional occurrences and stale entries both fail. Decrement or delete entries as each later batch moves copy into ARBs. [String regression tests](../test/features/localization/hardcoded_strings_test.dart) · [Temporary baseline](../test/features/localization/hardcoded_strings_baseline.json)
- Updated this handoff with the Batch 1 file list, test results, and next proposed batch. [Handoff](HANDOFF.md)

## Next sprint milestone

M11 adds manual, encrypted coach memory and context limits. M12 follows after verification.
