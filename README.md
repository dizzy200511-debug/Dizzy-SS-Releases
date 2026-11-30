# Dizzy SS Tool

Download page for **Dizzy SS Tool**, the screenshare scanner used by Dizzy's Minecraft network.
This repo only holds signed releases. The source code is private.

## Install or update

Open **PowerShell** (Start menu → type PowerShell → Enter) and paste:

```powershell
irm https://raw.githubusercontent.com/dizzy200511-debug/Dizzy-SS-Releases/main/install.ps1 | iex
```

The installer is short and readable: [install.ps1](install.ps1). It:

1. downloads `latest.json` and checks its signature against the Dizzy SS release key,
2. downloads `DizzySS.exe` from the latest release and checks its SHA-256 against the signed `latest.json`,
3. saves it to `%LOCALAPPDATA%\DizzySS\DizzySS.exe` and starts it.

It never runs anything that fails a check, and it doesn't change Windows settings or antivirus exclusions.

## Using it

The tool stays locked until you enter the one-time code a staff member gives you in the call.
The scan only reads from your PC (nothing is changed or deleted) and takes under a minute.
You see the same report staff see.

## Files

| File | What |
|---|---|
| `install.ps1` | The installer above |
| `latest.json` + `.sig` | Newest version, download address and SHA-256, signed |
| `rules/rules.json` + `.sig` | Scan rules, signed (the app fetches these when it opens) |
| `rules/signatures.json` + `.sig` | Detection signatures, signed |
