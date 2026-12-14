# Локальный статический сервер для проверки PWA (без Node/Python).
# Запуск: powershell -NoProfile -ExecutionPolicy Bypass -File tools\serve.ps1
param(
    [int]$Port = 8080,
    [string]$Root = ''
)

$ErrorActionPreference = 'Stop'

if (-not $Root) {
    $Root = Join-Path (Split-Path -Parent $PSScriptRoot) 'web'
}
$Root = (Resolve-Path $Root).Path

# Держим контент веб-версии в синхронизации с основным файлом приложения.
if (-not $PSBoundParameters.ContainsKey('Root')) {
    $source = Join-Path (Split-Path -Parent $PSScriptRoot) 'PolevayaPomosch\Resources\content.json'
    $target = Join-Path $Root 'content.json'
    if (Test-Path $source) { Copy-Item $source $target -Force }
}

$mime = @{
    '.html'        = 'text/html; charset=utf-8'
    '.css'         = 'text/css; charset=utf-8'
    '.js'          = 'application/javascript; charset=utf-8'
    '.json'        = 'application/json; charset=utf-8'
    '.webmanifest' = 'application/manifest+json; charset=utf-8'
    '.png'         = 'image/png'
    '.svg'         = 'image/svg+xml'
    '.ico'         = 'image/x-icon'
    '.txt'         = 'text/plain; charset=utf-8'
}

$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
$listener.Start()
Write-Host "Serving $Root at http://localhost:$Port/"

function Read-RequestHead($stream) {
    $buffer = New-Object byte[] 8192
    $builder = New-Object System.Text.StringBuilder
    while ($true) {
        $read = $stream.Read($buffer, 0, $buffer.Length)
        if ($read -le 0) { return $null }
        [void]$builder.Append([System.Text.Encoding]::ASCII.GetString($buffer, 0, $read))
        if ($builder.ToString().Contains("`r`n`r`n")) { return $builder.ToString() }
        if ($builder.Length -gt 65536) { return $null }
    }
}

function Send-Response($stream, [int]$status, [string]$reason, [string]$contentType, [byte[]]$body) {
    if ($null -eq $body) { $body = New-Object byte[] 0 }
    $head = "HTTP/1.1 $status $reason`r`n" +
            "Content-Type: $contentType`r`n" +
            "Content-Length: $($body.Length)`r`n" +
            "Cache-Control: no-store`r`n" +
            "Connection: close`r`n`r`n"
    $headBytes = [System.Text.Encoding]::ASCII.GetBytes($head)
    $stream.Write($headBytes, 0, $headBytes.Length)
    if ($body.Length -gt 0) { $stream.Write($body, 0, $body.Length) }
}

while ($true) {
    $client = $listener.AcceptTcpClient()
    try {
        $stream = $client.GetStream()
        $stream.ReadTimeout = 5000

        $head = Read-RequestHead $stream
        if (-not $head) { continue }

        $firstLine = ($head -split "`r`n")[0]
        $parts = $firstLine -split ' '
        if ($parts.Length -lt 2) {
            Send-Response $stream 400 'Bad Request' 'text/plain; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes('Bad Request'))
            continue
        }

        $method = $parts[0]
        $path = $parts[1]
        if ($path -match '^[a-z]+://') { $path = ([Uri]$path).AbsolutePath }
        $path = $path.Split('?')[0]
        $relative = [Uri]::UnescapeDataString($path).TrimStart('/')
        if ([string]::IsNullOrWhiteSpace($relative)) { $relative = 'index.html' }

        $full = [System.IO.Path]::GetFullPath((Join-Path $Root $relative))
        if (-not $full.StartsWith($Root, [StringComparison]::OrdinalIgnoreCase)) {
            Send-Response $stream 403 'Forbidden' 'text/plain; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes('403'))
            continue
        }

        if (Test-Path $full -PathType Container) { $full = Join-Path $full 'index.html' }

        if (-not (Test-Path $full -PathType Leaf)) {
            Send-Response $stream 404 'Not Found' 'text/plain; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes('404'))
            continue
        }

        $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
        $type = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' }
        $bytes = [System.IO.File]::ReadAllBytes($full)
        Send-Response $stream 200 'OK' $type $bytes
    }
    catch {
        try { Send-Response $stream 500 'Internal Server Error' 'text/plain; charset=utf-8' ([System.Text.Encoding]::UTF8.GetBytes('500')) } catch { }
    }
    finally {
        try { $client.Close() } catch { }
    }
}
