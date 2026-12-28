# Automazione, CI e Igiene del Workspace

Questo documento descrive i sistemi di controllo automatizzato del codice, le pipeline di Continuous Integration e le regole di igiene dell'ambiente di lavoro per **AlNetto**.

---

## 1. Git Hook Locali (Zero Dipendenze Esterne)

La verifica della qualità del codice inizia sulla macchina dello sviluppatore prima di ogni commit, sfruttando unicamente gli strumenti standard di Git e dell'SDK Dart:

- **Configurazione**: I repository locali puntano alla directory degli hook versionata (`tool/hooks/`), configurabile con `dart run tool/setup_hooks.dart` (verificabile con `--check`).
- **Hook di Pre-Commit**: Esegue in sequenza bloccante:
  1. Verifica della formattazione dei soli file `.dart` tracciati e non generati (`dart run tool/format_check_tool.dart check`).
  2. Verifica dei limiti di riga sui file `.dart` e `.kt` del workspace (`dart run tool/file_limits_tool.dart check`).
  3. Verifica dell'ordinamento alfabetico delle chiavi ARB (`arb_tool check`).
  4. Validazione semantica delle traduzioni (`arb_tool validate`) e rigenerazione condizionale delle localizzazioni (`flutter gen-l10n` in `apps/alnetto`) quando vengono committati file `*.arb`.
  5. Generazione deterministica del codice tramite `build_runner build` per `packages/alnetto_data` (Drift DTO/tabelle) e `apps/alnetto` (Riverpod providers).
  6. Verifica di allineamento dello snapshot dello schema del database (`drift_dev schema dump` con validazione `git diff --exit-code drift_schemas/`).
  7. Validazione Single Source of Truth dello schema relazionale (`dart run tool/schema_ssot_tool.dart check`: tabelle, colonne, tipi SQL, nullability, PK, vincoli `UNIQUE`, indici e chiavi esterne).
  8. Verifica di sincronizzazione atomica delle versioni dell'applicazione (`dart run tool/version_sync_tool.dart check`, incluso build number `+N`).
  9. Validazione delle regole di lint architetturali, SOLID, DRY e token del Design System (`dart run tool/alnetto_lints_tool.dart`, inclusa whitelist pura AST su `alnetto_domain` ed estensione `no_dynamic_types` su `tool/`).
  10. Analisi statica completa su tutto il workspace con segnalazione fatale di warning e info (`flutter analyze --fatal-infos --fatal-warnings`).

Se uno qualsiasi di questi controlli fallisce, il commit viene rifiutato.

---

## 2. Pipeline di Continuous Integration (GitHub Actions)

Ogni push e pull request sul branch principale (inclusi file `.md` e `docs/**`, verificati da parity test e SSOT) innesca la pipeline `.github/workflows/ci.yml` in ambiente Linux isolato, riusabile anche tramite `workflow_call` come gate obbligatorio pre-deploy. Tutte le GitHub Actions sono pinnate tramite commit SHA completo.
Per le convenzioni su branch, commit e la strategia di rilascio deterministico, consultare il [Git Workflow & Release Pipeline](GIT_WORKFLOW.md).

### 2.1 Sequenza dei Passaggi di Verifica
1. **Risoluzione Centralizzata**: Risoluzione di tutte le dipendenze del monorepo con caching automatico tramite `flutter pub get`.
2. **Quality Gate Deterministici Rapidi**: Esecuzione in un unico step veloce di:
   - Formattazione (`dart run tool/format_check_tool.dart check`)
   - Limiti di riga (`file_limits_tool.dart check`)
   - Audit localizzazioni ARB (`arb_tool.dart check` e `validate`)
   - Validazione metadati store, versioni e note di rilascio (`storeship --config=storeship.yaml validate --metadata-only --versions --whatsnew`)
   - Validazione SSOT dello schema database (`schema_ssot_tool.dart check`)
   - Sincronizzazione versione interna (`version_sync_tool.dart check`)
   - Regole architetturali e M3 (`alnetto_lints_tool.dart`)
3. **Generazione di Codice Deterministica**: Esecuzione di `flutter gen-l10n` e `build_runner build` per `packages/alnetto_data` e `apps/alnetto`.
4. **Analisi Statica Bloccante**: Esecuzione dell'analyzer con flag `--fatal-infos` e `--fatal-warnings`.
5. **Suite di Test & Gate Coverage**:
   - Esecuzione dei test unitari sui pacchetti Dart (`dart test test packages/alnetto_lints/test`) e `flutter test --coverage` su `alnetto_domain`, `alnetto_data`, `alnetto_design_system` e `apps/alnetto --exclude-tags=store-assets`.
   - Verifica automatica delle soglie di coverage tramite `dart run tool/coverage_check_tool.dart check` (`alnetto_domain >= 95%`, totale workspace `>= 80%`).
   - I 34 asset PNG dello store (30 screenshot, 2 feature graphic, 2 icone) non sono tracciati in Git e vengono verificati automaticamente in `validate` (`flutter test --tags=store-assets` + `storeship validate --versions --whatsnew`) quando una PR/push modifica `test/store_assets/`, `alnetto_design_system`, `l10n`, `previews`, `storeship.yaml`, `dart_test.yaml` o `ci.yml`.
