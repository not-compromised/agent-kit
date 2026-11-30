#!/usr/bin/env bash
# Tests the Claude Code hooks in bin/claude-hooks and bin/offline, with stand-in folders and a
# stand-in bin/live. Run: bash tests/hooks.sh
set -u
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
[ -d "$SRC/kit/bin/claude-hooks" ] && SRC="$SRC/kit"  # the agent-kit repository keeps the kit in kit/
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
W="$(cd "$W" && pwd -P)"
mkdir -p "$W/home/kit/bin" "$W/proj" "$W/wt" "$W/other"
cp -R "$SRC/bin/claude-hooks" "$W/home/kit/bin/"
cp "$SRC/bin/offline" "$W/home/kit/bin/offline"
KIT="$W/home/kit"
printf '# Projects\n\n- proj | %s | a project\n- win | C:/Users/kylel/stream | a Windows-style path\n' "$W/proj" > "$KIT/projects.md"
export HOME="$W/home"
pass=0; fail=0
ok() { echo "ok    $1"; pass=$((pass + 1)); }
bad() { echo "FAIL  $1: $2"; fail=$((fail + 1)); }
# A string as JSON: backslashes, quotes and line breaks escaped.
js() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | awk 'BEGIN { ORS = "" } NR > 1 { print "\\n" } { print }'; }

