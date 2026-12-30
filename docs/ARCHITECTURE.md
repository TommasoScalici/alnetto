# Architettura di AlNetto

Questo documento definisce i principi architetturali, i confini dei moduli, la direzione delle dipendenze e i vincoli strutturali del progetto **AlNetto**.

---

## 1. Principi Guida

L'architettura del software si fonda su cinque principi operativi:

1. **Clean Code**: Nomi espliciti, funzioni circoscritte, un widget pubblico per file, divieto assoluto di numeri e stringhe "magiche".
2. **SOLID**:
   - *Single Responsibility*: Un widget presenta, un controller/notifier coordina, un repository persiste.
   - *Open/Closed*: Estendibilità guidata da composizione e `ThemeExtension`.
   - *Liskov Substitution & Interface Segregation*: Interfacce ridotte al minimo indispensabile (`abstract interface class`), introdotte solo dove serve un punto di sostituzione per test o implementazioni multiple.
   - *Dependency Inversion*: Il dominio non conosce né il framework Flutter né il motore di persistenza.
3. **DRY**: Un solo builder unificato per il tema, un unico Composition Root configurabile, fixture condivise tra test e anteprime visive.
4. **YAGNI & Privacy-First**: Nessuna dipendenza, servizio cloud o telemetria esterna viene introdotta senza una reale necessità di prodotto. Funzionalità cloud opzionali (Google SSO, Firestore Cloud Sync, Crashlytics, Analytics) operano con paradigma Local-First, opt-in e segregazione crittografica rigorosa, lasciando il controllo primario dei dati finanziari al database SQLite locale in sandbox.
5. **KISS**: Privilegiare le soluzioni standard e comprovate della piattaforma rispetto a librerie esterne complesse o esoteriche.

> [!IMPORTANT]
> **Enforcement strumentale**: Le regole architetturali devono essere verificate e imposte da strumenti automatici (compilatore, analyzer, lint personalizzati, script di verifica, CI), mai affidate esclusivamente alla memoria o alla buona volontà dello sviluppatore.

---

## 2. Struttura del Monorepo (Pub Workspace)

Il progetto è organizzato come monorepo gestito tramite **Dart Pub Workspace** centralizzato. Questa struttura garantisce un unico lockfile versionato, una risoluzione deterministica delle dipendenze e la verifica a tempo di compilazione dei confini architetturali.

### 2.1 Mappa dei Moduli

- **`pubspec.yaml` (Root Workspace)**: Definisce la versione minima dell'SDK Dart/Flutter, dichiara i membri del workspace e ospita le dipendenze di sviluppo condivise (analisi statica).
- **`pubspec.lock`**: Unico file di lock per l'intero repository, obbligatoriamente tracciato in git per garantire build riproducibili.
- **`apps/alnetto/`**: Applicazione Android Mobile. Contiene lo strato di presentazione, il router e l'unico Composition Root dell'app (application ID unico `dev.tommasoscalici.alnetto`, senza product flavor; vedi [GIT_WORKFLOW.md](GIT_WORKFLOW.md) e [CI_AND_AUTOMATION.md](CI_AND_AUTOMATION.md)).
- **`packages/alnetto_domain/`**: Cuore del sistema in **puro Dart**. Contiene entità, value object, logiche di calcolo del budget e interfacce dei repository. Non dichiara alcuna dipendenza da Flutter, motori di database o librerie UI.
- **`packages/alnetto_data/`**: Implementazione della persistenza tramite SQLite (`drift`) e preferenze di sistema. Gestisce tabelle, migrazioni di schema, DTO e mapper di conversione da/verso il dominio.
- **`packages/alnetto_design_system/`**: Libreria visiva Material Design 3. Espone token (colori, spaziature, tipografia, raggi, durate), component theme, widget riutilizzabili e wrapper per le preview.
- **`packages/alnetto_lints/`**: Plugin dell'analyzer Dart per vietare stili hardcoded e violazioni delle convenzioni di progetto.
- **`tool/`**: Script Dart di manutenzione, quality gate deterministici, tooling Google Play Store e git hook pre-commit (elenco completo in [CI_AND_AUTOMATION.md](CI_AND_AUTOMATION.md)).
- **`.github/workflows/`**: Pipeline di CI (formattazione, analisi statica, localizzazioni, test) e di rilascio verso il Play Store (vedi [CI_AND_AUTOMATION.md](CI_AND_AUTOMATION.md)).

### 2.2 Direzione delle Dipendenze

```text
[ Presentation (apps/alnetto) ] ────► [ Application (Controllers/Notifier) ]
         │                                         │
         ▼                                         ▼
[ Design System (alnetto_design_system) ]   [ Domain (alnetto_domain) ]
                                                   ▲
                                                   │
                                            [ Data (alnetto_data) ]
```

