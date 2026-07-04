# Reproduce The Setup

## 1. Jailbreak

Use the current KindleModding guide for the exact firmware/model:

https://kindlemodding.org/

For this Kindle, WinterBreak2 was used successfully on firmware 5.16.2.1.1.

Do not blindly reuse old YouTube steps. Use them for context, then trust the current guide and current releases.

## 2. Hotfix

Install Universal Hotfix after the jailbreak.

Why: the hotfix preserves the jailbreak bridge after Kindle system behavior that would otherwise remove unauthorized changes.

## 3. Homebrew Launcher

Install KUAL/PEKI and MRPI.

Why: KUAL gives a visible launcher, MRPI handles install packages used by the Kindle homebrew ecosystem.

## 4. Disable OTA Updates

Install/run `renameotabin`.

Why: Amazon updates can remove or break jailbreak state and homebrew tools.

## 5. KOReader

Install the Kindle KOReader build matching your firmware/device generation.

For this Kindle, KOReader v2026.03 `kindlepw2` package was used.

## 6. Extras From This Repo

Mount the Kindle and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-extras.ps1 -KindleDrive F:
```

This installs:

- Monir Mode plugin.
- Custom Tetris plugin.
- Assistant plugin v1.11.
- Cleaner reader header/footer settings.
- Screensaver settings if you pass a local screensaver image.

Optional screensaver:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-extras.ps1 -KindleDrive F: -ScreensaverSource .\screensavers\my-offscreen.png
```

## 7. Configure AI

Groq:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure-groq.ps1 -KindleDrive F:
```

OpenAI:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure-openai.ps1 -KindleDrive F:
```

Restart KOReader after installing or configuring plugins.
