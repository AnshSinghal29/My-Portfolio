# ═══════════════════════════════════════════════════════════════
#  ANSH SINGHAL — Portfolio Local Dev Server
#  Usage: .\build.ps1
#         .\build.ps1 -Port 8080
# ═══════════════════════════════════════════════════════════════

param(
    [int]$Port = 3000
)

$Root = $PSScriptRoot

Write-Host ""
Write-Host "  ✦ Ansh Singhal — Portfolio" -ForegroundColor Cyan
Write-Host "  ─────────────────────────────────────" -ForegroundColor DarkGray
Write-Host "  Root : $Root" -ForegroundColor DarkGray
Write-Host "  Port : $Port" -ForegroundColor DarkGray
Write-Host ""

# ── Check if Node.js is available ──────────────────────────────
$nodeAvailable = $null -ne (Get-Command node -ErrorAction SilentlyContinue)

if ($nodeAvailable) {
    Write-Host "  ► Starting Node.js HTTP server on http://localhost:$Port" -ForegroundColor Green
    Write-Host "  ► Press Ctrl+C to stop" -ForegroundColor DarkGray
    Write-Host ""

    # Inline Node.js server — serves any file from $Root, with MIME types
    $serverScript = @"
const http = require('http');
const fs   = require('fs');
const path = require('path');
const root = String.raw``$Root``.replace(/\\/g, '/');

const mime = {
  '.html': 'text/html; charset=utf-8',
  '.css':  'text/css',
  '.js':   'application/javascript',
  '.json': 'application/json',
  '.png':  'image/png',
  '.jpg':  'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.gif':  'image/gif',
  '.svg':  'image/svg+xml',
  '.ico':  'image/x-icon',
  '.woff': 'font/woff',
  '.woff2':'font/woff2',
  '.ttf':  'font/ttf',
  '.txt':  'text/plain',
};

const server = http.createServer((req, res) => {
  let urlPath = req.url.split('?')[0];
  if (urlPath === '/') urlPath = '/index.html';

  const filePath = path.join(root, urlPath);

  fs.readFile(filePath, (err, data) => {
    if (err) {
      res.writeHead(404, { 'Content-Type': 'text/plain' });
      res.end('404 Not Found: ' + urlPath);
      return;
    }
    const ext = path.extname(filePath).toLowerCase();
    res.writeHead(200, { 'Content-Type': mime[ext] || 'application/octet-stream' });
    res.end(data);
  });
});

server.listen($Port, () => {
  console.log('  Server running at http://localhost:$Port');
});
"@

    node -e $serverScript

} else {
    # ── Fallback: Python ────────────────────────────────────────
    $pythonAvailable = $null -ne (Get-Command python -ErrorAction SilentlyContinue)

    if ($pythonAvailable) {
        Write-Host "  ► Starting Python HTTP server on http://localhost:$Port" -ForegroundColor Yellow
        Write-Host "  ► Press Ctrl+C to stop" -ForegroundColor DarkGray
        Write-Host ""
        Set-Location $Root
        python -m http.server $Port
    } else {
        Write-Host "  ✗ Neither Node.js nor Python found." -ForegroundColor Red
        Write-Host "    Install Node.js: https://nodejs.org" -ForegroundColor DarkGray
        Write-Host "    Or Python:       https://www.python.org/downloads" -ForegroundColor DarkGray
        exit 1
    }
}
