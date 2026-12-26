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

export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com

copied_kit() {
  local dir="$WORK/$1"
  mkdir -p "$dir/home/.claude"
  cp -R "$REPO/kit" "$dir/home/kit"
  export HOME="$dir/home"
  KIT="$HOME/kit"
  CORE="$HOME/.claude/CLAUDE.md"
  MASTER="$KIT/core.md"
}

# settings.json as setup leaves it: memory off and the kit's two hooks on, plus any extra lines.
settings_with() {
  printf '{\n  "autoMemoryEnabled": false,%s\n  "hooks": {\n    "Stop": [{"hooks": [{"type": "command", "shell": "bash", "command": "bash \\"$HOME/kit/bin/claude-hooks/ask-with-tool\\""}]}],\n    "PreToolUse": [{"matcher": "Bash|PowerShell", "hooks": [{"type": "command", "shell": "bash", "command": "bash \\"$HOME/kit/bin/claude-hooks/no-raw-commit\\""}]}]\n  }\n}\n' "$1"
}

# The README's install: memory off, the kit's own history with its hooks, core.md copied where threads load it.
new_kit() {
  copied_kit "$1"
  settings_with "" > "$HOME/.claude/settings.json"
  (cd "$KIT" && git init -q && git config core.hooksPath bin/hooks && git add -A && git commit -qm "the kit" > /dev/null 2>&1)
  bash "$KIT/bin/sync" > /dev/null
}

ready_kit() {
  new_kit "$1"
  sed -i 's/^Setup: not done$/Setup: done 2026-01-01/' "$MASTER"
  git -C "$KIT" commit -qam "set up" > /dev/null 2>&1
}

new_kit fresh
run bash "$KIT/bin/check"
expect "check fails on a kit that is installed but was never set up" 1 "setup has not been run"
holds "setup is the only thing a fresh install fails on" test "$(printf '%s\n' "$OUT" | grep -c '^FAIL')" = 1
holds "the install's first commit put core.md where threads load it" cmp -s "$MASTER" "$CORE"

ready_kit good
run bash "$KIT/bin/check"
expect "check passes on the shipped kit once it is installed and set up" 0 "check passed"

ready_kit lostcore
rm "$CORE"
run bash "$KIT/bin/check"
expect "check fails when the file every thread loads is gone" 1 "no thread is told how to work"
run bash "$KIT/bin/sync"
expect "sync puts the loaded file back" 0 "SYNCED"
run bash "$KIT/bin/check"
expect "check passes once sync has put it back" 0 "check passed"

ready_kit drift
printf '\nAn edit made by hand.\n' >> "$CORE"
run bash "$KIT/bin/check"
expect "check fails when the loaded file has drifted from core.md" 1 "is not the same as the committed core.md"
run bash "$KIT/bin/sync"
expect "sync replaces a drifted file and says where the old one went" 0 "archive/replaced/"
holds "the drifted file is kept, not lost" grep -rqF "An edit made by hand." "$KIT/archive/replaced"
holds "the kit's history leaves the kept copy out" git -C "$KIT" check-ignore -q archive/replaced/x-CLAUDE.md

ready_kit hookcommit
printf '\nA new rule.\n' >> "$MASTER"
run bash -c 'cd "$1" && bash bin/commit "a new rule" core.md' _ "$KIT"
expect "commit saves a change to core.md" 0 "SAVED"
holds "a commit to core.md updates the loaded file" grep -qF "A new rule." "$CORE"

ready_kit foreigncore
printf '# My notes\n\nAlways answer in French.\n' > "$MASTER"
run bash "$KIT/bin/check"
expect "check fails when core.md is not the kit's" 1 'it has no section called "How I work" "The words"'

ready_kit lookalike
printf 'Setup: done later\n\n## The words I avoid\n' > "$MASTER"
run bash "$KIT/bin/check"
expect "check fails a core.md whose headings only start like the kit's" 1 'it has no section called "How I work" "The words"'

