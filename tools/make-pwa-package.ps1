# Builds a standalone PWA package for a GitHub Pages upload.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tools\make-pwa-package.ps1
param(
    [string]$OutDir = '',
    [string]$ZipPath = ''
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$web = Join-Path $root 'web'
$content = Join-Path $root 'PolevayaPomosch\Resources\content.json'
$uploadDoc = Join-Path $root 'docs\PWA-UPLOAD.md'

if (-not $OutDir) { $OutDir = Join-Path $root 'publish' }
if (-not $ZipPath) { $ZipPath = Join-Path $root 'dist\polevaya-pomosch-pwa.zip' }

# content.json is the single source of truth, stored in the app bundle.
Copy-Item $content (Join-Path $web 'content.json') -Force

if (Test-Path $OutDir) { Remove-Item $OutDir -Recurse -Force }
New-Item -ItemType Directory -Path $OutDir | Out-Null

Get-ChildItem -Path $web -Force | Copy-Item -Destination $OutDir -Recurse -Force
New-Item -ItemType File -Path (Join-Path $OutDir '.nojekyll') -Force | Out-Null
Copy-Item $uploadDoc (Join-Path $OutDir 'README.md') -Force

# Уникальная версия кэша для каждой сборки: клиенты не застрянут на старых файлах.
$fingerprint = (@('content.json', 'app.js', 'styles.css', 'index.html') | ForEach-Object {
    (Get-FileHash (Join-Path $OutDir $_) -Algorithm SHA256).Hash
}) -join ''
$bytes = [System.Text.Encoding]::UTF8.GetBytes($fingerprint)
$hash = [System.Security.Cryptography.SHA256]::Create().ComputeHash($bytes)
$tag = ([System.BitConverter]::ToString($hash) -replace '-', '').Substring(0, 7).ToLower()

$swPath = Join-Path $OutDir 'sw.js'
$swText = [System.IO.File]::ReadAllText($swPath, [System.Text.Encoding]::UTF8)
$swText = [System.Text.RegularExpressions.Regex]::Replace(
    $swText,
    "const CACHE = '.*?';",
    "const CACHE = 'polevaya-pomosch-$tag';"
)
[System.IO.File]::WriteAllText($swPath, $swText, (New-Object System.Text.UTF8Encoding($false)))

$distDir = Split-Path -Parent $ZipPath
if (-not (Test-Path $distDir)) { New-Item -ItemType Directory -Path $distDir | Out-Null }
if (Test-Path $ZipPath) { Remove-Item $ZipPath -Force }
Compress-Archive -Path (Join-Path $OutDir '*') -DestinationPath $ZipPath -Force

$count = (Get-ChildItem $OutDir -Recurse -File).Count
$size = [math]::Round((Get-Item $ZipPath).Length / 1KB, 1)
Write-Host "Package: $OutDir ($count files)"
Write-Host "Zip: $ZipPath ($size KB)"
