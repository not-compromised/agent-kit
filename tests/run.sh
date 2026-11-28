#!/usr/bin/env bash
set -u
umask 022
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/agent-kit-tests.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

passed=0
failed=0
OUT=""
CODE=0

run() {
  OUT="$("$@" 2>&1)"
  CODE=$?
}

expect() {
  local name="$1" want_code="$2" want_text="$3"
  if [ "$CODE" != "$want_code" ]; then
    printf 'FAIL  %s: exit %s, wanted %s\n%s\n' "$name" "$CODE" "$want_code" "$OUT"
    failed=$((failed + 1))
  elif [ -n "$want_text" ] && ! printf '%s' "$OUT" | grep -qF -- "$want_text"; then
    printf 'FAIL  %s: output lacks "%s"\n%s\n' "$name" "$want_text" "$OUT"
    failed=$((failed + 1))
  else
    printf 'ok    %s\n' "$name"
    passed=$((passed + 1))
  fi
}

holds() {
  local name="$1"
  shift
  if "$@"; then
    printf 'ok    %s\n' "$name"
    passed=$((passed + 1))
  else
    printf 'FAIL  %s\n' "$name"
    failed=$((failed + 1))
  fi
}

copied_kit() {
  local dir="$WORK/$1"
  mkdir -p "$dir/home/.claude"
  cp -R "$REPO/kit" "$dir/home/kit"
  export HOME="$dir/home"
  KIT="$HOME/kit"
  CORE="$HOME/.claude/CLAUDE.md"
}

new_kit() {
  copied_kit "$1"
  mv "$KIT/core.md" "$CORE"
}

ready_kit() {
  new_kit "$1"
  sed -i 's/^Setup: not done$/Setup: done 2026-01-01/' "$CORE"
}

new_kit fresh
run bash "$KIT/bin/check"
expect "check fails on a kit that is installed but was never set up" 1 "setup has not been run"
holds "setup is the only thing a fresh install fails on" test "$(printf '%s\n' "$OUT" | grep -c '^FAIL')" = 1

copied_kit notmoved
run bash "$KIT/bin/check"
expect "check fails when the core file was never put where threads load it" 1 "core.md is still in the kit and nothing is at"

new_kit twocores
cp "$CORE" "$KIT/core.md"
run bash "$KIT/bin/check"
expect "check fails when the core file was copied instead of moved" 1 "as well as at"

ready_kit good
run bash "$KIT/bin/check"
expect "check passes on the shipped kit once it is installed and set up" 0 "check passed"

ready_kit lostcore
rm "$CORE"
run bash "$KIT/bin/check"
expect "check fails when the file every thread loads is gone" 1 "no thread is told how to work"

ready_kit foreigncore
printf '# My notes\n\nAlways answer in French.\n' > "$CORE"
run bash "$KIT/bin/check"
expect "check fails when that file is not the kit's" 1 'it has no section called "How I work" "The words"'

ready_kit lookalike
printf 'Setup: done later\n\n## The words I avoid\n' > "$CORE"
run bash "$KIT/bin/check"
expect "check fails a file whose headings only start like the kit's" 1 'it has no section called "How I work" "The words"'

ready_kit lostsection
sed -i 's/^## Recap$/## Reports/' "$CORE"
run bash "$KIT/bin/check"
expect "check names the one section a core file has lost" 1 'it has no section called "Recap".'

ready_kit crlf
sed -i 's/$/\r/' "$CORE"
run bash "$KIT/bin/check"
expect "check passes a core file saved with Windows line endings" 0 "check passed"

ready_kit elsewhere
mv "$KIT" "$HOME/my-kit"
run bash "$HOME/my-kit/bin/check"
expect "check fails a kit that is not the folder kit in the home folder" 1 "Move it there"

mkdir -p "$WORK/my home & co/.claude"
cp -R "$REPO/kit" "$WORK/my home & co/kit"
export HOME="$WORK/my home & co"
KIT="$HOME/kit"
CORE="$HOME/.claude/CLAUDE.md"
mv "$KIT/core.md" "$CORE"
sed -i 's/^Setup: not done$/Setup: done 2026-01-01/' "$CORE"
run bash "$KIT/bin/check"
expect "check passes when the home folder's name has a space and an ampersand" 0 "check passed"

ready_kit big
for _ in $(seq 1 1050); do printf 'word '; done >> "$CORE"
run bash "$KIT/bin/check"
expect "check fails a core file over its limit" 1 "the limit is 1000"

