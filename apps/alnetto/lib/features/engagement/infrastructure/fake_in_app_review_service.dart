import 'package:alnetto/features/engagement/domain/engagement_metrics.dart';
import 'package:alnetto/features/engagement/domain/review_eligibility_policy.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/in_app_review_service.dart';
import 'package:alnetto_domain/alnetto_domain.dart';

/// In-memory fake implementation of [InAppReviewService] for deterministic unit
/// and widget testing without native Google Play Core dependencies.
class FakeInAppReviewService implements InAppReviewService {
  /// Creates a [FakeInAppReviewService].
  FakeInAppReviewService({
    EngagementMetrics? initialMetrics,
    this.isAvailable = true,
    Clock clock = const SystemClock(),
  }) : metrics = initialMetrics ?? EngagementMetrics(firstOpenedAt: clock.now()),
       _clock = clock;

  /// Current in-memory metrics snapshot.
  EngagementMetrics metrics;

  /// Whether the review prompt is considered available by the platform.
  bool isAvailable;

  final Clock _clock;

  bool _isRequestInFlight = false;

  /// Number of times [openStoreListing] was called.
  int openStoreListingCallCount = 0;

  /// Milestones requested for review prompting in chronological order.
  final List<ReviewMilestone> requestedMilestones = [];

  /// Milestones tracked passively without prompting.
  final List<ReviewMilestone> trackedMilestones = [];

  @override
  Future<EngagementMetrics> getMetrics() async => metrics;

  @override
  Future<bool> requestReviewIfEligible({required ReviewMilestone milestone}) async {
    if (_isRequestInFlight) {
      return false;
    }
    _isRequestInFlight = true;
    try {
      requestedMilestones.add(milestone);
      final now = _clock.now();
      final eligible = ReviewEligibilityPolicy.isEligible(
        metrics: metrics,
        milestone: milestone,
        now: now,
      );

      if (!eligible || !isAvailable) {
        return false;
      }

      metrics = metrics.copyWith(
        completedMilestones: {...metrics.completedMilestones, milestone},
        lastPromptedAt: now,
        promptCount: metrics.promptCount + 1,
      );
      return true;
    } finally {
      _isRequestInFlight = false;
    }
  }

  @override
  Future<void> openStoreListing() async {
    openStoreListingCallCount++;
    metrics = metrics.copyWith(hasManuallyRated: true);
  }

  @override
  Future<void> trackMilestone(ReviewMilestone milestone) async {
    trackedMilestones.add(milestone);
    metrics = metrics.copyWith(completedMilestones: {...metrics.completedMilestones, milestone});
  }

  @override
  Future<bool> checkExpenseMilestone(int activeExpenseCount) async {
    if (activeExpenseCount >= 5) {
      final promptedFifth = await requestReviewIfEligible(
        milestone: ReviewMilestone.fifthExpenseSaved,
      );
      if (promptedFifth) return true;
    }
    if (activeExpenseCount >= 10) {
      final promptedTenth = await requestReviewIfEligible(
        milestone: ReviewMilestone.tenthExpenseSaved,
      );
      if (promptedTenth) return true;
    }
    if (activeExpenseCount >= 25) {
      return await requestReviewIfEligible(milestone: ReviewMilestone.twentyFifthExpenseSaved);
    }
    return false;
  }

  @override
  Future<bool> checkDashboardEngagement({
    required SafeToSpendStatus? status,
    required Money totalExpenses,
    required int activeExpenseCount,
  }) {
    final isHealthyStatus = status is ComfortableMargin || status is ConstrainedMargin;
    if (activeExpenseCount >= 3 && totalExpenses.minorUnits > 0 && isHealthyStatus) {
      return requestReviewIfEligible(milestone: ReviewMilestone.dashboardValueExperienced);
    }
    return Future.syncValue(false);
  }

  @override
  Future<bool> checkSafeToSpendMonthClose({
    required SafeToSpendStatus? status,
    required Money totalExpenses,
    required DateTime now,
  }) {
    if (now.day >= 25 && status is ComfortableMargin && totalExpenses.minorUnits > 0) {
      return requestReviewIfEligible(milestone: ReviewMilestone.safeToSpendMonthClose);
    }
    return Future.syncValue(false);
  }
}
