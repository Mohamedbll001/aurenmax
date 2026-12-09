# Sprint 07B — UI acceptance and commercial polish

**December 9, 2026** · `sprint/ui-acceptance-07` · Base `e90a480`
(Sprint 06 integration)

The visual system and the commercial surfaces are ready for device review. The
full host suite is green. Physical Android acceptance, native-speaker review and
marketing asset capture remain blocked because no device or emulator is
available in this workspace. M22 remains withheld.

## Objective

Raise the existing premium dark-violet UI to a consistent commercial standard
without changing behavior, data, camera, Coach safety, reminders, wellbeing
logic or billing. Improve RTL, narrow-screen and large-text behavior, make
honest limitations visible in the product, and prepare store and short-form
assets without fabricated claims.

## What changed

### Shared visual system

- `lib/app/theme/app_theme.dart`: tighter app-bar title style, themed checkbox,
  radio, switch, slider, icon-button, tooltip and text-selection states. App-bar
  layout height stays at the Material default so existing scroll acceptance
  keeps working.
- `lib/app/ui/app_components.dart`: added `AppInfoNote` for limitation, privacy
  and honest-claim copy and `AppSheetHeader` for bottom sheets. `AppStatePanel`
  is now a live region while loading and hides the decorative icon from
  semantics. `AppMetric` merges its value and label for screen readers.
- `lib/app/navigation_bar.dart`: selection haptic feedback and focus dismissal,
  preserving the five 48 dp targets.
- `lib/app/app_brand.dart`: gradient wordmark with a stable `AurenMax` semantic
  label, independent of text direction.

### Gamification and progress

- `habit_journey_card.dart`: rank-tinted hero card, repaint-bounded animated
  score ring, habit-only privacy note, compact challenge cards with completion
  badges and progress bars, achievement count and empty state, and a share CTA.
  Rank colors moved to `rank_palette.dart`.
- `habit_share_sheet.dart`: branded share preview using the shared sheet header,
  honest range note and a single share action with a busy state.
- `gamification_widgets.dart`: the streak/XP card opens the achievements sheet
  as one semantic target, with an achievement count and an empty state in the
  sheet.
- Progress continues to reuse `HabitJourneyCard`, so it inherits the same rank,
  challenge and achievement treatment without changing date or report logic.

### Appearance report

- `appearance_cards.dart` now composes the report from the shared surface,
  shape honesty note, measurements, styling panels and a focus area.
- `appearance_measurements.dart`: optional geometry expansion with a measurement
  caution and localized number formatting.
- `appearance_style_panels.dart`: recommendation cards for hair, beard, glasses
  and grooming with consistent icon badges and spacing.
- `appearanceReportBasis`, `appearanceMeasureHint` and
  `appearanceSuggestionNote` make the single-photo limits and broad-suggestion
  scope explicit. No score, ranking or accuracy claim was added.

### Premium preview

- `premium_preview_screen.dart`: hero brand panel, free plan marked as current,
  planned Premium marked unavailable, one informational note and one
  `FilledButton` that returns to the app. No prices, purchase flow or false
  availability were added.

### Theme preview

- `theme_preview_screen.dart` now uses the shared section headers, surfaces,
  pills and progress bar, and shows semantic color tiles and component states.
  The screen remains an internal design-system showcase.

### Localization

Eight keys were added in English, French, Arabic and Spanish, then regenerated
with `flutter gen-l10n`:

- `achievementsUnlockedCount`, `achievementsEmpty`
- `appearanceReportBasis`, `appearanceMeasureHint`,
  `appearanceSuggestionNote`
- `aurenScoreHabitOnly`, `challengeComplete`,
  `premiumPlannedUnavailable`

All four ARBs contain the same 416 message keys. No hardcoded user-facing copy
was added outside the existing baseline.

## Accessibility and performance

- Verified 320–340 dp layouts with 160–200% text in English and Arabic RTL for
  the score card, appearance report, Premium preview and navigation.
- Challenge and achievement rows shrink long pills instead of overflowing;
  this was found by the Arabic 340 dp acceptance run and fixed with flexible
  pill layout.
- Navigation keeps five 48 dp targets and selected semantics; adding haptics
  does not change layout.
- Loading panels announce as live regions; decorative icons are excluded from
  semantics; metrics merge value and label.
- Progress and ring animations return `Duration.zero` under reduced motion, and
  the score ring is wrapped in a repaint boundary.
- All tested semantic tones keep at least 4.5:1 contrast against the app
  surface.

## Verification

Run from the repository root on 2026-12-09:

| Check | Actual result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 190 files checked, 0 changed |
| `flutter analyze --no-pub` | No issues found |
| `flutter test --no-pub --reporter expanded` | **270 passed, 0 failed** |
| ARB key parity | 416 keys in EN, FR, AR and ES |

New coverage in `test/features/ui/ui_acceptance_07_test.dart` (6 tests):

1. Navigation keeps 48 dp targets at 320 px and 160% text.
2. The Auren Score card is readable in Arabic RTL at 320 px.
3. The appearance report explains its limits in Arabic RTL at 200% text.
4. The Premium preview has one back action and no purchase.
5. Progress bars stop animating when motion is reduced.
6. Semantic tones keep at least 4.5:1 contrast on the app surface.

`test/theme_preview_test.dart` now scrolls to the Components section because the
richer showcase extends below the first viewport. No assertion was weakened.

## Constraints honored

- No onboarding, Today date logic, photo timeline, database, native camera,
  encryption, Coach safety, reminders or wellbeing logic changes.
- No new dependencies, paid services, network calls, billing or M22-dependent
  work.
- No merge into `main`.
- Existing asserted strings and localization guardrails were preserved.
- No scan accuracy, testimonial, user-count or revenue claim was added to the
  app or the marketing plan.

## Blockers and outstanding acceptance

- **No Android device or emulator is available**, so there are no device
  screenshots, gesture checks, real-font checks or system-inset checks. All
  marketing captures are blocked until that run is recorded.
- TalkBack, RTL navigation and large-text behavior still need physical review.
- M22 approval and native-speaker wellbeing review remain withheld.
- Premium purchases and release-mode live AI are not implemented; launch assets
  must keep both out of the current claim set.
- Owner approval is required for the store title, screenshots and any paid
  promotion.

## Changed files

- Shared UI and theme — `lib/app/theme/app_theme.dart`,
  `lib/app/ui/app_components.dart`, `lib/app/{navigation_bar,app_brand}.dart`.
- Gamification — `lib/features/gamification/presentation/`.
- Appearance report — `lib/features/scan/presentation/appearance_*.dart`.
- Commercial — `lib/features/commercial/presentation/premium_preview_screen.dart`.
- Theme preview — `lib/features/theme_preview/presentation/theme_preview_screen.dart`.
- Localization — `lib/l10n/app_{en,fr,ar,es}.arb` and generated bundle files.
- Tests — `test/features/ui/ui_acceptance_07_test.dart`,
  `test/theme_preview_test.dart`.
- Documentation — this report, `docs/OPENCODE_07_HANDOFF.md`,
  `docs/MARKETING_ASSETS_PLAN.md`, plus project records.

## Recommended next steps

1. Run the internal APK on a small Android phone and a large-text setting;
   check Today, Progress, scan report, Premium preview, theme preview and the
   floating navigation.
2. Record TalkBack, RTL, 48 dp and reduce-motion results in the device
   checklist, including the APK hash and locale.
3. Capture the store screenshots and feature graphic only after that pass.
4. Run the airplane-mode check before publishing any offline claim.
5. Keep the branch unmerged until device acceptance and M22 approval.
