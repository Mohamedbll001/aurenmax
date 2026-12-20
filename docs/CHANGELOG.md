# Changelog: AurenMax

## [1.0.0] - 2026-10-16
### Added
- Initial project setup (M0).
- Project documentation: BLUEPRINT, CLAUDE, PROGRESS, ARCHITECTURE, DECISIONS.
- Base Flutter application structure.

## M4: Onboarding, age gate, consent
- Onboarding flow (Welcome, birth year, 3 consents, nickname + goals) in `lib/features/onboarding`.
- Age gate: birth year only, under 18 sees the "18+ only" screen and nothing is saved.
- Consents are written to `consent_log` (append-only) with `policyVersion` 1.0, in one transaction with the profile.
- `routerProvider` (Riverpod) with `redirect`: onboarding not done goes to `/onboarding`.
- `AurenMaxApp` shows the logo until `onboardingDoneProvider` is known (no flash of /today).
- Tests: age gate, controller, redirect, full UI flow (23 tests total).

## M5: Today screen with rule-based plan
- Schema v2: `daily_tasks` table (migration from v1 keeps all data).
- Rule-based plan generator (3-5 tasks, always water, rotates daily, no AI).
- Today screen: greeting, progress ring, task rows, detail sheet with "why it matters" and Mark done.
- The plan is rebuilt when the app resumes on a new day.

## M6: Streaks, XP, levels, achievements
- Schema v3: `xp_events` (idempotent ledger), `streaks`, `user_achievements` (migration keeps all data).
- Pure logic with unit tests: streak (missed day, month/year, DST, clock back), levels, achievements.
- `GamificationService.completeTask` does task + XP + streak + achievements in one transaction.
- Today: streak flame, XP / level bar, +XP snackbar, achievements sheet.

## M7: Trackers (water, sleep)
- Schema v4: `water_logs`, `sleep_logs` (migration keeps all data).
- Today: water card (+250 ml, undo, progress toward the goal).
- Me: water goal, sleep entry (two time pickers, optional quality), weekly bars drawn with Flutter widgets.
- Invalid sleep (under 1 h or over 16 h) is rejected and not saved.

## M8: Local reminders
- Reminders card on Me: daily plan, water, wind down. Off by default, max 2 a day, quiet hours 22:00-08:00.
- Permission primer dialog before the Android prompt.
- Inexact daily scheduling (no exact-alarm permission), re-applied at app start.
- compileSdk 37 for flutter_local_notifications 23 and androidx.core 1.19; targetSdk and minSdk unchanged.
- Emulator (API 35): notification shown and next day scheduled. Real-device and reboot tests pending.

## M9: AI provider and Ollama
- `AiProvider` interface with streaming replies and typed failures.
- Ollama provider for debug builds, unit tests, and `tool/ai_smoke.dart`.

## M10: Coach chat
- Coach screen: streaming replies, Stop, Retry, delete chat, suggestions, "AI can be wrong" note.
- Schema v5: `chat_messages` in the encrypted database (migration test from v4).
- Safety: system prompt rules, plus a crisis phrase check that runs before the model is called.
- Replies are capped at 400 tokens (stops repetition loops). History limit 12 messages, input limit 1000 characters.
- Emulator: streaming and saved history checked against a local Ollama.

## M10.5 (part 1): Localization setup
- `flutter_localizations` and `intl`. ARB files in `lib/l10n` (en, fr, ar, es). The generated code is committed.
- Language picker on Me: phone language or one of the four. Saved in `app_settings` (key `language`).
- A phone language we do not support gets English.
- Next: each screen moves to translated strings, one commit per area.

## M10.5b — Finish localization

- Localized the screens, accessibility labels, background reminders, consent and deterministic crisis copy in English, French, Arabic and Spanish.
- Added translation and placeholder checks, Arabic restart and narrow-layout coverage, Arabic digit entry and reminder locale tests. The hardcoded-copy baseline is now empty.

## M10.6 — Security hardening

- Checks full-date adult eligibility and rechecks borderline legacy profiles without changing their goals or history.
- Requires the correct key for an existing vault, adds confirmed local reset, and excludes local data from Android backup and transfer.
- Restricts debug Ollama to host loopback, removes raw provider and storage logs, and adds multilingual input and streamed-output safety checks.

## M11 — Coach memory

- Added a localized memory editor under Me with manual add, edit, per-entry AI opt-in, and confirmed individual and bulk deletion.
- Added the encrypted v5-to-v6 migration and bounded coach context. Tests cover migration, concurrent limits, disabled memories, quoting, and vault reset.

## M12 — AI plan generation

- The development AI can choose a missing day's tasks from the existing catalog using goals and enabled memories. Plans use schema-constrained output with local validation, one retry for invalid output and deterministic offline fallback.
- Added deadlines and transport cancellation. Existing plans, localization and task rewards continue to use the stable stored task keys.

