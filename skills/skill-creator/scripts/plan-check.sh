#!/usr/bin/env bash
# Check the plan for a new skill (skill-creator Step 2) or for a change in an existing one (Step 1, Extend) before it is shown
# to the user. Reads the plan from standard input and prints it back.
# Reads no other file, writes nothing, never uses the network. Needs bash, coreutils (cat) and awk.

set -u -o pipefail
export LC_ALL=C.UTF-8

usage() {
  cat <<'EOT'
plan-check.sh < plan.txt
  One line for each label; a value may go on in the lines below it, and list marks, bold and backticks are allowed.
  A new skill:
    Mode: Create, because <why nothing existing can be adopted, configured or extended>
    Source skill: <path or URL> cannot be used as it is or configured, because <what in it does not fit>
    Skill: <path of SKILL.md>, from <the user's words>
    Cases: <path of cases.md>, from <the user's words, or "isolate.sh paths">
    Other files: <each script, test or fixture with its path, or "none">
    Driver: progress is kept in <path>; its test refuses <step> while any one of these is missing: <list>
    Used when: <requests>. Produces: <output>.
    Stops for the user's yes before: <steps, or "nothing">
  "Source skill: none" when the new skill is not built from an existing one. "Searched:" may stand among the lines; it is not checked.
  A change in an existing skill, where it stands:
    Mode: Extend, because <what the existing skill already does and what it lacks>
    Searched: <what you searched>. Not searched: <what you did not search, or "nothing">
    Change: <the exact rule or step, as it will stand in the skill, and its section>
    Version: <version now> to <higher version>
    Files: <each file you will edit or add, with its path>
  Version is metadata.version of that skill: numbers such as 0.1.0 to 0.1.1, or "none to 0.1.0" when it has none yet.
  With a script under Files, add the Driver line of a new skill; with a driver, add its Stops line too (any Stops line is checked).
  Refuses: a label that is missing, repeated, empty, still a placeholder or of the other form; a mode other than Create and
  Extend (no other mode has a plan), or one without a reason; Files without the SKILL.md of the skill; a new
  version that is not higher than the one now; a source skill without what stands in its way; a path without its source; a folder in place of its files; a script (a file in scripts/, or a
  program outside tests/) without a test of its own name in tests/, such as tests/skills/x/check.test.sh for
  skills/x/scripts/check.sh. With a script listed, Driver is required: it names the path of the state file, the step that its
  test refuses and everything that step needs ("only <it>" when that is one thing; things are counted at commas, semicolons,
  "and" and "or", up to the end of the sentence), or says "none, because <why>".
  With a driver, "nothing" under Stops needs its reason too: "nothing, because <why>".
  Not checked: whether a line is true or complete. An accepted plan is not the user's approval to write or edit.
Exit: 0 accepted, 1 refused (every problem is listed), 64 usage.
EOT
}

