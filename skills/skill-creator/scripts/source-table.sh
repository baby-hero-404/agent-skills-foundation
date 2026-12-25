#!/usr/bin/env bash
# Check the source table of skill-creator Step 3 before the new skill is written, and again (--skill) once it exists.
# Reads the approval and the table from standard input, lists the files of the given sources and reads the headings of the new skill. Writes nothing, never uses the network.
# Needs bash, coreutils (cat, sort), find, sed and awk.

set -u -o pipefail
export LC_ALL=C.UTF-8

HEADER='| Unit | Source file | Decision | Where or why | Case |'

usage() {
  cat <<EOF
source-table.sh [--skill <folder of the new skill>] <source file or folder>... < table.md
  Standard input holds the user's approval and the table. The table must have exactly these columns, one unit per row:
    Approved: "<the user's message that says yes to writing these files>"
    $HEADER
  Without --skill, the line "Approved:" is required: the message, word for word, up to an empty line or the table. Refused,
  so that no file is written: a message without a yes in English or Vietnamese ("yes", "go ahead", "write them", "đồng ý"),
  such as a path, "your choice" or the first request, and one that begins with a no.
  Refuses: another header or no line of dashes for each column under it, an empty cell, a decision other than kept, changed or dropped, a source file that is not
  under the given sources (or that names more than one), and a source file without a row. A link inside a source counts
  as a file. A source that cannot be read completely is refused too.
  Where or why says, for a kept row, "<file of the new skill>, <section>"; for a changed row the same and how it differs:
  "<file>, <section>: <difference>". A file that is not Markdown needs no section. For a dropped row it says why.
  With --skill, the file of each kept or changed row must be in that folder and its section must be a heading there, outside
  code blocks: the whole heading, its part before a colon ("Step 1" for "Step 1: Read"), or either with numbers after it
  ("Steps, step 3", "Steps 2 and 3"). "frontmatter" is a section too; for the opening text use the title. A path is taken
  from the folder of the skill or from a folder above it. Links in the new skill are not followed: such a file is refused. Only this check, with no Case cell pending, prints "final:".
  A Case cell holds case numbers ("1", "1, 2", "Case 3", "Cases 1-3"), "no case yet", or "pending" until the test cases
  exist; the output says how many are still pending.
  Not checked: whether every rule inside a file has a row, whether a decision is right, whether the unit is really in
  the section its row names, and whether the user wrote the message under Approved, about these files.
Exit: 0 accepted, 1 refused (every problem is listed), 64 usage.
EOF
}

