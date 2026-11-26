import 'package:alnetto/app/extensions/l10n_extensions.dart';
import 'package:alnetto/l10n/app_localizations.dart';
import 'package:alnetto_domain/alnetto_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppFailureLocalizer', () {
    final l10nIt = lookupAppLocalizations(const Locale('it'));
    final l10nEn = lookupAppLocalizations(const Locale('en'));

    test('localizes NegativeAmountFailure', () {
      const failure = NegativeAmountFailure(attemptedCents: -500, currency: Currency.eur);

      expect(l10nIt.localizeFailure(failure), equals("L'importo non può essere negativo."));
      expect(l10nEn.localizeFailure(failure), equals('Amount cannot be negative.'));
    });

    test('localizes InvalidDayOfMonthFailure', () {
      const failure = InvalidDayOfMonthFailure(attemptedDay: 35);

      expect(
        l10nIt.localizeFailure(failure),
        equals('Giorno del mese non valido: 35. Deve essere compreso tra 1 e 31.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Invalid day of month: 35. It must be between 1 and 31.'),
      );
    });

    test('localizes InvalidIntervalFailure', () {
      const failure = InvalidIntervalFailure(attemptedInterval: 1);

      expect(
        l10nIt.localizeFailure(failure),
        equals(
          'Intervallo di ricorrenza non valido: ogni 1 mesi. '
          "L'intervallo deve essere di almeno 2 mesi.",
        ),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals(
          'Invalid recurrence interval: every 1 months. The interval must be at least 2 months.',
        ),
      );
    });

    test('localizes InvalidWeekdayFailure', () {
      const failure = InvalidWeekdayFailure(attemptedWeekday: 8);

      expect(
        l10nIt.localizeFailure(failure),
        equals('Giorno della settimana non valido: 8. Deve essere compreso tra 1 e 7.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Invalid weekday: 8. It must be between 1 and 7.'),
      );
    });

    test('localizes InvalidMonthFailure', () {
      const failure = InvalidMonthFailure(attemptedMonth: 13);

      expect(
        l10nIt.localizeFailure(failure),
        equals('Mese non valido: 13. Deve essere compreso tra 1 e 12.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Invalid month: 13. It must be between 1 and 12.'),
      );
    });

    test('localizes CurrencyMismatchFailure', () {
      const failure = CurrencyMismatchFailure(expectedCode: 'EUR', actualCode: 'USD');

      expect(
        l10nIt.localizeFailure(failure),
        equals('Incompatibilità di valuta: attesa EUR, ma ricevuta USD.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Currency mismatch: expected EUR, but got USD.'),
      );
    });

    test('localizes EmptyFieldFailure', () {
      const failure = EmptyFieldFailure(fieldName: 'Titolo');

      expect(l10nIt.localizeFailure(failure), equals('Il campo "Titolo" non può essere vuoto.'));
      expect(l10nEn.localizeFailure(failure), equals('The field "Titolo" cannot be empty.'));
    });

    test('localizes InvalidDateRangeFailure', () {
      final failure = InvalidDateRangeFailure(
        startDate: DateTime(2026, 6, 15),
        endDate: DateTime(2026, 6, 10),
      );

      expect(
        l10nIt.localizeFailure(failure),
        equals('La data di fine non può essere precedente alla data di inizio.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('The end date cannot be earlier than the start date.'),
      );
    });

    test('localizes EntityNotFoundFailure', () {
      const failure = EntityNotFoundFailure(entityType: 'Spesa', id: 'exp-99');

      expect(l10nIt.localizeFailure(failure), equals('Spesa con ID "exp-99" non trovato.'));
      expect(l10nEn.localizeFailure(failure), equals('Spesa with ID "exp-99" was not found.'));
    });

    test('localizes CategoryInUseFailure without count', () {
      const failure = CategoryInUseFailure(categoryId: 'cat-housing');

      expect(
        l10nIt.localizeFailure(failure),
        equals('Impossibile eliminare la categoria: è associata a una o più spese.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Cannot delete category: it is associated with one or more expenses.'),
      );
    });

    test('localizes CategoryInUseFailure with single expense count (singular ICU plural)', () {
      const failure = CategoryInUseFailure(categoryId: 'cat-housing', expenseCount: 1);

      expect(
        l10nIt.localizeFailure(failure),
        equals('Impossibile eliminare la categoria: è associata a 1 spesa.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Cannot delete category: it is associated with 1 expense.'),
      );
    });

    test('localizes CategoryInUseFailure with multiple expense count (plural ICU plural)', () {
      const failure = CategoryInUseFailure(categoryId: 'cat-housing', expenseCount: 4);

      expect(
        l10nIt.localizeFailure(failure),
        equals('Impossibile eliminare la categoria: è associata a 4 spese.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Cannot delete category: it is associated with 4 expenses.'),
      );
    });

    test('localizes CategoryCannotBeHiddenFailure without count', () {
      const failure = CategoryCannotBeHiddenFailure(categoryId: 'cat-housing');

      expect(
        l10nIt.localizeFailure(failure),
        equals('Impossibile disattivare la categoria: sono presenti spese attive collegate.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Cannot disable category: active expenses are linked to it.'),
      );
    });

    test('localizes CategoryCannotBeHiddenFailure with single count (singular ICU plural)', () {
      const failure = CategoryCannotBeHiddenFailure(
        categoryId: 'cat-housing',
        activeExpenseCount: 1,
      );

      expect(
        l10nIt.localizeFailure(failure),
        equals('Impossibile disattivare la categoria: è presente 1 spesa attiva collegata.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Cannot disable category: 1 active expense is linked to it.'),
      );
    });

    test('localizes CategoryCannotBeHiddenFailure with multiple count (plural ICU plural)', () {
      const failure = CategoryCannotBeHiddenFailure(
        categoryId: 'cat-housing',
        activeExpenseCount: 3,
      );

      expect(
        l10nIt.localizeFailure(failure),
        equals('Impossibile disattivare la categoria: sono presenti 3 spese attive collegate.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Cannot disable category: 3 active expenses are linked to it.'),
      );
    });

    test('localizes SystemCategoryImmutableFailure', () {
      const failure = SystemCategoryImmutableFailure(categoryId: 'cat-subscriptions');

      expect(
        l10nIt.localizeFailure(failure),
        equals('Le categorie principali di sistema non possono essere modificate o eliminate.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('System pillar categories cannot be modified or deleted.'),
      );
    });

    test('localizes CategoryNameAlreadyExistsFailure', () {
      const failure = CategoryNameAlreadyExistsFailure(name: 'Casa');

      expect(l10nIt.localizeFailure(failure), equals('Esiste già una categoria chiamata "Casa".'));
      expect(l10nEn.localizeFailure(failure), equals('A category named "Casa" already exists.'));
    });

    test('localizes StorageFailure', () {
      const failure = StorageFailure(operation: 'saveExpense', reason: 'disk full');

      expect(
        l10nIt.localizeFailure(failure),
        equals('Errore di persistenza durante l\'operazione "saveExpense": disk full.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('Storage error during "saveExpense": disk full.'),
      );
    });

    test('localizes UnexpectedFailure', () {
      const failure = UnexpectedFailure(message: 'Something crashed');

      expect(
        l10nIt.localizeFailure(failure),
        equals('Si è verificato un errore imprevisto: Something crashed.'),
      );
      expect(
        l10nEn.localizeFailure(failure),
        equals('An unexpected error occurred: Something crashed.'),
      );
    });

    test('localizeAppFailure standalone function mirrors extension output', () {
      const failure = NegativeAmountFailure(attemptedCents: -100, currency: Currency.eur);

      expect(localizeAppFailure(l10nIt, failure), equals(l10nIt.localizeFailure(failure)));
    });

    testWidgets('AlNettoL10nContextX translates failures via BuildContext', (tester) async {
      late String resolvedText;
      const failure = EmptyFieldFailure(fieldName: 'Name');

      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('it'),
          pageRouteBuilder: <T>(settings, builder) =>
              PageRouteBuilder<T>(settings: settings, pageBuilder: (ctx, _, _) => builder(ctx)),
          home: Builder(
            builder: (context) {
              resolvedText = context.localizeFailure(failure);
              return Text(context.l10n.appTitle);
            },
          ),
        ),
      );

      expect(resolvedText, equals('Il campo "Name" non può essere vuoto.'));
    });
  });
}
