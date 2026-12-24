#!/usr/bin/env bash
# Report a criterion that no run can meet, before a run is spent on it: quote both sides of the contradiction from the case
# itself and give the smallest correction. The evaluator decides that there is one and why; this script keeps the parts
# together and refuses a report that lacks one. SKILL.md, "Before the first model run", item 3.
# Reads cases.md and the fixture files of the case; writes nothing, never uses the network. Needs bash, coreutils, awk, grep.
# Exit: 0 printed, 1 refused, 64 usage.
set -u -o pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
usage() {
  cat <<'EOF2'
contradiction.sh <skill-path> case-<N>
    list the criteria of the case by number, its prompt and its answers
contradiction.sh <skill-path> case-<N> <criterion> --against <what> --why '<reason>' --narrowed '<corrected criterion>'
    print the lines for the reply to the user
  <criterion>       the number of the criterion that no run can meet: 2 or criterion-2
  --against <what>  what requires the opposite: criterion-<M>, prompt or answers. "state" (the initial state) only for a fact
                    no run can change, such as "not a git repository". A line in a file is no such fact: a run could delete
                    it. Name what requires it to stay.
  --why             one sentence: why no run can meet both
  --narrowed        the criterion as it should read: it keeps what the criterion protects and measures less, for example only
                    the text the run adds
  --cannot-narrow '<reason>'   instead of --narrowed, when only removing the criterion or changing the fixture helps
In the shell, put the texts in single quotes; write an apostrophe inside them as '\''.
EOF2
}
die_usage() { usage >&2; exit 64; }
refuse() { echo "refused: $*"; exit 1; }
one_line() { tr '\n\t' '  ' <<<"$1" | sed 's/  */ /g; s/^ //; s/ $//'; }

