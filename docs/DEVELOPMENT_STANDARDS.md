# Standard di Sviluppo e Qualità del Codice

Questo documento raccoglie gli standard di programmazione, le regole di analisi statica, le convenzioni di localizzazione e i requisiti di igiene del codice per il progetto **AlNetto**.

---

## 1. Analisi Statica e Formattazione

### 1.1 Configurazione di Riferimento
- L'analisi statica di tutto il workspace eredita le regole di **`very_good_analysis`**.
- La modalità strict del compilatore Dart è obbligatoriamente attiva:
  - `strict-casts`: vieta conversioni implicite e non sicure da tipo dinamico.
  - `strict-inference`: impedisce l'inferenza implicita di tipi `dynamic` su collezioni o parametri non tipizzati.
  - `strict-raw-types`: vieta l'uso di tipi generici senza parametri di tipo espliciti.

### 1.2 Regole di Rinforzo e Formatter
Oltre al ruleset base, sono attive regole bloccanti fondamentali per l'integrità del software e la coerenza del codice:
- **Larghezza di Pagina Centralizzata**: La formattazione è regolata da `formatter.page_width: 100`. La regola `lines_longer_than_80_chars` è disabilitata a favore di questa impostazione per prevenire spezzature innaturali e preservare la leggibilità degli alberi dei widget e dei commenti.
- Controllo obbligatorio di tutti i `Future` non attesi o scartati (`unawaited_futures`, `discarded_futures`).
- Verifica dell'uso sincrono del contesto grafico (`use_build_context_synchronously`).
- Chiusura obbligatoria di stream subscription e controller (`cancel_subscriptions`, `close_sinks`).
- Uso esclusivo di import di package (`always_use_package_imports`).
- Uso sistematico di costruttori costanti (`prefer_const_constructors`).
- Divieto di chiamate dinamiche a runtime (`avoid_dynamic_calls`).
- Rimozione di argomenti ridondanti che coincidono con i default (`avoid_redundant_argument_values`).
- Uso di widget ottimizzati per il rendering (`use_colored_box`, `use_decorated_box`).

### 1.3 Politica di Override dei Lint
- **Ogni regola disattivata deve avere una motivazione documentata**: Se un lint viene disabilitato in `analysis_options.yaml`, la riga deve essere preceduta da un commento chiaro che ne spiega la ragione tecnica.
- **Divieto di disattivazione indiscriminata**: È tassativamente vietato disattivare la regola che proibisce parametri posizionali booleani (`avoid_positional_boolean_parameters`), in modo da prevenire firme ambigue o anti-pattern (es. passare flag booleani per variare stili o temi).

### 1.4 Regole di Lint Personalizzate (`alnetto_lints`)
Il progetto include un auditore deterministico (`packages/alnetto_lints`) con **23 regole** che verificano i vincoli architetturali, di dominio, di test e del design system:
- **Design System & UI**: `no_hardcoded_colors`, `no_hardcoded_spacing_and_radii` (inclusi `SizedBox` spaziatore), `no_hardcoded_design_tokens`, `no_shrink_wrap_tap_target`, `no_hardcoded_text_literals`, `no_ad_hoc_input_borders`, `multiline_hint_max_lines`, `prefer_composition_over_helper_methods`, `adaptive_media_query`, `no_hardcoded_version_literals`, `enforce_preview_host_pattern`.
- **Dominio & Integrità Finanziaria**: `domain_purity_guard`, `no_double_for_money`, `no_manual_minor_units_division`, `no_direct_datetime_now`, `no_raw_expense_is_paused_in_logic`, `require_currency_formatter_locale`.
- **Stato, Tipizzazione, Produzione & Test**: `no_dynamic_types`, `no_leaf_widget_riverpod`, `no_mutable_controller_state`, `no_direct_firebase_telemetry_singleton`, `no_print_in_production`, `no_empty_test_groups`.

---

## 2. Lingua e Convenzioni di Codice

