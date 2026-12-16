# Linee Guida del Dominio Finanziario

Questo documento descrive le regole di business, l'integrità dei calcoli finanziari e i vincoli concettuali del modulo `alnetto_domain`.

---

## 1. Integrità dei Dati Monetari

### 1.1 Divieto Assoluto dei Numeri in Virgola Mobile (`double`)
L'utilizzo dei tipi in virgola mobile per la rappresentazione di importi finanziari è categoricamente vietato. I formati IEEE 754 introducono imprecisioni di approssimazione e accumulo di arrotondamento inaccettabili in un contesto contabile.

### 1.2 Rappresentazione in Unità Minori (Centesimi)
- Gli importi monetari sono modellati come tipi dedicati a costo zero a runtime che incapsulano internamente un valore intero rappresentante i **centesimi**.
- Operazioni di base nel dominio: addizione, sottrazione, confronto e verifica del segno.
- Operazioni di moltiplicazione e divisione (es. ripartizioni e conversioni temporali) devono applicare strategie di arrotondamento esplicite, deterministiche e rigorosamente testate.

### 1.3 Gestione delle Valute e Formattazione
- La valuta è gestita tramite codici standard ISO 4217 (con default impostato su EUR).
- **Separazione della formattazione**: Il dominio non genera né gestisce stringhe formattate con simboli monetari o separatori di decimali. La formattazione visiva dell'importo è di competenza esclusiva dello strato di presentazione, che applica i formattatori della lingua attiva (inclusa la gestione della virgola italiana).

### 1.4 Soglia Massima Monetaria e Protezione da Overflow
- Per prevenire errori di overflow sugli interi a 64 bit o il troncamento delle cifre in interfaccia, tutti gli importi di entrata e spesa sono vincolati a un massimale applicativo deterministico di **999.999,99 €** (`Money.maxAllowedMinorUnits = 99999999` centesimi).
- I campi di inserimento nello strato di presentazione applicano congiuntamente la validazione del dominio e il limite di digitazione (`maxLength: 10`), bloccando importi non validi prima della persistenza.

---

## 2. Modellazione delle Ricorrenze

Le spese monitorate da AlNetto hanno natura periodica e ripetuta.

### 2.1 Gerarchia Chiusa dei Cicli di Spesa
Le tipologie di ricorrenza supportate sono modellate come una gerarchia algebrica chiusa (`sealed`), che comprende:
- **Settimanale**: Definita dal giorno della settimana associato.
- **Mensile**: Definita dal giorno solare del mese (1-31).
- **Intervallo di Mesi (Ogni N Mesi)**: Definita dal numero di mesi dell'intervallo e dal giorno del mese (es. trimestrale, semestrale).
- **Annuale**: Definita da mese e giorno specifici dell'anno.

### 2.2 Calcolo Deterministico dell'Equivalente Mensile
Il motore di calcolo del dominio converte ogni periodicità nel suo corrispondente valore economico mensile (normalizzazione del budget):
- Le formule di equivalenza devono arrotondare in modo esplicito alle unità intere di centesimo (`RoundingMode.halfUp`).
- L'algoritmo di conversione deve sfruttare il pattern matching esaustivo: l'aggiunta di una nuova forma di ricorrenza richiede al programmatore di aggiornare tutti i punti di calcolo, pena il fallimento della compilazione.
- **Specifiche delle conversioni**:
  - **Settimanale (`Weekly`)**: segue lo standard contabile annuale su 52 settimane: `(amount * 52) / 12` con arrotondamento all'intero di centesimo più vicino (`halfUp`).
  - **Mensile (`Monthly`)**: l'importo resta invariato (`amount`).
  - **Intervallo di Mesi (`EveryNMonths`)**: `amount / intervalMonths` con arrotondamento `halfUp`.
  - **Annuale (`Yearly`)**: `amount / 12` con arrotondamento `halfUp`.

---

## 3. Gestione del Tempo e Casi Limite di Calendario