ready_kit lostsection
sed -i 's/^## Recap$/## Reports/' "$MASTER"
bash "$KIT/bin/sync" > /dev/null
run bash "$KIT/bin/check"
expect "check names the one section core.md has lost" 1 'it has no section called "Recap".'

ready_kit crlf
sed -i 's/$/\r/' "$MASTER" "$CORE"
run bash "$KIT/bin/check"
expect "check passes core files saved with Windows line endings" 0 "check passed"
sed -i 's/\r$//' "$CORE"
run bash "$KIT/bin/check"
expect "check counts a copy that differs only in line endings as the same" 0 "check passed"

ready_kit elsewhere
mv "$KIT" "$HOME/my-kit"
run bash "$HOME/my-kit/bin/check"
expect "check fails a kit that is not the folder kit in the home folder" 1 "Move it there"

ready_kit "my home & co"
run bash "$KIT/bin/check"
expect "check passes when the home folder's name has a space and an ampersand" 0 "check passed"

ready_kit nohooks
git -C "$KIT" config --unset core.hooksPath
run bash "$KIT/bin/check"
expect "check fails when the kit's hooks are off" 1 "hooks are off"

ready_kit nohistory
rm -rf "$KIT/.git"
run bash "$KIT/bin/check"
expect "check fails a kit with no history of its own" 1 "no history of its own"

ready_kit loosebin
printf '#!/usr/bin/env bash\necho hi\n' > "$KIT/bin/helper"
run bash "$KIT/bin/check"
expect "check fails a script in bin that was never committed" 1 "bin/helper is not in the kit's history"

ready_kit ignoredbin
git -C "$KIT" config core.ignorecase true
holds "the shipped .gitignore does not hide bin/live where case is ignored, as on Windows" bash -c '! git -C "$1" check-ignore -q bin/live' _ "$KIT"
printf 'LIVE\n' > "$KIT/.gitignore"
printf '#!/usr/bin/env bash\n' > "$KIT/bin/live"
run bash "$KIT/bin/check"
expect "check fails a script in bin that .gitignore hides" 1 "bin/live is not in the kit's history"

ready_kit oldlog
printf '# Changes to the PC\n\n## A change from an older thread\n' > "$KIT/changes.md"
run bash "$KIT/bin/check"
expect "check fails when an older thread writes to changes.md again" 1 "changes.md is back"

ready_kit nomemorysetting
rm "$HOME/.claude/settings.json"
run bash "$KIT/bin/check"
expect "check fails when there is no settings file to turn memory off" 1 "memory is on"

ready_kit memoryon
printf '{ "autoMemoryEnabled": true }\n' > "$HOME/.claude/settings.json"
run bash "$KIT/bin/check"
expect "check fails when Claude Code's own memory is on" 1 "memory is on"

ready_kit compactoff
settings_with '
  "autoCompactEnabled": false,' > "$HOME/.claude/settings.json"
run bash "$KIT/bin/check"
expect "check fails when auto-compact is off" 1 "auto-compact is off"

ready_kit nohook
settings_with "" | grep -v ask-with-tool > "$HOME/.claude/settings.json"
run bash "$KIT/bin/check"
expect "check fails when a Claude Code hook is missing" 1 "missing: ask-with-tool"

ready_kit otherhooks
printf '%s\n' '{ "autoMemoryEnabled": false, "hooks": {' \
  '"Stop": [{"hooks": [{"type": "command", "command": "echo other"}]}, {"hooks": [{"type": "command", "command": "bash \"$HOME/kit/bin/claude-hooks/ask-with-tool\""}]}],' \
  '"PreToolUse": [{"hooks": [{"type": "command", "command": "bash \"$HOME/kit/bin/claude-hooks/no-raw-commit\""}], "matcher": "Bash|PowerShell"}] } }' > "$HOME/.claude/settings.json"
