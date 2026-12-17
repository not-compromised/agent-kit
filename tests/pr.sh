#!/usr/bin/env bash
# Tests bin/pr-check and bin/pr-shot, with a stand-in git project and a stand-in gh that never
# reaches GitHub. Run: bash tests/pr.sh
set -u
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
[ -d "$SRC/kit/bin" ] && SRC="$SRC/kit"
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
W="$(cd "$W" && pwd -P)"
pass=0; fail=0
ok() { echo "ok    $1"; pass=$((pass + 1)); }
bad() { echo "FAIL  $1: $2"; fail=$((fail + 1)); }
CHECK="$SRC/bin/pr-check"
SHOT="$SRC/bin/pr-shot"

# A project whose branch changes a stylesheet, and one that changes only a script.
P="$W/proj"
mkdir -p "$P/ui"
git -C "$P" init -q -b main
git -C "$P" config user.email t@example.com
git -C "$P" config user.name t
printf 'a\n' > "$P/app.py"; git -C "$P" add app.py; git -C "$P" commit -qm one
git -C "$P" checkout -qb seen
printf 'b{}\n' > "$P/ui/style.css"; git -C "$P" add ui/style.css; git -C "$P" commit -qm two
git -C "$P" checkout -qb unseen main
printf 'b\n' > "$P/app.py"; git -C "$P" commit -qam three

SIGN="Claude Opus 5.5 via T3 Code"
good() {
  printf '> *Claude Opus 5.5 (Claude Code), opening this for someone.*\n\nThe list showed only names.\n\n'
  printf 'Before: names only\n![Before: names only](https://github.com/me/pr-media/blob/main/clips/3/aa11bb22cc33-before.png?raw=true)\n\n'
  printf 'After: each short shows its ID\n![After](https://github.com/me/pr-media/blob/0123abcd4567ef/clips/3/dd44-after.png?raw=true)\n\n'
  printf 'Checked by making two shorts and reading their IDs.\n\n%s\n' "$SIGN"
}

check() { # name branch title body want-code want-text
  local out code extra=""
  case "$1" in *--any-title*) extra=--any-title ;; esac
  printf '%s' "$4" > "$W/body.md"
  out="$(cd "$P" && git checkout -q "$2" && bash "$CHECK" --title "$3" --body "$W/body.md" --base main $extra 2>&1)"; code=$?
  if [ "$code" = "$5" ] && printf '%s' "$out" | grep -qF -- "$6"; then ok "pr-check: $1"; else bad "pr-check: $1" "wanted $5 and \"$6\", got $code: $out"; fi
}
T="feat(clips): every short shows an ID"
check "a good description with two pictures passes" seen "$T" "$(good)" 0 "check passed"
check "Windows line ends pass the same" seen "$T" "$(good | sed 's/$/\r/')" 0 "check passed"
check "a commit ID inside a screenshot link is not stale" seen "$T" "$(good)" 0 "no commit IDs"
check "Claude Code's footer fails" seen "$T" "$(good | sed "s/^$SIGN\$/🤖 Generated with [Claude Code](https:\/\/claude.com\/claude-code)\n\n$SIGN/")" 1 "footer"
check "no signature fails" seen "$T" "$(good | grep -v "^$SIGN")" 1 "signature line"
check "the footer as the last line fails both" seen "$T" "$(good | grep -v "^$SIGN"; printf 'Generated with Claude Code\n')" 1 "check failed: 2"
check "a title with no type fails" seen "Every short shows an ID" "$(good)" 1 "the title does not start"
check "a stylesheet change with no pictures fails" seen "$T" "$(printf 'It changed.\n\n%s\n' "$SIGN")" 1 "ui/style.css"
check "one picture is not before and after" seen "$T" "$(printf '![After](https://github.com/me/m/blob/main/a.png?raw=true)\n\n%s\n' "$SIGN")" 1 "shows 1 picture"
check "one short clip stands in for the pair" seen "$T" "$(printf '![Clip](https://github.com/me/m/blob/main/a.webp?raw=true)\n\n%s\n' "$SIGN")" 0 "check passed"
check "a local picture path shows nothing on GitHub" seen "$T" "$(printf '![a](/tmp/a.png)\n![b](/tmp/b.png)\n\n%s\n' "$SIGN")" 1 "shows 0 picture"
check "a script-only change needs no pictures" unseen "$T" "$(printf 'It changed.\n\n%s\n' "$SIGN")" 0 "check passed"
check "a commit ID and a test count fail" unseen "$T" "$(printf 'Rebased on 2efd1c6; 282 tests pass.\n\n%s\n' "$SIGN")" 1 "commit 2efd1c6 and \"282 tests\""
check "a commit ID in inline code fails too" unseen "$T" "$(printf 'Rebased on `2efd1c6`.\n\n%s\n' "$SIGN")" 1 "commit 2efd1c6"
check "a word that only looks like hex passes" unseen "$T" "$(printf 'The cafebabe and deadbeef words, and 2 shorts.\n\n%s\n' "$SIGN")" 0 "check passed"
check "a commit ID in a code block is left alone" unseen "$T" "$(printf 'Run:\n\n```\ngit show 2efd1c6\n```\n\n%s\n' "$SIGN")" 0 "check passed"
check "closing lines are not counted" unseen "$T" "$(for i in $(seq 1 395); do printf 'word '; done; printf '\n\nCloses #4\nReviewed with review-loop: 1 round, gate Opus 5.5, verdict approved\n%s\n' "$SIGN")" 0 "395 words"
check "a title in the project's own style passes with --any-title" unseen "Add an ID to every short" "$(printf 'It changed.\n\n%s\n' "$SIGN")" 0 "check passed"
check "a body that names the footer in code is not the footer" unseen "$T" "$(printf 'The check now fails a `Generated with Claude Code` footer.\n\n%s\n' "$SIGN")" 0 "check passed"
check "a colour is not a commit ID" unseen "$T" "$(printf 'The border is now #ff0000ff.\n\n%s\n' "$SIGN")" 0 "check passed"
check "a runner's count is a test count" unseen "$T" "$(printf 'All 105 passed.\n\n%s\n' "$SIGN")" 1 "105 passed"
check "over 400 words fails" unseen "$T" "$(for i in $(seq 1 401); do printf 'word '; done; printf '\n\n%s\n' "$SIGN")" 1 "401 words"
out="$(cd "$W" && bash "$CHECK" --title "$T" --body "$W/body.md" --base main 2>&1)"; code=$?
[ "$code" = 2 ] && ok "pr-check: outside a project it cannot check" || bad "pr-check: outside a project" "got $code: $out"
out="$(bash "$CHECK" 2>&1)"; code=$?
[ "$code" = 2 ] && ok "pr-check: no arguments is a usage error" || bad "pr-check: no arguments" "got $code: $out"

