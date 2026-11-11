import 'package:alnetto_design_system/src/theme/app_semantic_colors.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Bundles the multimodal visual tokens (colors and icon) for a [SafeToSpendStatus].
@immutable
final class SafeToSpendVisual {
  /// Creates a [SafeToSpendVisual] instance.
  const SafeToSpendVisual({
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

  /// Multimodal icon symbolizing the financial sustainability state.
  final IconData icon;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SafeToSpendVisual &&
          runtimeType == other.runtimeType &&
          foreground == other.foreground &&
          container == other.container &&
          onContainer == other.onContainer &&
          icon == other.icon;

  @override
  int get hashCode => Object.hash(foreground, container, onContainer, icon);

  @override
  String toString() =>
      'SafeToSpendVisual(foreground: $foreground, container: $container, icon: $icon)';
}

/// Extension on [AppSemanticColors] providing safe to spend status mapping.
extension SafeToSpendSemanticColorsX on AppSemanticColors {
  /// Resolves the multimodal [SafeToSpendVisual] for the given [status].
  SafeToSpendVisual resolveSafeToSpendStatus(SafeToSpendStatus status) {
    return switch (status) {
      ComfortableMargin() => SafeToSpendVisual(
        foreground: budgetSafe,
        container: budgetSafeContainer,
        onContainer: onBudgetSafeContainer,
        icon: Icons.check_circle_rounded,
      ),
      ConstrainedMargin() => SafeToSpendVisual(
        foreground: budgetWarning,
        container: budgetWarningContainer,
        onContainer: onBudgetWarningContainer,
        icon: Icons.warning_amber_rounded,
      ),
      Deficit() => SafeToSpendVisual(
        foreground: budgetOver,
        container: budgetOverContainer,
        onContainer: onBudgetOverContainer,
        icon: Icons.error_rounded,
      ),
    };
  }
}
