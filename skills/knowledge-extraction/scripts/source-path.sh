#!/usr/bin/env bash
# Decide whether one file may be read as a source, and print the real path to read. Every part of the path is resolved,
# the parent folders included (the old check, `ls -ld` on the last part, missed a parent folder that is a link out of the place).
# A file is accepted only when it is a regular file under <base> after all links are followed, and neither the name given
# nor any name on the way (a link, its target) says it may hold secrets. Read the printed real path, never the path given.
# Not covered: a hard link, and a file changed between this check and the read.
# Usage: source-path.sh <base> <path>   <base> is the place the user named (the repository root, or the working folder);
#   <path> is relative to <base> or absolute. Reads only; never writes, never uses the network. Needs bash and coreutils.
# Exit: 0 ok (prints "ok: <real path>"), 1 refused (prints "refused: <reason>"), 64 usage.
# Reasons: outside <real path> | not found | not a regular file | too many links | secret name | base ... | bad path.
# The SECRET_NAMES line is copied from skills/project-analysis/scripts/git-read.sh; a test keeps the two identical.
# Spec: docs/openspecs/pre-release-hardening/design.md section 3.

set -o pipefail
SECRET_NAMES='(^|/)(\.env(\.[^/]*)?|id_rsa[^/]*|[^/]*\.(pem|key)|[^/]*(credential|secret)[^/]*)$'

[ $# = 2 ] && [ -n "$2" ] || { echo "usage: source-path.sh <base> <path>" >&2; exit 64; }
refuse() { echo "refused: $*"; exit 1; }

# A name that says "secret": the same test as git-read.sh secret-files, which lets .env.example, .env.sample, .env.template through.
secret_name() { printf '%s\n' "$1" | grep -i -E "$SECRET_NAMES" | grep -v -i -E '(^|/)\.env\.(example|sample|template)$' | grep -q .; }

base="$(cd -P -- "$1" 2>/dev/null && pwd -P)" || refuse "base is not a folder: $1"
case "$2" in *$'\n'*) refuse "bad path: a line break in the path" ;; esac
secret_name "$2" && refuse "secret name"

case "$2" in /*) p="$2" ;; *) p="$base/$2" ;; esac
links=0
while :; do
  d="$(cd -P -- "$(dirname -- "$p")" 2>/dev/null && pwd -P)" || refuse "not found"
  cur="${d%/}/$(basename -- "$p")"
  if [ -L "$cur" ]; then
    links=$((links + 1))
    [ "$links" -le 8 ] || refuse "too many links"
    t="$(readlink -- "$cur")" || refuse "not found"
    secret_name "$cur" && refuse "secret name"
    secret_name "$t" && refuse "secret name"
    case "$t" in /*) p="$t" ;; *) p="$d/$t" ;; esac
    continue
  fi
  break
done

secret_name "$cur" && refuse "secret name"
case "$cur" in "${base%/}"/*) ;; *) refuse "outside $cur" ;; esac
[ -e "$cur" ] || refuse "not found"
[ -f "$cur" ] || refuse "not a regular file"
echo "ok: $cur"
