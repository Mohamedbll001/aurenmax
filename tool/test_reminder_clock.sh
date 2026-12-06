#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
classes=$(mktemp -d)
trap 'rm -r -- "$classes"' EXIT
java_bin=${JAVA_HOME:+$JAVA_HOME/bin/}
"${java_bin}javac" --release 17 -d "$classes" \
  android/app/src/main/java/com/aurenmax/ai/reminders/ReminderClock.java \
  tool/android/ReminderClockTest.java
"${java_bin}java" -cp "$classes" com.aurenmax.ai.reminders.ReminderClockTest
