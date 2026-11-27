# Automazione, CI e Igiene del Workspace

Questo documento descrive i sistemi di controllo automatizzato del codice, le pipeline di Continuous Integration e le regole di igiene dell'ambiente di lavoro per **AlNetto**.

---

## 1. Git Hook Locali (Zero Dipendenze Esterne)

La verifica della qualità del codice inizia sulla macchina dello sviluppatore prima di ogni commit, sfruttando unicamente gli strumenti standard di Git e dell'SDK Dart:

- **Configurazione**: I repository locali puntano alla directory degli hook versionata (`tool/hooks/`).
- **Hook di Pre-Commit**: Esegue in sequenza bloccante:
  1. Verifica della formattazione dei soli file `.dart` tracciati e non generati (`dart run tool/format_check_tool.dart check`).
  2. Verifica dei limiti di riga sui file `.dart` e `.kt` del workspace (`dart run tool/file_limits_tool.dart check`).
  3. Verifica dell'ordinamento alfabetico delle chiavi ARB (`arb_tool check`).
  4. Validazione semantica delle traduzioni (`arb_tool validate`).
  5. Generazione deterministica del codice tramite `build_runner build` per `packages/alnetto_data` (Drift DTO/tabelle) e `apps/alnetto` (Riverpod providers).
  6. Verifica di allineamento dello snapshot dello schema del database (`drift_dev schema dump` con validazione `git diff --exit-code drift_schemas/`).
  7. Validazione Single Source of Truth dello schema relazionale (`dart run tool/schema_ssot_tool.dart check`: tabelle, colonne, tipi SQL, nullability, PK, vincoli `UNIQUE`, indici e chiavi esterne).
  8. Verifica di sincronizzazione atomica delle versioni dell'applicazione (`dart run tool/version_sync_tool.dart check`).
  9. Validazione delle regole di lint architetturali, SOLID, DRY e token del Design System (`dart run tool/alnetto_lints_tool.dart`, inclusa whitelist pura AST su `alnetto_domain`).
  10. Analisi statica completa su tutto il workspace con segnalazione fatale di warning e info (`flutter analyze --fatal-infos --fatal-warnings`).

Se uno qualsiasi di questi controlli fallisce, il commit viene rifiutato.

---

## 2. Pipeline di Continuous Integration (GitHub Actions)

Ogni push e pull request sul branch principale innesca la pipeline lineare `.github/workflows/ci.yml` in ambiente Linux isolato.
Per le convenzioni su branch, commit e la strategia di rilascio deterministico, consultare il [Git Workflow & Release Pipeline](GIT_WORKFLOW.md).

### 2.1 Sequenza dei Passaggi di Verifica
1. **Risoluzione Centralizzata**: Risoluzione di tutte le dipendenze del monorepo con caching automatico tramite `flutter pub get`.
2. **Quality Gate Deterministici Rapidi**: Esecuzione in un unico step veloce di:
   - Formattazione (`dart format --output=none --set-exit-if-changed`)
   - Limiti di riga (`file_limits_tool.dart check`)
   - Audit localizzazioni ARB (`arb_tool.dart check` e `validate`)
   - Validazione asset store e note di rilascio (`store_assets_tool.dart validate` e `whatsnew_tool.dart validate`)
   - Validazione SSOT dello schema database (`schema_ssot_tool.dart check`)
   - Sincronizzazione versione (`version_sync_tool.dart check`)
   - Regole architetturali e M3 (`alnetto_lints_tool.dart`)
3. **Generazione di Codice Deterministica**: Esecuzione di `flutter gen-l10n` e `build_runner build` per `packages/alnetto_data` e `apps/alnetto`.
4. **Analisi Statica Bloccante**: Esecuzione dell'analyzer con flag `--fatal-infos` e `--fatal-warnings`.
5. **Suite di Test Rapida**:
   - Esecuzione dei test unitari sui pacchetti Dart (`dart test`).
   - Esecuzione dei test applicativi e widget (`flutter test --exclude-tags=store-assets`), escludendo la rigenerazione massiva dei 32 screenshot PNG dello store (eseguita solo on-demand tramite `store_assets_tool.dart generate`).

---

## 3. Pipeline di Continuous Deployment (Google Play)

La pubblicazione verso Google Play avviene tramite la workflow `.github/workflows/deploy.yml`, attivabile manualmente (`workflow_dispatch`) o alla pubblicazione di una GitHub Release.

