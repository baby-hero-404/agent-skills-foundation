#!/usr/bin/env bash
# Work with the project context file (C1-C4) without editing it in place.
# The source copy is in skills/project-bootstrap/scripts/; every other copy is identical.
# Usage and exit codes: references/context-file.md. Run from the repository root.
# Writes only through `replace` and `splice`, never uses the network. Needs bash, coreutils (truncate), awk, sed, grep, diff and git.

set -o pipefail

KEYS="anchor stack commands structure rules boundaries"

usage() {
  cat <<'EOF'
context.sh <command> [arguments]
  find                                   the context file: through the pointer block of AGENTS.md, or docs/project-context.md
  safe <path>                            exit 0 only when <path> (from the root) may be read and written
  markers <file>                         exit 0 only when the 12 marker lines are exact and in order
  anchor <file> <commit>                 the anchor commit, whether it exists and is an ancestor, commits since
  section <key> <file> | outside <file> | inside <file>
  sizes <file>                           lines per section against the limits (C2)
  splice <draft> <key> <content file>    replace one section of the draft
  check-draft <before|template> <draft>  diff per section, and the text outside the markers (must not change)
  replace <file> <new version> <copy the draft was built from | new>
  changed <before> <file>                after replace exit 2: did only text people wrote change?
  verify <file> <before|template> <commit>   the checks after writing
  repeats <commit> [--worktree <file>] [<file at commit> …]   lines of five words or more found more than once
Exit: 0 ok, 1 refused or a check failed, 2 the file changed since the draft (replace), 64 usage.
EOF
}
die_usage() { usage >&2; exit 64; }

root() { cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" && pwd -P; }

safe_path() {
  local r d real
  r="$(root)" || return 1
  case "$1" in
    ''|/*|~*|..|../*|*/..|*/../*|.git|.git/*|*/.git|*/.git/*) return 1 ;;
    *.md) ;;
    *) return 1 ;;
  esac
  [ -L "$r/$1" ] && return 1
  d="$(dirname "$1")"
  while [ ! -d "$r/$d" ]; do
    [ -L "$r/$d" ] && return 1
    d="$(dirname "$d")"
  done
  real="$(cd "$r/$d" && pwd -P)" || return 1
  case "$real/" in
    "$r/.git/"*) return 1 ;;
    "$r/"*) return 0 ;;
    *) return 1 ;;
  esac
}

cmd_safe() {
  if safe_path "$1"; then echo "safe: $1"; return 0; fi
  echo "unsafe: $1"; ls -ld "$1" 2>/dev/null; return 1
}

MARKER_RE='<!--[[:space:]]*context:[a-z]+[[:space:]]+(begin|end)'
expected_markers() { local k; for k in $KEYS; do printf '<!-- context:%s begin -->\n<!-- context:%s end -->\n' "$k" "$k"; done; }

markers_ok() { [ "$(grep -E "$MARKER_RE" "$1")" = "$(expected_markers)" ]; }

cmd_markers() {
  if markers_ok "$1"; then echo "markers: ok"; return 0; fi
  echo "markers: broken (each marker line below, \$ marks its end, ^M a carriage return); write nothing"
  grep -n -E "$MARKER_RE" "$1" | cat -A
  return 1
}

section() { awk -v k="$1" '$0 == "<!-- context:" k " begin -->" {f=1; next} $0 == "<!-- context:" k " end -->" {f=0} f' "$2"; }
outside() { awk '/^<!-- context:[a-z]+ begin -->$/ {print; f=1; next} /^<!-- context:[a-z]+ end -->$/ {f=0} !f' "$1"; }
inside() { awk '/^<!-- context:[a-z]+ begin -->$/ {f=1} f; /^<!-- context:[a-z]+ end -->$/ {f=0}' "$1"; }

anchor_of() { section anchor "$1" | grep -oE '\b[0-9a-f]{40}\b' | head -1; }

cmd_anchor() {
  local a
  markers_ok "$1" || { echo "markers broken: run markers first"; return 1; }
  a="$(anchor_of "$1")"
  [ -n "$a" ] || { echo "anchor lost: no 40-character commit in the anchor block"; return 1; }
  echo "anchor: $a"
  git rev-parse --verify --quiet "$a^{commit}" >/dev/null || { echo "anchor lost: the commit is not in this repository"; return 1; }
  git merge-base --is-ancestor "$a" "$2" || { echo "anchor lost: not an ancestor of $2 (after a rebase or a squash)"; return 1; }
  echo "commits since the anchor: $(git rev-list --count --no-show-signature "$a..$2")"
}

limit_of() { case "$1" in anchor) echo 2;; stack) echo 15;; commands) echo 25;; structure) echo 40;; rules) echo 120;; boundaries) echo 20;; esac; }

cmd_sizes() {
  local k n l out=0
  markers_ok "$1" || { echo "markers broken: run markers first"; return 1; }
  for k in $KEYS; do
    n="$(section "$k" "$1" | wc -l)"; l="$(limit_of "$k")"
    if [ "$n" -gt "$l" ]; then echo "$k: $n lines, over the limit of $l"; out=1; else echo "$k: $n / $l"; fi
  done
  n="$(wc -l < "$1")"
  [ "$n" -ge 250 ] && echo "file: $n lines; should stay under 250" || echo "file: $n lines"
  return "$out"
}

# Exit 0 when file $1 is empty or ends in a newline. awk writes a newline after every line, so the text it rebuilds
# would gain one where the file had none (C3: text outside the markers keeps its bytes).
ends_in_newline() { [ ! -s "$1" ] || [ -z "$(tail -c 1 "$1")" ]; }

cmd_splice() {
  local draft="$1" key="$2" src="$3"
  case " $KEYS " in *" $key "*) ;; *) echo "unknown key: $key"; return 64;; esac
  [ -f "$src" ] || { echo "no content file: $src"; return 64; }
  markers_ok "$draft" || { echo "markers broken in the draft: nothing spliced"; return 1; }
  awk -v k="$key" -v src="$src" '
    $0 == "<!-- context:" k " begin -->" {print; while ((getline line < src) > 0) print line; skip=1; next}
    $0 == "<!-- context:" k " end -->" {skip=0}
    !skip' "$draft" > "$draft.tmp" || return 1
  if ! ends_in_newline "$draft" && ends_in_newline "$draft.tmp"; then truncate -s -1 "$draft.tmp" || return 1; fi
  mv "$draft.tmp" "$draft" && echo "spliced: $key"
}

cmd_check_draft() {
  local before="$1" draft="$2" k d o
  markers_ok "$draft" || { cmd_markers "$draft"; return 1; }
  for k in $KEYS; do
    d="$(diff -u --label "before:$k" --label "draft:$k" <(section "$k" "$before") <(section "$k" "$draft"))"
    if [ -z "$d" ]; then echo "$k: unchanged"; else printf '%s\n' "$d"; fi
  done
  o="$(diff <(outside "$before") <(outside "$draft"))"
  if ends_in_newline "$before" && ! ends_in_newline "$draft"; then o="${o:+$o$'\n'}the draft lost the newline at the end of the file"
  elif ! ends_in_newline "$before" && ends_in_newline "$draft"; then o="${o:+$o$'\n'}the draft added a newline at the end of the file"; fi
  if [ -z "$o" ]; then echo "text outside the markers: unchanged"; return 0; fi
  echo "text outside the markers: CHANGED; do not show the draft as ready and do not write it:"
  printf '%s\n' "$o"
  return 1
}

cmd_replace() {
  local f="$1" new="$2" seen="$3" tmp rc lock
  safe_path "$f" || { cmd_safe "$f"; return 1; }
  [ "$seen" = new ] || [ -f "$seen" ] || { echo "no copy the draft was built from: $seen"; return 64; }
  mkdir -p "$(dirname "$f")" || return 1
  # The check and the write hold one lock (mkdir is atomic), so two writes from the same draft cannot both pass the check.
  # An editor outside this script does not take the lock.
  lock="$(dirname "$f")/.project-context.lock"
  mkdir "$lock" 2>/dev/null || { echo "not written: another write holds $lock; remove it only if no write is running"; return 2; }
  if [ "$seen" = new ]; then
    if [ -e "$f" ] || [ -L "$f" ]; then rmdir "$lock"; echo "not written: $f appeared since the draft was built"; return 2; fi
  elif ! cmp -s "$seen" "$f"; then
    rmdir "$lock"; echo "not written: $f changed since the draft was built"; return 2
  fi
  tmp="$(mktemp "$(dirname "$f")/.project-context.XXXXXX")" || { rmdir "$lock"; return 1; }
  if [ "$seen" = new ]; then
    cat "$new" > "$tmp" && chmod 644 "$tmp" && ln "$tmp" "$f"
  else
    cp -p "$f" "$tmp" && cat "$new" > "$tmp" && mv -f "$tmp" "$f"
  fi
  rc=$?; rm -f "$tmp"; rmdir "$lock"
  [ "$rc" = 0 ] && echo "written: $f" || echo "not written: $f (exit $rc)"
  return "$rc"
}

cmd_changed() {
  if ! markers_ok "$2"; then echo "the markers are broken now: write nothing, report it, start again"; return 1; fi
  if cmp -s <(inside "$1") <(inside "$2"); then echo "only text people wrote changed: copy the file to the before copy, rebuild the draft, show the diffs, ask again"; return 0; fi
  echo "the anchor or a generated section changed: write nothing, report it, start again from Step 1"
  return 1
}

cmd_verify() {
  local f="$1" before="$2" sha="$3" out=0 left
  cmd_markers "$f" || return 1
  if [ "$(anchor_of "$f")" = "$(git rev-parse --verify --quiet "$sha^{commit}")" ]; then echo "anchor: holds $sha"; else echo "anchor: does not hold $sha"; out=1; fi
  cmd_sizes "$f" || out=1
  if diff <(outside "$before") <(outside "$f") >/dev/null; then echo "text outside the markers: unchanged"; else echo "text outside the markers: changed"; diff <(outside "$before") <(outside "$f"); out=1; fi
  left="$(find "$(dirname "$f")" -maxdepth 1 -name '.project-context.*' -printf '%f\n' | sort)"
  if [ -n "$left" ]; then echo "temporary files left: $left"; out=1; else echo "temporary files: none"; fi
  return "$out"
}

# Normalized lines (lower case, no backticks or asterisks, no list marker, spaces collapsed) of five words or more
# that occur more than once, each with every file:line where it occurs.
cmd_repeats() {
  local sha="$1" f wt="" out
  shift
  git rev-parse --verify --quiet "$sha^{commit}" >/dev/null || { echo "not a commit: $sha"; return 1; }
  if [ "${1:-}" = --worktree ]; then wt="$2"; shift 2; safe_path "$wt" || { cmd_safe "$wt"; return 1; }; fi
  out="$( { [ -n "$wt" ] && norm "$wt" < "$wt"
            for f in "$@"; do git cat-file -p "$sha:$f" | norm "$f" || echo "cannot read $f at $sha" >&2; done; } |
          sort | awk -F'\t' '{ n[$1]++; at[$1] = at[$1] " " $2 } END { for (k in n) if (n[k] > 1) print k " |" at[k] }' | sort)"
  if [ -n "$out" ]; then printf '%s\n' "$out"; else echo "no exact repeats"; fi
}
norm() { awk -v f="$1" '{ l = tolower($0); gsub(/[`*]/, "", l); sub(/^[[:space:]]*([-*+]|[0-9]+\.)[[:space:]]+/, "", l); gsub(/[[:space:]]+/, " ", l); sub(/^ /, "", l); sub(/ $/, "", l); if (split(l, w, " ") >= 5) print l "\t" f ":" NR }'; }

cmd_find() {
  local b='<!-- project-context begin -->' e='<!-- project-context end -->' nb ne lb le link hit dir
  [ -d .git ] || [ -f .git ] || { echo "run from the repository root"; return 64; }
  if [ -e AGENTS.md ] || [ -L AGENTS.md ]; then
    safe_path AGENTS.md || { echo "unsafe: AGENTS.md; not read"; ls -ld AGENTS.md; return 1; }
    nb="$(grep -c -x -F -- "$b" AGENTS.md)"; ne="$(grep -c -x -F -- "$e" AGENTS.md)"
    if [ "$nb" -ne 0 ] || [ "$ne" -ne 0 ]; then
      lb="$(grep -n -x -F -- "$b" AGENTS.md | head -1 | cut -d: -f1)"; le="$(grep -n -x -F -- "$e" AGENTS.md | head -1 | cut -d: -f1)"
      if [ "$nb" -ne 1 ] || [ "$ne" -ne 1 ] || [ "$lb" -ge "$le" ]; then
        echo "broken pointer block in AGENTS.md: $nb begin line(s), $ne end line(s); no link used"; return 1
      fi
      link="$(sed -n "$((lb+1)),$((le-1))p" AGENTS.md | grep -o '](\([^)]*\))' | head -1 | sed 's/^](//; s/)$//')"
      [ -n "$link" ] || { echo "pointer block in AGENTS.md (lines $lb-$le) has no link"; return 1; }
      safe_path "$link" || { echo "unsafe: $link (pointer block, AGENTS.md lines $lb-$le)"; ls -ld "$link" 2>/dev/null; return 1; }
      [ -f "$link" ] || { echo "no project context: the pointer block names $link, which does not exist"; return 1; }
      echo "file: $link"; echo "pointer block: AGENTS.md lines $lb-$le"; return 0
    fi
  fi
  if [ -e docs/project-context.md ] || [ -L docs/project-context.md ]; then
    safe_path docs/project-context.md || { echo "unsafe: docs/project-context.md"; ls -ld docs/project-context.md; return 1; }
    echo "file: docs/project-context.md"; echo "pointer block: none"; return 0
  fi
  echo "none: no project context"
  grep -rl -F --include='*.md' --exclude-dir=.git --exclude-dir=node_modules '<!-- context:anchor begin -->' . 2>/dev/null |
    while IFS= read -r hit; do
      # A file under a folder with SKILL.md belongs to an installed skill, which shows the marker as an example.
      dir="$(dirname "$hit")"
      while [ "$dir" != . ] && [ ! -f "$dir/SKILL.md" ]; do dir="$(dirname "$dir")"; done
      [ "$dir" != . ] || printf '%s\n' "$hit"
    done |
    sed 's|^\./||; s|^|note: holds an anchor marker; ask before treating it as the context: |'
  return 1
}

c="${1:-}"; [ $# -gt 0 ] && shift
case "$c" in
  find) [ $# = 0 ] || die_usage; cmd_find ;;
  safe) [ $# = 1 ] || die_usage; cmd_safe "$1" ;;
  markers) [ $# = 1 ] || die_usage; cmd_markers "$1" ;;
  anchor) [ $# = 2 ] || die_usage; cmd_anchor "$1" "$2" ;;
  section) [ $# = 2 ] || die_usage; section "$1" "$2" ;;
  outside) [ $# = 1 ] || die_usage; outside "$1" ;;
  inside) [ $# = 1 ] || die_usage; inside "$1" ;;
  sizes) [ $# = 1 ] || die_usage; cmd_sizes "$1" ;;
  splice) [ $# = 3 ] || die_usage; cmd_splice "$@" ;;
  check-draft) [ $# = 2 ] || die_usage; cmd_check_draft "$@" ;;
  replace) [ $# = 3 ] || die_usage; cmd_replace "$@" ;;
  changed) [ $# = 2 ] || die_usage; cmd_changed "$@" ;;
  verify) [ $# = 3 ] || die_usage; cmd_verify "$@" ;;
  repeats) [ $# -ge 2 ] || die_usage; cmd_repeats "$@" ;;
  -h|--help|help) usage ;;
  *) die_usage ;;
esac
