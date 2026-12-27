---
name: preview
description: Use when showing the person work that is not switched in yet, or setting up, sharing or clearing a project's preview.
---

# Preview

A preview is the work running beside the live version, on made-up or copied data, where the person can open it and click around. Each project has one, at an address that never changes, so the link they saved always shows the newest thing.

## Which kind

- **A page a browser can show** (a site, a bot's control page, an app with a web page inside): `bin/preview`, on the server. They open it from any PC or their phone.
- **A Windows app:** its try-out mode on the gaming PC, opened from a copy, never the installed one, with a picture in the chat. If its window is a web page underneath, offer once to give it a page mode, so it gets a real preview.
- **The stream:** a duplicated scene collection or profile, a picture, and never while they are live.

## Show it

On the server, in any folder:

    bash ~/kit/bin/preview show <project> <branch>

From a thread on a PC, push the branch and have an agent on the server run it (`skills/fleet/SKILL.md`).

It builds the branch and tries it out on a copy of the data while the old one still shows. Only a version that opens takes its place. The last line is what you act on:

- `SHOWING <address>`: open it, use the part that changed, take a picture, then give them the picture and the address alone on a line.
- `NOT SHOWN`: it says why, and whether the last one is still up. Another thread's branch may be up: ask before `--replace`.
- `HERE ONLY`: it runs, but not on their other devices. Do what the line says.

Say what is made up in it, and that nothing they do there touches the real thing.

`preview status` lists every preview, `preview log <project>` shows its last lines, and `preview stop <project>` takes one down and keeps its data.

## After

Once the work is merged or dropped, run `preview show <project> main`, so the address shows the real current version. The preview itself stays up.

## Set one up

1. The project needs a command that starts it as a page. It must listen on `$HOST` and `$PORT` and on nothing else, and keep everything it saves in `$PREVIEW_DATA`. If it has none, add one as a change of its own. `bin/preview` watches that port, not others, and stops the page within seconds if other machines could reach it.
2. With `$PREVIEW` set, it sends, posts, buys and signs in to nothing.
3. Write `previews/<project>` in the kit. Only `folder`, `port` and `run` are needed:

       folder=~/my-app
       port=8801
       setup=npm ci
       seed=node tools/preview-data.js
       run=npm start
       memory=1500M

   `setup` runs for each new version, in its folder, without the data. `seed` runs once, to fill `$PREVIEW_DATA` with made-up data, or a copy with names, logins and messages taken out. `memory` is the most it may use. Each project gets its own port.
4. Never put a password, a key or a real account in this file, the data or the project. If a page cannot work without one, show it without that part.
5. `preview show <project> main`, open the address yourself, and save the file with `bin/commit`.

A preview runs the branch's code on the server as them. Show only branches they or their agents wrote, never a stranger's pull request.

Only devices their Tailscale lets in can open a preview. Never use Tailscale Funnel or any other public address for one: `bin/preview` takes previews down when Funnel is on.
