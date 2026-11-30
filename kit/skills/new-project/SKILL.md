---
name: new-project
description: Use when the person asks for a new project, or when work turns out to need a place of its own.
---

# New project

A project is one kind of work with its own folder and its own decisions. The person asks for one and you set all of it up, in T3 too. T3 groups the threads. The project file is for something else: each line in it has to change what an agent does in that folder.

For the stream itself, follow `skills/stream-project/SKILL.md`, which does the looking first.

## Ask five things

One at a time, recommendation first. Look before asking. If the work already has a folder, what is in it answers some of them. A `CLAUDE.md` or an `AGENTS.md` already there is never overwritten: read it, tell the person what it says, and agree with them what stays.

1. **What is this, and who sees it?** Two sentences. Viewers, or only them?
2. **Where does it live?** Its folder, and any app settings outside it that the work changes.
3. **How do you check it?** What they open or do to see it working. The proof of every change here is built from this.
4. **What is different here?** A reason to stop that is not on the stop list in your instructions, or one that does not apply here.
5. **What should an agent read first?** Only if there are longer notes worth pointing at.

## Agree the project file

Draft the project file in the chat and wait for a yes. Nothing is made before that.

It is a heading with the project's name, then the five answers in their words. Leave out status, history, anything your instructions already say, and anything an agent can find by looking. Longer notes go in a folder called notes, with one "before this, read that" line pointing at each.

## Make the place

After their yes, in this order:

1. **The folder.** If the work already lives in a folder, use it. Otherwise make one in their home folder, named for the project.
2. **The files.** `CLAUDE.md` as agreed, and a folder called `decisions/`.
3. **Its history.** If the folder is not a git repository, make it one.
4. **T3.** Add the folder to T3 as a project yourself, with the tool `t3_project_create`: the folder as `workspaceRoot`, the project's name as `title`. Only if you have no such tool, ask the person to add the folder as a project.

## When the project is a program

When the project is a program the person runs, such as an app or something on a timer, three more things, made with the project:

- **Tests.** A folder of tests that need no internet and no logins, and one command that runs them, written in the project file. Every bug a review or the person finds gets a test that fails without the fix.
- **Its own copy to run.** The person's shortcut and any scheduled task run a copy in `~/apps/<name>`, never the project folder agents edit. A script in the project switches a new version in: it runs the tests, then copies the saved version across. Until then the person keeps using the last one.
- **CI.** When the project has a GitHub remote, a workflow runs the same tests on every push, on the person's kind of PC (`windows-latest` for Windows).

## List it and check

Add one line to `projects.md` in the kit, in the form that file shows, with the folder's full path. Run `bin/check` from the kit: the project file has a size limit, and every file it points to has to be there. Commit both folders.

Tell the person the project is in T3 under its name, and that work on it starts from a thread there.

## Ending a project

When they are done with one, move its line out of `projects.md` into a file under the kit's `archive/` folder, with the date. The project folder itself stays where it is unless they say otherwise.
