# Analisi di `tax_code_flutter`: pregi e difetti

Analisi del monorepo (`shared/`, `mobile/`, `wearable/`, `scripts/`), scritta per capire cosa portare in **AlNetto** e cosa invece correggere.

> [!NOTE]
> Ho misurato i valori hardcoded con una ricerca regex su `mobile/lib/widgets` e `mobile/lib/screens`, escludendo i file di preview. Sono indicatori approssimativi, non un audit completo.

---

## 1. Panoramica rapida

| Area | Voto | Sintesi |
|---|---|---|
| Analisi statica | ⭐⭐⭐⭐⭐ | `very_good_analysis` + strict mode + regole extra, con il motivo scritto accanto a ogni regola disattivata |
| Localizzazione | ⭐⭐⭐⭐ | ARB ordinati, `description` e placeholder tipizzati. Però nulla di questo viene verificato automaticamente |
| Color token | ⭐⭐⭐⭐ | Zero `Color(0x…)` nei widget, ma i ColorScheme sono definiti due volte |
| Token di spaziatura e forma | ⭐⭐ | Esistono solo su Wear OS. Su mobile i valori sono hardcoded quasi ovunque |
| Widget Preview | ⭐⭐⭐ | Coprono tutti i widget, ma con molto boilerplate e le screen preview rischiano di divergere dagli screen reali |
| Architettura e DI | ⭐⭐⭐ | Composition root a livelli e adapter per i plugin. Però gli stati sono mutabili e la DI è duplicata |
| Gestione dipendenze | ⭐⭐ | Il pubspec root non è un vero workspace: versioni ripetute in più file e lockfile ignorati da git |
| Test | ⭐⭐⭐⭐ | Coprono tutti i layer e usano i fake, ma ci sono file di test vuoti e alcuni hack |
| Automazione e CI | ⭐ | Nessuna CI e nessun git hook |

---

## 2. Pregi (da portare in AlNetto)

### 2.1 Analisi statica rigorosa e documentata
- Il file [analysis_options.yaml](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/analysis_options.yaml) alla root viene ereditato da tutti i package tramite `include: ../analysis_options.yaml`.
- Sono attivi `strict-casts`, `strict-inference` e `strict-raw-types`.
- Regole aggiunte sopra VGA che contano davvero: `unawaited_futures`, `use_build_context_synchronously`, `cancel_subscriptions`, `close_sinks`, `always_use_package_imports`, `avoid_redundant_argument_values`.
- **Ogni regola disattivata è commentata** (per esempio `sort_pub_dependencies`). È una buona abitudine: chi legge capisce il perché.

### 2.2 Localizzazione ben organizzata
- Lo script [sort_arb.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/scripts/sort_arb.dart) ordina le chiavi in modo deterministico: prima `@@*`, poi le coppie `key`/`@key`, infine i metadati orfani. Così i diff restano puliti.
- In [app_en.arb](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/l10n/app_en.arb) ogni chiave ha una `description` e i placeholder hanno `type` ed `example`.
- L'estensione `context.l10n` è definita in [l10n.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/l10n/l10n.dart). I delegate sono raccolti in un unico punto, [app_localizations_setup.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/l10n/app_localizations_setup.dart).
- `remove_unused_localizations` tra le dev dependencies elimina le stringhe non più usate.
- Nei widget non ci sono `Text('…')` con stringhe letterali.

### 2.3 Design token per i colori
- [AppColors](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/shared/lib/theme/app_colors.dart) è una `abstract final class`. Ogni token ha la sua documentazione `///` e i token sono **semantici** (`opticalWhite`, `cameraScrim`, `warningContainer`), non generici come "green500".
- Nei widget non c'è nessun `Color(0x…)`: i colori arrivano tutti da token o da `colorScheme`.
- I component theme in [app_theme.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/core/theme/app_theme.dart) (bottoni, input, sheet, dialog, segmented) sono completi, quindi i widget non devono stilizzarsi da soli.
- [WearDimensions](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/wearable/lib/core/theme/wear_dimensions.dart) mostra come dovrebbero essere fatti dei token di dimensione: semantici e documentati.
- Le estensioni `context.colorScheme`, `context.textTheme` e `context.isDark` rendono il codice più leggibile.

