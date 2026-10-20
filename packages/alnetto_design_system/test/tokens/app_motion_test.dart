import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppMotion', () {
    test('durations are properly defined and monotonic across tiers', () {
      expect(AppMotion.short1, equals(const Duration(milliseconds: 50)));
      expect(AppMotion.short2, equals(const Duration(milliseconds: 100)));
      expect(AppMotion.short3, equals(const Duration(milliseconds: 150)));
      expect(AppMotion.short4, equals(const Duration(milliseconds: 200)));
      expect(AppMotion.medium1, equals(const Duration(milliseconds: 250)));
      expect(AppMotion.medium2, equals(const Duration(milliseconds: 300)));
      expect(AppMotion.medium3, equals(const Duration(milliseconds: 350)));
      expect(AppMotion.medium4, equals(const Duration(milliseconds: 400)));
      expect(AppMotion.long1, equals(const Duration(milliseconds: 450)));
      expect(AppMotion.long2, equals(const Duration(milliseconds: 500)));

      expect(AppMotion.short1, lessThan(AppMotion.short2));
      expect(AppMotion.short4, lessThan(AppMotion.medium1));
      expect(AppMotion.medium4, lessThan(AppMotion.long1));
    });

    test('semantic aliases reference exact target durations', () {
      expect(AppMotion.fast, equals(AppMotion.short3));
      expect(AppMotion.regular, equals(AppMotion.medium1));
      expect(AppMotion.slow, equals(AppMotion.medium4));
      expect(AppMotion.complex, equals(AppMotion.long2));
    });

    test('standard curves are valid animation curves', () {
      expect(AppMotion.standard, equals(Curves.easeInOutCubicEmphasized));
      expect(AppMotion.standardAccelerate, equals(Curves.easeInCubic));
      expect(AppMotion.standardDecelerate, equals(Curves.easeOutCubic));
      expect(AppMotion.emphasized, equals(Curves.fastOutSlowIn));
      expect(AppMotion.linear, equals(Curves.linear));
    });
  });
}
