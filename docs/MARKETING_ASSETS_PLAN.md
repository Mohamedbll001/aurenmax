# AurenMax marketing asset plan

**Sprint 07B · December 9, 2026 · internal planning document**

This plan defines the store listing, screenshots and short-form video assets for
the free, account-free Android preview. It is a production plan, not published
marketing copy. Every claim below is tied to behavior that exists in this
repository or is explicitly marked as planned or unverified.

## 1. Guardrails

- **No fabricated evidence.** Do not invent testimonials, user counts, ratings,
  revenue, scan accuracy, clinical outcomes or before/after transformations.
- **No attractiveness claims.** The appearance report describes one photo. It is
  not a rating, diagnosis, attractiveness score or ranking. Marketing must not
  imply otherwise.
- **No release claims before device acceptance.** Camera behavior, offline
  operation, TalkBack, RTL rendering and reminders still need physical Android
  evidence. Treat store screenshots as blocked until that run is recorded.
- **Premium is a preview.** Purchases and subscriptions are not implemented.
  Planned Premium features must always be labeled as planned and unavailable.
- **AI scope.** Release builds have no network permission and use template
  fallbacks. Do not advertise a live AI coach until a release-mode provider is
  approved.
- **18+ only.** Store listing and creatives must not target minors.
- **Real captures only.** Screenshots must come from the real app on a real
  device. No composited UI, fake scan results or stock models presented as users.
  Use consented testers or synthetic demo data and label demo data where it is
  visible.
- **Privacy in assets.** Remove names, notifications, photos and status-bar
  content that identify a tester. Use a clean device profile.

## 2. Product truth sheet

| Claim | Status | Required wording |
| --- | --- | --- |
| Daily habit plan, water and sleep trackers, local reminders | Implemented | May state directly. |
| Streaks, XP, Auren Score, ranks, challenges, achievements | Implemented | Describe the score as habit-only. |
| On-device face-shape estimate with measurements and uncertainty | Implemented | Say "estimate", "one photo", "can vary with pose, light and distance". |
| Private styling ideas for hair, beard, glasses and grooming | Implemented | Say "broad starting points", not personalized guarantees. |
| Skincare routine builder | Implemented | Do not claim skin improvement or treatment. |
| Encrypted local database and private photo vault | Implemented | Say "stored on your phone in the app's encrypted storage". Do not claim audited security. |
| Works without an account | Implemented | May state directly. |
| Full offline core experience | Implemented in code; device check pending | Use after airplane-mode acceptance is recorded. |
| English, French, Arabic and Spanish | Implemented | Mention RTL support only after device review. |
| Premium subscriptions | Not implemented | "Preview only", "not available in this build". |
| Live AI coach in release builds | Not enabled | Describe as planned or omit. |
| Scan accuracy or repeatability figures | Not measured | Do not publish numbers. |
| Medical, dermatological or psychological benefits | Not established | Do not claim. |

## 3. Positioning

**Working one-liner:** Build daily habits and understand your style, without an
account or an attractiveness score.

**Positioning statement:** AurenMax is a private self-improvement app for adults
who want structure without social pressure. It combines a daily habit plan,
simple trackers and an optional on-device face-shape estimate that offers
styling ideas instead of ratings. Everything stays on the phone.

**Audience**

- Adults 18+ who want a low-friction habit system.
- People curious about grooming and styling who dislike rating apps.
- Privacy-conscious users who do not want another account.
- Arabic-, French-, Spanish- or English-speaking users.

**Differentiators**

1. Habit-only score: scans and appearance notes never change it.
2. No face rating or leaderboard.
3. Local encrypted storage and no account.
4. Honest limitations built into the product copy.
5. Four locales with RTL layout.

**Tone:** Calm, specific, adult, non-judgmental. Short sentences. No hype, no
"unlock your best self", no shame-based hooks.

## 4. Asset inventory

| Asset | Specification | Quantity | Status |
| --- | --- | --- | --- |
| App icon | 512 × 512 PNG, 32-bit, no alpha required by Play | 1 | Existing brand mark; export from source |
| Feature graphic | 1024 × 500 PNG/JPEG, no transparency | 1 per locale | To design |
| Phone screenshots | 1080 × 1920 or 1440 × 2560, 2–8 per listing | 6–8 per locale | Blocked on device capture |
| Tablet screenshots | Optional; app is phone-first | 0 | Skip for MVP |
| Short description | ≤ 80 characters | 1 per locale | Draft below |
| Full description | ≤ 4000 characters | 1 per locale | Draft below |
| Promo video | Optional YouTube link | 0–1 | Defer |
| Short-form video | 9:16, 15–30 s | 10 concepts | Scripts below |

