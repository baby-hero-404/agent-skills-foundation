#!/usr/bin/env bash
# Read what a change contains without running any program the repository names, and without reading files whose names
# say they may hold secrets. Every git command runs with fsmonitor and hooks off, no pager, no external diff, no textconv;
# the contents of a file are compared as blobs, never printed through `git diff`.
# Run from inside the repository. Reads only; never writes, never uses the network. Needs bash, coreutils, awk, grep, git.
#   changes.sh range <base> [<head>]            exact merge-base and head IDs, commits and changed files (default head: HEAD)
#   changes.sh worktree                         three scopes: staged (HEAD to index), unstaged (index to working tree), untracked
#   changes.sh diff staged <path>               HEAD to index, for one file
#   changes.sh diff unstaged <path>             index to working tree, for one file
#   changes.sh diff range <a> <b> <path>        revision <a> to <b>, for one file
#   changes.sh show staged <path>               the file as staged (the index), with line numbers
#   changes.sh show unstaged <path>             the file in the working tree, with line numbers
#   changes.sh show range <rev> <path>          the file at a revision, with line numbers
# Exit: 0 ok, 1 refused or nothing to show (the reason is printed), 64 usage.
# worktree and diff unstaged refuse when the repository's own configuration sets a filter.*: checking would run it.
# Not covered: a program set in the user's global or system git configuration, a secret inside a file with an ordinary name,
# a hard link, and a file changed while a command runs.
# The SECRET_NAMES line is copied from git-read.sh; a test keeps the two identical.
# Spec: docs/openspecs/pre-release-hardening/design.md section 4.

set -o pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SECRET_NAMES='(^|/)(\.env(\.[^/]*)?|id_rsa[^/]*|[^/]*\.(pem|key)|[^/]*(credential|secret)[^/]*)$'
export GIT_OPTIONAL_LOCKS=0 GIT_PAGER=cat GIT_EXTERNAL_DIFF= GIT_TERMINAL_PROMPT=0
G=(git --no-pager -c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.quotePath=false)
D=(--no-ext-diff --no-textconv)
MAXLINES=2000

usage() { sed -n '/^#   changes.sh/s/^#   //p' "${BASH_SOURCE[0]}" >&2; exit 64; }
refuse() { echo "refused: $*"; return 1; }

# The same test as git-read.sh secret-files, which lets .env.example, .env.sample and .env.template through.
secret_name() { printf '%s\n' "$1" | grep -i -E "$SECRET_NAMES" | grep -v -i -E '(^|/)\.env\.(example|sample|template)$' | grep -q .; }
# Control characters in a name could forge a line of this output; show them as ? (bytes of UTF-8 are kept).
clean() { printf '%s' "$1" | tr '\000-\037\177' '?'; }
has_control() { [ "$(clean "$1")" != "$1" ]; }

top="$("${G[@]}" rev-parse --show-toplevel 2>/dev/null)" || { echo "refused: not a git repository"; exit 1; }
cd "$top" || exit 1; top="$(pwd -P)"

commit_id() { case "$1" in -*|'') return 1 ;; esac; "${G[@]}" rev-parse --verify --quiet "$1^{commit}" 2>/dev/null; }
is_commit() { commit_id "$1" >/dev/null; }

# Gate for anything that compares the working tree: git-read.sh status refuses when the repository sets a filter.
filter_gate() {
  local o rc
  o="$(bash "$HERE/git-read.sh" status 2>&1)"; rc=$?
  if [ $rc -ne 0 ]; then
    case "$o" in *"were not checked"*) printf '%s\n' "$o" ;; *) echo "refused: the repository could not be read: $(clean "$(printf '%s' "$o" | head -n 1)")" ;; esac
    return 1
  fi
}

# Read `git diff --name-status -z` on stdin; print one line per file. A secret-looking name is only named.
emit_names() {
  local st p1 p2
  while IFS= read -r -d '' st; do
    case "$st" in
      R*|C*) IFS= read -r -d '' p1; IFS= read -r -d '' p2
             if secret_name "$p1" || secret_name "$p2"; then echo "secret: $(clean "$p2") (not read)"
             else printf '%s\t%s\t%s\n' "$st" "$(clean "$p1")" "$(clean "$p2")"; fi ;;
      *)     IFS= read -r -d '' p1
             if secret_name "$p1"; then echo "secret: $(clean "$p1") (not read)"; else printf '%s\t%s\n' "$st" "$(clean "$p1")"; fi ;;
    esac
  done
}

cmd_range() {
  local base="$1" head="${2:-HEAD}" base_id head_id mb n
  base_id="$(commit_id "$base")" || { echo "not a commit: $base"; return 1; }
  head_id="$(commit_id "$head")" || { echo "not a commit: $head"; return 1; }
  mb="$("${G[@]}" merge-base "$base_id" "$head_id" 2>/dev/null)" || { echo "no common ancestor of $base and $head"; return 1; }
  n="$("${G[@]}" rev-list --count "$mb..$head_id" --)" || return 1
  if [ "$n" = 0 ]; then echo "no commits on $head since $base"; return 1; fi
  echo "commits: $n"
  printf 'merge-base: %s\nhead: %s\n' "$mb" "$head_id"
  "${G[@]}" log --no-show-signature --format='%h %s' -n 50 "$mb..$head_id" -- | while IFS= read -r l; do clean "$l"; echo; done
  [ "$n" -gt 50 ] && echo "(and $((n - 50)) more)"
  echo "files changed since the merge base:"
  "${G[@]}" diff --name-status -z -M "${D[@]}" "$mb" "$head_id" -- | emit_names
}

