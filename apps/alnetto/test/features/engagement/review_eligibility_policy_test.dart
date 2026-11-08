import 'package:alnetto/features/engagement/domain/engagement_metrics.dart';
import 'package:alnetto/features/engagement/domain/review_eligibility_policy.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReviewEligibilityPolicy', () {
    final tInstallTime = DateTime(2026);
    final tNowEligible = DateTime(2026, 1, 9); // 8 days after install

    test('is eligible when install age >= 7 days, never prompted, milestone uncompleted', () {
      final metrics = EngagementMetrics(firstOpenedAt: tInstallTime);

      final result = ReviewEligibilityPolicy.isEligible(
        metrics: metrics,
        milestone: ReviewMilestone.tenthExpenseSaved,
        now: tNowEligible,
      );

      expect(result, isTrue);
    });

    test('is not eligible when user has already manually rated in Profile', () {
      final metrics = EngagementMetrics(firstOpenedAt: tInstallTime, hasManuallyRated: true);

      final result = ReviewEligibilityPolicy.isEligible(
        metrics: metrics,
        milestone: ReviewMilestone.tenthExpenseSaved,
        now: tNowEligible,
      );

      expect(result, isFalse);
    });

    test('is not eligible when prompt count has reached max lifetime cap (3)', () {
      final metrics = EngagementMetrics(
        firstOpenedAt: tInstallTime,
        promptCount: 3,
        lastPromptedAt: DateTime(2026),
      );

      final result = ReviewEligibilityPolicy.isEligible(
        metrics: metrics,
        milestone: ReviewMilestone.tenthExpenseSaved,
        now: DateTime(2026, 6), // Months later
      );

      expect(result, isFalse);
    });

    test('is not eligible when milestone was already achieved/completed', () {
      final metrics = EngagementMetrics(
        firstOpenedAt: tInstallTime,
        completedMilestones: const {ReviewMilestone.tenthExpenseSaved},
      );

      final result = ReviewEligibilityPolicy.isEligible(
        metrics: metrics,
        milestone: ReviewMilestone.tenthExpenseSaved,
        now: tNowEligible,
      );

      expect(result, isFalse);
    });

    test('is not eligible when app was installed less than 7 days ago', () {
      final metrics = EngagementMetrics(firstOpenedAt: tInstallTime);

      final result = ReviewEligibilityPolicy.isEligible(
        metrics: metrics,
        milestone: ReviewMilestone.tenthExpenseSaved,
        now: DateTime(2026, 1, 6), // 5 days after install
      );

      expect(result, isFalse);
    });

    test('is not eligible when within 60 days cooldown from last prompt', () {
      final metrics = EngagementMetrics(
        firstOpenedAt: tInstallTime,
        promptCount: 1,
        lastPromptedAt: DateTime(2026, 1, 10),
      );

      final result = ReviewEligibilityPolicy.isEligible(
        metrics: metrics,
        milestone: ReviewMilestone.twentyFifthExpenseSaved,
        now: DateTime(2026, 2), // 22 days later (< 60 days)
      );

      expect(result, isFalse);
    });

    test('is eligible after 60 days cooldown with remaining prompt quota', () {
      final metrics = EngagementMetrics(
        firstOpenedAt: tInstallTime,
        promptCount: 1,
        lastPromptedAt: DateTime(2026, 1, 10),
      );

      final result = ReviewEligibilityPolicy.isEligible(
        metrics: metrics,
        milestone: ReviewMilestone.twentyFifthExpenseSaved,
        now: DateTime(2026, 3, 15), // 64 days later (>= 60 days)
      );

      expect(result, isTrue);
    });

    test('evaluates all 4 canonical milestones correctly', () {
      final metrics = EngagementMetrics(firstOpenedAt: tInstallTime);

      for (final milestone in ReviewMilestone.values) {
        final result = ReviewEligibilityPolicy.isEligible(
          metrics: metrics,
          milestone: milestone,
          now: tNowEligible,
        );
        expect(result, isTrue);
      }
    });
  });

  group('ReviewMilestone', () {
    test('roundtrips all values via id and fromId', () {
      for (final milestone in ReviewMilestone.values) {
        expect(ReviewMilestone.fromId(milestone.id), equals(milestone));
      }
      expect(ReviewMilestone.fromId('unknown_id'), isNull);
    });
  });

  group('EngagementMetrics', () {
    test('supports value equality and copyWith', () {
      final m1 = EngagementMetrics(
        firstOpenedAt: DateTime(2026),
        promptCount: 1,
        completedMilestones: const {ReviewMilestone.tenthExpenseSaved},
      );
      final m2 = m1.copyWith();
      expect(m1, equals(m2));
      expect(m1.hashCode, equals(m2.hashCode));

      final m3 = m1.copyWith(promptCount: 2, hasManuallyRated: true, clearLastPromptedAt: true);
      expect(m3.promptCount, equals(2));
      expect(m3.hasManuallyRated, isTrue);
      expect(m3.lastPromptedAt, isNull);
      expect(m1 == m3, isFalse);
    });
  });
}
