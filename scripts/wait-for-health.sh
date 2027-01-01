#!/usr/bin/env bash
set -uo pipefail

service_url="$1"
timeout="$2"

wait_for_health() {
    local start_time=$(date +%s)
    while true; do
        if curl -sf "$service_url/actuator/health" > /dev/null; then
            echo "Service is healthy"
            return 0
        fi
        local current_time=$(date +%s)
        if (( current_time - start_time >= timeout )); then
            echo "Timed out waiting for service to become healthy"
            return 1
        fi
        sleep 1
    done
}

wait_for_health "$service_url" "$timeout"