# Windows 11 Debloat — Light Gaming Edition

PowerShell scripts to debloat Windows 11 for **light gaming**, with **Xbox Game Pass compatibility preserved**.

## Scripts

| Script | What it does |
|---|---|
| `debloat.ps1` | Removes bloatware, disables telemetry, stops unnecessary services, cleans startup, applies privacy/Explorer tweaks, enables gaming optimizations, disables scheduled tasks |
| `restore.ps1` | Reverses every change made by `debloat.ps1` |

## Usage

1. **Right-click → Run with PowerShell** (as Administrator), or:

```powershell
.\debloat.ps1   # Apply debloat
.\restore.ps1   # Undo everything
```

Both scripts require **Administrator** privileges (enforced via `#Requires -RunAsAdministrator`).

## What's preserved

- Xbox services (`XboxGipSvc`, `XboxNetApiSvc`, `XblAuthManager`, `XblGameSave`, `XblGameSaveMonitor`)
- Game Bar (needed for Game Pass overlay)
- Microsoft Store apps can be reinstalled if needed

## What `debloat.ps1` changes

1. **Bloatware removal** — Cortana, News, Weather, Solitaire, Teams (personal), Clipchamp, Copilot, Edge, Outlook, CapCut, Facebook, Spotify + many more
2. **Telemetry & tracking** — Set to minimum, advertising ID off, activity history off, feedback off, inking/typing collection off
3. **Services** — Disables DiagTrack, Diagnostic Hub, DPS, Fax, Windows Insider, Retail Demo
4. **Startup** — Disables OneDrive, Edge, Spotify/Discord/Epic/Steam auto-start
5. **Privacy & Explorer** — Cortana off, search suggestions off, suggested content off, lock-screen tips off, Explorer opens to "This PC", shows file extensions and hidden files
6. **Gaming** — Enables Hardware-Accelerated GPU Scheduling, Game Mode, disables background apps, disables Game DVR (reduces input lag). Optional mouse acceleration disable (commented out).
7. **Scheduled tasks** — Disables CEIP, disk diagnostics, maps, feedback, error reporting, compatibility appraiser tasks

## Notes

- **No state is saved** — the restore script resets to Windows defaults, not your previous custom settings
- Some removed apps (Edge, CapCut, Facebook, Spotify) **cannot be reinstalled** by `restore.ps1` — get them from the Microsoft Store
- A **restart is recommended** after running either script
