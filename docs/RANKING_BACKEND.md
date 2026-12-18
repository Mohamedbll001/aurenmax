# Opt-in XP competition · backend design

**Proposal for owner review, 18 December 2026.** This branch adds Dart
contracts and calendar tests only. No account, project, SDK, keys, remote
tables, paid resources, background worker, synchronization or release network
permission was added. The local vault remains usable without an account,
during outages and after withdrawal or deletion.

## Decision and trust boundary

Keep competition **off**. A phone can record a tap reliably for personal
progress. A modified client can simulate taps, clocks and entire plans.
There is currently no independently verified habit signal. A login,
device integrity verdict or server nonce alone cannot verify a real-world
habit. Do not upload historical XP or open a board until a reviewed source
of evidence exists and the owner approves both the backend and the rules.

Proposed flow after approval

1. An adult opts into an account using verified sign-in. The server binds
   the authenticated subject to a random internal UUID. Offer an independently
   chosen alias from a translated, moderated set of combinations. Reserve its
   canonical key uniquely. Never prefill from the local profile. Reject
   reserved, misleading or unapproved combinations and moderate changes.
2. The account starts private. Explain the audience, alias, visible XP,
   reporting, removal, retention and risk of recognition. Obtain separate,
   versioned affirmative consent for competition. Record grant or revocation
   with server time. Require renewed consent after a policy change. Eligibility
   must come from a reviewed adult check. Unknown eligibility fails closed.
   Store only eligibility, method version and expiry outside the identity
   service. Never infer age from a face or trust a client-supplied flag.
3. A trusted verifier would issue a short-lived, one-use reference to a
   server-held record for an eligible action. It must bind a participant,
   canonical action, acceptance window and rule version. If the verifier
   would require sensitive evidence or cannot distinguish replayed activity,
   exclude that action. No competitive offline queue or retrospective import.
4. An authenticated gateway validates claims in one Postgres transaction.
   Board reads use a restricted projection with viewer-specific visibility.
   Mobile clients never set XP, timestamps, positions or eligibility.
5. Withdrawal immediately ends participation and removes visibility. A
   new consent starts a new participation period at zero. Deletion erases
   the account as well. Neither operation changes the offline habit ledger.

**Data boundary.** No vault replication. Reject extra fields including local
task names or keys, free text, profile names, goals, birth year, camera data,
face or body information, notes, tracker values, wellbeing flags, Coach data,
device contacts, purchase state and local scores. Alias, position, competition
XP and a viewer-bound action reference are the only board entry fields.
Neither Premium nor free entitlement status is queried or stored by this service.

## Interfaces and storage

The [Dart ports](../lib/features/gamification/domain/leaderboard_gateway.dart)
have no implementations. Every operation derives the caller from the verified
session. A private account can manage its privacy and safety controls even
when it cannot read a board. The previous unused seasonal gateway has no
callers. The proposed scope is global or current UTC week.

| Operation | Contract after approval |
| --- | --- |
| `PseudonymousAccountGateway.current/create/changeAlias` | Return the caller's private alias and current consent version, or no account for a new subject. Handle uniqueness without exposing another identity. |
| `LeaderboardGateway.enroll/withdraw` | Check eligibility and consent version. Repeat calls with identical state are harmless. Do not silently enroll on sign-in. |
| `RankedActivityGateway.claim` | Accept only an opaque evidence reference and request UUID. Return credited, already credited, pending review or rejected. Never accept an XP delta. |
| `list(scope, cursor)` | Return server snapshot time, scope, at most 25 visible entries and an optional opaque next cursor. Server computes every position. |
| `weeklyChallenge()` | Return only the caller's week and distinct accepted days. Target is three. |
| `report/block/blockedAccounts/unblock` | Use viewer-bound subject references and owner-only block references. Accept enumerated reasons. Do not expose reporter identity or a block graph. |
| `requestDeletion()` | Require recent reauthentication and explicit confirmation. Immediately disable access and return a private receipt for tracking erasure. |

Future adapters should distinguish offline, expired session, consent required,
ineligible, invalid input, stale cursor, conflict, rate limited and temporarily
unavailable. Use a generic inaccessible-target response for hidden or missing
accounts. Only retry transient failures with bounded backoff and the same
request ID. Never replace unavailable competitive data with local estimates.

Proposed private relations, with foreign keys and indexed lookup paths

| Relation | Core keys and invariants |
| --- | --- |
| `accounts`, `aliases` | Unique auth subject, random account ID, eligibility expiry, status, canonical alias unique. Keep identity mapping out of projections. |
| `memberships`, `consents` | Random membership ID, account, consent version, start and end. One open membership per account. Append grant/revoke decisions. |
| `evidence`, `claims` | One-use verifier reference digest, account, membership, opaque action ID, rule, validity window, state. Unique `(account, request_id)` stores request digest and outcome. |
| `xp_events` | Server event ID, account, membership, action ID, UTC date, time, rule version, fixed amount. Unique evidence and `(account, utc_date, action_id)` independently of request ID or rule version. One reversal per original event. |
| `daily_totals`, `board_totals` | Per account and UTC day cap across memberships. Per membership, scope and period XP derived from settled events. Index by period, XP descending and opaque tie key. Rebuild from the ledger. |
| `challenges`, `challenge_days` | One versioned definition per UTC week. Unique `(membership, week_start, utc_date)`. Remove a day only after its last eligible event is reversed. |
| `blocks`, `reports`, `moderation_actions` | Unique directed actor and target pair, reverse index, no self-block. Private report ID, subject, reporter, reason, snapshot reference, state and reviewer log. |
| `deletion_jobs` | One open job per account, receipt digest, retry state and stage. Remove the identity link on completion. |

