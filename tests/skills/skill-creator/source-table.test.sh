#!/usr/bin/env bash
# Tests of skills/skill-creator/scripts/source-table.sh. Works only in a temporary folder; needs bash, coreutils, find, sed and awk.
# Run from anywhere: bash tests/skills/skill-creator/source-table.test.sh

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-creator/scripts/source-table.sh"
SKILL="$(dirname "$(dirname "$S")")/SKILL.md"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
run() { out="$(cd "$T" && printf '%s\n' "$1" | bash "$S" "${@:2}" 2>&1)"; rc=$?; }
has() { grep -q -F -- "$1" <<<"$out"; }

mkdir -p "$T/vendor/x/references" "$T/vendor/y" "$T/empty" "$T/vendor/x/.git"
echo a > "$T/vendor/x/SKILL.md"; echo b > "$T/vendor/x/references/rules.md"; echo c > "$T/vendor/y/rules.md"; echo d > "$T/vendor/x/.git/config"
H='| Unit | Source file | Decision | Where or why | Case |
| --- | --- | --- | --- | --- |'

# ---- accepted ----
run "$H
| read | vendor/x/SKILL.md | kept | SKILL.md, Step 1 | 1 |
| rule | references/rules.md | dropped | needs an API | no case yet |" vendor/x
t "complete table is accepted, .git is not a source" '[ $rc = 0 ] && has "source table: ok, 2 units, 2 source files" && has "final:" && ! has "pending"'
run "Intro.

