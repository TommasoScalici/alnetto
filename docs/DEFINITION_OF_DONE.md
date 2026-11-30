# Definition of Done (DoD)

Questo documento definisce i criteri di accettazione e la checklist di conformità obbligatoria per ogni elemento di codice introdotto in **AlNetto**.

---

## 1. Per Ogni Widget o Schermata (Screen)

- [ ] **Rispetto dei Token Visivi**: Il widget utilizza esclusivamente token definiti nel design system (colori, spaziature, raggi, tipografia). I controlli del linter personalizzato (`alnetto_lints`) passano senza errori.
- [ ] **Nessun Testo Hardcoded**: Tutte le stringhe visibili all'utente sono estratte nei file ARB. Ogni nuova chiave possiede la descrizione contestuale (`@key.description`) e i parametri tipizzati con esempio.
- [ ] **Anteprima Grafica Presente**: Il componente ha almeno una preview definita tramite l'annotazione di progetto. Se si tratta di uno screen, esistono preview per ciascuno stato significativo (vuoto, margine confortevole, margine ristretto, deficit, errore; viste Spalmato e Cassa dove applicabile) e lo screen reale viene utilizzato con provider overrides.
- [ ] **Registrazione nel Catalogo**: L'anteprima è censita nel catalogo globale e lo smoke test la attraversa con successo.
- [ ] **Copertura di Test UI e Accessibilità**: Il widget possiede test automatici sul comportamento delle interazioni. Gli screen verificano i target di tocco (>= 48dp), il contrasto cromatico e l'ingrandimento del testo al 200%. Se cambiano capacità o limitazioni a11y, aggiornare [`ACCESSIBILITY.md`](../ACCESSIBILITY.md).
- [ ] **Limite di Dimensione del File**: Il file sorgente rispetta rigorosamente i tetti massimi di progetto (**<= 250 righe** per i widget, **<= 400 righe** per qualsiasi altro file), verificati da `dart run tool/file_limits_tool.dart check`.

---

## 2. Per Ogni Nuova Feature

- [ ] **Collocazione della Logica di Business**: Le regole di calcolo, validazione e bilancio risiedono nel modulo `alnetto_domain` e sono verificate da test unitari a tabella.
- [ ] **Stato Immutabile**: I controller espongono stati immutabili privi di campi pubblici mutabili o inizializzazioni asincrone nel costruttore.
- [ ] **Gestione degli Errori Tipizzata**: I possibili scenari di fallimento sono modellati come tipi specifici nella gerarchia `AppFailure` e tradotti con pattern matching esaustivo.
- [ ] **Navigazione Dichiarativa e Tipizzata**: I percorsi di accesso alla nuova funzionalità sono registrati con route tipizzate (`go_router`) e parametri identificativi tipizzati.

---

## 3. Per Ogni Modifica al Database o alla Persistenza

- [ ] **Allineamento Preventivo dello Schema (`schema.dbml`)**: Lo schema relazionale in [`packages/alnetto_data/schema.dbml`](../packages/alnetto_data/schema.dbml) (SSOT) è stato aggiornato e convalidato PRIMA di modificare tabelle Drift o scrivere migrazioni.
- [ ] **Regole di Integrità Referenziale**: Le foreign key hanno regole esplicite (`ON DELETE CASCADE` per tabelle ponte spesa-categoria, `ON DELETE RESTRICT` per categorie referenziate) e `PRAGMA foreign_keys = ON;` è obbligatoriamente attivato all'apertura del database.
- [ ] **Vincoli e Tipizzazione Finanziaria**: Importi monetari in centesimi non negativi (`CHECK(>= 0)`), date in formato ISO-8601 coerenti (`CHECK(end_date >= start_date)`), discriminatori di ricorrenza con vincoli per-variante.
- [ ] **Migrazioni Testate e Snapshot Tracciato**: Se `schemaVersion` viene incrementato, il nuovo snapshot in `drift_schemas/` è esportato e versionato in git, e la migrazione è coperta da test di step migration con `SchemaVerifier`.
- [ ] **Parità Semantica via Contract Test**: I nuovi metodi di repository sono integrati nella suite di contract test condivisa (`alnetto_domain/testing.dart`), eseguita sia sui fake sia su Drift SQLite.
- [ ] **Parità Backup & Cloud Sync**: Qualsiasi nuova entità, campo di configurazione o tabella persistita è integrata nel Backup JSON (`DataBackupService` con DTO versionati e retrocompatibilità garantita) e nella sincronizzazione Firestore (`FirestoreCloudSyncService`), con test automatici di round-trip.
- [ ] **Copertura Minima della Persistenza**: La copertura del codice non generato in `alnetto_data` rispetta la soglia del **>= 95%**.
- [ ] **Confinamento tramite Facade**: L'applicazione mobile (`apps/alnetto`) interagisce con la persistenza unicamente tramite la facciata `AlNettoDataStore`, senza importare tabelle o DTO Drift interni.

---

## 4. Per Ogni Pull Request e Commit sul Main Branch

- [ ] **Formattazione Conforme**: `dart run tool/format_check_tool.dart check` non produce alcuna modifica pendente.
- [ ] **Limiti di Riga Rispettati**: `dart run tool/file_limits_tool.dart check` termina con successo (exit code 0).
- [ ] **Localizzazioni Valide e Ordinate**: I comandi `arb_tool check` e `arb_tool validate` completano con successo (exit code 0).
- [ ] **Sincronizzazione Atomica Versioni**: `dart run tool/version_sync_tool.dart check` conferma l'allineamento tra manifest e codice.
- [ ] **Integrità SSOT Database**: `dart run tool/schema_ssot_tool.dart check` attesta la totale coerenza tra `schema.dbml`, codice Drift e documentazione.
- [ ] **Linter Architetturale e Design System**: `dart run tool/alnetto_lints_tool.dart` termina con zero violazioni su tutte le 17 regole operative.
- [ ] **Zero Errori di Analisi Statica**: `flutter analyze` termina con zero errori, zero warning e zero info non ammessi (`--fatal-infos --fatal-warnings`).
- [ ] **Suite di Test Verde**: Tutti i test unitari, di persistenza, widget e di integrazione passano senza eccezioni.
- [ ] **Soglie di Copertura Rispettate**: La copertura del codice rispetta le quote minime (>= 95% per il dominio, >= 80% globale).
- [ ] **Motivazione dei Lint**: Nessuna regola di analisi statica è stata disattivata senza un commento esplicito che ne giustifichi la necessità.
- [ ] **Giustificazione delle Dipendenze**: Qualsiasi nuovo pacchetto aggiunto al `pubspec.yaml` è espressamente motivato, dopo aver verificato l'impossibilità di risolvere l'esigenza con l'SDK standard.
