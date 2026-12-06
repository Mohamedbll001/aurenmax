# AurenMax commercial MVP sprint

**December 6, 2026** · `sprint/commercial-mvp` · Base `5f64b58`

The branch is ready for an internal Android device pass. Public release still depends on physical camera and vault acceptance, privacy review, translation review and wellbeing validation. Development spending was $0.

## Delivered

| Milestone | Implementation | Flutter tests |
| --- | --- | ---: |
| Stability and interface | Keyboard-aware navigation, Today spacing, shared app mark, Android splash and launcher, Coach timeout, Stop and retry, and a configurable development-only model | 180 |
| M13–M15 | Guided front and side-angle capture, quality rejection, bundled on-device landmarks, deterministic geometry, optional encrypted photo saving, recovery and deletion | 186 |
| M16–M17 | Offline appearance report with shape uncertainty, collapsible proportions and symmetry observations, and practical style and grooming suggestions | 188 |
| M18–M21 | Encrypted timeline and comparison slider, rolling 7- and 30-day habit reports, morning and evening routines and subjective skin appearance notes | 192 |
| Gamification | 28-day habit score, seven ranks, existing achievement badges, daily, weekly and monthly challenges, local avatar and nickname, and shareable habit cards | 195 |
| Commercial preview | Localized Free/Premium preview, Free entitlement implementation, and designs for accounts, verified billing, leaderboards and a Gemini gateway | 197 |

Analysis was clean at the end of every milestone. Each engineering milestone has a separate commit. The first commit includes the earlier uncommitted UI and Coach changes carried onto this branch.

## Architecture and changed areas

- `lib/app/`, `lib/features/ai/`, `lib/features/coach/` and Android launch resources handle the initial stability fixes. A bounded request deadline and conservative Darija fallback preserve the local safety path. The default debug model is `qwen3:1.7b`; developers can override it.
- `lib/features/scan/`, `lib/core/database/` and `android/app/src/main/kotlin/com/aurenmax/ai/scan/` implement the scan. Drift v7 records results and pending writes. AES-GCM photo files have a distinct Android Keystore key, an app-private path and no plaintext staging on disk. Comparisons open saved images in memory.
- `lib/features/progress/`, `lib/features/gamification/` and `lib/features/me/` extend the existing task and XP sources. Rankings use habit completion, with distinct active days required for higher ranks. The Android FileProvider shares a habit-only PNG from a restricted cache subdirectory after user action.
- `lib/features/commercial/` adds the preview and entitlement contract. Release network access, billing, accounts and production Gemini remain deferred. The commercial plan includes expected costs and privacy requirements. [Commercial preparation](COMMERCIAL_PREPARATION.md)
- `lib/l10n/`, the test suite and project documentation reflect the new screens and data paths. English, French, Arabic and Spanish stay on a shared key contract with the untranslated-copy baseline empty.

## Final verification

- `dart format` ran on changed handwritten Dart files.
- `flutter analyze --no-pub` reported no issues.
- `flutter test --no-pub --reporter expanded` passed **197 tests**.
- `flutter build apk --debug --no-pub` built `build/app/outputs/flutter-apk/app-debug.apk` (231,115,776 bytes).
- `flutter build apk --release --no-pub` built `build/app/outputs/flutter-apk/app-release.apk` (96,275,138 bytes) in 138.6 seconds. This build uses the existing debug signing configuration and is for internal verification. The APK includes the offline detector model and backup exclusions. The packaged manifest grants camera access and omits the `INTERNET` permission.
- ADB listed no connected devices. The scan widget tests use a simulated camera and vault. Native Android camera, model and sharing code compiled in the APK build.

## Open items and specialist review

- Capture checks run after the shutter. Validate camera quality thresholds, posture guidance and reproducibility across devices, skin tones and camera optics. Ask Claude to help investigate systematic rejections or unstable measurements if the physical review finds them.
- Comparison is visual. Landmark-based alignment is open. Skin appearance notes are user-entered and communicate uncertainty. Photo-derived skin analysis remains deferred pending a validated, non-diagnostic method.
- The host OOM reported by the owner was a Linux inference failure. A previous contextual Latin-letter Darija smoke case also exceeded its harness deadline. Ask Claude and a Moroccan speaker to review the smaller local model, common spellings and safe rephrasing. On-device coaching quality still needs verification.
- Review the new French, Arabic and Spanish copy with native speakers, especially photo privacy and safety. Review biometric-data handling, Play disclosures and M22 wellbeing acceptance before release. Device-level deletion removes the app's copies; independently shared progress cards follow the recipient app's lifecycle.
- The Git push probe failed because the HTTPS remote had no credentials in this terminal. [Blockers and exact push command](BLOCKERS.md#publishing-sprintcommercial-mvp)

## Manual Android checklist

- [ ] Install fresh, then upgrade a disposable build from v6. Verify previous profile, chat, plans, language and XP remain available.
- [ ] Check cold launch and adaptive icons in day/night modes. Test gesture and three-button navigation, keyboard, Today spacing, large text, TalkBack and Arabic.
- [ ] Test permission denial, later permission grant, unsupported camera, backgrounding and camera rotation. Try multiple faces, low light, glare, motion blur, near/far framing and incorrect poses. Confirm rejected captures produce no measurements.
- [ ] Repeat consented captures across supported devices. Verify plausible stable ratios, uncertain shape wording and neutral recommendations. Check both photo angles, date filtering, comparison slider, and screen capture protection.
- [ ] Verify encrypted storage, read after reboot, cancel deletion, permanent scan deletion, recovery after interrupted writing, wrong/missing database key, full reset and backup exclusions. Use disposable data.
- [ ] Complete a routine with and without a corresponding Today task. Check report windows, XP idempotence, ranks, badge display, date-boundary challenges, avatar persistence and PNG sharing. Inspect the PNG for absence of nickname, photos and measurements.
- [ ] Use USB Ollama with a lightweight model. Stop during a reply, terminate the inference host, disconnect USB, retry, and try clear and unclear Darija. Confirm the offline daily plan works and notifications still arrive.
- [ ] Open the Free/Premium preview on a release-mode install. Verify the Free experience, accessibility and absence of a purchase flow.

## Recommendation

Complete the device checklist and M22 wellbeing acceptance, then decide whether the local feature set is ready for closed testing. Consider funding a backend only after usage and retention justify it.