### 2.4 Widget Preview diffuse
- Ogni widget ha una preview `@Preview` e ci sono preview anche a livello di screen (dashboard, form, welcome).
- Esiste un **smoke test che pompa tutte le preview**: [previews_test.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/test/widgets/previews_test.dart). Se una preview si rompe, se ne accorge la CI e non solo l'IDE.
- Le preview usano già i delegate e i temi reali.

### 2.5 Dependency injection e disaccoppiamento
- [providers.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/core/providers.dart) è un composition root a **livelli espliciti**: istanze esterne, poi servizi, stato, repository e controller.
- Tutte le dipendenze passano dal costruttore.
- I plugin sono nascosti dietro un **adapter** (`ShareAdapter`, `AppPermissionHandlerAdapter`), quindi la logica si può testare senza piattaforma.
- I widget di presentazione ricevono callback e hanno default localizzati che si possono sovrascrivere ([DashboardFab](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/widgets/dashboard/dashboard_fab.dart)).
- La cache locale è nascosta dietro un'interfaccia ([LocalCacheService](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/shared/lib/services/local_cache_service.dart)).

### 2.6 Dart e Flutter moderni
- Usa i class modifier: `abstract final class`, `final class`, `interface class`.
- Usa i null-aware element (`'birthPlace': ?resolvedBirthPlace`), `SharedPreferencesAsync` e `withValues(alpha:)`.
- È già migrato al package separato `material_ui`.

### 2.7 Test e strumenti
- Test per controller, servizi, widget e screen, più fake dedicati ([shared/test/fakes](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/shared/test/fakes)).
- Un helper [pump_app.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/test/helpers/pump_app.dart) prepara l'albero dei widget nei test.
- Gli screenshot per il Play Store vengono generati da test, quindi sono riproducibili.
- Il bootstrap è centralizzato ([app_bootstrap.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/shared/lib/utils/app_bootstrap.dart)) e Crashlytics è attivo solo in release.

---

## 3. Difetti (da evitare in AlNetto)

### 3.1 Il pubspec non è davvero centralizzato
- Il [pubspec.yaml root](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/pubspec.yaml) contiene solo `very_good_analysis`. **Non usa i pub workspace**: niente `workspace:` nella root e niente `resolution: workspace` nei package.
- Le stesse dipendenze sono dichiarate in tre pubspec con versioni ripetute (`firebase_*`, `provider`, `intl`, `logger`, …). Ci sono **tre lockfile** separati.
- `pubspec.lock` è in [.gitignore](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/.gitignore). Per un'app questo è sbagliato: le build non sono riproducibili.
- La documentazione è disallineata: il README dichiara Flutter `3.22`, ma il codice usa `material_ui` e i null-aware element, che richiedono versioni molto più recenti.

