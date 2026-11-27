cd ~/aurenmax
mkdir -p docs
cat > docs/FIX_EMULATOR.md <<'EOF'
# Task: find why the app loses connection on the Android emulator

Context: Flutter app AurenMax (applicationId com.aurenmax.ai). flutter analyze is clean and flutter test passes.
On the emulator, `flutter run` builds and installs, then ends with "Lost connection to device"
right after ProfileInstaller. This happens on API 35 and API 37. Last logs show EGL_emulation frame stats,
so the app may draw frames before the connection drops. Dev machine: Ubuntu, Flutter via snap.
adb is at ~/Android/Sdk/platform-tools/adb (not in PATH). Emulator binary: ~/Android/Sdk/emulator/emulator.

## Rules
- Diagnose first. Do NOT edit any project file until the cause is known and I approve.
- Do NOT delete the project, change applicationId, run git reset/clean, or touch docs/BLUEPRINT.md and CLAUDE.md.
- One step at a time. Show the real command output. Never invent results.
- Ask before running anything that changes the system (apt, deleting files, killing processes).
- If unsure, ask me ONE question.

## Steps
1. Read-only checks: `free -h`, `~/Android/Sdk/platform-tools/adb devices`, `flutter doctor -v`.
2. Check whether the system kills the emulator: `sudo dmesg | grep -i -E "out of memory|killed process" | tail -5`.
3. Run the app with `flutter run --no-enable-impeller` and report what happens.
4. Right after a crash, run `~/Android/Sdk/platform-tools/adb logcat -d | grep -E "FATAL|AndroidRuntime|SIGSEGV|aurenmax" | tail -40`.
5. Test a release build: `flutter build apk --release`, then `adb install -r build/app/outputs/flutter-apk/app-release.apk`, and tell me whether the app stays open.
6. Conclude: is the cause (a) the emulator (graphics or memory), (b) the app code (FATAL EXCEPTION), or (c) the debug connection only?
7. Propose the smallest fix and wait for my approval. If the cause is (a), suggest emulator settings (RAM 2048 MB, graphics swiftshader_indirect) instead of changing the app.

Finish with: "Diagnosis complete. Reply approve fix to continue."
EOF
git add docs/FIX_EMULATOR.md
git commit -m "Add emulator diagnosis task"