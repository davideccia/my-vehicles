# 05 - Platform / Build

Scope: Android platform config, packaging, release flow.
Source analysed: `~/Downloads/my-vehicles-an` (Kotlin, read-only). Other docs cover DB schema (drift), domain/report logic, backup/settings/i18n and UI screens; this doc references them where needed.

---

> **Behaviour spec, not an implementation template.** What the user can see and do, and data compatibility (DB layout, backup JSON), must match. Kotlin structure, naming, page sizes and other internals are reference only: the Flutter code follows Flutter/Dart best practices (see `00-roadmap.md`).

## 1. Platform / build

### 1.1 applicationId, namespace, upgrade path

> **Superseded by roadmap decision D1(b): fresh install.** The Flutter app does not open the Room file; users move data with backup → restore through the backup agent. The in-place-upgrade analysis below is kept for reference only; Steps 5.7–5.8 are dropped and the applicationId choice is made in Step 5.1.

Facts (Kotlin app):
- `namespace = "com.davideccia.myvehicles"` but **`applicationId = "com.davideccia.myvehicles_an"`** (they differ). Debug: `applicationIdSuffix ".debug"`, `versionNameSuffix "-debug"`.
- `versionCode = 1136`, `versionName = "3.0.0"`, minSdk 35, targetSdk 36, compileSdk 37.2.
- Release signed via `keystore.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`).
- DB `myvehicles.db` in `databases/` (Room v6, WAL); settings in Preferences DataStore `files/datastore/*.preferences_pb` (protobuf, doc 03).

