---
name: build
description: Use when building an agreed plan, and when switching finished work in.
---

# Build

Build only an agreed plan: its `Agreed:` line holds the person's words. If it does not, go back to `skills/plan/SKILL.md`.

## Before changing anything

- Read the project's `AGENTS.md` and the decisions that cover what you will touch. For the PC itself, read `rig.md`.
- If the kit's `LIVE` file exists, they are live. Touch nothing the stream uses. Work that the stream does not use may go on.
- Make the backup the plan names, and check you can read it back. A copy you have not opened is not a backup.

## Build beside what is live

Make the change in a copy wherever the app allows it: a duplicated scene collection, a saved profile, a new file beside the old one. The live setup stays as it was until a send.

Make the smallest change that does what the plan says. Something else you notice goes in your report, not in this change.

If the work turns out to need something the plan does not say, stop building. Change the plan, show the person, and get it agreed again.

## Prove it

Do what "How we will know it worked" in the plan says, on the real thing, and look at the result. Then fill in two lines of the plan's record:

- `Proof:` what you did and what you saw. If part of it cannot be seen without switching it in, say which part.
- `Undo:` exactly how to put it back, and where the backup is.

Commit the project folder. A change to the PC outside a project folder also gets its line in the kit's `changes.md`.

## Review

Ask for the review (`skills/review/SKILL.md`) and write its result on the `Review:` line.

**Full stop ends here.** Tell them what is built, where it sits, and that it is not switched in.

## Send

Only on full send.

1. Run `bin/gate` from the kit on the plan file. If it refuses, fix what it names. Never switch anything in around it.
2. Switch the work in.
3. Do the plan's checks again, on the live setup this time. If one fails, put it back with the `Undo:` steps first, then say what happened.
4. Write the date on the `Sent:` line and commit.

Report the way `core.md` says: what now works, the proof, the undo, and anything left for them.
