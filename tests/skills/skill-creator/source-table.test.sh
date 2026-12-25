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
| read | vendor/x/SKILL.md | kept | Step 1 | 1 |
| rule | references/rules.md | dropped | needs an API | no case yet |" vendor/x
t "complete table is accepted, .git is not a source" '[ $rc = 0 ] && has "source table: ok, 2 units, 2 source files" && has "final:" && ! has "pending"'
run "Intro.

$H
| a | \`./vendor/x/SKILL.md\` | Kept | Step 1 \\| Step 2 | pending |
| b | rules.md:3-5 | changed | shorter | 1, 2 |" vendor/x/
t "backticks, ./, a line number, an escaped pipe and a trailing slash are fine" '[ $rc = 0 ] && has "pending: 1 Case cells" && ! has "final:"'
run "$H
| a | SKILL.md | kept | Step 1 | 1 |" vendor/x/SKILL.md
t "a single file as the source" '[ $rc = 0 ] && has "1 source files"'
for l in 3 3-5 3–5; do
  run "$H
| a | SKILL.md:$l | kept | Step 1 | 1 |" vendor/x/SKILL.md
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
| a | SKILL.md | kept | Step 1 | 1 |" vendor/x
t "a source file without a row" '[ $rc = 1 ] && has "no row for source file vendor/x/references/rules.md"'
run "$H
| a | SKILL.md | adapted | | |
| b | nothere.md | kept | Step 2 | 1 |
| c | vendor/x/references/rules.md | kept | 1 |
|  |  | kept | Step 2 | 1 |" vendor/x
t "every bad cell is listed" '[ $rc = 1 ] && has "Decision is \"adapted\"" && has "Where or why is empty" && has "Case is \"\"" && has "nothere.md is not a file of the source" && has "row 3 has 4 cells" && has "row 4: Unit is empty" && has "Source file is empty"'
run "$H
| a | SKILL.md, references/rules.md | kept | Step 1 | 1 |" vendor/x
t "two files in one cell" '[ $rc = 1 ] && has "name one file per row"'
run "$H
| a | rules.md | kept | Step 1 | 1 |" vendor/x/references vendor/y
t "a name that fits two files" '[ $rc = 1 ] && has "names 2 files; write a longer path"'
for c in "|---|---|" "| --- | --- | --- | --- |" "| --- | --- | --- | --- | --- | --- |" "| | | | | |" "| --- | --- | x | --- | --- |"; do
  run "| Unit | Source file | Decision | Where or why | Case |
$c
| a | SKILL.md | kept | Step 1 | 1 |" vendor/x/SKILL.md
  t "line under the header refused: $c" '[ $rc = 1 ] && has "the line under the header is not" && ! has "source table: ok"'
done
run "| Unit | Source file | Decision | Where or why | Case |
| a | SKILL.md | kept | Step 1 | 1 |" vendor/x/SKILL.md
t "no line under the header: that one problem, and the row still counts" '[ $rc = 1 ] && has "the line under the header is not" && has "refused, 1 problem"'
run "$H" vendor/x; t "no rows" '[ $rc = 1 ] && has "the table has no rows"'
run "just text" vendor/x; t "no table" '[ $rc = 1 ] && has "no table on standard input" && has "refused, 1 problem"'

# ---- the Case cell ----
for c in 1 "1, 2" "Case 3" "Cases 1, 2 and 4" "case-2" "1-3" "1–3" "No case yet" '`2`'; do
  run "$H
| a | SKILL.md | kept | Step 1 | $c |" vendor/x/SKILL.md
  t "final with Case: $c" '[ $rc = 0 ] && has "final:"'
done
for c in TBD - "?" n/a yes "1 or so" "no case" "case" "pending 1"; do
  run "$H
| a | SKILL.md | kept | Step 1 | $c |" vendor/x/SKILL.md
  t "refused Case: $c" '[ $rc = 1 ] && has "Case is \"$c\"" && ! has "final:"'
done
for c in '`pending`' '**Pending**'; do
  run "$H
| a | SKILL.md | kept | Step 1 | $c |" vendor/x/SKILL.md
  t "still pending, not final: $c" '[ $rc = 0 ] && has "pending: 1 Case cells" && ! has "final:"'
done

# ---- every file of the source is seen, or the source is refused ----
D="$T/dash"; mkdir -p "$D/-maxdepth" "$D/deep/er"; echo a > "$D/-maxdepth/a.md"; echo k > "$D/keep.md"; echo k > "$D/deep/er/keep2.md"; echo x > "$D/-delete"; echo x > "$D/-print"
dash() { out="$(cd "$D" && printf '%s\n' "$1" | bash "$S" "${@:2}" 2>&1)"; rc=$?; }
before="$(find "$D" | sort)"
for n in -delete -print; do
  dash "$H
| a | $n | kept | Step 1 | 1 |" "$n"
  t "a source file named $n is a name, not an action of find" '[ $rc = 0 ] && has "1 source files" && [ "$before" = "$(find "$D" | sort)" ]'
done
dash "$H
| a | a.md | kept | Step 1 | 1 |" -maxdepth
t "a source folder named -maxdepth" '[ $rc = 0 ] && has "1 source files"'
mkdir -p "$T/links"; echo a > "$T/links/a.md"; ln -s ../vendor/y/rules.md "$T/links/linked.md"; ln -s links "$T/tolinks"
for s in links tolinks; do
  run "$H
| a | a.md | kept | Step 1 | 1 |" "$s"
  t "a link inside the source needs a row ($s)" '[ $rc = 1 ] && has "no row for source file $s/linked.md"'
done
# A find that lists some files and then fails, as it does on a folder it may not read (root may read them all, so it is faked).
mkdir -p "$T/bin"; printf '#!/bin/sh\necho ./vendor/x/SKILL.md\necho "find: locked: Permission denied" >&2\nexit 1\n' > "$T/bin/find"; chmod +x "$T/bin/find"
out="$(cd "$T" && printf '%s\n' "$H
| a | SKILL.md | kept | Step 1 | 1 |" | PATH="$T/bin:$PATH" bash "$S" vendor/x 2>&1)"; rc=$?
t "a source that find cannot read completely is refused" '[ $rc = 1 ] && has "source not read completely: vendor/x" && ! has "source table: ok"'
if [ "$(id -u)" != 0 ]; then
  mkdir -p "$T/part/locked"; echo a > "$T/part/a.md"; echo b > "$T/part/locked/b.md"; chmod 000 "$T/part/locked"
  run "$H
| a | a.md | kept | Step 1 | 1 |" part; chmod 755 "$T/part/locked"
  t "a folder without read permission is refused" '[ $rc = 1 ] && has "source not read completely: part"'
fi

# ---- usage ----
run "$H" missing; t "source not found" '[ $rc = 1 ] && has "source not found: missing"'
run "$H" empty; t "source without files" '[ $rc = 1 ] && has "no files in source: empty"'
run "$H"; t "no arguments is a usage error" '[ $rc = 64 ] && has "source-table.sh <source file or folder>"'
run "" --help; t "--help" '[ $rc = 0 ] && has "Not checked:"'

# ---- the table printed in SKILL.md is the one the script asks for ----
out="$(cat "$SKILL")"; t "SKILL.md shows the same header" 'has "| Unit | Source file | Decision | Where or why | Case |"'

echo "source-table: $pass passed, $fail failed"; [ "$fail" = 0 ]
