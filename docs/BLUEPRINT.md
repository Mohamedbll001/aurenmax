# AurenMax: Complete Project Blueprint

> **Project facts (override anything below that conflicts)**
> - App name: AurenMax (earlier drafts called it "LookMax AI")
> - Application ID: com.aurenmax.ai (permanent once published). Version 1.0.0+1.
> - Dev machine: Ubuntu, Flutter via snap, Android emulator for now. A physical phone is needed from M8 and M13.
> - Free-MVP rule: budget is $0 until launch. Postpone Phase 7 cloud work (M25 RevenueCat, M26 Firebase, M27 AI Gateway) until there are real users. Ollama on the dev PC is the AI provider. M28 is optional.
> - The Google Play account ($25) is only needed at M30-M31.

## Commercial MVP scope (sprint 02)

The offline beta includes Android face capture and shape estimates, private photo history, a visual comparison slider, styling suggestions, habit progression, skincare routines, subjective skin appearance notes and a Premium preview. Camera thresholds and measurement repeatability still need physical-device validation. The app compares saved photos visually and allows the user to record their own skin observations.

Auren Score reflects up to 28 days of habit completion. Bronze through Legend use lifetime task XP and distinct credited dates. [Integrated rank rules](SPRINT_12_REPORT.md) The app counts at most one qualifying day toward daily, weekly and seasonal challenges. Photo capture, face measurements and skin notes have no effect on ranks or rewards.

The Free experience stays account-free. The preview proposes additional styling, report export and optional extended coaching as Premium features. Entitlements and the leaderboard have interfaces. Paid services, account infrastructure and the Gemini gateway remain proposals. See the commercial plan for privacy controls, pricing assumptions and release gates. [Commercial preparation](COMMERCIAL_PREPARATION.md) · [Sprint 02 report](SPRINT_02_REPORT.md)

# AurenMax — Complete Project Blueprint

*Product spec, architecture, AI design, data model, roadmap, Play Store
plan and the Claude Code master prompt. No code yet: design first.*

------------------------------------------------------------------------

## 0. Reality checks (read first)

These six points change the design, so they come before everything else.

1.  **Ollama does not run on users' Android phones.** It is your
    development and prototyping server on your PC. The shipped app
    needs (a) on-device models (ML Kit, MediaPipe, TFLite, a small
    quantized LLM) and/or (b) a cloud inference endpoint that you host.
    We design for both through one AiProvider interface, so you develop
    against Ollama today and swap providers later without touching UI
    code.

2.  **Qwen 8B (text) cannot see images.** Photo analysis uses classical
    computer vision (face landmarks, color statistics) for anything
    measurable, plus a vision-language model (Qwen-VL class) for
    qualitative judgments. Check Ollama's library for the current Qwen
    VL tag before you pull it.

3.  **'Local-first' on a phone means small models.** An 8B model at
    4-bit needs roughly 5-6 GB of free RAM and is slow on most phones.
    Realistic on-device chat models are 1-4B parameters. Your 8B models
    belong on the server tier (your PC now, a rented GPU later).

4.  **Make honest claims.** Body fat from a photo, skin scores and acne
    counts are estimates, not medical measurements. Position the app as
    a wellness and style coach, never a diagnostic tool. This matters
    for user trust and for Google Play health-policy review.

5.  **Appearance apps carry real wellbeing risk** (body dysmorphia,
    disordered eating, minors). Guardrails are designed in from day one
    (Section 4). They also protect you at store review.

6.  **Scope discipline.** The full catalog below is about 70 features.
    Ship a three-pillar MVP first: **Face Scan, then AI Coach chat, then
    Daily Plan with streaks.** Everything else is added milestone by
    milestone.

------------------------------------------------------------------------

## 1. Product specification

### 1.1 Vision

AurenMax is a private, personal self-improvement coach. It measures
what can be measured (face geometry, skin trends, habits), explains it
in plain language, and turns it into a small daily plan. The product is
the *coach and the plan*, not a score.

### 1.2 Target users

| Persona | Need | What they value |
|----|----|----|
| Maya, 22, student | Wants a skincare routine and a haircut that fits her | Clear steps, no judgment |
| Karim, 27, office worker | Wants to look sharper: grooming, style, fitness | Daily checklist, visible progress |
| Leo, 19, beginner | Doesn't know where to start | A single 'focus of the week' |

The app is 18+ only (see Section 4).

### 1.3 Design principles

- **Coach, not judge.** No 'attractiveness score'. Show a feature
  profile and a progress trend.

- **Measure with code, explain with the LLM.** Numbers come from
  deterministic code; the LLM only writes advice from those numbers.

- **Private by default.** Photos stay on the device unless the user opts
  in per request.

- **One thing at a time.** Each week the coach picks one focus.

- **Premium feel.** Dark mode first, minimal, smooth motion.

### 1.4 Feature catalog

Tier legend: **MVP** = first release, **Free** = free after MVP, **Pro**
= premium, **Later** = post-launch.

**A. Face and features**

| Feature | Tier | Notes |
|----|----|----|
| Guided face scan (front, left, right, lighting check) | MVP | Camera overlay guides pose and light |
| Face shape detection | MVP | Geometry from landmarks: oval, round, square, heart, oblong, diamond |
| Facial symmetry | Free | Landmark-based; shown as 'balance', with a note that natural asymmetry is normal |
| Proportions (thirds, eye spacing) | Pro | Labeled 'for fun, not a verdict' |
| Hairstyle suggestions | MVP | Face shape + hair type + length goal; barber-ready card |
| Beard suggestions | Free | Jaw shape + growth density (user-reported) |
| Glasses recommendation | Free | Face shape + proportions |
| Color analysis (season palette) | Pro | Skin undertone, hair, eye color; warns if lighting is poor |
| Virtual try-on (hair, glasses) | Later | AR overlay, heavy work |

**B. Skin**

| Feature | Tier | Notes |
|----|----|----|
| Skin check (redness, oiliness, texture, dark circles) | Free | Estimates with confidence; not medical |
| Acne tracker | Pro | Trend over time, not diagnosis; 'see a dermatologist' triggers |
| Routine builder (AM/PM) | MVP | Rules engine + LLM explanation |
| Product conflict checker | Pro | Flags risky combos (e.g. strong actives together) |
| Ingredient scanner (barcode) | Later | Needs product database |
| UV and weather-aware tips | Later | Optional location |

**C. Style and grooming**

| Feature | Tier | Notes |
|----|----|----|
| Outfit check (photo) | Pro | VLM, optional cloud |
| Fashion advice and capsule wardrobe | Free | Budget and climate aware |
| Grooming calendar | Free | Haircut every X weeks, nails, shaving reminders |
| Barber card (shareable image of the requested cut) | Free | Great organic growth feature |

**D. Body, fitness and nutrition**

| Feature | Tier | Notes |
|----|----|----|
| BMI | Free | With clear limits of BMI; hidden if wellbeing flags trigger |
| Body fat estimate | Pro | Shown as a range, opt-in, never shown to minors or flagged users |
| Posture check | Pro | Side photo, neck and shoulder angles |
| Workout plans | MVP-lite | Templates + AI personalization |
| Exercise library | Free | Short text + illustration |
| Nutrition and calorie tracking | Free | Manual + meal photo logging (Pro) with safe calorie floors |
| Water tracker | MVP | Simple, with reminders |
| Sleep tracker | Free | Manual bedtime/wake; Health Connect import later |

**E. Coaching and habits**

