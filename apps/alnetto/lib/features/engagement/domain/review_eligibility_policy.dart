import 'package:alnetto/features/engagement/domain/engagement_metrics.dart';
import 'package:alnetto/features/engagement/domain/review_milestone.dart';

/// Pure domain policy governing whether the user is currently eligible
/// for an automated Google Play In-App Review prompt.
///
/// Implements deterministic safeguards against invasive or repetitive prompts:
/// - Minimum usage: At least 2 days since app installation.
/// - Cooldown: At least 45 days between automated prompts.
/// - Lifetime cap: Maximum 3 automated prompts total.
/// - Permanent mute: Disabled if user explicitly tapped manual rate in Profile.
/// - Single-fire per milestone: Each milestone can only be prompted once.
abstract final class ReviewEligibilityPolicy {
  /// Minimum elapsed duration since [EngagementMetrics.firstOpenedAt] before prompting.
  static const Duration minInstallAge = Duration(days: 2);

  /// Minimum cooldown period between consecutive automated prompts.
  static const Duration minPromptCooldown = Duration(days: 45);

  /// Maximum lifetime automated prompts allowed per installation.
  static const int maxLifetimePrompts = 3;

  /// Evaluates whether [metrics] satisfy all eligibility criteria for [milestone] at [now].
  static bool isEligible({
    required EngagementMetrics metrics,
    required ReviewMilestone milestone,
    required DateTime now,
  }) {
    // 1. Permanent mute if user has manually rated / reviewed from Profile menu
    if (metrics.hasManuallyRated) {
      return false;
    }

    // 2. Lifetime prompt quota limit
    if (metrics.promptCount >= maxLifetimePrompts) {
      return false;
    }

    // 3. Milestone must not have already been processed
    if (metrics.completedMilestones.contains(milestone)) {
      return false;
    }

    // 4. Minimum usage threshold (at least 2 days)
    if (now.difference(metrics.firstOpenedAt) < minInstallAge) {
      return false;
    }

    // 5. Anti-pedantic cooldown between prompts (at least 45 days)
    if (metrics.lastPromptedAt != null &&
        now.difference(metrics.lastPromptedAt!) < minPromptCooldown) {
      return false;
    }

    return true;
  }
}
