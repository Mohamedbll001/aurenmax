# Commercial preparation

## Proposed tiers

| Free | Premium proposal |
| --- | --- |
| Guided private scan, shape and styling report, timeline and photo comparison | More styling options and exportable extended reports |
| Daily plans, routines, habit reports, score, rank and local challenges | Optional extended text coaching after explicit cloud consent |
| Encryption, photo deletion, accessibility and safety protections | Same protections |

The shipped experience defaults to Free and works without an account. The Premium screen is a preview. An offline entitlement abstraction resolves access locally. Production prices, Play Billing, accounts and network access require a separate release decision.

## Future Gemini gateway

Keep the existing `AiProvider` entry point. A future authenticated provider calls an AurenMax HTTPS gateway and maps its stream and typed failures to `AiMessage` and `AiFailure`. Requests choose a supported operation, locale, client request ID and bounded context. The gateway selects the model and approved schema. The client and service both validate machine-readable outputs; today plans preserve the local key allowlist and timeout fallback. For coach replies, apply safety checks on both sides and preserve Stop, retry and the absolute deadline. Stream cancellation must cancel upstream work when feasible. Keep the local debug Ollama path separate.

Use short-lived access tokens. Store the Gemini credential only in a server secret manager. Restrict permissions, rotate keys and apply per-account and per-project request, concurrency and token ceilings. Never use an embedded key, including via Dart build flags or remote config. The gateway must reject attachments, photos, landmarks, facial measurements, skin notes, age or birthday data, and any memory without separate cloud consent. Keep event logs to diagnostics such as latency and typed outcomes rather than request bodies. [Google API key guidance](https://ai.google.dev/gemini-api/docs/api-key)

## Accounts, purchases and online rankings

- Keep local features account-free. For future cloud features, use verified sign-in, short-lived sessions, an explicit data inventory and a user-facing deletion flow. Use per-environment server projects and credentials. Separate identity and billing records from optional public handles.
- A future verified entitlement service checks purchase tokens with Google Play on the server, processes renewal, refund and expiry events, and returns a signed, expiry-bounded entitlement. Base any offline grace period on the last verified snapshot and enforce quotas on the server. Retain access to local photos and deletion regardless of tier. [Google Play Billing integration](https://developer.android.com/google/play/billing/integrate)
- The `LeaderboardGateway` interface allows future opt-in enrollment, seasonal reads and withdrawal. Publish only a user-approved alias and habit-only counts. Reject self-reported score payloads. Count at most one eligible activity day per account and use server timestamps, idempotency, moderation, report and removal flows. Hide a user promptly when they withdraw. Wait for a defensible verification model for offline habits before enabling competitive rankings.
- Assess data transfer, retention, consent, parental policy, deletion timing and regional privacy obligations before release. Include the behavior of bundled SDKs in the Play Data safety declaration. If accounts are introduced, provide account deletion in the app and on the web. Obtain privacy review appropriate to face and appearance data before public distribution. [Google Play Data safety](https://support.google.com/googleplay/android-developer/answer/10787469) · [Account deletion](https://support.google.com/googleplay/android-developer/answer/13327111) · [ML Kit privacy](https://developers.google.com/ml-kit/terms)

## Cost model

Current sprint spending is $0. Example rates checked December 6, 2026 use Gemini 2.5 Flash-Lite's published standard paid text rates of $0.10 per million input and $0.40 per million output tokens. At a 1,500-input and 300-output-token average, a turn costs about $0.00027. Budget output tokens including any model thinking. Recheck model availability and pricing before deployment. [Gemini pricing](https://ai.google.dev/gemini-api/docs/pricing#gemini-2.5-flash-lite)

| Example at 1,000 monthly active users | Model cost per month |
| --- | ---: |
| 20 turns per person | $5.40 |
| 100 turns per person | $27.00 |
| 300 turns per person | $81.00 |

These estimates cover inference only. For a small pilot, use a provisional $10–$50 monthly reserve for gateway hosting, data storage, identity, monitoring and egress. Actual cost depends on region, provider and traffic. Re-estimate from measured usage and set quotas and spending alerts before enabling requests. Store fees, tax, payment processing, moderation, translations and support need separate line items. [Cloud Run pricing](https://cloud.google.com/run/pricing)
