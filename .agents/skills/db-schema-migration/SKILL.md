---
name: db-schema-migration
description: >-
  Deterministic workflow for evolving AlNetto's SQLite database schema using
  packages/alnetto_data/schema.dbml as the Single Source of Truth (SSOT), creating
  Drift migrations, updating schema versions, dumping schema snapshots, and
  verifying SSOT compliance.
---

# Database Schema Migration Workflow

This skill defines the mandatory, deterministic procedure for creating and evolving database tables, columns, indexes, and migrations in **AlNetto**.

---

## 1. Golden Rules & Architectural Boundaries

1. **DBML is the Single Source of Truth (SSOT)**:
   `packages/alnetto_data/schema.dbml` is the authoritative definition of all tables, columns, constraints, foreign keys, and indexes. **ANY schema change MUST begin in `schema.dbml` before writing Dart code.**
2. **No Double for Money**:
   Monetary columns MUST always be typed as `integer` minor units (cents). Never use `real` or floating-point SQL types.
3. **Internal Boundary**:
   Drift tables, generated DTOs (`*Data`), and migration helpers are strictly internal to `packages/alnetto_data`. The outside application communicates only via domain repositories through the `AlNettoDataStore` facade.
4. **Deterministic Snapshot Testing**:
   Every schema version must have a corresponding schema dump in `packages/alnetto_data/drift_schemas/drift_schema_v<N>.json`.
5. **SSOT Automated Check**:
   `dart run tool/schema_ssot_tool.dart check` must pass with zero discrepancies.

---

## 2. Step-by-Step Evolution Procedure

### Step 1: Update `schema.dbml`
Edit `packages/alnetto_data/schema.dbml`. Add or alter the table, column, index, or constraint.
Example:
```dbml
Table expenses {
  id text [pk]
  title text [not null]
  minor_units integer [not null]
  // new column
  notes text
}
```

### Step 2: Update Drift Table Definition
Edit the corresponding table file in `packages/alnetto_data/lib/src/database/tables/` (e.g. `expenses_table.dart`).
Ensure column constraints, default values, and column names (`@JsonKey`, `.named('...')`) strictly mirror `schema.dbml`.

### Step 3: Increment Schema Version
In `packages/alnetto_data/lib/src/database/app_database.dart`:
```dart
@override
int get schemaVersion => 9; // Increment N -> N+1
```

### Step 4: Implement Stepwise Migration
In `packages/alnetto_data/lib/src/database/app_database.dart`, implement the `from<N>To<N+1>` callback inside `stepByStep(...)` using the generated `schema_versions.dart` helpers:
```dart
from8To9: (m, schema) async {
  await m.addColumn(schema.userProfiles, schema.userProfiles.analyticsConsent);
},
```
*Note*: Never alter previous migration steps retroactively. Keep migrations linear, cumulative, and idempotent.

### Step 5: Regenerate Code
Execute `build_runner` inside `packages/alnetto_data`:
```powershell
# Windows pwsh
Push-Location packages/alnetto_data
dart run build_runner build
Pop-Location
```

### Step 6: Dump Schema Snapshot & Migration Helpers
Generate the new Drift schema JSON snapshot, stepwise migration helpers, and test helpers:
```powershell
$v = 9
Push-Location packages/alnetto_data
dart run drift_dev schema dump lib/src/database/app_database.dart "drift_schemas/drift_schema_v$v.json"
dart run drift_dev schema steps drift_schemas/ lib/src/database/schema_versions.dart
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
Pop-Location
```

### Step 7: Update Architectural Documentation
Update the *Database Migration History* table in `docs/ARCHITECTURE.md` with:
- Target Version (`v9`)
- Description of changes
- Modified tables/columns

### Step 8: Validate SSOT Synchronization
Run the schema SSOT validator tool:
```powershell
dart run tool/schema_ssot_tool.dart check
```
Ensure output states:
`Database schema SSOT check passed! schema.dbml, Drift schema (vN) and docs/ARCHITECTURE.md are 100% in sync.`

### Step 9: Run Automated Tests
Verify both the data package (run from its package directory so `sqlite3.dll` native assets resolve) and root validation tests:
```powershell
Push-Location packages/alnetto_data; dart test; Pop-Location
dart test test/schema_ssot_tool_test.dart
```
