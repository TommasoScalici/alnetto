# AlNetto 🪙

> **AlNetto** è un'app Android per tenere sotto controllo le spese fisse e ricorrenti (abbonamenti, bollette, affitto, rate) rispetto al proprio budget mensile.

Tutti i dati finanziari vengono inseriti a mano e restano sul dispositivo: nessuna integrazione bancaria. L'app nasce e funziona nativamente in **Guest Mode (offline & privacy-first)**: nessun account richiesto e nessun dato viaggia sul cloud. Per chi desidera la sincronizzazione continua tra più dispositivi (cross-sync), è prevista l'autenticazione opzionale tramite **Google SSO** e archiviazione cloud protetta (es. Cloud Firestore), progettata nel pieno rispetto della privacy e del GDPR. I servizi cloud attivi di base sono limitati a telemetria di stabilità (Firebase Crashlytics & Analytics anonimi) e verifica dell'integrità dell'applicazione (Firebase App Check).

---

## 🎯 Principi

1. **Local-first e Guest Mode di default**: l'app è completamente funzionante senza account, salvando tutto in un database SQLite locale. La sincronizzazione multi-device è opzionale (tramite Google SSO e Cloud Sync). Backup ed export sono sempre disponibili in formati aperti (JSON/CSV).
2. **Material Design 3**: interfaccia fedele alle linee guida M3, con superfici tonali, componenti standard Android e tipografia *Plus Jakarta Sans* inclusa nell'app.
3. **Android, mobile**: il primo target è lo smartphone Android. Il layout è comunque adattivo, per sfruttare Flutter su schermi di dimensioni diverse.
4. **Precisione finanziaria**: gli importi sono gestiti come interi in centesimi, mai in virgola mobile. Arrotondamenti espliciti e testati, valute ISO 4217.
5. **Qualità verificata dagli strumenti**: architettura modulare, analisi statica rigorosa, test automatici e CI. Le regole sono fatte rispettare da lint, script e pipeline, non dalla memoria.

---

## 🏗️ Struttura del monorepo

Il progetto è un **Dart Pub Workspace** con un unico lockfile:

```text
alnetto/
├── pubspec.yaml                  # Workspace root (SDK, tooling condiviso)
├── pubspec.lock                  # Unico lockfile, versionato
├── analysis_options.yaml         # Regole di analisi statica condivise
├── docs/                         # Documentazione interna
├── tool/                         # Script di manutenzione (ARB, git hook)
├── apps/
│   └── alnetto/                  # App Android (presentation e composition root)
└── packages/
    ├── alnetto_domain/           # Puro Dart: entità, value object, regole di budget
    ├── alnetto_data/             # Persistenza SQLite (drift), DTO e mapper
    ├── alnetto_design_system/    # Token M3, temi, componenti, wrapper per le preview
    └── alnetto_lints/            # Lint custom (niente stili hardcoded)
```

---

## 🛠️ Stack

- **Target**: Android (smartphone)
- **Framework**: [Flutter](https://flutter.dev) 3.47.x e [Dart](https://dart.dev) 3.13.x
- **Design**: Material Design 3, *Plus Jakarta Sans*
- **Stato e DI**: [Riverpod 3](https://riverpod.dev) con code generation
- **Persistenza**: [drift](https://drift.simonbinder.eu) (SQLite tipizzato, migrazioni testate)
- **Navigazione**: [go_router](https://pub.dev/packages/go_router) con route tipizzate
- **Infrastruttura e Diagnostica**: [Firebase](https://firebase.google.com) (Crashlytics, Analytics anonimi, App Check)
- **Analisi statica**: [very_good_analysis](https://pub.dev/packages/very_good_analysis) in strict mode

---

## 📖 Documentazione

La documentazione interna è in [`docs/`](docs/README.md). Le regole per i coding agent sono in [`AGENTS.md`](AGENTS.md).

---

## ⚖️ Licenza

Copyright (C) 2026 Tommaso Scalici.

Il codice sorgente è rilasciato sotto **GNU General Public License v3.0**: vedi [LICENSE](LICENSE). Chi distribuisce versioni modificate deve rilasciarle con la stessa licenza e renderne disponibile il sorgente.

Il nome *AlNetto*, il logo e gli asset dello store **non** sono coperti dalla GPL e restano riservati: vedi [TRADEMARKS.md](TRADEMARKS.md).
