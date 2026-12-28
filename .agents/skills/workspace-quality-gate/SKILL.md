---
name: workspace-quality-gate
description: >-
  Executes and verifies AlNetto's complete deterministic quality gate before
  pull requests, commits, or releases: file limits, ARB localization, version
  synchronization, database schema SSOT, architectural & design system lints,
  static analysis, and automated test suites.
---

# Workspace Quality Gate Verification

This skill guides the agent and developers through AlNetto's comprehensive, deterministic quality gate. All checks must pass with zero warnings or errors before committing or opening a pull request.

---

## 1. Quality Gates Overview

AlNetto enforces a strict, zero-dependency, deterministic verification pipeline:

| Gate # | Name | Tool / Command | Verification Scope |
| :---: | :--- | :--- | :--- |
| **1** | **Dart Formatting** | `dart run tool/format_check_tool.dart check` | Tracked non-generated `.dart` files conform to `dart format`. |
| **2** | **File Size Limits** | `dart run tool/file_limits_tool.dart check` | Max 250 lines for widget files, max 400 lines for any `.dart`/`.kt` file. |
| **3** | **Localization Hygiene** | `dart run tool/arb_tool.dart sort && check && validate` | Alphabetical ordering, typed placeholders, mandatory descriptions in `.arb`. |
| **4** | **Version Synchronization & Store Metadata** | `dart run tool/version_sync_tool.dart check` & `storeship --config=storeship.yaml validate --metadata-only --versions --whatsnew` | 100% alignment (`X.Y.Z+N`) across `pubspec.yaml`, `AppInfo.version`, `DataBackupService`, and Play Store metadata/`whatsnew-*` headers (`AlNetto v{version}:`). |
| **5** | **Schema SSOT Integrity** | `dart run tool/schema_ssot_tool.dart check` | `schema.dbml`, Drift schema, and `docs/ARCHITECTURE.md` are in sync. |
| **6** | **Architectural & M3 Lints** | `dart run tool/alnetto_lints_tool.dart` | 23 rules: tokens, touch targets, telemetry isolation, no direct `DateTime.now`, no `double` for money, no `dynamic`, preview host pattern, formatter locale, pure leaf widgets, etc. |
| **7** | **Static Analysis** | `flutter analyze --fatal-infos --fatal-warnings` | `very_good_analysis` strict mode (no dynamic, strict inference, strict casts). |
| **8** | **Test Suites & Coverage** | `flutter test --coverage` & `coverage_check_tool.dart` | 100% passing tests, >= 95% domain coverage, >= 80% workspace total. |

---

## 2. Standard Execution Sequence

Run the complete pipeline from repository root (`pwsh` on Windows or `bash` on Linux/macOS):

```powershell
# 1. Dart Formatting (tracked non-generated files)
dart run tool/format_check_tool.dart check

# 2. Architectural File Limits
dart run tool/file_limits_tool.dart check

# 3. Localization Hygiene
dart run tool/arb_tool.dart sort
dart run tool/arb_tool.dart check
dart run tool/arb_tool.dart validate

# 4. Version Alignment & Store Metadata Validation
dart run tool/version_sync_tool.dart check
storeship --config=storeship.yaml validate --metadata-only --versions --whatsnew

# 5. Database Schema SSOT
dart run tool/schema_ssot_tool.dart check

# 6. Custom Architectural & Design System Lints (23 rules)
dart run tool/alnetto_lints_tool.dart

# 7. Static Analysis (Strict Mode)
flutter analyze --fatal-infos --fatal-warnings

# 8. Unit, Package & Coverage Tests (run package tests from their package directories)
dart test test packages/alnetto_lints/test
Push-Location packages/alnetto_domain; flutter test --coverage; Pop-Location
Push-Location packages/alnetto_data; flutter test --coverage; Pop-Location
Push-Location packages/alnetto_design_system; flutter test --coverage; Pop-Location
Push-Location apps/alnetto; flutter test --coverage --exclude-tags=store-assets; Pop-Location
dart run tool/coverage_check_tool.dart check
```

---

## 3. Failure Remediation Guide

