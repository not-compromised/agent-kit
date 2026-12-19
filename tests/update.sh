#!/usr/bin/env bash
# Tests bin/update with a stand-in agent-kit on disk, so nothing reaches GitHub. Run: bash tests/update.sh
set -u
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
W="$(cd "$W" && pwd -P)"
pass=0; fail=0
ok() { echo "ok    $1"; pass=$((pass + 1)); }
bad() { echo "FAIL  $1: $2"; fail=$((fail + 1)); }
g() { git -c user.name=t -c user.email=t@example.com "$@"; }

# agent-kit as it was when the kit was installed (A), then as it is now (B).
U="$W/agent-kit"
mkdir -p "$U/kit/bin" "$U/kit/skills/ours" "$U/kit/skills/mine" "$U/kit/skills/both" "$U/kit/skills/gone"
cp "$SRC/kit/bin/update" "$U/kit/bin/update"
printf '# Rules\nOne.\n' > "$U/kit/core.md"
printf 'rig\n' > "$U/kit/rig.md"
for s in ours mine both gone; do printf '%s v1\n' "$s" > "$U/kit/skills/$s/SKILL.md"; done
g -C "$U" init -q -b main && g -C "$U" add -A && g -C "$U" commit -qm A
A="$(git -C "$U" rev-parse HEAD)"

install() { # name [with-upstream]: a kit copied from A, with its own history
  K="$W/$1/kit"
  mkdir -p "$W/$1"
  git -C "$U" archive "$A" kit | tar -x -C "$W/$1"
  [ "${2:-}" = with ] && printf '%s\n' "$A" > "$K/UPSTREAM"
  g -C "$K" init -q -b main && g -C "$K" add -A && g -C "$K" commit -qm install
}
install fresh with
K="$W/fresh/kit"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update")"; code=$?
[ "$code" = 0 ] && printf '%s' "$out" | grep -q "UP TO DATE" && ok "update: a kit that matches says so" || bad "update: matches" "$code: $out"

# The kit's own changes, then agent-kit's.
printf 'mine v1, my change\n' > "$K/skills/mine/SKILL.md"
printf 'both v1, my change\n' > "$K/skills/both/SKILL.md"
printf 'my rig\n' > "$K/rig.md"
printf 'only mine\n' > "$K/notes.md"
printf '# Rules\nOne.\nMy own rule.\n' > "$K/core.md"
printf 'ours v2\n' > "$U/kit/skills/ours/SKILL.md"
printf 'both v2\n' > "$U/kit/skills/both/SKILL.md"
printf 'agent-kit rig\n' > "$U/kit/rig.md"
mkdir -p "$U/kit/skills/new" && printf 'new\n' > "$U/kit/skills/new/SKILL.md"
printf '#!/usr/bin/env bash\necho hi\n' > "$U/kit/bin/hello" && chmod +x "$U/kit/bin/hello"
rm -r "$U/kit/skills/gone"
printf '# Rules\nOne.\nTwo.\n' > "$U/kit/core.md"
printf '# What changed\n\n## 2026-01-02: the second change\n\n- Agents now do two.\n\n## 2026-01-01: the first change\n\n- Agents do one.\n' > "$U/NEWS.md"
g -C "$U" add -A && g -C "$U" commit -qm B
B="$(git -C "$U" rev-parse HEAD)"
before="$(cd "$K" && find . -path ./.git -prune -o -type f -print | sort | xargs cat | git hash-object --stdin)"

out="$(KIT_UPSTREAM="$U" bash "$K/bin/update")"; code=$?
after="$(cd "$K" && find . -path ./.git -prune -o -type f -print | sort | xargs cat | git hash-object --stdin)"
[ "$code" = 1 ] && [ "$before" = "$after" ] && ok "update: showing changes nothing and says there is something to settle" || bad "update: show" "$code: $out"
for want in "UPDATED   skills/ours/SKILL.md" "KEPT      skills/mine/SKILL.md" "CONFLICT  skills/both/SKILL.md" \
  "ADDED     skills/new/SKILL.md" "ADDED     bin/hello" "REMOVED   skills/gone/SKILL.md" "CORE      core.md" "+Two."; do
  printf '%s' "$out" | grep -qF -- "$want" && ok "update: shows $want" || bad "update: shows $want" "$out"
