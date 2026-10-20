// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'AlNetto';

  @override
  String get failureCategoryInUse =>
      'Impossibile eliminare la categoria: è associata a una o più spese.';

  @override
  String failureCategoryInUseWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile eliminare la categoria: è associata a $count spese.',
      one: 'Impossibile eliminare la categoria: è associata a 1 spesa.',
    );
    return '$_temp0';
  }

  @override
  String failureCurrencyMismatch(String expectedCode, String actualCode) {
    return 'Incompatibilità di valuta: attesa $expectedCode, ma ricevuta $actualCode.';
  }

  @override
  String failureEmptyField(String fieldName) {
    return 'Il campo \"$fieldName\" non può essere vuoto.';
  }

  @override
  String failureEntityNotFound(String entityType, String id) {
    return '$entityType con ID \"$id\" non trovato.';
  }

  @override
  String get failureInvalidDateRange =>
      'La data di fine non può essere precedente alla data di inizio.';

  @override
  String failureInvalidDayOfMonth(int day) {
    return 'Giorno del mese non valido: $day. Deve essere compreso tra 1 e 31.';
  }

  @override
  String failureInvalidInterval(int interval) {
    return 'Intervallo di ricorrenza non valido: ogni $interval mesi. L\'intervallo deve essere di almeno 2 mesi.';
  }

  @override
  String failureInvalidMonth(int month) {
    return 'Mese non valido: $month. Deve essere compreso tra 1 e 12.';
  }

  @override
  String failureInvalidWeekday(int weekday) {
    return 'Giorno della settimana non valido: $weekday. Deve essere compreso tra 1 e 7.';
  }

  @override
  String get failureNegativeAmount => 'L\'importo non può essere negativo.';

  @override
  String failureStorage(String operation, String reason) {
    return 'Errore di persistenza durante l\'operazione \"$operation\": $reason.';
  }

  @override
  String failureUnexpected(String message) {
    return 'Si è verificato un errore imprevisto: $message.';
  }

  @override
  String get homeOpenShowcaseButton => 'Esplora Design System';

  @override
  String get navAnalytics => 'Analisi';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navExpenses => 'Spese';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get notFoundActionButton => 'Torna alla Dashboard';

  @override
  String get notFoundDescription => 'La schermata richiesta non esiste o è stata spostata.';

  @override
  String get notFoundTitle => 'Pagina non trovata';
}