Localize the listing for English, French, Arabic and Spanish. Arabic store
listing must be right-to-left reviewed. Screenshots should show the app in the
matching locale; do not mix an English screenshot into an Arabic listing.

## 5. Screenshot storyboard

Order tells a story: value, proof of progress, the private scan, honesty, trust.
Use real data from a clean demo profile. Keep captions under 60 characters for
the overlay; the full sentence can live in the listing.

| # | Screen | Overlay copy (EN draft) | Must show | Avoid |
| --- | --- | --- | --- | --- |
| 1 | Today | A plan you can finish | Greeting, 3–4 tasks, water card | Streak counts that imply real users |
| 2 | Progress / Auren Score | Progress built on habits | Score ring, rank, habit-only note | Any link between score and appearance |
| 3 | Challenges | Small wins, every week | Daily/weekly/monthly challenge cards | Fake completed seasons |
| 4 | Scan consent / camera | Your photos stay on your phone | Consent copy, private-storage cue | A real person's face without consent |
| 5 | Saved report — shape | An estimate, not a score | Shape label, uncertainty note, report-basis note | Percentage "accuracy" or rating |
| 6 | Saved report — suggestions | Styling ideas to try | Hair/beard/glasses/grooming panels | Before/after transformation claims |
| 7 | Premium preview | Honest about what comes next | Free = current, Premium = planned, unavailable note | Price, "subscribe", countdown, fake discount |
| 8 | Me / privacy | No account. No uploads. | Local storage controls, photo deletion, language card | Claims of "military-grade" security |

Capture notes:

- Use a 1080 × 1920 canvas at 1× or 3× device pixel ratio; keep the app's own
  safe areas and system bars clean.
- Set a fixed time (for example 9:41) and full battery only if the device allows
  it without hiding real issues. Do not fake network state.
- Capture light and dark? The app is dark-first; capture dark mode. Add one light
  status-bar contrast check if the app supports it.
- Verify each screenshot at 320 dp width and 200% text before publishing; do not
  crop away overflow.
- Store raw captures and the device/APK hash used in `docs/DEVICE_TEST_CHECKLIST.md`.

## 6. Feature graphic

**Concept:** Deep violet-to-black gradient with the AurenMax mark on the left and
three short lines on the right:

> Build habits.
> Understand your style.
> Keep it private.

Use the existing brand palette (`AppColors.background`, `accent`, `accentSoft`)
and the real mark. No phone mockup with invented measurements. No faces. Keep
critical content inside the central safe area because Play crops edges.

Alternative concept for AR/FR/ES: same layout, localized three lines, brand mark
unchanged. Do not machine-translate the tagline without review.

## 7. Store listing drafts

### Title (working, ≤ 30 characters)

`AurenMax: Private Habits`

### Short description (≤ 80 characters)

`Private habit plans, trackers and on-device style notes. No account.`

Character count: 70. Alternative: `Build habits and explore style privately. No
account, no face scores.` (64). Choose after the first screenshot set is final.

### Full description (EN draft, ≤ 4000 characters)

> **Build habits. Understand your style. Keep it private.**
>
> AurenMax is a self-improvement app for adults who want a calm daily structure
> without an account, a feed or a face rating.
>
> **A plan for today**
> Get a short daily plan, check off habits, and track water and sleep. Streaks,
> XP, ranks and challenges reward consistency. The Auren Score is habit-only:
> scans, photos and appearance notes never change it.
>
> **A private appearance report**
> Optionally take two guided photos. The app estimates face shape and a few
> proportions on the device, then offers broad styling ideas for hair, beard,
> glasses and grooming. Every report includes the limits of a single photo.
> Natural asymmetry is common. The report is not a diagnosis or an
> attractiveness score, and it does not rank people.
>
> **Private by design**
> Your database and photos stay on your phone in encrypted app storage. There is
> no account and no upload. You can delete individual reports or reset local
> data from the app.
>
> **Made for four languages**
> English, French, Arabic and Spanish, with right-to-left layout for Arabic.
>
> **What is not here yet**
> Premium is a preview: purchases and subscriptions are unavailable in this
> build. Release builds use offline template guidance; a live AI coach is not
> enabled. Camera behavior and offline operation are being verified on physical
> Android devices before release.
>
> **Adults only**
> AurenMax is for users aged 18 and over. It is not a medical, dermatological or
> mental-health service.
>
> **Free today**
> Daily habits and routines, water and sleep tracking, local reminders, streaks,
> XP, the habit-only Auren Score, challenges, achievements, private face-shape
> reports, styling ideas and local data controls.

