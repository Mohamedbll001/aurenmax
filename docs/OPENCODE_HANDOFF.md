# OpenCode handoff — Sprint 05C UI/UX polish

**Branch:** `sprint/ui-polish`  
**Base:** `b1a565e` (Sprint 04 remediation)  
**Status:** implementation and host verification complete; uncommitted when this
file was written. Physical Android acceptance and screenshots remain open.

## Goal

Give the existing screens a coherent premium dark-violet identity without
changing behavior, data, camera, AI safety, encryption or billing. Preserve
localization, RTL, small screens, large text and reduce-motion behavior.

## What changed

### Design foundation

- Refined the palette in `lib/app/theme/app_colors.dart`: deeper background,
  raised/elevated surfaces, stronger violet accents, shared gradients
  (`page`, `hero`, `surface`, `glow`) and border tokens.
- Extended typography in `lib/app/theme/app_typography.dart` with display,
  metric, overline and label styles on the existing bundled fonts.
- Reworked `lib/app/theme/app_theme.dart`: cards, app bars, buttons, chips,
  dialogs, bottom sheets, inputs, switches, sliders, progress indicators,
  navigation bars and snackbars.
- Added `lib/app/ui/app_components.dart` with `AppBackdrop`,
  `AppSectionHeader`, `AppSurface`, `AppPill`, `AppIconBadge`,
  `AppProgressBar`, `AppStatePanel` and `AppMetric`.
- The ambient background uses gradients only, no blur filters or looping
  animation.

### Navigation and brand

- `lib/app/navigation_bar.dart`: floating navigation with a selected gradient
  capsule, clearer icon/text contrast, safe-area padding and reduce-motion
  support.
- `lib/app/app_brand.dart`: richer mark with gradient, border and glow, and a
  tightened lockup.
- Pre-Android-12 splash (`launch_background.xml`, `brand_colors.xml`,
  `styles.xml`) now shows the brand mark; launcher vectors use the updated
  violet palette. These are visual-only native changes.

### Screens

- **Today:** stronger greeting/hierarchy, section header for the plan, summary
  ring in `today_cards.dart`, task rows, water card and empty/loading states.
- **Gamification:** streak/XP card, achievements sheet, Auren Score ring, rank
  pill, challenge cards and share sheet.
- **Progress:** report card, statistic tiles, challenge progress, comparison and
  routine entry points.
- **Scan:** scan entry, saved report (`AppearanceCards`, `SavedScanScreen`) and
  photo timeline comparison with a reveal slider, date labels, private-storage
  cues and explicit loading/error/empty panels.
- **Premium preview:** honest free/planned tiers, current-plan badge,
  non-purchase note and a single back action. No purchase flow was added.
- **Me and supporting screens:** profile card, tracker cards, reminders,
  language card, coach memory, wellbeing resources, skin routine, theme
  preview, database gate, onboarding and startup fallback are visually aligned.
- Existing copy keys and test-visible strings were preserved. The only copy
  presentation change is the saved-scan date pill, which now uses a localized
  day/month/year date instead of the long weekday form so it stays readable at
  large text sizes.

## Verification (actual results)

Run from the repository root on 2026-12-08:

| Check | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 185 files checked, 0 changed |
| `flutter analyze --no-pub` | **No issues found** |
| `flutter test --no-pub` | **244 passed, 0 failed** |

New or extended coverage:

- `test/features/ui/ui_polish_test.dart`: Today at 320 px with 155% text,
  Progress score/rank/challenges, Premium preview in narrow Arabic RTL,
  SavedScanScreen at 320 px RTL with 160% text.
- `test/features/scan/appearance_report_test.dart`: added a 320 px RTL /
  160% text report check; existing geometry and uncertainty tests still pass.
- `test/features/scan/face_scan_test.dart`: comparison now asserts both date
  labels are present.

## Constraints honored

- No database schema, migration, camera algorithm, AI safety, encryption or
  billing changes.
- No new dependencies or paid services.
- No M22-dependent feature work; no merge into `main`.
- Widgets still call providers and use cases, not the database or AI directly.
- Localized strings, semantics and the water `ElevatedButton` (asserted by an
  existing tracker test) were kept.

## Blockers and remaining acceptance

- **No Android device or emulator is available in this workspace**, so there are
  no screenshots and no device-level visual acceptance. Host widget tests cover
  layout, RTL and large text, but gesture feel, real fonts and system insets on
  hardware still need a pass.
- The branch was not committed or pushed at the time of writing; see the sprint
  report for the final state.
- M22 approval remains withheld; this branch does not change that.

## Next steps

1. Run the app on a small Android phone and a large-text setting; check Today,
   navigation, scan report, comparison sheet, Premium preview and Me.
2. Capture before/after screenshots and attach them to the sprint report or PR.
3. Review the final `git diff` for unintended changes, then commit and push
   `sprint/ui-polish`.
4. Keep the branch unmerged until M22 and visual acceptance are approved.

## File map

- Shared UI: `lib/app/ui/app_components.dart`
- Theme: `lib/app/theme/{app_colors,app_theme,app_typography}.dart`
- Navigation and brand: `lib/app/{navigation_bar,app_brand}.dart`
- Primary screens: `lib/features/{today,gamification,progress,scan,commercial,me}/presentation/`
- Supporting screens: `lib/features/{coach_memory,localization,onboarding,reminders,theme_preview,wellbeing}/presentation/`
- Native splash and icons: `android/app/src/main/res/`
- Tests: `test/features/ui/ui_polish_test.dart`, `test/features/scan/`
- Sprint report: `docs/SPRINT_05C_REPORT.md`
