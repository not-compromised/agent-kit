---
name: council
description: Use only when the person types /council. Judges write a scale, score the work, and the work gets better round by round until every judge reaches the target.
disable-model-invocation: true
---

# Council

Only the person starts a council, by typing `/council`. A hard task, or a wish for a second opinion, is not a council. Adapted from Theo Browne's council skill (github.com/t3dotgg/tstack, MIT).

A council has no round limit. It runs until every judge reaches the target, or until the person says stop. Every round costs one full agent session per judge, so say how many judges there are before round 0.

## Before round 0

Fix what you already know is wrong, and run the project's tests. The judges judge the current work, never a version with known fixes still waiting.

Work on its own branch, beside what is live, the way `~/kit/skills/build/SKILL.md` says. Nothing is switched in during the council.

## The judges

Use the judges the person names. Otherwise use three: two on the newest Opus and one on the newest Sonnet, each started fresh with the Agent tool. Never take a seat yourself, and never swap a judge's model for another one.

## The brief

Write one brief file and give every judge the same one. In this order, it holds:

1. what is being judged, and what the person asked for, in their words;
2. who uses it and what they need from it;
3. what is fixed: decisions and the person's rules the work must stay inside, which judges may not mark down or ask to remove;
4. the evidence and how to read it;
5. what to return, under exact headings.

The brief never holds the target, another judge's score or findings, or your own opinion of the work. It says the judge only looks: no edits, no commits, no running the app.

## Evidence

Judges judge the real thing, captured fresh by you each round, never a description of it.

- Something the person sees: screenshots of the running app with real data in it. Cut a long page into pieces that stay readable. Look at one yourself before sending.
- Code: the diff and the files.
- A document: the document.

Measure what the scale names (sizes, positions, contrast, text that does not fit) and give the judges the numbers in a file beside the evidence. Keep each round's evidence in its own folder, and point the next round at the last one, so a judge can say what got worse. Judges may read the code to check a fact the evidence cannot show.

## Round 0: the scale

Each judge, alone, returns:

- 5 to 8 aspects with weights that add up to 100, and for each what a 9 needs and what a 6 looks like, written so someone could check them against the evidence;
- a score for the work now, on their own scale, in half points, with evidence;
- what keeps it from a 10, most important first, each with the change they would make;
- what is already good and must stay.

Merge them into one scale. Keep an aspect that at least two judges proposed, give it the mean of their weights, and write its 9 and its 6 from theirs. If fewer than five are kept, add the judges' highest-weighted aspects until there are five. Scale the weights so they add up to 100. Show the person the scale, the scores and the evidence in the thread, then go on. From here the scale stays as it is: changing an aspect, a weight or what a 9 means needs the person's yes.

## Each round

1. Do the work. Check it yourself against everything on the scale you can measure, look at it, and fix what fails before spending a round on it.
2. Run the project's tests on exactly what the judges will see.
3. Capture new evidence and show it in the thread.
4. Start a fresh judge for every seat, all at once, with the brief, the scale, the new evidence, and every earlier finding with what happened to it: fixed, or turned down and why.
5. Each judge returns a score for every aspect in half points with evidence, and the weighted overall to one decimal with the sum shown; what still keeps it from a 10, most important first; anything an earlier round did better; and whether each "fixed" held up.

Change nothing a judge is looking at while they look. Check every finding against the real thing before acting on it, and fix the real ones. Turn down a finding that grows the work, undoes something fixed, or goes against the person, and say why in one line; it goes in the next round's list. A finding only the person can settle: ask with the question tool, and go on with the rest while you wait.

A later judge will sometimes ask you to undo what an earlier one asked for. Keep the earlier change and turn the reversal down, with the earlier finding as the reason. If both sides have a case, ask the person.

A judge's score stands as given. Never argue it up, round it, or average the judges into one number.

## When it ends

It ends in the first round where every judge reaches the target: the one the person gave, or 9.5 in every aspect if they gave none. Round 0 never counts, and a judge that gave no score has not reached it. It also ends when the person says stop.

Scores flattening does not end it. When two rounds pass with no judge's score rising, say so in the thread, with the findings still open, and start the next round.

At the end the work is finished on its branch. Tell the person how it gets switched in, the way the build skill says.

## Record

The recap carries the scores:

| Judge | Round 0 | Round 1 | Round 2 |
| --- | --- | --- | --- |
| Opus 1 | 6.0 | 8.1 | 9.5 |
| Opus 2 | 5.5 | 7.9 | 9.5 |
| Sonnet | 6.5 | 8.4 | 9.5 |

Round 0 scores are each judge's own scale; later rounds use the merged one. List the findings turned down, and why.