# A stand-in gh: answers from files in $W/gh, logs every call, and keeps what a PUT sends.
mkdir -p "$W/fakebin" "$W/gh"
cat > "$W/fakebin/gh" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$GH/log"
case "$*" in
  "pr view 3 --repo o/clips --json title --jq .title") cat "$GH/title" ;;
  "pr view 3 --repo o/clips --json body --jq .body") cat "$GH/body" ;;
  "pr view 3 --repo o/clips --json files --jq .files[].path") cat "$GH/files" ;;
  "api repos/o/clips --jq .private") echo false ;;
  "api repos/o/secret --jq .private") echo true ;;
  "api user --jq .login") echo me ;;
  "api repos/me/pr-media --jq .private") [ -e "$GH/media" ] && cat "$GH/media" || { echo "Not Found" >&2; exit 1; } ;;
  "api repos/me/pr-media --jq .default_branch") echo main ;;
  "repo create me/pr-media --public "*) echo false > "$GH/media" ;;
  "api repos/me/pr-media/contents/"*" --jq .sha") [ -e "$GH/sent-${2##*/}" ] && echo abc || exit 1 ;;
  "api -X PUT repos/me/pr-media/contents/"*) cp "$6" "$GH/sent-${4##*/}"; echo "${4#repos/me/pr-media/contents/}" ;;
  *) echo "unexpected: $*" >&2; exit 1 ;;
esac
EOF
chmod +x "$W/fakebin/gh"
export GH="$W/gh"
FAKE="$W/fakebin:$PATH"

good > "$GH/body"; printf '%s\n' "$T" > "$GH/title"; printf 'ui/style.css\n' > "$GH/files"
out="$(PATH="$FAKE" bash "$CHECK" o/clips 3 2>&1)"; code=$?
[ "$code" = 0 ] && ok "pr-check: an open PR is read from GitHub" || bad "pr-check: open PR" "got $code: $out"
printf 'It changed.\n\n%s\n' "$SIGN" > "$GH/body"
out="$(PATH="$FAKE" bash "$CHECK" o/clips 3 2>&1)"; code=$?
[ "$code" = 1 ] && printf '%s' "$out" | grep -q "ui/style.css" && ok "pr-check: an open PR with no pictures fails" || bad "pr-check: open PR, no pictures" "got $code: $out"

