# Automazione, CI e Igiene del Workspace

Questo documento descrive i sistemi di controllo automatizzato del codice, le pipeline di Continuous Integration e le regole di igiene dell'ambiente di lavoro per **AlNetto**.

---

## 1. Git Hook Locali (Zero Dipendenze Esterne)

La verifica della qualità del codice inizia sulla macchina dello sviluppatore prima di ogni commit, sfruttando unicamente gli strumenti standard di Git e dell'SDK Dart:

- **Configurazione**: I repository locali puntano alla directory degli hook versionata (`tool/hooks/`).
- **Hook di Pre-Commit**: Esegue in sequenza bloccante:
  1. Verifica della formattazione del codice (`dart format --set-exit-if-changed`).
  2. Verifica dell'ordinamento alfabetico delle chiavi ARB (`arb_tool check`).
  3. Validazione semantica delle traduzioni (`arb_tool validate`).
  4. Generazione deterministica del codice tramite `build_runner` per `packages/alnetto_data` (Drift DTO/tabelle) e `apps/alnetto` (Riverpod providers).
  5. Verifica di allineamento dello snapshot dello schema del database (`drift_dev schema dump` con validazione `git diff --exit-code drift_schemas/`).
  6. Analisi statica completa su tutto il workspace con segnalazione fatale di warning e info (`flutter analyze --fatal-infos`).

Se uno qualsiasi di questi controlli fallisce, il commit viene rifiutato.

---

## 2. Pipeline di Continuous Integration (GitHub Actions)

Ogni push e pull request sul branch principale innesca la pipeline di validazione in ambiente Linux isolato.
Per le convenzioni su branch, commit e la strategia di rilascio automatizzato tramite *Release Please*, consultare il [Git Workflow & Release Pipeline](GIT_WORKFLOW.md).

### 2.1 Sequenza dei Passaggi di Verifica
1. **Verifica Versione Toolchain**: L'ambiente CI utilizza la versione esatta dell'SDK Flutter e Dart dichiarata nel workspace root.
2. **Risoluzione Centralizzata**: Risoluzione di tutte le dipendenze del monorepo con un'unica invocazione `flutter pub get` alla radice.
3. **Controllo Formattazione**: Rispetto rigoroso dei canoni di formattazione senza modifiche automatiche in pipeline.
4. **Audit delle Localizzazioni**: Esecuzione dei controlli di ordinamento e validazione completa delle risorse multilingua.
5. **Generazione di Codice Deterministica**: Esecuzione dei generatori di codice per le traduzioni e per i modelli/database.
6. **Analisi Statica Bloccante**: Esecuzione dell'analyzer con flag `--fatal-infos` e `--fatal-warnings`.
7. **Suite di Test e Copertura**:
   - Esecuzione immediata della suite di test unitari sul modulo di dominio (`dart test`).
   - Esecuzione dei test applicativi e di persistenza con misurazione della copertura del codice (`flutter test --coverage`).

---

## 3. Pipeline di Continuous Deployment (Google Play)

La pubblicazione verso Google Play avviene tramite la workflow `.github/workflows/deploy.yml`, attivabile sia manualmente (`workflow_dispatch`) sia automaticamente al rilascio di un tag da parte di Release Please.

### 3.1 Sequenza dei Passaggi di Deploy
1. **Toolchain su Node 24**: GitHub Actions configurate con le versioni più recenti (`actions/checkout@v5`, `actions/setup-java@v5`, `subosito/flutter-action@v2`).
2. **Validazione Preventiva delle Note di Rilascio (What's New)**:
   - I file risiedono in `apps/alnetto/distribution/whatsnew/whatsnew-<locale>` (es. `whatsnew-it-IT`).
   - Prima della compilazione, uno script in pipeline calcola i caratteri di ogni file e impone il limite rigido di **500 caratteri** imposto da Google Play Console. Se un file supera 500 caratteri, la pipeline fallisce immediatamente evitando il rifiuto dell'API.
3. **Firma Sicura Android**:
   - Il keystore (`upload-keystore.jks`) viene decodificato dal secret Base64 e posizionato in `apps/alnetto/android/app/`.
   - Il file `key.properties` viene generato a runtime con le credenziali sicure dei secret di GitHub.
4. **Compilazione Android App Bundle (AAB)**:
   - Supporta override del `build_number` (`versionCode`) oppure fallback deterministico su `github.run_number`.
5. **Caricamento Tramite Service Account**:
   - Caricamento automatizzato tramite `r0adkll/upload-google-play@v1` con parametro `tracks: internal` (o alpha/beta/production selezionabile).
   - Autenticazione diretta tramite Service Account GCP (`alnetto-ci-deployer`) associato ai permessi applicativi in Google Play Console.

---

## 4. Igiene del Workspace e Configurazione IDE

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
