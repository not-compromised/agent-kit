---
name: new-project
description: Use when the person starts a project, or when work turns out to need a place of its own.
---

# New project

A project is one kind of work with its own folder, its own decisions and its own plans. T3 groups the threads. The project file is for something else: each line in it has to change what an agent does in that folder.

## Make the place

If the person has not made the project in T3 yet, ask them to, and work in the folder T3 gives it. Change nothing in that folder until they have said yes to the project file below.

## Ask five things

One at a time, recommendation first. Look before asking: what is already in the folder answers some of them.

1. **What is this, and who sees it?** Two sentences. Viewers, or only them?
2. **Where does it live?** This folder, and any app settings outside it that the work changes.
3. **How do you check it?** What they open or do to see it working. Every plan's proof here is built from this.
4. **What is different here?** A reason to stop that is not in `core.md`, or one that does not apply here.
5. **What should an agent read first?** Only if there are longer notes worth pointing at.

## Write the files

If the folder already has an `AGENTS.md` or a `CLAUDE.md`, never overwrite it. Read it, tell the person what it says, and agree with them what stays.

Draft the project file in the chat first and wait for a yes. Then, in the project folder:

- `AGENTS.md`: a heading with the project's name, then the five answers in their words. Leave out status, history, anything `core.md` already says, and anything an agent can find by looking. Longer notes go in a folder called notes, with one "before this, read that" line pointing at each.
- `CLAUDE.md`: one line, `@AGENTS.md`, so both kinds of agent load the same file.
- two folders, `decisions/` and `plans/`.

If the folder is not a git repository, make it one now.

## List it and check

Add one line to `projects.md` in the kit, in the form that file shows, with the folder's full path. Run `bin/check` from the kit: the project file has a size limit, and every file it points to has to be there. Commit both folders.

## Ending a project

When they are done with one, move its line out of `projects.md` into a file under the kit's `archive/` folder, with the date. The project folder itself stays where it is unless they say otherwise.
