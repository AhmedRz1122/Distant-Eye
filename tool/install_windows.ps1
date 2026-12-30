$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$version = "1.1.0"
$packageName = "DistantEye-$version-windows-x64"
$source = Join-Path $root "dist\$packageName"
$installDir = Join-Path $env:LOCALAPPDATA "Programs\Distant Eye"
$desktop = [Environment]::GetFolderPath("Desktop")
$startMenu = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
$desktopShortcut = Join-Path $desktop "Distant Eye.lnk"
$startShortcut = Join-Path $startMenu "Distant Eye.lnk"

function Stop-DistantEye {
  Get-Process distant_eye -ErrorAction SilentlyContinue | Stop-Process -Force
  Start-Sleep -Seconds 1
}

function Remove-PreviousVersions {
  $previous = @(
    $installDir,
    (Join-Path $env:LOCALAPPDATA "Distant Eye"),
    (Join-Path $env:ProgramFiles "Distant Eye")
  )
  foreach ($path in $previous) {
    if (Test-Path $path) {
      Remove-Item $path -Recurse -Force
    }
  }

  $distRoot = Join-Path $root "dist"
  if (Test-Path $distRoot) {
    Get-ChildItem $distRoot -Directory | Where-Object {
      $_.Name -like "DistantEye-*-windows-x64" -and $_.Name -ne $packageName
    } | ForEach-Object {
      Remove-Item $_.FullName -Recurse -Force
    }
    Get-ChildItem $distRoot -File | Where-Object {
      $_.Name -like "DistantEye-*-windows-x64.zip" -and $_.Name -ne "$packageName.zip"
    } | ForEach-Object {
      Remove-Item $_.FullName -Force
    }
  }

  foreach ($shortcut in @($desktopShortcut, $startShortcut)) {
    if (Test-Path $shortcut) {
      Remove-Item $shortcut -Force
    }
  }
}

function New-DistantEyeShortcut([string]$path, [string]$target, [string]$workDir) {
  $shell = New-Object -ComObject WScript.Shell
  $shortcut = $shell.CreateShortcut($path)
  $shortcut.TargetPath = $target
  $shortcut.WorkingDirectory = $workDir
  $shortcut.WindowStyle = 1
  $shortcut.Description = "Distant Eye"
  $shortcut.IconLocation = "$target,0"
  $shortcut.Save()
}

if (-not (Test-Path (Join-Path $source "distant_eye.exe"))) {
  & (Join-Path $PSScriptRoot "package_windows.ps1")
}

Stop-DistantEye
Remove-PreviousVersions

New-Item -ItemType Directory -Force -Path $installDir | Out-Null
Copy-Item -Path (Join-Path $source "*") -Destination $installDir -Recurse -Force

$exe = Join-Path $installDir "distant_eye.exe"
New-DistantEyeShortcut $desktopShortcut $exe $installDir
New-DistantEyeShortcut $startShortcut $exe $installDir

Write-Host "Installed Distant Eye $version to $installDir"
Write-Host "Desktop shortcut: $desktopShortcut"
