import 'dart:math';

import 'package:alnetto/features/analytics/application/analytics_state.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:material_ui/material_ui.dart';

/// CustomPainter rendering an interactive Material 3 donut ring for category shares.
class AnalyticsDonutPainter extends CustomPainter {
  /// Creates an [AnalyticsDonutPainter].
  const AnalyticsDonutPainter({
    required this.shares,
    required this.selectedCategoryId,
    required this.brightness,
    required this.semanticColors,
    required this.colorScheme,
    this.strokeWidth = 18.0,
    this.selectedStrokeWidth = 24.0,
  });

  /// Category financial shares to draw.
  final List<CategoryShare> shares;

  /// Currently selected category ID for highlighting.
  final CategoryId? selectedCategoryId;

  /// Theme brightness.
  final Brightness brightness;

  /// Semantic colors for category resolution.
  final AppSemanticColors semanticColors;

  /// Material color scheme for background tracks.
  final ColorScheme colorScheme;

  /// Standard stroke thickness for unselected slices.
  final double strokeWidth;

  /// Enhanced stroke thickness for the selected slice.
  final double selectedStrokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = (min(size.width, size.height) / 2) - 14;

    if (shares.isEmpty) {
      final emptyPaint = Paint()
        ..color = colorScheme.surfaceContainerHighest
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawCircle(center, baseRadius, emptyPaint);
      return;
    }

    final totalWeight = shares.fold<int>(0, (sum, s) => sum + s.monthlyAmount.minorUnits);
    if (totalWeight <= 0) return;

    final hasSelection = selectedCategoryId != null;
    final gap = shares.length > 1 ? 0.04 : 0.0;
    final totalAvailableAngle = 2 * pi - (shares.length * gap);

    var currentAngle = -pi / 2;

    for (final share in shares) {
      final sweepAngle = (share.monthlyAmount.minorUnits / totalWeight) * totalAvailableAngle;
      final isSelected = share.category.id == selectedCategoryId;
      final visual =
          AppBrandColors.resolveForIcon(share.category.iconKey, brightness: brightness) ??
          AppCategoryColors.fromSemanticColors(
            semanticColors,
            share.category.colorKey,
            brightness: brightness,
          );

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = isSelected ? selectedStrokeWidth : strokeWidth;

      if (hasSelection && !isSelected) {
        paint.color = visual.foreground.withValues(alpha: AppOpacity.subtleBorder);
      } else {
        paint.color = visual.foreground;
      }

      final sliceRadius = isSelected ? baseRadius + 3 : baseRadius;
      final rect = Rect.fromCircle(center: center, radius: sliceRadius);

      canvas.drawArc(rect, currentAngle, sweepAngle, false, paint);
      currentAngle += sweepAngle + gap;
    }
  }

  /// Polar hit-testing helper resolving local touch coordinates to a [CategoryId].
  static CategoryId? resolveCategoryAt({
    required Offset localPosition,
    required Size size,
    required List<CategoryShare> shares,
    double strokeWidth = 18.0,
  }) {
    if (shares.isEmpty) return null;

    final center = Offset(size.width / 2, size.height / 2);
    final dx = localPosition.dx - center.dx;
    final dy = localPosition.dy - center.dy;
    final distance = sqrt(dx * dx + dy * dy);

    final baseRadius = (min(size.width, size.height) / 2) - 14;
    final innerBound = baseRadius - strokeWidth - 12;
    final outerBound = baseRadius + strokeWidth + 12;

    if (distance < innerBound || distance > outerBound) {
      return null;
    }

    final totalWeight = shares.fold<int>(0, (sum, s) => sum + s.monthlyAmount.minorUnits);
    if (totalWeight <= 0) return null;

    final gap = shares.length > 1 ? 0.04 : 0.0;
    final totalAvailableAngle = 2 * pi - (shares.length * gap);

    // Normalize touch angle relative to top (-pi / 2)
    final touchAngle = atan2(dy, dx);
    var normalizedTouch = (touchAngle + pi / 2) % (2 * pi);
    if (normalizedTouch < 0) normalizedTouch += 2 * pi;

    var startAngle = 0.0;
    for (final share in shares) {
      final sweepAngle = (share.monthlyAmount.minorUnits / totalWeight) * totalAvailableAngle;
      final endAngle = startAngle + sweepAngle;

      if (normalizedTouch >= startAngle && normalizedTouch <= endAngle) {
        return share.category.id;
      }

      startAngle = endAngle + gap;
    }

    return null;
  }

  @override
  bool shouldRepaint(covariant AnalyticsDonutPainter oldDelegate) {
    return shares != oldDelegate.shares ||
        selectedCategoryId != oldDelegate.selectedCategoryId ||
        brightness != oldDelegate.brightness ||
        colorScheme != oldDelegate.colorScheme ||
        semanticColors != oldDelegate.semanticColors;
  }
}
