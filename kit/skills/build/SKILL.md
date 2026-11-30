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
4. **Build beside what is live** wherever the app allows it: a duplicated scene collection, a saved profile, a new file beside the old one. The live setup stays as it was until it is switched in. Where there is no way to build beside it, making the change is switching it in, and the rules under "Switch it in" apply before you make it.
5. **One thing at a time.** Change one thing, look, then the next.
6. **Decide.** Pick names, layout and which setting does it yourself, and list each pick with the option you did not take in the recap. Stop only for the stop list.

## When something is broken

- **See it fail first.** Make the fault happen yourself, or have the person show you, and note what you did and what you saw. If it will not happen for you, say so, and ask when it last happened and what was running. Do not change a setting to see whether that helps.
- **Ask what changed.** Look at the kit's `changes/`, the project's history, and the dated facts in `rig.md` against what the PC says now. An app update or a driver update is a change.
- **Test one thing at a time**, and put each test back before the next.
- **Say the cause in one sentence** and show what you saw that proves it. Then fix it, make the fault happen the same way again, and watch it not happen.

## Prove it

Do what the person would do to see it working, and look at the result. Prove it on the copy beside the live setup when there is one. Take a screenshot when it is something they would look at. Claim only what you saw, and name what you could not check. When it can only be seen working once it is switched in, say so: on full stop that part waits for them, and on full send the check right after switching in is the proof. A change you cannot see working at all is not ready: say so and ask.

## Write the undo down

Before any review and before anything is switched in:

- A change to the PC or to an app's settings gets its own file in the kit's `changes/`, written the way `changes/README.md` there says.
- Commit inside the folder with the kit's commit script, naming only the files you changed: `bash ~/kit/bin/commit "what changed" <file>...`. Other threads work in the same folders at the same time. It saves only your files, leaves theirs alone, and sends the commit to GitHub when the folder has a remote. Never `git add` or `git commit` there yourself. Look at what you name first: no backup goes in, and no copy of an app's settings.

## Review

Work bigger than a change that one step undoes gets one review by a second agent, the way `skills/review/SKILL.md` says, before it is called finished or switched in. A change that one step undoes gets none, and the recap says so.

If no second agent can start, or a finding is still disputed, stop and ask the person before anything is switched in.

## Switch it in

On full stop, leave it finished beside the live setup and tell them how it gets switched in. If it could not be built beside the live setup, stop before making it and say that making it is the switch-in.

On full send, or with neither word for a change that one step undoes: look for the `LIVE` file again, switch it in, and do the same check again on the live setup. If it fails, put it back with the undo first, then say what happened.

## Clean up

When it is done and seen working, remove what you made along the way in this task: test recordings, scratch files, trial copies of scenes or profiles that are not the finished one. Those are yours to remove without asking. Anything that was there before you started stays. Keep the backup the undo names. Say what you removed, what is still there and why.

A fact you found goes in `rig.md` or the project's notes, with the date. A choice someone would make again differently gets a decision (`decisions/README.md`).

## Send it

Last, send everything to GitHub. In every folder you saved in during this task, run `bash ~/kit/bin/commit --send` there and read its line. `SENT` means GitHub has all of it, on the branch you worked on. Any other line says what is in the way: do what it says, then run it again. If it still cannot be sent, the recap names the folder and why.

Then recap the way "Recap" in your instructions says.
