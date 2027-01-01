#Requires -Version 5.1
<#
.SYNOPSIS
    Compile the custom ActionScript sources of ZLflash.

.DESCRIPTION
    Builds:
      build/Aseer.swf
      build/AseerFontRegistrar.swf
      build/Client.swf

    Requires an Adobe AIR SDK 51.4+ (or compatible HARMAN AIR SDK) and a JDK
    available through JAVA_HOME. Official Login.swf, UserInfoUI.swf, game DLLs,
    and configuration files are NOT needed for this compile step and are not
    included in this repository.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\tools\compile-core.ps1 -AirSdk "C:\airsdk514" -JdkHome "C:\Program Files\Eclipse Adoptium\jdk-21"
#>
[CmdletBinding()]
param(
    [string]$AirSdk = $env:AIR_SDK,
    [string]$JdkHome = $env:JAVA_HOME,
    [string]$OutputDir = ""
)

$ErrorActionPreference = "Continue"
$script:RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path

if ([string]::IsNullOrWhiteSpace($AirSdk)) {
    throw "AIR SDK path is required. Pass -AirSdk or set AIR_SDK."
}
$AirSdk = (Resolve-Path -LiteralPath $AirSdk).Path
$amxmlc = Join-Path $AirSdk "bin\amxmlc.bat"
if (-not (Test-Path -LiteralPath $amxmlc)) {
    throw "amxmlc.bat not found under $AirSdk\bin. Check -AirSdk."
}
if (-not [string]::IsNullOrWhiteSpace($JdkHome)) {
    if (-not (Test-Path -LiteralPath $JdkHome)) {
        throw "JAVA_HOME path does not exist: $JdkHome"
    }
    $env:JAVA_HOME = (Resolve-Path -LiteralPath $JdkHome).Path
}
if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    $OutputDir = Join-Path $script:RepoRoot "build"
}
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$OutputDir = (Resolve-Path -LiteralPath $OutputDir).Path

$env:FLEX_HOME = $AirSdk
$env:AIR_HOME = $AirSdk
$env:TMP = Join-Path $OutputDir "tmp"
$env:TEMP = $env:TMP
New-Item -ItemType Directory -Force -Path $env:TMP | Out-Null

function Invoke-Amxmlc {
    param(
        [Parameter(Mandatory = $true)][string]$LogName,
        [Parameter(Mandatory = $true)][string[]]$Arguments
    )
    $logPath = Join-Path $OutputDir $LogName
    & $amxmlc @Arguments *> $logPath
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        Write-Host "Compile failed ($LogName), last log lines:" -ForegroundColor Red
        Get-Content -LiteralPath $logPath -Encoding UTF8 -ErrorAction SilentlyContinue |
            Select-Object -Last 30 | ForEach-Object { Write-Host $_ }
        throw "amxmlc failed with exit code $exitCode"
    }
    Write-Host "OK $LogName"
}

$appSource = Join-Path $script:RepoRoot "app\src"
$clientSource = Join-Path $script:RepoRoot "client-loader"
$swc = Join-Path $script:RepoRoot "app\libs\ZLflashRestart.swc"

Write-Host "Compiling wrapper Aseer.swf..."
Invoke-Amxmlc -LogName "compile-aseer.log" -Arguments @(
    "-debug=false",
    "-verbose-stacktraces=false",
    "-library-path", $swc,
    "-source-path", $appSource,
    "-output", (Join-Path $OutputDir "Aseer.swf"),
    (Join-Path $appSource "aseer\App.as")
)

Write-Host "Compiling font registrar AseerFontRegistrar.swf..."
Invoke-Amxmlc -LogName "compile-registrar.log" -Arguments @(
    "-debug=false",
    "-verbose-stacktraces=false",
    "-source-path", $appSource,
    "-output", (Join-Path $OutputDir "AseerFontRegistrar.swf"),
    (Join-Path $appSource "aseerfont\FontRegistrar.as")
)

Write-Host "Compiling compatibility client loader Client.swf..."
Invoke-Amxmlc -LogName "compile-client.log" -Arguments @(
    "-debug=true",
    "-source-path", $clientSource,
    "-output", (Join-Path $OutputDir "Client.swf"),
    (Join-Path $clientSource "Client.as")
)

Write-Host "Done. Outputs are in $OutputDir"
