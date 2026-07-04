# What Changed

## Jailbreak And Base Tools

1. Identified the Kindle as a 5.16.2.1.1 device from `system/version.txt`.
2. Used WinterBreak2 because this firmware was in the supported range for that path.
3. Used a temporary filler file to leave about 80 MB free, which helped the jailbreak trigger.
4. Removed the filler and jailbreak payload after success.
5. Installed Universal Hotfix so the jailbreak survives normal system behavior better.
6. Installed KUAL/PEKI and MRPI so homebrew tools can be launched from the Kindle.
7. Installed `renameotabin` to block OTA update binaries.

## KOReader

Installed KOReader v2026.03 and set it as the main reader surface.

Changed the reader config so KOReader opens to a proper shelf:

- `home_dir = "/mnt/us/Books"`
- `lastdir = "/mnt/us/Books"`
- `lock_home_folder = true`
- `start_with = "filemanager"`

Why: opening directly into a random book felt broken. A clean shelf feels closer to the native Kindle home flow.

## Reader UI

Simplified the top header:

- Kept title, clock, battery, battery percent, and reading percent.
- Removed author, page number, page count, and chapter marks.

Made the footer less tiny:

- Bold footer text.
- Font size 16.
- Wider progress bar.
- Removed the default `KOReader` custom footer label.

Why: the top bar was noisy. The useful bits are "what book am I in, what time is it, how much battery, how far am I."

## Monir Mode

Added a small KOReader plugin:

- Ask Kindle AI
- Tetris
- Books shelf
- Exit KOReader
- Native Kindle documents
- Help, I'm stuck

Why: the default KOReader menus are powerful but annoying. This gives one obvious AI app, one proper game shortcut, and one escape hatch.

Added a KUAL extension:

- `KUAL > Monir Apps > Ask Kindle AI`
- `KUAL > Monir Apps > Tetris`
- `KUAL > Monir Apps > KOReader Shelf`

Why: this gives an app-launcher style path from the Kindle library/KUAL screen, not just hidden KOReader menus.

## Off-Screen Image

Generated a clean 600x800 grayscale image:

- Plain light background.
- Dark artwork centered.
- No gradient/photo vignette.

Why: the first version kept the source photo gradient and looked off on e-ink.

The actual image is not committed here because it came from a user-provided character image. The script is committed so the same transformation can be repeated from a local input.

## AI And Tetris

Installed:

- `assistant.koplugin` v1.11 for AI reading help.
- Custom `tetris.koplugin` for a real falling-block game.

Why: the early tiny dialog games felt cheap. The replacement uses KOReader's full-screen widget/drawing system, so it has a real board, score, line counter, next-piece indicator, pause/new/close buttons, rotate/drop controls, and automatic falling ticks.

## Groq Rotation

Patched Assistant's Groq handler so it can read `api_keys = { ... }`.

- Streaming stays on.
- Each new request uses the next key.
- If a streaming answer gets stuck, retrying starts fresh with another key.
- Non-streaming failures can try the next key immediately.

Why: Groq keys can hit rate or quota limits. Rotating per request is simpler and less fragile than trying to rescue a half-open streaming response.

## Kindle Personality

Added a short system prompt:

```text
You are Kindle, a warm and concise reading companion. Answer directly; do not introduce yourself unless asked.
```

Why: gives the AI reader a little identity without making it introduce itself every answer.

## Chat Display Cleanup

Patched the Assistant display text so Ask Kindle AI no longer shows raw `User:` / `Assistant:` transcript headings. User messages are shown as a simple quoted prompt, followed by the answer, which feels more like a normal chatbot.

The Groq provider no longer adds a duplicate provider-level system prompt. The hidden personality prompt stays in Assistant's normal `features.system_prompt`, and the viewer strips that exact instruction if a model ever echoes it.

Book context is capped to avoid burning Groq limits:

- `max_text_length_for_analysis = 3500`
- `max_page_size_for_analysis = 8`
