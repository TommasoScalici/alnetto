import 'package:alnetto/features/engagement/domain/engagement_metrics.dart';
import 'package:alnetto/features/engagement/domain/review_eligibility_policy.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:alnetto/features/engagement/infrastructure/in_app_review_service.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Concrete implementation of [InAppReviewService] using Google Play Core via `in_app_review`
/// and local storage via [SharedPreferences].
class PlatformInAppReviewService implements InAppReviewService {
  /// Creates a [PlatformInAppReviewService].
  PlatformInAppReviewService({required this.inAppReview, required this.prefs, required this.clock});

  /// In-app review platform client.
  final InAppReview inAppReview;

  /// Persistent preferences.
  final SharedPreferences prefs;

  /// Clock instance.
  final Clock clock;

  /// Preference key for the first app open timestamp.
  static const String keyFirstOpenedAt = 'engagement_first_opened_at';

  /// Preference key for the last prompted timestamp.
  static const String keyLastPromptedAt = 'engagement_last_prompted_at';

  /// Preference key for the total prompt count.
  static const String keyPromptCount = 'engagement_prompt_count';

  /// Preference key for the permanent manual rating flag.
  static const String keyHasManuallyRated = 'engagement_has_manually_rated';

  /// Preference key for the list of completed milestone IDs.
  static const String keyCompletedMilestones = 'engagement_completed_milestones';

  @override
  Future<EngagementMetrics> getMetrics() async {
    final now = clock.now();
    final firstOpenedStr = prefs.getString(keyFirstOpenedAt);
    final DateTime firstOpenedAt;
    if (firstOpenedStr != null) {
      firstOpenedAt = DateTime.tryParse(firstOpenedStr) ?? now;
    } else {
      firstOpenedAt = now;
      await prefs.setString(keyFirstOpenedAt, now.toIso8601String());
    }

    final lastPromptedStr = prefs.getString(keyLastPromptedAt);
    final lastPromptedAt = lastPromptedStr != null ? DateTime.tryParse(lastPromptedStr) : null;

    final promptCount = prefs.getInt(keyPromptCount) ?? 0;
    final hasManuallyRated = prefs.getBool(keyHasManuallyRated) ?? false;

    final completedList = prefs.getStringList(keyCompletedMilestones) ?? const <String>[];
    final completedMilestones = completedList
        .map(ReviewMilestone.fromId)
        .whereType<ReviewMilestone>()
        .toSet();

    return EngagementMetrics(
      firstOpenedAt: firstOpenedAt,
      lastPromptedAt: lastPromptedAt,
      promptCount: promptCount,
      hasManuallyRated: hasManuallyRated,
      completedMilestones: completedMilestones,
    );
  }

  Future<void> _saveMetrics(EngagementMetrics metrics) async {
    await prefs.setString(keyFirstOpenedAt, metrics.firstOpenedAt.toIso8601String());
    if (metrics.lastPromptedAt != null) {
      await prefs.setString(keyLastPromptedAt, metrics.lastPromptedAt!.toIso8601String());
    }
    await prefs.setInt(keyPromptCount, metrics.promptCount);
    await prefs.setBool(keyHasManuallyRated, metrics.hasManuallyRated);
    await prefs.setStringList(
      keyCompletedMilestones,
      metrics.completedMilestones.map((m) => m.id).toList(growable: false),
    );
  }

  @override
  Future<bool> requestReviewIfEligible({required ReviewMilestone milestone}) async {
    final metrics = await getMetrics();
    final now = clock.now();

    final isEligible = ReviewEligibilityPolicy.isEligible(
      metrics: metrics,
      milestone: milestone,
      now: now,
    );

    // Record milestone so it is never re-attempted
    final updatedMilestones = {...metrics.completedMilestones, milestone};

    if (!isEligible) {
      await _saveMetrics(metrics.copyWith(completedMilestones: updatedMilestones));
      return false;
    }

    try {
      final isAvailable = await inAppReview.isAvailable();
      if (!isAvailable) {
        await _saveMetrics(metrics.copyWith(completedMilestones: updatedMilestones));
        return false;
      }

      await inAppReview.requestReview();

      final updated = metrics.copyWith(
        completedMilestones: updatedMilestones,
        lastPromptedAt: now,
        promptCount: metrics.promptCount + 1,
      );
      await _saveMetrics(updated);
      return true;
    } on Exception {
      await _saveMetrics(metrics.copyWith(completedMilestones: updatedMilestones));
      return false;
    }
  }

  @override
  Future<void> openStoreListing() async {
    final metrics = await getMetrics();
    await _saveMetrics(metrics.copyWith(hasManuallyRated: true));
    try {
      await inAppReview.openStoreListing();
    } on Exception {
      // Gracefully ignore platform exceptions if store listing cannot be opened
    }
  }

  @override
  Future<void> trackMilestone(ReviewMilestone milestone) async {
    final metrics = await getMetrics();
    final updatedMilestones = {...metrics.completedMilestones, milestone};
    await _saveMetrics(metrics.copyWith(completedMilestones: updatedMilestones));
  }

  @override
  Future<bool> checkExpenseMilestone(int activeExpenseCount) {
    if (activeExpenseCount == 10) {
      return requestReviewIfEligible(milestone: ReviewMilestone.tenthExpenseSaved);
    }
    if (activeExpenseCount == 25) {
      return requestReviewIfEligible(milestone: ReviewMilestone.twentyFifthExpenseSaved);
    }
    return Future.value(false);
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
    return Future.value(false);
  }
}
