# AurenMax

AurenMax is a privacy-first self-improvement coach for Android. It combines a
daily habit plan, water and sleep trackers, local reminders, an optional
on-device face-shape estimate and an offline-capable coach.

- **Local by default.** The database, face photos and chat history stay on the
  phone. The database uses SQLite3MultipleCiphers with a random key held by the
  Android Keystore; photos use a separate Keystore AES-GCM key.
- **No scores for faces.** The app shows estimates and uncertainty, never an
  attractiveness score, and it does not rank people.
- **18+ only.** Eligibility is checked during onboarding.
- **No paid services.** Billing, accounts, cloud AI and leaderboards are not
  implemented. The Free/Premium screen is a local preview only.

Status: Sprint 03 (security, safety and stability) is complete in the source
tree. Physical Android acceptance, native-speaker review and production
signing credentials remain open before release. See
[the sprint report](docs/SPRINT_03_REPORT.md) and [blockers](docs/BLOCKERS.md).

## Stack

Flutter + Dart, Riverpod, go_router, Drift, flutter_secure_storage,
flutter_local_notifications, CameraX + ML Kit on Android. Development AI uses a
local Ollama instance; release builds refuse network AI.

## Run locally

```bash
flutter pub get
flutter gen-l10n
flutter analyze --no-pub
flutter test --no-pub
flutter run --debug
```

For the development coach, start Ollama on the computer and make it reachable
from the device:

```bash
ollama pull qwen3:1.7b
adb reverse tcp:11434 tcp:11434
flutter run --debug --dart-define=OLLAMA_URL=http://127.0.0.1:11434
```

Debug builds accept loopback or the emulator host alias only. Release builds
have no `INTERNET` permission and use a template fallback when no AI provider
is available.

## Release signing

Release signing is owner-supplied and is never committed. The Gradle file reads
`android/key.properties` when it exists; otherwise the release build falls back
to debug signing for internal verification only and **must not be published**.

```bash
cp android/key.properties.example android/key.properties
# Put the owner-provided upload keystore outside git, then fill in the values.
flutter build apk --release --no-pub
```

`android/key.properties`, `*.jks` and `*.keystore` are git-ignored. Do not
generate or share signing credentials without the owner. See
[release notes](docs/SPRINT_03_REPORT.md#release-signing).

## Project docs

- [Blueprint](docs/BLUEPRINT.md) · [Progress](docs/PROGRESS.md) · [Decisions](docs/DECISIONS.md)
- [Architecture](docs/ARCHITECTURE.md) · [Handoff](docs/HANDOFF.md)
- [Sprint 03 report](docs/SPRINT_03_REPORT.md) · [Device checklist](docs/DEVICE_TEST_CHECKLIST.md)
- [Blockers](docs/BLOCKERS.md) · [Commercial preparation](docs/COMMERCIAL_PREPARATION.md)

## Tests

The suite covers domain rules, encrypted database migrations, DAOs, safety
patterns and key widgets. Run `flutter test --no-pub`; the current baseline is
reported in the sprint report. Native camera, Keystore and notification
delivery still require a physical Android device.
