# AurenMax — AI Collaboration

Last updated: 2026-12-08

**Roles.** Codex implements the sprint. ChatGPT is the architect and final technical reviewer. Claude handles unresolved specialist issues.
**Project.** Privacy-first AI self-improvement coach, Android only, Flutter. applicationId `com.aurenmax.ai`, v1.0.0+1. Spec: `docs/BLUEPRINT.md`. Rules: `CLAUDE.md`.
**Hard rule.** Free MVP: $0 until launch. No Firebase, RevenueCat, cloud or servers (M25-M27 skipped). Play account ($25) only at M30-M31.

## Current sprint

Sprint 06 on `sprint/integration-06` combines the three Sprint 05 reviews. M22 approval remains withheld. Physical Android acceptance, native-speaker review and owner-supplied production signing remain open. [Integration handoff](INTEGRATION_HANDOFF.md) · [Sprint 06 report](SPRINT_06_REPORT.md) · [Device checklist](DEVICE_TEST_CHECKLIST.md)

## Completed work
- M0-M7: setup, dark theme, navigation (5 tabs), bundled fonts, encrypted Drift DB, onboarding + 18+ age gate + consent log, Today plan, streaks/XP/levels/achievements, water and sleep trackers (schema v4).
- M8: local reminders (max 2/day, quiet hours, inexact alarms, permission primer). Emulator-tested only.
- M9: AI provider abstraction + Ollama (dev AI on the PC).
- M10: coach chat with encrypted history and safety rules.
- M12: schema-validated daily task selection from the shipped catalog, with deterministic offline fallback.
- M11: encrypted manual memories under Me, with per-entry opt-in and bounded model context.
- M10.6: full-date adult gate, legacy age recheck, confirmed vault reset, debug loopback Ollama and deterministic multilingual coach safety.
- M10.5 and M10.5b: localized UI, consent, reminder notifications and deterministic crisis copy for en, fr, ar and es. Arabic direction, localized year input and locale persistence are covered by tests.
- Design mockups (Home, Scan, Results, Coach) exist as a Claude artifact.
- Sprint 03 (M22): encrypted local wellbeing flags, excessive-scan check-in, multilingual distress and restrictive-language detection, offline Wellbeing support screen, quiet-hours boundary and timezone fixes, and owner-supplied release-signing configuration. Schema v8.
- Sprint 04: Android wall-clock reminders and delivery-time checks, Coach regression fixes, separate internal Android builds, and encrypted schema v9 with atomic flags and local data deletion.

## Remaining tasks
1. Physical Android verification for camera, vault recovery, comparison, reminders, wellbeing check-ins, share targets and USB Ollama. Validate repeatability and capture conditions on several devices. Start from the [device checklist](DEVICE_TEST_CHECKLIST.md).
2. Native-speaker review of consent, safety, wellbeing and interface copy. Have Claude and a Moroccan Darija speaker review contextual Latin-letter Darija.
3. Owner-supplied production signing credentials and expected certificate fingerprint. Production builds fail without a validated configuration. Use the internal flavor for device testing.
4. Owner review before any billing, accounts, gateway service, or production model. Store review, closed testing and production release follow the launch roadmap. M23–M24 remain outside this sprint.

## Technical decisions
- Flutter, Riverpod 2.6, go_router 14 (StatefulShellRoute), Drift 2.35. Feature-first folders, pure Dart logic in domain/ with unit tests.
- DB encryption: SQLite3MultipleCiphers via build hooks (SQLCipher package is end-of-life). Random 256-bit key in Android Keystore. App refuses an unencrypted DB. allowBackup=false.
- Fonts bundled (offline-first): Plus Jakarta Sans, Space Grotesk. Dark-first design, violet accent.
- Reminders: inexact alarms, max 2/day, quiet hours 22:00-08:00, all OFF by default. Wind-down defaults to 20:30; a reminder exactly 60 minutes before quiet start is rejected.
- compileSdk 37 (needed by flutter_local_notifications 23).
- Android recomputes the next occurrence from the requested wall time. The receiver skips nonexistent times, uses the first repeated time and suppresses stale, very late and quiet-hours posts. Android may delay or omit delivery.
- AI: provider interface. Ollama is dev-only (debug builds, USB loopback or emulator host alias only, cloud models refused). Default model `qwen3:1.7b`, thinking off. The production Gemini gateway is a design proposal.
- Coach chat: history encrypted on the phone. The crisis check does not depend on the model (a safety net, not a full detector).
- Languages: en, fr, ar (RTL), es. Darija is not a UI language. Unsupported phone language falls back to English. Arabic uses the system font.
- Full list: `docs/DECISIONS.md` (D1–D26).
- M22: one open flag per kind in encrypted schema v9. Scan signals expire after 24 hours and Coach signals after seven days. Clearing chat removes its derived flags. Wellbeing support has a separate control for all derived data.

