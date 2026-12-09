---
name: apple-notes
description: "MUST USE whenever the user refers to something they wrote down, noted, jotted, or keeps in Apple Notes: daily notes, 1-on-1 notes, meeting notes, TODOs, project notes, handwritten iPad notes, or 'my notes on X'. Read-only search over the local Apple Notes library with the `apple-notes` CLI (search, show, list, folders). Includes text recognised from handwriting (Apple Pencil pages), OCR from images, and link titles. Cannot create or edit notes. Triggers: 'apple notes', 'my notes', 'in my notes', 'I noted', 'I wrote down', 'daily note', 'daily notes', 'what did I write', '1 on 1 notes', 'meeting notes', 'notes app', 'check my notes', 'search my notes'."
---

# Apple Notes (read-only)

`apple-notes` (on PATH, source in `scripts/apple-notes`) reads the Notes database directly. It never writes to it and it can't create or edit notes. If the user asks for a change, tell them to make it in Notes.

## Commands

```bash
apple-notes search <term>...              # every term must match (case-insensitive), ranked: title hits > body hits > recency
apple-notes search --any foo bar          # match any term instead
apple-notes search -E 'mm ?2|mirrormaker' # regex terms
apple-notes search -f Daily --since 2026-11-01 standup   # filter by folder (exact name) and modified date
apple-notes show <id|title>               # full text of one note; a title can be partial
apple-notes list -f Daily -n 10           # most recently modified first
apple-notes folders                       # folder names and counts
```

Add `--json` to `search`, `list` or `show` for structured output. `search` and `list` return id, title, folder, created, modified and score, plus a snippet for search.

## How to search well

- Run `search` first, then `show <id>` on the best hits. Snippets are cut short, so don't answer from them alone.
- Keep searches to one or two distinctive words. Every term must match, so long phrases miss notes. Widen with `--any` or a regex if nothing comes back.
- Handwritten notes come from recognition, so they contain misreadings (e.g. `MM 2` for MM2, odd capitals, `is` for a bullet). Try spelling variants, or switch to a regex like `-E 'mm ?2'`.
- The **Daily** folder has one note per day, titled `YYYY-MM-DD` and mostly handwritten. For "what did I do on/around <date>", use `show 2026-11-26` or `list -f Daily --since <date>`.
- `show` with a title that matches several notes exits with code 2 and lists the candidate ids. Pick one and rerun.

## What the output contains

- Attachments are inlined where they appear in the note: `[handwriting: …]`, `[image: …]` (OCR text), `[table: …]` (only a short summary), `[link: title url]`, `[drawing]`. `[attachment]` means no text is stored for it.
- Some handwritten pages haven't been recognised by Notes yet and show as `[handwriting]` with no text. That isn't an error.
- Locked notes show `[locked note]`. Recently Deleted is excluded.

## Errors

`cannot read … Grant the terminal Full Disk Access` means the app running the agent needs Full Disk Access (System Settings → Privacy & Security → Full Disk Access). Tell the user. Don't try to work around it with AppleScript.

## Privacy

These are the user's personal and work notes. Quote only what the question needs, and don't copy note content into commits, PRs, tickets or other external places unless the user asks for it.
