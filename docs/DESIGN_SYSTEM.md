# Design System di AlNetto (Material Design 3)

Questo documento definisce le regole visive, la gerarchia dei token e i vincoli di interfaccia grafica dell'applicazione **AlNetto**, conformi allo standard **Material Design 3 (M3)** per dispositivi mobili Android.

---

## 1. Principi e Identità Visiva

1. **Material Design 3 Puro**: Il design sfrutta le convenzioni di M3. La profondità tra elementi si esprime tramite livelli di superficie tonale (`surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`, `surfaceContainerHighest`), non attraverso ombreggiature marcate o stili scheuomorfi.
2. **Unico Builder del Tema (DRY)**: I temi chiaro e scuro devono essere generati da un'unica funzione di composizione centralizzata. È vietato duplicare la configurazione dei componenti in blocchi separati per light e dark: la logica comune risiede in un solo punto e varia unicamente in base allo schema cromatico e all'estensione semantica.
3. **Component Theme Completi**: Tutti i componenti standard (Card, Bottoni, Input, BottomSheet, Dialoghi, AppBar) sono configurati esaustivamente a livello di tema globale. I singoli widget nell'interfaccia non devono applicare `OutlineInputBorder`/`UnderlineInputBorder` locali né stili grafici ad hoc per ottenere l'aspetto standard di sistema (`InputBorder.none` è consentito solo per display numerici senza bordo come `HeroAmountField`). I campi testuali multiriga con placeholder devono dichiarare esplicitamente `hintMaxLines` per prevenire troncamenti.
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
I concetti finanziari dell'applicazione sono mappati tramite l'estensione dedicata del tema `AppSemanticColors`, che riflette fedelmente gli stati di `SafeToSpendStatus`:
- **`budgetSafe`**: Indica che la spesa fissa è pienamente sostenibile con margine confortevole (`SafeToSpendStatus.comfortableMargin`, impegno < 85% delle entrate).
- **`budgetWarning`**: Evidenzia l'avvicinamento alla soglia critica (`SafeToSpendStatus.constrainedMargin`, impegno compreso tra 85% e 100%).
- **`budgetOver`**: Segnala una situazione di disavanzo/deficit (`SafeToSpendStatus.deficit`, impegno > 100% delle entrate).
- **`expense`**: Tono identificativo per uscite e addebiti ricorrenti.
- **`income`**: Tono identificativo per entrate mensili disponibili ("Al Netto per te").

### 2.4 Token di Spaziatura (`AppSpacing`)
Tutti i distanziamenti, i margini e i padding seguono una scala uniforme a griglia di 4/8dp:
- `xs`: 4dp
- `sm`: 8dp
- `md`: 12dp
- `lg`: 16dp
- `xl`: 24dp
- `xxl`: 32dp

### 2.5 Token di Raggio (`AppRadii`)
La curvatura degli angoli usa una scala fissa con nomi, allineata alla **shape scale di Material 3**: extra-small (4dp), small (8dp), medium (12dp), large (16dp), extra-large (28dp) e full (completamente arrotondato).

> [!NOTE]
> I valori definitivi e l'associazione tra componenti e livelli della scala si fissano quando si crea il design system, partendo dai default dei component theme M3.

### 2.6 Token di Movimento e Durate (`AppMotion`)
Le animazioni di transizione, i feedback e le micro-interazioni utilizzano durate e curve standardizzate (veloce 150ms, media 250ms, con curve standard ed enfatizzate di Material 3).

### 2.7 Opacità con Nome (`AppOpacity`)
È vietato impostare valori di trasparenza arbitrari o calcolati estemporaneamente. Le opacità usano costanti semantiche nominate (es. disabilitato, testo secondario, elemento inattivo).

### 2.8 Elevazioni
In M3 l'elevazione si esprime soprattutto con il colore tonale delle superfici. Le eventuali ombre sono definite in un'estensione del tema che dipende dalla luminosità corrente: nessun componente riceve un parametro booleano per scegliere tra tema chiaro e scuro.

### 2.9 Breakpoint per il Layout Adattivo
I breakpoint seguono le window size class di M3: **compact** (< 600dp), **medium** (600–839dp), **expanded** (≥ 840dp). Il target iniziale è compact, ma nessun layout deve presumere una larghezza fissa.

### 2.10 Tipografia e Cifre Tabulari
- **Famiglia Tipografica**: *Plus Jakarta Sans* per tutte le varianti di testo.
- **Visualizzazione degli Importi**: Per la resa visiva dei valori monetari, è obbligatorio l'uso delle cifre tabulari (`FontFeature.tabularFigures()`). Questo assicura che cifre diverse occupino lo stesso spazio orizzontale, evitando oscillazioni del layout e garantendo l'allineamento perfetto nelle colonne contabili.

### 2.11 Visual delle Categorie (`AppCategoryVisuals`)
Gli 8 pilastri di sistema utilizzano abbinamenti iconografici e cromatici armonizzati M3, con contrasto testuale certificato WCAG AA:

