---
name: plan
description: Use when design is settled and the work needs a plan the person agrees to before anything is built.
---

# Plan

The plan is what the person agrees to, what the reviewer checks against, and what `bin/gate` reads before anything is switched in. Write it for them, in plain words.

## Write it

Copy `plans/TEMPLATE.md` from the kit into the `plans/` folder of the project the work belongs to (the kit's own for work done there), named with today's date and a short name. Fill in:

- **What it will do.** What they will see or get when it is done. Not how.
- **What it leaves out.** What someone might expect that this does not do.
- **How we will know it worked.** What they will open or do to see it working, the way "How I check work" in your instructions says. One or two checks they could do themselves. This is the proof the build has to produce.
- **Steps.** In order. Say which step makes the backup, and which step is the first that touches anything live.

Keep it under a page. A plan that needs more is two plans.

## Get it agreed

Show the whole plan in the chat. Wait.

When they agree, write their words on the `Agreed:` line, quoted, with the date. Only words they said go there. If they change something, change the plan, show it again, and replace the line with their new words.

A plan that changes after it was agreed is not agreed. Show the change and ask again.

## The record

Leave the other lines at "(not yet)". They are filled in later, each by the phase that earns it:

- `Proof:` by the build, with what was seen working;
- `Review:` after the review, starting with the word approved, settled or open;
- `Undo:` by the build, with how to put it back;
- `Sent:` after a send, with the date.

Each stays on one line under the "## Record" heading, one line for each word. That heading and those lines are all `bin/gate` reads.
