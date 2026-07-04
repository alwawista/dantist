# Согласованный запуск Tor + демо-бота «Улыбка+»
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path | Split-Path -Parent
Set-Location $Root

$TorExe = "D:\Tor\tor\tor.exe"
$TorRc = "D:\Tor\data\torrc"
$TorLog = "D:\Tor\data\tor-notices.log"
$TorPort = 9050
$Python = Join-Path $Root ".venv\Scripts\python.exe"

function Test-TorListening {
    param([int]$Port)
    return [bool](Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)
}

function Start-TorBackground {
    if (-not (Test-Path $TorExe)) {
        throw "Tor не найден: $TorExe"
    }
    if (-not (Test-Path $TorRc)) {
        throw "torrc не найден: $TorRc"
    }
    Write-Host "Запуск Tor в фоне..."
    Start-Process -FilePath $TorExe -ArgumentList "-f", $TorRc -WindowStyle Minimized | Out-Null
}

function Wait-TorReady {
    param([int]$MaxWaitSec = 180)
    $deadline = (Get-Date).AddSeconds($MaxWaitSec)
    while ((Get-Date) -lt $deadline) {
        if ((Test-TorListening -Port $TorPort) -and (Test-Path $TorLog)) {
            $tail = Get-Content $TorLog -Tail 50 -ErrorAction SilentlyContinue | Out-String
            if ($tail -match "Bootstrapped 100%") {
                Write-Host "OK: Tor готов на socks5h://127.0.0.1:$TorPort"
                return
            }
        }
        Write-Host "Ожидание Bootstrapped 100%..."
        Start-Sleep -Seconds 5
    }
    throw "Tor не готов за ${MaxWaitSec} с. Проверьте $TorLog"
}

if (-not (Test-Path $Python)) {
    Write-Host "ERROR: venv не найден. Выполните: python -m venv .venv && pip install -r requirements.txt" -ForegroundColor Red
    exit 1
}

if (-not (Test-TorListening -Port $TorPort)) {
    Start-TorBackground
    Wait-TorReady
} else {
    Write-Host "Tor уже слушает порт $TorPort"
    if (Test-Path $TorLog) {
        $tail = Get-Content $TorLog -Tail 50 -ErrorAction SilentlyContinue | Out-String
        if ($tail -notmatch "Bootstrapped 100%") {
            Wait-TorReady
        }
    }
}

Write-Host "Запуск бота..."
& $Python main.py
