#!/usr/bin/env bash
# Smoke-Test für die Authentifizierung der Backends
#
# Aufruf (Backends müssen laufen):
# bash scripts/auth-smoke-test.sh
# bash scripts/auth-smoke-test.sh pfad/zu/anderer.env
# KONTO_URL=http://localhost:9081 bash scripts/auth-smoke-test.sh

# Bewusst ohne "set -e": Ein fehlgeschlagener Check soll gezählt werden,
# nicht das ganze Skript abbrechen.
set -uo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
env_file="${1:-$script_dir/../.env.local}"
konto_url="${KONTO_URL:-http://localhost:8081}"
benachrichtigung_url="${BENACHRICHTIGUNG_URL:-http://localhost:8082}"

# --- Zugangsdaten aus der .env-Datei lesen ----------------------------------
if [[ ! -f "$env_file" ]]; then
	echo "Datei $env_file nicht gefunden." >&2
	exit 1
fi

# Liest den Wert einer Variable aus der .env-Datei.
# Absichtlich kein "source": Das würde jede Zeile der Datei als Bash-Code ausführen.
# tr -d '\r' entfernt Windows-Zeilenenden (CRLF), falls die Datei unter Windows entstand.
read_env() {
	grep -E "^$1=" "$env_file" | tail -n 1 | cut -d '=' -f 2- | tr -d '\r'
}
user="$(read_env DEMO_USER)"
user="${user:-demo}"
pass="$(read_env DEMO_PASSWORD)"
if [[ -z "$pass" ]]; then
	echo "DEMO_PASSWORD fehlt in $env_file." >&2
	exit 1
fi
auth="${user}:${pass}"

# --- Hilfsfunktionen ---------------------------------------------------------
green='\033[0;32m'
red='\033[0;31m'
cyan='\033[0;36m'
reset='\033[0m'
failed=0
pass_msg() { printf "${green}PASS${reset} %s\n" "$1"; }
fail_msg() { printf "${red}FAIL${reset} %s\n" "$1"; failed=$((failed + 1)); }
section() { printf "\n${cyan}== %s ==${reset}\n" "$1"; }

# check_status <Name> <erwarteter Code> <curl-Argumente...>
check_status() {
	local name="$1" expected="$2"
	shift 2 # die ersten beiden Argumente entfernen, Rest geht an curl
	local status
	status="$(curl -s -o /dev/null -w '%{http_code}' "$@")"
	if [[ "$status" == "$expected" ]]; then
		pass_msg "$name ($status)"
	else
		fail_msg "$name (erwartet $expected, erhalten $status)"
	fi
}

# Prüft, dass der Server keinen WWW-Authenticate-Header schickt (sonst Browser-Popup).
check_no_browser_popup() {
	local name="$1" url="$2"
	if curl -s -D - -o /dev/null "$url" | grep -qi '^www-authenticate'; then
		fail_msg "$name (Header WWW-Authenticate vorhanden -> Browser-Popup)"
	else
		pass_msg "$name (kein WWW-Authenticate)"
	fi
}

# --- konto-service -----------------------------------------------------------
section "konto-service"
check_status "Ohne Login gesperrt" 401 "$konto_url/api/konten"
check_status "Mit Login erlaubt" 200 -u "$auth" "$konto_url/api/konten"
check_status "Falsches Passwort" 401 -u "${user}:falsch" "$konto_url/api/konten"
check_status "Health ohne Login" 200 "$konto_url/actuator/health"
check_no_browser_popup "Kein Browser-Popup" "$konto_url/api/konten"

# --- benachrichtigung-service -----------------------------------------------
section "benachrichtigung-service"
endpoint="$benachrichtigung_url/api/benachrichtigungen"
check_status "Ohne Login gesperrt" 401 "$endpoint"
check_status "Mit Login erlaubt" 200 -u "$auth" "$endpoint"
check_status "Health ohne Login" 200 "$benachrichtigung_url/actuator/health"

# --- Login-Check (MeController) ----------------------------------------------
section "Login-Check"
check_status "/api/me mit Login" 200 -u "$auth" "$konto_url/api/me"
check_status "/api/me ohne Login" 401 "$konto_url/api/me"

# --- WebSocket-Ticket ----------------------------------------------------------
section "WebSocket-Ticket"
check_status "Ticket mit Login" 200 -u "$auth" "$benachrichtigung_url/api/ws-ticket"
check_status "Ticket ohne Login" 401 "$benachrichtigung_url/api/ws-ticket"

# --- Rate-Limit (muss der letzte Test sein: sperrt danach bis zu 1 Minute) ---
section "Rate-Limit"
got_429=false
for _ in $(seq 1 25); do
	code="$(curl -s -o /dev/null -w '%{http_code}' -u "${user}:falsch" "$konto_url/api/konten")"
	if [[ "$code" == "429" ]]; then
		got_429=true
		break
	fi
done
if [[ "$got_429" == true ]]; then
	pass_msg "Rate-Limit greift (429 erhalten)"
else
	fail_msg "Rate-Limit greift nicht"
fi

# --- Ergebnis ----------------------------------------------------------------
echo
if (( failed == 0 )); then
	printf "${green}Alle Checks bestanden.${reset}\n"
else
	printf "${red}%d Check(s) fehlgeschlagen.${reset}\n" "$failed"
fi
exit "$failed"
