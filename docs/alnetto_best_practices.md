# AlNetto: Best Practices

> **AlNetto** è un'app Flutter per tenere sotto controllo le spese ricorrenti rispetto a un budget. Tutto viene inserito a mano, funziona offline e non ha integrazioni bancarie né API di terze parti.
>
> Toolchain di riferimento: **Flutter 3.47.x / Dart 3.13.x**.
>
> Le regole vengono dall'[analisi di tax_code_flutter](file:///C:/Users/Tommaso/.gemini/antigravity-ide/brain/700dc470-98d2-4b5a-a8da-b9788e6f2988/tax_code_flutter_analysis.md) (🟢 = pregio da conservare, 🔧 = difetto da correggere), più alcune pratiche moderne che il progetto originale non usava (🆕).

---

## 0. Principi guida

Ogni regola di questo documento si riduce a una di queste cinque idee:

| Principio | In pratica, in Flutter |
|---|---|
| **Clean Code** | Nomi espliciti, funzioni brevi, un widget pubblico per file, nessun numero o stringa "magici" |
| **SOLID** | *S*: un widget presenta, un notifier coordina, un repository persiste. *O*: estendere con composizione e `ThemeExtension`. *L/I*: interfacce piccole (`abstract interface class`). *D*: il dominio non conosce Flutter né il database |
| **DRY** | Un solo builder per il tema, un solo composition root, fixture condivise tra test e preview |
| **YAGNI** | Niente sync cloud, auth o analytics finché non servono davvero. Interfacce **solo** dove serve un punto di sostituzione (test o più implementazioni) |
| **KISS** | Preferire le API standard del framework a pacchetti "magici". Una dipendenza in più è un costo |

> [!IMPORTANT]
> **Le regole vanno fatte rispettare dagli strumenti, non dalla memoria.** Il difetto principale di tax_code_flutter era proprio questo: buone convenzioni (ARB con description, niente stili hardcoded, preview allineate) che però nessuno strumento controllava. Ogni regola qui sotto indica *come* verificarla: lint, script, test o CI.

---

## 1. Repository e pubspec centralizzato (pub workspace) 🔧

### 1.1 Struttura

```
alnetto/
├── pubspec.yaml                  # workspace root: SDK, dev tooling condiviso
├── pubspec.lock                  # UNICO lockfile, versionato in git
├── analysis_options.yaml         # regole condivise da tutti i package
├── AGENTS.md                     # regole per gli agenti AI (vedi §15)
├── .github/workflows/ci.yaml
├── tool/                         # script Dart di manutenzione
│   ├── arb_tool.dart             # sort + check + validate degli ARB
│   └── hooks/pre-commit
├── apps/
│   └── alnetto/                  # app Flutter (presentation + composition root)
└── packages/
    ├── alnetto_domain/           # PURO Dart: entity, value object, regole di budget
    ├── alnetto_data/             # persistenza (drift), mapper DTO ↔ entity
    └── alnetto_design_system/    # token, tema, componenti UI, wrapper per le preview
```

> [!TIP]
> La separazione in package non è burocrazia: è il modo più economico per **far rispettare la direzione delle dipendenze**. Se `alnetto_domain` non dichiara `flutter` nel suo pubspec, nessuno può importare `material_ui` nel dominio, perché il codice semplicemente non compila. Seguendo YAGNI, non creare altri package finché non ce n'è un bisogno reale.

### 1.2 Pubspec root

```yaml
# pubspec.yaml (root)
name: alnetto_workspace
publish_to: none

environment:
  sdk: ^3.13.0

workspace:
  - apps/alnetto
  - packages/alnetto_domain
  - packages/alnetto_data
  - packages/alnetto_design_system

dev_dependencies:
  very_good_analysis: ^<ultima>
```

### 1.3 Pubspec di un package

```yaml
# packages/alnetto_domain/pubspec.yaml
name: alnetto_domain
publish_to: none
resolution: workspace          # ← usa il lockfile e la risoluzione del root

environment:
  sdk: ^3.13.0

dependencies:
  meta: ^<ultima>
  # NIENTE flutter qui: il dominio è puro Dart

dev_dependencies:
  test: ^<ultima>
```