## Award transaction and anti-cheat

The proposed pilot credits 10 XP per verified action and caps competition at
three distinct actions per account per UTC day, regardless of plan size.
This is a reviewable server policy. Local plans continue to pay 10 per task
without this competition cap. No cash, bonuses, streak multipliers, paid
boosts or prizes.

1. Enforce TLS, tight body limits, exact schemas and rate limits. Verify the
   access token's signature with the configured issuer's keys, allowlisted
   algorithm, issuer, audience, time bounds and subject. Recheck session and
   live account status. Never trust mutable metadata for roles. See
   [JWT best practices](https://www.rfc-editor.org/rfc/rfc8725.html) and
   [Supabase token verification](https://supabase.com/docs/guides/auth/jwts).
2. Start a transaction. Lock the account, membership and evidence in a fixed
   order shared with withdrawal, moderation and deletion. Recheck active
   status, age eligibility, membership and current consent under the lock.
   For a known request ID return its stored outcome for identical inputs,
   or reject reuse with a different digest. Resolve concurrent races using
   unique constraints. Never grant XP from the response code.
3. Verify evidence ownership, trusted issuer, expiry, allowed action,
   membership window, rule version and independent verification. Use the
   server acceptance instant once for date, week and limits. Reject stale or
   future evidence and client times. A new request ID, second device, alias
   change or re-enrollment cannot bypass action uniqueness or the daily cap.
4. Check duplicates before the cap. Under the account lock, reserve at most
   three actions for the UTC date. Insert on unique keys, consume evidence,
   increment totals and credit one challenge day only on a new settled
   award. Save the outcome and commit together. Abort all writes on failure.
   Preserve a rejection reason privately. Do not expose anti-abuse thresholds
   through differentiated responses.
5. Quarantine suspicious claims without incrementing totals. Review bursts,
   repeated evidence conflicts and account creation patterns. Rate-limit by
   account and short-lived network bucket with separate budgets for sign-in,
   claims, page reads, alias changes and reports. Bound work per request.
   Never log tokens, raw IPs, references or request bodies. Keep recovery,
   withdrawal and deletion available under load. For abuse risks see the
   [OWASP API security risks](https://owasp.org/API-Security/editions/2023/en/0x11-t10/).
6. Resolve reviews with an audited decision and an appeal path. Recheck all
   constraints before settling held credit against its original period. A
   reversal references the original event, adjusts both totals and recomputes
   that date's challenge eligibility atomically. Replays remain consumed.
   Check projections against independent ledger sums and pause publication
   on any discrepancy. No automated permanent bans from device signals.

## Board and challenge semantics

- **Global** sums valid competition XP since current enrollment. **Weekly**
  sums the same events accepted from Monday 00:00 UTC inclusive to the next
  Monday exclusive. Use the UTC Monday date as period ID, including across
  years. Never reset or rewrite global totals on rollover.
- **Weekly challenge** counts unique UTC dates with settled credit in that
  week. Three dates complete it once. No XP bonus or new ledger event. The
  [calendar contract](../lib/features/gamification/domain/competition_week.dart)
  includes boundary tests. In-app offline challenges retain local time.
- Exclude zero XP, unconsented, withdrawn, ineligible, suspended, deleted and
  mutually blocked entries before ranking. Order by XP descending with a
  stable random internal tie key for pagination. Equal XP shares position
  using competition ranking. For 70, 50, 50, 10 XP show 1, 2, 2, 4.
- Bind signed, expiring cursors to viewer, scope, period, snapshot and last
  sort key. Reauthorize every page and action reference. Invalidate snapshots
  on visibility changes, corrections or rollover. Reject stale cursors and
  restart. Never expose a raw identifier, tie key, hidden-row count, reusable
  public URL or shared unfiltered cache. Do not persist boards on the phone.

## Moderation, blocking and deletion

- **Report.** Resolve the viewer-bound reference server-side. Reject self
  reports, deduplicate repeated submissions and throttle abuse. Support unsafe
  aliases, impersonation, harassment and cheating. A recently visible entry
  can still be reported after blocking without revealing its current state.
  Capture only a minimal server snapshot. A restricted reviewer triages,
  investigates, records a reason and can hide an alias, reverse invalid
  awards or suspend publication. Notify privately and allow independent
  appeal. Report volume alone cannot determine guilt.
- **Block.** Idempotently insert a directed block. Hide both parties from
  each other's pages, positions and lookups immediately, across alias changes
  and re-enrollment. Remove cached results. Return only an alias and an
  owner-scoped unblock reference in the caller's management list. Unblocking
  removes only the caller's edge. Reports survive unblocking.
- **Withdraw.** End participation, revoke outstanding evidence and remove
  board, challenge and cached visibility immediately. Purge participation
  records within 30 days. Retain minimal per-account action digests and cap
  counters through their replay window. Keep private account and blocks.
- **Delete.** Provide an in-app and independent web request path with recovery
  for lost devices, following [Google Play account deletion requirements](https://support.google.com/googleplay/android-developer/answer/13327111).
  Reauthenticate, confirm scope and atomically mark deleting, withdraw, deny
  new tokens and enqueue an idempotent job. Check status on every gateway
  request because a previously issued JWT can outlive the identity record.
  See [Supabase user deletion](https://supabase.com/docs/guides/auth/managing-user-data).
  Revoke refresh sessions, clear local session material, and purge aliases,
  memberships, events, evidence, totals, challenges, consents, blocks in both
  directions, report links, caches and identity-provider data. Remove the
  auth identity last. Retry failures with alerts and verify absence before
  marking the receipt complete. Never resurrect a missing account from a JWT.
- Proposed limits subject to privacy review are 24 hours for replay receipts
  after expiry, 7 days for redacted operational logs, 30 days for erasure
  from active systems and 30 more days for backup expiry. Retain minimum
  restricted case evidence for up to 30 days after closure only with an
  approved and disclosed basis. Otherwise erase it with the account. Record
  any required hold with reason, access limits and expiry. Reapply deletion
  records before opening a restored backup. A web deletion cannot wipe a
  disconnected local vault. Offer the existing separate, confirmed local
  reset. Never claim either operation also deletes the other data set.

## Supabase evaluation

**Recommendation.** Start with synthetic fixtures and [local Supabase](https://supabase.com/docs/guides/local-development)
only if a prototype is approved. Postgres transactions, composite uniqueness
and indexed projections fit the award rules. A hosted Free project could
support a small controlled pilot after review. The shipped offline approach
has zero hosting cost and avoids all identity, moderation and uptime work.

| Capacity or constraint | Feasibility at the reviewed rates |
| --- | --- |
| Hosted Free | $0/month, 500 MB database, 50,000 monthly active users, 5 GB uncached egress and 500,000 Edge Function invocations. Inactive projects may pause after a week. Automatic backups are excluded. Pro starts at $25/month. [Supabase pricing](https://supabase.com/pricing) |
| Illustrative pilot | 100 daily participants × 30 days × 3 awards = 9,000 events/month. At an assumed 1 KiB per event including indexes that is about 8.8 MiB/month before other tables. Eight gateway calls per person/day yield 24,000 invocations. Two 20 KiB pages per person/day yield about 117 MiB/month before overhead. |
| Limits | Storage accumulates. At ten times this activity, events alone approach 88 MiB/month. Measure indexes, retries, evidence, caps, reviewer load, backups and regional transfer first. Default Auth email delivery is restricted to project team addresses. Budget a reviewed email provider for public email sign-in. [SMTP restrictions](https://supabase.com/docs/guides/auth/auth-smtp) |

No subscription, project or email provider was activated. Recheck vendor
limits before approval. Alert at 70% and stop admitting pilot users at 85%
of any limit. Reserve capacity for deletion and safety controls. Disable
optional board traffic first. Never automatically upgrade or charge users.

**Access model.** Use isolated environments and a narrow authenticated
server gateway. Keep private relations out of exposed schemas. Revoke
default table, sequence and function access from public, anonymous and app
roles. Enable row-level security with default deny, scoped policies and
non-owner roles without bypass. Use invoker functions and explicit execute
grants for the gateway. Separate moderation and erasure roles. Keep admin
keys in a server secret manager with rotation and audit. Never ship a
privileged key. Review [Data API access](https://supabase.com/docs/guides/api/securing-your-api),
[row-level security](https://supabase.com/docs/guides/database/postgres/row-level-security)
and [function privileges](https://supabase.com/docs/guides/database/functions)
before enabling any endpoint.

## Acceptance gates for any future service

| Exercise on synthetic accounts | Required observation |
| --- | --- |
| Expired, foreign or forged token, inactive account, underage or unknown eligibility, old consent | No claim, read, enumeration or direct database access |
| One action, two devices, different request IDs, retries after timeout, simultaneous third and fourth actions | One award per action, maximum 30 XP per UTC day and one challenge day. No partial state |
| Manipulated device clock, local ledger upload, fake receipt or additional fields | Rejected without publication or reward |
| Sunday boundary, ties across pages, blocked account changes name, revoked consent during a read | Stable positions within the visible snapshot. Invalidate on visibility changes and rollover |
| Delete during claim, surviving bearer token, partial worker failure, backup restore | No reappearance or new credit. Retry to verified erasure. Local data stays usable |
| Outage, quota pressure, verifier disabled or unstaffed moderation | Fail closed online. Local rewards, encryption, wellbeing and deletion access remain intact |

These service checks remain unexecuted. Require owner approval, evidence
validation, moderation staffing, privacy and retention review, abuse tests,
restore and erasure drills, cost limits and a new release review before launch.
