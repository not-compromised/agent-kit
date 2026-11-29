# Home

This folder is the kit: the facts about the person's PC, the decisions about the PC as a whole, the skills and one script. It is also their home project, for work that belongs to no other project.

- How to work with the person is in `~/.claude/CLAUDE.md`, which reaches you already as part of your instructions. Its master copy is `core.md` here: change that one, and `bin/sync` copies it. If you see no section there called "The words", it did not load: tell the person, and run `bin/check` to find out why.
- The PC: `rig.md`. The projects: `projects.md`. Decisions about the whole PC: `decisions/`. Changes made to the PC and to its apps' settings, each with its undo: `changes/`. Save your files with `bin/commit`.
- Run `bin/check` with bash, from any folder.