- **Codice, Commenti e Configurazioni Esclusivamente in Inglese**: Nomi di classi, metodi, variabili, commenti nel codice (inclusi file di configurazione come YAML, Gradle e script), commenti di documentazione, commit di git e messaggi di log devono essere redatti rigorosamente in lingua inglese.
- **Nomenclatura Orientata al Dominio (Divieto di Tassonomia Interna dei Lavori)**: È vietato inserire riferimenti alla suddivisione interna dei lavori o alla pianificazione (es. `batch`, `milestone`, `sprint`, `phase`, `iteration`, `step`, `epic`, `wave`, ticket ID) nei nomi di file, classi, funzioni, variabili, gruppi di test o commenti nel codice. Ogni file e simbolo deve essere nominato esclusivamente in base al concetto di dominio, alla feature o al comportamento implementato.
- **Testi per l'Utente nelle Risorse di Localizzazione**: Qualsiasi testo destinato all'utente finale deve risiedere nei file di localizzazione (ARB) e non nel codice sorgente Dart.
- **Costrutti Costanti**: Obbligo di applicare `const` ovunque il compilatore lo consenta.
- **Composizione contro Metodi Helper**: È vietata la proliferazione di metodi helper privati che restituiscono widget (es. `Widget _buildHeader()`). Si devono invece estrarre piccole classi private immutabili separate (`class _Header extends StatelessWidget`), garantendo rebuild ottimizzati e alberi dei widget leggibili.
- **Interrogazione delle Dimensioni dello Schermo**: Per layout adattivi, utilizzare sempre metodi mirati a estrarre la sola dimensione del contesto (es. `MediaQuery.sizeOf(context)`), evitando l'estrazione dell'intero oggetto di query che causerebbe ricostruzioni superflue a ogni evento di sistema.
- **Estensioni Ergonomiche su `BuildContext`**: Per evitare boilerplate ripetitivo di accesso al tema o alle localizzazioni, è incoraggiato l'uso delle estensioni tipizzate:
  - `context.colors` (`Theme.of(context).colorScheme`)
  - `context.text` (`Theme.of(context).textTheme`)
  - `context.semantic` (`Theme.of(context).extension<AppSemanticColors>()!`)
  - `context.isDark` (`Theme.of(context).brightness == Brightness.dark`)
  - `context.l10n` (`AppLocalizations.of(context)`)

---

## 3. Standard di Localizzazione (`l10n`)

### 3.1 Configurazione del Generatore
- **Lingua Primaria di Riferimento**: Italiano (`app_it.arb`), in quanto mercato di riferimento primario del prodotto.
- **Lingua Secondaria**: Inglese (`app_en.arb`).
- **Attributi Obbligatori**: Configurazione del generatore impostata per **fallire la compilazione** qualora manchino i metadati associati a una chiave (`required-resource-attributes: true`).
- **Getter Non Nullabili**: I getter generati per i testi localizzati sono non-nullabili, eliminando la necessità di fallback difensivi nel codice di presentazione.

### 3.2 Convenzioni per le Risorse ARB
- **Descrizione Obbligatoria (`@key.description`)**: Ogni chiave deve spiegare in modo esaustivo dove compare il testo e qual è il suo contesto operativo per guidare traduttori e sviluppatori.
- **Placeholder Tipizzati**: Tutti i segnaposto devono dichiarare esplicitamente il tipo di dato e includere un esempio concreto (es. tipo intero con esempio "3").
- **Prefisso per Feature**: Le chiavi seguono la convenzione camelCase con prefisso identificativo della feature o dell'ambito comune (es. `expenseFormAmountLabel`, `budgetSummaryTitle`, `commonConfirm`).
- **Plurali e Varianti ICU**: I conteggi e le forme plurali devono essere modellati con la sintassi ICU standard (nessuna concatenazione manuale di stringhe o logica di singolare/plurale cablata nel codice).
- **Importi Pre-formattati**: Gli importi monetari non vengono manipolati o formattati all'interno delle stringhe ARB; il placeholder riceve una stringa già debitamente formattata dallo strato di presentazione.

