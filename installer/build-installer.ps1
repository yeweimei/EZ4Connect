#requires -Version 7.0
[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$AppDir,

    [Parameter(Mandatory)]
    [string]$Iscc,

    [Parameter(Mandatory)]
    [string]$VCRedist,

    [string]$Version = '1.9.1',

    [string]$OutputDir = (Join-Path (Split-Path $PSScriptRoot -Parent) 'dist')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-PeMachine {
    param([Parameter(Mandatory)][string]$Path)

    $Stream = [IO.File]::OpenRead($Path)
    try {
        $Reader = [IO.BinaryReader]::new($Stream)
        if ($Reader.ReadUInt16() -ne 0x5A4D) { return $null }
        $Stream.Position = 0x3C
        $PeOffset = $Reader.ReadInt32()
        if ($PeOffset -lt 0 -or $PeOffset + 6 -gt $Stream.Length) { return $null }
        $Stream.Position = $PeOffset
        if ($Reader.ReadUInt32() -ne 0x00004550) { return $null }
        return $Reader.ReadUInt16()
    }
    finally {
        $Stream.Dispose()
    }
}

if ($Version -notmatch '^\d+\.\d+\.\d+$') {
    throw "Version must be a three-part numeric version such as 1.9.1; got '$Version'."
}

$AppDir = (Resolve-Path -LiteralPath $AppDir).Path
$Iscc = (Resolve-Path -LiteralPath $Iscc).Path
$VCRedist = (Resolve-Path -LiteralPath $VCRedist).Path
$OutputDir = [IO.Path]::GetFullPath($OutputDir)
$RepoRoot = Split-Path $PSScriptRoot -Parent
$IconFile = Join-Path $RepoRoot 'resource\icon.ico'
$LicenseFile = Join-Path $RepoRoot 'LICENSE'
$ChineseIsl = Join-Path $PSScriptRoot 'languages\ChineseSimplified.isl'
$Iss = Join-Path $PSScriptRoot 'EZ4Connect.iss'

foreach ($Required in @($AppDir, $Iscc, $VCRedist, $IconFile, $LicenseFile, $ChineseIsl, $Iss)) {
    if (-not (Test-Path -LiteralPath $Required)) {
        throw "Required installer input is missing: $Required"
    }
}
if (-not (Test-Path -LiteralPath (Join-Path $AppDir 'EZ4Connect.exe') -PathType Leaf)) {
    throw "EZ4Connect.exe is missing from AppDir: $AppDir"
}

$PeFiles = @(Get-ChildItem -LiteralPath $AppDir -Recurse -File |
    Where-Object { $_.Extension -in @('.exe', '.dll') })
if ($PeFiles.Count -eq 0) {
    throw "No EXE/DLL files found under AppDir: $AppDir"
}
$NonArm64 = foreach ($File in $PeFiles) {
    if ((Get-PeMachine -Path $File.FullName) -ne 0xAA64) {
        $File.FullName.Substring($AppDir.Length).TrimStart('\')
    }
}
if (@($NonArm64).Count -gt 0) {
    throw "Refusing to label the package ARM64: non-ARM64 PE files: $($NonArm64 -join ', ')"
}

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

$IsccArgs = @(
    '/Q'
    "/DAppDir=$AppDir"
    "/DAppVersion=$Version"
    "/DVersionInfo=$Version.0"
    "/DOutputDir=$OutputDir"
    "/DIconFile=$IconFile"
    "/DLicenseFile=$LicenseFile"
    "/DChineseIsl=$ChineseIsl"
    "/DVCRedist=$VCRedist"
    $Iss
)
& $Iscc @IsccArgs
if ($LASTEXITCODE -ne 0) { throw "ISCC failed with exit code $LASTEXITCODE." }

$OutputName = "EZ4Connect-$Version-windows-arm64-setup.exe"
$OutputPath = Join-Path $OutputDir $OutputName
if (-not (Test-Path -LiteralPath $OutputPath -PathType Leaf)) {
    throw "ISCC reported success but did not produce $OutputPath."
}

$Hash = (Get-FileHash -LiteralPath $OutputPath -Algorithm SHA256).Hash.ToLowerInvariant()
"$Hash  $OutputName" | Set-Content -LiteralPath "$OutputPath.sha256" -Encoding ascii

[pscustomobject]@{
    Path = $OutputPath
    Bytes = (Get-Item -LiteralPath $OutputPath).Length
    SHA256 = $Hash
    Arm64PeFiles = $PeFiles.Count
}