commit_hook() { # name cwd command want(deny|allow) [tool, Bash by default]
  local out
  out="$(printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"%s","tool_input":{"command":"%s","description":"d"},"cwd":"%s"}' "${5:-Bash}" "$(js "$3")" "$(js "$2")" |
    bash "$KIT/bin/claude-hooks/no-raw-commit")"
  local got=allow
  printf '%s' "$out" | grep -q '"permissionDecision":"deny"' && got=deny
  if [ "$got" = "$4" ]; then ok "commit hook: $1"; else bad "commit hook: $1" "wanted $4, got $got: $out"; fi
  if [ "$got" = deny ] && python3 -c 'pass' 2>/dev/null &&
    ! printf '%s' "$out" | python3 -c 'import json,sys; json.load(sys.stdin)' 2>/dev/null; then
    bad "commit hook: $1" "the deny is not valid JSON: $out"
  fi
}
commit_hook "git commit in the kit" "$KIT" 'git commit -m "x"' deny
commit_hook "git add in the kit" "$KIT" 'git add core.md' deny
commit_hook "git commit in a subfolder of the kit" "$KIT/skills" 'git commit -am x' deny
commit_hook "git commit in a thread's own worktree" "$W/wt" 'git commit -m x' allow
commit_hook "cd into a project, then git add" "$W/wt" "cd $W/proj && git add ." deny
commit_hook "git -C a project" "$W/wt" "git -C \"$W/proj\" commit -m x" deny
commit_hook "git -c option before commit" "$KIT" 'git -c core.hooksPath=/dev/null commit -m x' deny
commit_hook "git commit-tree is not a commit" "$KIT" 'git commit-tree abc -m x' allow
commit_hook "bin/commit itself" "$KIT" 'bash ~/kit/bin/commit "what changed" core.md' allow
commit_hook "git status and log" "$KIT" 'git status; git log --grep commit -3' allow
commit_hook "PowerShell Set-Location into a project" "$W/other" "Set-Location '$W/proj'; git commit -am x" deny
commit_hook "cd out of the kit first" "$KIT" "cd $W/wt && git commit -m x" allow
commit_hook "cd with ~ into the kit" "$W/other" 'cd ~/kit && git add -A' deny
commit_hook "Windows path with backslashes" 'C:\Users\kylel\stream' 'git add -A' deny
commit_hook "Git Bash /c/ path" "$W/other" 'cd /c/Users/kylel/stream; git commit -m x' deny
commit_hook "echoing the words is not running them" "$KIT" 'echo "git add" > notes.txt' allow
commit_hook "two lines, the second commits" "$W/wt" "cd $W/proj
git commit -m x" deny
commit_hook "nothing about git" "$KIT" 'ls -la' allow
commit_hook "bin/commit with git add in its message" "$KIT" 'bash ~/kit/bin/commit "Replace git add for this repo" README.md' allow
commit_hook "a quoted semicolon is not a separator" "$KIT" 'echo "first; git add .; last"' allow
commit_hook "each git -C in order" 'C:\Users\kylel' 'git -C C:/Users/kylel -C stream add .' deny
commit_hook "-C inside a commit message is not an option" 'C:\Users\kylel\stream' 'git commit -m "Track -C C:/Users/kylel elsewhere"' deny
commit_hook ".. out of a project into a worktree" 'C:\Users\kylel\stream' 'Set-Location C:/Users/kylel/stream/../.t3/worktrees/topic; git add .' allow
commit_hook "PowerShell spells it Git" 'C:\Users\kylel\stream' 'Git add .' deny
commit_hook "PowerShell call operator" 'C:\Users\kylel\stream' '& git.exe commit -m x' deny
commit_hook "a full path to git" 'C:\Users\kylel\stream' '"C:/Program Files/Git/cmd/git.exe" add -A' deny
commit_hook "a subshell into a project" "$W/wt" "(cd $W/proj && git commit -m x)" deny
commit_hook "a VAR=value before git" "$KIT" 'GIT_EDITOR=true git commit' deny
commit_hook "env before git" "$KIT" 'env git commit -m x' deny
commit_hook "bash -c around git" "$W/wt" "bash -c 'cd $W/proj && git add .'" deny
commit_hook "powershell -Command around git" "$W/wt" "powershell -NoProfile -Command \"Set-Location $W/proj; git add .\"" deny
commit_hook "bash -c around harmless git" "$W/wt" "bash -c 'git status'" allow
commit_hook "bash keeps backslashes inside double quotes" "$W/other" 'cd "C:\Users\kylel\stream" && git add .' deny
commit_hook "PowerShell keeps backslashes everywhere" "$W/other" 'Set-Location C:\Users\kylel\stream; git add .' deny PowerShell
commit_hook "PowerShell Git add" 'C:\Users\kylel\stream' 'Git add .' deny PowerShell
commit_hook "a backslash-escaped git" "$KIT" 'g\it commit -m x' deny
commit_hook "--git-dir into the kit" "$W/wt" "git --git-dir=$KIT/.git --work-tree=$KIT add ." deny
commit_hook "GIT_DIR into a project" "$W/wt" "GIT_DIR=$W/proj/.git git commit -m x" deny
commit_hook "bash -lc around git" "$W/wt" "bash -lc 'cd $W/proj && git commit -m x'" deny
commit_hook "powershell -ExecutionPolicy Bypass -Command" "$W/wt" "powershell -NoProfile -ExecutionPolicy Bypass -Command 'Set-Location $W/proj; git add .'" deny
commit_hook "env with an option" "$KIT" 'env -i git add .' deny
commit_hook "timeout with a duration" "$KIT" 'timeout 30 git commit -m x' deny
commit_hook "a cd inside a subshell ends with it" "$KIT" '(cd ..) && git add core.md' deny
commit_hook "a subshell into a worktree" "$KIT" "(cd $W/wt && git commit -m x)" allow
commit_hook "a here-document's lines are text" "$KIT" "cat > notes.md <<'EOF'
git add .
git commit -m x
EOF
echo done" allow
commit_hook "after a here-document, commands count again" "$KIT" "cat > notes.md <<EOF
text
EOF
git add notes.md" deny
commit_hook "-c with nothing after it does not hang" "$KIT" 'git -c; echo add' allow
commit_hook "PowerShell keeps backslashes in quotes" 'C:\Users\kylel' 'Git -C "C:\Users\kylel\stream" add .' deny PowerShell
commit_hook "PowerShell -LiteralPath .. into a worktree" 'C:\Users\kylel\stream' 'Set-Location -LiteralPath "..\.t3\worktrees\topic"; Git add .' allow PowerShell
commit_hook "an escaped ; is an argument, not a separator" "$KIT" "printf '%s\n' \; git add ." allow
commit_hook "an escaped quote does not hide the next command" "$KIT" 'printf "%s\n" a\"b; git add core.md' deny
commit_hook "a comment is not a command" "$KIT" 'git status # inspect; git add only after review' allow
commit_hook "a comment line before a command" "$KIT" '# git add later
git status' allow
commit_hook "a word with # inside is not a comment" "$KIT" 'git add notes#1.md' deny
commit_hook "PowerShell script block into a worktree" 'C:\Users\kylel\stream' '& { Set-Location -LiteralPath "..\.t3\worktrees\topic"; git add . }' allow PowerShell
commit_hook "PowerShell block in a project" 'C:\Users\kylel' 'Get-Item x | ForEach-Object { Set-Location C:\Users\kylel\stream; git add . }' deny PowerShell
commit_hook "Pop-Location goes back" 'C:\Users\kylel\.t3\worktrees\topic' 'Push-Location C:\Users\kylel\stream; git status; Pop-Location; git add .' allow PowerShell
commit_hook "pushd into a project" "$W/wt" "pushd $W/proj && git add ." deny
commit_hook "popd out of a project" "$W/wt" "pushd $W/proj && popd && git add ." allow
commit_hook "<<- here-document skips indented text" "$KIT" "cat <<-EOF
	git add .
	EOF
