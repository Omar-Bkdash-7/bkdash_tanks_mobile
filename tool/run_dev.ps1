# Runs one of the two apps against the local dev backend.
#
#   pwsh -File tool/run_dev.ps1 -App customer -Target usb
#   pwsh -File tool/run_dev.ps1 -App staff -Target emulator
#
# Android flavors are mandatory in this workspace: an unflavored
# `flutter run` builds `assembleDebug`, which does not exist, and the tool then
# reports that no APK was produced. This script always passes `--flavor dev`
# and the matching config file.
#
# USB devices cannot reach the host through 10.0.2.2 (that address belongs to
# the Android emulator). The script sets up `adb reverse` and points the app at
# 127.0.0.1, so the same backend port works on a physical phone.
param(
    [ValidateSet('customer', 'staff')]
    [string]$App = 'customer',

    [ValidateSet('usb', 'emulator')]
    [string]$Target = 'usb',

    [int]$Port = 8081,

    [string]$Device = '',

    [ValidateSet('debug', 'profile', 'release')]
    [string]$Mode = 'debug',

    # Print the exact command and exit, without touching adb or running Flutter.
    [switch]$DryRun,

    # Launch even when /v1/config is not reachable.
    [switch]$SkipBackendCheck,

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ExtraArgs
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$appDir = Join-Path $root "apps\$App"
if (-not (Test-Path $appDir)) {
    throw "Unknown app '$App': $appDir does not exist."
}

function Find-Adb {
    $candidates = @()
    if ($env:ANDROID_HOME) { $candidates += Join-Path $env:ANDROID_HOME 'platform-tools\adb.exe' }
    if ($env:ANDROID_SDK_ROOT) { $candidates += Join-Path $env:ANDROID_SDK_ROOT 'platform-tools\adb.exe' }
    if ($env:LOCALAPPDATA) { $candidates += Join-Path $env:LOCALAPPDATA 'Android\sdk\platform-tools\adb.exe' }
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) { return $candidate }
    }
    $command = Get-Command adb -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    throw 'adb was not found. Set ANDROID_HOME or install the Android platform tools.'
}

function Find-Flutter {
    $command = Get-Command flutter -ErrorAction SilentlyContinue
    if ($command) { return $command.Source }
    if (Test-Path 'C:\flutter\bin\flutter.bat') { return 'C:\flutter\bin\flutter.bat' }
    throw 'flutter was not found on PATH and C:\flutter\bin\flutter.bat does not exist.'
}

$configName = if ($Target -eq 'usb') { 'dev-device.json' } else { 'dev.json' }
$configPath = Join-Path $root "config\$configName"

$runArgs = @(
    'run',
    '--flavor', 'dev',
    "--dart-define-from-file=$configPath"
)

# Override the config's default port so -Port works for both targets: the
# emulator reaches the host through 10.0.2.2, a USB phone through adb reverse.
$hostAddress = if ($Target -eq 'usb') { '127.0.0.1' } else { '10.0.2.2' }
$runArgs += "--dart-define=API_BASE_URL=http://${hostAddress}:$Port"

if ($Device) {
    $runArgs += @('-d', $Device)
}

if ($Mode -ne 'debug') {
    $runArgs += "--$Mode"
}

if ($ExtraArgs) {
    $runArgs += $ExtraArgs
}

$flutter = Find-Flutter

if ($DryRun) {
    Write-Host "Dry run: $flutter $($runArgs -join ' ')"
    exit 0
}

if (-not $SkipBackendCheck) {
    # The app reads GET /v1/config before its first screen. Without it the app
    # can only show "We could not read the service configuration", so check
    # here and name the port instead of launching into that dead end.
    $configUrl = "http://127.0.0.1:$Port/v1/config"
    try {
        $systemConfig = Invoke-RestMethod -Uri $configUrl -TimeoutSec 5
        Write-Host "Backend $Port OK (contract $($systemConfig.contractVersion))" -ForegroundColor DarkGray
    }
    catch {
        throw "No backend at $configUrl. Start the compose gateway (deploy/compose/.env sets GATEWAY_PORT=8081) or pass -Port <port>. Use -SkipBackendCheck to launch anyway."
    }
}

if ($Target -eq 'usb') {
    $adb = Find-Adb
    & $adb reverse "tcp:$Port" "tcp:$Port" | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "adb reverse tcp:$Port failed. Is the phone connected and authorized?"
    }
}

Write-Host "Running $App ($Mode, $Target) against $configPath" -ForegroundColor Cyan
Write-Host "  $flutter $($runArgs -join ' ')" -ForegroundColor DarkGray

Push-Location $appDir
try {
    & $flutter @runArgs
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