Recommendation: **keep `applicationId = "com.davideccia.myvehicles_an"` and the same signing key**; set the Flutter `namespace` to `com.davideccia.myvehicles_an` (namespace only affects the code/R package, not install identity).
- Same applicationId + same signature + higher `versionCode` = in-place update: `databases/`, `files/` and DataStore survive.
- Prerequisites: (1) same keystore, else `INSTALL_FAILED_UPDATE_INCOMPATIBLE` (uninstall = data loss); (2) `versionCode > 1136` (pubspec `version: 3.1.0+1137` or higher; do not use `--split-per-abi`, Flutter adds 1000/2000/4000 offsets to the code; ship universal APK/AAB); (3) minSdk 35, targetSdk >= old.
- **Room DB migration is "free"** if drift opens the same file with `schemaVersion = 6` and identical tables/columns: `PRAGMA user_version` is 6 so no `onUpgrade` runs; Room's `room_master_table` is ignored. Requirements for doc 01: exact table/column/index names from `DB.md`, `LocalDate` as epoch-day INTEGER, enums as the same strings, no new NOT NULL columns without defaults, no `PRAGMA foreign_keys=ON` (existing rows may violate FKs the old app never had).
- Future changes (v7+) use drift `MigrationStrategy` with `stepByStep` from 6. Room migrations 1->5 are not needed if the first Flutter launch always starts from v6: require users to update to the last Kotlin release first (release notes) and guard: refuse to open a DB with `user_version < 6` with a clear error screen, without touching the file.
- Risks: (R1) no rollback once `user_version > 6` (old APK cannot open it; Android won't downgrade); copy `myvehicles.db(+ -wal)` before the first v7 migration. (R2) DataStore settings are protobuf and unreadable from Dart: doc 03 decides between a one-shot Kotlin migrator via MethodChannel or reset to defaults (locale, theme, backup URL/key). (R3) Keep the `.debug` suffix so debug and release installs coexist. (R4) Losing `keystore.properties`/keystore loses the upgrade path forever: back it up. (R5) Google Auto Backup restore on a new phone keeps working (same package, same DB path).
- A clean break (new applicationId) is not recommended: users would have to rely on the remote backup to move their data.

Manual upgrade test: install the last Kotlin release, seed data, `adb install -r` the Flutter release APK signed with the same key, verify rows (Step 5.7).

### 1.2 SDK, permissions, manifest

- `minSdk = 35` explicit (not `flutter.minSdkVersion`), `targetSdk = 36`, `compileSdk` >= 36 (pin to the Kotlin app's 37 if installed; plugins may force a higher value).
- Permissions: only `INTERNET`. Flutter's template declares it only in debug/profile manifests, so **add it to `src/main/AndroidManifest.xml`** (release needs it for the backup agent). No storage/camera/media permissions.
- Network: copy `network_security_config.xml` (`<base-config cleartextTrafficPermitted="true"/>`, needed for self-hosted HTTP agents) and reference it; record it as a conscious security trade-off.
- Copy `allowBackup="true"`, `dataExtractionRules`, `fullBackupContent` (both xml files are untouched sample templates = everything included), `localeConfig="@xml/locales_config"` (it, en). App label `My Vehicles`.
- `windowSoftInputMode=adjustResize` is already the Flutter template default. No orientation lock.

### 1.3 Edge-to-edge

targetSdk 35+ enforces edge-to-edge; the Kotlin app calls `enableEdgeToEdge()`. Flutter: `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` plus transparent bars (`SystemUiOverlayStyle(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent, systemNavigationBarContrastEnforced: false)`); icon brightness follows the **app** theme mode (forced light/dark), not the system theme (the Kotlin `Theme.kt` has a comment on this). Screens use `SafeArea`/Scaffold insets (doc 04). Widget test asserts the overlay style per theme mode.

### 1.4 Splash and launcher icons

Current Kotlin:
- Splash: `Theme.MyVehicles.SplashScreen` (androidx core-splashscreen): background `@color/splash_icon_bg`, animated icon `@drawable/ic_launcher_foreground`, icon background same colour, post theme `Theme.MyVehicles`. `splash_icon_bg` = `ic_launcher_background` = **`#1E2A30`**, same in light/dark.
- Launcher: adaptive icon (`mipmap-anydpi-v26/ic_launcher.xml` + `ic_launcher_round.xml`): background colour `#1E2A30`, foreground vector `ic_launcher_foreground`, monochrome vector `ic_launcher_monochrome` (themed icon). Source art: `assets/logo.svg`, `assets/logo_adaptive_foreground.svg`. `ic_stat_name`/`ic_action_name` exist but are unreferenced; skip.

Recommendation (minSdk 35 = only the Android 12+ system splash exists). Visual parity is not required: if Step 4.0 of the roadmap redesigns the logo or brand colour, use the new assets instead of the copies below.
- **Icons**: copy verbatim into `android/app/src/main/res/`: `drawable/ic_launcher_foreground.xml`, `drawable/ic_launcher_monochrome.xml`, `mipmap-anydpi-v26/ic_launcher.xml`, `ic_launcher_round.xml`; delete the template's PNG `mipmap-*/ic_launcher.png` (the kit's `values/ic_launcher_background.xml` colour is not copied: the adaptive icon uses `@drawable/ic_launcher_background` and nothing references the colour). Exact parity, no dependency. `flutter_launcher_icons` cannot make monochrome vectors, so use it only for the other platforms (§1.7).
- **Splash**: set `windowSplashScreenBackground=#1E2A30`, `windowSplashScreenAnimatedIcon=@drawable/ic_launcher_foreground`, `windowSplashScreenIconBackgroundColor=#1E2A30` in `LaunchTheme` (base `values/styles.xml` and `values-night/styles.xml`: with minSdk 35 a `-v31` qualifier is dead weight; keep `NormalTheme` post-splash). Alternative `flutter_native_splash` (`android_12:` section) works but adds generated files; manual is recommended. Show an in-app loading state instead of delaying the first frame for DB open.
- Check `values-night/themes.xml` has nothing splash-related when copying.

### 1.5 Gradle config and signing

`android/app/build.gradle.kts`:
- `applicationId` and `namespace` = `"com.davideccia.myvehicles"` (D1(b)), `minSdk = 35`, `targetSdk = 36`, `versionCode = flutter.versionCode`, `versionName = flutter.versionName` (from pubspec `version: x.y.z+code`).
- Read `android/keystore.properties` via `rootProject.file("keystore.properties")` (rootProject = `android/`), same four keys; create `release` signing config only if all present. **Remove the template's debug-signing fallback**: release must fail loudly without the keystore (or fall back only with an explicit `-PallowDebugSigning`). Add `keystore.properties`, `*.jks`, `*.keystore` to `.gitignore`.
- `debug { applicationIdSuffix = ".debug"; versionNameSuffix = "-debug" }`.
- Java/Kotlin 17 (Flutter requirement; old app used 11).
- `BuildConfig.VERSION_NAME` equivalent in Dart: `package_info_plus` (used by the backup flow, doc 03).
- Keep Flutter's default R8; add `proguard-rules.pro` only if the release smoke test shows missing classes.

### 1.6 Makefile equivalent

Same targets and interactive flow, Flutter commands. `SHELL := /bin/bash`, `.DEFAULT_GOAL := help`, GNU Make 3.81 compatible (macOS), release logic in a `define` run by one `bash -c`, BSD `sed -i ''`.

| target | command |
|---|---|
| `help` | grep `## ` annotations |
| `get` | `flutter pub get` |
| `gen` | `dart run build_runner build` (the `--delete-conflicting-outputs` flag is gone) |
| `analyze` | `flutter analyze` |
| `test` | `flutter test` |
| `integration-test` | `flutter test integration_test` (device); skipped with a message while there is no `integration_test/` |
| `debug` | `flutter build apk --debug` |
| `release-apk` | `flutter build apk --release` (universal, no `--split-per-abi`) |
| `bundle` | `flutter build appbundle --release` |
| `install` | `flutter install --debug` |
| `clean` | `flutter clean` |
| `deps-updates` | `flutter pub outdated` |
| `build-install` | `test debug integration-test install` |
| `quick-install` | `debug install` |
| `release` | interactive, below |

`release` (port of `RELEASE_SCRIPT`, Italian messages as original):
1. Warn on dirty `git status --porcelain`, ask to continue.
2. Check `android/keystore.properties`; if missing prompt for the keystore path (absolute, leading `~` expanded: Gradle resolves a relative `storeFile` from `android/`; offer `keytool -genkey -v ... -keyalg RSA -keysize 2048 -validity 10000`), passwords, alias; write the file with `\` escaped as `\\` (java `Properties`) and mode 600.
3. Read `version: name+code` from `pubspec.yaml`; bump patch/minor/major/manual/build number only; `NEW_CODE = code + 1` always (numbering starts at `1.0.0+1`: new applicationId per **D1**, so no need to exceed the Kotlin versionCode); `sed -i '' -E "s/^version:.*/version: ${NEW_NAME}+${NEW_CODE}/" pubspec.yaml`. If anything fails before the build has succeeded (analyze, tests, build, a declined prompt), an `EXIT` trap restores the original `pubspec.yaml`, so the next run doesn't skip a version.
4. Unless `SKIP_TESTS=1`: `flutter analyze`, `flutter test`, and `flutter test integration_test` if `integration_test/` exists and `adb devices` lists a device (else ask).
5. `flutter build apk --release` (plus `flutter build appbundle --release` when `AAB=1`).
6. Rename `build/app/outputs/flutter-apk/app-release.apk` to `my-vehicles_<x-y-z>.apk`.
7. Unless `NO_TAG=1`: commit only `pubspec.yaml` (`git commit -- pubspec.yaml`, `chore(release): bump version to X`; skipped when it doesn't differ from `HEAD`, a failed commit is an error and no tag is made), annotated tag `vX`, remind `git push origin vX`.
8. Summary box, then a hint to check the signature with `apksigner verify --print-certs <apk>` (any keystore works: new applicationId per **D1**).

### 1.7 Platform scope

**Target: every Flutter platform, mobile first. Android ships first**; iOS next, then macOS, web, Windows, Linux. Keep all platform folders. Everything in this doc up to here is the Android release; the other platforms follow in steps 5.10–5.12.

Rules that keep the shared code portable from day one:
- Shared Dart code avoids `dart:io` (web has none); platform-specific bits sit behind a small interface chosen with `defaultTargetPlatform` / `kIsWeb`.
- Packages are picked for full platform coverage: `drift` + `drift_flutter` (web via `sqlite3.wasm` + `drift_worker.js`), `http`, `shared_preferences`, `path_provider` (not on web), `package_info_plus` (`dynamic_color` was dropped by **D7**: brand palette always).
- Android-only features stay optional: the system per-app locale. (The in-place upgrade from the Kotlin app (1.1) and the DB path under `databases/` (Step 5.3) were dropped by D1(b).) The in-app language switch through `MaterialApp.locale` works everywhere.
- Backup over plain HTTP needs per-platform config: Android network security config (1.2); iOS ATS exception + local-network usage description; macOS `com.apple.security.network.client` entitlement; web needs the backup server to send CORS headers, and an HTTPS-hosted page can only reach an HTTPS server (mixed content).
- Launcher icons on iOS, macOS and Windows: `flutter_launcher_icons`, configured in `flutter_launcher_icons.yaml` (`android: false`, web skipped), keeping the hand-copied Android resources from 1.4. It can't be a dev_dependency (its `cli_util ^0.4` pin conflicts with `flutter_svg` 2.6), so run it as a global tool: `dart pub global activate flutter_launcher_icons && dart pub global run flutter_launcher_icons -f flutter_launcher_icons.yaml`. After each run, put the two `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` lines in `ios/Runner.xcodeproj/project.pbxproj` back to `YES` (the tool rewrites them to `AppIcon` by mistake). Linux has no launcher icon in the bundle: a `.desktop` file + icon belong to packaging (Flatpak/Snap), out of v1.

---

## 2. Flutter packages

| need | package | reason |
|---|---|---|
| App directories | `path_provider` | `getApplicationSupportDirectory()` for the desktop database location (`databaseInSupportDirectory` in `app_database.dart`); mobile uses drift's default location, web doesn't use it |
| Paths | `path` | join, never concatenate with `/` |
| Version info | `package_info_plus` | replaces `BuildConfig.VERSION_NAME` |
| Tests | `flutter_test`, `integration_test`, `drift` in-memory executor, `mocktail` | path/upgrade tests |
| Icons/splash | none (manual Android resources, see 1.4) | exact parity |


---

## 3. Implementation steps (build order)

Depends on other docs: DB/drift (01) before 5.3 and 5.7.

### A. Platform foundation
- [x] **Step 5.1 - Android identity and build config.** Edit `android/app/build.gradle.kts`: `applicationId com.davideccia.myvehicles`, namespace, `minSdk 35`, `targetSdk 36`, debug suffix `.debug`/`-debug`, Java/Kotlin 17; move `MainActivity.kt` to the new package; add `INTERNET`, copy `network_security_config.xml`, `locales_config.xml`, backup xmls, `allowBackup`, `localeConfig`, label `My Vehicles`. Verify: `flutter build apk --debug` succeeds; `apkanalyzer manifest print` shows package `com.davideccia.myvehicles.debug`, minSdk 35, only INTERNET (plus `<package>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, the signature-level permission androidx core declares and uses for its own non-exported receivers; expected).
- [x] **Step 5.2 - Signing from `keystore.properties`.** Implement 1.5 signing block, remove debug-sign fallback, update `.gitignore`. Verify with a throwaway keystore: `flutter build apk --release` signs (`apksigner verify --print-certs`); without the file the build fails with a clear message.
- [ ] ~~**Step 5.3 - DB path contract.**~~ *Dropped by D1(b): drift's default location (`driftDatabase(name: 'myvehicles')`), set in doc 01 Step 1.5.* Dart `AppPaths.databaseFile`: on Android `<support dir>/../databases/myvehicles.db` (creates the dir; the Kotlin app's file), on other native platforms drift_flutter's default location, on web drift's wasm storage. Consumed by doc 01. Test: path ends with `/databases/myvehicles.db` and sits in the same data dir as `getApplicationSupportDirectory()` (unit test with a fake path provider + one on-device check).
- [x] **Step 5.4 - Icons, splash, edge-to-edge.** Copy icon resources, delete template PNG mipmaps, set splash attributes (`#1E2A30`), add edge-to-edge system UI setup + per-theme icon brightness. Verify on an Android 15+ emulator: adaptive and themed icon, system splash on dark ink, transparent bars in light and dark; widget test for overlay style per theme mode. Done: brand kit icons copied unchanged from `brand/kit/android/res` (adaptive + round + monochrome), template PNG mipmaps deleted; splash per `07` §8 instead of `#1E2A30` everywhere: `values`/`values-night` `LaunchTheme` (first in `-v31` folders, folded into the base ones after the phase-6 review since minSdk is 35; `drawable-v21/launch_background.xml` dropped too) with `drawable/splash_symbol.xml` (M-tornante, 240dp canvas, inside the 160dp circle, `@color/splash_symbol`) on `@color/splash_background` (Cream/Ink light, Ink/Cream dark, `values[-night]/colors.xml`); `NormalTheme` window = app surface (`#F1EEE8` / `#0F1A1F`); legacy `launch_background` = splash colour. Edge-to-edge was already in place (`main.dart`, `AppTheme.systemOverlayStyle`); widget test in `test/main_test.dart` (light/dark forced against the opposite system brightness, system). Predictive back (`04` Step 4.19) stays with the manifest owner. Device check done in the Step 5.9 smoke test (release build, Android 17 phone): adaptive launcher icon, system splash (Cream symbol on Ink in dark, Ink on Cream in light), transparent status and navigation bars with dark icons in light and light icons in dark.
- [x] **Step 5.5 - Version and Makefile basics.** `pubspec.yaml` stays at `version: 1.0.0+1` (new applicationId per **D1**). Create `Makefile` (1.6) with `help/get/gen/analyze/test/integration-test/debug/release-apk/bundle/install/clean/deps-updates/build-install/quick-install`. Verify: `make help` lists targets (GNU Make 3.81); `make -n <target>` shows the right command; `make quick-install` installs on a device (checked in the Step 5.9 smoke test).
- [x] **Step 5.6 - `make release`.** Port the interactive script. Verify on a repo copy with `flutter` stubbed: patch bump rewrites only the `version:` line (`1.0.0+1` → `1.0.1+2`), commit + tag `v1.0.1` created, APK renamed `my-vehicles_1-0-1.apk`, `NO_TAG=1`/`SKIP_TESTS=1`/`AAB=1` honoured, keystore prompt writes `android/keystore.properties`. Phase-6 review fixes, verified the same way: a failing `flutter test` stub leaves `pubspec.yaml` at its old version; a `pre-commit` hook exiting 1 makes the release fail with no tag; only `pubspec.yaml` is committed even with other files staged; `~/ks.jks` is expanded, `rel/ks.jks` rejected; backslashes in passwords are doubled and the file is mode 600.

