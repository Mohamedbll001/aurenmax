# Sprint 11B — Profile, rank badges and local Community preview

> This records the source branch before integration. The [Sprint 12 handoff](INTEGRATION_HANDOFF.md) supersedes the merge and rank presentation instructions below.

**18 December 2026** · `sprint/profile-community-11b` · Base `46e5d1a`
(Sprint 09 advanced appearance report)

The profile redesign, original rank artwork, local-only Community preview and
navigation polish are ready for owner review. Host analysis, the full test
suite, synthetic UI captures and the internal release APK are green. Physical
Android, TalkBack and native-speaker acceptance remain pending. This branch has
not been merged, and `sprint/ranking-11a` was not touched.

## Objective

1. Redesign Profile with a customizable local identity, clear progress
   metrics, original rank badges, achievements, honest Free/Premium
   presentation and existing privacy/settings controls.
2. Give the seven habit ranks original, self-contained medal artwork
   (Bronze, Silver, Gold, Platinum, Diamond, Master and Legend).
3. Add a Community interface that uses real local data only. Online
   leaderboards and public profiles are clearly labelled previews with no
   fabricated members or activity; Appearance Rank is marked unavailable.
4. Polish the app shell and onboarding: four tabs (Home, Scan, Progress,
   Profile), Coach on a top-level Home route, welcome benefit tiles and step
   progress, consistent dark-violet surfaces, and reduced-motion support.
5. Verify formatting, analysis, tests, synthetic UI screenshots and the
   internal release APK.

## Constraints respected

- No changes to domain models, database schema or DAOs, scoring rules,
  backend, security, camera or encryption code.
- No paid services, new dependencies, cloud/network calls, accounts,
  billing, AI integration or payments.
- All new user-visible copy is localized in English, French, Arabic and
  Spanish. The hardcoded-string regression test has an empty baseline.
- Codex branch `sprint/ranking-11a` was neither modified nor merged.
- Existing route paths and user settings remain compatible.

## What changed

### Profile redesign and identity presets

- `lib/shared/profile/profile_identity.dart` defines six local avatar presets
  (star, moon, leaf, peak, flame, crown) and four banner presets (aurora,
  ember, tide, midnight), with safe fallback parsers.
- `lib/app/ui/profile_art.dart` paints the original avatar symbols and banner
  gradients. `features/me/application/profile_customization.dart` exposes
  streams for the selected presets and saves nickname, avatar and banner in one
  transaction. The banner uses the new `profile_banner` setting key;
  `profile_avatar` stays compatible with earlier values. No schema change.
- `me_screen.dart` now composes: identity hero with edit action, Community
  entry, rank progression, achievement badge grid, membership card, daily care
  cards (water and sleep), settings (reminders, language, wellbeing support,
  Coach memory) and local privacy summary. Existing settings widgets and keys
  are reused.
- `profile_edit_sheet.dart` offers a live banner/avatar preview, nickname field
  with the existing length limit, preset choice chips and a single Save action
  with an inline error state.

### Original rank badges and achievements

- `lib/app/ui/rank_badge.dart` contains a custom painter for seven tiers and a
  presentation-only mapping from domain `HabitRank` to `RankBadgeTier`.
  `HabitRank.elite` remains unchanged in the domain and is shown as **Legend**
  in the UI. The **Elite** label is never displayed.
- `rank_progression_card.dart` shows current rank, next tier requirement,
  progress, all seven tiers in a horizontally scrollable row (current tier
  emphasised, future tiers muted) and the habit-only explanation. Tier
  transitions use `Duration.zero` when reduce-motion is enabled.
- `achievement_badges.dart` presents unlocked and locked achievements in a
  two-column grid with count, progress, per-badge accessibility values and a
  link to the existing full achievements sheet.
- `profile_cards.dart` adds the honest Free/planned Premium membership card
  that opens the existing informational Premium preview, plus the local
  privacy and support entries.

### Community preview (local data only)

- `features/community/application/community_providers.dart` adds
  `weeklyXpProvider`: a read-only stream over existing `xp_events` rows that
  sums task XP whose source-id date prefix belongs to the current local
  Monday–Sunday week from `todayKeyProvider`. It does not alter schema, DAOs
  or rewards.
- `community_screen.dart` presents:
  - weekly challenges computed from the local habit journey (daily, weekly
    and monthly season progress);
  - global and weekly leaderboards labelled **Preview** and **Not connected**,
    explaining that no accounts or online service are connected and showing
    only the user's local total XP or local weekly XP;
  - a public profile preview built only from local display name, avatar,
    banner, level, rank, total XP and streak, with a "preview on this device
    only" note;
  - an Appearance Rank concept card labelled **Concept** and **Unavailable**
    stating that AurenMax does not rate attractiveness, rank people by
    appearance or use scans/photos for habit ranks.
- No fabricated members, rankings, scores or online activity are shown.
- Route constants live in `community_routes.dart` and `coach_routes.dart`.

### Navigation, onboarding and Premium

- `lib/app/router.dart` has a four-branch shell: Home (`/today`), Scan
  (`/scan`), Progress (`/progress`) and Profile (`/me`). `/coach` and
  `/community` are top-level pushed routes; `/me/memories` is unchanged.
- `lib/app/navigation_bar.dart` shows four tabs with Home and Profile labels
  and retains accessibility, haptics and reduce-motion-aware transitions. The
  Home app bar opens Coach via the `open-coach` action; Coach keeps its
  existing screen and back navigation.
- Onboarding stays a four-step flow (welcome, birth date, consent, profile)
  with a localized "Step X of Y" indicator and progress bar. The welcome page
  now includes private-by-design, simple-habits and progress benefit tiles,
  preserving existing age gate, consent and test labels.
