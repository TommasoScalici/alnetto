# Strategia di Testing e Anteprime Visive

Questo documento definisce i criteri di collaudo del software, le regole per le anteprime dei widget e i vincoli di qualità per i test automatizzati del progetto **AlNetto**.

---

## 1. Piramide dei Test

La strategia di collaudo copre tutti i livelli architetturali con obiettivi di affidabilità e velocità di esecuzione precisi:

| Livello | Ambito | Obiettivo e Criteri |
|---|---|---|
| **Unit (Dominio)** | `packages/alnetto_domain` | **Copertura ~100%**. Test a tabella su calcoli monetari, conversioni di ricorrenza, aggregato finanziario mensile (`MonthlyFinancialSummary`), stati di sostenibilità (`SafeToSpendStatus`), budget e mapper. Esecuzione velocissima in puro Dart. |
| **Unit (Persistenza)** | `packages/alnetto_data` | Test su database SQLite in-memory, verifica delle query e collaudo obbligatorio di **tutte le migrazioni di schema**. |
| **Application / State** | Notifier e Controller | Verifica di ogni transizione di stato tramite container isolati e override delle dipendenze. |
| **Widget Test** | Componenti UI e Schermate | Verifica del comportamento interattivo, delle callback e della corretta resa dello stato usando implementazioni fake. |
| **Golden Test** | Anteprime grafiche | Test di regressione visiva generati automaticamente dalle preview: tema chiaro, tema scuro e testo ingrandito. |
| **Accessibilità** | Schermate e flussi utente | Verifica automatizzata delle linee guida Android per dimensioni minime di tocco (>= 48dp), contrasto cromatico ed etichette semantiche. |
| **Integration Test** | Percorsi utente critici | Test end-to-end sul flusso completo: inserimento nuova spesa fissa, persistenza locale e aggiornamento metriche in dashboard. |

---

## 2. Regole di Igiene per i Test

1. **Divieto Assoluto di Test Vuoti**: È categoricamente vietato inserire file di test privi di asserzioni concrete. Ogni file di test deve verificare attivamente un comportamento; i file segnaposto sono considerati difetti bloccanti.
2. **Preferire i Fake ai Mock**: Per servizi o repository dotati di stato interno, utilizzare implementazioni fake in memoria. Le librerie di mocking devono essere riservate esclusivamente alla verifica di interazioni esterne puntuali.
3. **Helper Unico per l'Ambiente di Test (`pumpAlNetto`)**: L'albero dei widget per i test è predisposto da un unico helper centralizzato (`pumpAlNetto(tester, child, overrides: [...])`) che riutilizza la struttura del Composition Root applicativo applicando override specifici. È vietato ricreare elenchi di provider duplicati nei singoli file di test.
4. **Verifiche di Accessibilità Automatizzate**: I test UI degli screen verificano obbligatoriamente le linee guida di accessibilità della piattaforma Android tramite `meetsGuideline(androidTapTargetGuideline)`, `textContrastGuideline` e `labeledTapTargetGuideline`.
5. **Determinismo Temporale**: Tutti i test legati a date, scadenze e scorrimento del tempo utilizzano un'astrazione dell'orologio configurabile e date fisse definite nelle fixture.
6. **Suite di Contract Test Condivisa**: I contratti di tutti i repository (`CategoryRepository`, `ExpenseRepository`, `IncomeRepository`, `UserProfileRepository`) sono collaudati tramite una suite di contract test riusabile esportata da `alnetto_domain/testing.dart`. La medesima suite viene eseguita in parallelo sia sulle implementazioni in-memory del dominio (`Fake*Repository`) sia sui repository SQLite (`Drift*Repository`), garantendo perfetta parità semantica su ordinamento deterministico, reattività degli stream, transazioni e idempotenza.
7. **Test di Migrazione e Integrità dello Schema**: Ogni evoluzione dello schema SQLite è vincolata a test di migrazione (`schema_migration_test.dart`) che sfruttano lo `SchemaVerifier` di Drift contro gli snapshot versionati in `drift_schemas/`. Si verifica inoltre che `PRAGMA integrity_check` e `PRAGMA foreign_key_check` siano privi di errori e che `PRAGMA foreign_keys = ON;` sia operativo al bootstrap.
8. **Soglie di Copertura Minima**:
   - Modulo di Dominio (`alnetto_domain`): **>= 95%**.
   - Modulo di Persistenza (`alnetto_data`): **>= 95%** sul codice scritto a mano. I file generati automaticamente (`*.g.dart`, schemi/step autogenerati da Drift) sono formalmente esclusi dal calcolo.
   - Copertura Globale dell'App: **>= 80%** (escludendo dal conteggio i file generati automaticamente).

