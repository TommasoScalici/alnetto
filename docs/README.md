# Documentazione Interna di AlNetto

Benvenuto nella documentazione ufficiale di **AlNetto**. Questa raccolta di guide definisce gli standard architetturali, i vincoli qualitativi, il design system e i processi di sviluppo adottati nel repository.

---

## Indice dei Documenti

1. **[Architettura di Sistema](ARCHITECTURE.md)**
   Struttura del monorepo (Pub Workspace), confini dei package, direzione delle dipendenze, gestione dello stato con Riverpod 3, persistenza con SQLite (`drift`), tassonomia a 8 pilastri, categorizzazione intelligente e smart autofill on-device a cascata, backup JSON v2, sincronizzazione cloud opzionale (Firestore) e gestione centralizzata degli errori.

2. **[Linee Guida del Dominio](DOMAIN_GUIDELINES.md)**
   Regole di integrità finanziaria (rappresentazione monetaria in centesimi, divieto assoluto di `double`), modellazione delle ricorrenze di spesa, gestione deterministica del tempo (Clock injection), servizio aggregato `MonthlyFinancialSummary`, stati di sostenibilità `SafeToSpendStatus` (Comfortable, Constrained, Deficit), doppia prospettiva Spalmato/Cassa e Home Screen Widget.

3. **[Design System (Material Design 3)](DESIGN_SYSTEM.md)**
   Linguaggio visivo M3 per Android Mobile, gerarchia dei token (palette privata, ruoli colore, token semantici di sostenibilità finanziaria, scale di spaziatura e raggi), tipografia *Plus Jakarta Sans* con cifre tabulari per gli importi, visual delle categorie con icone brandizzate, layout ottimizzato dei chip nel form e requisiti di accessibilità WCAG AA.

4. **[Standard di Sviluppo e Qualità](DEVELOPMENT_STANDARDS.md)**
   Configurazione dell'analisi statica (`very_good_analysis` in strict mode), regole personalizzate (`alnetto_lints`) contro stili hardcoded, convenzioni di localizzazione (file ARB con descrizioni e tipi), lingua inglese e limiti dimensionali dei file (<= 250 righe widget, <= 400 righe altri file con `file_limits_tool.dart`).

5. **[Strategia di Testing e Anteprime](TESTING_AND_PREVIEWS.md)**
   Piramide dei test (unit di dominio al ~100%, test di migrazione database fino a v9, contract test dei repository, widget e accessibilità Android), requisiti per le anteprime visive in IDE (`@AlNettoPreview`), catalogo unificato, smoke test e test di regressione grafica.

6. **[Automazione, CI e Workspace](CI_AND_AUTOMATION.md)**
   Git hook locali in Dart puro con controllo limiti di riga, pipeline di Continuous Integration su GitHub Actions, integrazione `storeship` (validazione metadati/What's New, generazione grafiche e deploy Play Store), organizzazione visiva dell'IDE e istruzioni per agenti AI.

7. **[Git Workflow e Rilasci](GIT_WORKFLOW.md)**
   Gestione dei branch (GitHub Flow), Conventional Commits, gestione atomica delle versioni interne (`version_sync_tool.dart`), validazione store (`storeship`) e pipeline di deployment continuo verso il Play Store.

8. **[Definition of Done](DEFINITION_OF_DONE.md)**
   Checklist operativa di conformità per singoli widget, schermate, nuove feature, migrazioni di database, parità di backup/sync e pull request.

9. **[Dichiarazione di Accessibilità](../ACCESSIBILITY.md)**
   Impegno di conformità WCAG 2.1 AA, garanzie verificate in CI, tecnologie assistive supportate, limitazioni note e procedura di segnalazione.

10. **[Specifica Visiva e Brand (`DESIGN.md`)](../DESIGN.md)**
    Identità visiva framework-agnostic e compatibile con Google Stitch (*Material Tonal Dynamics* e *Tonal Obsidian*), palette esadecimale M3/semantica/categorie, scala tipografica, spaziature, raggi, motion e breakpoint con parità verificata automaticamente dai test.