## Known bugs
- Android emulator (Pixel_7, API 35 `sdk gphone16k`) often turns off or loses connection: start with `flutter emulators --launch Pixel_7 --cold`.
- Notifications and USB Ollama remain to be tested on a physical phone.
- Harmless warning in builds: "SDK XML version 4" (Android tools versions).
- Latin-letter Darija remains variable on the local models. The coach uses a localized rephrase prompt when it cannot establish the intent or validate a usable reply.
- gemma4:12b is OOM-killed on the 14 GB dev laptop next to the emulator.
- Android runtime behavior for reminder delivery under power restrictions and timezone updates still requires a device pass.
- Translations (en/fr/ar/es) were written by the assistant and are not reviewed by native speakers, including the new wellbeing copy.

## Sprint 04 verification history
- `flutter analyze --no-pub` passed with no issues.
- `flutter test --no-pub --reporter expanded` passed all **239 tests**. `tool/test_reminder_clock.sh` passed **23 host JVM assertions**.
- The encrypted v8-to-v9 fixture preserved all 12 seeded non-wellbeing tables. It retained all wellbeing rows and resolved duplicate open flags.
- `flutter build apk --flavor internal --debug --no-pub` built `app-internal-debug.apk` (229,310,614 bytes). `--release` built `app-internal-release.apk` (95,063,226 bytes). Both use `com.aurenmax.ai.internal` and the development certificate.
- The signing matrix rejected missing credentials, a wrong fingerprint and a debug certificate with a matching fingerprint. A disposable production signing fixture passed certificate and package verification. Owner signing and hosted CI remain pending.
- ADB listed no connected devices. Physical acceptance and native-speaker review remain open. [Sprint 04 report](SPRINT_04_REPORT.md) · [Blockers](BLOCKERS.md)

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
flutter run --flavor internal --debug --dart-define=OLLAMA_URL=http://127.0.0.1:11434
```

On the emulator use the default host alias. On a disposable install, verify recovery confirmation and the age recheck, then verify reminder delivery in each locale. Use the device's backup and transfer test workflow to verify nothing is restored.

### M11 Coach memory

Memory is manual and encrypted in schema v6. Use Me → Coach memory to add, edit, enable, disable or delete memories, or clear the list after confirmation. Each new entry starts local-only. Enabled entries may be sent to local developer Ollama with the next request. Recognized health and safety details are rejected. The model sees bounded serialized user-level data, and vault reset erases the table.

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

Request an independent M22 re-review of the remediation evidence. Complete the [physical device checklist](DEVICE_TEST_CHECKLIST.md) and language review before considering closed testing.

## UI and coach quality fixes

Branch `fix/ui-coach-quality`, based on `sprint/ai-core` at `5f64b58`.

| Area | Changed files and behavior |
| --- | --- |
| Bottom tabs | `lib/app/navigation_bar.dart` uses a dark Material surface, larger labels and icon targets, and a separate violet indicator for the selected tab. The bar respects bottom and side insets and grows with text scaling. |
| Today | `lib/features/today/presentation/today_screen.dart` adds header branding and a 24 px gap below the AppBar. The greeting and trackers stay visible during plan loading. The shell reserves navigation space, so the list now uses a 24 px end inset. |
| Branding | `lib/app/app_brand.dart` supplies a shared mark and startup wordmark. `app.dart`, `database_gate.dart`, and `onboarding_screen.dart` use it. Android's `drawable` and `drawable-v21` launch backgrounds and `values` and `values-night` styles use the color in `values/brand_colors.xml`. |
| Coach | `lib/features/coach/domain/coach_rules.dart` asks for a short, practical response that adapts to advice the user has tried. `lib/features/coach/domain/darija_reply.dart` detects Latin-letter Darija, supplies two local replies for clear first-turn requests about sleep timing or water reminders, and validates structured model replies for other recognized requests. `lib/features/coach/application/coach_controller.dart` preserves safety checks, asks the user to rephrase uncertain Darija, and substitutes one follow-up question when the model repeats its previous answer. `lib/l10n/app_{en,fr,ar,es}.arb` and the generated `app_localizations*.dart` contain the new copy. |
| Tests | `test/features/today/today_screen_test.dart`, `test/database_gate_test.dart`, `test/features/coach/coach_controller_test.dart`, and `test/features/coach/darija_reply_test.dart` cover layout, startup branding, Darija fallbacks, repeated replies, and the safety check order. `test/helpers/fake_ai.dart` records the requested schema. |

The current mark is a hand-drawn double punctuation symbol with limited recognition at toolbar size. For a later artwork pass, replace `assets/logo/logo_white.png` with a clearly recognizable mark on a transparent canvas, sized for the shared Flutter mark on startup, onboarding and Today. Update `assets/logo/logo_black.png` as its dark counterpart if that variant will be used. Replace `assets/logo/app_icon.png`, `assets/logo/icon_foreground.png` and `assets/logo/icon_background.png` together for a consistent Android launcher and system splash. Regenerate the legacy `mipmap-*` icons and the adaptive layers referenced by `mipmap-anydpi-v26/launcher_icon.xml` using the existing `flutter_launcher_icons` configuration in `pubspec.yaml`.

Verify the cold launch, Today header spacing, tab bar, and TalkBack on a physical Android device. Check gesture and three-button navigation, large text, and Arabic. The widget tests simulate insets and selection semantics.

## Commercial MVP stability changes

- The launcher and API 31+ splash use native vector resources named `aurenmax_launcher` and `aurenmax_adaptive_foreground`. Flutter draws the matching mark in `lib/app/app_brand.dart`. The earlier PNG artwork is historical.
- The shell hides bottom tabs while the keyboard is visible. Coach requests have a total deadline, and retry reuses the saved user message.
- For USB development, install a model locally in Ollama and run `flutter run --flavor internal --debug --dart-define=OLLAMA_URL=http://127.0.0.1:11434 --dart-define=OLLAMA_MODEL=qwen3:1.7b`. Make the USB reverse connection shown above first. Set `--dart-define=COACH_TIMEOUT_SECONDS=90` when profiling slower hardware. [Ollama model card](https://ollama.com/library/qwen3:1.7b)
- The owner confirmed Linux killed `llama-server` due to memory exhaustion. That failure concerns the local inference host. Try the smaller model or stop the emulator before testing a larger one over USB. Contextual Latin-letter Darija still needs Claude and a Moroccan Darija speaker to review grounding, spelling, and the rephrase behavior.

