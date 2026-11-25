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

words_in() {
  local count
  count="$(wc -w < "$1")" || return 1
  count="$(printf '%s' "$count" | tr -d ' ')"
  case "$count" in '' | *[!0-9]*) return 1 ;; esac
  printf '%s' "$count"
}

sum_of() {
  local out crc="" size=""
  out="$(cksum < "$1")" || return 1
  read -r crc size _ <<< "$out"
  case "$crc" in '' | *[!0-9]*) return 1 ;; esac
  case "$size" in '' | *[!0-9]*) return 1 ;; esac
  printf '%s %s' "$crc" "$size"
}

record_line_ok() {
  case "$1" in '' | *[!0-9]*) return 1 ;; esac
  case "$2" in '' | *[!0-9]*) return 1 ;; esac
  [ -n "$3" ]
}

recorded_sum() {
  local crc="" size="" path="" found=1
  [ -f "$KIT/.installed" ] && [ -r "$KIT/.installed" ] || return 1
  while read -r crc size path || [ -n "$crc" ]; do
    path="${path%$'\r'}"
    if [ "$path" = "$1" ] && record_line_ok "$crc" "$size" "$path"; then
      printf '%s %s' "$crc" "$size"
      found=0
    fi
  done < "$KIT/.installed"
  return "$found"
}
