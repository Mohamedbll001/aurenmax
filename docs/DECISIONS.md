# Decisions: AurenMax

## D1: Technical Stack
- **Framework**: Flutter (Android focus).
- **State Management**: Riverpod (testability and modularity).
- **Database**: Drift + SQLCipher (type safety and encryption).
- **Navigation**: go_router (standard for Flutter).
- **Decision Date**: 2026-10-16

## D2: AI Provider Strategy
- **Decision**: Use an interface (`AiProvider`) to decouple the UI from the specific LLM implementation.
- **Reasoning**: Ensures we can prototype with Ollama on PC and switch to on-device or cloud models without rewriting the app.
- **Decision Date**: 2026-10-16

## D3: Free MVP Budget
- **Decision**: Defer Firebase, RevenueCat, and cloud LLMs until post-launch or specific approval.
- **Reasoning**: Maintain $0 overhead during the MVP phase.
- **Decision Date**: 2026-10-16

## D4: Bundled fonts
- Plus Jakarta Sans (body) and Space Grotesk (headings, numbers) are bundled in assets/fonts, not loaded via google_fonts.
- Reason: app must work offline and tests must not need the network. OFL licenses are kept in assets/fonts/licenses.

## D5: Database encryption with SQLite3MultipleCiphers
- The blueprint said SQLCipher. sqlcipher_flutter_libs is end-of-life, and drift 2.32+ with sqlite3 3.x supports SQLite3MultipleCiphers through build hooks (pubspec.yaml: hooks.user_defines.sqlite3.source: sqlite3mc).
- The key is 256-bit random, stored in the Android Keystore (flutter_secure_storage). The app refuses to open an unencrypted database.
- android:allowBackup is false so the encrypted database is never restored without its key.

## D6: Age gate uses birth year only
- We store only the birth year (privacy). Rule: current year - birth year >= 18.
- Trade-off: someone turning 18 later in the year can pass up to 12 months early. Accepted for privacy.
- Nothing is written to the database if the user is under 18 or consents are missing.
- Onboarding completion writes 3 consents + the profile in one transaction.

## D7: Daily plan is rule-based and fixed per day
- The plan has 3-5 tasks from templates (lib/features/today/domain), always including water. No AI until M12.
- It is deterministic (goals + date) and rotates daily so the plan does not repeat.
- It is created once per day in `daily_tasks` (UNIQUE date + taskKey). Changing goals affects the next day, not today.
- Template keys are stored in the DB: never rename a key, add a new one instead.
- Schema v2 adds `daily_tasks` (migration `from < 2`).

## D8: Gamification rules (M6)
- 10 XP per task, once ever: `xp_events` has UNIQUE(source_type, source_id) with source_id = "date:taskKey". Undo never removes XP.
- Level L starts at 25*(L-1)*L total XP (L2=50, L3=150, L4=300, L5=500).
- Daily streak: a day counts when at least one task is done. Next day +1, missed day resets to 1, `best` is kept. Dates are yyyy-MM-dd and day gaps are computed in UTC (no DST bugs). A clock that goes back changes nothing.
- The UI shows `displayStreak` (0 when the last active day is older than yesterday).
- Achievements live in Dart (`achievement_rules.dart`), only `user_achievements` is stored. Keys are never renamed.
- Table `streaks` uses `kind` as primary key (Blueprint had an id) so upsert is simple. A `habit_id` can be added later with a migration.
- Schema v3: xp_events, streaks, user_achievements.

## D9: Trackers (M7)
- Water: one row per drink (`water_logs`), one tap = 250 ml. Daily total = sum of the local day. Undo removes only the latest log of the day.
- Water goal: default 2000 ml, clamped to 500-5000 ml, stored in `app_settings` (`water_goal_ml`).
- Sleep: one row per WAKE date (`sleep_logs.date` is unique, saving again replaces it). Duration must be 1-16 h (typo guard). Quality 1-5 is optional.
- Bedtime/wake are built from two clock times: if bedtime is not before wake, bedtime is the evening before.
- Weekly bars use calendar dates (`DateTime(y, m, d - i)`), so DST never skips a day. Days without data are 0.
- No medical claims: no "sleep deficit" or diagnosis wording.
- Schema v4: water_logs, sleep_logs.