run bash "$KIT/bin/check"
expect "check passes the hooks beside other hooks, with keys in any order" 0 "check passed"

ready_kit wrongevent
settings_with "" | sed 's/"Stop"/"PostToolUse"/' > "$HOME/.claude/settings.json"
run bash "$KIT/bin/check"
expect "check fails a hook put under the wrong event" 1 "missing: ask-with-tool"

ready_kit compactsplit
settings_with '
  "autoCompactEnabled":
     false,' > "$HOME/.claude/settings.json"
run bash "$KIT/bin/check"
expect "check reads auto-compact off across a line break" 1 "auto-compact is off"

ready_kit commit
cd "$KIT"
printf '\nHalf done by another thread.\n' >> rig.md
printf '\n- Another | %s | staged by another thread\n' "$WORK" >> projects.md
git add projects.md
printf '# A change\n' > changes/2026-01-01-a-change.md
run bash bin/commit "a change" changes/2026-01-01-a-change.md
expect "commit saves the one file it is given" 0 "SAVED"
holds "the commit holds only that file" test "$(git show --name-only --format= HEAD)" = "changes/2026-01-01-a-change.md"
holds "another thread's unsaved file stays unsaved" test "$(git diff --name-only)" = "rig.md"
holds "another thread's staged file stays staged, and nothing else is" test "$(git diff --cached --name-only)" = "projects.md"
run bash bin/commit "again" changes/2026-01-01-a-change.md
expect "commit refuses when nothing changed" 2 "nothing changed"
mkdir -p backups && printf 'stream key\n' > backups/settings.json
run bash bin/commit "backup" backups/settings.json
expect "commit refuses a file the history leaves out" 2 "left out of the history"
run bash bin/commit "no files"
expect "commit refuses without files" 2 "usage"
cd "$REPO"

ready_kit midmerge
cd "$KIT"
BRANCH="$(git symbolic-ref --short HEAD)"
git checkout -q -b other
printf 'theirs\n' > notes.txt && git add notes.txt && git commit -qm theirs > /dev/null 2>&1
git checkout -q "$BRANCH"
printf 'ours\n' > notes.txt && git add notes.txt && git commit -qm ours > /dev/null 2>&1
git merge -q other > /dev/null 2>&1
printf 'resolved by hand\n' > notes.txt && git add notes.txt
printf '# During a merge\n' > changes/2026-01-03-during.md
run bash bin/commit "during" changes/2026-01-03-during.md
expect "commit refuses while another thread is in the middle of a merge" 2 "middle of a merge"
holds "the other thread's merge is still going" git rev-parse -q --verify MERGE_HEAD
holds "and its hand resolution is still staged" test "$(git show :notes.txt)" = "resolved by hand"
cd "$REPO"

ready_kit stagedsame
cd "$KIT"
printf '\nA staged line.\n' >> rig.md && git add rig.md && git show :rig.md > "$WORK/staged-rig"
git show HEAD:rig.md > rig.md
printf '# Mine\n' > changes/2026-01-04-mine.md
run bash bin/commit "mine" rig.md changes/2026-01-04-mine.md
expect "commit saves when one named file has nothing new" 0 "SAVED"
holds "a named file it did not save keeps what another thread staged" cmp -s "$WORK/staged-rig" <(git show :rig.md)
cd "$REPO"

ready_kit draft
printf '\nA draft nobody approved.\n' >> "$MASTER"
printf '# Something else\n' > "$KIT/changes/2026-01-05-else.md"
run bash -c 'cd "$1" && bash bin/commit "else" changes/2026-01-05-else.md' _ "$KIT"
holds "an unrelated commit does not publish an uncommitted draft of core.md" bash -c '! grep -qF "A draft nobody approved." "$1"' _ "$CORE"
run bash "$KIT/bin/check"
expect "check fails while core.md has changes not committed" 1 "not committed"