## Commercial MVP — Stability and interface

- Improved bottom tab targets, selected states, keyboard behavior and Android system insets. The Today greeting and trackers remain visible while the plan loads.
- Added a shared AurenMax mark for Flutter startup, onboarding, Today, and the Android adaptive launcher and splash.
- Coach turns have a bounded deadline, Stop, and retry without duplicate user messages. Local safety decisions and Latin-letter Darija validation run before a reply is saved. Debug Ollama supports a smaller default and a configurable timeout.

## Commercial MVP — M13–M15 face capture and vault

- Added Android camera permission handling, a guided two-angle flow, capture quality feedback, and shape and proportion estimates based on on-device landmarks.
- Added explicit encrypted photo saving and confirmed deletion. The encrypted scan index migrates to schema v7 and recovers interrupted saves and deletions. Saved scans have a 24-hour cooldown.

## Commercial MVP — M16–M17 appearance report

- Added a localized style report with a shape estimate, optional measurements, uncertainty, shape-informed suggestions and a next step. Profile measurements have no effect on habit rewards.

## Commercial MVP — M18–M21 progress and skincare

- Added encrypted photo history and an interactive comparison of two saved dates.
- Added rolling habit reports, editable morning and evening routines, and a history of non-diagnostic appearance observations entered by the user. Routine completion reuses matching daily tasks and their existing rewards.

## Commercial MVP — Habit ranks, challenges and sharing

- Added Auren Score, seven habit ranks, reduced-motion-aware rank transitions, daily and weekly challenges, local monthly seasons and the existing achievements as badges.
- Added private profile customization and shareable PNG cards with only habit score, rank and app branding. Prepared a future opt-in leaderboard interface.

## Commercial MVP — Free and Premium preview

- Added the localized plans preview and the offline entitlement interface. Documented the secure Gemini gateway, verified entitlements, account and leaderboard boundaries, and operating-cost assumptions.

## Sprint 03 — Security, safety and stability

- Added M22 wellbeing guardrails: schema v8 `wellbeing_flags`, excessive-scan detection with a gentle check-in, multilingual distress and restrictive-language detection, and an offline Wellbeing support screen reachable from Scan, Me and Coach.
- Broadened deterministic coach safety for crisis, distress, restrictive eating, appearance distress, rating and medical requests in English, French, Arabic and Spanish, including common Latin-letter Darija. Safety replies never call the model and one local flag is kept per concern kind.
- Fixed the quiet-hours boundary: a reminder exactly 60 minutes before quiet start is rejected, and the default wind-down time is 20:30.
- Fixed reminder timezone handling: the next local instant is preserved with `TZDateTime.from`, and a failed IANA lookup falls back to the device's whole-hour offset instead of UTC.
- Added owner-supplied release signing configuration with a debug fallback for internal builds only. No signing credentials were generated or committed.
- Added migration, DAO, safety, scan-frequency and resources-screen regression tests; updated the README, architecture, decisions and project handoff.

## Sprint 04 — Reminder remediation

- Preserve legacy reminder preferences while cancelling invalid schedules on upgrade and reapplication.
- Schedule one Android inexact alarm at a time from the requested wall clock. Handle DST gaps and overlaps, fractional offsets and clock changes, and check quiet hours again before posting.

## Sprint 04 — Coach safety remediation

- Catch the reviewed Moroccan Darija crisis variants and reject harmful directions, appearance ratings and insults in model replies.
- Omit flagged turns and their local replies from model history. Keep ordinary Spanish activity questions and supportive meal advice available.

## Sprint 04 — Android signing remediation

- Added a separate internal Android build flavor.
- Made production builds require a matching owner-supplied signing certificate. Added CI and local APK signature checks with a disposable fixture.

## Sprint 04 — Wellbeing data lifecycle and acceptance

- Added a partial unique SQLite index in encrypted schema v9. Kept legacy records and resolved duplicate open flags during migration.
- Added atomic severity escalation, expiry, chat-linked deletion and localized controls for all derived wellbeing data. Dismissing a scan pause consumes its attempts and preserves the save cooldown.
- Disabled duplicate reminder actions during permission checks and showed scheduling errors in the current locale. Updated the internal debug and release-mode device checklist.

## Sprint 05A — Security and validation

- Expanded Coach detection of explicit under-18 disclosures and kept the restriction local to that chat, with priority for deterministic crisis guidance.
- Independently reran signing and strengthened encrypted migration, retention and Android reminder checks. Added repeatable physical acceptance procedures.

## Sprint 05B — Face analysis and styling focus

