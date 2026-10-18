import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppSpacing', () {
    test('raw spacing scales are ordered monotonically', () {
      expect(AppSpacing.xxs, equals(2));
      expect(AppSpacing.xs, equals(4));
      expect(AppSpacing.sm, equals(8));
      expect(AppSpacing.md, equals(12));
      expect(AppSpacing.lg, equals(16));
      expect(AppSpacing.xl, equals(24));
      expect(AppSpacing.xxl, equals(32));
      expect(AppSpacing.xxxl, equals(48));

      expect(AppSpacing.xxs, lessThan(AppSpacing.xs));
      expect(AppSpacing.xs, lessThan(AppSpacing.sm));
      expect(AppSpacing.sm, lessThan(AppSpacing.md));
      expect(AppSpacing.md, lessThan(AppSpacing.lg));
      expect(AppSpacing.lg, lessThan(AppSpacing.xl));
      expect(AppSpacing.xl, lessThan(AppSpacing.xxl));
      expect(AppSpacing.xxl, lessThan(AppSpacing.xxxl));
    });

    test('accessibility minTouchTarget satisfies 48dp WCAG AA standard', () {
      expect(AppSpacing.minTouchTarget, equals(48));
    });

    test('precomputed insets match corresponding scalar values', () {
      expect(AppSpacing.insetsNone, equals(EdgeInsets.zero));
      expect(AppSpacing.insetsXxs, equals(const EdgeInsets.all(2)));
      expect(AppSpacing.insetsXs, equals(const EdgeInsets.all(4)));
      expect(AppSpacing.insetsSm, equals(const EdgeInsets.all(8)));
      expect(AppSpacing.insetsMd, equals(const EdgeInsets.all(12)));
      expect(AppSpacing.insetsLg, equals(const EdgeInsets.all(16)));
      expect(AppSpacing.insetsXl, equals(const EdgeInsets.all(24)));
      expect(AppSpacing.insetsXxl, equals(const EdgeInsets.all(32)));
      expect(AppSpacing.insetsXxxl, equals(const EdgeInsets.all(48)));

      expect(AppSpacing.insetsScreen, equals(const EdgeInsets.symmetric(horizontal: 16)));
      expect(AppSpacing.insetsCard, equals(const EdgeInsets.all(16)));
      expect(AppSpacing.insetsDialog, equals(const EdgeInsets.all(24)));
    });

    test('precomputed gap helpers have accurate dimensions', () {
      expect(AppSpacing.gapXxs.width, equals(2));
      expect(AppSpacing.gapXxs.height, equals(2));

      expect(AppSpacing.gapLg.width, equals(16));
      expect(AppSpacing.gapLg.height, equals(16));

      expect(AppSpacing.gapHSm.width, equals(8));
      expect(AppSpacing.gapHSm.height, isNull);

      expect(AppSpacing.gapVSm.width, isNull);
      expect(AppSpacing.gapVSm.height, equals(8));
    });
  });
}
