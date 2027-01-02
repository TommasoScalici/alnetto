import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:test/test.dart';

void main() {
  group('Recurrence', () {
    group('Weekly', () {
      test('throws ArgumentError on invalid weekday', () {
        expect(() => Weekly(0), throwsArgumentError);
        expect(() => Weekly(8), throwsArgumentError);
        expect(() => Weekly(-1), throwsArgumentError);
      });

      test('creates valid Weekly instance and supports trusted const constructor', () {
        final weekly = Weekly(DateTime.friday);
        const trusted = Weekly.fromTrusted(DateTime.friday);

        expect(weekly.weekday, equals(DateTime.friday));
        expect(trusted.weekday, equals(DateTime.friday));
        expect(weekly, equals(trusted));
        expect(weekly.hashCode, equals(trusted.hashCode));
        expect(weekly.toString(), equals('Weekly(weekday: 5)'));
      });

      test('calculates monthly equivalent using (amount * 52) / 12', () {
        final weekly = Weekly(DateTime.monday);

        // 10.00 EUR (1000 cents): (1000 * 52) / 12 = 4333.33 -> 4333 cents (43.33 EUR)
        const tenEur = Money.fromCents(1000);
        expect(weekly.toMonthlyEquivalent(tenEur), equals(const Money.fromCents(4333)));

        // 12.00 EUR (1200 cents): (1200 * 52) / 12 = 5200 cents (52.00 EUR)
        const twelveEur = Money.fromCents(1200);
        expect(weekly.toMonthlyEquivalent(twelveEur), equals(const Money.fromCents(5200)));

        // 0 EUR -> 0 EUR
        expect(weekly.toMonthlyEquivalent(const Money.zero()), equals(const Money.zero()));
      });

      test('calculates nextDueDate correctly', () {
        final weekly = Weekly(DateTime.friday);

        // From Wednesday May 6, 2026 to upcoming Friday May 8, 2026
        final fromWed = DateTime.utc(2026, 5, 6);
        expect(weekly.nextDueDate(from: fromWed), equals(DateTime.utc(2026, 5, 8)));

        // From Friday May 8, 2026
        final fromFri = DateTime.utc(2026, 5, 8);
        expect(
          weekly.nextDueDate(from: fromFri, includeToday: true),
          equals(DateTime.utc(2026, 5, 8)),
        );
        expect(weekly.nextDueDate(from: fromFri), equals(DateTime.utc(2026, 5, 15)));
      });
    });

    group('Monthly', () {
      test('throws ArgumentError on invalid dayOfMonth', () {
        expect(() => Monthly(0), throwsArgumentError);
        expect(() => Monthly(32), throwsArgumentError);
        expect(() => Monthly(-5), throwsArgumentError);
      });

      test('creates valid Monthly instance and supports trusted const constructor', () {
        final monthly = Monthly(15);
        const trusted = Monthly.fromTrusted(15);

        expect(monthly.dayOfMonth, equals(15));
        expect(trusted.dayOfMonth, equals(15));
        expect(monthly, equals(trusted));
        expect(monthly.hashCode, equals(trusted.hashCode));
        expect(monthly.toString(), equals('Monthly(dayOfMonth: 15)'));
      });

      test('toMonthlyEquivalent returns amount unchanged', () {
        final monthly = Monthly(1);
        const amount = Money.fromCents(4999);

        expect(monthly.toMonthlyEquivalent(amount), equals(amount));
      });

      test('calculates nextDueDate in current month or next month', () {
        final monthly = Monthly(15);

        // Before target day in current month
        final before = DateTime.utc(2026, 3, 10);
        expect(monthly.nextDueDate(from: before), equals(DateTime.utc(2026, 3, 15)));

        // On target day
        final onDay = DateTime.utc(2026, 3, 15);
        expect(
          monthly.nextDueDate(from: onDay, includeToday: true),
          equals(DateTime.utc(2026, 3, 15)),
        );
        expect(monthly.nextDueDate(from: onDay), equals(DateTime.utc(2026, 4, 15)));

        // After target day
        final after = DateTime.utc(2026, 3, 20);
        expect(monthly.nextDueDate(from: after), equals(DateTime.utc(2026, 4, 15)));
      });

      test('clamps day 31 across 30-day months and February', () {
        final monthly = Monthly(31);

        // Jan 31 -> next month is Feb (clamped to 28 on 2026)
        final jan31 = DateTime.utc(2026, 1, 31);
        expect(monthly.nextDueDate(from: jan31), equals(DateTime.utc(2026, 2, 28)));

        // Jan 31 on leap year 2024 -> clamped to 29
        final jan31Leap = DateTime.utc(2024, 1, 31);
        expect(monthly.nextDueDate(from: jan31Leap), equals(DateTime.utc(2024, 2, 29)));

        // Feb 28 -> next month is March (31 restored)
        final feb28 = DateTime.utc(2026, 2, 28);
        expect(monthly.nextDueDate(from: feb28), equals(DateTime.utc(2026, 3, 31)));

        // April (30-day month) clamps to 30
        final apr1 = DateTime.utc(2026, 4);
        expect(monthly.nextDueDate(from: apr1), equals(DateTime.utc(2026, 4, 30)));
      });
    });

    group('EveryNMonths', () {
      test('throws ArgumentError on invalid interval or day', () {
        expect(() => EveryNMonths(intervalMonths: 1, dayOfMonth: 15), throwsArgumentError);
        expect(() => EveryNMonths(intervalMonths: 0, dayOfMonth: 15), throwsArgumentError);
        expect(() => EveryNMonths(intervalMonths: -2, dayOfMonth: 15), throwsArgumentError);
        expect(() => EveryNMonths(intervalMonths: 3, dayOfMonth: 0), throwsArgumentError);
        expect(() => EveryNMonths(intervalMonths: 3, dayOfMonth: 32), throwsArgumentError);
      });

      test('creates valid EveryNMonths and supports trusted const constructor', () {
        final quarterly = EveryNMonths(intervalMonths: 3, dayOfMonth: 15);
        const trusted = EveryNMonths.fromTrusted(intervalMonths: 3, dayOfMonth: 15);

        expect(quarterly.intervalMonths, equals(3));
        expect(quarterly.dayOfMonth, equals(15));
        expect(quarterly, equals(trusted));
        expect(quarterly.hashCode, equals(trusted.hashCode));
        expect(quarterly.toString(), equals('EveryNMonths(intervalMonths: 3, dayOfMonth: 15)'));
      });

      test('calculates monthly equivalent as amount / intervalMonths with halfUp', () {
        final biMonthly = EveryNMonths(intervalMonths: 2, dayOfMonth: 1);
        expect(
          biMonthly.toMonthlyEquivalent(const Money.fromCents(10000)),
          equals(const Money.fromCents(5000)),
        );

        final quarterly = EveryNMonths(intervalMonths: 3, dayOfMonth: 1);
        // 10000 / 3 = 3333.33 -> 3333 cents
        expect(
          quarterly.toMonthlyEquivalent(const Money.fromCents(10000)),
          equals(const Money.fromCents(3333)),
        );
      });

      test('calculates nextDueDate tracking anchor cycles accurately', () {
        final quarterly = EveryNMonths(intervalMonths: 3, dayOfMonth: 15);
        final anchor = DateTime.utc(2026, 1, 15);

        // Before first cycle
        expect(
          quarterly.nextDueDate(from: DateTime.utc(2026, 1, 10), anchorDate: anchor),
          equals(DateTime.utc(2026, 1, 15)),
        );

        // On first cycle
        expect(
          quarterly.nextDueDate(
            from: DateTime.utc(2026, 1, 15),
            anchorDate: anchor,
            includeToday: true,
          ),
          equals(DateTime.utc(2026, 1, 15)),
        );
        expect(
          quarterly.nextDueDate(from: DateTime.utc(2026, 1, 15), anchorDate: anchor),
          equals(DateTime.utc(2026, 4, 15)),
        );

        // Between cycles (e.g. March)
        expect(
          quarterly.nextDueDate(from: DateTime.utc(2026, 3, 20), anchorDate: anchor),
          equals(DateTime.utc(2026, 4, 15)),
        );

        // Advance over multiple years
        expect(
          quarterly.nextDueDate(from: DateTime.utc(2027, 2), anchorDate: anchor),
          equals(DateTime.utc(2027, 4, 15)),
        );
      });

      test('handles future anchor date correctly', () {
        final semiAnnual = EveryNMonths(intervalMonths: 6, dayOfMonth: 10);
        final futureAnchor = DateTime.utc(2026, 6, 10);

        expect(
          semiAnnual.nextDueDate(from: DateTime.utc(2026), anchorDate: futureAnchor),
          equals(DateTime.utc(2026, 6, 10)),
        );
      });

      test('handles future anchor date where dayOfMonth is before anchor day', () {
        final quarterly = EveryNMonths(intervalMonths: 3, dayOfMonth: 10);
        final futureAnchor = DateTime.utc(2026, 9, 20);

        expect(
          quarterly.nextDueDate(from: DateTime.utc(2026), anchorDate: futureAnchor),
          equals(DateTime.utc(2026, 12, 10)),
        );
      });

      test('preserves local DateTime representation and matches candidate cycle on today', () {
        final semiAnnual = EveryNMonths(intervalMonths: 6, dayOfMonth: 15);
        final localAnchor = DateTime(2026, 1, 15);
        final localFrom = DateTime(2026, 7, 15);

        final sameDay = semiAnnual.nextDueDate(
          from: localFrom,
          anchorDate: localAnchor,
          includeToday: true,
        );
        expect(sameDay, equals(DateTime(2026, 7, 15)));
        expect(sameDay.isUtc, isFalse);

        final nextCycle = semiAnnual.nextDueDate(from: localFrom, anchorDate: localAnchor);
        expect(nextCycle, equals(DateTime(2027, 1, 15)));
        expect(nextCycle.isUtc, isFalse);
      });
    });

    group('Yearly', () {
      test('throws ArgumentError on invalid month or day', () {
        expect(() => Yearly(month: 0, dayOfMonth: 15), throwsArgumentError);
        expect(() => Yearly(month: 13, dayOfMonth: 15), throwsArgumentError);
        expect(() => Yearly(month: 5, dayOfMonth: 0), throwsArgumentError);
        expect(() => Yearly(month: 5, dayOfMonth: 32), throwsArgumentError);
      });

      test('creates valid Yearly and supports trusted const constructor', () {
        final yearly = Yearly(month: 6, dayOfMonth: 20);
        const trusted = Yearly.fromTrusted(month: 6, dayOfMonth: 20);

        expect(yearly.month, equals(6));
        expect(yearly.dayOfMonth, equals(20));
        expect(yearly, equals(trusted));
        expect(yearly.hashCode, equals(trusted.hashCode));
        expect(yearly.toString(), equals('Yearly(month: 6, dayOfMonth: 20)'));
      });

      test('calculates monthly equivalent as amount / 12 with halfUp', () {
        final yearly = Yearly(month: 1, dayOfMonth: 1);

        // 120.00 EUR (12000 cents) / 12 = 1000 cents (10.00 EUR)
        expect(
          yearly.toMonthlyEquivalent(const Money.fromCents(12000)),
          equals(const Money.fromCents(1000)),
        );

        // 100.00 EUR (10000 cents) / 12 = 833.33 -> 833 cents
        expect(
          yearly.toMonthlyEquivalent(const Money.fromCents(10000)),
          equals(const Money.fromCents(833)),
        );
      });

      test('calculates nextDueDate in current year or next year', () {
        final yearly = Yearly(month: 7, dayOfMonth: 10);

        // Before date in current year
        expect(yearly.nextDueDate(from: DateTime.utc(2026, 3)), equals(DateTime.utc(2026, 7, 10)));

        // On date
        final onDay = DateTime.utc(2026, 7, 10);
        expect(
          yearly.nextDueDate(from: onDay, includeToday: true),
          equals(DateTime.utc(2026, 7, 10)),
        );
        expect(yearly.nextDueDate(from: onDay), equals(DateTime.utc(2027, 7, 10)));

        // After date in current year
        expect(yearly.nextDueDate(from: DateTime.utc(2026, 8)), equals(DateTime.utc(2027, 7, 10)));
      });

      test('preserves local DateTime representation in current and next year', () {
        final yearly = Yearly(month: 5, dayOfMonth: 20);
        final localBefore = DateTime(2026, 3);
        final dueThisYear = yearly.nextDueDate(from: localBefore);
        expect(dueThisYear, equals(DateTime(2026, 5, 20)));
        expect(dueThisYear.isUtc, isFalse);

        final localAfter = DateTime(2026, 6);
        final dueNextYear = yearly.nextDueDate(from: localAfter);
        expect(dueNextYear, equals(DateTime(2027, 5, 20)));
        expect(dueNextYear.isUtc, isFalse);
      });

      test('handles February 29 across leap and common years', () {
        final leapYearly = Yearly(month: 2, dayOfMonth: 29);

        // In leap year 2024 before Feb 29
        expect(leapYearly.nextDueDate(from: DateTime.utc(2024)), equals(DateTime.utc(2024, 2, 29)));

        // Next due date from leap day into common year 2025 clamps to Feb 28
        expect(
          leapYearly.nextDueDate(from: DateTime.utc(2024, 2, 29)),
          equals(DateTime.utc(2025, 2, 28)),
        );

        // From 2027 into next leap year 2028 restores Feb 29
        expect(
          leapYearly.nextDueDate(from: DateTime.utc(2027, 3)),
          equals(DateTime.utc(2028, 2, 29)),
        );
      });
    });

    group('toYearlyEquivalent', () {
      test('computes exact annual costs without intermediate monthly rounding drift', () {
        // Yearly 49.90 EUR stays exact 49.90 EUR (not 4.16 * 12 = 49.92 EUR)
        final yearly = Yearly(month: 1, dayOfMonth: 1);
        expect(yearly.toYearlyEquivalent(const Money.fromCents(4990)), const Money.fromCents(4990));

        // Weekly 10.00 EUR -> 520.00 EUR (not 43.33 * 12 = 519.96 EUR)
        final weekly = Weekly(DateTime.monday);
        expect(
          weekly.toYearlyEquivalent(const Money.fromCents(1000)),
          const Money.fromCents(52000),
        );

        // Monthly 9.99 EUR -> 119.88 EUR
        final monthly = Monthly(1);
        expect(
          monthly.toYearlyEquivalent(const Money.fromCents(999)),
          const Money.fromCents(11988),
        );

        // Quarterly 100.00 EUR -> 400.00 EUR (not 33.33 * 12 = 399.96 EUR)
        final quarterly = EveryNMonths(intervalMonths: 3, dayOfMonth: 1);
        expect(
          quarterly.toYearlyEquivalent(const Money.fromCents(10000)),
          const Money.fromCents(40000),
        );

        // Bimonthly 49.99 EUR -> 299.94 EUR (not 25.00 * 12 = 300.00 EUR)
        final bimonthly = EveryNMonths(intervalMonths: 2, dayOfMonth: 1);
        expect(
          bimonthly.toYearlyEquivalent(const Money.fromCents(4999)),
          const Money.fromCents(29994),
        );

        // Non-divisor interval (every 7 months, 100.00 EUR): 120000 / 7 = 17142.857 -> 17143 cents
        final sevenMonths = EveryNMonths(intervalMonths: 7, dayOfMonth: 1);
        expect(
          sevenMonths.toYearlyEquivalent(const Money.fromCents(10000)),
          const Money.fromCents(17143),
        );
      });
    });
  });
}
