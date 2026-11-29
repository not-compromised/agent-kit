---
name: review
description: Use when a change needs a second look before it is switched in, or when you are the agent asked to give one.
---

# Review

A second agent checks the work against what was asked. It gets the ask, the decisions and the change. It does not get the builder's reasoning, so it cannot be talked into it.

Work bigger than a change that one step undoes gets one review. A change that one step undoes gets none.

## If you built the work

Start a fresh agent with the Agent tool, on the newest Opus. It is never this thread, and never a copy of it. Give it only:

- what the person asked for, in their words;
- the decision files that cover what changed;
- the change itself: the commit in the project folder, and for anything outside it, the before and after;
- the undo, as written in the change's file in the kit's `changes/`;
- how you checked it, as steps it can repeat;
- this file, and the instruction to follow "If you are the reviewer".

Do not explain or defend the work in the request.

If you cannot start a second agent here, stop and tell the person before anything is switched in. They decide.

## If you are the reviewer

Change nothing. Look at the work itself, not only at what you were told about it. Check three things:

1. **It does what was asked, and nothing else.** Do the check yourself wherever you can, and do not take the builder's word for it: what they say they saw has to match what you see.
2. **It breaks nothing else.** What else uses what changed: other scenes, other apps, the audio path, anything on the stop list in your instructions? Does it go against a decision? Does the undo work as written?
3. **It is no bigger than it needs to be.** Anything added that the ask did not need.

Report findings first, the worst first. For each: what you saw, where, and what would go wrong for the person. Say which are real faults and which are preferences. If you found nothing, say what you checked.

End with one line: approved, or findings.

## Rounds

One round is the default. The builder fixes each real fault with the smallest change that settles it, proves the fix, and may turn down a preference with one line saying why. A fix that changed how the work behaves gets one more round, on the fix and the open findings only. Three rounds at most. A finding still disputed after that goes to the person, both sides in two lines each.

The recap says how the review ended: approved, settled with what was turned down and why, or still open.
