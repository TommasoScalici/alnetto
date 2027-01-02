import 'package:alnetto/features/settings/infrastructure/export_table_generator.dart';
import 'package:alnetto/features/settings/infrastructure/xlsx_workbook_codec.dart';
import 'package:alnetto_data/alnetto_data.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExportTableGenerator', () {
    test('formats exact integer decimal amounts without floating-point errors', () {
      expect(ExportTableGenerator.formatDecimalMoney(const Money.fromCents(10)), equals('0.10'));
      expect(ExportTableGenerator.formatDecimalMoney(const Money.fromCents(1499)), equals('14.99'));
      expect(
        ExportTableGenerator.formatDecimalMoney(const Money.fromCents(-2500)),
        equals('-25.00'),
      );
      expect(
        ExportTableGenerator.formatDecimalMoney(const Money.fromCents(1500, Currency.jpy)),
        equals('1500'),
      );
    });

    test('uses non-EUR summary currency and localized English labels', () async {
      final usdStore = AlNettoDataStore.inMemory();
      addTearDown(usdStore.close);
      for (final cat in SystemCategories.all) {
        await usdStore.categories.saveCategory(cat);
      }
      await usdStore.incomes.setBaseIncome(const Money.fromCents(200000, Currency.usd));
      await usdStore.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-usd-1'),
          title: 'US Cloud',
          amount: const Money.fromCents(2500, Currency.usd),
          recurrence: const Monthly.fromTrusted(1),
          categoryIds: const [SystemCategories.subscriptionsId],
          startDate: DateTime.utc(2026),
        ),
      );

      final xlsx = await ExportTableGenerator.generateXlsxBytes(
        store: usdStore,
        now: DateTime.utc(2026, 4),
        locale: 'en',
      );
      final summary = XlsxWorkbookCodec.decode(xlsx).first;
      expect(summary.name, equals('Summary'));
      expect(summary.rows.any((r) => r[1] == '25.00 USD'), isTrue);
      expect(summary.rows.any((r) => r[1] == '1975.00 USD'), isTrue);
    });

    test('exports exact annual projection for yearly expenses without rounding drift', () async {
      final eurStore = AlNettoDataStore.inMemory();
      addTearDown(eurStore.close);
      for (final cat in SystemCategories.all) {
        await eurStore.categories.saveCategory(cat);
      }
      await eurStore.expenses.saveExpense(
        Expense(
          id: const ExpenseId.fromTrusted('exp-prime-1'),
          title: 'Amazon Prime',
          amount: const Money.fromCents(4990),
          recurrence: const Yearly.fromTrusted(month: 1, dayOfMonth: 1),
          categoryIds: const [SystemCategories.subscriptionsId],
          startDate: DateTime.utc(2026),
        ),
      );

      final xlsx = await ExportTableGenerator.generateXlsxBytes(
        store: eurStore,
        now: DateTime.utc(2026, 4),
      );
      final summary = XlsxWorkbookCodec.decode(xlsx).first;
      expect(summary.rows.any((r) => r[1] == '4.16 EUR'), isTrue);
      expect(summary.rows.any((r) => r[1] == '49.90 EUR'), isTrue);
    });
  });
}
