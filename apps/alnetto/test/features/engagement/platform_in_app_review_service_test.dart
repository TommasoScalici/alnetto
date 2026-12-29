import 'dart:async';

import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/platform_in_app_review_service.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeInAppReview implements InAppReview {
  bool available = true;
  bool throwOnRequest = false;
  bool throwOnOpenStoreListing = false;
  Completer<void>? requestReviewCompleter;
  int requestReviewCount = 0;
  int openStoreListingCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async {
    if (throwOnRequest) {
      throw Exception('Play Core unavailable');
    }
    requestReviewCount++;
    if (requestReviewCompleter != null) {
      await requestReviewCompleter!.future;
    }
  }

  @override
  Future<void> openStoreListing({String? appStoreId, String? microsoftStoreId}) async {
    if (throwOnOpenStoreListing) {
      throw Exception('Play Store unavailable');
    }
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

      // Advance time by 3 days (past 2 days requirement)
      clock.advance(const Duration(days: 3));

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
      'requestReviewIfEligible does not prompt or burn milestone when install age < 2 days',
      () async {
        await service.getMetrics();
        // Only 1 day after install
        clock.advance(const Duration(days: 1));

        final prompted = await service.requestReviewIfEligible(
          milestone: ReviewMilestone.tenthExpenseSaved,
        );

        expect(prompted, isFalse);
        expect(fakeInAppReview.requestReviewCount, equals(0));

        final earlyMetrics = await service.getMetrics();
        expect(earlyMetrics.promptCount, equals(0));
        expect(
          earlyMetrics.completedMilestones,
          isNot(contains(ReviewMilestone.tenthExpenseSaved)),
        );

        // Advance past 2 days: the same milestone can now trigger and is recorded
        clock.advance(const Duration(days: 2));
        final retried = await service.requestReviewIfEligible(
          milestone: ReviewMilestone.tenthExpenseSaved,
        );
        expect(retried, isTrue);
        expect(fakeInAppReview.requestReviewCount, equals(1));
        final eligibleMetrics = await service.getMetrics();
        expect(eligibleMetrics.completedMilestones, contains(ReviewMilestone.tenthExpenseSaved));
      },
    );

    test('requestReviewIfEligible does not burn milestone when isAvailable is false or requestReview throws', () async {
      await service.getMetrics();
      clock.advance(const Duration(days: 10));
      fakeInAppReview.available = false;

      final prompted = await service.requestReviewIfEligible(
        milestone: ReviewMilestone.cleanBackupExported,
      );

      expect(prompted, isFalse);
      expect(fakeInAppReview.requestReviewCount, equals(0));

      final unavailableMetrics = await service.getMetrics();
      expect(unavailableMetrics.promptCount, equals(0));
      expect(
        unavailableMetrics.completedMilestones,
        isNot(contains(ReviewMilestone.cleanBackupExported)),
      );

      fakeInAppReview
        ..available = true
        ..throwOnRequest = true;
      final threw = await service.requestReviewIfEligible(
        milestone: ReviewMilestone.cleanBackupExported,
      );
      expect(threw, isFalse);
      final afterThrowMetrics = await service.getMetrics();
      expect(
        afterThrowMetrics.completedMilestones,
        isNot(contains(ReviewMilestone.cleanBackupExported)),
      );

      fakeInAppReview.throwOnRequest = false;
      final succeeded = await service.requestReviewIfEligible(
        milestone: ReviewMilestone.cleanBackupExported,
      );
      expect(succeeded, isTrue);
      final finalMetrics = await service.getMetrics();
      expect(finalMetrics.completedMilestones, contains(ReviewMilestone.cleanBackupExported));
    });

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

    test('openStoreListing does not set hasManuallyRated when platform throws', () async {
      fakeInAppReview.throwOnOpenStoreListing = true;

      await service.openStoreListing();

      expect(fakeInAppReview.openStoreListingCount, equals(0));
      final metrics = await service.getMetrics();
      expect(metrics.hasManuallyRated, isFalse);
    });

    test('concurrent requestReviewIfEligible calls invoke requestReview only once', () async {
      await service.getMetrics();
      clock.advance(const Duration(days: 8));

      final completer = Completer<void>();
      fakeInAppReview.requestReviewCompleter = completer;

      final firstFuture = service.requestReviewIfEligible(
        milestone: ReviewMilestone.tenthExpenseSaved,
      );
      final secondFuture = service.requestReviewIfEligible(
        milestone: ReviewMilestone.safeToSpendMonthClose,
      );

      expect(await secondFuture, isFalse);
      completer.complete();
      expect(await firstFuture, isTrue);

      expect(fakeInAppReview.requestReviewCount, equals(1));
      final metrics = await service.getMetrics();
      expect(metrics.promptCount, equals(1));
      expect(metrics.completedMilestones, equals({ReviewMilestone.tenthExpenseSaved}));
    });

    test('trackMilestone records milestone passively without prompt', () async {
      await service.trackMilestone(ReviewMilestone.safeToSpendMonthClose);

      final metrics = await service.getMetrics();
      expect(metrics.completedMilestones, contains(ReviewMilestone.safeToSpendMonthClose));
      expect(fakeInAppReview.requestReviewCount, equals(0));
    });

    test(
      'checkExpenseMilestone evaluates >= 5, >= 10 and >= 25 thresholds without double prompting',
      () async {
        await service.getMetrics();
        clock.advance(const Duration(days: 3));

        expect(await service.checkExpenseMilestone(4), isFalse);
        expect(fakeInAppReview.requestReviewCount, equals(0));

        // Bulk jump to 30 expenses: prompts fifth first without burning tenth/twentyFifth
        expect(await service.checkExpenseMilestone(30), isTrue);
        expect(fakeInAppReview.requestReviewCount, equals(1));
        var metrics = await service.getMetrics();
        expect(metrics.completedMilestones, contains(ReviewMilestone.fifthExpenseSaved));
        expect(metrics.completedMilestones, isNot(contains(ReviewMilestone.tenthExpenseSaved)));

        // Re-checking at 30 during 45-day cooldown does not burn tenth/twentyFifth
        expect(await service.checkExpenseMilestone(30), isFalse);

        clock.advance(const Duration(days: 46));
        expect(await service.checkExpenseMilestone(30), isTrue);
        expect(fakeInAppReview.requestReviewCount, equals(2));
        metrics = await service.getMetrics();
        expect(metrics.completedMilestones, contains(ReviewMilestone.tenthExpenseSaved));

        clock.advance(const Duration(days: 46));
        expect(await service.checkExpenseMilestone(30), isTrue);
        expect(fakeInAppReview.requestReviewCount, equals(3));
        metrics = await service.getMetrics();
        expect(metrics.completedMilestones, contains(ReviewMilestone.twentyFifthExpenseSaved));
      },
    );

    test('checkDashboardEngagement requires >= 3 expenses and non-deficit status', () async {
      await service.getMetrics();
      clock.advance(const Duration(days: 3));

      final constrained = SafeToSpendStatus.calculate(
        effectiveIncome: const Money.fromCents(200000),
        totalExpenses: const Money.fromCents(180000),
      );
      final deficit = SafeToSpendStatus.calculate(
        effectiveIncome: const Money.fromCents(100000),
        totalExpenses: const Money.fromCents(120000),
      );

      expect(
        await service.checkDashboardEngagement(
          status: constrained,
          totalExpenses: const Money.fromCents(180000),
          activeExpenseCount: 2,
        ),
        isFalse,
      );
      expect(
        await service.checkDashboardEngagement(
          status: deficit,
          totalExpenses: const Money.fromCents(120000),
          activeExpenseCount: 4,
        ),
        isFalse,
      );
      expect(
        await service.checkDashboardEngagement(
          status: constrained,
          totalExpenses: const Money.fromCents(180000),
          activeExpenseCount: 3,
        ),
        isTrue,
      );
      expect(fakeInAppReview.requestReviewCount, equals(1));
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

    test(
      'ensureFirstOpenedRecorded sets key once at startup and preserves original timestamp',
      () async {
        final freshPrefs = await SharedPreferences.getInstance();
        await freshPrefs.remove(PlatformInAppReviewService.keyFirstOpenedAt);
        final launchTime = DateTime.utc(2026, 12, 1, 8);
        final launchClock = FakeClock(launchTime);

        await PlatformInAppReviewService.ensureFirstOpenedRecorded(freshPrefs, clock: launchClock);
        expect(
          freshPrefs.getString(PlatformInAppReviewService.keyFirstOpenedAt),
          equals(launchTime.toIso8601String()),
        );

        launchClock.advance(const Duration(days: 5));
        await PlatformInAppReviewService.ensureFirstOpenedRecorded(freshPrefs, clock: launchClock);
        expect(
          freshPrefs.getString(PlatformInAppReviewService.keyFirstOpenedAt),
          equals(launchTime.toIso8601String()),
        );
      },
    );
  });
}