### B. Upgrade and release hardening
- [ ] ~~**Step 5.7 - In-place upgrade test.**~~ *Dropped by D1(b).* Install the last Kotlin release (same keystore), create vehicles/services, `adb install -r` the Flutter release APK. Verify: DB opens with `user_version 6` and no `onUpgrade`, all rows visible, settings behaviour per doc 03. Document `INSTALL_FAILED_UPDATE_INCOMPATIBLE` troubleshooting.
- [ ] ~~**Step 5.8 - Legacy DB guard and pre-migration backup.**~~ *Dropped by D1(b).* On startup, if `user_version < 6` show a blocking "update the previous version first" error without touching the file; before any drift migration to v7+, copy `myvehicles.db` (+ `-wal`) to `databases/myvehicles.pre-vN.bak`. Tests: a v5 fixture is refused; migration creates the backup.
- [x] **Step 5.9 - Release smoke test.** `make release SKIP_TESTS=1 NO_TAG=1`, install the release APK. Check: backup agent reachable over HTTP (cleartext config), icon/splash, `apksigner verify --print-certs` shows the release key, package `com.davideccia.myvehicles` installs side by side with the Kotlin app. Done on a physical phone (Android 17) with a **throwaway keystore** (the real release key is not on this Mac): `make release SKIP_TESTS=1 NO_TAG=1` built and signed `my-vehicles_1-0-0.apk` (v2 scheme, `apksigner` shows the throwaway cert); answering "5) nessun bump" still raises the version code, so `pubspec.yaml` was reverted to `1.0.0+1`. The APK installed next to the Kotlin app (`com.davideccia.myvehicles_an`) and the debug build (`.debug`); icon, splash and edge-to-edge bars checked in light and dark (closes the Step 5.4 device check). Against a fake backup agent on the Mac's LAN IP over plain HTTP: ping and stats OK, backup of the demo data (5 tables, 23 rows) and restore OK, reports render; no R8 issue, so no `proguard-rules.pro`. The test install was then removed. **Still open for the first real release:** `apksigner verify --print-certs` with the real release key, and `make quick-install` (Step 5.5), not run here to leave the installed debug build untouched.

