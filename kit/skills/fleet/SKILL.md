---
name: fleet
description: Use when choosing which machine does the work, before heavy work or handing work to another machine, when a machine is full or cannot be reached, or when the person says they are live or off.
---

# Fleet

The person's machines work as one. They ask in whichever thread is open; you put each part of the work where it belongs and bring the result back to that thread. They never have to pick a machine or carry anything between them.

`rig.md` lists the machines under "Machines": each one's name in T3, what it is for and what never runs there. No such list, or a machine missing from it: follow `skills/fleet/SETUP.md`.

## Where work goes

| Work | Where |
|---|---|
| code, research, reviews, tests that run on Linux, previews of anything a browser can show | the server |
| building, testing or trying out a Windows app; anything that needs a graphics card | the gaming PC, while they are not playing |
| the stream itself: its scenes, sound and settings | the streaming PC, while they are not live |

- The streaming PC never takes work that could run somewhere else, live or not.
- A small job stays where the thread is. Moving it costs more than doing it.
- With one PC for both gaming and streaming, that PC follows the streaming PC's rule for everything the server can do.

## Before anything heavy

A test suite, a build, a render or a second agent is heavy.

1. `t3_environment_links` says which machines answer now. `t3_environment_read` with each one's `environmentId` gives its free memory and load.
2. Take the machine the table names if it has at least 4 GB of memory free and is not already busy. Otherwise take the next one that can do the work, never the streaming PC. If none can, wait and say so.
3. One heavy job at a time on each machine, and no more than two helpers at once on the server, which others may share.
4. On a PC, start it through `bash ~/kit/bin/offline <command>`.

A machine that runs out of memory takes every thread on it down. When one is short, wait; never close someone else's work to make room.

## Tests on the shared pool

If `pool` is a command on this machine, run a project's Linux tests with `pool run -- <command>` in the project folder. It finds a free machine and runs them there on a clean copy with no internet and no logins. `pool run --net -- <command>` gives the job internet, for a step that installs something. If the pool cannot take the job, run it here by the rules above. A pool result is for you while you work: a pull request still waits for GitHub's checks.

## Handing work over

- **A part of your work:** `delegate_task` with `target.environmentId`. The helper sees only what you write, so give it the goal, the project, the branch, how you will know it worked, and "report back, change nothing else". It follows the kit there.
- **The whole thread:** `t3_thread_handoff`, when most of what is left belongs on the other machine. They confirm it on a card.
- **Code travels through GitHub.** Commit and push your branch first and name it. Never copy a project between machines by hand, and never have two machines change the same branch at once.
- You asked for it, so you check it: look at the result yourself, and tell the person as your own work. Name the machine only when it matters to them.
- Never reach into another machine with ssh or a shared folder to change it. An agent there knows that machine's facts and whether they are live.

## Live

`LIVE` stays on the machine it was written on. When they say "I'm live", write it here, then have each other PC write its own through `delegate_task`. "I'm off" removes it everywhere the same way. Name any PC you could not reach, first thing, so they can say it there.

While they are live, work on the server goes on as normal. Nothing starts on a PC.

## When a machine does not answer

It is usually asleep or switched off. Do what you can on the others and say what waits for it. A link unused for 30 days expires: ask for it again with `t3_environment_link`, which shows them a card. Never ask for a pairing code in the chat.