case "${1-}" in -h|--help) usage; exit 0 ;; esac
skill=""; sources=()
while [ $# -gt 0 ]; do
  if [ "$1" = --skill ]; then
    [ $# -gt 1 ] && [ -n "$2" ] && [ -z "$skill" ] || { usage >&2; exit 64; }
    skill="$2"; shift 2
  else sources+=("$1"); shift; fi
done
[ ${#sources[@]} -gt 0 ] || { usage >&2; exit 64; }

skill_files=""; if [ -n "$skill" ]; then
  case "$skill" in /*|./*|../*) ;; *) skill="./$skill" ;; esac
  [ -f "$skill/SKILL.md" ] && [ ! -L "$skill/SKILL.md" ] || { echo "no SKILL.md (a regular file) in the new skill: $skill" >&2; exit 1; }
  skill="$(cd "$skill" && pwd)" || exit 1
  # Regular files only: a link could lead to headings outside the folder that was given.
  skill_files="$(cd "$skill" && find . -type f ! -path './.git/*' | sed 's#^\./##' | sort)" \
    || { echo "new skill not read completely: $skill" >&2; exit 1; }
fi

files=""
for s in "${sources[@]}"; do
  [ -e "$s" ] || { echo "source not found: $s" >&2; exit 1; }
  # A name such as "-delete" must reach find as a path, never as one of its actions.
  case "$s" in /*|./*|../*) path="$s" ;; *) path="./$s" ;; esac
  # A folder that find could not read would leave its files out without a word (pipefail is on).
  found="$(find -H "$path" \( -type f -o -type l \) ! -path '*/.git/*' | sed 's#//*#/#g; s#^\./##')" \
    || { echo "source not read completely: $s; make every folder in it readable, then check again" >&2; exit 1; }
  [ -n "$found" ] || { echo "no files in source: $s" >&2; exit 1; }
  files+="$found"$'\n'
done
files="$(printf '%s' "$files" | sort -u)"

# The file list goes in through the environment: awk -v would interpret backslashes in a name.
FILES="$files" HEADER="$HEADER" SKILL="$skill" SKILL_FILES="$skill_files" awk '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function bad(msg) { problem[++errors] = msg }
  # Splits a row into cell[1..n]; an escaped \| stays inside its cell.
  function split_row(line,   i) {
    line = trim(line); gsub(/\\[|]/, "\001", line)
    sub(/^[|]/, "", line); sub(/[|]$/, "", line)
    n = split(line, cell, "|")
    for (i = 1; i <= n; i++) { gsub(/\001/, "\\|", cell[i]); cell[i] = trim(cell[i]) }
  }
  # The one source file that the cell names (full path, or the end of it), or "" with why set.
  function resolve(name,   i, hits, hit, p, q) {
    gsub(/`/, "", name); sub(/^\.\//, "", name); sub(/:[0-9]+((-|–)[0-9]+)?$/, "", name); q = "/" name
    for (i = 1; i <= nf; i++) {
      if (file[i] == name) return file[i]
      p = "/" file[i]
      if (length(p) >= length(q) && substr(p, length(p) - length(q) + 1) == q) { hits++; hit = file[i] }
    }
    if (hits == 1) return hit
    why = hits ? "names " hits " files; write a longer path" : "is not a file of the source; name one file per row"
    return ""
  }
  # What is wrong with the place that a kept or changed row names, or "" when nothing is.
  function place_problem(text, decision,   file_part, rest, colon) {
    gsub(/[`*]/, "", text)
    if (!match(text, /^[^ ,:]*[^ ,:.\/]\.[A-Za-z0-9]+/)) return "does not start with a file of the new skill"
    file_part = substr(text, 1, RLENGTH); rest = trim(substr(text, RLENGTH + 1))
    if (rest != "" && rest !~ /^[,:]/) return "has text between the file and the section"
    if (file_part ~ /\.md$/ && rest !~ /^, *[^ ,:]/) return "names no section of " file_part
    colon = index(rest, ":")
    if (decision == "changed" && (!colon || trim(substr(rest, colon + 1)) == "")) return "does not say how the unit differs"
    if (ENVIRON["SKILL"] == "") return ""
    if (colon) rest = substr(rest, 1, colon - 1)
    sub(/^,/, "", rest)
    return skill_problem(file_part, trim(rest))
  }
  # With --skill: what is wrong with the file and section in the new skill, or "".
  function skill_problem(name, section,   i, full, rel, s, found) {
    sub(/^\.\//, "", name)
    for (i = 1; i <= nsf && rel == ""; i++) if (sf[i] == name) rel = sf[i]
    # A longer path must be the end of the real path of that file: "vendor/x/SKILL.md" is not "skills/x/SKILL.md".
    for (i = 1; i <= nsf && rel == ""; i++) {
      full = ENVIRON["SKILL"] "/" sf[i]
      if (name == full || (length(name) > length(sf[i]) && ends_with(full, "/" name))) rel = sf[i]
    }
    if (rel == "") return "names " name ", which is not a regular file of the new skill"
    if (rel !~ /\.md$/) return ""
    if (!(rel in headings)) read_headings(rel)
    s = tolower(section); gsub(/["#]/, "", s); s = trim(s); sub(/\.$/, "", s)
    found = s == "" ? "" : find_heading(rel, s)
    if (found == "" && sub(/(,|[ \t]) *[(]?((steps?|items?|rules?|points?) +)?[0-9]+((, *(and )?| and | ?- ?|–)[0-9]+)*[)]?$/, "", s)) found = find_heading(rel, trim(s))
    if (found == "section") return ""
    return "names \"" section "\", which is " (found == "code" ? "a heading only inside a code block" : "not a heading") " of " rel "; its headings are: " list[rel]
  }
  # Is there a yes in the message? Read clause by clause: what follows a "not" or a condition ("before I approve") in its clause does not count, nor does a path.
  function says_yes(m,   i, n, c, first) {
    m = tolower(m); gsub(/’|\047/, "", m); gsub(/“|”/, " ", m); gsub(/Đ/, "đ", m); gsub(/Ý/, "ý", m)
    gsub(/[^ \t\n]*\/[^ \t\n]*/, " ", m)
    n = split(m, clause, /[.,;:!?()"\n]|[ \t](and|but|và|nhưng)[ \t]/)
    for (i = 1; i <= n; i++) {
      c = clause[i]; gsub(/[ \t<>*_~#=+-]+/, " ", c); c = " " trim(c) " "
      if (c ~ /^ *$/) continue
      if (!first++) {
        if (c ~ /^ (no|nope|not|never|wait|stop|hold|không|chưa|đừng|khoan) / && c !~ /^ (no (problem|objections?|worries)|not a problem) /) return 0
        if (c ~ /^ (sure|certainly|absolutely|of course|fine|y|có|được|vâng) / && c !~ /^ có (sẵn|thể|lẽ) /) return 1
      }
      if (match(c, / (do not|dont|does not|doesnt|never|not|cannot|cant|wont|without|không|đừng|chưa|before|until|once|unless|when|if|after|trước khi|sau khi|khi|nếu) /)) c = substr(c, 1, RSTART)
      if (c ~ / (yes|yep|yeah|yup|ok|okay|i approve|lgtm|proceed|go ahead|go for it|sounds good|looks good|please do|you (may|can) (write|create|apply)) /) return 1
      if (c ~ / (write|create|apply|save) (only |just )?(them|these|those|both|all|((these|those|the|both|all) )+((two|three|four|five|proposed|listed|new) )*files?)( (now|please|too))* $/) return 1
      if (c ~ /^ ((i|plan) )?(approved?|confirmed|confirm$)( |$)/) return 1
      if (c ~ /^ (please )?(write|create|apply|do) it( now| please)* $/) return 1
      if (c ~ / (đồng ý|duyệt|tiến hành|làm luôn|ghi (đi|luôn)|tạo (đi|luôn)|cứ (ghi|tạo|làm)|(theo|như) đề xuất) /) return 1
    }
    return 0
  }
  # What is wrong with the approval, or "".
  function approval_problem(   m) {
    if (!approvals) return "no line \"Approved:\" with the message in which the user says yes to writing these files"
    if (approvals > 1) return "more than one line \"Approved:\"; quote the one message that answers your question to write"
    m = approval; gsub(/\n/, " ", m); sub(/^[ \t"]+/, "", m); sub(/[ \t"]+$/, "", m); shown = m
    if (m == "") return "Approved: is empty"
    if (index(m, "<the user")) return "Approved: still holds the placeholder"
    if (!says_yes(approval)) return "Approved: does not read as a yes to writing the files: \"" m "\""
    return ""
  }
  function ends_with(a, b) { return length(a) >= length(b) && substr(a, length(a) - length(b) + 1) == b }
  # "section", "code" (only in a code block) or "". A heading is named whole or by its part before a colon.
  function find_heading(rel, name,   i, h, short, found) {
    for (i = 1; i <= headings[rel]; i++) {
      h = heading[rel, i]; short = h; sub(/[ \t]*:.*/, "", short)
      if (name != h && name != short) continue
      if (!code[rel, i]) return "section"
      found = "code"
    }
    return found
  }
  function add_heading(rel, text, in_code,   t) {
    t = tolower(text); gsub(/[`*"]/, "", t); t = trim(t); if (t == "") return
    heading[rel, ++headings[rel]] = t; code[rel, headings[rel]] = in_code
    if (!in_code) list[rel] = list[rel] (list[rel] == "" ? "" : ", ") trim(text)
  }
  # Width of the white space at the start of a line; a tab goes to the next multiple of four.
  function indent(line,   i, c, w) {
    for (i = 1; i <= length(line); i++) {
      c = substr(line, i, 1)
      if (c == " ") w++; else if (c == "\t") w += 4 - w % 4; else break
    }
    return w + 0
  }
  # Headings as Markdown shows them. depth and inner[] follow the list items a line stands in: a fence belongs to its item,
  # may be indented at most three columns from it, and ends with it.
  function read_headings(rel,   path, line, text, nr, w, base, fence, fence_base, front, depth, inner, mark, info, r) {
    path = ENVIRON["SKILL"] "/" rel; headings[rel] = 0
    while ((r = (getline line < path)) > 0) {
      sub(/\r$/, "", line); nr++
      if (nr == 1 && line == "---") { add_heading(rel, "frontmatter", 0); front = 1; continue }
      if (front) { if (line == "---") front = 0; continue }
      text = trim(line); w = indent(line)
      if (text == "") continue
      if (fence != "" && w < fence_base) fence = ""      # the list item that held the block has ended
      if (fence == "") while (depth && w < inner[depth]) depth--
      base = fence != "" ? fence_base : depth ? inner[depth] : 0
      while (fence == "" && w - base <= 3 && match(text, /^([-*+]|[0-9]+[.)])[ \t]+/)) {   # "- text" opens an item; its text follows
        w += RLENGTH; base = inner[++depth] = w; text = substr(text, RLENGTH + 1)
      }
      if (w - base <= 3 && match(text, /^(````*|~~~~*)/)) {
        mark = substr(text, 1, RLENGTH); info = trim(substr(text, RLENGTH + 1))
        if (fence == "") { if (mark ~ /~/ || info !~ /`/) { fence = mark; fence_base = base; continue } }
        else if (substr(mark, 1, 1) == substr(fence, 1, 1) && length(mark) >= length(fence) && info == "") { fence = ""; continue }
      }
      if (w - base <= 3 && text ~ /^##*[ \t]/) { sub(/^##*[ \t]+/, "", text); sub(/[ \t]+##*$/, "", text); add_heading(rel, text, fence != "") }
    }
    close(path)
    if (r < 0) bad("cannot read " rel " of the new skill")
  }
  BEGIN { nf = split(ENVIRON["FILES"], file, "\n"); nsf = split(ENVIRON["SKILL_FILES"], sf, "\n") }
  { sub(/\r$/, "") }
  !/^[ \t]*[|]/ {   # not a row: the approval, more lines of its message, or text to skip
    line = $0; gsub(/[*`]/, "", line); gsub(/“|”/, "\"", line); sub(/^[ \t]*(([->]|[0-9]+[.)])[ \t]+)*/, "", line); line = trim(line)
    if (tolower(line) ~ /^approved:/) { approvals++; approval = trim(substr(line, 10)); open = 1 }
    else if (line == "") open = 0
    else if (open) approval = approval "\n" line
    next
  }
  { open = 0 }
  stop { next }
  !header {
    header = 1; split_row($0); got = "|"
    for (i = 1; i <= n; i++) got = got " " cell[i] " |"
    if (got != ENVIRON["HEADER"]) { bad("the columns are \"" got "\"; use exactly \"" ENVIRON["HEADER"] "\""); stop = 1 }
    next
  }
  !ruled {   # the line under the header: without five of these the text is not shown as a table
    ruled = 1; split_row($0); dashes = 0
    for (i = 1; i <= n; i++) if (cell[i] ~ /^:?-+:?$/) dashes++
    if (n != 5 || dashes != 5) { bad("the line under the header is not \"| --- | --- | --- | --- | --- |\""); if (dashes) next }
    else next
  }
  {
    units++; split_row($0)
    if (n != 5) { bad("row " units " has " n " cells, not 5 (write a pipe inside a cell as \\|)"); next }
    label = "row " units " (" cell[1] ")"
    if (cell[1] == "") bad("row " units ": Unit is empty")
    if (cell[2] == "") bad(label ": Source file is empty")
    else if ((f = resolve(cell[2])) == "") bad(label ": Source file " cell[2] " " why)
    else seen[f] = 1
    if (tolower(cell[3]) !~ /^(kept|changed|dropped)$/) bad(label ": Decision is \"" cell[3] "\"; use kept, changed or dropped")
    d = tolower(cell[3])
    if (cell[4] == "") bad(label ": Where or why is empty")
    else if ((d == "kept" || d == "changed") && (why = place_problem(cell[4], d)) != "")
      bad(label ": Where or why " why "; write \"" (d == "kept" ? "SKILL.md, <section>" : "SKILL.md, <section>: <how it differs>") "\"")
    c = tolower(cell[5]); gsub(/[`*]/, "", c)
    if (c == "pending") pending++
    else if (c != "no case yet" && c !~ /^(cases?[ -])?[0-9]+((, *(and )?| and | ?- ?|–)[0-9]+)*$/)
      bad(label ": Case is \"" cell[5] "\"; use case numbers such as \"1, 2\", \"no case yet\", or \"pending\" before the cases exist")
  }
  END {
    if (ENVIRON["SKILL"] == "" && (why = approval_problem()) != "") {
      print "refused: " why
      print "Write no file. Put the plan in your reply (the lines of Step 2, or the change to an existing skill), ask \"May I write these files?\" and end the turn."
      print "A path, \"your choice\", the first request and the status of a question tool are not a yes. If the user did say yes in other words, ask for a plain yes."
      exit 1
    }
    if (!header) bad("no table on standard input; start with \"" ENVIRON["HEADER"] "\"")
    else if (!stop && !units) bad("the table has no rows")
    if (units) for (i = 1; i <= nf; i++) if (!(file[i] in seen)) bad("no row for source file " file[i] "; read it and give each of its units a row")
    for (i = 1; i <= errors; i++) print "refused: " problem[i]
    if (errors) { print "source table: refused, " errors " problem(s). Correct the table and check it again before writing."; exit 1 }
    print "source table: ok, " units " units, " nf " source files"
    if (pending) print "pending: " pending " Case cells. Fill them in Step 4 and check the table again before the review message."
    if (ENVIRON["SKILL"] == "") print "not final: the sections are not checked yet. After writing the skill, correct each place and check again with --skill <folder of the new skill>."
    else if (!pending) print "final: show this table, unchanged, in the review message."
    print "not checked: whether every rule inside a file has its own row, and whether each unit is really in the section its row names."
    if (ENVIRON["SKILL"] == "") {
      print "approved by: \"" shown "\""
      print "not checked: whether the user wrote that message as the answer to your question to write these files. If not, ask and end the turn."
    }
  }
'
