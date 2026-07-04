# What Happened, In Plain English

## The Goal

The Kindle started as a locked-down Amazon reader. We turned it into a small e-ink reading computer:

- custom launcher
- KOReader
- custom sleep image
- AI reader powered by Groq
- simple games
- OTA-update blocking
- repo/docs so the setup is repeatable

## The Jailbreak

Kindles normally only run Amazon-approved software. The jailbreak adds developer keys and flags that let homebrew packages run.

For this Kindle, the firmware was `5.16.2.1.1`, so we used WinterBreak2. The filler file was temporary: it filled most free space so the exploit path behaved correctly. After the jailbreak worked, we deleted the filler and exploit files.

## The Hotfix

The hotfix keeps the jailbreak usable after Kindle restarts and normal system cleanup. Without it, a jailbreak can appear to work once and then disappear later.

## KUAL, PEKI, And MRPI

KUAL/PEKI gives you a visible launcher on the Kindle.

MRPI installs Kindle homebrew packages.

Think of them like:

- jailbreak = permission to run homebrew
- hotfix = keeps the permission alive
- KUAL/PEKI = the app menu
- MRPI = installer for homebrew packages

## KOReader

KOReader is the main reader app we installed. It can read more formats than the stock Kindle reader and supports plugins.

We changed KOReader so it feels less random:

- opens to `/mnt/us/Books`
- uses a cleaner top bar
- has bigger footer progress text
- uses a custom centered sleep image

## AI Reader

The AI is not a normal ChatGPT login app. Kindle's browser is too old for modern ChatGPT login, and storing a ChatGPT session on a jailbroken device is a bad idea.

Instead, we installed KOReader's Assistant plugin and configured it with Groq API keys.

What it does:

- asks general questions
- answers about highlighted text
- summarizes/explains text
- streams responses
- rotates through several Groq keys on new requests

The current personality prompt is:

```text
You are Kindle, a warm and concise reading companion. Answer directly; do not introduce yourself unless asked.
```

## Games

Sudoku was installed as a real KOReader plugin.

Because Sudoku is not fun for everyone, we also added tiny built-in games to the Monir plugin:

- Snake
- Tic Tac Toe

They use KOReader's own button dialog UI, so there is no extra game engine to install.

## Launch Paths

From KUAL:

- `Monir Apps > Ask Kindle AI`
- `Monir Apps > Snake`
- `Monir Apps > Tic Tac Toe`
- `Monir Apps > Sudoku`
- `Monir Apps > KOReader Shelf`

Inside KOReader:

- top edge menu
- wrench / Tools
- `Ask Kindle AI`
- `Snake`
- `Tic Tac Toe`
- `Sudoku`
- `Monir Mode`

## Why The Repo Exists

The repo is not a dump of secret keys or copyrighted files. It is a repeatable guide:

- scripts
- plugin patches
- KUAL launcher
- docs
- links to upstream open-source releases

Secrets stay on the Kindle only.

