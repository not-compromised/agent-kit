---
name: stream-project
description: Use when setting up the person's stream as a project, usually straight after setup.
---

# The stream project

The stream is the person's first project. Setup already found the facts. This gathers everything about the stream into one organised place, so later threads start from it and do not look it all up again. It is `skills/new-project/SKILL.md` with the looking done first. It changes nothing in any app.

## Look

Read `rig.md`, then look at the streaming app itself without changing it:

- its profiles and scene collections: each scene, and the sources in it;
- the output: resolution, frame rate, encoder, bitrate, and where recordings go;
- the sound: each source, its filters, and where it is sent;
- what viewers see that lives outside the app: alerts, overlays and chat bots, and the service each comes from;
- the platform or platforms it streams to.

Never open, copy or quote the file that holds the stream key. In OBS that is the file service.json in the profile folder. Read names and settings, never logins.

## Ask

One at a time, recommendation first, and only what looking cannot answer:

1. **When do you stream?** The days go in the project file, because updates and restarts wait on those days.
2. **What must viewers never see or hear?**
3. **How do you check a change to the stream?** A test recording, a private test stream, or watching the last one back.
4. **What annoys you about the stream today?** Take the whole list. Fix nothing now.

## Make the project

Draft the project file in the chat and wait for a yes. Then make a folder called stream in their home folder, unless they name another place, and fill it:

- `CLAUDE.md`: what the stream is and who sees it, the stream days, what viewers must never see or hear, how they check a change, and one "before this, read that" line for each note below. Keep it short: it is loaded into every thread in the project.
- a note called scenes: every scene and its sources, as found.
- a note called output and sound: the output settings, and how each sound gets to the stream. The path through the PC stays in `rig.md` in the kit. Point to it and do not copy it.
- a note called viewers: alerts, overlays and bots, the service each comes from, and where each is set up.
- a note called wishlist: what annoys them, in their words, one line each. A line becomes a plan when they pick it.
- `decisions/`: one file for each choice they explained while you asked, such as why a bitrate or a filter is set the way it is.
- `plans/`, empty.

The notes go in a folder called notes. Every fact in one carries today's date, and what you could not read is "not checked".

Finish the way `skills/new-project/SKILL.md` says under "Make the place" and "List it and check": make the folder a git repository, add it to T3 as a project, add its line to `projects.md`, run `bin/check`, and commit both folders.

## Hand it over

Show them the project file and the wishlist. Tell them the stream has its own project in T3 now, and that work on it starts from a thread there.

Offer the first thing on the wishlist, in a new thread. Tell them it uses a fair share of a day's allowance on a small plan, because a second agent reviews the work, so another day is fine.