| Feature | Tier | Notes |
|----|----|----|
| AI Coach chat (with local memory) | MVP | Remembers goals and routine on-device |
| Daily plan (3-5 tasks) | MVP | Generated from goals and recent data |
| Daily challenges | Free | Small, specific, completable in minutes |
| Habit tracker | MVP |  |
| Streaks, XP, levels, achievements | MVP | Habit-based only, never looks-based |
| Weekly and monthly reports | Free / Pro | Summary + next focus |
| Smart notifications | MVP | Quiet hours, max 2/day |
| Mood and confidence journal | Free | Helps spot unhealthy patterns |

**F. Progress**

| Feature                 | Tier | Notes                               |
|-------------------------|------|-------------------------------------|
| Photo timeline          | MVP  | Stored encrypted on-device          |
| Before/after comparison | Free | Landmark-aligned overlay and slider |
| Metric trends           | Free | Skin, habits, measurements          |
| Report export (PDF)     | Pro  |                                     |

**G. Social (optional)**

| Feature | Tier | Notes |
|----|----|----|
| Habit leaderboards (opt-in, anonymous) | Later | Habit consistency only |
| Accountability friend | Later | Share streaks, not photos |
| Community | Later | Needs moderation; high cost, defer |

**H. Platform**

| Feature                          | Tier  | Notes                             |
|----------------------------------|-------|-----------------------------------|
| Subscription, trial, lifetime    | MVP   | RevenueCat                        |
| Data export and one-tap delete   | MVP   | Required for trust and compliance |
| App lock (biometric/PIN)         | Free  | Protects private photos           |
| Home-screen widgets              | Later | Streak and water                  |
| Cloud backup (encrypted, opt-in) | Pro   |                                   |

**I. Features you did not list (recommended)**

- **Best angle and lighting coach:** live feedback so selfies are
  consistent and flattering.

- **Weekly Focus:** the coach picks one priority per week to prevent
  overwhelm.

- **Barber card:** shareable image with the cut name, guard numbers and
  a short script.

- **Sleep-to-skin insights:** correlates logged sleep and water with
  skin trend.

- **Coach memory:** on-device facts (allergies, budget, goals) the coach
  reuses.

- **Photo quality guard:** rejects blurry or badly lit scans so results
  stay honest.

- **Privacy vault:** one place to see, export and delete all stored data
  and photos.

- **Budget mode:** every recommendation can be filtered by cost.

- **Confidence check-ins:** weekly mood prompt; the coach adapts tone
  and flags unhealthy patterns.

------------------------------------------------------------------------

## 2. Technical architecture

### 2.1 Stack comparison and decision

| Area | Options | Recommendation | Why |
|----|----|----|----|
| App framework | Flutter, React Native, Expo | **Flutter** | Best animation performance, one codebase, strong ML Kit and TFLite plugins, easy for Claude Code to scaffold. Expo is easier for JS developers but on-device ML needs custom native modules. |
| State management | Riverpod, Bloc | **Riverpod** | Testable, less boilerplate |
| Navigation | go_router | **go_router** | Deep links, shell routes for tabs |
| Local database | SQLite (Drift), Room, Hive, local storage | **Drift (SQLite)** | Typed queries, migrations, relational data, works with SQLCipher encryption. Room is Android-only (Kotlin). Hive is fine for small key-value only. Plain local storage is not for structured data. |
| Secure storage | flutter_secure_storage | **Use it** | Keys and tokens, backed by Android Keystore |
| Backend | Firebase, Supabase, none | **Firebase, minimal** | Auth, FCM, Crashlytics, Analytics and App Check come together and are Play-friendly. Supabase is a good alternative if you prefer SQL and open source. Don't mix both as a beginner. |
| Cloud storage | Firebase Storage, none | **Avoid by default** | Photos stay local. Only opt-in encrypted backup uses it. |
| Auth | Firebase Auth | **Anonymous first, then Google / email** | Let users try the app without an account, link an account later |
| Payments | Google Play Billing direct, RevenueCat | **RevenueCat** | Handles entitlements, trials, restores, server validation |
| Analytics | Firebase Analytics, PostHog | **Firebase Analytics** | Free, event-based, no photos or health data in events |
| Crash reporting | Crashlytics, Sentry | **Crashlytics** | Free and integrated |
| Push notifications | FCM + local notifications | **Both** | Local for reminders (works offline), FCM for campaigns |
| AI gateway | Cloud Run / Cloud Functions | **Cloud Run (later)** | Keeps API keys off the device, enforces rate limits |

### 2.2 Layered architecture

Presentation (screens, widgets, Riverpod controllers)  
\|  
Application (use cases: RunFaceScan, GenerateDailyPlan, ChatWithCoach)  
\|  
Domain (entities, repository interfaces, rules engine)  
\|  
Data (Drift DAOs, AiProviders, Firebase, RevenueCat, file vault)

Key rules:

- **Feature-first modules.** Each feature owns its UI, state, use cases
  and data.

- **Dependency direction.** UI never calls the database or AI engines
  directly; it calls use cases.

- **Offline-first.** The local database is the source of truth. Anything
  remote goes through a sync queue.

- **Swappable AI.** All AI work goes through interfaces: FaceAnalyzer,
  SkinAnalyzer, ChatModel, PlanGenerator, VisionExplainer.

------------------------------------------------------------------------

## 3. AI architecture

### 3.1 Core principle: measure with code, explain with the LLM

The LLM never computes numbers and never 'looks' at the face to invent
measurements. The pipeline is:

1.  Capture a photo and run a quality check (blur, light, pose).

2.  Extract landmarks and color statistics with on-device vision code.

3.  Compute metrics deterministically (face shape ratios, symmetry,
    redness index).

4.  Send **only the JSON of metrics** (no image) to the LLM.

5.  The LLM returns advice as schema-validated JSON; a rules engine
    checks it for safety.

This gives reproducible results, fewer hallucinations, and a strong
privacy story.

### 3.2 Which task runs where

| Task | Runs | Engine |
|----|----|----|
| Face detection and landmarks (478 points) | On-device | MediaPipe Face Landmarker or ML Kit |
| Face shape, symmetry, proportions | On-device | Plain geometry code (no AI model) |
| Hair/skin color, undertone, redness, texture | On-device | Image statistics plus segmentation |
| Acne and skin classification | On-device (later) | Small TFLite model you fine-tune on public datasets |
| Photo quality check | On-device | Blur and brightness heuristics |
| Coach chat (basic) | On-device or hosted | Small on-device model; Qwen 8B hosted |
| Coach chat (deep, long context) | Hosted or cloud | Qwen 8B on your server, or a cloud model |
| Plan generation (daily/weekly) | Hosted or cloud | Qwen 8B with JSON schema, plus rules engine |
| Qualitative photo explanation (outfit, meal, skin) | Hosted or cloud, opt-in | Vision-language model |
| Coach memory search | On-device | Small embedding model plus vector search in SQLite |
| Notifications, streaks, XP | On-device | No AI needed |

### 3.3 Model recommendations

| Role | Development (Ollama, your PC) | Production |
|----|----|----|
| **Image analysis (qualitative)** | A Qwen-VL model (7-8B class). Verify the current tag in the Ollama library. | Same open model on a rented GPU, or a cloud vision model with explicit user consent |
| **Chat** | Qwen 8B (what you have) | Hosted Qwen 8B for Pro; small on-device model (about 1-4B, e.g. Gemma or small Qwen) via MediaPipe LLM Inference or llama.cpp as offline fallback |
| **Plan generation** | Qwen 8B with strict JSON schema output | Same, with schema validation and one automatic retry |
| **Embeddings** | A small embedding model via Ollama | Small TFLite embedding model on-device |

Model names change quickly. Before each milestone that needs a model,
ask Claude Code to check the current Ollama library and recommend a tag,
then pin the exact version in the docs.

### 3.4 Dev setup with Ollama

- Ollama exposes an HTTP API on port 11434.

