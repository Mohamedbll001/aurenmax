# Sprint 11A · Offline habit ranks and competition design

> This records the source branch before integration. The [Sprint 12 handoff](INTEGRATION_HANDOFF.md) supersedes the merge and rank presentation instructions below.

**18 December 2026** · `sprint/ranking-11a` · Base `46e5d1a` · Implementation `9ab2f18`

Rank now advances from Bronze through Legend using earned task XP and distinct
credited dates. Checking a task twice, reopening the app or completing a routine
through another screen cannot pay twice. The app still works entirely offline.
The [online design](RANKING_BACKEND.md) and [Appearance Rank review](APPEARANCE_RANK_FEASIBILITY.md)
have no active services. **M22 and production approval remain withheld. No merge.**

## Rules for users

Each saved plan task earns **10 XP once per local plan date**. The first
credited task on a date adds one active day. Days can be nonconsecutive.
The highest row meeting **both** minimums wins. The XP thresholds follow
existing level starts. The day requirements carry over from the previous
habit badges and now count lifetime dates.

| Rank | Task XP | First completions | Distinct days | Corresponding level threshold |
| --- | ---: | ---: | ---: | ---: |
| Bronze | 0 | 0 | 0 | 1 |
| Silver | 50 | 5 | 3 | 2 |
| Gold | 150 | 15 | 5 | 3 |
| Platinum | 300 | 30 | 8 | 4 |
| Diamond | 500 | 50 | 12 | 5 |
| Master | 750 | 75 | 18 | 6 |
| Legend | 1,050 | 105 | 24 | 7 |

Five tasks on one day reach level 2 and remain Bronze. At 90 XP on four
days the rank is Silver. Gold needs another 60 XP and at least one more
credited day. A missed day can break a streak, but it cannot take away a
rank. Undo adjusts current completion, score and challenges. It keeps earned
XP, streak credit and unlocked badges. There is no daily login, scan, share,
streak, challenge or purchase bonus. Premium has no input to these rules.

## Audit and compatibility

| Area | Finding at the Sprint 09 base | Sprint 11A behavior |
| --- | --- | --- |
| Completion | Today and Routine use the same service. An update affecting zero tasks could award XP, advance the streak and unlock achievements. A repeat tap could replace the completion time. | Require a real pending task on the canonical date. Missing tasks, invalid dates and duplicate taps return zero gain without changing reward state. |
| Ledger | A read before insert relied on the existing unique constraint. The DAO accepted caller-supplied amounts. | One conditional insert selects a completed task and fixes the award amount. Only the original insert pays. Failures roll back the task, ledger, streak and achievements together. |
| Level | All saved XP counts. Level L begins at `25 × (L − 1) × L`. | Unchanged. A level can precede a rank while its day requirement is outstanding. Levels continue beyond Legend. |
| Streak | One credit per local date. UTC calendar subtraction avoids elapsed-hour errors. | Same date and backward dates leave the count unchanged. Consecutive days add one. A gap resets the next credit to one and preserves the best. Display falls to zero after yesterday is missed. |
| Score and rank | The rounded 28-day Auren Score and active dates within that window set the badge, ending at Elite. It could fall on undo or inactivity. | Score still averages daily completion fractions since the first plan, up to 28 days, including zero for missing days. Rank now reads lifetime awards. The displayed tier can change on upgrade because the rules changed. |
| Challenges | Current checkboxes drive daily, Monday-start weekly and monthly counts. | Local targets remain 1, 3 and 12 active dates. One completed task suffices for each date. No activity is sent online. |

The encrypted database remains schema v9. Rank is computed on demand, with
no migration, backfill, purge or second XP store. The stable identity is
`('task', 'yyyy-MM-dd:taskKey')`. The same task on a different plan date is a
different action. The rank query joins saved plan rows to matching 10 XP
task events, including previously undone tasks. Unrelated or orphaned events
stay in historical total XP and never qualify on their own for rank. Existing
achievements are preserved. No camera, wellbeing, vault, entitlement, profile,
localization, presentation, dependency or Android permission files changed.

