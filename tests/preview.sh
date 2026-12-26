#!/usr/bin/env bash
# Tests bin/preview with real pages on this machine and stand-ins for systemd and Tailscale. Run: bash tests/preview.sh
set -u
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
W="$(mktemp -d)" || exit 1
W="$(cd "$W" && pwd -P)"
pass=0; fail=0
ok() { echo "ok    $1"; pass=$((pass + 1)); }
bad() { echo "FAIL  $1: $2"; fail=$((fail + 1)); }
want() { # name code text: checks $code and $out
  if [ "$code" = "$2" ] && printf '%s' "$out" | grep -qF -- "$3"; then ok "$1"; else bad "$1" "$code: $out"; fi
}
g() { git -c user.name=t -c user.email=t@example.com "$@"; }
finish() { printf '%s passed, %s failed\n' "$pass" "$fail"; [ "$fail" = 0 ]; exit; }
export FAKE="$W/fake" KIT_PREVIEW_WAIT=6
mkdir -p "$FAKE"
cleanup() {
  local p
  for p in "$FAKE"/*.pid; do [ -s "$p" ] && kill -- "-$(cat "$p")" 2>/dev/null; done
  rm -rf "${W:?}"
}
trap cleanup EXIT

export HOME="$W/home"
unset XDG_CONFIG_HOME KIT_PREVIEWS
KIT="$HOME/kit"
mkdir -p "$KIT/bin" "$KIT/previews" "$W/bin"
cp "$SRC/kit/bin/preview" "$KIT/bin/preview"
cp "$SRC/kit/previews/README.md" "$KIT/previews/"
preview() { out="$(bash "$KIT/bin/preview" "$@" 2>&1)"; code=$?; }

if [ "$(uname -s)" != Linux ]; then
  preview show page main
  want "preview: on a PC it sends the agent to the server" 2 "previews run on the Linux server"
  finish
fi

cat > "$W/bin/systemctl" <<'FAKE_SYSTEMCTL'
#!/usr/bin/env bash
[ "$1" = --user ] && shift
verb="$1"; shift
now=""; unit=""
for a in "$@"; do case "$a" in --now) now=1 ;; -*) ;; *) unit="$a" ;; esac; done
pid="$FAKE/$unit.pid"
up() { [ -s "$pid" ] && kill -0 "$(cat "$pid")" 2>/dev/null; }
down() {
  up && { kill -- "-$(cat "$pid")" 2>/dev/null; for _ in $(seq 50); do up || break; sleep 0.1; done; }
  : > "$pid"
}
case "$verb" in
  daemon-reload | enable) ;;
  is-active) up ;;
  disable) [ -z "$now" ] || down ;;
  restart)
    down
    start="$(sed -n 's/^ExecStart=\/bin\/bash "\(.*\)"$/\1/p' "$HOME/.config/systemd/user/$unit")"
    setsid /bin/bash "$start" > "$FAKE/$unit.log" 2>&1 < /dev/null &
    echo $! > "$pid" ;;
esac
FAKE_SYSTEMCTL
cat > "$W/bin/journalctl" <<'FAKE_JOURNAL'
#!/usr/bin/env bash
while [ "$#" -gt 0 ]; do [ "$1" = -u ] && cat "$FAKE/$2.log"; shift; done
FAKE_JOURNAL
cat > "$W/bin/tailscale" <<'FAKE_TAILSCALE'
#!/usr/bin/env bash
mode="$(cat "$FAKE/mode")"
[ "$mode" = signed-out ] && { echo '{"BackendState":"NeedsLogin"}'; exit 0; }
case "$*" in
  "status --json") echo '{"BackendState":"Running","Self":{"DNSName":"server.example.ts.net."},"Peer":{"x":{"DNSName":"other.example.ts.net."}}}' ;;
  "serve status --json") [ "$mode" = no-answer ] && exit 1; cat "$FAKE/serve" ;;
  "serve --bg --yes --https="*)
    [ "$mode" = no-https ] && exit 1
    funnel='{}'; [ "$mode" = funnel-comes-on ] && funnel='{"server.example.ts.net:8443":true}'
    printf '{"AllowFunnel":%s,"Web":{"server.example.ts.net:%s":{"Handlers":{"/":{"Proxy":"%s"}}}}}\n' "$funnel" "${4#--https=}" "$5" > "$FAKE/serve" ;;
  "serve --yes --https="*" off") echo '{}' > "$FAKE/serve" ;;
  *) exit 1 ;;
esac
FAKE_TAILSCALE
printf '#!/usr/bin/env bash\nexit 1\n' > "$W/bin/sudo"
chmod +x "$W/bin/systemctl" "$W/bin/journalctl" "$W/bin/tailscale" "$W/bin/sudo"
export PATH="$W/bin:$PATH"
echo normal > "$FAKE/mode"
echo '{}' > "$FAKE/serve"

PORT="$(python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')"
page() { curl -s --max-time 5 "http://127.0.0.1:$PORT/$1"; }

# A project with a GitHub copy, three branches and a page of its own.
P="$HOME/my app"
git init -q --bare -b main "$W/github.git"
git init -q -b main "$P"
cat > "$P/serve.py" <<'SERVE'
import http.server, os
class Page(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        body = open(os.path.join(os.environ["PREVIEW_DATA"], "names") if self.path == "/names" else "page").read()
        self.send_response(200); self.end_headers(); self.wfile.write(body.encode())
http.server.ThreadingHTTPServer((os.environ["HOST"], int(os.environ["PORT"])), Page).serve_forever()
SERVE
echo "first" > "$P/page"
g -C "$P" add serve.py page && g -C "$P" commit -qm "the first page"
g -C "$P" remote add origin "$W/github.git" && g -C "$P" push -q origin main
g -C "$P" switch -qc feat/new && echo "second" > "$P/page" && g -C "$P" commit -qam "the second page"
g -C "$P" switch -qc broken main && echo 'raise SystemExit("no page today")' > "$P/serve.py" && g -C "$P" commit -qam "broken"
g -C "$P" switch -q main

preview show page main
want "preview: a project with no file of its own is explained" 2 "previews/page is not in the kit"
printf 'folder=~/my app\nport=%s\n' "$PORT" > "$KIT/previews/page"
preview show page main
want "preview: a file with no run command is refused" 2 "needs folder=, port= and run="
conf() { # setup command, or nothing
  printf 'folder=~/my app\nport=%s\nseed=echo Ada >> "$PREVIEW_DATA/names"\nrun=exec python3 serve.py\n' "$PORT" > "$KIT/previews/page"
  [ -z "${1:-}" ] || printf 'setup=%s\n' "$1" >> "$KIT/previews/page"
}
conf 'test -f page && echo ready > built'

preview status
want "preview: status before anything is shown" 0 "page  not running"
preview show page nothere
want "preview: a branch that does not exist is refused" 1 "there is no branch nothere"
preview show page main
want "preview: main is shown at the fixed address" 0 "SHOWING  https://server.example.ts.net:$PORT"
[ "$(page "")" = first ] && ok "preview: the page is main's" || bad "preview: main's page" "$(page "")"
[ "$(page names)" = Ada ] && ok "preview: it reads the made-up data" || bad "preview: data" "$(page names)"
[ ! -e "$P/built" ] && ok "preview: the project folder is untouched" || bad "preview: project folder" "setup ran in it"

preview show page feat/new
want "preview: a branch replaces main at the same address" 0 "SHOWING  https://server.example.ts.net:$PORT"
[ "$(page "")" = second ] && ok "preview: the page is the branch's" || bad "preview: branch's page" "$(page "")"
[ "$(page names)" = Ada ] && ok "preview: the data stays, and is made once" || bad "preview: data kept" "$(page names)"
[ "$(find "$HOME/previews/page" -maxdepth 1 -name 'code-*' | wc -l)" = 1 ] && ok "preview: the old copy is cleaned up" || bad "preview: copies" "$(ls "$HOME/previews/page")"
preview status
want "preview: status names the branch and address" 0 "page  feat/new at $(git -C "$P" rev-parse --short=12 feat/new)"

preview show page broken
want "preview: another thread's branch is not replaced unasked" 1 "feat/new is up since"
preview show page broken --replace
want "preview: a version that does not start puts the last one back" 1 "feat/new is back up"
[ "$(page "")" = second ] && ok "preview: the last version still shows" || bad "preview: last version" "$(page "")"
grep -q "no page today" "$HOME/previews/page/build.log" && ok "preview: the log says why it did not start" || bad "preview: log" "$(cat "$HOME/previews/page/build.log")"

g -C "$P" switch -q feat/new && echo "third" > "$P/page" && g -C "$P" commit -qam "the third page"
g -C "$P" push -q origin feat/new && g -C "$P" switch -q main && g -C "$P" branch -qf feat/new feat/new~1
preview show page feat/new
[ "$code" = 0 ] && [ "$(page "")" = third ] && ok "preview: a newer version on GitHub wins over an older one here" || bad "preview: newer on GitHub" "$code: $out"

conf 'echo no such package; false'
preview show page main --replace
want "preview: a failed setup leaves what is showing" 1 "setup failed on main: no such package"
[ "$(page "")" = third ] && ok "preview: still the last version after a failed setup" || bad "preview: after failed setup" "$(page "")"
conf

for config in '{"AllowFunnel":{"server.example.ts.net:PORT":true}}' \
  '{"AllowFunnel":{"server.example.ts.net:8443":true},"Web":{"server.example.ts.net:8443":{"Handlers":{"/":{"Proxy":"http://localhost:PORT"}}}}}' \
  '{"Foreground":{"a":{"AllowFunnel":{"server.example.ts.net:443":true}}}}'; do
  printf '%s\n' "${config//PORT/$PORT}" > "$FAKE/serve"
  preview show page feat/new
  want "preview: refused while the internet can reach this machine: ${config:0:40}" 2 "Tailscale Funnel is on"
done
preview status
want "preview: status warns about it too" 0 "WARNING  Tailscale Funnel"
echo no-answer > "$FAKE/mode"
preview show page feat/new
want "preview: refused when Tailscale cannot say" 2 "did not say whether"
echo '{}' > "$FAKE/serve"
echo funnel-comes-on > "$FAKE/mode"
preview show page feat/new
want "preview: taken down when Funnel comes on meanwhile" 1 "the preview was taken down"
[ -z "$(page "")" ] && ok "preview: nothing answers after that" || bad "preview: after Funnel" "still up"
echo normal > "$FAKE/mode"
echo '{}' > "$FAKE/serve"
preview show page feat/new
want "preview: comes back once Funnel is off" 0 "SHOWING"
printf '{"Web":{"server.example.ts.net:%s":{"Handlers":{"/":{"Proxy":"http://127.0.0.1:3773"}}}}}\n' "$PORT" > "$FAKE/serve"
preview show page feat/new
want "preview: an address that shows something else is not taken over" 2 "already shows http://127.0.0.1:3773"
grep -q 3773 "$FAKE/serve" && ok "preview: the other address is left alone" || bad "preview: other address" "$(cat "$FAKE/serve")"
echo '{}' > "$FAKE/serve"
echo no-https > "$FAKE/mode"
preview show page feat/new
want "preview: with HTTPS off it says where to turn it on" 3 "HTTPS certificates may be off"
echo signed-out > "$FAKE/mode"
preview show page feat/new
want "preview: with Tailscale signed out it runs here only" 3 "HERE ONLY  http://localhost:$PORT"
echo normal > "$FAKE/mode"
preview show page feat/new
want "preview: the same branch again shares it" 0 "SHOWING"

preview stop page
want "preview: stop takes it down" 0 "STOPPED  page"
[ -z "$(page "")" ] && [ "$(cat "$FAKE/serve")" = '{}' ] && ok "preview: nothing answers and the address is gone" || bad "preview: stopped" "$(cat "$FAKE/serve")"
[ "$(cat "$HOME/previews/page/data/names")" = Ada ] && ok "preview: stop keeps the data" || bad "preview: data after stop" "gone"
[ "$(git -C "$P" worktree list | wc -l)" = 1 ] && ok "preview: no copy is left behind" || bad "preview: worktrees" "$(git -C "$P" worktree list)"

(cd "$W" && exec python3 -m http.server --bind 127.0.0.1 "$PORT" > /dev/null 2>&1) &
other=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/" && break; sleep 0.1; done
preview show page main
want "preview: a port something else uses is refused" 2 "something else on this machine uses port $PORT"
kill "$other"

wrong() { # port memory text
  printf 'folder=~/my app\nport=%s\nrun=true\nmemory=%s\n' "$1" "$2" > "$KIT/previews/wrong"
  preview show wrong main
  want "preview: port $1 with memory $2 is refused" 2 "$3"
}
wrong 80 1G "port=80 in previews/wrong has to be"
wrong 99999 1G "port=99999 in previews/wrong has to be"
wrong x 1G "port=x in previews/wrong is not a port"
wrong 8801 lots "memory=lots in previews/wrong is not a size"
preview show ../page main
want "preview: a name with a path in it is refused" 2 "usage"
finish