### 3.2 Il tema viola il DRY
- In [app_theme.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/core/theme/app_theme.dart#L18-L367) `darkTheme` e `lightTheme` sono **due copie quasi identiche di circa 170 righe**. Cambiano solo pochi valori, come l'elevation del FAB.
- I `ColorScheme` sono definiti **due volte**, in [shared AppColors](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/shared/lib/theme/app_colors.dart#L250-L327) e in [mobile AppTheme](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/core/theme/app_theme.dart#L369-L447). In entrambi ci sono `Color(0x…)` letterali per secondary e tertiary che non passano dai token.
- [Settings](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/settings.dart) è un'indirezione che non aggiunge nulla (YAGNI).
- `shadowCard(bool isDark)` costringe a passare la luminosità a mano. Con un `ThemeExtension` non servirebbe.

### 3.3 Mancano i token di spaziatura e forma su mobile
Valori letterali trovati nei widget e negli screen di mobile:

| Pattern | Occorrenze |
|---|---|
| `SizedBox(height/width: <numero>)` | **138** |
| `Radius.circular(<numero>)` | **91** |
| `EdgeInsets.*(<numero>)` | **63** |
| `withValues(alpha: …)` ad hoc | **54** |
| `fontSize: <numero>` | **34** |

Su Wear OS questi token esistono, su mobile no. Un esempio è [FormSectionDivider](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/widgets/form/form_section_divider.dart), che contiene `fontSize: 11`, `letterSpacing: 1.2`, opacità diverse per light e dark e padding a `14.0`.

### 3.4 Le preview duplicano codice e rischiano di divergere
- **Boilerplate copiato in ogni preview**: `MaterialApp`, toggle del tema, `_showFeedback` e toolbar con i chip. Lo si vede in [dashboard_fab_preview.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/widgets/previews/dashboard_fab_preview.dart).
- **Le screen preview ricostruiscono lo screen invece di usarlo.** [DashboardScreenPreview](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/widgets/previews/dashboard_screen_preview.dart#L301-L336) crea un proprio `ListView.builder`, mentre l'`HomePage` reale usa `ContactsList`. Il risultato è che la preview è "sincronizzata" solo finché qualcuno si ricorda di aggiornarla a mano.
- Le preview non sfruttano i parametri di `@Preview` (`brightness`, `localizations`, `wrapper`, `theme`) e reimplementano i toggle in ogni file.
- I dati di esempio (Mario Rossi, …) sono hardcoded in ogni preview e non condivisi con i test.
- Lo smoke test va aggiornato a mano: una nuova preview che non viene aggiunta lì non viene testata.

### 3.5 Le regole sugli ARB non vengono fatte rispettare
- `sort_arb.dart` **ordina e basta**. Non controlla che la `description` ci sia, non verifica che le chiavi siano le stesse tra le lingue e non ha una modalità di verifica (`--check`) che fallisca in CI.
- `l10n.yaml` non usa `required-resource-attributes: true`, che farebbe fallire la generazione se manca un `@key`.
- Il getter nullable obbliga a scrivere il fallback `?? AppLocalizationsEn()`.

### 3.6 Codice stringly-typed
- [ErrorMapper](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/shared/lib/utils/error_mapper.dart) restituisce **chiavi stringa** (`'networkError'`), che poi vanno ritradotte in l10n. Se una chiave manca, il compilatore non se ne accorge.
- I campi del form sono chiavi stringa (`form.control('firstName')`) e i valori arrivano con cast come `as String?` ([form_page_controller.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/controllers/form_page_controller.dart#L46-L50)).
- Il genere è una stringa (`'M'`/`'F'`) invece di un enum.
- La chiave delle preferenze `'theme'` è un letterale dentro [ThemeService](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/shared/lib/services/theme_service.dart).
- Le route passano argomenti con `settings.arguments as Contact?` ([routes.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/routes.dart)) e la route di fallback contiene una **stringa hardcoded non localizzata**.

### 3.7 Gli stati sono mutabili
- [FormPageController](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/controllers/form_page_controller.dart#L28-L34) espone campi pubblici mutabili (`isLoading`, `birthplaces`, `errorKey`, …).
- C'è un flag `_isDisposed` gestito a mano e l'inizializzazione asincrona parte dal costruttore.
- `ContactRepository` restituisce la lista interna così com'è, senza una vista non modificabile.
- Stati impossibili come "loading e insieme errore" non sono esclusi dal tipo.

### 3.8 Il modello di dominio dipende dall'infrastruttura
- [Contact](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/shared/lib/models/contact.dart) ha insieme annotazioni `@HiveType`, `@JsonSerializable` e un converter per i Timestamp di Firestore.
- Il dominio conosce quindi tre tecnologie di persistenza. Cambiarne una significa toccare il modello.

### 3.9 La DI è duplicata e controllata solo a runtime
- L'elenco dei provider è **replicato** in [providers.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/core/providers.dart), in [pump_app.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/test/helpers/pump_app.dart#L124-L163), nelle preview e in wearable. Ogni modifica va fatta in quattro posti.
- Con Provider, una dipendenza mancante si scopre solo a runtime (`ProviderNotFoundException`).

### 3.10 Interfacce poco coerenti
- Il suffisso `*Abstract` (`SharingServiceAbstract`) non è idiomatico in Dart.
- Alcuni servizi hanno un'interfaccia, altri no (`AuthService`, `DatabaseService`, `ContactRepository`). Le preview implementano classi concrete con `implements`, come `_ScreenPreviewAuthService`.

### 3.11 Problemi nei test
- Ci sono **file di test vuoti** (`void main() {}`): [camera_page_test.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/test/screens/camera_page_test.dart) e `info_service_test.dart`. Gonfiano la percezione di copertura.
- `pumpApp` contiene `try { authService.isGuest } on Object catch` per capire se un mock è già stato configurato.
- **Il codice di produzione sa di essere in test**: [AppTypography](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/core/theme/app_typography.dart#L13) controlla `isFlutterTestEnvironment`.
- `GoogleFonts` scarica i font a runtime: serve la rete e c'è un tema privacy, dato che le richieste vanno a Google.

### 3.12 Altro
- **8 file superano le 400 righe** (`birthplace_autocomplete_field` 550, `barcode_bottom_sheet` 523, `share_contact_bottom_sheet` 498, …).
- Commenti in lingue diverse nel codice (`// <-- INIETTATA QUI` in [sharing_service.dart](file:///c:/Users/Tommaso/source/repos/tax_code_flutter/mobile/lib/services/sharing_service.dart)).
- Ci sono 41 `context.read`/`watch` nei widget. Alcuni widget foglia leggono lo stato invece di ricevere callback.
- Alcuni lint disattivati sono troppo permissivi. Per esempio `avoid_positional_boolean_parameters: false` consente proprio `shadowCard(bool isDark)`.
- Non ci sono **CI, git hook né controlli di formattazione** automatici.

---

## 4. Cosa portare in AlNetto

| Cosa | Azione |
|---|---|
| VGA + strict mode + regole extra commentate | ✅ Tenere così com'è |
| `sort_arb.dart` + `description` obbligatoria | ✅ Tenere, aggiungendo `--check`, validazione e controllo di parità tra lingue |
| Token semantici documentati | ✅ Tenere ed estendere a spaziatura, raggi, durate e opacità |
| Component theme completi | ✅ Tenere, con **un solo builder** per light e dark |
| Preview per ogni widget e smoke test | ✅ Tenere, aggiungendo un wrapper condiviso, fixture comuni e screen preview che renderizzano lo screen reale |
| Composition root a livelli e adapter per i plugin | ✅ Tenere, con **un'unica definizione** sovrascrivibile da test e preview |
| Pubspec "centralizzato" | 🔁 Sostituire con i **pub workspace** e un solo lockfile versionato |
| ChangeNotifier con campi mutabili | 🔁 Sostituire con stato immutabile e sealed state |
| Chiavi d'errore stringa | 🔁 Sostituire con sealed failure e switch esaustivo verso l10n |
| Modello di dominio con annotazioni di persistenza | 🔁 Separare entity di dominio e modelli di persistenza |
| Controllo test-env nel codice di produzione | ❌ Eliminare: font inclusi come asset |
| Test vuoti e assenza di CI | ❌ Eliminare: CI obbligatoria fin dal primo commit |

Il documento operativo è [alnetto_best_practices.md](file:///C:/Users/Tommaso/.gemini/antigravity-ide/brain/700dc470-98d2-4b5a-a8da-b9788e6f2988/alnetto_best_practices.md).