- Android emulator reaches your PC at 10.0.2.2:11434. A physical phone
  uses your PC's LAN IP on the same Wi-Fi (set OLLAMA_HOST so Ollama
  listens beyond localhost).

- Implement OllamaProvider behind ChatModel. Later add OnDeviceProvider
  and CloudProvider with zero UI changes.

- Use a feature flag (Remote Config) to choose the provider per user
  tier.

### 3.5 Privacy trade-offs

| Mode | Privacy | Quality | Cost | Works offline |
|----|----|----|----|----|
| **Tier 0: on-device only** (default) | Best: nothing leaves the phone | Good for measurements, basic chat | Free to you | Yes |
| **Tier 1: metrics-only to server** | Strong: only numbers and text, no photos | Better advice and plans | Server cost | No |
| **Tier 2: photo sent for analysis (opt-in, per request)** | Weakest: explicit consent each time, EXIF stripped, deleted after processing, never used for training | Best qualitative feedback | Highest | No |

Default users to Tier 0 and Tier 1. Tier 2 is a clearly explained,
per-use choice.

### 3.6 Offline mode

- Face scans, metrics, history, habits, trackers, reports and the
  exercise library work fully offline.

- Daily plans fall back to templates from the rules engine when no AI is
  reachable.

- Chat falls back to the small on-device model if installed (optional
  model download over Wi-Fi), otherwise shows a friendly offline state
  with cached advice.

- All writes go to Drift first; a queue syncs opt-in cloud features when
  the connection returns.

- Local reminders work without internet.

------------------------------------------------------------------------

## 4. Privacy and wellbeing guardrails

### 4.1 Privacy

- **Data minimization:** collect only what a feature needs.

- **Photos stay on the device** in an encrypted vault; they are never
  required for an account.

- **No face templates or embeddings on servers.** Face data is biometric
  and sensitive under GDPR, CCPA/CPRA, Illinois BIPA and similar laws.
  Get legal review before launch; this blueprint is not legal advice.

- **Consent screens** per data type, with plain-language explanations,
  and the ability to revoke.

- **Export and delete everything** in two taps (Privacy Vault).

- **No health or photo data in analytics events.**

- **Strip EXIF/location** from any image that ever leaves the device.

### 4.2 Wellbeing (this protects your users and your store listing)

- **18+ only:** age gate at onboarding; Play target audience set to
  adults.

- **No numeric attractiveness score, no ranking of faces, no celebrity
  comparisons.** Show a feature profile and progress on habits and
  routines.

- **Scan cooldown:** limit repeated scans (for example one full scan per
  day). Many scans in a short window triggers a gentle check-in instead
  of another result.

- **Eating-disorder safeguards:** calorie floors, no target weights
  below a healthy range, no extreme deficit plans, restrictive-language
  detection in chat, and supportive resources instead of numbers when
  risk signals appear.

- **Body dysmorphia safeguards:** if the mood journal or chat shows
  distress about appearance, the coach shifts tone, de-emphasizes
  measurements and suggests talking to a professional or trusted person.

- **Medical honesty:** every skin, body fat and BMI screen states it is
  an estimate; skin concerns that look serious prompt 'see a
  dermatologist'.

- **Hide-able metrics:** users can turn off any measurement category
  (weight, body fat, symmetry) permanently.

------------------------------------------------------------------------

## 5. UI / UX architecture

### 5.1 Design system

