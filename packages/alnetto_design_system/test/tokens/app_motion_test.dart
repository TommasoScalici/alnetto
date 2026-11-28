import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppMotion', () {
    test('durations are properly defined and monotonic across tiers', () {
      expect(AppMotion.fast, equals(const Duration(milliseconds: 150)));
      expect(AppMotion.short4, equals(const Duration(milliseconds: 200)));
      expect(AppMotion.medium, equals(const Duration(milliseconds: 250)));
      expect(AppMotion.medium2, equals(const Duration(milliseconds: 300)));
      expect(AppMotion.slow, equals(const Duration(milliseconds: 400)));

      expect(AppMotion.fast, lessThan(AppMotion.short4));
      expect(AppMotion.short4, lessThan(AppMotion.medium));
      expect(AppMotion.medium, lessThan(AppMotion.medium2));
      expect(AppMotion.medium2, lessThan(AppMotion.slow));
    });

    test('standard curve is valid animation curve', () {
      expect(AppMotion.standard, equals(Curves.easeInOutCubicEmphasized));
    });
  });
}
