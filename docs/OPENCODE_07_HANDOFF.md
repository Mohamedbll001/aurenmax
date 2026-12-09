# OpenCode handoff — Sprint 07B UI acceptance and commercial polish

**Branch:** `sprint/ui-acceptance-07` · **Base:** `e90a480` (Sprint 06
integration)

**Status:** implementation and host verification complete; work committed to the
branch. Physical Android acceptance, TalkBack/RTL review and marketing captures
remain open.

## Goal

Bring the premium dark-violet UI to a consistent commercial standard, improve
RTL/narrow-screen/large-text and reduce-motion behavior, make the free/planned
commercial boundary explicit, and prepare marketing assets without fabricated
claims. Do not change behavior, data, camera, Coach safety, reminders, wellbeing
logic or billing.

## Completed tasks

| Task | Result |
| --- | --- |
| Shared visual layer | Added `AppInfoNote` and `AppSheetHeader`; improved `AppStatePanel` live-region semantics and `AppMetric` merged semantics; themed form controls, tooltips, text selection and icon buttons; tightened app-bar title style. |
| Brand and navigation | Gradient wordmark with stable semantics; selection haptics and focus dismissal; five 48 dp targets preserved. |
| Gamification | Rank-tinted score hero, habit-only note, repaint-bounded reduced-motion score ring, challenge completion badges, achievement count/empty state, branded share sheet. |
| Appearance report | Split into cards, measurements and style panels; added report-basis, measurement-caution and suggestion-scope notes; preserved all asserted labels and routes. |
| Premium preview | Honest free/planned comparison, current-plan badge, unavailable label, one return action, no purchase path. |
| Theme preview | Rebuilt with shared sections, surfaces, pills, progress and semantic color tiles. |
| Accessibility acceptance | Added six tests for 48 dp targets at 320 px/160%, Arabic RTL score card, 200% RTL report limits, Premium single action, reduced motion and 4.5:1 contrast. |
| Localization | Added 8 keys in EN/FR/AR/ES; regenerated bundles; 416 keys per locale; hardcoded-string baseline green. |
| Marketing plan | Added `docs/MARKETING_ASSETS_PLAN.md` with truthful positioning, screenshot storyboard, listing drafts, 10 short-form ideas and free/planned Premium rules. |
| Verification | Format, analyze and full suite green (270 passed). |

## Verification (actual)

Run from the repository root on 2026-12-09:

| Check | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 190 files checked, 0 changed |
| `flutter analyze --no-pub` | No issues found |
| `flutter test --no-pub --reporter expanded` | 270 passed, 0 failed |
| ARB key parity | 416 keys in EN, FR, AR and ES |

During verification, two regressions were found and fixed:

- The achievements header pill overflowed by 12 px in Arabic RTL at 340 px and
  160% text. Three row pills are now flexible so long localized labels shrink.
- A 62 px app-bar toolbar height pushed the Me list's Coach memory row behind
  the floating navigation during a scroll test. The app bar keeps the default
  layout height; only the title style changed.

## Constraints honored

- No changes to onboarding, Today date logic, photo timeline, database, native
  camera, encryption, Coach safety, reminders or wellbeing logic.
- No new dependencies, paid services, billing, network AI or M22-dependent work.
- No merge into `main`; no fabricated scan accuracy, testimonials, user numbers
  or revenue.
- Existing test-asserted copy and the hardcoded-string baseline were preserved.

## Blockers

- **No Android device or emulator is available.** There are no real-device
  screenshots or gesture, font, inset and TalkBack results. Marketing captures
  are blocked until that run is recorded.
- M22 approval and native-speaker wellbeing review remain withheld.
- Premium purchases and release-mode live AI are not implemented, so launch
  assets must not claim them.
- Owner approval is needed for the store title, final screenshots and paid
  promotion.

## File map

- Shared UI/theme: `lib/app/theme/app_theme.dart`,
  `lib/app/ui/app_components.dart`
- Brand/navigation: `lib/app/{app_brand,navigation_bar}.dart`
- Gamification: `lib/features/gamification/presentation/` (including
  `rank_palette.dart`, `habit_journey_card.dart`, `habit_share_sheet.dart`,
  `gamification_widgets.dart`)
- Appearance report: `lib/features/scan/presentation/appearance_{cards,
  measurements,style_panels}.dart`
- Commercial: `lib/features/commercial/presentation/premium_preview_screen.dart`
- Theme preview: `lib/features/theme_preview/presentation/theme_preview_screen.dart`
- Localization: `lib/l10n/app_{en,fr,ar,es}.arb` and generated bundles
- Tests: `test/features/ui/ui_acceptance_07_test.dart`,
  `test/theme_preview_test.dart`
- Docs: `docs/SPRINT_07B_REPORT.md`, `docs/MARKETING_ASSETS_PLAN.md`,
  `docs/SPRINT_07_REPORT.md` (parallel acceptance branch context)

## Next steps

1. Install the internal APK on a small Android phone and run Today, Progress,
   scan report, Premium preview, theme preview and navigation at 160–200% text.
2. Record TalkBack, RTL, 48 dp, reduce-motion and airplane-mode results in
   `docs/DEVICE_TEST_CHECKLIST.md`, including device model, APK hash, locale and
   text scale.
3. Only then capture store screenshots and the feature graphic using the
   storyboard in `docs/MARKETING_ASSETS_PLAN.md`.
4. Review the branch diff, then push and open a PR only when the owner is ready.
   Keep it unmerged until device acceptance and M22 approval.