### 1.4 Regole
- 🔧 **Il `pubspec.lock` va versionato.** Per un'app è obbligatorio, altrimenti le build non sono riproducibili.
- 🔧 Una sola `flutter pub get` dalla root risolve tutto il workspace.
- Le versioni di SDK e Flutter (`flutter: ">=3.47.0"` nell'app) devono coincidere con README e CI. **Una sola fonte di verità**: in tax_code_flutter il README diceva 3.22 mentre il codice richiedeva 3.47.
- 🟢 Raggruppa le dipendenze per categoria, con un commento per ciascun gruppo.
- Prima di aggiungere una dipendenza, rispondi a tre domande: *lo fa già l'SDK? è mantenuta (pub points, ultimo rilascio)? quante dipendenze transitive porta?*
- Fai girare `dart pub outdated` ogni mese, oppure attiva Dependabot per l'ecosistema `pub`.

---

## 2. Analisi statica e formattazione 🟢🆕

### 2.1 `analysis_options.yaml` (root)

```yaml
include: package:very_good_analysis/analysis_options.yaml

formatter:
  page_width: 100            # unico riferimento per la larghezza delle righe
  trailing_commas: preserve

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    missing_required_param: error
    missing_return: error
    todo: ignore
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
    - "**/l10n/generated/**"

linter:
  rules:
    # --- Override pragmatici (OGNI riga deve avere un motivo) ---
    public_member_api_docs: false        # app, non libreria; documentiamo solo le API dei package
    lines_longer_than_80_chars: false    # la larghezza la gestisce `formatter.page_width`
    sort_pub_dependencies: false         # le dipendenze sono raggruppate per categoria

    # --- Rinforzi oltre VGA ---
    unawaited_futures: true
    discarded_futures: true
    use_build_context_synchronously: true
    cancel_subscriptions: true
    close_sinks: true
    always_use_package_imports: true
    avoid_redundant_argument_values: true
    use_colored_box: true
    use_decorated_box: true
    prefer_const_constructors: true
    avoid_dynamic_calls: true
```

### 2.2 Regole
- 🟢 **Ogni regola disattivata ha un commento che spiega perché.** Se manca il commento, la PR viene rifiutata.
- 🔧 **Non disattivare `avoid_positional_boolean_parameters`.** Era proprio quello che permetteva `shadowCard(bool isDark)`.
- In CI: `dart format --output=none --set-exit-if-changed .` e `flutter analyze --fatal-infos --fatal-warnings`.
- `dart fix --apply` prima di ogni PR, per applicare le correzioni automatiche dei lint.

### 2.3 🆕 Lint custom per far rispettare il design system
Dart 3.10+ supporta i **plugin dell'analyzer** in modo nativo (`analysis_server_plugin`). Crea un piccolo package `packages/alnetto_lints` con regole su misura:

| Regola | Vieta | Eccezione |
|---|---|---|
| `no_hardcoded_color` | `Color(0x…)`, `Colors.*` | dentro `alnetto_design_system/lib/src/tokens/` |
| `no_hardcoded_spacing` | `EdgeInsets.*(<numero>)`, `SizedBox(height/width: <numero>)` | token e `0` |
| `no_hardcoded_radius` | `Radius.circular(<numero>)` | token |
| `no_hardcoded_text` | `Text('…')` con letterale | test, preview con dati di fixture |
| `no_font_size_literal` | `fontSize: <numero>` | tipografia del design system |

```yaml
# analysis_options.yaml
plugins:
  alnetto_lints:
    path: packages/alnetto_lints
```

> [!NOTE]
> Così la regola "niente stili hardcoded" diventa un **errore in IDE e in CI**. Per confronto, in tax_code_flutter ho contato 138 `SizedBox`, 91 `Radius.circular` e 63 `EdgeInsets` con valori letterali.

---

## 3. Architettura

### 3.1 Layer e direzione delle dipendenze

```mermaid
graph TD
  P["Presentation (apps/alnetto) - widget, screen, notifier"] --> A["Application - use case / notifier"]
  A --> D["Domain (alnetto_domain) - entity, value object, regole pure"]
  DATA["Data (alnetto_data) - drift, DTO, mapper"] --> D
  P --> DS["Design System (alnetto_design_system)"]
  CR["Composition root (main.dart + providers)"] --> DATA
  CR --> P
```

- Il **dominio** non importa nulla: niente Flutter, niente drift, niente intl per la UI.
- Il **data layer** implementa le interfacce del dominio (`ExpenseRepository`).
- Lo **strato di presentazione** dipende dalle interfacce, mai dalle implementazioni concrete. Le implementazioni vengono collegate solo nel composition root.

### 3.2 Cartelle feature-first dentro l'app

```
apps/alnetto/lib/
├── app/                    # AlNettoApp, router, composition root
├── features/
│   ├── expenses/
│   │   ├── application/    # notifier, stati
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   ├── widgets/
│   │   │   └── previews/
│   ├── budget/
│   └── settings/
└── l10n/
```

### 3.3 Regole
- 🔧 **Usa `abstract interface class ExpenseRepository` e `DriftExpenseRepository`, senza suffissi `*Abstract`.**
- 🟢 Ogni plugin di piattaforma (share, file picker, notifiche locali) sta dietro un **adapter** con un'interfaccia minima, come `ShareAdapter`.
- 🔧 Crea un'interfaccia **solo** quando serve sostituire l'implementazione (test o più varianti). Una classe pura senza I/O non ha bisogno di interfaccia (YAGNI).
- 🔧 **Un solo composition root.** Test e preview ne sovrascrivono pezzi, non lo ricopiano (vedi §5).
- Usa i class modifier sempre: `final class` per le classi concrete, `sealed` per le gerarchie chiuse, `abstract final class` per i contenitori di costanti.
- Limiti: **≤ 250 righe per file di widget** e **≤ 400 per qualsiasi file**. Oltre, si estraggono sotto-widget. In tax_code_flutter 8 file superavano le 400 righe.

---

## 4. Dominio di AlNetto 🆕

### 4.1 Mai usare `double` per i soldi

```dart
/// Importo monetario in unità minori (centesimi). Immutabile, a costo zero a runtime.
extension type const Money._(int cents) implements Comparable<Money> {
  const Money.cents(int cents) : this._(cents);
  static const Money zero = Money._(0);

  Money operator +(Money other) => Money._(cents + other.cents);
  Money operator -(Money other) => Money._(cents - other.cents);
  bool get isNegative => cents < 0;

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);
}

extension type const ExpenseId(String value) {}
extension type const CategoryId(String value) {}
```

- Le valute si gestiscono come codice ISO 4217 (`'EUR'`). La formattazione avviene **solo** nella presentazione, con `NumberFormat.simpleCurrency(locale:, name:)`.
- Il parsing dell'input è sensibile alla lingua (la virgola italiana).
- Le divisioni (per esempio annuale → mensile) usano un **arrotondamento esplicito** e testato.

### 4.2 Ricorrenze come gerarchia chiusa

```dart
sealed class Recurrence {
  const Recurrence();
}
final class Weekly extends Recurrence { const Weekly(this.weekday); final int weekday; }
final class Monthly extends Recurrence { const Monthly(this.dayOfMonth); final int dayOfMonth; }
final class EveryNMonths extends Recurrence {
  const EveryNMonths({required this.months, required this.dayOfMonth});
  final int months;
  final int dayOfMonth;
}
final class Yearly extends Recurrence {
  const Yearly({required this.month, required this.day});
  final int month;
  final int day;
}
```

Lo `switch` esaustivo obbliga a gestire ogni nuovo tipo di ricorrenza in tutti i punti in cui viene usata:

```dart
Money monthlyEquivalent(Money amount, Recurrence r) => switch (r) {
  Weekly() => Money.cents((amount.cents * 52 / 12).round()),
  Monthly() => amount,
  EveryNMonths(:final months) => Money.cents((amount.cents / months).round()),
  Yearly() => Money.cents((amount.cents / 12).round()),
};
```

### 4.3 Lo stato del budget è un tipo, non un colore

```dart
sealed class BudgetStatus { const BudgetStatus(); }
final class UnderBudget extends BudgetStatus { const UnderBudget(this.remaining); final Money remaining; }
final class NearLimit  extends BudgetStatus { const NearLimit(this.remaining); final Money remaining; }
final class OverBudget extends BudgetStatus { const OverBudget(this.exceededBy); final Money exceededBy; }
```

- Le soglie (es. `nearLimitRatio = 0.85`) sono **costanti con un nome**, definite nel dominio. Non vanno sparse nei widget.
- 🆕 **Il tempo va iniettato** (`package:clock` o un'interfaccia `Clock`). Mai chiamare `DateTime.now()` nel dominio.
- Casi limite da coprire con test a tabella: giorno 31 nei mesi corti, 29 febbraio, cambio dell'ora legale, `endDate` nel passato, spese in pausa.
- Le entity sono immutabili (Freezed 3 oppure classi `final` con `copyWith`) e **non hanno annotazioni di persistenza** (🔧 rispetto al `Contact` con Hive, JSON e Firestore insieme).

---

## 5. Stato e dependency injection 🔧🆕

### 5.1 Scelta consigliata: Riverpod 3 con generazione di codice
Riverpod risolve tre difetti del progetto originale:
1. **Dipendenze controllate a compile time**: niente `ProviderNotFoundException` a runtime.
2. **Gli override sostituiscono le copie.** Test e preview usano `ProviderScope(overrides: [...])` invece di ricopiare l'elenco dei provider (in tax_code_flutter era duplicato in quattro punti).
3. **`AsyncValue`** rappresenta caricamento, errore e dato in modo esclusivo, senza flag `isLoading` e `errorKey` sparsi.

```dart
@riverpod
ExpenseRepository expenseRepository(Ref ref) =>
    DriftExpenseRepository(ref.watch(appDatabaseProvider));

@riverpod
class ExpensesController extends _$ExpensesController {
  @override
  Stream<List<RecurringExpense>> build() =>
      ref.watch(expenseRepositoryProvider).watchAll();

  Future<void> add(RecurringExpense expense) =>
      ref.read(expenseRepositoryProvider).save(expense);
}
```

### 5.2 Regole
- 🔧 **Lo stato è immutabile**: classi Freezed `sealed`, oppure record. Niente campi pubblici mutabili e niente `_isDisposed` gestito a mano.
- 🔧 Niente lavoro asincrono nei costruttori: va in `build()`.
- 🟢 **I widget foglia non leggono lo stato.** Ricevono dati e callback. Solo gli screen e i widget "container" chiamano `ref.watch`.
- Usa `ref.watch(provider.select(...))` per limitare i rebuild.
- Le liste esposte sono non modificabili (`List.unmodifiable`, o le collezioni di Freezed).

---

## 6. Persistenza 🆕

- **Consigliato: `drift` (SQLite).** Le query sono tipizzate e restituiscono stream reattivi. Le aggregazioni (totale mensile per categoria) si fanno in SQL e le migrazioni sono versionate e **testabili** (`drift_dev schema dump` e test delle migrazioni).
- 🔧 Le tabelle e le classi generate da drift **restano in `alnetto_data`**. Dei mapper espliciti convertono tra modello di persistenza ed entity di dominio.
- I soldi si salvano come `INTEGER` (centesimi) e le date come ISO-8601 o epoch UTC, con il fuso definito in modo esplicito.
- 🟢 Ispirato al `DataExportService` del progetto originale: export e import in JSON/CSV tramite share, come backup **manuale** e in linea con il carattere privacy-first dell'app.
- Le preferenze semplici (tema, valuta di default) usano `SharedPreferencesAsync`, con **chiavi definite come costanti o enum**, mai letterali sparsi (🔧 `'theme'`).

---

## 7. Gestione degli errori 🔧

```dart
sealed class AppFailure { const AppFailure(); }
final class StorageFailure extends AppFailure { const StorageFailure(); }
final class InvalidAmountFailure extends AppFailure { const InvalidAmountFailure(); }
final class ImportFormatFailure extends AppFailure { const ImportFormatFailure(this.line); final int line; }

extension AppFailureL10n on AppFailure {
  String message(AppLocalizations l10n) => switch (this) {
    StorageFailure() => l10n.errorStorage,
    InvalidAmountFailure() => l10n.errorInvalidAmount,
    ImportFormatFailure(:final line) => l10n.errorImportFormat(line),
  };
}
```

- 🔧 **Mai usare chiavi stringa per gli errori** (`'networkError'`). Con lo switch esaustivo, il compilatore segnala ogni errore non tradotto.
- Le eccezioni vengono catturate al confine del data layer e trasformate in `AppFailure`. I layer superiori non vedono mai `SqliteException`.
- Il logging passa da un'interfaccia `AppLogger`, con il package `logging` o `logger` dietro un adapter. Niente `print`: `avoid_print` lo blocca.
- Gestione centralizzata con `FlutterError.onError` e `PlatformDispatcher.instance.onError` (🟢 dal bootstrap di tax_code_flutter). Il crash reporting è opzionale e opt-in, per coerenza con l'approccio privacy-first.

---

## 8. Design system e design token 🟢🔧🆕

### 8.1 Gerarchia dei token
Tutto sta in `alnetto_design_system/lib/src/tokens/`:

| File | Contenuto | Esempio |
|---|---|---|
| `palette.dart` | Primitive **private** al design system | `_Palette.mint500` |
| `color_tokens.dart` | `ColorScheme` light/dark costruiti **solo** dalle primitive | `primary`, `surfaceContainer` |
| `semantic_colors.dart` | `ThemeExtension` per i significati del dominio | `budgetSafe`, `budgetWarning`, `budgetOver`, `income`, `expense` |
| `spacing.dart` | Scala fissa | `AppSpacing.xs=4, sm=8, md=12, lg=16, xl=24, xxl=32` |
| `radii.dart` | Raggi | `AppRadii.sm=8, md=16, lg=24, pill` |
| `durations.dart` | Durate e curve delle animazioni | `AppMotion.fast=150ms, medium=250ms`, `AppMotion.emphasized` |
| `opacities.dart` | Opacità con un nome | `AppOpacity.disabled=0.38, hint=0.6` (🔧 54 `withValues(alpha:)` ad hoc) |
| `elevations.dart` | Ombre per luminosità | dentro un `ThemeExtension`, **senza** parametri `bool isDark` |
| `breakpoints.dart` | Layout adattivo | `compact < 600 ≤ medium < 840 ≤ expanded` |
| `typography.dart` | `TextTheme` + stile per gli importi | `AppTypography.amount` con `FontFeature.tabularFigures()` |

### 8.2 Un solo builder per il tema (🔧 DRY)

```dart
abstract final class AppTheme {
  static ThemeData light() => _build(AppColorTokens.light, AppSemanticColors.light);
  static ThemeData dark() => _build(AppColorTokens.dark, AppSemanticColors.dark);

  static ThemeData _build(ColorScheme scheme, AppSemanticColors semantic) {
    final text = AppTypography.textTheme(scheme);
    return ThemeData(
      colorScheme: scheme,
      textTheme: text,
      extensions: [semantic, AppElevations.forBrightness(scheme.brightness)],
      cardTheme: CardThemeData(/* usa AppRadii / AppSpacing */),
      filledButtonTheme: FilledButtonThemeData(/* … */),
      inputDecorationTheme: InputDecorationTheme(/* … */),
      // … tutti i component theme, scritti UNA volta
    );
  }
}
```

### 8.3 Accesso ergonomico (🟢 dalle `ThemeContextExtensions`)

```dart
extension ThemeX on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  AppSemanticColors get semantic => Theme.of(this).extension<AppSemanticColors>()!;
}
```

### 8.4 Regole
- 🟢 I token sono **semantici e documentati con `///`** (tax_code_flutter lo faceva bene).
- 🔧 Nessun `Color(0x…)` fuori da `palette.dart`, **nemmeno** dentro il `ColorScheme`.
- 🔧 I `ColorScheme` sono definiti **una sola volta**.
- 🟢 **I component theme sono completi**: un widget non deve passare `style:` per ottenere l'aspetto standard.
- 🆕 Il design system espone **componenti di dominio riutilizzabili**: `AnAmountText` (formattazione e cifre tabulari), `AnBudgetGauge`, `AnExpenseTile`, `AnEmptyState`, `AnSectionHeader`. Le feature li compongono, senza reinventarli.
- 🔧 **Font inclusi negli asset** (`google_fonts` con `allowRuntimeFetching = false`, oppure font dichiarati in `pubspec`). Funzionano offline, rispettano la privacy, rendono i golden deterministici e **eliminano i controlli "sono in un test?" dal codice di produzione**.
- 🆕 Importa direttamente `package:material_ui/material_ui.dart`. Un progetto nuovo non ha bisogno del `MaterialUiCompatibilityBridge`, che è un'utility di migrazione.
- Fai rispettare tutto con i lint custom del §2.3.

---

## 9. Localizzazione 🟢🔧

### 9.1 `l10n.yaml`

```yaml
arb-dir: lib/l10n/arb
template-arb-file: app_it.arb          # l'italiano è la lingua primaria
output-dir: lib/l10n/generated
output-localization-file: app_localizations.dart
nullable-getter: false                 # 🔧 niente fallback `?? AppLocalizationsEn()`
required-resource-attributes: true     # 🔧 gen-l10n FALLISCE se manca `@key`
untranslated-messages-file: build/untranslated.json
```

### 9.2 Convenzioni per gli ARB
- 🟢 **Ogni chiave ha `@key.description`**, che spiega a un traduttore *dove* e *come* compare la stringa.
- 🟢 Ogni placeholder ha `type` ed `example`.
- Le chiavi sono **prefissate per feature**, in camelCase: `expenseFormAmountLabel`, `budgetGaugeOverTitle`, `commonCancel`.
- 🆕 Per conteggi e varianti si usano **ICU plural/select**. Niente stringhe concatenate:

```json
"expensesCount": "{count, plural, =0{Nessuna spesa} =1{1 spesa} other{{count} spese}}",
"@expensesCount": {
  "description": "Contatore delle spese ricorrenti mostrato nell'header della dashboard.",
  "placeholders": { "count": { "type": "int", "example": "3" } }
}
```

- Gli importi **non** si formattano nell'ARB: il placeholder è una `String` già formattata con `NumberFormat` (unica fonte di formattazione delle valute).

### 9.3 `tool/arb_tool.dart`: evoluzione di `sort_arb.dart` 🟢🔧

| Comando | Cosa fa | Dove |
|---|---|---|
| `dart run tool/arb_tool.dart sort` | Ordina (logica attuale di `sortArbMap`, invariata) | sviluppo |
| `dart run tool/arb_tool.dart check` | **Exit code 1** se un file non è ordinato | pre-commit, CI |
| `dart run tool/arb_tool.dart validate` | **Exit code 1** se: manca `description`; un placeholder non ha `type`; le chiavi non coincidono tra le lingue; ci sono `@key` orfani | pre-commit, CI |

- 🟢 Mantieni `remove_unused_localizations` in CI (modalità check) per eliminare le stringhe morte.
- 🟢 Mantieni l'estensione `context.l10n` e una classe `AppLocalizationsSetup` che raccoglie i delegate.

---

## 10. Widget Preview 🟢🔧🆕

### 10.1 Annotazione multi-preview personalizzata (🔧 niente più toggle reimplementati)

```dart
// alnetto_design_system/lib/preview.dart
/// Genera le varianti standard di AlNetto: light/dark × it/en, più testo ingrandito.
final class AlNettoPreview extends MultiPreview {
  const AlNettoPreview({required this.name, this.group = 'Components'});
  final String name;
  final String group;

  @override
  List<Preview> get previews => [
    Preview(name: '$name · light', group: group, brightness: Brightness.light, wrapper: previewShell),
    Preview(name: '$name · dark', group: group, brightness: Brightness.dark, wrapper: previewShell),
    Preview(name: '$name · 200%', group: group, textScaleFactor: 2, wrapper: previewShell),
  ];
}

/// Wrapper unico: tema, localizzazioni, ProviderScope con fake di default.
Widget previewShell(Widget child) => PreviewShell(child: child);
```

> [!NOTE]
> La firma esatta di `MultiPreview` e `Preview` (nomi dei parametri `theme`, `localizations`, `wrapper`) va verificata sulla 3.47.x installata. Il principio resta lo stesso: **la configurazione sta in un posto solo e ogni preview contiene solo il widget**.

### 10.2 Una preview contiene solo il widget e i dati

```dart
@AlNettoPreview(name: 'Expense tile', group: 'Expenses')
Widget expenseTilePreview() => ExpenseTile(
  expense: ExpenseFixtures.netflix,   // 🔧 fixture condivise con i test
  onTap: () {},
);
```

### 10.3 Le screen preview usano lo screen reale

```dart
@AlNettoPreview(name: 'Dashboard · over budget', group: 'Screens')
Widget dashboardOverBudgetPreview() => ProviderScope(
  overrides: [
    expenseRepositoryProvider.overrideWithValue(FakeExpenseRepository(ExpenseFixtures.overBudget)),
  ],
  child: const DashboardScreen(),     // ← lo screen REALE, non una ricostruzione
);
```

### 10.4 Regole
- 🟢 **Ogni widget pubblico ha almeno una preview.** Ogni screen ne ha una per stato significativo: vuoto, sotto budget, vicino al limite, sforato, errore.
- 🔧 **Le screen preview non ricompongono il layout.** In tax_code_flutter `DashboardScreenPreview` costruiva un proprio `ListView` mentre l'`HomePage` usava `ContactsList`, quindi le due versioni potevano divergere senza che nessuno se ne accorgesse.
- 🔧 Le preview non contengono logica (niente `setState` e niente `_showFeedback`): le callback sono vuote, oppure loggano.
- 🔧 Le fixture (`ExpenseFixtures`, `BudgetFixtures`) stanno in un posto solo e le usano sia i test sia le preview.
- 🔧 Lo smoke test non si mantiene a mano. Un **catalogo** (`const previewCatalog = <PreviewEntry>[...]`) viene percorso automaticamente dal test, e un test aggiuntivo fallisce se un file in `previews/` non compare nel catalogo.
- 🆕 Le preview diventano anche **golden test** (con `alchemist` o i golden nativi): una sola fonte per IDE, regressione visiva e screenshot dello store (🟢 l'idea degli screenshot generati da test, presa da tax_code_flutter).

---

## 11. Linee guida per widget e UI

- **Composizione invece di metodi helper.** Estrai `class _Header extends StatelessWidget` invece di scrivere `Widget _buildHeader()`: è più efficiente nei rebuild e più facile da testare.
- `const` ovunque possibile. È controllato dai lint.
- Un widget pubblico per file. Il nome del file corrisponde al widget in snake_case.
- 🟢 I widget di presentazione accettano callback e override opzionali, con **default localizzati** (come `DashboardFab`).
- 🆕 Usa le **dot shorthand** di Dart 3.10+ dove migliorano la leggibilità (`mainAxisAlignment: .center`), senza esagerare.
- **Layout adattivo** con `MediaQuery.sizeOf(context)` e i breakpoint del design system. Mai `MediaQuery.of(context).size`, che ricostruisce troppo spesso.
- **Accessibilità** (verificata dai test, §13):
  - Target di tocco ≥ 48dp.
  - Contrasto WCAG AA.
  - Testo leggibile al 200% senza overflow.
  - `Semantics` sugli importi ("12,99 euro al mese").
  - **Lo stato del budget non si comunica solo con il colore**: anche con icona ed etichetta.
- Input degli importi con tastiera `TextInputType.numberWithOptions(decimal: true)` e un formatter che rispetta la lingua.
- Feedback tattile e micro-animazioni solo tramite i token `AppMotion`.

---

## 12. Navigazione 🔧

- **`go_router` con route tipizzate** (`go_router_builder`, `@TypedGoRoute`). Niente `settings.arguments as X?`.
- Le route si definiscono in `app/router.dart`. I parametri sono ID tipizzati (`ExpenseId`), non oggetti interi serializzati.
- La pagina "route non trovata" è **localizzata** e usa i componenti del design system (🔧 in tax_code_flutter era una stringa hardcoded).

---

## 13. Testing 🟢🔧

| Livello | Cosa | Obiettivo |
|---|---|---|
| Unit (dominio, puro Dart) | Money, ricorrenze, BudgetStatus, mapper | **~100%**, test a tabella, `dart test` velocissimo |
| Unit (data) | Repository drift in-memory, migrazioni | Tutte le migrazioni testate |
| Notifier | Con `ProviderContainer` e override | Ogni transizione di stato |
| Widget | Componenti e screen con fake | Comportamento e callback |
| Golden | Generati dalle preview | Light/dark, it/en, testo al 200% |
| Accessibilità | `meetsGuideline(androidTapTargetGuideline)`, `textContrastGuideline`, `labeledTapTargetGuideline` | Su ogni screen |
| Integration | `integration_test`: flusso aggiungi spesa → dashboard aggiornata | Percorsi principali |

Regole:
- 🔧 **I file di test vuoti sono vietati.** Un test viene scritto oppure non esiste.
- 🟢 **Preferire i fake ai mock** per i servizi con stato (`FakeExpenseRepository`). Usa `mocktail` solo per verificare le interazioni.
- 🔧 Un solo helper `pumpAlNetto(tester, child, overrides: [...])`, che **riusa** il composition root con override invece di ricopiarlo.
- Tempo controllato con `Clock` o `withClock`, e date fisse nelle fixture.
- Soglia di copertura in CI: dominio ≥ 95%, totale ≥ 80%, con i file generati esclusi.

---

## 14. Automazione e CI 🔧🆕

### 14.1 Git hook senza strumenti esterni (solo Git e Dart)

```bash
git config core.hooksPath tool/hooks
```

`tool/hooks/pre-commit` esegue `dart format --set-exit-if-changed`, `dart run tool/arb_tool.dart check` e `validate`, poi `flutter analyze --fatal-infos`.

### 14.2 GitHub Actions (`.github/workflows/ci.yaml`)

```yaml
name: ci
on: [push, pull_request]
jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '3.47.x', channel: stable, cache: true }
      - run: flutter pub get
      - run: dart format --output=none --set-exit-if-changed .
      - run: dart run tool/arb_tool.dart check
      - run: dart run tool/arb_tool.dart validate
      - run: flutter gen-l10n
        working-directory: apps/alnetto
      - run: dart run build_runner build --delete-conflicting-outputs
        working-directory: apps/alnetto
      - run: flutter analyze --fatal-infos --fatal-warnings
      - run: flutter test --coverage
        working-directory: apps/alnetto
      - run: dart test
        working-directory: packages/alnetto_domain
```

> [!TIP]
> Esegui la CI sullo stesso sistema operativo dei test golden, oppure genera i golden con font inclusi e con una soglia di tolleranza, così da evitare falsi negativi tra Windows e Linux.

---

## 15. Igiene del workspace e agenti AI 🆕

### 15.1 Nascondere i file generati
Nelle impostazioni del workspace Antigravity (`files.exclude` e annidamento dei file nell'explorer):

```json
{
  "files.exclude": {
    "**/.dart_tool": true,
    "**/build": true
  },
  "explorer.fileNesting.enabled": true,
  "explorer.fileNesting.patterns": {
    "*.dart": "${capture}.g.dart, ${capture}.freezed.dart",
    "pubspec.yaml": "pubspec.lock, analysis_options.yaml, l10n.yaml, build.yaml"
  }
}
```

### 15.2 Regole per gli agenti
- Un `AGENTS.md` alla root riassume questo documento in forma prescrittiva: token obbligatori, ARB con `description`, preview e test per ogni widget, niente `dynamic`.
- Delle **skill** in `.agents/skills/` automatizzano i compiti ripetitivi:
  - `new-widget`: crea widget, preview `@AlNettoPreview`, widget test e voce nel catalogo delle preview.
  - `new-string`: aggiunge una chiave ARB in tutte le lingue, con `description`, poi esegue `arb_tool sort` e `flutter gen-l10n`.
  - `new-feature`: crea lo scheletro `application/presentation/previews` e la route tipizzata.
- 🔧 **Codice e commenti solo in inglese.** Le stringhe per l'utente stanno negli ARB.

---

## 16. Privacy, sicurezza, offline

- I dati restano sul dispositivo. **Niente analytics** di default. Il crash reporting, se c'è, è opt-in.
- Backup ed export solo per scelta esplicita dell'utente (§6).
- Blocco opzionale con biometria (`local_auth`) quando servirà davvero (YAGNI).
- Font e asset inclusi nell'app: nessuna richiesta di rete all'avvio.

---

## 17. Definition of Done

**Per ogni widget o screen**
- [ ] Usa solo token del design system: i lint custom passano.
- [ ] Nessuna stringa hardcoded. Le nuove chiavi ARB hanno `description` e placeholder tipizzati.
- [ ] Ha una preview `@AlNettoPreview` (gli screen una per ogni stato) e compare nel catalogo.
- [ ] Ha un widget test. Gli screen hanno anche golden e test di accessibilità.
- [ ] I file di widget restano sotto le 250 righe.

**Per ogni feature**
- [ ] Le regole di business stanno in `alnetto_domain` e sono coperte da test a tabella.
- [ ] Lo stato è immutabile. Gli errori sono `AppFailure` con un messaggio localizzato.
- [ ] La route è tipizzata.

**Per ogni PR**
- [ ] `dart format`, `arb_tool check/validate`, `flutter analyze --fatal-infos` e i test sono verdi in CI.
- [ ] Nessun lint disattivato senza un commento che spiega perché.
- [ ] Ogni nuova dipendenza è giustificata nella descrizione della PR.

---

## 18. Decisioni aperte

| Tema | Raccomandazione | Alternativa |
|---|---|---|
| State management | **Riverpod 3** con codegen (override per test e preview, `AsyncValue`) | Provider + `ChangeNotifier` con stato immutabile (continuità con tax_code_flutter) |
| Persistenza | **drift** (aggregazioni SQL, migrazioni testabili) | Hive CE (più semplice, ma aggregazioni e migrazioni vanno fatte a mano) |
| Modelli immutabili | **Freezed 3** (`sealed`, `copyWith`, uguaglianza) | Classi `final` scritte a mano con record |
| Granularità dei package | `domain` + `data` + `design_system` + app | Solo `domain` + app, con il design system dentro l'app (più leggero, ma meno vincoli verificati dal compilatore) |
| Lingua del template ARB | **`it`** (mercato primario) | `en` (come tax_code_flutter) |