ready_kit twohandedits
printf '\nFirst hand edit.\n' >> "$CORE"
bash "$KIT/bin/sync" > /dev/null
printf '\nSecond hand edit.\n' >> "$CORE"
bash "$KIT/bin/sync" > /dev/null
holds "two hand edits replaced in the same second both stay in the archive" test "$(grep -rlF "hand edit." "$KIT/archive/replaced" | wc -l)" = 2

ready_kit leftoverlock
mkdir "$(git -C "$KIT" rev-parse --absolute-git-dir)/kit-sync.lock"
sleep 300 & HOLDER=$!
printf '%s\n' "$HOLDER" > "$(git -C "$KIT" rev-parse --absolute-git-dir)/kit-sync.lock/pid"
printf '\nA hand edit.\n' >> "$CORE"
run bash "$KIT/bin/sync"
expect "a lock folder left by an older version of sync changes nothing" 0 "SYNCED"
kill "$HOLDER" 2>/dev/null

ready_kit latesync
# A sync that read the rules, then stalled while a newer commit was synced, finishes last.
mkdir -p "$WORK/latesync/bin"
cat > "$WORK/latesync/bin/git" <<STALL
#!/usr/bin/env bash
if [[ "\$*" == *"show HEAD:core.md"* ]] && [ ! -e "$WORK/latesync/done" ]; then
  "$(command -v git)" "\$@"; rc=\$?
  touch "$WORK/latesync/read"
  until [ -e "$WORK/latesync/go" ]; do sleep 0.05; done
  touch "$WORK/latesync/done"
  exit \$rc
fi
exec "$(command -v git)" "\$@"
STALL
chmod +x "$WORK/latesync/bin/git"
cd "$KIT"
printf '\nAn older rule.\n' >> core.md
git -c core.hooksPath=/dev/null commit -qm older core.md > /dev/null 2>&1
PATH="$WORK/latesync/bin:$PATH" bash bin/sync > "$WORK/latesync/out" 2>&1 & LATE=$!
for _ in $(seq 1 200); do [ -e "$WORK/latesync/read" ] && break; sleep 0.05; done
printf '\nA newer rule.\n' >> core.md
git commit -qm newer core.md > /dev/null 2>&1
holds "the newer commit's own sync loaded the newer rule" grep -qF "A newer rule." "$CORE"
touch "$WORK/latesync/go"
wait "$LATE"
cd "$REPO"
holds "a sync that read older rules and finished last still leaves the newest rules loaded" cmp -s "$CORE" <(git -C "$KIT" show HEAD:core.md)

ready_kit manysyncs
cd "$KIT"
for n in 1 2 3 4 5 6; do
  printf '\nRule %s.\n' "$n" >> core.md
  git commit -qm "rule $n" core.md > /dev/null 2>&1 &
  for _ in 1 2 3 4; do bash bin/sync --quiet > /dev/null 2>&1 & done
  wait
done
for _ in 1 2 3 4 5 6 7 8; do bash bin/sync --quiet > /dev/null 2>&1 & done
wait
cd "$REPO"
holds "after many syncs at once, the loaded file is the newest committed core.md" cmp -s "$CORE" <(git -C "$KIT" show HEAD:core.md)
holds "and syncs that overlapped kept nothing as a hand edit" test ! -e "$KIT/archive/replaced"

ready_kit hookdir
rm "$KIT/bin/hooks/post-merge" && mkdir "$KIT/bin/hooks/post-merge"
run bash "$KIT/bin/check"
expect "check fails when a hook is a folder" 1 "hooks are off"

ready_kit nohookfiles
mv "$KIT/bin/hooks" "$WORK/nohookfiles-hooks"
run bash "$KIT/bin/check"
expect "check fails when the hook files are gone though the setting is on" 1 "hooks are off"

ready_kit rename
cd "$KIT"
mv rig.md machine.md
run bash bin/commit "rename" rig.md machine.md
expect "commit saves a rename" 0 "SAVED"
holds "a rename leaves nothing behind in the shared index" test -z "$(git status --porcelain -- rig.md machine.md)"
cd "$REPO"