done
printf '%s' "$out" | grep -qF "NEWS      what changed" && printf '%s' "$out" | grep -qF "          - Agents now do two." &&
  ! printf '%s' "$out" | grep -qF "# What changed" &&
  ok "update: tells what changed, from NEWS.md" || bad "update: news" "$out"
printf '%s' "$out" | grep -q "rig.md\|notes.md" && bad "update: the person's files" "$out" || ok "update: never lists rig.md or the kit's own files"

out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
[ "$code" = 1 ] && ok "update --apply: still something to settle" || bad "update --apply: code" "$code: $out"
[ "$(cat "$K/skills/ours/SKILL.md")" = "ours v2" ] && ok "update --apply: takes a file only agent-kit changed" || bad "update --apply: ours" "$(cat "$K/skills/ours/SKILL.md")"
[ "$(cat "$K/skills/mine/SKILL.md")" = "mine v1, my change" ] && ok "update --apply: keeps a file only the kit changed" || bad "update --apply: mine" ""
[ "$(cat "$K/skills/both/SKILL.md")" = "both v1, my change" ] && ok "update --apply: leaves a conflict as it was" || bad "update --apply: both" ""
[ "$(cat "$K/rig.md")" = "my rig" ] && [ -f "$K/notes.md" ] && ok "update --apply: the person's files stay" || bad "update --apply: person's files" ""
grep -q "My own rule" "$K/core.md" && ! grep -q "Two" "$K/core.md" && ok "update --apply: core.md waits for the person's yes" || bad "update --apply: core.md" "$(cat "$K/core.md")"
[ -f "$K/skills/new/SKILL.md" ] && [ -x "$K/bin/hello" ] && ok "update --apply: adds new files, scripts executable" || bad "update --apply: new files" ""
[ ! -e "$K/skills/gone/SKILL.md" ] && [ -n "$(find "$K/archive/removed-by-update" -path '*/skills/gone/SKILL.md' -type f)" ] &&
  ok "update --apply: a removed file moves to the archive" || bad "update --apply: removed" "$(find "$K/archive" 2>/dev/null)"
[ "$(cat "$K/UPSTREAM")" = "$A" ] && ok "update --apply: UPSTREAM waits until everything is settled" || bad "update --apply: UPSTREAM" "$(cat "$K/UPSTREAM")"
printf '%s' "$out" | grep -qF "update --done" && printf '%s' "$out" | grep -q "SAVE.*skills/ours/SKILL.md" &&
  ok "update --apply: says how to record and save" || bad "update --apply: next steps" "$out"

out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --done)"; code=$?
[ "$code" = 0 ] && [ "$(cat "$K/UPSTREAM")" = "$B" ] && ok "update --done: records the commit" || bad "update --done" "$code: $out"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update")"; code=$?
[ "$code" = 0 ] && printf '%s' "$out" | grep -q "UP TO DATE" && ok "update: after settling, up to date" || bad "update: after settling" "$code: $out"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --done)"; code=$?
[ "$code" = 2 ] && printf '%s' "$out" | grep -q "nothing is waiting" && ok "update --done: only records what --apply left waiting" || bad "update --done: twice" "$code: $out"

mkdir -p "$W/hold" && cp "$K/skills/mine/SKILL.md" "$W/hold/"
# Agent-kit changes only a skill: core.md, which every kit makes its own, is not raised.
printf 'ours v3\n' > "$U/kit/skills/ours/SKILL.md"
printf '# What changed\n\n## 2026-01-03: the third change\n\n- Agents do three.\n' > "$W/news" && sed 1d "$U/NEWS.md" | sed 1d >> "$W/news" && cp "$W/news" "$U/NEWS.md"
g -C "$U" commit -qam C
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
printf '%s' "$out" | grep -qF -- "- Agents do three." && ! printf '%s' "$out" | grep -qF -- "- Agents now do two." &&
  ok "update: tells only what is new since the kit's version" || bad "update: news since" "$out"
