Param(
    [switch]$Rebuild
)

$ErrorActionPreference = "Stop"

function Ensure-Command {
    param(
        [string]$Name,
        [string]$InstallHint
    )

    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        Write-Host "[ERROR] Missing command: $Name"
        Write-Host "Install hint: $InstallHint"
        exit 1
    }
}

Ensure-Command -Name "docker" -InstallHint "Install Docker Desktop: https://www.docker.com/products/docker-desktop/"

if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "[INFO] Created .env from .env.example"
}

Write-Host "[INFO] Validating Docker daemon..."
docker info *> $null

if ($Rebuild) {
    Write-Host "[INFO] Starting stack with rebuild..."
    docker compose up -d --build
}
else {
    Write-Host "[INFO] Starting stack..."
    docker compose up -d
}

Write-Host "[INFO] Waiting for SonarQube (http://localhost:9000)..."
for ($i = 0; $i -lt 60; $i++) {
    try {
        $res = Invoke-WebRequest -Uri "http://localhost:9000/api/system/status" -TimeoutSec 3
        if ($res.StatusCode -eq 200 -and $res.Content -match '"status":"UP"') {
            Write-Host "[OK] SonarQube is UP"
            break
        }
    }
    catch {
    }
    Start-Sleep -Seconds 5
}

Write-Host "[INFO] Waiting for Jenkins (http://localhost:8080)..."
for ($i = 0; $i -lt 60; $i++) {
    try {
        $res = Invoke-WebRequest -Uri "http://localhost:8080/login" -TimeoutSec 3
        if ($res.StatusCode -eq 200) {
            Write-Host "[OK] Jenkins is ready"
            break
        }
    }
    catch {
    }
    Start-Sleep -Seconds 5
}

Write-Host ""
Write-Host "Setup complete."
Write-Host "- Jenkins   : http://localhost:8080"
Write-Host "- SonarQube : http://localhost:9000"
Write-Host "- API (after pipeline deploy): http://localhost:8081/api/students"
Write-Host ""
Write-Host "Default Sonar credentials: admin / admin"
Write-Host "Next: open README.md for pipeline configuration and webhook setup."