6. **Job Parallelo `build-android`**: Compilazione nativa Android (`flutter build apk --release --target-platform android-arm64`) con Java 21 e cache Gradle per verificare Kotlin, XML Glance e risorse Android a ogni PR/push.

---

## 3. Pipeline di Continuous Deployment (Google Play via `storeship 0.0.2`)

La pubblicazione verso Google Play avviene tramite il wrapper `.github/workflows/deploy.yml`, attivabile manualmente (`workflow_dispatch`), che delega build e upload al workflow riutilizzabile `TommasoScalici/storeship/.github/workflows/deploy_android.yml` pinnato a SHA (`v0.0.2`).

### 3.1 Sequenza dei Passaggi di Deploy
1. **Gate Pre-Deploy & Policy Branch**: Esegue `quality_gate` richiamando `.github/workflows/ci.yml` (`workflow_call`); i rilasci sui track `beta` e `production` sono bloccati se `github.ref != 'refs/heads/main'`.
2. **Action & Reusable Workflow SHA-Pinned**: Tutte le action di terze parti e i reusable workflow di `storeship` (`deploy_android.yml`, `sync_store_assets.yml`) sono pinnati a commit SHA immutabili (`v0.0.2`).
3. **Validazione Preventiva delle Note di Rilascio (What's New), Versioni & Metadati Store**:
   - Eseguita da `storeship --config=storeship.yaml validate --metadata-only --whatsnew --versions` usando la configurazione centrale [`storeship.yaml`](../storeship.yaml) (`whatsnew_header_template: "AlNetto v{version}:"`, limite **500 code unit UTF-16**, `title.txt <= 30`, `short_description.txt <= 80`, `full_description.txt <= 4000`).
4. **File Segreti Extra (`EXTRA_FILES_JSON`) & Validazione Pre-Build (`tool/prepare_release_build.dart`)**:
   - `deploy_android.yml` decodifica il secret `EXTRA_FILES_JSON` scrivendo `apps/alnetto/android/app/google-services.json` e `apps/alnetto/lib/firebase_options.dart` prima della build e li rimuove sempre in `if: always()`.
   - `tool/prepare_release_build.dart` verifica l'assenza di stub di esempio, valida i client OAuth (`client_type` `1` e `3`) per `dev.tommasoscalici.alnetto`, esporta `STORESHIP_EXTRA_BUILD_ARGS=--dart-define=GOOGLE_SERVER_CLIENT_ID=<web_client_id>` su `$GITHUB_ENV` ed esegue `flutter gen-l10n` + `build_runner`.
5. **Firma Sicura Android, Build AAB & Simboli**:
   - Keystore e `key.properties` vengono generati a runtime dai secret GitHub.
   - Compila l'AAB firmato per `android-arm,android-arm64` con `versionCode` letto da `apps/alnetto/pubspec.yaml` (`storeship version print-build-number --module=alnetto`), R8/ProGuard, `--obfuscate --split-debug-info=build/debug-info`, archiviando simboli Dart e `mapping.txt` (90 giorni) e caricandoli su Firebase Crashlytics (`crashlytics_app_id`).
6. **Caricamento Binario & Staged Rollout**:
   - `storeship deploy` carica `.aab`, `mapping.txt` e `whatsnew` in un singolo `Edit` atomico con rollback automatico sul track selezionato (`internal`, `alpha`, `beta`, `production`), supportando `rollout`, `is_draft`, `dry_run` e `changes_not_sent_for_review`.
7. **Generazione & Sincronizzazione Grafiche Store (`sync_store_assets: true`)**:
   - Quando abilitato, invoca come job isolato (`needs: deploy`) il wrapper `.github/workflows/sync_store_assets.yml` che richiama `TommasoScalici/storeship/.github/workflows/sync_store_assets.yml` (`v0.0.2`), rigenera on-the-fly i 34 PNG (`flutter test --tags=store-assets`), li archivia come Artifact (14 giorni) e sincronizza testi/immagini su Play Console (propagando `dry_run` e `changes_not_sent_for_review`).
8. **Pulizia Finale**: Gli step `if: always()` rimuovono keystore, `key.properties`, i file creati da `EXTRA_FILES_JSON` e gli stub generati.

---

## 4. Tooling CLI Locale di Workspace e Store

Il progetto combina tool nativi di workspace e il CLI ufficiale [`storeship`](https://pub.dev/packages/storeship) (`0.0.2`, configurato in [`storeship.yaml`](../storeship.yaml)):

| Tool CLI | Comando Principale | Scopo |
| :--- | :--- | :--- |
| `setup_hooks.dart` | `dart run tool/setup_hooks.dart [--check]` | Configura o verifica `git config core.hooksPath tool/hooks` per attivare l'hook di pre-commit. |
| `format_check_tool.dart` | `dart run tool/format_check_tool.dart check` | Verifica la formattazione sui soli file `.dart` tracciati non generati (esclusi `*.g.dart`, `*.freezed.dart`, `firebase_options.dart`). |
| `arb_tool.dart` | `dart run tool/arb_tool.dart sort && check && validate` | Ordina e valida la completezza e la conformità sintattica dei file ARB multilingua. |
| `file_limits_tool.dart` | `dart run tool/file_limits_tool.dart check` | Verifica il rispetto dei limiti di riga (<= 250 per i widget, <= 400 per sorgenti `.dart` e `.kt`). |
| `schema_ssot_tool.dart` | `dart run tool/schema_ssot_tool.dart check` | Valida che `schema.dbml`, il JSON Drift (tipi, nullability, PK, unique, indici, FK) e la documentazione architetturale siano sincronizzati al 100%. |
| `version_sync_tool.dart` | `dart run tool/version_sync_tool.dart check` | Sincronizza e valida i sorgenti Dart interni (`AppInfo.version`, `DataBackupService.appVersion`, assenza di `profileAppVersion` cablati) rispetto a `apps/alnetto/pubspec.yaml`. |
| `alnetto_lints_tool.dart` | `dart run tool/alnetto_lints_tool.dart` | Esegue l'auditor deterministico delle 23 regole architetturali, SOLID, DRY e token del Design System. |
| `coverage_check_tool.dart` | `dart run tool/coverage_check_tool.dart check` | Verifica dai file `lcov.info` le soglie minime di coverage (`>= 95%` domain, `>= 80%` workspace totale). |
| `prepare_release_build.dart` | `dart run tool/prepare_release_build.dart` | Valida `google-services.json` e `firebase_options.dart`, esporta `GOOGLE_SERVER_CLIENT_ID` su `$GITHUB_ENV` ed esegue `gen-l10n`/`build_runner`. |
| `storeship` | `storeship --config=storeship.yaml validate --metadata-only --versions --whatsnew` | Valida offline metadati Play Store, versioni, header `AlNetto v{version}:` e limiti UTF-16 delle note di rilascio. |
| `storeship` | `storeship --config=storeship.yaml validate --versions --whatsnew` | Verifica anche dimensioni e presenza dei 34 PNG generati (`icon`, `featureGraphic`, 5 slide × 3 form factor × 2 locale). |
| `storeship` | `storeship --config=storeship.yaml status` | Ispeziona live listing e release track su Google Play Console. |
| `storeship` | `storeship --config=storeship.yaml sync --generate --dry-run` | Rigenera i 34 PNG (`flutter test --tags=store-assets`) e simula la sincronizzazione atomica senza pubblicare. |

---

## 5. Igiene del Workspace e Configurazione IDE

Al fine di ridurre il carico cognitivo dello sviluppatore e prevenire modifiche accidentali ai file generati:

### 5.1 Esclusione dei File
Gli artefatti di compilazione temporanei (directory `.dart_tool/`, directory `build/`) sono nascosti dalla visualizzazione principale dell'albero dei file dell'IDE.

### 5.2 Annidamento dei File (File Nesting)
Nell'esploratore file dell'editor vengono applicate regole di raggruppamento visivo:
- I file generati automaticamente (`*.g.dart`, `*.freezed.dart`) sono annidati visivamente sotto il corrispondente file sorgente principale `*.dart`.
- I file di configurazione secondari (`pubspec.lock`, `analysis_options.yaml`, `l10n.yaml`) sono raggruppati sotto il `pubspec.yaml`.

### 5.3 Regole per Agenti AI (`AGENTS.md`)
Un file `AGENTS.md` posizionato alla radice del repository sintetizza le regole prescrittive per gli agenti e gli assistenti di programmazione:
- Uso tassativo dei token del design system (nessun valore hardcoded).
- Obbligo di attributi descrittivi e placeholder tipizzati per ogni stringa ARB.
- Obbligo di anteprima `@AlNettoPreview` e test automatico per ogni nuovo widget.
- Divieto di tipi `dynamic` o conversioni non sicure.
- Lingua inglese per tutto il codice sorgente e la documentazione tecnica.
