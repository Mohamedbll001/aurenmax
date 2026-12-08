package com.aurenmax.ai.reminders;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZoneOffset;

public final class ReminderClockTest {
    private static final ZoneId NEW_YORK = ZoneId.of("America/New_York");
    private static final ZoneId CASABLANCA = ZoneId.of("Africa/Casablanca");
    private static final ZoneId ADELAIDE = ZoneId.of("Australia/Adelaide");
    private static final ZoneId KATHMANDU = ZoneId.of("Asia/Kathmandu");
    private static int assertions;

    private static void check(boolean condition, String reason) {
        assertions++;
        if (!condition) throw new AssertionError(reason);
    }

    private static Instant instant(String value) {
        return Instant.parse(value);
    }

    private static void expect(Instant actual, String expected) {
        check(instant(expected).equals(actual), "Expected " + expected + ", got " + actual);
    }

    public static void main(String[] args) {
        // Nonexistent spring times are skipped without changing the wall setting.
        expect(ReminderClock.next(instant("2026-03-08T05:30:00Z"), 150, NEW_YORK, null),
            "2026-03-09T06:30:00Z");
        expect(ReminderClock.next(instant("2026-03-22T00:30:00Z"), 150, CASABLANCA, null),
            "2026-03-23T01:30:00Z");
        expect(ReminderClock.next(instant("2026-10-03T14:30:00Z"), 150, ADELAIDE, null),
            "2026-10-04T16:00:00Z");

        // Overlaps choose only the first instant on a given date.
        expect(ReminderClock.next(instant("2026-11-01T04:00:00Z"), 90, NEW_YORK, null),
            "2026-11-01T05:30:00Z");
        expect(ReminderClock.next(instant("2026-11-01T06:00:00Z"), 90, NEW_YORK, null),
            "2026-11-02T06:30:00Z");
        expect(ReminderClock.next(instant("2026-02-15T00:00:00Z"), 150, CASABLANCA, null),
            "2026-02-15T01:30:00Z");

        // Morning wall time stays constant across fractional DST and Ramadan.
        expect(ReminderClock.next(instant("2026-10-03T02:00:00Z"), 570, ADELAIDE, null),
            "2026-10-03T23:00:00Z");
        expect(ReminderClock.next(instant("2026-03-21T12:00:00Z"), 570, CASABLANCA, null),
            "2026-03-22T08:30:00Z");
        expect(ReminderClock.next(instant("2026-12-06T02:00:00Z"), 570, KATHMANDU, null),
            "2026-12-06T03:45:00Z");
        expect(ReminderClock.next(instant("2026-12-06T02:00:00Z"), 570,
            ZoneOffset.of("+05:45"), null), "2026-12-06T03:45:00Z");

        // A different offset database never contributes an already converted
        // timestamp. The platform derives it independently from the same time.
        expect(ReminderClock.next(instant("2026-11-28T07:00:00Z"), 570,
            ZoneOffset.UTC, null), "2026-11-28T09:30:00Z");
        expect(ReminderClock.next(instant("2026-11-28T07:00:00Z"), 570,
            ZoneOffset.ofHours(1), null), "2026-11-28T08:30:00Z");

        // Device time/zone changes re-evaluate the next occurrence.
        expect(ReminderClock.next(instant("2026-12-06T03:46:00Z"), 570, KATHMANDU, null),
            "2026-12-07T03:45:00Z");
        expect(ReminderClock.next(instant("2026-12-06T03:46:00Z"), 570, NEW_YORK, null),
            "2026-12-06T14:30:00Z");
        expect(ReminderClock.next(instant("2026-12-06T02:00:00Z"), 570, KATHMANDU,
            LocalDate.parse("2026-12-06")), "2026-12-07T03:45:00Z");

        check(ReminderClock.blocks(21 * 60, 1320, 480), "exactly 60 minutes is blocked");
        check(!ReminderClock.blocks(20 * 60 + 59, 1320, 480), "61 minutes is allowed");
        check(ReminderClock.quietAt(0, 1320, 480), "quiet hours wrap across midnight");
        check(!ReminderClock.quietAt(480, 1320, 480), "quiet end is exclusive");
        var planned = instant("2026-12-06T20:59:00Z");
        check(ReminderClock.canDeliver(instant("2026-12-06T21:59:00Z"), planned,
            1259, ZoneOffset.UTC, 1320, 480), "a valid delay can still post");
        check(!ReminderClock.canDeliver(instant("2026-12-06T22:00:00Z"), planned,
            1259, ZoneOffset.UTC, 1320, 480), "delayed alarm during quiet hours is suppressed");
        check(!ReminderClock.canDeliver(instant("2026-12-06T21:30:00Z"), planned,
            1259, ZoneOffset.UTC, 1280, 1350), "delivery checks current quiet hours");
        check(!ReminderClock.canDeliver(instant("2026-12-06T21:30:00Z"), planned,
            1259, ZoneOffset.ofHours(1), 1320, 480), "stale timezone alarm is suppressed");
        check(ReminderClock.quietAt(720, 720, 780), "daytime quiet start is inclusive");
        check(!ReminderClock.quietAt(780, 720, 780), "daytime quiet end is exclusive");
        check(!ReminderClock.blocks(720, 720, 720), "equal quiet endpoints disable quiet hours");
        check(ReminderClock.canDeliver(instant("2026-12-06T21:59:00Z"), planned,
            1259, ZoneOffset.UTC, 0, 0), "exactly 60 minutes late is allowed outside quiet");
        check(!ReminderClock.canDeliver(instant("2026-12-06T21:59:01Z"), planned,
            1259, ZoneOffset.UTC, 0, 0), "over 60 minutes late is suppressed with quiet disabled");
        check(!ReminderClock.canDeliver(instant("2026-12-07T00:00:00Z"),
            instant("2026-12-06T23:59:00Z"), 1439, ZoneOffset.UTC, 0, 0),
            "delivery is suppressed after the planned local day ends");
        check(!ReminderClock.canDeliver(instant("2026-11-01T06:30:00Z"),
            instant("2026-11-01T06:30:00Z"), 90, NEW_YORK, 0, 0),
            "a stale OS alarm for the second overlap occurrence is suppressed");
        System.out.println(assertions + " Android reminder clock assertions passed");
    }
}