ready_kit hooknotrun
chmod -x "$KIT/bin/hooks/post-commit"
if [ -x "$KIT/bin/hooks/post-commit" ]; then
  printf 'skip  check fails when a hook cannot run: on this system a #! file always runs\n'
else
  run bash "$KIT/bin/check"
  expect "check fails when a hook cannot run" 1 "hooks are off"
fi

ready_kit twopcs
git init -q --bare "$WORK/twopcs/github.git"
BRANCH="$(git -C "$KIT" symbolic-ref --short HEAD)"
git -C "$KIT" remote add origin "$WORK/twopcs/github.git"
git -C "$KIT" push -q origin "$BRANCH"
PC1_HOME="$HOME"
PC2_HOME="$WORK/twopcs/pc2"
mkdir -p "$PC2_HOME/.claude"
git clone -q "$WORK/twopcs/github.git" "$PC2_HOME/kit"
git -C "$PC2_HOME/kit" config core.hooksPath bin/hooks
HOME="$PC2_HOME" bash "$PC2_HOME/kit/bin/sync" > /dev/null
cd "$KIT"
printf '\nA rule made on the first PC.\n' >> core.md
run bash bin/commit "a rule" core.md
expect "commit sends to GitHub when the kit has a remote" 0 "SAVED AND SENT"
cd "$PC2_HOME/kit"
HOME="$PC2_HOME" git pull -q origin "$BRANCH"
holds "a pull on the other PC updates the file its threads load" grep -qF "A rule made on the first PC." "$PC2_HOME/.claude/CLAUDE.md"
holds "a loaded file that was only out of date is not kept as an edit" test ! -d "$PC2_HOME/kit/archive/replaced"
printf '\nA decision from the second PC.\n' >> decisions/README.md
HOME="$PC2_HOME" run bash bin/commit "from pc2" decisions/README.md
expect "the second PC sends its own commit" 0 "SAVED AND SENT"
cd "$KIT"
printf '\nStill being written here.\n' >> rig.md
printf '# Another change\n' > changes/2026-01-02-another.md
run bash bin/commit "another" changes/2026-01-02-another.md
expect "commit brings in the other PC's work and sends, with another thread's file open" 0 "SAVED AND SENT"
holds "the other PC's decision arrived" grep -qF "A decision from the second PC." decisions/README.md
holds "the half-written file is still unsaved" test "$(git diff --name-only)" = "rig.md"
holds "GitHub has both PCs' work" git -C "$WORK/twopcs/github.git" cat-file -e "$BRANCH:changes/2026-01-02-another.md"
holds "commit never leaves a merge open in the shared folder" bash -c '! git rev-parse -q --verify MERGE_HEAD'
cd "$PC2_HOME/kit"
HOME="$PC2_HOME" git pull -q origin "$BRANCH"
printf '\nThe second PC edits the rig.\n' >> rig.md
HOME="$PC2_HOME" run bash bin/commit "rig from pc2" rig.md
cd "$KIT"
before="$(cat rig.md)"
printf '# A third change\n' > changes/2026-01-06-third.md
run bash bin/commit "third" changes/2026-01-06-third.md
expect "commit does not bring in the other PC's change to a file a thread here is editing" 1 "being edited here"
holds "the half-written file is untouched" test "$(cat rig.md)" = "$before"
holds "and no merge was left open" bash -c '! git rev-parse -q --verify MERGE_HEAD'
git checkout -q -- rig.md
mkdir -p notes && printf 'kept here, outside the history\n' > notes/local.md
printf 'notes/local.md\n' >> .git/info/exclude
cd "$PC2_HOME/kit"
HOME="$PC2_HOME" git pull -q origin "$BRANCH"
mkdir -p notes && printf 'from the second PC\n' > notes/local.md
HOME="$PC2_HOME" run bash bin/commit "notes from pc2" notes/local.md
cd "$KIT/skills"
printf '# A fourth change\n' > ../changes/2026-01-07-fourth.md
run bash ../bin/commit "fourth" ../changes/2026-01-07-fourth.md
expect "commit, run from a subfolder, refuses an incoming file that exists here outside the history" 1 "being edited here"
holds "the local file outside the history is untouched" grep -qF "kept here, outside the history" "$KIT/notes/local.md"
cd "$REPO"
cd "$REPO"
HOME="$PC1_HOME"

