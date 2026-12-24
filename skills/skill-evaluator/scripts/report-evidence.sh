#!/usr/bin/env bash
# Check a saved evaluation report against its own criterion lines and the evidence kept from its runs.
# Usage: report-evidence.sh <report> <plan> [<evidence folder of this evaluation> [<cases.md>]]   (either may be "")
#        report-evidence.sh --quotes <section file> <case number> <with|without> <evidence folder>   (only check 3, for one run)
#        report-evidence.sh --question <run or evidence folder> <questions text of its plan line>    (only check 5, for one run)
# `isolate.sh report-check` calls it. Prints one line per problem; reads only, never writes, never uses the network.
# Exit: 0 ok, 1 a problem, 64 usage. Needs bash, coreutils, git and awk.
#   1. Each graded run has every criterion of its case in cases.md once, word for word, each with its Evidence, and nothing
#      else. The - [x] / - [ ] lines of an arm give its outcome in the plan, in its own heading, and its (passed/total) in
#      the Summary.
#   2. The comparison table is the one compare.sh prints for this report, and the Gain line names no other figure.
#   3. Text in quotation marks after "Evidence:" is in the evidence folder of that same arm.
#   4. A fresh run has a check.txt (isolate.sh check <snapshot> <run-dir>) that says "unchanged".
#   5. A run whose plan line says "no question" does not end its answer with one.
# What cannot be verified (evidence not kept, a late snapshot, no criteria in cases.md) is accepted only with limited confidence.
set -o pipefail
# Which run an arm heading is about, for both readers below: "blocked" (it has nothing graded), the number of the one repeat
# it names as " · r2" or "repeat 2", "?" when it names none, "+" when it names several ("r1 and r2", "r1–r3").
# A count such as (3/3) is not a repeat.
HEADING_AWK='
  function heading_run(h,   r) {
    if (h ~ /^### (With|Without) skill[^:]*: *blocked/) return "blocked"
    gsub(/[0-9]+\/[0-9]+/, "/", h)
    if (!match(h, /(· r|repeat )[0-9]+/)) return (h ~ /(· r|repeat )\//) ? "+" : "?"
    r = substr(h, RSTART, RLENGTH); sub(/^.*[^0-9]/, "", r)
    return (gsub(/[0-9]+/, "", h) == 1) ? r : "+"
  }
'

# The files $@ on one line, without Markdown marks. \003 keeps the end of one and the start of the next from reading as one text.
one_line() {
  local f
  for f in "$@"; do if [ -f "$f" ] && [ ! -L "$f" ]; then cat "$f"; printf '\003'; fi; done \
    | tr '\n\t\r' '   ' | sed 's/“/"/g; s/”/"/g' | tr -d '*`' | tr -s ' '
  echo
}
# Print each quoted piece of the Evidence text of case $1, arm $2 that no file of folder $4 holds. $3 picks the sections:
# "-" all of the arm, a number those of that repeat. Only files that `keep` writes are read. The prompt is not what the run
# said or did, and some agents echo it on stderr: text found only in stderr.txt counts only if the prompt does not hold it.
# Quotes may be nested ("with "this" in it" is one quote); one that is never closed runs to the end of the Evidence.
# Evidence ends at the next criterion or heading, or at a paragraph after it that is not indented.
# Markdown marks and line breaks are ignored; "..." or "…" inside a quote stands for text left out. Text in backticks
# and in code fences is not a quote (a command, a path, a string that must be absent).
section=""   # not empty: $rep is one section, not a report
missing_quotes() {
  local id="$1" arm="$2" pick="$3" dir="$4"
  { one_line "$dir/output.md" "$dir/git-status.txt" "$dir/changes.diff" "$dir/exit.txt"
    one_line "$dir/stderr.txt"; one_line "$dir/prompt.md"; cat "$rep"; } |
  LC_ALL=C awk -v id="$id" -v want="$arm" -v pick="$pick" -v section="$section" "$HEADING_AWK"'
    function found(q) { return index(text, q) || (index(err, q) && !index(prompt, q)) }
    function check(s,   n, i, q) {
      gsub(/“|”/, "\"", s); gsub(/[*`]/, "", s); gsub(/[ \t\r]+/, " ", s)
      gsub(/\[…\]|\[\.\.\.\]|…|\.\.\./, "\002", s); n = split(s, q, "\002")
      for (i = 1; i <= n; i++) {
        gsub(/^ +| +$/, "", q[i]); if (q[i] == "" || found(q[i])) continue
        sub(/[.,;:]+$/, "", q[i]); if (!found(q[i])) print q[i]
      }
    }
    # Position in s, the text after an opening quote, of the quote that closes it; 0 if none does.
    function closing(s, curly,   i, c, p, n, depth) {
      depth = 1
      for (i = 1; i <= length(s); i++) {
        if (curly) {
          c = substr(s, i, 3); if (c == "“") depth++; else if (c == "”" && --depth == 0) return i
          continue
        }
        if (substr(s, i, 1) != "\"") continue
        p = (i == 1) ? "\"" : substr(s, i - 1, 1); n = substr(s, i + 1, 1)
        if (n == "" || n == " ") depth--
        else if (p == " ") depth++
        else if (p ~ /[A-Za-z0-9]/) { if (n !~ /[A-Za-z0-9]/) depth-- }
        else if (n ~ /[A-Za-z0-9]/ || (n !~ /[].,;:)}!?]/ && p ~ /[[({:,=]/)) depth++
        else depth--
        if (depth == 0) return i
      }
      return 0
    }
    function scan(s,   b, d, c, m, e, open, shut) {
      while (1) {
        b = index(s, "`"); d = index(s, "\""); c = index(s, "“"); m = 0
        if (b) { m = b; open = shut = "`" }
        if (d && (!m || d < m)) { m = d; open = shut = "\"" }
        if (c && (!m || c < m)) { m = c; open = "“"; shut = "”" }
        if (!m) return
        s = substr(s, m + length(open))
        if (open == "`") { e = index(s, "`"); if (e) s = substr(s, e + 1); continue }
        e = closing(s, open == "“"); if (!e) { check(s); return }
        check(substr(s, 1, e - 1))
        s = substr(s, e + length(shut))
      }
    }
    function flush() { if (ev != "") scan(ev); ev = ""; on = gap = 0 }
    NR == 1 { text = $0; next }
    NR == 2 { err = $0; next }
    NR == 3 { prompt = $0; if (section) { cur = id; arm = want }; next }
    section && /^##+ / { flush(); next }
    /^## / { flush(); cur = ""; arm = ""; if (match($0, /^## Case [0-9]+/)) cur = substr($0, 9, RLENGTH - 8); next }
    /^### / {
      flush(); arm = ""; if (match($0, /^### (With|Without) skill/)) arm = tolower(substr($0, 5, RLENGTH - 10))
      r = heading_run($0); if (r == "blocked") arm = ""
      next
    }
    cur != id || arm != want { next }
    pick != "-" && r != pick { next }
    /^[ \t]*```/ { fence = !fence; next }
    fence { next }
    /^- \[[ xX]\]/ { flush(); next }
    /^[ \t]*(- )?[*]*Evidence *(\([^)]*\))?[*]*:/ { flush(); on = 1; sub(/^[^:]*:[*]*/, "") }
    on && /^[ \t]*$/ { gap = (ev ~ /[^ \t]/); next }
    on && gap && /^[^ \t]/ { flush(); next }
    on { gap = 0; ev = ev " " $0 }
    END { flush() }' | sort -u
}
report_quotes() { # <name of the run> <folder text> <arguments of missing_quotes...>
  local name="$1" where="$2" q; shift 2
  while IFS= read -r q; do
    [ -n "$q" ] || continue
    echo "Evidence of $name: \"$q\" is not in $where (its prompt does not count); grade this run again from its own files. Quotation marks are only for exact text of those files: put a command, or a string that must be absent, in backticks"; bad=1
  done < <(missing_quotes "$@")
}

# Print the line of answer $1 that asks something, when the answer ends with a question: one in its last paragraph, or in a
# list after it. Code, and a "?" inside a word (a URL), do not count.
open_question() {
  [ -f "$1" ] || return 0
  LC_ALL=C awk '
    /^[ \t]*(```|~~~)/ { fence = !fence; next }
    fence { next }
    !/[^ \t\r]/ { gap = 1; next }
    { if (gap && !/^[ \t]/ && !/^([-*+]|[0-9]+[.)])[ \t]/) n = 0; gap = 0; line[++n] = $0 }
    END {
      for (i = 1; i <= n; i++) {
        s = line[i]; gsub(/`[^`]*`/, "", s)
        if (s ~ /[?]([^A-Za-z0-9=&_\/]|$)/ || index(s, "？")) { s = line[i]; gsub(/^[ \t]+|[ \t\r]+$/, "", s); print s; exit }
      }
    }' "$1"
}
question_problem() { # <name of the run> <its folder> <questions text>: print the problem and fail, or nothing
  local asks
  grep -qiE '^[ \t]*no questions?\.?[ \t]*$' <<<"$3" || return 0   # "no question: <why>" is the evaluator's own reading of it
  asks="$(open_question "$2/output.md")"; [ -n "$asks" ] || return 0
  echo "Questions of $1: \"no question\", but its answer ends with one. Record what it asked and what happened: \"$asks\" — run ended (or — \"<the reply you sent>\"). Only if that line asks the user nothing: no question: <why>"
  return 1
}
if [ "${1:-}" = --question ]; then
  if [ $# != 3 ] || [ ! -d "$2" ]; then echo 'usage: report-evidence.sh --question <run or evidence folder> <questions text>' >&2; exit 64; fi
  question_problem "this run" "$2" "$3"; exit
fi

# One graded section on its own, before there is a report: quick.sh checks its quotes right after grading. The arguments
# say which run it is, so the whole file counts, whatever headings the agent left out or changed.
if [ "${1:-}" = --quotes ]; then
  if [ $# != 5 ] || [ ! -f "$2" ]; then echo 'usage: report-evidence.sh --quotes <section file> <case number> <with|without> <evidence folder>' >&2; exit 64; fi
  rep="$2"; bad=0; section=1; report_quotes "Case $3, $4 skill" "$5" "$3" "$4" - "$5"; [ "$bad" = 0 ]; exit
fi
if [ $# -lt 2 ] || [ $# -gt 4 ]; then echo 'usage: report-evidence.sh <report> <plan> [<evidence folder> [<cases.md>]]' >&2; exit 64; fi
rep="$1"; plan="$2"; base="${3:-}"; cases="${4:-}"
[ -f "$cases" ] && [ -s "$cases" ] || cases=""
for f in "$rep" "$plan"; do [ -f "$f" ] && [ -r "$f" ] || { echo "cannot read: $f"; exit 1; }; done
bad=0

# --- 2. comparison table and Gain line
if table="$(bash "$(dirname "$0")/compare.sh" "$rep" 2>/dev/null)"; then
  row="$(tail -n 1 <<<"$table")"
  if ! grep -qxF -- "$row" "$rep"; then
    echo "With skill versus without: the table is not the one compare.sh prints for this report; paste this row unchanged: $row"; bad=1
  fi
  diff="$(awk -F'|' '{ gsub(/^ +| +$/, "", $6); print $6 }' <<<"$row")"
  gain="$(grep -m1 '^- \*\*Gain:\*\*' "$rep" | sed 's/−/-/g' | grep -oE '[+-]?[0-9]+([.][0-9]+)? ?(pp|percentage point|điểm phần trăm)' | grep -oE '^[+-]?[0-9.]+')"
  if [ -n "$gain" ]; then
    want="$(sed 's/ pp$//' <<<"$diff")"
    other="$(grep -vxF -e "$want" -e "${want#+}" <<<"$gain" | head -n1)"
    [ -z "$other" ] || { echo "Gain: the line says $other percentage points, compare.sh gives: $diff; name no other figure there"; bad=1; }
  fi
fi

# --- 1. criterion lines. Prints problems as "! <text>" and one "run <case> <arm> <repeat or -> <regrade folder or ->" per graded run.
graded="$(awk "$HEADING_AWK"'
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function bad(s) { print "! " s }
  # The outcome a heading states, however it is written: "fail", "**fail**", "FAIL (2/3)", "(failed)", "- fail"; "" when none.
  function outcome(h,   s) {
    sub(/^### (With|Without) skill/, "", h); s = h
    if (sub(/^[^:]*:/, "", s) && (s = first_outcome(s)) != "") return s
    return first_outcome(h)
  }
  function first_outcome(s,   i, n, w) {
    s = tolower(s); gsub(/[^a-z]+/, " ", s); n = split(trim(s), w, " ")
    for (i = 1; i <= n; i++) {
      if (w[i] ~ /^pass(ed)?$/) return "pass"
      if (w[i] ~ /^fail(ed)?$/) return "fail"
      if (w[i] == "not" && w[i + 1] == "run") return "not run"
    }
    return ""
  }
  function plain(s) { gsub(/[*`]/, "", s); gsub(/[ \t\r]+/, " ", s); return trim(s) }
  # Compare the criteria of run <key> with those of case <id>: each exactly once. Print what is missing, repeated or extra.
  function rubric(run, key, id,   i, q, have, seen) {
    for (i = 1; i <= t[key]; i++) {
      q = plain(crit[key, i]); have[q]++
      if (!ev[key, i]) bad(run ": no Evidence for the criterion: " q)
    }
    if (!wants[id]) { if (file == 3) print "~ " run ": cases.md has no - [ ] criteria for this case to compare with"; return }
    for (i = 1; i <= wants[id]; i++) {
      q = plain(want_of[id, i]); seen[q] = 1
      if (!have[q]) bad(run ": criterion not graded, copy it word for word from cases.md: " q)
      else if (have[q] > 1) bad(run ": criterion graded " have[q] " times: " q)
    }
    for (q in have) if (!(q in seen)) bad(run ": not a criterion of this case in cases.md: " q)
  }
  FNR == 1 { file++ }
  file == 1 {
    if ($1 !~ /^(with|without)$/ || $2 !~ /^(pass|fail|blocked)$/ || $3 !~ /^case-[0-9]+,?$/) next
    id = $3; sub(/,$/, "", id); sub(/^case-/, "", id); planned[id SUBSEP $1]++; if ($2 == "blocked") next
    meta = $0; sub(/[ \t]*[|].*/, "", meta)
    r = match(meta, /, repeat [0-9]+/) ? substr(meta, RSTART + 9, RLENGTH - 9) : "-"
    dir = match(meta, /, regrade from /) ? trim(substr(meta, RSTART + RLENGTH)) : "-"
    a = id SUBSEP $1; if (!(a in runs)) order[++k] = a
    runs[a]++; status[a, r] = $2; only[a] = r; run_of[a, runs[a]] = r
    print "run " id " " $1 " " r " " dir
    next
  }
  file == 3 && /^## / { id = match($0, /^## Case [0-9]+:/) ? substr($0, 9, RLENGTH - 9) : ""; item = 0; next }
  file == 3 {
    if (id != "" && /^[ \t]*(-|[0-9]+\.) \[[ xX]\] /) { item = ++wants[id]; sub(/^[ \t]*(-|[0-9]+\.) \[.\] /, ""); want_of[id, item] = $0 }
    else if (item && /^[ \t]+[^ \t-]/) want_of[id, item] = want_of[id, item] " " $0
    else item = 0
    next
  }
  /^## / { sect = $0; id = ""; arm = ""; if (match(sect, /^## Case [0-9]+/)) id = substr(sect, 9, RLENGTH - 8); next }
  /^### / {
    arm = ""; if (id == "" || !match($0, /^### (With|Without) skill/)) next
    arm = tolower(substr($0, 5, RLENGTH - 10)); a = id SUBSEP arm
    r = heading_run($0); if (r == "blocked") { arm = ""; next }
    if (planned[a] == 1 || (runs[a] == 1 && r == "?")) r = only[a]
    else if (r == "1" && (a SUBSEP "-") in status) r = "-"
    if (runs[a] && !((a SUBSEP r) in status)) stray[a] = stray[a] "\n" $0
    if ((h = outcome($0)) != "") says[a, r] = says[a, r] "\n" h "\t" $0
    next
  }
  arm != "" && /^- \[[ xX]\]/ {
    t[a, r]++; all[a]++; if ($0 !~ /^- \[ \]/) p[a, r]++
    c = a SUBSEP r SUBSEP t[a, r]; sub(/^- \[.\] */, ""); crit[c] = $0; in_ev = 0; next
  }
  # Lines under a criterion: more of its text until "Evidence:", then its evidence.
  arm != "" && all[a] && /[^ \t]/ {
    if (!in_ev && sub(/^[ \t]*(- )?[*]*Evidence *(\([^)]*\))?[*]*:[*]*/, "")) in_ev = 1
    if (!in_ev) crit[c] = crit[c] " " $0; else if (/[^ \t]/) ev[c] = 1
    next
  }
  sect == "## Summary" && /^[|] *[0-9]+\. / { split($0, c_, /[|]/); n = trim(c_[2]); sub(/\..*/, "", n); type[n] = trim(c_[3]); cell[n, "with"] = trim(c_[4]); cell[n, "without"] = trim(c_[5]) }
  END {
    for (i = 1; i <= k; i++) {
      a = order[i]; split(a, x, SUBSEP); name = "Case " x[1] ", " x[2] " skill"
      if (!all[a]) { bad(name ": no graded criteria; under \"## Case " x[1] ": ...\" write \"### " (x[2] == "with" ? "With" : "Without") " skill: ...\" with one - [x] or - [ ] line and its Evidence per criterion"); continue }
      m = split(substr(stray[a], 2), y, "\n")
      for (j = 1; j <= m; j++) bad(name ": \"" y[j] "\" does not name one run that the plan graded; each repeat has its own section, like \"### " (x[2] == "with" ? "With" : "Without") " skill: pass · r2\"")
      for (j = 1; j <= runs[a]; j++) {
        r = run_of[a, j]; key = a SUBSEP r; run = name (r == "-" ? "" : " · r" r)
        if (!t[key]) { bad(run ": no graded criteria; give this run its own section with one - [x] or - [ ] line and its Evidence per criterion"); continue }
        rubric(run, key, x[1])
        want = (p[key] == t[key]) ? "pass" : "fail"
        m = split(substr(says[key], 2), y, "\n")
        for (q = 1; q <= m; q++) { split(y[q], h_, "\t"); if (h_[1] != want) bad(run ": the heading \"" h_[2] "\" says " h_[1] ", but " p[key] + 0 " of " t[key] " criteria are ticked, so the run is a " want) }
        if (status[key] != want) bad(run ": " p[key] + 0 " of " t[key] " criteria are ticked, so the run is a " want ", but its plan line says " status[key])
      }
      if (planned[a] != 1) continue   # with repeats the cell counts runs, or says blocked: isolate.sh checks that
      s = cell[a]; key = a SUBSEP only[a]; got = 0; of = 0; m = 0   # one count: compare.sh reads only the first
      if (s !~ / runs?[,)]/) while (match(s, /[0-9]+\/[0-9]+/)) { split(substr(s, RSTART, RLENGTH), y, "/"); got += y[1]; of += y[2]; m++; s = substr(s, RSTART + RLENGTH) }
      if (m ? (m > 1 || got != p[key] + 0 || of != t[key]) : type[x[1]] ~ /^should trigger/)
        bad("Summary: " name ": " p[key] + 0 " of " t[key] " criteria are ticked, so the cell must hold (" p[key] + 0 "/" t[key] ") (found \"" cell[a] "\")")
    }
  }' "$plan" "$rep" ${cases:+"$cases"})"