### 3.1 Iniezione del Tempo
È severamente proibito effettuare chiamate dirette al tempo di sistema corrente all'interno della logica di dominio. L'orologio deve essere sempre iniettato come dipendenza astratta, rendendo i calcoli temporali deterministici e riproducibili nei test.

### 3.2 Matrice dei Casi Limite Temporali
Tutti i calcoli basati sulle scadenze e sui calendari devono essere verificati da test tabellari che coprono sistematicamente:
- **Giorno 31 nei mesi brevi**: Spesa fissata al 31 in mesi da 30 giorni (aprile, giugno, settembre, novembre) o 28/29 giorni (febbraio).
- **Anni bisestili**: Ricorrenze annuali o mensili impostate sul 29 febbraio verificate su sequenze di anni ordinari e bisestili.
- **Transizioni di Ora Legale (DST)**: Calcoli di intervallo attraverso cambi di fuso o passaggi solare/legale per evitare sfasamenti orari.
- **Scadenze pregresse**: Spese con data di fine già trascorsa rispetto all'orizzonte di calcolo.
- **Spese sospese**: Gestione di elementi temporaneamente in pausa che non devono incidere sul calcolo del mese corrente.

---

## 4. Stato del Margine di Spesa e Soglie di Allerta (`SafeToSpendStatus`)

