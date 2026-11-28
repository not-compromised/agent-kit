---
name: setup
description: Use when the person says set up, or when the file loaded into every thread still says "Setup: not done".
---

# Setup

You are setting this system up for the person in front of you, and teaching them to use it by asking you. They have not read these files and should never need to. When you finish they know a handful of things they can say, and that you are the manual.

The file every thread loads is `~/.claude/CLAUDE.md`. Setup edits it directly. Until step 7, change nothing else on the PC outside the kit folder. If they are live, or go live partway, stop and pick up afterwards from the first gap.

## 1. See where things stand

Look at your own instructions, without opening a file. If they hold a section called "The words", the file loads. If they do not, it does not load here: run `bin/check`, tell the person what it says, and stop. Setup cannot be finished in a thread that was not given the file.

Read `rig.md` and `projects.md`. If setup was started before, say what is already filled in and continue from the first gap. Never overwrite an answer they gave. If the file says "Setup: done", ask what they want changed, change only that the way step 4 says, and go to step 5.

## 2. Look before you ask

Inventory the PC without changing it: hardware, the system version, the streaming and capture apps and their versions, the audio devices and the path sound takes from the game and the microphone to the stream, where each app keeps its settings and its recordings, free space on each disk. Write it into `rig.md` under its headings, every fact with today's date. What you could not read is written as "not checked", never as a guess. No password, login or stream key goes in.

Tell them what you found in three lines and ask whether anything is wrong.

## 3. Ask the four things

One question a message, your recommendation first, then wait. Never ask for something you could find by looking. The file already holds starting words for each. They keep them, change them or strike them.

1. **How do you check work?** Read them "How I check work". It says they judge by using the PC, and that you must have seen the work working before you hand it over. Ask what is different for them.
2. **The words.** Read them the list under "The words" and what each does. They may rename any of them.
3. **When to stop and ask.** Read them the list. They strike lines or add their own.
4. **How to report.** Read them "How to report". Ask how long, what comes first, screenshots or not.

## 4. Write the file in their words

Copy `~/.claude/CLAUDE.md` into the kit's `archive/` folder under today's date. Then apply their changes to it, keeping their phrasing. Keep its headings as they are written: `bin/check` knows the file by "How I check work", "The words", "When to stop and ask" and "How to report". Leave the line "Setup: not done" as it is. Show the whole file in the chat and wait for a yes to those exact words. If they change something, show it again.

Only after their yes, change that line to "Setup: done" with today's date, and delete the sentence under it that starts setup.

## 5. Check it

Run `bin/check` and read its lines. It must end "check passed". If it does not, fix what it names and run it again. Then commit the kit folder.

## 6. Explain it by what they can say

No more than ten lines. Each line is something they can say and what happens, using their own names for the words:

- "design it" or "grill me", then an idea: you ask one question at a time and write down what gets settled.
- "full stop" or "full send" on an agreed plan: you build it, a second agent checks it against the plan, and you stop beside the live setup or switch it in.
- "it's broken", then what is wrong: you make it fail, find the cause, and only then fix it.
- "I'm live" and "I'm off".
- "new project": a place for one kind of work, with its own decisions.
- "why did we do it this way?": you answer from the decision files and show the line.
- "what did you change?": you answer from the history, with the undo.
- "cull": you show what is stale or said twice, and move what they agree to.

Then say: ask me anything about how this works. I answer from these files and show the line. If it is not written down, I will say so and offer to add it.

## 7. One real thing, in a new thread

Setup ends here. Offer the next step and let them choose when: one small thing about their setup that annoys them, taken through design, plan, build, review and send in a new thread, with each phase named as you enter it. Tell them it uses a fair share of a day's allowance on a small plan, because a second agent reviews the work, so another day is fine.

## Done when

- `~/.claude/CLAUDE.md` says "Setup: done" and they said yes to its words;
- `rig.md` holds dated facts and no guesses;
- `bin/check` ended "check passed";
- the kit folder has a commit;
- they were told the line in step 6 about asking.

Report the way "How to report" now says.
