# What changed in the kit

Newest first. Each change adds its own `## ` entry, dated, saying in plain words what agents on the kit now do differently; older entries are not edited. `bin/update` shows the entries that are new to a kit, for its agent to pass on.

## 2026-12-18: agents wait for the checks, and the kit works on Linux

- After every push to a pull request, your agent now waits for GitHub's checks to finish. If one goes red, it reads why, fixes it with a test, pushes and waits again. It tells you a pull request is ready, or asks for a review, only once every check is green. `bin/pr-check` refuses "ready" while a check is red or still running.
- Before pushing, it runs the project's own check command when the project names one, such as `tools/check_change.py` in Clips.
- It never merges its own pull request in a project where the owner does the merging.
- A new project's GitHub copy now also refuses to merge a pull request whose checks are red.
- The kit can be set up on a Linux workspace, such as a container on a server, next to your Windows PCs. "Update the kit" works the same on both.
