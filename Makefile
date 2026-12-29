# NB: macOS ships GNU Make 3.81 — no .ONESHELL, no .SHELLFLAGS.
# Multi-line logic therefore lives in a `define` block run as one `bash -c`.
SHELL := /bin/bash
.DEFAULT_GOAL := help

# keytool/apksigner need a JDK: fall back to Android Studio's bundled JBR when none is set.
ANDROID_STUDIO_JBR := /Applications/Android Studio.app/Contents/jbr/Contents/Home
ifeq ($(JAVA_HOME),)
ifeq ($(shell test -x "$(ANDROID_STUDIO_JBR)/bin/java" && echo yes),yes)
export JAVA_HOME := $(ANDROID_STUDIO_JBR)
export PATH := $(JAVA_HOME)/bin:$(PATH)
endif
endif

.PHONY: help get gen analyze test integration-test debug release-apk bundle install clean deps-updates build-install quick-install release

help: ## Show this help
	@grep -hE '^[a-z-]+:.*?## ' $(MAKEFILE_LIST) | awk -F':.*?## ' '{printf "  \033[0;36m%-16s\033[0m %s\n", $$1, $$2}'

get: ## Fetch packages (flutter pub get)
	flutter pub get

gen: ## Run code generation (drift, build_runner)
	dart run build_runner build

analyze: ## Run static analysis
	flutter analyze

test: ## Run unit and widget tests
	flutter test

integration-test: ## Run integration tests (requires device)
	@if [[ -d integration_test ]]; then \
		flutter test integration_test; \
	else \
		echo "==> Nessuna cartella integration_test, test di integrazione saltati."; \
	fi

debug: ## Build debug APK
	flutter build apk --debug

release-apk: ## Build release APK (universal, no --split-per-abi)
	flutter build apk --release

bundle: ## Build release App Bundle (AAB)
	flutter build appbundle --release

install: ## Install debug APK on connected device
	flutter install --debug

clean: ## Clean build outputs
	flutter clean

deps-updates: ## Check for dependency updates
	flutter pub outdated

build-install: test debug integration-test install ## Test, build and install on device
	@echo "==> Done."

quick-install: debug install ## Build and install, skipping tests
	@echo "==> Done."

release: ## Interactive release: bump version, test, release commit (CI tags + builds the APK) [SKIP_TESTS=1] [APK=1] [AAB=1]
	@bash -c "$$RELEASE_SCRIPT"

define RELEASE_SCRIPT
set -euo pipefail

PUBSPEC="pubspec.yaml"
KEYSTORE_PROPS="android/keystore.properties"
APK_DIR="build/app/outputs/flutter-apk"
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'

info()    { echo -e "$${CYAN}==>$${NC} $$*"; }
success() { echo -e "$${GREEN}✓$${NC} $$*"; }
warn()    { echo -e "$${YELLOW}⚠$${NC} $$*"; }
error()   { echo -e "$${RED}✗ ERRORE:$${NC} $$*" >&2; exit 1; }
get_version()      { grep -E '^version:' "$$PUBSPEC" | head -1 | sed -E 's/^version:[[:space:]]*//; s/[[:space:]]*$$//'; }
get_version_name() { local v; v=$$(get_version); echo "$${v%%+*}"; }
get_version_code() { local v; v=$$(get_version); [[ "$$v" == *+* ]] && echo "$${v##*+}" || echo 0; }

echo ""
echo -e "$${CYAN}┌────────────────────────────────┐$${NC}"
echo -e "$${CYAN}│     MyVehicles Release Tool    │$${NC}"
echo -e "$${CYAN}└────────────────────────────────┘$${NC}"
echo ""

[[ -f "$$PUBSPEC" ]] || error "$$PUBSPEC non trovato: esegui make dalla root del progetto."
[[ -n "$$(get_version)" ]] || error "Riga version: non trovata in $$PUBSPEC."

# 1. Git status
if [[ -n "$$(git status --porcelain)" ]]; then
    warn "Ci sono modifiche non committate:"
    git status --short
    echo ""
    read -rp "Continuare comunque? [s/N]: " FORCE
    [[ "$$FORCE" =~ ^[sS]$$ ]] || exit 0
fi

# 2. Keystore (solo per la build locale: in CI firma GitHub Actions)
if [[ -z "$${APK:-}$${AAB:-}" ]]; then
    info "Build locale non richiesta (APK=1 / AAB=1): keystore non necessario."
