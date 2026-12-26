---
name: new-project
description: Use when the person asks for a new project or a new app, or when work turns out to need a place of its own.
---

# New project

A project is one kind of work with its own folder and its own decisions. The person asks for one and you set all of it up, in T3 too. For the stream itself, follow `skills/stream-project/SKILL.md`. For an app, read "When the project is an app" before asking anything.

## Ask five things

Look first: a folder that already exists answers some of them. Never overwrite a `CLAUDE.md` or `AGENTS.md` already there: read it, say what it holds and agree what stays. Then ask one at a time, the way `skills/grilling/SKILL.md` says:

1. **What is this, and who sees it?** Two sentences. Viewers, or only them?
2. **Where does it live?** Its folder, and any app settings outside it that the work changes.
3. **How do you check it?** What they open or do to see it working. Every proof here is built from this.
4. **What is different here?** A reason to stop that is not on the stop list, or one that does not apply here.
5. **What should an agent read first?** Only if there are longer notes worth pointing at.

## When the project is an app

An app is anything that runs: a window, a page, a bot, something on a timer, a part of the stream. How it is built is the person's to decide. Agents pick everything inside those choices.

**Look first** for what already does this: a free tool, or part of an existing project. `rig.md` says what is installed and which PC is which. If something existing would do, offer it first.

**Their choices**, only the ones really open, each with two or three options. Say for each how long it takes to build (an evening, a weekend), how they open it, whether it works while they are live, what it costs (free, a one-off, monthly), how hard it is to change later and what could go wrong:

1. **What kind of thing it is**: a window on this PC, a page in the browser, something on a timer, a bot in Twitch or Discord chat, a part of the stream, a phone app.
2. **Where it runs**, and whether it has to keep working while they are live.
3. **Where its data lives**, and what happens to it if the PC dies: a file on this PC with a backup, an online service, an account.
4. **What it signs in to, what reaches the internet, and what it costs.**

Write each answer into the project's `decisions/` as it settles.

**Then you pick the tools**: the language, the libraries, the layout. Prefer what this PC and the other projects already use. An install is a change like any other, with a backup and an undo.

**Every app gets the same base.** Each part is one command or one step, written in the project file under "How to run, test, try out and release":

- **Tests** that need no internet and no logins and touch only temp folders. One command runs them all.
- **A try-out mode** on copies, with its data in a folder you name, and posting, sending and sign-ins off.
- **Its own copy to run.** Their shortcut, scheduled task or service runs a copy in `~/apps/<name>`, never the folder agents edit.
- **One release command.** It takes the newest commit, never unsaved edits, runs the tests on exactly that, switches it into `~/apps/<name>` keeping the app's own data, and adds a line to `RELEASED.txt` there. A failure leaves the running version as it was, and running it again finishes a half-done one.
- **A preview**, for anything with a page a browser can show: set it up with `skills/preview/SKILL.md` once the first version runs.
- **A check an agent can run without their screen**: a script that drives the app on copies, or a hidden desktop when `rig.md` names one.
- **GitHub.** A private repository under their account as `origin` (`gh repo create <name> --private`), and a workflow that runs the tests on every push and pull request, on the kind of PC it runs on (`windows-latest` for Windows).
- **A red pull request cannot merge.** Once the workflow has run, make its check required on the main branch. `gh api repos/OWNER/REPO/commits/main/check-runs --jq '.check_runs[].name'` gives its name. Write this to `ruleset.json`, with that name in place of `test`:

      {"name": "main needs green checks", "target": "branch", "enforcement": "active",
       "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}},
       "bypass_actors": [{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always"}],
       "rules": [{"type": "required_status_checks", "parameters": {"strict_required_status_checks_policy": false,
         "required_status_checks": [{"context": "test"}]}}]}

  Then `gh api -X POST repos/OWNER/REPO/rulesets --input ruleset.json`, and see `required_status_checks` in `gh api repos/OWNER/REPO/rules/branches/main --jq '.[].type'`. The bypass lets the person's own account and `bin/commit` push straight to main. It would also let that account merge a red pull request: agents never do, because they never merge their own pull requests. GitHub refuses this for a private repository on a free account: then say in the recap that only the agents' own wait for the checks guards main.

**First version.** Build the smallest version that does one real thing, see it working in its try-out mode and show them a picture. Release it the way "Switch it in" in `skills/build/SKILL.md` says, then grow it one change at a time.

## Agree the project file

Draft it in the chat and wait for a yes. Nothing is made before that. It is a heading with the project's name, the five answers in their words, and for an app the "How to run, test, try out and release" commands. Leave out status, history, what your instructions already say and what an agent can find by looking: each line has to change what an agent does in that folder. Longer notes go in a folder called notes, each with one "before this, read that" line.

## Make the place

After their yes, in this order:

1. **The folder.** Use the one the work already lives in, or make one in their home folder, named for the project.
2. **The files.** `CLAUDE.md` as agreed, and `decisions/` holding the choices made so far.
3. **Its history.** Make it a git repository if it is not one, and save with `bin/commit`.
4. **T3.** Add it yourself with the tool `t3_project_create`: the folder as `workspaceRoot`, the project's name as `title`. Only if you have no such tool, ask the person to add it.

## List it and check

Add one line to `projects.md` in the kit, in the form that file shows, with the folder's full path. Run `bin/check` from the kit until it passes, and commit both folders. Tell the person the project is in T3 under its name, that work on it starts from a new thread there, and how to open what was built.

## Ending a project

Move its line out of `projects.md` into a file under the kit's `archive/`, with the date. The project folder stays where it is unless they say otherwise.
