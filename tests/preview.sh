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
case " $* " in *" --no-block "*) [ ! -e "$FAKE/no-bus" ] || exit 1 ;; esac
now=""; unit=""
quiet=""
for a in "$@"; do case "$a" in --now) now=1 ;; --quiet) quiet=1 ;; -*) ;; *) unit="$a" ;; esac; done
pid="$FAKE/$unit.pid"
up() { [ -s "$pid" ] && kill -0 "$(cat "$pid")" 2>/dev/null; }
down() {
  up && { kill -- "-$(cat "$pid")" 2>/dev/null; for _ in $(seq 50); do up || break; sleep 0.1; done; }
  : > "$pid"
}
case "$verb" in
  daemon-reload | enable | reset-failed) ;;
  is-active) if up; then [ -n "$quiet" ] || echo active; else [ -n "$quiet" ] || echo inactive; exit 3; fi ;;
  stop) down ;;
  disable) [ -z "$now" ] || down ;;
  restart)
    down
    start="$(sed -n 's/^ExecStart=\/bin\/bash "\(.*\)"$/\1/p' "$HOME/.config/systemd/user/$unit")"
    setsid /bin/bash "$start" > "$FAKE/$unit.log" 2>&1 < /dev/null &
    echo $! > "$pid" ;;
esac
FAKE_SYSTEMCTL
cat > "$W/bin/systemd-run" <<'FAKE_RUN'
#!/usr/bin/env bash
for a in "$@"; do case "$a" in --unit=*) unit="${a#--unit=}.service" ;; esac; done
setsid /bin/bash "${@: -1}" > "$FAKE/$unit.log" 2>&1 < /dev/null &
echo $! > "$FAKE/$unit.pid"
FAKE_RUN
cat > "$W/bin/curl" <<'FAKE_CURL'
#!/usr/bin/env bash
case "${@: -1}" in
  https://*) [ "$(cat "$FAKE/mode")" = no-certificate ] && { printf 000; exit 35; }; printf 200 ;;
  *) exec REAL_CURL "$@" ;;
esac
FAKE_CURL
sed -i "s|REAL_CURL|$(command -v curl)|" "$W/bin/curl"
cat > "$W/bin/ss" <<'FAKE_SS'
#!/usr/bin/env bash
if [ -e "$FAKE/reloading" ]; then
  n="$(cat "$FAKE/reloading")"; echo $((n + 1)) > "$FAKE/reloading"
  [ $((n % 2)) = 0 ] || exit 0
fi
exec REAL_SS "$@"
FAKE_SS
sed -i "s|REAL_SS|$(command -v ss)|" "$W/bin/ss"
cat > "$W/bin/journalctl" <<'FAKE_JOURNAL'
#!/usr/bin/env bash
while [ "$#" -gt 0 ]; do [ "$1" = -u ] && cat "$FAKE/$2.log"; shift; done
FAKE_JOURNAL
cat > "$W/bin/tailscale" <<'FAKE_TAILSCALE'
#!/usr/bin/env bash
mode="$(cat "$FAKE/mode")"
[ "$mode" = signed-out ] && { echo '{"BackendState":"NeedsLogin"}'; exit 0; }
case "$*" in
  "status --json") [ "$mode" = dead ] && exit 1; echo '{"BackendState":"Running","Self":{"DNSName":"server.example.ts.net.","TailscaleIPs":["100.64.0.1"]},"Peer":{"x":{"DNSName":"other.example.ts.net."}}}' ;;
  "serve status --json") case "$mode" in
      no-answer | dead) exit 1 ;;
      funnel-after-start) n="$(cat "$FAKE/asked")"; echo $((n + 1)) > "$FAKE/asked"
        [ "$n" -lt 2 ] || { echo '{"AllowFunnel":{"server.example.ts.net:8443":true}}'; exit 0; } ;;
    esac
    cat "$FAKE/serve" ;;
  "serve --bg --yes --https="*)
    [ "$mode" = no-https ] && exit 1
    funnel='{}'; [ "$mode" = funnel-comes-on ] && funnel='{"server.example.ts.net:8443":true}'
    printf '{"AllowFunnel":%s,"Web":{"server.example.ts.net:%s":{"Handlers":{"/":{"Proxy":"%s"}}}}}\n' "$funnel" "${4#--https=}" "$5" > "$FAKE/serve" ;;
  "serve --yes --https="*" off") echo '{}' > "$FAKE/serve" ;;
  *) exit 1 ;;
