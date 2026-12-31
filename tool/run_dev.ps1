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
# to the Android emulator). With an authorized ADB device the default `auto`
# transport uses an `adb reverse` tunnel to 127.0.0.1, which bypasses Wi-Fi
# isolation and Windows Firewall completely. Without an ADB device the script
# reads `config/dev-custom.json` when it exists, then `-ApiBaseUrl`, otherwise it
# derives the host's LAN address. `-Transport lan` forces the LAN/custom path.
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

    # Explicit dev origin, e.g. http://192.168.1.114:8081. Overrides the
    # config file and automatic LAN discovery (except an explicit tunnel).
    [string]$ApiBaseUrl = '',

    # Optional config file name or path under config/ (dev-custom.json,
    # dev-device.json, ...). Relative names are resolved under config/.
    [string]$Config = '',

    [string]$Device = '',

    [ValidateSet('debug', 'profile', 'release')]
    [string]$Mode = 'debug',

    # Print the exact command and exit, without launching Flutter.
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

function Get-AdbDeviceIds {
    try { $adb = Find-Adb } catch { return @() }
    $lines = & $adb devices 2>$null
    if ($LASTEXITCODE -ne 0) { return @() }
    $devices = @()
    foreach ($line in @($lines | Select-Object -Skip 1)) {
        if ($line -match '^(\S+)\s+device(\s|$)') { $devices += $Matches[1] }
    }
    return $devices
}

function Resolve-ConfigPath {
    param([string]$Name)
    if ([System.IO.Path]::IsPathRooted($Name)) { return $Name }
    $fromConfigDir = Join-Path $root "config\$Name"
    if (Test-Path -LiteralPath $fromConfigDir) { return $fromConfigDir }
    $fromRoot = Join-Path $root $Name
    if (Test-Path -LiteralPath $fromRoot) { return $fromRoot }
    return $fromConfigDir
}

function ConvertTo-HttpOrigin {
    param([string]$Raw, [string]$Source)
    $trimmed = ([string]$Raw).Trim()
    $uri = $null
    if (-not [Uri]::TryCreate($trimmed, [UriKind]::Absolute, [ref]$uri) -or
        ($uri.Scheme -ne 'http' -and $uri.Scheme -ne 'https') -or
        [string]::IsNullOrWhiteSpace($uri.Host)) {
        throw "API base URL in $Source must be an absolute http(s) URL (got '$Raw')."
    }
    return $uri.GetLeftPart([UriPartial]::Authority)
}

function Read-ConfigOrigin {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Config file not found: $Path"
    }
    try {
        $doc = Get-Content -Raw -LiteralPath $Path | ConvertFrom-Json
    }
    catch {
        throw "Config file is not valid JSON: $Path"
    }
    return ConvertTo-HttpOrigin -Raw ([string]$doc.API_BASE_URL) -Source $Path
}

$useAdbReverse = $false
$origin = $null
$configName = 'dev-device.json'
$explicitOrigin = $null
if ($ApiBaseUrl) {
    $explicitOrigin = ConvertTo-HttpOrigin -Raw $ApiBaseUrl -Source '-ApiBaseUrl'
}