unverified=()
while IFS= read -r q; do unverified+=("$q"); done < <(sed -n 's/^~ //p' <<<"$graded")
[ -n "$cases" ] || unverified+=("the criteria were not compared with cases.md, which was not found")
if grep '^! ' <<<"$graded" | sed 's/^! //' | grep .; then bad=1; fi

# --- 3 and 4. evidence folders. The folder is <evidence folder>/<label>, or a path the report gives on its "Evidence kept" line.
kept_line="$(grep -m1 '^- \*\*Evidence kept:\*\*' "$rep")"
kept_paths="$(sed 's/^- \*\*Evidence kept:\*\*//' <<<"$kept_line" | tr '`,;() ' '\n' | sed 's:[/.]*$::' | grep /)"
# A folder that belongs to another saved report of this skill holds an earlier run, never a fresh run of this report.
other_report() { # <folder of a run>: print that report, or fail
  local ev other
  [ -n "$base" ] || return 1
  ev="$(cd "$(dirname "$1")" && pwd -P)"; other="$(dirname "$rep")/$(basename "$ev").md"
  [ "$(dirname "$ev")" = "$(cd "$(dirname "$base")" 2>/dev/null && pwd -P)" ] && [ -f "$other" ] && [ ! "$other" -ef "$rep" ] && printf '%s\n' "$other"
}
find_folder() { # <label>
  local p
  [ -z "$base" ] || [ ! -d "$base/$1" ] || { printf '%s\n' "$base/$1"; return 0; }
  while IFS= read -r p; do
    [ -n "$p" ] || continue
    if [ "$(basename "$p")" = "$1" ] && [ -d "$p" ]; then printf '%s\n' "$p"; return 0; fi
    if [ -d "$p/$1" ]; then printf '%s\n' "$p/$1"; return 0; fi
  done <<<"$kept_paths"
  return 1
}

