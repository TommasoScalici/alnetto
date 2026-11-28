import 'dart:ui' show Tristate;

import 'package:alnetto/features/expenses/presentation/widgets/day_of_month_strip.dart';
import 'package:alnetto/features/expenses/presentation/widgets/hero_amount_field.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_color_picker.dart';
import 'package:alnetto/features/settings/presentation/widgets/category_icon_picker.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapWithLocale(Locale locale, Widget child) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.light,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('Batch 10 Picker & Input Accessibility / Localization', () {
    testWidgets('CategoryColorPicker exposes localized semantics in IT and EN', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('it'),
          CategoryColorPicker(selectedKey: 'emerald', onSelected: (_) {}),
        ),
      );
      expect(find.bySemanticsLabel('Smeraldo'), findsOneWidget);
      expect(find.bySemanticsLabel('emerald'), findsNothing);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          CategoryColorPicker(selectedKey: 'emerald', onSelected: (_) {}),
        ),
      );
      expect(find.bySemanticsLabel('Emerald'), findsOneWidget);
    });

    testWidgets('CategoryIconPicker exposes localized labels for Material and Brand icons', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('it'),
          CategoryIconPicker(selectedKey: 'directions_car', onSelected: (_) {}),
        ),
      );
      expect(find.bySemanticsLabel('Auto'), findsOneWidget);
      expect(find.bySemanticsLabel('directions_car'), findsNothing);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          CategoryIconPicker(
            key: const ValueKey('brands'),
            selectedKey: 'spotify',
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.bySemanticsLabel('Spotify icon'), findsOneWidget);
      expect(find.bySemanticsLabel('spotify'), findsNothing);
    });

    testWidgets('DayOfMonthStrip exposes localized Semantics button and selected state', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          DayOfMonthStrip(selectedDay: 15, onDaySelected: (_) {}),
        ),
      );

      final semantics = tester.getSemantics(find.bySemanticsLabel('Day 15 of the month'));
      expect(semantics.flagsCollection.isButton, isTrue);
      expect(semantics.flagsCollection.isSelected, Tristate.isTrue);
    });

    testWidgets('HeroAmountField formats presets and hint according to active locale', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('it'),
          HeroAmountField(controller: controller, onChanged: (_) {}, onPresetSelected: (_) {}),
        ),
      );
      expect(find.text('€ 9,99'), findsOneWidget);

      await tester.pumpWidget(
        _wrapWithLocale(
          const Locale('en'),
          HeroAmountField(controller: controller, onChanged: (_) {}, onPresetSelected: (_) {}),
        ),
      );
      expect(find.text('€ 9.99'), findsOneWidget);

      await tester.tap(find.text('€ 9.99'));
      expect(controller.text, equals('9.99'));
    });
  });
}
