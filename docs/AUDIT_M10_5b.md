# M10.5b — Finish Localization, Batch 0 audit

**Audit date** December 5, 2026

**Baseline** `main` at `b461c12`. The worktree was clean and matched the local `origin/main` reference.

## Verification results

| Command | Actual result |
| --- | --- |
| `flutter analyze --no-pub` | Exit 0. No issues found in 3.6 seconds. |
| `flutter test --no-pub --reporter expanded` | Exit 0. 134 passed, 0 failed. |

Both checks used Flutter 3.47.7 and Dart 3.13.5 with cached dependencies in a temporary copy. The sandboxed test run stopped before executing tests because the runner could not open its localhost socket. The retry with loopback access ran the full suite.

## String inventory

The four ARBs have matching keys. Each contains `languageTitle`, `languageSystem`, and `languageNote`, which cover the language picker. The picker also shows each supported language by its native name. [English](../lib/l10n/app_en.arb) · [French](../lib/l10n/app_fr.arb) · [Arabic](../lib/l10n/app_ar.arb) · [Spanish](../lib/l10n/app_es.arb) · [Language names](../lib/features/localization/domain/language_choice.dart)

| Area | Findings and source files |
| --- | --- |
| App shell | Five tab labels and their accessibility names are English. Startup and database failures can display raw exceptions, and the router uses its default English error page. Scan and Progress titles and placeholders are English, as is the test-only theme preview. [Navigation](../lib/app/navigation_bar.dart) · [Startup](../lib/app/app.dart) · [Database gate](../lib/app/database_gate.dart) · [Router](../lib/app/router.dart) · [Scan](../lib/features/scan/presentation/scan_screen.dart) · [Progress](../lib/features/progress/presentation/progress_screen.dart) · [Theme preview](../lib/features/theme_preview/presentation/theme_preview_screen.dart) |
| Today and achievements | Greetings, progress counts, task actions and details, completion snackbars, streaks, and XP use English formatting. The domain catalogs supply 15 task titles and explanations and eight achievement titles and descriptions in English. Unknown task keys can appear as labels. [Today](../lib/features/today/presentation/today_screen.dart) · [Task templates](../lib/features/today/domain/plan_templates.dart) · [Gamification UI](../lib/features/gamification/presentation/gamification_widgets.dart) · [Achievement rules](../lib/features/gamification/domain/achievement_rules.dart) |
| Water and sleep | Headings, goal and time labels, buttons, tooltips, units, quality prompt, save feedback, and weekday initials need localization. Time pickers already use Flutter's time formatting. [Me](../lib/features/me/presentation/me_screen.dart) · [Water card](../lib/features/trackers/presentation/water_card.dart) · [Weekly charts](../lib/features/trackers/presentation/weekly_bars.dart) |
| Onboarding and consent | Welcome copy, birth-year label and validation, the under-18 block, goal labels, profile fields, and missing-consent feedback are English. All three consents need translation. They cover encrypted on-device data, medical limitations, and AI estimates. Confirm the scope of the privacy wording before translation because the debug coach sends chat messages to the configured Ollama instance. [Onboarding](../lib/features/onboarding/presentation/onboarding_screen.dart) · [Consent version](../lib/features/onboarding/domain/onboarding_constants.dart) · [Ollama request](../lib/features/ai/data/ollama_provider.dart) |
| Coach and safety | Suggestions, empty and unavailable states, reply status, errors, retry, delete dialog, input hint, tooltips, and the medical disclaimer are English. The deterministic crisis reply is saved in English before any model call. Spanish detection relies on the shared `suicid` substring. [Coach UI](../lib/features/coach/presentation/coach_screen.dart) · [Crisis rules](../lib/features/coach/domain/coach_rules.dart) · [Reply handling](../lib/features/coach/application/coach_controller.dart) |
| Reminders | Settings, labels, quiet-hours validation, the permission primer, and denial feedback are English. All three scheduled titles and bodies and the Android notification channel name and description are English. Startup reapplies schedules. Locale changes do not currently trigger rescheduling. [Reminder UI](../lib/features/reminders/presentation/reminders_card.dart) · [Notification copy](../lib/features/reminders/domain/reminder_models.dart) · [Scheduling service](../lib/features/reminders/application/reminders_service.dart) · [Startup provider](../lib/features/reminders/application/reminders_providers.dart) · [Android adapter](../lib/features/reminders/data/local_notifications_scheduler.dart) |

## RTL findings

- The existing picker test verifies Arabic directionality and that a language choice is written to settings. It does not exercise every screen or a full restart. [Picker test](../test/features/localization/language_card_test.dart)
- Coach bubbles use physical left/right alignment. Birth-year input accepts ASCII digits only. Weekly bars inherit row direction and label days with English initials. [Coach UI](../lib/features/coach/presentation/coach_screen.dart#L241) · [Birth-year input](../lib/features/onboarding/presentation/onboarding_screen.dart#L202) · [Weekly charts](../lib/features/trackers/presentation/weekly_bars.dart)
- Verify the chart's chronological order, mixed Arabic and Latin text, Arabic system-font rendering, and overflow on narrow screens and at large text sizes, especially in the fixed-height navigation bar, tracker cards, and consent screens. Batch 0 identified these checks by code inspection. [Navigation](../lib/app/navigation_bar.dart) · [Trackers](../lib/features/me/presentation/me_screen.dart) · [Onboarding](../lib/features/onboarding/presentation/onboarding_screen.dart) · [Typography](../lib/app/theme/app_typography.dart)

## Implementation plan after owner approval

1. Expand the four ARBs and connect `AppLocalizations` to screens, shell, startup and route errors, dialogs, snackbars, and accessibility labels. Use locale-aware placeholders, plurals, dates, and numbers. Resolve task and achievement text from existing stored keys.
2. Localize onboarding consents and apply the existing `policyVersion` rule for revised wording. Localize deterministic crisis replies and test phrase coverage in all four languages, including that crisis inputs bypass the model. Keep native-speaker review of consent and safety copy on the pre-launch checklist.
3. Resolve notification copy from the effective locale at scheduling time. Refresh pending notifications on app and phone locale changes while preserving notification IDs, times, and quiet hours. Verify notification delivery and channel metadata on Android.
4. Fix directional alignment and Arabic digit entry. Verify ARB key parity, language selection after restart, and screen coverage in all four locales, including narrow widths and large text. Rerun analysis and tests using the existing Flutter architecture, database schema, design, and zero-budget offline dependencies.

**Batch 1 awaits owner approval.**
