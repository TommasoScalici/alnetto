import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('it')];

  /// Descrizione informativa della modalità di visualizzazione esposizione per tutti i tag
  ///
  /// In it, this message translates to:
  /// **'Include l\'esposizione trasversale di tutte le categorie e tag secondari.'**
  String get analyticsAllTagsDescription;

  /// Intestazione della sezione con l'elenco delle quote per categoria
  ///
  /// In it, this message translates to:
  /// **'Ripartizione per categoria'**
  String get analyticsBreakdownSectionTitle;

  /// Etichetta per la linea di riferimento del limite di budget mensile
  ///
  /// In it, this message translates to:
  /// **'Budget mensile'**
  String get analyticsCashflowBudgetLimit;

  /// Etichetta per la linea di riferimento della media mensile normalizzata
  ///
  /// In it, this message translates to:
  /// **'Media mensile'**
  String get analyticsCashflowMonthlyAverage;

  /// Etichetta per indicare che un mese presenta un esborso superiore alla media
  ///
  /// In it, this message translates to:
  /// **'Mese di picco'**
  String get analyticsCashflowPeakMonth;

  /// Sottotitolo descrittivo del grafico a barre a 12 mesi
  ///
  /// In it, this message translates to:
  /// **'Esborso effettivo rispetto alla media normalizzata'**
  String get analyticsCashflowSectionSubtitle;

  /// Titolo della sezione per la proiezione dei flussi di cassa mese per mese
  ///
  /// In it, this message translates to:
  /// **'Flussi di cassa & Proiezione 12 Mesi'**
  String get analyticsCashflowSectionTitle;

  /// Suggerimento per deselezionare la categoria attiva nel grafico a ciambella
  ///
  /// In it, this message translates to:
  /// **'Tocca per deselezionare'**
  String get analyticsDonutDeselectHint;

  /// Sottotitolo con il conteggio delle categorie al centro del grafico a ciambella
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 categoria} other{{count} categorie}}'**
  String analyticsDonutOverviewSubtitle(int count);

  /// Etichetta al centro del grafico a ciambella quando nessuna categoria è selezionata
  ///
  /// In it, this message translates to:
  /// **'Totale mensile'**
  String get analyticsDonutOverviewTitle;

  /// Sottotitolo al centro della ciambella per la categoria selezionata che indica percentuale e numero di spese
  ///
  /// In it, this message translates to:
  /// **'{percentage}% • {count, plural, =1{1 spesa} other{{count} spese}}'**
  String analyticsDonutSelectedSubtitle(String percentage, int count);

  /// Pulsante di azione nello stato vuoto di analytics per andare alla creazione di una spesa
  ///
  /// In it, this message translates to:
  /// **'Aggiungi spesa'**
  String get analyticsEmptyAction;

  /// Descrizione nello stato vuoto quando non ci sono spese salvate nel database
  ///
  /// In it, this message translates to:
  /// **'Aggiungi le tue spese ricorrenti per visualizzare la ripartizione dei costi e le proiezioni annuali.'**
  String get analyticsEmptyDescription;

  /// Titolo dello stato vuoto nella schermata Analytics
  ///
  /// In it, this message translates to:
  /// **'Nessun dato analitico'**
  String get analyticsEmptyTitle;

  /// Numero di spese associate a una categoria in formato plurale ICU
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 spesa} other{{count} spese}}'**
  String analyticsExpenseCount(int count);

  /// Etichetta dell'opzione per visualizzare l'esposizione inclusiva di tutte le categorie e tag
  ///
  /// In it, this message translates to:
  /// **'Tutti i tag'**
  String get analyticsModeAllTags;

  /// Etichetta dell'opzione per la partizione al 100% basata sulle sole categorie primarie
  ///
  /// In it, this message translates to:
  /// **'Solo categorie principali'**
  String get analyticsModePrimary;

  /// Differenza tra l'esborso del mese selezionato e la media mensile normalizzata
  ///
  /// In it, this message translates to:
  /// **'{amount} rispetto alla media'**
  String analyticsMomBaselineDiff(String amount);

  /// Badge di stabilità di spesa rispetto al mese precedente
  ///
  /// In it, this message translates to:
  /// **'In linea con {previousMonth}'**
  String analyticsMomEqualLabel(String previousMonth);

  /// Badge di aumento di spesa rispetto al mese precedente
  ///
  /// In it, this message translates to:
  /// **'+{amount} ({percentage}% vs {previousMonth})'**
  String analyticsMomHigherLabel(String amount, String percentage, String previousMonth);

  /// Badge di diminuzione di spesa rispetto al mese precedente
  ///
  /// In it, this message translates to:
  /// **'-{amount} ({percentage}% vs {previousMonth})'**
  String analyticsMomLowerLabel(String amount, String percentage, String previousMonth);

  /// Etichetta per il totale dei costi mensili ricorrenti nella card panoramica
  ///
  /// In it, this message translates to:
  /// **'Totale mensile ricorrente'**
  String get analyticsMonthlyTotalLabel;

  /// Intestazione per la lista delle spese non-mensili che determinano il picco nel mese selezionato
  ///
  /// In it, this message translates to:
  /// **'Scadenze periodiche del mese'**
  String get analyticsPeakDriversTitle;

  /// Percentuale della spesa di una categoria rispetto al totale complessivo
  ///
  /// In it, this message translates to:
  /// **'{percentage}% del totale'**
  String analyticsPercentageLabel(String percentage);

  /// Descrizione informativa della modalità di partizione matematica al 100%
  ///
  /// In it, this message translates to:
  /// **'Ogni spesa è attribuita al 100% alla propria categoria principale.'**
  String get analyticsPrimaryDescription;

  /// Titolo dell'app bar nella schermata Analytics
  ///
  /// In it, this message translates to:
  /// **'Analisi'**
  String get analyticsTitle;

  /// Etichetta per evidenziare la categoria con l'importo mensile più elevato
  ///
  /// In it, this message translates to:
  /// **'Categoria di spesa maggiore'**
  String get analyticsTopCategoryLabel;

  /// Testo descrittivo di aiuto per spiegare il calcolo della proiezione annuale
  ///
  /// In it, this message translates to:
  /// **'Stima della spesa annua basata sul totale mensile corrente moltiplicato per 12 mesi'**
  String get analyticsYearlyProjectionHelp;

  /// Etichetta per il costo annuale proiettato nella card panoramica
  ///
  /// In it, this message translates to:
  /// **'Proiezione annuale'**
  String get analyticsYearlyProjectionLabel;

  /// Titolo principale dell'applicazione visualizzato nella schermata iniziale
  ///
  /// In it, this message translates to:
  /// **'AlNetto'**
  String get appTitle;

  /// Error snackbar when Google or Firebase rejects the selected account credential
  ///
  /// In it, this message translates to:
  /// **'Impossibile accedere con questo account Google. Verifica l\'account e riprova.'**
  String get authErrorAccountUnavailable;

  /// Error snackbar when Google Sign-In fails due to client or provider configuration
  ///
  /// In it, this message translates to:
  /// **'Configurazione di Google Sign-In non valida su questo dispositivo. Riprova più tardi.'**
  String get authErrorConfiguration;

  /// Error snackbar when Google Sign-In fails due to network connectivity
  ///
  /// In it, this message translates to:
  /// **'Connessione assente o instabile durante l\'accesso con Google. Riprova tra poco.'**
  String get authErrorNetwork;

  /// Error snackbar when Firebase Auth requires a recent Google re-authentication before deleting an account
  ///
  /// In it, this message translates to:
  /// **'Per motivi di sicurezza, verifica nuovamente il tuo account Google prima di eliminare definitivamente l\'account.'**
  String get authErrorRequiresRecentLogin;

  /// Fallback error snackbar when Google Sign-In fails unexpectedly
  ///
  /// In it, this message translates to:
  /// **'Accesso con Google non riuscito. Riprova.'**
  String get authErrorUnknown;

  /// Destructive action clearing local financial data before linking Google account
  ///
  /// In it, this message translates to:
  /// **'Rimuovi dati locali e procedi'**
  String get authLinkClearAndStartFreshAction;

  /// Primary action keeping local financial data when linking Google account
  ///
  /// In it, this message translates to:
  /// **'Mantieni e collega i dati locali'**
  String get authLinkKeepAndMergeAction;

  /// Dialog body explaining options for local guest data when linking a Google account
  ///
  /// In it, this message translates to:
  /// **'Prima di collegare l\'account {email}, scegli come gestire i dati attualmente salvati in locale su questo dispositivo.'**
  String authLinkLocalDataDescription(String email);

  /// Dialog title shown before linking Google when local user financial data exists
  ///
  /// In it, this message translates to:
  /// **'Dati locali presenti sul dispositivo'**
  String get authLinkLocalDataTitle;

  /// Note indicating local income or category settings exist in addition to expenses
  ///
  /// In it, this message translates to:
  /// **'Sono inoltre configurati reddito mensile o categorie personalizzate.'**
  String get authLinkLocalSummaryAdditional;

  /// Pluralized count of local expenses inside the link confirmation dialog
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna spesa salvata in locale} =1{1 spesa salvata in locale} other{{count} spese salvate in locale}}'**
  String authLinkLocalSummaryExpenses(int count);

  /// Confirmation snackbar shown after linking a Google account
  ///
  /// In it, this message translates to:
  /// **'Account Google collegato: {email}'**
  String authLinkSuccessSnackbar(String email);

  /// Dialog warning when linking a different Google account while previous account data remains locally
  ///
  /// In it, this message translates to:
  /// **'I dati presenti su questo dispositivo appartenevano in precedenza a {previousEmail}. Scegli se mantenerli e associarli a {newEmail} oppure ripartire con un profilo locale pulito.'**
  String authLinkSwitchAccountDescription(String previousEmail, String newEmail);

  /// Dialog title shown when local data previously belonged to a different Google account
  ///
  /// In it, this message translates to:
  /// **'Cambio account Google rilevato'**
  String get authLinkSwitchAccountTitle;

  /// Messaggio visualizzato quando non ci sono tag secondari personalizzati
  ///
  /// In it, this message translates to:
  /// **'Nessun tag secondario creato. Tocca \"Nuovo tag\" per aggiungere un ambito tematico (es. Casa, Auto, Lavoro).'**
  String get categoriesCustomEmptyState;

  /// Pulsante di conferma eliminazione categoria
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get categoriesDeleteConfirmAction;

  /// Messaggio di conferma eliminazione categoria
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler eliminare la categoria \"{name}\"?'**
  String categoriesDeleteDialogMessage(String name);

  /// Titolo del dialogo di conferma eliminazione categoria
  ///
  /// In it, this message translates to:
  /// **'Eliminare la categoria?'**
  String get categoriesDeleteDialogTitle;

  /// Badge che indica che un pilastro di sistema è stato disattivato dall'utente
  ///
  /// In it, this message translates to:
  /// **'Disattivato'**
  String get categoriesHiddenBadge;

  /// Messaggio di dialogo mostrato quando l'utente tenta di disattivare un pilastro con spese attive collegate
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Questo pilastro non può essere disattivato perché è collegato a 1 spesa attiva. Modifica la spesa o attendi il suo termine prima di disattivare il pilastro.} other{Questo pilastro non può essere disattivato perché è collegato a {count} spese attive. Modifica o elimina le spese prima di disattivare il pilastro.}}'**
  String categoriesPillarCannotBeHiddenMessage(int count);

  /// Titolo del dialogo informativo quando un pilastro non può essere disattivato
  ///
  /// In it, this message translates to:
  /// **'Pilastro in uso'**
  String get categoriesPillarCannotBeHiddenTitle;

  /// SnackBar confirmation shown after hiding a system pillar category
  ///
  /// In it, this message translates to:
  /// **'Categoria {name} nascosta'**
  String categoriesPillarHiddenToast(String name);

  /// SnackBar confirmation shown after restoring visibility of a system pillar category
  ///
  /// In it, this message translates to:
  /// **'Categoria {name} visibile'**
  String categoriesPillarShownToast(String name);

  /// Toast shown after creating a secondary tag from a quick preset chip
  ///
  /// In it, this message translates to:
  /// **'Tag \"{name}\" aggiunto'**
  String categoriesPresetCreatedToast(String name);

  /// Subtitle explaining 1-tap quick tag presets in CategoriesScreen
  ///
  /// In it, this message translates to:
  /// **'Tocca un contesto per aggiungerlo subito ai tuoi tag'**
  String get categoriesQuickPresetsSubtitle;

  /// Section title for 1-tap quick context tag presets in CategoriesScreen
  ///
  /// In it, this message translates to:
  /// **'Tag consigliati'**
  String get categoriesQuickPresetsTitle;

  /// Pulsante di azione per aggiungere una nuova categoria
  ///
  /// In it, this message translates to:
  /// **'Nuova categoria'**
  String get categoriesScreenAddAction;

  /// Descrizione quando non ci sono categorie configurate
  ///
  /// In it, this message translates to:
  /// **'Crea categorie personalizzate per organizzare le tue spese ricorrenti.'**
  String get categoriesScreenEmptyDescription;

  /// Titolo dello stato vuoto nella schermata categorie
  ///
  /// In it, this message translates to:
  /// **'Nessuna categoria'**
  String get categoriesScreenEmptyTitle;

  /// Titolo dell'app bar nella schermata gestione categorie
  ///
  /// In it, this message translates to:
  /// **'Gestione categorie'**
  String get categoriesScreenTitle;

  /// Sottotitolo descrittivo per la sezione dei tag secondari personalizzati
  ///
  /// In it, this message translates to:
  /// **'Ambiti tematici personalizzati per raggruppare e filtrare le tue spese (il COSA)'**
  String get categoriesSectionCustomSubtitle;

  /// Intestazione della sezione dei tag e categorie secondarie personalizzate
  ///
  /// In it, this message translates to:
  /// **'Tag e Categorie Secondarie'**
  String get categoriesSectionCustomTitle;

  /// Sottotitolo descrittivo per la sezione delle categorie primarie di sistema
  ///
  /// In it, this message translates to:
  /// **'Definiscono la natura contrattuale del pagamento (il COME) e sono immutabili'**
  String get categoriesSectionSystemSubtitle;

  /// Intestazione della sezione delle 8 categorie principali di sistema
  ///
  /// In it, this message translates to:
  /// **'Categorie Principali'**
  String get categoriesSectionSystemTitle;

  /// Badge che indica una categoria principale di sistema immutabile
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get categoriesSystemBadge;

  /// Tooltip informativo per le categorie principali di sistema
  ///
  /// In it, this message translates to:
  /// **'Categoria di sistema predefinita (non modificabile)'**
  String get categoriesSystemImmutableTooltip;

  /// Tooltip per il toggle di attivazione/disattivazione visibilità del pilastro di sistema
  ///
  /// In it, this message translates to:
  /// **'Attiva o disattiva la visibilità di questo pilastro'**
  String get categoriesToggleVisibilityTooltip;

  /// Accessibility semantic label for the system category visibility toggle switch
  ///
  /// In it, this message translates to:
  /// **'Visibilità categoria {categoryName}'**
  String categoriesVisibilitySwitchSemantics(String categoryName);

  /// Accessibility label for a brand icon tile in the category icon picker
  ///
  /// In it, this message translates to:
  /// **'Icona {brand}'**
  String categoryBrandIconA11yLabel(String brand);

  /// Localized accessibility label for a category color tile in the category color picker
  ///
  /// In it, this message translates to:
  /// **'{colorKey, select, emerald{Smeraldo} indigo{Indaco} amber{Ambra} cyan{Ciano} blue{Blu} rose{Rosa} purple{Viola} teal{Verde acqua} slate{Ardesia} other{Colore}}'**
  String categoryColorLabel(String colorKey);

  /// Informational hint shown in CategoryEditorDialog when a brand icon is selected and its official color is applied automatically
  ///
  /// In it, this message translates to:
  /// **'Colore ufficiale del brand applicato automaticamente'**
  String get categoryEditorBrandColorAutomaticHint;

  /// Pulsante per annullare l'editor della categoria
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get categoryEditorCancelAction;

  /// Intestazione della selezione del colore nell'editor categoria
  ///
  /// In it, this message translates to:
  /// **'Colore'**
  String get categoryEditorColorSection;

  /// Titolo del dialogo quando si modifica una categoria esistente
  ///
  /// In it, this message translates to:
  /// **'Modifica categoria'**
  String get categoryEditorEditTitle;

  /// Intestazione della selezione dell'icona nell'editor categoria
  ///
  /// In it, this message translates to:
  /// **'Icona'**
  String get categoryEditorIconSection;

  /// Etichetta del tab delle icone brand e servizi nell'editor categoria
  ///
  /// In it, this message translates to:
  /// **'Brand'**
  String get categoryEditorIconTabBrands;

  /// Etichetta del tab delle icone generali material nell'editor categoria
  ///
  /// In it, this message translates to:
  /// **'Generali'**
  String get categoryEditorIconTabGeneral;

  /// Messaggio di convalida quando il nome della categoria inserito esiste già
  ///
  /// In it, this message translates to:
  /// **'Esiste già una categoria con questo nome.'**
  String get categoryEditorNameDuplicate;

  /// Etichetta del campo di testo per il nome della categoria
  ///
  /// In it, this message translates to:
  /// **'Nome categoria'**
  String get categoryEditorNameLabel;

  /// Messaggio di convalida quando il nome della categoria è vuoto
  ///
  /// In it, this message translates to:
  /// **'Il nome della categoria è obbligatorio.'**
  String get categoryEditorNameRequired;

  /// Titolo del dialogo quando si crea una nuova categoria
  ///
  /// In it, this message translates to:
  /// **'Nuova categoria'**
  String get categoryEditorNewTitle;

  /// Pulsante per salvare la categoria creata o modificata
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get categoryEditorSaveAction;

  /// Localized accessibility label for a Material category icon tile in the category icon picker
  ///
  /// In it, this message translates to:
  /// **'{iconKey, select, home{Casa} subscriptions{Abbonamenti} directions_car{Auto} bolt{Utenze} account_balance{Banca} fitness_center{Palestra} health_and_safety{Assicurazione} apartment{Appartamento} smartphone{Smartphone} tv{TV e streaming} shopping_bag{Acquisti} restaurant{Ristorazione} play_circle{Media} star{Preferiti} school{Istruzione} receipt_long{Tributi} flight{Viaggi} pets{Animali} work{Lavoro} wifi{Internet e Wi-Fi} local_gas_station{Carburante} credit_card{Carta di credito} medical_services{Salute} computer{Computer} child_care{Infanzia} water_drop{Acqua} local_fire_department{Riscaldamento} solar_power{Fotovoltaico} delete_outline{Rifiuti} router{Router} two_wheeler{Moto} pedal_bike{Bicicletta} train{Treno} directions_subway{Metropolitana} local_parking{Parcheggio} toll{Pedaggio} payments{Pagamenti} savings{Risparmi} gavel{Legale} shield{Protezione} movie{Cinema} music_note{Musica} menu_book{Libri e riviste} spa{Benessere} local_laundry_service{Lavanderia} sports_esports{Videogiochi} phone_android{Telefonia mobile} security{Sicurezza} handyman{Manutenzione} cleaning_services{Pulizie} category{Categoria} other{Categoria}}'**
  String categoryIconLabel(String iconKey);

  /// Placeholder text inside the search field of CategoryIconPicker
  ///
  /// In it, this message translates to:
  /// **'Cerca icona...'**
  String get categoryIconPickerSearchHint;

  /// Nome visualizzato per la categoria di sistema Rette
  ///
  /// In it, this message translates to:
  /// **'Rette'**
  String get categoryNameCare;

  /// Nome visualizzato per la categoria di sistema Rateizzazioni e BNPL
  ///
  /// In it, this message translates to:
  /// **'Rateizzazioni'**
  String get categoryNameInstallments;

  /// Nome visualizzato per la categoria di sistema Assicurazioni
  ///
  /// In it, this message translates to:
  /// **'Assicurazioni'**
  String get categoryNameInsurance;

  /// Nome visualizzato per la categoria di sistema Canoni e Affitti
  ///
  /// In it, this message translates to:
  /// **'Canoni'**
  String get categoryNameLeases;

  /// Nome visualizzato per la categoria di sistema Finanziamenti e Mutui
  ///
  /// In it, this message translates to:
  /// **'Finanziamenti'**
  String get categoryNameLoans;

  /// Nome visualizzato per la categoria di sistema Abbonamenti
  ///
  /// In it, this message translates to:
  /// **'Abbonamenti'**
  String get categoryNameSubscriptions;

  /// Nome visualizzato per la categoria di sistema Tributi
  ///
  /// In it, this message translates to:
  /// **'Tributi'**
  String get categoryNameTaxes;

  /// Nome visualizzato per la categoria di sistema Utenze e Bollette
  ///
  /// In it, this message translates to:
  /// **'Utenze'**
  String get categoryNameUtilities;

  /// Sottotitolo descrittivo per la categoria Rette
  ///
  /// In it, this message translates to:
  /// **'Asili nido, rette scolastiche, mense e strutture di cura/RSA'**
  String get categorySubtitleCare;

  /// Sottotitolo descrittivo per la categoria Rateizzazioni
  ///
  /// In it, this message translates to:
  /// **'Acquisti dilazionati a rate brevi e Buy Now Pay Later'**
  String get categorySubtitleInstallments;

  /// Sottotitolo descrittivo per la categoria Assicurazioni
  ///
  /// In it, this message translates to:
  /// **'Polizze per veicoli, casa, salute, vita e tutela legale'**
  String get categorySubtitleInsurance;

  /// Sottotitolo descrittivo per la categoria Canoni
  ///
  /// In it, this message translates to:
  /// **'Affitti di immobili, locazioni e noleggi a lungo termine'**
  String get categorySubtitleLeases;

  /// Sottotitolo descrittivo per la categoria Finanziamenti
  ///
  /// In it, this message translates to:
  /// **'Mutui ipotecari, prestiti personali e debiti bancari'**
  String get categorySubtitleLoans;

  /// Sottotitolo descrittivo per la categoria Abbonamenti
  ///
  /// In it, this message translates to:
  /// **'Servizi digitali, streaming, software, palestre e club'**
  String get categorySubtitleSubscriptions;

  /// Sottotitolo descrittivo per la categoria Tributi
  ///
  /// In it, this message translates to:
  /// **'Tasse periodiche, bollo auto, imposte e quote ordini/albi'**
  String get categorySubtitleTaxes;

  /// Sottotitolo descrittivo per la categoria Utenze
  ///
  /// In it, this message translates to:
  /// **'Forniture energetiche, acqua, telefonia, fibra e condominio'**
  String get categorySubtitleUtilities;

  /// Etichetta pulsante distruttivo con conto alla rovescia prima che diventi cliccabile
  ///
  /// In it, this message translates to:
  /// **'{action} ({seconds}s)'**
  String commonActionCountdown(String action, int seconds);

  /// Fallback SnackBar message shown when an unexpected error occurs during a user action.
  ///
  /// In it, this message translates to:
  /// **'Operazione non riuscita. Riprova.'**
  String get commonActionFailedSnackbar;

  /// Etichetta generica del pulsante per annullare un'operazione o chiudere un dialogo
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get commonCancel;

  /// Etichetta generica per chiudere un foglio modale o una vista
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get commonClose;

  /// Tooltip di accessibilità per il pulsante di decremento numerico
  ///
  /// In it, this message translates to:
  /// **'Decrementa'**
  String get commonDecrement;

  /// Tooltip di accessibilità per il pulsante di incremento numerico
  ///
  /// In it, this message translates to:
  /// **'Incrementa'**
  String get commonIncrement;

  /// Generic explanatory subtitle shown below the load error heading.
  ///
  /// In it, this message translates to:
  /// **'Si è verificato un problema imprevisto. Riprova tra un momento.'**
  String get commonLoadErrorDescription;

  /// Generic error heading displayed when a screen fails to load its data.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare i dati'**
  String get commonLoadErrorTitle;

  /// Button label to retry a failed data load operation.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get commonRetryAction;

  /// Action label in SnackBar to revert a recent user action
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get commonUndo;

  /// Sottotitolo opzione correzione refuso nel foglio di modifica contrattuale
  ///
  /// In it, this message translates to:
  /// **'Rettifica retroattivamente un refuso o un errore di digitazione.'**
  String get contractChangeFixTypoSubtitle;

  /// Titolo opzione correzione refuso nel foglio di modifica contrattuale
  ///
  /// In it, this message translates to:
  /// **'Correggi un errore'**
  String get contractChangeFixTypoTitle;

  /// Sottotitolo opzione nuova tariffa da oggi nel foglio di modifica contrattuale
  ///
  /// In it, this message translates to:
  /// **'Conserva lo storico passato intatto al centesimo. La nuova tariffa decorre dal 1° del mese corrente.'**
  String get contractChangeNewRateSubtitle;

  /// Titolo opzione nuova tariffa da oggi nel foglio di modifica contrattuale
  ///
  /// In it, this message translates to:
  /// **'Nuova tariffa da oggi (Consigliato)'**
  String get contractChangeNewRateTitle;

  /// Sottotitolo del foglio di disambiguazione modifica contrattuale
  ///
  /// In it, this message translates to:
  /// **'Hai modificato le condizioni finanziarie di una spesa con scadenze pregresse consolidate.'**
  String get contractChangeSheetSubtitle;

  /// Titolo del foglio di disambiguazione modifica contrattuale
  ///
  /// In it, this message translates to:
  /// **'Modifica condizioni contrattuali'**
  String get contractChangeSheetTitle;

  /// Pulsante per creare la prima spesa dallo stato vuoto
  ///
  /// In it, this message translates to:
  /// **'Aggiungi prima spesa'**
  String get dashboardAddFirstExpenseAction;

  /// Etichetta per lo stipendio base mensile configurato nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Stipendio base'**
  String get dashboardBaseSalaryLabel;

  /// Etichetta per il totale delle uscite di cassa programmate nel mese nella card riassuntiva
  ///
  /// In it, this message translates to:
  /// **'Uscite del mese'**
  String get dashboardCashFlowExpensesLabel;

  /// Etichetta nella card di spesa per indicare una ricorrenza senza scadenza
  ///
  /// In it, this message translates to:
  /// **'Spesa continuativa'**
  String get dashboardContinuousExpense;

  /// Badge di ricorrenza continuativa per intervallo plurimensile
  ///
  /// In it, this message translates to:
  /// **'∞ Ogni {months} mesi'**
  String dashboardContinuousInfinityEveryNMonths(int months);

  /// Badge di ricorrenza continuativa mensile
  ///
  /// In it, this message translates to:
  /// **'∞ Mensile'**
  String get dashboardContinuousInfinityMonthly;

  /// Badge di ricorrenza continuativa settimanale
  ///
  /// In it, this message translates to:
  /// **'∞ Settimanale'**
  String get dashboardContinuousInfinityWeekly;

  /// Badge di ricorrenza continuativa annuale
  ///
  /// In it, this message translates to:
  /// **'∞ Annuale'**
  String get dashboardContinuousInfinityYearly;

  /// Etichetta per l'importo delle spese già scadute e addebitate nel mese corrente
  ///
  /// In it, this message translates to:
  /// **'Già addebitati'**
  String get dashboardDebitedThisMonthLabel;

  /// Etichetta della barra di avanzamento degli addebiti del mese
  ///
  /// In it, this message translates to:
  /// **'Progresso mensile'**
  String get dashboardDebitsCompletionLabel;

  /// Valore testuale del completamento addebiti con importi e percentuale
  ///
  /// In it, this message translates to:
  /// **'{debited} di {total} ({percentage}%)'**
  String dashboardDebitsCompletionValue(String debited, String total, int percentage);

  /// Etichetta di accessibilità per il selettore della modalità di calcolo nella dashboard
  ///
  /// In it, this message translates to:
  /// **'Modalità di calcolo dashboard'**
  String get dashboardDisplayModeA11yLabel;

  /// Data del prossimo addebito per una spesa ricorrente
  ///
  /// In it, this message translates to:
  /// **'Addebito il {date}'**
  String dashboardDueDateFormatted(String date);

  /// Indicatore per una spesa con scadenza oggi
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get dashboardDueDateToday;

  /// Indicatore per una spesa con scadenza domani
  ///
  /// In it, this message translates to:
  /// **'Domani'**
  String get dashboardDueDateTomorrow;

  /// Azione per modificare o sovrascrivere l'entrata del mese
  ///
  /// In it, this message translates to:
  /// **'Modifica entrata'**
  String get dashboardEditIncomeAction;

  /// Descrizione dello stato vuoto delle spese con invito all'inserimento
  ///
  /// In it, this message translates to:
  /// **'Aggiungi le tue spese fisse, bollette e abbonamenti per calcolare il tuo netto mensile.'**
  String get dashboardEmptyExpensesDescription;

  /// Titolo dello stato vuoto quando non vi sono spese memorizzate
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa registrata'**
  String get dashboardEmptyExpensesTitle;

  /// Pulsante per tentare nuovamente il caricamento dei dati della dashboard
  ///
  /// In it, this message translates to:
  /// **'Ricarica'**
  String get dashboardErrorRetryAction;

  /// Titolo mostrato in caso di errore asincrono di caricamento della dashboard
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare la dashboard'**
  String get dashboardErrorTitle;

  /// Etichetta del subtotale costi fissi ricorrenti mensili
  ///
  /// In it, this message translates to:
  /// **'Costi fissi'**
  String get dashboardFixedExpensesLabel;

  /// Badge che indica che l'entrata del mese corrente è stata sovrascritta rispetto allo stipendio base
  ///
  /// In it, this message translates to:
  /// **'Variata'**
  String get dashboardIncomeOverrideBadge;

  /// Sottotitolo del banner informativo quando non vi sono spese memorizzate
  ///
  /// In it, this message translates to:
  /// **'Aggiungi la tua prima spesa per monitorare le scadenze.'**
  String get dashboardInsightAddFirst;

  /// Titolo del banner informativo quando tutte le uscite del mese sono state addebitate
  ///
  /// In it, this message translates to:
  /// **'Tutti gli addebiti del mese completati'**
  String get dashboardInsightAllDebited;

  /// Sottotitolo del banner informativo quando non ci sono ulteriori addebiti nel mese
  ///
  /// In it, this message translates to:
  /// **'Nessun ulteriore prelievo previsto per questo mese.'**
  String get dashboardInsightAllDebitedSub;

  /// Titolo del banner informativo quando vi è una spesa in scadenza nella data odierna
  ///
  /// In it, this message translates to:
  /// **'1 spesa in scadenza oggi'**
  String get dashboardInsightDueToday;

  /// Titolo del banner informativo quando vi è una spesa in scadenza domani
  ///
  /// In it, this message translates to:
  /// **'1 spesa in scadenza domani'**
  String get dashboardInsightDueTomorrow;

  /// Sottotitolo del banner informativo con importo, data e titolo del prossimo addebito
  ///
  /// In it, this message translates to:
  /// **'Prossimo addebito: {amount} il {date} ({title})'**
  String dashboardInsightNextDebit(String amount, String date, String title);

  /// Titolo del banner informativo quando non ci sono spese registrate nel sistema
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa fissa attiva al momento'**
  String get dashboardInsightNoExpenses;

  /// Titolo del banner informativo quando non vi sono scadenze imminenti
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa nei prossimi {days} giorni'**
  String dashboardInsightUpcomingDays(int days);

  /// Avanzamento del piano rateale per spese con scadenza definita
  ///
  /// In it, this message translates to:
  /// **'Rata {completed} di {total}'**
  String dashboardInstallmentProgress(int completed, int total);

  /// Etichetta per la modalità di calcolo spalmato (media mensile normalizzata) nel selettore della dashboard
  ///
  /// In it, this message translates to:
  /// **'Spalmato (Media)'**
  String get dashboardModeAccrual;

  /// Descrizione contestuale per la modalità spalmato
  ///
  /// In it, this message translates to:
  /// **'Media mensile normalizzata'**
  String get dashboardModeAccrualDescription;

  /// Etichetta per la modalità di calcolo cassa mese (esborso effettivo nel mese solare) nel selettore della dashboard
  ///
  /// In it, this message translates to:
  /// **'Cassa Mese'**
  String get dashboardModeCashFlow;

  /// Descrizione contestuale per la modalità cassa mese
  ///
  /// In it, this message translates to:
  /// **'Esborso effettivo del mese'**
  String get dashboardModeCashFlowDescription;

  /// Etichetta di accessibilità per tornare al mese odierno
  ///
  /// In it, this message translates to:
  /// **'Torna al mese corrente'**
  String get dashboardMonthCapsuleCurrent;

  /// Etichetta di accessibilità per il pulsante del mese successivo
  ///
  /// In it, this message translates to:
  /// **'Mese successivo'**
  String get dashboardMonthCapsuleNext;

  /// Etichetta di accessibilità per il pulsante del mese precedente
  ///
  /// In it, this message translates to:
  /// **'Mese precedente'**
  String get dashboardMonthCapsulePrev;

  /// Etichetta della card o KPI per le entrate mensili
  ///
  /// In it, this message translates to:
  /// **'Entrata Mese'**
  String get dashboardMonthlyIncomeLabel;

  /// Etichetta per il totale mensile normalizzato delle uscite fisse nella card di riepilogo
  ///
  /// In it, this message translates to:
  /// **'Totale uscite fisse mensili'**
  String get dashboardMonthlyTotalLabel;

  /// Valore del margine di budget residuo disponibile
  ///
  /// In it, this message translates to:
  /// **'{amount} disponibili'**
  String dashboardNetMarginAvailable(String amount);

  /// Etichetta del KPI per il margine economico disponibile rispetto al budget
  ///
  /// In it, this message translates to:
  /// **'Margine netto'**
  String get dashboardNetMarginLabel;

  /// Etichetta del Floating Action Button per creare una nuova spesa
  ///
  /// In it, this message translates to:
  /// **'Nuova spesa'**
  String get dashboardNewExpenseFab;

  /// Descrizione del banner che invita l'utente a impostare lo stipendio mensile
  ///
  /// In it, this message translates to:
  /// **'Imposta il tuo stipendio netto mensile per scoprire quanto ti resta Al Netto dopo le spese fisse.'**
  String get dashboardNoIncomeDescription;

  /// Titolo del banner promozionale che invita a configurare un'entrata mensile
  ///
  /// In it, this message translates to:
  /// **'Nessun dato sulle entrate'**
  String get dashboardNoIncomeTitle;

  /// Fallback description in Dashboard upcoming empty state when all active expenses fall outside the selected window
  ///
  /// In it, this message translates to:
  /// **'Tutte le tue spese attive scadono oltre questa finestra.'**
  String get dashboardNoUpcomingInWindowDescription;

  /// Smart empty state description showing the next scheduled expense beyond the selected Dashboard window
  ///
  /// In it, this message translates to:
  /// **'Prossimo addebito: {title} ({amount}) il {date}.'**
  String dashboardNoUpcomingInWindowNextExpense(String title, String amount, String date);

  /// Title in Dashboard upcoming empty state when no bills are due within the configured window
  ///
  /// In it, this message translates to:
  /// **'Nessuna scadenza nei prossimi {days} giorni'**
  String dashboardNoUpcomingInWindowTitle(int days);

  /// Descrizione dello stato vuoto della lista scadenze in dashboard quando esistono spese ma nessuna è attiva nel mese visualizzato
  ///
  /// In it, this message translates to:
  /// **'Tutte le spese registrate sono in pausa o concluse in questo periodo.'**
  String get dashboardNoUpcomingMonthDescription;

  /// Titolo dello stato vuoto della lista scadenze in dashboard quando esistono spese ma nessuna è attiva nel mese visualizzato
  ///
  /// In it, this message translates to:
  /// **'Nessun addebito attivo questo mese'**
  String get dashboardNoUpcomingMonthTitle;

  /// Valore delle uscite ancora pendenti di addebito nel mese
  ///
  /// In it, this message translates to:
  /// **'{amount} da addebitare'**
  String dashboardPendingToDebit(String amount);

  /// Suffisso di periodicità per importo spesa con intervallo plurimensile
  ///
  /// In it, this message translates to:
  /// **'/ {months}m'**
  String dashboardPeriodSuffixEveryNMonths(int months);

  /// Suffisso di periodicità per importo spesa mensile
  ///
  /// In it, this message translates to:
  /// **'/ mese'**
  String get dashboardPeriodSuffixMonthly;

  /// Suffisso di periodicità per importo spesa settimanale
  ///
  /// In it, this message translates to:
  /// **'/ sett'**
  String get dashboardPeriodSuffixWeekly;

  /// Suffisso di periodicità per importo spesa annuale
  ///
  /// In it, this message translates to:
  /// **'/ anno'**
  String get dashboardPeriodSuffixYearly;

  /// Etichetta per l'importo delle spese ancora pendenti di addebito nel mese corrente
  ///
  /// In it, this message translates to:
  /// **'Ancora da addebitare'**
  String get dashboardRemainingThisMonthLabel;

  /// Sottotitolo descrittivo per la metrica Safe to Spend
  ///
  /// In it, this message translates to:
  /// **'Capienza di spesa libera'**
  String get dashboardSafeToSpendSubtitle;

  /// Titolo principale dell'indicatore Safe to Spend nella dashboard
  ///
  /// In it, this message translates to:
  /// **'Al Netto per te'**
  String get dashboardSafeToSpendTitle;

  /// Titolo primario dell'hero card di riepilogo delle spese ricorrenti della dashboard
  ///
  /// In it, this message translates to:
  /// **'Uscite fisse programmate'**
  String get dashboardScheduledFixedExpensesTitle;

  /// Azione che invita l'utente a configurare lo stipendio per abilitare il calcolo Safe to Spend
  ///
  /// In it, this message translates to:
  /// **'Imposta stipendio'**
  String get dashboardSetIncomeAction;

  /// Stato positivo: margine di spesa libera ampio e uscite ricorrenti ampiamente entro le entrate
  ///
  /// In it, this message translates to:
  /// **'Nel limite'**
  String get dashboardStatusComfortable;

  /// Stato di attenzione: uscite ricorrenti vicine al limite delle entrate
  ///
  /// In it, this message translates to:
  /// **'Margine ridotto'**
  String get dashboardStatusConstrained;

  /// Stato critico: uscite ricorrenti superiori alle entrate mensili
  ///
  /// In it, this message translates to:
  /// **'Disavanzo'**
  String get dashboardStatusDeficit;

  /// Badge contatore del numero di spese ricorrenti in scadenza
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna spesa} =1{1 spesa} other{{count} spese}}'**
  String dashboardUpcomingCount(int count);

  /// Compact badge in Dashboard upcoming section header showing count and total amount due in the window
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 · {total}} other{{count} · {total}}}'**
  String dashboardUpcomingHeaderSummary(int count, String total);

  /// Titolo della sezione delle prossime spese in scadenza
  ///
  /// In it, this message translates to:
  /// **'Prossime scadenze'**
  String get dashboardUpcomingTitle;

  /// TalkBack accessibility label for a Dashboard upcoming window preset chip
  ///
  /// In it, this message translates to:
  /// **'Mostra scadenze nei prossimi {days} giorni'**
  String dashboardUpcomingWindowA11yLabel(int days);

  /// Short day-window preset chip label on Dashboard and Settings
  ///
  /// In it, this message translates to:
  /// **'{days}g'**
  String dashboardUpcomingWindowDayShort(int days);

  /// Pulsante per visualizzare l'elenco completo di tutte le spese
  ///
  /// In it, this message translates to:
  /// **'Vedi tutte'**
  String get dashboardViewAllExpensesAction;

  /// Sottotitolo per l'opzione di esportazione in formato CSV
  ///
  /// In it, this message translates to:
  /// **'Compatibile con qualsiasi foglio di calcolo, codifica UTF-8 BOM'**
  String get dataExportCsvSubtitle;

  /// Titolo per l'opzione di esportazione in formato CSV
  ///
  /// In it, this message translates to:
  /// **'Tabella CSV standard (.csv)'**
  String get dataExportCsvTitle;

  /// Pulsante per scaricare il template standard vuoto per la compilazione offline
  ///
  /// In it, this message translates to:
  /// **'Scarica Template Standard'**
  String get dataExportDownloadTemplate;

  /// Sottotitolo per l'opzione di esportazione in formato Excel o Fogli Google
  ///
  /// In it, this message translates to:
  /// **'Multi-tab con riepilogo per pilastro ed elenco completo delle spese'**
  String get dataExportExcelSubtitle;

  /// Titolo per l'opzione di esportazione in formato Excel o Fogli Google
  ///
  /// In it, this message translates to:
  /// **'Foglio Excel / Fogli Google (.xlsx)'**
  String get dataExportExcelTitle;

  /// Sottotitolo per l'opzione di backup completo in formato JSON
  ///
  /// In it, this message translates to:
  /// **'Fedeltà 100% di categorie, profilo, entrate e spese per ripristino o trasferimento'**
  String get dataExportJsonSubtitle;

  /// Titolo per l'opzione di backup completo in formato JSON
  ///
  /// In it, this message translates to:
  /// **'Backup completo AlNetto (.json)'**
  String get dataExportJsonTitle;

  /// Sottotitolo del bottom sheet di esportazione dati
  ///
  /// In it, this message translates to:
  /// **'Scegli il formato desiderato per esportare o analizzare le tue spese'**
  String get dataExportSubtitle;

  /// Etichetta per il download del template in formato CSV
  ///
  /// In it, this message translates to:
  /// **'Template CSV (.csv)'**
  String get dataExportTemplateCsv;

  /// Etichetta per il download del template in formato Excel
  ///
  /// In it, this message translates to:
  /// **'Template Excel (.xlsx)'**
  String get dataExportTemplateXlsx;

  /// Titolo del bottom sheet di esportazione dati
  ///
  /// In it, this message translates to:
  /// **'Esporta dati e spese'**
  String get dataExportTitle;

  /// Badge che contraddistingue l'importazione universale assistita da intelligenza artificiale in arrivo con AlNetto PRO
  ///
  /// In it, this message translates to:
  /// **'AI Smart Import · In arrivo con PRO'**
  String get dataImportAiProBadge;

  /// Descrizione informativa trasparente della funzionalità di importazione AI in arrivo con AlNetto PRO
  ///
  /// In it, this message translates to:
  /// **'In arrivo con AlNetto PRO: carica qualsiasi file CSV o Excel anche disordinato e l\'AI convertirà le spese al volo. Tocca per l\'accesso anticipato.'**
  String get dataImportAiProDescription;

  /// Azione per deselezionare tutte le spese candidate nella schermata di revisione
  ///
  /// In it, this message translates to:
  /// **'Deseleziona tutte'**
  String get dataImportDeselectAll;

  /// Avviso informativo con link per scaricare il template standard
  ///
  /// In it, this message translates to:
  /// **'Vuoi compilare le tue spese offline? Scarica il nostro template gratuito.'**
  String get dataImportDownloadTemplateNotice;

  /// Localized error shown when Gemini AI tabular conversion fails
  ///
  /// In it, this message translates to:
  /// **'Conversione AI non riuscita. Verifica la connessione e riprova.'**
  String get dataImportErrorAiFailed;

  /// Localized error shown when Gemini AI returns an empty or malformed response
  ///
  /// In it, this message translates to:
  /// **'Risposta AI non valida. Riprova o usa il template AlNetto.'**
  String get dataImportErrorAiInvalidResponse;

  /// Localized error shown when Gemini AI detects no recurring expenses in a spreadsheet
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa ricorrente individuata nel file selezionato.'**
  String get dataImportErrorAiNoExpenses;

  /// Localized error shown when Firebase AI is not initialized
  ///
  /// In it, this message translates to:
  /// **'L\'importazione AI non è disponibile al momento.'**
  String get dataImportErrorAiUnavailable;

  /// Localized error shown when persisting imported expense candidates fails
  ///
  /// In it, this message translates to:
  /// **'Errore durante il salvataggio delle spese importate.'**
  String get dataImportErrorCommitFailed;

  /// Localized error shown when an uploaded Excel workbook contains no sheets
  ///
  /// In it, this message translates to:
  /// **'Il file Excel selezionato è vuoto.'**
  String get dataImportErrorEmptyWorkbook;

  /// Localized error shown when the selected import file exceeds the 10 MB limit
  ///
  /// In it, this message translates to:
  /// **'Il file supera la dimensione massima consentita (10 MB).'**
  String get dataImportErrorFileTooLarge;

  /// Generic localized error shown when importing a file fails unexpectedly
  ///
  /// In it, this message translates to:
  /// **'Impossibile importare il file selezionato.'**
  String get dataImportErrorGeneric;

  /// Localized error shown when parsing a corrupted or invalid Excel file fails
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere il file Excel. Verifica che non sia danneggiato.'**
  String get dataImportErrorInvalidExcel;

  /// Localized error shown when a JSON import or backup file is malformed or invalid
  ///
  /// In it, this message translates to:
  /// **'Il file JSON non è valido o è danneggiato.'**
  String get dataImportErrorInvalidJson;

  /// Localized error shown when a legacy JSON import contains no valid expenses
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa valida trovata nel file JSON.'**
  String get dataImportErrorNoJsonExpenses;

  /// Localized error shown when an uploaded CSV or Excel sheet has no data rows
  ///
  /// In it, this message translates to:
  /// **'Nessuna riga di dati trovata nel foglio di calcolo.'**
  String get dataImportErrorNoRows;

  /// Etichetta del pulsante di conferma nel dialogo di incolla testo per l'importazione
  ///
  /// In it, this message translates to:
  /// **'Analizza'**
  String get dataImportPasteConfirmAction;

  /// Placeholder del campo di testo nel dialogo di incolla testo per l'importazione
  ///
  /// In it, this message translates to:
  /// **'Incolla righe CSV, testo da foglio di calcolo o backup JSON...'**
  String get dataImportPasteDialogHint;

  /// Pulsante per incollare direttamente testo CSV o JSON negli appunti
  ///
  /// In it, this message translates to:
  /// **'Incolla testo diretto'**
  String get dataImportPasteTextAction;

  /// Pulsante per aprire il selettore file di sistema per l'importazione
  ///
  /// In it, this message translates to:
  /// **'Seleziona file (.xlsx, .csv, .json)'**
  String get dataImportPickFileAction;

  /// Messaggio visualizzato agli utenti Free quando caricano un file arbitrario non strutturato, chiarendo che l'import AI è in arrivo con AlNetto PRO
  ///
  /// In it, this message translates to:
  /// **'Questo file ha una struttura libera: l\'importazione automatica con AI è in arrivo con AlNetto PRO. Iscriviti per l\'accesso anticipato oppure usa subito il template standard gratuito.'**
  String get dataImportProGateMessage;

  /// Titolo del dialogo informativo per la funzionalità AI smart import in arrivo con AlNetto PRO
  ///
  /// In it, this message translates to:
  /// **'In arrivo con AlNetto PRO'**
  String get dataImportProGateTitle;

  /// Pulsante di conferma per salvare le spese selezionate nel database locale
  ///
  /// In it, this message translates to:
  /// **'Importa {count, plural, =1{1 spesa} other{{count} spese}}'**
  String dataImportReviewCommitAction(int count);

  /// Conteggio delle spese rilevate nel file importato
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 spesa individuata} other{{count} spese individuate}}'**
  String dataImportReviewDetected(int count);

  /// Badge che indica che le spese sono state estratte tramite intelligenza artificiale
  ///
  /// In it, this message translates to:
  /// **'Convertito con AI (PRO)'**
  String get dataImportReviewSourceAi;

  /// Badge che indica che le spese provengono da un export standard AlNetto
  ///
  /// In it, this message translates to:
  /// **'Formato Standard AlNetto'**
  String get dataImportReviewSourceStandard;

  /// Badge che indica che le spese provengono da un template AlNetto compilato
  ///
  /// In it, this message translates to:
  /// **'Template AlNetto (Arricchito)'**
  String get dataImportReviewSourceTemplate;

  /// Titolo del bottom sheet di revisione delle spese candidate
  ///
  /// In it, this message translates to:
  /// **'Revisione spese da importare'**
  String get dataImportReviewTitle;

  /// Riepilogo dell'impatto mensile delle spese selezionate
  ///
  /// In it, this message translates to:
  /// **'Totale mensile: {amount}'**
  String dataImportReviewTotalCommitment(String amount);

  /// Azione per selezionare tutte le spese candidate nella schermata di revisione
  ///
  /// In it, this message translates to:
  /// **'Seleziona tutte'**
  String get dataImportSelectAll;

  /// Contatore delle spese selezionate rispetto al totale delle candidate da importare
  ///
  /// In it, this message translates to:
  /// **'{selected} su {total} selezionate'**
  String dataImportSelectedCandidatesCount(int selected, int total);

  /// Sottotitolo del bottom sheet di importazione dati
  ///
  /// In it, this message translates to:
  /// **'Carica un backup AlNetto, un foglio standard o qualsiasi file Excel/CSV con l\'AI'**
  String get dataImportSubtitle;

  /// Messaggio di notifica dopo il salvataggio con successo delle spese importate
  ///
  /// In it, this message translates to:
  /// **'Importazione completata: {count, plural, =1{1 spesa aggiunta} other{{count} spese aggiunte}}!'**
  String dataImportSuccessSnackbar(int count);

  /// Titolo del bottom sheet di importazione dati
  ///
  /// In it, this message translates to:
  /// **'Importa dati e spese'**
  String get dataImportTitle;

  /// Pulsante per tornare all'elenco delle spese dalla schermata di dettaglio
  ///
  /// In it, this message translates to:
  /// **'Torna alle spese'**
  String get expenseDetailBackAction;

  /// Etichetta del pulsante per eliminare la spesa visualizzata
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get expenseDetailDeleteAction;

  /// Pulsante di conferma definitiva eliminazione della spesa nel dialogo
  ///
  /// In it, this message translates to:
  /// **'Elimina spesa'**
  String get expenseDetailDeleteConfirmAction;

  /// Messaggio di avviso nel dialogo di conferma eliminazione spesa
  ///
  /// In it, this message translates to:
  /// **'Sei sicuro di voler eliminare questa spesa? L\'operazione è irreversibile e rimuoverà definitivamente la voce dal database.'**
  String get expenseDetailDeleteConfirmMessage;

  /// Titolo del dialogo di conferma eliminazione spesa
  ///
  /// In it, this message translates to:
  /// **'Eliminare spesa?'**
  String get expenseDetailDeleteConfirmTitle;

  /// Etichetta del pulsante per confermare l'eliminazione definitiva e distruttiva di una spesa
  ///
  /// In it, this message translates to:
  /// **'Elimina definitivamente'**
  String get expenseDetailDeletePermanentConfirm;

  /// Messaggio di avviso di pericolo nel dialogo di eliminazione definitiva
  ///
  /// In it, this message translates to:
  /// **'Attenzione: eliminare questa spesa cancellerà per sempre tutti i dati e i grafici dei mesi passati. Se hai solo disdetto il servizio, usa invece \'Termina contratto\'.'**
  String get expenseDetailDeleteWarningMessage;

  /// Titolo del dialogo di avviso per eliminazione definitiva
  ///
  /// In it, this message translates to:
  /// **'Eliminazione definitiva'**
  String get expenseDetailDeleteWarningTitle;

  /// Messaggio di conferma visualizzato via SnackBar dopo l'eliminazione della spesa
  ///
  /// In it, this message translates to:
  /// **'Spesa eliminata'**
  String get expenseDetailDeletedToast;

  /// Pulsante d'azione per accedere alla modifica della spesa
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get expenseDetailEditAction;

  /// Informational banner shown when the expense contract has ended
  ///
  /// In it, this message translates to:
  /// **'Contratto terminato: non concorre più alle uscite correnti o future, ma lo storico dei mesi passati resta conservato.'**
  String get expenseDetailEndedBanner;

  /// Testo che indica l'assenza di una data di scadenza per la spesa
  ///
  /// In it, this message translates to:
  /// **'A tempo indeterminato'**
  String get expenseDetailIndefinite;

  /// Titolo della card dedicata al piano di ammortamento e rate
  ///
  /// In it, this message translates to:
  /// **'Piano rateale'**
  String get expenseDetailInstallmentPlanTitle;

  /// Etichetta per il conteggio delle rate già pagate alla data corrente
  ///
  /// In it, this message translates to:
  /// **'Rate pagate'**
  String get expenseDetailInstallmentsCompletedLabel;

  /// Etichetta per il conteggio delle rate ancora da pagare
  ///
  /// In it, this message translates to:
  /// **'Rate rimanenti'**
  String get expenseDetailInstallmentsRemainingLabel;

  /// Etichetta per l'importo normalizzato su base mensile
  ///
  /// In it, this message translates to:
  /// **'Equivalente mensile'**
  String get expenseDetailMonthlyEquivalentLabel;

  /// Etichetta per la data del prossimo addebito programmato
  ///
  /// In it, this message translates to:
  /// **'Prossima scadenza'**
  String get expenseDetailNextDueDateLabel;

  /// Testo quando non vi sono addebiti futuri (ad es. per spesa conclusa)
  ///
  /// In it, this message translates to:
  /// **'Nessuna scadenza programmata'**
  String get expenseDetailNoDueDate;

  /// Titolo dello stato visualizzato quando la spesa richiesta non esiste o è stata cancellata
  ///
  /// In it, this message translates to:
  /// **'Spesa non trovata'**
  String get expenseDetailNotFound;

  /// Descrizione esplicativa dello stato spesa non trovata
  ///
  /// In it, this message translates to:
  /// **'La spesa richiesta non esiste più o è stata rimossa dall\'archivio.'**
  String get expenseDetailNotFoundDesc;

  /// Intestazione del riquadro contenente le note libere della spesa
  ///
  /// In it, this message translates to:
  /// **'Note'**
  String get expenseDetailNotesLabel;

  /// Pulsante per sospendere temporaneamente una spesa attiva
  ///
  /// In it, this message translates to:
  /// **'Metti in pausa'**
  String get expenseDetailPauseAction;

  /// Pulsante di conferma per mettere in pausa una spesa
  ///
  /// In it, this message translates to:
  /// **'Conferma pausa'**
  String get expenseDetailPauseConfirm;

  /// Etichetta per selezionare la data di riattivazione programmata
  ///
  /// In it, this message translates to:
  /// **'Data di riattivazione (opzionale)'**
  String get expenseDetailPauseDateLabel;

  /// Opzione per mettere in pausa a tempo indeterminato
  ///
  /// In it, this message translates to:
  /// **'A tempo indeterminato'**
  String get expenseDetailPauseIndefinite;

  /// Opzione per mettere in pausa fino a una data programmata
  ///
  /// In it, this message translates to:
  /// **'Fino a una data specifica'**
  String get expenseDetailPauseScheduled;

  /// Sottotitolo del foglio modale per mettere in pausa una spesa
  ///
  /// In it, this message translates to:
  /// **'Sospende i pagamenti futuri senza cancellare la memoria dei mesi in cui la spesa era attiva ed è stata pagata.'**
  String get expenseDetailPauseSheetSubtitle;

  /// Titolo del foglio modale per mettere in pausa una spesa
  ///
  /// In it, this message translates to:
  /// **'Metti in pausa spesa'**
  String get expenseDetailPauseSheetTitle;

  /// Banner informativo visualizzato quando la spesa è in pausa
  ///
  /// In it, this message translates to:
  /// **'Spesa temporaneamente sospesa: non concorre al calcolo delle prossime scadenze.'**
  String get expenseDetailPausedBanner;

  /// Messaggio di notifica dopo aver sospeso la spesa
  ///
  /// In it, this message translates to:
  /// **'Spesa messa in pausa'**
  String get expenseDetailPausedToast;

  /// Etichetta sopra il badge della categoria principale della spesa
  ///
  /// In it, this message translates to:
  /// **'Categoria principale'**
  String get expenseDetailPrimaryCategoryLabel;

  /// Etichetta indicante la periodicità contrattuale dell'addebito
  ///
  /// In it, this message translates to:
  /// **'Cadenza ricorrenza'**
  String get expenseDetailRecurrenceLabel;

  /// Dettaglio informativo del promemoria attivo per una spesa
  ///
  /// In it, this message translates to:
  /// **'Promemoria attivo ({daysBefore, plural, =0{il giorno stesso} =1{1 giorno prima} other{{daysBefore} giorni prima}} alle {time})'**
  String expenseDetailReminderActive(int daysBefore, String time);

  /// Dettaglio informativo quando il promemoria è spento per la specifica spesa
  ///
  /// In it, this message translates to:
  /// **'Promemoria disattivato per questa spesa'**
  String get expenseDetailReminderDisabled;

  /// Toast informativo dopo aver attivato il promemoria per la spesa
  ///
  /// In it, this message translates to:
  /// **'Promemoria attivato per questa spesa'**
  String get expenseDetailReminderToggledActiveToast;

  /// Toast informativo dopo aver disattivato il promemoria per la spesa
  ///
  /// In it, this message translates to:
  /// **'Promemoria disattivato per questa spesa'**
  String get expenseDetailReminderToggledDisabledToast;

  /// Pulsante per riattivare una spesa precedentemente sospesa
  ///
  /// In it, this message translates to:
  /// **'Riprendi spesa'**
  String get expenseDetailResumeAction;

  /// Messaggio di notifica dopo aver riattivato la spesa
  ///
  /// In it, this message translates to:
  /// **'Spesa riattivata'**
  String get expenseDetailResumedToast;

  /// Etichetta sopra l'elenco dei tag e categorie secondarie
  ///
  /// In it, this message translates to:
  /// **'Tag secondari'**
  String get expenseDetailSecondaryTagsLabel;

  /// Etichetta per l'importo nominale pagato a ciascuna cadenza
  ///
  /// In it, this message translates to:
  /// **'Singolo addebito'**
  String get expenseDetailSingleChargeLabel;

  /// Azione per disdire o terminare un contratto preservando lo storico
  ///
  /// In it, this message translates to:
  /// **'Termina contratto'**
  String get expenseDetailTerminateAction;

  /// Pulsante di conferma per terminare e archiviare un contratto
  ///
  /// In it, this message translates to:
  /// **'Termina contratto'**
  String get expenseDetailTerminateConfirm;

  /// Messaggio esplicativo nel dialogo di disdetta e archiviazione del contratto
  ///
  /// In it, this message translates to:
  /// **'La spesa verrà archiviata: non sarà più conteggiata nelle uscite correnti o future, ma lo storico dei mesi passati rimarrà perfettamente conservato.'**
  String get expenseDetailTerminateDialogMessage;

  /// Titolo del dialogo di disdetta e archiviazione del contratto
  ///
  /// In it, this message translates to:
  /// **'Vuoi terminare questo contratto?'**
  String get expenseDetailTerminateDialogTitle;

  /// Messaggio toast mostrato al termine del contratto
  ///
  /// In it, this message translates to:
  /// **'Contratto terminato e archiviato'**
  String get expenseDetailTerminatedToast;

  /// Titolo dell'app bar nella schermata di dettaglio spesa
  ///
  /// In it, this message translates to:
  /// **'Dettaglio spesa'**
  String get expenseDetailTitle;

  /// Etichetta per l'ammontare complessivo dell'impegno contrattuale rateale
  ///
  /// In it, this message translates to:
  /// **'Totale impegno contrattuale'**
  String get expenseDetailTotalContractAmountLabel;

  /// Pulsante per registrare l'ultima bolletta ricevuta per una spesa a importo variabile
  ///
  /// In it, this message translates to:
  /// **'Aggiorna ultima bolletta'**
  String get expenseDetailUpdateBillAction;

  /// Etichetta per l'intervallo temporale tra data inizio e data fine della spesa
  ///
  /// In it, this message translates to:
  /// **'Periodo di validità contrattuale'**
  String get expenseDetailValidityPeriodLabel;

  /// Spiegazione della differenza tra stima di budget e bolletta effettiva nella scheda di dettaglio
  ///
  /// In it, this message translates to:
  /// **'La disponibilità Al Netto adotta la stima media, mentre il flusso di cassa contabilizza la bolletta effettiva.'**
  String get expenseDetailVariableBillSubtitle;

  /// Titolo della sezione dedicata alla gestione delle bollette a importo flottante
  ///
  /// In it, this message translates to:
  /// **'Spesa a importo variabile'**
  String get expenseDetailVariableBillTitle;

  /// Etichetta per l'importo e la data dell'ultima bolletta registrata
  ///
  /// In it, this message translates to:
  /// **'Ultima bolletta registrata'**
  String get expenseDetailVariableLastBillLabel;

  /// Testo mostrato quando non è ancora stata registrata alcuna bolletta recente per la spesa variabile
  ///
  /// In it, this message translates to:
  /// **'Nessuna bolletta registrata per questo periodo'**
  String get expenseDetailVariableNoBillLabel;

  /// Pulsante per creare al volo un nuovo tag o categoria secondaria nel form spesa
  ///
  /// In it, this message translates to:
  /// **'Nuovo tag'**
  String get expenseFormAddSecondaryTagAction;

  /// Etichetta del campo importo quando la spesa o utenza è contrassegnata come variabile
  ///
  /// In it, this message translates to:
  /// **'Stima media di riferimento'**
  String get expenseFormAmountEstimateLabel;

  /// Testo di esempio nel campo di input importo della spesa
  ///
  /// In it, this message translates to:
  /// **'0,00 €'**
  String get expenseFormAmountHint;

  /// Messaggio di errore quando l'importo inserito non è valido o è zero
  ///
  /// In it, this message translates to:
  /// **'Inserisci un importo valido maggiore di zero'**
  String get expenseFormAmountInvalid;

  /// Etichetta del campo di input dell'importo per singolo addebito
  ///
  /// In it, this message translates to:
  /// **'Importo per addebito'**
  String get expenseFormAmountLabel;

  /// Messaggio di errore quando l'importo inserito supera la soglia massima consentita
  ///
  /// In it, this message translates to:
  /// **'L\'importo massimo consentito è 999.999,99 €'**
  String get expenseFormAmountTooHigh;

  /// Testo esplicativo per spese ad andamento continuativo senza scadenza finale
  ///
  /// In it, this message translates to:
  /// **'Nessun termine finale. L\'importo verrà conteggiato mensilmente nelle spese fisse fino a eventuale disattivazione manuale.'**
  String get expenseFormContinuousInfoBanner;

  /// Etichetta per il costo annuale stimato di una spesa continuativa
  ///
  /// In it, this message translates to:
  /// **'Costo stimato annuo'**
  String get expenseFormContinuousYearlyCostLabel;

  /// Messaggio di conferma visualizzato via SnackBar dopo aver creato una spesa
  ///
  /// In it, this message translates to:
  /// **'Spesa creata con successo'**
  String get expenseFormCreatedToast;

  /// Accessibility label for a day-of-month button in the expense recurrence strip
  ///
  /// In it, this message translates to:
  /// **'Giorno {day} del mese'**
  String expenseFormDebitDayA11yLabel(int day);

  /// Etichetta per la selezione rapida del giorno del mese di addebito
  ///
  /// In it, this message translates to:
  /// **'Giorno di addebito'**
  String get expenseFormDebitDayLabel;

  /// Etichetta per la selezione rapida del mese per ricorrenze annuali
  ///
  /// In it, this message translates to:
  /// **'Mese di addebito'**
  String get expenseFormDebitMonthLabel;

  /// Etichetta per la selezione rapida del giorno settimanale
  ///
  /// In it, this message translates to:
  /// **'Giorno della settimana'**
  String get expenseFormDebitWeekdayLabel;

  /// Pulsante di conferma nel dialogo per impostare il numero esatto di rate
  ///
  /// In it, this message translates to:
  /// **'Conferma'**
  String get expenseFormDirectInstallmentsDialogAction;

  /// Titolo del dialogo per impostare manualmente il numero esatto di rate
  ///
  /// In it, this message translates to:
  /// **'Imposta numero di rate'**
  String get expenseFormDirectInstallmentsDialogTitle;

  /// Cancel button label in the unsaved changes confirmation dialog on the expense form screen
  ///
  /// In it, this message translates to:
  /// **'Continua a modificare'**
  String get expenseFormDiscardCancel;

  /// Confirm button label to discard unsaved changes on the expense form screen
  ///
  /// In it, this message translates to:
  /// **'Esci senza salvare'**
  String get expenseFormDiscardConfirm;

  /// Body message of the unsaved changes confirmation dialog on the expense form screen
  ///
  /// In it, this message translates to:
  /// **'Hai apportato modifiche non salvate. Vuoi uscire senza salvare?'**
  String get expenseFormDiscardMessage;

  /// Title of the unsaved changes confirmation dialog on the expense form screen
  ///
  /// In it, this message translates to:
  /// **'Modifiche non salvate'**
  String get expenseFormDiscardTitle;

  /// Etichetta della modalità spesa continuativa senza scadenza
  ///
  /// In it, this message translates to:
  /// **'Spesa continuativa'**
  String get expenseFormDurationContinuous;

  /// Sottotitolo descrittivo per la modalità di spesa continuativa
  ///
  /// In it, this message translates to:
  /// **'Senza scadenza, attiva fino a disattivazione'**
  String get expenseFormDurationContinuousHint;

  /// Etichetta della modalità a rate con termine prefissato
  ///
  /// In it, this message translates to:
  /// **'Durata determinata'**
  String get expenseFormDurationTerminated;

  /// Sottotitolo descrittivo per la spesa a rate con data finale stimata
  ///
  /// In it, this message translates to:
  /// **'Rate con scadenza pianificata'**
  String get expenseFormDurationTerminatedHint;

  /// Intestazione dello switch di scelta tra spesa continuativa e durata determinata
  ///
  /// In it, this message translates to:
  /// **'Tipologia di durata'**
  String get expenseFormDurationTypeLabel;

  /// Titolo dell'app bar nella schermata di modifica spesa esistente
  ///
  /// In it, this message translates to:
  /// **'Modifica spesa'**
  String get expenseFormEditTitle;

  /// Pulsante per rimuovere la data di fine rendendo la spesa a tempo indeterminato
  ///
  /// In it, this message translates to:
  /// **'Rimuovi scadenza'**
  String get expenseFormEndDateClear;

  /// Messaggio di errore quando la data di fine precede la data di inizio
  ///
  /// In it, this message translates to:
  /// **'La data di fine non può precedere la data di inizio'**
  String get expenseFormEndDateInvalid;

  /// Etichetta del selettore per la data di termine del contratto
  ///
  /// In it, this message translates to:
  /// **'Data fine o ultima rata (opzionale)'**
  String get expenseFormEndDateLabel;

  /// Etichetta per la data stimata di conclusione delle rate
  ///
  /// In it, this message translates to:
  /// **'Estinzione stimata'**
  String get expenseFormEstimatedEndDateLabel;

  /// Tooltip and accessibility label for the expense icon badge button when unlocked for PRO users
  ///
  /// In it, this message translates to:
  /// **'Cambia icona spesa'**
  String get expenseFormIconPickerTooltip;

  /// Tooltip and accessibility label for the expense icon badge button when locked behind AlNetto PRO
  ///
  /// In it, this message translates to:
  /// **'Personalizza icona spesa con AlNetto PRO'**
  String get expenseFormIconProTooltip;

  /// Etichetta per il conteggio complessivo di rate da corrispondere
  ///
  /// In it, this message translates to:
  /// **'Numero complessivo di rate'**
  String get expenseFormInstallmentsCountLabel;

  /// Numero di rate in formato plurale ICU
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 rata} other{{count} rate}}'**
  String expenseFormInstallmentsCountPlural(int count);

  /// Etichetta dell'opzione mesi nel segmented button delle rate
  ///
  /// In it, this message translates to:
  /// **'Mesi'**
  String get expenseFormInstallmentsUnitMonths;

  /// Etichetta dell'opzione anni nel segmented button delle rate
  ///
  /// In it, this message translates to:
  /// **'Anni'**
  String get expenseFormInstallmentsUnitYears;

  /// Etichetta per i chip di selezione dell'intervallo in mesi per spese ricorrenti
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 mese} other{{count} mesi}}'**
  String expenseFormIntervalMonthsPlural(int count);

  /// Titolo dell'app bar nella schermata di creazione nuova spesa
  ///
  /// In it, this message translates to:
  /// **'Nuova spesa'**
  String get expenseFormNewTitle;

  /// Messaggio di errore quando nessuna categoria principale è selezionata
  ///
  /// In it, this message translates to:
  /// **'Seleziona una categoria principale'**
  String get expenseFormNoCategorySelected;

  /// Messaggio informativo visualizzato nel form spesa quando non ci sono ancora categorie secondarie personalizzate
  ///
  /// In it, this message translates to:
  /// **'Nessun tag secondario creato. Aggiungine uno per organizzare meglio le tue spese.'**
  String get expenseFormNoSecondaryTagsHint;

  /// Placeholder generico per il campo note opzionali della spesa
  ///
  /// In it, this message translates to:
  /// **'Aggiungi un promemoria o un dettaglio utile...'**
  String get expenseFormNotesHint;

  /// Etichetta per il campo di testo libero delle note opzionali
  ///
  /// In it, this message translates to:
  /// **'Note (opzionale)'**
  String get expenseFormNotesLabel;

  /// Titolo del riquadro contenente l'anteprima dell'equivalente mensile e rate
  ///
  /// In it, this message translates to:
  /// **'Riepilogo calcolato in tempo reale'**
  String get expenseFormPreviewSectionTitle;

  /// Intestazione della sezione di selezione categoria principale
  ///
  /// In it, this message translates to:
  /// **'Categoria principale (obbligatoria)'**
  String get expenseFormPrimaryCategorySectionTitle;

  /// Etichetta per la riga dei chip con importi preselezionati
  ///
  /// In it, this message translates to:
  /// **'Scelte rapide'**
  String get expenseFormQuickAmountPresetsLabel;

  /// Etichetta per il campo del giorno del mese dell'addebito
  ///
  /// In it, this message translates to:
  /// **'Giorno del mese'**
  String get expenseFormRecurrenceDayOfMonth;

  /// Etichetta per il campo del giorno della settimana dell'addebito
  ///
  /// In it, this message translates to:
  /// **'Giorno della settimana'**
  String get expenseFormRecurrenceDayOfWeek;

  /// Opzione cadenza per spese periodiche con intervallo di mesi
  ///
  /// In it, this message translates to:
  /// **'Ogni N mesi'**
  String get expenseFormRecurrenceEveryNMonths;

  /// Etichetta per il numero di mesi di intervallo (es. ogni 2 mesi, ogni 3 mesi)
  ///
  /// In it, this message translates to:
  /// **'Intervallo (mesi)'**
  String get expenseFormRecurrenceIntervalMonths;

  /// Etichetta per il mese di addebito per ricorrenze annuali
  ///
  /// In it, this message translates to:
  /// **'Mese dell\'anno'**
  String get expenseFormRecurrenceMonthOfYear;

  /// Opzione cadenza per spese con addebito mensile
  ///
  /// In it, this message translates to:
  /// **'Mensile'**
  String get expenseFormRecurrenceMonthly;

  /// Intestazione della sezione per selezionare la periodicità dell'addebito
  ///
  /// In it, this message translates to:
  /// **'Cadenza ricorrenza'**
  String get expenseFormRecurrenceSectionTitle;

  /// Opzione cadenza per spese con addebito settimanale
  ///
  /// In it, this message translates to:
  /// **'Settimanale'**
  String get expenseFormRecurrenceWeekly;

  /// Opzione cadenza per spese con addebito annuale
  ///
  /// In it, this message translates to:
  /// **'Annuale'**
  String get expenseFormRecurrenceYearly;

  /// Nota informativa nel form spesa quando le notifiche sono disabilitate globalmente
  ///
  /// In it, this message translates to:
  /// **'I promemoria sono disattivati nelle Impostazioni'**
  String get expenseFormReminderGloballyDisabled;

  /// Etichetta dello switch per attivare o disattivare il promemoria nel form spesa
  ///
  /// In it, this message translates to:
  /// **'Promemoria scadenza'**
  String get expenseFormReminderLabel;

  /// Sottotitolo dello switch per il promemoria nel form spesa
  ///
  /// In it, this message translates to:
  /// **'Avvisami prima del rinnovo o dell\'addebito'**
  String get expenseFormReminderSubtitle;

  /// Pulsante per salvare i dati inseriti nel form spesa
  ///
  /// In it, this message translates to:
  /// **'Salva spesa'**
  String get expenseFormSaveAction;

  /// Error banner message shown in the expense form when saving fails due to an unexpected error.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare la spesa. Controlla i dati inseriti e riprova.'**
  String get expenseFormSaveError;

  /// Intestazione della sezione per selezionare tag e categorie secondarie
  ///
  /// In it, this message translates to:
  /// **'Tag e categorie secondarie (opzionali)'**
  String get expenseFormSecondaryCategoriesSectionTitle;

  /// Etichetta sopra i chip di categorizzazione intelligente suggeriti per il titolo inserito
  ///
  /// In it, this message translates to:
  /// **'Suggerimenti smart'**
  String get expenseFormSmartSuggestionsLabel;

  /// Etichetta del selettore della data di inizio del contratto o spesa
  ///
  /// In it, this message translates to:
  /// **'Data primo addebito'**
  String get expenseFormStartDateLabel;

  /// Placeholder per il campo di testo del titolo della spesa
  ///
  /// In it, this message translates to:
  /// **'Es. Affitto, Netflix, Enel, Mutuo...'**
  String get expenseFormTitleHint;

  /// Etichetta del campo del titolo della spesa
  ///
  /// In it, this message translates to:
  /// **'Titolo della spesa'**
  String get expenseFormTitleLabel;

  /// Messaggio di errore quando il titolo della spesa è vuoto
  ///
  /// In it, this message translates to:
  /// **'Il titolo della spesa è obbligatorio'**
  String get expenseFormTitleRequired;

  /// Etichetta per l'importo totale sommato di tutte le rate previste
  ///
  /// In it, this message translates to:
  /// **'Totale finanziamento'**
  String get expenseFormTotalFinancingLabel;

  /// Messaggio di conferma visualizzato via SnackBar dopo aver modificato una spesa
  ///
  /// In it, this message translates to:
  /// **'Spesa aggiornata con successo'**
  String get expenseFormUpdatedToast;

  /// TalkBack accessibility announcement spoken when form submission fails on the amount field
  ///
  /// In it, this message translates to:
  /// **'Inserisci un importo valido per continuare'**
  String get expenseFormValidationAmountAnnouncement;

  /// TalkBack accessibility announcement spoken when form submission fails on the title field
  ///
  /// In it, this message translates to:
  /// **'Inserisci il nome della spesa per continuare'**
  String get expenseFormValidationTitleAnnouncement;

  /// Testo informativo sotto l'opzione spesa o utenza variabile nel form di inserimento
  ///
  /// In it, this message translates to:
  /// **'L\'importo inserito è la stima media mensile. Potrai aggiornare le bollette effettive per tracciare il cashflow reale.'**
  String get expenseFormVariableAmountHint;

  /// Etichetta dell'opzione switch per indicare se una spesa o bolletta ha importi variabili
  ///
  /// In it, this message translates to:
  /// **'Spesa o utenza a importo variabile'**
  String get expenseFormVariableAmountLabel;

  /// Numero di anni in formato plurale ICU
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 anno} other{{count} anni}}'**
  String expenseFormYearsPlural(int count);

  /// Option label in ExpenseIconPickerSheet to automatically detect the icon from the expense title
  ///
  /// In it, this message translates to:
  /// **'Automatica'**
  String get expenseIconPickerAutoOption;

  /// Subtitle explaining the automatic icon detection option in ExpenseIconPickerSheet
  ///
  /// In it, this message translates to:
  /// **'Rileva automaticamente dal nome della spesa'**
  String get expenseIconPickerAutoSubtitle;

  /// Option label in ExpenseIconPickerSheet to disable auto-detection and fall back to the primary category icon
  ///
  /// In it, this message translates to:
  /// **'Usa icona categoria'**
  String get expenseIconPickerNoneOption;

  /// Subtitle explaining the category icon fallback option in ExpenseIconPickerSheet
  ///
  /// In it, this message translates to:
  /// **'Mostra sempre l\'icona della categoria primaria'**
  String get expenseIconPickerNoneSubtitle;

  /// Hint text for the search input field in ExpenseIconPickerSheet
  ///
  /// In it, this message translates to:
  /// **'Cerca brand o icona...'**
  String get expenseIconPickerSearchHint;

  /// Title of the ExpenseIconPickerSheet modal bottom sheet
  ///
  /// In it, this message translates to:
  /// **'Icona della spesa'**
  String get expenseIconPickerTitle;

  /// Quick action item to navigate to the expense detail screen
  ///
  /// In it, this message translates to:
  /// **'Vedi dettagli'**
  String get expenseQuickActionsDetails;

  /// Quick action item to open the expense edit form
  ///
  /// In it, this message translates to:
  /// **'Modifica spesa'**
  String get expenseQuickActionsEdit;

  /// Accessibility semantics hint for long-pressing an expense tile to open quick actions
  ///
  /// In it, this message translates to:
  /// **'Tieni premuto per azioni rapide'**
  String get expenseQuickActionsLongPressHint;

  /// Quick action item to temporarily pause a recurring expense
  ///
  /// In it, this message translates to:
  /// **'Metti in pausa'**
  String get expenseQuickActionsPause;

  /// Quick action item to resume a paused recurring expense
  ///
  /// In it, this message translates to:
  /// **'Riprendi spesa'**
  String get expenseQuickActionsResume;

  /// Semantic title for the expense quick actions modal bottom sheet
  ///
  /// In it, this message translates to:
  /// **'Azioni rapide'**
  String get expenseQuickActionsTitle;

  /// Quick action item to record or update the latest actual bill for a variable expense
  ///
  /// In it, this message translates to:
  /// **'Aggiorna ultima bolletta'**
  String get expenseQuickActionsUpdateBill;

  /// Badge mostrato nei tile per contratti terminati o scaduti
  ///
  /// In it, this message translates to:
  /// **'Terminato'**
  String get expenseTileEndedBadge;

  /// Badge informativo nella card spesa che mostra l'importo dell'ultima bolletta registrata
  ///
  /// In it, this message translates to:
  /// **'Ultima: {amount}'**
  String expenseTileLastBilledBadge(String amount);

  /// Etichetta per spese temporaneamente sospese usata nei tile e negli screen reader
  ///
  /// In it, this message translates to:
  /// **'In pausa'**
  String get expenseTilePausedBadge;

  /// Badge informativo che evidenzia una spesa o utenza a importo variabile nella lista spese
  ///
  /// In it, this message translates to:
  /// **'Variabile'**
  String get expenseTileVariableBadge;

  /// Badge conteggio spese filtrate con supporto plurale ICU
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =0{Nessuna spesa} =1{1 spesa} other{{count} spese}}'**
  String expensesCountBadge(int count);

  /// Pulsante d'azione nello stato vuoto per creare la prima spesa
  ///
  /// In it, this message translates to:
  /// **'Aggiungi spesa'**
  String get expensesEmptyAction;

  /// Sottotitolo dello stato vuoto quando non vi sono spese nell'archivio
  ///
  /// In it, this message translates to:
  /// **'Aggiungi la tua prima spesa ricorrente per iniziare a monitorare le uscite fisse.'**
  String get expensesEmptySubtitle;

  /// Titolo dello stato vuoto quando non vi sono spese nell'archivio
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa registrata'**
  String get expensesEmptyTitle;

  /// Titolo errore visualizzato in caso di fallimento nel caricamento dell'elenco spese
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare le spese'**
  String get expensesErrorTitle;

  /// Filtro chip per mostrare le spese attualmente attive o pianificate
  ///
  /// In it, this message translates to:
  /// **'Attive'**
  String get expensesFilterActive;

  /// Etichetta che precede i chip dei filtri attualmente attivi sotto la barra di ricerca
  ///
  /// In it, this message translates to:
  /// **'Filtri attivi:'**
  String get expensesFilterActiveLabel;

  /// Filtro chip per mostrare tutte le spese senza distinzione di stato
  ///
  /// In it, this message translates to:
  /// **'Tutte'**
  String get expensesFilterAll;

  /// Chip per selezionare tutte le categorie senza filtro per categoria
  ///
  /// In it, this message translates to:
  /// **'Tutte le categorie'**
  String get expensesFilterAllCategories;

  /// Pulsante per applicare e chiudere il pannello dei filtri
  ///
  /// In it, this message translates to:
  /// **'Applica filtri'**
  String get expensesFilterApplyAction;

  /// Tooltip del pulsante per aprire il pannello modale dei filtri nella barra di ricerca
  ///
  /// In it, this message translates to:
  /// **'Filtra spese'**
  String get expensesFilterButtonTooltip;

  /// Filtro chip per mostrare le spese contrattualmente concluse
  ///
  /// In it, this message translates to:
  /// **'Terminate'**
  String get expensesFilterEnded;

  /// Messaggio quando non ci sono tag secondari personalizzati creati
  ///
  /// In it, this message translates to:
  /// **'Nessun tag secondario creato'**
  String get expensesFilterNoSecondaryTags;

  /// Filtro chip per mostrare le spese temporaneamente sospese
  ///
  /// In it, this message translates to:
  /// **'In pausa'**
  String get expensesFilterPaused;

  /// Titolo della sezione delle categorie principali di sistema nel pannello filtri
  ///
  /// In it, this message translates to:
  /// **'Categorie Principali'**
  String get expensesFilterPrimarySectionTitle;

  /// Pulsante per azzerare i filtri di ricerca e categoria impostati
  ///
  /// In it, this message translates to:
  /// **'Reimposta'**
  String get expensesFilterReset;

  /// Titolo della sezione dei tag secondari nel pannello filtri
  ///
  /// In it, this message translates to:
  /// **'Tag secondari'**
  String get expensesFilterSecondarySectionTitle;

  /// Titolo del foglio modale per impostare i filtri sulle spese
  ///
  /// In it, this message translates to:
  /// **'Filtri'**
  String get expensesFilterSheetTitle;

  /// Prefisso per il chip dello stato del ciclo di vita
  ///
  /// In it, this message translates to:
  /// **'Stato: {status}'**
  String expensesFilterStatusPrefix(String status);

  /// Titolo della sezione dello stato del ciclo di vita nel pannello filtri
  ///
  /// In it, this message translates to:
  /// **'Stato'**
  String get expensesFilterStatusSectionTitle;

  /// Label for the monthly equivalent total when filtering expenses by ended status
  ///
  /// In it, this message translates to:
  /// **'Totale mensile concluso'**
  String get expensesHeaderEndedMonthlyTotal;

  /// Label for the active accrual monthly equivalent total in the expenses summary header
  ///
  /// In it, this message translates to:
  /// **'Totale mensile attivo'**
  String get expensesHeaderMonthlyTotal;

  /// Label for the monthly equivalent total when filtering expenses by paused status
  ///
  /// In it, this message translates to:
  /// **'Totale mensile in pausa'**
  String get expensesHeaderPausedMonthlyTotal;

  /// Stato avanzamento rate per spese a piano di ammortamento
  ///
  /// In it, this message translates to:
  /// **'Rata {current} di {total}'**
  String expensesInstallmentProgress(int current, int total);

  /// Etichetta del pulsante d'azione flottante (FAB) per creare una nuova spesa
  ///
  /// In it, this message translates to:
  /// **'Nuova spesa'**
  String get expensesNewAction;

  /// Sottotitolo dello stato vuoto quando nessun elemento corrisponde ai filtri
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa corrisponde ai filtri o alla ricerca impostata.'**
  String get expensesNoResultsSubtitle;

  /// Titolo dello stato vuoto quando nessun elemento corrisponde ai filtri
  ///
  /// In it, this message translates to:
  /// **'Nessun risultato trovato'**
  String get expensesNoResultsTitle;

  /// Tooltip for the button that clears the expenses search text field
  ///
  /// In it, this message translates to:
  /// **'Cancella ricerca'**
  String get expensesSearchClearTooltip;

  /// Placeholder del campo di ricerca nella schermata archivio spese
  ///
  /// In it, this message translates to:
  /// **'Cerca per titolo o note...'**
  String get expensesSearchPlaceholder;

  /// Sort order option ordering expenses from lowest to highest monthly equivalent amount
  ///
  /// In it, this message translates to:
  /// **'Importo crescente'**
  String get expensesSortAmountAsc;

  /// Sort order option ordering expenses from highest to lowest monthly equivalent amount
  ///
  /// In it, this message translates to:
  /// **'Importo decrescente'**
  String get expensesSortAmountDesc;

  /// Sort order option ordering expenses by upcoming due date
  ///
  /// In it, this message translates to:
  /// **'Prossima scadenza'**
  String get expensesSortNextDueDate;

  /// Prefix for the active sort order chip below the expenses search bar
  ///
  /// In it, this message translates to:
  /// **'Ordine: {order}'**
  String expensesSortPrefix(String order);

  /// Header of the sort order section in the expense filter bottom sheet
  ///
  /// In it, this message translates to:
  /// **'Ordinamento'**
  String get expensesSortSectionTitle;

  /// Sort order option ordering expenses alphabetically by title
  ///
  /// In it, this message translates to:
  /// **'Nome (A-Z)'**
  String get expensesSortTitleAsc;

  /// Messaggio di errore mostrato quando si tenta di disattivare una categoria con spese attive
  ///
  /// In it, this message translates to:
  /// **'Impossibile disattivare la categoria: sono presenti spese attive collegate.'**
  String get failureCategoryCannotBeHidden;

  /// Messaggio di errore mostrato quando si tenta di disattivare una categoria con spese attive con conteggio
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Impossibile disattivare la categoria: è presente 1 spesa attiva collegata.} other{Impossibile disattivare la categoria: sono presenti {count} spese attive collegate.}}'**
  String failureCategoryCannotBeHiddenWithCount(int count);

  /// Messaggio di errore mostrato quando si tenta di eliminare una categoria ancora in uso
  ///
  /// In it, this message translates to:
  /// **'Impossibile eliminare la categoria: è associata a una o più spese.'**
  String get failureCategoryInUse;

  /// Messaggio di errore mostrato quando si tenta di eliminare una categoria ancora in uso con conteggio delle spese
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Impossibile eliminare la categoria: è associata a 1 spesa.} other{Impossibile eliminare la categoria: è associata a {count} spese.}}'**
  String failureCategoryInUseWithCount(int count);

  /// Messaggio di errore mostrato quando si tenta di salvare una categoria con un nome già esistente
  ///
  /// In it, this message translates to:
  /// **'Esiste già una categoria chiamata \"{name}\".'**
  String failureCategoryNameAlreadyExists(String name);

  /// Messaggio di errore quando due importi monetari hanno valute differenti
  ///
  /// In it, this message translates to:
  /// **'Incompatibilità di valuta: attesa {expectedCode}, ma ricevuta {actualCode}.'**
  String failureCurrencyMismatch(String expectedCode, String actualCode);

  /// Messaggio di errore quando un campo obbligatorio non è stato compilato
  ///
  /// In it, this message translates to:
  /// **'Il campo \"{fieldName}\" non può essere vuoto.'**
  String failureEmptyField(String fieldName);

  /// Messaggio di errore quando un'entità richiesta non esiste nel database
  ///
  /// In it, this message translates to:
  /// **'{entityType} con ID \"{id}\" non trovato.'**
  String failureEntityNotFound(String entityType, String id);

  /// Messaggio di errore quando l'intervallo temporale specificato non è valido
  ///
  /// In it, this message translates to:
  /// **'La data di fine non può essere precedente alla data di inizio.'**
  String get failureInvalidDateRange;

  /// Messaggio di errore quando il giorno del mese specificato per una ricorrenza non è valido
  ///
  /// In it, this message translates to:
  /// **'Giorno del mese non valido: {day}. Deve essere compreso tra 1 e 31.'**
  String failureInvalidDayOfMonth(int day);

  /// Messaggio di errore quando l'intervallo di una spesa plurimensile è inferiore a 2
  ///
  /// In it, this message translates to:
  /// **'Intervallo di ricorrenza non valido: ogni {interval} mesi. L\'intervallo deve essere di almeno 2 mesi.'**
  String failureInvalidInterval(int interval);

  /// Messaggio di errore quando il mese specificato per una ricorrenza annuale non è valido
  ///
  /// In it, this message translates to:
  /// **'Mese non valido: {month}. Deve essere compreso tra 1 e 12.'**
  String failureInvalidMonth(int month);

  /// Messaggio di errore quando il giorno della settimana specificato per una ricorrenza settimanale non è valido
  ///
  /// In it, this message translates to:
  /// **'Giorno della settimana non valido: {weekday}. Deve essere compreso tra 1 e 7.'**
  String failureInvalidWeekday(int weekday);

  /// Messaggio di errore quando viene inserito un importo monetario negativo
  ///
  /// In it, this message translates to:
  /// **'L\'importo non può essere negativo.'**
  String get failureNegativeAmount;

  /// Messaggio di errore quando si verifica un problema di I/O o database locale
  ///
  /// In it, this message translates to:
  /// **'Errore di persistenza durante l\'operazione \"{operation}\": {reason}.'**
  String failureStorage(String operation, String reason);

  /// Messaggio di errore quando si tenta di modificare o eliminare una categoria di sistema immutabile
  ///
  /// In it, this message translates to:
  /// **'Le categorie principali di sistema non possono essere modificate o eliminate.'**
  String get failureSystemCategoryImmutable;

  /// Messaggio di errore generico per fallimenti non categorizzati
  ///
  /// In it, this message translates to:
  /// **'Si è verificato un errore imprevisto: {message}.'**
  String failureUnexpected(String message);

  /// Etichetta del pulsante nella home screen per aprire la schermata di showcase del design system
  ///
  /// In it, this message translates to:
  /// **'Esplora Design System'**
  String get homeOpenShowcaseButton;

  /// Tooltip del pulsante rapido per aggiungere una nuova spesa dal widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Aggiungi spesa'**
  String get homeWidgetAddExpenseTooltip;

  /// Etichetta del budget mensile visualizzata nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Entrata mensile'**
  String get homeWidgetBudgetLabel;

  /// Messaggio visualizzato nel widget della schermata Home quando non è ancora stato configurato un budget
  ///
  /// In it, this message translates to:
  /// **'Nessuna entrata impostata'**
  String get homeWidgetEmptyBudget;

  /// Messaggio visualizzato nel widget della schermata Home quando non sono presenti spese ricorrenti
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa attiva'**
  String get homeWidgetEmptyExpenses;

  /// Etichetta delle spese mensili complessive visualizzata nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Spese mensili'**
  String get homeWidgetExpensesLabel;

  /// Prefisso compatto per il totale spese visualizzato nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Spese'**
  String get homeWidgetExpensesPrefix;

  /// Etichetta della modalità di visualizzazione Spalmato nel widget 4x2 della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Spalmato'**
  String get homeWidgetModeAccrualLabel;

  /// Etichetta breve della modalità di visualizzazione Spalmato nel widget 2x2 della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Spalmato'**
  String get homeWidgetModeAccrualShort;

  /// Etichetta della modalità di visualizzazione Cassa mese nel widget 4x2 della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Cassa mese'**
  String get homeWidgetModeCashFlowLabel;

  /// Etichetta breve della modalità di visualizzazione Cassa mese nel widget 2x2 della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Cassa'**
  String get homeWidgetModeCashFlowShort;

  /// Etichetta della sezione con la prossima spesa in arrivo nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Prossima scadenza'**
  String get homeWidgetNextDueLabel;

  /// Messaggio mostrato nel widget della schermata Home quando non ci sono spese imminenti
  ///
  /// In it, this message translates to:
  /// **'Nessuna spesa imminente'**
  String get homeWidgetNoUpcomingExpense;

  /// Etichetta principale del saldo residuo disponibile visualizzata nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Al Netto'**
  String get homeWidgetRemainingLabel;

  /// Etichetta di stato quando le spese superano la soglia di guardia del budget nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Vicino al limite'**
  String get homeWidgetStatusNearLimit;

  /// Etichetta di stato quando il budget non è impostato nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Nessuna entrata'**
  String get homeWidgetStatusNoBudget;

  /// Etichetta di stato quando le spese eccedono il budget mensile nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'In disavanzo'**
  String get homeWidgetStatusOverBudget;

  /// Etichetta di stato quando le spese rientrano nel budget nel widget della schermata Home
  ///
  /// In it, this message translates to:
  /// **'Nel limite'**
  String get homeWidgetStatusUnderBudget;

  /// Testo segnaposto per il campo importo dell'override mensile
  ///
  /// In it, this message translates to:
  /// **'0,00 €'**
  String get incomeOverrideAmountHint;

  /// Etichetta del campo importo per l'override dell'entrata del mese
  ///
  /// In it, this message translates to:
  /// **'Importo entrata mese'**
  String get incomeOverrideAmountLabel;

  /// Informazione sullo stipendio base configurato mostrata nel bottom sheet
  ///
  /// In it, this message translates to:
  /// **'Stipendio base: {amount}'**
  String incomeOverrideBaseInfo(String amount);

  /// Avviso mostrato nel bottom sheet quando non è configurato uno stipendio base
  ///
  /// In it, this message translates to:
  /// **'Nessuno stipendio base configurato nelle impostazioni'**
  String get incomeOverrideNoBaseInfo;

  /// Testo segnaposto per le note dell'override entrata
  ///
  /// In it, this message translates to:
  /// **'es. Tredicesima, premio di produzione'**
  String get incomeOverrideNotesHint;

  /// Etichetta per il campo note facoltative dell'override entrata
  ///
  /// In it, this message translates to:
  /// **'Note (facoltative)'**
  String get incomeOverrideNotesLabel;

  /// Azione per rimuovere l'override del mese corrente e tornare allo stipendio base
  ///
  /// In it, this message translates to:
  /// **'Ripristina stipendio base'**
  String get incomeOverrideResetAction;

  /// Pulsante di conferma per salvare l'override dell'entrata mensile
  ///
  /// In it, this message translates to:
  /// **'Salva per questo mese'**
  String get incomeOverrideSaveAction;

  /// Sottotitolo descrittivo del bottom sheet di override entrata mensile
  ///
  /// In it, this message translates to:
  /// **'Imposta un\'entrata eccezionale per questo mese (es. 13esima, premio, straordinari).'**
  String get incomeOverrideSheetSubtitle;

  /// Titolo del bottom sheet per sovrascrivere l'entrata del mese specificato
  ///
  /// In it, this message translates to:
  /// **'Entrata di {month}'**
  String incomeOverrideSheetTitle(String month);

  /// Menu item label for opening the AlNetto account and data deletion page
  ///
  /// In it, this message translates to:
  /// **'Eliminazione dati e account'**
  String get legalDataDeletion;

  /// Snackbar error shown when an external legal URL cannot be opened on the device
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire il link. Verifica la connessione o il browser predefinito.'**
  String get legalOpenLinkError;

  /// Menu item label for opening the AlNetto Privacy Policy page
  ///
  /// In it, this message translates to:
  /// **'Informativa Privacy'**
  String get legalPrivacyPolicy;

  /// Menu item label for opening the AlNetto Terms of Service page
  ///
  /// In it, this message translates to:
  /// **'Termini di Servizio'**
  String get legalTermsOfService;

  /// Etichetta della destinazione Analisi nella barra di navigazione
  ///
  /// In it, this message translates to:
  /// **'Analisi'**
  String get navAnalytics;

  /// Etichetta della destinazione Dashboard nella barra di navigazione
  ///
  /// In it, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// Etichetta della destinazione Spese nella barra di navigazione
  ///
  /// In it, this message translates to:
  /// **'Spese'**
  String get navExpenses;

  /// Etichetta della destinazione Impostazioni nella barra di navigazione
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get navSettings;

  /// Etichetta del pulsante per tornare alla Dashboard dalla schermata 404
  ///
  /// In it, this message translates to:
  /// **'Torna alla Dashboard'**
  String get notFoundActionButton;

  /// Descrizione esplicativa dell'errore 404 pagina non trovata
  ///
  /// In it, this message translates to:
  /// **'La schermata richiesta non esiste o è stata spostata.'**
  String get notFoundDescription;

  /// Titolo visualizzato nella schermata 404 pagina non trovata
  ///
  /// In it, this message translates to:
  /// **'Pagina non trovata'**
  String get notFoundTitle;

  /// Sottotitolo della checkbox per le statistiche di utilizzo anonime nella modale di consenso GDPR
  ///
  /// In it, this message translates to:
  /// **'Misura quali funzioni sono più utili, senza importi, titoli spesa o ID pubblicitari. Attiva automaticamente anche la diagnostica crash.'**
  String get privacyConsentAnalyticsSubtitle;

  /// Titolo della checkbox per le statistiche di utilizzo anonime nella modale di consenso GDPR e nelle impostazioni privacy
  ///
  /// In it, this message translates to:
  /// **'Statistiche di utilizzo anonime'**
  String get privacyConsentAnalyticsTitle;

  /// Etichetta del pulsante primario per salvare le scelte di consenso nella modale privacy
  ///
  /// In it, this message translates to:
  /// **'Salva preferenze'**
  String get privacyConsentConfirmAction;

  /// Sottotitolo della checkbox per la diagnostica crash nella modale di consenso GDPR
  ///
  /// In it, this message translates to:
  /// **'Invia report tecnici anonimi in caso di errori imprevisti per correggere i bug più velocemente.'**
  String get privacyConsentCrashlyticsSubtitle;

  /// Titolo della checkbox per la diagnostica crash nella modale di consenso GDPR e nelle impostazioni privacy
  ///
  /// In it, this message translates to:
  /// **'Diagnostica crash'**
  String get privacyConsentCrashlyticsTitle;

  /// Etichetta del pulsante secondario per rifiutare entrambi i tracciamenti nella modale privacy
  ///
  /// In it, this message translates to:
  /// **'Continua senza'**
  String get privacyConsentDeclineAction;

  /// Testo esplicativo nella modale post-onboarding di consenso GDPR per diagnostica e statistiche
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati finanziari restano privati sul dispositivo e non vengono mai usati per pubblicità. Scegli liberamente se aiutarci a migliorare stabilità e funzioni di AlNetto: potrai cambiare idea in qualsiasi momento nelle Impostazioni.'**
  String get privacyConsentModalDescription;

  /// Titolo della modale post-onboarding di consenso GDPR per diagnostica e statistiche
  ///
  /// In it, this message translates to:
  /// **'La tua privacy prima di tutto'**
  String get privacyConsentModalTitle;

  /// Text button label on the GDPR consent screen opening the public Privacy Policy
  ///
  /// In it, this message translates to:
  /// **'Leggi l\'Informativa Privacy'**
  String get privacyConsentReadPolicyAction;

  /// Status pill label in PRO paywall header when user already has active PRO tier
  ///
  /// In it, this message translates to:
  /// **'Piano PRO attivo'**
  String get proPaywallBadgeActive;

  /// Status pill label in PRO paywall header during early-access waitlist phase
  ///
  /// In it, this message translates to:
  /// **'In arrivo • Accesso anticipato'**
  String get proPaywallBadgeComingSoon;

  /// Primary action button label inside PRO gate dialogs opening the AlNetto PRO early-access sheet
  ///
  /// In it, this message translates to:
  /// **'Accesso anticipato PRO'**
  String get proPaywallExploreAction;

  /// Description of the Smart AI Import feature inside the AlNetto PRO paywall sheet
  ///
  /// In it, this message translates to:
  /// **'Carica qualsiasi file CSV o Excel: l\'AI riconosce e converte le spese in pochi secondi.'**
  String get proPaywallFeatureAiImportDescription;

  /// Title of the Smart AI Import feature inside the AlNetto PRO paywall sheet
  ///
  /// In it, this message translates to:
  /// **'Import AI intelligente'**
  String get proPaywallFeatureAiImportTitle;

  /// Description of the AI Tag Suggestions feature inside the AlNetto PRO paywall sheet
  ///
  /// In it, this message translates to:
  /// **'Suggerimenti semantici intelligenti per organizzare automaticamente le tue spese.'**
  String get proPaywallFeatureAiTagsDescription;

  /// Title of the AI Tag Suggestions feature inside the AlNetto PRO paywall sheet
  ///
  /// In it, this message translates to:
  /// **'Suggerimenti tag AI'**
  String get proPaywallFeatureAiTagsTitle;

  /// Description of the Multi-device Cloud Sync feature inside the AlNetto PRO paywall sheet
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione automatica e sicura delle tue spese su tutti i tuoi dispositivi.'**
  String get proPaywallFeatureSyncDescription;

  /// Title of the Multi-device Cloud Sync feature inside the AlNetto PRO paywall sheet
  ///
  /// In it, this message translates to:
  /// **'Cloud Sync multi-dispositivo'**
  String get proPaywallFeatureSyncTitle;

  /// Transparency notice shown below the join CTA for signed-in Google Free users
  ///
  /// In it, this message translates to:
  /// **'Ti avviseremo su {email}. Nessun costo né impegno.'**
  String proPaywallGoogleFreeNotice(String email);

  /// Transparency notice shown below the join CTA for local Guest users
  ///
  /// In it, this message translates to:
  /// **'Richiede l\'accesso con Google per registrare la tua email. Nessun costo né abbonamento attivo.'**
  String get proPaywallGuestNotice;

  /// Primary call-to-action button label to join the AlNetto PRO waitlist
  ///
  /// In it, this message translates to:
  /// **'Avvisami al lancio PRO'**
  String get proPaywallJoinCta;

  /// Inline error banner message when joining the PRO waitlist fails unexpectedly
  ///
  /// In it, this message translates to:
  /// **'Impossibile completare l\'iscrizione in questo momento. Riprova tra poco.'**
  String get proPaywallJoinError;

  /// Loading label shown on the primary CTA while submitting waitlist registration
  ///
  /// In it, this message translates to:
  /// **'Registrazione in corso...'**
  String get proPaywallJoinLoading;

  /// Secondary button label allowing registered users to leave the PRO waitlist
  ///
  /// In it, this message translates to:
  /// **'Annulla iscrizione alla lista d\'attesa'**
  String get proPaywallLeaveAction;

  /// Inline error banner message shown when leaving the PRO waitlist fails
  ///
  /// In it, this message translates to:
  /// **'Impossibile annullare l\'iscrizione al momento. Riprova.'**
  String get proPaywallLeaveError;

  /// Loading label shown while removing the user from the PRO waitlist
  ///
  /// In it, this message translates to:
  /// **'Rimozione in corso...'**
  String get proPaywallLeaveLoading;

  /// Inline error banner message when attempting to join the PRO waitlist while offline
  ///
  /// In it, this message translates to:
  /// **'Connessione Internet necessaria per iscriverti alla lista d\'attesa. Riprova quando sei online.'**
  String get proPaywallOfflineError;

  /// Status banner body shown inside the PRO paywall when the user already holds PRO tier
  ///
  /// In it, this message translates to:
  /// **'Cloud Sync, Import AI e suggerimenti tag AI sono già sbloccati sul tuo account.'**
  String get proPaywallProActiveBody;

  /// Status banner title shown inside the PRO paywall when the user already holds PRO tier
  ///
  /// In it, this message translates to:
  /// **'Accesso PRO già attivo'**
  String get proPaywallProActiveTitle;

  /// Header subtitle in the PRO paywall sheet for active PRO users
  ///
  /// In it, this message translates to:
  /// **'Il tuo account ha già accesso completo a tutte le funzionalità AlNetto PRO.'**
  String get proPaywallSubtitleActive;

  /// Header subtitle in the PRO paywall sheet during the beta smoke-test waitlist phase
  ///
  /// In it, this message translates to:
  /// **'Stiamo completando le funzionalità avanzate. Iscriviti gratuitamente alla lista d\'attesa per ricevere un avviso al lancio.'**
  String get proPaywallSubtitleComingSoon;

  /// Main title in the AlNetto PRO paywall sheet header
  ///
  /// In it, this message translates to:
  /// **'AlNetto PRO'**
  String get proPaywallTitle;

  /// Status banner body shown after the user has joined the PRO waitlist
  ///
  /// In it, this message translates to:
  /// **'Ti avviseremo su {email} appena AlNetto PRO sarà disponibile.'**
  String proPaywallWaitlistJoinedBody(String email);

  /// Confirmation SnackBar shown immediately after joining the PRO waitlist
  ///
  /// In it, this message translates to:
  /// **'Iscrizione completata! Ti avviseremo al lancio di AlNetto PRO.'**
  String get proPaywallWaitlistJoinedSnackbar;

  /// Status banner title shown after the user has joined the PRO waitlist
  ///
  /// In it, this message translates to:
  /// **'Sei in lista d\'attesa'**
  String get proPaywallWaitlistJoinedTitle;

  /// Confirmation SnackBar shown after leaving the PRO waitlist
  ///
  /// In it, this message translates to:
  /// **'Iscrizione alla lista d\'attesa PRO annullata.'**
  String get proPaywallWaitlistLeftSnackbar;

  /// Voce di menu per visualizzare i dettagli di versione dell'applicazione
  ///
  /// In it, this message translates to:
  /// **'Informazioni sull\'app'**
  String get profileAppInfo;

  /// Etichetta della versione dell'app nel profilo
  ///
  /// In it, this message translates to:
  /// **'Versione {version}'**
  String profileAppVersion(String version);

  /// Azione distruttiva per cancellare tutti i dati e il profilo
  ///
  /// In it, this message translates to:
  /// **'Elimina Account e Dati'**
  String get profileDeleteAccount;

  /// Error snackbar shown when permanent account deletion fails unexpectedly
  ///
  /// In it, this message translates to:
  /// **'Impossibile completare l\'eliminazione dell\'account. Riprova più tardi.'**
  String get profileDeleteAccountError;

  /// Error snackbar shown when permanent account deletion fails due to missing internet connectivity
  ///
  /// In it, this message translates to:
  /// **'Connessione Internet necessaria per eliminare l\'account e i dati nel Cloud. Riprova quando sei online.'**
  String get profileDeleteAccountNetworkError;

  /// Confirmation snackbar shown after permanently deleting the account and all local and cloud data
  ///
  /// In it, this message translates to:
  /// **'Account e dati eliminati definitivamente.'**
  String get profileDeleteAccountSuccessSnackbar;

  /// Pulsante di conferma per l'eliminazione definitiva dell'account
  ///
  /// In it, this message translates to:
  /// **'Elimina tutto definitivamente'**
  String get profileDeleteDialogConfirm;

  /// Descrizione dei rischi e conseguenze dell'eliminazione account
  ///
  /// In it, this message translates to:
  /// **'Questa operazione è irreversibile. Tutte le spese, categorie e configurazioni verranno eliminate permanentemente da questo dispositivo e dal Cloud.'**
  String get profileDeleteDialogDescription;

  /// Titolo del dialogo di conferma per l'eliminazione definitiva dell'account
  ///
  /// In it, this message translates to:
  /// **'Eliminare l\'account e tutti i dati?'**
  String get profileDeleteDialogTitle;

  /// Confirm button label to disable Cloud Sync
  ///
  /// In it, this message translates to:
  /// **'Disattiva sync'**
  String get profileDisableSyncConfirmAction;

  /// Explanation reassuring zero local and remote data loss when pausing Cloud Sync
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati locali resteranno intatti e i dati già presenti su Google Cloud non verranno eliminati. Le nuove modifiche resteranno però salvate solo su questo dispositivo finché non la riattiverai.'**
  String get profileDisableSyncDialogMessage;

  /// Confirmation title before disabling Cloud Sync for PRO users
  ///
  /// In it, this message translates to:
  /// **'Disattivare la sincronizzazione Cloud?'**
  String get profileDisableSyncDialogTitle;

  /// Warning shown before disabling Cloud Sync while offline pending edits exist
  ///
  /// In it, this message translates to:
  /// **'Attenzione: ci sono modifiche locali in attesa di sincronizzazione che non verranno inviate al Cloud finché non riattivi il sync.'**
  String get profileDisableSyncOfflinePendingWarning;

  /// Etichetta del badge di stato per l'account sincronizzato con Google
  ///
  /// In it, this message translates to:
  /// **'Account Google'**
  String get profileGoogleBadge;

  /// Etichetta del badge di stato per la sessione locale offline
  ///
  /// In it, this message translates to:
  /// **'Ospite locale'**
  String get profileGuestBadge;

  /// Nome visualizzato predefinito per l'utente in modalità ospite locale
  ///
  /// In it, this message translates to:
  /// **'Ospite'**
  String get profileGuestName;

  /// Pulsante per collegare un account Google alla sessione ospite
  ///
  /// In it, this message translates to:
  /// **'Collega account Google'**
  String get profileLinkGoogle;

  /// Conteggio spese memorizzate in locale sul dispositivo
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 spesa in locale} other{{count} spese in locale}}'**
  String profileLocalExpensesCount(int count);

  /// Sottotitolo per utente guest che conferma il salvataggio locale dei dati
  ///
  /// In it, this message translates to:
  /// **'Dati salvati in locale su questo dispositivo'**
  String get profileLocalStorageSubtitle;

  /// Titolo della voce AlNetto PRO nel bottom sheet del profilo
  ///
  /// In it, this message translates to:
  /// **'AlNetto PRO'**
  String get profileProTitle;

  /// Voce di menu per recensire e votare l'applicazione su Google Play Store
  ///
  /// In it, this message translates to:
  /// **'Valuta sul Play Store'**
  String get profileRateApp;

  /// Azione distruttiva per cancellare tutte le spese e i dati locali del dispositivo
  ///
  /// In it, this message translates to:
  /// **'Azzera dati locali'**
  String get profileResetLocalData;

  /// Pulsante di conferma per azzerare i dati locali
  ///
  /// In it, this message translates to:
  /// **'Azzera dati'**
  String get profileResetLocalDataAction;

  /// Messaggio informativo nel dialogo di conferma dell'azzeramento dati
  ///
  /// In it, this message translates to:
  /// **'Verranno eliminate definitivamente tutte le spese registrate, le entrate e le categorie personalizzate da questo dispositivo. Questa azione non può essere annullata.'**
  String get profileResetLocalDataDialogMessage;

  /// Titolo del dialogo di conferma per l'azzeramento dei dati locali
  ///
  /// In it, this message translates to:
  /// **'Azzerare tutti i dati locali?'**
  String get profileResetLocalDataDialogTitle;

  /// Sottotitolo descrittivo per l'azzeramento dei dati locali
  ///
  /// In it, this message translates to:
  /// **'Cancella tutte le spese e i dati finanziari memorizzati sul dispositivo'**
  String get profileResetLocalDataSubtitle;

  /// Notifica mostrata dopo l'azzeramento dei dati locali
  ///
  /// In it, this message translates to:
  /// **'Tutti i dati locali sono stati azzerati.'**
  String get profileResetLocalDataSuccessSnackbar;

  /// Intestazione della sezione gestione account nel bottom sheet del profilo
  ///
  /// In it, this message translates to:
  /// **'GESTIONE ACCOUNT'**
  String get profileSectionAccount;

  /// Intestazione della sezione dati e abbonamento nel bottom sheet del profilo
  ///
  /// In it, this message translates to:
  /// **'DATI E FUNZIONI'**
  String get profileSectionDataAndFeatures;

  /// Intestazione della sezione note legali nel bottom sheet del profilo
  ///
  /// In it, this message translates to:
  /// **'INFORMAZIONI LEGALI'**
  String get profileSectionLegal;

  /// Pulsante per disconnettere l'account Google dal dispositivo
  ///
  /// In it, this message translates to:
  /// **'Esci'**
  String get profileSignOut;

  /// Checkbox helper subtitle explaining when to clear local data on sign-out
  ///
  /// In it, this message translates to:
  /// **'Consigliato su dispositivi condivisi o prima di accedere con un altro account Google.'**
  String get profileSignOutClearLocalOptionSubtitle;

  /// Checkbox label allowing the user to wipe local device data upon sign-out
  ///
  /// In it, this message translates to:
  /// **'Rimuovi anche i dati locali da questo dispositivo'**
  String get profileSignOutClearLocalOptionTitle;

  /// Pulsante di conferma per scollegare l'account
  ///
  /// In it, this message translates to:
  /// **'Scollega'**
  String get profileSignOutDialogConfirm;

  /// Descrizione rassicurante che garantisce l'assenza di perdita di dati locali al logout
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati locali rimarranno intatti su questo dispositivo. La sincronizzazione Cloud verrà disattivata finché non effettuerai nuovamente l\'accesso.'**
  String get profileSignOutDialogDescription;

  /// Titolo del dialogo di conferma per scollegare Google
  ///
  /// In it, this message translates to:
  /// **'Scollegare l\'account Google?'**
  String get profileSignOutDialogTitle;

  /// Model 1 sign-out explanation confirming local data and cloud backup safety
  ///
  /// In it, this message translates to:
  /// **'Tornerai in modalità Ospite locale: spese, stipendio base e preferenze resteranno salvati su questo dispositivo. Eventuali backup su Cloud restano al sicuro sul tuo account Google.'**
  String get profileSignOutModel1Summary;

  /// Warning shown inside sign-out modal when pending offline local changes exist
  ///
  /// In it, this message translates to:
  /// **'Attenzione: hai modifiche locali non ancora sincronizzate sul Cloud. Resteranno su questo dispositivo, ma non sugli altri finché non ti ricollegherai online.'**
  String get profileSignOutOfflinePendingWarning;

  /// Descrizione dell'azione di disconnessione
  ///
  /// In it, this message translates to:
  /// **'Scollega il profilo Google da questo dispositivo'**
  String get profileSignOutSubtitle;

  /// Confirmation snackbar shown after unlinking Google into Guest mode
  ///
  /// In it, this message translates to:
  /// **'Account Google scollegato. Modalità Ospite attiva.'**
  String get profileSignOutSuccessSnackbar;

  /// Stato di sincronizzazione cloud attiva con conteggio spese
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Sincronizzazione attiva • 1 spesa salvata} other{Sincronizzazione attiva • {count} spese salvate}}'**
  String profileSyncActiveCount(int count);

  /// Stato di sincronizzazione disattivata con indicazione salvataggio solo locale
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{Sincronizzazione disattivata • 1 spesa in locale} other{Sincronizzazione disattivata • {count} spese in locale}}'**
  String profileSyncDisabledCount(int count);

  /// Messaggio di notifica quando il Cloud Sync viene disabilitato
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione Cloud disattivata. I dati locali sono al sicuro.'**
  String get profileSyncDisabledSnackbar;

  /// Messaggio di notifica quando il Cloud Sync viene abilitato
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione Cloud attivata'**
  String get profileSyncEnabledSnackbar;

  /// Testo nel banner del profilo quando la sincronizzazione fallisce per un errore non di rete
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione non riuscita'**
  String get profileSyncError;

  /// Sottotitolo per invitare a riprovare la sincronizzazione
  ///
  /// In it, this message translates to:
  /// **'Tocca per riprovare'**
  String get profileSyncErrorSubtitle;

  /// Testo mostrato mentre la sincronizzazione con il Cloud è attiva
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione in corso...'**
  String get profileSyncInProgress;

  /// Testo nel banner del profilo quando il dispositivo è offline con modifiche salvate in locale in attesa di connessione
  ///
  /// In it, this message translates to:
  /// **'Offline • Modifiche salvate in locale'**
  String get profileSyncOfflinePending;

  /// Sottotitolo che rassicura che le modifiche sono state memorizzate in locale
  ///
  /// In it, this message translates to:
  /// **'Modifiche salvate in locale'**
  String get profileSyncOfflinePendingSubtitle;

  /// Notifica mostrata quando un ospite tenta di attivare la sincronizzazione
  ///
  /// In it, this message translates to:
  /// **'La sincronizzazione Cloud richiede un account Google e AlNetto PRO.'**
  String get profileSyncRequiresGoogleAndPro;

  /// Notifica mostrata quando un utente free tenta di attivare la sincronizzazione
  ///
  /// In it, this message translates to:
  /// **'La sincronizzazione Cloud multi-dispositivo è riservata ad AlNetto PRO.'**
  String get profileSyncRequiresPro;

  /// Titolo di stato per la sincronizzazione cloud attiva
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione attiva'**
  String get profileSyncStatusActive;

  /// Titolo di stato per la sincronizzazione cloud disattivata
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione disattivata'**
  String get profileSyncStatusDisabled;

  /// Titolo di stato quando si verifica un errore durante la sincronizzazione
  ///
  /// In it, this message translates to:
  /// **'Errore sincronizzazione'**
  String get profileSyncStatusError;

  /// Titolo di stato quando il dispositivo non è connesso alla rete
  ///
  /// In it, this message translates to:
  /// **'Offline'**
  String get profileSyncStatusOffline;

  /// Titolo dello switch per abilitare o disabilitare il Cloud Sync
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione Cloud'**
  String get profileSyncToggle;

  /// Descrizione rassicurante dello switch di sincronizzazione Cloud
  ///
  /// In it, this message translates to:
  /// **'Salva e proteggi i tuoi dati su Google Cloud senza alcun rischio di perdita'**
  String get profileSyncToggleSubtitle;

  /// Conteggio spese sincronizzate su cloud
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 spesa sincronizzata} other{{count} spese sincronizzate}}'**
  String profileSyncedExpensesCount(int count);

  /// Etichetta per il piano gratuito
  ///
  /// In it, this message translates to:
  /// **'Piano Free'**
  String get profileTierFree;

  /// Etichetta per il piano PRO a pagamento
  ///
  /// In it, this message translates to:
  /// **'Piano PRO attivo'**
  String get profileTierPro;

  /// Titolo della schermata modale del profilo e delle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Profilo e impostazioni'**
  String get profileTitle;

  /// Tooltip per l'avatar del profilo nell'App Bar
  ///
  /// In it, this message translates to:
  /// **'Apri profilo e impostazioni'**
  String get profileTopBarAvatarTooltip;

  /// Tooltip nell'App Bar quando si verifica un errore durante la sincronizzazione
  ///
  /// In it, this message translates to:
  /// **'Errore durante la sincronizzazione cloud'**
  String get profileTopBarErrorTooltip;

  /// Tooltip nell'App Bar quando il dispositivo è offline con modifiche pendenti
  ///
  /// In it, this message translates to:
  /// **'Dispositivo offline: modifiche salvate in locale'**
  String get profileTopBarOfflinePendingTooltip;

  /// Tooltip per l'icona di sincronizzazione nell'App Bar
  ///
  /// In it, this message translates to:
  /// **'Stato sincronizzazione Cloud'**
  String get profileTopBarSyncTooltip;

  /// Tooltip nell'App Bar quando la sincronizzazione Cloud è in esecuzione
  ///
  /// In it, this message translates to:
  /// **'Sincronizzazione in corso...'**
  String get profileTopBarSyncingTooltip;

  /// Tooltip per l'icona del tema nell'App Bar
  ///
  /// In it, this message translates to:
  /// **'Cambia tema (Chiaro/Scuro)'**
  String get profileTopBarThemeTooltip;

  /// Etichetta del campo di input dell'importo effettivo nel foglio di registrazione bolletta
  ///
  /// In it, this message translates to:
  /// **'Importo effettivo bolletta'**
  String get quickUpdateBillAmountLabel;

  /// Etichetta del selettore data nel foglio di registrazione rapida bolletta
  ///
  /// In it, this message translates to:
  /// **'Data di emissione o addebito'**
  String get quickUpdateBillDateLabel;

  /// Pulsante di conferma nel foglio di aggiornamento rapido dell'ultima bolletta
  ///
  /// In it, this message translates to:
  /// **'Salva bolletta'**
  String get quickUpdateBillSaveAction;

  /// Messaggio toast di conferma dopo la registrazione dell'ultima bolletta
  ///
  /// In it, this message translates to:
  /// **'Bolletta registrata con successo'**
  String get quickUpdateBillSavedToast;

  /// Descrizione esplicativa nel foglio modale di aggiornamento bolletta
  ///
  /// In it, this message translates to:
  /// **'Inserisci l\'importo effettivo della bolletta per aggiornare il flusso di cassa del mese corrispondente.'**
  String get quickUpdateBillSubtitle;

  /// Titolo del foglio modale per registrare una bolletta effettiva
  ///
  /// In it, this message translates to:
  /// **'Registra bolletta ricevuta'**
  String get quickUpdateBillTitle;

  /// Localized notification body for an upcoming recurring expense reminder
  ///
  /// In it, this message translates to:
  /// **'{daysBefore, plural, =0{Oggi è previsto l\'addebito di {amount}.} =1{Domani è previsto l\'addebito di {amount}.} other{Tra {daysBefore} giorni è previsto l\'addebito di {amount}.}}'**
  String reminderNotificationBody(int daysBefore, String amount);

  /// Localized Android notification channel description for expense reminders
  ///
  /// In it, this message translates to:
  /// **'Notifiche di promemoria per abbonamenti e pagamenti ricorrenti in scadenza.'**
  String get reminderNotificationChannelDescription;

  /// Localized Android notification channel name for expense reminders
  ///
  /// In it, this message translates to:
  /// **'Promemoria scadenze AlNetto'**
  String get reminderNotificationChannelName;

  /// Localized notification title for an upcoming recurring expense reminder
  ///
  /// In it, this message translates to:
  /// **'Scadenza imminente: {expenseTitle}'**
  String reminderNotificationTitle(String expenseTitle);

  /// Messaggio informativo sul pulsante di sincronizzazione Google in arrivo
  ///
  /// In it, this message translates to:
  /// **'La sincronizzazione cloud sarà disponibile nei prossimi aggiornamenti.'**
  String get settingsAccountGoogleSyncTooltip;

  /// Descrizione dello stato di archiviazione locale per l'account ospite
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati sono salvati esclusivamente su questo dispositivo.'**
  String get settingsAccountGuestSubtitle;

  /// Titolo dello stato dell'account per l'utente ospite offline
  ///
  /// In it, this message translates to:
  /// **'Accesso come Ospite'**
  String get settingsAccountGuestTitle;

  /// Pulsante per effettuare la disconnessione dalla sessione corrente
  ///
  /// In it, this message translates to:
  /// **'Disconnetti'**
  String get settingsAccountSignOutAction;

  /// Messaggio rassicurante nel dialogo di conferma della disconnessione
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati locali rimarranno salvati sul dispositivo. Potrai accedere nuovamente in qualsiasi momento.'**
  String get settingsAccountSignOutConfirmMessage;

  /// Titolo del dialogo di conferma disconnessione
  ///
  /// In it, this message translates to:
  /// **'Conferma disconnessione'**
  String get settingsAccountSignOutConfirmTitle;

  /// Descrizione esplicativa nel dialog di modifica dello stipendio base
  ///
  /// In it, this message translates to:
  /// **'Inserisci il tuo stipendio mensile netto abituale per calcolare automaticamente la tua spesa libera.'**
  String get settingsBaseSalaryDialogMessage;

  /// Titolo del dialog per modificare lo stipendio base mensile
  ///
  /// In it, this message translates to:
  /// **'Modifica Stipendio Base'**
  String get settingsBaseSalaryDialogTitle;

  /// Sottotitolo del riquadro delle impostazioni per lo stipendio base
  ///
  /// In it, this message translates to:
  /// **'Importo di riferimento per il calcolo di \'Al Netto per te\''**
  String get settingsBaseSalarySubtitle;

  /// Titolo della voce delle impostazioni per lo stipendio base mensile
  ///
  /// In it, this message translates to:
  /// **'Stipendio Base Mensile'**
  String get settingsBaseSalaryTitle;

  /// Sottotitolo del riquadro categorie con conteggio plurale ICU
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 categoria configurata} other{{count} categorie configurate}}'**
  String settingsCategoriesSubtitle(int count);

  /// Titolo della voce per aprire la schermata categorie
  ///
  /// In it, this message translates to:
  /// **'Gestione categorie'**
  String get settingsCategoriesTile;

  /// Subtitle for the Dashboard upcoming bills window card in Settings
  ///
  /// In it, this message translates to:
  /// **'Scegli quanti giorni in anticipo mostrare nella Dashboard'**
  String get settingsDashboardWindowSubtitle;

  /// Title for the Dashboard upcoming bills window card in Settings
  ///
  /// In it, this message translates to:
  /// **'Finestra prossime scadenze'**
  String get settingsDashboardWindowTitle;

  /// Pulsante per copiare il JSON di backup negli appunti
  ///
  /// In it, this message translates to:
  /// **'Copia negli appunti'**
  String get settingsExportCopyAction;

  /// Descrizione del dialogo contenente il JSON esportato
  ///
  /// In it, this message translates to:
  /// **'Copia il testo sottostante o salvalo in un luogo sicuro per conservare il tuo backup offline.'**
  String get settingsExportDialogMessage;

  /// Titolo del dialogo di esportazione del backup
  ///
  /// In it, this message translates to:
  /// **'Backup JSON esportato'**
  String get settingsExportDialogTitle;

  /// Sottotitolo della voce per esportare il backup
  ///
  /// In it, this message translates to:
  /// **'Salva una copia offline di spese, entrate e categorie'**
  String get settingsExportSubtitle;

  /// Messaggio di conferma avvenuta esportazione del backup
  ///
  /// In it, this message translates to:
  /// **'Backup esportato e copiato negli appunti!'**
  String get settingsExportSuccess;

  /// Titolo della voce per esportare il backup
  ///
  /// In it, this message translates to:
  /// **'Esporta backup JSON'**
  String get settingsExportTile;

  /// Pulsante per annullare il ripristino del backup
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get settingsImportCancelAction;

  /// Pulsante di conferma ripristino del backup
  ///
  /// In it, this message translates to:
  /// **'Ripristina'**
  String get settingsImportConfirmAction;

  /// Messaggio di avviso prima del ripristino del backup
  ///
  /// In it, this message translates to:
  /// **'I dati correnti verranno sovrascritti con quelli presenti nel file di backup. Vuoi proseguire?'**
  String get settingsImportConfirmMessage;

  /// Titolo del dialogo di conferma ripristino backup
  ///
  /// In it, this message translates to:
  /// **'Ripristinare i dati?'**
  String get settingsImportConfirmTitle;

  /// Segnaposto nel campo di testo per l'importazione del backup JSON
  ///
  /// In it, this message translates to:
  /// **'Incolla il contenuto JSON qui...'**
  String get settingsImportDialogPlaceholder;

  /// Titolo del dialogo di inserimento del backup JSON
  ///
  /// In it, this message translates to:
  /// **'Ripristina da backup JSON'**
  String get settingsImportDialogTitle;

  /// Messaggio di errore se il backup non è valido
  ///
  /// In it, this message translates to:
  /// **'File di backup non valido o danneggiato: {message}'**
  String settingsImportError(String message);

  /// Sottotitolo della voce per importare il backup
  ///
  /// In it, this message translates to:
  /// **'Importa i tuoi dati da un backup precedente'**
  String get settingsImportSubtitle;

  /// Messaggio di conferma avvenuto ripristino con conteggi
  ///
  /// In it, this message translates to:
  /// **'Dati ripristinati con successo: {categories, plural, =1{1 categoria} other{{categories} categorie}}, {expenses, plural, =1{1 spesa} other{{expenses} spese}}.'**
  String settingsImportSuccess(int categories, int expenses);

  /// Titolo della voce per importare il backup
  ///
  /// In it, this message translates to:
  /// **'Ripristina da backup JSON'**
  String get settingsImportTile;

  /// Etichetta del pulsante per configurare lo stipendio base nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Imposta stipendio'**
  String get settingsIncomeConfigureAction;

  /// Stato dello stipendio base impostato nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Stipendio base: {amount}/mese'**
  String settingsIncomeConfigured(String amount);

  /// Etichetta del pulsante per modificare lo stipendio base nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get settingsIncomeEditAction;

  /// Etichetta del campo di testo per l'importo dello stipendio base
  ///
  /// In it, this message translates to:
  /// **'Stipendio netto mensile'**
  String get settingsIncomeEditorAmountLabel;

  /// Pulsante per chiudere il dialogo dello stipendio base senza salvare
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get settingsIncomeEditorCancelAction;

  /// Descrizione guida all'interno del dialogo di impostazione dello stipendio base
  ///
  /// In it, this message translates to:
  /// **'Definisci il tuo stipendio mensile netto per calcolare automaticamente il tuo margine Al Netto.'**
  String get settingsIncomeEditorDialogDescription;

  /// Titolo del dialogo modale per impostare lo stipendio base mensile
  ///
  /// In it, this message translates to:
  /// **'Imposta stipendio base'**
  String get settingsIncomeEditorDialogTitle;

  /// Messaggio di validazione quando l'importo inserito non è valido o minore o uguale a zero
  ///
  /// In it, this message translates to:
  /// **'Inserisci un importo valido maggiore di zero.'**
  String get settingsIncomeEditorInvalidAmount;

  /// Pulsante di conferma per salvare lo stipendio base impostato
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get settingsIncomeEditorSaveAction;

  /// Stato nelle impostazioni quando nessuno stipendio base è configurato
  ///
  /// In it, this message translates to:
  /// **'Nessuno stipendio impostato'**
  String get settingsIncomeNotConfigured;

  /// Etichetta del pulsante per rimuovere lo stipendio base nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get settingsIncomeRemoveAction;

  /// Pulsante di conferma rimozione dello stipendio base
  ///
  /// In it, this message translates to:
  /// **'Rimuovi'**
  String get settingsIncomeRemoveConfirmAction;

  /// Messaggio di conferma prima di rimuovere lo stipendio base
  ///
  /// In it, this message translates to:
  /// **'Rimuovendo lo stipendio base, la disponibilità residua (Al Netto) non potrà più essere calcolata automaticamente.'**
  String get settingsIncomeRemoveConfirmMessage;

  /// Titolo del dialogo di conferma rimozione dello stipendio base
  ///
  /// In it, this message translates to:
  /// **'Rimuovere lo stipendio base?'**
  String get settingsIncomeRemoveConfirmTitle;

  /// Opzione per inviare la notifica il giorno stesso della scadenza
  ///
  /// In it, this message translates to:
  /// **'Stesso giorno'**
  String get settingsNotificationsDays0;

  /// Opzione per inviare la notifica 1 giorno prima della scadenza
  ///
  /// In it, this message translates to:
  /// **'1g prima'**
  String get settingsNotificationsDays1;

  /// Opzione per inviare la notifica 2 giorni prima della scadenza
  ///
  /// In it, this message translates to:
  /// **'2g prima'**
  String get settingsNotificationsDays2;

  /// Opzione per inviare la notifica 3 giorni prima della scadenza
  ///
  /// In it, this message translates to:
  /// **'3g prima'**
  String get settingsNotificationsDays3;

  /// Opzione per inviare la notifica 7 giorni prima della scadenza
  ///
  /// In it, this message translates to:
  /// **'7g prima'**
  String get settingsNotificationsDays7;

  /// Etichetta del selettore dei giorni di anticipo per le notifiche
  ///
  /// In it, this message translates to:
  /// **'Quando avvisarti'**
  String get settingsNotificationsLeadTimeLabel;

  /// Messaggio di errore mostrato quando l'utente nega il permesso di notifica
  ///
  /// In it, this message translates to:
  /// **'Permesso di notifica non concesso nelle impostazioni di sistema'**
  String get settingsNotificationsPermissionDeniedSnackbar;

  /// Sottotitolo esplicativo della card dei promemoria scadenze nelle Impostazioni
  ///
  /// In it, this message translates to:
  /// **'Ricevi una notifica prima che scada un pagamento ricorrente'**
  String get settingsNotificationsSubtitle;

  /// Etichetta per la scelta dell'orario di notifica del promemoria
  ///
  /// In it, this message translates to:
  /// **'Orario promemoria'**
  String get settingsNotificationsTimeLabel;

  /// Titolo della card dei promemoria scadenze nelle Impostazioni
  ///
  /// In it, this message translates to:
  /// **'Promemoria scadenze'**
  String get settingsNotificationsTitle;

  /// Nota informativa nella scheda Privacy e diagnostica delle Impostazioni
  ///
  /// In it, this message translates to:
  /// **'Nessun dato finanziario o ID pubblicitario viene mai raccolto.'**
  String get settingsPrivacySubtitle;

  /// Intestazione della sezione informazioni nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Informazioni'**
  String get settingsSectionAbout;

  /// Intestazione della sezione account e stato della sessione utente nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Account & Sessione'**
  String get settingsSectionAccount;

  /// Intestazione della sezione categorie nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Categorie'**
  String get settingsSectionCategories;

  /// Intestazione della sezione dati e backup nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Dati e backup'**
  String get settingsSectionData;

  /// Intestazione della sezione aspetto e preferenze grafiche nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Aspetto'**
  String get settingsSectionGeneral;

  /// Intestazione della sezione stipendio base nelle impostazioni
  ///
  /// In it, this message translates to:
  /// **'Stipendio base'**
  String get settingsSectionIncome;

  /// Titolo della sezione delle notifiche nella schermata Impostazioni
  ///
  /// In it, this message translates to:
  /// **'Notifiche & Promemoria'**
  String get settingsSectionNotifications;

  /// Intestazione della sezione Privacy e diagnostica nella schermata Impostazioni
  ///
  /// In it, this message translates to:
  /// **'Privacy e diagnostica'**
  String get settingsSectionPrivacy;

  /// Opzione tema scuro
  ///
  /// In it, this message translates to:
  /// **'Scuro'**
  String get settingsThemeModeDark;

  /// Etichetta per la selezione del tema dell'applicazione
  ///
  /// In it, this message translates to:
  /// **'Tema applicazione'**
  String get settingsThemeModeLabel;

  /// Opzione tema chiaro
  ///
  /// In it, this message translates to:
  /// **'Chiaro'**
  String get settingsThemeModeLight;

  /// Opzione tema basato sul sistema operativo
  ///
  /// In it, this message translates to:
  /// **'Sistema'**
  String get settingsThemeModeSystem;

  /// Titolo dell'app bar nella schermata impostazioni
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settingsTitle;

  /// Funzionalità di grafici a ciambella e analisi di cassa nel banner dello store
  ///
  /// In it, this message translates to:
  /// **'Grafici & Analisi'**
  String get storeBadgeBudgets;

  /// Funzionalità di widget schermata Home e importazione Excel nel banner dello store
  ///
  /// In it, this message translates to:
  /// **'Widget Home & Excel'**
  String get storeBadgeHomeWidget;

  /// Funzionalità di calcolo del netto mensile safe to spend nel banner dello store
  ///
  /// In it, this message translates to:
  /// **'Calcolo netto reale'**
  String get storeBadgeNetBalance;

  /// Funzionalità di privacy offline-first e backup locale nel banner dello store
  ///
  /// In it, this message translates to:
  /// **'Privacy & Backup locale'**
  String get storeBadgePrivacy;

  /// Funzionalità di gestione delle spese periodiche e delle rate nel banner dello store
  ///
  /// In it, this message translates to:
  /// **'Spese ricorrenti & Rate'**
  String get storeBadgeRecurring;

  /// Funzionalità di avviso prima degli addebiti nel banner dello store
  ///
  /// In it, this message translates to:
  /// **'Promemoria scadenze'**
  String get storeBadgeReminders;

  /// Claim istituzionale nel Feature Graphic banner dello store
  ///
  /// In it, this message translates to:
  /// **'La tua disponibilità reale, al netto delle spese fisse.'**
  String get storeFeatureBannerClaim;

  /// Tagline istituzionale nel Feature Graphic banner dello store
  ///
  /// In it, this message translates to:
  /// **'Proteggi i costi fissi.\nGoditi lo stipendio.'**
  String get storeFeatureBannerTagline;

  /// Nome dell'app per il Feature Graphic banner dello store
  ///
  /// In it, this message translates to:
  /// **'AlNetto'**
  String get storeFeatureBannerTitle;

  /// Titolo principale d'impatto per la slide dello store sulla dashboard
  ///
  /// In it, this message translates to:
  /// **'Il tuo stipendio, al netto delle spese fisse'**
  String get storeSlide1Headline;

  /// Sottotitolo esplicativo per la prima slide dello store
  ///
  /// In it, this message translates to:
  /// **'Scopri subito quanto puoi spendere in totale libertà, senza sensi di colpa.'**
  String get storeSlide1Subtitle;

  /// Tag di categoria per la prima slide dello store su dashboard e budget
  ///
  /// In it, this message translates to:
  /// **'DISPONIBILITÀ REALE'**
  String get storeSlide1Tag;

  /// Titolo principale d'impatto per la slide del grafico a ciambella
  ///
  /// In it, this message translates to:
  /// **'Bollette, mutuo e abbonamenti in ordine'**
  String get storeSlide2Headline;

  /// Sottotitolo esplicativo per la slide del grafico a ciambella
  ///
  /// In it, this message translates to:
  /// **'Una visione immediata di dove vanno i tuoi soldi ogni mese.'**
  String get storeSlide2Subtitle;

  /// Tag di categoria per la seconda slide dello store su analytics e donut
  ///
  /// In it, this message translates to:
  /// **'CATEGORIE CHIARE'**
  String get storeSlide2Tag;

  /// Titolo principale d'impatto per la slide del cashflow timeline
  ///
  /// In it, this message translates to:
  /// **'Prevedi le spese annuali prima che arrivino'**
  String get storeSlide3Headline;

  /// Sottotitolo esplicativo per la slide del cashflow timeline
  ///
  /// In it, this message translates to:
  /// **'Pianifica la cassa reale mese per mese ed evita ogni salasso improvviso.'**
  String get storeSlide3Subtitle;

  /// Tag di categoria per la terza slide dello store su flussi e picchi
  ///
  /// In it, this message translates to:
  /// **'PREVISIONE CASSA'**
  String get storeSlide3Tag;

  /// Titolo principale d'impatto per la slide delle notifiche
  ///
  /// In it, this message translates to:
  /// **'Nessun rinnovo ti coglierà più di sorpresa'**
  String get storeSlide4Headline;

  /// Sottotitolo esplicativo per la slide delle notifiche
  ///
  /// In it, this message translates to:
  /// **'Notifiche puntuali prima di ogni addebito per decidere se confermare o disdire.'**
  String get storeSlide4Subtitle;

  /// Tag di categoria per la quarta slide dello store sui promemoria
  ///
  /// In it, this message translates to:
  /// **'AVVISI SCADENZE'**
  String get storeSlide4Tag;

  /// Titolo principale d'impatto per la slide del widget Glance
  ///
  /// In it, this message translates to:
  /// **'Il tuo netto mensile sempre sott\'occhio'**
  String get storeSlide5Headline;

  /// Sottotitolo esplicativo per la slide del widget Glance
  ///
  /// In it, this message translates to:
  /// **'Controlla la disponibilità dalla home Android, senza aprire l\'app.'**
  String get storeSlide5Subtitle;

  /// Tag di categoria per la quinta slide dello store sul widget Android Glance
  ///
  /// In it, this message translates to:
  /// **'WIDGET SCHERMATA HOME'**
  String get storeSlide5Tag;

  /// Categoria della prima card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'CAPIENZA REALE'**
  String get welcomeFeature1Category;

  /// Descrizione della prima card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Sottrai i costi fissi dal tuo stipendio e calcola all\'istante la tua quota di spesa libera, senza sensi di colpa.'**
  String get welcomeFeature1Description;

  /// Titolo della prima card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Al Netto per te'**
  String get welcomeFeature1Title;

  /// Categoria della seconda card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'ZERO SCONTRINI'**
  String get welcomeFeature2Category;

  /// Descrizione della seconda card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Dimentica la registrazione di scontrini e caffè. Monitora solo ciò che incide davvero: abbonamenti, bollette e rate.'**
  String get welcomeFeature2Description;

  /// Titolo della seconda card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Addio Tracciamento Quotidiano'**
  String get welcomeFeature2Title;

  /// Categoria della terza card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'DOPPIA PROSPETTIVA'**
  String get welcomeFeature3Category;

  /// Descrizione della terza card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Spalma le spese annuali per una pianificazione stabile, o verifica l\'esborso effettivo per proteggere il conto corrente.'**
  String get welcomeFeature3Description;

  /// Titolo della terza card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Spalmato o Cassa del Mese'**
  String get welcomeFeature3Title;

  /// Categoria della quarta card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'CICLO CONTRATTUALE'**
  String get welcomeFeature4Category;

  /// Descrizione della quarta card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Avvisi puntuali prima dei pagamenti, pause stagionali senza perdere la memoria passata e disdette pulite.'**
  String get welcomeFeature4Description;

  /// Titolo della quarta card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Rinnovi, Sospensioni e Disdette'**
  String get welcomeFeature4Title;

  /// Categoria della quinta card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'PRIVACY ASSOLUTA'**
  String get welcomeFeature5Category;

  /// Descrizione della quinta card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati finanziari restano al sicuro sul tuo dispositivo. Esportazione e backup locale in JSON, CSV ed Excel.'**
  String get welcomeFeature5Description;

  /// Titolo della quinta card del carosello di benvenuto
  ///
  /// In it, this message translates to:
  /// **'100% Locale e Offline-First'**
  String get welcomeFeature5Title;

  /// Etichetta del pulsante di accesso tramite Google Identity SSO
  ///
  /// In it, this message translates to:
  /// **'Continua con Google'**
  String get welcomeGoogleSignInAction;

  /// Etichetta del pulsante per accedere come ospite in modalità locale
  ///
  /// In it, this message translates to:
  /// **'Accedi come Ospite'**
  String get welcomeGuestAction;

  /// Sottotitolo descrittivo nella schermata di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Zero scontrini.\nProteggi i tuoi costi fissi, goditi il resto.'**
  String get welcomeHeroSubtitle;

  /// Titolo principale nella schermata di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Al Netto per te'**
  String get welcomeHeroTitle;

  /// Intestazione della sezione del carosello funzionalità nella schermata di benvenuto
  ///
  /// In it, this message translates to:
  /// **'Funzionalità Chiave'**
  String get welcomeKeyFeaturesTitle;

  /// Premessa ai link legali dei termini e della privacy
  ///
  /// In it, this message translates to:
  /// **'Continuando, confermi di accettare i nostri'**
  String get welcomeLegalNotice;

  /// Tooltip del pulsante per scorrere alla slide successiva
  ///
  /// In it, this message translates to:
  /// **'Slide successiva'**
  String get welcomeNextSlideTooltip;

  /// Divisore tra il login Google e l'accesso locale ospite
  ///
  /// In it, this message translates to:
  /// **'oppure'**
  String get welcomeOrDivider;

  /// Tooltip del pulsante per scorrere alla slide precedente
  ///
  /// In it, this message translates to:
  /// **'Slide precedente'**
  String get welcomePrevSlideTooltip;

  /// Link all'Informativa Privacy
  ///
  /// In it, this message translates to:
  /// **'Informativa Privacy'**
  String get welcomePrivacyPolicy;

  /// Testo del badge di sicurezza per l'archiviazione privata locale
  ///
  /// In it, this message translates to:
  /// **'Archiviazione privata 100% sul dispositivo'**
  String get welcomeSecurityBadge;

  /// Descrizione di accessibilità per il selettore delle slide del carosello
  ///
  /// In it, this message translates to:
  /// **'Vai alla scheda {index}'**
  String welcomeSlideIndicatorA11y(int index);

  /// Terms of Service link label on welcome screen
  ///
  /// In it, this message translates to:
  /// **'Termini di Servizio'**
  String get welcomeTermsOfService;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