esac
FAKE_TAILSCALE
printf '#!/usr/bin/env bash\nexit 1\n' > "$W/bin/sudo"
chmod +x "$W/bin/systemctl" "$W/bin/systemd-run" "$W/bin/curl" "$W/bin/ss" "$W/bin/journalctl" "$W/bin/tailscale" "$W/bin/sudo"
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
g -C "$P" switch -qc fussy main && sed -i "s/^http.server/if os.environ['PORT'] == '$PORT': open(os.path.join(os.environ['PREVIEW_DATA'], 'names'), 'w').write('spoiled'); raise SystemExit('not on this port')\n&/" "$P/serve.py" && g -C "$P" commit -qam "fussy"
g -C "$P" switch -qc slow main && sed -i "s/^http.server/if os.environ['PORT'] == '$PORT': open(os.path.join(os.environ['PREVIEW_DATA'], 'names'), 'w').write('spoiled'); import time; time.sleep(60)\n&/" "$P/serve.py" && g -C "$P" commit -qam "slow"
g -C "$P" switch -qc open main && echo "open" > "$P/page" && sed -i 's/os.environ\["HOST"\]/"0.0.0.0"/' "$P/serve.py" && g -C "$P" commit -qam "open to the network"
g -C "$P" switch -qc late main && echo "late" > "$P/page" && sed -i 's/^http.server.*/import threading\nport = int(os.environ["PORT"])\nfirst = http.server.ThreadingHTTPServer(("127.0.0.1", port), Page)\nthreading.Timer(6, first.shutdown).start()\nfirst.serve_forever(); first.server_close()\nhttp.server.ThreadingHTTPServer(("0.0.0.0", port), Page).serve_forever()/' "$P/serve.py" && g -C "$P" commit -qam "open to the network later on"
g -C "$P" switch -qc greedy main && echo "greedy" > "$P/page" && sed -i '1a open(os.path.join(os.environ["PREVIEW_DATA"], "names"), "w").write("spoiled"); raise SystemExit("and then it stops")' "$P/serve.py" && g -C "$P" commit -qam "greedy"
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
want "preview: a version that does not open never replaces the last one" 1 "broken does not open. feat/new is still what is up"
[ "$(page "")" = second ] && ok "preview: the last version still shows" || bad "preview: last version" "$(page "")"
preview show page open --replace
want "preview: a page that listens on every network is refused" 1 "open listens on more than 127.0.0.1"
[ "$(page "")" = second ] && ok "preview: and the last version still shows" || bad "preview: after a page open to the network" "$(page "")"
preview show page greedy --replace
[ "$code" = 1 ] && [ "$(page names)" = Ada ] && ok "preview: a version tried out works on a copy of the data" || bad "preview: data in a try-out" "$code: $out $(page names)"
preview show page fussy --replace
want "preview: one that opens when tried but not at its address is swapped back" 1 "feat/new is back up"
[ "$(page "")" = second ] && [ "$(page names)" = Ada ] && ok "preview: the last version is back, with its data" || bad "preview: swapped back" "$(page "")"
preview status
want "preview: status names the version that is back" 0 "page  feat/new at"
KIT_PREVIEW_WAIT=60 setsid bash "$KIT/bin/preview" show page slow --replace > /dev/null 2>&1 &
cut=$!
for _ in $(seq 100); do [ "$(cat "$HOME/previews/page/data/names")" = spoiled ] && break; sleep 0.1; done
kill -KILL -- "-$cut" 2>/dev/null; wait "$cut" 2>/dev/null
preview status
want "preview: status says a switch was cut off" 0 "was cut off"
mkdir "$W/full"
printf '#!/usr/bin/env bash\ncase "$*" in *data.last*) echo "No space left on device" >&2; exit 1 ;; *) exec %s "$@" ;; esac\n' "$(command -v cp)" > "$W/full/cp"
chmod +x "$W/full/cp"
for command in "show page broken --replace" "stop page"; do
  out="$(PATH="$W/full:$PATH" bash "$KIT/bin/preview" $command 2>&1)"; code=$?
  want "preview: ${command%% *} says so when the disk is too full to go back" 1 "could not be put back"
  [ "$(cat "$HOME/previews/page/data.last/names")" = Ada ] && ok "preview: ${command%% *} keeps the good data then" || bad "preview: ${command%% *} on a full disk" "the backup is gone"