### 3.3 Strumenti di Validazione (`tool/arb_tool.dart`)
La manutenzione delle traduzioni è supportata da uno script automatico integrato nei controlli pre-commit e nella CI:
- **Ordinamento (`sort`)**: Ordina alfabeticamente le chiavi in modo deterministico, mantenendo coerenti i file e puliti i diff di git.
- **Verifica (`check`)**: Restituisce codice di errore bloccante se un file ARB non risulta ordinato.
- **Validazione Completa (`validate`)**: Restituisce codice di errore bloccante se:
  - Manca la descrizione per una chiave.
  - Un placeholder è privo di tipo o esempio.
  - Esistono discrepanze tra le chiavi presenti nelle diverse lingue supportate.
  - Sono presenti metadati orfani.

---

## 4. Standard di Navigazione

- **Rotte Tipizzate**: Tutta la navigazione applicativa è gestita tramite route dichiarative e tipizzate (`go_router` con generazione automatica). Sono vietate conversioni generiche di argomenti non controllate.
- **Parametri Basati su ID Tipizzati**: Il passaggio di informazioni tra schermate avviene tramite identificatori tipizzati (es. `ExpenseId`), mai passando oggetti di dominio interi o strutture dati complesse nell'URL.
- **Gestione Schermata di Errore (404)**: La schermata presentata per rotte inesistenti o parametri non validi è interamente localizzata e utilizza i componenti standard del design system.

---

## 5. Standard di Telemetria e Privacy dei Dati

- **Privacy Finanziaria nei Log**: È severamente vietato inviare a Firebase Crashlytics o Firebase Analytics qualsiasi dato riconducibile a importi monetari, categorie create dall'utente, nomi di fornitori, note di spesa o identificatori personali (PII).
- **Testabilità e Isolamento**: I componenti della UI e le logiche di dominio non devono invocare direttamente i singleton di Firebase (`FirebaseCrashlytics.instance`, ecc.). L'inizializzazione risiede unicamente nel bootstrap applicativo (`apps/alnetto/lib/app/bootstrap.dart`). Nelle suite di test e nelle anteprime visive (`@AlNettoPreview`), l'app deve funzionare senza dipendere da servizi nativi di Google.
- **Segnalazione di Errori Controllata**: Gli errori previsti di logica di dominio (es. violazione di vincoli di budget o formati non validi) sono modellati come tipi algebrici del dominio (`AppFailure`) e non devono essere registrati come eccezioni fatali su Crashlytics. Crashlytics deve ricevere unicamente crash nativi, eccezioni asincrone impreviste ed errori di framework non intercettati.
- **Determinismo degli Identificatori**: È vietato usare `.hashCode` per generare ID persistenti o ID di notifica (poiché non deterministico tra esecuzioni della VM Dart); utilizzare hash deterministici come FNV-1a a 31 bit.
- **Privacy, Data Residency & AI Hygiene**: Firestore e Firebase AI (GEAP) operano con data residency UE (`europe-west1`) di default; ogni input verso servizi AI deve passare attraverso sanitizzazione PII (`TitleSanitizer`) e debounce; i dati di sessione e autenticazione sono persistiti esclusivamente su storage cifrato (`flutter_secure_storage`).

---

## 6. Limiti Dimensionali dei File e Tooling Automatizzato (`tool/file_limits_tool.dart`)

Per preservare la leggibilità, l'atomicità architetturale e la manutenibilità del codice nel tempo, sono imposti tetti dimensionali rigorosi:
- **File di Widget UI**: **massimo 250 righe**. Se un componente supera questa soglia, i sotto-widget devono essere estratti in widget dedicati privati o di package.
- **Qualsiasi Altro File del Progetto**: **massimo 400 righe** (controller, servizi, repository, entità, test, script).

La conformità è garantita da uno script dedicato:
- **`dart run tool/file_limits_tool.dart check`**: Scansiona ricorsivamente tutti i sorgenti Dart (`.dart`) e Kotlin (`.kt`) del workspace (escludendo i file generati `.g.dart`, `.freezed.dart`, `.drift.dart`, ecc.) e termina con codice di errore bloccante (`exit code 1`) in caso di violazioni.
- **`dart run tool/file_limits_tool.dart report`**: Genera un prospetto informativo sui file più lunghi del workspace con metrica del tasso di occupazione rispetto ai massimali.
Lo script è invocato tassativamente dal git hook di pre-commit e verificato in CI.
