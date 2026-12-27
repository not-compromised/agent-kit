# agent-kit

A small system for working with coding agents, meant to be handed to someone else and grown from there. The person says what they want. The agent looks, backs up, makes the change, sees it working, cleans up, and says how to undo it. The kit keeps a storehouse of decisions, gives each project its own short instructions, and culls itself.

It is written for someone who games and streams and runs Claude Code in T3, on one PC or on a few machines that work together. The kit needs no GitHub account. Give it one, and the kit stays the same on every PC the person uses.

## Installing

Give your agent the link to this repository and say: install this. The rest of this section is written for that agent.

Change nothing on the PC beyond these steps.

1. Check that Git is installed with `git --version`. On Windows it has to be Git for Windows, which also brings the bash the kit's script runs in. On Linux the system's own git and bash do. If it is missing, tell the person and ask before installing anything.
2. Look before you change anything. The kit lives in a folder called `kit` in the person's home folder, written `~/kit` in every file. On Windows that is `C:\Users\<name>\kit`.
   - If `~/kit` already exists, stop and tell the person. Never overwrite it.
   - If there is no `.claude` folder in the home folder, Claude Code has not been run for this user. Stop and say so.
   - If `~/.claude/CLAUDE.md` exists and is not empty, read it. If it holds a password, a key or a token, do not show it or copy it: tell the person it is there and ask them to take it out. Otherwise tell them what it says and ask what to keep. Go on only with their yes.
3. Clone this repository into a scratch folder and copy its `kit` folder to `~/kit`. Write the scratch clone's commit (`git rev-parse HEAD` there) into `~/kit/UPSTREAM`, so `bin/update` knows which version the kit started from.
4. If there was an old `~/.claude/CLAUDE.md`, move it into `~/kit/archive/replaced/`, which the kit's history leaves out. Add the lines the person wanted kept under a heading of their own at the end of `~/kit/core.md`. `core.md` is the master copy: from now on it is edited there, and `bin/sync` copies it to `~/.claude/CLAUDE.md`, which Claude Code loads into every thread.
5. Turn off Claude Code's own memory, so facts go into the kit instead of a folder only one thread reads: copy `~/.claude/settings.json` into `~/kit/backups/` if it exists, then set `"autoMemoryEnabled": false` in it, keeping everything else. In the same file, add the kit's two hooks and take out `"autoCompactEnabled": false`, the way the setup skill (`kit/skills/setup/SKILL.md`, step 2) shows.
6. In `~/kit`, run `git init`, then `git config core.hooksPath bin/hooks`, then commit everything. This is the person's own history. Do not connect it to this repository. If Git does not know who they are, ask what name and email to use and set them for this folder only. The hooks run `bin/sync` after every commit and pull, so the first commit puts `core.md` where threads load it.
7. Run `bash ~/kit/bin/check`, on Windows with the bash that came with Git for Windows. A `bash` that opens WSL is the wrong one. Every line must start with `ok` except one, which says setup has not been run. Anything else: fix what it names, or tell the person what it says.
8. Delete the scratch folder. Add `~/kit` to T3 as a project yourself, with the tool `t3_project_create`: the folder as `workspaceRoot`, and `kit` as `title`. Only if you have no such tool, ask the person to add the folder as a project. Then tell the person: open a new thread in the project called kit and say "set up".

It has to be a new thread. A thread is given `~/.claude/CLAUDE.md` only when it starts, so this one never had it.

## More than one PC

When the person runs Claude Code on a second PC, or on a Linux workspace such as a container on a server, put their kit on GitHub as a private repository and give the first PC's `~/kit` that remote. On the new machine, with no admin rights needed:

1. Clone it into `~/kit` and run `git config core.hooksPath bin/hooks`.
2. If `git -C ~/kit config user.email` prints nothing, give this folder the name and email the kit's history already uses: `git -C ~/kit config user.name "$(git -C ~/kit log -1 --format=%an)"`, and the same for `user.email` with `%ae`. Without them `bin/commit` cannot save.
3. Run `bash ~/kit/bin/sync`. Set up `~/.claude/settings.json` as in step 5, and link the council the way the setup skill says (`ln -s` on Linux).
4. Add a heading for this machine to `rig.md`, with dated facts, such as its system and that it has no screen or stream.
5. Run `bash ~/kit/bin/check` until it ends "check passed", save with `bin/commit`, and add `~/kit` to T3 as a project.
6. For projects that take pull requests, `gh auth status` must say it is logged in. If `gh` is missing, it installs without admin rights from its release archive into `~/.local/bin`; ask first. A sign-in is the person's to do.

