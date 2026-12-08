# Sprint 05C — Premium dark-violet UI/UX polish

**December 8, 2026** · `sprint/ui-polish` · Base `b1a565e`

An offline, visual-only polish pass across navigation, Today, Scan results,
Progress, photo comparison, Premium preview, Me and shared states. No behavior,
schema, camera, AI safety, encryption or billing changes. The branch is not
merged.

## Outcome

- One consistent dark-violet system replaces the previous mix of one-off cards,
  bare spinners and default list rows.
- Shared components now cover surfaces, section headers, pills, icon badges,
  progress bars, metrics and loading/empty/error panels.
- The floating navigation, brand mark and dark splash read as one product.
- Arabic RTL, 320 px widths and 150–160% text were exercised in widget tests;
  one real overflow was found and fixed (SavedScanScreen header).
- No screenshots: this workspace has no emulator or physical Android device.

## Design system

| Area | Change |
| --- | --- |
| Palette | Deeper background, layered raised/elevated surfaces, violet accent and accent-soft tones, premium/success/warning colors, shared border tokens and gradients. Light mode keeps usable contrast. |
| Typography | Display, metric, overline and small-label styles on the existing bundled fonts. Existing headings and body sizes were retained where tests or reading rhythm depended on them. |
| Theme | Rounded 24 px cards, low-contrast borders, violet-filled buttons, outlined secondary actions, styled chips, inputs, sliders, switches, dialogs, sheets, snackbars and progress indicators. |
| Motion | Short fades and progress fills; `MediaQuery.disableAnimationsOf` sets durations to zero. No looping or blur-heavy effects. |
| Shared widgets | `AppBackdrop`, `AppSectionHeader`, `AppSurface`, `AppPill`, `AppIconBadge`, `AppProgressBar`, `AppStatePanel`, `AppMetric` in `lib/app/ui/app_components.dart`. |

## Screen work

| Screen / area | What changed |
| --- | --- |
| Navigation | Floating bar with selected gradient capsule, larger hit targets, safe-area handling, selected semantics and reduce-motion support. |
| Brand and startup | Gradient brand mark/lockup; branded Flutter startup fallback and database gate; brand mark on the pre-Android-12 splash; refreshed launcher vectors and launch colors. |
| Today | Greeting hierarchy, streak/XP header, plan summary ring, section header, task rows, water card and state panels. Test-visible strings such as `0 of N done` and `0 day streak` are unchanged. |
| Scan | Camera entry card, check-in card, latest scan row, saved report header, shape estimate, optional geometry measurements, advice panels and next-step card. Photos remain behind the secure-window and encrypted-vault paths. |
| Photo comparison | New bottom sheet with before/after tags, date labels, a bias-free reveal slider, privacy-aware loading and storage-error states. Selection still requires a real earlier/later saved pair. |
| Progress | Auren Score ring, rank and challenge cards, report statistic tiles, 7/30-day navigation, comparison entry points and routine links. |
| Premium preview | Free and planned tiers are visually distinct; the current plan is explicit; the preview states that purchases are unavailable and keeps one back action. No billing code. |
| Me and supporting screens | Profile card and editor, water/sleep cards, reminders, language, coach memory, wellbeing resources, skin routine, theme preview and onboarding/underage/database fallbacks use the same surfaces and states. |

## Responsive and accessibility checks

- New widget tests cover Today at 320 px with 155% text, Progress summaries,
  Premium preview in narrow Arabic RTL, SavedScanScreen at 320 px RTL with
  160% text and the appearance report at 160% text.
- Existing navigation tests still verify five tab targets of at least 48 px,
  system insets, selected-tab semantics and keyboard behavior.
- Scan comparison asserts both date labels and the secure-window call.
- All new UI uses localized strings; directional padding/alignment is used for
  RTL; icons that carry meaning have labels or semantics.
- `AppPill` truncates rather than overflowing; the saved-scan date uses a
  localized day/month/year format so it remains readable at large text sizes.

## Automated verification

| Check | Actual result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 185 files checked, **0 changed** |
| `flutter analyze --no-pub` | **No issues found** |
| `flutter test --no-pub` | **244 passed, 0 failed** |

Test inventory added or extended:

- `test/features/ui/ui_polish_test.dart` (new): four widget tests covering
  Today, Progress, Premium preview and the saved scan report.
- `test/features/scan/appearance_report_test.dart`: one new narrow/RTL/large
  text test; existing report tests unchanged.
- `test/features/scan/face_scan_test.dart`: comparison test now checks the
  earlier/later labels.

The full host suite took about 28 seconds in this workspace.

## Changed files

- **Theme and shared UI:** `lib/app/theme/app_colors.dart`,
  `lib/app/theme/app_theme.dart`, `lib/app/theme/app_typography.dart`,
  `lib/app/ui/app_components.dart` (new).
- **App shell:** `lib/app/app.dart`, `lib/app/app_brand.dart`,
  `lib/app/database_gate.dart`, `lib/app/navigation_bar.dart`.
- **Features:** presentation files under `lib/features/today`,
  `gamification`, `progress`, `scan`, `commercial`, `me`, `coach_memory`,
  `localization`, `onboarding`, `reminders`, `theme_preview`, `trackers` and
  `wellbeing`; `lib/features/today/presentation/today_cards.dart` is new.
- **Android resources:** `android/app/src/main/res/drawable/` and
  `android/app/src/main/res/values/` for splash and launcher colors only.
- **Tests:** `test/features/ui/ui_polish_test.dart` (new) plus the two scan
  test updates above.
- **Docs:** this report and `docs/OPENCODE_HANDOFF.md`.

`git diff --stat` before the docs commit reported 34 tracked files changed,
2,448 insertions and 1,376 deletions, plus the new untracked paths above.

## Not changed

- No database schema, migration, DAO or repository behavior.
- No camera, landmark, measurement or quality-threshold logic.
- No AI prompt, safety rule, Coach behavior or wellbeing detection logic.
- No encryption, Keystore, vault or retention behavior.
- No billing, entitlement or account implementation.
- No new dependencies, paid services or network calls.
- No M22-dependent work and no merge into `main`.

## Blockers and follow-up

- **Device visual acceptance:** no emulator or Android device is connected, so
  screenshots and hardware checks (fonts, insets, gesture feel, camera overlay)
  remain open.
- **Native-speaker review:** Arabic RTL layouts were tested at 320 px and 160%
  text, but human review of the polished copy and spacing is still recommended.
- **Commit/push:** commit and push `sprint/ui-polish` after reviewing the diff;
  do not merge while M22 approval is withheld.

## Recommended device pass

1. 320–360 dp phone, dark mode, 1.0 and 1.5 text scale.
2. Arabic and French UI, RTL navigation, scan report and comparison sheet.
3. Today → task sheet → water action; Progress → challenges; Me → profile,
   reminders, language, wellbeing and skin routine.
4. Premium preview: verify it remains a preview with one back action.
5. Splash and launcher icon on Android 10–12 and Android 13+.