1. **Il Dominio è indipendente**: `alnetto_domain` non importa nessun altro modulo interno né librerie infrastrutturali esterne.
2. **Il Data Layer dipende dal Dominio**: `alnetto_data` implementa i contratti di repository definiti nel dominio.
3. **La Presentazione dipende dalle astrazioni**: I widget e i controller interagiscono con i contratti del dominio e con il design system, mai con le classi concrete del database.
4. **Composition Root centralizzato**: L'accoppiamento tra implementazioni concrete e contratti astratti avviene esclusivamente all'avvio dell'applicazione (`apps/alnetto`) e può essere sovrascritto in modo selettivo nei test e nelle preview visive.

---

## 3. Organizzazione delle Cartelle (Feature-First)

All'interno dell'applicazione (`apps/alnetto/lib/`), il codice è organizzato per funzionalità di business:

- **`app/`**: Bootstrap applicativo, configurazione del router tipizzato, inizializzazione globale e Composition Root.
- **`features/<nome_feature>/`**:
  - **`application/`**: Notifier, controller di stato, definizioni degli stati immutabili e use case.
  - **`presentation/screens/`**: Pagine e viste ad alto livello.
  - **`presentation/widgets/`**: Sotto-componenti e widget specializzati della feature.
  - **`presentation/previews/`**: Anteprime visive per i componenti e gli screen.
- **`l10n/`**: Risorse di localizzazione (file ARB primari e codice generato).

---

## 4. Regole per Classi e Astrazioni

- **Nomenclatura delle Interfacce**: Si utilizzano costrutti idiomatici moderni come `abstract interface class ExpenseRepository` e l'implementazione concreta `DriftExpenseRepository`. È bandito l'uso di suffissi non idiomatici come `*Abstract` o `*Interface`.
- **Class Modifiers**: Applicazione sistematica delle parole chiave di Dart:
  - `final class` per classi concrete che non devono essere estese.
  - `sealed class` per gerarchie algebriche chiuse che richiedono pattern matching esaustivo.
  - `abstract final class` per namespace contenenti costanti o factory method statici.
- **Adattatori per Servizi di Piattaforma**: Ogni funzionalità dipendente da plugin nativi (condivisione, file picker, notifiche) deve essere isolata dietro un adapter con interfaccia minima, consentendone il testing senza emulatore o device fisico.
- **Limiti di Dimensione dei File**:
  - File contenenti widget UI: **massimo 250 righe**. Se superato, estrarre sotto-widget in file dedicati.
  - Qualsiasi altro file del progetto: **massimo 400 righe**.

---

## 5. Stato e Dependency Injection

- **Tecnologia Adottata**: Riverpod con generazione di codice automatica.
- **Verifica a Tempo di Compilazione**: Le dipendenze sono tipizzate e risolte staticamente, prevenendo eccezioni a runtime dovute a provider mancanti.
- **Stato Immutabile**: Lo stato esposto dai controller deve essere categoricamente immutabile. Le modifiche avvengono unicamente tramite la generazione di nuove istanze.
- **Gestione Asincrona Unificata**: L'interfaccia utente consuma flussi asincroni rappresentati da strutture che distinguono in modo esclusivo gli stati di dato disponibile, caricamento ed errore. Non sono ammessi flag booleani disgiunti che permettano stati incoerenti.
- **Comportamento dei Widget Foglia**: I widget di presentazione puri non leggono né manipolano lo stato globale; ricevono dati immutabili e notificano eventi tramite callback. Solo gli screen e i contenitori di pagina possono osservare i provider.
- **Ricostruzioni Mirate**: I widget osservano porzioni atomiche dello stato per limitare i cicli di rebuild non necessari.
- **Collezioni Protette e Listener Reattivi**: Liste e mappe esposte verso l'esterno devono essere non modificabili per impedire mutazioni collaterali fuori dal controller. I listener reattivi confrontano le collezioni per contenuto (`listEquals`), mai per identità di riferimento.
- **Rollover Temporale (Cambio Giorno/Mese)**: `CalendarRolloverCoordinator` (`@Riverpod(keepAlive: true)`) monitora `AppLifecycleState.resumed` tramite `AppLifecycleListener` confrontando `CalendarUtils.dateOnly(clock.now())` con l'ultima data osservata; ogni provider `keepAlive` sensibile alla data (`clockProvider`) deve essere registrato qui per invalidare `currentMonthlyIncomeProvider`, i controller mensili (`DashboardController`, `AnalyticsController`, `ExpensesListController`, `ExpenseDetailController`) e riallineare i promemoria tramite `ReminderSyncCoordinator`.

---

## 6. Persistenza Locale e Dati

