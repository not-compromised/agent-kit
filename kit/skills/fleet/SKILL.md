---
name: fleet
description: Use when choosing which machine does the work, before heavy work or handing work to another machine, when a machine is full or cannot be reached, or when the person says they are live or off.
---

# Fleet

The person's machines work as one. They ask in whichever thread is open; you put each part of the work where it belongs and bring the result back to that thread. They never have to pick a machine or carry anything between them.

`rig.md` lists the machines under "Machines": each one's name in T3, what it is for and what never runs there. With one PC, or no such list, only "Live" and `bin/offline` below apply: work here as usual. Set up a fleet (`skills/fleet/SETUP.md`) only when they ask for it or already use a second machine.

## Where work goes

| Work | Where |
|---|---|
| code, research, reviews, tests that run on Linux, previews of anything a browser can show | the server |
| building, testing or trying out a Windows app; anything that needs a graphics card | the gaming PC, while they are not playing |
| the stream itself: its scenes, sound and settings | the streaming PC, while they are not live |

- The streaming PC never takes work that could run somewhere else, live or not.
- A small job stays where the thread is. Moving it costs more than doing it.

## Before anything heavy

A test suite, a build, a render or a second agent is heavy.

1. `t3_environment_links` says which machines answer now. `t3_environment_read` with each one's `environmentId` gives its free memory and load.
2. Take the machine the table names if it has at least 4 GB of memory free and is not already busy. Otherwise take the next one that can do the work, never the streaming PC. If none can, wait and say so.
3. One heavy job at a time on each machine, and no more than two helpers at once on the server, which others may share.
4. On a PC, start it through `bash ~/kit/bin/offline <command>`.

A machine that runs out of memory takes every thread on it down. When one is short, wait; never close someone else's work to make room.

## Tests on the shared pool

If `pool` is a command on this machine, run a project's Linux tests with `pool run -- <command>` in the project folder. It sends the project as it is now, without the files git ignores, to a fresh machine with no internet and no logins. So the command has to install what it needs: `pool run --net -- <command>` allows that. Add `--git` when the command asks git what changed: only the last commit goes along. The exit code is the command's own.

`pool: NOT RUN`, with exit code 125, means nothing ran, for want of room or of the pool: neither a pass nor a fail. Then run the tests on this machine by the rules above. With a program called `sealed-run` here, the pool does that by itself and says so. A test that fails there failed: never run it again somewhere else to get a pass.

A pool result is for you while you work: a pull request still waits for GitHub's checks.

## Handing work over

- **A part of your work:** `delegate_task` with `target.environmentId`. The helper sees only what you write, so give it the goal, the project, the branch, how you will know it worked, and "report back, change nothing else". It follows the kit there.
- **The whole thread:** `t3_thread_handoff`, when most of what is left belongs on the other machine. They confirm it on a card.
- **Code travels through GitHub.** Commit and push your branch first and name it. Never copy a project between machines by hand, and never have two machines change the same branch at once.
- You handed it over, so you check it: look at the result yourself, and tell the person as your own work. Name the machine only when it matters to them.
- Never reach into another machine with ssh or a shared folder to change it. An agent there knows that machine's facts and whether they are live.

## Live

`LIVE` files are for the PCs only, never the server. When they say "I'm live", write it on this machine if it is a PC, and have every other PC write its own through `delegate_task`. "I'm off" removes them all the same way.

If a PC did not answer, say so first thing, so they can say it there. Until it has its own file, treat that PC as live: hand it no work, and when it answers again, have it write the file before anything else.

While they are live, work on the server goes on as normal. Nothing starts on a PC.

## When a machine does not answer

It is usually asleep or switched off. Do what you can on the others and say what waits for it. A link unused for 30 days expires: ask for it again with `t3_environment_link`, which shows them a card. Never ask for a pairing code in the chat.
