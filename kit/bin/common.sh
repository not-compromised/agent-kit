MARKER='<!-- agent-kit: generated from'

kit_root() {
  cd "$(dirname "${BASH_SOURCE[1]}")/.." && { pwd -W 2>/dev/null || pwd; }
}

core_is_set_up() {
  [ -f "$KIT/core.md" ] || return 1
  grep -q '^Setup: not done' "$KIT/core.md" && return 1
  grep -q '^Setup: done' "$KIT/core.md"
}

render_core() {
  printf '%s %s/core.md by bin/install. Edit that file, then run bin/install again. -->\n\n' "$MARKER" "$KIT"
  KIT_PATH="$KIT" awk '{
    rest = $0; out = ""
    while ((i = index(rest, "{KIT}")) > 0) {
      out = out substr(rest, 1, i - 1) ENVIRON["KIT_PATH"]
      rest = substr(rest, i + 5)
    }
    print out rest
  }' "$KIT/core.md"
}

words_in() {
  wc -w < "$1" | tr -d ' '
}