ready_kit pointer
printf '\nRead `~/kit/skills/gone/SKILL.md` first.\n' >> "$CORE"
run bash "$KIT/bin/check"
expect "check fails a pointer in the core file to a file that is not there" 1 "points to skills/gone/SKILL.md"

ready_kit skillpointer
printf '\nThen read `skills/gone/SKILL.md`.\n' >> "$KIT/skills/build/SKILL.md"
run bash "$KIT/bin/check"
expect "check fails a pointer in a skill to a file that is not there" 1 "points to skills/gone/SKILL.md"

ready_kit nolimits
rm "$KIT/bin/limits"
run bash "$KIT/bin/check"
expect "check says it cannot check without the limits" 2 "CANNOT CHECK"

ready_kit projects
mkdir -p "$WORK/projects/stream/decisions" "$WORK/projects/stream/notes"
printf '# Stream\n\nThe overlay my viewers see.\n\nBefore touching audio, read `notes/audio.md`.\n' > "$WORK/projects/stream/CLAUDE.md"
printf 'audio notes\n' > "$WORK/projects/stream/notes/audio.md"
printf -- '- Stream | %s | the overlay\n' "$WORK/projects/stream" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check passes with a well-formed project" 0 "check passed"

rm "$WORK/projects/stream/notes/audio.md"
run bash "$KIT/bin/check"
expect "check fails a project file pointing at a missing note" 1 "points to notes/audio.md"

printf 'audio notes\n' > "$WORK/projects/stream/notes/audio.md"
for _ in $(seq 1 320); do printf 'word '; done >> "$WORK/projects/stream/CLAUDE.md"
run bash "$KIT/bin/check"
expect "check fails a project file over its limit" 1 "the limit is 300"

ready_kit nofile
mkdir -p "$WORK/projects/bare"
printf -- '- Bare | %s | a folder with no project file\n' "$WORK/projects/bare" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check fails a listed project that has no project file" 1 "has no CLAUDE.md"

ready_kit missingproject
printf -- '- Clips | %s | highlight clips\n' "$WORK/nowhere" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check fails a listed project whose folder is gone" 1 "is not there"

ready_kit badline
printf -- '- Clips, in my videos folder\n' >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check fails a project line it cannot read" 1 "not written as"

ready_kit lastproject
printf -- '- Clips | %s | highlight clips' "$WORK/nowhere" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check reads a project line with no final newline" 1 "is not there"

ready_kit indented
printf -- '   - Clips | %s | highlight clips\n' "$WORK/nowhere" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check reads an indented project line" 1 "is not there"

ready_kit noname
printf -- '-  | %s | \n' "$WORK/projects" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check fails a project line with no name" 1 "not written as"

ready_kit bighome
for _ in $(seq 1 320); do printf 'word '; done >> "$KIT/CLAUDE.md"
run bash "$KIT/bin/check"
expect "check fails the kit's own project file over its limit" 1 "the limit is 300"

ready_kit spaced
mkdir -p "$WORK/projects/spaced/notes"
printf '# Spaced\n\nRead `notes/audio setup.md` first.\n' > "$WORK/projects/spaced/CLAUDE.md"
printf -- '- Spaced | %s | a project\n' "$WORK/projects/spaced" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check fails a missing pointer whose name has a space" 1 "points to notes/audio setup.md"
printf 'notes\n' > "$WORK/projects/spaced/notes/audio setup.md"
run bash "$KIT/bin/check"
expect "check passes that pointer once the file is there" 0 "check passed"

ready_kit greperror
mkdir -p "$WORK/greperror/fakebin"
REAL_GREP="$(command -v grep)"
printf '#!/usr/bin/env bash\nif [ "$1" = "-o" ]; then exit 2; fi\nexec "%s" "$@"\n' "$REAL_GREP" > "$WORK/greperror/fakebin/grep"
chmod +x "$WORK/greperror/fakebin/grep"
PATH="$WORK/greperror/fakebin:$PATH" run bash "$KIT/bin/check"
expect "check cannot check when the pointer scan itself fails" 2 "CANNOT CHECK"

ready_kit listisfolder
rm "$KIT/projects.md"
mkdir "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check cannot check a project list that is a folder" 2 "CANNOT CHECK"

printf '\n%s passed, %s failed\n' "$passed" "$failed"
[ "$failed" = 0 ]
