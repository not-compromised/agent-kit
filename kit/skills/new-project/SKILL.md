---
name: new-project
description: Use when the person asks for a new project or a new app, or when work turns out to need a place of its own.
---

# New project

A project is one kind of work with its own folder and its own decisions. The person asks for one and you set all of it up, in T3 too. T3 groups the threads. The project file is for something else: each line in it has to change what an agent does in that folder.

For the stream itself, follow `skills/stream-project/SKILL.md`, which does the looking first. For an app, read "When the project is an app" below before asking anything.

## Ask five things

One at a time, recommendation first. Look before asking. If the work already has a folder, what is in it answers some of them. A `CLAUDE.md` or an `AGENTS.md` already there is never overwritten: read it, tell the person what it says, and agree with them what stays.

1. **What is this, and who sees it?** Two sentences. Viewers, or only them?
2. **Where does it live?** Its folder, and any app settings outside it that the work changes.
3. **How do you check it?** What they open or do to see it working. The proof of every change here is built from this.
4. **What is different here?** A reason to stop that is not on the stop list in your instructions, or one that does not apply here.
5. **What should an agent read first?** Only if there are longer notes worth pointing at.

## When the project is an app

An app is anything that runs: a window, a page, a bot, something on a timer, a part of the stream. The person doesn't know programming, and how it is built is theirs to decide. Agents pick everything inside those choices.

**Look first.** Find out what already does this: an app or a free tool they could just use, or a part of an existing project. Read `rig.md` for what is installed and which PC is which. If something existing would do, that is the first option you offer.

**Their choices**, one question at a time with the question tool, only the ones that are really open:

1. **What kind of thing it is.** For example a window on this PC, a page in the browser, something that runs by itself on a timer, a bot in Twitch or Discord chat, a part of the stream, a phone app.
2. **Where it runs**, and whether it has to keep working while they are live.
3. **Where its data lives**, and what happens to it if the PC dies: a file on this PC with a backup, an online service, an account.
4. **What it signs in to, what reaches the internet, and what it costs.**

Give two or three options for each, your recommendation first. Each option says, in plain words with no programming terms:

- what they would see and do, day to day;
- the pros and cons: how long it takes to build (an evening, a weekend), how they open it, whether it works while they are live, what it costs (free, a one-off, monthly), how hard it is to change later, and what could go wrong.

Explain any term you cannot avoid with an example from their own setup. Write each answer into the project's `decisions/` as it settles, the way `decisions/README.md` in the kit says, so no later thread asks again.

**Then you pick the tools**: the language, the libraries, how it is laid out. Prefer what this PC already has and what other projects here use, when it fits their answers. An install is a change like any other: back it up, write the undo down. List each pick in the recap with the option you did not take.

**Every app gets the same base**, made with the project, whatever it is built with. Each is one command or one step, written in the project file under "How to run, test, try out and release":

- **Tests** that need no internet and no logins, and touch only temp folders. One command runs them all. Every bug gets a test that fails without the fix.
- **A try-out mode** that runs it on copies, with its data in a folder you name, and with posting, sending and sign-ins off.
- **Its own copy to run.** Their shortcut, scheduled task or service runs a copy in `~/apps/<name>`, never the folder agents edit.
- **One release command.** It takes the newest commit, never unsaved edits, runs the tests on exactly that, then switches it into `~/apps/<name>`, keeping the app's own data, and adds a line to `RELEASED.txt` there. A failure leaves the running version as it was, and running it again finishes a half-done one.
- **A check an agent can run without their screen**: a check script that drives the app on copies, or a hidden desktop when `rig.md` names one.
- **GitHub.** A private repository under their account as `origin` (`gh repo create <name> --private`), and a workflow that runs the tests on every push and pull request, on the kind of PC it runs on (`windows-latest` for Windows).
- **A red pull request cannot merge.** Once the workflow has run, make its check required on the main branch. `gh api repos/OWNER/REPO/commits/main/check-runs --jq '.check_runs[].name'` gives its name. Write this to `ruleset.json`, with that name in place of `test`:

      {"name": "main needs green checks", "target": "branch", "enforcement": "active",
       "conditions": {"ref_name": {"include": ["~DEFAULT_BRANCH"], "exclude": []}},
       "bypass_actors": [{"actor_id": 5, "actor_type": "RepositoryRole", "bypass_mode": "always"}],
       "rules": [{"type": "required_status_checks", "parameters": {"strict_required_status_checks_policy": false,
         "required_status_checks": [{"context": "test"}]}}]}

  Then `gh api -X POST repos/OWNER/REPO/rulesets --input ruleset.json`, and see `required_status_checks` in `gh api repos/OWNER/REPO/rules/branches/main --jq '.[].type'`. The bypass lets the person's own account, and `bin/commit` working on main, push straight to main. A pull request then waits for the check, though the same bypass lets the person's account merge one red on purpose: agents never do, because they never merge their own pull requests. GitHub refuses this for a private repository on a free account: then say in the recap that only the agents' own wait for the checks guards main.

**First version.** Build the smallest version that does one real thing, see it working in its try-out mode, and show them a picture. Releasing it follows "Switch it in" in `skills/build/SKILL.md`: on full send, release it and open it the way they will; on full stop, leave it ready and tell them how to try it. Then grow it one change at a time with the same skill.

## Agree the project file

Draft the project file in the chat and wait for a yes. Nothing is made before that.

It is a heading with the project's name, then the five answers in their words, and for an app the "How to run, test, try out and release" commands. Leave out status, history, anything your instructions already say, and anything an agent can find by looking. Longer notes go in a folder called notes, with one "before this, read that" line pointing at each.

## Make the place

After their yes, in this order:

1. **The folder.** If the work already lives in a folder, use it. Otherwise make one in their home folder, named for the project.
2. **The files.** `CLAUDE.md` as agreed, and a folder called `decisions/` holding the choices made so far.
3. **Its history.** If the folder is not a git repository, make it one, and save with `bin/commit`.
4. **T3.** Add the folder to T3 as a project yourself, with the tool `t3_project_create`: the folder as `workspaceRoot`, the project's name as `title`. Only if you have no such tool, ask the person to add the folder as a project.

## List it and check

Add one line to `projects.md` in the kit, in the form that file shows, with the folder's full path. Run `bin/check` from the kit: the project file has a size limit, and every file it points to has to be there. Commit both folders.

Tell the person the project is in T3 under its name, that work on it starts from a new thread there, and how to open what was built.

## Ending a project

When they are done with one, move its line out of `projects.md` into a file under the kit's `archive/` folder, with the date. The project folder itself stays where it is unless they say otherwise.
