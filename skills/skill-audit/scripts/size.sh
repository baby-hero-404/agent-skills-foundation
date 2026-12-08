#!/usr/bin/env bash
# Size of each skill against the progressive-disclosure budget (skill-standard A3).
# Reads only the folders it is given, never writes, never uses the network. Needs bash, coreutils and awk.

set -o pipefail
export LC_ALL=C.UTF-8

DESC_MAX=400    # about 100 tokens (A3), counted as 4 characters per token
DESC_HARD=1024  # spec limit (A2)
BODY_MAX=500    # lines of the SKILL.md body (A3)

usage() {
  cat <<'EOF'
size.sh [--desc-max N] [--body-max N] <skills folder | skill folder>...
  For each SKILL.md: characters in `description`, lines in the body after the frontmatter, and the verdict.
  Rows are sorted by description length, longest first. The last line is the total of all descriptions,
  which an agent keeps in context in every session.
Exit: 0 all within budget, 1 a skill is over budget or unreadable, 64 usage.
EOF
}
die_usage() { usage >&2; exit 64; }

# Prints the description on one line: plain, quoted, or a folded/literal block scalar.
description() {
  awk '
    NR == 1 { if ($0 != "---") exit 2; next }
    $0 == "---" { exit }
    block { if ($0 ~ /^[ \t]/) { sub(/^[ \t]+/, ""); out = out (out == "" ? "" : " ") $0; next } block = 0 }
    /^description:/ {
      v = $0; sub(/^description:[ \t]*/, "", v)
      if (v ~ /^[>|][-+]?$/) { block = 1; next }
      if (v ~ /^".*"$/ || v ~ /^\x27.*\x27$/) v = substr(v, 2, length(v) - 2)
      out = v
    }
    END { printf "%s", out }
  ' "$1"
}

# Lines after the closing --- of the frontmatter.
body_lines() { awk 'NR == 1 && $0 == "---" { fm = 1; next } fm && $0 == "---" { fm = 0; start = NR; next } END { print (start ? NR - start : NR) }' "$1"; }

files=()
while [ $# -gt 0 ]; do
  case "$1" in
    --desc-max) [[ "$2" =~ ^[0-9]+$ ]] || die_usage; DESC_MAX="$2"; shift 2 ;;
    --body-max) [[ "$2" =~ ^[0-9]+$ ]] || die_usage; BODY_MAX="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    -*) die_usage ;;
    *)
      if [ -f "$1/SKILL.md" ]; then files+=("$1/SKILL.md")
      elif [ -d "$1" ]; then
        found=0
        for f in "$1"/*/SKILL.md; do [ -f "$f" ] && { files+=("$f"); found=1; }; done
        [ "$found" = 1 ] || { echo "no SKILL.md under $1" >&2; exit 1; }
      else echo "not a folder: $1" >&2; exit 1
      fi
      shift ;;
  esac
done
[ "${#files[@]}" -gt 0 ] || die_usage

rc=0; total=0; rows=""
for f in "${files[@]}"; do
  skill="$(basename "$(dirname "$f")")"
  if ! d="$(description "$f")"; then
    rows+="0	$skill	-	-	unreadable: no frontmatter"$'\n'; rc=1; continue
  fi
  chars="$(printf '%s' "$d" | wc -m)"; lines="$(body_lines "$f")"
  total=$((total + chars))
  notes=()
  [ "$chars" -eq 0 ] && notes+=("description missing")
  [ "$chars" -gt "$DESC_HARD" ] && notes+=("description > $DESC_HARD (spec limit)")
  [ "$chars" -gt "$DESC_MAX" ] && [ "$chars" -le "$DESC_HARD" ] && notes+=("description > $DESC_MAX")
  [ "$lines" -gt "$BODY_MAX" ] && notes+=("body > $BODY_MAX lines")
  if [ "${#notes[@]}" -eq 0 ]; then status=ok; else status="over: $(IFS=';'; echo "${notes[*]}" | sed 's/;/; /g')"; rc=1; fi
  rows+="$chars	$skill	$chars	$lines	$status"$'\n'
done

printf 'skill\tdesc_chars\tbody_lines\tstatus\n'
printf '%s' "$rows" | sort -t $'\t' -k1,1nr -k2,2 | cut -f2-
printf 'total description characters: %s in %s skills (budget per skill: %s)\n' "$total" "${#files[@]}" "$DESC_MAX"
exit "$rc"