| Element | Decision |
|----|----|
| Mode | Dark first (near-black \#0B0B0F background, surfaces \#15151C and \#1E1E28), light mode as a later option |
| Accent | One accent color (electric violet \#7C5CFF) plus a success green and a warning amber; no more than three colors on any screen |
| Typography | Inter (or Geist): 28/20/16/14 scale, generous line height; numbers in tabular figures |
| Shape and spacing | 16-24 px corner radius, 8-pt spacing grid, large touch targets (48 px minimum) |
| Iconography | One outline icon set (Lucide or Phosphor) |
| Motion | 150-300 ms ease-out for UI, 400-600 ms for celebratory moments; honor the system 'reduce motion' setting |
| Haptics | Light tap on selection, success pattern on task completion |

### 5.2 Navigation map

App launch  
Splash  
First run: Onboarding (Welcome \> Goals \> Basics \> Age gate \> Privacy
and consent \> Notifications \> First scan prompt \> Paywall soft
offer)  
Returning user: Home  
  
Bottom tabs (shell route)  
1. Today (Home)  
Daily plan \> Task detail  
Streak and XP \> Achievements  
Water quick-add, Mood check-in  
2. Scan  
Scan hub \> Face scan flow (Guide \> Capture x3 \> Analyzing \>
Results)  
Results \> Hairstyles, Beard, Glasses, Colors, Skin, Share barber card  
Skin check, Posture check, Outfit check  
3. Coach  
Chat thread \> Suggested prompts, Memory viewer  
4. Progress  
Timeline \> Photo compare  
Metrics trends \> Weekly / Monthly reports  
5. Me  
Profile and goals  
Trackers (Water, Sleep, Nutrition, Workouts, Body)  
Subscription / Paywall  
Settings (Notifications, App lock, Units, Appearance)  
Privacy Vault (Data, Photos, Export, Delete)  
Help, Legal, Wellbeing resources

### 5.3 Screen specifications

**Splash.** Logo fades in and scales from 0.9 to 1 (400 ms), then routes
by first-run state. No buttons.

**Onboarding (7 short steps).** One question per screen, progress bar on
top, large primary button 'Continue', small 'Back'. Steps: goals
(multi-select chips), basics (age, height, optional weight), age gate
(must be 18+), privacy and consent (plain-language cards with toggles),
notification permission (explain why first, then system prompt),
first-scan invitation, soft paywall (always skippable). Animation:
shared-axis slide between steps; chips scale slightly on select.

**Home / Today.**

+------------------------------+  
\| Good evening, Karim \[flame 12\] \|  
\| Weekly focus: Skin barrier \|  
\|------------------------------\|  
\| TODAY 3 of 5 done \[ring\] \|  
\| \[x\] Morning routine \|  
\| \[x\] Drink 2.0 L water 1.2 \|  
\| \[ \] 10-min posture routine \|  
\| \[ \] Evening routine \|  
\| \[ \] Sleep before 23:30 \|  
\|------------------------------\|  
\| XP 340 / 500 Level 4 \|  
\| \[Ask your coach...\] \|  
+---\[Today\]\[Scan\]\[Coach\]\[Progress\]\[Me\]---+

- *Task row tap:* opens detail sheet with why it matters and a 'Mark
  done' button. Checkmark draws itself (stroke animation) and the ring
  fills.

- *Water '+':* adds a glass, number counts up, droplet haptic.

- *Streak flame:* tap shows the streak calendar; flame flickers subtly,
  glows on milestones.

- *Ask your coach bar:* opens Coach with keyboard up.

**Scan hub.** Cards for Face scan, Skin check, Posture, Outfit. Locked
cards show a small 'Pro' badge and open the paywall on tap. A footer
states 'Photos stay on your device' with an info link.

**Face scan flow.**

+------------------------------+  
\| X 1 of 3 \|  
\| .-----------. \|  
\| / (oval) \\ \|  
\| \| guide \| \|  
\| \\ / \|  
\| '-----------' \|  
\| Lighting: Good Pose: Turn \|  
\| Hold still... \|  
\| ( O ) \|  
+------------------------------+

- Live feedback chips for lighting, distance, tilt; shutter enables only
  when all are green.

- Oval outline turns from white to green when aligned; auto-capture
  after a 1-second hold with a countdown ring.

- *Analyzing:* a gentle mesh of landmark points appears over the face
  (drawn locally), with rotating status text ('Finding landmarks',
  'Measuring proportions', 'Writing your summary'). Takes about 2-5
  seconds.

- If quality fails: friendly retry card with the specific reason (too
  dark, blurry).

**Scan results.**

+------------------------------+  
\| Your feature profile \|  
\| \[photo thumbnail w/ mesh\] \|  
\| Face shape: Oval \|  
\| Balance: Typical \|  
\| Skin: Slight oiliness (est.) \|  
\|------------------------------\|  
\| What this means \[coach text\]\|  
\| \[Hairstyles\] \[Beard\] \[Glasses\]\|  
\| \[Save to progress\] \[Share\] \|  
\| Estimates only, not medical. \|  
+------------------------------+

Cards stagger in (60 ms apart). Metric chips expand to show how they are
measured. 'Share' creates the barber card image without the user's face
unless they choose to include it.

**Coach chat.** Standard chat layout: message bubbles, streaming text
with a soft cursor, suggested prompt chips above the keyboard, an
attachment button (photo, Pro), and a small 'Where does this run?' pill
showing Device, Private server or Cloud. Long-press a message to copy,
regenerate or 'Save as a task'. Memory viewer lists what the coach
remembers, each item deletable.

**Progress.** Segmented control (Photos, Metrics, Reports). Photos: grid
timeline; tap two photos to compare with an alignment overlay and a
draggable slider. Metrics: line charts with a 4-week, 12-week and
all-time switch, lines draw in on load. Reports: weekly card with
highlights, one win, one focus.

**Me / Trackers.** Water (glass tap), Sleep (bedtime and wake time
pickers, weekly bars), Nutrition (meal log, daily total ring), Workouts
(plan, start session, timer), Body (optional measurements, can be
hidden).

**Paywall.** Three plans (monthly, yearly highlighted, lifetime), a
7-day trial toggle, benefits list, 'Restore purchases', terms and
privacy links, and a clearly visible close button. Never block core
safety features behind it.

**Privacy Vault.** Lists data categories with sizes, 'Export my data',
'Delete photos', 'Delete everything' (with a typed confirmation), and
the current AI mode toggle (Device only, Private server, Cloud).

### 5.4 Animation catalog

| Moment | Animation |
|----|----|
| Screen transitions | Shared-axis slide (tabs fade through) |
| Task complete | Checkmark stroke draw, ring fill, haptic |
| XP gain | Number count-up and a brief '+10 XP' float |
| Level up | Full-screen glow, confetti burst, soft chime (respect mute) |
| Streak milestone | Flame scale pulse and card reveal |
| Scan analysis | Landmark mesh fade-in and progress text |
| Chat | Token streaming with typing cursor |
| Charts | Draw-in on first view |
| Loading | Skeleton shimmer, never a blank screen |

Use Flutter implicit animations and Rive or Lottie only for the three or
four celebratory moments to keep the app light.

### 5.5 Interaction rules

- Every action has instant visual feedback within 100 ms.

- Destructive actions need confirmation; deletes of photos show an undo
  snackbar when possible.

- Permissions are requested in context, with a one-screen explanation
  first.

- Empty states always explain what to do next.

- Accessibility: TalkBack labels, 4.5:1 contrast, scalable text, no
  information by color alone.

------------------------------------------------------------------------

## 6. Database design (Drift / SQLite, encrypted)

Conventions: id is a UUID text primary key; timestamps are UTC
milliseconds; every user-data table has created_at and updated_at;
deletes are hard deletes except where deleted_at is noted for sync.

### 6.1 Profile and settings

| Table | Fields | Purpose |
|----|----|----|
| user_profile | id, display_name, birth_year, sex_optional, height_cm, locale, units, onboarding_done | One row; basics and preferences |
| goals | id, type (skin, hair, fitness, style, sleep, confidence), priority, target_text, active | What the user wants |
| settings | key, value | Feature flags, AI mode, notification prefs, app lock |
| consents | id, kind (photos, cloud_metrics, cloud_photos, analytics), granted, granted_at, revoked_at | Auditable consent log |
| wellbeing_flags | id, kind (scan_frequency, restrictive_language, distress), severity, created_at, resolved | Drives safeguards (Section 4) |

### 6.2 Scans and photos

| Table | Fields | Purpose |
|----|----|----|
| face_scans | id, taken_at, quality_score, lighting_ok, pose_ok, notes | One row per scan session |
| scan_photos | id, scan_id (FK), angle (front, left, right), file_path (encrypted vault), width, height | Points to files, not blobs |
| scan_metrics | id, scan_id (FK), key (face_shape, symmetry_index, redness_index, ...), value_num, value_text, confidence | Flexible key-value metrics per scan |
| landmarks | id, scan_id (FK), angle, points_blob | Optional; enables aligned comparisons locally |
| ai_summaries | id, scan_id (FK, nullable), kind, json, model_id, created_at | Stored LLM advice with the model that wrote it |

### 6.3 Skin, grooming and style

| Table | Fields | Purpose |
|----|----|----|
| routines | id, kind (am, pm, hair, grooming), name, active | A routine |
| routine_steps | id, routine_id (FK), position, title, product_name, notes | Ordered steps |
| routine_logs | id, routine_id (FK), date, completed_steps_json | Daily completion |
| skin_logs | id, date, acne_count_optional, notes, scan_id (FK, nullable) | Manual plus scan-based tracking |
| grooming_events | id, type (haircut, shave, nails), done_at, next_due_at | Calendar and reminders |
| wardrobe_items | id, category, color, photo_path, tags | Optional wardrobe builder |

### 6.4 Body, nutrition, fitness, sleep

| Table | Fields | Purpose |
|----|----|----|
| body_measurements | id, date, weight_kg, waist_cm, body_fat_pct_est, source (manual, estimate) | Hidden if user disables |
| water_logs | id, logged_at, amount_ml |  |
| sleep_logs | id, date, bedtime, wake_time, quality_1_5 |  |
| meal_logs | id, logged_at, meal_type, name, calories, protein_g, carbs_g, fat_g, photo_path_optional |  |
| workout_plans | id, name, goal, weeks, generated_by (rules, ai), active |  |
| workout_days | id, plan_id (FK), day_index, title |  |
| workout_exercises | id, day_id (FK), exercise_key, sets, reps, rest_s |  |
| workout_sessions | id, day_id (FK), started_at, finished_at, notes |  |

### 6.5 Habits, plans, gamification

| Table | Fields | Purpose |
|----|----|----|
| habits | id, title, schedule_json, reminder_time, archived |  |
| habit_logs | id, habit_id (FK), date, done | Unique on (habit_id, date) |
| daily_plans | id, date (unique), source (ai, rules), model_id, focus_text | One plan per day |
| plan_tasks | id, plan_id (FK), title, why, category, est_minutes, xp, done, done_at |  |
| xp_events | id, source_type, source_id, xp, created_at | Ledger; total XP is the sum |
| streaks | id, kind (daily, habit), habit_id (nullable), current, best, last_active_date |  |
| achievements | key, title, description, rule_json | Static catalog |
| user_achievements | id, achievement_key (FK), unlocked_at |  |
| reports | id, kind (weekly, monthly), period_start, period_end, json, created_at | Generated summaries |
| reminders | id, kind, time, days_json, enabled, notification_id | Local notification schedule |

### 6.6 Coach

| Table | Fields | Purpose |
|----|----|----|
| chat_threads | id, title, created_at |  |
| chat_messages | id, thread_id (FK), role (user, assistant, system), content, provider (device, server, cloud), created_at |  |
| coach_memories | id, text, category, embedding_blob_optional, source_message_id, created_at | Facts the coach may reuse; user-editable |

### 6.7 System

| Table | Fields | Purpose |
|----|----|----|
| entitlement_cache | id, tier, expires_at, last_verified_at | Offline grace for Pro |
| sync_queue | id, entity, entity_id, op, payload_json, attempts, created_at | Opt-in cloud backup |
| analytics_outbox | id, event, props_json, created_at | Batch send, no sensitive props |

### 6.8 Relationships

- face_scans 1-to-many scan_photos, scan_metrics, landmarks,
  ai_summaries.

- routines 1-to-many routine_steps and routine_logs.

- daily_plans 1-to-many plan_tasks.

- workout_plans 1-to-many workout_days, which are 1-to-many
  workout_exercises and workout_sessions.

- habits 1-to-many habit_logs; streaks optionally reference habits.

- chat_threads 1-to-many chat_messages.

- Indexes on every date, taken_at and foreign-key column used in lists.

### 6.9 Storage and encryption

- SQLite file encrypted with SQLCipher; the key is generated on first
  launch and stored in Android Keystore via secure storage.

- Photos live as encrypted files in app-private storage, referenced by
  path. They are never inserted as blobs.

- Migrations are versioned and tested: every schema change gets a
  migration test.

------------------------------------------------------------------------

## 7. API design

### 7.1 On-device interfaces (the real core of the app)

FaceAnalyzer.analyze(photo) -\> FaceMetrics  
SkinAnalyzer.analyze(photo) -\> SkinMetrics  
PhotoQualityChecker.check(frame) -\> QualityReport  
ChatModel.stream(messages, context) -\> Stream of tokens  
PlanGenerator.generate(profile, recentData) -\> DailyPlan (validated
JSON)  
VisionExplainer.explain(photo, task) -\> Explanation // opt-in, may be
remote  
EntitlementService.current() -\> Tier

### 7.2 AI Gateway (server, built in a later milestone)

Base URL: Cloud Run service. All requests carry a Firebase ID token and
an App Check token. The server never stores prompts or images beyond
processing.

| Endpoint | Method | Body (summary) | Returns |
|----|----|----|----|
| /v1/chat | POST | messages, memory_snippets, locale | Server-sent event stream of text tokens |
| /v1/plan/daily | POST | profile_summary, metrics_json, goals | Plan JSON matching the schema |
| /v1/plan/workout | POST | goal, level, days_per_week, equipment | Workout plan JSON |
| /v1/vision/explain | POST (multipart) | image (EXIF stripped), task | Explanation JSON; image deleted after the call |
| /v1/entitlement/verify | POST | RevenueCat app user id | Tier and expiry |
| /v1/health | GET | none | Status and model versions |

Example plan response (shape only):

{  
"focus": "Skin barrier",  
"tasks": \[  
{ "title": "Morning routine", "why": "Consistency beats intensity",
"category": "skin", "est_minutes": 5, "xp": 10 }  
\]  
}

### 7.3 Contracts and safety

- **Schemas:** every AI response has a JSON schema; invalid output is
  retried once, then replaced by a template plan.

- **Rate limits:** per user and per device; for example Free 20 chat
  messages/day, Pro 300/day, with HTTP 429 and a friendly in-app
  message.

- **Versioning:** /v1 prefix; the app sends its version and the server
  can request an update.

- **Errors:** a consistent error body (code, message, retry_after),
  mapped to human text in the app.

- **Streaming:** server-sent events for chat so text appears as it is
  generated.

------------------------------------------------------------------------

## 8. Folder structure (Flutter, feature-first)

aurenmax/  
android/ ios/ \# platform projects (Android is the focus)  
assets/  
images/ icons/ animations/ models/ \# TFLite / MediaPipe task files  
exercises/ fonts/  
docs/ \# kept up to date after every milestone  
ARCHITECTURE.md DECISIONS.md CHANGELOG.md PRIVACY.md AI.md  
lib/  
main.dart  
app/  
app.dart router.dart theme/ l10n/  
core/  
constants/ errors/ utils/ logging/ result.dart  
security/ \# key management, vault, app lock  
permissions/ notifications/ haptics/  
data/  
db/ \# Drift database, tables, DAOs, migrations  
ai/  
providers/ \# ollama_provider, ondevice_provider, cloud_provider  
schemas/ \# JSON schemas for plans and summaries  
prompts/ \# prompt templates, versioned  
remote/ \# Firebase, gateway client  
repositories/ \# repository implementations  
domain/  
entities/ repositories/ usecases/  
rules/ \# safety rules, calorie floors, plan templates  
features/  
onboarding/ today/ scan/ skin/ style/ coach/  
progress/ trackers/ gamification/ paywall/ settings/ privacy_vault/  
\# each feature: presentation/ (screens, widgets, controllers),
providers/  
shared/  
widgets/ animations/  
test/  
unit/ widget/ golden/  
integration_test/  
tools/ \# scripts: lint, codegen, model checks  
analysis_options.yaml  
pubspec.yaml  
README.md  
CLAUDE.md \# persistent instructions for Claude Code

Rules: features may depend on domain and shared, never on each other
directly; shared logic moves to domain or core. Keep files under about
300 lines.

------------------------------------------------------------------------

## 9. Development roadmap

Every milestone is small enough for Claude Code to finish in one focused
session, ends with a working app, tests where they make sense, and
updated docs. Do them in order.

### Phase 1: Foundation

| \# | Milestone | Deliverable | Done when |
|----|----|----|----|
| M0 | Environment and CLAUDE.md | Flutter installed, Android emulator running, repo, CLAUDE.md with the rules from Section 15 | flutter doctor is clean; empty app runs |
| M1 | Scaffold and theme | Folder structure, dark theme, typography, shared widgets | Theme preview screen renders |
| M2 | Navigation shell | go_router, four tabs and a separate Coach route | Tab switching works, back stack correct |
| M3 | Encrypted database | Drift + SQLCipher, core tables, migrations, DAO tests | Tests pass; data persists across restarts |
| M4 | Onboarding, age gate, consent | 7-step flow, consent log | Under-18 is blocked; consents saved |

### Phase 2: Daily loop (the habit engine)

| \# | Milestone | Deliverable | Done when |
|----|----|----|----|
| M5 | Today screen with rule-based plan | Daily plan from templates, task completion | Plan regenerates daily offline |
| M6 | Streaks, XP, levels, achievements | Ledger, streak logic with unit tests | Edge cases (missed day, timezone) tested |
| M7 | Trackers: water, sleep | Logging UI and charts | Weekly bars correct |
| M8 | Local notifications | Reminders, quiet hours, permission flow | Notifications fire on a physical device |

### Phase 3: AI core

| \# | Milestone | Deliverable | Done when |
|----|----|----|----|
| M9 | AI provider abstraction + Ollama | ChatModel interface, OllamaProvider, settings for host | A test prompt streams from Qwen 8B on your PC |
| M10 | Coach chat | Chat UI, history, suggested prompts, streaming | Conversations persist; errors are friendly |
| M11 | Coach memory | Memory extraction, viewer, delete | Coach reuses a stored fact; user can erase it |
| M12 | AI plan generation | JSON schema, validator, retry, template fallback | Invalid model output never reaches the UI |

### Phase 4: Face scan

| \# | Milestone | Deliverable | Done when |
|----|----|----|----|
| M13 | Camera and quality check | Camera overlay, lighting/blur/pose checks | Guidance chips respond live |
| M14 | Landmarks and metrics | MediaPipe or ML Kit landmarks, face shape, symmetry | Metrics are stable across repeat scans of the same photo |
| M15 | Encrypted photo vault | Save photos, delete, FLAG_SECURE | Photos unreadable outside the app |
| M16 | Results and advice | Results screen, LLM explanation from metrics JSON | No image leaves the device |
| M17 | Hair, beard, glasses | Rule tables + explanations, barber card | Card exports as an image |

### Phase 5: Progress and skin

| \# | Milestone | Deliverable | Done when |
|----|----|----|----|
| M18 | Progress timeline and compare | Grid, alignment overlay, slider | Two scans compare smoothly |
| M19 | Skin check (heuristic) | Redness/oiliness/texture estimates with confidence | Clear 'estimate' labeling shown |
| M20 | Routine builder | AM/PM routines, conflict checker | Conflicting products flagged |
| M21 | Reports | Weekly report generation | Report generated offline with template, enhanced by AI when online |

### Phase 6: Wellbeing and body tools

| \# | Milestone | Deliverable | Done when |
|----|----|----|----|
| M22 | Wellbeing guardrails | Scan cooldown, flags, chat safety filter, resources screen | Test scripts for risky prompts pass |
| M23 | Nutrition and workouts | Meal log, safe calorie floors, workout plans | Floors cannot be bypassed by the UI or the AI |
| M24 | Body tools (opt-in) | BMI, posture check, optional estimates | Hidden when flags or minors apply |

### Phase 7: Business and backend

| \# | Milestone | Deliverable | Done when |
|----|----|----|----|
| M25 | Paywall and RevenueCat | Plans, trial, restore, entitlement cache | Sandbox purchase works; offline grace works |
| M26 | Firebase: Crashlytics, Analytics, Auth, FCM | Anonymous auth, safe event schema | No sensitive data in events (reviewed) |
| M27 | AI Gateway | Cloud Run service, auth, App Check, rate limits | App can switch provider by Remote Config |
| M28 | Optional on-device LLM | Downloadable small model for offline chat | Chat works in airplane mode |

### Phase 8: Launch

| \# | Milestone | Deliverable | Done when |
|----|----|----|----|
| M29 | Polish, accessibility, performance | Animations, TalkBack, profiling pass | No jank in profile mode; accessibility checklist done |
| M30 | Store assets and legal | Policy, terms, listing, screenshots | All Play Console sections complete |
| M31 | Closed testing | Internal then closed track, feedback fixes | Testing requirement satisfied, crash-free above 99% |
| M32 | Production release | Staged rollout 10% to 100% | Live on Google Play |

------------------------------------------------------------------------

## 10. Google Play roadmap

Play requirements change often. Re-check the current rules in Play
Console Help before submitting; the points below are the standard path.

### 10.1 Account and setup

- Create a Google Play developer account (one-time registration fee;
  identity verification is required).

- **New personal accounts must run a closed test with a minimum number
  of testers for a minimum number of consecutive days before production
  access.** At the time of writing this has been 12 testers for 14 days;
  confirm the current numbers in Play Console. Organization accounts may
  be exempt. Start recruiting testers early.

- Create the app: name, default language, app or game, free or paid.

### 10.2 Build and signing

- Publish an **Android App Bundle (.aab)**, not an APK.

- Enable **Play App Signing**. You keep an *upload key*; Google holds
  the *app signing key*. Back up your upload keystore and its passwords
  in two safe places; losing it is painful (recoverable only through a
  support process).

- Set a unique applicationId early (for example com.yourname.lookmaxai);
  it can never change.

- Target the API level Play currently requires for new apps; keep
  targetSdk current each year.

- Enable R8 minification and resource shrinking; check the bundle size
  and download-on-demand for large models.

### 10.3 Permissions (keep them minimal)

| Permission | Why | Notes |
|----|----|----|
| CAMERA | Face scan | Request in context |
| POST_NOTIFICATIONS | Reminders | Android 13+; explain first |
| INTERNET | Optional AI and billing | Normal permission |
| USE_BIOMETRIC | App lock | Optional |
| Storage / media | Avoid | Use app-private storage and the system photo picker |

Avoid exact-alarm permissions unless truly needed; they draw extra
review.

### 10.4 Policy and declarations

- **Privacy Policy** at a public URL, linked in the app and the listing.
  It must describe camera use, photos, health-like data, AI processing
  modes, retention and deletion.

- **Data safety form:** declare each data type collected or shared,
  whether it is processed on-device, optional or required, and deletion
  options. Be accurate; mismatches cause rejections.

- **Health apps declaration:** complete it, and keep claims non-medical.

- **Account deletion:** if users can create accounts, provide in-app
  deletion and a web page for it.

- **AI-generated content:** provide in-app feedback or report for AI
  output (thumbs-down and 'report a problem') as Play's AI content
  policy expects.

- **Subscriptions:** use Play Billing; show price, renewal terms and
  cancellation info clearly; make the free trial terms obvious.

- **Target audience and content:** set to 18+; answer the content rating
  questionnaire honestly.

- **Terms of Service:** liability limits, 'not medical advice',
  acceptable use, subscription terms.

### 10.5 Store listing assets

| Asset | Spec |
|----|----|
| App icon | 512 x 512 PNG, plus an **adaptive icon** in the app (foreground and background layers at 108 dp, keep key artwork inside the central 66 dp safe zone) |
| Feature graphic | 1024 x 500 |
| Phone screenshots | 2 to 8, portrait, showing real UI with short captions |
| Short description | 80 characters; benefit-led |
| Full description | Up to 4000 characters; honest, no medical or guaranteed-result claims |
| Category | Health and Fitness, or Beauty (choose after reading each category's policy) |
| Contact | Support email and website |

### 10.6 Testing tracks

1.  **Internal testing:** up to 100 testers, instant, use for every
    build.

2.  **Closed testing:** invited testers; satisfies the new-account
    requirement; gather feedback and crash data.

3.  **Open testing (optional):** public beta; use if you want broader
    feedback.

4.  **Production:** begin with a **staged rollout** (10%, then 25%, 50%,
    100%) and watch Crashlytics and reviews.

### 10.7 Pre-launch checklist

- [ ] Release build tested on at least two real devices (one low-end)

- [ ] Pre-launch report reviewed in Play Console

- [ ] Privacy policy and terms live

- [ ] Data safety, health, ads, content rating, target audience forms
  complete

- [ ] Subscriptions and trial configured and tested with license testers

- [ ] Store listing text and assets final; screenshots match the real
  app

- [ ] Upload keystore backed up

- [ ] Crashlytics receiving test crash; analytics events verified

- [ ] Account deletion and data export tested

- [ ] Support email monitored

------------------------------------------------------------------------

## 11. Monetization strategy

### 11.1 Principles

- Free must be genuinely useful, so the habit forms before the paywall
  appears.

- Charge for things that cost you money (server AI, vision analysis) and
  for depth, not for safety.

- No ads: a private, self-improvement app with photos should feel
  trustworthy, and ads would conflict with that. If revenue is ever
  needed beyond subscriptions, use only opt-in rewarded ads outside
  sensitive screens.

### 11.2 Plans

|  | Free | Pro |
|----|----|----|
| Face scan (shape, hairstyle, beard, glasses) | Yes, 1 full scan/day | Same, plus proportions and color analysis |
| Skin | Basic check | Full skin tracking, acne trend, conflict checker |
| Daily plan and habits | Yes | Smarter AI-personalized plans |
| AI Coach | 20 messages/day (device or small server model) | Higher limits, deep context, photo questions |
| Progress | Timeline and compare | Reports export, advanced trends |
| Body tools | BMI, trackers | Estimates and posture check |
| Cloud backup | No | Encrypted, opt-in |
| Ads | None | None |

### 11.3 Pricing (starting point, adjust with data and regional pricing)

| Plan | Suggested price | Notes |
|----|----|----|
| Monthly | about 7.99 USD | Lowest commitment |
| Yearly | about 39.99 USD | Highlight as best value; 7-day free trial |
| Lifetime | about 79.99 USD | Limit it or price high: lifetime users still cost server AI. Consider capping their AI usage fairly |

Use Play regional pricing so the app is affordable in markets like
yours.

### 11.4 Trials, referral and retention

- **Trial:** 7 days on yearly only; remind users 2 days before it ends
  (builds trust, lowers refunds).

- **Referral:** both people get 7 days of Pro when a friend completes
  onboarding and their first week plan. Implement with RevenueCat
  promotional entitlements or Play promo codes; keep abuse limits.

- **Win-back:** offer a discounted yearly to lapsed users after 30 days.

- **Churn guard:** pause-subscription option and a one-question exit
  survey.

### 11.5 Unit economics to model early

- Google Play takes 15% on subscriptions for most developers (check
  current terms).

- Your cost per Pro user is mainly server inference; estimate tokens per
  message, messages per day, and GPU or API price, then set limits so
  heavy users never lose you money.

- On-device processing is free for you and a privacy win; push as much
  as possible there.

------------------------------------------------------------------------

## 12. Security recommendations

| Area | Recommendation |
|----|----|
| **API keys** | Never ship keys in the app; anything in an APK can be extracted. All cloud AI goes through your gateway, which holds the keys in Secret Manager. |
| **Authentication** | Firebase Auth, anonymous first then link Google or email. The gateway verifies the Firebase ID token on every call. |
| **App integrity** | Firebase App Check with Play Integrity so only your genuine app can call the gateway. |
| **Local encryption** | SQLCipher for the database; photos encrypted at rest; the key is random per install and stored in Android Keystore. |
| **Secure storage** | flutter_secure_storage for keys and tokens only; SharedPreferences only for harmless flags. |
| **Image protection** | FLAG_SECURE on scan and photo screens (blocks screenshots and recents thumbnails), app-private storage, no gallery writes unless the user exports, delete temp files after processing, strip EXIF before any upload. |
| **App lock** | Optional biometric or PIN before opening the vault. |
| **Backups** | Exclude sensitive data from Android auto-backup (data extraction rules) so photos do not end up in cloud backups unintentionally. |
| **Rate limiting** | Gateway limits per user, per device and per IP, with daily quotas by tier; cap prompt size; reject oversized images. |
| **Prompt safety** | Treat user text as untrusted; never let model output trigger actions without validation; validate JSON against schemas. |
| **Network** | HTTPS only, no cleartext; optional certificate pinning for the gateway. |
| **Build hardening** | R8 obfuscation, no debug logging in release, dependency vulnerability scanning, pinned versions. |
| **Logging** | No photos, no health values or chat text in logs or crash reports. |
| **Incident readiness** | Documented breach process, ability to rotate keys and disable a client version remotely. |

------------------------------------------------------------------------

## 13. Risks and how to avoid them

| Risk | Why it matters | Mitigation |
|----|----|----|
| Assuming Ollama runs on phones | Core architecture breaks | AiProvider abstraction; Ollama only for dev; small on-device models or a hosted tier for production |
| 8B models too heavy for phones | Crashes, slow, battery drain | On-device models of 1-4B only; download on demand; fall back to server |
| LLM hallucinated measurements | Wrong or harmful advice | Measure with code; send metrics only; validate outputs |
| Invalid or malformed AI JSON | App errors | Schema validation, one retry, template fallback |
| Inaccurate skin / body-fat estimates | Misleading users, store risk | Show ranges and confidence, label as estimates, hide for risky users, no medical claims |
| Lighting and camera variation | Inconsistent metrics | Quality gate, standard capture flow, calibration tips |
| Bias across skin tones and face types | Unfair or wrong results | Test with diverse images, avoid single 'ideal' standard, offer correction and feedback |
| Body image harm, eating disorders, minors | User harm and removal from the store | 18+ gate, no scores, cooldowns, calorie floors, safe-chat filters, resources (Section 4) |
| Privacy law violations (biometrics) | Fines, lawsuits | Local-first, consent logs, deletion, legal review before launch |
| Play policy rejection | Launch delay | Accurate Data safety form, non-medical language, AI-content reporting, account deletion |
| New-account testing requirement | Delays production access | Recruit testers during Phase 5-6; start closed testing early |
| Cloud AI cost explosion | Negative margins | Quotas, caching, smaller models by default, per-tier limits, cost dashboards |
| Subscription bugs | Revenue loss, angry users | RevenueCat, sandbox tests, restore flow, offline entitlement grace |
| Scope creep | Project never ships | Roadmap discipline; MVP is three pillars; new ideas go to the backlog |
| Claude Code rewriting unrelated files | Regressions | Master prompt rules, small milestones, git commits, tests |
| Data loss on migration | Users lose history | Versioned migrations with tests; export before destructive changes |
| Device fragmentation | Crashes on low-end phones | Test on a low-end device; profile memory; graceful degradation |
| Lost signing key | Cannot update the app | Play App Signing and offline backups of the upload key |
| Leaked secrets in git | Account compromise | .gitignore for keystores and env files; secret scanning |
| Notification fatigue | Uninstalls | Max 2 per day, quiet hours, user control |

------------------------------------------------------------------------

## 14. Performance, improvements and future features

### 14.1 Performance optimization

- **Run image and ML work off the UI thread** (isolates or native
  threads); downscale photos to the size models need (for example
  640-1080 px) before processing.

- **Lazy-load models** and release them when idle; keep the largest
  assets as on-demand downloads so the initial install stays small.

- **Startup:** defer non-critical initialization (analytics, billing)
  until after the first frame; target a cold start under 2 seconds on a
  mid-range phone.

- **Rendering:** const widgets, ListView.builder, avoid rebuilding large
  trees (Riverpod selectors), profile in --profile mode with DevTools,
  and test with Impeller.

- **Database:** indexes on date and foreign keys, paginate histories,
  run heavy queries in the Drift background isolate.

- **Streaming chat:** batch UI updates (for example every 30-50 ms)
  rather than per token.

- **Battery:** avoid continuous camera analysis outside the scan screen;
  schedule work with the platform scheduler.

- **Size:** compress assets, use WebP, split ABIs through the app
  bundle.

- **Observability:** track cold start, scan duration and crash-free rate
  in Crashlytics and performance monitoring (no personal data).

### 14.2 Improvements to consider after launch

- On-device skin model trained on diverse, consented data, replacing
  heuristics.

- A/B tests on onboarding and paywall timing with Remote Config.

- Localization (Arabic, French, Spanish first); right-to-left layout
  support from the start.

- Health Connect integration for sleep, steps and weight.

- Voice chat with the coach.

- Smarter coach memory with embeddings and summarization.

- Widgets and a Wear OS companion for water and streaks.

### 14.3 Future feature ideas

- AR try-on for hairstyles and glasses.

- Ingredient barcode scanner with a product database.

- Weather and UV-aware skin tips.

- Wardrobe builder with outfit generation from owned items.

- Dermatologist or barber marketplace (referral partnerships).

- Accountability friends and small private groups (habit-based).

- Seasonal challenges and limited-time achievements.

- iOS release once the Android version is stable.

------------------------------------------------------------------------

## 15. The master prompt for Claude Code

### 15.1 How to use it

1.  Create the repo folder and save this whole blueprint as
    docs/BLUEPRINT.md (export the doc as Markdown). It is the source of
    truth Claude Code reads.

2.  Save the **persistent rules** (15.3) as CLAUDE.md in the repo root.
    Claude Code loads it automatically in every session.

3.  Paste the **kickoff prompt** (15.2) as your first message. It starts
    at M0 and stops.

4.  After each milestone, test the app yourself, commit, then reply
    approve M\<n\> to continue. If something is wrong, describe it and
    Claude Code fixes it before moving on.

5.  Use one git branch per milestone so you can always roll back.

### 15.2 Kickoff prompt (paste into Claude Code)

You are my senior Flutter engineer, software architect, AI engineer and
mentor.  
We are building AurenMax, a privacy-first, AI-powered self-improvement
coach for Android.  
  
SOURCE OF TRUTH  
- Read docs/BLUEPRINT.md fully before doing anything. It defines the
product, architecture,  
AI design, database, API, folder structure, roadmap (M0-M32), security
and wellbeing rules.  
- Read CLAUDE.md for the permanent working rules. Follow both exactly.  
- If the blueprint and your own preference conflict, the blueprint wins.
If the blueprint is  
wrong, outdated or missing something, tell me and propose a change; do
not silently deviate.  
  
HOW WE WORK: ONE MILESTONE AT A TIME  
- Build only the milestone I name. Today that is M0. Never start the
next one on your own.  
- For each milestone, follow this exact loop:  
1. PLAN: restate the goal and the 'done when' criteria; list every file
you will create or  
modify and why; list any new dependency with a one-line justification;
note risks and  
assumptions. Wait for my 'go' only if the plan includes anything risky
or ambiguous;  
otherwise continue.  
2. EXPLAIN BEFORE EDITING: before each group of edits, say in plain
language what you are  
about to change and why (beginner-friendly, 2-4 sentences).  
3. IMPLEMENT: smallest correct change. Modular, clean, readable code.  
4. VERIFY: run \`dart format\`, \`flutter analyze\`, and \`flutter
test\`; fix everything you  
introduced. Report the actual command output summary, never claim
success without running.  
5. DOCUMENT: update docs/CHANGELOG.md, docs/ARCHITECTURE.md,
docs/DECISIONS.md (new  
decisions and why), and mark the milestone status in docs/BLUEPRINT.md
or docs/PROGRESS.md.  
6. REPORT: give a short summary (what changed, files touched, how I can
test it by hand,  
known limitations, learning notes, suggested commit message).  
7. STOP. End with exactly: 'Milestone M\<n\> complete. Reply approve
M\<n\> to continue.'  
Do not continue until I reply.  
  
HARD RULES  
- NEVER rewrite, reformat, rename or move files that are unrelated to
the current milestone.  
Keep diffs minimal. If a refactor is needed, propose it separately and
wait for approval.  
- Never delete or overwrite my files, data, keystores or .env files.  
- Never commit secrets. API keys never go in the app; cloud AI goes
through the gateway only.  
- Do not add a dependency without telling me why, checking the package's
current stable  
version and maintenance status, and pinning the version.  
- Do not invent APIs or package versions. If unsure, check the official
docs or ask me.  
- Do not mix concerns: UI never touches the database or AI engines
directly; use use cases.  
- If a requirement is ambiguous, ask ONE focused question rather than
guessing.  
- If you hit an error, diagnose the root cause; do not paper over it
with try/catch or  
disabled lints/tests.  
  
QUALITY BAR  
- Dart null safety, strict analysis options, small files (about 300
lines max), clear names.  
- Clean architecture and the feature-first folder structure from the
blueprint.  
- Riverpod for state, go_router for navigation, Drift (+SQLCipher) for
data.  
- Typed errors with a Result type; no print(); structured logging
without personal data.  
- All user-facing strings in localization files (ARB), accessibility
labels, 48px touch targets,  
support dark mode first and the system reduce-motion setting.  
- Tests: unit tests for domain logic, rules engines, streak/XP logic,
DAOs and migrations;  
widget tests for key screens; golden tests only for stable components.  
- Every database change has a versioned migration and a migration
test.  
  
AI RULES  
- All AI goes through interfaces (FaceAnalyzer, SkinAnalyzer, ChatModel,
PlanGenerator,  
VisionExplainer). During development the provider is Ollama on my PC
(Qwen 8B for text).  
- Measure with code, explain with the LLM: never ask a model to produce
measurements.  
Send metrics JSON, not images, unless a feature is explicitly marked
opt-in cloud.  
- All structured AI output is validated against a JSON schema, retried
once, then replaced by  
a safe template fallback.  
- Prompts live in versioned files under data/ai/prompts, not inline in
widgets.  
  
PRIVACY AND WELLBEING (non-negotiable)  
- Photos stay on-device, encrypted, with FLAG_SECURE on sensitive
screens.  
- 18+ only. No attractiveness scores, rankings or celebrity
comparisons.  
- Implement the Section 4 guardrails: scan cooldown, calorie floors,
restrictive-language  
handling, distress check-ins, medical-estimate disclaimers, hide-able
metrics.  
- No health data, photos or chat text in analytics or logs.  
  
TEACHING STYLE  
- I am a beginner/intermediate developer. In each report include
'Learning notes': 3-5  
sentences on any new concept (for example what Riverpod providers are),
so I understand  
what you built and can maintain it.  
  
START NOW  
1. Confirm you read docs/BLUEPRINT.md and CLAUDE.md by summarizing the
project in 5 bullets  
and listing any questions or inconsistencies you found.  
2. Then do M0 (environment and CLAUDE.md check) using the loop above,
and stop.

### 15.3 CLAUDE.md (persistent rules, save in repo root)

\# AurenMax: working rules for Claude Code  
  
\## Project  
Privacy-first AI self-improvement coach for Android, built with
Flutter.  
Full spec: docs/BLUEPRINT.md. Progress: docs/PROGRESS.md. Decisions:
docs/DECISIONS.md.  
  
\## Stack  
Flutter + Dart, Riverpod, go_router, Drift + SQLCipher,
flutter_secure_storage,  
Firebase (Auth, FCM, Crashlytics, Analytics, App Check), RevenueCat,  
MediaPipe/ML Kit for on-device vision, Ollama (dev) behind AI provider
interfaces.  
  
\## Workflow (always)  
1. Work on ONE milestone at a time. Never start the next without my
approval.  
2. Plan first: files to change, dependencies, risks. Explain before
editing.  
3. Minimal diffs. Never touch unrelated files. Propose refactors
separately.  
4. Run dart format, flutter analyze, flutter test. Report real
results.  
5. Update docs (CHANGELOG, ARCHITECTURE, DECISIONS, PROGRESS) after
every milestone.  
6. Finish with a summary and: 'Milestone M\<n\> complete. Reply approve
M\<n\> to continue.'  
  
\## Code standards  
- Feature-first structure; features depend on domain and shared, not on
each other.  
- UI -\> use cases -\> repositories -\> data. No DB or AI calls from
widgets.  
- Files under ~300 lines; clear names; no dead code; no print().  
- Result type for errors; localized strings; accessibility labels; dark
mode first.  
- Tests for domain logic, DAOs, migrations, and key widgets.  
  
\## AI rules  
- Use interfaces: FaceAnalyzer, SkinAnalyzer, ChatModel, PlanGenerator,
VisionExplainer.  
- Code measures, LLM explains. Validate all AI JSON with schemas; retry
once; fall back to templates.  
- No images leave the device unless the feature is explicitly opt-in and
consented.  
  
\## Safety and privacy  
- 18+ only; no attractiveness scores or rankings.  
- Honor calorie floors, scan cooldowns, distress handling, estimate
disclaimers.  
- No secrets in git or in the app. No personal data in logs or
analytics.  
  
\## When unsure  
Ask one focused question. Do not guess APIs, versions or requirements.

### 15.4 Tips for getting great results

- **Commit after every approved milestone** (git add -A && git commit).
  Claude Code can then revert safely.

- **Keep sessions focused.** Start a fresh Claude Code session per
  milestone; the rules in CLAUDE.md and the docs carry the context.

- **Make Claude test on a real phone** for camera, notifications and
  performance milestones; emulators hide problems.

- **Ask for a review pass** before approving risky milestones (database,
  security, billing): 'Review the diff for bugs, security issues and
  unrelated changes.'

- **Update the blueprint, not the chat.** When you change a decision,
  edit docs/BLUEPRINT.md so future sessions stay consistent.

- **Pin your Ollama model tags** in docs/AI.md so results stay
  reproducible.
