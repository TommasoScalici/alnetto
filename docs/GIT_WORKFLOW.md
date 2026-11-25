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
   dart run tool/version_sync_tool.dart set 1.12.0
   ```
   Aggiorna simultaneamente `apps/alnetto/pubspec.yaml`, [`AppInfo.version`](../apps/alnetto/lib/app/app_info.dart) e `DataBackupService.appVersion`.
2. **Verifica di Sincronizzazione (`check`)**:
   ```bash
   dart run tool/version_sync_tool.dart check
   ```
   Eseguito in pre-commit, in `CI` e prima del deploy per garantire che tutti i target condividano la stessa identica versione SemVer e che non esistano stringhe di versione cablate nell'app.
3. **Note di Rilascio (`whatsnew_tool.dart`)**:
   Prima del rilascio si aggiornano `apps/alnetto/distribution/whatsnew/whatsnew-it-IT` e `whatsnew-en-US` (tramite la skill `update-whatsnew`) e si validano con:
   ```bash
   dart run tool/whatsnew_tool.dart validate
   ```

---

## 4. Pipeline di Pubblicazione su Google Play (`deploy.yml`)

La pubblicazione verso Google Play avviene tramite la workflow `.github/workflows/deploy.yml`, attivabile con un singolo comando (`gh workflow run "Deploy to Google Play" -f track=internal`) oppure creando una GitHub Release:

1. **Validazione Pre-Deploy**: Verifica la sincronizzazione della versione (`version_sync_tool.dart check`), le note di rilascio (`whatsnew_tool.dart validate`, max 500 caratteri) e gli asset dello store (`play_store_tool.dart validate`).
2. **Compilazione Ottimizzata AAB**: Compila l'Android App Bundle (`.aab`) firmato per le sole architetture fisiche (`android-arm,android-arm64`) sfruttando il caching Gradle del monorepo e parametri JVM calibrati per i runner GitHub Actions.
3. **Upload su Google Play**: Carica l'artefatto `.aab` e le note di rilascio sulla traccia selezionata (`internal`, `alpha`, `beta`, `production`) tramite Service Account GCP.
4. **GitHub Release Automatica**: Se non esiste ancora una GitHub Release per la versione corrente, la workflow crea automaticamente il tag e la release `alnetto-v<version>` allegando le note di rilascio in italiano e inglese.
