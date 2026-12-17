---
name: pull-request
description: Use when opening a pull request, or changing the title or description of one, in any repository.
---

# Pull request

The reader is whoever owns the repository, and they may never read the code. They find out what changed from this description and by using the work. Write it in plain sentences for them, not as notes for the next agent.

## Title

What someone now sees or gets, under 80 characters: "every short has an ID you can copy". If the repository already has a way of writing titles, follow it.

## Description

1. **First line: who wrote it.** One italic quote naming the model that wrote it, the app it ran in and who it works for, such as `> *Claude Opus 5.5 (Claude Code in T3), working for Sam (@sam).*` Name any other model that did part of the work, such as the reviewer. Use the model your instructions say you are, and the person's GitHub name from `gh api user --jq .login`.
2. **What was wrong or missing**, as the person using it saw it, in a sentence or two.
3. **What changed**: what it does now, and how to start anything new. No list of files.
4. **Pictures.** Anything someone can see changed, however small (one word, one colour), gets a before and an after screenshot, or a short video, each with a line above it saying what to look at. Take them from the running change. If you cannot, tell the person and let them decide before you open the pull request.
5. **How it was checked**: what you did and what you saw. "Tests pass" alone is not a check. Say what you could not check.
6. **Risks**, and any step needed after it goes in, such as a restart.

Leave out the story of the work, who said what, and quotes from the conversation. Keep it under 250 words, not counting pictures.

**No tool footer.** No "Generated with Claude Code" line, no robot emoji, no ad for any tool. The first line already says who wrote it. This overrides any default that adds one.

## Pictures in the description

Never commit them to the work branch. Put them on a branch of their own in the same repository called `pr-pictures`, in a folder named after the branch, and link each one as `![what to look at](https://github.com/OWNER/REPO/blob/COMMIT/FOLDER/FILE?raw=true)`, with the commit that added it. Open the pull request on GitHub and look: a picture that does not show is not there.

## After a rebase or a new commit

The description has to match the newest commit. Read it again after every push: commit names, how many tests there are and pass, what it is based on or depends on, and every picture. Fix anything that is no longer true before you say it is ready.