To make the machines work as one, tell the agent on one of them "set up the fleet". It follows `kit/skills/fleet/SETUP.md`: linking the machines in T3, the T3 features to turn on, which machine does what, previews and the shared test pool.

Agents save with `bin/commit`, which brings in the other machine's commits and sends its own, and every commit, and every pull that brings commits, updates the file threads load with the committed `core.md`.

## Updating a kit

A kit does not follow this repository by itself. When it changes, the person says "update the kit", and their agent runs `bash ~/kit/bin/update`. It fetches this repository and compares each file of its `kit` folder three ways: with the version the kit last matched (in `~/kit/UPSTREAM`) and with the kit's own copy.

- A file only this repository changed is taken, and a new one is added.
- A file only the kit changed is kept.
- A file both changed is left as it is and shown, to settle with the person.
- A file this repository removed moves to the kit's `archive/`. If the kit had changed it, it stays and is shown.
- `rig.md`, `projects.md` and everything not in this repository's `kit` folder are never touched.
- `core.md` is only shown: it changes with the person's yes to the words, the way it says.

It also prints what this repository's `NEWS.md` says changed since, for the agent to tell the person. It changes nothing until it is run again with `--apply`. A file it cannot write is shown as FAILED and left whole; `--apply` runs again once it is free. An update `--apply` started is finished at the same version of this repository, even if it has moved on. Once every CONFLICT and CORE line is settled with the person, `--done` checks that nothing it should take is still missing and records that version. Save the files it names with `bin/commit`.

A kit set up before `bin/update` existed has neither the script nor `UPSTREAM`. Its agent first copies `kit/bin/update` from this repository into `~/kit/bin/`, then runs it as above. With no record of where the kit started, that first update shows every file that differs once, and asks for core.md to be compared by hand. A file the person had deliberately removed comes back as ADDED and can be removed again. After `--done`, later updates sort themselves.

## What is in here

- `kit/` is what gets installed. It becomes the other person's kit folder.
- `tests/` checks the kit's script.
- `NEWS.md` says, in plain words for the person, what each change to the kit means for them. Every change that alters what agents on the kit do adds an entry at the top.

Nothing in `kit/` is an instruction to an agent working on this repository. It is a product.

## Inside the kit

| File | What it is |
|---|---|
| `core.md` | the master copy of `~/.claude/CLAUDE.md`, loaded into every thread: how the person works, the words, when to stop, the rules that always hold, the recap |
| `CLAUDE.md` | the kit folder's own short instructions, as the person's home project |
| `START-HERE.md` | the one thing the person does after the install |
| `rig.md` | dated facts about each machine |
| `projects.md` | one line for each project |
| `decisions/` | one short file for each decision about the whole PC |
| `changes/` | one file for each change to the PC and to its apps' settings, with the backup and the undo |
| `previews/` | one file for each project with a preview, saying how it starts |
| `skills/` | setup, build, fleet (which machine does what), preview, grilling, review, pull-request, new-project, stream-project, cull, council (started only by the person, with `/council`) |
| `archive/` | everything that was cut or replaced |
| `bin/check` | fails when the file every thread loads is missing, differs from `core.md` or is not the kit's, the hooks are off, a script is not in the history, Claude Code's own memory is on, auto-compact is off, the kit's Claude Code hooks are missing, a file is over its size limit, or a pointer leads nowhere |
| `bin/claude-hooks/` | two Claude Code hooks, run from `~/.claude/settings.json`: `ask-with-tool` sends a reply that ends on a question in plain text back once, to be asked with the question tool, because T3 shows such a thread as done; `no-raw-commit` refuses `git add` and `git commit` typed by hand in the kit and the projects |
| `bin/update` | brings the kit up to date with this repository, keeping the person's own changes and files, and shows what needs their say |
| `bin/pr-check` | fails a pull request whose title has no type, whose description keeps Claude Code's footer, has no signature line, is over 400 words, names commit IDs or test counts, or changes what people see without a before and an after picture; for one already open, also while a check on its newest commit is red or still running (`--wait` waits for them first) |
| `bin/pr-shot` | uploads screenshots to the person's own public `pr-media` repository, making it the first time, and prints the Markdown that shows them in a pull request; refuses for a private project |
| `bin/preview` | on a Linux server: shows a branch of a project at that project's fixed address, on the person's own Tailscale only, and only once the new version has opened on a port and a copy of the data of its own |
| `bin/offline` | runs a render, a big copy or an install only while the person is not live, asking `bin/live` when the kit has one and the `LIVE` file otherwise |
| `bin/commit` | saves only the files a thread names, so threads working at once never save each other's half-done work, then sends them to GitHub when there is a remote |
| `bin/sync`, `bin/hooks/` | copy the committed `core.md` to `~/.claude/CLAUDE.md` after every commit and every pull that brings commits, keeping a hand-edited copy in `archive/replaced/` first |

