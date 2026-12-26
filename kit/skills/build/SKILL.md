---
name: build
description: Use when changing anything on the PC or in a project, building or fixing an app, or when something is broken, wrong or worse than it was.
---

# Build

Open with the **done line**: one line saying what the person will see or hear when it is done. The proof, the review and the recap answer to it. Take the first real step in the same turn.

## Start

- Read the project's `CLAUDE.md` and the decisions that cover what you will touch. Before your first command on the PC, read `rig.md`: it says which shell, Python and paths work here. With more than one machine, `skills/fleet/SKILL.md` says which one does the work.
- **Name the PC and the device.** Find the headset, monitor or mic they mean as it is now, plugged in and in use. Device history and old logs only show what was once there. If two could be meant, ask.
- If the kit's `LIVE` file exists, look but change nothing. For a fault, give them the quickest safe way round it by hand and fix it afterwards.
- Back up what you will change, and open the copy.

## Change

- Make the smallest change that works. Prefer taking something away over adding another. Anything else you notice goes in the recap.
- Fix the first place it goes wrong. A second setting that hides the first is not a fix.
- **Build beside what is live**: a duplicated scene collection, a saved profile, a new file beside the old one. Where an app has no way to do that, making the change is switching it in, and "Switch it in" applies first.
- Change one thing, look, then the next.
- Pick names, layout, files, tools and settings yourself.
- Run anything over about two minutes in the background and keep the thread answering.

## When it is code

Use the run, test, try-out and release commands in the project's `CLAUDE.md`.

- Work in this thread's own worktree when T3 gave it one, otherwise in the project folder. The copy the person runs changes only through the release.
- Settle the data (fields, states, where it is saved) before logic. Check what comes from outside where it comes in, and trust it inside.
- A rerun after a crash ends in the same state and never makes a second copy.
- Move everything off the old way and delete it in the same change.
- A bug, whoever finds it, starts with a test that you watch fail the way the person saw it. Fix the cause and watch the same test pass.
- A test gives one real input and checks the exact result a user would see. Never repeat the code, only check that something exists, mostly test stand-ins, or change a test to match wrong code.
- Anything that writes files takes its output folder as a setting, with no default pointing at the person's folders or the app's data.
- **Their screen stays theirs.** Never move their mouse, type on their desktop or open a window there. Use a hidden desktop when `rig.md` names one, or the project's check script on copies. If it truly needs their screen, ask first, and never while they are live.

## When something is broken

1. **See it fail first**, on the PC and device they mean, or have them show you. Note what you did and saw. If it will not fail, say so and ask when it last happened and what was running. Never change a setting to see whether that helps.
2. **Ask what changed.** Compare `changes/`, the project's history and the dated facts in `rig.md` with the PC now. App and driver updates count.
3. Test one thing at a time and put each test back before the next.
4. Say the cause in one sentence and show what proves it. Fix it, make the fault happen the same way again, and watch it not happen.

## Preview

Only with neither word, for work they would see or hear that is bigger than one step undoes. They often change direction once they see it, so **stop here before the full proof and the review.** If "The words" in your instructions gives neither word another meaning, follow that instead.

1. Build it beside the live setup and check the done line there yourself. When the project has a preview, show it there (`skills/preview/SKILL.md`). If it cannot be built beside it, make a mock-up and change nothing.
2. Show a picture, before and after, or how to hear it. Say it is not fully tested or reviewed yet.
3. Ask full send or full stop with the question tool, saying which you would pick and why. On a new direction, build that and show it again. On either word, go on below.

## Prove it

Do what the person would do and look at the result, beside the live setup when you can. For an app, run its tests, then open it, use the part that changed and read what it saved. Take a screenshot of anything they would look at; for what viewers see, take it from inside the streaming app.

Claim only what you saw and name what you could not check. If it only shows once switched in, say so: on full stop that part waits for them, on full send the check right after is the proof. If you cannot see it working at all, it is not ready: say so and ask.

## Save it

Before any review and before anything is switched in:

- Write the change to the PC or an app's settings into `changes/`, the way `changes/README.md` says.
- Save with `bash ~/kit/bin/commit "what changed" <file>...`, naming only your files, because other threads work in the same folders. Look inside what you name first: it is sent to GitHub, and no backup and no copy of an app's settings goes in. Never `git add` or `git commit` there yourself.

## Review

One review by a second agent (`skills/review/SKILL.md`), before it is called finished or switched in, for any code released into an app they run, a driver, an install, an update, or anything else bigger than one step undoes. The rest gets none, and the recap says so. If no second agent can start, or a finding is still disputed, ask the person before anything is switched in.

## Switch it in

- **Full stop:** leave it beside the live setup and say how to try it and how it gets switched in. If it could not be built beside it, stop before making it and say that making it is the switch-in.
- **Full send, or neither word for what one step undoes:** look for the `LIVE` file again, switch it in and repeat the check on the live setup. If it fails, put it back with the undo first, then say what happened.

A program switches in only through its project's release command, never by copying files. Bring the work into the project's `main` first: from a worktree, merge `main` into your branch, test it there, then `git -C <project folder> merge --ff-only <your branch>`. Run the release, open the released copy the way they do and check the part that changed.

## Clean up and send

1. Once it is done and seen working, remove what you made along the way: test recordings, temp folders, and trial scenes and profiles that are not the finished one. Once your branch is in `main` and released, delete it, and its worktree if no T3 thread is on it. What was there before you stays, and so does the backup the undo names. Say what you removed and what is still there.
2. A choice someone would make again differently gets a decision (`decisions/README.md`). A lesson goes in the kit, never in Claude's own memory, which is off.
3. Run `bash ~/kit/bin/commit --send` in every folder you saved in. `SENT` means GitHub has all of it. Any other line says what is in the way: do what it says and run it again. If it still cannot be sent, the recap names the folder and why.
4. When the project takes pull requests, follow `skills/pull-request/SKILL.md`.

Then recap, with how they try it.
