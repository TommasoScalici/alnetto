# Git Workflow & Release Pipeline

Questo documento descrive il flusso di lavoro Git adottato per **AlNetto** e la pipeline snella e deterministica di rilascio su Google Play Store.

---

## 1. GitHub Flow

Il progetto adotta un approccio basato sul **GitHub Flow**, ottimizzato per la continuous delivery e iterazioni rapide senza sovrastrutture burocratiche o bot intermedi.

### 1.1 Regole Generali
- **Main Branch**: Il branch `main` è considerato sempre "deployable". Tutto il codice su `main` deve superare i quality gate deterministici, i test e l'analisi statica.
- **Feature Branch**: Nuove funzionalità, bugfix o refactoring ampi vengono sviluppati in un branch dedicato a partire da `main`:
  - Nomenclatura consigliata: `feature/nome-feature`, `fix/nome-bug`, `chore/task-manutenzione`.
- **Pull Request**: L'integrazione del codice su `main` avviene tramite Pull Request (PR) con verifica automatica della workflow `CI`.
- **Merge Strategy**: Viene utilizzato il metodo "Squash and Merge" con cancellazione automatica del branch per mantenere una history pulita e lineare su `main`.

---

## 2. Conventional Commits

Tutti i commit e i titoli delle PR su `main` seguono lo standard [Conventional Commits](https://www.conventionalcommits.org/):

- `feat`: Nuova funzionalità (incremento *minor*, es. da `1.10.0` a `1.11.0`).
- `fix`: Risoluzione di un bug (incremento *patch*, es. da `1.11.0` a `1.11.1`).
- `docs`: Modifiche alla documentazione.
- `style`: Modifiche di formattazione.
- `refactor`: Ristrutturazioni del codice senza variazioni funzionali.
- `perf`: Ottimizzazioni prestazionali.
- `test`: Aggiunta o modifica di test.
- `build`: Modifiche al sistema di build (es. Gradle, dipendenze).
- `ci`: Modifiche alle workflow GitHub Actions o agli script di CI.
- `chore`: Manutenzione del workspace e bump di versione.

---

## 3. Gestione Deterministica delle Versioni (`version_sync_tool.dart`)

Al posto di bot esterni che aprono PR ridondanti o disallineano i file sorgente, il versionamento di AlNetto è governato in modo atomico dal tool nativo `tool/version_sync_tool.dart`:

1. **Impostazione Nuova Versione (`set`)**:
   ```bash
   dart run tool/version_sync_tool.dart set 1.12.0+17
   ```
   Aggiorna simultaneamente `apps/alnetto/pubspec.yaml` (versione e build number `+N`), [`AppInfo.version`](../apps/alnetto/lib/app/app_info.dart) e `DataBackupService.appVersion`.
2. **Verifica di Sincronizzazione (`check`)**:
   ```bash
   dart run tool/version_sync_tool.dart check
   ```
   Eseguito in pre-commit, in `CI` e prima del deploy per garantire che tutti i target condividano la stessa identica versione SemVer + build number esplicito e che non esistano stringhe di versione cablate nell'app.
3. **Note di Rilascio & Metadati (`storeship`)**:
   Prima del rilascio si aggiornano `apps/alnetto/distribution/whatsnew/whatsnew-it-IT` e `whatsnew-en-US` (tramite la skill `update-whatsnew`) e si validano (incluso header `AlNetto v<version>:`, limite <= 500 code unit UTF-16 e metadati store) con:
   ```bash
   storeship --config=storeship.yaml validate --metadata-only --versions --whatsnew
   ```

---

## 4. Pipeline di Pubblicazione su Google Play (`deploy.yml`)

La pubblicazione verso Google Play avviene tramite il wrapper `.github/workflows/deploy.yml`, attivabile manualmente con un singolo comando (`gh workflow run "Deploy to Google Play" -f track=internal`), appoggiato ai reusable workflow SHA-pinnati di `storeship 0.0.2`.

1. **Gate CI & Policy Branch**: Esegue `ci.yml` come prerequisito (`quality_gate`); i rilasci su `beta` e `production` sono consentiti solo da `refs/heads/main`.
2. **Validazione Pre-Deploy**: Verifica offline metadati store, note di rilascio e versioni tramite `storeship --config=storeship.yaml validate --metadata-only --whatsnew --versions`.
3. **File Segreti & Codegen (`EXTRA_FILES_JSON` + `tool/prepare_release_build.dart`)**: Decodifica `google-services.json` e `firebase_options.dart` da `EXTRA_FILES_JSON`, valida i client OAuth (`1` e `3`), esporta `GOOGLE_SERVER_CLIENT_ID` via `STORESHIP_EXTRA_BUILD_ARGS` ed esegue `gen-l10n` + `build_runner`.
4. **Compilazione Ottimizzata AAB & Simboli**: Compila l'Android App Bundle (`.aab`) firmato per `android-arm,android-arm64` usando il `versionCode` di `apps/alnetto/pubspec.yaml`, R8/ProGuard + `--obfuscate --split-debug-info`, archiviando simboli Dart/`mapping.txt` e caricandoli su Crashlytics.
5. **Upload Atomico su Google Play & Staged Rollout**: `storeship deploy` carica `.aab`, `mapping.txt` e note di rilascio sul track selezionato (`internal`, `alpha`, `beta`, `production`), con supporto a `rollout`, `is_draft`, `dry_run` e `changes_not_sent_for_review`, e rigenera/sincronizza i 34 PNG via `sync_store_assets.yml` se `sync_store_assets=true`.
