import 'package:alnetto/features/settings/presentation/previews/settings_previews.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Settings Previews Smoke Tests', () {
    for (final variant in PreviewVariant.values) {
      testWidgets('renders previewSettingsPopulated in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewSettingsPopulated(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('renders previewSettingsNoBudget in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewSettingsNoBudget(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('renders previewCategoriesPopulated in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewCategoriesPopulated(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('renders previewCategoriesEmpty in ${variant.name}', (tester) async {
        await tester.pumpWidget(
          Builder(builder: (context) => previewCategoriesEmpty(context, variant)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
