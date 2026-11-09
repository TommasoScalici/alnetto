import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/platform_in_app_review_service.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeInAppReview implements InAppReview {
  bool available = true;
  int requestReviewCount = 0;
  int openStoreListingCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async {
    requestReviewCount++;
  }

  @override
  Future<void> openStoreListing({String? appStoreId, String? microsoftStoreId}) async {
    openStoreListingCount++;
  }
}

void main() {
  group('PlatformInAppReviewService', () {
    late _FakeInAppReview fakeInAppReview;
    late SharedPreferences prefs;
    late FakeClock clock;
    late PlatformInAppReviewService service;

    final initialTime = DateTime(2026, 1, 1, 10);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      clock = FakeClock(initialTime);
      fakeInAppReview = _FakeInAppReview();

      service = PlatformInAppReviewService(
        inAppReview: fakeInAppReview,
        prefs: prefs,
        clock: clock,
      );
    });

    test('initializes firstOpenedAt on first getMetrics call', () async {
      final metrics = await service.getMetrics();

      expect(metrics.firstOpenedAt, equals(initialTime));
      expect(metrics.promptCount, equals(0));
      expect(metrics.hasManuallyRated, isFalse);
      expect(metrics.completedMilestones, isEmpty);
      expect(prefs.getString(PlatformInAppReviewService.keyFirstOpenedAt), isNotNull);
    });

    test('requestReviewIfEligible prompts when eligible and available', () async {
      // Initialize first open
      await service.getMetrics();

      // Advance time by 8 days (past 7 days requirement)
      clock.advance(const Duration(days: 8));

      final prompted = await service.requestReviewIfEligible(
        milestone: ReviewMilestone.tenthExpenseSaved,
      );

      expect(prompted, isTrue);
      expect(fakeInAppReview.requestReviewCount, equals(1));

      final updatedMetrics = await service.getMetrics();
      expect(updatedMetrics.promptCount, equals(1));
      expect(updatedMetrics.lastPromptedAt, equals(clock.now()));
      expect(updatedMetrics.completedMilestones, contains(ReviewMilestone.tenthExpenseSaved));
    });

    test(
      'requestReviewIfEligible does not prompt when ineligible (install age < 7 days)',
      () async {
        await service.getMetrics();
        // Only 3 days after install
        clock.advance(const Duration(days: 3));

        final prompted = await service.requestReviewIfEligible(
          milestone: ReviewMilestone.tenthExpenseSaved,
        );

        expect(prompted, isFalse);
        expect(fakeInAppReview.requestReviewCount, equals(0));

        final updatedMetrics = await service.getMetrics();
        expect(updatedMetrics.promptCount, equals(0));
        expect(updatedMetrics.completedMilestones, contains(ReviewMilestone.tenthExpenseSaved));
      },
    );

    test(
      'requestReviewIfEligible records milestone but skips prompt when isAvailable is false',
      () async {
        await service.getMetrics();
        clock.advance(const Duration(days: 10));
        fakeInAppReview.available = false;

        final prompted = await service.requestReviewIfEligible(
          milestone: ReviewMilestone.cleanBackupExported,
        );

        expect(prompted, isFalse);
        expect(fakeInAppReview.requestReviewCount, equals(0));

        final updatedMetrics = await service.getMetrics();
        expect(updatedMetrics.promptCount, equals(0));
        expect(updatedMetrics.completedMilestones, contains(ReviewMilestone.cleanBackupExported));
      },
    );

    test('openStoreListing flags hasManuallyRated = true and invokes inAppReview', () async {
      await service.openStoreListing();

      expect(fakeInAppReview.openStoreListingCount, equals(1));
      final metrics = await service.getMetrics();
      expect(metrics.hasManuallyRated, isTrue);

      // Now, even if all other criteria pass, future prompts are permanently muted
      clock.advance(const Duration(days: 30));
      final prompted = await service.requestReviewIfEligible(
        milestone: ReviewMilestone.twentyFifthExpenseSaved,
      );
      expect(prompted, isFalse);
      expect(fakeInAppReview.requestReviewCount, equals(0));
    });

    test('trackMilestone records milestone passively without prompt', () async {
      await service.trackMilestone(ReviewMilestone.safeToSpendMonthClose);

      final metrics = await service.getMetrics();
      expect(metrics.completedMilestones, contains(ReviewMilestone.safeToSpendMonthClose));
      expect(fakeInAppReview.requestReviewCount, equals(0));
    });

    test('checkExpenseMilestone evaluates 10th and 25th milestones', () async {
      await service.getMetrics();
      clock.advance(const Duration(days: 8));

      // 5th expense: no prompt
      final res5 = await service.checkExpenseMilestone(5);
      expect(res5, isFalse);
      expect(fakeInAppReview.requestReviewCount, equals(0));

      // 10th expense: prompts!
      final res10 = await service.checkExpenseMilestone(10);
      expect(res10, isTrue);
      expect(fakeInAppReview.requestReviewCount, equals(1));

      // Advance 61 days for 25th expense
      clock.advance(const Duration(days: 61));
      final res25 = await service.checkExpenseMilestone(25);
      expect(res25, isTrue);
      expect(fakeInAppReview.requestReviewCount, equals(2));
    });

    test('checkSafeToSpendMonthClose evaluates day 25+ and comfortable margin', () async {
      await service.getMetrics();
      clock.advance(const Duration(days: 8));

      final comfortable = SafeToSpendStatus.calculate(
        effectiveIncome: const Money.fromCents(200000),
        totalExpenses: const Money.fromCents(100000),
      );
      final deficit = SafeToSpendStatus.calculate(
        effectiveIncome: const Money.fromCents(100000),
        totalExpenses: const Money.fromCents(120000),
      );

      // Day 15: too early in month
      final earlyDate = DateTime(2026, 1, 15);
      final resEarly = await service.checkSafeToSpendMonthClose(
        status: comfortable,
        totalExpenses: const Money.fromCents(100000),
        now: earlyDate,
      );
      expect(resEarly, isFalse);

      // Day 26 with Deficit: no prompt
      final lateDate = DateTime(2026, 1, 26);
      final resDeficit = await service.checkSafeToSpendMonthClose(
        status: deficit,
        totalExpenses: const Money.fromCents(120000),
        now: lateDate,
      );
      expect(resDeficit, isFalse);

      // Day 26 with ComfortableMargin and expenses: prompts!
      final resSuccess = await service.checkSafeToSpendMonthClose(
        status: comfortable,
        totalExpenses: const Money.fromCents(100000),
        now: lateDate,
      );
      expect(resSuccess, isTrue);
      expect(fakeInAppReview.requestReviewCount, equals(1));
    });
  });
}