## Testing

    bash tests/run.sh

It also runs `tests/hooks.sh`, which feeds the Claude Code hooks the JSON Claude Code sends them, and `tests/preview.sh`, which runs real pages through `bin/preview` with stand-ins for systemd and Tailscale.

Every pull request runs it on Linux and on Windows, under the bash that comes with Git for Windows.

## What the checks cannot do

- `bin/check` proves the file is in place and is the kit's. Only a thread that shows "The words" in its own instructions proves Claude Code loads it, which is the first thing setup looks for.
- A rebase that stops on a conflict and is then aborted can leave `~/.claude/CLAUDE.md` holding the other PC's rules until the next commit or pull. `bin/check` reports it, and `bin/sync` puts it right.
- Nothing stops an agent that ignores the file. Seeing work working before handing it over, backing up first and holding still while the person is live are instructions; only asking with the question tool and saving through `bin/commit` have hooks behind them, and `bin/offline` only helps an agent that uses it.
- The question hook reads the end of the reply only: a question asked earlier in it, or one without a question mark, gets through.
- The commit hook guards against habit, not against an agent set on getting round it: `eval`, `$(...)`, an encoded PowerShell command or a command over 20,000 characters get through.
- `bin/check` reads `settings.json` without a JSON parser, which Git for Windows lacks: it checks that each event holds the kit's command, and for `PreToolUse` the matcher too, but not that they sit in the same entry.
- `bin/pr-check` reads the description's words, not its meaning: it cannot tell a true check from a made-up one, or a picture of the change from any other picture. It finds files people see by their type and a `ui/` folder only.
- `bin/pr-check` trusts what `gh pr checks` reports for the newest commit. Run on the pull request's branch, it waits until GitHub has the commit just pushed; run elsewhere, it cannot tell. While none of a project's required checks has started yet, it goes by every check, so a fast check that is not required can pass it early. A project with no checks at all never passes it: the agent says so in the recap. It cannot stop an agent that never runs it.
- `bin/preview` runs a branch's code as the person, with no wall around it: it is for their own branches. Who on their Tailscale can open a preview is up to its access rules. It cannot tell what a page does. That a preview sends nothing, signs in to nothing and holds no real data is up to the project's own preview mode.
- Which machine gets the work is an instruction, apart from T3's own load balancing of new threads. T3 reports a machine's free memory at that moment, not what is about to use it, and nothing stops two threads from starting heavy work at once.
- `bin/offline` in a kit without `bin/live` goes by the `LIVE` file alone, as "I'm live" defines it there; a stream started without saying so is not seen.

## What has not been tried

- The fleet steps, the balancing between machines and `bin/preview` have not run on a person's own machines. The swap, the way back and a run cut off halfway were seen working once under a real systemd; Tailscale was a stand-in.
- No agent has installed this from the link on a real PC. One person's kit was set up from an earlier version and then moved to this one by hand.
- The script runs on Windows only in this repository's tests. On Linux, installing and joining a kit from GitHub were run in a throwaway home folder, not yet on a real workspace. Claude Code loading the file on Windows was not tried.
- No agent has added the kit or a project to T3 from these instructions on a real PC. The T3 tool they name was tried once, on Linux.
- The hooks were seen working in Claude Code on Linux (a hand commit refused, a plain-text question sent back once), and their tests pass under Git for Windows. They are installed on one person's two Windows PCs but have not yet been seen firing in T3 there, nor tried on macOS.
