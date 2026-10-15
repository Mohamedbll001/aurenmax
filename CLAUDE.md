# AurenMax: working rules for Claude Code

## Project
Privacy-first AI self-improvement coach for Android, built with Flutter.
Full spec: docs/BLUEPRINT.md. Progress: docs/PROGRESS.md. Decisions: docs/DECISIONS.md.
App name AurenMax, applicationId com.aurenmax.ai, version 1.0.0+1. Android only.

## Stack
Flutter + Dart, Riverpod, go_router, Drift + SQLCipher, flutter_secure_storage,
MediaPipe/ML Kit for on-device vision, Ollama (dev) behind AI provider interfaces.
Firebase and RevenueCat are planned for later (see Budget rule).

## Budget rule (free MVP)
- Do not add paid or cloud services (Firebase, RevenueCat, cloud LLM, servers) until I say so.
- Skip M25, M26, M27 until I approve. Everything must work offline with template fallbacks.

## Workflow (always)
1. Work on ONE milestone at a time. Never start the next without my approval.
2. Plan first: files to change, dependencies, risks. Explain before editing.
3. Minimal diffs. Never touch unrelated files. Propose refactors separately.
4. Run dart format, flutter analyze, flutter test. Report real results.
5. Update docs (CHANGELOG, ARCHITECTURE, DECISIONS, PROGRESS) after every milestone.
6. Finish with a summary and: 'Milestone M<n> complete. Reply approve M<n> to continue.'

## Code standards
- Feature-first structure; features depend on domain and shared, not on each other.
- UI -> use cases -> repositories -> data. No DB or AI calls from widgets.
- Files under ~300 lines; clear names; no dead code; no print().
- Result type for errors; localized strings; accessibility labels; dark mode first.
- Tests for domain logic, DAOs, migrations, and key widgets.

## AI rules
- Use interfaces: FaceAnalyzer, SkinAnalyzer, ChatModel, PlanGenerator, VisionExplainer.
- Code measures, LLM explains. Validate all AI JSON with schemas; retry once; fall back to templates.
- No images leave the device unless the feature is explicitly opt-in and consented.

## Safety and privacy
- 18+ only; no attractiveness scores or rankings.
- Honor calorie floors, scan cooldowns, distress handling, estimate disclaimers.
- No secrets in git or in the app. No personal data in logs or analytics.

## When unsure
Ask one focused question. Do not guess APIs, versions or requirements.
