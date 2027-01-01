#Requires -Version 5.1
<#
.SYNOPSIS
    Compile the four tiny compatibility stubs from stubs/ into build/stubs/.
.DESCRIPTION
    The checked-in app/assets/stubs/*.swf files are known-good convenience
    artifacts. This script is for rebuilding them from source when changing the
    stubs. It does not include the original official assets.
#>
[CmdletBinding()]
param(
    [string]$AirSdk = $env:AIR_SDK,
    [string]$JdkHome = $env:JAVA_HOME,
    [string]$OutputDir = ""
)

$ErrorActionPreference = "Continue"
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
if ([string]::IsNullOrWhiteSpace($AirSdk)) { throw "AIR SDK path is required. Pass -AirSdk or set AIR_SDK." }
$AirSdk = (Resolve-Path -LiteralPath $AirSdk).Path
$amxmlc = Join-Path $AirSdk "bin\amxmlc.bat"
if (-not (Test-Path -LiteralPath $amxmlc)) { throw "amxmlc.bat not found under $AirSdk\bin." }
if (-not [string]::IsNullOrWhiteSpace($JdkHome)) {
    if (-not (Test-Path -LiteralPath $JdkHome)) { throw "JAVA_HOME path does not exist: $JdkHome" }
    $env:JAVA_HOME = (Resolve-Path -LiteralPath $JdkHome).Path
}
if ([string]::IsNullOrWhiteSpace($OutputDir)) { $OutputDir = Join-Path $repoRoot "build\stubs" }
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$OutputDir = (Resolve-Path -LiteralPath $OutputDir).Path
$env:FLEX_HOME = $AirSdk
$env:AIR_HOME = $AirSdk

$stubs = @(
    @{ Dir = "analytics"; Entry = "StubRoot.as"; Output = "StubAnalytics.swf" },
    @{ Dir = "mcloader"; Entry = "MCLoaderStubRoot.as"; Output = "StubMCLoader.swf" },
    @{ Dir = "blankpet"; Entry = "pet.as"; Output = "BlankPet.swf" },
    @{ Dir = "blankskill"; Entry = "skill.as"; Output = "BlankSkill.swf" }
)

foreach ($stub in $stubs) {
    $sourceDir = Join-Path $repoRoot ("stubs\" + $stub.Dir)
    $output = Join-Path $OutputDir $stub.Output
    $log = Join-Path $OutputDir ($stub.Dir + ".log")
    & $amxmlc -debug=false -verbose-stacktraces=false -source-path $sourceDir -output $output (Join-Path $sourceDir $stub.Entry) *> $log
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Stub compile failed: $($stub.Dir)" -ForegroundColor Red
        Get-Content -LiteralPath $log -Encoding UTF8 -ErrorAction SilentlyContinue | Select-Object -Last 20
        throw "amxmlc failed with exit code $LASTEXITCODE"
    }
    Write-Host "OK $($stub.Output)"
}
Write-Host "Done. Outputs are in $OutputDir"
