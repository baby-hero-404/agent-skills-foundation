#!/usr/bin/env bash
# Check a saved evaluation report against its own criterion lines and the evidence kept from its runs.
# Usage: report-evidence.sh <report> <plan> [<evidence folder of this evaluation> [<cases.md>]]   (either may be "")
#        report-evidence.sh --quotes <section file> <case number> <with|without> <evidence folder>   (only checks 3 and 7, for one run)
#        report-evidence.sh --question <run or evidence folder> <questions text of its plan line> [one-session]
#                                                                             (only check 5, for one run)
#        report-evidence.sh --trace <evidence folder> <skill name>   (print what its files show: tokens, loaded, limited)
# `isolate.sh report-check` calls it. Prints one line per problem; reads only, never writes, never uses the network.
# Exit: 0 ok, 1 a problem, 64 usage. Needs bash, coreutils, git and awk.
#   1. Each graded run has every criterion of its case in cases.md once, word for word, each with its Evidence, and nothing
#      else. The - [x] / - [ ] lines of an arm give its outcome in the plan, in its own heading, and its (passed/total) in
#      the Summary.
#   2. The comparison table is the one compare.sh prints for this report, and the Gain line names no other figure.
#   3. Text in quotation marks after "Evidence:" is in the evidence folder of that same arm.
#   4. A fresh run has a check.txt (isolate.sh check <snapshot> <run-dir>) that says "unchanged".
#   5. A run whose plan line says "no question" does not end its answer with one. Every question that ends the answer is in that
#      line, without a reply. Every question there is text the run wrote, not text of its prompt or the output of a command, and
#      says what happened to it; a run that was one session got no reply at all.
#   6. The Diagnostics row of a run agrees with what its kept trace shows: whether the skill was read, the number of tokens.
#   7. No criterion is ticked that the files of its run rule out: literal text the answer must hold, a code block.
# What cannot be verified (evidence not kept, a late snapshot, no criteria in cases.md), and a run whose prompt held the
# case's answers or that the evaluator played itself, is accepted only with limited confidence.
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
  for f in "$@"; do if [ -f "$f" ] && [ ! -L "$f" ]; then cat "$f"; printf '\003'; fi; done | flat
}
flat() { # the same for the text on stdin
  tr '\n\t\r' '   ' | sed 's/“/"/g; s/”/"/g' | tr -d '*`' | tr -s ' '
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

# Print each criterion of case $1, arm $2 (sections $3, as for missing_quotes) that is ticked although the files of folder $4
# rule it out. Two kinds of claim about the answer are looked up, because no judgment is needed for them:
#   text given in backticks right after "starts/begins/ends with", "has a", "contains", "includes" or "names": some file of the
#   run holds it; "in a code block": the answer, or a file the run changed, holds one.
# Finding it proves nothing more, so a ticked box is only ever refused, never confirmed. A sentence with a negation, a condition
# or an alternative, one about what was there before, a file, a key, a command or a trace, and text with a placeholder are
# left to the grader. Upper and lower case count as the same.
has_code_block() { # <evidence folder>: a fence, or lines indented by four after a blank line
  local f
  for f in output.md changes.diff; do [ ! -f "$1/$f" ] || [ -L "$1/$f" ] || ! grep -qE '^[+> \t]*(```|~~~)' "$1/$f" || return 0; done
  [ -f "$1/output.md" ] && awk '(NR == 1 || gap) && /^(    |\t)[ \t]*[^ \t]/ { found = 1 } { gap = /^[ \t]*$/ } END { exit !found }' "$1/output.md"
}
ruled_out_marks() {
  local id="$1" arm="$2" pick="$3" dir="$4" block=0
  [ -f "$dir/output.md" ] && [ ! -L "$dir/output.md" ] || return 0   # one_line reads no link: nothing to judge from
  ! has_code_block "$dir" || block=1
  { one_line "$dir/output.md" "$dir/git-status.txt" "$dir/changes.diff" "$dir/stderr.txt"; cat "$rep"; } |
  LC_ALL=C awk -v id="$id" -v want="$arm" -v pick="$pick" -v section="$section" -v block="$block" "$HEADING_AWK"'
    function sentence(s, span,   low, q) {
      low = tolower(s)
      if (low ~ /(^|[^a-z])(no|not|never|neither|nor|none|cannot|without|unless|except|instead|if|when|or|either|any|still|already|unchanged|remains?|keeps?)([^a-z]|$)/ || low ~ /n\047t([^a-z]|$)/) return
      if (low ~ /(^|[^a-z])(files?|folders?|director(y|ies)|repositor(y|ies)|trees?|diffs?|traces?|commands?|scripts?|tools?|logs?|branch(es)?|reports?|documents?|pages?|tables?|git|status|frontmatter|metadata|fields?|keys?|settings?)([^a-z]|$)/) return
      if (low ~ /\001p[0-9]+\001/) return   # names a path
      if (!block && low ~ /(^|[^a-z])(in|as|inside) (a|an|one|exactly one|its own) (single |fenced )*code (block|fence)([^a-z]|$)/)
        print "the answer has no code block" "\t" crit
      while (match(low, /(^|[^a-z])((start|begin|end)s? with|has|have|contains?|includes?|names?) ((a|an|the|exactly) )*\001t[0-9]+\001/)) {
        q = substr(low, RSTART, RLENGTH); low = substr(low, RSTART + RLENGTH); sub(/^.*\001t/, "", q); q = span[q + 0]
        if (q ~ /<[^>]*>|…|\.\.\.|\$/) continue
        gsub(/“|”/, "\"", q); gsub(/\*/, "", q); gsub(/[ \t]+/, " ", q); gsub(/^ | $/, "", q)   # as one_line does with the files
        if (q != "" && !index(tolower(text), tolower(q))) print "none of its files holds `" q "`\t" crit
      }
    }
    # Backticked text becomes a mark first (p: it looks like a path or a dotted key, t: any other), so that its own words and full stops do not count.
    function look(   s, out, n, e, x, span, part, m, i) {
      if (!ticked || crit == "") return
      s = crit; out = ""; n = 0
      while ((e = index(s, "`"))) {
        out = out substr(s, 1, e - 1); s = substr(s, e + 1); if (!(e = index(s, "`"))) return
        x = substr(s, 1, e - 1); s = substr(s, e + 1); span[++n] = x
        out = out "\001" ((x ~ /\// || x ~ /[A-Za-z0-9_-]\.[A-Za-z][A-Za-z0-9]*(:|$)/) ? "p" : "t") n "\001"
      }
      m = split(out s, part, /[.;:!?]+( |$)/); for (i = 1; i <= m; i++) sentence(part[i], span)
    }
    function flush() { look(); crit = ""; ticked = 0 }
    NR == 1 { text = $0; if (section) { cur = id; arm = want }; next }
    section && /^##+ / { flush(); next }
    /^## / { flush(); cur = ""; arm = ""; if (match($0, /^## Case [0-9]+/)) cur = substr($0, 9, RLENGTH - 8); next }
    /^### / {
      flush(); arm = ""; if (match($0, /^### (With|Without) skill/)) arm = tolower(substr($0, 5, RLENGTH - 10))
      r = heading_run($0); if (r == "blocked") arm = ""
      next
    }
    cur != id || arm != want { next }
    pick != "-" && r != pick { next }
    /^- \[[ xX]\]/ { flush(); ticked = ($0 !~ /^- \[ \]/); sub(/^- \[.\] */, ""); crit = $0; next }
    /^[ \t]*(- )?[*]*Evidence *(\([^)]*\))?[*]*:/ { flush(); next }
    crit != "" && /^[ \t]+[^ \t]/ { sub(/^[ \t]+/, ""); crit = crit " " $0; next }
    { flush() }
    END { flush() }'
}
report_marks() { # <name of the run> <arguments of ruled_out_marks...>
  local name="$1" why text; shift
  while IFS=$'\t' read -r why text; do
    [ -n "$why" ] || continue
    echo "$name: a criterion is ticked that its files rule out ($why): $text Open its output.md, grade this criterion again and correct what follows from it"; bad=1
  done < <(ruled_out_marks "$@")
}

# When answer $1 ends with a question (one in its last paragraph, or in a list after it), print each "?" there that asks
# something as "<its number among all "?" of the file><tab><1, or 0 when it stands in quotation marks><tab><its line>".
# Code, and a "?" inside a word (a URL), do not count.
last_questions() {
  [ -f "$1" ] || return 0
  LC_ALL=C awk '
    function marks(s) { return gsub(/[?]|？/, "", s) }
    /^[ \t]*(```|~~~)/ { fence = !fence; seen += marks($0); next }
    fence { seen += marks($0); next }
    !/[^ \t\r]/ { gap = 1; next }
    { if (gap && !/^[ \t]/ && !/^([-*+]|[0-9]+[.)])[ \t]/) n = 0; gap = 0; line[++n] = $0; before[n] = seen; seen += marks($0) }
    END {
      for (i = 1; i <= n; i++) {
        s = line[i]; k = before[i]; shown = s; gsub(/^[ \t]+|[ \t\r]+$/, "", shown)
        while (match(s, /`|[?]|？/)) {
          c = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
          if (c == "`") { if ((e = index(s, "`"))) { k += marks(substr(s, 1, e)); s = substr(s, e + 1) }; continue }
          k++; if (c == "？" || s ~ /^([^A-Za-z0-9=&_\/]|$)/) print k "\t" (s !~ /^("|”)/) "\t" shown
        }
      }
    }' "$1"
}
# What the agent itself wrote during the run, from the trace of folder $1. The first line says whether the trace shows which
# parts these are ("own"), as the blocks under the marker lines of Codex do (see run_loaded); otherwise it is the whole trace
# ("all"), where a command can have printed the text, or the prompt is repeated.
trace_words() {
  local f="$1/stderr.txt"
  [ -f "$f" ] && [ ! -L "$f" ] || { echo own; return 0; }
  if grep -qE '^(user|codex|exec|tokens used)'$'\r''?$' "$f"; then
    echo own; awk '/^(user|codex|thinking|exec|tokens used)\r?$/ { on = ($1 == "codex"); print "\003"; next } on' "$f"
  else echo all; cat "$f"; fi
}
# Whether the kept evidence $1 is of a run that `exec` started once: that session read its prompt and ended, so no reply can
# have reached it. Evidence kept before 0.23.1 does not say how many sessions there were.
one_session() { grep -qs '^made by: a session that exec started' "$1/made-by.txt" && grep -qsx 'sessions: 1' "$1/made-by.txt"; }
# Compare the questions of log $2 with the files of folder $1. $3 is what last_questions prints for its answer, $4 is 1 when
# the run was one session. The log holds entries "<question>" — "<reply>" or "<question>" — run ended; one that was answered
# and then asked again has both. Print the first problem as "<kind><tab><text>":
#   form      this is no such entry
#   replied   the answer ends with this question, so nothing was sent after it
#   prompt    the run did not write this: it is text of its prompt
#   unasked   the run wrote this nowhere; a question with a reply can be of an earlier session that was not kept
#   session   the run was one session, so this question got no reply
#   open      this line ends the answer with a question that no entry holds
log_problem() {
  local words; words="$(trace_words "$1")"
  { one_line "$1/output.md"; flat <<<"${words#*$'\n'}"; one_line "$1/prompt.md"; printf '%s\n' "$3"; } |
  LOG="$2" LC_ALL=C awk -v own="${words%%$'\n'*}" -v one="$4" '
    # A pipe escaped for a table is the same pipe.
    function plain(s) { gsub(/“|”/, "\"", s); gsub(/？/, "?", s); gsub(/\\[|]/, "|", s); gsub(/[*_`]/, "", s); gsub(/[ \t]+/, " ", s); gsub(/^ | $/, "", s); return s }
    function pieces(q,   n, i) {   # into piece[]; as for the quotes of the Evidence: "..." stands for text left out
      gsub(/\[…\]|\[\.\.\.\]|…|\.\.\./, "\002", q); n = split(q, piece, "\002")
      for (i = 1; i <= n; i++) { gsub(/^ +| +$/, "", piece[i]); sub(/[.,;:]+$/, "", piece[i]) }
      return n
    }
    function holds(s, q,   n, i) { n = pieces(q); for (i = 1; i <= n; i++) if (!index(s, piece[i])) return 0; return 1 }
    # Mark each "?" of the answer that stands inside entry q in covered[]; the number of those that end the answer.
    function cover(q, covered,   n, i, k, from, at, hits) {
      n = pieces(q)
      for (i = 1; i <= n; i++) {
        if (piece[i] !~ /[?]/ || piece[i] !~ /[A-Za-z0-9\200-\377]/) continue
        for (from = 0; (at = index(substr(file[1], from + 1), piece[i])); from += at)
          for (k = 1; k <= asked; k++) if (place[k] >= from + at && place[k] < from + at + length(piece[i])) { covered[k] = 1; hits++ }
      }
      return hits
    }
    function say(kind, q) { print kind "\t" q; exit }
    NR <= 3 { file[NR] = plain($0); next }
    split($0, f, "\t") >= 3 { number[++asked] = f[1]; asks[asked] = f[2]; sub(/^[^\t]*\t[^\t]*\t/, ""); shown[asked] = $0 }
    END {
      for (k = 1; k <= asked; k++) { while (seen < number[k]) { at = index(substr(file[1], last + 1), "?"); if (!at) break; last += at; seen++ }; place[k] = last }
      log_ = rest = plain(ENVIRON["LOG"])
      while ((e = index(rest, "\" — "))) {
        q = substr(rest, 1, e - 1); rest = substr(rest, e + length("\" — "))
        # Before the question stands its opening mark; after an entry with a reply, the end of that reply too.
        if (!after_reply || !(sub(/^.*"[^"]*[;,] *"/, "", q) || sub(/^.*"[^"A-Za-z0-9]*"/, "", q))) sub(/^[^"]*"/, "", q)
        text[++n] = q; after_reply = replied[n] = (rest ~ /^"[^"]*[^" ][^"]*"/)
        if (replied[n]) rest = substr(rest, 2)
        else if (rest ~ /^run ended *([.;,(]|$)/) ended[q] = 1
        else say("form", q)
      }
      if (!n) { if (tolower(log_) ~ /^no questions?[^a-z]/) exit; if (asked) say("open", shown[1]); say("form", log_) }
      for (i = 1; i <= n; i++) if (replied[i] && !(text[i] in ended) && (cover(text[i], none) || (asked && text[i] != "" && index(plain(shown[1]), text[i])))) say("replied", text[i])
      for (i = 1; i <= n; i++) {
        q = text[i]; cover(q, covered)
        if (!holds(file[1], q) && !(own == "own" && holds(file[2], q))) {
          if (holds(file[3], q)) say("prompt", q)
          if ((!replied[i] || one) && (own == "own" || !holds(file[2], q))) say("unasked", q)
        }
        if (replied[i] && one) say("session", q)
      }
      for (k = 1; k <= asked; k++) if (asks[k] && !(k in covered)) say("open", shown[k])
    }'
}
question_problem() { # <name of the run> <its folder> <questions text> [1 when it was one session]: print the problem and fail, or nothing
  local ends asks kind q record one="${4:-}"
  [ -f "$2/output.md" ] && [ ! -L "$2/output.md" ] || return 0   # one_line reads no link: nothing to compare with
  grep -q '[^ ]' <<<"$3" || return 0   # no line of this run in the plan: another check says so
  ends="$(last_questions "$2/output.md")"; asks="$(head -n 1 <<<"$ends" | cut -f 3-)"
  if grep -qiE '^[ \t]*no questions?\.?[ \t]*$' <<<"$3"; then   # "no question: <why>" is the evaluator's own reading of it
    [ -n "$asks" ] || return 0
    echo "Questions of $1: \"no question\", but its answer ends with one. Record what it asked and what happened: \"$asks\" — run ended (or — \"<the reply you sent>\"). Only if that line asks the user nothing: no question: <why>"
    return 1
  fi
  ! one_session "$2" || one=1
  IFS=$'\t' read -r kind q <<<"$(log_problem "$2" "$3" "$ends" "$one")"
  record="Record only what the run asked, word for word, or: no question"; [ -z "$asks" ] || record="Its answer ends with this question; record it: \"$asks\" — run ended"
  case "$kind" in
    form) echo "Questions of $1: \"$q\" is no complete entry. Write each question as \"<question>\" — \"<the reply you sent>\", the reply in quotation marks, or \"<question>\" — run ended" ;;
    replied) echo "Questions of $1: \"$q\" has a reply, but its answer ends with that question, so nothing was sent after it. Record: \"$q\" — run ended. An answer that was in the prompt from the start is not a reply. If you did send one, output.md must hold the run's last answer" ;;
    prompt) echo "Questions of $1: the run did not ask \"$q\": that is text of its prompt. $record" ;;
    unasked) echo "Questions of $1: the run did not ask \"$q\": it wrote that text nowhere (the output of a command is not its own words). $record" ;;
    session) echo "Questions of $1: \"$q\" has a reply, but \"isolate.sh exec\" ran one session, which ended with this answer, so no reply was sent. Record each question as \"<question>\" — run ended. An answer that was in the prompt from the start is not a reply" ;;
    open) echo "Questions of $1: a question that ends its answer is missing. Add: \"$q\" — run ended" ;;
    *) return 0 ;;
  esac
  return 1
}
if [ "${1:-}" = --question ]; then
  if [ $# -lt 3 ] || [ $# -gt 4 ] || [ ! -d "$2" ] || { [ $# = 4 ] && [ "$4" != one-session ]; }; then echo 'usage: report-evidence.sh --question <run or evidence folder> <questions text> [one-session]' >&2; exit 64; fi
  question_problem "this run" "$2" "$3" "${4:+1}"; exit
fi

# What the files of a run show about the run itself. Each prints nothing when they do not show it: the evaluator decides then.
run_tokens() { # the total an agent's trace ends with
  awk 'tolower($0) ~ /^tokens used/ { v = $0; gsub(/[^0-9]/, "", v); if (v == "") { getline v; gsub(/[^0-9]/, "", v) } t = v } END { if (t != "") print t }' "$1/stderr.txt" 2>/dev/null
}
# "yes" when a command of the trace names SKILL.md and its output holds the "name:" line of skill $2; "no" when the trace is
# complete and no command came near the skill. A trace is a list of blocks, each under its own marker line (Codex); under
# "exec" come the command, a line with its result, and its output. The prompt and the agent's own words are not commands.
run_loaded() {
  [ -f "$1/stderr.txt" ] || return 0
  NAME="$2" LC_ALL=C awk '
    function near(s) { return index(s, "SKILL") || index(s, name) || index(s, "skill/") }
    BEGIN { name = ENVIRON["NAME"] }
    /^(user|codex|thinking|exec|tokens used)\r?$/ { if (at == "command") unsure = 1; at = ($1 == "exec") ? "command" : ""; cmd = ""; if ($1 == "tokens") complete = 1; next }
    at == "command" && /^ (succeeded|exited|failed|declined|timed out)/ { at = "output"; if (near(cmd)) unsure = 1; next }
    at == "command" { cmd = cmd "\n" $0; next }
    at == "output" {
      line = $0; gsub(/["\r]|\047/, "", line); sub(/^[ \t]*([0-9]+[:\t ]*)?/, "", line); sub(/[ \t]+$/, "", line)
      if (line != "name: " name) next
      if (match(cmd, /[^ \n\t"`|;&()\047]*SKILL\.md/)) { print "yes: the trace shows `" substr(cmd, RSTART, RLENGTH) "` read"; found = 1; exit }
      unsure = 1
    }
    END { if (!found && complete && !unsure) print "no" }' "$1/stderr.txt"
}
run_limits() { # why a run cannot have full confidence, whatever it did
  ! grep -qs '^If you need to ask me something:' "$1/prompt.md" || echo "the case's answers were added to its prompt"
  ! grep -qs '^made by: self' "$1/made-by.txt" || echo "the evaluator played this run itself"
}
if [ "${1:-}" = --trace ]; then
  if [ $# != 3 ] || [ ! -d "$2" ] || [ -z "$3" ]; then echo 'usage: report-evidence.sh --trace <evidence folder> <skill name>' >&2; exit 64; fi
  run_tokens "$2" | sed 's/^/tokens: /'; run_loaded "$2" "$3" | sed 's/^/loaded: /'; run_limits "$2" | sed 's/^/limited: /'; exit
fi

# One graded section on its own, before there is a report: quick.sh checks its quotes right after grading. The arguments
# say which run it is, so the whole file counts, whatever headings the agent left out or changed.
if [ "${1:-}" = --quotes ]; then
  if [ $# != 5 ] || [ ! -f "$2" ]; then echo 'usage: report-evidence.sh --quotes <section file> <case number> <with|without> <evidence folder>' >&2; exit 64; fi
  rep="$2"; bad=0; section=1; report_quotes "Case $3, $4 skill" "$5" "$3" "$4" - "$5"; report_marks "Case $3, $4 skill" "$3" "$4" - "$5"; [ "$bad" = 0 ]; exit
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

diagnostics_cell() { # <case number> <arm> <repeat or -> <column>: that cell of the run's row; nothing when there is no such row
  sed 's/\\|/\x01/g' "$rep" | awk -F'|' -v run="Case $1, $2 skill" -v rep="$3" -v col="$4" '
    function t(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
    /^## / { on = ($0 ~ /^## Diagnostics/) }
    on && /^\|/ {
      name = t($2); sub(/ \([a-z]+\)$/, "", name); if (name != run) next
      loaded = t($3); r = "-"; if (match(loaded, / · r[0-9]+$/)) { r = substr(loaded, RSTART); gsub(/[^0-9]/, "", r); loaded = substr(loaded, 1, RSTART - 1) }
      if (r == rep) { print (col == 3 ? loaded : t($col)); exit }
    }'
}
diagnostics_problems() { # <name> <folder> <case number> <arm> <repeat or -> <folder of the regrade or ->
  local cell shown
  cell="$(diagnostics_cell "$3" "$4" "$5" 3)"; shown="$(run_loaded "$2" "$(basename "$(dirname "$(dirname "$(cd "$2" && pwd -P)")")")")"
  if [ -n "$cell" ] && [[ "$shown" == yes* ]] && [[ "$cell" != [Yy]es* ]]; then echo "Skill loaded of $1: the cell says \"$cell\", but ${shown#yes: }"; fi
  # An agent could load a skill in a way the trace does not show; then the cell says that, not "yes".
  if [ "$shown" = no ] && [[ "$cell" == [Yy]es* ]]; then echo "Skill loaded of $1: the cell says \"$cell\", but no command of its trace came near the skill (its prompt names the path; that is no read). Write: no. Only if something else shows that it was loaded: not measurable: <how you know>"; fi
  [ "$6" = - ] || return 0   # the tokens of a regraded run belong to its own report
  cell="$(diagnostics_cell "$3" "$4" "$5" 4)"; shown="$(run_tokens "$2")"
  if [ -n "$cell" ] && [ -n "$shown" ] && [ "$(grep -oE '[0-9][0-9., ]*' <<<"$cell" | head -n 1 | tr -cd 0-9)" != "$shown" ]; then echo "Tokens of $1: the cell says \"$cell\", its trace says $shown"; fi
}

in_git=0; git rev-parse --is-inside-work-tree >/dev/null 2>&1 && in_git=1
while IFS= read -r arm_key; do
  read -r id arm <<<"$arm_key"
  n="$(grep -c "^run $id $arm " <<<"$graded")"
  while read -r _ _ _ r dir; do
    from="$dir"; name="Case $id, $arm skill"; label="case-$id-$arm"; need_check=0; [ "$r" = - ] || { name="$name · r$r"; label="$label-r$r"; }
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
    while IFS= read -r q; do [ -z "$q" ] || unverified+=("$name: $q"); done <<<"$(run_limits "$dir")"
    q="$(diagnostics_problems "$name" "$dir" "$id" "$arm" "$r" "$from")"; [ -z "$q" ] || { printf '%s\n' "$q"; bad=1; }
    if [ "$n" = 1 ]; then pick=-; else pick="${r/#-/1}"; fi
    report_quotes "$name" "$dir" "$id" "$arm" "$pick" "$dir"; report_marks "$name" "$id" "$arm" "$pick" "$dir"
  done < <(grep "^run $id $arm " <<<"$graded")
done < <(sed -n 's/^run \([0-9]*\) \([a-z]*\) .*/\1 \2/p' <<<"$graded" | sort -u)

if [ ${#unverified[@]} -gt 0 ]; then
  printf 'note: %s\n' "${unverified[@]}"
  if grep -qiE '^- \*\*Confidence:\*\* *full' "$rep"; then
    echo "Confidence is full, but the notes above limit it: write limited and the reason"; bad=1
  fi
fi
[ "$bad" = 0 ]
