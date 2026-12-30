import 'package:alnetto/features/expenses/presentation/mappers/expense_tile_presentation_mapper.dart';
import 'package:alnetto/l10n/app_localizations_en.dart';
import 'package:alnetto/l10n/app_localizations_it.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final l10nIt = AppLocalizationsIt();
  final l10nEn = AppLocalizationsEn();
  final referenceDate = DateTime(2026, 6, 15);

  setUpAll(() async {
    await initializeDateFormatting('it');
    await initializeDateFormatting('en');
  });

  group('ExpenseTilePresentationMapper', () {
    test('periodSuffix resolves all 4 Recurrence variants in IT and EN', () {
      expect(
        ExpenseTilePresentationMapper.periodSuffix(Weekly(1), l10nIt),
        equals(l10nIt.dashboardPeriodSuffixWeekly),
      );
      expect(
        ExpenseTilePresentationMapper.periodSuffix(Monthly(1), l10nIt),
        equals(l10nIt.dashboardPeriodSuffixMonthly),
      );
      expect(
        ExpenseTilePresentationMapper.periodSuffix(
          EveryNMonths(intervalMonths: 2, dayOfMonth: 1),
          l10nEn,
        ),
        equals(l10nEn.dashboardPeriodSuffixEveryNMonths(2)),
      );
      expect(
        ExpenseTilePresentationMapper.periodSuffix(Yearly(month: 1, dayOfMonth: 1), l10nEn),
        equals(l10nEn.dashboardPeriodSuffixYearly),
      );
    });

    test('formatDueDate handles today, tomorrow, future date, and null', () {
      expect(
        ExpenseTilePresentationMapper.formatDueDate(
          dueDate: referenceDate,
          referenceDate: referenceDate,
          locale: 'it',
          l10n: l10nIt,
        ),
        equals(l10nIt.dashboardDueDateToday),
      );
      expect(
        ExpenseTilePresentationMapper.formatDueDate(
          dueDate: referenceDate.add(const Duration(days: 1)),
          referenceDate: referenceDate,
          locale: 'en',
          l10n: l10nEn,
        ),
        equals(l10nEn.dashboardDueDateTomorrow),
      );
      expect(
        ExpenseTilePresentationMapper.formatDueDate(
          dueDate: DateTime(2026, 6, 20),
          referenceDate: referenceDate,
          locale: 'it',
          l10n: l10nIt,
        ),
        isNotEmpty,
      );
      expect(
        ExpenseTilePresentationMapper.formatDueDate(
          dueDate: null,
          referenceDate: referenceDate,
          locale: 'it',
          l10n: l10nIt,
        ),
        isEmpty,
      );
    });

    test('map produces continuous expense presentation and avoids trailing separator when category missing', () {
      final mapped = ExpenseTilePresentationMapper.map(
        expense: kFixtureExpenseRent,
        primaryCategory: null,
        secondaryCategories: const [],
        referenceDate: referenceDate,
        locale: 'it',
        l10n: l10nIt,
      );

      expect(mapped.subtitleText, isNot(startsWith(' • ')));
      expect(mapped.subtitleText, isNot(endsWith(' • ')));
      expect(mapped.installmentStatusText, equals(l10nIt.dashboardContinuousExpense));
      expect(mapped.installmentTrailingText, equals(l10nIt.dashboardContinuousInfinityMonthly));
      expect(mapped.installmentProgress, isNull);
    });

    test('map produces installment, variable, paused, and ended presentation', () {
      final installment = ExpenseTilePresentationMapper.map(
        expense: kFixtureExpenseLoan,
        primaryCategory: kFixtureCategoryTransport,
        secondaryCategories: const [kFixtureCategoryHousing],
        referenceDate: referenceDate,
        locale: 'en',
        l10n: l10nEn,
      );
      expect(installment.installmentStatusText, isNotNull);
      expect(installment.installmentProgress, isNotNull);
      expect(installment.installmentTrailingText, endsWith('%'));
      expect(installment.secondaryCategoryLabels, hasLength(1));
      expect(installment.secondaryCategoryBadges, hasLength(1));
      expect(installment.primaryCategoryLabel, equals(kFixtureCategoryTransport.name));
      expect(installment.dueDateText, isNotEmpty);

      final variable = ExpenseTilePresentationMapper.map(
        expense: kFixtureExpenseElectricityVariable,
        primaryCategory: kFixtureCategoryUtilities,
        secondaryCategories: const [],
        referenceDate: referenceDate,
        locale: 'it',
        l10n: l10nIt,
      );
      expect(variable.variableAmountLabel, equals(l10nIt.expenseTileVariableBadge));
      expect(variable.lastBilledLabel, isNotNull);

      final paused = ExpenseTilePresentationMapper.map(
        expense: kFixtureExpensePausedSpotify,
        primaryCategory: kFixtureCategorySubscriptions,
        secondaryCategories: const [],
        referenceDate: referenceDate,
        locale: 'it',
        l10n: l10nIt,
      );
      expect(paused.effectiveIsPaused, isTrue);
      expect(paused.expenseIconKey, equals('spotify'));

      final endedEndDate = kFixtureExpenseLoan.startDate.add(const Duration(days: 30));
      final endedExpense = kFixtureExpenseLoan.copyWith(endDate: endedEndDate);
      final ended = ExpenseTilePresentationMapper.map(
        expense: endedExpense,
        primaryCategory: kFixtureCategoryTransport,
        secondaryCategories: const [],
        referenceDate: endedEndDate.add(const Duration(days: 30)),
        locale: 'it',
        l10n: l10nIt,
      );
      expect(ended.isEnded, isTrue);
      expect(ended.installmentStatusText, isNull);
    });
  });
}
