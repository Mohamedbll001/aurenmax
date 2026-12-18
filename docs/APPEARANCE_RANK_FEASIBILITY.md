# Appearance Rank · adult-only feasibility review

**Sprint 11A · Separate owner decision required · No implementation**

## Recommendation

Do not ship an attractiveness rank. AurenMax has no validated definition,
target population, outcome or error tolerance for one. The existing private
report supports a narrower question worth testing with consenting adults.
Does the person understand the measurements and find a styling suggestion
useful? A private study could address that question without grading anyone.
No study, score, new consent or data collection is enabled by this document.

Keep [D27](DECISIONS.md#d27--ui-acceptance-and-honest-commercial-claims-sprint-07b),
the [Sprint 09 review](BEAUTY_SCORE_SPEC.md) and the existing age, safety
and device release gates. This proposal does not authorize a public board,
private attractiveness prediction, comparison with other people or new
face analysis. Owner approval for habit competition would grant none of these.

## Feasibility by outcome

| Candidate | Evidence and decision |
| --- | --- |
| Explain the current report | Feasible with existing on-device measurements. Each ratio describes one capture. Missing fields remain unavailable. Describe measurement coverage explicitly. |
| Learn whether a suggestion was useful | Potentially testable through optional private responses such as useful, skip or unsure. A missing response has no value. Do not total, order or share these responses as a person's score. |
| Infer attractiveness or a change in it | Unsupported. Lighting, pose, device, expression and landmark availability affect the inputs. A reproducible ratio cannot establish that one appearance is better. Reject composites, hidden grades, percentiles, tiers, ideal targets and before/after gains. |
| Public comparison or voting | Excluded. Pseudonyms cannot prevent image recognition, copying, harassment or use of someone else's photo. No profile badge, share export, matchmaking, public list or voting endpoint. |

The detector provides geometric observations such as landmarks and contours.
Its outputs supply no validated scale for personal taste.
[ML Kit face detection concepts](https://developers.google.com/ml-kit/vision/face-detection/face-detection-concepts)
describe the available signals. A [cross-cultural preference study](https://pubmed.ncbi.nlm.nih.gov/31068092/)
found differences in the information used by the samples it studied. It
cannot supply AurenMax with a universal reference or a calibrated ranking.

## Boundaries for a future private usability study

1. **Default off, 18+ only.** Establish adult eligibility separately for the
   study under an approved protocol. Onboarding alone cannot verify the
   person depicted. Decline missing, uncertain, inconsistent or underage
   eligibility. Never estimate age from appearance. Start with synthetic
   examples. Any later use of personal images requires a new protocol,
   verified adult self-participation and specific image consent. Exclude
   third-party, group and gallery submissions.
2. **Consent for this purpose only.** Before participation, explain the
   question, inputs, risks, short retention, access and deletion. Obtain a
   separate affirmative, versioned decision. Never reuse onboarding, camera,
   premium or leaderboard consent. Allow skip, stop and withdrawal with
   equal access to the existing report, support, local progress and deletion.
   Expired or revoked consent returns the study to off. Require a fresh
   decision for any changed purpose.
3. **Minimize data.** Use an offline, session-only prototype with synthetic
   examples and optional categorical responses. Discard session state on
   exit, withdrawal or interruption. No scan history import, identity link,
   raw landmark storage, uploads, logs, analytics, advertising, model training
   or challenge events. Keep existing encrypted vault and deletion behavior.
   Any proposal to retain study records needs a separate purpose, retention
   limit, access controls and tested erasure before recruitment.
4. **Preserve wellbeing.** Retain the 24-hour scan cooldown across deletion,
   frequency check-in, distress and crisis responses, private support and
   all camera safety checks. No retake prompts, notifications, appearance
   targets, loss framing, streak pressure or paid access. End the session if
   a participant feels judged, distressed or pressured to rescan. Provide
   a direct exit and existing support without recording a reason in rankings.
5. **Keep systems independent.** No appearance input, opt-in, withdrawal or
   response affects habit XP, rank, badges, boards, eligibility for challenges,
   premium entitlements or recommendations to purchase. No appearance value
   crosses any account or ranking interface.

## Evidence and stop conditions

Before any recruitment, seek separate written owner, privacy, security,
wellbeing and ethics review. Predefine the test population, comprehension
criteria, missing-data policy, uncertainty and subgroup limits. Include varied
adult ages, languages, accessibility needs and cultural contexts. Evaluate
whether participants can explain what a ratio means, decline, find deletion
and distinguish habit rank from scan output. Observe whether they interpret
a measure as a grade. Review only separately authorized aggregate results
and suppress small groups. Never infer demographics from a scan.

Any new descriptive measure also needs the [physical calibration protocol](SCAN_CALIBRATION_PROTOCOL.md),
independent held-out devices, repeated eligible captures, reviewed failure
rates and fairness checks across varied conditions. Unresolved disparities,
privacy leakage, pressure to rescan, confusion with a grade or inability to
withdraw halt the study. A successful usability test would support a styling
workflow only. It cannot validate attractiveness scoring or authorize release.