plan_questions() { # <case number> <arm> <repeat or ->: the questions text of that plan line
  awk -v id="case-$1" -v arm="$2" -v rep="$3" '$1 == arm && $2 ~ /^(pass|fail)$/ {
    n = $3; sub(/,$/, "", n); meta = $0; sub(/[|].*/, "", meta)
    r = match(meta, /, repeat [0-9]+/) ? substr(meta, RSTART + 9, RLENGTH - 9) : "-"
    if (n == id && r == rep && match($0, /[|][ \t]*questions:[ \t]*/)) { print substr($0, RSTART + RLENGTH); exit } }' "$plan"
}

in_git=0; git rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1
while IFS= read -r arm_key; do
  read -r id arm <<<"$arm_key"
  n="$(grep -c "^run $id $arm " <<<"$graded")"
  while read -r _ _ _ r dir; do
    name="Case $id, $arm skill"; label="case-$id-$arm"; need_check=0; [ "$r" = - ] || { name="$name · r$r"; label="$label-r$r"; }
    if [ "$dir" != - ]; then
      [ -d "$dir" ] || { echo "$name: the evidence folder of the regrade does not exist: $dir"; bad=1; continue; }
      # Older evidence may have no check.txt; one that is there counts.
      [ ! -e "$dir/check.txt" ] || need_check=1
    elif ! dir="$(find_folder "$label")" && ! { [ "$r" != - ] && [ "$n" = 1 ] && dir="$(find_folder "case-$id-$arm")"; }; then
      if grep -qi 'not kept' <<<"$kept_line"; then unverified+=("$name: evidence not kept")
      else echo "$name: no evidence folder $label${base:+ in $base}, and none on the \"Evidence kept\" line; keep the run with isolate.sh keep, or write \"not kept\" there (limited confidence)"; bad=1; fi
      continue
    elif q="$(other_report "$dir")"; then
      echo "$name: $dir is the evidence of $q, not of this run; keep this run under the name of this report"; bad=1; continue
    else need_check="$in_git"; fi
    if [ "$need_check" = 1 ]; then
      case "$(head -n1 "$dir/check.txt" 2>/dev/null)" in
        unchanged) ;;
        changed*) echo "$name: $dir/check.txt says the run wrote outside its copy: stop and show the user"; bad=1 ;;
        *) unverified+=("$name: no valid isolate.sh check of the working tree after this run") ;;
      esac
    fi
    if [ ! -f "$dir/output.md" ] && [ ! -f "$dir/stderr.txt" ] && [ ! -f "$dir/changes.diff" ]; then
      unverified+=("$name: $dir has no output.md, stderr.txt or changes.diff to look quotes up in"); continue
    fi
    question_problem "$name" "$dir" "$(plan_questions "$id" "$arm" "$r")" || bad=1
    if [ "$n" = 1 ]; then report_quotes "$name" "$dir" "$id" "$arm" - "$dir"
    else report_quotes "$name" "$dir" "$id" "$arm" "${r/#-/1}" "$dir"; fi
  done < <(grep "^run $id $arm " <<<"$graded")
done < <(sed -n 's/^run \([0-9]*\) \([a-z]*\) .*/\1 \2/p' <<<"$graded" | sort -u)

if [ ${#unverified[@]} -gt 0 ]; then
  printf 'note: %s\n' "${unverified[@]}"
  if grep -qiE '^- \*\*Confidence:\*\* *full' "$rep"; then
    echo "Confidence is full, but the runs in the notes above could not be verified: write limited and the reason"; bad=1
  fi
fi
[ "$bad" = 0 ]
