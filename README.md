# agent-kit

A small system for working with coding agents, meant to be handed to someone else and grown from there. It keeps a storehouse of decisions, takes work through design, an agreed plan, a build and a review before anything is switched in, gives each project its own short instructions, and culls itself.

It is written for someone who games and streams on one PC and runs Claude Code in T3. The kit itself uses no pull requests, no CI and no GitHub account.

## Installing

Give your agent the link to this repository and say: install this. The rest of this section is written for that agent.

Change nothing on the PC beyond these steps.

1. Check that Git is installed with `git --version`. On Windows it has to be Git for Windows, which also brings the bash the kit's two scripts run in. If it is missing, tell the person and ask before installing anything.
2. Look before you change anything. The kit lives in a folder called `kit` in the person's home folder, written `~/kit` in every file. On Windows that is `C:\Users\<name>\kit`.
   - If `~/kit` already exists, stop and tell the person. Never overwrite it.
   - If there is no `.claude` folder in the home folder, Claude Code has not been run for this user. Stop and say so.
   - If `~/.claude/CLAUDE.md` exists and is not empty, read it. If it holds a password, a key or a token, do not show it or copy it: tell the person it is there and ask them to take it out. Otherwise tell them what it says and ask what to keep. Go on only with their yes.
3. Clone this repository into a scratch folder and copy its `kit` folder to `~/kit`.
4. If there was an old `~/.claude/CLAUDE.md`, move it into `~/kit/archive/replaced/`, which the kit's history leaves out. Then move `~/kit/core.md` to `~/.claude/CLAUDE.md`, and add the lines the person wanted kept under a heading of their own at the end. Claude Code loads that file into every thread, and from now on it is edited there directly.
5. In `~/kit`, run `git init` and commit everything. This is the person's own history. Do not connect it to this repository. If Git does not know who they are, ask what name and email to use and set them for this folder only.
6. Run `bash ~/kit/bin/check`, with the bash that came with Git for Windows. A `bash` that opens WSL is the wrong one. Every line must start with `ok` except one, which says setup has not been run. Anything else: fix what it names, or tell the person what it says.
7. Delete the scratch folder. Add `~/kit` to T3 as a project yourself, with the tool `t3_project_create`: the folder as `workspaceRoot`, and `kit` as `title`. Only if you have no such tool, ask the person to add the folder as a project. Then tell the person: open a new thread in the project called kit and say "set up".

It has to be a new thread. A thread is given `~/.claude/CLAUDE.md` only when it starts, so this one never had it.

## What is in here

- `kit/` is what gets installed. It becomes the other person's kit folder.
- `tests/` checks the kit's two scripts.

Nothing in `kit/` is an instruction to an agent working on this repository. It is a product.

## Inside the kit

| File | What it is |
|---|---|
| `core.md` | becomes `~/.claude/CLAUDE.md`, loaded into every thread: how the person checks work, the words, the phases, when to stop, how to report |
| `CLAUDE.md` | the kit folder's own short instructions, as the person's home project |
| `START-HERE.md` | the one thing the person does after the install |
| `rig.md` | dated facts about the PC |
| `projects.md` | one line for each project |
| `decisions/` | one short file for each decision about the whole PC |
| `plans/` | one file for each piece of work done in the kit folder |
| `changes.md` | changes to the PC outside any project, with the undo |
| `skills/` | setup, stream-project, new-project, design, plan, build, review, fix, cull |
| `archive/` | everything that was cut or replaced |
| `bin/check` | fails when the file every thread loads is missing or is not the kit's, a file is over its size limit, or a pointer leads nowhere |
| `bin/gate` | refuses to call work built or to send it unless the plan is agreed, proved, reviewed and undoable, and the person is not live |

## Testing

    bash tests/run.sh

Every pull request runs it on Linux and on Windows, under the bash that comes with Git for Windows.

## What the checks cannot do

- `bin/gate` checks that the plan's record is filled in. It cannot tell whether what is written there is true. The reviewer is told to redo the plan's check and not to take the record's word.
- `bin/check` proves the file is in place and is the kit's. Only a thread that shows "The words" in its own instructions proves Claude Code loads it, which is the first thing setup looks for.
- Nothing stops an agent that ignores the file. The kit's words are instructions, and the two scripts are the only parts that refuse.

## What has not been tried

- No agent has installed this from the link on a real PC, and no agent has run the setup skill on one.
- The two scripts run on Windows only in this repository's tests. Claude Code loading the file on Windows was not tried.
- No agent has added the kit or a project to T3 from these instructions on a real PC. The T3 tool they name was tried once, on Linux.
