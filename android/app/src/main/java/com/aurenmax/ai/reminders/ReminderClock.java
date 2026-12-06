package com.aurenmax.ai.reminders;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;

/** Wall-clock policy used for both alarm scheduling and delivery. */
final class ReminderClock {
    private ReminderClock() {}

    private static final int MINUTES_PER_DAY = 1440;
    private static final Duration MAX_LATENESS = Duration.ofMinutes(60);

    static boolean quietAt(int minute, int start, int end) {
        if (start == end) return false;
        if (start < end) return minute >= start && minute < end;
        return minute >= start || minute < end;
    }

    static boolean blocks(int minute, int start, int end) {
        return start != end &&
            (quietAt(minute, start, end) ||
                Math.floorMod(start - minute, MINUTES_PER_DAY) <= MAX_LATENESS.toMinutes());
    }

    static Instant occurrence(LocalDate day, int minute, ZoneId zone) {
        var wallTime = day.atTime(LocalTime.of(minute / 60, minute % 60));
        var offsets = zone.getRules().getValidOffsets(wallTime);
        // Skip nonexistent wall times. In an overlap the first offset gives
        // the earlier instant, and that is the only occurrence for the day.
        return offsets.isEmpty() ? null : wallTime.toInstant(offsets.get(0));
    }

    static Instant next(Instant now, int minute, ZoneId zone, LocalDate handled) {
        var day = now.atZone(zone).toLocalDate();
        while (true) {
            var candidate = occurrence(day, minute, zone);
            if (candidate != null && candidate.isAfter(now) && !day.equals(handled)) {
                return candidate;
            }
            day = day.plusDays(1);
        }
    }

    static boolean canDeliver(
        Instant now, Instant planned, int requested, ZoneId zone, int quietStart, int quietEnd
    ) {
        var actual = now.atZone(zone);
        var day = planned.atZone(zone).toLocalDate();
        return actual.toLocalDate().equals(day)
            && planned.equals(occurrence(day, requested, zone))
            && !now.isBefore(planned)
            && !now.isAfter(planned.plus(MAX_LATENESS))
            && !quietAt(actual.getHour() * 60 + actual.getMinute(), quietStart, quietEnd);
    }
}
