import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppOpacity', () {
    test('hierarchy opacities are properly clamped between 0 and 1', () {
      expect(AppOpacity.disabled, equals(0.38));
      expect(AppOpacity.secondary, equals(0.60));
      expect(AppOpacity.medium, equals(0.74));
      expect(AppOpacity.high, equals(0.87));
      expect(AppOpacity.full, equals(1.0));

      expect(AppOpacity.disabled, lessThan(AppOpacity.secondary));
      expect(AppOpacity.secondary, lessThan(AppOpacity.medium));
      expect(AppOpacity.medium, lessThan(AppOpacity.high));
      expect(AppOpacity.high, lessThan(AppOpacity.full));
    });

    test('state layer opacities match Material 3 specifications', () {
      expect(AppOpacity.hover, equals(0.08));
      expect(AppOpacity.focus, equals(0.12));
      expect(AppOpacity.pressed, equals(0.12));
      expect(AppOpacity.dragged, equals(0.16));
    });

    test('semantic border, tint, and container opacities are properly configured', () {
      expect(AppOpacity.subtleBorder, equals(0.35));
      expect(AppOpacity.cardBorder, equals(0.50));
      expect(AppOpacity.containerTint, equals(0.40));
      expect(AppOpacity.backdrop, equals(0.60));
      expect(AppOpacity.ambientShadow, equals(0.08));
    });
  });
}