- The existing Premium preview remains informational and unreachable from any
  purchase flow; Profile links to it from the membership card.

### Localization

- 61 new keys were added to `app_en.arb`, `app_fr.arb`, `app_ar.arb` and
  `app_es.arb`; all four files contain 505 matching keys. Generated
  localization files were refreshed with `flutter gen-l10n`.
- New tests assert Arabic RTL behavior at 320 px width and 160% text for
  Profile and Community.

## Verification

| Check | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 208 files checked, 0 changes |
| `flutter analyze --no-pub` | No issues found (includes `tool/`) |
| `flutter test --no-pub` | 294 passed, 0 failed, 0 skipped |
| `test/features/localization/hardcoded_strings_test.dart` | Passed (no new hardcoded UI copy) |
| `flutter test --no-pub tool/screenshot_capture_test.dart` | 3 capture tests passed |
| `flutter build apk --flavor internal --release --no-pub` | Succeeded |

Baseline before this sprint was 284 passing tests; 10 new tests were added in
`test/features/profile/profile_screen_test.dart`,
`test/features/community/community_test.dart` and
`test/features/onboarding/onboarding_welcome_test.dart`. Existing navigation,
language, Coach memory and UI acceptance tests were updated for the four-tab
shell and scrolling layout without changing their behavior guarantees.

Coverage highlights:

- Profile: rank grid shows all seven tiers and Legend only, no "Elite" label;
  original rank badges paint without errors; reduce-motion forces tier
  animation duration to zero; profile edit persists nickname, avatar and
  banner to encrypted settings and updates the hero; Community and Premium
  links work; privacy card remains reachable.
- Community: `weeklyXpProvider` includes only task XP in the current Monday–
  Sunday local week (boundary days and non-task events excluded); screen
  shows real local weekly/total XP and local challenges; all online/public/
  appearance features display honest Preview / Not connected / Unavailable
  labels; 320 px Arabic RTL at 160% text holds without overflow; Coach opens
  from Home with four tabs only.
- Onboarding: welcome benefits and step progress appear in English and advance
  to step 2 at narrow width with large text.

## Synthetic UI screenshots

`tool/screenshot_capture_test.dart` renders demo data in a synthetic host
environment at 390 × 844 logical pixels (exported at 2× to 780 × 1688 PNG)
under `docs/screenshots/sprint-11b/`. The harness loads the bundled
PlusJakartaSans, SpaceGrotesk and MaterialIcons fonts plus a host Noto Sans
Arabic fallback for RTL captures only; it is not part of production code.
These are synthetic QA captures, not real-device store assets.

| File | Screen |
| --- | --- |
| `01-onboarding-welcome.png` | Onboarding welcome, step 1 of 4, benefit tiles |
| `02-home-today.png` | Home today after seeded local habit activity |
| `03-profile-overview.png` | Profile hero, metrics, Community entry, rank card |
| `04-profile-edit-sheet.png` | Customize profile sheet with banner/avatar presets |
| `05-profile-rank-progression.png` | Rank progression, current Platinum and lower tiers |
| `05b-profile-rank-legend.png` | Right side of rank row showing Diamond, Master, Legend |
| `06-profile-achievements.png` | Achievement grid and unlocked/locked badges |
| `07-profile-membership.png` | Free/planned Premium membership card |
| `08-profile-settings-privacy.png` | Language chips, wellbeing, Coach memory, privacy |
| `09-premium-preview.png` | Existing honest Free vs planned Premium preview |
| `10-community-challenges.png` | Community header and local weekly challenges |
| `11-community-leaderboards.png` | Preview/Not connected leaderboards with local XP |
| `12-community-public-preview.png` | Public profile preview and Appearance Rank concept |
| `13-profile-ar-rtl.png` | Arabic RTL Profile overview |
| `14-community-ar-rtl.png` | Arabic RTL Community challenges |

## Internal release

`flutter build apk --flavor internal --release --no-pub` succeeded after the
final code changes.

| Artifact | Verified value |
| --- | --- |
| Local APK | `build/app/outputs/flutter-apk/app-internal-release.apk` |
| Application | `com.aurenmax.ai.internal` · `1.0.0+1` (versionCode 1) |
| Size | 96,231,976 bytes · 96.23 MB · 91.77 MiB |
| APK SHA-256 | `8dd4e6e1a07bf3865669a1c00c7afc920b2bb4657b2c54aab828ed20ea6eb8e0` |
| Internal development signer SHA-256 | `9cbe6fb1b3361450aef28439b13871c6dbb7f57df473ec4517de2cab03bcaa45` |

`tool/verify_android_signer.sh` confirmed the expected internal development
certificate and application ID. Manifest inspection confirmed `allowBackup=false`,
both backup exclusion resources present, no `INTERNET` permission and no
debuggable flag. These are static host checks; no emulator or physical device
was used for this run.

## Physical acceptance still required

1. Install/upgrade the internal APK on a consenting test device and verify
   Profile editing (nickname, banner, avatar) survives an app restart and does
   not affect habits, XP or stored scan data.
2. Check the seven rank badges, Legend label for the top domain tier,
   reduce-motion behavior, long-press/screen-reader semantics and narrow/large
   text layouts on real hardware.
3. Verify four-tab navigation, Home → Coach back behavior, Community entry,
   Premium preview and all settings rows (reminders, language, wellbeing,
   Coach memory) including Android back and insets.
4. Review Community honesty labels with native speakers in English, French,
   Arabic and Spanish, including RTL reading order and TalkBack. Confirm no
   online member, ranking or activity data appears.
5. Treat the bundled screenshots as synthetic QA captures only; follow the
   marketing plan's requirement for real device captures before store use.

## Next step

Reply with approval to merge or request changes. Do not merge into
`sprint/ranking-11a`; owner review decides integration order.
