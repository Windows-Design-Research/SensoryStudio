#Requires -Version 7.4
param(
    [Parameter(Mandatory = $true)]
    [string] $X64Payload,

    [Parameter(Mandatory = $true)]
    [string] $Arm64Payload,

    [Parameter(Mandatory = $true)]
    [string] $InnoSetupDirectory,

    [string] $OutputDirectory = (Join-Path $PSScriptRoot 'downloads')
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$compiler = (Resolve-Path (Join-Path $InnoSetupDirectory 'ISCC.exe')).Path
$license = (Resolve-Path (Join-Path $InnoSetupDirectory 'LICENSE.TXT')).Path
$null = New-Item -ItemType Directory -Force -Path $OutputDirectory
$output = (Resolve-Path $OutputDirectory).Path
$payloads = @{
    x64 = (Resolve-Path $X64Payload).Path
    ARM64 = (Resolve-Path $Arm64Payload).Path
}

foreach ($platform in @('x64', 'ARM64')) {
    $installer = Join-Path $output "SensoryStudio-Setup-$platform.exe"
    if (Test-Path -LiteralPath $installer) {
        throw "Installer already exists: $installer. Choose an empty output directory."
    }
}

foreach ($platform in @('x64', 'ARM64')) {
    $payload = $payloads[$platform]
    & (Join-Path $root 'scripts\Test-ExperienceCatalog.ps1') -PublishDirectory $payload -Architecture $platform
    if (-not $?) { throw "Payload validation failed for $platform." }
    & node (Join-Path $root 'scripts\test-zen-garden-assets.cjs') $payload
    if ($LASTEXITCODE -ne 0) { throw "Garden asset validation failed for $platform." }

    & $compiler "/DPayloadDir=$payload" "/DInstallerOutputDir=$output" "/DPlatform=$platform" "/DInnoLicense=$license" (Join-Path $PSScriptRoot 'SensoryStudio.iss')
    if ($LASTEXITCODE -ne 0) { throw "Installer compilation failed for $platform." }
}
