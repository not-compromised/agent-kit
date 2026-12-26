# What changed in the kit

Newest first. Each change adds its own `## ` entry, dated, saying in plain words what agents on the kit now do differently; older entries are not edited. `bin/update` shows the entries that are new to a kit, for its agent to pass on.

## 2026-12-26: your PCs and your server work as one, and you get previews

- Your agents now choose the machine. Code, reviews and tests go to the server when it has room, Windows apps to the gaming PC while you are not playing, and nothing goes to the streaming PC that could run somewhere else. They look at how busy a machine is first, and hand work to each other without you carrying anything. This starts once the fleet is set up: say "set up the fleet" in a thread in the kit project.
- With one PC nothing changes.
- That setup also goes through the T3 features worth turning on. Your agent does what it can and gives you the few clicks that are left.
- Each app that runs as a page can have a preview: one address that never changes, opened from your PCs or your phone, showing the newest work on made-up data. A version that does not open never replaces the one you were looking at.
- "I'm live" said in one thread now counts on both PCs, and your agent tells you if one of them did not get it. This needs your yes to two new lines in your rules file, like the lines that tell every agent about the fleet and previews.
- If you were given access to a shared test pool, your agents on the server run tests there first.

## 2026-12-24: shorter instructions, and you see bigger changes first

- The rules and skills are shorter: your agent reads about a fifth less before it changes something. What it must stop and ask you about is the same.
- Your own rules file changes only with your yes, and your agent shows you the new words first. The next two changes start once you say yes to them.
- When you say neither "full send" nor "full stop", a bigger change you would see or hear now stops as soon as there is something to show. Your agent shows you, then asks which word. Before, it tested and reviewed all of it first, even if you then wanted something else. A small change that one step undoes is still just done.
- A recap opens with Done, Waiting on or Stopped, and ideas are numbered so you can answer by number.
- Work starts with one line saying what you will see when it is done, and is checked against that line.
- Questions come with a recommendation. When you have a real choice to make, they also say what you would see, how likely the problem is and what your options are.

## 2026-12-18: agents wait for the checks, and the kit works on Linux

- After every push to a pull request, your agent now waits for GitHub's checks to finish. If one goes red, it reads why, fixes it with a test, pushes and waits again. It tells you a pull request is ready, or asks for a review, only once every check is green. `bin/pr-check` refuses "ready" while a check is red or still running.
- Before pushing, it runs the project's own check command when the project names one, such as `tools/check_change.py` in Clips.
- It never merges its own pull request in a project where the owner does the merging.
- A new project's GitHub copy now also refuses to merge a pull request whose checks are red.
- The kit can be set up on a Linux workspace, such as a container on a server, next to your Windows PCs. "Update the kit" works the same on both.
