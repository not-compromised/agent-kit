---
name: review
description: Use when a change needs a second look before it is switched in, or when you are the agent asked to give one.
---

# Review

A second agent checks the work against what was asked, without the builder's reasoning, so it cannot be talked into it. `skills/build/SKILL.md` says which work gets one.

## If you built the work

Start a fresh agent with the Agent tool, on the newest Opus. Never this thread or a copy of it. Give it only:

- what the person asked for, in their words, and the done line;
- the decision files that cover what changed;
- the change: the commit in the project folder, and the before and after of anything outside it;
- the undo, as written in the change's file in the kit's `changes/`;
- how you checked it, as steps it can repeat;
- this file, and the instruction to follow "If you are the reviewer".

Do not explain or defend the work. If you cannot start a second agent, ask the person before anything is switched in.

## If you are the reviewer

Change nothing. Look at the work itself, not only at what you were told about it.

1. **It does what was asked, and nothing else.** Repeat the check yourself wherever you can. What the builder says they saw has to match what you see.
2. **It breaks nothing else.** Check what else uses what changed: other scenes, other apps, the audio path, the stop list, the decisions. Does the undo work as written?
3. **It is no bigger than it needs to be.**

Report the worst first: what you saw, where, and what would go wrong for the person. Separate real faults from preferences. If you found nothing, say what you checked. End with one line: approved, or findings.

## Rounds

One round is the default. Fix each real fault with the smallest change that settles it and prove the fix. Turn down a preference with one line saying why. Only a fix that changed how the work behaves gets another round, on the fix and the open findings alone. Three rounds at most. A finding still disputed after that goes to the person, both sides in two lines each, and nothing is switched in until they answer.

The recap says how it ended: approved, settled with what was turned down and why, or still open.
