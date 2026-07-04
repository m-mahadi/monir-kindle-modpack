# Monir Kindle Modpack

Personal notes, scripts, and small KOReader customizations for Monir's jailbroken Kindle.

This repo does not mirror jailbreak binaries, books, API keys, or copyrighted images. It stores the reproducible glue we own and points to upstream open-source projects for the rest.

## What This Kindle Has

- Device seen over USB as `F:` with firmware `Kindle 5.16.2.1.1`.
- Jailbreak: WinterBreak2 was used, then removed from the Kindle storage after success.
- Persistence: Universal Hotfix was installed.
- Launcher stack: KUAL/PEKI and MRPI.
- OTA blocker: `renameotabin` KUAL extension.
- Reader: KOReader v2026.03 Kindle build.
- AI: KOReader `assistant.koplugin` v1.11 installed, ready for Groq or OpenAI API config.
- Game: custom KOReader `tetris.koplugin`, drawn with KOReader UI widgets for a proper e-ink game screen.
- Custom: `monirmode.koplugin`, cleaner reader header/footer settings, and a centered off-screen image.
- Shortcuts: `Monir Mode > Ask Kindle AI` and `Monir Mode > Tetris`.
- KUAL launcher: `KUAL > Monir Apps > Ask Kindle AI`, `Tetris`, and `KOReader Shelf`.

## Fast Reapply

After KOReader is already installed and the Kindle is mounted:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-extras.ps1 -KindleDrive F:
```

Optional, to configure Groq for the Assistant plugin:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure-groq.ps1 -KindleDrive F:
```

Optional, to configure OpenAI instead:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure-openai.ps1 -KindleDrive F:
```

These ask for an API key. A normal ChatGPT login/subscription is not the same thing as an API key.

You can paste multiple Groq keys into the hidden prompt. The Kindle config rotates keys on each new request; if a streaming answer gets stuck, ask again and the next key is used.

## Repo Layout

- `docs/what-changed.md`: exact changes made and why.
- `docs/reproduce.md`: full reinstall flow.
- `docs/chatgpt.md`: why account-login ChatGPT is not the reliable Kindle path.
- `docs/open-source.md`: upstream projects and licenses.
- `koreader/plugins/monirmode.koplugin`: small custom KOReader menu.
- `koreader/plugins/tetris.koplugin`: touch-friendly falling-block game for KOReader.
- `koreader/overrides/assistant.koplugin/api_handlers/groq.lua`: patched Groq handler for multi-key rotation.
- `koreader/settings/settings.reader.lua.snippet`: settings we changed.
- `kual/monirapps`: KUAL app-style launcher entries.
- `scripts/install-extras.ps1`: installs our plugins, AI plugin, launcher, and settings.
- `scripts/configure-groq.ps1`: writes Assistant's Groq config after prompting for one or more keys.
- `scripts/configure-openai.ps1`: writes Assistant's OpenAI config after prompting for a key.
- `scripts/make-centered-screensaver.py`: turns a local image into a centered 600x800 e-ink screensaver.

## Publish

GitHub CLI is installed on this machine, but it still needs authentication before the repo can be pushed:

```powershell
gh auth login -h github.com -p https -w
gh repo create monir-kindle-modpack --public --source . --push
```
