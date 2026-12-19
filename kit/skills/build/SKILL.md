---
name: build
description: Use when changing anything on the PC or in a project, building or fixing an app, or when something is broken, wrong or worse than it was.
---

# Build

Any change, start to finish: look, back up, make it, prove it, clean up, recap.

## Start

1. Read the project's `CLAUDE.md` and the decisions that cover what you will touch. For the PC itself, and before your first command, read `rig.md`: it says which shell, which Python and which paths work here.
2. **Name the PC and the device.** When they have two PCs, find out which one they mean; `rig.md` says which is which. When they name a device, such as a headset, a monitor or a mic, find that one as it is now, on the PC they mean: plugged in, detected, in use. Windows' device history and old logs show only what was once there. If two could be meant, ask.
3. If the kit's `LIVE` file exists, they are live. Look, but change nothing. For a fault, give them the quickest safe way round it that they can do by hand, and fix it afterwards. Heavy work, like a render, a big copy or an install, starts only through `bash ~/kit/bin/offline <command>`, never chained after a check by hand.
4. Start from what they asked and what is already decided. Find facts yourself. A choice about how an app is built is theirs (your instructions); `skills/grilling/SKILL.md` says how to walk through several. Do what they named; if you do something else, say so in your next reply.
5. Back up what you will change into the kit's `backups/` folder and open the copy. A copy you have not opened is not a backup.

## How to build

1. **The smallest change that works.** Something else you notice goes in the recap, not in this change.
2. **Take away before you add.** Prefer the fix that removes a filter, a source, a setting or some code over one that adds another on top.
3. **Fix the cause.** Follow the fault back to the first place it goes wrong. A second setting that hides the first is not a fix.
4. **Build beside what is live** wherever the app allows it: a duplicated scene collection, a saved profile, a new file beside the old one, an app's own folder that only its release changes. The live setup stays as it was until it is switched in. Where there is no way to build beside it, making the change is switching it in, and the rules under "Switch it in" apply before you make it.
5. **One thing at a time.** Change one thing, look, then the next.
6. **Decide.** Pick names, layout, files, tools and which setting does it yourself, and list each pick with the option you did not take in the recap. Stop only for the stop list.
7. **Say what is running.** Before anything that takes more than about two minutes, tell them what it is and how long it should take. Run it in the background and keep the thread answering.

## When it is code

For an app, a script or anything else that is a program. The project's `CLAUDE.md` says how to run it, test it, try it out and release it; use those commands.

1. **Where you work.** When T3 gave this thread its own worktree (its own copy of the project), work and commit there. Otherwise work in the project folder and save with `bin/commit`. Either way, the copy the person runs changes only through the release.
2. **The data first.** Before logic, get the shape of what the program keeps and passes around right: which fields, which states, where it is saved. Most bugs are a shape that allows a wrong state.
3. **A bug starts with a failing test.** Write a test that fails the way the person saw it fail, watch it fail, fix the cause, and watch the same test pass. Every bug a review or the person finds gets one.
4. **Test what can be seen.** A test gives one real input and checks the exact result a user of the code would see. Never write a test that only repeats the code, checks that something exists, or mostly tests stand-ins. Never change a test to match wrong code.
5. **Check at the edges.** Check what comes in from outside (files, the internet, the person) where it comes in, and trust it inside.
6. **Safe to run again.** A rerun after a crash or a cut-off ends in the same state, and never makes a second copy of something.
7. **Replace, don't stack.** When you change how something works, move everything that used the old way and delete the old way in the same change.
8. **My files are not test data.** Tests and try-outs run on copies in a temp folder. Anything that writes files takes its output folder as a setting, with no default that points at the person's folders or the app's own data. Clean the temp folder up after.
9. **Their machine stays theirs.** Never move their mouse, type on their desktop or open a window on their screen. Click through an app on a screen of its own, such as a hidden desktop when `rig.md` names one, or with the project's own check script on copies. When it truly needs their screen, ask first, and never while they are live.

