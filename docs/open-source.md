# Open Source Notes

The setup is built from open-source or community-distributed Kindle homebrew projects. This repo only commits our glue code and documentation.

## Installed Or Used

| Thing | Purpose | Upstream | License note |
| --- | --- | --- | --- |
| KOReader | Main reader | https://github.com/koreader/koreader | AGPL-3.0, confirmed by local `COPYING` file |
| Assistant plugin | AI in KOReader | https://github.com/omer-faruq/assistant.koplugin | GPL-3.0 |
| Tetris plugin | Custom game in KOReader | This repo | MIT for our code; runs inside KOReader's plugin system |
| Groq API | Optional AI provider | https://console.groq.com/docs/openai | Service API, not bundled code |
| WinterBreak2 | Browser jailbreak path | https://github.com/KindleModding/Winterbreak2 | Check upstream before redistributing |
| Universal Hotfix | Jailbreak persistence | https://github.com/KindleModding/Hotfix | Community source; includes GPL components |
| KUAL/PEKI | Launcher | https://github.com/KindleTweaks/PEKI | Check upstream before redistributing |
| MRPI | Package installer | MobileRead/Kindle homebrew community | Check upstream before redistributing |
| renameotabin | OTA blocker | KindleModding/Kindle homebrew community | Check upstream before redistributing |

## Why This Repo Does Not Vendor Zips

The lazy and safer path is to download from upstream releases at install time:

- Users get the latest intended package from the maintainer.
- This repo avoids mixing incompatible licenses.
- The repo stays small.
- No accidental redistribution of jailbreak binaries, books, or private data.

## GPL-Derived Override

`koreader/overrides/assistant.koplugin/api_handlers/groq.lua` is a small modified copy of Assistant's Groq handler. Treat that file as GPL-3.0-derived, matching the upstream Assistant plugin.
