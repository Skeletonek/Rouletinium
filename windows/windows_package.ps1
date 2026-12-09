# Packages the Windows release built with 'flutter build windows --release'
# using Inno Setup.
#
# Requirements:
#   - Inno Setup installed; `iscc` on PATH, or set $env:ISCC to its path.
#
# Usage:
#   powershell -File windows\windows_package.ps1 [-Version 1.0.1]

param(
    [string]$Version
)

$ErrorActionPreference = 'Stop'

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$root = Resolve-Path (Join-Path $scriptDir '..')

# Auto-detect base version (X.Y.Z) from pubspec.yaml, dropping build number / prerelease.
if (-not $Version) {
    $line = (Get-Content (Join-Path $root 'pubspec.yaml')) -match '^version:' | Select-Object -First 1
    if ($line -match 'version:\s*(\d+\.\d+\.\d+)') {
        $Version = $Matches[1]
    } else {
        Write-Error 'Could not parse version from pubspec.yaml'
        exit 1
    }
}

Write-Host "Packaging Windows build with version: $Version"

$releaseExe = Join-Path $root 'build/windows/x64/runner/Release/Rouletinium.exe'
if (-not (Test-Path $releaseExe)) {
    Write-Error "$releaseExe not found - run 'fvm flutter build windows --release' first"
    exit 1
}

$iscc = if ($env:ISCC) { $env:ISCC } else { 'iscc' }
& $iscc (Join-Path $root 'windows/rouletinium.iss') "/DMyAppVersion=$Version"
if ($LASTEXITCODE -ne 0) {
    Write-Error "Inno Setup (iscc) failed with exit code $LASTEXITCODE"
    exit $LASTEXITCODE
}
Write-Host "Created build/Rouletinium-$Version-Win_x64.exe"

# Portable archive of the release for users who don't want the installer
$releaseDir = Split-Path -Parent $releaseExe
$staging = Join-Path ([System.IO.Path]::GetTempPath()) "Rouletinium-$Version"
if (Test-Path $staging) {
    Remove-Item -Recurse -Force $staging
}
New-Item -ItemType Directory -Path $staging | Out-Null
Copy-Item -Path (Join-Path $releaseDir '*') -Destination $staging -Recurse
Compress-Archive -Path $staging -DestinationPath (Join-Path $root "build/Rouletinium-$Version-Win_x64.zip") -Force
Remove-Item -Recurse -Force $staging
Write-Host "Created build/Rouletinium-$Version-Win_x64.zip"
