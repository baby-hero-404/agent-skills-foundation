#!/usr/bin/env bash
# Read a git repository without running programs from its configuration, and without reading files that may hold secrets.
# The source copy is in skills/project-analysis/scripts/; every other copy is identical.
# Usage and exit codes: references/git-reading.md. Run from the repository root. Reads only; never writes, never uses the network.
# Needs bash, coreutils, awk, grep and git.

set -o pipefail

usage() {
  cat <<'EOF'
git-read.sh <command> [arguments]
  config                                 names of settings that came with the repository, the risky ones, and hooks
  secret-files <commit>                  files at <commit> whose names say they may hold secrets
  grep <commit> [-E|-F|-w|-i|-l|-c] [-e] <pattern> [<path>…]   search at <commit>, files that may hold secrets excluded
  tree <commit> [<folder>]               summary of the files at <commit>
  status                                 uncommitted changes, only when no filter is configured
Exit: 0 ok, 1 nothing found or refused, 64 usage.
EOF
}
die_usage() { usage >&2; exit 64; }

SECRET_NAMES='(^|/)(\.env(\.[^/]*)?|id_rsa[^/]*|[^/]*\.(pem|key)|[^/]*(credential|secret)[^/]*)$'
X=(':(exclude,glob,icase)**/.env' ':(exclude,glob,icase)**/.env.*' ':(exclude,glob,icase)**/*.pem' ':(exclude,glob,icase)**/*.key' ':(exclude,glob,icase)**/id_rsa*' ':(exclude,glob,icase)**/*credential*' ':(exclude,glob,icase)**/*secret*')
RISKY='^(core\.(fsmonitor|hookspath|pager|editor|sshcommand|askpass|worktree)|filter\..*|diff\.external|diff\..*\.(textconv|command)|merge\..*\.driver|pager\..*|credential\.(.*\.)?helper|gpg\.(.*\.)?program|log\.showsignature|include\..*|includeif\..*|alias\..*)$'

commit_ok() {
  git rev-parse --verify --quiet "$1^{commit}" >/dev/null || { echo "not a commit: $1"; return 1; }
}

# scope, origin and name of each setting of scope local or worktree; never a value
local_names() {
  git config --list --show-scope --show-origin --name-only 2>/dev/null |
    awk -F'\t' '$1 == "local" || $1 == "worktree"' ||
    { echo "cannot read Git configuration" >&2; return 1; }
}

cmd_config() {
  local names risky hooks h
  names="$(local_names)" || return 1
  echo "settings from the repository: $(printf '%s' "$names" | grep -c .)"
  risky="$(printf '%s\n' "$names" | awk -F'\t' -v re="$RISKY" 'NF == 3 && tolower($3) ~ re {print "risky: " $3 " (" $2 ")"}')"
  [ -n "$risky" ] && printf '%s\n' "$risky" || echo "risky: none"
  printf '%s\n' "$names" | awk -F'\t' 'NF == 3 && tolower($3) ~ /^filter\./ {f = 1} END {exit !f}' &&
    echo "filter: set; uncommitted changes cannot be checked (status refuses)"
  hooks="$(git rev-parse --git-path hooks 2>/dev/null)" || { echo "cannot locate Git hooks" >&2; return 1; }
  if [ -d "$hooks" ]; then
    for h in "$hooks"/*; do [ -e "$h" ] || continue; case "$h" in *.sample) ;; *) echo "hook: $(basename "$h")";; esac; done
  fi
  echo "values were not printed; do not remove or change any setting"
}

cmd_secret_files() {
  commit_ok "$1" || return 1
  local l
  l="$(git -c core.quotePath=false ls-tree -r --name-only "$1" | grep -i -E "$SECRET_NAMES" | grep -v -i -E '(^|/)\.env\.(example|sample|template)$')"
  if [ -n "$l" ]; then printf '%s\n' "$l"; else echo "none"; fi
}

cmd_grep() {
  local sha="$1" opts=() pat="" rc
  shift
  commit_ok "$sha" || return 1
  while [ $# -gt 0 ]; do
    case "$1" in
      -E|-F|-w|-i|-l|-c) opts+=("$1"); shift ;;
      -e) [ $# -ge 2 ] || die_usage; pat="$2"; shift 2; break ;;
      -*) echo "option not allowed: $1"; return 64 ;;
      *) pat="$1"; shift; break ;;
    esac
  done
  [ -n "$pat" ] || die_usage
  [ $# -gt 0 ] || set -- .
  git -c core.quotePath=false grep -n -I --no-textconv "${opts[@]}" -e "$pat" "$sha" -- "$@" "${X[@]}"; rc=$?
  [ "$rc" = 1 ] && echo "no match"
  return "$rc"
}

cmd_tree() {
  local sha="$1" folder="${2:-}" t
  commit_ok "$sha" || return 1
  t="$(mktemp)"; trap 'rm -f "$t"' RETURN
  git -c core.quotePath=false ls-tree -r -l --full-tree "$sha" > "$t" || return 1
  echo "entries: $(wc -l < "$t")"
  echo "--- files per top-level entry"
  cut -f2 "$t" | awk -F/ '{print (NF > 1 ? $1 "/" : $1)}' | sort | uniq -c | sort -rn | head -40
  if [ -n "$folder" ]; then
    echo "--- inside $folder/"
    cut -f2 "$t" | awk -F/ -v d="${folder%/}" 'index($0, d "/") == 1 {r = substr($0, length(d) + 2); n = split(r, p, "/"); print (n > 1 ? p[1] "/" : p[1])}' | sort | uniq -c | sort -rn | head -40
  fi
  echo "--- file extensions"
  cut -f2 "$t" | awk -F/ '{print $NF}' | grep -o '\.[^.]*$' | sort | uniq -c | sort -rn | head -15
  echo "--- files over 1 MB"
  awk -F'\t' '{split($1, a, " "); if (a[2] == "blob" && a[4] > 1048576) print a[4] " " $2}' "$t"
  echo "--- symlinks (mode 120000: record the target, do not follow)"
  awk -F'\t' '{split($1, a, " "); if (a[1] == "120000") print $2}' "$t"
  echo "--- submodules (mode 160000: cannot be read from this repository)"
  awk -F'\t' '{split($1, a, " "); if (a[1] == "160000") print $2}' "$t"
}

cmd_status() {
  local names filter
  names="$(local_names)" || return 1
  filter="$(awk -F'\t' 'NF == 3 && tolower($3) ~ /^filter\./ {print $3; exit}' <<< "$names")" || return 1
  if [ -n "$filter" ]; then
    echo "Uncommitted changes were not checked: checking them would run a filter ($filter)."
    return 1
  fi
  git -c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.quotePath=false status --porcelain
}

c="${1:-}"; [ $# -gt 0 ] && shift
case "$c" in
  config) [ $# = 0 ] || die_usage; cmd_config ;;
  secret-files) [ $# = 1 ] || die_usage; cmd_secret_files "$1" ;;
  grep) [ $# -ge 2 ] || die_usage; cmd_grep "$@" ;;
  tree) [ $# -ge 1 ] && [ $# -le 2 ] || die_usage; cmd_tree "$@" ;;
  status) [ $# = 0 ] || die_usage; cmd_status ;;
  -h|--help|help) usage ;;
  *) die_usage ;;
esac