### 4.1 La Condizione Finanziaria è un Tipo Algebrico Sigillato
La condizione della capacità di spesa rispetto al reddito e alle spese fisse non è un semplice colore o un flag booleano, ma uno stato semantico fortemente tipizzato appartenente a una gerarchia algebrica sigillata (`sealed class SafeToSpendStatus`):
- **Margine Confortevole (`ComfortableMargin`)**:
  - Attivato quando il totale delle spese fisse impegna una percentuale strettamente inferiore alla soglia di attenzione (default: 85% dell'entrata effettiva).
  - Espone l'ammontare esatto del margine discrezionale disponibile (`safeToSpend`).
- **Margine Ristretto (`ConstrainedMargin`)**:
  - Attivato quando le spese fisse impegnano tra l'85% e il 100% dell'entrata effettiva.
  - Segnala una zona di potenziale tensione finanziaria prima dell'erosione totale del risparmio mensile. Espone la quota residua prima del pareggio o disavanzo.
- **Disavanzo / Deficit (`Deficit`)**:
  - Attivato quando le spese fisse programmate superano rigorosamente l'entrata effettiva ($\text{TotalExpenses} > \text{EffectiveIncome}$).
  - Espone l'ammontare esatto dell'esubero/deficit da colmare.

### 4.2 Precisione Aritmetica delle Soglie (Integer Minor Units)
Per prevenire qualsiasi instabilità o errore di arrotondamento legato ai numeri in virgola mobile (`double`), il calcolo della soglia di allerta in `SafeToSpendStatus.calculate` adotta confronti basati direttamente su unità minori intere (centesimi):
$$\text{warningThresholdMinorUnits} = \text{round}(\text{effectiveIncome.minorUnits} \times \text{warningThreshold})$$
Il confronto $\text{totalExpenses.minorUnits} \ge \text{warningThresholdMinorUnits}$ opera quindi esclusivamente tra interi (`int`), garantendo un determinismo matematico assoluto in ogni valuta e su ogni piattaforma.

---

## 5. Purezza e Immutabilità delle Entità

- **Zero Dipendenze da Framework**: Le classi del dominio non contengono annotazioni di mapping di database, serializzatori JSON o riferimenti a librerie esterne di persistenza.
- **Immutabilità Completa**: Tutte le entità sono immutabili e supportano la clonazione controllata (`copyWith`).
- **Identificatori Tipizzati**: Gli ID delle entità (spesa, categoria, profilo, override, intervallo di pausa) hanno tipi dedicati (Value Object IDs) e non sono stringhe generiche intercambiabili.
- **Rappresentazione Visiva Agnostica**: Gli attributi grafici delle entità (es. icone e colori delle categorie) sono modellati tramite chiavi semantiche di tipo stringa (`iconKey`, `colorKey`). Il dominio resta al 100% agnostico rispetto a Flutter (`IconData`, `Color`), garantendo totale purezza e portabilità.
- **Validazione degli Invarianti nei Costruttori**: Gli invarianti di entità e value object (es. importi non negativi dove richiesto, giorni del mese validi 1-31, valute coerenti) sono verificati direttamente nei costruttori e nei factory method. Eventuali violazioni generano eccezioni tipizzate di dominio (`DomainException` / `ArgumentError`), garantendo che qualsiasi istanza in memoria sia matematicamente e logicamente valida fin dalla sua creazione.

> [!NOTE]
> **Invarianti e Integrità**: La validazione immediata alla costruzione impedisce la circolazione nel sistema di oggetti in stati parziali o inconsistenti.

---

## 6. Contratti dei Repository di Dominio

Le interfacce dei repository risiedono nel modulo puro `alnetto_domain` e definiscono i seguenti contratti formali:
- **`CategoryRepository`**: Gestione del catalogo delle categorie primarie (8 pilastri) e dei tag secondari. Supporta l'osservazione reattiva con filtro (`watchCategories({bool includeHidden = true})`), il mascheramento dei pilastri (`hideCategory(id)`, `unhideCategory(id)`) e la protezione da integrità referenziale e unicità (`CategoryCannotBeHiddenFailure`, `CategoryInUseFailure`, `CategoryNameAlreadyExistsFailure`).
- **`ExpenseRepository`**: Ciclo di vita delle spese fisse ricorrenti (`watchExpenses`, `getExpenseById`, `saveExpense`, `deleteExpense`), transazioni atomiche con tabelle ponte e filtraggio temporale.
- **`IncomeRepository`**: Gestione persistente delle entrate mensili (stipendio base ricorrente `watchBaseIncome`/`setBaseIncome` e override puntuali per mese solare `watchOverrides`/`setOverride`/`deleteOverride`).
- **`UserProfileRepository`**: Gestione del profilo utente locale (`watchProfile`, `saveProfile`, `deleteProfile`), inclusa la persistenza della modalità di visualizzazione della dashboard (`dashboardDisplayMode`).

### 6.1 Vincoli Semantici e Comportamentali Comuni
- **Reattività via Stream**: Le operazioni di osservazione (`watch*`) emettono immediatamente uno snapshot iniziale e ri-emettono nuovi dati immutabili a ogni mutazione sottostante.
- **Idempotenza delle Cancellazioni**: I metodi di eliminazione sono strettamente idempotenti. La cancellazione di un ID inesistente completa con successo senza sollevare eccezioni.
- **Integrità Referenziale Applicativa**:
  - Il tentativo di eliminare una categoria attivamente referenziata da una o più spese solleva `CategoryInUseFailure`.
  - Il tentativo di nascondere un pilastro di sistema associato a spese attive solleva `CategoryCannotBeHiddenFailure`.
  - Il tentativo di salvare una categoria con nome duplicato (confronto case-insensitive e trimmed rispetto ad altri ID) solleva `CategoryNameAlreadyExistsFailure`.
  - Il tentativo di salvare una spesa associata a un ID di categoria inesistente solleva `EntityNotFoundFailure`.
- **Atomicità delle Transazioni (ACID)**: Il salvataggio di spese composite con tabelle ponte (`ExpenseCategories`), nonché le operazioni di salvataggio e mascheramento delle categorie (`saveCategory`, `hideCategory`), vengono eseguiti in un'unica transazione atomica; in caso di errore viene eseguito il rollback totale, garantendo zero righe orfane o race condition.
- **Ordinamento Deterministico**: Tutte le letture di collezioni restituiscono liste ordinate in modo stabile e predicibile (es. per titolo o nome ascendente con spareggio per ID).
- **Confinamento degli Errori**: Nessuna eccezione tecnica a basso livello (es. `SqliteException`) può attraversare i confini del repository; tutti gli errori sono mappati sistematicamente in tipi della gerarchia algebrica `sealed class AppFailure`.

---

## 7. Tassonomia delle Spese: Il Modello a 8 Pilastri (HOW vs WHAT)

La classificazione delle spese in AlNetto si fonda sulla rigorosa separazione ortogonale tra la **natura contrattuale/finanziaria** del flusso di cassa (il **"COME"**) e il suo **ambito tematico** (il **"COSA"**).

```text
Spesa Ricorrente
 ├── Categoria Primaria (HOW - 100% Partizione Matematica)
 │    └── Uno degli 8 Pilastri di Sistema (con visibilità configurabile)
 └── Categorie Secondarie / Tag (WHAT - Esposizione Trasversale)
      └── 0..N Tag Tematici Personalizzabili dall'Utente
```

### 7.1 Categoria Primaria: Il "COME" (Veicolo Finanziario)
La categoria primaria definisce il rapporto contrattuale o il veicolo economico con cui il denaro esce.
- **Partizione Matematica al 100%**: Ogni spesa ha esattamente una categoria primaria. La somma delle quote delle categorie primarie coincide esattamente con il totale complessivo delle uscite (`sum(share) == total`).
- **Definizione Immutabile nel Codice**: Le categorie primarie sono esclusivamente gli **8 Pilastri di Sistema**. Sono pre-seedate e i loro identificatori, nomi canonici, icone e colori predefiniti non possono essere alterati o eliminati.
- **Divieto di Nomi Composti**: Ogni pilastro ha un nome rigorosamente atomico (es. *Canoni*, non *"Canoni & Noleggi"*; *Tributi*, non *"Tasse & Tributi"*).

### 7.2 Iscrizione degli 8 Pilastri e Flessibilità di Visibilità (`isHidden`)
Gli 8 pilastri sono memorizzati e presentati in **ordine alfabetico assoluto**:

| # | Nome Italiano | Nome Inglese | Identificatore | Icon Key | Color Key | Descrizione / Ambito Applicativo |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | **Abbonamenti** | Subscriptions | `cat-subscriptions` | `subscriptions` | `indigo` | Servizi digitali, streaming, software, palestre e club |
| 2 | **Assicurazioni** | Insurance | `cat-insurance` | `health_and_safety` | `rose` | Polizze per veicoli, casa, salute, vita e tutela legale |
| 3 | **Canoni** | Leases | `cat-leases` | `home` | `amber` | Affitti di immobili, locazioni e noleggi a lungo termine |
| 4 | **Finanziamenti** | Loans | `cat-loans` | `account_balance` | `blue` | Mutui ipotecari, prestiti personali e debiti bancari |
| 5 | **Rateizzazioni** | Installments | `cat-installments` | `shopping_bag` | `purple` | Acquisti dilazionati a rate brevi e Buy Now Pay Later |
| 6 | **Rette** | Tuition & Care | `cat-care` | `school` | `teal` | Asili nido, rette scolastiche, mense e strutture di cura/RSA |
| 7 | **Tributi** | Taxes | `cat-taxes` | `receipt_long` | `slate` | Tasse periodiche, bollo auto, imposte e quote ordini/albi |
| 8 | **Utenze** | Utilities | `cat-utilities` | `bolt` | `cyan` | Forniture energetiche, acqua, telefonia, fibra e condominio |

#### 7.2.1 Disabilitazione dei Pilastri Non Utilizzati
Pur mantenendo la loro definizione immutabile nel database, l'utente ha la facoltà di **disattivare/nascondere i pilastri non pertinenti al proprio stile di vita** (es. disattivare *Rette* se non si hanno figli a carico, o *Canoni* se si vive in casa di proprietà):
- **Stato `isHidden`**: Il flag booleano `isHidden` (default: `false`, memorizzato come intero `0/1` in SQLite) traccia se il pilastro è attivo o disattivato.
- **Guardrail di Integrità (`CategoryCannotBeHiddenFailure`)**: Un pilastro **NON può essere disattivato** se esistono spese attive collegate ad esso. Il repository solleva un'eccezione tipizzata bloccante che impedisce la disattivazione e restituisce il conteggio esatto delle spese collegate da riassegnare o eliminare preventivamente.
- **Filtro nel Flusso di Inserimento**: I form di spesa interrogano il repository con `includeHidden: false`, evitando di proporre pilastri disattivati durante la creazione o modifica delle spese.
- **Filtro nei Motori di Suggerimento**: Sia l'euristica locale (`LocalSmartCategorizer`) sia l'AI cloud escludono categoricamente i pilastri disattivati dai suggerimenti predittivi e dall'autofill on-device.

### 7.3 Categorie Secondarie: Il "COSA" (Ambito Tematico)
Le categorie secondarie rappresentano i tag tematici di appartenenza della spesa (es. *Casa*, *Auto*, *Famiglia*, *Lavoro*, *Tech*, *Salute*, *Hobby*):
- **Personalizzazione Libera**: L'utente può creare, rinominare, cambiare icona/colore ed eliminare liberamente le categorie secondarie (tag).
- **Esposizione Multi-dimensionale**: Una spesa può avere zero, uno o più tag secondari.
- **Protezione da Integrità Referenziale**: L'eliminazione di un tag secondario associato a spese richiede il disaccoppiamento preventivo (`CategoryInUseFailure`).

---

## 8. Modello Entrate, "Al Netto per te" & Domain Service `MonthlyFinancialSummary`

### 8.1 Risoluzione dell'Entrata Effettiva Mensile
L'entrata di un mese solare (`YearMonth`) è modellata tramite l'aggregato `MonthlyIncome`, che implementa la seguente regola di precedenza contabile:

$$\text{EffectiveIncome} = \text{Override} \ ?? \ \text{BaseMonthlyIncome} \ ?? \ \text{Money.zero}()$$

- **Stipendio Base (`BaseMonthlyIncome`)**: Salario o introito mensile ricorrente predefinito memorizzato nel profilo utente (`user_profiles.base_monthly_income_minor_units` e `base_monthly_income_currency_code`).
- **Override Mensile Puntuale (`MonthlyIncomeOverride`)**: Sovrascrittura puntuale per uno specifico mese/anno (es. tredicesima, bonus straordinario, ferie non retribuite o provvigioni variabili) con data e note esplicative.
- **Precedenza e Igiene Contabile**: Se è registrato un override per il mese valutato, esso sostituisce interamente lo stipendio base per quel singolo periodo; se l'override viene eliminato, la capacità reddituale del mese ritorna deterministicamente allo stipendio base. Per prevenire stati ridondanti o etichette *Variata* fuorvianti, un override numericamente identico allo stipendio base e privo di note non viene salvato (e rimuove l'eventuale override preesistente).

