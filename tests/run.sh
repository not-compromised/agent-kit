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

full_plan() {
  cat > "$1" <<'PLAN'
# Fix the mic echo

## Record

Agreed: "yes do that" (2026-01-01)
Proof: recorded ten seconds and heard no echo
Review: approved 2026-01-01, 1 round
Undo: load the scene collection copy named before-echo-fix
Sent: (not yet)
PLAN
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
expect "check fails when that file is not the kit's" 1 'it has no section called "How I check work" "The words"'

ready_kit lookalike
printf 'Setup: done later\n\n## The words I avoid\n' > "$CORE"
run bash "$KIT/bin/check"
expect "check fails a file whose headings only start like the kit's" 1 'it has no section called "How I check work" "The words"'

ready_kit lostsection
sed -i 's/^## How to report$/## Reports/' "$CORE"
run bash "$KIT/bin/check"
expect "check names the one section a core file has lost" 1 'it has no section called "How to report".'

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
mkdir -p "$WORK/projects/stream/decisions" "$WORK/projects/stream/plans" "$WORK/projects/stream/notes"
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

new_kit gate
run bash "$KIT/bin/gate" "$KIT/plans/TEMPLATE.md"
expect "gate refuses an empty plan" 1 "Agreed is empty"
holds "gate names all four missing lines" test "$(printf '%s\n' "$OUT" | grep -c 'is empty')" = 4

full_plan "$WORK/plan.md"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate passes a plan that is agreed, proved, reviewed and undoable" 0 "gate passed"

sed -i 's/^Review: .*/Review: open: the undo was not tried/' "$WORK/plan.md"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate refuses an open review" 1 "review is not finished"

full_plan "$WORK/plan.md"
sed -i 's/^Review: .*/Review: settled: declined a naming preference/' "$WORK/plan.md"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate passes a settled review" 0 "gate passed"

full_plan "$WORK/plan.md"
sed -i 's/^Undo: .*/Undo:   /' "$WORK/plan.md"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate refuses a blank undo" 1 "Undo is empty"

full_plan "$WORK/plan.md"
sed -i 's/^Proof: .*/Proof: (not yet)/' "$WORK/plan.md"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate refuses a plan nobody has seen working" 1 "Proof is empty"

full_plan "$WORK/plan.md"
printf '2026-01-01 19:00\n' > "$KIT/LIVE"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate refuses a good plan while live" 1 "marked live since: 2026-01-01 19:00"
rm "$KIT/LIVE"

run bash "$KIT/bin/gate" "$WORK/no-such-plan.md"
expect "gate says it cannot check a plan that is not there" 2 "CANNOT CHECK"

run bash "$KIT/bin/gate"
expect "gate with no plan prints usage" 2 "usage"

new_kit gate2
{
  printf '# A plan\n\nAn example of a finished record:\n\n'
  printf 'Agreed: "yes"\nProof: saw it\nReview: approved\nUndo: put it back\n\n'
  cat "$KIT/plans/TEMPLATE.md"
} > "$WORK/example-plan.md"
run bash "$KIT/bin/gate" "$WORK/example-plan.md"
expect "gate ignores an example above the record and reads the empty record" 1 "Agreed is empty"
holds "gate still names all four empty lines there" test "$(printf '%s\n' "$OUT" | grep -c 'is empty')" = 4

printf '# A plan\n\nAgreed: "yes"\nProof: saw it\nReview: approved\nUndo: put it back\n' > "$WORK/norecord.md"
run bash "$KIT/bin/gate" "$WORK/norecord.md"
expect "gate refuses a plan with no record section" 1 'no "## Record" section'

full_plan "$WORK/plan.md"
sed -i 's/^## Record$/Review: check the audio before the stream\n\n## Record/' "$WORK/plan.md"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate passes when prose outside the record starts with a record word" 0 "gate passed"

for word in Agreed Proof Review Undo; do
  full_plan "$WORK/plan.md"
  printf '%s: a second line\n' "$word" >> "$WORK/plan.md"
  run bash "$KIT/bin/gate" "$WORK/plan.md"
  expect "gate refuses a record with two $word lines" 1 "$word appears 2 times"
done

for verdict in '.' '(not approved)' 'not approved' 'approved?'; do
  full_plan "$WORK/plan.md"
  sed -i "s/^Review: .*/Review: $verdict/" "$WORK/plan.md"
  run bash "$KIT/bin/gate" "$WORK/plan.md"
  expect "gate refuses the review line: $verdict" 1 "review is not finished"
done

full_plan "$WORK/plan.md"
sed -i 's/^Review: .*/Review: approved-looking but still open/' "$WORK/plan.md"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate refuses a review that only starts like a verdict" 1 "review is not finished"

full_plan "$WORK/plan.md"
if ln -s "$WORK/gate2/no-such-file" "$KIT/LIVE" 2>/dev/null && [ -L "$KIT/LIVE" ]; then
  run bash "$KIT/bin/gate" "$WORK/plan.md"
  expect "gate refuses while a live marker of any kind exists" 1 "marked live"
else
  printf 'skip  gate refuses while a live marker of any kind exists: this system cannot make a link to nothing\n'
fi

new_kit gate3
{
  printf '# A plan\n\nA finished record looks like this:\n\n```\n'
  printf '## Record\n\nAgreed: "yes"\nProof: saw it\nReview: approved\nUndo: put it back\n'
  printf '```\n'
} > "$WORK/fenced-only.md"
run bash "$KIT/bin/gate" "$WORK/fenced-only.md"
expect "gate refuses a plan whose only record is an example block" 1 'no "## Record" section'

{
  cat "$WORK/fenced-only.md"
  printf '\n## Record\n\nAgreed: "go ahead" (2026-01-01)\nProof: heard no echo\nReview: approved 2026-01-01\nUndo: load the old profile\nSent: (not yet)\n'
} > "$WORK/fenced-and-real.md"
run bash "$KIT/bin/gate" "$WORK/fenced-and-real.md"
expect "gate passes a real record that follows an example block" 0 "gate passed"

{
  printf '# A plan\n\nHow a finished plan looks in the file:\n\n````md\n'
  printf '```md\n'
  printf '## Record\n\nAgreed: "yes"\nProof: saw it\nReview: approved\nUndo: put it back\n'
  printf '```\n````\n'
} > "$WORK/nested-only.md"
run bash "$KIT/bin/gate" "$WORK/nested-only.md"
expect "gate refuses a record inside an example that holds its own code block" 1 'no "## Record" section'

{
  printf '# A plan\n\nThe note starts with this line:\n\n````\n```md\n````\n'
  printf '\n## Record\n\nAgreed: "go ahead" (2026-01-01)\nProof: heard no echo\nReview: approved 2026-01-01\nUndo: load the old profile\nSent: (not yet)\n'
} > "$WORK/opening-line.md"
run bash "$KIT/bin/gate" "$WORK/opening-line.md"
expect "gate passes a real record after an example of an opening code line" 0 "gate passed"

{
  printf '# A plan\n\n```run `obs` like this```\n\nAn example record:\n\n```\n'
  printf '## Record\n\nAgreed: "yes"\nProof: saw it\nReview: approved\nUndo: put it back\n'
  printf '```\n'
} > "$WORK/inline-ticks.md"
run bash "$KIT/bin/gate" "$WORK/inline-ticks.md"
expect "gate is not fooled by a line of inline code that starts like a code block" 1 'no "## Record" section'

printf '\n%s passed, %s failed\n' "$passed" "$failed"
[ "$failed" = 0 ]