if ($Target -eq 'emulator') {
    $configName = if ($Config) { $Config } else { 'dev.json' }
    $origin = if ($explicitOrigin) { $explicitOrigin } else { "http://10.0.2.2:$Port" }
}
else {
    $adbDevices = @()
    if ($Transport -ne 'lan') { $adbDevices = @(Get-AdbDeviceIds) }
    $canUseTunnel = ($Transport -eq 'adb-reverse') -or
        ($Transport -eq 'auto' -and -not $explicitOrigin -and
            ($Device -or $adbDevices.Count -eq 1))

    if ($canUseTunnel) {
        $useAdbReverse = $true
        $origin = "http://127.0.0.1:$Port"
        $configName = if ($Config) { $Config } else { 'dev-device.json' }
    }
    elseif ($explicitOrigin) {
        $origin = $explicitOrigin
        $configName = if ($Config) { $Config } else { 'dev-device.json' }
    }
    else {
        # No tunnel: honour an explicit -Config, then the local dev-custom.json,
        # then derive the host LAN address.
        $customPath = Join-Path $root 'config\dev-custom.json'
        if ($Config) {
            $configName = $Config
        }
        elseif (Test-Path -LiteralPath $customPath) {
            $configName = 'dev-custom.json'
        }
        else {
            $configName = 'dev-device.json'
        }

        if ($Config -or $configName -eq 'dev-custom.json') {
            $selectedPath = Resolve-ConfigPath $configName
            $origin = Read-ConfigOrigin -Path $selectedPath
        }
        else {
            $lanAddress = Get-LanAddress
            if (-not $lanAddress) {
                throw 'No LAN IPv4 address was found. Connect Wi-Fi or an authorized Android device for adb reverse, or pass -ApiBaseUrl.'
            }
            $origin = "http://${lanAddress}:$Port"
        }
        if ($Transport -eq 'auto' -and $adbDevices.Count -gt 1 -and -not $Device) {
            Write-Host 'Multiple ADB devices are connected; pass -Device <id> to use the tunnel.' -ForegroundColor Yellow
        }
    }
}

$configPath = Resolve-ConfigPath $configName
if (-not (Test-Path -LiteralPath $configPath)) {
    throw "Config file not found: $configPath"
}
$runArgs = @(
    'run',
    '--flavor', 'dev',
    "--dart-define-from-file=$configPath",
    "--dart-define=API_BASE_URL=$origin"
)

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
    # here and name the URL instead of launching into that dead end. The
    # emulator and tunnel entries are checked on the host itself; a LAN origin
    # is checked through the same address the phone will use.
    $originUri = [Uri]$origin
    $configUrl = if ($useAdbReverse -or $Target -eq 'emulator') {
        if ($originUri.IsDefaultPort) {
            "$($originUri.Scheme)://127.0.0.1/v1/config"
        }
        else {
            "$($originUri.Scheme)://127.0.0.1:$($originUri.Port)/v1/config"
        }
    }
    else {
        "$origin/v1/config"
    }
    try {
        $systemConfig = Invoke-RestMethod -Uri $configUrl -TimeoutSec 5
        Write-Host "Backend OK at $configUrl (contract $($systemConfig.contractVersion))" -ForegroundColor DarkGray
    }
    catch {
        throw "No backend at $configUrl. Start the compose gateway (deploy/compose/.env sets GATEWAY_PORT=8081), update config/dev-custom.json, or pass -ApiBaseUrl/-Port. Use -SkipBackendCheck to launch anyway."
    }
}

if ($useAdbReverse) {
    $adb = Find-Adb
    $devices = @(Get-AdbDeviceIds)
    $targetDevice = $Device
    if (-not $targetDevice) {
        if ($devices.Count -eq 1) { $targetDevice = $devices[0] }
        elseif ($devices.Count -eq 0) {
            throw 'adb reverse needs an authorized Android device. Connect the phone with USB debugging enabled, or use -Transport lan.'
        }
        else {
            throw 'Multiple Android devices are connected; pass -Device <id> so adb reverse targets one phone.'
        }
    }
    $adbArgs = @()
    if ($targetDevice) { $adbArgs += @('-s', $targetDevice) }
    $adbArgs += @('reverse', "tcp:$Port", "tcp:$Port")
    & $adb @adbArgs | Out-Host
    if ($LASTEXITCODE -ne 0) {
        throw "adb reverse tcp:$Port failed. Is the phone connected and authorized?"
    }
}

Write-Host "Running $App ($Mode, $Target) at $origin" -ForegroundColor Cyan
if ($useAdbReverse) {
    Write-Host "  Transport: adb reverse tunnel to 127.0.0.1:$Port (no Wi-Fi or firewall changes needed)." -ForegroundColor DarkGray
}
elseif ($Target -eq 'usb') {
    Write-Host "  Transport: LAN/custom address. The phone must reach $origin; if it times out, Windows Firewall may block TCP $Port." -ForegroundColor DarkGray
    Write-Host "  Tip: with an authorized ADB device, run without -Transport lan to use adb reverse automatically." -ForegroundColor DarkGray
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