## When something is broken

- **See it fail first.** Make the fault happen yourself on the PC and device they mean, or have the person show you, and note what you did and what you saw. If it will not happen for you, say so, and ask when it last happened and what was running. Do not change a setting to see whether that helps.
- **Ask what changed.** Look at the kit's `changes/`, the project's history, and the dated facts in `rig.md` against what the PC says now. An app update or a driver update is a change. When they say it happened before, search `changes/` and the old threads in `~/.claude/projects/` (one file per thread; search them for the device or the words they used).
- **Test one thing at a time**, and put each test back before the next.
- **Say the cause in one sentence** and show what you saw that proves it. Then fix it, make the fault happen the same way again, and watch it not happen.

## Prove it

Do what the person would do to see it working, and look at the result. Prove it on the copy beside the live setup when there is one. For an app, that is its tests and then the app itself: open it, use the part that changed, read what it saved. Take a screenshot when it is something they would look at; for anything viewers see, the screenshot comes from inside the streaming app. Claim only what you saw, and name what you could not check. When it can only be seen working once it is switched in, say so: on full stop that part waits for them, and on full send the check right after switching in is the proof. A change you cannot see working at all is not ready: say so and ask.

## Write the undo down

Before any review and before anything is switched in:

- A change to the PC or to an app's settings gets its own file in the kit's `changes/`, written the way `changes/README.md` there says.
- Commit inside the folder with the kit's commit script, naming only the files you changed: `bash ~/kit/bin/commit "what changed" <file>...`. Other threads work in the same folders at the same time. It saves only your files, leaves theirs alone, and sends the commit to GitHub when the folder has a remote. Never `git add` or `git commit` there yourself; a hook refuses it. Look at what you name first: no backup goes in, and no copy of an app's settings.

## Review

Gets one review by a second agent, the way `skills/review/SKILL.md` says, before it is called finished or switched in:

- any code that is released into an app they run, however small;
- a driver, an install or an update;
- any other work bigger than a change that one step undoes.

A change that one step undoes and is not code gets none, and the recap says so. If no second agent can start, or a finding is still disputed, stop and ask the person before anything is switched in.

## Switch it in

On full stop, leave it finished beside the live setup and tell them how to try it and how it gets switched in. If it could not be built beside the live setup, stop before making it and say that making it is the switch-in.

On full send, or with neither word for a change that one step undoes: look for the `LIVE` file again, switch it in, and do the same check again on the live setup. If it fails, put it back with the undo first, then say what happened.

A program switches in only through its project's release command, never by copying files by hand. Bring the work into the project's `main` first (from a worktree: `git -C <project folder> merge --ff-only <your branch>` after merging `main` into your branch and testing it there). Then run the release, open the released copy the way they do, and check the part that changed.

## Clean up

When it is done and seen working, remove what you made along the way in this task: test recordings, scratch files, temp folders, trial copies of scenes or profiles that are not the finished one. Those are yours to remove without asking. Once your branch is in `main` and released, delete the branch, and the worktree if T3 has no thread on it. Anything that was there before you started stays. Keep the backup the undo names. Say what you removed, what is still there and why.

A fact you found goes in `rig.md` or the project's notes, with the date. A choice someone would make again differently gets a decision (`decisions/README.md`). A lesson for later threads goes in the kit, never in Claude's own memory, which is off.

## Send it

Last, send everything to GitHub. In every folder you saved in during this task, run `bash ~/kit/bin/commit --send` there and read its line. `SENT` means GitHub has all of it, on the branch you worked on. Any other line says what is in the way: do what it says, then run it again. If it still cannot be sent, the recap names the folder and why.

When the project takes changes through pull requests, open or update one the way `skills/pull-request/SKILL.md` says. After every push, wait for its checks and fix what is red, the way it says, before you ask for a review or say it is ready.

Then recap the way "Recap" in your instructions says, with how they try it.
