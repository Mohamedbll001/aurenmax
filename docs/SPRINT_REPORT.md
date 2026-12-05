# AurenMax AI core sprint

**Date** December 5, 2026

**Development branch** `sprint/ai-core`

**Base** `4f6b191`

## Completed milestones

| Milestone | Delivered |
| --- | --- |
| M10.5b — Localization | English, French, Arabic and Spanish app copy, including dialogs, consent, accessibility labels, crisis replies and Android reminders. Added Arabic digit entry, directional layouts, locale persistence and overflow tests. The hardcoded-copy baseline reached zero. |
| M10.6 — Security hardening | Full-date adult eligibility with minimal persistence and non-destructive legacy rechecks. Confirmed encrypted vault recovery, missing- and wrong-key validation, journal checks, Android backup exclusions, sanitized error handling and development loopback restrictions. Local multilingual coach rules screen inputs and accumulated output. |
| M11 — Coach memory | Encrypted schema v6 and a localized manual editor under Me. Add, edit, opt in, disable, delete one or delete all. Limits are 30 entries of 200 characters, with up to ten enabled entries and 800 serialized characters per model request. |
| M12 — AI plan generation | Schema-constrained selection from existing localized task keys, one invalid-output retry, deadline, cancellation and a deterministic fallback. Saved daily plans and reward identities persist across refreshes. |

## Architecture decisions

