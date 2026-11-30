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
| **4** | **Version Synchronization** | `dart run tool/version_sync_tool.dart check` | 100% alignment across `pubspec.yaml`, `AppInfo.version`, and `DataBackupService`. |
| **5** | **Schema SSOT Integrity** | `dart run tool/schema_ssot_tool.dart check` | `schema.dbml`, Drift schema, and `docs/ARCHITECTURE.md` are in sync. |
| **6** | **Architectural & M3 Lints** | `dart run tool/alnetto_lints_tool.dart` | 19 rules: tokens, touch targets, telemetry isolation, no direct DateTime.now, no double for money, etc. |
| **7** | **Static Analysis** | `flutter analyze --fatal-infos --fatal-warnings` | `very_good_analysis` strict mode (no dynamic, strict inference, strict casts). |
| **8** | **Test Suites & Coverage** | Package-scoped `dart test` & `flutter test` | 100% passing tests, >= 95% domain coverage, >= 80% workspace total. |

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

# 4. Version Alignment Across Manifests and Code
dart run tool/version_sync_tool.dart check

# 5. Database Schema SSOT
dart run tool/schema_ssot_tool.dart check

# 6. Custom Architectural & Design System Lints
dart run tool/alnetto_lints_tool.dart

# 7. Static Analysis (Strict Mode)
flutter analyze --fatal-infos --fatal-warnings

# 8. Unit and Package Tests (run native-asset packages from their package directories)
dart test test packages/alnetto_domain/test packages/alnetto_lints/test
Push-Location packages/alnetto_data; dart test; Pop-Location
Push-Location packages/alnetto_design_system; flutter test; Pop-Location
Push-Location apps/alnetto; flutter test --exclude-tags=store-assets; Pop-Location
```

---

## 3. Failure Remediation Guide

### Gate 1: File Exceeds Line Limits
- **Widget > 250 lines**: Extract sub-components into dedicated `StatelessWidget` files in the feature's `widgets/` folder.
- **General File > 400 lines**: Split into cohesive application services, helper mappers, or value objects.

### Gate 2: ARB Tool Fails
- If unsorted: run `dart run tool/arb_tool.dart sort`.
- If missing descriptions or untyped placeholders: add `@key.description` and define `placeholders` with `type` and `example`.

### Gate 3: Version Sync Mismatch
- Inspect versions: `dart run tool/version_sync_tool.dart inspect`.
- Automatically synchronize all files to canonical version:
  `dart run tool/version_sync_tool.dart sync`

### Gate 4: Database Schema SSOT Fails
- Refer to the `db-schema-migration` skill. Update `packages/alnetto_data/schema.dbml` or `docs/ARCHITECTURE.md` to ensure table and column names match Drift definitions.

### Gate 5: Architectural Lint Violations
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

### Gate 6 & 7: Static Analysis & Tests
- Adhere strictly to English comments and strict typing.
- Run `dart fix --apply` for mechanical fixes.
- Run tests and verify assertions without mocking value objects or domain aggregates.
