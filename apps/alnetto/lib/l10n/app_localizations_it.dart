// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get analyticsAllTagsDescription =>
      'Include l\'esposizione trasversale di tutte le categorie e tag secondari.';

  @override
  String get analyticsBreakdownSectionTitle => 'Ripartizione per categoria';

  @override
  String get analyticsCashflowBudgetLimit => 'Budget mensile';

  @override
  String get analyticsCashflowMonthlyAverage => 'Media mensile';

  @override
  String get analyticsCashflowPeakMonth => 'Mese di picco';

  @override
  String get analyticsCashflowSectionSubtitle =>
      'Esborso effettivo rispetto alla media normalizzata';

  @override
  String get analyticsCashflowSectionTitle => 'Flussi di cassa & Proiezione 12 Mesi';

  @override
  String get analyticsDonutDeselectHint => 'Tocca per deselezionare';

  @override
  String analyticsDonutOverviewSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie',
      one: '1 categoria',
    );
    return '$_temp0';
  }

  @override
  String get analyticsDonutOverviewTitle => 'Totale mensile';

  @override
  String analyticsDonutSelectedSubtitle(String percentage, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese',
      one: '1 spesa',
    );
    return '$percentage% • $_temp0';
  }

  @override
  String get analyticsEmptyAction => 'Aggiungi spesa';

  @override
  String get analyticsEmptyDescription =>
      'Aggiungi le tue spese ricorrenti per visualizzare la ripartizione dei costi e le proiezioni annuali.';

  @override
  String get analyticsEmptyTitle => 'Nessun dato analitico';

  @override
  String analyticsExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese',
      one: '1 spesa',
    );
    return '$_temp0';
  }

  @override
  String get analyticsModeAllTags => 'Tutti i tag';

  @override
  String get analyticsModePrimary => 'Solo categorie principali';

  @override
  String analyticsMomBaselineDiff(String amount) {
    return '$amount rispetto alla media';
  }

  @override
  String analyticsMomEqualLabel(String previousMonth) {
    return 'In linea con $previousMonth';
  }

  @override
  String analyticsMomHigherLabel(String amount, String percentage, String previousMonth) {
    return '+$amount ($percentage% vs $previousMonth)';
  }

  @override
  String analyticsMomLowerLabel(String amount, String percentage, String previousMonth) {
    return '-$amount ($percentage% vs $previousMonth)';
  }

  @override
  String get analyticsMonthlyTotalLabel => 'Totale mensile ricorrente';

  @override
  String get analyticsPeakDriversTitle => 'Scadenze periodiche del mese';

  @override
  String analyticsPercentageLabel(String percentage) {
    return '$percentage% del totale';
  }

  @override
  String get analyticsPrimaryDescription =>
      'Ogni spesa è attribuita al 100% alla propria categoria principale.';

  @override
  String get analyticsTitle => 'Analisi';

  @override
  String get analyticsTopCategoryLabel => 'Categoria di spesa maggiore';

  @override
  String get analyticsYearlyProjectionHelp =>
      'Stima della spesa annua basata sul totale mensile corrente moltiplicato per 12 mesi';

  @override
  String get analyticsYearlyProjectionLabel => 'Proiezione annuale';

  @override
  String get appTitle => 'AlNetto';

  @override
  String get authErrorAccountUnavailable =>
      'Impossibile accedere con questo account Google. Verifica l\'account e riprova.';

  @override
  String get authErrorConfiguration =>
      'Configurazione di Google Sign-In non valida su questo dispositivo. Riprova più tardi.';

  @override
  String get authErrorNetwork =>
      'Connessione assente o instabile durante l\'accesso con Google. Riprova tra poco.';

  @override
  String get authErrorRequiresRecentLogin =>
      'Per motivi di sicurezza, verifica nuovamente il tuo account Google prima di eliminare definitivamente l\'account.';

  @override
  String get authErrorUnknown => 'Accesso con Google non riuscito. Riprova.';

  @override
  String get authLinkClearAndStartFreshAction => 'Rimuovi dati locali e procedi';

  @override
  String get authLinkKeepAndMergeAction => 'Mantieni e collega i dati locali';

  @override
  String authLinkLocalDataDescription(String email) {
    return 'Prima di collegare l\'account $email, scegli come gestire i dati attualmente salvati in locale su questo dispositivo.';
  }

  @override
  String get authLinkLocalDataTitle => 'Dati locali presenti sul dispositivo';

  @override
  String get authLinkLocalSummaryAdditional =>
      'Sono inoltre configurati reddito mensile o categorie personalizzate.';

  @override
  String authLinkLocalSummaryExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese salvate in locale',
      one: '1 spesa salvata in locale',
      zero: 'Nessuna spesa salvata in locale',
    );
    return '$_temp0';
  }

  @override
  String authLinkSuccessSnackbar(String email) {
    return 'Account Google collegato: $email';
  }

  @override
  String authLinkSwitchAccountDescription(String previousEmail, String newEmail) {
    return 'I dati presenti su questo dispositivo appartenevano in precedenza a $previousEmail. Scegli se mantenerli e associarli a $newEmail oppure ripartire con un profilo locale pulito.';
  }

  @override
  String get authLinkSwitchAccountTitle => 'Cambio account Google rilevato';

  @override
  String get categoriesCustomEmptyState =>
      'Nessun tag secondario creato. Tocca \"Nuovo tag\" per aggiungere un ambito tematico (es. Casa, Auto, Lavoro).';

  @override
  String get categoriesDeleteConfirmAction => 'Elimina';

  @override
  String categoriesDeleteDialogMessage(String name) {
    return 'Sei sicuro di voler eliminare la categoria \"$name\"?';
  }

  @override
  String get categoriesDeleteDialogTitle => 'Eliminare la categoria?';

  @override
  String get categoriesHiddenBadge => 'Disattivato';

  @override
  String categoriesPillarCannotBeHiddenMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Questo pilastro non può essere disattivato perché è collegato a $count spese attive. Modifica o elimina le spese prima di disattivare il pilastro.',
      one: 'Questo pilastro non può essere disattivato perché è collegato a 1 spesa attiva. Modifica la spesa o attendi il suo termine prima di disattivare il pilastro.',
    );
    return '$_temp0';
  }

  @override
  String get categoriesPillarCannotBeHiddenTitle => 'Pilastro in uso';

  @override
  String categoriesPillarHiddenToast(String name) {
    return 'Categoria $name nascosta';
  }

  @override
  String categoriesPillarShownToast(String name) {
    return 'Categoria $name visibile';
  }

  @override
  String categoriesPresetCreatedToast(String name) {
    return 'Tag \"$name\" aggiunto';
  }

  @override
  String get categoriesQuickPresetsSubtitle =>
      'Tocca un contesto per aggiungerlo subito ai tuoi tag';

  @override
  String get categoriesQuickPresetsTitle => 'Tag consigliati';

  @override
  String get categoriesScreenAddAction => 'Nuova categoria';

  @override
  String get categoriesScreenEmptyDescription =>
      'Crea categorie personalizzate per organizzare le tue spese ricorrenti.';

  @override
  String get categoriesScreenEmptyTitle => 'Nessuna categoria';

  @override
  String get categoriesScreenTitle => 'Gestione categorie';

  @override
  String get categoriesSectionCustomSubtitle =>
      'Ambiti tematici personalizzati per raggruppare e filtrare le tue spese (il COSA)';

  @override
  String get categoriesSectionCustomTitle => 'Tag e Categorie Secondarie';

  @override
  String get categoriesSectionSystemSubtitle =>
      'Definiscono la natura contrattuale del pagamento (il COME) e sono immutabili';

  @override
  String get categoriesSectionSystemTitle => 'Categorie Principali';

  @override
  String get categoriesSystemBadge => 'Sistema';

  @override
  String get categoriesSystemImmutableTooltip =>
      'Categoria di sistema predefinita (non modificabile)';

  @override
  String get categoriesToggleVisibilityTooltip =>
      'Attiva o disattiva la visibilità di questo pilastro';

  @override
  String categoriesVisibilitySwitchSemantics(String categoryName) {
    return 'Visibilità categoria $categoryName';
  }

  @override
  String categoryBrandIconA11yLabel(String brand) {
    return 'Icona $brand';
  }

  @override
  String categoryColorLabel(String colorKey) {
    String _temp0 = intl.Intl.selectLogic(colorKey, {
      'emerald': 'Smeraldo',
      'indigo': 'Indaco',
      'amber': 'Ambra',
      'cyan': 'Ciano',
      'blue': 'Blu',
      'rose': 'Rosa',
      'purple': 'Viola',
      'teal': 'Verde acqua',
      'slate': 'Ardesia',
      'other': 'Colore',
    });
    return '$_temp0';
  }

  @override
  String get categoryEditorBrandColorAutomaticHint =>
      'Colore ufficiale del brand applicato automaticamente';

  @override
  String get categoryEditorCancelAction => 'Annulla';

  @override
  String get categoryEditorColorSection => 'Colore';

  @override
  String get categoryEditorEditTitle => 'Modifica categoria';

  @override
  String get categoryEditorIconSection => 'Icona';

  @override
  String get categoryEditorIconTabBrands => 'Brand';

  @override
  String get categoryEditorIconTabGeneral => 'Generali';

  @override
  String get categoryEditorNameDuplicate => 'Esiste già una categoria con questo nome.';

  @override
  String get categoryEditorNameLabel => 'Nome categoria';

  @override
  String get categoryEditorNameRequired => 'Il nome della categoria è obbligatorio.';

  @override
  String get categoryEditorNewTitle => 'Nuova categoria';

  @override
  String get categoryEditorSaveAction => 'Salva';

  @override
  String categoryIconLabel(String iconKey) {
    String _temp0 = intl.Intl.selectLogic(iconKey, {
      'home': 'Casa',
      'subscriptions': 'Abbonamenti',
      'directions_car': 'Auto',
      'bolt': 'Utenze',
      'account_balance': 'Banca',
      'fitness_center': 'Palestra',
      'health_and_safety': 'Assicurazione',
      'apartment': 'Appartamento',
      'smartphone': 'Smartphone',
      'tv': 'TV e streaming',
      'shopping_bag': 'Acquisti',
      'restaurant': 'Ristorazione',
      'play_circle': 'Media',
      'star': 'Preferiti',
      'school': 'Istruzione',
      'receipt_long': 'Tributi',
      'flight': 'Viaggi',
      'pets': 'Animali',
      'work': 'Lavoro',
      'wifi': 'Internet e Wi-Fi',
      'local_gas_station': 'Carburante',
      'credit_card': 'Carta di credito',
      'medical_services': 'Salute',
      'computer': 'Computer',
      'child_care': 'Infanzia',
      'water_drop': 'Acqua',
      'local_fire_department': 'Riscaldamento',
      'solar_power': 'Fotovoltaico',
      'delete_outline': 'Rifiuti',
      'router': 'Router',
      'two_wheeler': 'Moto',
      'pedal_bike': 'Bicicletta',
      'train': 'Treno',
      'directions_subway': 'Metropolitana',
      'local_parking': 'Parcheggio',
      'toll': 'Pedaggio',
      'payments': 'Pagamenti',
      'savings': 'Risparmi',
      'gavel': 'Legale',
      'shield': 'Protezione',
      'movie': 'Cinema',
      'music_note': 'Musica',
      'menu_book': 'Libri e riviste',
      'spa': 'Benessere',
      'local_laundry_service': 'Lavanderia',
      'sports_esports': 'Videogiochi',
      'phone_android': 'Telefonia mobile',
      'security': 'Sicurezza',
      'handyman': 'Manutenzione',
      'cleaning_services': 'Pulizie',
      'category': 'Categoria',
      'other': 'Categoria',
    });
    return '$_temp0';
  }

  @override
  String get categoryIconPickerSearchHint => 'Cerca icona...';

  @override
  String get categoryNameCare => 'Rette';

  @override
  String get categoryNameInstallments => 'Rateizzazioni';

  @override
  String get categoryNameInsurance => 'Assicurazioni';

  @override
  String get categoryNameLeases => 'Canoni';

  @override
  String get categoryNameLoans => 'Finanziamenti';

  @override
  String get categoryNameSubscriptions => 'Abbonamenti';

  @override
  String get categoryNameTaxes => 'Tributi';

  @override
  String get categoryNameUtilities => 'Utenze';

  @override
  String get categorySubtitleCare => 'Asili nido, rette scolastiche, mense e strutture di cura/RSA';

  @override
  String get categorySubtitleInstallments =>
      'Acquisti dilazionati a rate brevi e Buy Now Pay Later';

  @override
  String get categorySubtitleInsurance => 'Polizze per veicoli, casa, salute, vita e tutela legale';

  @override
  String get categorySubtitleLeases => 'Affitti di immobili, locazioni e noleggi a lungo termine';

  @override
  String get categorySubtitleLoans => 'Mutui ipotecari, prestiti personali e debiti bancari';

  @override
  String get categorySubtitleSubscriptions =>
      'Servizi digitali, streaming, software, palestre e club';

  @override
  String get categorySubtitleTaxes => 'Tasse periodiche, bollo auto, imposte e quote ordini/albi';

  @override
  String get categorySubtitleUtilities =>
      'Forniture energetiche, acqua, telefonia, fibra e condominio';

  @override
  String commonActionCountdown(String action, int seconds) {
    return '$action (${seconds}s)';
  }

  @override
  String get commonActionFailedSnackbar => 'Operazione non riuscita. Riprova.';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonClose => 'Chiudi';

  @override
  String get commonDecrement => 'Decrementa';

  @override
  String get commonIncrement => 'Incrementa';

  @override
  String get commonLoadErrorDescription =>
      'Si è verificato un problema imprevisto. Riprova tra un momento.';

  @override
  String get commonLoadErrorTitle => 'Impossibile caricare i dati';

  @override
  String get commonRetryAction => 'Riprova';

  @override
  String get commonUndo => 'Annulla';

  @override
  String get contractChangeFixTypoSubtitle =>
      'Rettifica retroattivamente un refuso o un errore di digitazione.';

  @override
  String get contractChangeFixTypoTitle => 'Correggi un errore';

  @override
  String get contractChangeNewRateSubtitle =>
      'Conserva lo storico passato intatto al centesimo. La nuova tariffa decorre dal 1° del mese corrente.';

  @override
  String get contractChangeNewRateTitle => 'Nuova tariffa da oggi (Consigliato)';

  @override
  String get contractChangeSheetSubtitle =>
      'Hai modificato le condizioni finanziarie di una spesa con scadenze pregresse consolidate.';

  @override
  String get contractChangeSheetTitle => 'Modifica condizioni contrattuali';

  @override
  String get dashboardAddFirstExpenseAction => 'Aggiungi prima spesa';

  @override
  String get dashboardBaseSalaryLabel => 'Stipendio base';

  @override
  String get dashboardCashFlowExpensesLabel => 'Uscite del mese';

  @override
  String get dashboardContinuousExpense => 'Spesa continuativa';

  @override
  String dashboardContinuousInfinityEveryNMonths(int months) {
    return '∞ Ogni $months mesi';
  }

  @override
  String get dashboardContinuousInfinityMonthly => '∞ Mensile';

  @override
  String get dashboardContinuousInfinityWeekly => '∞ Settimanale';

  @override
  String get dashboardContinuousInfinityYearly => '∞ Annuale';

  @override
  String get dashboardDebitedThisMonthLabel => 'Già addebitati';

  @override
  String get dashboardDebitsCompletionLabel => 'Progresso mensile';

  @override
  String dashboardDebitsCompletionValue(String debited, String total, int percentage) {
    return '$debited di $total ($percentage%)';
  }

  @override
  String get dashboardDisplayModeA11yLabel => 'Modalità di calcolo dashboard';

  @override
  String dashboardDueDateFormatted(String date) {
    return 'Addebito il $date';
  }

  @override
  String get dashboardDueDateToday => 'Oggi';

  @override
  String get dashboardDueDateTomorrow => 'Domani';

  @override
  String get dashboardEditIncomeAction => 'Modifica entrata';

  @override
  String get dashboardEmptyExpensesDescription =>
      'Aggiungi le tue spese fisse, bollette e abbonamenti per calcolare il tuo netto mensile.';

  @override
  String get dashboardEmptyExpensesTitle => 'Nessuna spesa registrata';

  @override
  String get dashboardErrorRetryAction => 'Ricarica';

  @override
  String get dashboardErrorTitle => 'Impossibile caricare la dashboard';

  @override
  String get dashboardFixedExpensesLabel => 'Costi fissi';

  @override
  String get dashboardIncomeOverrideBadge => 'Variata';

  @override
  String get dashboardInsightAddFirst => 'Aggiungi la tua prima spesa per monitorare le scadenze.';

  @override
  String get dashboardInsightAllDebited => 'Tutti gli addebiti del mese completati';

  @override
  String get dashboardInsightAllDebitedSub => 'Nessun ulteriore prelievo previsto per questo mese.';

  @override
  String get dashboardInsightDueToday => '1 spesa in scadenza oggi';

  @override
  String get dashboardInsightDueTomorrow => '1 spesa in scadenza domani';

  @override
  String dashboardInsightNextDebit(String amount, String date, String title) {
    return 'Prossimo addebito: $amount il $date ($title)';
  }

  @override
  String get dashboardInsightNoExpenses => 'Nessuna spesa fissa attiva al momento';

  @override
  String dashboardInsightUpcomingDays(int days) {
    return 'Nessuna spesa nei prossimi $days giorni';
  }

  @override
  String dashboardInstallmentProgress(int completed, int total) {
    return 'Rata $completed di $total';
  }

  @override
  String get dashboardModeAccrual => 'Spalmato (Media)';

  @override
  String get dashboardModeAccrualDescription => 'Media mensile normalizzata';

  @override
  String get dashboardModeCashFlow => 'Cassa Mese';

  @override
  String get dashboardModeCashFlowDescription => 'Esborso effettivo del mese';

  @override
  String get dashboardMonthCapsuleCurrent => 'Torna al mese corrente';

  @override
  String get dashboardMonthCapsuleNext => 'Mese successivo';

  @override
  String get dashboardMonthCapsulePrev => 'Mese precedente';

  @override
  String get dashboardMonthlyIncomeLabel => 'Entrata Mese';

  @override
  String get dashboardMonthlyTotalLabel => 'Totale uscite fisse mensili';

  @override
  String dashboardNetMarginAvailable(String amount) {
    return '$amount disponibili';
  }

  @override
  String get dashboardNetMarginLabel => 'Margine netto';

  @override
  String get dashboardNewExpenseFab => 'Nuova spesa';

  @override
  String get dashboardNoIncomeDescription =>
      'Imposta il tuo stipendio netto mensile per scoprire quanto ti resta Al Netto dopo le spese fisse.';

  @override
  String get dashboardNoIncomeTitle => 'Nessun dato sulle entrate';

  @override
  String get dashboardNoUpcomingInWindowDescription =>
      'Tutte le tue spese attive scadono oltre questa finestra.';

  @override
  String dashboardNoUpcomingInWindowNextExpense(String title, String amount, String date) {
    return 'Prossimo addebito: $title ($amount) il $date.';
  }

  @override
  String dashboardNoUpcomingInWindowTitle(int days) {
    return 'Nessuna scadenza nei prossimi $days giorni';
  }

  @override
  String get dashboardNoUpcomingMonthDescription =>
      'Tutte le spese registrate sono in pausa o concluse in questo periodo.';

  @override
  String get dashboardNoUpcomingMonthTitle => 'Nessun addebito attivo questo mese';

  @override
  String dashboardPendingToDebit(String amount) {
    return '$amount da addebitare';
  }

  @override
  String dashboardPeriodSuffixEveryNMonths(int months) {
    return '/ ${months}m';
  }

  @override
  String get dashboardPeriodSuffixMonthly => '/ mese';

  @override
  String get dashboardPeriodSuffixWeekly => '/ sett';

  @override
  String get dashboardPeriodSuffixYearly => '/ anno';

  @override
  String get dashboardRemainingThisMonthLabel => 'Ancora da addebitare';

  @override
  String get dashboardSafeToSpendSubtitle => 'Capienza di spesa libera';

  @override
  String get dashboardSafeToSpendTitle => 'Al Netto per te';

  @override
  String get dashboardScheduledFixedExpensesTitle => 'Uscite fisse programmate';

  @override
  String get dashboardSetIncomeAction => 'Imposta stipendio';

  @override
  String get dashboardStatusComfortable => 'Nel limite';

  @override
  String get dashboardStatusConstrained => 'Margine ridotto';

  @override
  String get dashboardStatusDeficit => 'Disavanzo';

  @override
  String dashboardUpcomingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese',
      one: '1 spesa',
      zero: 'Nessuna spesa',
    );
    return '$_temp0';
  }

  @override
  String dashboardUpcomingHeaderSummary(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count · $total',
      one: '1 · $total',
    );
    return '$_temp0';
  }

  @override
  String get dashboardUpcomingTitle => 'Prossime scadenze';

  @override
  String dashboardUpcomingWindowA11yLabel(int days) {
    return 'Mostra scadenze nei prossimi $days giorni';
  }

  @override
  String dashboardUpcomingWindowDayShort(int days) {
    return '${days}g';
  }

  @override
  String get dashboardViewAllExpensesAction => 'Vedi tutte';

  @override
  String get dataExportCsvSubtitle =>
      'Compatibile con qualsiasi foglio di calcolo, codifica UTF-8 BOM';

  @override
  String get dataExportCsvTitle => 'Tabella CSV standard (.csv)';

  @override
  String get dataExportDownloadTemplate => 'Scarica Template Standard';

  @override
  String get dataExportExcelSubtitle =>
      'Multi-tab con riepilogo per pilastro ed elenco completo delle spese';

  @override
  String get dataExportExcelTitle => 'Foglio Excel / Fogli Google (.xlsx)';

  @override
  String get dataExportJsonSubtitle =>
      'Fedeltà 100% di categorie, profilo, entrate e spese per ripristino o trasferimento';

  @override
  String get dataExportJsonTitle => 'Backup completo AlNetto (.json)';

  @override
  String get dataExportSubtitle =>
      'Scegli il formato desiderato per esportare o analizzare le tue spese';

  @override
  String get dataExportTemplateCsv => 'Template CSV (.csv)';

  @override
  String get dataExportTemplateXlsx => 'Template Excel (.xlsx)';

  @override
  String get dataExportTitle => 'Esporta dati e spese';

  @override
  String get dataImportAiProBadge => 'AI Smart Import · In arrivo con PRO';

  @override
  String get dataImportAiProDescription =>
      'In arrivo con AlNetto PRO: carica qualsiasi file CSV o Excel anche disordinato e l\'AI convertirà le spese al volo. Tocca per l\'accesso anticipato.';

  @override
  String get dataImportDeselectAll => 'Deseleziona tutte';

  @override
  String get dataImportDownloadTemplateNotice =>
      'Vuoi compilare le tue spese offline? Scarica il nostro template gratuito.';

  @override
  String get dataImportErrorAiFailed =>
      'Conversione AI non riuscita. Verifica la connessione e riprova.';

  @override
  String get dataImportErrorAiInvalidResponse =>
      'Risposta AI non valida. Riprova o usa il template AlNetto.';

  @override
  String get dataImportErrorAiNoExpenses =>
      'Nessuna spesa ricorrente individuata nel file selezionato.';

  @override
  String get dataImportErrorAiUnavailable => 'L\'importazione AI non è disponibile al momento.';

  @override
  String get dataImportErrorCommitFailed => 'Errore durante il salvataggio delle spese importate.';

  @override
  String get dataImportErrorEmptyWorkbook => 'Il file Excel selezionato è vuoto.';

  @override
  String get dataImportErrorFileTooLarge =>
      'Il file supera la dimensione massima consentita (10 MB).';

  @override
  String get dataImportErrorGeneric => 'Impossibile importare il file selezionato.';

  @override
  String get dataImportErrorInvalidExcel =>
      'Impossibile leggere il file Excel. Verifica che non sia danneggiato.';

  @override
  String get dataImportErrorInvalidJson => 'Il file JSON non è valido o è danneggiato.';

  @override
  String get dataImportErrorNoJsonExpenses => 'Nessuna spesa valida trovata nel file JSON.';

  @override
  String get dataImportErrorNoRows => 'Nessuna riga di dati trovata nel foglio di calcolo.';

  @override
  String get dataImportPasteConfirmAction => 'Analizza';

  @override
  String get dataImportPasteDialogHint =>
      'Incolla righe CSV, testo da foglio di calcolo o backup JSON...';

  @override
  String get dataImportPasteTextAction => 'Incolla testo diretto';

  @override
  String get dataImportPickFileAction => 'Seleziona file (.xlsx, .csv, .json)';

  @override
  String get dataImportProGateMessage =>
      'Questo file ha una struttura libera: l\'importazione automatica con AI è in arrivo con AlNetto PRO. Iscriviti per l\'accesso anticipato oppure usa subito il template standard gratuito.';

  @override
  String get dataImportProGateTitle => 'In arrivo con AlNetto PRO';

  @override
  String dataImportReviewCommitAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese',
      one: '1 spesa',
    );
    return 'Importa $_temp0';
  }

  @override
  String dataImportReviewDetected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese individuate',
      one: '1 spesa individuata',
    );
    return '$_temp0';
  }

  @override
  String get dataImportReviewSourceAi => 'Convertito con AI (PRO)';

  @override
  String get dataImportReviewSourceStandard => 'Formato Standard AlNetto';

  @override
  String get dataImportReviewSourceTemplate => 'Template AlNetto (Arricchito)';

  @override
  String get dataImportReviewTitle => 'Revisione spese da importare';

  @override
  String dataImportReviewTotalCommitment(String amount) {
    return 'Totale mensile: $amount';
  }

  @override
  String get dataImportSelectAll => 'Seleziona tutte';

  @override
  String dataImportSelectedCandidatesCount(int selected, int total) {
    return '$selected su $total selezionate';
  }

  @override
  String get dataImportSubtitle =>
      'Carica un backup AlNetto, un foglio standard o qualsiasi file Excel/CSV con l\'AI';

  @override
  String dataImportSuccessSnackbar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese aggiunte',
      one: '1 spesa aggiunta',
    );
    return 'Importazione completata: $_temp0!';
  }

  @override
  String get dataImportTitle => 'Importa dati e spese';

  @override
  String get expenseDetailBackAction => 'Torna alle spese';

  @override
  String get expenseDetailDeleteAction => 'Elimina';

  @override
  String get expenseDetailDeleteConfirmAction => 'Elimina spesa';

  @override
  String get expenseDetailDeleteConfirmMessage =>
      'Sei sicuro di voler eliminare questa spesa? L\'operazione è irreversibile e rimuoverà definitivamente la voce dal database.';

  @override
  String get expenseDetailDeleteConfirmTitle => 'Eliminare spesa?';

  @override
  String get expenseDetailDeletePermanentConfirm => 'Elimina definitivamente';

  @override
  String get expenseDetailDeleteWarningMessage =>
      'Attenzione: eliminare questa spesa cancellerà per sempre tutti i dati e i grafici dei mesi passati. Se hai solo disdetto il servizio, usa invece \'Termina contratto\'.';

  @override
  String get expenseDetailDeleteWarningTitle => 'Eliminazione definitiva';

  @override
  String get expenseDetailDeletedToast => 'Spesa eliminata';

  @override
  String get expenseDetailEditAction => 'Modifica';

  @override
  String get expenseDetailEndedBanner =>
      'Contratto terminato: non concorre più alle uscite correnti o future, ma lo storico dei mesi passati resta conservato.';

  @override
  String get expenseDetailIndefinite => 'A tempo indeterminato';

  @override
  String get expenseDetailInstallmentPlanTitle => 'Piano rateale';

  @override
  String get expenseDetailInstallmentsCompletedLabel => 'Rate pagate';

  @override
  String get expenseDetailInstallmentsRemainingLabel => 'Rate rimanenti';

  @override
  String get expenseDetailMonthlyEquivalentLabel => 'Equivalente mensile';

  @override
  String get expenseDetailNextDueDateLabel => 'Prossima scadenza';

  @override
  String get expenseDetailNoDueDate => 'Nessuna scadenza programmata';

  @override
  String get expenseDetailNotFound => 'Spesa non trovata';

  @override
  String get expenseDetailNotFoundDesc =>
      'La spesa richiesta non esiste più o è stata rimossa dall\'archivio.';

  @override
  String get expenseDetailNotesLabel => 'Note';

  @override
  String get expenseDetailPauseAction => 'Metti in pausa';

  @override
  String get expenseDetailPauseConfirm => 'Conferma pausa';

  @override
  String get expenseDetailPauseDateLabel => 'Data di riattivazione (opzionale)';

  @override
  String get expenseDetailPauseIndefinite => 'A tempo indeterminato';

  @override
  String get expenseDetailPauseScheduled => 'Fino a una data specifica';

  @override
  String get expenseDetailPauseSheetSubtitle =>
      'Sospende i pagamenti futuri senza cancellare la memoria dei mesi in cui la spesa era attiva ed è stata pagata.';

  @override
  String get expenseDetailPauseSheetTitle => 'Metti in pausa spesa';

  @override
  String get expenseDetailPausedBanner =>
      'Spesa temporaneamente sospesa: non concorre al calcolo delle prossime scadenze.';

  @override
  String get expenseDetailPausedToast => 'Spesa messa in pausa';

  @override
  String get expenseDetailPrimaryCategoryLabel => 'Categoria principale';

  @override
  String get expenseDetailRecurrenceLabel => 'Cadenza ricorrenza';

  @override
  String expenseDetailReminderActive(int daysBefore, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      daysBefore,
      locale: localeName,
      other: '$daysBefore giorni prima',
      one: '1 giorno prima',
      zero: 'il giorno stesso',
    );
    return 'Promemoria attivo ($_temp0 alle $time)';
  }

  @override
  String get expenseDetailReminderDisabled => 'Promemoria disattivato per questa spesa';

  @override
  String get expenseDetailReminderToggledActiveToast => 'Promemoria attivato per questa spesa';

  @override
  String get expenseDetailReminderToggledDisabledToast => 'Promemoria disattivato per questa spesa';

  @override
  String get expenseDetailResumeAction => 'Riprendi spesa';

  @override
  String get expenseDetailResumedToast => 'Spesa riattivata';

  @override
  String get expenseDetailSecondaryTagsLabel => 'Tag secondari';

  @override
  String get expenseDetailSingleChargeLabel => 'Singolo addebito';

  @override
  String get expenseDetailTerminateAction => 'Termina contratto';

  @override
  String get expenseDetailTerminateConfirm => 'Termina contratto';

  @override
  String get expenseDetailTerminateDialogMessage =>
      'La spesa verrà archiviata: non sarà più conteggiata nelle uscite correnti o future, ma lo storico dei mesi passati rimarrà perfettamente conservato.';

  @override
  String get expenseDetailTerminateDialogTitle => 'Vuoi terminare questo contratto?';

  @override
  String get expenseDetailTerminatedToast => 'Contratto terminato e archiviato';

  @override
  String get expenseDetailTitle => 'Dettaglio spesa';

  @override
  String get expenseDetailTotalContractAmountLabel => 'Totale impegno contrattuale';

  @override
  String get expenseDetailUpdateBillAction => 'Aggiorna ultima bolletta';

  @override
  String get expenseDetailValidityPeriodLabel => 'Periodo di validità contrattuale';

  @override
  String get expenseDetailVariableBillSubtitle =>
      'La disponibilità Al Netto adotta la stima media, mentre il flusso di cassa contabilizza la bolletta effettiva.';

  @override
  String get expenseDetailVariableBillTitle => 'Spesa a importo variabile';

  @override
  String get expenseDetailVariableLastBillLabel => 'Ultima bolletta registrata';

  @override
  String get expenseDetailVariableNoBillLabel => 'Nessuna bolletta registrata per questo periodo';

  @override
  String get expenseFormAddSecondaryTagAction => 'Nuovo tag';

  @override
  String get expenseFormAmountEstimateLabel => 'Stima media di riferimento';

  @override
  String get expenseFormAmountHint => '0,00 €';

  @override
  String get expenseFormAmountInvalid => 'Inserisci un importo valido maggiore di zero';

  @override
  String get expenseFormAmountLabel => 'Importo per addebito';

  @override
  String get expenseFormAmountTooHigh => 'L\'importo massimo consentito è 999.999,99 €';

  @override
  String get expenseFormContinuousInfoBanner =>
      'Nessun termine finale. L\'importo verrà conteggiato mensilmente nelle spese fisse fino a eventuale disattivazione manuale.';

  @override
  String get expenseFormContinuousYearlyCostLabel => 'Costo stimato annuo';

  @override
  String get expenseFormCreatedToast => 'Spesa creata con successo';

  @override
  String expenseFormDebitDayA11yLabel(int day) {
    return 'Giorno $day del mese';
  }

  @override
  String get expenseFormDebitDayLabel => 'Giorno di addebito';

  @override
  String get expenseFormDebitMonthLabel => 'Mese di addebito';

  @override
  String get expenseFormDebitWeekdayLabel => 'Giorno della settimana';

  @override
  String get expenseFormDirectInstallmentsDialogAction => 'Conferma';

  @override
  String get expenseFormDirectInstallmentsDialogTitle => 'Imposta numero di rate';

  @override
  String get expenseFormDiscardCancel => 'Continua a modificare';

  @override
  String get expenseFormDiscardConfirm => 'Esci senza salvare';

  @override
  String get expenseFormDiscardMessage =>
      'Hai apportato modifiche non salvate. Vuoi uscire senza salvare?';

  @override
  String get expenseFormDiscardTitle => 'Modifiche non salvate';

  @override
  String get expenseFormDurationContinuous => 'Spesa continuativa';

  @override
  String get expenseFormDurationContinuousHint => 'Senza scadenza, attiva fino a disattivazione';

  @override
  String get expenseFormDurationTerminated => 'Durata determinata';

  @override
  String get expenseFormDurationTerminatedHint => 'Rate con scadenza pianificata';

  @override
  String get expenseFormDurationTypeLabel => 'Tipologia di durata';

  @override
  String get expenseFormEditTitle => 'Modifica spesa';

  @override
  String get expenseFormEndDateClear => 'Rimuovi scadenza';

  @override
  String get expenseFormEndDateInvalid => 'La data di fine non può precedere la data di inizio';

  @override
  String get expenseFormEndDateLabel => 'Data fine o ultima rata (opzionale)';

  @override
  String get expenseFormEstimatedEndDateLabel => 'Estinzione stimata';

  @override
  String get expenseFormIconPickerTooltip => 'Cambia icona spesa';

  @override
  String get expenseFormIconProTooltip => 'Personalizza icona spesa con AlNetto PRO';

  @override
  String get expenseFormInstallmentsCountLabel => 'Numero complessivo di rate';

  @override
  String expenseFormInstallmentsCountPlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rate',
      one: '1 rata',
    );
    return '$_temp0';
  }

  @override
  String get expenseFormInstallmentsUnitMonths => 'Mesi';

  @override
  String get expenseFormInstallmentsUnitYears => 'Anni';

  @override
  String expenseFormIntervalMonthsPlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi',
      one: '1 mese',
    );
    return '$_temp0';
  }

  @override
  String get expenseFormNewTitle => 'Nuova spesa';

  @override
  String get expenseFormNoCategorySelected => 'Seleziona una categoria principale';

  @override
  String get expenseFormNoSecondaryTagsHint =>
      'Nessun tag secondario creato. Aggiungine uno per organizzare meglio le tue spese.';

  @override
  String get expenseFormNotesHint => 'Aggiungi un promemoria o un dettaglio utile...';

  @override
  String get expenseFormNotesLabel => 'Note (opzionale)';

  @override
  String get expenseFormPreviewSectionTitle => 'Riepilogo calcolato in tempo reale';

  @override
  String get expenseFormPrimaryCategorySectionTitle => 'Categoria principale (obbligatoria)';

  @override
  String get expenseFormQuickAmountPresetsLabel => 'Scelte rapide';

  @override
  String get expenseFormRecurrenceDayOfMonth => 'Giorno del mese';

  @override
  String get expenseFormRecurrenceDayOfWeek => 'Giorno della settimana';

  @override
  String get expenseFormRecurrenceEveryNMonths => 'Ogni N mesi';

  @override
  String get expenseFormRecurrenceIntervalMonths => 'Intervallo (mesi)';

  @override
  String get expenseFormRecurrenceMonthOfYear => 'Mese dell\'anno';

  @override
  String get expenseFormRecurrenceMonthly => 'Mensile';

  @override
  String get expenseFormRecurrenceSectionTitle => 'Cadenza ricorrenza';

  @override
  String get expenseFormRecurrenceWeekly => 'Settimanale';

  @override
  String get expenseFormRecurrenceYearly => 'Annuale';

  @override
  String get expenseFormReminderGloballyDisabled =>
      'I promemoria sono disattivati nelle Impostazioni';

  @override
  String get expenseFormReminderLabel => 'Promemoria scadenza';

  @override
  String get expenseFormReminderSubtitle => 'Avvisami prima del rinnovo o dell\'addebito';

  @override
  String get expenseFormSaveAction => 'Salva spesa';

  @override
  String get expenseFormSaveError =>
      'Impossibile salvare la spesa. Controlla i dati inseriti e riprova.';

  @override
  String get expenseFormSecondaryCategoriesSectionTitle => 'Tag e categorie secondarie (opzionali)';

  @override
  String get expenseFormSmartSuggestionsLabel => 'Suggerimenti smart';

  @override
  String get expenseFormStartDateLabel => 'Data primo addebito';

  @override
  String get expenseFormTitleHint => 'Es. Affitto, Netflix, Enel, Mutuo...';

  @override
  String get expenseFormTitleLabel => 'Titolo della spesa';

  @override
  String get expenseFormTitleRequired => 'Il titolo della spesa è obbligatorio';

  @override
  String get expenseFormTotalFinancingLabel => 'Totale finanziamento';

  @override
  String get expenseFormUpdatedToast => 'Spesa aggiornata con successo';

  @override
  String get expenseFormValidationAmountAnnouncement =>
      'Inserisci un importo valido per continuare';

  @override
  String get expenseFormValidationTitleAnnouncement =>
      'Inserisci il nome della spesa per continuare';

  @override
  String get expenseFormVariableAmountHint =>
      'L\'importo inserito è la stima media mensile. Potrai aggiornare le bollette effettive per tracciare il cashflow reale.';

  @override
  String get expenseFormVariableAmountLabel => 'Spesa o utenza a importo variabile';

  @override
  String expenseFormYearsPlural(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni',
      one: '1 anno',
    );
    return '$_temp0';
  }

  @override
  String get expenseIconPickerAutoOption => 'Automatica';

  @override
  String get expenseIconPickerAutoSubtitle => 'Rileva automaticamente dal nome della spesa';

  @override
  String get expenseIconPickerNoneOption => 'Usa icona categoria';

  @override
  String get expenseIconPickerNoneSubtitle => 'Mostra sempre l\'icona della categoria primaria';

  @override
  String get expenseIconPickerSearchHint => 'Cerca brand o icona...';

  @override
  String get expenseIconPickerTitle => 'Icona della spesa';

  @override
  String get expenseQuickActionsDetails => 'Vedi dettagli';

  @override
  String get expenseQuickActionsEdit => 'Modifica spesa';

  @override
  String get expenseQuickActionsLongPressHint => 'Tieni premuto per azioni rapide';

  @override
  String get expenseQuickActionsPause => 'Metti in pausa';

  @override
  String get expenseQuickActionsResume => 'Riprendi spesa';

  @override
  String get expenseQuickActionsTitle => 'Azioni rapide';

  @override
  String get expenseQuickActionsUpdateBill => 'Aggiorna ultima bolletta';

  @override
  String get expenseTileEndedBadge => 'Terminato';

  @override
  String expenseTileLastBilledBadge(String amount) {
    return 'Ultima: $amount';
  }

  @override
  String get expenseTilePausedBadge => 'In pausa';

  @override
  String get expenseTileVariableBadge => 'Variabile';

  @override
  String expensesCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese',
      one: '1 spesa',
      zero: 'Nessuna spesa',
    );
    return '$_temp0';
  }

  @override
  String get expensesEmptyAction => 'Aggiungi spesa';

  @override
  String get expensesEmptySubtitle =>
      'Aggiungi la tua prima spesa ricorrente per iniziare a monitorare le uscite fisse.';

  @override
  String get expensesEmptyTitle => 'Nessuna spesa registrata';

  @override
  String get expensesErrorTitle => 'Impossibile caricare le spese';

  @override
  String get expensesFilterActive => 'Attive';

  @override
  String get expensesFilterActiveLabel => 'Filtri attivi:';

  @override
  String get expensesFilterAll => 'Tutte';

  @override
  String get expensesFilterAllCategories => 'Tutte le categorie';

  @override
  String get expensesFilterApplyAction => 'Applica filtri';

  @override
  String get expensesFilterButtonTooltip => 'Filtra spese';

  @override
  String get expensesFilterEnded => 'Terminate';

  @override
  String get expensesFilterNoSecondaryTags => 'Nessun tag secondario creato';

  @override
  String get expensesFilterPaused => 'In pausa';

  @override
  String get expensesFilterPrimarySectionTitle => 'Categorie Principali';

  @override
  String get expensesFilterReset => 'Reimposta';

  @override
  String get expensesFilterSecondarySectionTitle => 'Tag secondari';

  @override
  String get expensesFilterSheetTitle => 'Filtri';

  @override
  String expensesFilterStatusPrefix(String status) {
    return 'Stato: $status';
  }

  @override
  String get expensesFilterStatusSectionTitle => 'Stato';

  @override
  String get expensesHeaderEndedMonthlyTotal => 'Totale mensile concluso';

  @override
  String get expensesHeaderMonthlyTotal => 'Totale mensile attivo';

  @override
  String get expensesHeaderPausedMonthlyTotal => 'Totale mensile in pausa';

  @override
  String expensesInstallmentProgress(int current, int total) {
    return 'Rata $current di $total';
  }

  @override
  String get expensesNewAction => 'Nuova spesa';

  @override
  String get expensesNoResultsSubtitle =>
      'Nessuna spesa corrisponde ai filtri o alla ricerca impostata.';

  @override
  String get expensesNoResultsTitle => 'Nessun risultato trovato';

  @override
  String get expensesSearchClearTooltip => 'Cancella ricerca';

  @override
  String get expensesSearchPlaceholder => 'Cerca per titolo o note...';

  @override
  String get expensesSortAmountAsc => 'Importo crescente';

  @override
  String get expensesSortAmountDesc => 'Importo decrescente';

  @override
  String get expensesSortNextDueDate => 'Prossima scadenza';

  @override
  String expensesSortPrefix(String order) {
    return 'Ordine: $order';
  }

  @override
  String get expensesSortSectionTitle => 'Ordinamento';

  @override
  String get expensesSortTitleAsc => 'Nome (A-Z)';

  @override
  String get failureCategoryCannotBeHidden =>
      'Impossibile disattivare la categoria: sono presenti spese attive collegate.';

  @override
  String failureCategoryCannotBeHiddenWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile disattivare la categoria: sono presenti $count spese attive collegate.',
      one: 'Impossibile disattivare la categoria: è presente 1 spesa attiva collegata.',
    );
    return '$_temp0';
  }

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
  String failureCategoryNameAlreadyExists(String name) {
    return 'Esiste già una categoria chiamata \"$name\".';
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
  String get failureSystemCategoryImmutable =>
      'Le categorie principali di sistema non possono essere modificate o eliminate.';

  @override
  String failureUnexpected(String message) {
    return 'Si è verificato un errore imprevisto: $message.';
  }

  @override
  String get homeOpenShowcaseButton => 'Esplora Design System';

  @override
  String get homeWidgetAddExpenseTooltip => 'Aggiungi spesa';

  @override
  String get homeWidgetBudgetLabel => 'Entrata mensile';

  @override
  String get homeWidgetEmptyBudget => 'Nessuna entrata impostata';

  @override
  String get homeWidgetEmptyExpenses => 'Nessuna spesa attiva';

  @override
  String get homeWidgetExpensesLabel => 'Spese mensili';

  @override
  String get homeWidgetExpensesPrefix => 'Spese';

  @override
  String get homeWidgetModeAccrualLabel => 'Spalmato';

  @override
  String get homeWidgetModeAccrualShort => 'Spalmato';

  @override
  String get homeWidgetModeCashFlowLabel => 'Cassa mese';

  @override
  String get homeWidgetModeCashFlowShort => 'Cassa';

  @override
  String get homeWidgetNextDueLabel => 'Prossima scadenza';

  @override
  String get homeWidgetNoUpcomingExpense => 'Nessuna spesa imminente';

  @override
  String get homeWidgetRemainingLabel => 'Al Netto';

  @override
  String get homeWidgetStatusNearLimit => 'Vicino al limite';

  @override
  String get homeWidgetStatusNoBudget => 'Nessuna entrata';

  @override
  String get homeWidgetStatusOverBudget => 'In disavanzo';

  @override
  String get homeWidgetStatusUnderBudget => 'Nel limite';

  @override
  String get incomeOverrideAmountHint => '0,00 €';

  @override
  String get incomeOverrideAmountLabel => 'Importo entrata mese';

  @override
  String incomeOverrideBaseInfo(String amount) {
    return 'Stipendio base: $amount';
  }

  @override
  String get incomeOverrideNoBaseInfo => 'Nessuno stipendio base configurato nelle impostazioni';

  @override
  String get incomeOverrideNotesHint => 'es. Tredicesima, premio di produzione';

  @override
  String get incomeOverrideNotesLabel => 'Note (facoltative)';

  @override
  String get incomeOverrideResetAction => 'Ripristina stipendio base';

  @override
  String get incomeOverrideSaveAction => 'Salva per questo mese';

  @override
  String get incomeOverrideSheetSubtitle =>
      'Imposta un\'entrata eccezionale per questo mese (es. 13esima, premio, straordinari).';

  @override
  String incomeOverrideSheetTitle(String month) {
    return 'Entrata di $month';
  }

  @override
  String get legalDataDeletion => 'Eliminazione dati e account';

  @override
  String get legalOpenLinkError =>
      'Impossibile aprire il link. Verifica la connessione o il browser predefinito.';

  @override
  String get legalPrivacyPolicy => 'Informativa Privacy';

  @override
  String get legalTermsOfService => 'Termini di Servizio';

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

  @override
  String get privacyConsentAnalyticsSubtitle =>
      'Misura quali funzioni sono più utili, senza importi, titoli spesa o ID pubblicitari. Attiva automaticamente anche la diagnostica crash.';

  @override
  String get privacyConsentAnalyticsTitle => 'Statistiche di utilizzo anonime';

  @override
  String get privacyConsentConfirmAction => 'Salva preferenze';

  @override
  String get privacyConsentCrashlyticsSubtitle =>
      'Invia report tecnici anonimi in caso di errori imprevisti per correggere i bug più velocemente.';

  @override
  String get privacyConsentCrashlyticsTitle => 'Diagnostica crash';

  @override
  String get privacyConsentDeclineAction => 'Continua senza';

  @override
  String get privacyConsentModalDescription =>
      'I tuoi dati finanziari restano privati sul dispositivo e non vengono mai usati per pubblicità. Scegli liberamente se aiutarci a migliorare stabilità e funzioni di AlNetto: potrai cambiare idea in qualsiasi momento nelle Impostazioni.';

  @override
  String get privacyConsentModalTitle => 'La tua privacy prima di tutto';

  @override
  String get privacyConsentReadPolicyAction => 'Leggi l\'Informativa Privacy';

  @override
  String get proPaywallBadgeActive => 'Piano PRO attivo';

  @override
  String get proPaywallBadgeComingSoon => 'In arrivo • Accesso anticipato';

  @override
  String get proPaywallExploreAction => 'Accesso anticipato PRO';

  @override
  String get proPaywallFeatureAiImportDescription =>
      'Carica qualsiasi file CSV o Excel: l\'AI riconosce e converte le spese in pochi secondi.';

  @override
  String get proPaywallFeatureAiImportTitle => 'Import AI intelligente';

  @override
  String get proPaywallFeatureAiTagsDescription =>
      'Suggerimenti semantici intelligenti per organizzare automaticamente le tue spese.';

  @override
  String get proPaywallFeatureAiTagsTitle => 'Suggerimenti tag AI';

  @override
  String get proPaywallFeatureSyncDescription =>
      'Sincronizzazione automatica e sicura delle tue spese su tutti i tuoi dispositivi.';

  @override
  String get proPaywallFeatureSyncTitle => 'Cloud Sync multi-dispositivo';

  @override
  String proPaywallGoogleFreeNotice(String email) {
    return 'Ti avviseremo su $email. Nessun costo né impegno.';
  }

  @override
  String get proPaywallGuestNotice =>
      'Richiede l\'accesso con Google per registrare la tua email. Nessun costo né abbonamento attivo.';

  @override
  String get proPaywallJoinCta => 'Avvisami al lancio PRO';

  @override
  String get proPaywallJoinError =>
      'Impossibile completare l\'iscrizione in questo momento. Riprova tra poco.';

  @override
  String get proPaywallJoinLoading => 'Registrazione in corso...';

  @override
  String get proPaywallLeaveAction => 'Annulla iscrizione alla lista d\'attesa';

  @override
  String get proPaywallLeaveError => 'Impossibile annullare l\'iscrizione al momento. Riprova.';

  @override
  String get proPaywallLeaveLoading => 'Rimozione in corso...';

  @override
  String get proPaywallOfflineError =>
      'Connessione Internet necessaria per iscriverti alla lista d\'attesa. Riprova quando sei online.';

  @override
  String get proPaywallProActiveBody =>
      'Cloud Sync, Import AI e suggerimenti tag AI sono già sbloccati sul tuo account.';

  @override
  String get proPaywallProActiveTitle => 'Accesso PRO già attivo';

  @override
  String get proPaywallSubtitleActive =>
      'Il tuo account ha già accesso completo a tutte le funzionalità AlNetto PRO.';

  @override
  String get proPaywallSubtitleComingSoon =>
      'Stiamo completando le funzionalità avanzate. Iscriviti gratuitamente alla lista d\'attesa per ricevere un avviso al lancio.';

  @override
  String get proPaywallTitle => 'AlNetto PRO';

  @override
  String proPaywallWaitlistJoinedBody(String email) {
    return 'Ti avviseremo su $email appena AlNetto PRO sarà disponibile.';
  }

  @override
  String get proPaywallWaitlistJoinedSnackbar =>
      'Iscrizione completata! Ti avviseremo al lancio di AlNetto PRO.';

  @override
  String get proPaywallWaitlistJoinedTitle => 'Sei in lista d\'attesa';

  @override
  String get proPaywallWaitlistLeftSnackbar => 'Iscrizione alla lista d\'attesa PRO annullata.';

  @override
  String get profileAppInfo => 'Informazioni sull\'app';

  @override
  String profileAppVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get profileDeleteAccount => 'Elimina Account e Dati';

  @override
  String get profileDeleteAccountError =>
      'Impossibile completare l\'eliminazione dell\'account. Riprova più tardi.';

  @override
  String get profileDeleteAccountNetworkError =>
      'Connessione Internet necessaria per eliminare l\'account e i dati nel Cloud. Riprova quando sei online.';

  @override
  String get profileDeleteAccountSuccessSnackbar => 'Account e dati eliminati definitivamente.';

  @override
  String get profileDeleteDialogConfirm => 'Elimina tutto definitivamente';

  @override
  String get profileDeleteDialogDescription =>
      'Questa operazione è irreversibile. Tutte le spese, categorie e configurazioni verranno eliminate permanentemente da questo dispositivo e dal Cloud.';

  @override
  String get profileDeleteDialogTitle => 'Eliminare l\'account e tutti i dati?';

  @override
  String get profileDisableSyncConfirmAction => 'Disattiva sync';

  @override
  String get profileDisableSyncDialogMessage =>
      'I tuoi dati locali resteranno intatti e i dati già presenti su Google Cloud non verranno eliminati. Le nuove modifiche resteranno però salvate solo su questo dispositivo finché non la riattiverai.';

  @override
  String get profileDisableSyncDialogTitle => 'Disattivare la sincronizzazione Cloud?';

  @override
  String get profileDisableSyncOfflinePendingWarning =>
      'Attenzione: ci sono modifiche locali in attesa di sincronizzazione che non verranno inviate al Cloud finché non riattivi il sync.';

  @override
  String get profileGoogleBadge => 'Account Google';

  @override
  String get profileGuestBadge => 'Ospite locale';

  @override
  String get profileGuestName => 'Ospite';

  @override
  String get profileLinkGoogle => 'Collega account Google';

  @override
  String profileLocalExpensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese in locale',
      one: '1 spesa in locale',
    );
    return '$_temp0';
  }

  @override
  String get profileLocalStorageSubtitle => 'Dati salvati in locale su questo dispositivo';

  @override
  String get profileProTitle => 'AlNetto PRO';

  @override
  String get profileRateApp => 'Valuta sul Play Store';

  @override
  String get profileResetLocalData => 'Azzera dati locali';

  @override
  String get profileResetLocalDataAction => 'Azzera dati';

  @override
  String get profileResetLocalDataDialogMessage =>
      'Verranno eliminate definitivamente tutte le spese registrate, le entrate e le categorie personalizzate da questo dispositivo. Questa azione non può essere annullata.';

  @override
  String get profileResetLocalDataDialogTitle => 'Azzerare tutti i dati locali?';

  @override
  String get profileResetLocalDataSubtitle =>
      'Cancella tutte le spese e i dati finanziari memorizzati sul dispositivo';

  @override
  String get profileResetLocalDataSuccessSnackbar => 'Tutti i dati locali sono stati azzerati.';

  @override
  String get profileSectionAccount => 'GESTIONE ACCOUNT';

  @override
  String get profileSectionDataAndFeatures => 'DATI E FUNZIONI';

  @override
  String get profileSectionLegal => 'INFORMAZIONI LEGALI';

  @override
  String get profileSignOut => 'Esci';

  @override
  String get profileSignOutClearLocalOptionSubtitle =>
      'Consigliato su dispositivi condivisi o prima di accedere con un altro account Google.';

  @override
  String get profileSignOutClearLocalOptionTitle =>
      'Rimuovi anche i dati locali da questo dispositivo';

  @override
  String get profileSignOutDialogConfirm => 'Scollega';

  @override
  String get profileSignOutDialogDescription =>
      'I tuoi dati locali rimarranno intatti su questo dispositivo. La sincronizzazione Cloud verrà disattivata finché non effettuerai nuovamente l\'accesso.';

  @override
  String get profileSignOutDialogTitle => 'Scollegare l\'account Google?';

  @override
  String get profileSignOutModel1Summary =>
      'Tornerai in modalità Ospite locale: spese, stipendio base e preferenze resteranno salvati su questo dispositivo. Eventuali backup su Cloud restano al sicuro sul tuo account Google.';

  @override
  String get profileSignOutOfflinePendingWarning =>
      'Attenzione: hai modifiche locali non ancora sincronizzate sul Cloud. Resteranno su questo dispositivo, ma non sugli altri finché non ti ricollegherai online.';

  @override
  String get profileSignOutSubtitle => 'Scollega il profilo Google da questo dispositivo';

  @override
  String get profileSignOutSuccessSnackbar => 'Account Google scollegato. Modalità Ospite attiva.';

  @override
  String profileSyncActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sincronizzazione attiva • $count spese salvate',
      one: 'Sincronizzazione attiva • 1 spesa salvata',
    );
    return '$_temp0';
  }

  @override
  String profileSyncDisabledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sincronizzazione disattivata • $count spese in locale',
      one: 'Sincronizzazione disattivata • 1 spesa in locale',
    );
    return '$_temp0';
  }

  @override
  String get profileSyncDisabledSnackbar =>
      'Sincronizzazione Cloud disattivata. I dati locali sono al sicuro.';

  @override
  String get profileSyncEnabledSnackbar => 'Sincronizzazione Cloud attivata';

  @override
  String get profileSyncError => 'Sincronizzazione non riuscita';

  @override
  String get profileSyncErrorSubtitle => 'Tocca per riprovare';

  @override
  String get profileSyncInProgress => 'Sincronizzazione in corso...';

  @override
  String get profileSyncOfflinePending => 'Offline • Modifiche salvate in locale';

  @override
  String get profileSyncOfflinePendingSubtitle => 'Modifiche salvate in locale';

  @override
  String get profileSyncRequiresGoogleAndPro =>
      'La sincronizzazione Cloud richiede un account Google e AlNetto PRO.';

  @override
  String get profileSyncRequiresPro =>
      'La sincronizzazione Cloud multi-dispositivo è riservata ad AlNetto PRO.';

  @override
  String get profileSyncStatusActive => 'Sincronizzazione attiva';

  @override
  String get profileSyncStatusDisabled => 'Sincronizzazione disattivata';

  @override
  String get profileSyncStatusError => 'Errore sincronizzazione';

  @override
  String get profileSyncStatusOffline => 'Offline';

  @override
  String get profileSyncToggle => 'Sincronizzazione Cloud';

  @override
  String get profileSyncToggleSubtitle =>
      'Salva e proteggi i tuoi dati su Google Cloud senza alcun rischio di perdita';

  @override
  String profileSyncedExpensesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese sincronizzate',
      one: '1 spesa sincronizzata',
    );
    return '$_temp0';
  }

  @override
  String get profileTierFree => 'Piano Free';

  @override
  String get profileTierPro => 'Piano PRO attivo';

  @override
  String get profileTitle => 'Profilo e impostazioni';

  @override
  String get profileTopBarAvatarTooltip => 'Apri profilo e impostazioni';

  @override
  String get profileTopBarErrorTooltip => 'Errore durante la sincronizzazione cloud';

  @override
  String get profileTopBarOfflinePendingTooltip =>
      'Dispositivo offline: modifiche salvate in locale';

  @override
  String get profileTopBarSyncTooltip => 'Stato sincronizzazione Cloud';

  @override
  String get profileTopBarSyncingTooltip => 'Sincronizzazione in corso...';

  @override
  String get profileTopBarThemeTooltip => 'Cambia tema (Chiaro/Scuro)';

  @override
  String get quickUpdateBillAmountLabel => 'Importo effettivo bolletta';

  @override
  String get quickUpdateBillDateLabel => 'Data di emissione o addebito';

  @override
  String get quickUpdateBillSaveAction => 'Salva bolletta';

  @override
  String get quickUpdateBillSavedToast => 'Bolletta registrata con successo';

  @override
  String get quickUpdateBillSubtitle =>
      'Inserisci l\'importo effettivo della bolletta per aggiornare il flusso di cassa del mese corrispondente.';

  @override
  String get quickUpdateBillTitle => 'Registra bolletta ricevuta';

  @override
  String reminderNotificationBody(int daysBefore, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      daysBefore,
      locale: localeName,
      other: 'Tra $daysBefore giorni è previsto l\'addebito di $amount.',
      one: 'Domani è previsto l\'addebito di $amount.',
      zero: 'Oggi è previsto l\'addebito di $amount.',
    );
    return '$_temp0';
  }

  @override
  String get reminderNotificationChannelDescription =>
      'Notifiche di promemoria per abbonamenti e pagamenti ricorrenti in scadenza.';

  @override
  String get reminderNotificationChannelName => 'Promemoria scadenze AlNetto';

  @override
  String reminderNotificationTitle(String expenseTitle) {
    return 'Scadenza imminente: $expenseTitle';
  }

  @override
  String get settingsAccountGoogleSyncTooltip =>
      'La sincronizzazione cloud sarà disponibile nei prossimi aggiornamenti.';

  @override
  String get settingsAccountGuestSubtitle =>
      'I tuoi dati sono salvati esclusivamente su questo dispositivo.';

  @override
  String get settingsAccountGuestTitle => 'Accesso come Ospite';

  @override
  String get settingsAccountSignOutAction => 'Disconnetti';

  @override
  String get settingsAccountSignOutConfirmMessage =>
      'I tuoi dati locali rimarranno salvati sul dispositivo. Potrai accedere nuovamente in qualsiasi momento.';

  @override
  String get settingsAccountSignOutConfirmTitle => 'Conferma disconnessione';

  @override
  String get settingsBaseSalaryDialogMessage =>
      'Inserisci il tuo stipendio mensile netto abituale per calcolare automaticamente la tua spesa libera.';

  @override
  String get settingsBaseSalaryDialogTitle => 'Modifica Stipendio Base';

  @override
  String get settingsBaseSalarySubtitle =>
      'Importo di riferimento per il calcolo di \'Al Netto per te\'';

  @override
  String get settingsBaseSalaryTitle => 'Stipendio Base Mensile';

  @override
  String settingsCategoriesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie configurate',
      one: '1 categoria configurata',
    );
    return '$_temp0';
  }

  @override
  String get settingsCategoriesTile => 'Gestione categorie';

  @override
  String get settingsDashboardWindowSubtitle =>
      'Scegli quanti giorni in anticipo mostrare nella Dashboard';

  @override
  String get settingsDashboardWindowTitle => 'Finestra prossime scadenze';

  @override
  String get settingsExportCopyAction => 'Copia negli appunti';

  @override
  String get settingsExportDialogMessage =>
      'Copia il testo sottostante o salvalo in un luogo sicuro per conservare il tuo backup offline.';

  @override
  String get settingsExportDialogTitle => 'Backup JSON esportato';

  @override
  String get settingsExportSubtitle => 'Salva una copia offline di spese, entrate e categorie';

  @override
  String get settingsExportSuccess => 'Backup esportato e copiato negli appunti!';

  @override
  String get settingsExportTile => 'Esporta backup JSON';

  @override
  String get settingsImportCancelAction => 'Annulla';

  @override
  String get settingsImportConfirmAction => 'Ripristina';

  @override
  String get settingsImportConfirmMessage =>
      'I dati correnti verranno sovrascritti con quelli presenti nel file di backup. Vuoi proseguire?';

  @override
  String get settingsImportConfirmTitle => 'Ripristinare i dati?';

  @override
  String get settingsImportDialogPlaceholder => 'Incolla il contenuto JSON qui...';

  @override
  String get settingsImportDialogTitle => 'Ripristina da backup JSON';

  @override
  String settingsImportError(String message) {
    return 'File di backup non valido o danneggiato: $message';
  }

  @override
  String get settingsImportSubtitle => 'Importa i tuoi dati da un backup precedente';

  @override
  String settingsImportSuccess(int categories, int expenses) {
    String _temp0 = intl.Intl.pluralLogic(
      categories,
      locale: localeName,
      other: '$categories categorie',
      one: '1 categoria',
    );
    String _temp1 = intl.Intl.pluralLogic(
      expenses,
      locale: localeName,
      other: '$expenses spese',
      one: '1 spesa',
    );
    return 'Dati ripristinati con successo: $_temp0, $_temp1.';
  }

  @override
  String get settingsImportTile => 'Ripristina da backup JSON';

  @override
  String get settingsIncomeConfigureAction => 'Imposta stipendio';

  @override
  String settingsIncomeConfigured(String amount) {
    return 'Stipendio base: $amount/mese';
  }

  @override
  String get settingsIncomeEditAction => 'Modifica';

  @override
  String get settingsIncomeEditorAmountLabel => 'Stipendio netto mensile';

  @override
  String get settingsIncomeEditorCancelAction => 'Annulla';

  @override
  String get settingsIncomeEditorDialogDescription =>
      'Definisci il tuo stipendio mensile netto per calcolare automaticamente il tuo margine Al Netto.';

  @override
  String get settingsIncomeEditorDialogTitle => 'Imposta stipendio base';

  @override
  String get settingsIncomeEditorInvalidAmount => 'Inserisci un importo valido maggiore di zero.';

  @override
  String get settingsIncomeEditorSaveAction => 'Salva';

  @override
  String get settingsIncomeNotConfigured => 'Nessuno stipendio impostato';

  @override
  String get settingsIncomeRemoveAction => 'Rimuovi';

  @override
  String get settingsIncomeRemoveConfirmAction => 'Rimuovi';

  @override
  String get settingsIncomeRemoveConfirmMessage =>
      'Rimuovendo lo stipendio base, la disponibilità residua (Al Netto) non potrà più essere calcolata automaticamente.';

  @override
  String get settingsIncomeRemoveConfirmTitle => 'Rimuovere lo stipendio base?';

  @override
  String get settingsNotificationsDays0 => 'Stesso giorno';

  @override
  String get settingsNotificationsDays1 => '1g prima';

  @override
  String get settingsNotificationsDays2 => '2g prima';

  @override
  String get settingsNotificationsDays3 => '3g prima';

  @override
  String get settingsNotificationsDays7 => '7g prima';

  @override
  String get settingsNotificationsLeadTimeLabel => 'Quando avvisarti';

  @override
  String get settingsNotificationsPermissionDeniedSnackbar =>
      'Permesso di notifica non concesso nelle impostazioni di sistema';

  @override
  String get settingsNotificationsSubtitle =>
      'Ricevi una notifica prima che scada un pagamento ricorrente';

  @override
  String get settingsNotificationsTimeLabel => 'Orario promemoria';

  @override
  String get settingsNotificationsTitle => 'Promemoria scadenze';

  @override
  String get settingsPrivacySubtitle =>
      'Nessun dato finanziario o ID pubblicitario viene mai raccolto.';

  @override
  String get settingsSectionAbout => 'Informazioni';

  @override
  String get settingsSectionAccount => 'Account & Sessione';

  @override
  String get settingsSectionCategories => 'Categorie';

  @override
  String get settingsSectionData => 'Dati e backup';

  @override
  String get settingsSectionGeneral => 'Aspetto';

  @override
  String get settingsSectionIncome => 'Stipendio base';

  @override
  String get settingsSectionNotifications => 'Notifiche & Promemoria';

  @override
  String get settingsSectionPrivacy => 'Privacy e diagnostica';

  @override
  String get settingsThemeModeDark => 'Scuro';

  @override
  String get settingsThemeModeLabel => 'Tema applicazione';

  @override
  String get settingsThemeModeLight => 'Chiaro';

  @override
  String get settingsThemeModeSystem => 'Sistema';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get storeBadgeBudgets => 'Grafici & Analisi';

  @override
  String get storeBadgeHomeWidget => 'Widget Home & Excel';

  @override
  String get storeBadgeNetBalance => 'Calcolo netto reale';

  @override
  String get storeBadgePrivacy => 'Privacy & Backup locale';

  @override
  String get storeBadgeRecurring => 'Spese ricorrenti & Rate';

  @override
  String get storeBadgeReminders => 'Promemoria scadenze';

  @override
  String get storeFeatureBannerClaim => 'La tua disponibilità reale, al netto delle spese fisse.';

  @override
  String get storeFeatureBannerTagline => 'Proteggi i costi fissi.\nGoditi lo stipendio.';

  @override
  String get storeFeatureBannerTitle => 'AlNetto';

  @override
  String get storeSlide1Headline => 'Il tuo stipendio, al netto delle spese fisse';

  @override
  String get storeSlide1Subtitle =>
      'Scopri subito quanto puoi spendere in totale libertà, senza sensi di colpa.';

  @override
  String get storeSlide1Tag => 'DISPONIBILITÀ REALE';

  @override
  String get storeSlide2Headline => 'Bollette, mutuo e abbonamenti in ordine';

  @override
  String get storeSlide2Subtitle => 'Una visione immediata di dove vanno i tuoi soldi ogni mese.';

  @override
  String get storeSlide2Tag => 'CATEGORIE CHIARE';

  @override
  String get storeSlide3Headline => 'Prevedi le spese annuali prima che arrivino';

  @override
  String get storeSlide3Subtitle =>
      'Pianifica la cassa reale mese per mese ed evita ogni salasso improvviso.';

  @override
  String get storeSlide3Tag => 'PREVISIONE CASSA';

  @override
  String get storeSlide4Headline => 'Nessun rinnovo ti coglierà più di sorpresa';

  @override
  String get storeSlide4Subtitle =>
      'Notifiche puntuali prima di ogni addebito per decidere se confermare o disdire.';

  @override
  String get storeSlide4Tag => 'AVVISI SCADENZE';

  @override
  String get storeSlide5Headline => 'Il tuo netto mensile sempre sott\'occhio';

  @override
  String get storeSlide5Subtitle =>
      'Controlla la disponibilità dalla home Android, senza aprire l\'app.';

  @override
  String get storeSlide5Tag => 'WIDGET SCHERMATA HOME';

  @override
  String get welcomeFeature1Category => 'CAPIENZA REALE';

  @override
  String get welcomeFeature1Description =>
      'Sottrai i costi fissi dal tuo stipendio e calcola all\'istante la tua quota di spesa libera, senza sensi di colpa.';

  @override
  String get welcomeFeature1Title => 'Al Netto per te';

  @override
  String get welcomeFeature2Category => 'ZERO SCONTRINI';

  @override
  String get welcomeFeature2Description =>
      'Dimentica la registrazione di scontrini e caffè. Monitora solo ciò che incide davvero: abbonamenti, bollette e rate.';

  @override
  String get welcomeFeature2Title => 'Addio Tracciamento Quotidiano';

  @override
  String get welcomeFeature3Category => 'DOPPIA PROSPETTIVA';

  @override
  String get welcomeFeature3Description =>
      'Spalma le spese annuali per una pianificazione stabile, o verifica l\'esborso effettivo per proteggere il conto corrente.';

  @override
  String get welcomeFeature3Title => 'Spalmato o Cassa del Mese';

  @override
  String get welcomeFeature4Category => 'CICLO CONTRATTUALE';

  @override
  String get welcomeFeature4Description =>
      'Avvisi puntuali prima dei pagamenti, pause stagionali senza perdere la memoria passata e disdette pulite.';

  @override
  String get welcomeFeature4Title => 'Rinnovi, Sospensioni e Disdette';

  @override
  String get welcomeFeature5Category => 'PRIVACY ASSOLUTA';

  @override
  String get welcomeFeature5Description =>
      'I tuoi dati finanziari restano al sicuro sul tuo dispositivo. Esportazione e backup locale in JSON, CSV ed Excel.';

  @override
  String get welcomeFeature5Title => '100% Locale e Offline-First';

  @override
  String get welcomeGoogleSignInAction => 'Continua con Google';

  @override
  String get welcomeGuestAction => 'Accedi come Ospite';

  @override
  String get welcomeHeroSubtitle =>
      'Zero scontrini.\nProteggi i tuoi costi fissi, goditi il resto.';

  @override
  String get welcomeHeroTitle => 'Al Netto per te';

  @override
  String get welcomeKeyFeaturesTitle => 'Funzionalità Chiave';

  @override
  String get welcomeLegalNotice => 'Continuando, confermi di accettare i nostri';

  @override
  String get welcomeNextSlideTooltip => 'Slide successiva';

  @override
  String get welcomeOrDivider => 'oppure';

  @override
  String get welcomePrevSlideTooltip => 'Slide precedente';

  @override
  String get welcomePrivacyPolicy => 'Informativa Privacy';

  @override
  String get welcomeSecurityBadge => 'Archiviazione privata 100% sul dispositivo';

  @override
  String welcomeSlideIndicatorA11y(int index) {
    return 'Vai alla scheda $index';
  }

  @override
  String get welcomeTermsOfService => 'Termini di Servizio';
}