Do not add prices, trial lengths, download counts or review quotes. Do not say
"offline" in the published listing until the airplane-mode device check passes.

## 8. Short-form video concepts (TikTok / Reels / Shorts)

Rules: 9:16, 15–30 seconds, captions on, no face ratings, no fake results. Show
the real app. Label demo data. First two seconds carry the hook. CTA is always
soft: "Preview the app" or "Link in bio", never "transform yourself".

| # | Hook (0–2 s) | Beats | On-screen text | Evidence needed |
| --- | --- | --- | --- | --- |
| 1 | "Your face doesn't need a score." | Show a generic rating-app trope, cut to AurenMax report saying "estimate, not a score" | "Estimate. Uncertainty. No ranking." | Report screen on device |
| 2 | "3 things a face-shape estimate can tell you — and 3 it can't." | Three suggestions, then three limits: pose, light, one photo | "Broad ideas, not verdicts." | Report + uncertainty copy |
| 3 | "POV: your self-improvement app doesn't need your email." | Open app, show Today immediately, no sign-up | "No account. Local data." | Fresh install on device |
| 4 | "What a habit-only score actually means." | Show Auren Score, tap through challenges, show habit-only note | "Scans never change this number." | Score card + note |
| 5 | "How to take a scan photo that isn't misleading." | Three tips: even light, neutral expression, steady distance | "Better input, better context." | Camera guidance on device |
| 6 | "Hair ideas by face shape, without the rating." | Three shape cards, show one suggestion per shape | "Try one. Keep what works." | Report suggestions |
| 7 | "The privacy settings I check first." | Show local storage, photo deletion, reset confirmation | "Your phone. Your data." | Me/privacy screens |
| 8 | "One app, four languages." | Switch EN → FR → AR → ES, show RTL layout | "English · Français · العربية · Español" | Locale switching on device |
| 9 | "A habit tracker that still works in airplane mode." | Turn on airplane mode, complete a task, open report | "Core flows, offline." | Airplane-mode acceptance first |
| 10 | "Free vs Premium preview — no surprises." | Split screen: Free included; Premium marked planned | "Premium isn't for sale in this build." | Premium preview |

Do not use trending audio that implies endorsement. Do not stage a "before/after"
face. Do not use comment-bait like "rate me". Keep comments moderated if the
account is public.

## 9. Free vs planned Premium messaging

| Tier | Message | Constraint |
| --- | --- | --- |
| Free (current) | Daily habits, routines, challenges, private scans, style advice, photo comparison, local storage and deletion | This is the complete current product. |
| Premium (planned) | More styling options and exportable reports; optional extended coaching with consent | Label "planned", "not available in this build". No price, no date, no purchase CTA. |

Never imply that free data is held back, expires or is lower quality. Never show
a fake paywall. The Premium preview screen is informational and returns to the
app.

## 10. Production checklist

- [ ] Physical Android acceptance recorded with device model, Android version,
      locale, text scale and APK SHA-256.
- [ ] Airplane-mode core flow verified before using an "offline" claim.
- [ ] TalkBack and RTL review recorded before promoting accessibility.
- [ ] Screenshots captured from the release-mode or internal release-mode build
      with a clean demo profile.
- [ ] All visible demo names, photos and dates reviewed for consent and privacy.
- [ ] Arabic listing and screenshots reviewed by a native speaker.
- [ ] Store title, short description and full description checked against the
      character limits.
- [ ] No testimonials, ratings, user counts, revenue, accuracy figures or
      medical claims in any asset.
- [ ] Premium copy consistently says preview/planned/unavailable.
- [ ] 18+ audience setting and content rating completed in Play Console.
- [ ] Marketing claims table in section 2 re-checked against the final build.

## 11. Open dependencies

- No Android device or emulator is available in this workspace, so all captures
  and device claims are blocked.
- M22 wellbeing review remains withheld; do not use wellbeing or mental-health
  messaging in launch assets.
- Live AI and purchases are not implemented; keep them out of the launch claim
  set.
- Owner approval is required for the store title, final screenshots and any paid
  promotion.
