# Architecture: AurenMax

## Overview
Privacy-first AI coach using a layered, feature-first architecture.

## Layers
1. **Presentation**: Flutter widgets, Riverpod controllers.
2. **Application**: Use cases (e.g., `RunFaceScan`).
3. **Domain**: Entities, repository interfaces, and safety rules.
4. **Data**: Drift (SQLite + SQLCipher), AI Providers, secure storage.

## AI Design
- **Measure with Code, Explain with LLM**: Deterministic metrics are calculated on-device; the LLM only interprets those metrics.
- **Provider Abstraction**: `AiProvider` interface allows switching between Ollama (dev), on-device, and cloud providers.

## Data Privacy
- **Encrypted Vault**: Photos and the database are encrypted at rest.
- **Local-First**: The device is the source of truth; cloud sync is opt-in only.
- M10.6 opens the encrypted database before returning it to callers. `EncryptedDatabaseStore` handles key availability, file authentication and the confirmed reset of the database, SQLite sidecars and key. The gate cancels reminders as part of reset. Android excludes app data from backup and device transfers. [Android backup rules](https://developer.android.com/identity/data/autobackup)

## Onboarding (M4)
- `features/onboarding/domain`: `age_gate.dart` (pure functions), `onboarding_constants.dart` (consent types, goals, policy version).
- `features/onboarding/application`: `OnboardingController` (Notifier holding the form state, `complete()` validates then writes consents + profile in one transaction), `onboardingDoneProvider` (reads `onboardingDone` once from the encrypted DB).
- `features/onboarding/presentation`: `OnboardingScreen` (4 steps with AnimatedSwitcher, plus the 18+ blocked view).
- `app/router.dart`: `routerProvider` with `redirect` driven by `onboardingDoneProvider`, `refreshListenable` updated when it changes.
- `app/app.dart`: waits for `onboardingDoneProvider` before building the router.
- M10.6 checks the full birth date in memory and stores the birth year and adult confirmation. Legacy profiles in a borderline year or with missing age data enter an age recheck and keep their existing data.
- Tests use `test/helpers/pump_app.dart` (in-memory DB + fixed clock).

## Today (M5)
- `features/today/domain`: `plan_templates.dart` (templates by goal), `plan_generator.dart` (pure `buildPlan`).
- `features/today/application`: `todayKeyProvider`, `profileProvider`, `todayTasksProvider` (creates the day's plan, then streams tasks).
- `features/today/presentation`: `TodayScreen` (invalidates `todayKeyProvider` on app resume).
- `core/database/daos/daily_tasks_dao.dart`, `core/date_key.dart`.
- Widget tests: `test/helpers/pump_app.dart`. Call `await disposeApp(tester)` at the end of every `testWidgets` that uses `pumpAurenMax` (flushes drift's cleanup timer). `settle()` pumps a bounded number of frames, never `pumpAndSettle`.

## Gamification (M6)
- `features/gamification/domain`: `streak_logic.dart`, `level_logic.dart`, `achievement_rules.dart` (pure Dart).
- `features/gamification/application`: `GamificationService` (one transaction per completion), `gamification_providers.dart`.
- `features/gamification/presentation`: `ProgressCard` and the achievements sheet.
- `core/database/daos/gamification_dao.dart`.

## Trackers (M7)
- `features/trackers/domain`: `water_logic.dart`, `sleep_logic.dart` (pure Dart).
- `features/trackers/application`: providers (goal, today, week) and `TrackersActions`.
- `features/trackers/presentation`: `WaterCard`, `WeeklyBars`. `features/me/presentation/me_screen.dart` has the water goal and sleep entry.
- `core/database/daos/trackers_dao.dart`.

## Reminders (M8)
- `features/reminders/domain`: pure Dart rules and storage keys in `app_settings`.
- `application`: `NotificationScheduler` interface and `RemindersService` (validate, save, apply).
- `data/local_notifications_scheduler.dart` uses the plugin for Android permission and passes a validated set of requested wall times to the native receiver. Android schedules the next one-shot inexact alarm with device timezone rules and checks quiet hours at delivery.
- `presentation`: `RemindersCard` (Me screen) and `ReminderBoot` (reapplies saved settings at startup, on resume and after locale changes). The receiver also handles reboot, package replacement, device clock and timezone changes. [Wall-clock policy](DECISIONS.md#d21--android-reminder-wall-time-and-delivery-policy)
- Quiet hours reject the exact 60-minute boundary before quiet start; the default wind-down time is 20:30 for a 22:00 quiet start.

## AI provider (M9)
- `features/ai/domain`: `AiProvider`, messages, failures, local-only rules (pure Dart).
- `features/ai/data/ollama_provider.dart`: `/api/chat` line-delimited streaming.
- `features/ai/application`: `aiProvider`, configured with `--dart-define`.
- Development builds default to `qwen3:1.7b`. The injected provider accepts `OLLAMA_MODEL` and `COACH_TIMEOUT_SECONDS` (60 seconds by default). The plan generator keeps its independent 12-second deadline and offline fallback.

## Coach (M10)
- `features/coach/domain/coach_rules.dart`: prompt, crisis check, limits (pure Dart).
- `application/coach_controller.dart`: send, stop, retry, clear. A turn counter stops old async work.
- `presentation/coach_screen.dart`: chat UI. It only depends on `AiProvider`.
- `core/database/daos/chat_dao.dart`: chat history.
- M10.6 uses deterministic localized replies for matched safety concerns and examines model output before publishing each accumulated update. Recognized sensitive user turns are omitted from later model context.
- The coach controller bounds total time for a model turn, closes an old stream on Stop or retry, and retains only the visible, checked text when stopped. A Darija reply is validated as a single structured response before display. Unclear input and invalid replies receive localized guidance.

## Coach memory (M11)

- Drift schema v6 adds `coach_memories`. `CoachMemoriesDao` validates writes, enforces the 30-row limit in a transaction and hard-deletes rows. The encrypted vault reset includes the table.
- The editor under Me supports manual goals, routines and preferences. A memory starts local-only and may be enabled for AI per item.
- The coach loads enabled memories for each request. It sends up to ten entries as one JSON data message of at most 800 characters, separate from the system rules. The app does not add this context message to chat history.

## AI plan generation (M12)

- `today/domain/plan_generator.dart` keeps deterministic template selection and defines `PlanGenerator`. `plan_schema.dart` validates the model's task-key selection against the eligible catalog. The only output is three to five unique existing keys with water included.
- `today/data/ai_plan_generator.dart` sends goals, date and approved bounded memory to the development AI provider. It requests schema-constrained JSON, validates the response independently, retries invalid output once, and falls back to the rule-based plan on failure. [Ollama structured outputs](https://docs.ollama.com/capabilities/structured-outputs)
- The Today stream checks the encrypted database first, cancels work on disposal, and uses the existing atomic create-if-missing DAO. The database row identities and gamification rules remain compatible with earlier plans.

## Localization (M10.5)
- `lib/l10n/*.arb` are the source of the texts. `flutter gen-l10n` writes `app_localizations*.dart` next to them.
- `features/localization/domain`: supported languages and storage rules (pure Dart).
- `application`: `languageChoiceProvider`, `appLocaleProvider`, `resolveAppLocale`.
- `presentation/language_card.dart`: the picker on the Me screen.
- M10.5b uses the same effective locale for widgets, reminder rescheduling and deterministic coach replies. Task and achievement copy looks up existing stable keys. The hardcoded-copy regression test has an empty baseline.

## Face capture and photo vault (M13–M15)

- Flutter owns consent, capture guidance, quality messages and review. The Android platform view uses CameraX for the front-camera preview and in-memory JPEG capture. The bundled ML Kit face detector supplies pose, landmarks and contours on-device. Separate detection and contour passes avoid assuming contour mode can reject multiple faces. [ML Kit Android guide](https://developers.google.com/ml-kit/vision/face-detection/android) · [CameraX preview](https://developer.android.com/media/camera/camerax/preview)
- Quality checks cover the capture's lighting, sharpness, position, relative face size and pose. Frontal geometry aligns and scales the contour to the eye axis, checks valid sections and returns an uncertain shape when heuristic matches overlap or depend on one width sample. V2 JSON stores a lower contour ratio and optional vertical spans from detected brow and nose landmarks. V1 JSON remains readable. The side-angle photo is for visual reference. [ML Kit face detection concepts](https://developers.google.com/ml-kit/vision/face-detection/face-detection-concepts)
- Schema v7 records date, deterministic geometry and write status in the encrypted database. The JPEGs use AES-256-GCM with a separate Android Keystore key and are stored under the app's no-backup directory. Only re-encoded pixels are retained. Processing and review use in-memory image data.
- A pending database row is a journal for each file pair. Files commit before the record becomes visible. Deleting hides the record before erasing the files, and startup retries interrupted operations. Reset erases the photos and their key before resetting the database. A completed scan starts a 24-hour cooldown that survives individual deletion.
- Android blocks screen capture while private photos are open. The release manifest removes internet permission, including permissions contributed by libraries. Google documents local image processing and separate SDK diagnostics. [ML Kit terms and privacy](https://developers.google.com/ml-kit/terms)

## Appearance report (M16–M17)

- `AppearanceCards` renders a stored scan's shape estimate, optional landmark ratios and localized hair, beard, glasses and grooming ideas. Broad recommendation groups use the available shape estimate. An uncertain estimate uses flexible styling and fit suggestions.
- The report offers a session-local focus and one short experiment with links to Today or the existing skincare routine. Appearance metrics stay in the scan vault and have no role in XP or streaks. Advice and localization run offline.

## Foreground day rollover and private history

The app root refreshes the local calendar key at midnight and on resume.
Today, habit reporting, tracker totals and routines use that shared day.
A task detail saves against its task's original date. Onboarding writes
consents, profile and the age-confirmation bit in one transaction and preserves
the active form when a write fails.

Scan history watches IDs and dates in batches and builds visible rows lazily.
A saved report reads its own geometry by ID, and its photos load on expansion.
Unreadable geometry leaves the individual confirmed deletion path available.
Coach generation buffers model chunks and checks the complete response before
publishing it or adding it to local history.

## Progress and skincare (M18–M21)

- Progress provides rolling seven- and thirty-day reports from the original saved task states. The photo timeline lists saved scan dates and decrypts the selected front photos into memory for comparison.
- The photo slider provides a visual comparison with lighting and pose caveats. It does not align landmarks. Skin appearance notes are manually chosen observations with visible uncertainty. No camera-derived skin condition is inferred.
- Morning and evening routine steps, completions and appearance notes are namespaced in encrypted app settings. Completing a routine also completes its existing Today task when that task is present. The existing reward ledger handles XP and streaks in the same database transaction.

## Habit ranks and challenges

- Auren Score averages the fraction of planned habits checked off each day over up to 28 calendar days since the first plan. Missed days count as zero. Lifetime rank uses earned task XP and distinct credited dates. `habitJourneyProvider` takes the current tier from `rankProgressProvider`. [Rank thresholds](SPRINT_11A_REPORT.md#rules-for-users)
- Today and Routine use one completion transaction. The conditional task update and unique ledger insert prevent duplicate awards. Rank joins credited events to their original plans even after undo. No rank fields or migration are required. See the [integrated behavior](SPRINT_12_REPORT.md).
- Daily, Monday-start weekly and monthly season challenges credit at most one active day per calendar date. They read existing task state and preserve the XP ledger and achievement keys. Avatar selection is a local preset in encrypted settings.
- Share sheets render only the score, rank and brand. Android shares a bounded PNG via a FileProvider restricted to a cache subdirectory and prunes recent exports. The [proposed competition service](RANKING_BACKEND.md) has only Dart interfaces and a UTC week contract. No service is connected.

## Commercial preview

- `features/commercial/domain/entitlements.dart` defines the entitlement snapshot and `EntitlementService`. The offline implementation always resolves Free. Me opens a localized feature preview before any eventual purchase flow.
- A future Gemini gateway can implement `AiProvider` behind a transport adapter. Configure separate chat and plan adapters with a server-approved operation and schema. The client stays modular and contains no Gemini key. Authentication, billing verification, consent and moderation are service boundaries for a later sprint. [Commercial preparation](COMMERCIAL_PREPARATION.md)

## Wellbeing guardrails (M22, pending approval)

- A partial unique index in encrypted schema v9 enforces one unresolved flag per kind. Migration retains the strongest open flag and marks its duplicates resolved. The DAO escalates an active flag atomically.
- Three distinct attempts blocked by the 24-hour scan cooldown can raise a pause. Dismissing the pause clears the attempts it used, while the independently stored last successful scan continues to enforce the cooldown.
- Deterministic Coach screening occurs before the model. Flagged turns and their replies are omitted from later context. Model replies have output-specific checks. Support and derived-data controls work offline.
- Startup and resume prune scan history and flags after 24 hours and Coach-derived signals after seven days. Clear chat removes its signals in the same transaction. The local privacy control removes all derived wellbeing data, and a vault reset removes the encrypted store. [Decisions](DECISIONS.md#d24--wellbeing-data-lifecycle)

## Release signing

- `internal` variants use `com.aurenmax.ai.internal` and the development signer. Only the production release variant uses `com.aurenmax.ai`. Its pre-build task validates the owner's private key, rejects debug certificates and checks the configured SHA-256 fingerprint. The CI matrix verifies the generated package and signer without distribution. [Device checklist](DEVICE_TEST_CHECKLIST.md#8-release-and-signing)

## Coach age disclosure

The Coach controller checks explicit user disclosures before calling the model and persists one restriction bit in encrypted settings for the active chat. Clear chat deletes it together with chat history and Coach-derived wellbeing flags. The inference pipeline still filters unsafe history and validates replies.

## UI composition (Sprint 05C, extended in Sprint 07B)

- Feature screens compose shared primitives from `lib/app/ui/app_components.dart` (`AppBackdrop`, `AppSurface`, `AppSectionHeader`, `AppPill`, `AppIconBadge`, `AppProgressBar`, `AppStatePanel`, `AppMetric`, `AppInfoNote`, `AppSheetHeader`) instead of styling cards and states locally.
- The palette, gradients and typography live in `lib/app/theme/`. The ambient backdrop uses static gradients rather than blur or looping animation; progress and transitions honor the platform reduce-motion setting.
- Widgets continue to depend on providers and use cases. The integrated appearance report combines shared surfaces with localized measurement coverage and styling actions.
- Sprint 07B splits the appearance report into `appearance_cards.dart`, `appearance_measurements.dart` and `appearance_style_panels.dart`, and uses `AppInfoNote` for limitation and privacy copy. The Auren Score stays habit-only and the Premium preview stays informational.
- Acceptance coverage includes 320–340 dp layouts, 160–200% text, Arabic RTL, 48 dp navigation targets, 4.5:1 semantic contrast and reduced-motion progress. Device-level visual and TalkBack acceptance remains pending. [Sprint 07B report](SPRINT_07B_REPORT.md) · [Marketing plan](MARKETING_ASSETS_PLAN.md)

## Profile, rank art and Community preview (Sprints 11B and 12)

- `lib/shared/profile/profile_identity.dart` defines local avatar and banner presets and safe parsers. Avatars and banners are stored in encrypted `app_settings` through `features/me/application/profile_customization.dart`; `ProfileEditor.save` writes nickname, avatar and banner in one transaction.
- `lib/app/ui/profile_art.dart` paints avatars and banner gradients. `lib/app/ui/rank_badge.dart` maps the seven domain ranks to the same artwork, tone and localized name on each screen. The top tier is `HabitRank.legend`. `LifetimeRank` displays the medal and lifetime label in Progress and its share card.
- Profile watches `rankProgressProvider` directly. `RankProgressionCard` displays eligible XP, credited days, both next thresholds and both remaining amounts. The limiting fraction drives the bar. Legend has a full bar and no next tier. A failed read offers retry. Tier transitions respect reduced motion.
- `features/me/presentation/me_screen.dart` composes the profile hero, community entry, rank progression, achievement badges, Free/planned Premium membership card, daily care (water and sleep), settings (reminders, language, wellbeing, Coach memory) and local privacy summary. Existing settings cards and routes are reused.
- `weeklyXpProvider` takes the local date from `todayKeyProvider`. The same `GamificationDao.watchTaskCreditCounts` query serves lifetime and weekly totals. It matches the exact saved date and task key, source type and fixed award. The weekly query bounds plan dates from Monday inclusive to the next Monday exclusive. Undo retains these credits. Total XP for levels includes all ledger events. Only a future server could establish competition credit by UTC acceptance time.
- `features/community/presentation/community_screen.dart` reads local challenges from `habitJourneyProvider`, local total/week XP and local profile data. Global/weekly leaderboards, public profile and the Appearance Rank concept are clearly marked Preview / Not connected or Concept / Unavailable; no remote service, account or fabricated member data exists.
- `lib/app/router.dart` uses a four-branch shell (Home, Scan, Progress, Profile) with `/coach` and `/community` as top-level pushed routes. `features/onboarding/presentation/welcome_page.dart` and the onboarding step progress header refine the existing four-step flow without changing consent or age-gate behavior. Route path constants live in feature application files (`community_routes.dart`, `coach_routes.dart`) to keep presentation strings localized.
- `tool/screenshot_capture_test.dart` renders synthetic plans through the real completion service and providers. It writes [host captures](screenshots/sprint-12/) with a host Arabic font fallback. The [Sprint 11B screenshots](screenshots/sprint-11b/) remain historical evidence.
