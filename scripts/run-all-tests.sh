#!/usr/bin/env bash
set -uo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
services=(konto-service benachrichtigung-service)
failed_services=()

for service in "${services[@]}"; do
    service_path="$repo_root/$service"

    if [[ ! -d "$service_path" ]]; then
        echo ">>> Überspringe $service (Pfad nicht gefunden: $service_path)"
        failed_services+=("$service")
        continue
    fi
    
    echo
    echo ">>> Maven-Tests in $service ..."
    if (cd "$service_path" && ./mvnw -q test); then
        echo ">>> Tests in $service bestanden"
    else
        echo ">>> Tests in $service fehlgeschlagen"
        failed_services+=("$service")
    fi
done

echo
echo "==================== TEST SUMMARY ===================="
if (( ${#failed_services[@]} == 0 )); then
    echo "Alle Maven-Tests in allen Services bestanden."
    exit 0
fi
echo "Fehlgeschlagen: ${failed_services[*]}"
exit 1