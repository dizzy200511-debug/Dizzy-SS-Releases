# Dizzy SS Tool installer. Run in PowerShell:
#   irm https://raw.githubusercontent.com/dizzy200511-debug/Dizzy-SS-Releases/main/install.ps1 | iex
#
# What it does, and nothing else, every time you run it:
#   1. Closes any running DizzySS.exe and deletes the old copies it left in your temp folder
#      (and the folder the old C# version used, %LOCALAPPDATA%\DizzySS).
#   2. Downloads DizzySS.exe from the NEWEST release, so you are always on the latest version.
#   3. Checks its SHA-256 against the .sha256 file published with the release. If it does not match,
#      the download is deleted and nothing is started.
#   4. Starts it as administrator (the Windows prompt asks you first).
# It does not install anything, does not touch your PowerShell profile, startup entries, scheduled tasks,
# Windows settings or antivirus exclusions, and leaves nothing running after you close the app.

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    $base = 'https://github.com/dizzy200511-debug/Dizzy-SS-Releases/releases/latest/download'

    # 1. old copies
    Get-Process -Name DizzySS -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Remove-Item (Join-Path $env:TEMP 'dz[0-9]*'), (Join-Path $env:LOCALAPPDATA 'DizzySS') -Recurse -Force -ErrorAction SilentlyContinue

    # 2. newest release, into a fresh folder so nothing stale or locked can get in the way
    $dir = Join-Path $env:TEMP ('dz' + (Get-Random))
    New-Item -ItemType Directory -Path $dir | Out-Null
    $exe = Join-Path $dir 'DizzySS.exe'
    Invoke-WebRequest -Uri "$base/DizzySS.exe" -OutFile $exe -UseBasicParsing

    # 3. integrity check
    $text = (Invoke-WebRequest -Uri "$base/DizzySS.exe.sha256" -UseBasicParsing).Content
    if ($text -is [byte[]]) { $text = [Text.Encoding]::ASCII.GetString($text) }
    $want = ($text.Trim() -split '\s+')[0].ToUpperInvariant()
    $got = (Get-FileHash -Path $exe -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($got -ne $want) {
        Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
        throw "The download does not match its published SHA-256. It was deleted and nothing was started."
    }

    # 4. start
    Write-Host "Dizzy SS Tool downloaded and verified (SHA-256 $($got.Substring(0,12))...). Starting it."
    Start-Process -FilePath $exe -Verb RunAs
}
