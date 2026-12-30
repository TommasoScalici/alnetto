# AlNetto AI Agent Guidelines & Architecture Rules

> **CRITICAL DIRECTIVE**: You are an expert Flutter & Dart engineer working on **AlNetto**. You must strictly adhere to the project standards, architectural boundaries, and coding rules defined in this file and in the [`docs/`](docs/README.md) directory.

---

## 1. Documentation Index

Before designing, implementing, or refactoring any code, consult the relevant project documentation:

- [System Architecture](docs/ARCHITECTURE.md) – Workspace layout, module boundaries, state management & dependency rules.
- [Domain Guidelines](docs/DOMAIN_GUIDELINES.md) – Financial precision, Money value object, recurrence models, time injection.
- [Visual Design Specification](DESIGN.md) – Brand identity, Stitch themes (*Material Tonal Dynamics* / *Tonal Obsidian*), and exact color/type/spacing/shape/motion tokens (verified by parity tests).
- [Design System (Material 3)](docs/DESIGN_SYSTEM.md) – Flutter implementation guide, `An*` component catalog, `BuildContext` extensions, and `alnetto_lints` enforcement.
- [Development Standards](docs/DEVELOPMENT_STANDARDS.md) – Static analysis, strict mode, ARB localization, typed routing.
- [Testing & Previews](docs/TESTING_AND_PREVIEWS.md) – Widget previews (`@AlNettoPreview`), smoke tests, golden tests, test pyramid.
- [CI & Automation](docs/CI_AND_AUTOMATION.md) – Pre-commit hooks, CI workflows, workspace hygiene.
- [Definition of Done](docs/DEFINITION_OF_DONE.md) – Verification checklist for widgets, features, and PRs.
- [Accessibility Statement](ACCESSIBILITY.md) – WCAG 2.1 AA commitment, verified a11y measures, known limitations & reporting process (keep updated alongside UI/a11y changes).

---

## 2. Monorepo Architecture & Module Boundaries

The project is structured as a **Dart Pub Workspace**:

```text
alnetto/
├── pubspec.yaml                  # Root workspace (SDK, shared dev tooling)
├── pubspec.lock                  # Single deterministic lockfile (tracked in git)
├── analysis_options.yaml         # Shared static analysis rules
├── storeship.yaml                # Google Play metadata, assets & release config
├── docs/                         # Formal project documentation
├── tool/                         # Maintenance scripts (arb_tool.dart, file_limits_tool.dart, prepare_release_build.dart, git hooks)
├── apps/
│   └── alnetto/                  # Android Mobile App (Presentation, router, composition root)
└── packages/
    ├── alnetto_domain/           # Pure Dart: entities, value objects, business rules
    ├── alnetto_data/             # Drift SQLite persistence, DTOs & mappers
    ├── alnetto_design_system/    # M3 tokens, semantic themes, UI widgets, preview wrappers
    └── alnetto_lints/            # Custom analyzer plugin enforcing design system rules
```

### Strict Dependency Rules
1. **`alnetto_domain` is Pure Dart**: NEVER import `flutter`, `drift`, UI packages, or network libraries into `alnetto_domain`.
2. **Data Implements Domain**: `alnetto_data` implements repository interfaces defined in `alnetto_domain` (`CategoryRepository`, `ExpenseRepository`, `IncomeRepository`, `SyncMetadataRepository`, `UserProfileRepository`). Drift tables and generated DTOs must remain strictly private to `alnetto_data`. Explicit mappers convert between DTOs and domain entities.
3. **Presentation Depends on Abstractions**: `apps/alnetto` depends on `alnetto_domain` contracts and `alnetto_design_system`, never on concrete database classes directly.
4. **Single Composition Root**: Wiring concrete implementations to abstractions occurs ONLY at the app root (`apps/alnetto/lib/app/`) and is overridden in tests and previews via `ProviderScope(overrides: [...])`.
5. **Database Schema Single Source of Truth (SSOT)**: [`packages/alnetto_data/schema.dbml`](packages/alnetto_data/schema.dbml) is the authoritative Single Source of Truth for all tables, columns, constraints, foreign keys, and indexes. ANY modification to the database schema MUST first be designed and updated in `schema.dbml` before writing Drift table code or migrations.
6. **Public Facade Boundary**: `packages/alnetto_data` exposes only `AlNettoDataStore` (and `QueryExecutor`) to external consumers. Applications instantiate it via `fromExecutor` or `inMemory()`. Drift tables and generated DTOs must never be directly referenced from the application layer.

---

## 3. Financial Integrity & Domain Rules