| Pilastro | Icon Key | Material 3 Icon | Color Key | Tono Chiaro / Scuro |
| :--- | :--- | :--- | :--- | :--- |
| **Abbonamenti** | `subscriptions` | `Icons.subscriptions_rounded` | `indigo` | Deep Indigo / Lavender |
| **Assicurazioni** | `health_and_safety` | `Icons.health_and_safety_rounded` | `rose` | Berry Rose / Soft Blush |
| **Canoni** | `home` | `Icons.home_rounded` | `amber` | Rich Ochre / Warm Gold |
| **Finanziamenti** | `account_balance` | `Icons.account_balance_rounded` | `blue` | Cobalt / Sky Blue |
| **Rateizzazioni** | `shopping_bag` | `Icons.shopping_bag_rounded` | `purple` | Plum Violet / Orchid |
| **Rette** | `school` | `Icons.school_rounded` | `teal` | Pine Teal / Aquamarine |
| **Tributi** | `receipt_long` | `Icons.receipt_long_rounded` | `slate` | Slate Charcoal / Silver |
| **Utenze** | `bolt` | `Icons.bolt_rounded` | `cyan` | Dark Cyan / Bright Cyan |

### 2.12 Iconografia Estesa & Brand Icons (`AppCategoryIcons`)
Oltre alle icone di sistema Material 3, il sistema supporta oltre 50 icone Material e icone vettoriali brandizzate (es. *Spotify, Netflix, Amazon, Apple, Google, PayPal, banche, utilities*) con risoluzione semantica e cascata di fallback:
1. **Brand Glyph**: Se la chiave corrisponde a un marchio noto (es. `'spotify'`, `'brand_spotify'`), viene renderizzato il glifo vettoriale del brand.
2. **Dominio Semantico Fallback**: Se la chiave è generica (es. musica o streaming), mappa sull'icona di categoria standard corrispondente (es. `Icons.play_circle_outline_rounded`).
3. **Default Fallback**: Se la chiave non è riconosciuta, il resolver applica in modo sicuro `Icons.category_rounded`.
Nei selettori grafici (`CategoryEditorDialog`), le icone sono suddivise in due sezioni tabulari distinte: *"Icone Generali"* e *"Brand & Servizi"*.

### 2.13 Disposizione Ottimizzata dei Chip Pilastro (Form Spesa)
Nella schermata di creazione e modifica spesa, i chip degli 8 pilastri primari sono disposti su una griglia ordinata a 4 colonne per 2 righe:
- Le denominazioni dei pilastri sono rigorosamente atomiche a parola singola (*Abbonamenti*, *Assicurazioni*, *Canoni*, *Finanziamenti*, *Rateizzazioni*, *Rette*, *Tributi*, *Utenze*).
- Per le denominazioni più lunghe (*Abbonamenti*, *Finanziamenti*), la label adotta un ridimensionamento controllato (`BoxFit.scaleDown`) preservando l'integrità del font e rispettando la superficie di tocco minima di 48×48dp.

---

## 3. Componenti di Dominio Riutilizzabili

Il modulo `alnetto_design_system` espone componenti di dominio riutilizzabili, con prefisso ufficiale **`An`**. Le schermate applicative li compongono invece di reinventarli:
- **`AnAmountText`**: visualizzazione dell'importo monetario con formattazione locale e cifre tabulari (`FontFeature.tabularFigures()`).
- **`AnBudgetGauge`**: indicatore visivo dello stato del budget (circolare o lineare) per il periodo corrente.
- **`AnExpenseTile`**: riga/card standard per la spesa ricorrente, comprensiva di badge della periodicità e categoria.
- **`AnEmptyState`**: componente dedicato per schermate e sezioni prive di spese o configurazioni.
- **`AnSectionHeader`**: intestazione per raggruppare sezioni con spaziatura e tipografia M3 standardizzate.

Inoltre, il design system esporta estensioni ergonomiche su `BuildContext` (`context.colors`, `context.text`, `context.semantic`, `context.isDark`) per eliminare boilerplate ripetitivo nelle classi di presentazione.

---

## 4. Requisiti di Accessibilità

1. **Target Tattili (Touch Target)**: Tutti gli elementi interattivi (pulsanti, icone, chip, selettori) devono rispettare una dimensione minima di tocco di 48×48dp, verificata tramite test di conformità per Android.
2. **Contrasto Cromatico**: Ogni abbinamento cromatico tra testo e sfondo deve soddisfare i requisiti minimi di contrasto WCAG AA.
3. **Ingrandimento del Testo**: L'interfaccia deve adattarsi fluidamente a scale di testo ingrandite fino al 200% senza causare troncamenti illeggibili o errori di overflow visivo.
4. **Semantica e Screen Reader**: Gli elementi interattivi e gli importi economici devono esporre etichette semantiche descrittive per gli screen reader (es. "12,99 euro al mese").
5. **Comunicazione Multimodale**: Lo stato del budget non deve essere comunicato unicamente attraverso una variazione di colore; deve essere sempre affiancato da un'icona semantica e da un testo esplicativo.

---

## 5. Linee Guida di Interfaccia

- **Input degli importi**: tastiera numerica con decimali e un formatter che rispetta la lingua attiva (virgola decimale in italiano).
- **Movimento e feedback tattile**: micro-animazioni e feedback aptico usano solo i token `AppMotion`.
- **Layout adattivo**: le decisioni di layout si basano sui breakpoint del design system (§2.9) e sulla sola dimensione della finestra.

---

## 6. Divieto Assoluto di Stili Hardcoded

È severamente proibito inserire valori letterali nei file dei widget per:
- Colori (nessun esadecimale o colore generico del framework)
- Dimensioni di spaziatura o margini (unica eccezione: `0`)
- Raggi di curvatura
- Dimensioni dei font

I valori letterali sono ammessi solo nei file dei token dentro `alnetto_design_system`. Il vincolo viene imposto a tempo di compilazione dal pacchetto di lint custom `alnetto_lints`.