### C. Other platforms (after the Android release)
- [ ] **Step 5.10 - iOS.** Bundle id, signing, ATS exception + local-network description for the backup agent, icons/splash, dynamic-color fallback check. Verify on a simulator and a device: CRUD, backup/restore against a LAN server.
  Setup done, build/device verification pending (needs Xcode / Windows / Linux): bundle id `com.davideccia.myvehicles` (tests `.RunnerTests`) in all configs of `ios/Runner.xcodeproj/project.pbxproj`, signing team left empty (pick it in Xcode). `ios/Runner/Info.plist`: `CFBundleDisplayName`/`CFBundleName` "My Vehicles", `CFBundleLocalizations` `it`, `en`; `NSAppTransportSecurity` with `NSAllowsArbitraryLoads` only, because the backup agent is self-hosted at a user-typed URL, often plain HTTP on the LAN, so no per-domain exception can be listed (App Store review may ask for this justification); `NSAllowsLocalNetworking` is deliberately absent, since on iOS 10+/macOS 10.12+ its presence makes the system ignore `NSAllowsArbitraryLoads`. Today `http.Client()` uses `dart:io` sockets, which ATS doesn't govern, so the key only matters if the client moves to `URLSession` (e.g. `cupertino_http`); `NSLocalNetworkUsageDescription` in Italian only (an English `InfoPlist.strings` needs a variant group added in Xcode: do it there if wanted). Version comes from pubspec through `FLUTTER_BUILD_NAME`/`FLUTTER_BUILD_NUMBER`. Icons generated (full-bleed `brand/kit/icon/app-icon-square-1024.png`, no alpha). Splash is still the template `LaunchScreen.storyboard` (white): set it to the brand colours in Xcode or with `flutter_native_splash` at device time. To check with Xcode: `flutter build ios --simulator`, the local-network prompt on first backup, plain-HTTP backup/restore to a LAN agent, icon on the home screen, dynamic-color fallback (`ColorScheme.fromSeed`).