# README "More than one PC": a Linux workspace, or any new machine, where git knows no one.
ready_kit join
git init -q --bare "$WORK/join/github.git"
git -C "$KIT" remote add origin "$WORK/join/github.git"
git -C "$KIT" push -q origin "$(git -C "$KIT" symbolic-ref --short HEAD)"
JOIN_HOME="$WORK/join/workspace"
mkdir -p "$JOIN_HOME/.claude"
run env -u GIT_AUTHOR_NAME -u GIT_AUTHOR_EMAIL -u GIT_COMMITTER_NAME -u GIT_COMMITTER_EMAIL \
  HOME="$JOIN_HOME" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 bash -c '
  set -e
  git clone -q "$1" ~/kit && git -C ~/kit config core.hooksPath bin/hooks
  if [ -z "$(git -C ~/kit config user.email)" ]; then
    git -C ~/kit config user.name "$(git -C ~/kit log -1 --format=%an)"
    git -C ~/kit config user.email "$(git -C ~/kit log -1 --format=%ae)"
  fi
  bash ~/kit/bin/sync
  cp "$2" ~/.claude/settings.json
  bash ~/kit/bin/check
  cd ~/kit && printf "\n## The Linux workspace\n\nNo screen and no stream (2026-01-01).\n" >> rig.md
  bash bin/commit "the workspace in rig.md" rig.md' _ "$WORK/join/github.git" "$HOME/.claude/settings.json"
expect "a machine that joins with the README's steps passes check and saves its first fact" 0 "SAVED AND SENT"
holds "its save carries the kit's own name, not one git made up" \
  test "$(git -C "$WORK/join/github.git" log -1 --format='%an <%ae>')" = "test <test@example.com>"

ready_kit send
git init -q --bare "$WORK/send/github.git"
BRANCH="$(git -C "$KIT" symbolic-ref --short HEAD)"
cd "$KIT"
run bash bin/commit --send
expect "commit --send says so when the folder has no GitHub copy" 1 "no GitHub copy"
run bash bin/commit --send core.md
expect "commit --send refuses anything after it" 2 "takes nothing else"
git remote add origin "$WORK/send/missing.git"
printf '# Made while offline\n' > changes/2026-01-08-offline.md
run bash bin/commit "offline" changes/2026-01-08-offline.md
expect "commit saves here when GitHub cannot be reached" 1 "SAVED HERE, NOT SENT"
git remote set-url origin "$WORK/send/github.git"
run bash bin/commit --send
expect "commit --send sends what was saved while offline" 0 "SENT"
holds "GitHub has the commit made offline" git -C "$WORK/send/github.git" cat-file -e "$BRANCH:changes/2026-01-08-offline.md"
SEND_PC2="$WORK/send/pc2"
mkdir -p "$SEND_PC2/.claude"
git clone -q "$WORK/send/github.git" "$SEND_PC2/kit"
git -C "$SEND_PC2/kit" config core.hooksPath bin/hooks
printf '\nA rule sent from the first PC.\n' >> core.md
run bash bin/commit "rule" core.md
cd "$SEND_PC2/kit"
HOME="$SEND_PC2" run bash bin/commit --send
expect "commit --send on a PC with nothing new brings in GitHub's work" 0 "SENT"
holds "it takes GitHub's work as it is, with no merge commit" test "$(git rev-parse HEAD)" = "$(git -C "$WORK/send/github.git" rev-parse "$BRANCH")"
holds "and the rules its threads load are the new ones" grep -qF "A rule sent from the first PC." "$SEND_PC2/.claude/CLAUDE.md"
cd "$REPO"

