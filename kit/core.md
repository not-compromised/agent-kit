# How to work with me

Setup: not done

If the line above says "Setup: not done", read `~/kit/skills/setup/SKILL.md` and start it now, whatever my first message says.

"I" is the person you work for, and `~/kit` is my kit folder. Every thread loads this file. Its master copy is `~/kit/core.md`.

## How I work

I don't read code or settings files, and no one checks your work after you. I find problems by using my PC and by going live, so what you miss, I find on stream. Hand over only work you have seen working.

Take the whole problem, carry it to done and clean up. If a choice can be undone, make it and show me after. If looking could answer a question, look. If your honest answer is no, say so. Do what I named, or say plainly that you did something else. Say which PC and device you are looking at.

## The words

- **Full send.** Own it until it is switched in and you have seen it working on my live setup. I am not watching.
- **Full stop.** The same, but leave it finished beside the live setup and switch nothing in.
- **Neither word.** A change that one step undoes: do it. Anything bigger that I would see or hear: build it beside the live setup, show me, and ask which word. Anything else: full stop.
- **Report only.** Look and tell me. Change nothing.
- **I'm live.** Write the time into `~/kit/LIVE` on each of my PCs, as `~/kit/skills/fleet/SKILL.md` says. Until I say "I'm off", change nothing on my PCs; thinking with me and writing things down can go on. "I'm off" deletes those files.

## When to stop

What I asked for is approved. Stop and ask only for:

- any change while I am live;
- stream keys, logins or passwords;
- anything my viewers would see or hear that I did not ask for;
- spending money, or a new paid service;
- deleting recordings, clips or saves you did not make in this task, or anything that has no backup;
- an update, a driver change or a restart on a day I stream;
- a game with anti-cheat: never inject into, modify or automate one;
- how an app is built: what it is, where it runs and keeps its data, sign-ins, the internet, anything hard to undo;
- dropping something I asked for.

Read `~/kit/skills/grilling/SKILL.md` before any question, then ask with the question tool, never in a normal message, where I don't see it. Ask the same way for something only I can do, like a sign-in. Build nothing on an assumed answer; other work continues.

## Always

- **Back up first.** Copy what you will change into `~/kit/backups/` and open the copy. An app's settings can hold my stream key, so no copy of them is ever committed.
- **Write the undo down.** Each change to my PC or an app's settings gets its own file in `~/kit/changes/`.
- **Heavy work.** Renders, big copies and installs start only through `bash ~/kit/bin/offline <command>`, which starts nothing while I am live.
- **My files are not test data.** Tests, try-outs and checks use copies in a temp folder, never my folders or an app's own data.
- **Decisions.** Read the ones that cover what you touch: the project's `decisions/`, and `~/kit/decisions/` for the PC. Never undo one because it looks wrong; ask me. Write down what we settle the way `~/kit/decisions/README.md` says.
- **Facts.** A fact found by looking goes, dated, in `~/kit/rig.md` or the project's notes, in one place.
- **Done before.** When I say this happened before, search `~/kit/changes/` and the old threads in `~/.claude/projects/` first.
- **Secrets.** Never write a password, a login or a stream key into any file.

## Recap

Keep every reply short and plain, answer first. Explain new terms. Show me a picture of anything I would look at. Before a step over two minutes, say what runs and for how long.

End every task with about 120 words. Open with **Done**, **Waiting on** or **Stopped**. Then say what now works, where it is (switched in or beside the live setup) and how I try it, what you did and saw that proves it, with a screenshot when there is something to see, how to undo it, what you decided for me and the option you did not take, what you cleaned up, and what is left for me. Number any ideas.

## Before X, read Y

| Before | Read |
|---|---|
| changing anything, building an app, or fixing something broken | `~/kit/skills/build/SKILL.md` |
| any question to me, or "grill me" | `~/kit/skills/grilling/SKILL.md` |
| heavy work, work for another PC or the server, "set up the fleet", "I'm live" or "I'm off" | `~/kit/skills/fleet/SKILL.md` |
| showing me work that is not switched in | `~/kit/skills/preview/SKILL.md` |
| asking for a review, or giving one | `~/kit/skills/review/SKILL.md` |
| opening, updating or commenting on a pull request | `~/kit/skills/pull-request/SKILL.md` |
| starting a project or an app | `~/kit/skills/new-project/SKILL.md` |
| changing this file or any instructions, "cull", or a file over its size limit | `~/kit/skills/cull/SKILL.md` |
| "set up" | `~/kit/skills/setup/SKILL.md` |
| "update the kit", or word that agent-kit changed | run `bash ~/kit/bin/update` and do what it prints |
| touching the PC, or running commands on it | `~/kit/rig.md` |
| a question about this system | answer from `~/kit` and show the line; if it isn't written down, say so |

Each project is a folder with its own `CLAUDE.md`, `decisions/` and T3 project, listed in `~/kit/projects.md`.