### 8.2 Semantica di "Al Netto per te" (Safe to Spend)
Il KPI cardine dell'applicazione non è un semplice limite di spesa artificiale ("budget"), ma la reale **capacità di spesa discrezionale netta** dopo aver onorato tutte le uscite fisse programmate nel mese:

$$\text{SafeToSpend} = \text{EffectiveIncome} - \text{TotalMonthlyExpenses}$$

### 8.3 Domain Aggregate Service: `MonthlyFinancialSummary`
Tutti i calcoli mensili sono centralizzati in un unico servizio puro e aggregato di dominio: `MonthlyFinancialSummary`.

Il factory method deterministico `MonthlyFinancialSummary.compute(...)` riceve:
- `expenses`: Collezione delle spese da valutare.
- `mode`: Prospettiva attiva (`DashboardDisplayMode.accrual` vs `DashboardDisplayMode.cashFlow`).
- `evalDate`: Data di valutazione per determinare addebiti trascorsi e residui.
- `income`: Entrata mensile aggregata opzionale (`MonthlyIncome`).
- `warningThreshold`: Soglia di attenzione (default: 85%).

E restituisce un'istanza immutabile contenente:
- `totalExpenses`: Totale delle spese fisse nel mese (ammortizzato in Accrual, effettivo in CashFlow).
- `debitedExpenses`: Quota già addebitata alla data di riferimento.
- `remainingExpenses`: Quota ancora da addebitare nel mese.
- `safeToSpend`: Capacità di spesa netta ("Al Netto per te").
- `safeToSpendStatus`: Stato tipizzato (`ComfortableMargin`, `ConstrainedMargin`, `Deficit`).
- `committedRatio`: Rapporto tra spese fisse e reddito (0.0 .. 2.0).
- `debitedRatio`: Progresso degli addebiti nel mese (0.0 .. 1.0).

