---
name: setup
description: Use when the person says set up, or when the file loaded into every thread still says "Setup: not done".
---

# Setup

Set this system up for the person in front of you and teach them to use it by asking you. They should never need to read these files.

Every thread loads `~/.claude/CLAUDE.md`, a copy of the kit's `core.md`. Setup edits `core.md`, and committing it makes the copy. Until step 7, change nothing else on the PC outside the kit folder, except the settings and the council link in step 2. If they are live, or go live partway, stop and pick up afterwards from the first gap.

## 1. See where things stand

Look at your own instructions, without opening a file. If they hold no section called "The words", the file does not load here: run `bin/check`, tell the person what it says and stop. Setup cannot be finished in that thread.

Read `rig.md` and `projects.md`. If setup was started before, say what is filled in and continue from the first gap. Never overwrite an answer they gave. If the file says "Setup: done", ask what they want changed, change only that the way step 4 says, and go to step 5.

## 2. Look before you ask

Inventory the PC without changing it: hardware, the system version, the streaming and capture apps and their versions, the audio devices and the path sound takes from the game and the microphone to the stream, where each app keeps its settings and its recordings, free space on each disk. Write it into `rig.md` under its headings, every fact with today's date. What you could not read is "not checked", never a guess. No password, login or stream key goes in.

Then look for what agents changed before the kit, which no undo covers yet:

- scheduled tasks and startup apps that are not Windows' own, and what each runs;
- Claude Code's saved memories, the `.md` files in the `memory` folders under `~/.claude/projects/`, and the titles of old threads there.

Put each fact in `rig.md` or the project it belongs to. Write the changes you can name into one file in `changes/`, called `<today>-before-the-kit.md`, each with its undo or "undo not known". Then move each memory file into a folder called memory inside `archive/`, under a first line saying the date and where it came from.

Back up `~/.claude/settings.json`, then change it, keeping everything else in it:

- Set `"autoMemoryEnabled": false`, so facts land in the kit instead of in a folder only one thread reads.
- Take out `"autoCompactEnabled": false` if it is there, so a long thread compacts instead of stopping with "Prompt is too long".
- Add the kit's two hooks under `"hooks"`:

      "hooks": {
        "Stop": [{"hooks": [{"type": "command", "shell": "bash", "timeout": 30,
          "command": "bash \"$HOME/kit/bin/claude-hooks/ask-with-tool\""}]}],
        "PreToolUse": [{"matcher": "Bash|PowerShell", "hooks": [{"type": "command", "shell": "bash", "timeout": 30,
          "command": "bash \"$HOME/kit/bin/claude-hooks/no-raw-commit\""}]}]
      }

`"shell": "bash"` makes Windows run them in Git Bash, not in WSL's bash. New threads load them.

Link the council skill, so the person can start one by typing `/council` and no agent can start one on its own. On Windows, from Git Bash: `cmd //c mklink /J "%USERPROFILE%\.claude\skills\council" "%USERPROFILE%\kit\skills\council"`. Elsewhere: `mkdir -p ~/.claude/skills && ln -s ~/kit/skills/council ~/.claude/skills/council`. Open `~/.claude/skills/council/SKILL.md` to see that it worked.

Tell them what you found in three lines and ask whether anything is wrong.

## 3. Ask the four things

One question at a time, the way `skills/grilling/SKILL.md` says. Never ask for something you could find by looking. The file already holds starting words for each; they keep them, change them or strike them.

1. **How do you work?** Read them "How I work" and ask what is different for them.
2. **The words.** Read them the list and what each does. They may rename any of them.
3. **When to stop.** Read them the list. They strike lines or add their own.
4. **The recap.** Read them "Recap". Ask how long, what comes first, screenshots or not.

## 4. Write the file in their words

Copy `core.md` into the kit's `archive/` under today's date. Then apply their changes, keeping their phrasing. Keep the headings "How I work", "The words", "When to stop" and "Recap" as written: `bin/check` knows the file by them. Leave the line "Setup: not done" as it is. Show the whole file in the chat and wait for a yes to those exact words. If they change something, show it again.

Only after their yes, change that line to "Setup: done" with today's date, and delete the sentence under it that starts setup. Then commit it with `bin/commit`, which copies it to `~/.claude/CLAUDE.md`.

## 5. Check it

Run `bin/check`. If it does not end "check passed", fix what it names and run it again. Then commit the kit folder.

## 6. Explain it by what they can say

No more than ten lines, each something they can say and what happens, using their own names for the words:

- Just ask for what they want: you look, back up, make the change, see it working, clean up and tell them how to undo it. If "The words" says so, you show something bigger first and ask which word.
- "full send" or "full stop": you carry bigger work to switched in and checked, or leave it finished beside the live setup.
- "it's broken", then what is wrong: you make it fail, find the cause, and only then fix it.
- "grill me", then an idea: you ask one question at a time and write down what gets settled.
- "I'm live" and "I'm off".
- "new project", then what it is for: you set up a place for one kind of work, with its own decisions, and add it to T3.
- "why did we do it this way?": you answer from the decision files and show the line.
- "what did you change?": you answer from the list of changes, with the undo.
- "cull": you show what is stale or said twice, and move what they agree to.
- "/council", then what to judge: judges score it and you improve it, round after round, until they all reach the target.

Then say: ask me anything about how this works. I answer from these files and show the line. If it is not written down, I will say so and offer to add it.

## 7. The stream project

If they use a second PC or a server, offer to set the machines up to work together first, the way `skills/fleet/SETUP.md` says.

Then offer the next step: making their stream its own project out of what you just found, the way `skills/stream-project/SKILL.md` says. It changes nothing in any app, so it can go on in this thread. If they would rather stop, the offer stands.

## Done when

- `~/.claude/CLAUDE.md` says "Setup: done" and they said yes to its words;
- `rig.md` holds dated facts and no guesses;
- `bin/check` ended "check passed" and the kit folder has a commit;
- they were told the line in step 6 about asking.

Recap the way "Recap" now says.
