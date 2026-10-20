import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppRadii', () {
    test('raw corner radius values are ordered monotonically', () {
      expect(AppRadii.none, equals(0));
      expect(AppRadii.xs, equals(4));
      expect(AppRadii.sm, equals(8));
      expect(AppRadii.md, equals(12));
      expect(AppRadii.lg, equals(16));
      expect(AppRadii.xl, equals(28));
      expect(AppRadii.full, equals(9999));

      expect(AppRadii.none, lessThan(AppRadii.xs));
      expect(AppRadii.xs, lessThan(AppRadii.sm));
      expect(AppRadii.sm, lessThan(AppRadii.md));
      expect(AppRadii.md, lessThan(AppRadii.lg));
      expect(AppRadii.lg, lessThan(AppRadii.xl));
      expect(AppRadii.xl, lessThan(AppRadii.full));
    });

    test('precomputed Radius objects match scalar tokens', () {
      expect(AppRadii.radiusNone, equals(Radius.zero));
      expect(AppRadii.radiusXs, equals(const Radius.circular(4)));
      expect(AppRadii.radiusSm, equals(const Radius.circular(8)));
      expect(AppRadii.radiusMd, equals(const Radius.circular(12)));
      expect(AppRadii.radiusLg, equals(const Radius.circular(16)));
      expect(AppRadii.radiusXl, equals(const Radius.circular(28)));
      expect(AppRadii.radiusFull, equals(const Radius.circular(9999)));
    });

    test('precomputed BorderRadius objects wrap corresponding radii', () {
      expect(AppRadii.brNone, equals(BorderRadius.zero));
      expect(AppRadii.brSm, equals(const BorderRadius.all(Radius.circular(8))));
      expect(AppRadii.brLg, equals(const BorderRadius.all(Radius.circular(16))));
      expect(AppRadii.brXl, equals(const BorderRadius.all(Radius.circular(28))));
      expect(AppRadii.brFull, equals(const BorderRadius.all(Radius.circular(9999))));
    });

    test('precomputed shapes wrap corresponding border radii', () {
      expect(AppRadii.shapeSm.borderRadius, equals(AppRadii.brSm));
      expect(AppRadii.shapeLg.borderRadius, equals(AppRadii.brLg));
      expect(AppRadii.shapeXl.borderRadius, equals(AppRadii.brXl));
      expect(AppRadii.shapeFull.borderRadius, equals(AppRadii.brFull));
    });
  });
}
