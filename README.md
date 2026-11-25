# agent-kit

A small system for working with coding agents, meant to be handed to someone else and grown from there. It keeps a storehouse of decisions, takes work through design, an agreed plan, a build and a review before anything is switched in, gives each project its own short instructions, and culls itself.

It is written for someone who games and streams on one PC and runs their agents in T3. It has no pull requests, no CI and no GitHub.

## What is in here

- `kit/` is what gets shared. It becomes the other person's kit folder.
- `tests/` checks the kit's three scripts.

Nothing in `kit/` is an instruction to an agent working on this repository. It is a product.

## Sharing it

Send the `kit/` folder, renamed to whatever they like. They follow `START-HERE.md` in it: add the folder to T3 as a project, open a thread and say "set up".

## Inside the kit

| File | What it is |
|---|---|
| `START-HERE.md` | the only file the person reads |
| `core.md` | loaded into every thread: the words, the phases, when to stop, how to report. Setup fills in two sections |
| `rig.md` | dated facts about the PC |
| `projects.md` | one line for each project |
| `decisions/` | one short file for each decision about the whole PC |
| `plans/` | one file for each piece of work done in the kit folder |
| `changes.md` | changes to the PC outside any project, with the undo |
| `skills/` | setup, new-project, design, plan, build, review, cull |
| `archive/` | everything that was cut or replaced |
| `bin/check` | fails when a file is over its size limit, a pointer leads nowhere, or the installed copy has drifted |
| `bin/gate` | refuses a send unless the plan is agreed, proved, reviewed and undoable, and the person is not live |
| `bin/install` | puts `core.md` where Claude or Codex loads it |

## Testing

    bash tests/run.sh

## What the checks cannot do

- `bin/gate` checks that the plan's record is filled in. It cannot tell whether what is written there is true.
- `bin/install` knows a file is its own only by its record of what it last wrote there. A copy changed by hand since then is treated as someone else's and is never overwritten without being asked.
- `bin/check` proves the installed copy matches. Only a new thread answering from it proves the agent app loads it.

## What has not been tried

- Nothing here has run on Windows. The scripts are written for the bash that comes with Git for Windows.
- No agent has run the setup skill on a real PC.
- T3's handling of project folders was read from its description, not tried.