- Added scale-independent front-photo geometry, visible landmark coverage and conservative face-shape estimates while preserving legacy reports.
- Strengthened camera quality validation and capture timeout handling, and added a session-local styling and skincare focus.
- Added synthetic geometry and native quality tests, a repeatable Android calibration protocol, and a private appearance report proposal.

## Sprint 05C — Premium dark-violet UI polish

- Added a shared visual system: refreshed violet palette, typography additions, themed Material components and reusable surfaces, section headers, pills, icon badges, progress bars, metrics and state panels.
- Redesigned the floating navigation, brand mark, dark splash and launcher colors, plus Today, gamification, Progress, Scan results, photo comparison, Premium preview, Me, onboarding and supporting settings screens.
- Added 320 px, RTL and large-text widget coverage for the polished screens.

## Sprint 06 — Integration and product validation

- Integrated the security, scan and UI branches on `sprint/integration-06`. The polished report includes localized legacy and v2 geometry coverage and styling focus actions.
- Restored the Today task accessibility action and pre-Android-12 splash mark, improved shared text contrast, and reduced a Coach age-matching false positive.
- Added unified verification, a commercial readiness audit and physical acceptance instructions. [Sprint 06 report](SPRINT_06_REPORT.md)

## Sprint 07 — Physical acceptance and remediation

- Added an inline retry for failed onboarding writes and app-wide local-day rollover.
- Paged private scan history, deferred photo reads, and kept confirmed deletion available for unreadable reports.
- Buffered generated Coach replies until validation completed and added reproducible Android acceptance procedures.

## Sprint 07B — UI acceptance and commercial polish

- Added shared `AppInfoNote` and `AppSheetHeader` primitives, live-region loading states, merged metric semantics, and themed form controls, tooltips and text selection.
- Reworked the Auren Score hero, challenge cards, achievements, share sheet and rank palette; added a habit-only note and reduced-motion score ring.
- Split the appearance report into summary, optional measurements and styling panels with visible single-photo and broad-suggestion limits.
- Rebuilt the Premium preview as an honest free/planned comparison with one return action, no purchase flow and an unavailable label for planned features.
- Added six accessibility acceptance tests covering 48 dp targets, Arabic RTL, 200% text, reduced motion and 4.5:1 contrast.
- Added a truthful marketing asset plan with store screenshots, listing drafts, 10 short-form concepts and free/planned Premium rules. [Sprint 07B report](SPRINT_07B_REPORT.md) · [Marketing plan](MARKETING_ASSETS_PLAN.md)

## Sprint 11A — Offline habit ranks

- Restricted XP to completed plan tasks and preserved prior credits across retries, undo and encrypted restarts.
- Introduced lifetime Bronze through Legend progression and documented the OpenCode label handoff. Added offline contracts for a proposed competition service. [Sprint 11A report](SPRINT_11A_REPORT.md)

## Sprint 11B — Profile, rank badges and local Community preview

- Redesigned Profile around a customizable local identity hero (nickname plus original avatar and banner presets stored in existing encrypted app settings), level/XP/rank/streak metrics, rank progression, achievement badge grid, honest Free/planned Premium entry, daily care cards and existing privacy/settings cards.
- Added original custom-painted rank badges for Bronze, Silver, Gold, Platinum, Diamond, Master and Legend. Reduced motion stops tier animations.
- Added a Community route using real local data only: local habit challenges, local total XP and Monday–Sunday weekly task XP, plus clearly labelled Preview / Not connected global and weekly leaderboards, a local public-profile preview and an Appearance Rank concept marked Concept / Unavailable with a no-attractiveness-rating explanation. No accounts, network calls or fabricated members.
- Moved Coach to a top-level Home app-bar route and reduced the shell to four tabs (Home, Scan, Progress, Profile). Polished onboarding with a step indicator and welcome benefit tiles; Premium preview remains informational and unavailable for purchase.
- Added 61 new localized keys across all four ARB files (505 keys each in en, fr, ar, es) and regenerated localization code. Added profile/community/onboarding tests (294 tests total) and synthetic host screenshots under `docs/screenshots/sprint-11b/`. Built the internal release APK. [Sprint 11B report](SPRINT_11B_REPORT.md)

## Sprint 12 — Offline rank and Profile integration

- Merged Sprint 11B into the Sprint 11A history on `sprint/integration-12`. Profile shows lifetime task XP, credited dates and both amounts left. Progress and its share preview label the 28-day score and lifetime rank separately.
- Unified Legend artwork and labels in four languages. Local weekly XP and rank now use the same saved-task checks. Community explains how its local calendar differs from the proposed UTC competition week.
- Added encrypted settings and rank regressions and regenerated [synthetic QA screenshots](screenshots/sprint-12/). [Sprint 12 report](SPRINT_12_REPORT.md)
