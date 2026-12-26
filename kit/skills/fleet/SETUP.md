# Setting up the fleet

For the agent told to set up the fleet, or adding a machine to it. Work through it in order. Look first whether a step is already done, and skip it if so, so this can stop anywhere and be picked up again. Do yourself everything that has a tool. Ask the person only for clicks and sign-ins, one at a time, with the question tool, saying exactly where to click.

Nothing here runs on a PC while they are live. The only update it may need is T3's own, in step 1, which waits for their yes.

## 1. Connect the machines in T3

1. **Settings → Sharing & access → T3 Connect** is on for each machine, signed in to the same account. A free account links up to three machines. On a server without a screen, `t3 status` says how it can be reached.
2. **Settings → Environments** shows all of them. Give each a plain name with `t3_environment_preferences_update` (`environmentName`): Streaming PC, Gaming PC, Server.
3. They run the same T3 version. If not, ask, then the **Update** button at the bottom of the sidebar updates the ones that are on. It says which it skipped. The streaming PC only when they are off and not on a day they stream.
4. **Links between machines**, so agents can hand work over: **Settings → Environments → Linked environments → Link**, or `t3_environment_link`, which shows a card.

   | From | To | Access |
   |---|---|---|
   | gaming PC and streaming PC | server | Full access |
   | server and streaming PC | gaming PC | Auto |
   | server and gaming PC | streaming PC | Auto |

   Full access lets an agent on the PCs do anything on the server. Auto lets routine work through and asks them about anything risky, so a PC they play or stream on is never changed freely from outside. Say both before they click. `t3_environment_links` on each machine then lists the other two as answering.

## 2. The kit on every machine

A machine without the kit joins the way the agent-kit README says under "More than one PC". Do it through `delegate_task` to that machine, or have them open a thread there.

`projects.md` is one list for every machine. Write a project's folder as `~/name` when it sits in the home folder. A project that is not on every machine ends its line with the computers it is on, by the name the command `hostname` prints there, such as `(on: MY-GAMING-PC)`. `bin/check` then skips it elsewhere and still misses it where it belongs.

Then `bash ~/kit/bin/check` ends "check passed" on each.

## 3. The projects on the server

For each project the server can work on: if its folder is already there, only add it to T3 (`t3_project_create`). If not, clone it into the home folder first (`t3_project_clone`). Set it up the way its own README says and run its tests once. The stream project stays on the PCs.

## 4. The T3 features to turn on

Choose **All environments** at the top of Settings unless the table names a machine. Set what your tools can (`t3_environment_preferences_update`, `t3_project_update`), then give them the rest as one short list of clicks. A machine that is off keeps its old settings: check it when it is back.

| Where in Settings | Set to | Why |
|---|---|---|
| Environments → **Load balancing** (on each computer they use T3 from) | on; Server **Prefer**, Gaming PC **Less often**, Streaming PC **Manual only** | new threads in a project that is on several machines mostly start on the server |
| Threads → **Snooze until limits reset** and **Resume after usage limits** | on | a thread that hits a usage limit carries on by itself |
| Threads → **Auto-settle merged threads** | on | finished work leaves the list |
| Maintenance → **Continue threads after restarts** | on | an update does not lose work |
| Worktrees → **Start from remote** | on | work starts from the newest version |
| Worktrees → Cleanup → **Delete merged worktrees** | on | old copies do not fill the disk |
| Source control & issues → **Automatically pull** | on | the kit and the projects keep up with GitHub wherever nothing is half-done |
| Providers → **Compact idle threads** | Before the cache expires (beta) | a long thread costs less when they come back to it |
| Providers → Advanced → **Automatically update provider CLIs** | on for Server only | a PC they stream or play on is never changed by itself |
| Sharing & access → **Publish agent activity** | on | their phone says when a thread needs them |
| Sharing & access → **Require approval for new devices** | on | a new device needs their yes |

**New threads** (Threads → New threads → Workspace) is set per project, with `t3_project_update`: `worktree` for an app with pull requests, so threads don't get in each other's way, and `local` for the kit and the stream project, whose files only count in their own folder. Never set `worktree` for all of them.

On their phone: the T3 app, signed in to the same account, with **Settings → Notifications → Device Notifications** on.

## 5. Write down the machines

Put this in `rig.md`, with today's date and what you saw on each machine, not what this example says:

    ## Machines

    | Name in T3 | For | Never |
    |---|---|---|
    | Server | code, reviews, tests, previews | anything that needs a screen |
    | Gaming PC | building and trying out Windows apps, when they are not playing | work during a game |
    | Streaming PC | the stream | anything that could run elsewhere |

Add each machine's `hostname`, memory, disk space, what it shares with others, and which projects are on it. If the facts already in the file were written for one PC, say in their headings which one.

## 6. Previews

Follow "Set one up" in `skills/preview/SKILL.md` for each project a browser can show. If none can yet, prove the way there with a small project called hello, one page that says hello, and stop it again afterwards.

The first time, `bin/preview` may say HTTPS certificates are off: they turn them on at the Tailscale admin page under **DNS → HTTPS Certificates**.

## 7. The shared test pool

If they were given an invite to one, an agent on the server runs `pool enroll <invite>` once. An invite works one time and for a few days, and goes in no file. `pool status` then lists the pool's machines. If `pool` is not a command there yet, whoever runs the pool has to add them: say so in the recap and carry on, because everything else works without it. Run one project's tests through it, and write the command that worked into that project's notes.

## Done when

Show the person each of these working:

- a new thread in an app project starts on the server without them choosing it, while the server is not busy;
- from a thread on the server, an agent on the gaming PC answers a small question about that PC;
- "I'm live" said in one thread leaves a `LIVE` file on both PCs and none on the server, and "I'm off" removes both;
- a preview, or the hello page, opens on their phone;
- `bin/check` ends "check passed" on every machine.

Then recap, with what they still have to click, and which projects have no preview yet.