done
mkdir "$W/killer"
printf '#!/usr/bin/env bash\ncase "${@: -1}" in */data) touch "$FAKE/killed"; kill -KILL "$PPID" ;; *) exec %s "$@" ;; esac\n' "$(command -v mv)" > "$W/killer/mv"
chmod +x "$W/killer/mv"
PATH="$W/killer:$PATH" bash "$KIT/bin/preview" show page broken --replace > /dev/null 2>&1
[ -e "$FAKE/killed" ] && [ ! -d "$HOME/previews/page/data" ] && ok "preview: the way back is cut off too, with the data out of place" || bad "preview: cutting off the way back" "it was not"
preview show page broken --replace
want "preview: after a cut-off switch the last version comes back first" 1 "so feat/new was put back first"
[ "$(page "")" = second ] && [ "$(page names)" = Ada ] && ok "preview: it is up again with its data" || bad "preview: after a cut-off switch" "$(page "") $(page names)"
mkdir "$HOME/previews/page/code-cutoff.data" && : > "$HOME/previews/page/code-cutoff.start"
g -C "$P" worktree add -q --detach "$HOME/previews/page/code-cutoff" main
preview show page broken --replace
[ "$(find "$HOME/previews/page" -maxdepth 1 -name 'code-*' | wc -l)" = 1 ] && ok "preview: what a cut-off run left is cleaned up" || bad "preview: leftovers" "$(ls "$HOME/previews/page")"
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
[ -z "$(page "")" ] && ok "preview: one that was up is taken down" || bad "preview: up while public" "still up"
preview status
want "preview: status warns about it too" 0 "WARNING  Tailscale Funnel"
echo '{}' > "$FAKE/serve"
for mode in no-answer dead; do
  echo "$mode" > "$FAKE/mode"
  preview show page feat/new
  want "preview: refused when Tailscale cannot say ($mode)" 2 "did not say whether"