## D10: Reminders (M8)
- Inexact mode, so no exact-alarm permission. Delivery can be about 1 hour late: times less than 60 minutes before quiet hours are rejected, and wind down defaults to 21:00.
- Battery restrictions can delay delivery further; exact times are not promised.
- "Today or tomorrow" uses the phone clock: the `timezone` package data can differ from the device (seen with Morocco's 2026 move to GMT).
- compileSdk 37 with AGP 9.1.0: warning suppressed in gradle.properties; revisit when upgrading AGP.

## D11: Ollama for development only (M9)
- Debug builds only, local or private addresses only, cloud models refused.
- Checked in Dart code, without relying on Android cleartext settings.
- Default model `qwen3:8b` with thinking off (fits the laptop's RAM better than 12B).

## D12: Coach chat (M10)
- Chat history stays on the phone in the encrypted database. Nothing is sent anywhere except to the AI provider.
- The crisis check does not depend on the model. It is a safety net, not a full detector.
- Dev model is `qwen3:8b`: `gemma4:12b` answers better in several languages but was OOM-killed on this 14 GB laptop next to the emulator. Use `--dart-define=OLLAMA_MODEL=...` to change it.
- Open: Darija in Latin letters is unreliable with both models. The app is for everyone, so M10.5 adds localization (English, French, Arabic, Spanish) and per-language safety checks.
- Open: the production AI (on-device or cloud with consent) is decided later, after testing on a real phone.

## D13: Languages (M10.5)
- English, French, Arabic (right to left) and Spanish. The app is for everyone, not only Morocco. Darija is not a UI language.
- Translations are written by the assistant. Native speakers must review them before launch, especially consents and safety texts.
- Arabic uses the phone's system font, because Plus Jakarta Sans has no Arabic letters. Check the look; bundle Noto Sans Arabic (OFL) only if needed.
- Unsupported phone languages get English, not the first language of the list.
- M10.5b resolves display copy at render or scheduling time. Stored task, achievement and reminder identifiers remain stable. Reminder saves and locale rescheduling run in order to keep the latest saved times and language.
- Consent copy version 1.1 describes encrypted phone storage and the development-only Ollama message path. Native speakers should review consent and safety translations before release.

## D14 — Adult eligibility and vault recovery (M10.6)

- Supersedes the year-only age check in D6. The full date is checked against the local calendar, then discarded. February 29 birthdays qualify on March 1 in non-leap years. Legacy profiles can continue if their entire stored birth year is old enough. Borderline or missing ages require confirmation before access.
- Existing vault files require a valid key to open. Confirmed erasure closes the database, removes its files and the stored key, and returns to onboarding. Android backup and migration rules exclude app data. [Android backup rules](https://developer.android.com/identity/data/autobackup)
- Supersedes LAN configuration in D11. Debug Ollama accepts loopback and the emulator host alias. The client skips redirects and proxies. The Android release manifest has no internet permission.

## D15 — Manual coach memory (M11)

- Memories are capped at 30 entries of 200 Unicode code points each. They start disabled for AI and can be enabled only by the user. The editor asks users to keep health details out of memory and rejects recognized sensitive content. Text matching has limited coverage.
- The app sends only enabled entries, up to ten and 800 serialized characters. JSON quoting and a user-role message keep the memory separate from system instructions. The model may still misinterpret text, so coach safety checks continue to apply.
- The existing M10 chat database already used schema v5. M11 migrates v5 to v6.

## D16 — Catalog-based AI plan selection (M12)

- The model selects existing catalog keys for a missing day. The app validates count, uniqueness, water, and eligibility. Display strings come from the ARBs, and reward identity uses the existing date and key.
- The request contains the date, goal keys and enabled memories within the existing bound. A silent request has a 12-second deadline. Invalid structured output gets one retry. An unavailable provider, timeout, or exhausted retry uses the deterministic plan.
- In-flight work is cancelled when the Today provider is disposed. Ollama receives transport cancellation. A completed daily plan stays fixed for the day.

## D17 — Commercial MVP application stability

- Use the app's keyboard insets to make room for the Coach composer and dismiss focus before changing tabs. Share one brand glyph across the Flutter surfaces and the native vector launcher.
- Prefer a smaller Ollama development model on constrained hosts. Preserve the provider interface, release network boundaries and deterministic daily-plan fallback. Bound coach turns even if the provider maintains an open stream.

## D18 — Private face capture and reproducible geometry

- Bundle the native ML Kit model and use CameraX on Android. Reject insufficient captures and withhold an estimated shape for ambiguous ratios. The front contour provides the geometry and the side-angle image provides an alternate view.
- Encrypt bounded, re-encoded photo files with Android Keystore AES-GCM. Keep immutable measurements and the write status in Drift. Recover interrupted operations using the pending row and preserve the cooldown after deletion.

Sprint 05B versions the scan result within the existing encrypted JSON column. Ratios are image-plane measurements, shape estimates require a stable rule match, and confidence copy describes landmark coverage. The side photo is a visual reference. [Sprint 05B report](SPRINT_05B_REPORT.md)

## D19 — Offline entitlements and habit-only rankings

- Start with Free for every installation. The localized Premium preview describes possible features. Billing and cloud integration require their own owner approval and verified entitlements.
- Compute Auren Score from planned habit completion. Rank also requires distinct active days. Public leaderboards remain opt-in and require an account, server-verified habit activity and a withdrawal path. [Commercial preparation](COMMERCIAL_PREPARATION.md)

## D20 — Wellbeing guardrails and release safety (Sprint 03)

- **Local signals, gentle paths.** Schema v8 adds `wellbeing_flags` (`kind`, `severity`, `created_at`, `resolved`) inside the encrypted database. Kinds are `scan_frequency`, `restrictive_language` and `distress`. One unresolved flag per kind is enough; the user can dismiss the scan check-in. Flags never affect XP, ranks or any score and are never sent off the device.
- **Scan frequency.** A blocked scan attempt is recorded in encrypted app settings. Three distinct attempts within 24 hours (attempts closer than 30 minutes count once, log capped at ten) create a `scan_frequency` flag. The Scan tab then shows a pause/check-in card with offline support, and the start action returns after dismissal.
- **Coach safety.** Deterministic checks run before the model and add a `distress` concern for hopelessness, worthlessness and emptiness, plus broader crisis, restrictive, appearance, rating and medical phrases in English, French, Arabic and Spanish, including common Latin-letter Darija. Detected crisis, distress, appearance and restrictive language create one local flag. The coach screen links to a static Wellbeing support screen available offline. Regexes remain a safety net, not a full detector.
- **Reminder boundary.** Quiet hours reject a reminder exactly 60 minutes before quiet start, because an inexact alarm could arrive at the first quiet minute. The default wind-down time moves from 21:00 to 20:30 to keep the default valid with 22:00 quiet hours.
- **Timezone fallback.** Reminders convert the phone's local calendar instant with `TZDateTime.from`, so a failed zone lookup cannot shift the instant by the UTC offset. If the IANA identifier is unavailable, a whole-hour fixed-offset zone is used; fractional offsets fall back to UTC and are documented.
- **Release signing.** Gradle reads owner-supplied `android/key.properties` when present. Without it, release builds keep the debug signing config for internal verification only and are explicitly not publishable. No keystore or password is generated or committed by the sprint.

## D21 — Android reminder wall time and delivery policy

- Drift retains the requested local time and quiet window. Reapplication schedules only valid enabled preferences, up to two per day. Legacy values stay available for editing. The legacy notification receiver is removed so its cached schedule cannot recur after an upgrade.
- Android calculates one inexact alarm at a time using the device's current zone rules. Skip nonexistent local times. Use only the first occurrence of an overlapping time. Recalculate after reboot, package update, a device clock or timezone change, and when the app resumes.
- The receiver checks the actual wall time and skips stale, cross-date, quiet-hours and more-than-60-minute-late occurrences. Android controls delivery timing and can delay or omit delivery under power restrictions. User-facing copy describes that limitation. [Android alarm behavior](https://developer.android.com/develop/background-work/services/alarms)

## D22 — Multilingual Coach context and output checks

- Keep crisis and other deterministic responses ahead of every model request. Recognize common Arabic-script and Latin-letter Moroccan Darija variants. Keep flagged user turns, their local replies, ungrounded Darija turns and orphaned replies out of later model context.
- Apply output-specific rules to harmful advice, appearance ratings and insults. Use distinct input rules so the Coach can still give supportive advice. Phrase checks remain heuristic and require native-speaker and device acceptance.

## D23 — Separate internal and production Android signing

- The internal Android flavor uses the development signer and application ID `com.aurenmax.ai.internal`. Its release mode supports offline acceptance without exposing a production package.
- Production builds require a usable upload key and a matching SHA-256 certificate fingerprint before the build proceeds. Debug certificates are rejected. CI exercises missing credentials, a mismatched fingerprint, a disposable matching key and APK package/signature verification. It performs no distribution. [Android app signing](https://developer.android.com/studio/publish/app-signing)

## D24 — Wellbeing data lifecycle

- Encrypted schema v9 adds a partial unique index for one open row per kind. The v8 migration keeps the strongest flag active, marks duplicate rows resolved, and retains their data. Subsequent writes escalate severity atomically.
- A scan check-in consumes three distinct blocked attempts. Dismissal clears the contributing attempts, and a new check-in requires three new attempts. The independently stored last saved scan still controls the 24-hour cooldown.
- Scan attempts and check-ins expire after 24 hours. Coach-derived signals expire after seven days. Expired data is pruned at startup and on resume, and expired signals are cleared before a fresh write. The app provides explicit local deletion. Clearing chat deletes its derived flags transactionally, and full vault reset removes all wellbeing data.

## D25 — Coach self-disclosure restriction

An explicit age disclosure can disable inference for that chat. The encrypted settings store keeps one local bit, cleared atomically with chat history and excluded from prompts. Crisis guidance takes priority. The onboarding age gate remains the app-wide age check.

## D26 — Shared premium UI system (Sprint 05C)

- Keep one feature-first UI composition layer, with reusable primitives in `lib/app/ui/app_components.dart` and tokens in `lib/app/theme/`. Screens may keep feature-specific layout, but cards, pills, progress and state panels come from the shared layer.
- Prefer static gradients and one-shot animations over blur filters and repeating effects. Progress and transitions return `Duration.zero` when `MediaQuery.disableAnimationsOf` is true.
- Sprint 06 applies the visual system to Sprint 05B's measurement coverage and styling focus on the integration branch. Device visual acceptance remains pending. [Sprint report](SPRINT_05C_REPORT.md)

## Sprint 07 — Coach display and scan history

Generated Coach text stays buffered until the complete reply passes the current
checks. Stopping discards the buffer and leaves the question retryable.
The scan timeline reads scan IDs and dates in batches. Geometry decoding and
photo decryption run on demand. The existing confirmed erase path uses the
record ID even when its geometry cannot be read.

## D27 — UI acceptance and honest commercial claims (Sprint 07B)

- The Auren Score remains habit-only. The UI states that scans, photos and appearance notes never change it.
- An appearance report describes one saved photo. The UI states that it is not a rating, diagnosis or attractiveness score, that natural asymmetry is common and that suggestions are broad starting points.
- The Premium preview may describe planned features but must mark them unavailable and must not include a price, purchase action or false availability.
- Marketing assets use real device captures and consented or synthetic demo data. They must not include fabricated testimonials, user counts, scan accuracy, revenue, before/after transformations or medical claims. Device-dependent claims wait for recorded acceptance.
- UI acceptance covers 320–340 dp layouts, 160–200% text, Arabic RTL, 48 dp targets, 4.5:1 semantic contrast, semantics and reduced motion. [Sprint report](SPRINT_07B_REPORT.md) · [Marketing plan](MARKETING_ASSETS_PLAN.md)

## D28 — Lifetime habit rank and private progress (Sprint 11A)

- Retain D19's distinct-day gates. Use lifetime credited plan dates and the XP starts of levels 1–7 for Bronze through Legend. Keep the 28-day score independent so missed days cannot undo earned rank. Reuse encrypted v9 task identities. [Rules and upgrade behavior](SPRINT_11A_REPORT.md)
- No premium, wellbeing or appearance input affects progress. Any future public XP requires independent validation, separate adult opt-in and owner approval. [Competition design](RANKING_BACKEND.md) · [Appearance feasibility](APPEARANCE_RANK_FEASIBILITY.md)

## D29 — Profile identity, rank presentation and local Community (Sprints 11B and 12)

- **Four-tab shell.** Home (`/today`), Scan (`/scan`), Progress (`/progress`) and Profile (`/me`) stay in the shell. Coach remains a top-level pushed route (`/coach`) opened from the Home app bar instead of a fifth tab. Existing route paths, feature behavior and profile settings remain intact.
- **Shared rank artwork.** Map the seven ranks defined in D28 directly to their original painted medals and localized labels. Legend is the final domain value. Profile uses the lower of the XP and day fractions between tiers. Progress and its share preview label lifetime rank separately from Auren Score. Honor reduced motion.
- **Local profile presets.** Avatar and banner presets are UI choices stored in the existing encrypted `app_settings` table: `profile_avatar` stays compatible with earlier values and `profile_banner` is added. Saving nickname, avatar and banner runs in one existing-profile settings transaction. No schema migration or DAO change is required.
- **Local Community.** Challenges follow current task checkboxes. Weekly XP counts each eligible task award once, even after undo, by local plan date from Monday through Sunday. The proposed competition week would use server acceptance times starting Monday at 00:00 UTC. Local totals confer no competitive credit. Show only the user's own values in disconnected previews. Keep Appearance Rank unavailable. [Sprint 12 report](SPRINT_12_REPORT.md)
- **Localized and synthetic.** All new copy lives in the four ARB files (en, fr, ar, es) with no new hardcoded UI copy. Screenshots in this sprint are synthetic host renders using bundled fonts and demo data, not store captures or claims of physical device acceptance. [Sprint 11B report](SPRINT_11B_REPORT.md)
