#!/usr/bin/env bash
# Check the source table of skill-creator Step 3 before the new skill is written.
# Reads the table from standard input and lists the files of the given sources. Writes nothing, never uses the network.
# Needs bash, coreutils (cat, sort), find, sed and awk.

set -u -o pipefail
export LC_ALL=C.UTF-8

HEADER='| Unit | Source file | Decision | Where or why | Case |'

usage() {
  cat <<EOF
source-table.sh <source file or folder>... < table.md
  The table on standard input must have exactly these columns, one unit per row:
    $HEADER
  Refuses: another header or no line of dashes for each column under it, an empty cell, a decision other than kept, changed or dropped, a source file that is not
  under the given sources (or that names more than one), and a source file without a row. A link inside a source counts
  as a file. A source that cannot be read completely is refused too.
  Where or why says, for a kept row, "<file of the new skill>, <section>"; for a changed row the same and how it differs:
  "<file>, <section>: <difference>". A file that is not Markdown needs no section. For a dropped row it says why.
  A Case cell holds case numbers ("1", "1, 2", "Case 3", "Cases 1-3"), "no case yet", or "pending" until the test cases
  exist; the output says how many are still pending.
  Not checked: whether every rule inside a file has a row, whether a decision is right, and whether the new skill has the
  unit at the place its row names. An accepted table is not the user's approval to write.
Exit: 0 accepted, 1 refused (every problem is listed), 64 usage.
EOF
}

[ $# -gt 0 ] || { usage >&2; exit 64; }
case "$1" in -h|--help) usage; exit 0 ;; esac

files=""
for s in "$@"; do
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
FILES="$files" HEADER="$HEADER" awk '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function bad(msg) { print "refused: " msg; errors++ }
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
    return ""
  }
  BEGIN { nf = split(ENVIRON["FILES"], file, "\n") }
  { sub(/\r$/, "") }
  !/^[ \t]*[|]/ { next }
  !header {
    header = 1; split_row($0); got = "|"
    for (i = 1; i <= n; i++) got = got " " cell[i] " |"
    if (got != ENVIRON["HEADER"]) { bad("the columns are \"" got "\"; use exactly \"" ENVIRON["HEADER"] "\""); stop = 1; exit }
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
    if (!header) bad("no table on standard input; start with \"" ENVIRON["HEADER"] "\"")
    else if (!stop && !units) bad("the table has no rows")
    if (units) for (i = 1; i <= nf; i++) if (!(file[i] in seen)) bad("no row for source file " file[i] "; read it and give each of its units a row")
    if (errors) { print "source table: refused, " errors " problem(s). Correct the table and check it again before writing."; exit 1 }
    print "source table: ok, " units " units, " nf " source files"
    if (pending) print "pending: " pending " Case cells. Fill them in Step 4 and check the table again before the review message."
    else print "final: show this table, unchanged, in the review message."
    print "not checked: whether every rule inside a file has its own row, and whether the new skill has each unit at its place."
    print "This is not the approval to write: without a message from the user that approves these files, ask and end the turn."
  }
'