Questo aggregato funge da **Single Source of Truth** per il calcolo finanziario mensile: `DashboardController`, `HomeWidgetSyncCoordinator` e la schermata Analytics delegano direttamente a esso, garantendo il pieno rispetto del principio DRY e l'assoluta parità contabile tra schermate interne e widget di sistema.

---

## 9. Risoluzione della Dissonanza Cognitiva: Doppia Vista in Dashboard

Al fine di evitare il disorientamento cognitivo dell'utente causato da grandi uscite periodiche o annuali (es. assicurazione auto annuale da 600 € in ottobre o bolli auto), il dominio implementa una doppia prospettiva di calcolo ortogonale:

### 9.1 Modalità di Visualizzazione (`DashboardDisplayMode`)
- **Spalmato / Media (`DashboardDisplayMode.accrual`)**:
  - Calcola la spesa mensile normalizzata (`monthlyEquivalent`) ammortizzando linearmente ogni ricorrenza periodica o annuale sui 12 mesi dell'anno.
  - Finalità: **Pianificazione dello stile di vita e stabilità del tenore di spesa nel lungo periodo**.
- **Cassa Mese / Esborso Effettivo (`DashboardDisplayMode.cashFlow`)**:
  - Calcola esclusivamente i debiti di cassa effettivi che ricadono nel mese di calendario selezionato:
    $$\text{Weekly} \times N_{\text{occurrences}} + \text{Monthly} + \text{Periodic/Yearly (se ricade nel mese)}$$
  - Finalità: **Controllo della liquidità del conto corrente e protezione dalle tensioni finanziarie a breve termine**.

