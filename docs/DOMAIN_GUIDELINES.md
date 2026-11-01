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

## 4. Stato del Budget e Soglie di Allerta

### 4.1 Lo Stato del Budget è un Tipo
La condizione del budget (rispetto alla somma delle spese fisse nel periodo) non è un semplice colore o un flag booleano, ma uno stato semantico tipizzato appartenente a una gerarchia chiusa:
- **Sotto Budget (`UnderBudget`)**: Espone l'ammontare esatto del margine economico rimanente.
- **In Prossimità della Soglia (`NearLimit`)**: Attivato quando il totale impegna una percentuale critica del budget. Espone la quota residua prima del superamento.
- **Budget Superato (`OverBudget`)**: Espone l'ammontare esatto dell'esubero e del deficit.

### 4.2 Costanti con Nome
Le soglie percentuali per il calcolo dello stato (es. rapporto di allerta prefissato all'85% del totale) sono definite come costanti con nome all'interno del dominio e non possono essere duplicate o ridefinite nei widget dell'interfaccia grafica.

---

## 5. Purezza e Immutabilità delle Entità

- **Zero Dipendenze da Framework**: Le classi del dominio non contengono annotazioni di mapping di database, serializzatori JSON o riferimenti a librerie esterne di persistenza.
- **Immutabilità Completa**: Tutte le entità sono immutabili e supportano la clonazione controllata (`copyWith`).
- **Identificatori Tipizzati**: Gli ID delle entità (spesa, categoria, budget) hanno tipi dedicati (Value Object IDs) e non sono stringhe generiche intercambiabili.
- **Rappresentazione Visiva Agnostica**: Gli attributi grafici delle entità (es. icone e colori delle categorie) sono modellati tramite chiavi semantiche di tipo stringa (`iconKey`, `colorKey`). Il dominio resta al 100% agnostico rispetto a Flutter (`IconData`, `Color`), garantendo totale purezza e portabilità.
- **Validazione degli Invarianti nei Costruttori**: Gli invarianti di entità e value object (es. importi non negativi dove richiesto, giorni del mese validi 1-31, valute coerenti) sono verificati direttamente nei costruttori e nei factory method. Eventuali violazioni generano eccezioni tipizzate di dominio (`DomainException` / `ArgumentError`), garantendo che qualsiasi istanza in memoria sia matematicamente e logicamente valida fin dalla sua creazione.

> [!NOTE]
> **Invarianti e Integrità**: La validazione immediata alla costruzione impedisce la circolazione nel sistema di oggetti in stati parziali o inconsistenti.

---

## 6. Contratti dei Repository di Dominio

Le interfacce di repository (`CategoryRepository`, `BudgetRepository`, `ExpenseRepository`) risiedono nel modulo `alnetto_domain` e definiscono i seguenti vincoli semantici e comportamentali:

- **Reattività via Stream**: Le operazioni di osservazione (`watchCategories`, `watchExpenses`, `watchCurrentBudget`) emettono immediatamente uno snapshot iniziale e ri-emettono nuovi dati immutabili a ogni mutazione sottostante.
- **Idempotenza delle Cancellazioni**: I metodi `deleteCategory`, `deleteExpense` e `deleteBudget` sono strettamente idempotenti. La cancellazione di un ID inesistente completa con successo senza sollevare eccezioni.
- **Integrità Referenziale Applicativa**:
  - Il tentativo di eliminare una categoria attivamente referenziata da una o più spese solleva un `AppFailureException` con `CategoryInUseFailure`.
  - Il tentativo di salvare una spesa associata a un ID di categoria inesistente solleva un `AppFailureException` con `EntityNotFoundFailure`.
- **Atomicità delle Transazioni (ACID)**: Il salvataggio di spese composite con tabelle ponte (`ExpenseCategories`) viene eseguito in un'unica transazione atomica; in caso di errore viene eseguito il rollback totale, garantendo zero righe orfane o parziali.
- **Ordinamento Deterministico**: Tutte le letture di collezioni restituiscono liste ordinate in modo stabile e predicibile (es. per titolo o nome ascendente con spareggio per ID).
- **Confinamento degli Errori**: Nessuna eccezione tecnica a basso livello (es. `SqliteException`) può attraversare i confini del repository; tutti gli errori sono mappati sistematicamente in tipi della gerarchia algebrica `sealed class AppFailure`.

---

## 7. Tassonomia delle Spese: Il Modello a 8 Pilastri (HOW vs WHAT)

La classificazione delle spese in AlNetto si fonda sulla rigorosa separazione ortogonale tra la **natura contrattuale/finanziaria** del flusso di cassa (il **"COME"**) e il suo **ambito tematico** (il **"COSA"**).

```text
Spesa Ricorrente
 ├── Categoria Primaria (HOW - 100% Partizione Matematica)
 │    └── Uno degli 8 Pilastri di Sistema Immutabili
 └── Categorie Secondarie / Tag (WHAT - Esposizione Trasversale)
      └── 0..N Tag Tematici Personalizzabili dall'Utente
```

### 7.1 Categoria Primaria: Il "COME" (Veicolo Finanziario)
La categoria primaria definisce il rapporto contrattuale o il veicolo economico con cui il denaro esce.
- **Partizione Matematica al 100%**: Ogni spesa ha esattamente una categoria primaria. La somma delle quote delle categorie primarie coincide esattamente con il totale complessivo delle uscite (`sum(share) == total`).
- **Immutabilità di Sistema**: Le categorie primarie sono esclusivamente gli **8 Pilastri di Sistema**. Sono pre-seedate, non modificabili e non eliminabili dall'utente.
- **Divieto di Nomi Composti**: Ogni pilastro ha un nome rigorosamente atomico (es. *Canoni*, non *"Canoni & Noleggi"*; *Tributi*, non *"Tasse & Tributi"*).

### 7.2 Iscrizione degli 8 Pilastri di Sistema
Tutti gli 8 pilastri sono memorizzati e presentati in **ordine alfabetico assoluto**:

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

### 7.3 Categorie Secondarie: Il "COSA" (Ambito Tematico)
Le categorie secondarie rappresentano i tag tematici di appartenenza della spesa (es. *Casa*, *Auto*, *Famiglia*, *Lavoro*, *Tech*, *Salute*, *Hobby*):
- **Personalizzazione Libera**: L'utente può creare, rinominare, cambiare icona/colore ed eliminare liberamente le categorie secondarie (tag).
- **Esposizione Multi-dimensionale**: Una spesa può avere zero, uno o più tag secondari.
- **Protezione da Integrità Referenziale**: L'eliminazione di un tag secondario associato a spese richiede il disaccoppiamento preventivo (`CategoryInUseFailure`).

---

## 8. Modello Entrate & "Al Netto per te" (Safe to Spend)

### 8.1 Risoluzione dell'Entrata Effettiva Mensile
L'entrate di un mese solare (`YearMonth`) è modellata tramite l'aggregato `MonthlyIncome`, che implementa la seguente regola di precedenza contabile:

$$\text{EffectiveIncome} = \text{Override} \ ?? \ \text{BaseMonthlyIncome} \ ?? \ \text{Money.zero}()$$

- **Stipendio Base (`BaseMonthlyIncome`)**: Salario o introito mensile ricorrente predefinito memorizzato nel profilo utente (`user_profiles.base_monthly_income_minor_units`).
- **Override Mensile Puntuale (`MonthlyIncomeOverride`)**: Sovrascrittura puntuale per uno specifico mese/anno (es. tredicesima, bonus straordinario, ferie non retribuite o provvigioni variabili) con data e note esplicative.
- **Precedenza Contabile**: Se è registrato un override per il mese valutato, esso sostituisce interamente lo stipendio base per quel singolo periodo; se l'override viene eliminato, la capacità reddituale del mese ritorna deterministicamente allo stipendio base.

### 8.2 Semantica di "Al Netto per te" (Safe to Spend)
Il KPI cardine dell'applicazione non è un semplice limite di spesa artificiale ("budget"), ma la reale **capacità di spesa discrezionale netta** dopo aver onorato tutte le uscite fisse programmate nel mese:

$$\text{SafeToSpend} = \text{EffectiveIncome} - \text{TotalMonthlyExpenses}$$

Lo stato algebrico risultante `SafeToSpendStatus` è fortemente tipizzato:
- **Margine Confortevole (`ComfortableMargin`)**: Il rapporto tra uscite fisse ed entrata effettiva è inferiore alla soglia di guardia (default: 85%). L'utente dispone di ampio margine per spese voluttuarie e risparmio.
- **Margine Ristretto (`ConstrainedMargin`)**: Il totale delle spese fisse impegna tra l'85% e il 100% dell'entrata effettiva. Espone il margine residuo critico.
- **Disavanzo / Deficit (`Deficit`)**: Le spese fisse programmate superano rigorosamente l'entrata effettiva ($\text{TotalMonthlyExpenses} > \text{EffectiveIncome}$). Espone il disavanzo netto da coprire.

### 8.3 Contratto del Repository `IncomeRepository`
Le entrate sono persistite e osservate tramite il contratto `IncomeRepository`:
- `Stream<Money?> watchBaseIncome()` e `Future<void> setBaseIncome(Money? income)`
- `Stream<MonthlyIncomeOverride?> watchOverride(YearMonth ym)` e `Future<void> setOverride(MonthlyIncomeOverride override)`
- `Future<void> deleteOverride(YearMonth ym)` (idempotente)
- `Stream<MonthlyIncome> watchMonthlyIncome(YearMonth ym)` che emette reattivamente l'aggregato composto combinando lo stream dello stipendio base e quello dell'override specifico.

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
- In modalità **Spalmato**, `debitedThisMonth` cumula l'equivalente mensile delle spese il cui giorno di addebito è già trascorso nel mese.
- In modalità **Cassa Mese**, `cashDebitedThisMonth` cumula l'esborso reale delle uscite effettivamente già addebitate sul conto alla data di riferimento (`occurrencesDebitedInMonth * amount`), garantendo perfetta corrispondenza tra contabilità e saldo bancario.

### 9.3 Home Screen Widget: Adozione Esclusiva della Prospettiva Spalmato (Accrual)
A differenza della Dashboard interna all'applicazione — dove l'utente può alternare liberamente tra Spalmato e Cassa Mese tramite il selettore contestuale — l'**Home Screen Widget Android (Jetpack Glance)** adotta intenzionalmente e in modo esclusivo la sola prospettiva **Spalmato / Accrual (`monthlyEquivalent`)**:
- **Stabilità e Serenità sul Launcher**: Il widget sulla schermata Home dello smartphone ha lo scopo primario di trasmettere serenità e immediatezza cognitiva. Mostrare una cifra che subisce sbalzi improvvisi ed estremi da un mese all'altro (ad esempio da 400 € a 1.200 € per via di una polizza semestrale o del bollo auto concentrati in un dato mese) disorienterebbe l'utente sul launcher del telefono.
- **Invarianza dello Snapshot Finanziario**: La metrica *Al Netto per te* (`Safe to Spend`) e l'indicatore di impegno del reddito (`SafeToSpendStatus`) sincronizzati in `HomeWidgetSnapshot` riflettono rigorosamente il tenore di spesa fisso normalizzato ($\text{totalMonthly} = \sum \text{monthlyEquivalent}$), garantendo coerenza, prevedibilità e stabilità visiva continua.




