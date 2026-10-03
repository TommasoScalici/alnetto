# Architettura di AlNetto

Questo documento definisce l'architettura formale, le convenzioni di design del software e la suddivisione modulare dell'applicazione **AlNetto**.

---

## 1. Principi Architetturali

1. **Local-First & Offline-Only**: Nessuna dipendenza da API o server remoti. Persistenza locale su SQLite (`drift`).
2. **Inversione delle Dipendenze**: I dettagli di basso livello (database, framework UI) dipendono dalle astrazioni definite nel dominio. Il dominio è **puro Dart**, isolato da Flutter e da librerie esterne.
3. **Immutabilità Rigorosa**: Stato applicativo immutabile, modellato tramite classi `sealed` e record di Dart.
4. **Platform Target**: **Android Mobile-First**, architettato con layout elastici e responsivi per future estensioni.

---

## 2. Struttura del Monorepo (Pub Workspace)

La compilazione e la risoluzione delle dipendenze sono centralizzate alla root tramite Dart Pub Workspace:

```text
alnetto/
├── pubspec.yaml                  # Root workspace (SDK Dart ^3.13.0, tooling condiviso)
├── pubspec.lock                  # Unico lockfile tracciato in git
├── analysis_options.yaml         # Regole di analisi statica condivise
├── tool/                         # Script di supporto e validazione (arb_tool, git hooks)
├── apps/
│   └── alnetto/                  # Applicazione Android (Presentation & Composition Root)
└── packages/
    ├── alnetto_domain/           # Entity, Value Object, logiche finanziarie (Puro Dart)
    ├── alnetto_data/             # Persistenza SQLite (drift), DTO e mapper verso il dominio
    ├── alnetto_design_system/    # Design System Material 3, token, temi e preview
    └── alnetto_lints/            # Regole di linting personalizzate
```

### Regole sui Confini dei Moduli
- `alnetto_domain` **non** importa `flutter`, `drift` o librerie UI.
- `alnetto_data` implementa le interfacce repository definite in `alnetto_domain`.
- `alnetto_design_system` espone solo componenti grafici, token e utility di anteprima.
- `apps/alnetto` è l'unico orchestratore che collega implementazioni concrete e presentazione (Composition Root).

---

## 3. Dominio Finanziario (`alnetto_domain`)

### 3.1 Gestione Monetaria (`Money`)
È tassativamente vietato l'uso di `double` per le cifre monetarie, a causa dei rischi di imprecisione virgola mobile IEEE 754.

```dart
/// Importo monetario memorizzato in centesimi (unità minima).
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

- Gli importi viaggiano nel dominio come `Money.cents`.
- La formattazione in stringa localizzata con simbolo valuta avviene esclusivamente nello strato di presentazione.

### 3.2 Ricorrenze (`Recurrence`)
Le ricorrenze sono modellate come gerarchia chiusa (`sealed class`), garantendo pattern matching esaustivo:

```dart
sealed class Recurrence {
  const Recurrence();
}

final class Weekly extends Recurrence {
  const Weekly(this.weekday);
  final int weekday;
}

final class Monthly extends Recurrence {
  const Monthly(this.dayOfMonth);
  final int dayOfMonth;
}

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

### 3.3 Stato del Budget (`BudgetStatus`)
Lo stato del budget è un tipo esplicito, non un valore cromatico hardcoded:

```dart
sealed class BudgetStatus {
  const BudgetStatus();
}

final class UnderBudget extends BudgetStatus {
  const UnderBudget(this.remaining);
  final Money remaining;
}

final class NearLimit extends BudgetStatus {
  const NearLimit(this.remaining);
  final Money remaining;
}

final class OverBudget extends BudgetStatus {
  const OverBudget(this.exceededBy);
  final Money exceededBy;
}
```

---

## 4. Persistenza Dati (`alnetto_data`)

- **Database**: SQLite gestito tramite `drift`.
- **Query Reattive**: Stream di dati tipizzati per l'osservazione continua delle spese e delle aggregazioni mensili.
- **Isolamento delle Tabelle**: Le classi generate da drift rimangono interne al package `alnetto_data`. Mapper espliciti convertono DTO in Entity di dominio.
- **Migrazioni**: Versionate e verificate tramite test automatizzati su schemi SQLite storici.
- **Backup & Portabilità**: Export/Import manuale cifrabile in formato JSON/CSV aperto.

---

## 5. Stato e Dependency Injection (Riverpod 3)

- **Riverpod 3 con Code Generation**: Rilevamento degli errori a tempo di compilazione.
- **AsyncValue**: Gestione unificata e non ambigua degli stati `data`, `loading` ed `error`.
- **Composition Root Unico**: Override mirati con `ProviderScope(overrides: [...])` per test e preview visive isolate, eliminando duplicazioni di configurazione.
