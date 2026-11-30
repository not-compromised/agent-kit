---
name: cull
description: Use when the person says cull, or when a write would take a file past its size limit.
---

# Cull

Instructions grow on their own and never shrink on their own. Culling is how this stays small enough to be read every time. Nothing is deleted: what is cut moves to the kit's `archive/` folder and can come back.

## What gets culled

- `core.md`, the master copy of the file loaded into every thread, and each project's `CLAUDE.md`: every line.
- `rig.md`: every fact.
- The longer notes a project file points to.

Decisions are never culled. A decision stays until a new one replaces it (`decisions/README.md`). The files in `changes/` are history and stay.

## Three questions for every line

1. **Is it still true?** For a fact about the PC, look at the PC and compare. Do not trust the date. A fact that changed is corrected and re-dated, not culled.
2. **Did it ever change what an agent did?** A line that states what any agent would do anyway is a candidate. So is a rule about something that no longer exists.
3. **Is it said twice?** Keep the copy in the right home and turn the other into a pointer, or cut it.

A line the person approved in their own words is never reworded. It stays or it goes, whole. The headings of the file loaded into every thread stay as they are written, because `bin/check` knows the file by them.

## Show before moving

Show the list: each line, which question it failed, and what you would do with it. Wait. Move only what they agree to. A yes to one line is not a yes to the rest.

## Moving

Put each cut line into a file at the same path under `archive/` in the kit, under a first line saying the date and the file it came from. Before changing `core.md`, copy the whole of it into `archive/` under today's date. Then run `bin/check` and commit with `bin/commit`, which also updates the copy threads load.

## Before writing anything new

Search `archive/` first. If the line was cut before, move it back instead of writing a new one, and tell the person it has come back.

## When a write would pass a limit

`bin/check` fails a file over its limit. Before the write, cull that file the way above, with the person. If they want everything kept, the answer is to move detail out into a file that is read only when needed and leave one pointer line, not to raise the limit. The numbers in `bin/limits` change only when the person says so.
