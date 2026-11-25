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

new_kit() {
  local dir="$WORK/$1"
  mkdir -p "$dir/home/.claude"
  cp -R "$REPO/kit" "$dir/kit"
  KIT="$dir/kit"
  export HOME="$dir/home"
}

set_up() {
  sed -i 's/^Setup: not done$/Setup: done 2026-01-01/' "$KIT/core.md"
}

ready_kit() {
  new_kit "$1"
  set_up
  run bash "$KIT/bin/install" claude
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
expect "check fails on a kit that was never set up" 1 "setup has not been run"

run bash "$KIT/bin/install" claude
expect "install refuses before setup" 1 "Run setup first"
holds "install before setup writes nothing" test ! -e "$HOME/.claude/CLAUDE.md"

new_kit notinstalled
set_up
run bash "$KIT/bin/check"
expect "check fails when core is set up but not installed" 1 "not installed anywhere"

ready_kit good
expect "install writes the Claude file" 0 "installed Claude"
holds "the installed file names the kit folder, not the placeholder" \
  grep -qF "$KIT/skills/design/SKILL.md" "$HOME/.claude/CLAUDE.md"
holds "no placeholder is left in the installed file" \
  bash -c '! grep -qF "{KIT}" "$1"' _ "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/check"
expect "check passes on the shipped kit once set up and installed" 0 "check passed"

run bash "$KIT/bin/install" claude
expect "install can be run twice" 0 "installed Claude"
holds "a second install records the target once" test "$(wc -l < "$KIT/.installed")" = 1

ready_kit big
for _ in $(seq 1 950); do printf 'word '; done >> "$KIT/core.md"
run bash "$KIT/bin/check"
expect "check fails a core file over its limit" 1 "the limit is 900"

ready_kit pointer
printf '\nRead `skills/gone/SKILL.md` first.\n' >> "$KIT/core.md"
run bash "$KIT/bin/check"
expect "check fails a pointer to a file that is not there" 1 "points to skills/gone/SKILL.md"

ready_kit drift
printf '\nA line added by hand.\n' >> "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/check"
expect "check fails when the installed copy was edited" 1 "does not match core.md"

ready_kit stale
printf '\nA new line in the kit.\n' >> "$KIT/core.md"
run bash "$KIT/bin/check"
expect "check fails when core changed after install" 1 "does not match core.md"

ready_kit nolimits
rm "$KIT/bin/limits"
run bash "$KIT/bin/check"
expect "check says it cannot check without the limits" 2 "CANNOT CHECK"

ready_kit projects
mkdir -p "$WORK/projects/stream/decisions" "$WORK/projects/stream/plans" "$WORK/projects/stream/notes"
printf '# Stream\n\nThe overlay my viewers see.\n\nBefore touching audio, read `notes/audio.md`.\n' > "$WORK/projects/stream/AGENTS.md"
printf 'audio notes\n' > "$WORK/projects/stream/notes/audio.md"
printf -- '- Stream | %s | the overlay\n' "$WORK/projects/stream" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check passes with a well-formed project" 0 "check passed"

rm "$WORK/projects/stream/notes/audio.md"
run bash "$KIT/bin/check"
expect "check fails a project file pointing at a missing note" 1 "points to notes/audio.md"

printf 'audio notes\n' > "$WORK/projects/stream/notes/audio.md"
for _ in $(seq 1 320); do printf 'word '; done >> "$WORK/projects/stream/AGENTS.md"
run bash "$KIT/bin/check"
expect "check fails a project file over its limit" 1 "the limit is 300"

ready_kit missingproject
printf -- '- Clips | %s | highlight clips\n' "$WORK/nowhere" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check fails a listed project whose folder is gone" 1 "is not there"

ready_kit badline
printf -- '- Clips, in my videos folder\n' >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check fails a project line it cannot read" 1 "not written as"

new_kit foreign
set_up
printf 'my own instructions\n' > "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/install" claude
expect "install refuses to overwrite instructions it did not write" 1 "did not write"
holds "the person's file is left as it was" \
  test "$(cat "$HOME/.claude/CLAUDE.md")" = "my own instructions"
run bash "$KIT/bin/install" --replace claude
expect "install replaces when told to" 0 "kept"
holds "the old instructions are kept in the archive" \
  bash -c 'grep -qxF "my own instructions" "$1"/archive/replaced/*' _ "$KIT"

new_kit nocodex
set_up
run bash "$KIT/bin/install" codex
expect "install refuses an agent app that is not there" 1 "Is Codex installed"

run bash "$KIT/bin/install"
expect "install with no app named prints usage" 2 "usage"

mkdir -p "$WORK/odd/R&D kit/home/.claude"
cp -R "$REPO/kit" "$WORK/odd/R&D kit/kit"
KIT="$WORK/odd/R&D kit/kit"
export HOME="$WORK/odd/R&D kit/home"
set_up
run bash "$KIT/bin/install" claude
expect "install works from a folder with a space and an ampersand" 0 "installed Claude"
holds "that folder name is written whole" grep -qF "R&D kit/kit/skills/design/SKILL.md" "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/check"
expect "check passes from that folder" 0 "check passed"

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
printf '2026-01-01 19:00\n' > "$KIT/LIVE"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate refuses a good plan while live" 1 "marked live since: 2026-01-01 19:00"
rm "$KIT/LIVE"

run bash "$KIT/bin/gate" "$WORK/no-such-plan.md"
expect "gate says it cannot check a plan that is not there" 2 "CANNOT CHECK"

run bash "$KIT/bin/gate"
expect "gate with no plan prints usage" 2 "usage"

new_kit markerinside
set_up
printf 'My notes mention <!-- agent-kit: generated from in passing\nkeep me\n' > "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/install" claude
expect "install refuses a file that only mentions the marker" 1 "did not write"
holds "that file is left as it was" grep -qxF "keep me" "$HOME/.claude/CLAUDE.md"

new_kit linked
set_up
ln -s "$WORK/linked/elsewhere.md" "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/install" --replace claude
expect "install refuses a target that is a link" 1 "is a link"
holds "the link is still a link" test -L "$HOME/.claude/CLAUDE.md"

new_kit twobackups
set_up
mkdir -p "$WORK/twobackups/fakebin"
printf '#!/usr/bin/env bash\necho 20260101-120000\n' > "$WORK/twobackups/fakebin/date"
chmod +x "$WORK/twobackups/fakebin/date"
printf 'first old file\n' > "$HOME/.claude/CLAUDE.md"
PATH="$WORK/twobackups/fakebin:$PATH" run bash "$KIT/bin/install" --replace claude
printf 'second old file\n' > "$HOME/.claude/CLAUDE.md"
PATH="$WORK/twobackups/fakebin:$PATH" run bash "$KIT/bin/install" --replace claude
expect "install replaces twice in the same second" 0 "kept"
holds "both old files are still in the archive" \
  bash -c 'grep -lxF "first old file" "$1"/archive/replaced/* >/dev/null && grep -lxF "second old file" "$1"/archive/replaced/* >/dev/null' _ "$KIT"

new_kit norecord
set_up
mkdir "$KIT/.installed"
run bash "$KIT/bin/install" claude
expect "install fails when it cannot record where it installed" 1 "could not record"

if [ "$(id -u)" != 0 ]; then
  ready_kit unreadablelist
  chmod 000 "$KIT/projects.md"
  run bash "$KIT/bin/check"
  expect "check cannot check an unreadable project list" 2 "CANNOT CHECK"
  chmod 644 "$KIT/projects.md"

  ready_kit unreadablecore
  chmod 000 "$KIT/core.md"
  run bash "$KIT/bin/check"
  expect "check cannot check an unreadable core file" 2 "CANNOT CHECK"
  chmod 644 "$KIT/core.md"

  ready_kit unreadableproject
  mkdir -p "$WORK/projects/locked"
  printf '# Locked\n' > "$WORK/projects/locked/AGENTS.md"
  chmod 000 "$WORK/projects/locked/AGENTS.md"
  printf -- '- Locked | %s | a project\n' "$WORK/projects/locked" >> "$KIT/projects.md"
  run bash "$KIT/bin/check"
  expect "check cannot check an unreadable project file" 2 "CANNOT CHECK"
  chmod 644 "$WORK/projects/locked/AGENTS.md"
fi

ready_kit blankrecord
printf '\n\n' > "$KIT/.installed"
run bash "$KIT/bin/check"
expect "check fails when the install record is blank" 1 "not installed anywhere"

ready_kit lastline
printf '1 1 %s' "$WORK/lastline/home/.claude/GONE.md" > "$KIT/.installed"
run bash "$KIT/bin/check"
expect "check reads an install record with no final newline" 1 "is gone"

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
for _ in $(seq 1 320); do printf 'word '; done >> "$KIT/AGENTS.md"
run bash "$KIT/bin/check"
expect "check fails the kit's own project file over its limit" 1 "the limit is 300"

ready_kit spaced
mkdir -p "$WORK/projects/spaced/notes"
printf '# Spaced\n\nRead `notes/audio setup.md` first.\n' > "$WORK/projects/spaced/AGENTS.md"
printf -- '- Spaced | %s | a project\n' "$WORK/projects/spaced" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check fails a missing pointer whose name has a space" 1 "points to notes/audio setup.md"
printf 'notes\n' > "$WORK/projects/spaced/notes/audio setup.md"
run bash "$KIT/bin/check"
expect "check passes that pointer once the file is there" 0 "check passed"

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
ln -s "$WORK/gate2/no-such-file" "$KIT/LIVE"
run bash "$KIT/bin/gate" "$WORK/plan.md"
expect "gate refuses while a live marker of any kind exists" 1 "marked live"
rm "$KIT/LIVE"

new_kit lookalike
set_up
printf '<!-- agent-kit: generated from is the marker to avoid -->\nkeep me\n' > "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/install" claude
expect "install refuses a first line that only starts like the kit's" 1 "did not write"
holds "that file is left as it was too" grep -qxF "keep me" "$HOME/.claude/CLAUDE.md"

ready_kit hardlink
ln "$HOME/.claude/CLAUDE.md" "$WORK/hardlink/alias.md"
cp "$HOME/.claude/CLAUDE.md" "$WORK/hardlink/before.md"
printf '\nA new line in the kit.\n' >> "$KIT/core.md"
run bash "$KIT/bin/install" claude
expect "install refreshes a file that has a second name" 0 "installed Claude"
holds "the second name keeps the old contents" cmp -s "$WORK/hardlink/alias.md" "$WORK/hardlink/before.md"

if [ "$(id -u)" != 0 ]; then
  ready_kit readonly
  chmod 444 "$HOME/.claude/CLAUDE.md"
  printf '\nA new line in the kit.\n' >> "$KIT/core.md"
  run bash "$KIT/bin/install" claude
  expect "install refreshes its own read-only file" 0 "installed Claude"
fi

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

ready_kit joinrecord
mkdir -p "$HOME/.codex"
printf '%s' "$(cat "$KIT/.installed")" > "$KIT/.installed.new"
mv "$KIT/.installed.new" "$KIT/.installed"
run bash "$KIT/bin/install" codex
expect "install adds a second app to a record with no final newline" 0 "installed Codex"
holds "the record then holds two separate lines" test "$(grep -c . "$KIT/.installed")" = 2
run bash "$KIT/bin/check"
expect "check passes with both apps installed" 0 "check passed"

ready_kit refresh
printf '\nA new line in the kit.\n' >> "$KIT/core.md"
run bash "$KIT/bin/install"
expect "install with no app named refreshes what it installed before" 0 "installed Claude"
run bash "$KIT/bin/check"
expect "check passes after that refresh" 0 "check passed"

ready_kit strayrecord
printf '1 1 %s\n' "$WORK/strayrecord/elsewhere.md" > "$KIT/.installed"
run bash "$KIT/bin/install"
expect "install refuses to refresh a place it never installs to" 1 "not a place this kit installs"
holds "nothing is written there" test ! -e "$WORK/strayrecord/elsewhere.md"

ready_kit copiedheader
mkdir -p "$HOME/.codex"
cp "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md"
printf '\nmy own codex rule\n' >> "$HOME/.codex/AGENTS.md"
run bash "$KIT/bin/install" codex
expect "install refuses a file made by copying the kit's and adding to it" 1 "did not write"
holds "the added line is still there" grep -qxF "my own codex rule" "$HOME/.codex/AGENTS.md"

ready_kit handedit
printf '\na line I added by hand\n' >> "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/install"
expect "install refuses to wipe a hand edit to its own copy" 1 "did not write"
holds "the hand edit is still there" grep -qxF "a line I added by hand" "$HOME/.claude/CLAUDE.md"
run bash "$KIT/bin/install" --replace
expect "install replaces a hand-edited copy when told to" 0 "kept"
holds "the hand-edited copy is kept in the archive" \
  bash -c 'grep -qxF "a line I added by hand" "$1"/archive/replaced/*' _ "$KIT"
run bash "$KIT/bin/check"
expect "check passes after that replacement" 0 "check passed"

ready_kit keepmode
chmod 600 "$HOME/.claude/CLAUDE.md"
printf '\nA new line in the kit.\n' >> "$KIT/core.md"
run bash "$KIT/bin/install"
expect "install refreshes a copy the person locked down" 0 "installed Claude"
holds "the copy keeps the permissions it had" test "$(stat -c %a "$HOME/.claude/CLAUDE.md")" = 600

ready_kit badrecord
printf 'this is not a record line\n' > "$KIT/.installed"
run bash "$KIT/bin/check"
expect "check cannot check an install record it cannot read as one" 2 "CANNOT CHECK"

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

ready_kit locked
holds "an install leaves no lock behind" test ! -e "$KIT/.installed.lock"
cp "$HOME/.claude/CLAUDE.md" "$WORK/locked/before.md"
printf '\nA new line in the kit.\n' >> "$KIT/core.md"
mkdir "$KIT/.installed.lock"
run bash "$KIT/bin/install"
expect "install refuses while another install holds the kit" 1 "another install"
holds "the copy is untouched while the kit is held" cmp -s "$HOME/.claude/CLAUDE.md" "$WORK/locked/before.md"
rmdir "$KIT/.installed.lock"

ready_kit halfdone
cp "$KIT/.installed" "$WORK/halfdone/old-record"
printf '\nA new line in the kit.\n' >> "$KIT/core.md"
run bash "$KIT/bin/install"
cp "$WORK/halfdone/old-record" "$KIT/.installed"
run bash "$KIT/bin/install"
expect "install finishes a refresh whose record was never written" 0 "installed Claude"
holds "the record is brought up to date by that rerun" \
  bash -c '! cmp -s "$1" "$2"' _ "$KIT/.installed" "$WORK/halfdone/old-record"
run bash "$KIT/bin/check"
expect "check passes after that" 0 "check passed"

{
  printf '# A plan\n\n```run `obs` like this```\n\nAn example record:\n\n```\n'
  printf '## Record\n\nAgreed: "yes"\nProof: saw it\nReview: approved\nUndo: put it back\n'
  printf '```\n'
} > "$WORK/inline-ticks.md"
run bash "$KIT/bin/gate" "$WORK/inline-ticks.md"
expect "gate is not fooled by a line of inline code that starts like a code block" 1 'no "## Record" section'

ready_kit plaincopy
mkdir -p "$HOME/.codex"
cp "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md"
run bash "$KIT/bin/install" codex
expect "install does not claim a file that only matches, with no record of writing it" 1 "did not write"
holds "no record is made for that file" bash -c '! grep -qF "/.codex/AGENTS.md" "$1"' _ "$KIT/.installed"

printf '\n%s passed, %s failed\n' "$passed" "$failed"
[ "$failed" = 0 ]