The device clock and local database remain under the device owner's control.
Local progress cannot prove an action happened or qualify for public placement.
Only a future approved server can establish competitive credit.

## OpenCode integration

Import [habit_journey_provider.dart](../lib/features/gamification/application/habit_journey_provider.dart)
and [habit_journey.dart](../lib/features/gamification/domain/habit_journey.dart).
The latter exports [the ordered rank rules](../lib/features/gamification/domain/rank_progress.dart).

| Read in Riverpod | What to display |
| --- | --- |
| `ref.watch(rankProgressProvider)` | `AsyncValue<RankProgress>` for the current rank, XP and days. Handle loading and retry separately. A read failure must never look like a reset to Bronze. |
| `p.rank`, `p.next` | Localize the enum by name. The ordered rule list is `HabitRank.values`. Each tier exposes `minimumXp` and `activeDays`. Legend has no next tier. |
| `p.xp`, `p.creditedDays`, `p.xpRemaining`, `p.daysRemaining` | Show both remaining requirements. A zero means that requirement is already met. Use the app's localized numbers. |
| `p.fraction` | The smaller fraction of the XP and day steps from current to next threshold. The Silver example above is 40%. At Legend this is 1 and both remaining amounts are zero. |
| `ref.watch(habitJourneyProvider)` | Same rank alongside rolling score, daily, week and month progress. The pure `buildHabitJourney` helper now takes a required `rank`. Use the provider in screens. |
| [Existing providers](../lib/features/gamification/application/gamification_providers.dart) | Keep `totalXpProvider`, `levelProgressProvider`, `streakDaysProvider` and `unlockedAchievementsProvider` for their respective values. |

**Label handoff.** There are seven enum values. `HabitRank.elite` temporarily
aliases `HabitRank.legend` so the existing exhaustive palette still compiles.
The untouched screen and share card still translate the top badge as Elite.
OpenCode should map Legend in the palette and localize it in English, Arabic,
French and Spanish, then check the share sheet, RTL, large text and TalkBack.
Remove the alias once all callers use Legend. Explain the lifetime requirements
separately from the 28-day score. Keep profile names and private details off
share cards.

For mutations, await `gamificationServiceProvider.future`, pass the actual
saved row's date and key to `completeTask` or `uncompleteTask`, and use
`GamificationResult.xpGained`, `leveledUp` and `unlocked` for feedback.
Never award optimistic XP from a widget or write the ledger directly.
Routine already funnels through this service. The future gateways have no
provider, endpoint or enabled UI. Do not render sample standings as live.

## Verification

Flutter 3.47.7 and Dart 3.13.5, locked dependencies resolved offline.

| Check | Result |
| --- | --- |
| Baseline gamification suite | 28 passed before edits |
| Focused gamification, routine, daily-task and encrypted-store tests | 52 passed including the three UTC competition tests |
| Changed Dart files, format check | 15 checked, zero changes |
| `flutter analyze --no-pub` | No issues |
| `flutter test --no-pub --reporter expanded` | 297 passed, including the three UTC tests |
| `bash tool/test_capture_checks.sh` and `bash tool/test_reminder_clock.sh` | 16 capture and 30 reminder assertions passed with the Android Studio JDK |

New coverage includes every rank boundary on both axes, monotonicity,
progress to the next tier, midnight across a UTC year boundary, distinct
challenge days, a provider promotion outside the score window, invalid and
missing tasks, 12 concurrent requests at a level boundary, Today/Routine
overlap, timestamp preservation, rollback and an encrypted v9 reopen.
Drift emitted debug warnings about multiple database instances in test
fixtures. The suite completed with no failures.

Before release, use a disposable encrypted upgrade on a physical Android
device, verify existing XP and vault access, exercise undo, restart, a missed
day and a routine through both entry points, then repeat the Sprint 09 camera
and wellbeing checks. No device acceptance, live service tests or signing
approval is claimed. Billing, Gemini, public comparisons and synchronization
remain disabled pending separate owner decisions.
