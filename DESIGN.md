# AlNetto Visual Design Specification (`DESIGN.md`)

> **AlNetto** is a privacy-first, local-first Android personal finance application for tracking recurring fixed expenses against a monthly budget limit. This document is the framework-agnostic visual, brand, and Google Stitch specification for AlNetto.

The executable Single Source of Truth for all color, typography, spacing, shape, motion, opacity, and breakpoint tokens lives in [`packages/alnetto_design_system/lib/src/tokens/`](packages/alnetto_design_system/lib/src/tokens/). Token parity between this specification and Dart code is enforced deterministically in CI by [`design_md_parity_test.dart`](packages/alnetto_design_system/test/tokens/design_md_parity_test.dart).

---

## 1. Visual Theme & Atmosphere

- **Aesthetic Philosophy**: Calm, high-clarity, low-anxiety personal finance. Surfaces prioritize scannability, numerical alignment, and gentle tonal separation over decorative noise, heavy drop shadows, or gamified clutter.
- **Material Design 3 Tonal Architecture**: Depth and hierarchy are expressed exclusively through M3 tonal surface levels (`surfaceContainerLowest` through `surfaceContainerHighest`) and subtle outline borders.
- **Canonical Themes (Google Stitch)**:
  - **Light — *Material Tonal Dynamics***: Deep violet primary (`#4F378A`) anchored on soft violet-tinted alabaster surfaces (`#FEF7FF`) with crisp white cards (`#FFFFFF`).
  - **Dark — *Tonal Obsidian***: Luminous lavender primary (`#D0BCFF`) anchored on deep obsidian surfaces (`#141218`) with stepped slate-violet containers.
- **Android Mobile First**: Designed for compact Android viewports (`360×800dp` baseline) while adapting cleanly across medium and expanded window size classes.

---

## 2. Color Palette & Roles

### Material 3 Color Scheme

| Role | Light | Dark | Usage |
| :--- | :--- | :--- | :--- |
| `primary` | `#4F378A` | `#D0BCFF` | Primary CTAs, active indicators, key brand accents |
| `onPrimary` | `#FFFFFF` | `#381E72` | Text and icons on `primary` |
| `primaryContainer` | `#E9DDFF` | `#381E72` | Tonal highlights, active nav pills, hero badges |
| `onPrimaryContainer` | `#22005D` | `#E9DDFF` | Text and icons on `primaryContainer` |
| `inversePrimary` | `#D0BCFF` | `#6750A4` | Primary accents on inverse surfaces |
| `secondary` | `#625B71` | `#CCC2DC` | Supporting controls and secondary emphasis |
| `onSecondary` | `#FFFFFF` | `#332D41` | Text and icons on `secondary` |
| `secondaryContainer` | `#E8DEF9` | `#4A4458` | Selected chips, secondary tonal containers |
| `onSecondaryContainer` | `#1E192B` | `#E8DEF8` | Text and icons on `secondaryContainer` |
| `tertiary` | `#633B48` | `#EFB8C8` | Complementary accents and subtle highlights |
| `onTertiary` | `#FFFFFF` | `#492532` | Text and icons on `tertiary` |
| `tertiaryContainer` | `#FFD9E3` | `#492532` | Accent containers and secondary callouts |
| `onTertiaryContainer` | `#31111D` | `#FFD9E3` | Text and icons on `tertiaryContainer` |
| `error` | `#BA1A1A` | `#FFB4AB` | Validation errors and destructive actions |
| `onError` | `#FFFFFF` | `#690005` | Text and icons on `error` |
| `errorContainer` | `#FFDAD6` | `#93000A` | Error banners and destructive containers |
| `onErrorContainer` | `#410002` | `#FFDAD6` | Text and icons on `errorContainer` |
| `surface` | `#FEF7FF` | `#141218` | Base scaffold background |
| `onSurface` | `#1D1A22` | `#E6E1E5` | Primary body text, headings, and icons |
| `onSurfaceVariant` | `#494551` | `#CAC4D0` | Secondary labels, captions, subtle icons |
| `surfaceDim` | `#DFD7E3` | `#141218` | Dimmed surface regions |
| `surfaceBright` | `#FEF7FF` | `#3B383F` | Bright emphasized surface regions |
| `surfaceContainerLowest` | `#FFFFFF` | `#0F0D13` | Purest base level (Light cards; never elevated Dark cards) |
| `surfaceContainerLow` | `#F9F1FD` | `#1D1B21` | Low-elevation tonal grouping and Dark elevated cards |
| `surfaceContainer` | `#F3EBF7` | `#211F26` | Default navigation bars and bottom sheets |
| `surfaceContainerHigh` | `#EDE6F1` | `#2B2930` | Highlighted cards and active containers |
| `surfaceContainerHighest` | `#E7E0EB` | `#36343B` | Dialogs, pickers, and top-level tonal surfaces |
| `inverseSurface` | `#322F35` | `#E6E1E5` | Snackbars and inverted tooltips |
| `onInverseSurface` | `#F5EFF7` | `#322F35` | Text and icons on `inverseSurface` |
| `outline` | `#7A7582` | `#938F99` | Prominent borders and active dividers |
| `outlineVariant` | `#CBC4D2` | `#49454F` | Subtle card outlines and hairline dividers |