printf '\x89PNG fake picture\n' > "$W/before.png"
printf 'GIF89a fake clip\n' > "$W/after one.gif"
: > "$GH/log"
out="$(PATH="$FAKE" bash "$SHOT" o/clips 3 "Before: names only" "$W/before.png" "After: IDs" "$W/after one.gif" 2>"$W/err")"; code=$?
hash="$(sha256sum "$W/before.png" | cut -c1-12)"
want="Before: names only
![Before: names only](https://github.com/me/pr-media/blob/main/clips/3/$hash-before.png?raw=true)"
if [ "$code" = 0 ] && printf '%s' "$out" | grep -qF -- "$want" && printf '%s' "$out" | grep -q -- '-after-one.gif?raw=true)'; then
  ok "pr-shot: prints a captioned picture for each image"
else
  bad "pr-shot: prints" "got $code: $out $(cat "$W/err")"
fi
grep -q "made the public repository me/pr-media" "$W/err" && grep -q '^repo create me/pr-media --public' "$GH/log" &&
  ok "pr-shot: makes pr-media the first time and says so" || bad "pr-shot: makes pr-media" "$(cat "$W/err" "$GH/log")"
sent="$(sed -E 's/^\{"message":"screenshot","content":"//; s/"\}$//' "$GH/sent-$hash-before.png" | base64 -d 2>/dev/null)"
[ "$sent" = "$(cat "$W/before.png")" ] && ok "pr-shot: sends the image itself, from a file" || bad "pr-shot: sends the image" "$(cat "$GH/sent-$hash-before.png")"
: > "$GH/log"
out="$(PATH="$FAKE" bash "$SHOT" o/clips 3 "Before: names only" "$W/before.png" 2>&1)"; code=$?
[ "$code" = 0 ] && ! grep -q 'repo create\|PUT' "$GH/log" && ok "pr-shot: the same image again sends nothing new" || bad "pr-shot: again" "got $code: $(cat "$GH/log")"
: > "$GH/log"
out="$(PATH="$FAKE" bash "$SHOT" o/secret 3 "Before" "$W/before.png" 2>&1)"; code=$?
[ "$code" = 1 ] && printf '%s' "$out" | grep -q "private" && ! grep -q 'PUT' "$GH/log" && ok "pr-shot: refuses a private project" || bad "pr-shot: private" "got $code: $out"
# A Windows path's folders never reach the public file name. Git for Windows cannot make such a file.
if [ "$(uname -s | cut -c1-5)" != MINGW ] && [ "$(uname -s | cut -c1-4)" != MSYS ]; then
  printf '\x89PNG win\n' > "$W/Users\\someone\\shot.png"
  out="$(PATH="$FAKE" bash "$SHOT" o/clips 3 "After" "$W/Users\\someone\\shot.png" 2>&1)"; code=$?
  [ "$code" = 0 ] && printf '%s' "$out" | grep -q -- '-shot.png?raw=true)' && ! printf '%s' "$out" | grep -q someone &&
    ok "pr-shot: a backslash folder stays out of the name" || bad "pr-shot: backslash folder" "got $code: $out"
fi
echo true > "$GH/media"; : > "$GH/log"
printf '\x89PNG another\n' > "$W/new.png"
out="$(PATH="$FAKE" bash "$SHOT" o/clips 3 "Before" "$W/new.png" 2>&1)"; code=$?
[ "$code" = 1 ] && printf '%s' "$out" | grep -q "would show broken" && ! grep -q 'PUT' "$GH/log" && ok "pr-shot: refuses a private pr-media" || bad "pr-shot: private pr-media" "got $code: $out"
echo false > "$GH/media"
printf 'text\n' > "$W/notes.txt"
out="$(PATH="$FAKE" bash "$SHOT" o/clips 3 "Before" "$W/before.png" "After" "$W/notes.txt" 2>&1)"; code=$?
[ "$code" = 1 ] && printf '%s' "$out" | grep -q "not a PNG" && ok "pr-shot: checks every image before sending any" || bad "pr-shot: not an image" "got $code: $out"
out="$(PATH="$FAKE" bash "$SHOT" o/clips 3 "$W/before.png" 2>&1)"; code=$?
[ "$code" = 2 ] && ok "pr-shot: an image without a caption is a usage error" || bad "pr-shot: no caption" "got $code: $out"

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
