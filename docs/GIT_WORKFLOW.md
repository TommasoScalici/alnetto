# Git Workflow & Release Pipeline

Questo documento descrive il flusso di lavoro Git adottato per **AlNetto** e la strategia di rilascio automatizzato tramite GitHub Actions e Release Please.

---

## 1. GitHub Flow

Il progetto adotta un approccio basato sul **GitHub Flow**, ottimizzato per la continuous delivery e iterazioni rapide in team ristretti o single-developer.

### 1.1 Regole Generali
- **Main Branch**: Il branch `main` è considerato sempre "deployable". Tutto il codice su `main` deve superare i test e l'analisi statica.
- **Feature Branch**: Ogni nuova funzionalità, bugfix o refactoring deve essere sviluppato in un branch dedicato a partire da `main`.
  - Nomenclatura consigliata: `feature/nome-feature`, `fix/nome-bug`, `chore/task-manutenzione`.
- **Pull Request**: L'integrazione del codice su `main` avviene esclusivamente tramite Pull Request (PR).
  - La CI deve completarsi con successo.
  - La revisione del codice è fortemente raccomandata (almeno un check incrociato con l'Agent).
- **Merge Strategy**: Viene utilizzato il metodo "Squash and Merge" per mantenere una history lineare su `main`.

---

## 2. Conventional Commits

Per consentire l'automazione semantica delle release e del changelog, **tutti i commit** (o i titoli delle PR se si fa squash) su `main` devono seguire lo standard [Conventional Commits](https://www.conventionalcommits.org/).

### 2.1 Formati Supportati
- `feat`: Nuova funzionalità (innesca una *minor release*, es. da 1.0.0 a 1.1.0).
- `fix`: Risoluzione di un bug (innesca una *patch release*, es. da 1.0.0 a 1.0.1).
- `docs`: Modifiche esclusive alla documentazione (non innesca release).
- `style`: Modifiche di formattazione, spaziature, ecc. (non innesca release).
- `refactor`: Ristrutturazioni logiche del codice.
- `perf`: Ottimizzazioni prestazionali (patch).
- `test`: Aggiunta o modifica di test esistenti.
- `build`: Modifiche al sistema di build (es. Gradle, podspec) o dipendenze.
- `ci`: Modifiche a configurazioni e script di GitHub Actions.
- `chore`: Modifiche di servizio minori (es. pulizia).

**Breaking Changes**: Qualsiasi commit (es. `feat!:` o un footer `BREAKING CHANGE:`) contenente breaking changes incrementerà la *major version* (es. da 1.0.0 a 2.0.0).

---

## 3. Automazione dei Rilasci (Release Please)

La generazione delle versioni, l'aggiornamento del file `CHANGELOG.md` e la creazione dei tag su GitHub sono gestiti da [Release Please](https://github.com/googleapis/release-please).

### 3.1 Funzionamento
1. **Analisi dei Commit**: Ogni merge su `main` viene analizzato. Se ci sono commit di tipo `feat` o `fix`, Release Please calcola la nuova versione semantica (SemVer).
2. **Release PR**: Viene creata automaticamente (e tenuta aggiornata) una "Release PR" contenente l'aggiornamento della versione nei `pubspec.yaml` e il Changelog.
3. **Esecuzione Rilascio**: Quando si decide di fare una nuova release ufficiale, si effettua il merge manuale della "Release PR".
4. **Tagging**: Al momento del merge, Release Please crea automaticamente il tag Git e una GitHub Release formale.

---

## 4. Pipeline di Pubblicazione su Play Store

Il merge di una Release PR (e il conseguente nuovo tag di release) innesca una workflow dedicata per il deployment sullo store Google Play, tramite le Google Play Developer API.

1. **Trigger**: Creazione di un nuovo tag o GitHub Release.
2. **Note di Rilascio (What's New)**: I file in `apps/alnetto/distribution/whatsnew/` (`whatsnew-it-IT` e `whatsnew-en-US`) descrivono le novità per gli utenti (limite rigido: max 500 caratteri). Possono essere aggiornati rapidamente con la skill assistente `update-whatsnew` e convalidati tramite `dart run tool/whatsnew_tool.dart validate`.
3. **Firma Eseguibile**: Compilazione dell'Android App Bundle (`.aab`) usando il Keystore protetto memorizzato in GitHub Secrets.
4. **Distribuzione (Fastlane o Plugin GHA)**: L'artefatto `.aab` viene automaticamente pubblicato sulla traccia **Internal Testing** del Google Play Console.
5. **Promozione**: La promozione da Internal a Alpha/Beta/Prod avverrà inizialmente in modo manuale dalla Play Console, per avere un controllo rigido della QA prima della distribuzione agli utenti reali.
