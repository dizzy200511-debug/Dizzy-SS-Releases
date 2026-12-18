# Dizzy SS Tool

Download page for **Dizzy SS Tool**, the screenshare tool used by Dizzy's Minecraft network.
This repo only holds releases. The source code is private.

## Run the newest version

Open **PowerShell** (Start menu, type PowerShell, Enter) and paste:

```powershell
irm https://raw.githubusercontent.com/dizzy200511-debug/Dizzy-SS-Releases/main/install.ps1|iex
```

The script is short and readable: [install.ps1](install.ps1). Every time you run it, it:

1. closes any running copy and deletes the old ones from your temp folder,
2. downloads `DizzySS.exe` from the **newest** release,
3. checks its SHA-256 against the `.sha256` file published with the release (and deletes it if it does not match),
4. starts it as administrator (Windows asks you first).

It installs nothing, and does not touch your PowerShell profile, startup entries, scheduled tasks, Windows settings or antivirus exclusions.

## Using it

Open the **Dizzy's Tools** tab and click a check to run it, or press **Run all checks**.
Everything only reads from your PC: nothing is changed or deleted. Staff look at the same results you do.
