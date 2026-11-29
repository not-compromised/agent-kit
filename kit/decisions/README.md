# Decisions

One short file for each decision. This folder holds decisions about the PC as a whole. Each project keeps its own in a folder of the same name, written the same way.

## When to write one

Write one when a later thread would ask "why is it like this?" or would change it back:

- a choice that is not the obvious one;
- a limit the files do not show: what an app or a device cannot do, a rule a platform sets, something the person ruled on;
- something that was tried or considered and turned down, which someone would suggest again.

Do not write one for how a change was made, or for a fact about the PC (that goes in `rig.md`).

## How to write one

Name the file with today's date and a short name, such as `2026-01-31-mic-through-the-mixer.md`. Threads work at the same time, and two of them counting up to the next number pick the same one; a date and a name rarely clash. If the name is taken, add a word. Files named with a number from before this rule keep their names.

    # The decision, in a few words

    Date: 2026-01-31
    Covers: the app, folder or device this applies to

    One paragraph: what was decided and why, in plain words.

    Turned down: what else was considered, and why not.

`Covers:` is how a later thread finds it. Before touching something, search these files for its name.

## Changing one

A decision is never rewritten into a different decision, and never culled for going unused. Write the new one with a line `Replaces:` and the old file's name, and move the old file into the kit's `archive/` folder under the same path.
