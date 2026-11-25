import 'package:alnetto_design_system/alnetto_design_system.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AnAmountText', () {
    testWidgets('renders standard amount with tabular figures in Italian', (tester) async {
      const money = Money.fromCents(148550);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(amount: money, locale: 'it_IT'),
          ),
        ),
      );

      final textFinder = find.byType(Text);
      expect(textFinder, findsOneWidget);

      final textWidget = tester.widget<Text>(textFinder);
      expect(textWidget.data, contains('1.485,50'));
      expect(textWidget.data, contains('€'));

      // Verify FontFeature.tabularFigures() is applied
      final fontFeatures = textWidget.style?.fontFeatures;
      expect(fontFeatures, isNotNull);
      expect(fontFeatures, contains(const FontFeature.tabularFigures()));
    });

    testWidgets('renders suffix label in standard mode', (tester) async {
      const money = Money.fromCents(1299);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(amount: money, suffixLabel: '/ mese', locale: 'it_IT'),
          ),
        ),
      );

      final richTextFinder = find.byType(RichText);
      expect(richTextFinder, findsOneWidget);

      final richText = tester.widget<RichText>(richTextFinder);
      expect(richText.text.toPlainText(), contains('12,99'));
      expect(richText.text.toPlainText(), contains('/ mese'));
    });

    testWidgets('renders emphasized hero amount with separate decimal styling', (tester) async {
      const money = Money.fromCents(148550);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(
              amount: money,
              emphasizeIntegerPart: true,
              suffixLabel: '/ mese',
              locale: 'it_IT',
            ),
          ),
        ),
      );

      final richTextFinder = find.byType(RichText);
      expect(richTextFinder, findsOneWidget);

      final richText = tester.widget<RichText>(richTextFinder);
      final plainText = richText.text.toPlainText();

      expect(plainText, contains('1.485'));
      expect(plainText, contains(',50'));
      expect(plainText, contains('€'));
      expect(plainText, contains('/ mese'));
    });

    testWidgets('cents constructor formats minor units correctly', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: AnAmountText.cents(25000, locale: 'it_IT')),
        ),
      );

      final textFinder = find.byType(Text);
      expect(textFinder, findsOneWidget);
      expect(tester.widget<Text>(textFinder).data, contains('250,00'));
    });

    testWidgets('exposes screen reader semantics with localized natural language', (tester) async {
      const money = Money.fromCents(148550);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(amount: money, suffixLabel: 'al mese', locale: 'it_IT'),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == '1.485,50 euro al mese',
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('honors custom semanticsLabel when provided', (tester) async {
      const money = Money.fromCents(5000);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(amount: money, semanticsLabel: 'Saldo disponibile cinquanta euro'),
          ),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'Saldo disponibile cinquanta euro',
      );
      expect(semanticsFinder, findsOneWidget);
    });

    testWidgets('renders custom color when specified', (tester) async {
      const customColor = Colors.purple;
      const money = Money.fromCents(1000);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(amount: money, color: customColor, locale: 'it_IT'),
          ),
        ),
      );

      final textWidget = tester.widget<Text>(find.byType(Text));
      expect(textWidget.style?.color, customColor);
    });

    testWidgets('handles negative amounts correctly', (tester) async {
      const money = Money.fromCents(-148550);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(amount: money, emphasizeIntegerPart: true, locale: 'it_IT'),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.text.toPlainText(), contains('-'));
      expect(richText.text.toPlainText(), contains('1.485'));
    });

    testWidgets('handles 0-decimal currency (JPY) in emphasized mode', (tester) async {
      const money = Money.fromCents(1500, Currency.jpy);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(amount: money, emphasizeIntegerPart: true, locale: 'it_IT'),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      final text = richText.text.toPlainText();
      expect(text, contains('1.500'));
      expect(text, contains('¥'));
      expect(text, isNot(contains(',00')));
    });

    testWidgets('supports 200% text scale without overflow', (tester) async {
      const money = Money.fromCents(123456789);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(
              body: AnAmountText(
                amount: money,
                emphasizeIntegerPart: true,
                suffixLabel: '/ mese',
                locale: 'it_IT',
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('inherits English locale from Localizations when locale is omitted', (
      tester,
    ) async {
      const money = Money.fromCents(148550, Currency.usd);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          theme: AppTheme.light,
          home: const Scaffold(
            body: AnAmountText(amount: money, suffixLabel: '/ month'),
          ),
        ),
      );

      final richText = tester.widget<RichText>(find.byType(RichText));
      expect(richText.text.toPlainText(), contains('1,485.50'));
      expect(richText.text.toPlainText(), contains('/ month'));

      final semanticsFinder = find.byWidgetPredicate(
        (widget) => widget is Semantics && widget.properties.label == '1,485.50 dollars / month',
      );
      expect(semanticsFinder, findsOneWidget);
    });
  });
}
