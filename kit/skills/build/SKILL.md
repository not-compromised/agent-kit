---
name: build
description: Use when changing anything on the PC or in a project, or when something is broken, wrong or worse than it was.
---

# Build

Any change, start to finish: look, back up, make it, prove it, clean up, recap.

## Start

1. Read the project's `CLAUDE.md` and the decisions that cover what you will touch. For the PC itself, read `rig.md`.
2. If the kit's `LIVE` file exists, they are live. Look, but change nothing. For a fault, give them the quickest safe way round it that they can do by hand, and fix it afterwards.
3. Start from what they asked and what is already decided. Find facts yourself. Use `skills/grilling/SKILL.md` only when a decision is theirs to make and still open.
4. Back up what you will change into the kit's `backups/` folder and open the copy. A copy you have not opened is not a backup.

## How to build

1. **The smallest change that works.** Something else you notice goes in the recap, not in this change.
2. **Take away before you add.** Prefer the fix that removes a filter, a source or a setting over one that adds another on top.
3. **Fix the cause.** Follow the fault back to the first place it goes wrong. A second setting that hides the first is not a fix.
4. **Build beside what is live** wherever the app allows it: a duplicated scene collection, a saved profile, a new file beside the old one. The live setup stays as it was until it is switched in.
5. **One thing at a time.** Change one thing, look, then the next.
6. **Decide.** Pick names, layout and which setting does it yourself, and list each pick with the option you did not take in the recap. Stop only for the stop list.

## When something is broken

- **See it fail first.** Make the fault happen yourself, or have the person show you, and note what you did and what you saw. If it will not happen for you, say so, and ask when it last happened and what was running. Do not change a setting to see whether that helps.
- **Ask what changed.** Look at `changes.md`, the project's history, and the dated facts in `rig.md` against what the PC says now. An app update or a driver update is a change.
- **Test one thing at a time**, and put each test back before the next.
- **Say the cause in one sentence** and show what you saw that proves it. Then fix it, make the fault happen the same way again, and watch it not happen.

## Prove it

Do what the person would do to see it working, on the real thing, and look at the result. Take a screenshot when it is something they would look at. Claim only what you saw, and name what you could not check. A change you cannot see working is not ready: say so and ask.

## Review

When the change reaches what viewers see or hear, or one step does not undo it, have a second agent check it the way `skills/review/SKILL.md` says. A small change that one step undoes gets none, and the recap says so.

## Switch it in

On full stop, leave it finished beside the live setup and tell them how it gets switched in.

On full send, or for a small change with neither word: look for the `LIVE` file again, switch it in, and do the same check again on the live setup. If it fails, put it back with the undo first, then say what happened.

## Write it down

- A change to the PC or to an app's settings gets its line in the kit's `changes.md`: the date, what changed, the backup, how to undo it.
- Commit the project folder. Look at what the commit holds first: no backup goes in, and no copy of an app's settings.
- A fact you found goes in `rig.md` or the project's notes, with the date. A choice someone would make again differently gets a decision (`decisions/README.md`).

## Clean up

When it is done and seen working, remove what you made along the way: test recordings, scratch files, trial copies of scenes or profiles that are not the finished one. Keep the backup the undo names. Say what you removed, what is still there and why.

Then recap the way "Recap" in your instructions says.