git status" allow
commit_hook "<<- here-document ends at the first delimiter line" "$KIT" "cat <<-EOF
	Notes
	EOF
git add README.md" deny
commit_hook "a space-indented EOF does not end a << here-document" "$KIT" "cat <<EOF
 EOF
git add .
EOF
git status" allow
commit_hook "bash -lc with two lines" "$KIT" "bash -lc 'git status
git add README.md'" deny
commit_hook "\${HOME} in a cd" "$W/other" 'cd ${HOME}/kit && git add .' deny
commit_hook "a cd inside a { } block carries on after it" "$W/wt" "{ cd $W/proj; } && git add ." deny
commit_hook "a Set-Location inside a script block carries on" 'C:\Users\kylel' '& { Set-Location C:\Users\kylel\stream }; git add .' deny PowerShell
commit_hook "1<<2 in arithmetic is not a here-document" "$KIT" 'echo $((1<<2))
git add .' deny
commit_hook "<<X\$Y is not skipped" "$KIT" 'cat <<X$Y
git add .
X' deny
commit_hook "--git-dir elsewhere" "$KIT" "cd $W/wt && git --git-dir=$W/wt/.git commit -m x" allow

# Speed: long commands under the 20,000-character limit stay quick.
speedy() { # name command
  local start end
  start=$(date +%s)
  commit_hook "$1" "$KIT" "$2" "$3"
  end=$(date +%s)
  [ $((end - start)) -le 3 ] && ok "commit hook: $1 takes under 3 seconds" || bad "commit hook: speed of $1" "took $((end - start))s"
}
xs="$(printf 'x%.0s' $(seq 1 19000))"
speedy "a long quoted argument" "printf '%s' 'git add $xs'" allow
colons="$(printf ':\n%.0s' $(seq 1 9000))"
speedy "9,000 short lines" "$colons# git add later" allow
dots="$(printf '\\.%.0s' $(seq 1 9000))"
speedy "9,000 escaped dots" "echo git add $dots" allow

stop_hook() { # name message stop_active want(block|pass)
  local out got=pass
  out="$(printf '{"session_id":"s","hook_event_name":"Stop","stop_hook_active":%s,"last_assistant_message":"%s"}' "$3" "$(js "$2")" |
    bash "$KIT/bin/claude-hooks/ask-with-tool")"
  printf '%s' "$out" | grep -q '"decision":"block"' && got=block
  if [ "$got" = "$4" ]; then ok "question hook: $1"; else bad "question hook: $1" "wanted $4, got $got: $out"; fi
}
stop_hook "ends on a question" 'Done. The history keeps 5.

Want me to make it keep more?' false block
stop_hook "ends on a statement" 'Done. The history keeps 5.

Left for you: nothing.' false pass
stop_hook "sent back once already" 'Want me to make it keep more?' true pass
stop_hook "question in bold" 'All set.