---

## 3. Standard per le Anteprime Visive (Widget Preview)

Le anteprime visive in IDE rappresentano la fonte primaria di sviluppo dei componenti grafici e il punto di partenza per i test di regressione visiva.

### 3.1 Annotazione Multi-Preview Centralizzata
Tutte le anteprime adottano un'annotazione di progetto unificata che genera automaticamente le tre varianti standard:
- Schermata in tema chiaro
- Schermata in tema scuro
- Schermata con fattore di scala del testo al 200% (accessibilità)

La configurazione dell'ambiente di anteprima (tema, localizzazione, wrapper con dipendenze fake) risiede in un unico punto del design system, evitando configurazioni duplicate nei singoli file.

### 3.2 Copertura dei Componenti
- **Ogni widget pubblico autonomo, schermata e modal bottom sheet** deve possedere almeno una preview dedicata che ne mostri l'aspetto standard e le sue varianti grafiche (i sotto-widget interni estratti esclusivamente per rispettare il limite di 250 righe per file sono coperti dalle preview dello screen o dello sheet genitore).
- **Ogni schermata (Screen)** deve possedere preview che coprano tutti gli stati significativi:
  - Stato iniziale / vuoto (nessuna spesa presente, onboarding/primo accesso)
  - Stato margine confortevole (`ComfortableMargin`, spesa sostenibile al di sotto dell'85% dell'entrata)
  - Stato margine ristretto (`ConstrainedMargin`, soglia di attenzione tra 85% e 100%)
  - Stato di deficit (`Deficit`, spese totali superiori all'entrata)
  - Stato di errore o fallimento caricamento
  - Entrambe le prospettive di calcolo (Spalmato / Accrual e Cassa / Cash-flow) quando applicabile

### 3.3 Regola di Fedeltà delle Anteprime delle Schermate
Le preview degli screen devono istanziare il **widget reale dello screen** iniettando dati tramite override delle dipendenze nel Composition Root. È severamente vietato ricostruire porzioni di layout o liste parallele ad hoc dentro il file di preview: l'anteprima deve riflettere fedelmente l'interfaccia di produzione per evitare divergenze non rilevate.

### 3.4 Assenza di Logica nelle Preview
I file di anteprima hanno solo scopo visivo:
- Non devono contenere manipolazioni di stato locale, dialoghi di conferma o logiche operative.
- Le callback interattive devono essere vuote o limitarsi a emettere un log diagnostico.

### 3.5 Fixture Condivise
I dati di esempio utilizzati nelle preview (es. spese tipo, soglie di budget, categorie) devono essere definiti in un archivio comune di fixture all'interno del progetto e riutilizzati identicamente sia nei test automatizzati sia nelle anteprime.

### 3.6 Catalogo e Smoke Test Automatico
- Tutte le anteprime dell'applicazione sono registrate in un catalogo globale.
- Uno **smoke test automatizzato** percorre l'intero catalogo delle preview in CI, verificando che nessun widget generi eccezioni di rendering o problemi di overflow.
- Un test di integrità del catalogo fallisce qualora venga introdotto un nuovo file di preview non ancora censito nel catalogo.