case "${1-}" in -h|--help) usage; exit 0 ;; esac
[ $# -eq 0 ] || { usage >&2; exit 64; }

awk '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function bad(msg) { print "refused: " msg; errors++ }
  # The label at the start of a line, or "".
  function label_of(s,   i) {
    for (i = 1; i <= nl; i++) if (substr(s, 1, length(label[i]) + 1) == label[i] ":") return label[i]
    return ""
  }
  function start(name, text) { if (name in value) twice[name] = 1; else value[name] = trim(text); current = name }
  # Nothing is left of the text once spaces, quotes and punctuation are gone, or only a word that stands for nothing.
  function empty(s) {
    s = tolower(s); gsub(/[ \t.,;:?!"\047()-]/, "", s)
    return s == "" || s ~ /^(tbd|todo|unknown|na|n\/a|tobedecided|notknown|notdecided)$/   # mawk misreads an empty branch in ( )
  }
  # Lower case, without the quotes and spaces around it: "none" and none are the same answer.
  function bare(s) { s = tolower(s); sub(/^[ \t"\047]+/, "", s); return s }
  function reason(s,   at) { at = index(s, "because "); return at && !empty(substr(s, at + 8)) }
  # Is there a usable value? Says what is wrong when there is not.
  function filled(name,   v, i) {
    if (!(name in value)) { bad("no line \"" name ":\""); return 0 }
    if (name in twice) { bad("more than one line \"" name ":\""); return 0 }
    v = value[name]
    # The text of a rule may hold placeholders of its own, such as <path>.
    for (i = 1; i <= nh; i++) if (index(v, hole[i]) && (name != "Change" || hole[i] == "<the exact rule")) { bad(name ": still holds the placeholder \"" hole[i] "...\""); return 0 }
    if (empty(v)) { bad(name ": has no value; if only the user can give it, ask first"); return 0 }
    return 1
  }
  function check_mode(   v) {
    v = bare(value["Mode"])
    if (v !~ /^(create|extend)([^a-z]|$)/) bad("Mode: a plan has the mode Create (a new skill) or Extend (a change in an existing one), not \"" value["Mode"] "\"; for any other mode go back to Step 1")
    else if (reason(v)) return
    else if (extend) bad("Mode: say what the existing skill already does and what it lacks: \"Extend, because <why>\"")
    else bad("Mode: say why no existing skill can be adopted, configured or extended: \"Create, because <why>\"")
  }
  # The labels of the other form that the plan uses, in one problem.
  function check_form(names, owner, advice,   i, n, other, found) {
    n = split(names, other, "|")
    for (i = 1; i <= n; i++) if (other[i] in value) found = found (found == "" ? "" : ", ") "\"" other[i] ":\""
    if (found != "") bad(found " belongs to the plan of " owner "; " advice)
  }
  function check_searched(   low, at) {
    low = tolower(value["Searched"]); at = index(low, "not searched:")
    if (!at || empty(substr(low, 1, at - 1)) || empty(substr(low, at + 13))) bad("Searched: write it as \"<what you searched>. Not searched: <what you did not search, or \"nothing\">\"")
  }
  function check_source(   low, at) {
    if (bare(value["Source skill"]) ~ /^none([^a-z]|$)/) return
    low = tolower(value["Source skill"]); sub(/can not be used/, "cannot be used", low); at = index(low, "cannot be used as it is or configured")
    if (!at || !reason(substr(low, at))) bad("Source skill: write it as \"<path or URL> cannot be used as it is or configured, because <the step, dependency or rule in it that does not fit>\", or \"none\" when the new skill is not built from an existing one")
    else if (empty(substr(low, 1, at - 1))) bad("Source skill: names no skill")
    else built = 1
  }
  # A version as one word, without quotes, "v" and the mark after it; "" when it is none.
  function version(w) { gsub(/["\047()]/, "", w); sub(/[.,;:]+$/, "", w); sub(/^v/, "", w); return w ~ /^[0-9]+(\.[0-9]+)*(-[0-9a-z.-]+)?$/ ? w : "" }
  # Is b higher than a? Numbers count part by part, so 0.10.0 is higher than 0.9.0; 1.0.0-beta comes before 1.0.0.
  function higher(a, b,   x, y, i, n, m) {
    n = split(a, x, /[.-]/); m = split(b, y, /[.-]/)
    for (i = 1; (i <= n && x[i] ~ /^[0-9]+$/) || (i <= m && y[i] ~ /^[0-9]+$/); i++) { if (y[i] + 0 > x[i] + 0) return 1; if (y[i] + 0 < x[i] + 0) return 0 }
    return index(a, "-") && a != b
  }
  function check_version(   v, w, old, new) {
    v = bare(value["Version"]); gsub(/->|→/, " to ", v); sub(/^from[ \t]+/, "", v); split(v, w, /[ \t]+/)
    old = w[1] ~ /^none["\047]*$/ ? "none" : version(w[1]); new = version(w[3])
    if (old == "" || w[2] != "to" || new == "") bad("Version: write it as \"<metadata.version now> to <a higher one>\", such as 0.1.0 to 0.1.1, or \"none to 0.1.0\" when the skill has none yet")
    else if (old != "none" && !higher(old, new)) bad("Version: the new version must be higher than the one now, but " new " is not higher than " old)
  }
  # Is there a path to this file? It must end in the file name itself: SKILL.md.bak is another file. The text after it goes to rest.
  function names_path(name, file,   at, before) {
    rest = value[name]
    while ((at = index(rest, "/" file))) {
      before = at > 1 ? substr(rest, at - 1, 1) : " "; rest = substr(rest, at + length(file) + 1)
      if (before ~ /[^ ,;(]/ && rest !~ /^([A-Za-z0-9_\/-]|\.[A-Za-z0-9_])/) return 1
    }
    bad(name ": names no path that ends in /" file); return 0
  }
  function place(name, file) {
    if (!filled(name) || !names_path(name, file)) return
    if (!match(rest, /(^|[^A-Za-z])from[ \t]/) || empty(substr(rest, RSTART + RLENGTH))) bad(name ": does not say where the path comes from; add \", from <the words of the user>\", or ask when the user has not named it")
  }
  # The name of a file without folder and extension; of a test also without its mark, so that check.test.sh, check_test.py
  # and test_check.py all belong to check.sh.
  function stem(p, is_test) {
    sub(/^.*\//, "", p)
    if (is_test && !sub(/[._-]test\.[^.]*$/, "", p)) sub(/^test[_-]/, "", p)
    sub(/\.(sh|bash|py|js|mjs|ts|rb|pl)$/, "", p); gsub(/_/, "-", p)
    return p
  }
  # Counts the scripts under this label, and finds the test of each one.
  function check_files(list,   i, n, p, paths, name, script, tested) {
    n = split(value[list], part, /[ \t,;()"\047]+/)
    for (i = 1; i <= n; i++) {
      p = part[i]; sub(/[.:]+$/, "", p); sub(/^\.\//, "", p)
      if (p !~ /[^\/]\/[^\/]/) continue
      paths++; name = p; sub(/^.*\//, "", name)
      if (name == "") { bad(list ": " p " is a folder; list each file in it with its path"); continue }
      if (p ~ /(^|\/)tests?\// && name ~ /(^test[_-]|[._-]test\.)/) tested[stem(p, 1)] = 1
      else if (p !~ /^(\/.*\/)?tests?\// && (p ~ /(^|\/)scripts\/[^\/]/ || p ~ /\.(sh|bash|py|js|mjs|ts|rb|pl)$/)) script[++scripts] = p
    }
    if (!paths && !extend && bare(value[list]) !~ /^(none|nothing|no other files?)([^a-z]|$)/) bad("Other files: names no path; write each file with its path, or \"none\"")
    for (i = 1; i <= scripts; i++) if (!(stem(script[i], 0) in tested)) bad(list ": no test for " script[i] "; add tests/<skill folder>/" stem(script[i], 0) ".test.sh, with a success and a refusal")
  }
  # The text up to the end of its first sentence: a mark with a space after it, so that a.sha256 and v1.2 end nothing.
  function first_sentence(s,   before) {
    while (match(s, /[.!?]["\047)]*[ \t]/)) {
      before = before substr(s, 1, RSTART); s = substr(s, RSTART + 1)
      if (tolower(before) !~ /(^|[^a-z])(e\.g|i\.e|vs)\.$/) return before
    }
    return before s
  }
  # How many different things a list names; articles, empty items and repeats do not count.
  function count_items(s,   i, n, item, seen, k) {
    n = split(tolower(s), part, /[,;]|[ \t](and|or)[ \t]/)
    for (i = 1; i <= n; i++) {
      item = trim(part[i]); sub(/^(and|or)([ \t]+|$)/, "", item); sub(/^(the|a|an)[ \t]+/, "", item); gsub(/[.:"\047]/, "", item); item = trim(item)
      if (!empty(item) && item != "etc" && !(item in seen)) { seen[item] = 1; k++ }
    }
    return k + 0
  }
  function check_stops(   v) {
    if (!filled("Stops for the user\047s yes before") || !driver) return
    v = bare(value["Stops for the user\047s yes before"])
    if (v ~ /^(nothing|none)([^a-z]|$)/ && !reason(v)) bad("Stops for the user\047s yes before: the plan has a driver; name each step that deletes, overwrites or sends, or write \"nothing, because <why>\"")
  }
  function check_driver(   v, low, a, b, list, n) {
    v = value["Driver"]; low = tolower(v)
    if (bare(v) ~ /^none([^a-z]|$)/) {
      if (!reason(low)) bad("Driver: say why no step depends on an order or on saved state: \"none, because <why>\"")
      return
    }
    driver = 1
    if (!scripts) bad("Driver: there is no script under " (extend ? "Files" : "Other files") " that could be the driver")
    a = index(low, "progress is kept in "); b = index(low, "test refuses ")
    list = index(low, " while any one of these is missing:")
    if (!a || !b || !list || b < a || list < b) {
      bad("Driver: write it as \"progress is kept in <path>; its test refuses <step> while any one of these is missing: <list>\"")
      return
    }
    if (substr(v, a + 20, b - a - 20) !~ /[^ ]*[\/.][^ .;,]/) bad("Driver: names no path for the state file, so the user cannot tell where an interrupted session resumes from")
    step = trim(substr(v, b + 13, list - b - 13)); needs = trim(first_sentence(substr(v, list + 35))); sub(/[.,; ]+$/, "", needs)
    if (step == "") bad("Driver: names no step that the test refuses")
    n = count_items(needs)
    if (!n || tolower(needs) ~ /^only[^a-z]*$/) { bad("Driver: lists nothing that the step needs"); return }
    if (n < 2 && tolower(needs) !~ /^only /) bad("Driver: lists one thing that the step needs (" needs "); add every other record, copy and check, or write \"only " needs "\"")
  }
  BEGIN {
    nl = split("Mode|Searched|Source skill|Skill|Cases|Other files|Driver|Used when|Produces|Stops for the user\047s yes before|Change|Version|Files", label, "|")
    nh = split("<what the existing|<what you searched|<what you did not|<the exact rule|<version now|<higher version|<each file|<why nothing|<why no|<path or URL|<its path|<what in it|<path of|<the user\047s words|<each script|<the costly|<every record|<the requests|<requests|<the output|<output>|<each step|<steps|<step>|<why|<list>|<path>", hole, "|")
  }
  {
    sub(/\r$/, ""); text = text $0 "\n"; line = $0
    gsub(/‘|’/, "\047", line); gsub(/“|”/, "\"", line); gsub(/[*`]/, "", line); sub(/^[ \t]*(([->]|[0-9]+[.)])[ \t]+)?/, "", line); line = trim(line)
    if (line == "") next
    name = label_of(line)
    if (name == "") { if (current != "") value[current] = trim(value[current] " " line); next }
    line = substr(line, length(name) + 2)
    if (name == "Used when" && (at = match(line, /(^|[ \t])Produces:/))) {   # both labels may stand on one line
      start(name, substr(line, 1, at - 1)); start("Produces", substr(line, at + RLENGTH)); next
    }
    start(name, line)
  }
  END {
    # Without a mode that has a plan, the lines themselves tell which form was meant.
    mode = "Mode" in value ? bare(value["Mode"]) : ""; extend = mode ~ /^extend([^a-z]|$)/ || (mode !~ /^create([^a-z]|$)/ && "Change" in value)
    if (filled("Mode")) check_mode()
    if (extend) {
      check_form("Source skill|Skill|Cases|Other files|Used when|Produces", "a new skill", "put every file under Files, or choose Create when the request is for a new skill")
      if (filled("Searched")) check_searched()
      filled("Change")
      if (filled("Version")) check_version()
      if (filled("Files")) { names_path("Files", "SKILL.md"); check_files("Files") }
    } else {
      check_form("Change|Version|Files", "a change in an existing skill", "a new skill has its files under Skill, Cases and Other files")
      if (filled("Source skill")) check_source()
      place("Skill", "SKILL.md"); place("Cases", "cases.md")
      if (filled("Other files")) check_files("Other files")
    }
    if ("Driver" in value) { if (filled("Driver")) check_driver() }
    else if (scripts) bad("no line \"Driver:\"; a script is listed, so name its state file and the step its test refuses, or write \"Driver: none, because <why>\" when it holds no order or state")
    if (!extend) { filled("Used when"); filled("Produces") }
    if (!extend || driver || "Stops for the user\047s yes before" in value) check_stops()
    if (errors) { print "plan: refused, " errors " problem(s). Correct the lines and check them again before you show them."; exit 1 }
    print "plan: ok"
    print "Not checked: whether the lines are true and complete. Go through the request step by step before you show them:"
    if (extend) {
      print "- Is Change the exact text or step, and does Files name every file that will change, the test cases included?"
      print "- Is the first number under Version the one that SKILL.md has now? Read it there."
    } else if (built) print "- Does the reason under Source skill name something inside that skill, such as a step it cannot skip? That no other skill exists here is no such reason."
    else print "- Does the request name a skill to build the new one from? Then it belongs under Source skill."
    if (scripts) print "- Which exact result does each test compare on success, such as the expected counts, and which error on refusal? Say it below these lines; \"valid input passes\" names no result."
    if (driver) print "- The test refuses " step " without: " needs ". Which record, copy or check of the request is not in that list?"
    if (!extend) print "- Which step of the new skill deletes, overwrites or sends something and is not under Stops?"
    if (extend) {
      print "If a line changes, check it again. Then put these lines in your reply, unchanged. If the user asked only for a plan, stop after them"
      print "and do not ask to edit or run anything. Otherwise ask \"May I apply this change?\" and end the turn."
      print "They are not the approval to edit, and neither is a request that already names the rule and the file."
    } else {
      print "If a line changes, check it again. Then put these lines in your reply, unchanged. They are not the approval to write;"
      print "when the user asked only for a plan, stop after it and do not ask to write or run anything."
    }
    print ""
    printf "%s", text
  }
'
