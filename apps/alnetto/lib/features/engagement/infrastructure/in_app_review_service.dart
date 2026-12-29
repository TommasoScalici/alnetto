import 'package:alnetto/features/engagement/domain/engagement_metrics.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// Contract for managing user engagement milestones and Google Play In-App Review lifecycle.
abstract interface class InAppReviewService {
  /// Evaluates local eligibility and triggers an in-app review via Google Play Core if eligible.
  ///
  /// Returns `true` if the prompt was displayed, `false` otherwise.
  Future<bool> requestReviewIfEligible({required ReviewMilestone milestone});

  /// Opens the Play Store listing directly for explicit user feedback.
  ///
  /// Sets [EngagementMetrics.hasManuallyRated] to `true`, permanently muting future
  /// automated review prompts.
  Future<void> openStoreListing();

  /// Records that [milestone] was achieved without attempting to trigger a prompt.
  Future<void> trackMilestone(ReviewMilestone milestone);

  /// Evaluates expense count milestones (5th, 10th, and 25th expense saved).
  Future<bool> checkExpenseMilestone(int activeExpenseCount);

  /// Evaluates returning-user engagement on a populated non-deficit dashboard.
  Future<bool> checkDashboardEngagement({
    required SafeToSpendStatus? status,
    required Money totalExpenses,
    required int activeExpenseCount,
  });

  /// Evaluates the month-end Safe to Spend milestone.
  Future<bool> checkSafeToSpendMonthClose({
    required SafeToSpendStatus? status,
    required Money totalExpenses,
    required DateTime now,
  });

  /// Retrieves the current snapshot of [EngagementMetrics].
  Future<EngagementMetrics> getMetrics();
}
