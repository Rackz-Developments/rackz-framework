# ============================================================
#  RACKZ DEVELOPMENTS - REMOTE INSTALLER (Windows PowerShell)
#  Watermarked by Rackz Developments | v1.1.0
#  Usage: irm https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/install.ps1 | iex
# ============================================================
param(
    [string]$ServerPath = ".",
    [string]$RemoteZipUrl = "https://8000-ixggncw4m5d2zyhhzpzr0.e2b.app/Rackz-Framework.zip"
)

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " Rackz Developments - Framework Installer" -ForegroundColor Cyan
Write-Host " Remote: $RemoteZipUrl"
Write-Host " Target: $ServerPath\resources"
Write-Host "==========================================" -ForegroundColor Cyan

$ResourcesPath = Join-Path $ServerPath "resources"
New-Item -ItemType Directory -Force -Path $ResourcesPath | Out-Null

$TmpZip = "$env:TEMP\Rackz-Framework.zip"
Write-Host "[1/4] Downloading..."
Invoke-WebRequest -Uri $RemoteZipUrl -OutFile $TmpZip -UseBasicParsing

Write-Host "[2/4] Extracting..."
$TmpExtract = "$env:TEMP\rackz_extract"
if (Test-Path $TmpExtract) { Remove-Item $TmpExtract -Recurse -Force }
Expand-Archive -Path $TmpZip -DestinationPath $TmpExtract -Force

$Src = if (Test-Path "$TmpExtract\Rackz-Framework") { "$TmpExtract\Rackz-Framework" } else { $TmpExtract }

foreach ($res in @("rackz_core","rackz_identity","rackz_multicharacter","rackz_clothing","rackz_banking","rackz_garage")) {
    $srcPath = Join-Path $Src $res
    if (Test-Path $srcPath) {
        Write-Host "  -> Installing $res"
        $dstPath = Join-Path $ResourcesPath $res
        if (Test-Path $dstPath) { Remove-Item $dstPath -Recurse -Force }
        Copy-Item -Path $srcPath -Destination $dstPath -Recurse -Force
    }
}

Write-Host "[3/4] Updating server.cfg..."
$Cfg = Join-Path $ServerPath "server.cfg"
$adds = @"
# Rackz Developments - Advanced Framework v1.1.0 (REMOTE TEMPLATE)
ensure oxmysql
ensure ox_lib
ensure ox_inventory
ensure ox_target
ensure illenium-appearance
ensure rackz_core
ensure rackz_identity
ensure rackz_multicharacter
ensure rackz_clothing
ensure rackz_banking
ensure rackz_garage
"@

if (Test-Path $Cfg) {
    $content = Get-Content $Cfg -Raw
    if ($content -match "rackz_core") {
        Write-Host "  Already in server.cfg"
    } else {
        Add-Content -Path $Cfg -Value "`n$adds"
        Write-Host "  Added to server.cfg"
    }
} else {
    $adds | Out-File -FilePath (Join-Path $ServerPath "rackz_server.cfg.add") -Encoding utf8
    Write-Host "  server.cfg not found, created rackz_server.cfg.add"
}

Write-Host "[4/4] Done! Import sql/database.sql via HeidiSQL" -ForegroundColor Green
Write-Host " File: $ResourcesPath\Rackz-Framework\sql\database.sql"
Remove-Item $TmpZip -Force -ErrorAction SilentlyContinue
Remove-Item $TmpExtract -Recurse -Force -ErrorAction SilentlyContinue
