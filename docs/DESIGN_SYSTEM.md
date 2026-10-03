# Design System di AlNetto (Material Design 3)

Questo documento definisce il linguaggio visivo, i token e i pattern di interfaccia per l'applicazione **AlNetto**, rigorosamente basati sullo standard **Material Design 3 (M3)**.

---

## 1. Filosofia del Design

- **Material 3 Puro**: Nessun effetto neomorfico, scheuomorfo o tridimensionale artificiale. La profondità è comunicata tramite le **tonal surface elevation** standard di M3 (`surfaceContainerLowest`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`, `surfaceContainerHighest`).
- **Android Native Feeling**: Componenti fedeli all'esperienza Android (Floating Action Button estesi, Top App Bar centrate o large, Card tonali, Navigation Bar inferiore ergonomica).
- **Tipografia di Carattere**: Adozione del font **Plus Jakarta Sans** (geometrico, leggibile e moderno) incluso localmente negli asset per il pieno funzionamento offline.
- **Cifre Tabulari**: Per tutti gli importi monetari e contatori numerici, utilizzo obbligatorio di `FontFeature.tabularFigures()` per allineare verticalmente i decimali.

---

## 2. Palette Colori e Token Semantici

### 2.1 Colori Fondamentali
- **Primary**: Indaco vibrante (`#6366F1`) per elementi interattivi prioritari, FAB e stati attivi.
- **Secondary**: Slate / Grigio antracite bilanciato (`#6C6E7E`) per elementi di supporto e filtri.
- **Tertiary**: Viola profondo (`#7C3AED`) per accenti visivi, categorie e dettagli complementari.
- **Surface & Background**: Superfici tonali Material 3 neutre-chiare (`#E8EAF0` per lo sfondo di base in tema chiaro).

### 2.2 Token Semantici di Dominio (`ThemeExtension`)
Lo stato finanziario è rappresentato tramite un'estensione del tema (`AppSemanticColors`):

| Token | Significato | Uso |
|---|---|---|
| `budgetSafe` | Entro il budget stabilito | Indicatori di salute economica positiva, badge rassicuranti |
| `budgetWarning` | In prossimità della soglia limite (>= 85%) | Alert preventivi di spesa |
| `budgetOver` | Budget mensile superato | Evidenziazione esubero e differenziale negativo |
| `expense` | Spesa in uscita | Badge e voci di spesa fissa |
| `income` | Entrata o budget disponibile | Riepilogo entrate nette |

> [!IMPORTANT]
> L'accessibilità richiede che lo stato del budget non sia mai comunicato unicamente tramite il colore: è sempre obbligatorio associare un'icona e un'etichetta testuale chiara.

---

## 3. Tipografia e Spaziature

### 3.1 Scala delle Spaziature
Tutte le distanze orizzontali e verticali seguono una griglia a 4/8dp definita in `AppSpacing`:

- `xs`: 4dp
- `sm`: 8dp
- `md`: 12dp
- `lg`: 16dp
- `xl`: 24dp
- `xxl`: 32dp

### 3.2 Raggi di Curvatura (`AppRadii`)
Rispettano i canoni Material 3:
- Bottoni e chip: `sm` (8dp) / `pill`
- Card e contenitori tonali: `md` (16dp)
- Bottom sheet e dialog: `lg` (24dp)

---

## 4. Regola Zero Stili Hardcoded

Nessun valore di colore, margine, raggio di curvatura o dimensione del font può essere inserito come letterale all'interno dei widget. Tutti i valori provengono esclusivamente da:
- `Theme.of(context).colorScheme`
- `Theme.of(context).textTheme`
- `Theme.of(context).extension<AppSemanticColors>()`
- Costanti di token in `packages/alnetto_design_system`
