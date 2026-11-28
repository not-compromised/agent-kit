---
name: review
description: Use when built work needs checking before it is sent, or when you are the agent asked to review it.
---

# Review

A second agent checks the work against the plan. It gets the plan, the decisions and the change. It does not get the builder's reasoning, so it cannot be talked into it.

## If you built the work

Start a fresh agent and give it only:

- the plan file;
- the decision files that cover what changed;
- the change itself: what the history shows for the project folder, and for anything outside it, the before and after;
- this file, and the instruction to follow "If you are the reviewer".

Do not explain or defend the work in the request.

If you cannot start a second agent here, say so. The `Review:` line stays "open: no reviewer ran", and the person decides.

## If you are the reviewer

Change nothing. Look at the work itself, not only at what you were told about it. Check three things:

1. **It does what the plan says, and nothing else.** Each line of "What it will do" is there. Nothing from "What it leaves out" crept in. Do the plan's check yourself wherever you can, and do not take the `Proof:` line's word for it: what is written there has to match what you see.
2. **It breaks nothing else.** What else uses what changed: other scenes, other apps, the audio path, anything on the stop list in your instructions? Does it go against a decision? Does the `Undo:` line work as written?
3. **It is no bigger than it needs to be.** Anything added that the plan did not need.

Report findings first, the worst first. For each: what you saw, where, and what would go wrong for the person. Say which are real faults and which are preferences. If you found nothing, say what you checked.

End with one line: approved, or findings.

## Rounds

The builder fixes each real fault with the smallest change that settles it, proves the fix, and may turn down a preference with one line saying why. A fix that changed how the work behaves gets one more round, on the fix and the open findings only. Three rounds at most. A finding still disputed after that goes to the person, both sides in two lines each.

## The line in the plan

One line, starting with one of three words:

- `Review: approved` with the date and the number of rounds;
- `Review: settled` with what was turned down and why;
- `Review: open` with what is still open.

`bin/gate` lets only the first two through.