### Semantic Financial Colors (Safe-to-Spend)

Budget sustainability states (`< 85%` Comfortable, `85%–100%` Constrained, `> 100%` Deficit) must always combine **color + semantic icon + localized text** (never color alone).

| Role | Light | Dark | Meaning |
| :--- | :--- | :--- | :--- |
| `budgetSafe` | `#1B6D2F` | `#8BD69A` | Comfortable margin (`< 85%` committed) |
| `onBudgetSafe` | `#FFFFFF` | `#003910` | Foreground on `budgetSafe` |
| `budgetSafeContainer` | `#A6F2B4` | `#00531A` | Tonal badge/card background for safe status |
| `onBudgetSafeContainer` | `#002107` | `#A6F2B4` | Foreground on `budgetSafeContainer` |
| `budgetWarning` | `#7A5900` | `#F5BF42` | Constrained margin (`85%–100%` committed) |
| `onBudgetWarning` | `#FFFFFF` | `#402D00` | Foreground on `budgetWarning` |
| `budgetWarningContainer` | `#FFDEA1` | `#5C4200` | Tonal badge/card background for warning status |
| `onBudgetWarningContainer` | `#261900` | `#FFDEA1` | Foreground on `budgetWarningContainer` |
| `budgetOver` | `#BA1A1A` | `#FFB4AB` | Deficit (`> 100%` committed) and expense emphasis |
| `onBudgetOver` | `#FFFFFF` | `#690005` | Foreground on `budgetOver` |
| `budgetOverContainer` | `#FFDAD6` | `#93000A` | Tonal badge/card background for deficit status |
| `onBudgetOverContainer` | `#410002` | `#FFDAD6` | Foreground on `budgetOverContainer` |

### Category Tonal Pairs (8 Pillars + Custom)

| Tone | Pillar / Usage | Light Foreground | Light Container | Dark Foreground | Dark Container |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `indigo` | Abbonamenti | `#4F378A` | `#E9DDFF` | `#D0BCFF` | `#381E72` |
| `rose` | Assicurazioni | `#8C3151` | `#FFD9E2` | `#FFB1C7` | `#7D2746` |
| `amber` | Canoni | `#6A4800` | `#FFDE9F` | `#FABD00` | `#5B3E00` |
| `blue` | Finanziamenti | `#0055A1` | `#D4E3FF` | `#A4C8FF` | `#004787` |
| `purple` | Rateizzazioni | `#61457B` | `#F2DAFF` | `#DABCF8` | `#573B70` |
| `teal` | Rette | `#005E57` | `#70F7E9` | `#4EDACD` | `#005049` |
| `slate` | Tributi | `#4D465B` | `#E8DEF9` | `#CCC2DC` | `#4A4458` |
| `cyan` | Utenze | `#005D6B` | `#A5EEFF` | `#53D7F1` | `#004E5A` |
| `emerald` | Custom categories | `#005F3E` | `#8EF7C0` | `#72DAA6` | `#005234` |

---

## 3. Typography Rules

- **Font Family**: **Plus Jakarta Sans** across all 15 Material 3 roles, bundled offline (`400`, `500`, `600`, `700`). Runtime network font fetching is prohibited.
- **Numeric Legibility**: All monetary amounts and counters must enable tabular figures (`tnum`) so digits align vertically.
- **Hero Decimal Emphasis**: Hero monetary displays scale fractional decimals by `0.62`.
- **Accessibility Scaling**: Layouts must reflow cleanly up to `200%` system text scaling; horizontal data rows switch to stacked layout above `1.5` text scale factor.

### Type Scale

| Role | Size | Line Height | Weight | Letter Spacing |
| :--- | :--- | :--- | :--- | :--- |
| `displayLarge` | `57dp` | `64dp` | `400` | `-0.25` |
| `displayMedium` | `45dp` | `52dp` | `400` | `0` |
| `displaySmall` | `36dp` | `44dp` | `400` | `0` |
| `headlineLarge` | `32dp` | `40dp` | `400` | `0` |
| `headlineMedium` | `28dp` | `36dp` | `400` | `0` |
| `headlineSmall` | `24dp` | `32dp` | `400` | `0` |
| `titleLarge` | `22dp` | `28dp` | `400` | `0` |
| `titleMedium` | `16dp` | `24dp` | `500` | `0.15` |
| `titleSmall` | `14dp` | `20dp` | `500` | `0.1` |
| `bodyLarge` | `16dp` | `24dp` | `400` | `0.5` |
| `bodyMedium` | `14dp` | `20dp` | `400` | `0.25` |
| `bodySmall` | `12dp` | `16dp` | `400` | `0.4` |
| `labelLarge` | `14dp` | `20dp` | `500` | `0.1` |
| `labelMedium` | `12dp` | `16dp` | `500` | `0.5` |
| `labelSmall` | `11dp` | `16dp` | `500` | `0.5` |

---