## Commercial MVP face capture

- Scan opens a two-angle Android capture flow. Quality failures prompt a retake and no results are invented. The camera and face model run on-device. Only the frontal contour contributes to geometry.
- The user reviews both photos before saving. Schema v7 tracks encrypted photo pairs, estimated geometry and interrupted operations. Confirmed scan deletion removes both photos and measurements. A full vault reset removes the dedicated photo key as well.
- Physical Android acceptance is pending. Verify permission denial, varied lighting, pose and distance rejection, front-camera rotation, repeatability, reboot, screenshot protection, deletion and recovery. The host's ADB device list was empty. [Blocker](BLOCKERS.md#physical-android-acceptance-and-camera-calibration)
- The appearance report displays optional geometry and locally generated style recommendations. The narrow Arabic layout and uncertain-shape wording are covered by widget tests.
- Progress now offers encrypted photo history, a two-date slider and rolling habit reports. Skin routines reuse existing matching tasks and use subjective, editable notes with lighting guidance. Phone acceptance still needs photo slider, rotation and secure window checks.
- Habit ranks, day-based challenges and monthly seasons are local. Progress can export a habit-only PNG. Me has avatar and nickname controls. Verify the Android chooser and image receipt on a phone.
- Me offers a Free/Premium preview with offline entitlement resolution. No purchase flow or cloud account is active. [Commercial preparation](COMMERCIAL_PREPARATION.md)