- **Motore di Persistenza**: SQLite tramite `drift`.
- **Query Reattive**: Tutte le collezioni di dati sono esposte come stream reattivi tipizzati. I repository espongono le astrazioni del dominio (`CategoryRepository`, `ExpenseRepository`, `IncomeRepository`, `UserProfileRepository`, `SyncMetadataRepository`).
- **Aggregazioni nel Dominio (Decisione D6)**: La persistenza gestisce la memorizzazione atomica e le query filtrate (start/end date, stati attivi), mentre i calcoli di aggregazione finanziaria (equivalenti mensili, ripartizione per categoria, esposizione per tag, Safe to Spend via `MonthlyFinancialSummary`) risiedono nelle estensioni e nei servizi puri di `alnetto_domain`. Ciò garantisce che le regole contabili (arrotondamento `halfUp` sui centesimi, gestione spese in pausa, anni bisestili) non vengano duplicate in dialetto SQL, prevenendo divergenze di calcolo.
- **Facade Pubblica (`AlNettoDataStore`)**: Il pacchetto `alnetto_data` espone una singola facciata pubblica `AlNettoDataStore`, costruibile tramite:
  - `AlNettoDataStore.fromExecutor(QueryExecutor executor)` per la connessione di produzione al file SQLite su disco.
  - `AlNettoDataStore.inMemory()` per test d'integrazione, smoke test e widget preview in totale isolamento.
  La facciata incapsula il database interno `AppDatabase` e ne gestisce il ciclo di vita atomico tramite `close()`. Espone i repository fortemente tipizzati: `categories`, `expenses`, `incomes`, `userProfiles` e `syncMetadata`.
- **Composition Root & Privacy dei Dati**: In `apps/alnetto/lib/app/bootstrap.dart`, l'esecutore Drift viene inizializzato tramite `driftDatabase(name: 'alnetto')`, che posiziona il database nella sandbox privata dell'applicazione su Android. Il file manifest disabilita esplicitamente l'Auto Backup di sistema (`android:allowBackup="false"`), garantendo che i dati finanziari in modalità Guest non vengano caricati in chiaro su Google Drive senza il consenso dell'utente. L'iniezione dei repository nell'albero dei widget avviene tramite Riverpod nel `ProviderScope`.
- **Single Source of Truth dello Schema (`schema.dbml`)**:
  Il file [`packages/alnetto_data/schema.dbml`](../packages/alnetto_data/schema.dbml) (in formato standard DBML) è la **Single Source of Truth (SSOT)** dell'intero schema relazionale di AlNetto (tabelle, colonne, vincoli, indici, chiavi esterne e regole `ON DELETE`).
  **Regola Tassativa**: Qualsiasi modifica, aggiunta o migrazione dello schema del database DEVE essere prima formalizzata e aggiornata in `schema.dbml` e solo successivamente implementata nelle tabelle Drift o nelle strategie di migrazione.
