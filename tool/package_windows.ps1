$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

flutter build windows --release

$release = Join-Path $root "build\windows\x64\runner\Release"
$distRoot = Join-Path $root "dist"
$portable = Join-Path $distRoot "DistantEye-1.0.0-windows-x64"
$zip = Join-Path $distRoot "DistantEye-1.0.0-windows-x64.zip"

if (Test-Path $portable) { Remove-Item $portable -Recurse -Force }
New-Item -ItemType Directory -Force -Path $portable | Out-Null
Copy-Item -Path (Join-Path $release "*") -Destination $portable -Recurse -Force
Copy-Item -Path (Join-Path $root "assets\icons\app_icon.png") -Destination (Join-Path $portable "DistantEye.png") -Force

@"
Distant Eye 1.0.0
Run distant_eye.exe. Keep this folder together: the executable needs the DLL files and the data folder beside it.
"@ | Set-Content -Path (Join-Path $portable "README.txt") -Encoding UTF8

if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path $portable -DestinationPath $zip
Write-Host "Portable build ready: $zip"