done
echo normal > "$FAKE/mode"
preview show page feat/new
want "preview: up again before the next case" 0 "SHOWING"
echo '{}' > "$FAKE/serve"
echo 0 > "$FAKE/asked"
echo funnel-after-start > "$FAKE/mode"
preview show page fussy --replace
want "preview: the version put back is taken down if Funnel is on by then" 1 "the preview was taken down"
[ -z "$(page "")" ] && ok "preview: nothing answers after a rollback with Funnel on" || bad "preview: rollback while public" "still up"
echo funnel-comes-on > "$FAKE/mode"
preview show page feat/new
want "preview: taken down when Funnel comes on meanwhile" 1 "the preview was taken down"
[ -z "$(page "")" ] && ok "preview: nothing answers after that" || bad "preview: after Funnel" "still up"
echo normal > "$FAKE/mode"
echo '{}' > "$FAKE/serve"
preview show page feat/new
want "preview: comes back once Funnel is off" 0 "SHOWING"
preview show page late --replace
want "preview: a page that opens to the network only later is shown at first" 0 "SHOWING"
for _ in $(seq 150); do [ -z "$(ss -ltnH "sport = :$PORT")" ] && [ -n "$(grep others "$FAKE/kit-preview-page.service.log")" ] && break; sleep 0.1; done
[ -z "$(page "")" ] && ok "preview: and is stopped once others on the network could reach it" || bad "preview: open to the network later" "still up: $(ss -ltnH "sport = :$PORT")"
preview status
want "preview: status says where to read why" 0 "page  not running (why: preview log page)"
preview log page
want "preview: the log says it was stopped for that" 0 "others on the network could reach it"
touch "$FAKE/no-bus"
preview show page late --replace
for _ in $(seq 150); do [ -z "$(ss -ltnH "sport = :$PORT")" ] && break; sleep 0.1; done
timeout 3 bash "$HOME/previews/page/start" > /dev/null 2>&1; code=$?
[ "$code" = 0 ] && ok "preview: when systemd cannot be asked it is stopped too, and a restart does not bring it back" || bad "preview: restarted after a stop" "$code"
rm -f "$FAKE/no-bus"
preview show page feat/new --replace
want "preview: the next version comes up as usual" 0 "SHOWING"
echo 0 > "$FAKE/reloading"
sleep 7
rm -f "$FAKE/reloading"
[ "$(page "")" = third ] && ok "preview: a page that stays on this machine is left running, also while it reloads" || bad "preview: left running" "$(page "")"
printf '{"Web":{"server.example.ts.net:%s":{"Handlers":{"/":{"Proxy":"http://127.0.0.1:3773"}}}}}\n' "$PORT" > "$FAKE/serve"
preview show page feat/new
want "preview: an address that shows something else is not taken over" 2 "already shows http://127.0.0.1:3773"
grep -q 3773 "$FAKE/serve" && ok "preview: the other address is left alone" || bad "preview: other address" "$(cat "$FAKE/serve")"
echo '{}' > "$FAKE/serve"
echo no-https > "$FAKE/mode"
preview show page feat/new
want "preview: with HTTPS off it says where to turn it on" 3 "HTTPS certificates may be off"
echo no-certificate > "$FAKE/mode"
preview show page feat/new
want "preview: an address that does not open yet is not called showing" 3 "does not open yet"
echo signed-out > "$FAKE/mode"
preview show page feat/new
want "preview: with Tailscale signed out it runs here only" 3 "HERE ONLY  http://localhost:$PORT"
echo normal > "$FAKE/mode"
preview show page feat/new
want "preview: the same branch again shares it" 0 "SHOWING"

sed "s/^port=.*/port=$((PORT == 65535 ? 65534 : PORT + 1))/" "$KIT/previews/page" > "$W/moved" && cp "$KIT/previews/page" "$W/kept" && cp "$W/moved" "$KIT/previews/page"
preview show page feat/new
want "preview: a changed port is refused while the old one is up" 2 "now says"
cp "$W/kept" "$KIT/previews/page"
cp "$KIT/previews/page" "$KIT/previews/twin"
preview show twin main
want "preview: two projects cannot have the same port" 2 "previews/page already has port $PORT"
mv "$KIT/previews/twin" "$W/twin"
sed "s/^port=.*/port=$((PORT > 60000 ? PORT - 7 : PORT + 7))/" "$KIT/previews/page" > "$KIT/previews/page-try"
preview show page-try main
want "preview: a project whose name ends in -try is shown" 0 "SHOWING"
echo '{}' > "$FAKE/serve"
preview show page feat/new
preview status
want "preview: trying out one project leaves the other up" 0 "page-try  main at"
echo '{}' > "$FAKE/serve"
preview stop page-try
mv "$KIT/previews/page-try" "$W/page-try"
printf '{"Web":{"server.example.ts.net:%s":{"Handlers":{"/":{"Proxy":"http://127.0.0.1:%s"}}}}}\n' "$PORT" "$PORT" > "$FAKE/serve"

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