[ "$code" = 0 ] && ! printf '%s' "$out" | grep -q CORE && printf '%s' "$out" | grep -q "DONE" &&
  ok "update: a personal core.md agent-kit did not change is left alone" || bad "update: core.md unchanged upstream" "$code: $out"

# A file that cannot be written is not recorded as done, and --done will not record it either.
printf 'ours v4\n' > "$U/kit/skills/ours/SKILL.md"
g -C "$U" commit -qam D
D="$(git -C "$U" rev-parse HEAD)"
chmod a-w "$K/skills/ours"
if ! touch "$K/skills/ours/probe" 2>/dev/null; then
  before="$(cat "$K/UPSTREAM")"
  out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
  [ "$code" = 1 ] && printf '%s' "$out" | grep -q "FAILED    skills/ours/SKILL.md" && [ "$(cat "$K/UPSTREAM")" = "$before" ] &&
    [ "$(cat "$K/skills/ours/SKILL.md")" = "ours v3" ] &&
    ok "update: a file that cannot be written is left whole and not recorded" || bad "update: unwritable" "$code: $out"
  out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --done)"; code=$?
  [ "$code" = 1 ] && printf '%s' "$out" | grep -q "NOT DONE" && [ "$(cat "$K/UPSTREAM")" = "$before" ] &&
    ok "update --done: refuses while a change is not in yet" || bad "update --done: after FAILED" "$code: $out"
  # agent-kit moves on meanwhile: the started update finishes at D, the next takes the newer one.
  printf 'ours v5\n' > "$U/kit/skills/ours/SKILL.md"; g -C "$U" commit -qam E
  chmod u+w "$K/skills/ours"
  out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
  [ "$code" = 0 ] && printf '%s' "$out" | grep -q "FINISHING" && [ "$(cat "$K/skills/ours/SKILL.md")" = "ours v4" ] &&
    [ "$(cat "$K/UPSTREAM")" = "$D" ] && ok "update: an update started at one version finishes there" || bad "update: finish started" "$code: $out"
fi
chmod u+w "$K/skills/ours"; rm -f "$K/skills/ours/probe"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
# Where folders cannot be made read-only (Windows), the block above is skipped: agent-kit is then at v4.
[ "$code" = 0 ] && [ "$(cat "$K/skills/ours/SKILL.md")" = "$(cat "$U/kit/skills/ours/SKILL.md")" ] &&
  ok "update: the next run takes the newer version" || bad "update: retry" "$code: $out"

# A file the kit removed, which agent-kit did not change, stays removed.
rm "$K/skills/mine/SKILL.md"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update")"; code=$?
[ "$code" = 0 ] && [ ! -e "$K/skills/mine/SKILL.md" ] && ok "update: a file the kit removed stays removed" || bad "update: kit removed" "$code: $out"
mkdir -p "$K/skills/mine" && cp "$W/hold/SKILL.md" "$K/skills/mine/SKILL.md" 2>/dev/null || printf 'mine v1, my change\n' > "$K/skills/mine/SKILL.md"

# A file that becomes a folder, and a second removal of the same path the same day.
g -C "$U" rm -q kit/skills/new/SKILL.md && mkdir -p "$U/kit/skills/new/SKILL.md" && printf 'inside\n' > "$U/kit/skills/new/SKILL.md/f"
g -C "$U" add -A && g -C "$U" commit -qm E
earlier="$(find "$K/archive/removed-by-update" -path '*/skills/gone/SKILL.md' -type f)"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
[ "$code" = 0 ] && [ "$(cat "$K/skills/new/SKILL.md/f")" = inside ] && [ "$(cat "$earlier")" = "gone v1" ] &&
  [ "$(cat "$(find "$K/archive/removed-by-update" -path '*/skills/new/SKILL.md' -type f)")" = new ] &&
  ok "update: a file that becomes a folder is archived, and an earlier archive copy is kept" || bad "update: file to folder" "$code: $out $(find "$K/archive" -type f)"

