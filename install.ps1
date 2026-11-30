# Dizzy SS Tool installer. Run in PowerShell:
#   irm https://raw.githubusercontent.com/dizzy200511-debug/Dizzy-SS-Releases/main/install.ps1 | iex
#
# What it does, and nothing else:
#   1. Downloads latest.json and checks its signature against the release key below.
#   2. Downloads DizzySS.exe and checks its SHA-256 against the signed latest.json.
#   3. Saves it to %LOCALAPPDATA%\DizzySS\DizzySS.exe and starts it.
# It never runs anything that fails a check, changes no settings and adds no antivirus exclusions.

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = 'dizzy200511-debug/Dizzy-SS-Releases'
$KeyX = 'XeEisvB5L9fW0MV9nQTEpWARm8uQYYLsARg/HvCwXwI='
$KeyY = '/53y41cmVtsj9tEI5exc+vqgta1ZfmDhTTYnWcXAw6M='

function Write-Step($text) { Write-Host "  $text" -ForegroundColor Magenta }

function Test-DizzySignature([string]$Kind, [byte[]]$Content, [string]$SignatureB64) {
    $params = New-Object System.Security.Cryptography.ECParameters
    $params.Curve = [System.Security.Cryptography.ECCurve+NamedCurves]::nistP256
    $q = New-Object System.Security.Cryptography.ECPoint
    $q.X = [Convert]::FromBase64String($KeyX)
    $q.Y = [Convert]::FromBase64String($KeyY)
    $params.Q = $q
    $ec = [System.Security.Cryptography.ECDsa]::Create($params)
    try {
        $head = [Text.Encoding]::UTF8.GetBytes("DZSS1`n$Kind`n")
        $data = New-Object byte[] ($head.Length + $Content.Length)
        [Array]::Copy($head, 0, $data, 0, $head.Length)
        [Array]::Copy($Content, 0, $data, $head.Length, $Content.Length)
        return $ec.VerifyData($data, [Convert]::FromBase64String($SignatureB64.Trim()),
            [System.Security.Cryptography.HashAlgorithmName]::SHA256)
    } finally { $ec.Dispose() }
}

Write-Host ""
Write-Host "  DIZZY SS TOOL" -ForegroundColor White
Write-Host ""

$web = New-Object Net.WebClient
$web.Headers['User-Agent'] = 'DizzySS-Installer'
$raw = "https://raw.githubusercontent.com/$Repo/main"

Write-Step "Checking the latest version..."
$manifestBytes = $web.DownloadData("$raw/latest.json")
$manifestSig = $web.DownloadString("$raw/latest.json.sig")
if (-not (Test-DizzySignature 'latest' $manifestBytes $manifestSig)) {
    throw "The release information is not signed by Dizzy SS. Nothing was installed."
}
$manifest = [Text.Encoding]::UTF8.GetString($manifestBytes) | ConvertFrom-Json
if (-not $manifest.exeUrl.StartsWith('https://')) { throw "Bad download address. Nothing was installed." }

$dir = Join-Path $env:LOCALAPPDATA 'DizzySS'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$target = Join-Path $dir 'DizzySS.exe'
$download = Join-Path $dir 'DizzySS.download'

Write-Step "Downloading version $($manifest.version)..."
$web.DownloadFile($manifest.exeUrl, $download)

$hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $download).Hash
if ($hash -ne $manifest.sha256.ToUpperInvariant()) {
    Remove-Item -LiteralPath $download -Force
    throw "The download didn't match its signed checksum, so it was deleted. Try again."
}
Write-Step "Signature and checksum OK."

Get-Process -Name 'DizzySS' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $target } | Stop-Process -Force
Move-Item -LiteralPath $download -Destination $target -Force

Write-Step "Starting Dizzy SS Tool..."
Start-Process -FilePath $target
Write-Host ""
