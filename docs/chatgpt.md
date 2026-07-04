# AI Reader On Kindle

## Why Not A Normal ChatGPT Login App?

The nice version would be: open a Kindle app, log in with the same ChatGPT account, and use ChatGPT like a phone app.

That is not the reliable path on this Kindle:

- Kindle's built-in browser is old and modern ChatGPT web login is heavy on JavaScript, cookies, and current web platform behavior.
- A third-party Kindle homebrew app cannot safely reuse your ChatGPT web/app login session.
- Storing a ChatGPT account password or browser session token on the Kindle would be a bad security trade.

## What Works

Use the KOReader Assistant plugin with a Groq or OpenAI API key.

That gives:

- Ask questions about highlighted text.
- Summaries and explanations.
- Translation-style prompts.
- Book-level prompts from inside KOReader.

## Groq Setup

Groq is the better default for this Kindle because the Assistant plugin can use OpenAI-compatible APIs, and Groq exposes one.

1. Create a Groq API key in the Groq console.
2. Mount the Kindle over USB.
3. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure-groq.ps1 -KindleDrive F:
```

Paste one or more Groq keys into the hidden prompt, separated by spaces or commas.

The default model in the script is `llama-3.3-70b-versatile`, matching the Assistant plugin's Groq sample. Change it with:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure-groq.ps1 -KindleDrive F: -Model "your-groq-model"
```

## OpenAI Setup

1. Create an OpenAI API key from the OpenAI developer platform.
2. Mount the Kindle over USB.
3. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\configure-openai.ps1 -KindleDrive F:
```

Either key is stored in:

```text
F:\koreader\plugins\assistant.koplugin\configuration.lua
```

That file is plaintext because KOReader has to read it. Do not commit it.

## Key Rotation And Personality

The Groq handler in this repo rotates to a different key on each new request while keeping streaming on.

If a streaming answer gets stuck because the current key is drained, ask again. The next request starts from scratch with the next key.

The system prompt is intentionally short and does not force a greeting:

```text
You are Kindle, a warm and concise reading companion. Answer directly; do not introduce yourself unless asked.
```

## Experimental ChatGPT Web Route

There are old KUAL web-launcher projects that can open web apps in a Kindle browser shell. They are fine for simple pages. ChatGPT is probably too modern for this 2018-ish Kindle browser, so this repo documents that as experimental instead of pretending it is a real app.
