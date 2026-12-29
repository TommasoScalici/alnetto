import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/fake_in_app_review_service.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FakeInAppReviewService', () {
    late FakeClock clock;
    late FakeInAppReviewService service;

    setUp(() {
      clock = FakeClock(DateTime(2026));
      service = FakeInAppReviewService(clock: clock);
    });

    test('openStoreListing updates count and sets hasManuallyRated = true', () async {
      expect(service.openStoreListingCallCount, equals(0));
      expect(service.metrics.hasManuallyRated, isFalse);

      await service.openStoreListing();

      expect(service.openStoreListingCallCount, equals(1));
      expect(service.metrics.hasManuallyRated, isTrue);
    });

    test('trackMilestone records milestone in metrics and tracked list', () async {
      await service.trackMilestone(ReviewMilestone.tenthExpenseSaved);

      expect(service.trackedMilestones, contains(ReviewMilestone.tenthExpenseSaved));
      expect(service.metrics.completedMilestones, contains(ReviewMilestone.tenthExpenseSaved));
    });

    test(
      'requestReviewIfEligible respects availability and eligibility without burning milestones',
      () async {
        // Ineligible initially (< 2 days)
        clock.advance(const Duration(days: 1));
        final res1 = await service.requestReviewIfEligible(
          milestone: ReviewMilestone.tenthExpenseSaved,
        );
        expect(res1, isFalse);
        expect(service.metrics.promptCount, equals(0));
        expect(
          service.metrics.completedMilestones,
          isNot(contains(ReviewMilestone.tenthExpenseSaved)),
        );

        // Eligible after 3 days total: same milestone can still be prompted
        clock.advance(const Duration(days: 2));
        final res2 = await service.requestReviewIfEligible(
          milestone: ReviewMilestone.tenthExpenseSaved,
        );
        expect(res2, isTrue);
        expect(service.metrics.promptCount, equals(1));
        expect(service.metrics.completedMilestones, contains(ReviewMilestone.tenthExpenseSaved));
      },
    );

    test('checkExpenseMilestone triggers >= 5, >= 10, and >= 25 thresholds', () async {
      clock.advance(const Duration(days: 3));
      expect(await service.checkExpenseMilestone(4), isFalse);
      expect(await service.checkExpenseMilestone(6), isTrue);
      clock.advance(const Duration(days: 46));
      expect(await service.checkExpenseMilestone(12), isTrue);
      expect(await service.checkExpenseMilestone(15), isFalse);
      clock.advance(const Duration(days: 46));
      expect(await service.checkExpenseMilestone(30), isTrue);
    });

    test('checkDashboardEngagement prompts when >= 3 expenses and non-deficit', () async {
      clock.advance(const Duration(days: 3));
      final status = SafeToSpendStatus.calculate(
        effectiveIncome: const Money.fromCents(200000),
        totalExpenses: const Money.fromCents(100000),
      );
      expect(
        await service.checkDashboardEngagement(
          status: status,
          totalExpenses: const Money.fromCents(100000),
          activeExpenseCount: 3,
        ),
        isTrue,
      );
    });

    test('checkSafeToSpendMonthClose evaluates end of month margin', () async {
      clock.advance(const Duration(days: 26));
      final status = SafeToSpendStatus.calculate(
        effectiveIncome: const Money.fromCents(200000),
        totalExpenses: const Money.fromCents(100000),
      );
      final res = await service.checkSafeToSpendMonthClose(
        status: status,
        totalExpenses: const Money.fromCents(100000),
        now: clock.now(),
      );
      expect(res, isTrue);
    });
  });
}
