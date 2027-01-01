# Wartet, bis der Health-Endpoint eines Service erreichbar ist.
# Exit-Code 0 = healthy, 1 = Timeout (in Sekunden) abgelaufen.
#
# Aufruf:
#   .\scripts\wait-for-health.ps1 http://localhost:8081 60

param(
    [Parameter(Mandatory)]
    [string]$ServiceUrl,
    [Parameter(Mandatory)]
    [int]$Timeout
)

function Wait-ForHealth {
    param([string]$ServiceUrl, [int]$Timeout)

    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    while ($true) {
        & curl.exe -sf -o NUL "$ServiceUrl/actuator/health"
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Service is healthy"
            return $true
        }
        if ($stopwatch.Elapsed.TotalSeconds -ge $Timeout) {
            Write-Host "Timed out waiting for service to become healthy"
            return $false
        }
        Start-Sleep -Seconds 1
    }
}

if (Wait-ForHealth -ServiceUrl $ServiceUrl -Timeout $Timeout) {
    exit 0
}
exit 1
