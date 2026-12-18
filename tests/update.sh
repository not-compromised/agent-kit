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
printf '%s' "$out" | grep -q "rig.md\|notes.md" && bad "update: the person's files" "$out" || ok "update: never lists rig.md or the kit's own files"

out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
[ "$code" = 1 ] && ok "update --apply: still something to settle" || bad "update --apply: code" "$code: $out"
[ "$(cat "$K/skills/ours/SKILL.md")" = "ours v2" ] && ok "update --apply: takes a file only agent-kit changed" || bad "update --apply: ours" "$(cat "$K/skills/ours/SKILL.md")"
[ "$(cat "$K/skills/mine/SKILL.md")" = "mine v1, my change" ] && ok "update --apply: keeps a file only the kit changed" || bad "update --apply: mine" ""
[ "$(cat "$K/skills/both/SKILL.md")" = "both v1, my change" ] && ok "update --apply: leaves a conflict as it was" || bad "update --apply: both" ""
[ "$(cat "$K/rig.md")" = "my rig" ] && [ -f "$K/notes.md" ] && ok "update --apply: the person's files stay" || bad "update --apply: person's files" ""
grep -q "My own rule" "$K/core.md" && ! grep -q "Two" "$K/core.md" && ok "update --apply: core.md waits for the person's yes" || bad "update --apply: core.md" "$(cat "$K/core.md")"
[ -f "$K/skills/new/SKILL.md" ] && [ -x "$K/bin/hello" ] && ok "update --apply: adds new files, scripts executable" || bad "update --apply: new files" ""
[ ! -e "$K/skills/gone/SKILL.md" ] && [ -f "$K/archive/removed-by-update/$(date +%Y-%m-%d)/skills/gone/SKILL.md" ] &&
  ok "update --apply: a removed file moves to the archive" || bad "update --apply: removed" "$(find "$K/archive" 2>/dev/null)"
[ "$(cat "$K/UPSTREAM")" = "$A" ] && ok "update --apply: UPSTREAM waits until everything is settled" || bad "update --apply: UPSTREAM" "$(cat "$K/UPSTREAM")"
printf '%s' "$out" | grep -qF "update --done $B" && printf '%s' "$out" | grep -q "SAVE.*skills/ours/SKILL.md" &&
  ok "update --apply: says how to record and save" || bad "update --apply: next steps" "$out"

out="$(bash "$K/bin/update" --done "$B")"; code=$?
[ "$code" = 0 ] && [ "$(cat "$K/UPSTREAM")" = "$B" ] && ok "update --done: records the commit" || bad "update --done" "$code: $out"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update")"; code=$?
[ "$code" = 0 ] && printf '%s' "$out" | grep -q "UP TO DATE" && ok "update: after settling, up to date" || bad "update: after settling" "$code: $out"
out="$(bash "$K/bin/update" --done 1234)"; code=$?
[ "$code" = 2 ] && ok "update --done: a short commit is refused" || bad "update --done: short" "$code: $out"

# A kit set up before UPSTREAM existed: everything that differs is shown once.
install old
K="$W/old/kit"
printf 'mine, before records\n' > "$K/skills/mine/SKILL.md"
out="$(KIT_UPSTREAM="$U" bash "$K/bin/update" --apply)"; code=$?
[ "$code" = 1 ] && printf '%s' "$out" | grep -q "CONFLICT  skills/ours/SKILL.md: it differs from agent-kit, and the kit has no record" &&
  printf '%s' "$out" | grep -q "ADDED     skills/new/SKILL.md" && [ -f "$K/skills/new/SKILL.md" ] &&
  [ -f "$K/skills/gone/SKILL.md" ] && [ ! -e "$K/UPSTREAM" ] &&
  ok "update: with no record, differences are shown, new files added, nothing removed" || bad "update: no record" "$code: $out"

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
