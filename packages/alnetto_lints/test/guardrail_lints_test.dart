import 'package:alnetto_lints/alnetto_lints.dart';
import 'package:test/test.dart';

void main() {
  group('AdaptiveMediaQueryRule (AST)', () {
    final rule = AdaptiveMediaQueryRule();

    test('flags MediaQuery.of(context) across app, design system, and previews', () {
      const code = '''
        Widget build(BuildContext context) {
          final size = MediaQuery.of(context).size;
          return MediaQuery(data: MediaQuery.of(context), child: const SizedBox());
        }
      ''';
      expect(rule.appliesTo('apps/alnetto/lib/previews/sample_previews.dart'), isTrue);
      expect(
        rule.appliesTo('packages/alnetto_design_system/lib/src/previews/preview_wrapper.dart'),
        isTrue,
      );
      final violations = rule.checkFile('apps/alnetto/lib/features/sample.dart', code);
      expect(violations, hasLength(2));
    });

    test('permits targeted MediaQuery.*Of(context) and MediaQueryData.fromView', () {
      const code = '''
        Widget build(BuildContext context) {
          final size = MediaQuery.sizeOf(context);
          final data = MediaQueryData.fromView(View.of(context));
          // MediaQuery.of(context) inside comment is ignored
          return const SizedBox();
        }
      ''';
      expect(rule.checkFile('apps/alnetto/lib/features/sample.dart', code), isEmpty);
    });
  });

  group('NoManualMinorUnitsDivisionRule (AST)', () {
    final rule = NoManualMinorUnitsDivisionRule();

    test('flags minorUnits / 100 even inside export_table_generator.dart', () {
      const code = '''
        String fmt(Money m) => (m.minorUnits / 100).toStringAsFixed(2);
      ''';
      const path = 'apps/alnetto/lib/features/settings/infrastructure/export_table_generator.dart';
      expect(rule.appliesTo(path), isTrue);
      expect(rule.checkFile(path, code), hasLength(1));
    });

    test('permits integer division ~/ and Money formatting', () {
      const code = r'''
        String fmt(Money m) => '${m.minorUnits ~/ 100}';
      ''';
      expect(
        rule.checkFile(
          'apps/alnetto/lib/features/settings/infrastructure/export_table_generator.dart',
          code,
        ),
        isEmpty,
      );
    });
  });

  group('NoDynamicTypesRule', () {
    final rule = NoDynamicTypesRule();

    test('flags explicit dynamic types outside SDK generics', () {
      const code = '''
        Map<String, dynamic> toJson() => {};
        List<dynamic> items = [];
        final dynamic raw = null;
      ''';
      expect(
        rule.checkFile('apps/alnetto/lib/features/auth/domain/auth_state.dart', code),
        hasLength(3),
      );
    });

    test('permits Firestore SDK and Drift JoinedSelectStatement generic boundaries only', () {
      const firestoreCode = '''
        import 'package:cloud_firestore/cloud_firestore.dart';
        void sync(DocumentReference<Map<String, dynamic>> doc, QuerySnapshot<Map<String, dynamic>> snap) {}
      ''';
      expect(
        rule.checkFile(
          'apps/alnetto/lib/features/profile/infrastructure/firestore_sync.dart',
          firestoreCode,
        ),
        isEmpty,
      );

      const driftCode = '''
        import 'package:drift/drift.dart';
        JoinedSelectStatement<HasResultSet, dynamic> query() => throw UnimplementedError();
      ''';
      expect(
        rule.checkFile('packages/alnetto_data/lib/src/repositories/drift_repo.dart', driftCode),
        isEmpty,
      );
    });

    test('scans tool/ directory and flags explicit dynamic', () {
      const badCode = '''
        Map<String, dynamic> decode() => {};
      ''';
      const goodCode = '''
        Map<String, Object?> decode() => {};
      ''';
      expect(rule.appliesTo('tool/arb_tool.dart'), isTrue);
      expect(rule.checkFile('tool/arb_tool.dart', badCode), hasLength(1));
      expect(rule.checkFile('tool/arb_tool.dart', goodCode), isEmpty);
    });
  });

  group('EnforcePreviewHostPatternRule', () {
    final rule = EnforcePreviewHostPatternRule();

    test('flags ProviderContainer, MaterialApp, and StatefulWidget in *_previews.dart', () {
      const code = '''
        class BadPreviewHost extends StatefulWidget {
          Widget build(BuildContext context) {
            final c = ProviderContainer();
            return MaterialApp(home: UncontrolledProviderScope(container: c, child: const SizedBox()));
          }
        }
      ''';
      final violations = rule.checkFile(
        'apps/alnetto/lib/features/sample/presentation/previews/sample_previews.dart',
        code,
      );
      expect(violations, hasLength(4));
    });

    test('permits stateless AppPreviewHost usage', () {
      const code = '''
        Widget previewSample(BuildContext context, PreviewVariant variant) {
          return AppPreviewHost.card(variant: variant, child: const SizedBox());
        }
      ''';
      expect(
        rule.checkFile(
          'apps/alnetto/lib/features/sample/presentation/previews/sample_previews.dart',
          code,
        ),
        isEmpty,
      );
    });
  });

  group('RequireCurrencyFormatterLocaleRule', () {
    final rule = RequireCurrencyFormatterLocaleRule();

    test('flags CurrencyFormatter calls missing locale: argument', () {
      const code = '''
        void testCalls(Money m) {
          CurrencyFormatter.format(m);
          CurrencyFormatter.tryParse('10.00');
          CurrencyFormatter.formatCents(1000, includeSymbol: false);
        }
      ''';
      expect(rule.checkFile('apps/alnetto/lib/features/sample.dart', code), hasLength(3));
    });

    test('permits CurrencyFormatter calls with explicit locale:', () {
      const code = '''
        void testCalls(Money m) {
          CurrencyFormatter.format(m, locale: 'it_IT');
          CurrencyFormatter.tryParse('10.00', locale: 'en_US');
          CurrencyFormatter.formatCents(1000, locale: 'it_IT', includeSymbol: false);
        }
      ''';
      expect(rule.checkFile('apps/alnetto/lib/features/sample.dart', code), isEmpty);
    });
  });

  group('NoLeafWidgetRiverpodRule', () {
    final rule = NoLeafWidgetRiverpodRule();

    test('flags Riverpod imports, ConsumerWidget, and Consumer in leaf widgets', () {
      const code = '''
        import 'package:flutter_riverpod/flutter_riverpod.dart';
        class LeafCard extends ConsumerWidget {
          Widget build(BuildContext context, WidgetRef ref) {
            return Consumer(builder: (_, __, ___) => const SizedBox());
          }
        }
      ''';
      expect(
        rule.checkFile(
          'apps/alnetto/lib/features/expenses/presentation/widgets/leaf_card.dart',
          code,
        ),
        hasLength(3),
      );
    });

    test('exempts allowlisted feature-root container widgets', () {
      expect(
        rule.appliesTo(
          'apps/alnetto/lib/features/profile/presentation/widgets/profile_bottom_sheet.dart',
        ),
        isFalse,
      );
      expect(
        rule.appliesTo(
          'apps/alnetto/lib/features/settings/presentation/widgets/data_import_bottom_sheet.dart',
        ),
        isFalse,
      );
    });
  });
}
