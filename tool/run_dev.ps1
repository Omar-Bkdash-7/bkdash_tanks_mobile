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
# A physical phone cannot reach the host through 10.0.2.2 (that address belongs
# to the Android emulator). For a USB/Wi-Fi phone the script points the app at
# the host's LAN address, which works as long as both are on the same network.
# `-Transport adb-reverse` falls back to an `adb reverse` tunnel and
# 127.0.0.1 for a network that isolates clients from each other.
param(
    [ValidateSet('customer', 'staff')]
    [string]$App = 'customer',

    [ValidateSet('usb', 'emulator')]
    [string]$Target = 'usb',

    # How a physical device reaches the backend. `auto` prefers the host's LAN
    # address and uses adb reverse only when no LAN address exists.
    [ValidateSet('auto', 'lan', 'adb-reverse')]
    [string]$Transport = 'auto',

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

function Get-LanAddress {
    # The interface that owns the default route is the one a phone on the same
    # Wi-Fi can reach. Virtual adapters (WSL, VPN) either have no next hop or
    # are not on the phone's network.
    $routes = Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
        Where-Object { $_.NextHop -and $_.NextHop -ne '0.0.0.0' } |
        Sort-Object RouteMetric, ifIndex
    foreach ($route in $routes) {
        $address = Get-NetIPAddress -InterfaceIndex $route.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
            Where-Object { $_.IPAddress -notlike '169.254.*' -and $_.IPAddress -ne '127.0.0.1' } |
            Select-Object -First 1
        if ($address) { return $address.IPAddress }
    }
    return $null
}

$configName = if ($Target -eq 'usb') { 'dev-device.json' } else { 'dev.json' }
$configPath = Join-Path $root "config\$configName"

$runArgs = @(
    'run',
    '--flavor', 'dev',
    "--dart-define-from-file=$configPath"
)

# Override the config's default port and choose a reachable host for the
# target: 10.0.2.2 inside the emulator, the machine's LAN address for a phone,
# or the tunneled localhost when adb reverse is requested.
$useAdbReverse = $false
if ($Target -eq 'emulator') {
    $hostAddress = '10.0.2.2'
}
else {
    $lanAddress = Get-LanAddress
    if ($Transport -eq 'adb-reverse' -or ($Transport -eq 'auto' -and -not $lanAddress)) {
        $useAdbReverse = $true
        $hostAddress = '127.0.0.1'
    }
    elseif (-not $lanAddress) {
        throw 'No LAN IPv4 address was found. Connect to Wi-Fi or pass -Transport adb-reverse.'
    }
    else {
        $hostAddress = $lanAddress
    }
}
$origin = "http://${hostAddress}:$Port"
$runArgs += "--dart-define=API_BASE_URL=$origin"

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
    # here and name the port instead of launching into that dead end. The
    # emulator and tunnel entries are checked on the host itself; a LAN origin
    # is checked through the same address the phone will use.
    $checkHost = if ($useAdbReverse -or $Target -eq 'emulator') { '127.0.0.1' } else { $hostAddress }
    $configUrl = "http://${checkHost}:$Port/v1/config"
    try {
        $systemConfig = Invoke-RestMethod -Uri $configUrl -TimeoutSec 5
        Write-Host "Backend $Port OK (contract $($systemConfig.contractVersion))" -ForegroundColor DarkGray
    }
    catch {
        throw "No backend at $configUrl. Start the compose gateway (deploy/compose/.env sets GATEWAY_PORT=8081) or pass -Port <port>. Use -SkipBackendCheck to launch anyway."
    }
}

if ($useAdbReverse) {
    $adb = Find-Adb
    & $adb reverse "tcp:$Port" "tcp:$Port" | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "adb reverse tcp:$Port failed. Is the phone connected and authorized?"
    }
}

Write-Host "Running $App ($Mode, $Target) at $origin" -ForegroundColor Cyan
if ($Target -eq 'usb' -and -not $useAdbReverse) {
    Write-Host "  The phone must be on the same Wi-Fi; allow port $Port through Windows Firewall if it cannot connect." -ForegroundColor DarkGray
}
Write-Host "  $flutter $($runArgs -join ' ')" -ForegroundColor DarkGray

Push-Location $appDir
try {
    & $flutter @runArgs
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
