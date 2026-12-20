# Sprint 12 — Profile and lifetime habit ranks

**20 December 2026 · `sprint/integration-12` · Internal QA only**

The merge preserves [Sprint 11A](SPRINT_11A_REPORT.md) at `d2f118a` as its
first parent and [Sprint 11B](SPRINT_11B_REPORT.md) at `1696a04` as its
second. Both came from Sprint 09 at `46e5d1a`, which includes the camera
hotfix at `6048d3f`. The integration targets only `sprint/integration-12`.
**M22 and production approval remain withheld.**

## What changed

Profile, Progress, Community and the share preview now display the same
[seven medals](../lib/app/ui/rank_badge.dart) and localized names. The top
tier is `HabitRank.legend` in the domain and appears as Legend, Légende,
الأسطورة or Leyenda. The temporary alias, duplicate palette and obsolete
score threshold are gone. No tier is persisted or migrated.

[RankProgressionCard](../lib/features/me/presentation/rank_progression_card.dart)
watches `rankProgressProvider`. The card shows eligible task XP and credited
days, the next tier's two minimums and the two remaining amounts. Its bar
uses the smaller fraction of the XP and day steps between ranks. Meeting one
requirement leaves zero on that side. Legend fills the bar and has no next
tier. A failed read offers retry without showing a reset to Bronze.

