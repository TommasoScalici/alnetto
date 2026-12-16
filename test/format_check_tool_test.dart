import 'package:test/test.dart';

import '../tool/format_check_tool.dart';

void main() {
  group('Format Check Tool Logic Tests', () {
    test('isFormatExcludedPath excludes generated and gitignored Dart files', () {
      expect(isFormatExcludedPath('apps/alnetto/lib/app/providers.g.dart'), isTrue);
      expect(isFormatExcludedPath('apps/alnetto/lib/models/item.freezed.dart'), isTrue);
      expect(isFormatExcludedPath('apps/alnetto/lib/l10n/app_localizations_it.dart'), isTrue);
      expect(isFormatExcludedPath('apps/alnetto/lib/firebase_options.dart'), isTrue);
      expect(
        isFormatExcludedPath('packages/alnetto_data/test/generated_migrations/schema_v9.dart'),
        isTrue,
      );

      expect(isFormatExcludedPath('apps/alnetto/lib/main.dart'), isFalse);
      expect(isFormatExcludedPath('apps/alnetto/lib/firebase_options.example.dart'), isFalse);
      expect(isFormatExcludedPath('tool/format_check_tool.dart'), isFalse);
    });

    test('filterTrackedDartFiles keeps only non-generated Dart paths', () {
      final filtered = filterTrackedDartFiles([
        'apps/alnetto/lib/main.dart',
        'apps/alnetto/lib/app/providers.g.dart',
        'apps/alnetto/lib/firebase_options.dart',
        'tool/schema_ssot_tool.dart',
      ]);

      expect(filtered, equals(['apps/alnetto/lib/main.dart', 'tool/schema_ssot_tool.dart']));
    });
  });
}
