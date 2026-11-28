---
name: fix
description: Use when the person says something is broken, wrong or worse than it was.
---

# Fix

Find the cause before changing anything. A fix made on a guess hides the fault and leaves a second problem beside it.

If the kit's `LIVE` file exists, they are live. Look, but run no test that changes anything, and change nothing. Give them the quickest safe way round the fault that they can do by hand, and fix it afterwards.

## See it fail

Make the fault happen yourself, or have the person show you, and write down what you did and what you saw. If it will not happen for you, say so, and ask when it last happened and what was running. Do not change a setting to see whether that helps.

## Find the cause

- Ask what changed. Look at `changes.md`, the project's history and its plans, and compare the dated facts in `rig.md` with what the PC says now. An app update or a driver update is a change.
- Follow the path back from where it goes wrong to the first place it is wrong. For sound, that is the audio path in `rig.md`, one link at a time.
- Test one thing at a time, and put each test back before the next.
- Say the cause in one sentence and show what you saw that proves it. With two candidates, say so and test the cheaper one first.

## Fix it

Tell the person the cause and what you would change, and wait for their word. Then:

- if it meets the whole of the small-change rule in your instructions (they asked for it, one step undoes it, nothing on the stop list), look for the `LIVE` file again, then back up, change it, make the fault happen the same way again and watch it not happen;
- otherwise it is planned work: write the plan (`skills/plan/SKILL.md`), and its "How we will know it worked" is the same steps that made it fail.

## Write it down

A fact you found goes in `rig.md` with the date. If the cause was a choice someone would make again, write a decision. Report what was wrong, what you changed, what you saw afterwards and how to undo it.