- The new work uses the existing Flutter, Riverpod, GoRouter, Drift and SQLite3MultipleCiphers stack and the existing development AI provider. The package manifest and lockfile match the sprint base. Development cost remains $0.
- The age gate keeps the birth year and adult confirmation. The full birth date exists in memory during validation. A previously onboarded profile can proceed on its year alone only when the entire birth year precedes the cutoff.
- Memories default to local-only. Opted-in entries travel as quoted JSON in a user-role context message, separate from system instructions. Recognizable health and safety details are rejected.
- Plan generation validates a small contract against the app catalog. The app resolves task copy and reward values locally for each accepted key. The encrypted database records one plan per day with the existing identifiers. [Ollama structured outputs](https://docs.ollama.com/capabilities/structured-outputs)

## Verification

Flutter 3.47.7, Dart 3.13.5. Checks used cached dependencies.

| Milestone | Analysis | Tests |
| --- | --- | --- |
| M10.5b | No issues | 143 passed |
| M10.6 | No issues | 153 passed |
| M11 | No issues | 160 passed |
| M12 and final suite | No issues | 167 passed |

Commands were `dart format` on changed handwritten Dart files, `flutter analyze --no-pub`, and `flutter test --no-pub --reporter expanded`.

The final `flutter build apk --debug --no-pub` passed. Gradle assembled the debug APK in 32 seconds. The APK is `build/app/outputs/flutter-apk/app-debug.apk` and is 203,135,965 bytes. The APK contains both backup rule resources and SQLite3MultipleCiphers binaries for all three packaged Android ABIs. Its manifest sets `allowBackup=false` and references the packaged exclusions. The source rules exclude all nine backup domains from legacy backups, cloud backup and Android device transfer. [Android backup rules](https://developer.android.com/identity/data/autobackup)

## Incomplete tasks and known limitations

- Physical-device verification and native-speaker review remain pending. Review French, Arabic and Spanish consent, crisis and refusal copy first.
- Android delivers inexact reminders on its own schedule. Verify Morocco clock transitions and recent system or app language changes on physical devices. Arabic system-font rendering also needs a device pass.
- The build reported the existing Android SDK XML format warning plus Gradle's Java native-access warning. Both were non-fatal.
- A cold local model may miss the 12-second deadline and use the deterministic plan. Model evaluation on a real USB-connected device remains pending.

## Security review and manual device testing

- Coach and memory screening use deterministic phrase rules with limited language and semantic coverage. The model can misinterpret untrusted memory, even with role separation. Treat the safeguards as one layer and prioritize multilingual review before public release.
- Use disposable data for a wrong-key and missing-key recovery walkthrough. Verify the explicit cancel and erase paths, preserved legacy profile during age recheck, and exclusion of vault files and preferences from Android backup and device transfer.
- Follow the USB reverse procedure in the handoff. Test warm-model plan selection, a stopped Ollama instance, terminations during streaming, legacy upgrades, and memory enable, disable and deletion with a restarted app. [USB procedure](HANDOFF.md#m106-android-device-verification)
- Check all four locales on Android for reminder delivery and channel metadata, locale persistence, TalkBack labels, and narrow layouts at large text sizes.

## Remaining blockers

All four engineering milestones passed their local verification. Physical-device access and language reviewers are needed for the remaining manual checks.

Publishing the branch requires an authenticated GitHub terminal. The noninteractive push exited 128 before uploading. [Blocker and push command](BLOCKERS.md)

## Questions for ChatGPT

1. Does the legacy age policy appropriately balance data preservation with rechecking users whose birth year alone cannot establish eligibility?
2. Which additional multilingual safety and memory checks should be release gates before enabling a production AI provider?
3. Is the task-key-only AI plan contract the right limit until richer advice has its own reviewed catalog and validation?

## Recommended next milestone

M13 camera guidance and capture quality checks, after owner approval and review of the sprint results.

## Changed files

The sprint diff is grouped in the architecture and milestone records above. The complete path inventory includes generated localization and Drift outputs.

<details>
<summary>Changed paths</summary>

```text
android/app/src/main/AndroidManifest.xml
android/app/src/main/res/xml/backup_rules.xml
android/app/src/main/res/xml/data_extraction_rules.xml
docs/ARCHITECTURE.md
docs/BLOCKERS.md
docs/CHANGELOG.md
docs/DECISIONS.md
docs/HANDOFF.md
docs/PROGRESS.md
docs/SPRINT_REPORT.md
lib/app/app.dart
lib/app/database_gate.dart
lib/app/navigation_bar.dart
lib/app/router.dart
lib/core/database/app_database.dart
lib/core/database/app_database.g.dart
lib/core/database/daos/coach_memories_dao.dart
lib/core/database/daos/coach_memories_dao.g.dart
lib/core/database/database_key_store.dart
lib/core/database/database_providers.dart
lib/core/database/encrypted_database_store.dart
lib/core/database/open_database.dart
lib/core/database/tables.dart
lib/features/ai/application/ai_providers.dart
lib/features/ai/data/ollama_provider.dart
lib/features/ai/domain/ai_provider.dart
lib/features/ai/domain/ollama_rules.dart
lib/features/coach/application/coach_controller.dart
lib/features/coach/domain/coach_rules.dart
lib/features/coach/domain/coach_safety.dart
lib/features/coach/presentation/coach_screen.dart
lib/features/coach_memory/application/memory_providers.dart
lib/features/coach_memory/domain/memory_context.dart
lib/features/coach_memory/domain/memory_rules.dart
lib/features/coach_memory/presentation/coach_memory_screen.dart
lib/features/coach_memory/presentation/memory_editor.dart
lib/features/gamification/domain/achievement_rules.dart
lib/features/gamification/presentation/achievement_copy.dart
lib/features/gamification/presentation/gamification_widgets.dart
lib/features/localization/application/language_providers.dart
lib/features/localization/application/localized_numbers.dart
lib/features/me/presentation/me_screen.dart
lib/features/onboarding/application/onboarding_controller.dart
lib/features/onboarding/application/onboarding_done_provider.dart
lib/features/onboarding/domain/age_gate.dart
lib/features/onboarding/domain/onboarding_constants.dart
lib/features/onboarding/presentation/birth_date_page.dart
lib/features/onboarding/presentation/onboarding_page_layout.dart
lib/features/onboarding/presentation/onboarding_screen.dart
lib/features/progress/presentation/progress_screen.dart
lib/features/reminders/application/reminders_providers.dart
lib/features/reminders/application/reminders_service.dart
lib/features/reminders/data/local_notifications_scheduler.dart
lib/features/reminders/domain/reminder_models.dart
lib/features/reminders/presentation/reminders_card.dart
lib/features/scan/presentation/scan_screen.dart
lib/features/theme_preview/presentation/theme_preview_screen.dart
lib/features/today/application/today_providers.dart
lib/features/today/data/ai_plan_generator.dart
lib/features/today/domain/plan_generator.dart
lib/features/today/domain/plan_schema.dart
lib/features/today/domain/plan_templates.dart
lib/features/today/presentation/task_copy.dart
lib/features/today/presentation/today_screen.dart
lib/features/trackers/presentation/water_card.dart
lib/features/trackers/presentation/weekly_bars.dart
lib/l10n/app_ar.arb
lib/l10n/app_en.arb
lib/l10n/app_es.arb
lib/l10n/app_fr.arb
lib/l10n/app_localizations.dart
lib/l10n/app_localizations_ar.dart
lib/l10n/app_localizations_en.dart
lib/l10n/app_localizations_es.dart
lib/l10n/app_localizations_fr.dart
test/core/database/coach_memories_dao_test.dart
test/core/database/encrypted_database_store_test.dart
test/database_gate_test.dart
test/features/ai/ollama_provider_test.dart
test/features/ai/ollama_rules_test.dart
test/features/coach/coach_controller_test.dart
test/features/coach/coach_rules_test.dart
test/features/coach/coach_screen_test.dart
test/features/coach_memory/coach_memory_screen_test.dart
test/features/coach_memory/memory_context_test.dart
test/features/localization/arb_contract_test.dart
test/features/localization/hardcoded_strings_baseline.json
test/features/localization/hardcoded_strings_test.dart
test/features/localization/language_card_test.dart
test/features/onboarding/age_gate_test.dart
test/features/onboarding/onboarding_controller_test.dart
test/features/onboarding/onboarding_flow_test.dart
test/features/reminders/reminders_card_test.dart
test/features/reminders/reminders_service_test.dart
test/features/today/ai_plan_generator_test.dart
test/helpers/fake_ai.dart
test/helpers/pump_app.dart
test/theme_preview_test.dart
tool/ai_smoke.dart
```

</details>
