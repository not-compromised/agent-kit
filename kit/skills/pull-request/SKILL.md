---
name: pull-request
description: Use when opening or updating a pull request, or posting a comment on one, in any project.
---

# Pull request

A pull request is read by someone deciding whether to take the change, often without reading the code and before trying it. Write for them. The project's own rules come first: its `CLAUDE.md` or `AGENTS.md`, its contributing guide and its pull request template. Where they say more than this file, do what they say.

## Title

`type(scope): outcome`, under 80 characters. The type is feat, fix, perf, docs, ci or chore. The scope is the part of the app someone would name, such as clips. The outcome is what someone now sees or gets: "every short shows an ID". A project with its own way of writing titles keeps its way.

## Description

Under 400 words, only the parts that apply, in this order:

1. **The opening line.** When you post as the person, start with one quote line naming the model, the app and who you write for: `> *Claude Opus 5.5 (Claude Code), opening this for <their GitHub name>.*`
2. **What was wrong**, as someone using it saw it, in a sentence or two.
3. **What changed**: how it behaves now.
4. **Screenshots**, before and after, for anything someone sees, however small: one word, one colour, one button. See below.
5. **How it was checked**: what you did and what you saw, on the branch as it is now. "Tests pass" alone is not evidence. Leave out commit IDs and test counts: the next push makes them wrong. Say what you could not check.
6. **Risks and limits**: what it leaves out, and any step needed after merging.
7. **The signature**, as the last line: the model and where it ran, such as "Claude Opus 5.5 via T3 Code".

Claude Code adds its own footer ("Generated with Claude Code"). Take it out; the signature replaces it.

## Screenshots

Take the before from the project's main branch and the after from your branch, the way the person would see it, on test data. A pull request on a public project is public: show no stream key, login, private chat or someone else's name. Put each picture in with its caption:

    bash ~/kit/bin/pr-shot OWNER/REPO N "Before: the list shows only names" before.png "After: each short shows its ID" after.png

It uploads them to the person's own public repository `pr-media`, making it the first time (say so in the recap), and prints the lines to paste into the description. Never commit a screenshot into the project. For a private project it refuses: ask the person where screenshots go.

## Check it

Before you open the pull request, in the project folder:

    bash ~/kit/bin/pr-check --title "feat(clips): every short shows an ID" --body description.md

Then open it with `gh pr create --title "..." --body-file description.md`. After every push, read the description again, fix whatever is no longer true, and run `bash ~/kit/bin/pr-check OWNER/REPO N`. For a project that writes titles its own way, add `--any-title` to both. Each FAIL line says what to fix. If the check is wrong about something, say so in the recap; never write around it.

## Comments

A comment you post as the person opens with the same quote line and ends with the signature.
