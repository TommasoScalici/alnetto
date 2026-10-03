# AlNetto 🪙

> **AlNetto** è un'applicazione mobile moderna, elegante e rigorosamente **local-first** per monitorare e gestire le spese fisse e ricorrenti (abbonamenti, bollette, affitto, rate) rispetto al proprio budget mensile.

Nessuna integrazione bancaria, nessuna sincronizzazione cloud obbligatoria, nessun tracciamento di terze parti: **tutto funziona offline** sul tuo dispositivo, garantendo la massima privacy ed efficienza.

---

## 🎯 Visione e Principi

1. **Local-First & Privacy Assoluta**: I dati finanziari appartengono esclusivamente all'utente e risiedono sul dispositivo in un database SQLite cifrabile/isolato. Export/import manuale in formato aperto (JSON/CSV).
2. **Design Material 3 Puro**: Interfaccia fedele alle linee guida Material Design 3 (M3), con palette tonali espressive, elevazioni a livelli tonali (senza ombre artificiali o stili scheuomorfi), componenti ad alta usabilità e tipografia moderna (*Plus Jakarta Sans*).
3. **Piattaforma Android (Mobile-First)**: Target iniziale focalizzato sull'ecosistema Android mobile (smartphone), sfruttando le capacità del framework Flutter per garantire massima reattività, accessibilità e un layout elastico e pronto a future estensioni.
4. **Precisione Finanziaria Assoluta**: Nessun uso di `double` per gli importi monetari. Gestione esplicita in centesimi (`Money.cents`), supporto ISO 4217, arrotondamenti deterministici e ricorrenze gestite con tipi sigillati (`sealed class Recurrence`).
5. **Qualità Ingegneristica e Testabilità**: Architettura modulare con separazione netta tra dominio, persistenza, design system e applicazione. Copertura elevata con unit test, widget test, golden test e preview visive isolate.

---

## 🏗️ Architettura del Monorepo

Il progetto è strutturato come **Pub Workspace** centralizzato per garantire regole di compilazione e dipendenze rigorose:

```text
alnetto/
├── pubspec.yaml                  # Workspace root (SDK, dipendenze dev globali)
├── pubspec.lock                  # Unico lockfile deterministico versionato
├── analysis_options.yaml         # Very Good Analysis + regole custom
├── tool/                         # Tooling interno (arb_tool, git hooks)
├── apps/
│   └── alnetto/                  # App Flutter Android (UI presentation & composition root)
└── packages/
    ├── alnetto_domain/           # Puro Dart: Entity, Value Object (Money), regole di budget
    ├── alnetto_data/             # Persistenza reattiva tipizzata (drift SQLite), DTO & mapper
    ├── alnetto_design_system/    # Token semantici Material 3, temi (Light/Dark), componenti & preview
    └── alnetto_lints/            # Regole di lint personalizzate (zero stili hardcoded)
```

---

## 🛠️ Stack Tecnologico

- **Target OS**: Android (Mobile)
- **Framework**: [Flutter](https://flutter.dev) (>= 3.47.0) & [Dart](https://dart.dev) (>= 3.13.0)
- **Design System**: Material Design 3 nativo con tipografia *Plus Jakarta Sans*
- **State Management**: [Riverpod 3](https://riverpod.dev) con code generation
- **Persistenza**: [Drift](https://drift.simonbinder.eu) (SQLite tipizzato con migrazioni testate)
- **Navigazione**: [go_router](https://pub.dev/packages/go_router) con route tipizzate
- **Modelli & Immutabilità**: [Freezed](https://pub.dev/packages/freezed) / Pattern matching & sealed classes
- **Linter & Analisi Statica**: [very_good_analysis](https://pub.dev/packages/very_good_analysis) + `strict-casts`, `strict-inference`, `strict-raw-types`

---

## ⚖️ Licenza e Proprietà Intellettuale

Il codice sorgente di AlNetto è rilasciato sotto licenza **GNU General Public License v3.0 (GPL-3.0)** con riserva esplicita sui marchi e sugli asset visivi.

- **Codice aperto (Copyleft forte)**: Il codice può essere ispezionato, verificato e contribuito da chiunque, a garanzia della trasparenza e della privacy dei dati. Qualsiasi software derivato deve rimanere open source sotto la medesima licenza.
- **Marchio e Branding Riservati**: Il nome *"AlNetto"*, il logo, le grafiche promozionali, gli screenshot dello store e i prototipi di interfaccia sono di proprietà esclusiva dell'autore e non possono essere utilizzati per la pubblicazione o la redistribuzione commerciale di cloni su store terzi senza autorizzazione scritta.

Consulta il file [LICENSE](file:///c:/Users/Tommaso/source/repos/alnetto/LICENSE) per i dettagli legali completi.
