$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$pythonExe = Join-Path $projectRoot '.venv\Scripts\python.exe'
$modelFile = Join-Path $projectRoot 'model.joblib'
$databaseFile = Join-Path $projectRoot 'fraud.db'
$logDir = Join-Path $projectRoot 'logs'

function Show-LaunchError([string]$message) {
    try {
        Add-Type -AssemblyName System.Windows.Forms
        [System.Windows.Forms.MessageBox]::Show($message, 'Fraud Detection Demo', 'OK', 'Error') | Out-Null
    } catch {
        Write-Output $message
    }
}

function Test-Port([int]$port) {
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $client.Connect('127.0.0.1', $port)
        return $true
    } catch {
        return $false
    } finally {
        $client.Dispose()
    }
}

function Test-Endpoint([string]$url, [string]$expected) {
    try {
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 3 -UseBasicParsing
        return ($response.StatusCode -eq 200 -and $response.Content -match $expected)
    } catch {
        return $false
    }
}

if (-not (Test-Path -LiteralPath $pythonExe)) {
    Show-LaunchError 'Project Python environment is missing. Open the project folder and ask for setup help.'
    exit 1
}
if (-not (Test-Path -LiteralPath $modelFile) -or -not (Test-Path -LiteralPath $databaseFile)) {
    Show-LaunchError 'Project model or database is missing. The project needs setup before the demo can start.'
    exit 1
}

New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$apiReady = Test-Endpoint 'http://127.0.0.1:5000/health' 'ok'
if (-not $apiReady) {
    if (Test-Port 5000) {
        Show-LaunchError 'Port 5000 is already in use by another app. Close that app and double-click START_DEMO again.'
        exit 1
    }
    $oldApiHost = $env:FRAUD_API_HOST
    $env:FRAUD_API_HOST = '127.0.0.1'
    try {
        Start-Process -FilePath $pythonExe -ArgumentList 'api.py' -WorkingDirectory $projectRoot -WindowStyle Hidden -RedirectStandardOutput (Join-Path $logDir 'api.log') -RedirectStandardError (Join-Path $logDir 'api-error.log') | Out-Null
    } finally {
        $env:FRAUD_API_HOST = $oldApiHost
    }
    for ($i = 0; $i -lt 40; $i++) {
        Start-Sleep -Milliseconds 500
        if (Test-Endpoint 'http://127.0.0.1:5000/health' 'ok') { $apiReady = $true; break }
    }
}
if (-not $apiReady) {
    Show-LaunchError ('The fraud API did not start. Check ' + (Join-Path $logDir 'api-error.log'))
    exit 1
}

$dashboardReady = Test-Endpoint 'http://127.0.0.1:8501/_stcore/health' 'ok'
if (-not $dashboardReady) {
    if (Test-Port 8501) {
        Show-LaunchError 'Port 8501 is already in use by another app. Close that app and double-click START_DEMO again.'
        exit 1
    }
    Start-Process -FilePath $pythonExe -ArgumentList '-m streamlit run app.py --server.headless true --server.address 127.0.0.1 --server.port 8501' -WorkingDirectory $projectRoot -WindowStyle Hidden -RedirectStandardOutput (Join-Path $logDir 'dashboard.log') -RedirectStandardError (Join-Path $logDir 'dashboard-error.log') | Out-Null
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Milliseconds 500
        if (Test-Endpoint 'http://127.0.0.1:8501/_stcore/health' 'ok') { $dashboardReady = $true; break }
    }
}
if (-not $dashboardReady) {
    Show-LaunchError ('The dashboard did not start. Check ' + (Join-Path $logDir 'dashboard-error.log'))
    exit 1
}

Start-Process 'http://localhost:8501'
