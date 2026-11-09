import 'package:alnetto/features/engagement/domain/review_milestone.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Immutable model representing the user's historical engagement metrics
/// relevant to in-app review prompting and anti-pedantic cooldown rules.
@immutable
class EngagementMetrics {
  /// Creates an [EngagementMetrics] snapshot.
  const EngagementMetrics({
    required this.firstOpenedAt,
    this.lastPromptedAt,
    this.promptCount = 0,
    this.hasManuallyRated = false,
    this.completedMilestones = const <ReviewMilestone>{},
  });

  /// Timestamp when the app was first launched / installed.
  final DateTime firstOpenedAt;

  /// Timestamp when the in-app review dialog was last prompted, or null if never.
  final DateTime? lastPromptedAt;

  /// Total number of automated in-app review prompts triggered across app lifetime.
  final int promptCount;

  /// Whether the user has explicitly tapped the manual "Rate App" option in the Profile menu.
  /// When true, all automated prompts are permanently muted.
  final bool hasManuallyRated;

  /// Milestones already achieved and processed.
  final Set<ReviewMilestone> completedMilestones;

  /// Creates a copy with the given fields replaced.
  EngagementMetrics copyWith({
    DateTime? firstOpenedAt,
    DateTime? lastPromptedAt,
    bool clearLastPromptedAt = false,
    int? promptCount,
    bool? hasManuallyRated,
    Set<ReviewMilestone>? completedMilestones,
  }) {
    return EngagementMetrics(
      firstOpenedAt: firstOpenedAt ?? this.firstOpenedAt,
      lastPromptedAt: clearLastPromptedAt ? null : (lastPromptedAt ?? this.lastPromptedAt),
      promptCount: promptCount ?? this.promptCount,
      hasManuallyRated: hasManuallyRated ?? this.hasManuallyRated,
      completedMilestones: completedMilestones ?? this.completedMilestones,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EngagementMetrics &&
        other.firstOpenedAt == firstOpenedAt &&
        other.lastPromptedAt == lastPromptedAt &&
        other.promptCount == promptCount &&
        other.hasManuallyRated == hasManuallyRated &&
        _setEquals(other.completedMilestones, completedMilestones);
  }

  static bool _setEquals<T>(Set<T> a, Set<T> b) {
    if (a.length != b.length) return false;
    return a.containsAll(b);
  }

  @override
  int get hashCode => Object.hash(
    firstOpenedAt,
    lastPromptedAt,
    promptCount,
    hasManuallyRated,
    Object.hashAll(completedMilestones),
  );
}
