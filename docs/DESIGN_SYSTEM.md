# Design System di AlNetto (Material Design 3)

Questo documento definisce le regole visive, la gerarchia dei token e i vincoli di interfaccia grafica dell'applicazione **AlNetto**, conformi allo standard **Material Design 3 (M3)** per dispositivi mobili Android.

---

## 1. Principi e Identità Visiva

1. **Material Design 3 Puro**: Il design sfrutta le convenzioni di M3. La profondità tra elementi si esprime tramite livelli di superficie tonale (`surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`, `surfaceContainerHighest`), non attraverso ombreggiature marcate o stili scheuomorfi.
2. **Unico Builder del Tema (DRY)**: I temi chiaro e scuro devono essere generati da un'unica funzione di composizione centralizzata. È vietato duplicare la configurazione dei componenti in blocchi separati per light e dark: la logica comune risiede in un solo punto e varia unicamente in base allo schema cromatico e all'estensione semantica.
3. **Component Theme Completi**: Tutti i componenti standard (Card, Bottoni, Input, BottomSheet, Dialoghi, AppBar) sono configurati esaustivamente a livello di tema globale. I singoli widget nell'interfaccia non devono applicare stili locali o parametri grafici ad hoc per ottenere l'aspetto standard di sistema.
4. **Offline e Determinismo**: I font (*Plus Jakarta Sans*) sono distribuiti come asset inclusi nel pacchetto applicativo. È vietato il download di font da remoto durante l'esecuzione dell'app, sia per rispetto della privacy sia per garantire che i test di regressione visiva siano deterministici su qualsiasi ambiente.

---

## 2. Gerarchia e Classificazione dei Token

Tutti i token risiedono all'interno del modulo `alnetto_design_system` e sono organizzati secondo una gerarchia rigorosa:

### 2.1 Palette Primitiva
- Raccoglie i valori cromatici esadecimali primari.
- **Visibilità**: Le costanti di palette sono private al package del design system e inaccessibili direttamente ai layer esterni o ai widget di presentazione.

### 2.2 Token del ColorScheme (Material 3)
- Rappresentano i ruoli funzionali del colore previsti dalle specifiche M3 (Primary, Secondary, Tertiary, Surface, Error e relativi ruoli On-*).
- Vengono costruiti esclusivamente attingendo dalla palette primitiva privata, senza mai definire colori letterali isolati.

### 2.3 Colori Semantici di Dominio (`ThemeExtension`)
I concetti finanziari dell'applicazione sono mappati tramite un'estensione dedicata del tema:
- **`budgetSafe`**: Indica che il saldo spese si mantiene entro limiti di sicurezza.
- **`budgetWarning`**: Evidenzia l'avvicinamento alla soglia critica del budget.
- **`budgetOver`**: Segnala il superamento del tetto massimo di spesa.
- **`expense`**: Tono identificativo per uscite e addebiti ricorrenti.
- **`income`**: Tono identificativo per entrate e capienza disponibile.

### 2.4 Token di Spaziatura (`AppSpacing`)
Tutti i distanziamenti, i margini e i padding seguono una scala uniforme a griglia di 4/8dp:
- `xs`: 4dp
- `sm`: 8dp
- `md`: 12dp
- `lg`: 16dp
- `xl`: 24dp
- `xxl`: 32dp

### 2.5 Token di Raggio (`AppRadii`)
La curvatura degli angoli è vincolata a una scala standard:
- `sm`: 8dp (bottoni, chip, elementi compatti)
- `md`: 16dp (card, riquadri delle spese, contenitori)
- `lg`: 24dp (dialoghi modali, bottom sheet)
- `pill`: Arrotondamento circolare completo per indicatori di stato e pillole

### 2.6 Token di Movimento e Durate (`AppMotion`)
Le animazioni di transizione, i feedback e le micro-interazioni utilizzano durate e curve standardizzate (veloce 150ms, media 250ms, con curve standard ed enfatizzate di Material 3).

### 2.7 Opacità con Nome (`AppOpacity`)
È vietato impostare valori di trasparenza arbitrari o calcolati estemporaneamente. Le opacità usano costanti semantiche nominate (es. disabilitato, testo secondario, elemento inattivo).

### 2.8 Tipografia e Cifre Tabulari
- **Famiglia Tipografica**: *Plus Jakarta Sans* per tutte le varianti di testo.
- **Visualizzazione degli Importi**: Per la resa visiva dei valori monetari, è obbligatorio l'uso delle cifre tabulari (`FontFeature.tabularFigures()`). Questo assicura che cifre diverse occupino lo stesso spazio orizzontale, evitando oscillazioni del layout e garantendo l'allineamento perfetto nelle colonne contabili.

---

## 3. Componenti di Dominio Riutilizzabili

Il modulo `alnetto_design_system` espone componenti predefiniti ad alto livello per evitare duplicazioni nelle feature applicative:
- **Visualizzatore Importo**: Componente specializzato per la presentazione tipografica corretta degli importi monetari, comprensivo di cifre tabulari e ridimensionamento elastico.
- **Indicatore dello Stato Budget**: Componente visivo dedicato (barra o gauge progressivo) che riflette la salute economica del periodo corrente.
- **Tassello Spesa Ricorrente (Tile)**: Elemento di lista unificato che presenta titolo, categoria, periodicità e ammontare con formattazione e accessibilità preconfigurate.
- **Stato Vuoto (Empty State)**: Componente grafico standard per schermate e sezioni prive di dati, completo di grafica vettoriale, messaggio e azione suggerita.
- **Intestazione di Sezione**: Raggruppatore visivo con spaziatura e gerarchia tipografica coerenti.

---

## 4. Requisiti di Accessibilità

1. **Target Tattili (Touch Target)**: Tutti gli elementi interattivi (pulsanti, icone, chip, selettori) devono rispettare una dimensione minima di tocco di 48×48dp, verificata tramite test di conformità per Android.
2. **Contrasto Cromatico**: Ogni abbinamento cromatico tra testo e sfondo deve soddisfare i requisiti minimi di contrasto WCAG AA.
3. **Ingrandimento del Testo**: L'interfaccia deve adattarsi fluidamente a scale di testo ingrandite fino al 200% senza causare troncamenti illeggibili o errori di overflow visivo.
4. **Semantica e Screen Reader**: Gli elementi interattivi e gli importi economici devono esporre etichette semantiche descrittive per gli screen reader (es. lettura estesa "dodici euro e novanta centesimi al mese").
5. **Comunicazione Multimodale**: Lo stato del budget non deve essere comunicato unicamente attraverso una variazione di colore; deve essere sempre affiancato da un'icona semantica e da un testo esplicativo.

---

## 5. Divieto Assoluto di Stili Hardcoded

È severamente proibito inserire valori letterali nei file dei widget per:
- Colori (nessun esadecimale o colore generico del framework)
- Dimensioni di spaziatura o margini
- Raggi di curvatura
- Dimensioni dei font

Il rispetto di questo vincolo viene imposto a tempo di compilazione tramite il pacchetto di regole di lint custom `alnetto_lints`.
