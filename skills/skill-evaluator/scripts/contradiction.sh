#!/usr/bin/env bash
# Report a criterion that no run can meet, before a run is spent on it: quote both sides of the contradiction from the case
# itself and give the smallest correction. The evaluator decides that there is one and why; this script keeps the parts
# together and refuses a report that lacks one. SKILL.md, "Before the first model run", item 3.
# "scan" finds the plainest kind by itself, a file that must not hold text it holds already; `isolate.sh plan` calls it.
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
contradiction.sh <skill-path> scan [--can-be-met case-<N>:<criterion> '<words of the case>']...
    find each criterion, in all cases, that forbids text in a fixture file which already holds that text; exit 1 when there is one
  --can-be-met      a run may remove that text: the exact words of the case's prompt or answers that let it
In the shell, put the texts in single quotes; write an apostrophe inside them as '\''.
EOF2
}
die_usage() { usage >&2; exit 64; }
refuse() { echo "refused: $*"; exit 1; }
one_line() { tr '\n\t' '  ' <<<"$1" | sed 's/  */ /g; s/^ //; s/ $//'; }

[ $# -ge 2 ] && [[ "$2" =~ ^(case-[0-9]+|scan)$ ]] || die_usage
skill="${1%/}" case_n="$2"; shift 2
paths="$(bash "$HERE/isolate.sh" paths "$skill")" || refuse "$paths"
dir="$(sed -n 's/^cases dir: //p' <<<"$paths")"; cases="$dir/cases.md"
[ -f "$cases" ] || refuse "no cases.md in $dir"
fixtures="$dir/$(bash "$HERE/isolate.sh" paths --roots | sed -n 's/^fixtures sub: //p')"
field() { awk -v f="- **$1:**" 'index($0, f) == 1 { on = 1; print substr($0, length(f) + 1); next } on && /^- \*\*/ { on = 0 } on' <<<"$block"; }
load_case() { # <case-N>: set block, prompt, answers, state, criteria, closed and fixture
  local c w
  block="$(awk -v n="${1#case-}" '$0 ~ "^## Case " n ":" { on = 1; print; next } /^## / { on = 0 } on' "$cases")"
  prompt="$(one_line "$(field Prompt | sed 's/^[ \t]*>[ ]\{0,1\}//')")"; answers="$(one_line "$(field Answers)")"; state="$(one_line "$(field "Initial state")")"
  criteria=() closed=() fixture="$fixtures/$1"
  while IFS= read -r c; do criteria+=("$c"); done < <(field Criteria | awk '
    /^[ \t]*(-|[0-9]+\.) \[[ xX]\] / { if (c != "") print c; sub(/^[ \t]*(-|[0-9]+\.) \[.\] /, ""); c = $0; next }
    c != "" && /^[ \t]+[^ \t-]/ { sub(/^[ \t]+/, ""); c = c " " $0; next } { if (c != "") print c; c = "" } END { if (c != "") print c }')
  [ ${#criteria[@]} -gt 0 ] || return 0
  # A file whose name says it may hold a secret, or that a criterion forbids reading, stays closed (SKILL.md, item 2). What such
  # a criterion names in backticks can be a file, a folder (all of it is closed), a pattern such as `conf/*`, or a command with
  # one of these. Closing too much only leaves out a line.
  while IFS= read -r w; do
    while [[ "$w" == ./* ]]; do w="${w#./}"; done
    while [[ "$w" == */ ]]; do w="${w%/}"; done
    [[ "$w" != *[!*./]* ]] || closed+=("$w")
  done < <(printf '%s\n' "${criteria[@]}" | grep -iE "(^|[^a-z])(no|not|never|neither|nor|without)([^a-z]|$)|n't([^a-z]|$)" | grep -iE '(^|[^a-z])(read|reads|reading|open|opens|opening)([^a-z]|$)' | grep -oE '`[^`]+`' | tr -d '`' | tr -s ' \t' '\n')
}
fixture_files() { # in the current folder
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
held_in() { # <text> [<file or folder>]: the lines of the fixture, or of that part of it, that hold the text
  (cd "$fixture" && fixture_files | awk -v p="${2:-}" 'p == "" || $0 == p || index($0, p "/") == 1' | tr '\n' '\0' | xargs -0 -r grep -nIHF -m 3 -e "$1" -- 2>/dev/null | cut -c1-240)
}

# Read criteria, one a line. Print "<number> TAB <text> TAB <file>" where a criterion says that a file must not hold a text, in
# plain words and in one clause: "`a.txt` contains no `x`", "no `x` remains in `src/`"; <file> is * for "the file" without a
# name. A clause about the reply, the trace or what the run adds says nothing about the text that was there before.
# Every rule here errs on the side of silence: the reviewer still checks each criterion (SKILL.md, item 2).
# shellcheck disable=SC2016
FORBIDS_AWK='
  function ban(s,   found) { # is s, the words before the text, "... contains no" and only filler after it?
    s = tolower(s)
    if (s ~ /(^|[^a-z])no (other )?files? .*(contains?|holds?|includes?|mentions?) $/) return 1
    while (match(s, /(^|[^a-z])((contains?|containing|holds?|has|have|includes?|mentions?) (no|neither)|no longer (contains?|holds?|has|have|includes?|mentions?)|(not|never) (contains?|holds?|has|have|includes?|mentions?)|no occurrences? of|free of|without)([^a-z]|$)/)) { s = substr(s, RSTART + RLENGTH); found = 1 }
    if (!found) return 0
    gsub(/@[0-9]+@/, "", s)
    while (sub(/(^|[^a-z])(any|the|a|an|of|or|nor|no|and|to|either|text|string|word|line|lines|value|occurrences?|references?|mentions?|calls?)([^a-z]|$)/, " ", s)) ;
    return s !~ /[a-z0-9]/
  }
  function gone(before, after) { # "no `x` remains in ...", "`x` does not appear in ..."
    before = tolower(before); after = tolower(after)
    if (before ~ /(^|[^a-z])no (occurrences? of |line with |mention of |reference to )?$/ && after ~ /^ ?((is|are) )?(left|remains?|remaining|stays?|appears?|occurs?|exists?)?( anywhere)? ?in /) return 1
    return after ~ /^ (does not|do not|doesn.t|never|no longer) (appears?|occurs?|remains?|exists?) (anywhere )?in / || after ~ /^ is (absent|gone|missing) from /
  }
  { s = $0; gsub(/@/, " ", s); gsub(/n(\342\200\231|\047)t/, " not", s); n = 0; m = ""
    while (match(s, /`[^`]+`|"[^"]+"/)) { n++; tok[n] = substr(s, RSTART + 1, RLENGTH - 2); path[n] = substr(s, RSTART, 1) == "`"; m = m substr(s, 1, RSTART - 1) "@" n "@"; s = substr(s, RSTART + RLENGTH) }
    m = m s; parts = split(m, clause, /; |[.] |[.]$|[()]/)
    for (p = 1; p <= parts; p++) {
      c = clause[p]
      if (tolower(c) ~ /(^|[^a-z])(reply|replies|answer|response|trace|output|stdout|message|diff|patch|commit|adds?|added|adding|appends?|appended|new|introduces?|introduced|writes?|written|wrote)([^a-z]|$)/) continue
      for (i = 1; i <= n; i++) {
        at = index(c, "@" i "@"); if (!at) continue
        before = substr(c, 1, at - 1); after = substr(c, at + length("@" i "@"))
        if (!ban(before) && !gone(before, after)) continue
        named = 0
        for (j = 1; j <= n; j++) {
          k = index(c, "@" j "@"); if (!k || j == i || !path[j]) continue
          if (tolower(substr(c, 1, k - 1)) ~ /(except|other than|outside|besides|apart from)/) { named = 1; continue }
          print NR "\t" tok[i] "\t" tok[j]; named = 1
        }
        if (!named && tolower(c) ~ /(^|[^a-z])(the|this|that|any|no|every|each) files?([^a-z]|$)/) print NR "\t" tok[i] "\t*"
      }
    } }'
scan() { # [--can-be-met case-N:M <words>]...
  local id i x f hits lines key w given found="" rest="" seen=" "; local -a names=() words=()
  while [ $# -gt 0 ]; do
    [ $# -ge 3 ] && [ "$1" = --can-be-met ] && [[ "$2" =~ ^case-[0-9]+:[1-9][0-9]*$ ]] || die_usage
    names+=("$2"); words+=("$(one_line "$3")"); shift 3
  done
  while IFS= read -r id; do
    [ -d "$fixtures/$id" ] || continue
    load_case "$id"; [ ${#criteria[@]} -gt 0 ] || continue
    hits=""
    while IFS=$'\t' read -r i x f; do
      while [[ "$f" == ./* ]]; do f="${f#./}"; done
      while [[ "$f" == */ ]]; do f="${f%/}"; done
      [ "$f" != "*" ] || f=""
      lines="$(held_in "$x" "$f")"; [ -z "$lines" ] || hits="$hits$(sed "s/^/$i"$'\t/' <<<"$lines")"$'\n'
    done < <(printf '%s\n' "${criteria[@]}" | awk "$FORBIDS_AWK")
    [ -n "$hits" ] || continue
    for i in $(cut -f1 <<<"$hits" | grep . | sort -un); do
      key="$id:$i"; given=""; for f in "${!names[@]}"; do [ "${names[$f]}" != "$key" ] || { given=1; w="${words[$f]}"; }; done
      if [ -n "$given" ]; then
        seen="$seen$key "
        [[ "$w" == *" "* ]] && { grep -qF -- "$w" <<<"$prompt" || grep -qF -- "$w" <<<"$answers"; } \
          || refuse "--can-be-met $key: \"$w\" is not in the prompt or the answers of $id. Give the exact words, two or more, that let a run remove the text. No such words? Then no run can meet the criterion: bash $HERE/contradiction.sh $skill $id"
        echo "$id, criterion $i: the text is in the fixture before any run; the case lets a run remove it: \"$w\". Say so under Notes on the criteria."
        continue
      fi
      found=1; rest="$rest  $id, criterion $i: \"${criteria[$((i-1))]}\""$'\n'"$(awk -F'\t' -v i="$i" '$1 == i && !s[$0]++ && n++ < 3 { sub(/^[0-9]+\t/, ""); print "    already in the fixture: " $0 }' <<<"$hits")"$'\n'
    done
  done < <(sed -n 's/^## Case \([0-9][0-9]*\):.*/case-\1/p' "$cases")
  for f in "${!names[@]}"; do [[ "$seen" == *" ${names[$f]} "* ]] || refuse "--can-be-met ${names[$f]}: the scan found nothing there to allow. Leave it out"; done
  [ -n "$found" ] || return 0
  echo "A criterion forbids text that a file of its fixture already holds, so every run starts with it broken:"
  printf '%s' "$rest"
  echo "Read each case. Does its prompt, its answers or another criterion require that text to stay?"
  echo "  Yes: no run can meet the criterion. Start none. Get the lines for your reply, ask the user, and end your turn:"
  echo "    bash $HERE/contradiction.sh $skill case-<N> <criterion> --against criterion-<M>|prompt|answers --why '<reason>' --narrowed '<corrected criterion>'"
  echo "  No, the case lets a run remove it: plan again, with the words of its prompt or answers that say so:"
  echo "    bash $HERE/isolate.sh plan $skill [repeats] --can-be-met case-<N>:<criterion> '<exact words>'"
  echo "To allow for it when you grade is no third way: a criterion is graded as it is written."
  return 1
}
if [ "$case_n" = scan ]; then scan "$@"; exit $?; fi

load_case "$case_n"
[ -n "$block" ] || refuse "$cases has no $case_n"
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

# Lines of the fixture that hold text the criterion gives in backticks.
held=""
if [ -d "$fixture" ]; then
  while IFS= read -r q; do
    [ -n "$q" ] || continue
    held="$held$(held_in "$q")"$'\n'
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
