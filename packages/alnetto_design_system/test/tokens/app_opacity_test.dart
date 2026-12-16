import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppOpacity', () {
    test('hierarchy opacities are properly clamped between 0 and 1', () {
      expect(AppOpacity.disabled, equals(0.38));
      expect(AppOpacity.high, equals(0.87));
      expect(AppOpacity.disabled, lessThan(AppOpacity.high));
    });

    test('state layer opacity matches Material 3 specification', () {
      expect(AppOpacity.hover, equals(0.08));
    });

    test('semantic border, tint, and container opacities are properly configured', () {
      expect(AppOpacity.subtleBorder, equals(0.35));
      expect(AppOpacity.cardBorder, equals(0.50));
      expect(AppOpacity.containerTint, equals(0.40));
      expect(AppOpacity.backdrop, equals(0.60));
    });
  });
}