### 3.1 Sequenza dei Passaggi di Deploy
1. **Toolchain su Node 24**: GitHub Actions configurate con le versioni più recenti (`actions/checkout@v5`, `actions/setup-java@v5`, `subosito/flutter-action@v2`).
2. **Validazione Preventiva delle Note di Rilascio (What's New)**:
   - I file risiedono in `apps/alnetto/distribution/whatsnew/whatsnew-<locale>` (es. `whatsnew-it-IT`).
   - Verifica automatizzata tramite `dart run tool/whatsnew_tool.dart validate` che garantisce il rispetto del limite rigido di **500 caratteri** imposto da Google Play Console.
3. **Validazione Metadati & Asset Grafici dello Store**:
   - I file risiedono in `apps/alnetto/distribution/play_store/{it-IT,en-US}/` conformi alla struttura gerarchica Fastlane `supply`.
   - Verifica tramite `dart run tool/play_store_tool.dart validate`:
     - `title.txt` (<= 30 caratteri)
     - `short_description.txt` (<= 80 caratteri)
     - `full_description.txt` (<= 4000 caratteri)
     - Presenza di screenshot (Phone, Tablet 7", Tablet 10"), Feature Graphic (`1024x500`) e Icona (`512x512`).
4. **Firma Sicura Android**:
   - Il keystore (`upload-keystore.jks`) viene decodificato dal secret Base64 e posizionato in `apps/alnetto/android/app/`.
   - Il file `key.properties` viene generato a runtime con le credenziali sicure dei secret di GitHub.
   - Il workflow valida inoltre `GOOGLE_SERVICES_JSON` verificando la presenza del client `dev.tommasoscalici.alnetto` con entrambi i `client_type` OAuth (`1` Android SHA-1 e `3` Web Client ID per `google_sign_in`).
5. **Compilazione Android App Bundle (AAB)**:
   - Supporta override del `build_number` (`versionCode`) oppure fallback deterministico su `github.run_number`.
6. **Caricamento Binario Tramite Service Account**:
   - Caricamento automatizzato del binario `.aab` e delle note di rilascio tramite `r0adkll/upload-google-play@v1` con parametro `tracks: internal` (o alpha/beta/production).
   - Autenticazione diretta tramite Service Account GCP (`alnetto-ci-deployer`) associato ai permessi applicativi in Google Play Console.
7. **Sincronizzazione Automatica Schede Store & Grafiche (`tool/play_store_tool.dart`)**:
   - Quando `sync_store_assets: true` (selezionabile via `workflow_dispatch`) o in caso di pubblicazione di una nuova release ufficiale, il tool nativo `tool/play_store_tool.dart sync-all` si autentica con le API AndroidPublisher v3 e aggiorna atomicamente testi e immagini promozionali.

---

## 4. Tooling CLI Locale di Workspace e Store (Puro Dart, Zero-Install)

Il progetto fornisce tool nativi in Dart per la manutenzione del codice e la gestione end-to-end dello Store:

| Tool CLI | Comando Principale | Scopo |
| :--- | :--- | :--- |
| `format_check_tool.dart` | `dart run tool/format_check_tool.dart check` | Verifica la formattazione sui soli file `.dart` tracciati non generati (esclusi `*.g.dart`, `*.freezed.dart`, `firebase_options.dart`). |
| `arb_tool.dart` | `dart run tool/arb_tool.dart sort && check && validate` | Ordina e valida la completezza e la conformità sintattica dei file ARB multilingua. |
| `file_limits_tool.dart` | `dart run tool/file_limits_tool.dart check` | Verifica il rispetto dei limiti di riga (<= 250 per i widget, <= 400 per sorgenti `.dart` e `.kt`). |
| `schema_ssot_tool.dart` | `dart run tool/schema_ssot_tool.dart check` | Valida che `schema.dbml`, il JSON Drift (tipi, nullability, PK, unique, indici, FK) e la documentazione architetturale siano sincronizzati al 100%. |
| `version_sync_tool.dart` | `dart run tool/version_sync_tool.dart check` | Ispeziona, imposta (`set <X.Y.Z>`) e valida che `pubspec.yaml`, `AppInfo.version` e `DataBackupService` condividano la stessa versione senza letterali cablati. |
| `alnetto_lints_tool.dart` | `dart run tool/alnetto_lints_tool.dart` | Esegue l'auditor deterministico delle 16 regole architetturali, SOLID, DRY e token del Design System. |
| `store_assets_tool.dart` | `dart run tool/store_assets_tool.dart generate` | Renderizza in modalità headless 34 asset PNG ad alta risoluzione (banner, icone, screenshot). |
| `store_assets_tool.dart` | `dart run tool/store_assets_tool.dart validate` | Verifica dimensioni e byte size di tutti gli asset grafici generati. |
| `whatsnew_tool.dart` | `dart run tool/whatsnew_tool.dart validate` | Controlla il limite di 500 caratteri e la presenza di note per tutti i locale. |
| `play_store_tool.dart` | `dart run tool/play_store_tool.dart validate` | Valida metadati, testi descrittivi e credenziali Google Play API. |
| `play_store_tool.dart` | `dart run tool/play_store_tool.dart sync-all --dry-run` | Testa la sincronizzazione atomica su Google Play Console senza pubblicare. |
| `play_store_tool.dart` | `dart run tool/play_store_tool.dart sync-all` | Pubblica testi, screenshot e banner direttamente sulla Play Console. |

---

## 5. Igiene del Workspace e Configurazione IDE

Al fine di ridurre il carico cognitivo dello sviluppatore e prevenire modifiche accidentali ai file generati:

### 3.1 Esclusione dei File
Gli artefatti di compilazione temporanei (directory `.dart_tool/`, directory `build/`) sono nascosti dalla visualizzazione principale dell'albero dei file dell'IDE.

### 3.2 Annidamento dei File (File Nesting)
Nell'esploratore file dell'editor vengono applicate regole di raggruppamento visivo:
- I file generati automaticamente (`*.g.dart`, `*.freezed.dart`) sono annidati visivamente sotto il corrispondente file sorgente principale `*.dart`.
- I file di configurazione secondari (`pubspec.lock`, `analysis_options.yaml`, `l10n.yaml`) sono raggruppati sotto il `pubspec.yaml`.

### 3.3 Regole per Agenti AI (`AGENTS.md`)
Un file `AGENTS.md` posizionato alla radice del repository sintetizza le regole prescrittive per gli agenti e gli assistenti di programmazione:
- Uso tassativo dei token del design system (nessun valore hardcoded).
- Obbligo di attributi descrittivi e placeholder tipizzati per ogni stringa ARB.
- Obbligo di anteprima `@AlNettoPreview` e test automatico per ogni nuovo widget.
- Divieto di tipi `dynamic` o conversioni non sicure.
- Lingua inglese per tutto il codice sorgente e la documentazione tecnica.