## 4. Elevation, Surfaces & Opacity

- Express elevation via tonal surface steps rather than drop shadows.
- In Dark mode (*Tonal Obsidian*), never assign `surfaceContainerLowest` (`#0F0D13`) to elevated cards, dialogs, or bottom sheets.

### Opacity Scale

| Token | Value | Usage |
| :--- | :--- | :--- |
| `disabled` | `0.38` | Disabled controls and muted text |
| `high` | `0.87` | High-emphasis foreground accents |
| `subtleBorder` | `0.35` | Secondary outlines and inner dividers |
| `cardBorder` | `0.50` | Standard card outlines and hairline dividers |
| `containerTint` | `0.40` | Soft container color tints |
| `backdrop` | `0.60` | Modal dimming backdrop |
| `hover` | `0.08` | Interactive hover state layer |

---

## 5. Layout, Spacing, Shape & Motion

### Spacing Scale

| Token | Value | Usage |
| :--- | :--- | :--- |
| `xxs` | `2dp` | Micro hairline gaps |
| `xs` | `4dp` | Tight inline spacing and pill vertical padding |
| `sm` | `8dp` | Compact element gaps and small insets |
| `md` | `12dp` | Intermediate row spacing and medium insets |
| `lg` | `16dp` | Base grid unit and standard card/screen padding |
| `xl` | `24dp` | Section separation and dialog padding |
| `xxl` | `32dp` | Major vertical rhythm breaks |
| `xxxl` | `48dp` | Large hero separation |
| `minTouchTarget` | `48dp` | Minimum interactive touch target (WCAG AA) |
| `maxReadableWidth` | `360dp` | Maximum readable line width for centered copy |

### Corner Radius Scale

| Token | Value | Usage |
| :--- | :--- | :--- |
| `xs` | `4dp` | Micro badges and progress indicators |
| `sm` | `8dp` | Compact chips and inline tags |
| `md` | `12dp` | Text fields, small cards, category tiles |
| `lg` | `16dp` | Standard surface cards and bottom sheets |
| `xl` | `28dp` | Floating dialogs and hero containers |
| `full` | `9999dp` | Pill buttons, capsules, and circular badges |

### Motion Scale

| Token | Value | Usage |
| :--- | :--- | :--- |
| `fast` | `150ms` | Quick tactile feedback |
| `short4` | `200ms` | Compact micro-interactions |
| `medium` | `250ms` | Standard UI transitions |
| `medium2` | `300ms` | Sheet and panel transitions |
| `slow` | `400ms` | Deliberate expansions and hero transitions |

- **Standard Curve**: `easeInOutCubicEmphasized` across all transitions. Respect OS reduced-motion and accessible navigation settings by disabling auto-scroll and performing instant transitions.

### Adaptive Breakpoints

| Class | Range | Token |
| :--- | :--- | :--- |
| `compact` | `< 600dp` | Default mobile portrait |
| `medium` | `600dp–839dp` | `mediumMinWidth` (`600dp`) |
| `expanded` | `>= 840dp` | `expandedMinWidth` (`840dp`) |

---

## 6. Core Visual Components & Patterns

- **Surface Cards**: Unified elevated, tonal, and outlined card treatments using `lg` (`16dp`) corners and `lg` (`16dp`) internal padding.
- **Safe-to-Spend Indicators**: Gauge, badge, and progress bar pairing `budgetSafe` / `budgetWarning` / `budgetOver` tokens with explicit icons and localized status copy.
- **Expense Tile**: Leading `44dp` (`badgeLg`) category icon badge, concise title, recurrence pill, optional installment progress bar (`4dp`), and right-aligned tabular amount.
- **8-Pillar Selector Grid**: 4×2 grid of single-word pillar chips (*Abbonamenti, Assicurazioni, Canoni, Finanziamenti, Rateizzazioni, Rette, Tributi, Utenze*) preserving `48×48dp` minimum touch targets.
- **Brand & Empty States**: Centered `72dp` (`badgeHero`) tonal icon container (`maxReadableWidth: 360dp`) and offline bundled SVG brand marks.

---

## 7. Design Do's and Don'ts

- **Do** use M3 tonal surface steps and subtle borders (`outlineVariant`) instead of heavy drop shadows.
- **Do** pair every budget state with color, icon, and localized text.
- **Do** apply `tnum` (tabular figures) to every monetary value and numeric counter.
- **Do** enforce `>= 48×48dp` touch targets, WCAG AA contrast (`>= 4.5:1` text, `>= 3:1` UI), and `200%` text scaling without overflow.
- **Don't** hardcode colors, spacing, corner radii, motion durations, opacities, or font sizes outside token definitions.
- **Don't** fetch fonts over the network or use `surfaceContainerLowest` on elevated Dark mode surfaces.

---

## 8. Implementation & Related Documents

- **Flutter Implementation Guide & `An*` APIs**: [`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md)
- **Accessibility Statement & CI Guarantees**: [`ACCESSIBILITY.md`](ACCESSIBILITY.md)
- **Engineering & Agent Rules**: [`AGENTS.md`](AGENTS.md)