# And back: a folder that becomes a file.
g -C "$U" rm -q -r kit/skills/new/SKILL.md && mkdir -p "$U/kit/skills/new" && printf 'a file again\n' > "$U/kit/skills/new/SKILL.md"
g -C "$U" add -A && g -C "$U" commit -qm F
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
[ "$code" = 0 ] && [ -f "$K/skills/new/SKILL.md" ] && [ "$(cat "$K/skills/new/SKILL.md")" = "a file again" ] &&
  ok "update: a folder that becomes a file is archived, then written" || bad "update: folder to file" "$code: $out"

# UPSTREAM that cannot be written: nothing is said to be done.
printf 'ours v6\n' > "$U/kit/skills/ours/SKILL.md"; g -C "$U" commit -qam G
chmod a-w "$K/UPSTREAM"
if ! { : >> "$K/UPSTREAM"; } 2>/dev/null; then
  out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
  [ "$code" = 1 ] && printf '%s' "$out" | grep -q "UPSTREAM could not be written" && ! printf '%s' "$out" | grep -q "^DONE" &&
    ok "update: an UPSTREAM it cannot write is not reported as done" || bad "update: UPSTREAM read-only" "$code: $out"
fi
chmod u+w "$K/UPSTREAM"

# A started update another PC has gone past is dropped, not finished backwards.
printf 'ours v7\n' > "$U/kit/skills/ours/SKILL.md"; g -C "$U" commit -qam H; H="$(git -C "$U" rev-parse HEAD)"
printf '%s\n' "$(git -C "$U" rev-parse HEAD~1)" > "$(git -C "$K" rev-parse --absolute-git-dir)/kit-update-pending"
printf '%s\n' "$H" > "$K/UPSTREAM"; printf 'ours v7\n' > "$K/skills/ours/SKILL.md"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
[ "$code" = 0 ] && printf '%s' "$out" | grep -q "UP TO DATE" && [ "$(cat "$K/skills/ours/SKILL.md")" = "ours v7" ] &&
  [ ! -e "$(git -C "$K" rev-parse --absolute-git-dir)/kit-update-pending" ] &&
  ok "update: a started update the kit has gone past is dropped" || bad "update: stale pending" "$code: $out"

# A kit set up before UPSTREAM existed: everything that differs is shown once.
install old
K="$W/old/kit"
printf 'mine, before records\n' > "$K/skills/mine/SKILL.md"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
[ "$code" = 1 ] && printf '%s' "$out" | grep -q "CONFLICT  skills/ours/SKILL.md: it differs from agent-kit, and the kit has no record" &&
  printf '%s' "$out" | grep -q "CORE      core.md: the kit has no record" &&
  printf '%s' "$out" | grep -q "ADDED     bin/hello" && [ -x "$K/bin/hello" ] &&
  [ -f "$K/skills/gone/SKILL.md" ] && [ ! -e "$K/UPSTREAM" ] &&
  ok "update: with no record, differences are shown, new files added, nothing removed" || bad "update: no record" "$code: $out"
printf '%s' "$out" | grep -qF -- "- Agents do three." && ! printf '%s' "$out" | grep -qF -- "- Agents now do two." &&
  ok "update: with no record, tells the newest entry only" || bad "update: news, no record" "$out"

# Windows line ends are not a change.
install crlf with
K="$W/crlf/kit"
sed 's/$/\r/' "$K/skills/ours/SKILL.md" > "$W/x" && cp "$W/x" "$K/skills/ours/SKILL.md"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update")"
printf '%s' "$out" | grep -q "UPDATED   skills/ours/SKILL.md" && ok "update: Windows line ends count as unchanged" || bad "update: CRLF" "$out"

printf 'not-a-commit\n' > "$K/UPSTREAM"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update")"; code=$?
[ "$code" = 2 ] && printf '%s' "$out" | grep -q "does not have" && ok "update: an unknown UPSTREAM stops" || bad "update: unknown UPSTREAM" "$code: $out"
out="$(KIT_UPSTREAM="$W/nowhere" bash "$K/bin/update")"; code=$?
[ "$code" = 2 ] && printf '%s' "$out" | grep -q "could not fetch" && ok "update: no agent-kit to reach changes nothing" || bad "update: unreachable" "$code: $out"
out="$(bash "$K/bin/update" --apply now)"; code=$?
[ "$code" = 2 ] && ok "update: a wrong word is a usage error" || bad "update: usage" "$code: $out"

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
