# AlNetto 🪙

> **AlNetto** è un'applicazione mobile moderna, elegante e rigorosamente **local-first** per monitorare e gestire le spese fisse e ricorrenti (abbonamenti, bollette, affitto, rate) rispetto al proprio budget mensile.

Nessuna integrazione bancaria, nessuna sincronizzazione cloud obbligatoria, nessun tracciamento di terze parti: **tutto funziona offline** sul tuo dispositivo, garantendo la massima privacy ed efficienza.

---

## 🎯 Visione e Principi

1. **Local-First & Privacy Assoluta**: I dati finanziari appartengono esclusivamente all'utente e risiedono sul dispositivo in un database SQLite cifrabile/isolato. Export/import manuale in formato aperto (JSON/CSV).
2. **Design Sofisticato ("Silk / Soft UI")**: Interfaccia tattile e tridimensionale ispirata al design system *Silk* ([Mockup Stitch](https://stitch.withgoogle.com/projects/1912149594900094323)), con ombre morbide, palette indaco/ardesia e tipografia moderna (*Plus Jakarta Sans*).
3. **Precisione Finanziaria Assoluta**: Nessun uso di `double` per gli importi monetari. Gestione esplicita in centesimi (`Money.cents`), supporto ISO 4217, arrotondamenti deterministici e ricorrenze gestite con tipi sigillati (`sealed class Recurrence`).
4. **Qualità Ingegneristica e Testabilità**: Architettura modulare con separazione netta tra dominio, persistenza, design system e applicazione. Copertura elevata con unit test, widget test, golden test e preview visive isolate.

---

## 🏗️ Architettura del Monorepo

Il progetto è strutturato come **Pub Workspace** centralizzato per garantire regole di compilazione e dipendenze rigorose:

```text
alnetto/
├── pubspec.yaml                  # Workspace root (SDK, dipendenze dev globali)
├── pubspec.lock                  # Unico lockfile deterministico versionato
├── analysis_options.yaml         # Very Good Analysis + regole custom
├── docs/                         # Documentazione architetturale e best practices
│   ├── alnetto_best_practices.md # Linee guida complete di sviluppo
│   └── tax_code_flutter_analysis.md
├── tool/                         # Tooling interno (arb_tool, git hooks)
├── apps/
│   └── alnetto/                  # App Flutter (UI presentation & composition root)
└── packages/
    ├── alnetto_domain/           # Puro Dart: Entity, Value Object (Money), regole di budget
    ├── alnetto_data/             # Persistenza reattiva tipizzata (drift SQLite), DTO & mapper
    ├── alnetto_design_system/    # Token semantici, temi (Light/Dark), componenti & preview
    └── alnetto_lints/            # Regole di lint personalizzate (zero stili hardcoded)
```

---

## 🛠️ Stack Tecnologico

- **Framework**: [Flutter](https://flutter.dev) (>= 3.47.0) & [Dart](https://dart.dev) (>= 3.13.0)
- **State Management**: [Riverpod 3](https://riverpod.dev) con code generation
- **Persistenza**: [Drift](https://drift.simonbinder.eu) (SQLite tipizzato con migrazioni testate)
- **Navigazione**: [go_router](https://pub.dev/packages/go_router) con route tipizzate
- **Modelli & Immutabilità**: [Freezed](https://pub.dev/packages/freezed) / Pattern matching & sealed classes
- **Linter & Analisi Statica**: [very_good_analysis](https://pub.dev/packages/very_good_analysis) + `strict-casts`, `strict-inference`, `strict-raw-types`
- **Design & UI**: Stitch UI Prototype, typography *Plus Jakarta Sans*

---

## ⚖️ Licenza e Proprietà Intellettuale

Il codice sorgente di AlNetto è rilasciato sotto licenza **GNU General Public License v3.0 (GPL-3.0)** con riserva esplicita sui marchi e sugli asset visivi.

- **Codice aperto (Copyleft forte)**: Il codice può essere ispezionato, verificato e contribuito da chiunque, a garanzia della trasparenza e della privacy dei dati. Qualsiasi software derivato deve rimanere open source sotto la medesima licenza.
- **Marchio e Branding Riservati**: Il nome *"AlNetto"*, il logo, le grafiche promozionali, gli screenshot dello store e i prototipi di design ([Stitch](https://stitch.withgoogle.com/projects/1912149594900094323)) sono di proprietà esclusiva dell'autore e non possono essere utilizzati per la pubblicazione o la redistribuzione commerciale di cloni su store terzi senza autorizzazione scritta.

Consulta il file [LICENSE](file:///c:/Users/Tommaso/source/repos/alnetto/LICENSE) per i dettagli legali completi.

---

## 📖 Documentazione

Per approfondimenti architetturali, pattern e standard di contribuzione, consulta:
- [Linee guida e Best Practices](file:///c:/Users/Tommaso/source/repos/alnetto/docs/alnetto_best_practices.md)
- [Analisi Comparativa e Refactoring](file:///c:/Users/Tommaso/source/repos/alnetto/docs/tax_code_flutter_analysis.md)