- [ ] **Step 5.11 - Desktop (macOS, Windows, Linux).** Network entitlement on macOS, window sizing (NavigationRail layout), DB location. Verify `flutter run -d <platform>` and a backup/restore round trip on each.
  Setup done, build/device verification pending (needs Xcode / Windows / Linux):
  - macOS: `macos/Runner/Configs/AppInfo.xcconfig` bundle id `com.davideccia.myvehicles`, copyright; `PRODUCT_NAME` stays `my_vehicles` (it names the `.app` and the binary, which the shared scheme and the tests' `TEST_HOST` reference), while `Info.plist` sets `CFBundleName`/`CFBundleDisplayName` "My Vehicles" (menu bar, About; Flutter swaps the xib's `APP_NAME` placeholders for it), `CFBundleLocalizations`, and the same ATS exception as iOS. `com.apple.security.network.client` added to `DebugProfile.entitlements` and `Release.entitlements` (the sandbox blocks outgoing connections without it). Icons generated from the rounded 1024 art.
  - Windows: `windows/runner/Runner.rc` CompanyName/FileDescription/ProductName "My Vehicles" (InternalName/OriginalFilename stay `my_vehicles`/`my_vehicles.exe`, matching `BINARY_NAME`); window title "My Vehicles", initial size 1280x800 (`main.cpp`). Icon `windows/runner/resources/app_icon.ico` generated (one 256 px PNG entry).
  - Linux: `APPLICATION_ID` `com.davideccia.myvehicles` (`BINARY_NAME` stays `my_vehicles`), window title "My Vehicles", default size 1280x800 (`my_application.cc`).
  - Minimum window size: not set, since it needs per-runner native code or a plugin (`window_manager`); the adaptive layout already handles compact widths.
  - DB location (decided 2026-12-29): on macOS, Windows and Linux the file `myvehicles.sqlite` lives in `getApplicationSupportDirectory()` (`DriftNativeOptions.databaseDirectory`, chosen by `databaseInSupportDirectory` in `app_database.dart`), not in `getApplicationDocumentsDirectory()`, which on Windows/Linux is the user's visible Documents folder. Mobile keeps drift's default. Check where the file is created on each desktop platform.
  - To check: `flutter run -d macos|windows|linux`, window title/size, app name in the menu bar/taskbar, icon, plain-HTTP backup/restore to a LAN agent (macOS: no `Operation not permitted` socket error), where the DB file is created.