section() { # section <title>: the lines on stdin under a title, "(none)" when there are none
  local body; body="$(cat)"
  echo "$1:"
  if [ -n "$body" ]; then printf '%s\n' "$body"; else echo "(none)"; fi
}

cmd_worktree() {
  local staged unstaged untracked f
  filter_gate || return 1
  staged="$("${G[@]}" diff --cached --name-status -z -M "${D[@]}" -- | emit_names)"
  unstaged="$("${G[@]}" diff --name-status -z -M "${D[@]}" -- | emit_names)"
  untracked="$("${G[@]}" ls-files --others --exclude-standard -z | while IFS= read -r -d '' f; do
    if secret_name "$f"; then echo "secret: $(clean "$f") (not read)"
    elif [ -L "$f" ]; then echo "link: $(clean "$f") -> $(clean "$(readlink -- "$f")") (not followed)"
    else clean "$f"; echo; fi
  done)"
  printf '%s\n' "$staged" | section staged
  printf '%s\n' "$unstaged" | section unstaged
  printf '%s\n' "$untracked" | section untracked
  [ -n "$staged$unstaged$untracked" ] || echo "nothing to review: no staged, unstaged or untracked changes"
  return 0
}

# ---- one file
path_ok() { # a path inside the repository, plain enough to type
  case "$1" in ''|/*|-*|..|../*|*/..|*/../*) refuse "bad path: $(clean "$1")"; return 1 ;; esac
  has_control "$1" && { refuse "bad path: a control character in the path"; return 1; }
  secret_name "$1" && { refuse "secret name"; return 1; }
  return 0
}

TMP=""; cleanup() { [ -n "$TMP" ] && rm -rf "$TMP"; }
trap cleanup EXIT

# side_blob <rev|INDEX> <path> <outfile>: write the blob, or an empty file when the path is not there. Prints a refusal for
# a folder, a symlink, a submodule or an unmerged entry. Sets PRESENT=1 when the blob exists.
side_blob() {
  local at="$1" path="$2" out="$3" line mode spec
  PRESENT=0; : > "$out"
  if [ "$at" = INDEX ]; then
    line="$("${G[@]}" ls-files -s -- "$path" | head -n 2)"
    [ "$(printf '%s\n' "$line" | grep -c .)" -le 1 ] || { refuse "unmerged: $path has several stages in the index"; return 1; }
    mode="$(printf '%s' "$line" | awk '{print $1}')"; spec=":$path"
  else
    line="$("${G[@]}" ls-tree "$at" -- "$path" 2>/dev/null)"
    mode="$(printf '%s' "$line" | awk '{print $1}')"; spec="$at:$path"
  fi
  [ -n "$mode" ] || return 0
  case "$mode" in
    120000) refuse "symlink: $path -> $(clean "$("${G[@]}" cat-file -p "$spec")") (target shown, not followed)"; return 1 ;;
    160000) refuse "submodule: $path"; return 1 ;;
    040000) refuse "not a file: $path is a folder"; return 1 ;;
  esac
  "${G[@]}" cat-file -p "$spec" > "$out" || { refuse "not found: $path"; return 1; }
  PRESENT=1
}

# side_worktree <path> <outfile>: the same for the working tree. A parent folder that leads out of the repository is refused.
side_worktree() {
  local path="$1" out="$2" d real
  PRESENT=0; : > "$out"
  d="$(dirname -- "$path")"
  real="$(cd -P -- "$top/$d" 2>/dev/null && pwd -P)" || { [ -e "$top/$path" ] || [ -L "$top/$path" ] || return 0; refuse "not found: $path"; return 1; }
  case "$real/" in "$top"/*) ;; *) refuse "outside: $path leads outside the repository"; return 1 ;; esac
  if [ -L "$top/$path" ]; then refuse "symlink: $path -> $(clean "$(readlink -- "$top/$path")") (target shown, not followed)"; return 1; fi
  [ -e "$real/$(basename -- "$path")" ] || return 0
  [ -f "$real/$(basename -- "$path")" ] || { refuse "not a file: $path"; return 1; }
  cat -- "$real/$(basename -- "$path")" > "$out" || { refuse "not found: $path"; return 1; }
  PRESENT=1
}

text_ok() { # text_ok <file> <path>: refuse binary content and git-lfs pointers
  [ "$(tr -d '\000' < "$1" | wc -c)" = "$(wc -c < "$1")" ] || { refuse "binary: $2"; return 1; }
  head -n 1 "$1" | grep -q '^version https://git-lfs' && { refuse "lfs pointer: $2 is not the real content"; return 1; }
  return 0
}

show_diff() { # show_diff <fileA> <fileB> <presentA> <presentB> <path>: a side that is not there is shown as /dev/null
  local lines
  [ "$3" = 1 ] || [ "$4" = 1 ] || { refuse "not found: $5"; return 1; }
  text_ok "$1" "$5" || return 1; text_ok "$2" "$5" || return 1
  if cmp -s "$1" "$2" && [ "$3" = "$4" ]; then echo "no difference: $5"; return 0; fi
  diff -u --label "$([ "$3" = 1 ] && echo "a/$5" || echo /dev/null)" --label "$([ "$4" = 1 ] && echo "b/$5" || echo /dev/null)" "$1" "$2" > "$TMP/out"
  [ $? -le 1 ] || { echo "refused: diff failed"; return 1; }
  lines="$(wc -l < "$TMP/out")"
  head -n "$MAXLINES" "$TMP/out"
  [ "$lines" -le "$MAXLINES" ] || echo "(diff cut at $MAXLINES lines of $lines)"
  return 0
}

cmd_diff() {
  local kind="$1" a b path
  TMP="$(mktemp -d)" || exit 1
  case "$kind" in
    staged)   [ $# = 2 ] || usage; path="$2"; path_ok "$path" || return 1
              side_blob HEAD "$path" "$TMP/a" || return 1; local pa=$PRESENT
              "${G[@]}" rev-parse --verify --quiet 'HEAD^{commit}' >/dev/null 2>&1 || { : > "$TMP/a"; pa=0; }
              side_blob INDEX "$path" "$TMP/b" || return 1
              show_diff "$TMP/a" "$TMP/b" "$pa" "$PRESENT" "$path" ;;
    unstaged) [ $# = 2 ] || usage; path="$2"; path_ok "$path" || return 1
              filter_gate || return 1
              side_blob INDEX "$path" "$TMP/a" || return 1; local pi=$PRESENT
              side_worktree "$path" "$TMP/b" || return 1
              show_diff "$TMP/a" "$TMP/b" "$pi" "$PRESENT" "$path" ;;
    range)    [ $# = 4 ] || usage; a="$2"; b="$3"; path="$4"
              is_commit "$a" || { echo "not a commit: $a"; return 1; }
              is_commit "$b" || { echo "not a commit: $b"; return 1; }
              path_ok "$path" || return 1
              side_blob "$a" "$path" "$TMP/a" || return 1; local pr=$PRESENT
              side_blob "$b" "$path" "$TMP/b" || return 1
              show_diff "$TMP/a" "$TMP/b" "$pr" "$PRESENT" "$path" ;;
    *) usage ;;
  esac
}

# One file with the line numbers of the version under review: a staged version exists only in the index, so a number counted
# on the working-tree file, or added up from the @@ header of a diff, is wrong. Same refusals as diff.
number_file() { # number_file <file> <label> <path>
  local lines
  text_ok "$1" "$3" || return 1
  lines="$(wc -l < "$1")"; [ -n "$(tail -c 1 "$1")" ] && lines=$((lines + 1))
  echo "file: $3 ($2)"
  awk -v max="$MAXLINES" 'NR <= max { printf "%6d\t%s\n", NR, $0 }' "$1"
  [ "$lines" -le "$MAXLINES" ] || echo "(cut at $MAXLINES lines of $lines)"
}

cmd_show() {
  local kind="$1" path
  TMP="$(mktemp -d)" || exit 1
  case "$kind" in
    staged)   [ $# = 2 ] || usage; path="$2"; path_ok "$path" || return 1
              side_blob INDEX "$path" "$TMP/b" || return 1
              [ "$PRESENT" = 1 ] || { refuse "not found: $path is not in the index"; return 1; }
              number_file "$TMP/b" "staged, from the index" "$path" ;;
    unstaged) [ $# = 2 ] || usage; path="$2"; path_ok "$path" || return 1
              filter_gate || return 1
              side_worktree "$path" "$TMP/b" || return 1
              [ "$PRESENT" = 1 ] || { refuse "not found: $path is not in the working tree"; return 1; }
              number_file "$TMP/b" "working tree" "$path" ;;
    range)    [ $# = 3 ] || usage; path="$3"
              is_commit "$2" || { echo "not a commit: $2"; return 1; }
              path_ok "$path" || return 1
              side_blob "$2" "$path" "$TMP/b" || return 1
              [ "$PRESENT" = 1 ] || { refuse "not found: $path is not at $2"; return 1; }
              number_file "$TMP/b" "at $2" "$path" ;;
    *) usage ;;
  esac
}

c="${1:-}"; [ $# -gt 0 ] && shift
case "$c" in
  range) [ $# -ge 1 ] && [ $# -le 2 ] || usage; cmd_range "$@" ;;
  worktree) [ $# = 0 ] || usage; cmd_worktree ;;
  diff) [ $# -ge 1 ] || usage; cmd_diff "$@" ;;
  show) [ $# -ge 1 ] || usage; cmd_show "$@" ;;
  *) usage ;;
esac
