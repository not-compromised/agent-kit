---
name: cull
description: Use when the person says cull, when a write would take a file past its size limit, or before changing core.md or any of the kit's instructions.
---

# Cull

Instructions grow on their own and never shrink on their own. Nothing is deleted: what is cut moves to the kit's `archive/` and can come back.

## Changing the instructions

- A rule for how to work with the person goes in `core.md`, only with their yes to the exact words. Change `~/kit/core.md`, never the copy in `~/.claude`, and copy the whole of it into `archive/` under today's date first.
- Add only a line that changes what an agent does. Search `archive/` first: if the line was cut before, move it back and tell the person.
- One home for each rule. Elsewhere, point to it.
- A rule broken twice gets a check, not louder words.

## What gets culled

Every line of `core.md` and of each project's `CLAUDE.md`, every fact in `rig.md`, and the longer notes a project file points to. Never decisions, which stay until a new one replaces them (`decisions/README.md`), or the files in `changes/`, which are history.

Ask of every line:

1. **Is it still true?** Check a fact about the PC against the PC, not its date. One that changed is corrected and re-dated, not culled.
2. **Did it ever change what an agent did?** What any agent would do anyway, or a rule about something gone, is a candidate.
3. **Is it said twice?** Keep the copy in the right home and cut the other or make it a pointer.

A line the person approved in their own words stays or goes whole, never reworded. The headings of `core.md` stay as written, because `bin/check` knows the file by them.

## Show, then move

Show each line, which question it failed and what you would do with it. Wait, and move only what they agree to. A yes to one line is not a yes to the rest.

Put each cut line into a file at the same path under `archive/`, under a first line saying the date and the file it came from. Then run `bin/check` and save with `bin/commit`, which also updates the copy threads load.

## When a write would pass a limit

Cull that file first, with the person. If they want everything kept, move detail into a file read only when needed and leave one pointer line. The numbers in `bin/limits` change only when the person says so.
