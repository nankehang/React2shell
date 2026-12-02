# Load the two lab images off the stick and start them. No internet needed.
#   powershell -ExecutionPolicy Bypass -File load.ps1
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$img = 'images/webbook-lab-images.tar.gz'

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
  Write-Host "Docker is not installed, or not on PATH." -ForegroundColor Red
  Write-Host "Install Docker Desktop first - nothing on this stick can do that for you."
  exit 1
}

# Native exe, so check the exit code rather than trusting $ErrorActionPreference.
docker info *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host "Docker is installed but not running. Start Docker Desktop and try again." -ForegroundColor Red
  exit 1
}

if (-not (Test-Path $img)) {
  Write-Host "$img is missing. Copy the WHOLE folder off the stick, not just the scripts." -ForegroundColor Red
  exit 1
}

docker image inspect webbook-lab:vuln *> $null
$haveVuln = $LASTEXITCODE -eq 0
docker image inspect webbook-lab:patched *> $null
$havePatched = $LASTEXITCODE -eq 0

if ($haveVuln -and $havePatched) {
  Write-Host "images already loaded, skipping"
} else {
  Write-Host "loading images (~250MB, give it a minute)..."
  # docker load reads the gzip stream itself, so no temp file is needed.
  docker load -i $img
  if ($LASTEXITCODE -ne 0) { Write-Host "docker load failed" -ForegroundColor Red; exit 1 }
}

Write-Host ""
Write-Host "starting..."
docker compose up -d
if ($LASTEXITCODE -ne 0) { Write-Host "docker compose up failed" -ForegroundColor Red; exit 1 }

Write-Host ""
Write-Host "  http://localhost:8080   the shop"
Write-Host "  http://localhost:8081   the same shop, one version newer"
Write-Host ""
Write-Host "Read START-HERE.md. Stop it later with:  docker compose down"