- [x] **Step 5.12 - Web.** drift wasm setup (`sqlite3.wasm`, `drift_worker.js` in `web/`), CORS on the backup server, HTTPS caveat documented. Verify data persists across reloads and backup works from `flutter run -d chrome`.
  - **Verified in a real browser** (Google Chrome 157.0.8103.39, driven headless by Playwright; builds served from `localhost` by a static server with `.wasm` as `application/wasm`). `flutter build web --wasm` (skwasm, `main.dart.mjs`) and `flutter build web` (dart2js) both start with no console errors. **Storage:** drift logs `WasmStorageImplementation.sharedIndexedDb` on a plain server (missing `sharedArrayBuffers`, `dedicatedWorkersInSharedWorkers`), and `opfsLocks` when the page is cross-origin isolated (`Cross-Origin-Opener-Policy: same-origin` + `Cross-Origin-Embedder-Policy: require-corp`, which also lets skwasm run multi-threaded; without them Flutter only warns and runs single-threaded). **Persistence:** a vehicle added through the form, and vehicles restored from the server, survive a page reload in all three setups (wasm/IndexedDB, wasm/OPFS, JS/IndexedDB) and a full browser restart on the same profile; the backup URL and key survive too. **Backup:** against a fake agent with CORS (`*`, preflight on every route) the app tests the connection (ping OK + remote stats), backs up the five tables (preflight + POST each, 201) and restores (two rows imported after a server-side change, then visible in the list and after reload). **Without CORS headers** the browser blocks the preflight; the app does not crash: Test connection shows "Error: Failed to fetch" and the backup dialog ends with the ping step failed with the same text (the browser's `ClientException` message, see the CORS bullet).
  - **drift wasm:** `AppDatabase` passes `DriftWebOptions(sqlite3Wasm: Uri.parse('sqlite3.wasm'), driftWorker: Uri.parse('drift_worker.js'))` to `driftDatabase` (drift_flutter 0.3.1 opens it with `WasmDatabase.open`, which picks OPFS or IndexedDB by browser support and logs the fallback). The two files in `web/` are release assets, unchanged: `sqlite3.wasm` from [sqlite3.dart `sqlite3-3.9.4`](https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.9.4) (SQLite 3.55.0) and `drift_worker.js` from [drift `drift-2.36.0`](https://github.com/simolus3/drift/releases/tag/drift-2.36.0). **They must match the locked `sqlite3` and `drift` versions in `pubspec.lock`: when either package is upgraded, download the assets of the new release into `web/`.** The server must serve `.wasm` as `application/wasm`. No other code path needs a web variant: `lib/` has no `dart:io` or `Platform.*` use and calls `path_provider` only on desktop (`databaseInSupportDirectory`), `http.Client()` is the browser client on web, `shared_preferences` and `package_info_plus` support web.
  - **Web identity:** `web/manifest.json` (name/short name "My Vehicles", Italian description, `theme_color`/`background_color` `#1E2A30` as in `brand/kit/web/site.webmanifest`), `web/index.html` (`lang="it"`, title, the brand kit head snippet with relative paths so `--base-href` works, page background Cream/deep Ink per `prefers-color-scheme` until Flutter paints). Icons copied unchanged from `brand/kit/web`: `web/favicon.ico`, `web/favicon.svg`, `web/icons/{icon-192,icon-512,maskable-512,apple-touch-icon}.png`; the template Flutter icons were removed.
  - **CORS (backup server):** the web app calls the backup server cross-origin, so the browser blocks every call unless the server answers CORS. It must handle the preflight `OPTIONS` on every route (`/ping`, `/dashboard/stats`, `/backup/<table>`) and send `Access-Control-Allow-Origin: <the app's origin>` (or `*`; the app sends no cookies), `Access-Control-Allow-Methods: GET, POST, OPTIONS`, `Access-Control-Allow-Headers: x-api-key, content-type`, on the preflight and on the real responses, including the 4xx/409 ones (else the app can't read the error body). A CORS rejection reaches the app as an `http.ClientException` mapped to `BackupUnreachable`, shown with the browser's own message (Chrome: "Failed to fetch"; the localized "server unreachable" only appears when the exception has no message).
  - **HTTPS / mixed content:** a page served over HTTPS (any real hosting) can only call an `https://` backup server; browsers block `http://` requests from it with no prompt, and there is no per-site exception like Android's network security config. Plain-HTTP LAN servers therefore work only when the app itself is served over HTTP (e.g. `flutter run -d chrome` on `localhost`, or a self-hosted HTTP build); otherwise put the server behind TLS (e.g. a reverse proxy with a certificate).

Suggested skills: see `00-roadmap.md`.