### Gate 2: File Exceeds Line Limits
- **Widget > 250 lines**: Extract sub-components into dedicated `StatelessWidget` files in the feature's `widgets/` folder.
- **General File > 400 lines**: Split into cohesive application services, helper mappers, or value objects.

### Gate 3: ARB Tool Fails
- If unsorted: run `dart run tool/arb_tool.dart sort`.
- If missing descriptions or untyped placeholders: add `@key.description` and define `placeholders` with `type` and `example`.

### Gate 4: Version Sync & Store Metadata Mismatch
- Inspect internal Dart versions: `dart run tool/version_sync_tool.dart check`.
- Automatically synchronize internal Dart files to canonical version (preserving or setting `+N` build number):
  `dart run tool/version_sync_tool.dart sync`
- Ensure `whatsnew-it-IT` and `whatsnew-en-US` start with `AlNetto v<X.Y.Z>:` and stay <= 500 UTF-16 code units, verified via `storeship --config=storeship.yaml validate --metadata-only --versions --whatsnew`.

### Gate 5: Database Schema SSOT Fails
- Refer to the `db-schema-migration` skill. Update `packages/alnetto_data/schema.dbml` or `docs/ARCHITECTURE.md` to ensure table and column names match Drift definitions.

### Gate 6: Architectural Lint Violations (23 Rules)
- **`no_hardcoded_colors`**: Replace `Colors.*` with `Theme.of(context).colorScheme` or `AppSemanticColors`.
- **`no_hardcoded_spacing_and_radii`**: Replace raw `EdgeInsets` or `BorderRadius.circular` with `AppSpacing.*` and `AppRadii.*`.
- **`no_hardcoded_design_tokens`**: Replace raw `Icon(..., size:)`, `Divider(height:)`, `withValues(alpha:)`, `Duration(...)`, or raw `letterSpacing`/`height` with `AppSpacing`, `AppOpacity`, and `AppMotion`.
- **`prefer_composition_over_helper_methods`**: Convert `Widget _buildHeader()` into a private or package `StatelessWidget`.
- **`adaptive_media_query`**: Replace `MediaQuery.of(context).size` with `MediaQuery.sizeOf(context)`.
- **`no_direct_datetime_now`**: Inject `Clock` or use `ref.watch(clockProvider)`.
- **`no_double_for_money`**: Replace `double` with integer minor units wrapped in `Money`.
- **`no_manual_minor_units_division`**: Use `CurrencyFormatter.format`.
- **`no_raw_expense_is_paused_in_logic`**: Use `expense.isPausedAt(date)` or `expense.pausedUntil`.
- **`no_shrink_wrap_tap_target`**: Remove `MaterialTapTargetSize.shrinkWrap` and rely on `MaterialTapTargetSize.padded` or `AppTheme` defaults (>= 48×48dp).
- **`no_direct_firebase_telemetry_singleton`**: Route telemetry lifecycle through `bootstrap.dart` / `TelemetryConsentService` instead of calling `FirebaseAnalytics.instance` or `FirebaseCrashlytics.instance` directly.
- **`no_hardcoded_text_literals`**: Move user-facing strings to `app_it.arb` and `app_en.arb`.
- **`no_dynamic_types`**: Replace explicit `dynamic` (across packages and `tool/`) with `Object?`, `Map<String, Object?>`, or concrete types outside `cloud_firestore`/`drift` SDK boundaries.
- **`enforce_preview_host_pattern`**: Use `AppPreviewHost` + `ProviderScope(overrides: [...])` in `*_previews.dart` without `ProviderContainer`, `MaterialApp`, or `StatefulWidget`.
- **`require_currency_formatter_locale`**: Pass explicit `locale` to `CurrencyFormatter` methods in presentation code.
- **`no_leaf_widget_riverpod`**: Keep leaf `widgets/` pure (receive data and callbacks rather than watching Riverpod providers).

### Gate 7 & 8: Static Analysis, Tests & Coverage
- Adhere strictly to English comments and strict typing.
- Run `dart fix --apply` for mechanical fixes.
- Run tests and verify assertions without mocking value objects or domain aggregates.
- Ensure `dart run tool/coverage_check_tool.dart check` passes (`alnetto_domain >= 95%`, workspace total `>= 80%`).
