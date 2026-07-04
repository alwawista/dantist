# Запуск нативного Tor Expert Bundle (SOCKS5 на localhost:9050)
$ErrorActionPreference = "Stop"

$TorStartScript = "D:\Tor\start-tor.ps1"
$TorExe = "D:\Tor\tor\tor.exe"
$TorRc = "D:\Tor\data\torrc"
$TorLog = "D:\Tor\data\tor-notices.log"

if (Test-Path $TorStartScript) {
    Write-Host "Запуск Tor через $TorStartScript ..."
    & $TorStartScript
    exit $LASTEXITCODE
}

if (-not (Test-Path $TorExe)) {
    Write-Host "ERROR: Tor не найден: $TorExe" -ForegroundColor Red
    Write-Host "Установите Tor Expert Bundle в D:\Tor"
    exit 1
}

if (-not (Test-Path $TorRc)) {
    Write-Host "ERROR: torrc не найден: $TorRc" -ForegroundColor Red
    exit 1
}

Write-Host "Запуск Tor: $TorExe -f $TorRc"
Start-Process -FilePath $TorExe -ArgumentList "-f", $TorRc -NoNewWindow -Wait
