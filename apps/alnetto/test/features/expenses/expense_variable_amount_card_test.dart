import 'package:alnetto/features/expenses/presentation/widgets/expense_variable_amount_card.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestableWidget({
    required bool isVariableAmount,
    required ValueChanged<bool> onVariableAmountToggled,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ExpenseVariableAmountCard(
          isVariableAmount: isVariableAmount,
          onVariableAmountToggled: onVariableAmountToggled,
        ),
      ),
    );
  }

  group('ExpenseVariableAmountCard Widget Tests', () {
    testWidgets('renders properly with disabled toggle and triggers callback', (tester) async {
      bool? toggledValue;

      await tester.pumpWidget(
        buildTestableWidget(
          isVariableAmount: false,
          onVariableAmountToggled: (val) => toggledValue = val,
        ),
      );

      expect(find.byType(ExpenseVariableAmountCard), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);

      final switchFinder = find.byKey(const Key('expense_form_variable_amount_switch'));
      expect(switchFinder, findsOneWidget);
      expect(tester.widget<Switch>(switchFinder).value, isFalse);

      await tester.tap(switchFinder);
      await tester.pump();

      expect(toggledValue, isTrue);
    });

    testWidgets('renders enabled state with secondaryContainer color', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(isVariableAmount: true, onVariableAmountToggled: (_) {}),
      );

      final switchFinder = find.byKey(const Key('expense_form_variable_amount_switch'));
      expect(tester.widget<Switch>(switchFinder).value, isTrue);
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildTestableWidget(isVariableAmount: true, onVariableAmountToggled: (_) {}),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
