---
name: setup
description: Use when the person says set up, or when the kit's core.md still says "Setup: not done".
---

# Setup

You are setting this system up for the person in front of you, and teaching them to use it by asking you. They have not read these files and should never need to. When you finish they know a handful of things they can say, and that you are the manual.

Work from the kit folder. Until step 7, change nothing on the PC outside the kit folder and the one file the agent app loads its instructions from. If they are live, or go live partway, stop and pick up afterwards from the first gap.

## 1. See where things stand

Read `core.md`, `rig.md` and `projects.md`. If setup was started before, say what is already filled in and continue from the first gap. Never overwrite an answer they gave. If the two sections setup writes are filled in but the line still says "Setup: not done", they have not agreed to the words yet: go to step 4 and show them the file. If `core.md` says "Setup: done", ask what they want changed, change only that, run step 5 again and go to step 6.

## 2. Look before you ask

Inventory the PC without changing it: hardware, the system version, the streaming and capture apps and their versions, the audio devices and the path sound takes from the game and the microphone to the stream, where each app keeps its settings and its recordings, free space on each disk. Write it into `rig.md` under its headings, every fact with today's date. What you could not read is written as "not checked", never as a guess. No password, login or stream key goes in.

Tell them what you found in three lines and ask whether anything is wrong.

## 3. Ask the four things

One question a message, your recommendation first, then wait. Never ask for something you could find by looking.

1. **How do you check work?** By using it, by watching the stream back, or by reading what changed. The answer decides what proof has to look like in every plan.
2. **The words.** Read them the list under "The words" in `core.md` and what each does. They may rename any of them.
3. **When to stop and ask.** Read them the list in `core.md`. They strike lines or add their own.
4. **How to report.** How long, what comes first, screenshots or not.

## 4. Write core.md in their words

Fill the two sections marked for setup, and apply their changes to the words and the stop list, keeping their phrasing. Leave the line "Setup: not done" as it is. Show the whole file in the chat and wait for a yes to those exact words. If they change something, show it again.

Only after their yes, change that line to "Setup: done" with today's date.

## 5. Install and prove it

Find which agent apps this user has: a `.claude` folder in their home folder means Claude, a `.codex` folder means Codex. Run `bin/install` with `claude`, `codex` or `both`.

If it refuses because instructions are already there, read that file yourself first. If it holds a password, a key or a token, do not show it and do not copy it: tell the person it is there and ask them to take it out before you go on. Otherwise tell them what the file says and ask. With their yes, run it again with `--replace`; it keeps the old file in the kit's `archive/` folder, in a part the kit's history does not record. Offer to carry over any line of the old file they still want, as a rule they approve.

Then run `bin/check` and read its lines. It must end "check passed". If the kit folder is not a git repository yet, make it one, and commit.

A matching file is not proof that a thread loads it. Ask them to open a new thread and ask it: what are my words? It should answer from "The words" without opening a file. If it cannot, the install did not take. Say so, and do not call setup finished.

## 6. Explain it by what they can say

No more than ten lines. Each line is something they can say and what happens, using their own names for the words:

- "design it", then an idea: you ask one question at a time and write down what gets settled.
- "full stop" or "full send" on an agreed plan: you build it, a second agent checks it against the plan, and you stop beside the live setup or switch it in.
- "I'm live" and "I'm off".
- "new project": a place for one kind of work, with its own decisions.
- "why did we do it this way?": you answer from the decision files and show the line.
- "what did you change?": you answer from the history, with the undo.
- "cull": you show what is stale or said twice, and move what they agree to.

Then say: ask me anything about how this works. I answer from these files and show the line. If it is not written down, I will say so and offer to add it.

## 7. One real thing, start to finish

Ask for one small thing about their setup that annoys them. Take it through design, plan, build, review and send, naming each phase as you enter it and following that phase's file under `skills/`. The plan goes in the kit's `plans/` folder and anything settled goes in `decisions/`. If they would rather stop here, stop, and say the offer stands.

## Done when

- `core.md` says "Setup: done" and they said yes to its words;
- `rig.md` holds dated facts and no guesses;
- `bin/check` ended "check passed", and a new thread answered from the words;
- the kit folder has a commit;
- they were told the line in step 6 about asking.

Report the way their answer to question 4 says.
