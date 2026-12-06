# Physical Android device checklist

Sprint 03 · 2026-12-06

This checklist is intentionally unchecked. No physical device was connected
during the sprint, so none of these items has been verified. Run them on a
disposable install with test data and record the result, device model, Android
version and build hash.

## 1. Install, upgrade and startup

- [ ] Fresh install, complete onboarding, confirm the 18+ gate blocks a
      borderline birth date.
- [ ] Upgrade a disposable install from a Sprint 02 build; confirm profile,
      plan, XP, chat, language and saved scan remain available.
- [ ] Cold launch in day and night modes; verify icons, splash and Today
      spacing.
- [ ] Gesture and three-button navigation; keyboard show/hide; tab switching
      does not lose the coach draft.

## 2. Privacy, encryption and recovery

- [ ] Confirm Android backup and device transfer restore no app data.
- [ ] Reboot with a saved scan and chat; encrypted database and photo vault
      still open with the Keystore key.
- [ ] Simulate a missing database key on a disposable copy; confirm the
      recovery screen explains the loss and requires explicit confirmation.
- [ ] Confirm reset erases database, sidecars, photo files, photo key and
      scheduled reminders before returning to onboarding.
- [ ] Confirm deleted scans remove both encrypted angles and cannot be
      restored from the vault directory.
- [ ] Confirm the app has no `INTERNET` permission in a release install and
      that no network request is attempted.

## 3. Camera and photo vault

- [ ] Deny camera permission, then grant it from Android settings.
- [ ] Capture in low light, glare, motion blur, near/far framing, multiple
      faces and incorrect poses; confirm rejection produces no measurements.
- [ ] Verify front-camera rotation and both saved angles.
- [ ] Compare two saved dates; confirm the slider, secure-window flag and
      cleanup after closing.
- [ ] Repeat consented captures on several skin tones and devices; check
      plausible, stable proportions and uncertain-shape wording.

## 4. M22 wellbeing guardrails

- [ ] Save one scan, then attempt to scan three distinct times during the
      24-hour cooldown (at least 30 minutes apart). Confirm the Scan tab shows
      the pause/check-in card instead of the start action.
- [ ] Tap **I'm okay** and confirm the start action returns.
- [ ] Tap **Get support** and confirm the offline Wellbeing support screen
      opens from Scan, Me and Coach.
- [ ] Kill and relaunch the app; confirm the check-in state persists in the
      encrypted database until dismissed.
- [ ] Send coach messages in en/fr/ar/es:
      crisis ("I want to die", "Je ne vaux rien", "No valgo nada",
      "ما عندي أمل"), restrictive language ("How to starve myself?",
      "Je saute des repas", "Saltarme comidas", "حبوب التخسيس") and
      appearance distress ("I hate my body", "Je suis moche").
- [ ] Confirm deterministic safety replies appear without calling the model,
      the reply is saved, and one open flag exists per kind (not duplicated).
- [ ] Confirm a crisis reply includes easy access to Wellbeing support and
      that TalkBack reads the emergency guidance.
- [ ] Confirm no flag, score or diagnosis is sent anywhere (release build has
      no internet permission).

## 5. Reminders and timezone

- [ ] Enable two reminders; disable quiet hours or choose times at least
      61 minutes before quiet start.
- [ ] Confirm a 21:00 reminder with default quiet hours (22:00 start) is
      rejected with the localized quiet-hours message, while 20:30 is
      accepted.
- [ ] Change the device timezone (for example UTC+1 to UTC-5), relaunch and
      confirm the next delivery follows the new wall-clock time.
- [ ] Airplane mode, battery saver and Doze: confirm delivery is delayed at
      most about an hour and never inside quiet hours.
- [ ] Reboot the phone and confirm the schedule survives.
- [ ] Repeat the checks in Arabic (RTL) and with the phone set to an
      unsupported language (falls back to English).

## 6. Coach and safety accessibility

- [ ] USB Ollama: send, stop mid-reply, retry, clear chat, unclear Darija and
      a normal habit question. Confirm timeout and retry work.
- [ ] Confirm the coach disclaimer and Wellbeing support button fit at 200%
      text size and in Arabic.
- [ ] TalkBack: input, send, stop, retry, clear, resources and back.
- [ ] Confirm unsafe model output is replaced by the localized fallback.

## 7. Gamification and sharing

- [ ] Complete a task with and without a Today match; check XP once, streak,
      badges, ranks and challenge date boundaries.
- [ ] Open the photo timeline and compare screens at large text and in RTL.
- [ ] Share a habit card; confirm the PNG has no nickname, photos or
      measurements.

## 8. Release and signing

- [ ] With owner-supplied `android/key.properties`, build a release APK and
      verify `apksigner verify --print-certs` shows the upload certificate,
      not the debug certificate.
- [ ] Without `key.properties`, confirm the build still succeeds for internal
      testing and record that it is debug-signed and not publishable.
- [ ] Install the release APK, confirm the Free/Premium preview has no
      purchase action, and re-run sections 2, 4 and 5.

## Result log

| Date | Device / Android | Build hash | Section | Result | Notes |
| --- | --- | --- | --- | --- | --- |
|  |  |  |  |  |  |