- **Migrazioni Testate ed Evoluzione dello Schema (v1 $\rightarrow$ v10)**:
  Lo schema del database è versionato e protetto da snapshot storici (`packages/alnetto_data/drift_schemas/`). Ogni nuova migrazione è validata da test automatizzati che verificano la trasformazione dei dati tra versioni successive dello schema (`test/database/schema_migration_test.dart`).
  
  Cronologia evolutiva delle versioni di schema:
  - **v1**: Schema iniziale (`categories`, `expenses`, `expense_categories`, `budgets`).
  - **v2**: Creazione della tabella `user_profiles` per le impostazioni utente e preferenze.
  - **v3**: Notifiche e promemoria con aggiunta delle colonne `notifications_enabled`, `reminder_days_before`, `reminder_hour`, `reminder_minute` su `user_profiles` e `reminder_enabled` su `expenses`.
  - **v4**: Stipendio base persistito con colonna `base_monthly_income_minor_units` su `user_profiles` e creazione della nuova tabella `monthly_income_overrides` (con indice `uniq_income_override_year_month`) per supportare stipendi variabili mese per mese.
  - **v5**: Visibilità flessibile dei pilastri con la colonna `is_hidden` (DEFAULT 0) su `categories` e preferenza di prospettiva Dashboard persistita (`dashboard_display_mode` su `user_profiles`).
  - **v6**: Gestione spese e utenze a importo flottante con `is_variable_amount` (DEFAULT 0), `last_billed_amount_minor_units` e `last_billed_date` su `expenses`. Parità garantita in backup JSON e Firestore cloud sync.
  - **v7**: Ciclo di vita contrattuale e integrità temporale con la colonna `previous_expense_id` (e indice `idx_expenses_previous_expense_id`) su `expenses` e la nuova tabella `expense_pause_intervals` (con indice `idx_pause_intervals_expense_id`). Parità garantita in backup JSON e Firestore cloud sync.
  - **v8**: Bonifica radicale del debito legacy con eliminazione definitiva della tabella `budgets` e dei relativi indici a favore del modello unificato basato su `MonthlyIncome` e "Al Netto per te".
  - **v9**: Valuta dello stipendio base (`base_monthly_income_currency_code`, DEFAULT `'EUR'`), consensi GDPR tri-state (`analytics_consent`, `crashlytics_consent`) su `user_profiles`, e nuova tabella `sync_tombstones` (con indice `idx_sync_tombstones_deleted_at`) per il tracciamento deterministico delle eliminazioni offline nel Cloud Sync LWW.
  - **v10**: Icona spesa opzionale (`icon_key` nullable, `'none'` per disabilitare l'auto-rilevamento, `null` = auto) su `expenses` e finestra temporale delle prossime scadenze in Dashboard (`upcoming_window_days`, DEFAULT `7`, `CHECK 1..90`) su `user_profiles`. Parità garantita in backup JSON, Firestore cloud sync e `firestore.rules`.

  **Procedura operativa per future migrazioni (vN $\rightarrow$ vN+1)**:
  1. **SSOT Update**: Aggiornare [`schema.dbml`](../packages/alnetto_data/schema.dbml) con le nuove tabelle, colonne, indici o vincoli.
  2. **Tabelle Drift**: Aggiornare o creare le classi `Table` corrispondenti in `packages/alnetto_data/lib/src/database/tables/`.
  3. **Incremento Versione**: Incrementare `schemaVersion` in [`AppDatabase`](../packages/alnetto_data/lib/src/database/app_database.dart).
  4. **Snapshot dello Schema**: Eseguire il dump della nuova versione:
     ```bash
     dart run drift_dev schema dump lib/src/database/app_database.dart drift_schemas/drift_schema_v<N+1>.json
     ```
  5. **Passaggi di Migrazione (`stepByStep`)**: Eseguire la generazione dei passi di migrazione:
     ```bash
     dart run drift_dev schema steps drift_schemas/ lib/src/database/schema_versions.dart
     ```
     e implementare i passaggi operativi di trasformazione dati/colonne richiesti per il passaggio da vN a vN+1.
  6. **Helper di Test di Migrazione**: Rigenerare gli helper di test:
     ```bash
     dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
     ```
  7. **Test di Validazione & Integrità Dati**: Aggiungere i test in [`schema_migration_test.dart`](../packages/alnetto_data/test/database/schema_migration_test.dart) verificando sia la corrispondenza dello schema (`verifier.migrateAndValidate(db, N+1)`) sia l'integrità dei dati pre-esistenti (`testWithDataIntegrity`).
- **Rappresentazione Temporale, Valuta e Transazioni**:
  - I valori monetari sono persistiti categoricamente come numeri interi rappresentanti centesimi (`cents`) e ogni importo persistito porta sempre il proprio `currency_code` (vietato forzare `Currency.eur` nei mapper). Vietato l'uso di `double`.
  - Le scritture composite avvengono sempre in transazioni atomiche (`_db.transaction` / `runInTransaction`), i commit Firestore `WriteBatch` sono chunked (<= 400 operazioni) e la deserializzazione remota isola eventuali record malformati per singolo documento.
  - Le date e i timestamp sono memorizzati in formato ISO-8601 o epoch UTC, con fuso orario chiaramente definito.
- **Preferenze Applicative Semplici**: Gestite tramite archiviazione asincrona delle preferenze di sistema, con chiavi definite come costanti o enum strongly-typed (nessuna stringa letterale dispersa nel codice).
- **Backup Manuale Privacy-First e Cloud Sync Parity**:
  - **Backup JSON v2**: L'archivio di backup include la serializzazione completa di profili utente (`UserProfileBackupDto`), stipendio base, modalità display preferita, override mensili (`MonthlyIncomeOverrideBackupDto`), categorie primarie e secondarie (con stato `isHidden`), spese ricorrenti (incluse utenze flottanti e quote contrattuali) e intervalli di sospensione temporanea.
  - **Cloud Sync Parity (Firestore)**: La sincronizzazione remota per utenti autenticati riflette specularmente tutte le entità locali: collezioni per profili utente, categorie (con sincronizzazione bidirezionale di `is_hidden`) e sub-collezione `income_overrides` indicizzata per chiave canonica `YYYY-MM`. La risoluzione dei conflitti adotta vero Last-Write-Wins basato su `updated_at` reale persistito e tabella locale `sync_tombstones` (prevenzione resurrezione record eliminati offline), con push esclusivamente delta, commit Firestore chunked (≤ 400 operazioni per `WriteBatch`) e applicazione inbound atomica dentro `runInTransaction`.

### 6.1 Tassonomia a 8 Pilastri e Visibilità Flessibile

L'architettura distingue categoricamente le **Categorie Primarie** (i pilastri di sistema) dai **Tag Secondari**:
- **8 Pilastri di Sistema**: Rappresentano la natura contrattuale del flusso finanziario (*Abbonamenti, Assicurazioni, Canoni, Finanziamenti, Rateizzazioni, Rette, Tributi, Utenze*). Sono costanti canoniche del dominio, memorizzate e visualizzate in rigoroso **ordine alfabetico**.
- **Immutabilità Strutturale Garantita a Doppio Livello**:
  1. *Livello UI*: Le categorie primarie espongono badge informativo e sottotitolo esplicativo; i controlli di modifica ed eliminazione sono inibiti.
  2. *Livello Repository/Dominio*: Qualsiasi tentativo programmatico di eliminare o alterare nome o natura di un pilastro di sistema solleva un `SystemCategoryImmutableFailure`.
- **Visibilità Flessibile dei Pilastri (`isHidden`)**:
  - Gli utenti possono nascondere uno o più pilastri non pertinenti alla propria gestione (es. chi non ha *Rateizzazioni* o *Rette*) tramite le azioni `hideCategory` e `unhideCategory`.
  - **Regola di Integrità Minima**: È vietato nascondere tutti gli 8 pilastri contemporaneamente; il sistema solleva `CategoryCannotBeHiddenFailure` se l'utente tenta di nascondere l'ultimo pilastro attivo rimasto.
  - I pilastri nascosti sono automaticamente esclusi dai selettori del form di spesa e dai motori di categorizzazione/autofill (`includeHidden: false`), rimanendo visibili nella schermata di gestione categorie per eventuale ripristino.
- **Seeding e Migrazione Idempotente**: `ensureDefaultCategoriesSeeded` verifica la presenza di ciascuno degli 8 pilastri all'avvio, garantendo che sia le nuove installazioni sia gli upgrade da versioni precedenti abbiano sempre disponibili tutti gli 8 pilastri senza alterare i dati, i tag o lo stato di visibilità preesistente.

---

## 7. Strategia di Gestione degli Errori

- **Tipizzazione Rigorosa dei Fallimenti**: Gli errori applicativi sono modellati come una gerarchia chiusa di tipi (`sealed class AppFailure`). È severamente vietato propagare o mappare errori tramite stringhe arbitrarie.
- **Traduzione Esaustiva**: La conversione di un fallimento in messaggio utente localizzato avviene tramite pattern matching esaustivo. Il compilatore deve segnalare un errore qualora un nuovo tipo di fallimento non venga tradotto.
- **Confinamento delle Eccezioni**: Le eccezioni tecniche (es. errori di I/O o del database) vengono intercettate ai confini del data layer e incapsulate nei corrispondenti fallimenti di dominio prima di risalire verso l'applicazione.
- **Logging Controllato**: I messaggi di diagnostica passano attraverso un'astrazione di logger con adapter configurabile. Le chiamate dirette a metodi di stampa standard a console sono vietate e bloccate dall'analyzer.
- **Gestione Centralizzata dei Crash**: Cattura centralizzata degli errori non gestiti a livello di piattaforma e framework. Il crash reporting (Firebase Crashlytics) è disabilitato di default al boot e strettamente opt-in (vedi §9).

---

## 8. Privacy, Guest Mode e Sincronizzazione Multi-Dispositivo

L'architettura sposa un paradigma **Local-First con Cloud Sync opzionale**:

### 8.1 Guest Mode (Comportamento Predefinito)
- **Zero Barriere d'Accesso**: L'utente può utilizzare tutte le funzionalità dell'app senza dover creare un account o effettuare il login.
- **Confidenzialità Totale**: In Guest Mode nessun dato finanziario viaggia o viene memorizzato su server esterni; il database SQLite locale (`drift`) rappresenta la fonte di verità esclusiva.
- **Backup ed Export Manuali**: L'utente ha sempre il pieno controllo dei propri dati tramite esportazione e importazione in formati standard aperti (JSON, CSV ed Excel nativo `.xlsx`).

### 8.2 Sincronizzazione Multi-Device Opzionale (Google SSO & Cloud Sync)
- **Attivazione su Scelta Esplicita**: Gli utenti che necessitano di sincronizzazione in tempo reale tra più device (es. smartphone e tablet) o di backup cloud continuativo possono effettuare l'accesso tramite **Google Sign-In (Google SSO)**.
- **Persistenza Cloud Protetta**: La sincronizzazione remota si appoggia a Cloud Firestore, protetto da [`firestore.rules`](../firestore.rules) con ownership `request.auth.uid == userId`, sottocollezioni esplicite (`expenses`, `categories`, `income_overrides`) validate su chiavi ammesse (`hasOnly`), tipi e dimensioni, `tier` protetto lato server e `/pro_waitlist/{userId}` vincolato a `request.auth.token.email`.
- **Architettura Offline-First**: Anche con la sincronizzazione abilitata, la UI interagisce sempre primariamente con la replica locale, sincronizzando i delta in background tramite `AutoCloudSyncCoordinator` (listener su spese, categorie, `income_overrides`, `baseMonthlyIncome` e preferenze profilo sincronizzate con diff su contenuto `listEquals` e soppressione dell'eco post-sync) quando la connettività è disponibile.
- **Conformità GDPR e Trasparenza**: Garantita la funzione di cancellazione immediata di account e dati remoti ("diritto all'oblio") e la portabilità dei dati: `ProfileController` serializza l'eliminazione drenando eventuali sync in corso, cancella dati cloud e account Firebase/OAuth, pulisce SQLite (`clearLocalData = true` di default), notifiche, snapshot Home Widget e `SharedPreferences`, e invalida tutti i controller finanziari/impostazioni. Ogni wipe completo dei dati locali (`clearLocalData`, `unlinkGoogleAccount(clearLocalData: true)`, `deleteAccountAndData`) svuota tutti gli storage ausiliari e riporta la sessione a `UnauthenticatedAuthState` (`/welcome`). La persistenza locale della sessione usa `SecureAuthStorage` cifrato tramite `flutter_secure_storage`, con un unico punto d'ingresso SSO Google in `ProfileController` (`FirebaseAuthService` con supporto `serverClientId`).

### 8.3 Asset Offline
Font e risorse grafiche sono sempre incorporati localmente nel pacchetto applicativo, garantendo rendering istantaneo a prescindere dallo stato della connessione.

---

## 9. Infrastruttura Cloud e Diagnostica (Firebase)

L'infrastruttura cloud di base è dedicata al monitoraggio della salute dell'app, alla prevenzione delle regressioni e alla verifica crittografica dell'integrità del binario, con predisposizione all'autenticazione (Google SSO) e sincronizzazione remota (Firestore) per gli utenti che attivano il cross-sync:

### 9.1 Bootstrap Applicativo (`apps/alnetto/lib/app/bootstrap.dart`)
L'inizializzazione dei servizi avviene prima del montaggio della gerarchia dei widget (`runApp`), mantenendo disabilitata la raccolta di Crashlytics e Analytics fino alla lettura del consenso utente gestito da `TelemetryConsentCoordinator` (route dichiarativa `/privacy-consent` con `PrivacyConsentScreen` post-onboarding per utenti Guest e autenticati, e toggle revocabili in `SettingsPrivacyCard`):
```dart
Future<void> bootstrap({bool enableTelemetry = true}) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (enableTelemetry) {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await _configureAppCheck();
    await _configureCrashlytics(); // disabled until user consent
    await _configureAnalytics();   // disabled until user consent
  }
}
```

### 9.2 Comportamento Differenziato (Release vs Debug)
Per garantire la massima sicurezza e affidabilità in produzione e un'esperienza immediata e priva di attriti o errori bloccanti in fase di sviluppo locale:

| Servizio | In Release (`!kDebugMode`) | In Debug (`kDebugMode`) |
| :--- | :--- | :--- |
| **Crashlytics** | **Opt-in (Disabilitato di default al boot)**: spento in `AndroidManifest.xml` e `bootstrap.dart`; gli handler fatali vengono collegati ma restano inerti finché l'utente non esprime consenso (`crashlytics_consent == true` in `user_profiles`). | **Disabilitato**: previene l'inquinamento dei log di produzione e stampa gli stack trace in console locale. |
| **App Check** | **Play Integrity**: verifica crittografica dell'integrità del binario tramite Google Play Integrity API. | **Debug Provider**: utilizza `AndroidDebugProvider()` per consentire esecuzioni locali su emulatore e device fisici di sviluppo senza falsi positivi. |
| **Analytics** | **Opt-in (Disabilitato di default al boot)**: spento in `AndroidManifest.xml` (`AD_ID` rimosso) e `bootstrap.dart`; attivato solo con consenso esplicito (`analytics_consent == true`, che implica `crashlytics_consent == true`). | **Disabilitato**: previene la corruzione delle metriche di utilizzo con le sessioni di test dello sviluppatore. |

### 9.3 Garanzie di Privacy nei Log
È severamente proibito trasmettere informazioni di identificazione personale (PII) o dati finanziari (valori monetari, descrizioni delle spese, bilanci) nei parametri personalizzati di Crashlytics o negli eventi di Analytics.

---

## 10. Architettura di Categorizzazione Intelligente (Smart Categorization a Cascata)

Per eliminare l'attrito di inserimento manuale delle categorie e dei tag secondari, AlNetto adotta un'architettura **Ibrida a Cascata (Tiered Hybrid Engine)** che unisce determinismo locale immediato e intelligenza artificiale remota:

```text
[ Titolo Spesa (es. "Abbonamento Spotify") ]
                     │
                     ▼
       [ Tier 1: Memoria Storica Utente ] ──── (Match 100%) ───► [ Assegnazione Istantanea 0ms ]
                     │ (Nessun match)
                     ▼
       [ Tier 2: Dizionario Semantico Locale IT ] ─ (Match ≥85%) ─► [ Suggerimento Istantaneo 0ms ]
                     │ (Nessun match o confidenza bassa)
                     ▼
       [ Tier 3: Cloud AI (Gemini Flash) ] ────► Connessione Online?
                     │                                │
                     ├────── (Sì: Online) ────────────┴──► [ Suggerimento Predittivo Remoto (JSON) ]
                     │
                     └────── (No o Offline) ──────────────► [ Fallback Silenzioso sul Pilastro ]
```

### 10.1 Scelta Architetturale sui Modelli Locali (AICore)
- **Scelta definitiva**: Google AICore (Gemini Nano on-device su Android) è **completamente escluso**.
- **Motivazione tecnica**: L'assenza di plugin ufficiali per Flutter, l'accesso limitato e le restrizioni hardware (limitato a una minoranza di dispositivi flagship recenti, tagliando fuori la gran parte dei device Android in circolazione) ne precludono l'uso affidabile in un'applicazione di produzione.

### 10.2 I Tre Livelli della Cascata
1. **Tier 1 — Memoria Storica Utente (Gratuito, Locale, 0ms)**:
   - Interroga le spese precedentemente memorizzate in SQLite (`Drift`) tramite indice dedicato (`idx_expenses_title`).
   - Se l'utente ha già catalogato in passato un titolo identico o strettamente correlato, propone istantaneamente l'abbinamento memorizzato con massima confidenza.
2. **Tier 2 — Tassonomia Semantica Locale Italiana (Gratuito, Locale, 0ms, 100% Offline)**:
   - Mappa statica incorporata nel codice applicativo (~20 KB) con oltre 300 pattern finanziari italiani (*Spotify, Netflix, Prime, Disney+, DAZN, Telepass, Enel, A2A, Iliad, TIM, Vodafone, TARI, Mutui, ecc.*).
   - Algoritmo deterministico con fuzzy-matching (normalizzazione, tokenizzazione, rimozione stop-words e score Jaro-Winkler $\ge 0.85$).
   - Risolve l'85-90% delle spese quotidiane a latenza zero e senza consumare rete o batteria.
3. **Tier 3 — Cloud AI con Firebase AI Logic (Esclusivo per Utenti Paganti / PRO)**:
   - Si attiva con debounce di **400ms** in `CascadingSmartCategorizer` (cancellando le digitazioni obsolete e il timer su `dispose()`) solo quando i Tier 1 e 2 non trovano un match sufficientemente solido.
   - **Infrastruttura Client-to-Cloud Sicura**: Implementato tramite `package:firebase_ai` (Firebase AI Logic SDK), eliminando qualsiasi API key statica nel binario APK/AAB e proteggendo gli endpoint con attestazione crittografica Firebase App Check (Google Play Integrity).
   - **Provider & Backend Flessibile**: Utilizza in modalità predefinita `FirebaseAI.agentPlatform(location: 'europe-west1')` (GEAP) per data residency UE e SLA enterprise, con possibilità di override tramite `--dart-define=FIREBASE_AI_BACKEND=...` / `FIREBASE_AI_LOCATION=...`.
   - **Riservato agli utenti con abbonamento PRO**: l'app invoca l'endpoint AI solo per utenti autenticati con sottoscrizione attiva.
   - **Privacy First**: Il titolo inviato viene sanitizzato preventivamente tramite `TitleSanitizer` (IBAN ISO 13616, carte, email, telefoni, Codice Fiscale, Partita IVA, importi e sequenze numeriche lunghe) prima dell'invio.
   - **Output Strutturato**: Gemini restituisce un payload JSON rigidamente validato (schema JSON con il pilastro primario e un array di massimo 3 tag secondari con relative `iconKey` e `colorKey`).
   - In caso di assenza di rete o timeout (`4s` per suggerimenti, `15s` per import tabellare), il sistema applica un fallback silenzioso senza interrompere il flusso utente.

### 10.3 Smart Autofill On-Device ed Esperienza Form Spesa
Per azzerare la frizione di inserimento manuale, la schermata di creazione/modifica spesa integra un meccanismo di **Smart Autofill On-Device reattivo**:
- **Pre-selezione Automatica 0ms**: Mentre l'utente digita il titolo della spesa, l'algoritmo euristico locale (Tier 1 e Tier 2) valuta la confidenza. Se lo score raggiunge o supera la soglia di confidenza ($\ge 0.80$), il corrispondente pilastro primario viene preselezionato istantaneamente.
- **Protezione della Scelta Esplicita dell'Utente (`hasUserManuallySelectedPrimaryCategory`)**: Se l'utente seleziona o tocca manualmente un pilastro differente, il form memorizza la preferenza esplicita e disabilita ulteriori sovrascritture automatiche da parte dell'autofill durante la digitazione successiva per quella sessione di inserimento.
- **Integrazione dei Tag Secondari con Badge Smart**: I tag suggeriti (sia dall'euristica on-device sia dall'AI remota) compaiono direttamente nella sezione dei tag secondari. I suggerimenti generati dall'AI sono contrassegnati da un'icona scintilla (*sparkle*) per differenziarli visivamente dai tag personalizzati già creati dall'utente.
- **Esclusione Rigorosa delle Categorie Nascoste**: Tutti i motori di categorizzazione e suggerimento operano filtrando a monte le categorie disabilitate dall'utente (`includeHidden: false`), garantendo che nessun pilastro nascosto venga proposto o autofillato.

### 10.4 Espansione del Dominio Icone (Material + Brand Icons)
Il dominio dei visual di categoria ([`AppCategoryVisuals`](../packages/alnetto_design_system/lib/src/theme/app_category_visuals.dart)) include una ricca dotazione di icone Material 3 e **icone vettoriali brandizzate** (*Spotify, Netflix, Amazon, Apple, Google, PayPal, DAZN, Telepass, banche, utilities, ecc.*), risolvendo le chiavi stringa con una gerarchia di fallback a due livelli: Brand specifico $\rightarrow$ Icona di categoria di dominio $\rightarrow$ Default generico.

### 10.5 Azzeramento della Frizione da Primo Inserimento
Nella schermata di creazione spesa, la sezione dei tag secondari è sempre attiva e consente:
- L'aggiunta immediata di nuovi tag tramite pulsante inline `+ Nuovo Tag` (senza dover abbandonare il form per recarsi nelle impostazioni).
- L'accettazione con un singolo tocco dei tag predittivi suggeriti dal motore di categorizzazione, con creazione automatica in background se non ancora presenti nel database.

---

## 11. Lifecycle Engagement & In-App Review (Google Play Core)

Il sistema di engagement e recensioni in-app modella un flusso deterministico, non invasivo e rispettoso della privacy dell'utente basato sulle API native Google Play In-App Review (`package:in_app_review`).

```mermaid
flowchart TD
    Trigger["Traguardo Raggiunto<br/>(5ª/10ª/25ª Spesa, Dashboard, Export Dati, Mese Safe to Spend)"] --> Policy{"ReviewEligibilityPolicy<br/>Valutazione Criteri"}
    Policy -- "hasManuallyRated == true" --> Muted["Inidoneo (Muto Permanente)"]
    Policy -- "Prompt Count >= 3" --> Cap["Inidoneo (Tetto Lifetime 3)"]
    Policy -- "Install Age < 2gg" --> Age["Inidoneo (Troppo Recente)"]
    Policy -- "Cooldown < 45gg" --> Cool["Inidoneo (In Cooldown)"]
    Policy -- "Milestone Già Completata" --> Done["Inidoneo (Single-Fire)"]
    Policy -- "Tutti i Criteri Rispettati" --> Eligible["Idoneo"]
    Eligible --> Avail{"InAppReview.isAvailable()"}
    Avail -- "Sì" --> Prompt["Google Play In-App Review Prompt"]
    Avail -- "No" --> Record["Salta senza bruciare il traguardo"]
    Prompt --> Save["Aggiorna EngagementMetrics<br/>(promptCount++, lastPromptedAt = now)"]
```

### 11.1 Componenti del Motore
1. **Dominio Puro (`features/engagement/domain/`)**:
   - `ReviewMilestone`: Enum fortemente tipizzato (`fifthExpenseSaved`, `tenthExpenseSaved`, `twentyFifthExpenseSaved`, `dashboardValueExperienced`, `safeToSpendMonthClose`, `cleanBackupExported`).
   - `EngagementMetrics`: Record immutabile dello storico utente (`firstOpenedAt`, `lastPromptedAt`, `promptCount`, `hasManuallyRated`, `completedMilestones`).
   - `ReviewEligibilityPolicy`: Motore di decisione puro e deterministico che valida le soglie anti-spam:
     - Ritardo minimo di utilizzo: almeno 2 giorni dalla prima apertura.
     - Cooldown tra prompt consecutivi: almeno 45 giorni.
     - Tetto massimo: al massimo 3 prompt automatici durante l'intera vita dell'installazione.
     - Muting permanente: disabilitazione irreversibile di tutti i prompt automatici se l'utente ha toccato *"Valuta sul Play Store"* nel Profilo.
2. **Infrastruttura (`features/engagement/infrastructure/`)**:
   - `InAppReviewService`: Contratto applicativo astratto esposto via Riverpod provider.
   - `PlatformInAppReviewService`: Implementazione concreta per Android Google Play Core con persistenza leggera su `SharedPreferences`.
   - `FakeInAppReviewService`: Test fake in-memory per test unitari e widget test deterministici.
3. **Punti di Integrazione & Trigger**:
   - **Menu Profilo**: `ProfileBottomSheet` invoca `openStoreListing()`, aprendo direttamente la scheda dello store e impostando `hasManuallyRated = true`.
   - **Salvataggio Spesa**: `ExpenseFormController` verifica la cardinalità totale delle spese al commit di una nuova voce invocando `checkExpenseMilestone` al 5°, 10° e 25° traguardo.
   - **Dashboard Utente di Ritorno**: `DashboardController` valuta `dashboardValueExperienced` quando un utente di ritorno apre la dashboard con almeno 3 spese attive e margine non in deficit (`ComfortableMargin` o `ConstrainedMargin`).
   - **Esportazione Dati**: `DataExportImportService` valuta `cleanBackupExported` alla generazione e condivisione di export dati reali (JSON, CSV, XLSX, esclusi i template vuoti).
   - **Chiusura Mese**: `DashboardController` valuta `safeToSpendMonthClose` a partire dal 25° giorno del mese in presenza di spese attive e margine confortevole (`ComfortableMargin`).
