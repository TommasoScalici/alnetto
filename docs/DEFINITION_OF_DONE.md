# Definition of Done (DoD)

Questo documento definisce i criteri di accettazione e la checklist di conformità obbligatoria per ogni elemento di codice introdotto in **AlNetto**.

---

## 1. Per Ogni Widget o Schermata (Screen)

- [ ] **Rispetto dei Token Visivi**: Il widget utilizza esclusivamente token definiti nel design system (colori, spaziature, raggi, tipografia). I controlli del linter personalizzato (`alnetto_lints`) passano senza errori.
- [ ] **Nessun Testo Hardcoded**: Tutte le stringhe visibili all'utente sono estratte nei file ARB. Ogni nuova chiave possiede la descrizione contestuale (`@key.description`) e i parametri tipizzati con esempio.
- [ ] **Anteprima Grafica Presente**: Il componente ha almeno una preview definita tramite l'annotazione di progetto. Se si tratta di uno screen, esistono preview per ciascuno stato significativo (vuoto, sotto budget, allerta, sforamento, errore) e lo screen reale viene utilizzato con provider overrides.
- [ ] **Registrazione nel Catalogo**: L'anteprima è censita nel catalogo globale e lo smoke test la attraversa con successo.
- [ ] **Copertura di Test UI e Accessibilità**: Il widget possiede test automatici sul comportamento delle interazioni. Gli screen verificano i target di tocco (>= 48dp), il contrasto cromatico e l'ingrandimento del testo al 200%.
- [ ] **Limite di Dimensione del File**: Il file sorgente non supera il tetto massimo di **250 righe** di codice.

---

## 2. Per Ogni Nuova Feature

- [ ] **Collocazione della Logica di Business**: Le regole di calcolo, validazione e bilancio risiedono nel modulo `alnetto_domain` e sono verificate da test unitari a tabella.
- [ ] **Stato Immutabile**: I controller espongono stati immutabili privi di campi pubblici mutabili o inizializzazioni asincrone nel costruttore.
- [ ] **Gestione degli Errori Tipizzata**: I possibili scenari di fallimento sono modellati come tipi specifici nella gerarchia `AppFailure` e tradotti con pattern matching esaustivo.
- [ ] **Navigazione Dichiarativa e Tipizzata**: I percorsi di accesso alla nuova funzionalità sono registrati con route tipizzate (`go_router`) e parametri identificativi tipizzati.

---

## 3. Per Ogni Pull Request e Commit sul Main Branch

- [ ] **Formattazione Conforme**: `dart format` non produce alcuna modifica pendente.
- [ ] **Localizzazioni Valide e Ordinate**: I comandi `arb_tool check` e `arb_tool validate` completano con successo (exit code 0).
- [ ] **Zero Errori di Analisi Statica**: `flutter analyze` termina con zero errori, zero warning e zero info non ammessi (`--fatal-infos --fatal-warnings`).
- [ ] **Suite di Test Verde**: Tutti i test unitari, di persistenza, widget e di integrazione passano senza eccezioni.
- [ ] **Soglie di Copertura Rispettate**: La copertura del codice rispetta le quote minime (>= 95% per il dominio, >= 80% globale).
- [ ] **Motivazione dei Lint**: Nessuna regola di analisi statica è stata disattivata senza un commento esplicito che ne giustifichi la necessità.
- [ ] **Giustificazione delle Dipendenze**: Qualsiasi nuovo pacchetto aggiunto al `pubspec.yaml` è espressamente motivato, dopo aver verificato l'impossibilità di risolvere l'esigenza con l'SDK standard.