elif [[ -f "$$KEYSTORE_PROPS" ]]; then
    success "$$KEYSTORE_PROPS trovato."
else
    warn "$$KEYSTORE_PROPS non trovato. Configurazione richiesta."
    echo ""
    read -rp "Percorso assoluto del file keystore (es. /path/to/release.jks): " KS_FILE
    [[ -z "$$KS_FILE" ]] && error "Percorso keystore obbligatorio."
    # Gradle risolve storeFile da android/ (rootProject.file): serve un percorso assoluto.
    [[ "$$KS_FILE" == "~" || "$$KS_FILE" == "~/"* ]] && KS_FILE="$$HOME$${KS_FILE:1}"
    [[ "$$KS_FILE" == /* ]] || error "Il percorso del keystore deve essere assoluto (o iniziare con ~/): $$KS_FILE"
    if [[ ! -f "$$KS_FILE" ]]; then
        echo ""
        warn "File keystore non trovato. Vuoi crearne uno nuovo? [s/N]"
        read -rp "> " CREATE_KS
        if [[ "$$CREATE_KS" =~ ^[sS]$$ ]]; then
            read -rp "Key alias (es. mykey): " NEW_ALIAS
            keytool -genkey -v -keystore "$$KS_FILE" -alias "$$NEW_ALIAS" \
                -keyalg RSA -keysize 2048 -validity 10000 \
                || error "Impossibile creare il keystore."
            success "Keystore creato: $$KS_FILE"
        else
            error "Keystore non trovato: $$KS_FILE"
        fi
    fi
    read -rp "Store password: " -s KS_STORE_PASS; echo ""
    read -rp "Key alias: " KS_ALIAS
    read -rp "Key password: " -s KS_KEY_PASS; echo ""
    # java.util.Properties tratta \ come escape: raddoppialo nei valori.
    esc() { printf '%s' "$${1//\\/\\\\}"; }
    (umask 077; printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=%s\nkeyPassword=%s\n' \
        "$$(esc "$$KS_FILE")" "$$(esc "$$KS_STORE_PASS")" "$$(esc "$$KS_ALIAS")" "$$(esc "$$KS_KEY_PASS")" > "$$KEYSTORE_PROPS")
    chmod 600 "$$KEYSTORE_PROPS"
    success "$$KEYSTORE_PROPS creato."
fi

# 3. Bump versione
current_code=$$(get_version_code)
current_name=$$(get_version_name)
major=$$(echo "$$current_name" | cut -d. -f1)
minor=$$(echo "$$current_name" | cut -d. -f2)
patch=$$(echo "$$current_name" | cut -d. -f3)
echo ""
echo -e "Versione attuale: $${YELLOW}$${current_name} (code: $${current_code})$${NC}"
echo ""
echo "Seleziona il tipo di bump:"
echo "  1) patch  → $${major}.$${minor}.$$((patch + 1))"
echo "  2) minor  → $${major}.$$((minor + 1)).0"
echo "  3) major  → $$((major + 1)).0.0"
echo "  4) manuale"
echo "  5) solo build number (mantieni $${current_name}, code → $$((current_code + 1)))"
echo ""
read -rp "Scelta [1-5]: " BUMP_CHOICE
case "$$BUMP_CHOICE" in
    1) NEW_NAME="$${major}.$${minor}.$$((patch + 1))" ;;
    2) NEW_NAME="$${major}.$$((minor + 1)).0" ;;
    3) NEW_NAME="$$((major + 1)).0.0" ;;
    4) read -rp "Nuova versione name (es. 1.2.3): " NEW_NAME
       [[ -z "$$NEW_NAME" ]] && error "Versione name obbligatoria."
       [[ "$$NEW_NAME" =~ ^[0-9]+\.[0-9]+\.[0-9]+$$ ]] || error "Formato versione non valido: $$NEW_NAME (atteso X.Y.Z)." ;;
    5|"") NEW_NAME="$$current_name" ;;
    *) error "Scelta non valida." ;;
esac
NEW_CODE=$$((current_code + 1))
# Se un passo successivo fallisce prima della fine della build, ripristina il pubspec
# originale: altrimenti la prossima esecuzione salterebbe una versione.
PUBSPEC_BACKUP=$$(mktemp)
cp "$$PUBSPEC" "$$PUBSPEC_BACKUP"
restore_pubspec() {
    cp "$$PUBSPEC_BACKUP" "$$PUBSPEC"; rm -f "$$PUBSPEC_BACKUP"
    warn "Release interrotta: $$PUBSPEC ripristinato a $${current_name}+$${current_code}."
}
trap restore_pubspec EXIT
sed -i '' -E "s/^version:.*/version: $${NEW_NAME}+$${NEW_CODE}/" "$$PUBSPEC"
success "Versione aggiornata → $${NEW_NAME} (code: $${NEW_CODE})"

# 4. Test
if [[ -z "$${SKIP_TESTS:-}" ]]; then
    info "Analisi statica..."
    flutter analyze || error "flutter analyze ha trovato problemi. Usa SKIP_TESTS=1 per saltare i controlli."
    success "Analisi statica superata."

    info "Esecuzione unit e widget test..."
    flutter test || error "Test falliti. Usa SKIP_TESTS=1 per saltarli."
    success "Test superati."

    if [[ ! -d integration_test ]]; then
        warn "Nessuna cartella integration_test, test di integrazione saltati."
    else
        devices=$$(adb devices 2>/dev/null | grep -c "device$$" || true)
        if [[ "$$devices" -eq 0 ]]; then
            warn "Nessun dispositivo connesso, test di integrazione saltati."
            warn "Collega il telefono via USB e riprova, oppure usa SKIP_TESTS=1."
            echo ""
            read -rp "Continuare senza test su dispositivo? [s/N]: " SKIP_DEVICE
            [[ "$$SKIP_DEVICE" =~ ^[sS]$$ ]] || exit 0
        else
            info "Dispositivo trovato. Esecuzione test di integrazione..."
            flutter test integration_test || error "Test di integrazione falliti. Usa SKIP_TESTS=1 per saltarli."
            success "Test di integrazione superati."
        fi
    fi
else
    warn "Test saltati (SKIP_TESTS=1)."
fi

# 5. Build APK firmato (universale, niente --split-per-abi)
if [[ -n "$${APK:-}" ]]; then
    info "Build Release APK..."
    flutter build apk --release
    success "APK generato."
fi
if [[ -n "$${AAB:-}" ]]; then
    info "Build Release App Bundle..."
    flutter build appbundle --release
    success "App Bundle generato."
fi
# Build riuscita: il bump resta.
trap - EXIT
rm -f "$$PUBSPEC_BACKUP"

# 6. Rinomina APK
version_name=$$(get_version_name)
apk_src="$$APK_DIR/app-release.apk"
apk_path="$$APK_DIR/my-vehicles_$$(echo "$$version_name" | tr '.' '-').apk"
aab_path="build/app/outputs/bundle/release/app-release.aab"
[[ -f "$$apk_src" ]] && mv "$$apk_src" "$$apk_path" || true

# 7. Commit di release: al push su main GitHub Actions crea tag e release
# "$${version_name}" e allega l'APK firmato (.github/workflows/release-on-commit.yml).
if git diff --quiet HEAD -- "$$PUBSPEC"; then
    warn "$$PUBSPEC già committato, nessun commit di release."
else
    git commit -m "chore(release): $${version_name} version" -- "$$PUBSPEC" \
        || error "Commit di $$PUBSPEC fallito."
    success "Commit di release creato: chore(release): $${version_name} version"
    echo ""
    warn "Per pubblicare la release: git push origin main"
fi

# 8. Riepilogo
echo ""
echo -e "$${GREEN}┌─── Release completata ─────────────────────────────┐$${NC}"
echo -e "$${GREEN}│$${NC} Versione: $${YELLOW}$${version_name} (code: $$(get_version_code))$${NC}"
[[ -f "$$apk_path" ]] && echo -e "$${GREEN}│$${NC} APK:      $${apk_path}" || true
[[ -n "$${AAB:-}" && -f "$$aab_path" ]] && echo -e "$${GREEN}│$${NC} AAB:      $${aab_path}" || true
echo -e "$${GREEN}└────────────────────────────────────────────────────┘$${NC}"
echo ""
[[ -f "$$apk_path" ]] && info "Verifica la firma: apksigner verify --print-certs $${apk_path}" || true
echo ""
endef
export RELEASE_SCRIPT