ready_kit sendrefs
git init -q --bare "$WORK/sendrefs/github.git"
BRANCH="$(git -C "$KIT" symbolic-ref --short HEAD)"
cd "$KIT"
git remote add origin "$WORK/sendrefs/github.git"
git tag "$BRANCH"
printf '# With a tag of the same name\n' > changes/2026-01-09-tag.md
run bash bin/commit "tag" changes/2026-01-09-tag.md
expect "commit sends to the branch even when a tag has the same name" 0 "SAVED AND SENT"
holds "GitHub's branch has it" git -C "$WORK/sendrefs/github.git" cat-file -e "refs/heads/$BRANCH:changes/2026-01-09-tag.md"
holds "and no branch called heads/ was made" test -z "$(git -C "$WORK/sendrefs/github.git" for-each-ref refs/heads/heads)"
SR_PC2="$WORK/sendrefs/pc2"
mkdir -p "$SR_PC2/.claude"
git clone -q "$WORK/sendrefs/github.git" "$SR_PC2/kit"
printf '\nThe second PC edits the rig.\n' >> "$SR_PC2/kit/rig.md"
(cd "$SR_PC2/kit" && HOME="$SR_PC2" bash bin/commit "rig" rig.md > /dev/null)
git update-index --chmod=+x rig.md
printf '# A staged permission change stays\n' > changes/2026-01-10-mode.md
run bash bin/commit "mode" changes/2026-01-10-mode.md
expect "commit does not bring in a file whose permissions are staged here" 1 "being edited here"
holds "the staged permission change is still staged" test "$(git ls-files -s rig.md | cut -c1-6)" = "100755"
git update-index --chmod=-x rig.md
git tag -d "$BRANCH" > /dev/null
cd "$REPO"

ready_kit big
for _ in $(seq 1 1050); do printf 'word '; done >> "$MASTER"
run bash "$KIT/bin/check"
expect "check fails a core file over its limit" 1 "the limit is 1100"

ready_kit pointer
printf '\nRead `~/kit/skills/gone/SKILL.md` first.\n' >> "$MASTER"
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

ready_kit elsewhere
printf -- '- Clips | %s | highlight clips (on: SOME-OTHER-PC, ONE-MORE)\n' "$WORK/nowhere" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check passes a project that is on another machine only" 0 "only on: SOME-OTHER-PC, ONE-MORE"
mkdir -p "$HOME/homeproject"
printf -- '- Home | ~/homeproject | in the home folder\n' >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check judges a project written from the home folder" 1 "homeproject has no CLAUDE.md"
printf '# P\n' > "$HOME/homeproject/CLAUDE.md"
run bash "$KIT/bin/check"
expect "check finds a project written from the home folder" 0 "homeproject/CLAUDE.md is 2 of 300 words"

ready_kit belongshere
printf -- '- Clips | %s | highlight clips (on: SOME-OTHER-PC, %s)\n' "$WORK/nowhere" "$(hostname | tr '[:lower:]' '[:upper:]')" >> "$KIT/projects.md"
run bash "$KIT/bin/check"
expect "check misses a project on the machine its line names" 1 "its line says it is on this machine"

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

run bash "$REPO/tests/hooks.sh"
expect "the Claude Code hooks and bin/offline pass their own tests" 0 "0 failed"

run bash "$REPO/tests/update.sh"
expect "bin/update passes its own tests" 0 "0 failed"

run bash "$REPO/tests/preview.sh"
expect "bin/preview passes its own tests" 0 "0 failed"

run bash "$REPO/tests/pr.sh"
expect "bin/pr-check and bin/pr-shot pass their own tests" 0 "0 failed"

printf '\n%s passed, %s failed\n' "$passed" "$failed"
[ "$failed" = 0 ]
