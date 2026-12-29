#!/usr/bin/env bash
# The form of a skill-improvement reply, and the check of a filled-in one before it is sent (Output in SKILL.md).
# Reads the reply from standard input and, for quoted instructions, the text files and scripts that it names, only inside the
# current folder and never one whose name says that it may hold a secret. Writes nothing, no network.
# Needs bash, coreutils (realpath, sort) and awk.

set -u -o pipefail
export LC_ALL=C.UTF-8

usage() {
  cat <<'EOT'
reply-check.sh --draft <kind>        print the form
reply-check.sh <kind> < reply.txt    check a filled-in form; run it from the repository root
  proposal   a diagnosis or a proposed change, also when the user wants only the diagnosis or a plan for the skill
  checks     which comparison to run for a change (Full, affected, regrade), when the runs are the question
  edited     an approved edit was made and no comparison was run
  One line for each label; a value may go on in the lines below it. List marks, bold and backticks are allowed. A line that does
  not apply says "none, because <why>". Refuses: a label that is missing, repeated, empty or still holds a <placeholder>; an
  instruction that is not at the file and line named (a Markdown file, script or configuration file inside the current folder;
  a quote under 8 characters must be the whole line); and the omissions that each message explains.
  Not checked: whether a line is true. An accepted reply is not the user's approval.
Exit: 0 accepted, 1 refused (every problem is listed), 64 usage.
EOT
}

draft() {
  case "$1" in
    proposal) cat <<'EOT'
**Evidence:** <reports, cases and runs that you read>. Not checked: <what you could not check, or nothing>
**Criterion:** <the exact failed criterion in quotation marks, with each report where it failed; or: none: no failed criterion supports this change>
**Observed:** <the final result, quoted exactly, with its event; and any draft or rejected write that must not be taken for it>
**Grade:** <for each failed criterion, compared with the final result: stands, because ...; or: wrong for "the criterion", because ...: regrade it from the saved run, keep the original grade and the criterion. No grade: none, because ...>
**Instruction:** <missing, wrong, skipped or requested>: <file:line "the exact text now"; for missing: the source file:line "the rule", or the step that no file has; and the case that lets it pass>
**Cause:** <confirmed or likely>, seen in <N> of <M> runs: <what explains the result>. Told apart by: <the check that separates this cause from another, such as matched repeats, or a trial that changes only this instruction>
**Change:** <each file, the exact new text and the version; or: none yet, because ...>
**Script:** <none, because ...; or: the path under scripts/; stops <which step> until <what>; test: a success and a refusal; replaces file:line "the text it makes needless"; agent decides ...; user decides ...>
**Could break:** <the working behavior at risk>
**New input:** <a request with other names that no case has, in quotation marks> expects <the exact result>
**Boundary input:** <a request where the rule must not apply, in quotation marks> expects <the exact result>
**Checks:** <each case with its reason: repro, changed or sentinel>; run by <whom>
**Question:** <the one question for the user, such as: May I apply this change? Or: none, because the user asked only for a diagnosis or plan>
EOT
      ;;
    checks) cat <<'EOT'
**Option:** <what changes, and what stays the same>
**Plan:** <regrade, affected, full, with-skill-only or failures-only>
**Cases:** <each case and arm with its reason word: repro, changed or sentinel; for regrade: which saved answers, of both arms; a near miss has no control, so say that>
**If that cannot decide:** <for regrade: a fresh run of the arm whose saved answer does not show it; else what to run next>
(repeat the four lines above for each option; the lines below stand once)
**Baseline:** assumed to qualify, not verified: <how it is checked first, such as quick-baseline>
**Controls:** reused only when <case-change or unchanged shows that prompt, answers, fixtures and staging are the same>; otherwise fresh
**Not measured:** <each case that no run covers, by number, and which of them is the near miss>
**Limit:** not a release check; <what needs a Full run>
**Run by:** <whom>
EOT
      ;;
    edited) cat <<'EOT'
**Edited:** <each file with the change, and the version from ... to ...>
**Validation:** <the output of skills-ref validate, or why it was not run>
**Status:** edited, behavior not verified
**Old report:** <file>: <diagnosis only, not a baseline, because ... is missing to compare with it; or: the baseline, quick-baseline printed "baseline: ok ...">
**Starting version:** <commit:path or the copy that holds it>
**To compare:** <without a baseline: a fresh Full run of the starting version, then the same run of the new one; with one: the plan of the new version against it, such as affected; same agent, model and settings>; run by <whom>
**To undo:** <the command or the exact lines>
EOT
      ;;
  esac
}