| Display | Input | Effect of undo |
| --- | --- | --- |
| Auren Score | Average daily completion since the first plan, up to 28 calendar days, with zero for missed days | Recomputes from current checkboxes |
| Daily, weekly and monthly challenges | Distinct local dates with a checked task in each period | Can lose a day when its last task is unchecked |
| Level and total XP | Entire existing ledger, including historical events | Retained |
| Lifetime rank | Eligible task awards and distinct credited plan dates, using [both thresholds](SPRINT_11A_REPORT.md#rules-for-users) | Retained |
| Local weekly XP | Same eligible awards on Monday through Sunday by local plan date | Retained within that week |

The [shared query](../lib/core/database/daos/gamification_dao.dart) joins
each 10 XP task event to the exact saved `date:taskKey`. A date prefix
alone is insufficient. A repeat completion cannot pay again. Missing tasks,
unrelated sources and wrong amounts stay out of both rank and weekly XP.
The [weekly provider](../lib/features/community/application/community_providers.dart)
uses the award constant from `level_logic.dart` and the local calendar from
`todayKeyProvider`. The next Monday is exclusive.

The [proposed competition week](RANKING_BACKEND.md) uses server acceptance
times from Monday 00:00 UTC until the next Monday. Local credits cannot
establish competitive placement. Both leaderboard previews show only the
device owner's values. The public profile stays local. Appearance Rank stays
unavailable. There are no fabricated entries, live services, attractiveness
scores, payments or Gemini calls.

## Integration checks

- Retained the four tabs, Coach from Home, Community from Profile, welcome
  steps, age gate, consent, nickname, six avatars, four banners, achievements,
  membership preview and existing settings. The share card contains the
  brand, habit score and lifetime rank. It excludes profile identity, photos
  and measurements.
- Compared Android and scan sources against Sprint 09. The capture hotfix,
  report and camera retry paths are unchanged. Database schema v9, encrypted
  storage implementation, dependencies and lockfile are unchanged.
- Kept both changelog entries and resolved the duplicated decision number.
  [D28 and D29](DECISIONS.md#d28--lifetime-habit-rank-and-private-progress-sprint-11a)
  cover lifetime rank and local Profile/Community respectively.
- Regenerated the four localization bundles. All four ARBs have the same
  507 message keys. The hardcoded UI copy regression passed.

## Host verification

Flutter 3.47.7, Dart 3.13.5 and the Android Studio JDK on Linux. Dependencies
resolved with `flutter pub get --offline --enforce-lockfile`.

| Check | Result |
| --- | --- |
| `dart format --output=none --set-exit-if-changed lib test tool` | 214 Dart files, zero changes |
| `flutter analyze --no-pub` | No issues |
| `flutter test --no-pub --reporter expanded` | 310 passed |
| `bash tool/test_capture_checks.sh` | 16 assertions passed |
| `bash tool/test_reminder_clock.sh` | 30 assertions passed |
| `flutter test --no-pub --reporter expanded tool/screenshot_capture_test.dart` | 4 passed, 21 PNGs at 780 × 1688 |
| `flutter test --no-pub --reporter expanded test/core/database/wellbeing_migration_test.dart test/core/database/encrypted_database_store_test.dart` | 5 passed on a separate run, also included in the 310 |

The encrypted v8 to v9 test compares preserved rows, including the avatar,
scan and ledger, and checks the migrated task credit. The encrypted v9
reopen test checks the saved nickname, avatar and banner alongside legacy
awards, orphan exclusion and replay protection. Other store tests cover
unavailable keys, file and journal confidentiality and confirmed recovery.
The full suite emitted Drift debug warnings from tests that create multiple
database instances. All assertions passed.

## Synthetic screenshots

[All 21 QA captures](screenshots/sprint-12/) use the real app router,
providers, plan generator and completion service with an in-memory database
and a fixed clock on Friday, 18 December 2026. The harness uses bundled
fonts, Material icons and a host Noto Sans Arabic fallback. These renders
are for layout review. Device and store captures remain outstanding.

- [Platinum](screenshots/sprint-12/05-profile-rank-progression.png) has 340
  XP over nine credited days. Diamond needs 160 more XP and three more
  days. The bar shows 20%. [Community](screenshots/sprint-12/11-community-leaderboards.png)
  shows 340 total XP and 180 local weekly XP. See also the
  [Arabic rank card](screenshots/sprint-12/13b-profile-rank-ar-rtl.png).
- The Legend fixture completes 26 four-task plans, takes a 14-day break and
  completes one task today. Its 1,050 XP and 27 credited days earn Legend
  while the 28-day score is 47. Compare
  [Profile](screenshots/sprint-12/15-legend-profile.png),
  [Community](screenshots/sprint-12/16-legend-community.png),
  [Progress](screenshots/sprint-12/17-legend-progress.png) and the
  [share preview](screenshots/sprint-12/18-legend-share-preview.png).
  The capture test stops before any native share action.

## Internal APK verification

`flutter build apk --flavor internal --release --no-pub` succeeded.
`tool/verify_android_signer.sh` verified the application ID and expected
[development certificate](SPRINT_09_REPORT.md). Android Build Tools 36.0.0
confirmed a single signer and APK Signature Scheme v2.

| Property | Verified value |
| --- | --- |
| Local artifact | `build/app/outputs/flutter-apk/app-internal-release.apk` |
| Package | `com.aurenmax.ai.internal` version `1.0.0+1` |
| Bytes | 96,264,828 |
| APK SHA-256 | `a5c9ebea7af6bca68fde452f42d60820c451d7503a13e9c2bcfd5f7610a055ec` |
| Development signer SHA-256 | `9cbe6fb1b3361450aef28439b13871c6dbb7f57df473ec4517de2cab03bcaa45` |

AAPT2 confirmed `allowBackup=false`, both backup and extraction rule
resources, and the absence of `INTERNET` and `debuggable`. The APK contains
the encrypted SQLite library for all three Android architectures. The
arm64 and x64 native build cache entries came from the Sprint 11B worktree
after SHA-256 verification against the locked sqlite3 package. The APK, native libraries and signing keys
are excluded from Git. The build tools emitted SDK XML and Java
native-access warnings. Build and signature verification both succeeded.

This evidence covers the host and internal artifact. Physical upgrade,
camera calibration, notification delivery, accessibility, native sharing,
language review and wellbeing acceptance remain open. See the
[integration handoff](INTEGRATION_HANDOFF.md) and
[device checklist](DEVICE_TEST_CHECKLIST.md). No production build, release
approval or merge into `main` is part of this sprint.
