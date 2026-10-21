---
name: update-whatsnew
description: >-
  Generates, updates, and validates the Google Play Store release notes (What's New)
  for AlNetto in both Italian (whatsnew-it-IT) and English (whatsnew-en-US).
  Use whenever the user asks to update release notes, generate What's New,
  prepare distribution notes for a release, or validate character counts.
---

# Update What's New (Google Play Release Notes)

This skill guides the agent in generating and validating consumer-facing release notes for Google Play Store deployments of AlNetto.

## Target Files
- Italian (Primary): `apps/alnetto/distribution/whatsnew/whatsnew-it-IT`
- English (Secondary): `apps/alnetto/distribution/whatsnew/whatsnew-en-US`

## Strict Constraints & Limits
1. **Hard Limit**: Maximum **500 characters** per file (Google Play Console requirement).
2. **Target Range**: **250 – 450 characters**.
3. **Format**:
   ```text
   AlNetto vX.Y.Z:
   - Bullet point 1
   - Bullet point 2
   - Bullet point 3
   ```
4. **Tone & Audience**:
   - Written for end users of a personal finance management app on Android.
   - Professional, clear, benefit-oriented.
   - **NEVER** use developer jargon (no references to Drift, SQLite, DTOs, Riverpod, refactoring, lint fixes, internal schemas, or CI/CD).
   - Both languages must describe the exact same feature highlights.

## Workflow

### 1. Identify Target Version and Recent Changes
1. Read the target version from `apps/alnetto/pubspec.yaml` (e.g. `version: 1.8.0+19`).
2. Read the latest changes:
   - Check `CHANGELOG.md` under the upcoming/latest version header.
   - Or run `git log $(git describe --tags --abbrev=0)..HEAD --oneline` to inspect commits since the last release tag.

### 2. Synthesize High-Level Features
Identify 3 to 4 major user-facing improvements or fixes.

#### Examples of Copywriting Transformations:
- **Technical commit**: `feat(domain): add CategoryType enum and system categories seed`
  - **IT**: `- Nuova organizzazione delle spese per macro-categorie di ricorrenza.`
  - **EN**: `- New recurring expense organization by macro-categories.`
- **Technical commit**: `fix(ui): prevent budget gauge text overflow at 200% scale`
  - **IT**: `- Migliorata la leggibilità e l'accessibilità visiva del budget.`
  - **EN**: `- Improved budget readability and visual accessibility.`
- **Technical commit**: `feat: export and import financial backup`
  - **IT**: `- Backup e ripristino sicuro dei dati in formato JSON locale.`
  - **EN**: `- Privacy-first local data backup and restore via JSON.`

### 3. Write Localized Files
Write the content to:
1. `apps/alnetto/distribution/whatsnew/whatsnew-it-IT`
2. `apps/alnetto/distribution/whatsnew/whatsnew-en-US`

### 4. Validate Character Limits
Always run the validation tool to ensure character limits are strictly respected:
```bash
dart run tool/whatsnew_tool.dart validate
```
To preview the text with exact character counts:
```bash
dart run tool/whatsnew_tool.dart status
```
