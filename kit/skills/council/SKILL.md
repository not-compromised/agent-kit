---
name: council
description: Use only when the person types /council. Judges write a scale, score the work, and the work gets better round by round until every judge reaches the target.
disable-model-invocation: true
---

# Council

Only the person starts a council, by typing `/council`. A hard task or a wish for a second opinion is not one. Adapted from Theo Browne's council skill (github.com/t3dotgg/tstack, MIT).

There is no round limit: it runs until every judge reaches the target or the person says stop. Every round costs one full agent session per judge, so say how many judges there are before round 0.

Before round 0, fix what you already know is wrong and run the project's tests. Work on its own branch, beside what is live, the way `~/kit/skills/build/SKILL.md` says. Nothing is switched in during the council.

## The judges

Use the judges the person names. Otherwise three: two on the newest Opus and one on the newest Sonnet, each started fresh with the Agent tool. Never take a seat yourself or swap a judge's model.

## The brief

One file, the same for every judge, in this order:

1. what is being judged, and what the person asked for, in their words;
2. who uses it and what they need from it;
3. what is fixed: decisions and rules judges may not mark down or ask to remove;
4. the evidence and how to read it;
5. what to return, under exact headings.

Never include the target, another judge's scores or findings, or your own opinion. Say that the judge only looks: no edits, no commits, no running the app. Judges may read the code to check a fact the evidence cannot show.

## Evidence

Judges judge the real thing, captured fresh by you each round, never a description of it.

- Something the person sees: screenshots of the running app with real data. Cut a long page into readable pieces and look at one yourself before sending.
- Code: the diff and the files. A document: the document.

Measure what the scale names (sizes, positions, contrast, text that does not fit) and put the numbers in a file beside the evidence. Keep each round in its own folder and point the next round at the last one, so a judge can say what got worse. Change nothing a judge is looking at while they look.

## Round 0: the scale

Each judge, alone, returns:

- 5 to 8 aspects with weights adding up to 100, and for each what a 9 needs and what a 6 looks like, checkable against the evidence;
- a score for the work now, on their own scale, in half points, with evidence;
- what keeps it from a 10, most important first, each with the change they would make;
- what is already good and must stay.

Merge them into one scale. Keep an aspect at least two judges proposed, with the mean of their weights and a 9 and a 6 written from theirs. If fewer than five are kept, add the highest-weighted others until there are five. Scale the weights to 100. Show the person the scale, the scores and the evidence, then go on. From here changing an aspect, a weight or what a 9 means needs the person's yes.

## Each round

1. Do the work. Check it against everything on the scale you can measure, look at it and fix what fails.
2. Run the project's tests on exactly what the judges will see. Capture new evidence and show it in the thread.
3. Start a fresh judge for every seat, all at once, with the brief, the scale, the evidence and every earlier finding with what happened to it: fixed, or turned down and why.
4. Each judge returns a score for every aspect in half points with evidence, and the weighted overall to one decimal with the sum shown; what still keeps it from a 10, most important first; anything an earlier round did better; and whether each "fixed" held up.
5. Check every finding against the real thing and fix the real ones. Turn down one that grows the work, undoes something fixed or goes against the person, with one line saying why. If it asks to undo what an earlier judge asked for, keep the earlier change and give that finding as the reason. If both sides have a case, or only the person can settle it, ask, and go on with the rest while you wait.

A score stands as given. Never argue it up, round it, or average the judges into one number.

## When it ends

It ends in the first round where every judge reaches the target: the one the person gave, or 9.5 in every aspect if they gave none. Round 0 never counts, and a judge that gave no score has not reached it. It also ends when the person says stop. Flat scores do not end it: when two rounds pass with no score rising, say so with the findings still open, and start the next round.

The work is then finished on its branch. The recap says how it gets switched in, lists the findings turned down and why, and carries the scores:

| Judge | Round 0 | Round 1 | Round 2 |
| --- | --- | --- | --- |
| Opus 1 | 6.0 | 8.1 | 9.5 |
| Opus 2 | 5.5 | 7.9 | 9.5 |
| Sonnet | 6.5 | 8.4 | 9.5 |

Round 0 scores are each judge's own scale; later rounds use the merged one.