**Is today a stream day?**' false block
stop_hook "question earlier, statements after" 'Why did it fail? The driver.
Fixed it.
Tested it.
Cleaned up.
Undo: roll back the driver.' false pass
stop_hook "quotes and a closing bracket" 'Left for you: say "I'\''m off" when you finish (then I make the before-and-after versions?)' false block
stop_hook "a question answered on the last line" 'Was it fixed?
Yes, I fixed it.' false pass
out="$(printf '{"hook_event_name":"Stop","stop_hook_active":false,"last_assistant_message":"All done.\\r\\nReady?\\r\\n"}' | bash "$KIT/bin/claude-hooks/ask-with-tool")"
printf '%s' "$out" | grep -q '"decision":"block"' && ok "question hook: Windows line endings" || bad "question hook: Windows line endings" "$out"
out="$(printf '%s' '{"stop_hook_active":false,"last_assistant_message":"Ready?\u000a"}' | bash "$KIT/bin/claude-hooks/ask-with-tool")"
printf '%s' "$out" | grep -q '"decision":"block"' && ok "question hook: a \\u000a line break" || bad "question hook: \\u000a" "$out"
stop_hook "quoted words, statement at the end" 'Left for you: say "I'\''m off" when you finish.' false pass
out="$(printf '{"hook_event_name":"Stop","stop_hook_active":false}' | bash "$KIT/bin/claude-hooks/ask-with-tool")"
[ -z "$out" ] && ok "question hook: no reply text, nothing to do" || bad "question hook: no reply text" "$out"

# bin/offline, with a stand-in bin/live that answers what LIVE_CODE and LIVE_OUT say.
cat > "$KIT/bin/live" <<'S'
#!/usr/bin/env bash
printf '%s\r\n' "$LIVE_OUT"; exit "$LIVE_CODE"
S
offline() { # name live_code live_out want_exit want_text ran(yes|no)
  rm -f "$W/ran"
  local out code
  out="$(LIVE_CODE="$2" LIVE_OUT="$3" bash "$KIT/bin/offline" touch "$W/ran")"; code=$?
  local ran=no; [ -e "$W/ran" ] && ran=yes
  if [ "$code" = "$4" ] && [ "$ran" = "$6" ] && { [ -z "$5" ] || printf '%s' "$out" | grep -qF -- "$5"; }; then ok "offline: $1"
  else bad "offline: $1" "exit $code, ran $ran: $out"; fi
}
offline "offline runs it" 0 "OFFLINE  Streamlabs is open and not streaming" 0 "" yes
offline "live runs nothing" 1 "LIVE  Streamlabs is streaming (live)" 101 "NOT RUN  LIVE" no
offline "cannot tell runs nothing" 2 "CANNOT TELL  no answer" 102 "could not tell" no
offline "a crashed check runs nothing" 1 "Traceback: boom" 102 "could not tell" no
offline "OFFLINE with a failing exit runs nothing" 2 "OFFLINE  but exit 2" 102 "could not tell" no
offline "an unknown word starting with OFFLINE runs nothing" 0 "OFFLINE_UNKNOWN" 102 "could not tell" no
out="$(LIVE_CODE=0 LIVE_OUT=OFFLINE bash "$KIT/bin/offline" sh -c 'exit 7')"; code=$?
[ "$code" = 7 ] && ok "offline: passes on the command's own exit code" || bad "offline: exit code" "got $code"
out="$(bash "$KIT/bin/offline")"; code=$?
[ "$code" = 102 ] && ok "offline: nothing to run" || bad "offline: nothing to run" "got $code: $out"
# A kit with no bin/live goes by the LIVE file alone.
rm "$KIT/bin/live"; rm -f "$W/ran"
out="$(bash "$KIT/bin/offline" touch "$W/ran")"; code=$?
[ "$code" = 0 ] && [ -e "$W/ran" ] && ok "offline: no live check and no LIVE file runs it" || bad "offline: no bin/live" "got $code: $out"
printf '2026-01-01 20:00\n' > "$KIT/LIVE"; rm -f "$W/ran"
out="$(bash "$KIT/bin/offline" touch "$W/ran")"; code=$?
[ "$code" = 101 ] && [ ! -e "$W/ran" ] && ok "offline: the LIVE file alone runs nothing" || bad "offline: LIVE file" "got $code: $out"

echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
