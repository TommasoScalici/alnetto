import 'package:alnetto_domain/src/time/clock.dart';

// ============================================================================
// REFERENCE DATES & CLOCKS
// ============================================================================

/// Standard reference date set to mid-year (2026-06-15).
final DateTime kFixtureReferenceDate = DateTime(2026, 6, 15);

/// Reference leap day date (2024-02-29) for leap year edge cases.
final DateTime kFixtureLeapDay = DateTime(2024, 2, 29);

/// Reference month-end date (2026-03-31) for 31-day clamping edge cases.
final DateTime kFixtureMonthEnd = DateTime(2026, 3, 31);

/// Reference date during Daylight Saving Time (DST) spring forward (2026-03-29).
final DateTime kFixtureDstSpring = DateTime(2026, 3, 29);

/// Pre-configured fixed clock frozen at mid-year 2026-06-15.
final FixedClock kFixtureClockNormal = FixedClock(kFixtureReferenceDate);

/// Pre-configured fixed clock frozen at leap day 2024-02-29.
final FixedClock kFixtureClockLeapYear = FixedClock(kFixtureLeapDay);

/// Pre-configured fixed clock frozen at month-end 2026-03-31.
final FixedClock kFixtureClockMonthEnd = FixedClock(kFixtureMonthEnd);

/// Pre-configured fixed clock frozen at DST transition 2026-03-29.
final FixedClock kFixtureClockDst = FixedClock(kFixtureDstSpring);