### 9.2 Tracciamento del Progresso degli Addebiti
Il calcolo degli importi addebitati e residui nel mese si adatta deterministicamente alla modalità attiva:
- In modalità **Spalmato**, `debitedExpenses` cumula l'equivalente mensile delle spese il cui giorno di addebito è già trascorso nel mese.
- In modalità **Cassa Mese**, `debitedExpenses` cumula l'esborso reale delle uscite effettivamente già addebitate sul conto alla data di riferimento (`occurrencesDebitedInMonth * amount`), garantendo perfetta corrispondenza tra contabilità e saldo bancario.

### 9.3 Persistenza della Preferenza nel Profilo Utente
La modalità di visualizzazione attiva selezionata dall'utente (`accrual` vs `cashFlow`) è **persistita in modo durevole** nel database SQLite all'interno della tabella `user_profiles` (`dashboard_display_mode`). All'avvio dell'applicazione o dopo un riavvio, la dashboard ripristina fedelmente l'ultima modalità scelta dall'utente senza costringerlo a riselezionarla a ogni apertura.

### 9.4 Home Screen Widget: Configurazione Per-Istanza (`accrual` Default / `cashFlow` Opzionale)
A differenza della Dashboard interna all'applicazione — dove l'utente alterna in tempo reale tra Spalmato e Cassa Mese tramite il selettore contestuale persistito in `user_profiles.dashboard_display_mode` — l'**Home Screen Widget Android (Jetpack Glance)** supporta la **configurazione nativa per-istanza Android 12+** (`reconfigurable|configuration_optional` tramite `AlNettoWidgetConfigActivity`):
- **Default immediato (`accrual` / Spalmato) senza attrito**: Ogni nuova istanza aggiunta al launcher parte immediatamente in modalità **Spalmato / Accrual (`monthlyEquivalent`)**, senza popup bloccanti in fase di posizionamento, trasmettendo stabilità e serenità cognitiva sul launcher.
- **Scelta opzionale `cashFlow` (Cassa mese)**: Dal menu *Configura* (icona matita) del launcher Android 12+, ciascuna istanza del widget può essere configurata indipendentemente su **Spalmato** o **Cassa mese** (`widget_mode_<appWidgetId>`, pulita in `onDeleted`), rendendo possibile affiancare anche due widget con prospettive diverse.
- **Dual-Snapshot a 0 ms & Rollover Giornaliero**: `HomeWidgetSyncCoordinator` calcola e serializza in un unico passaggio entrambi i set di metriche (`accrual` + `cashFlow`) tramite `MonthlyFinancialSummary.compute(...)` in `HomeWidgetSnapshot`, così il cambio di modalità sul launcher è istantaneo (0 ms) senza risvegliare Flutter; inoltre `CalendarRolloverCoordinator` invoca esplicitamente `syncHomeWidget()` al cambio di giorno/mese.
- **Indicazione visiva adattiva e indipendenza dalla Dashboard**: Sul layout compatto 2×2 la modalità è mostrata inline sopra l'importo (`AL NETTO · SPALMATO` / `AL NETTO · CASSA`; EN: `REMAINING · AVG` / `REMAINING · CASH`), mentre sul layout ampio 4×2 appare come pillola M3 accanto al titolo `AlNetto` (`Spalmato` / `Cassa mese`; EN: `Amortized` / `Monthly cash`). Il tap sul widget apre `/dashboard` senza alterare `dashboardDisplayMode` nell'app.

