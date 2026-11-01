import 'package:alnetto_design_system/src/theme/app_semantic_colors.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter/material.dart';

/// Bundles the multimodal visual tokens (colors and icon) for a [BudgetStatus].
@immutable
final class BudgetStatusVisual {
  /// Creates a [BudgetStatusVisual] instance.
  const new({
    required this.foreground,
    required this.container,
    required this.onContainer,
    required this.icon,
  });

  /// The high-contrast status color (e.g. for icons and progress bars).
  final Color foreground;

  /// The tonal background fill color for badges and containers.
  final Color container;

  /// High-contrast text/icon tone on top of [container].
  final Color onContainer;

  /// Multimodal icon symbolizing the budget state.
  final IconData icon;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetStatusVisual &&
          runtimeType == other.runtimeType &&
          foreground == other.foreground &&
          container == other.container &&
          onContainer == other.onContainer &&
          icon == other.icon;

  @override
  int get hashCode => Object.hash(foreground, container, onContainer, icon);

  @override
  String toString() =>
      'BudgetStatusVisual(foreground: $foreground, container: $container, icon: $icon)';
}

/// Extension on [AppSemanticColors] providing exhaustive budget status mapping.
extension BudgetStatusSemanticColorsX on AppSemanticColors {
  /// Resolves the multimodal [BudgetStatusVisual] for the given [status].
  BudgetStatusVisual resolveBudgetStatus(BudgetStatus status) {
    return switch (status) {
      UnderBudget() => BudgetStatusVisual(
        foreground: budgetSafe,
        container: budgetSafeContainer,
        onContainer: onBudgetSafeContainer,
        icon: Icons.check_circle_rounded,
      ),
      NearLimit() => BudgetStatusVisual(
        foreground: budgetWarning,
        container: budgetWarningContainer,
        onContainer: onBudgetWarningContainer,
        icon: Icons.warning_amber_rounded,
      ),
      OverBudget() => BudgetStatusVisual(
        foreground: budgetOver,
        container: budgetOverContainer,
        onContainer: onBudgetOverContainer,
        icon: Icons.error_rounded,
      ),
    };
  }

  /// Resolves the multimodal [BudgetStatusVisual] for the given [status].
  BudgetStatusVisual resolveSafeToSpendStatus(SafeToSpendStatus status) {
    return switch (status) {
      ComfortableMargin() => BudgetStatusVisual(
        foreground: budgetSafe,
        container: budgetSafeContainer,
        onContainer: onBudgetSafeContainer,
        icon: Icons.check_circle_rounded,
      ),
      ConstrainedMargin() => BudgetStatusVisual(
        foreground: budgetWarning,
        container: budgetWarningContainer,
        onContainer: onBudgetWarningContainer,
        icon: Icons.warning_amber_rounded,
      ),
      Deficit() => BudgetStatusVisual(
        foreground: budgetOver,
        container: budgetOverContainer,
        onContainer: onBudgetOverContainer,
        icon: Icons.error_rounded,
      ),
    };
  }
}