$H
| a | \`./vendor/x/SKILL.md\` | Kept | SKILL.md, Step 1 \\| Step 2 | pending |
| b | rules.md:3-5 | changed | SKILL.md, Step 2: shorter | 1, 2 |" vendor/x/
t "backticks, ./, a line number, an escaped pipe and a trailing slash are fine" '[ $rc = 0 ] && has "pending: 1 Case cells" && ! has "final:"'
run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | 1 |" vendor/x/SKILL.md
t "a single file as the source" '[ $rc = 0 ] && has "1 source files"'
for l in 3 3-5 3–5; do
  run "$H
| a | SKILL.md:$l | kept | SKILL.md, Step 1 | 1 |" vendor/x/SKILL.md
  t "line reference :$l" '[ $rc = 0 ] && has "final:"'
done
before="$(find "$T" -type f | sort | xargs sha256sum)"; run "$H" vendor/x; t "writes nothing" '[ "$before" = "$(find "$T" -type f | sort | xargs sha256sum)" ]'

# ---- refused headers: the first two are those of the three tables in skill-creator 0.9.0 case 6 (2026-12-25), the
# third is the one its SKILL.md showed ----
for h in '| Source unit | Decision | Where or why | Case |' '| Source unit | Decision and destination | Case |' \
         '| Unit | Source file | Decision (kept / changed / dropped) | Where or why | Case |'; do
  run "$h
|---|---|---|
| a | b | c |" vendor/x
  t "header refused: $h" '[ $rc = 1 ] && has "use exactly \"| Unit | Source file | Decision | Where or why | Case |\"" && has "refused, 1 problem"'
done
run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | 1 |" vendor/x
t "a source file without a row" '[ $rc = 1 ] && has "no row for source file vendor/x/references/rules.md"'
run "$H
| a | SKILL.md | adapted | | |
| b | nothere.md | kept | SKILL.md, Step 2 | 1 |
| c | vendor/x/references/rules.md | kept | 1 |
|  |  | kept | SKILL.md, Step 2 | 1 |" vendor/x
t "every bad cell is listed" '[ $rc = 1 ] && has "Decision is \"adapted\"" && has "Where or why is empty" && has "Case is \"\"" && has "nothere.md is not a file of the source" && has "row 3 has 4 cells" && has "row 4: Unit is empty" && has "Source file is empty"'
run "$H
| a | SKILL.md, references/rules.md | kept | SKILL.md, Step 1 | 1 |" vendor/x
t "two files in one cell" '[ $rc = 1 ] && has "name one file per row"'
run "$H
| a | rules.md | kept | SKILL.md, Step 1 | 1 |" vendor/x/references vendor/y
t "a name that fits two files" '[ $rc = 1 ] && has "names 2 files; write a longer path"'
for c in "|---|---|" "| --- | --- | --- | --- |" "| --- | --- | --- | --- | --- | --- |" "| | | | | |" "| --- | --- | x | --- | --- |"; do
  run "| Unit | Source file | Decision | Where or why | Case |
$c
| a | SKILL.md | kept | SKILL.md, Step 1 | 1 |" vendor/x/SKILL.md
  t "line under the header refused: $c" '[ $rc = 1 ] && has "the line under the header is not" && ! has "source table: ok"'
done
run "| Unit | Source file | Decision | Where or why | Case |
| a | SKILL.md | kept | SKILL.md, Step 1 | 1 |" vendor/x/SKILL.md
t "no line under the header: that one problem, and the row still counts" '[ $rc = 1 ] && has "the line under the header is not" && has "refused, 1 problem"'
run "$H" vendor/x; t "no rows" '[ $rc = 1 ] && has "the table has no rows"'
run "just text" vendor/x; t "no table" '[ $rc = 1 ] && has "no table on standard input" && has "refused, 1 problem"'

# ---- the place of a kept or changed unit ----
where() { run "$H
| a | SKILL.md | $1 | $2 | 1 |" vendor/x/SKILL.md; }
for w in "SKILL.md, Severity" '`SKILL.md`, Step 2' "skills/x/SKILL.md, Steps 2 and 3" "references/a-b.md, Rules" "scripts/check.sh" "SKILL.md, Output: same words"; do
  where kept "$w"; t "kept names a place: $w" '[ $rc = 0 ] && has "source table: ok"'
done
for w in "SKILL.md, Step 1: no export" "scripts/check.sh: now offline" "scripts/check.sh, main: now offline"; do
  where changed "$w"; t "changed names a place and the difference: $w" '[ $rc = 0 ] && has "source table: ok"'
done
where dropped "needs the vendor API"; t "dropped needs a reason only" '[ $rc = 0 ]'
# The first four are from the tables of skill-creator 0.9.1 case 6, runs 1 and 3 (2026-12-25).
for w in "Retained with owner, due date, and open-question handling" "Skill includes the three level definitions, highest reached severity, and unknown handling" \
         "Included in timeline rules" "Rewritten as tool-neutral workflow steps" "Step 1" ".md, Step 1" "e.g. in the steps"; do
  where kept "$w"; t "kept without a place is refused: $w" '[ $rc = 1 ] && has "row 1 (a): Where or why" && has "write \"SKILL.md, <section>\"" && ! has "source table: ok"'
done
for w in "SKILL.md" "SKILL.md," "SKILL.md: Step 1"; do
  where kept "$w"; t "kept without a section is refused: $w" '[ $rc = 1 ] && has "names no section of SKILL.md"'
done
where kept "SKILL.md Step 1"; t "kept without the comma is refused" '[ $rc = 1 ] && has "has text between the file and the section"'
where changed "Summary from responder notes retained; vendor record and export removed"; t "changed without a place is refused" '[ $rc = 1 ] && has "write \"SKILL.md, <section>: <how it differs>\""'
for w in "SKILL.md, Step 1" "SKILL.md, Step 1:" "scripts/check.sh"; do
  where changed "$w"; t "changed without the difference is refused: $w" '[ $rc = 1 ] && has "does not say how the unit differs"'
done
# Case 6 run 2 of 0.9.1 wrote its files right after an accepted table that had no pending cell.
for c in pending "no case yet"; do
  run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | $c |" vendor/x/SKILL.md
  t "an accepted table says it is not the approval to write ($c)" '[ $rc = 0 ] && has "This is not the approval to write"'
done
where kept "Step 1"; t "a refused table does not mention an approval" '[ $rc = 1 ] && ! has "approval"'

# ---- the Case cell ----
for c in 1 "1, 2" "Case 3" "Cases 1, 2 and 4" "case-2" "1-3" "1–3" "No case yet" '`2`'; do
  run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | $c |" vendor/x/SKILL.md
  t "final with Case: $c" '[ $rc = 0 ] && has "final:"'
done
for c in TBD - "?" n/a yes "1 or so" "no case" "case" "pending 1"; do
  run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | $c |" vendor/x/SKILL.md
  t "refused Case: $c" '[ $rc = 1 ] && has "Case is \"$c\"" && ! has "final:"'
done
for c in '`pending`' '**Pending**'; do
  run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | $c |" vendor/x/SKILL.md
  t "still pending, not final: $c" '[ $rc = 0 ] && has "pending: 1 Case cells" && ! has "final:"'
done

# ---- every file of the source is seen, or the source is refused ----
D="$T/dash"; mkdir -p "$D/-maxdepth" "$D/deep/er"; echo a > "$D/-maxdepth/a.md"; echo k > "$D/keep.md"; echo k > "$D/deep/er/keep2.md"; echo x > "$D/-delete"; echo x > "$D/-print"
dash() { out="$(cd "$D" && printf '%s\n' "$1" | bash "$S" "${@:2}" 2>&1)"; rc=$?; }
before="$(find "$D" | sort)"
for n in -delete -print; do
  dash "$H
| a | $n | kept | SKILL.md, Step 1 | 1 |" "$n"
  t "a source file named $n is a name, not an action of find" '[ $rc = 0 ] && has "1 source files" && [ "$before" = "$(find "$D" | sort)" ]'
done
dash "$H
| a | a.md | kept | SKILL.md, Step 1 | 1 |" -maxdepth
t "a source folder named -maxdepth" '[ $rc = 0 ] && has "1 source files"'
mkdir -p "$T/links"; echo a > "$T/links/a.md"; ln -s ../vendor/y/rules.md "$T/links/linked.md"; ln -s links "$T/tolinks"
for s in links tolinks; do
  run "$H
| a | a.md | kept | SKILL.md, Step 1 | 1 |" "$s"
  t "a link inside the source needs a row ($s)" '[ $rc = 1 ] && has "no row for source file $s/linked.md"'
done
# A find that lists some files and then fails, as it does on a folder it may not read (root may read them all, so it is faked).
mkdir -p "$T/bin"; printf '#!/bin/sh\necho ./vendor/x/SKILL.md\necho "find: locked: Permission denied" >&2\nexit 1\n' > "$T/bin/find"; chmod +x "$T/bin/find"
out="$(cd "$T" && printf '%s\n' "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | 1 |" | PATH="$T/bin:$PATH" bash "$S" vendor/x 2>&1)"; rc=$?
t "a source that find cannot read completely is refused" '[ $rc = 1 ] && has "source not read completely: vendor/x" && ! has "source table: ok"'
if [ "$(id -u)" != 0 ]; then
  mkdir -p "$T/part/locked"; echo a > "$T/part/a.md"; echo b > "$T/part/locked/b.md"; chmod 000 "$T/part/locked"
  run "$H
| a | a.md | kept | SKILL.md, Step 1 | 1 |" part; chmod 755 "$T/part/locked"
  t "a folder without read permission is refused" '[ $rc = 1 ] && has "source not read completely: part"'
fi

# ---- usage ----
run "$H" missing; t "source not found" '[ $rc = 1 ] && has "source not found: missing"'
run "$H" empty; t "source without files" '[ $rc = 1 ] && has "no files in source: empty"'
run "$H"; t "no arguments is a usage error" '[ $rc = 64 ] && has "source-table.sh <source file or folder>"'
run "" --help; t "--help" '[ $rc = 0 ] && has "Not checked:"'

# ---- the table printed in SKILL.md is the one the script asks for ----
out="$(cat "$SKILL")"; t "SKILL.md shows the same header" 'has "| Unit | Source file | Decision | Where or why | Case |"'
t "SKILL.md shows the same form for a place" 'has "kept: SKILL.md, <section>; changed: SKILL.md, <section>: <how it differs"'

echo "source-table: $pass passed, $fail failed"; [ "$fail" = 0 ]