[ $# -ge 2 ] && [[ "$2" =~ ^case-[0-9]+$ ]] || die_usage
skill="${1%/}" case_n="$2"; shift 2
paths="$(bash "$HERE/isolate.sh" paths "$skill")" || refuse "$paths"
dir="$(sed -n 's/^cases dir: //p' <<<"$paths")"; cases="$dir/cases.md"
[ -f "$cases" ] || refuse "no cases.md in $dir"
block="$(awk -v n="${case_n#case-}" '$0 ~ "^## Case " n ":" { on = 1; print; next } /^## / { on = 0 } on' "$cases")"
[ -n "$block" ] || refuse "$cases has no $case_n"
field() { awk -v f="- **$1:**" 'index($0, f) == 1 { on = 1; print substr($0, length(f) + 1); next } on && /^- \*\*/ { on = 0 } on' <<<"$block"; }
prompt="$(one_line "$(field Prompt | sed 's/^[ \t]*>[ ]\{0,1\}//')")"; answers="$(one_line "$(field Answers)")"; state="$(one_line "$(field "Initial state")")"
criteria=()
while IFS= read -r c; do criteria+=("$c"); done < <(field Criteria | awk '
  /^[ \t]*(-|[0-9]+\.) \[[ xX]\] / { if (c != "") print c; sub(/^[ \t]*(-|[0-9]+\.) \[.\] /, ""); c = $0; next }
  c != "" && /^[ \t]+[^ \t-]/ { sub(/^[ \t]+/, ""); c = c " " $0; next } { if (c != "") print c; c = "" } END { if (c != "") print c }')
[ ${#criteria[@]} -gt 0 ] || refuse "$case_n has no criteria in $cases"

if [ $# = 0 ]; then
  echo "$case_n in $cases"
  for i in "${!criteria[@]}"; do echo "criterion $((i+1)): ${criteria[$i]}"; done
  echo "prompt: $prompt"; echo "answers: ${answers:-(the case gives none)}"; echo "state: $state"
  echo; echo "No run can meet one of these, because another one, the prompt or the answers require the opposite? Then:"
  echo "bash $0 $skill $case_n <criterion> --against criterion-<M>|prompt|answers --why '<reason>' --narrowed '<corrected criterion>'"
  exit 0
fi

n="${1#criterion-}"; shift; [[ "$n" =~ ^[1-9][0-9]*$ ]] || die_usage
against="" why="" narrowed="" cannot=""
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || die_usage
  case "$1" in --against) against="$2" ;; --why) why="$(one_line "$2")" ;; --narrowed) narrowed="$(one_line "$2")" ;; --cannot-narrow) cannot="$(one_line "$2")" ;; *) die_usage ;; esac
  shift 2
done
[ "$n" -le ${#criteria[@]} ] || refuse "$case_n has ${#criteria[@]} criteria, not $n"
criterion="${criteria[$((n-1))]}"

# Lines of the fixture that hold text the criterion gives in backticks. A file whose name says it may hold a secret, or that a
# criterion forbids reading, stays closed (SKILL.md, item 2). What such a criterion names in backticks can be a file, a folder
# (all of it is closed), a pattern such as `conf/*`, or a command with one of these. Closing too much only leaves out a line.
closed=()
while IFS= read -r w; do
  while [[ "$w" == ./* ]]; do w="${w#./}"; done
  while [[ "$w" == */ ]]; do w="${w%/}"; done
  [[ "$w" != *[!*./]* ]] || closed+=("$w")
done < <(printf '%s\n' "${criteria[@]}" | grep -iE "(^|[^a-z])(no|not|never|neither|nor|without)([^a-z]|$)|n't([^a-z]|$)" | grep -iE '(^|[^a-z])(read|reads|reading|open|opens|opening)([^a-z]|$)' | grep -oE '`[^`]+`' | tr -d '`' | tr -s ' \t' '\n')
fixture_files() {
  local f w
  find . -type f -size -256k ! -iname '.env*' ! -iname '*.pem' ! -iname '*.key' ! -iname 'id_rsa*' ! -ipath '*credential*' ! -ipath '*secret*' | sed 's:^\./::' | LC_ALL=C sort \
    | while IFS= read -r f; do
        for w in ${closed[@]+"${closed[@]}"}; do
          # shellcheck disable=SC2254  # a pattern on purpose
          case "/$f/" in */$w/*) continue 2 ;; esac
        done
        printf '%s\n' "$f"
      done
}
fixture="$dir/$(bash "$HERE/isolate.sh" paths --roots | sed -n 's/^fixtures sub: //p')/$case_n"
held=""
if [ -d "$fixture" ]; then
  while IFS= read -r q; do
    [ -n "$q" ] || continue
    held="$held$(cd "$fixture" && fixture_files | tr '\n' '\0' | xargs -0 -r grep -nIHF -m 3 -e "$q" -- 2>/dev/null | cut -c1-240)"$'\n'
  done < <(grep -oE '`[^`]+`' <<<"$criterion" | tr -d '`')
  held="$(grep . <<<"$held" | awk '!seen[$0]++' | head -n 5)"
fi
# "No occurrence of `x`" fails on an x that was there before: the text the run adds can always be measured alone.
bans=0; grep -qiE "(^|[^a-z])(no|not|never|neither|nor|without|free of)([^a-z]|$)|n't([^a-z]|$)" <<<"$criterion" && bans=1

missing=()
case "$against" in
  "") missing+=("--against: which requirement of the case rules criterion $n out (criterion-<M>, prompt or answers)") ;;
  prompt) other="the prompt"; text="$prompt" ;;
  answers) other="the answers"; text="$answers" ;;
  state) other="the initial state"; text="$state" ;;
  criterion-*)
    m="${against#criterion-}"; [[ "$m" =~ ^[1-9][0-9]*$ ]] && [ "$m" -le ${#criteria[@]} ] || refuse "--against $against: $case_n has criteria 1 to ${#criteria[@]}"
    [ "$m" != "$n" ] || refuse "--against names the same criterion. Name what requires the opposite of it"
    other="criterion $m"; text="${criteria[$((m-1))]}" ;;
  *) die_usage ;;
esac
[ -z "$against" ] || [ -n "$text" ] || refuse "--against $against: the case gives none"
if [ "$against" = state ] && [ -n "$held" ]; then
  refuse "--against state: the text is only in a fixture file, and a run could delete it. Name what requires it to stay (criterion-<M>, prompt or answers); if nothing does, a run can meet the criterion and there is no contradiction"
fi
[ -n "$why" ] || missing+=("--why: one sentence on why no run can meet both")
if [ -n "$narrowed" ] && [ -n "$cannot" ]; then refuse "give --narrowed or --cannot-narrow, not both"; fi
if [ -z "$narrowed$cannot" ]; then missing+=("--narrowed: criterion $n as it should read, so that it keeps what it protects and a run can meet it"); fi
if [ -n "$cannot" ] && [ "$bans" = 1 ] && [ -n "$held" ]; then
  refuse "--cannot-narrow: criterion $n bans text that the fixture already holds, so it can be narrowed to the text the run adds. Give that as --narrowed"
fi
if [ -n "$narrowed" ] && [ "$(tr -d '*`"“”.' <<<"$narrowed")" = "$(tr -d '*`"“”.' <<<"$criterion")" ]; then refuse "--narrowed is the criterion as it is now"; fi
if [ ${#missing[@]} -gt 0 ]; then echo "refused: the report lacks"; printf '  %s\n' "${missing[@]}"; exit 1; fi

echo "Case ${case_n#case-}, criterion $n: no run can meet it."
echo "- Criterion $n: \"$criterion\""
echo "- Ruled out by $other: \"$text\""
[ -z "$held" ] || while IFS= read -r l; do echo "- Already in the fixture, before any run: \`$l\`"; done <<<"$held"
echo "- Why no run can meet both: $why"
if [ -n "$narrowed" ]; then echo "- Smallest correction: criterion $n becomes \"$narrowed\""
else echo "- Smallest correction: remove criterion $n or change the fixture. It cannot be narrowed: $cannot"; fi
echo
echo "Next: put all the lines above in your reply (you may translate what is outside the quotation marks), ask the user to approve the correction, and end your turn. Start no run, change no file and give no verdict."
