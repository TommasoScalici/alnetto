# Documentazione Interna di AlNetto

Benvenuto nella documentazione ufficiale di **AlNetto**. Questa raccolta di guide definisce gli standard architetturali, i vincoli qualitativi, il design system e i processi di sviluppo adottati nel repository.

---

## Indice dei Documenti

1. **[Architettura di Sistema](file:///c:/Users/Tommaso/source/repos/alnetto/docs/ARCHITECTURE.md)**
   Struttura del monorepo (Pub Workspace), confini dei package, direzione delle dipendenze, gestione dello stato con Riverpod 3, persistenza con SQLite (`drift`) e gestione centralizzata degli errori.

2. **[Linee Guida del Dominio](file:///c:/Users/Tommaso/source/repos/alnetto/docs/DOMAIN_GUIDELINES.md)**
   Regole di integrità finanziaria (rappresentazione monetaria in centesimi, divieto assoluto di `double`), modellazione delle ricorrenze di spesa, gestione deterministica del tempo (Clock injection), casi limite di calendario e calcolo dello stato del budget.

3. **[Design System (Material Design 3)](file:///c:/Users/Tommaso/source/repos/alnetto/docs/DESIGN_SYSTEM.md)**
   Linguaggio visivo M3 per Android Mobile, gerarchia dei token (palette privata, ruoli colore, token semantici di bilancio, scale di spaziatura e raggi), tipografia *Plus Jakarta Sans* con cifre tabulari per gli importi e requisiti di accessibilità WCAG AA.

4. **[Standard di Sviluppo e Qualità](file:///c:/Users/Tommaso/source/repos/alnetto/docs/DEVELOPMENT_STANDARDS.md)**
   Configurazione dell'analisi statica (`very_good_analysis` in strict mode), regole personalizzate (`alnetto_lints`) contro stili hardcoded, convenzioni di localizzazione (file ARB con descrizioni e tipi), lingua inglese e limiti di dimensione dei file.

5. **[Strategia di Testing e Anteprime](file:///c:/Users/Tommaso/source/repos/alnetto/docs/TESTING_AND_PREVIEWS.md)**
   Piramide dei test (unit di dominio al 100%, test di migrazione database, widget e accessibilità), requisiti per le anteprime visive in IDE (`@AlNettoPreview`), catalogo unificato, smoke test e test di regressione grafica (Golden).

6. **[Automazione, CI e Workspace](file:///c:/Users/Tommaso/source/repos/alnetto/docs/CI_AND_AUTOMATION.md)**
   Git hook locali in Dart puro, pipeline di Continuous Integration su GitHub Actions, organizzazione visiva dell'IDE (file nesting) e istruzioni per agenti AI.

7. **[Git Workflow e Rilasci](file:///c:/Users/Tommaso/source/repos/alnetto/docs/GIT_WORKFLOW.md)**
   Gestione del branch (GitHub Flow), Conventional Commits, generazione automatica del Changelog (Release Please) e pipeline verso il Play Store.

8. **[Definition of Done](file:///c:/Users/Tommaso/source/repos/alnetto/docs/DEFINITION_OF_DONE.md)**
   Checklist operativa di conformità per singoli widget, schermate, nuove feature e pull request.
