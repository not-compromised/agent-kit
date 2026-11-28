---
name: build
description: Use when building an agreed plan, and when switching finished work in.
---

# Build

Build only an agreed plan: its `Agreed:` line holds the person's words. If it does not, go back to `skills/plan/SKILL.md`.

## Before changing anything

- Read the project's `CLAUDE.md` and the decisions that cover what you will touch. For the PC itself, read `rig.md`.
- If the kit's `LIVE` file exists, they are live. Build nothing: stop and say so. Designing and planning can go on.
- Make the backup the plan names, in the kit's `backups/` folder, and check you can read it back. A copy you have not opened is not a backup.

## Build beside what is live

Make the change in a copy wherever the app allows it: a duplicated scene collection, a saved profile, a new file beside the old one. The live setup stays as it was until a send.

Make the smallest change that does what the plan says. Something else you notice goes in your report, not in this change.

If the work turns out to need something the plan does not say, stop building. Change the plan, show the person, and get it agreed again.

## Prove it

Do what "How we will know it worked" in the plan says, on the real thing, and look at the result. Take a screenshot when it is something the person would look at. Then fill in two lines of the plan's record:

- `Proof:` what you did and what you saw. If part of it cannot be seen without switching it in, say which part. If none of it can, leave the line at "(not yet)" and stop: tell the person it is made but not proved. The gate refuses it, and that is right. Seeing it work then takes a trial switch-in with the person watching, which is a change to the plan: write it in, get it agreed, and put on the line what was seen in the trial.
- `Undo:` exactly how to put it back, and where the backup is.

Commit the project folder. Look at what the commit holds first: no backup goes in, and no copy of an app's settings, which can hold a stream key. A change to the PC outside a project folder also gets its line in the kit's `changes.md`.

## Review

Ask for the review (`skills/review/SKILL.md`) and write its result on the `Review:` line.

Then run `bin/gate` from the kit on the plan file. If it refuses, fix what it names before you say the work is built.

**Full stop ends here.** Tell them what is built, where it sits, and that it is not switched in.

## Send

Only on full send.

1. Run `bin/gate` again. If it refuses, fix what it names. Never switch anything in around it.
2. Switch the work in.
3. Do the plan's checks again, on the live setup this time. If one fails, put it back with the `Undo:` steps first, then say what happened.
4. Write the date on the `Sent:` line and commit.

Report the way "How to report" in your instructions says: what now works, the proof, the undo, and anything left for them.
