$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$version = "1.1.0"
$packageName = "DistantEye-$version-windows-x64"

flutter build windows --release

Get-Process distant_eye -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 1

$release = Join-Path $root "build\windows\x64\runner\Release"
$distRoot = Join-Path $root "dist"
$portable = Join-Path $distRoot $packageName
$zip = Join-Path $distRoot "$packageName.zip"

New-Item -ItemType Directory -Force -Path $distRoot | Out-Null

Get-ChildItem $distRoot -Directory | Where-Object {
  $_.Name -like "DistantEye-*-windows-x64"
} | ForEach-Object {
  Remove-Item $_.FullName -Recurse -Force
}
Get-ChildItem $distRoot -File | Where-Object {
  $_.Name -like "DistantEye-*-windows-x64.zip"
} | ForEach-Object {
  Remove-Item $_.FullName -Force
}

New-Item -ItemType Directory -Force -Path $portable | Out-Null
Copy-Item -Path (Join-Path $release "*") -Destination $portable -Recurse -Force
Copy-Item -Path (Join-Path $root "assets\icons\app_icon.png") -Destination (Join-Path $portable "DistantEye.png") -Force

@"
Distant Eye $version
Run distant_eye.exe. Keep this folder together: the executable needs the DLL files and the data folder beside it.
To install or update, run tool\install_windows.ps1. That removes the previous installed version, then places a desktop shortcut for the new build.
"@ | Set-Content -Path (Join-Path $portable "README.txt") -Encoding UTF8

Compress-Archive -Path $portable -DestinationPath $zip
Write-Host "Portable build ready: $zip"