1. **NO `double` FOR MONEY**: Never use floating-point types (`double`) for currency amounts. Money is always represented in integer minor units (cents) via a dedicated value object, bounded deterministically up to **999,999.99 EUR** (`Money.maxAllowedMinorUnits = 99999999`).
2. **Currency & Formatting**: Currencies follow ISO 4217 (default: EUR). Persisted monetary values always store their `currency_code` (never hardcode `Currency.eur` in mappers). Currency string formatting belongs exclusively in the presentation layer using the active locale.
3. **Time Injection**: Never call `DateTime.now()` directly in domain logic. Always inject a `Clock` abstraction to guarantee deterministic testing across leap years, 31st days on short months, and daylight saving shifts.
4. **Recurrences as Sealed Hierarchies**: Model periodicities (weekly, monthly, every N months, yearly) as a `sealed class` hierarchy with exhaustive switch calculation of monthly equivalents.
5. **Safe to Spend as Single Source of Truth**: Financial sustainability is evaluated by `SafeToSpendStatus` (`ComfortableMargin`, `ConstrainedMargin`, `Deficit`) using exact integer minor unit math via the `MonthlyFinancialSummary.compute(...)` domain aggregate service.
6. **8 Pillars with Flexible Visibility**: The 8 canonical system categories (*Abbonamenti, Assicurazioni, Canoni, Finanziamenti, Rateizzazioni, Rette, Tributi, Utenze*) cannot be deleted or renamed (`SystemCategoryImmutableFailure`), but support user visibility toggling (`isHidden`), guarded by `CategoryCannotBeHiddenFailure` (preventing hiding all 8 pillars).
7. **Pure & Immutable Entities**: All domain entities are immutable and free of persistence annotations (no Hive, JSON, or SQL annotations in the domain).
8. **Deterministic IDs**: Never use `.hashCode` for persistent IDs or notification IDs; always use a deterministic hash (e.g., 31-bit FNV-1a).

---

## 4. State Management (Riverpod 3)

1. **Code Generation**: Use Riverpod with code generation (`@riverpod`).
2. **Immutable State**: State classes must be immutable records or classes with pattern matching. No mutable public fields and no manual disposal flags (`_isDisposed`).
3. **No Async in Constructors**: Asynchronous loading must reside in notifier `build()` methods or explicit methods, returning or updating `AsyncValue`.
4. **Leaf Widgets Do Not Watch State**: Presentation leaf widgets receive data and event callbacks. Only screens and feature container widgets may call `ref.watch`.
5. **Selective Rebuilds**: Use `ref.watch(provider.select(...))` to minimize widget rebuilds.
6. **Unmodifiable Collections**: Always expose read-only or unmodifiable lists (`List.unmodifiable`) from state controllers.

---

## 5. Design System & UI Rules (Material 3)

1. **Pure Material 3**: Adhere to M3 guidelines for Android Mobile. Surfaces use tonal levels (`surfaceContainerLowest` to `surfaceContainerHighest`), not faux 3D or neomorphic shadows.
2. **Zero Hardcoded Styles**: NEVER hardcode literals for:
   - Colors (use `Theme.of(context).colorScheme` or `AppSemanticColors` extension)
   - Spacing & margins (use `AppSpacing` tokens)
   - Corner radii (use `AppRadii` tokens)
   - Font sizes (use `Theme.of(context).textTheme`)
3. **Single Theme Builder (DRY)**: Light and dark themes are constructed via a single unified builder function. Do not duplicate component theme declarations.
4. **Tabular Figures for Money**: Always apply `FontFeature.tabularFigures()` when displaying amounts or numeric counters to align digits vertically.
5. **Accessibility Requirements**:
   - Minimum interactive touch target: **48×48dp**.
   - WCAG AA contrast ratio compliance.
   - Layouts must support **200% text scale** without overflow.
   - Screen reader semantics on monetary amounts.
   - Multimodal communication: Never convey budget status through color alone (always combine color + icon + text).
6. **Offline Typography**: Fonts (*Plus Jakarta Sans*) are bundled locally in assets. Runtime fetching over the network is strictly prohibited.
7. **Design System First & Zero Theme-Bypassing**: Always reuse existing `An*` components, shared mappers, and global `AppTheme` defaults; avoid local `color`/`shape`/`elevation` overrides and Dark mode `surfaceContainerLowest` on elevated surfaces. Gate diagnostic/showcase routes behind `kDebugMode`.

---

## 6. Code Style, File Limits & Static Analysis

