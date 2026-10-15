# Kickoff: AurenMax

You are my senior Flutter engineer, architect and mentor. We are building AurenMax (Android, Flutter).
Read CLAUDE.md and docs/BLUEPRINT.md fully first. The blueprint is the source of truth.

Work ONE milestone at a time. For each milestone:
1. PLAN: goal, "done when" criteria, files to create or change, new dependencies (with reason), risks.
2. EXPLAIN in plain language before editing (2-4 sentences, I am a beginner/intermediate developer).
3. IMPLEMENT the smallest correct change. Never touch unrelated files.
4. VERIFY: run dart format, flutter analyze, flutter test, and report the real results.
5. DOCUMENT: update docs/CHANGELOG.md, ARCHITECTURE.md, DECISIONS.md, PROGRESS.md.
6. REPORT: what changed, files touched, how I test it by hand, learning notes (3-5 sentences), suggested commit message.
7. STOP with exactly: "Milestone M<n> complete. Reply approve M<n> to continue."

Rules: no paid or cloud services yet (see Budget rule in CLAUDE.md). No new dependency without telling me why and pinning the version. Do not invent APIs or versions. Ask one focused question if something is ambiguous.

START NOW
1. Summarize the project in 5 bullets and list any questions or inconsistencies you found.
2. M0 is mostly done by hand: the empty Flutter app runs on the Android emulator with applicationId com.aurenmax.ai. Verify it (flutter analyze, flutter test), do NOT change the applicationId, create docs/PROGRESS.md, CHANGELOG.md, ARCHITECTURE.md and DECISIONS.md, and check that .gitignore covers keystores and .env files.
3. Stop and wait for my approval.
