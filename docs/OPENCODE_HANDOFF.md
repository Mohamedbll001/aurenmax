# OpenCode handoff — Sprint 11B profile, ranks and community UI

> This records the source branch before integration. The [Sprint 12 handoff](INTEGRATION_HANDOFF.md) supersedes the merge and rank presentation instructions below.

**Branch:** `sprint/profile-community-11b` · **Base:** `46e5d1a`
(Sprint 09 advanced appearance report)

**Status:** complete and ready for owner review. Host checks are green and the
internal release APK is built. This branch has not been merged. Codex branch
`sprint/ranking-11a` was not modified or merged.

## Goal

Turn AurenMax into a polished, competitive self-improvement app focused on the
Profile and a clearly-labelled Community preview:

1. Profile redesign: customizable banners and avatars, display name, level, XP,
   current rank, streak, rank progression, achievement badges, Free/planned
   Premium presentation, accessible settings and privacy controls.
2. Original rank badge artwork for Bronze, Silver, Gold, Platinum, Diamond,
   Master and Legend (custom-painted, no image dependencies).
3. Community interface using real local data only: global XP leaderboard and
   weekly leaderboard (clearly labelled previews, not connected, no fabricated
   users), weekly challenges (from the local habit journey), public profile
   preview (local only) and an Appearance Rank concept preview marked
   unavailable.
4. Whole-app polish: streamlined onboarding, four-tab navigation (Home, Scan,
   Progress, Profile) with Coach moved to a top-level route, Premium benefits
   preview, consistent dark-violet identity, lightweight motion that honours
   reduce-motion.
5. Verification: format, analyze, tests, synthetic UI screenshots and the
   internal release APK.

## Outcome

- **Profile:** identity hero with nickname + avatar/banner presets stored in
  existing encrypted settings (`profile_avatar` compatible, new
  `profile_banner`), community entry, rank progression, achievement grid,
  membership preview, daily care cards, existing reminders/language/wellbeing/
  Coach memory settings and privacy summary.
- **Rank art:** custom-painted `RankBadge` for all seven tiers. Domain
  `HabitRank` unchanged; `elite` is presented as **Legend**. Tier row is
  horizontal-scrollable and honours reduce-motion.
- **Community:** local weekly challenges, real local total/week XP, global and
  weekly leaderboards marked Preview / Not connected with no other members,
  local-only public profile preview, and Appearance Rank marked Concept /
  Unavailable with an explicit no-attractiveness-rating note. Weekly XP is
  read-only from existing `xp_events` for task completions in the local
  Monday–Sunday week.
- **Navigation/onboarding:** four-tab shell, `/coach` opened from Home app bar,
  `/community` top-level route, onboarding step indicator and benefit tiles.
- **Localization:** 61 new ARB keys in all four locales (505 keys each).
- **Evidence:** 294 tests passing, synthetic screenshots in
  `docs/screenshots/sprint-11b/`, full report in `docs/SPRINT_11B_REPORT.md`.

## Baseline (before Sprint 11B changes)

| Check | Result |
| --- | --- |
| `flutter analyze --no-pub` | No issues found |
| `flutter test --no-pub` | 284 passed, 0 failed |
| `flutter pub get --offline` | dependencies resolved from local cache |

## Final verification

| Check | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test` | 208 files checked, 0 changes |
| `flutter analyze --no-pub` | No issues found |
| `flutter test --no-pub` | 294 passed, 0 failed |
| `flutter test --no-pub tool/screenshot_capture_test.dart` | 3 passed |
| `flutter build apk --flavor internal --release --no-pub` | succeeded |

Internal APK: `build/app/outputs/flutter-apk/app-internal-release.apk`
(96,231,976 bytes; SHA-256
`8dd4e6e1a07bf3865669a1c00c7afc920b2bb4657b2c54aab828ed20ea6eb8e0`;
`com.aurenmax.ai.internal` `1.0.0+1`; verified internal signer
`9cbe6fb1b3361450aef28439b13871c6dbb7f57df473ec4517de2cab03bcaa45`).
Manifest checks: no `INTERNET`, `allowBackup=false`, backup exclusion
resources present, non-debuggable.

## Decisions taken

- Keep `/today`, `/scan`, `/progress`, `/me` and `/coach` route paths for
  compatibility. The shell has four branches in the order Home, Scan, Progress,
  Profile. `/coach` and `/community` are top-level pushed routes.
- Keep the existing `HabitRank` domain values unchanged (`elite` included).
  Presentation maps `elite` to the new Legend badge and label. No domain or DAO
  files are edited.
- Weekly XP for the community screen is read through the existing public
  `AppDatabase.xpEvents` table getter (a read-only query in a new application
  provider), keyed by the date prefix of task XP source ids. No schema or DAO
  changes.
- Profile banner and avatar presets are stored in existing `app_settings` keys
  (`profile_avatar` stays compatible with existing values; new
  `profile_banner` key). Defaults are Star and Aurora.
- New UI strings are added to all four ARB files (en, fr, ar, es) and generated
  with `flutter gen-l10n`. No hardcoded user-visible copy.
- Screenshots are synthetic host renders from `tool/screenshot_capture_test.dart`
  with bundled fonts and a host Arabic fallback for QA only; not store assets.

## Work log

- [x] Explored repository, tests, l10n rules and baseline checks.
- [x] Shared profile identity presets and original rank badge artwork.
- [x] Localization keys and generated bundle.
- [x] Profile redesign.
- [x] Community interface.
- [x] Navigation, Home, Progress, onboarding and Premium polish.
- [x] Tests, format, analyze.
- [x] Synthetic screenshots.
- [x] Internal APK build and verification.
- [x] Sprint report, project docs, commit and push.

## File map

- Shared profile presets: `lib/shared/profile/profile_identity.dart`
- Original artwork: `lib/app/ui/profile_art.dart`, `lib/app/ui/rank_badge.dart`
- Profile: `lib/features/me/` (application customization + presentation cards,
  edit sheet, rank progression, achievements, membership/settings/privacy)
- Community: `lib/features/community/` (local providers, route constant,
  honest preview screen)
- Navigation: `lib/app/router.dart`, `lib/app/navigation_bar.dart`,
  `lib/features/coach/application/coach_routes.dart`
- Onboarding: `lib/features/onboarding/presentation/welcome_page.dart`,
  `onboarding_screen.dart`
- Localization: `lib/l10n/app_{en,fr,ar,es}.arb` + generated files
- Tests: `test/features/profile/profile_screen_test.dart`,
  `test/features/community/community_test.dart`,
  `test/features/onboarding/onboarding_welcome_test.dart`, plus updated
  navigation/language/Coach memory/UI acceptance tests
- Synthetic captures: `tool/screenshot_capture_test.dart`,
  `docs/screenshots/sprint-11b/*.png`
- Report: `docs/SPRINT_11B_REPORT.md`

## Remaining / follow-up

- Physical Android, TalkBack, RTL/native-speaker and large-text acceptance on
  the internal APK remain pending because no device/emulator is available.
- Owner approval is required before merging this branch; integration order with
  `sprint/ranking-11a` is up to the owner.
