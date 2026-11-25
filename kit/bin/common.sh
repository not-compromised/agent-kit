MARKER='<!-- agent-kit: generated from'

kit_root() {
  cd "$(dirname "${BASH_SOURCE[1]}")/.." && { pwd -W 2>/dev/null || pwd; }
}

core_is_set_up() {
  [ -r "$KIT/core.md" ] || return 1
  grep -q '^Setup: not done' "$KIT/core.md" && return 1
  grep -q '^Setup: done' "$KIT/core.md"
}

render_core() {
  [ -r "$KIT/core.md" ] || return 1
  printf '%s %s/core.md by bin/install. Edit that file, then run bin/install again. -->\n\n' "$MARKER" "$KIT" || return 1
  KIT_PATH="$KIT" awk '{
    rest = $0; out = ""
    while ((i = index(rest, "{KIT}")) > 0) {
      out = out substr(rest, 1, i - 1) ENVIRON["KIT_PATH"]
      rest = substr(rest, i + 5)
    }
    print out rest
  }' "$KIT/core.md"
}

written_by_kit() {
  local first
  IFS= read -r first < "$1" || [ -n "$first" ] || return 1
  case "$first" in "$MARKER "*) return 0 ;; esac
  return 1
}

words_in() {
  local count
  count="$(wc -w < "$1")" || return 1
  count="$(printf '%s' "$count" | tr -d ' ')"
  case "$count" in '' | *[!0-9]*) return 1 ;; esac
  printf '%s' "$count"
}