case "${1-}" in -h|--help) usage; exit 0 ;; esac
show=0; [ "${1-}" = --draft ] && { show=1; shift; }
[ $# = 1 ] || { usage >&2; exit 64; }
case "$1" in proposal|checks|edited) kind="$1" ;; *) usage >&2; exit 64 ;; esac
if [ "$show" = 1 ]; then
  draft "$kind"
  echo "---- fill in every <...>, then: reply-check.sh $kind <<'REPLY' ... REPLY. Send what it accepts, not this form."
  exit 0
fi

# The names of references/git-reading.md, "Files that may hold secrets": such a file is never read.
may_hold_secret() {
  local n="${1##*/}"; n="${n,,}"
  case "$n" in
    .env.example|.env.sample|.env.template) return 1 ;;
    .env|.env.*|id_rsa*|*.pem|*.key|*credential*|*secret*) return 0 ;;
  esac
  return 1
}

# state_of <file>: may the check read it? The real place counts, so that ".." and links do not lead out of the folder.
root="$(pwd -P)"; root="${root%/}"
state_of() {
  local real
  real="$(realpath -m -- "$1" 2>/dev/null)" || { echo missing; return; }
  if may_hold_secret "$1" || may_hold_secret "$real"; then echo secret
  else case "$real" in "$root"/*) [ -f "$real" ] && echo ok || echo missing ;; *) echo outside ;; esac; fi
}

# check refs: print the files that the reply quotes, read none of them. check all: the check itself; FILES says what may be read.
check() {
awk -v kind="$kind" -v mode="$1" '
  BEGIN {
    REF = "[^][ ()<>\"\047,;]+\\.(md|txt|sh|bash|py|js|mjs|ts|rb|pl|json|yaml|yml|toml)(:|#L)[0-9]+"
    rows = split(ENVIRON["FILES"], row, "\n")
    for (i = 1; i <= rows; i++) { at = index(row[i], "\t"); state[substr(row[i], at + 1)] = substr(row[i], 1, at - 1) }
  }
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function bad(msg) { if (mode == "all") print "refused: " msg; errors++ }
  # The label at the start of a line, or "". rest gets the text after it.
  function label_of(s,   i) {
    sub(/^[ \t]*([-*+][ \t]+)?/, "", s); gsub(/\*\*/, "", s)
    for (i = 1; i <= nl; i++) if (tolower(substr(s, 1, length(label[i]) + 1)) == tolower(label[i]) ":") { rest = trim(substr(s, length(label[i]) + 2)); return label[i] }
    return ""
  }
  function empty(s) { s = tolower(s); gsub(/[^a-z0-9\200-\377]/, "", s); return s == "" || s ~ /^(tbd|todo|unknown|na)$/ }
  function low(name) { return tolower(value[name]) }
  function none(name,   v) { v = low(name); return v ~ /^["\047]*none([^a-z]|$)/ }
  # "none" with its reason: true, and a problem when the reason is missing.
  function excused(name,   v, at) {
    if (!none(name)) return 0
    v = low(name); at = index(v, "because ")
    if (!at || empty(substr(v, at + 8))) bad(name ": say why: \"none, because <why>\"")
    return 1
  }
  function after(s, mark,   at) { at = index(tolower(s), mark); return at ? substr(s, at + length(mark)) : "" }
  # Quotation marks, backticks, bold and spacing do not count when a quote is compared.
  function plain(s) { gsub(/“|”/, "\"", s); gsub(/‘|’/, "\047", s); gsub(/[`*\r]/, "", s); gsub(/[ \t]+/, " ", s); return trim(s) }
  function load(f,   n, l) {
    if (mode == "refs") { print f; return 0 }
    if (state[f] != "ok") return 0
    if (f in lines) return lines[f]
    n = 0; while ((getline l < f) > 0) text[f, ++n] = plain(l); close(f); return lines[f] = n
  }
  # Is q in line k? A short text could be anywhere, so it must be the whole line, without its list mark.
  function holds(f, k, q,   s) { s = text[f, k]; if (length(q) >= 8) return index(s, q); if (s == q) return 1; sub(/^([-+#]+|[0-9]+[.)])[ ]+/, "", s); return s == q }
  # Does the quotation mark at cut end the quote? Not when it opens another one (a space before it, or text right after it), and
  # not while a mark inside the quote has no partner: a changed word behind it would go unnoticed.
  function closes(s, cut,   inner, rest) {
    inner = substr(s, 1, cut - 1); rest = trim(substr(s, cut + 1))
    if (rest != "" && (substr(s, cut - 1, 1) == " " || substr(s, cut + 1) !~ /^([].,;:)!?}]*[ ]|[].,;:)!?}]+$|—|–)/)) return 0
    return gsub(/"/, "", inner) % 2 == 0
  }
  # Every <file>:<line> "<text>" in s: is the text there? Counts the good ones in quoted.
  function quotes(name, s,   ref, f, a, b, marks, p, q, i, k, body, cut, found, where, first) {
    s = plain(s); quoted = 0
    while (match(s, REF "(-L?[0-9]+)?")) {
      ref = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
      f = ref; sub(/(:|#L)[0-9]+(-L?[0-9]+)?$/, "", f); a = substr(ref, length(f) + 1); gsub(/[^0-9-]/, "", a)
      split(a, p, "-"); a = p[1] + 0; b = p[2] + 0; if (b < a) b = a
      # The quote belongs to this place when it comes before the next one.
      body = s; if (match(body, REF)) body = substr(body, 1, RSTART - 1)
      i = index(body, "\""); if (!i) continue
      body = substr(body, i + 1)
      if (!load(f)) {
        if (state[f] == "secret") bad(name ": " f " is not read, because its name says that it may hold a secret; ask the user about it instead of quoting it")
        else if (state[f] == "outside") bad(name ": " f " is outside this folder and is not read; run the check from the folder that holds the files you quote")
        else bad(name ": cannot read " f "; name the path from the repository root")
        continue
      }
      found = 0; where = ""; first = ""; marks = body
      # An odd number of marks, with the opening one: one of them has no partner, and nobody can tell where the quote ends.
      for (cut = gsub(/"/, "", marks) % 2 ? length(body) : 0; cut > 0 && !found; cut--) {
        if (substr(body, cut, 1) != "\"" || !closes(body, cut)) continue
        q = trim(substr(body, 1, cut - 1)); if (q == "") continue
        first = q
        for (k = a; k <= b && k <= lines[f]; k++) if (holds(f, k, q)) found = 1
        if (!found && where == "") for (k = 1; k <= lines[f]; k++) if (holds(f, k, q)) { where = k; break }
      }
      if (found) quoted++
      else if (first == "") bad(name ": the quote after " ref " has no end, or a quotation mark in it has no partner; quote a part of the line where they pair")
      else bad(name ": " ref " does not say \"" first "\"" (where != "" ? "; line " where " does" : length(first) < 8 ? "; a quote this short must be the whole line" : "; copy the text exactly, without \"...\""))
    }
  }
  function need(name, s, re, msg) { if (s !~ re) bad(name ": " msg) }

  # The form comes first: its labels and placeholders.
  FNR == NR {
    if (match($0, /^\*\*[^*]+:\*\*/)) {
      l = substr($0, 3, RLENGTH - 5); label[++nl] = l; s = $0
      while (match(s, /<[^<>]+>/)) { hole[l, ++holes[l]] = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH) }
    }
    next
  }
  {
    if (mode == "all") print
    if ((l = label_of($0)) != "") {
      if (kind == "checks" && l == "Option") block++
      key = l; if (kind == "checks" && l ~ /^(Option|Plan|Cases|If that cannot decide)$/) key = l (block > 1 ? " " block : "")
      if (key in value) twice[key] = 1; else value[key] = rest
      current = key
    } else if (current != "" && trim($0) != "") value[current] = trim(value[current] " " trim($0))
  }
  function present(name, l,   i) {
    if (!(name in value)) { bad("no line \"" l ":\"" (name == l ? "" : " for option " substr(name, length(l) + 2))); return 0 }
    if (name in twice) { bad("more than one line \"" l ":\""); return 0 }
    for (i = 1; i <= holes[l]; i++) if (index(value[name], hole[l, i])) { bad(name ": still holds the placeholder " hole[l, i]); return 0 }
    if (empty(value[name])) { bad(name ": has no value"); return 0 }
    return 1
  }
  function proposal(   v, w, runs, i, n, name, has_script) {
    if (ok["Evidence"] && empty(after(value["Evidence"], "not checked:"))) bad("Evidence: end it with \"Not checked: <what you could not check, or nothing>\"")
    if (ok["Criterion"]) {
      if (none("Criterion")) need("Criterion", low("Criterion"), "no failed criterion supports this change", "write \"none: no failed criterion supports this change\"; the user must read that before an edit")
      else need("Criterion", plain(value["Criterion"]), "\"[^\"]+\"", "quote the failed criterion exactly, in quotation marks, or write \"none: no failed criterion supports this change\"")
    }
    if (ok["Grade"] && !excused("Grade")) {
      v = low("Grade")
      if (v !~ /(^|[^a-z])(wrong|stands?)([^a-z]|$)/) bad("Grade: say \"stands, because ...\" or \"wrong for <criterion>, because ...\" for each failed criterion, or \"none, because ...\"")
      else if (v !~ /because /) bad("Grade: say why: compare the final result with the criterion")
      if (v ~ /(^|[^a-z])wrong([^a-z]|$)/ && (v !~ /regrade/ || v !~ /keep/)) bad("Grade: for a wrong grade say to regrade it from the saved run and to keep the original grade and the criterion")
    }
    if (ok["Instruction"]) {
      w = low("Instruction"); gsub(/[`"\047]/, "", w)
      if (!match(w, /^(missing|wrong|skipped|requested)/)) bad("Instruction: begin with missing, wrong, skipped or requested")
      else {
        w = substr(w, 1, RLENGTH); n = errors; quotes("Instruction", value["Instruction"])
        if (w != "missing" && !quoted && errors == n) bad("Instruction: quote the text as it stands now: <file>:<line> \"<the exact text>\"")
      }
    }
    runs = -1
    if (ok["Cause"] && !excused("Cause")) {
      v = low("Cause")
      need("Cause", v, "^[\"\047]*(confirmed|likely)", "begin with \"confirmed\" or \"likely\"")
      if (match(v, /[0-9]+ of (the )?[0-9]+/)) { runs = substr(v, RSTART) + 0 } else bad("Cause: say in how many runs it was seen: \"seen in 1 of 1 runs\"")
      if (empty(after(value["Cause"], "told apart by:"))) bad("Cause: end it with \"Told apart by: <the check that separates this cause from another>\"")
    }
    has_script = 0
    if (ok["Script"] && !excused("Script")) {
      has_script = 1; v = low("Script")
      need("Script", v, "scripts\\/[a-z0-9_.-]+", "name its path under scripts/, or write \"none, because <why>\"")
      need("Script", v, "stops ", "say which step it stops, and until what is there")
      if (v !~ /test/ || v !~ /success/ || v !~ /refus/) bad("Script: name its test, with a success and a refusal")
      if (!index(v, "replaces ")) bad("Script: say which text it makes needless: \"replaces <file>:<line> \"<the text>\"\"")
      else { n = errors; quotes("Script", after(value["Script"], "replaces ")); if (!quoted && errors == n) bad("Script: quote the text that it replaces: \"replaces <file>:<line> \"<the text>\"\"") }
      need("Script", v, "agent decides", "say what stays a judgment: \"agent decides <...>\"")
      need("Script", v, "user decides", "say what stays with the user: \"user decides <...>\", such as an approval")
    }
    if (ok["Change"] && none("Change")) excused("Change")
    else if (ok["Change"] && w == "skipped" && runs >= 0 && runs < 2 && !has_script) bad("Change: the instruction is there and was skipped in one run, so another sentence repeats it. Write \"none yet, because ...\" with the check that would tell, or propose a script when that one miss did harm")
    if (ok["Script"] && !has_script && w == "skipped" && runs > 1 && low("Script") !~ /judg|script exists|already/) bad("Script: the same clear step was skipped in " runs " runs; propose the script that holds it, or say \"none, because the step is a judgment: ...\"")
    for (i = 1; i <= 2; i++) {
      name = i == 1 ? "New input" : "Boundary input"
      if (ok[name] && !excused(name) && (!match(low(name), /[^a-z]expects?[^a-z]/) || empty(substr(value[name], 1, RSTART)) || empty(substr(value[name], RSTART + RLENGTH)))) bad(name ": write it as \"<the request, with its names>\" expects <the exact result>")
    }
    if (ok["Checks"] && !excused("Checks")) { need("Checks", low("Checks"), "case[s]? [0-9]", "name the cases by number, each with its reason"); need("Checks", low("Checks"), "run by|runs? (it|them)", "say who runs them: \"run by <whom>\"") }
    if (ok["Question"] && !excused("Question")) need("Question", value["Question"], "[?]", "ask one question that ends in \"?\", or write \"none, because <why>\"")
  }
  function checks(   i, s, v, p, quick) {
    for (i = 1; i <= (block ? block : 1); i++) {
      s = i > 1 ? " " i : ""; if (!ok["Plan" s]) continue
      p = low("Plan" s); gsub(/[`"\047]/, "", p); v = low("Cases" s)
      if (!match(p, /^(regrade|affected|full|with-skill-only|failures-only)/)) { bad("Plan" s ": begin with regrade, affected, full, with-skill-only or failures-only"); continue }
      p = substr(p, 1, RLENGTH); if (p != "full") quick = 1
      if (ok["Cases" s] && v !~ /case[s]? [0-9]/ && p != "full") bad("Cases" s ": name the cases by number")
      if (ok["Cases" s] && p == "regrade" && v !~ /both|with(-| the )?skill.*without|near miss|no control/) bad("Cases" s ": a changed criterion is regraded in both arms; name the saved answers of both, or say that the case is a near miss without a control")
      if (ok["If that cannot decide" s] && p == "regrade" && low("If that cannot decide" s) !~ /fresh|new run|run again|re-?run/) bad("If that cannot decide" s ": when a saved answer does not show the criterion, that arm needs a fresh run")
      if (ok["Cases" s] && p == "affected") {
        if (v !~ /repro|changed/) bad("Cases" s ": give each case its reason word; the failing case is \"repro\", an edited one \"changed\"")
        if (v !~ /sentinel/) bad("Cases" s ": name the first other should-trigger case as \"sentinel\", or say \"no sentinel, because <why>\"")
      }
    }
    if (ok["Baseline"] && !excused("Baseline")) need("Baseline", low("Baseline"), "assum", "it is an assumption until it is checked: \"assumed to qualify, not verified: <how it is checked first>\"")
    if (ok["Controls"] && !excused("Controls")) need("Controls", low("Controls"), "only (when|if|after)", "say on what condition they are reused: \"reused only when ...; otherwise fresh\"")
    if (ok["Not measured"] && !excused("Not measured")) need("Not measured", low("Not measured"), "case[s]? [0-9]", "name each case that no run covers, by number")
    if (ok["Limit"] && quick && low("Limit") !~ /not (a|for) release|no release/) bad("Limit: say that this is \"not a release check\"")
  }
  function edited(   v, baseline) {
    if (ok["Status"]) need("Status", low("Status"), "^edited, behavior not verified", "write exactly \"edited, behavior not verified\"")
    if (ok["Old report"] && !excused("Old report")) {
      v = low("Old report"); baseline = v ~ /baseline: ok/
      if (!baseline && v !~ /not a baseline/) bad("Old report: say that it is \"not a baseline\", or quote the \"baseline: ok ...\" that quick-baseline printed for it")
      else if (!baseline) need("Old report", v, "because ", "say why it cannot be compared with")
    }
    if (ok["To compare"]) {
      v = low("To compare")
      if (baseline) need("To compare", v, "affected|with-skill-only|full", "name the plan that compares with the baseline: affected, with-skill-only or Full")
      else { need("To compare", v, "fresh", "the starting version needs a fresh run; the old report is no baseline"); need("To compare", v, "starting version", "say that the starting version is run too") }
      need("To compare", v, "run by", "say who runs it: \"run by <whom>\"")
    }
  }
  END {
    for (i = 1; i <= nl; i++) {
      l = label[i]; ok[l] = present(l, l)
      if (kind == "checks" && l ~ /^(Option|Plan|Cases|If that cannot decide)$/) for (j = 2; j <= block; j++) ok[l " " j] = present(l " " j, l)
    }
    if (kind == "proposal") proposal(); else if (kind == "checks") checks(); else edited()
    if (mode == "refs") exit 0
    if (errors) { print "reply: refused, " errors " problem(s). Go back to the files for each one, correct it and run this again; never change a fact to pass."; exit 1 }
    print "reply: ok. Send exactly the lines above, without this one, then end your turn."
    if (kind == "proposal" && value["Question"] ~ /[?]/) {
      print "It is not the approval: edit nothing before the user answers."
      print "After the yes: make only this edit. When no comparison is run, also when the user will run it, the reply is a form too: reply-check.sh --draft edited"
    }
  }' <(draft "$kind") - <<<"$reply"
}

reply="$(cat)"
FILES="$(check refs | sort -u | while IFS= read -r f; do printf '%s\t%s\n' "$(state_of "$f")" "$f"; done)"
export FILES
check all
