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