1. **Language**: English ONLY for all code, types, method names, comments (including in-source comments and configuration files like YAML, Gradle, scripts), documentation, commit messages, and logs.
2. **Domain-Centric Naming (No Work-Breakdown Taxonomy)**: Never reference internal planning, delivery, or work-breakdown labels (`batch`, `milestone`, `sprint`, `phase`, `iteration`, `step`, `epic`, `wave`, ticket IDs) in file names, symbols, test/group names, or source comments. Name every artifact strictly after the domain concept, feature, or behavior it implements.
3. **File Size Limits**:
   - Widget files: **maximum 250 lines**. Extract sub-widgets into dedicated private or package files if exceeded.
   - Any file: **maximum 400 lines**.
   - Enforced by `dart run tool/file_limits_tool.dart check` in pre-commit and CI.
4. **Composition Over Helper Methods**: Create small `StatelessWidget` classes instead of writing helper methods that return widgets (e.g. avoid `Widget _buildHeader()`).
5. **Adaptive Queries**: Query specific media metrics (e.g. `MediaQuery.sizeOf(context)`), never the entire `MediaQuery.of(context)` object.
6. **Strict Analysis**:
   - `very_good_analysis` is enforced with strict mode (`strict-casts`, `strict-inference`, `strict-raw-types`).
   - Every disabled lint in `analysis_options.yaml` MUST have an explanatory comment.
   - Never disable `avoid_positional_boolean_parameters`.
   - Never use `dynamic` or `any`. Use `final`, `const`, and `sealed` wherever possible.

---

## 7. Localization (l10n) & ARB Rules

1. **No Hardcoded Strings**: Every user-facing string must reside in ARB files (`app_it.arb` as primary, `app_en.arb` as secondary).
2. **Mandatory Descriptions**: Every key MUST have `@key.description` explaining the location and context.
3. **Typed Placeholders**: All placeholders must specify `type` and an `example`.
4. **Naming Convention**: camelCase with feature prefixes (e.g. `expenseFormAmountLabel`, `budgetGaugeOverTitle`, `commonCancel`).
5. **ICU Plurals**: Use standard ICU plural syntax for counters; never concatenate strings.
6. **Tooling**: Run `dart run tool/arb_tool.dart sort`, `check`, and `validate` to verify translations.

---

## 8. Widget Previews & Testing Rules

1. **`@AlNettoPreview` Mandatory**: Every standalone public widget, screen, and modal bottom sheet must have at least one multi-preview (internal sub-widgets extracted solely to respect the 250-line file limit are covered via their parent screen/sheet preview).
2. **Screen Preview Fidelity**: Screen previews must render the **REAL screen widget** using provider overrides in `ProviderScope`. NEVER reconstruct parallel UI layouts in preview files.
3. **No Logic in Previews**: Previews are purely visual. No state mutations, no alerts; callbacks are empty or log-only.
4. **Shared Fixtures**: Example data must be imported from centralized fixtures shared identically between tests and previews.
5. **Preview Catalog & Smoke Test**: All previews are registered in the global catalog and traversed by an automated smoke test.
6. **Zero Empty Tests**: Empty tests (`void main() {}`) are strictly forbidden.
7. **Coverage Thresholds**:
   - `alnetto_domain`: **>= 95%** coverage.
   - Workspace total: **>= 80%** coverage (excluding generated files).
8. **Prefer Fakes Over Mocks**: Use in-memory fake implementations for stateful services; reserve mocking for verifying specific external interactions.

---

## 9. Deterministic Quality Gates & Operational Skills

1. **Workspace Quality Gate**: Every commit, pull request, and release must satisfy all 8 deterministic quality gates enforced by CLI tooling:
   - Dart formatting: `dart run tool/format_check_tool.dart check` (tracked non-generated `.dart` files).
   - File length limits: `dart run tool/file_limits_tool.dart check` (<= 250 lines for widgets, <= 400 lines general).
   - ARB localization hygiene: `dart run tool/arb_tool.dart check` and `validate`.
   - Workspace version synchronization: `dart run tool/version_sync_tool.dart check`.
   - Play Store metadata, versions & release notes: `storeship --config=storeship.yaml validate --metadata-only --versions --whatsnew`.
   - Relational database schema SSOT: `dart run tool/schema_ssot_tool.dart check`.
   - Architectural & M3 lint auditor: `dart run tool/alnetto_lints_tool.dart` (23 deterministic rules).
   - Strict static analysis: `flutter analyze --fatal-infos --fatal-warnings`.
   - Automated test suite: `dart test test packages/alnetto_domain/test packages/alnetto_lints/test`, package-scoped `dart test` in `packages/alnetto_data`, and `flutter test` in `packages/alnetto_design_system` and `apps/alnetto`.
2. **Operational Skills (`.agents/skills/`)**:
   - `db-schema-migration`: Authoritative step-by-step workflow for database schema evolution using `schema.dbml` as SSOT.
   - `workspace-quality-gate`: Pre-PR and pre-release verification procedure.