---

## 10. Gestione Spese e Utenze a Importo Flottante (Floating / Variable Bills)

Le utenze domestiche (luce, gas, acqua, telefonia a consumo) presentano importi che variano a ogni ciclo di fatturazione, ma condividono una cadenza temporale periodica prevedibile (mensile, bimestrale, trimestrale).

Per conciliare la pianificazione previsionale con il tracciamento puntuale del conto corrente, AlNetto adotta un **modello a doppio ruolo** all'interno dell'entità `Expense`:

### 10.1 Struttura e Invarianti di Dominio
- **`isVariableAmount: bool`** (default: `false`): Flag di dominio che contrassegna l'utenza o spesa come avente importi variabili/flottanti.
- **`amount: Money` (Stima media di riferimento)**: Rappresenta la baseline previsionale stimata dell'addebito. Viene utilizzata per calcolare il `monthlyEquivalent` sia in vista Spalmato che nella pianificazione del budget annuale.
- **`lastBilledAmount: Money?` (Ultima bolletta registrata)**: L'importo monetario effettivo dell'ultima bolletta ricevuta e pagata/in scadenza. Deve condividere la medesima `Currency` dell'entità e non può essere negativo (`ArgumentError`).
- **`lastBilledDate: DateTime?` (Data di riferimento bolletta)**: Normalizzata a sola data (`CalendarUtils.dateOnly`), indica la data di emissione o addebito della bolletta registrata.

### 10.2 Regole di Calcolo tra Competenza e Flusso di Cassa
1. **Accrual / Spalmato (`monthlyEquivalent`)**:
   Rimane ancorato deterministicamente alla stima media `amount`. In questo modo, l'indicatore *Al Netto per te* e il margine di spesa non subiscono distorsioni o picchi artificiali tra un mese di conguaglio e uno ordinario.
2. **Cashflow / Cassa (`cashOutflowInMonth`, `cashDebitedInMonth` & `ExpenseReminderCalculator`)**:
   Il domain aggregate verifica se per il mese/anno analizzato è stata registrata una bolletta effettiva tramite `hasBillForMonth(year, month)` (e `ExpenseReminderCalculator` applica la medesima regola sul mese della scadenza, generando inoltre ID notifica deterministici tramite FNV-1a a 31 bit).
   - Se `true`: il flusso di cassa reale adotta `lastBilledAmount!`.
   - Se `false`: il flusso di cassa adotta la stima media `amount` come fallback prudenziale.
3. **Persistenza, Backup e Sincronizzazione Cloud**:
   La triade `(isVariableAmount, lastBilledAmount, lastBilledDate)` è integrata in Drift SQLite schema v6, codificata nel backup JSON con retrocompatibilità per vecchi snapshot, e sincronizzata in Firestore su `FirestoreExpenseMapper`.

---

## 11. Ciclo di Vita Contrattuale, Sospensioni Temporanee & Integrità Storica

### 11.1 Il Principio dell'Integrità Storica Contabile
In un sistema di gestione finanziaria rigoroso, le spese ricorrenti non sono semplici record mutabili a piacimento: rappresentano una serie temporale di impegni contrattuali e uscite di cassa distribuite nel tempo.
Modificare retroattivamente le condizioni di un contratto (ad esempio un rincaro del canone internet o un aumento della rata del mutuo) comporterebbe la corruzione retroattiva dei bilanci dei mesi passati, alterando metriche consolidate, report di sostenibilità e proiezioni storiche.

### 11.2 Successione Contrattuale (`ContractSuccession`)
Quando l'utente modifica i parametri contrattuali fondamentali (`amount`, `recurrence` o `primaryCategory`) di una spesa la cui decorrenza precede il mese corrente (`startDate < DateTime(now.year, now.month, 1)`), il sistema presenta all'utente una scelta esplicita tramite `ContractChangeIntentSheet`:
1. **Nuova tariffa da oggi (Consigliato - `ContractChangeIntent.newRateFromToday`)**:
   - Esegue la successione contrattuale deterministica via `ContractSuccession.execute(...)`.
   - Il contratto precedente viene ritirato e congelato impostando il suo `endDate` all'ultimo giorno del mese solare precedente (`DateTime(now.year, now.month, 0)`).
   - Viene generato un nuovo contratto successore con `startDate` al 1° giorno del mese corrente, `previousExpenseId` collegato alla spesa ritirata e i nuovi termini contrattuali.
   - Tutti i bilanci, i grafici storici e le analisi dei mesi passati restano fedeli al centesimo a quanto effettivamente addebitato all'epoca.
2. **Correggi un errore (`ContractChangeIntent.fixTypo`)**:
   - Riservato alla correzione retroattiva di refusi di digitazione o errori di configurazione iniziale.
   - Aggiorna il contratto in-place mantenendo il medesimo `id` e aggiornando tutti i mesi coperti dalla decorrenza originale.

### 11.3 Sospensioni Temporanee (`ExpensePauseInterval`)
Per gestire interruzioni stagionali (es. sospensione estiva dell'abbonamento in palestra) o pause temporanee del servizio:
- Ogni sospensione viene formalizzata come entità di dominio `ExpensePauseInterval(id, expenseId, pausedFrom, pausedUntil, createdAt)`.
- **Indefinita o Programmata**: l'utente può sospendere a tempo indeterminato (fino a riattivazione manuale) o prefissare una data di riattivazione automatica.
- **Impatto sul Flusso di Cassa**: il metodo `isPausedAt(date)` e l'aggregato `ExpenseCashFlowX` escludono le scadenze e azzerano le uscite previste per tutti i mesi inclusi nell'intervallo di sospensione, senza cancellare la memoria dei mesi attivi passati.
- **Riattivazione (`resumeAt`)**: chiude gli intervalli di pausa aperti alla data corrente e ripristina la normale cadenza di fatturazione.

### 11.4 Disdetta e Archiviazione vs Eliminazione Definitiva
1. **Termina Contratto (`terminateAt(date)`)**:
   - Imposta la data di scadenza contrattuale `endDate` alla data odierna (`CalendarUtils.dateOnly(now)`).
   - Il contratto cessa immediatamente di concorrere alle uscite future e ai promemoria, ma rimane intatto nel database, conservando la cronologia contabile passata e le analisi storiche.
   - Nella lista delle spese viene contrassegnato con il badge semantico *Terminata* e opacità visiva ridotta.
2. **Eliminazione Definitiva (`deleteExpense(id)`)**:
   - Operazione distruttiva di cancellazione fisica dal database locale SQLite e dalla sincronizzazione cloud.
   - Riservata esclusivamente a inserimenti errati o spese fittizie.
   - È protetta da un dialogo di avviso critico ad alta visibilità che spiega la perdita irrecuperabile dello storico e invita l'utente a preferire la disdetta del contratto.

