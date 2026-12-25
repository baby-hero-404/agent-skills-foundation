#!/usr/bin/env bash
# Tests of skills/skill-creator/scripts/source-table.sh. Works only in a temporary folder; needs bash, coreutils, find, sed and awk.
# Run from anywhere: bash tests/skills/skill-creator/source-table.test.sh

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-creator/scripts/source-table.sh"
SKILL="$(dirname "$(dirname "$S")")/SKILL.md"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
YES='Approved: "Yes, go ahead and write them."'
# run <table> <arguments>: the table with an approval above it; bare() sends the text as it is.
bare() { out="$(cd "$T" && printf '%s\n' "$1" | bash "$S" "${@:2}" 2>&1)"; rc=$?; }
run() { bare "$YES
$1" "${@:2}"; }
has() { grep -q -F -- "$1" <<<"$out"; }
final() { grep -q "^final:" <<<"$out"; }

mkdir -p "$T/vendor/x/references" "$T/vendor/y" "$T/empty" "$T/vendor/x/.git"
echo a > "$T/vendor/x/SKILL.md"; echo b > "$T/vendor/x/references/rules.md"; echo c > "$T/vendor/y/rules.md"; echo d > "$T/vendor/x/.git/config"
mkdir -p "$T/new/x/references" "$T/new/x/scripts"; echo 'echo' > "$T/new/x/scripts/check.sh"; printf '# Rules\n\n## Dates\n' > "$T/new/x/references/a-b.md"
cat > "$T/new/x/SKILL.md" <<'MD'
---
name: x
# not a heading: this is YAML
---

# Incident Summary

## Steps

1. Set the severity.
   ```text
   ## Indented
   ```

## Step 1: Read `notes`

## Output ##

````markdown
```
## Timeline
```
## Severity
````

~~~
## Tilde
```
## Still tilde
~~~

## Edge cases
MD
H='| Unit | Source file | Decision | Where or why | Case |
| --- | --- | --- | --- | --- |'

# ---- accepted ----
run "$H
| read | vendor/x/SKILL.md | kept | SKILL.md, Step 1 | 1 |
| rule | references/rules.md | dropped | needs an API | no case yet |" vendor/x
t "complete table is accepted, .git is not a source" '[ $rc = 0 ] && has "source table: ok, 2 units, 2 source files" && has "not final:" && ! has "pending"'
run "Intro.

$H
| a | \`./vendor/x/SKILL.md\` | Kept | SKILL.md, Step 1 \\| Step 2 | pending |
| b | rules.md:3-5 | changed | SKILL.md, Step 2: shorter | 1, 2 |" vendor/x/
t "backticks, ./, a line number, an escaped pipe and a trailing slash are fine" '[ $rc = 0 ] && has "pending: 1 Case cells" && ! final'
run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | 1 |" vendor/x/SKILL.md
t "a single file as the source" '[ $rc = 0 ] && has "1 source files"'
for l in 3 3-5 3–5; do
  run "$H
| a | SKILL.md:$l | kept | SKILL.md, Step 1 | 1 |" --skill new/x vendor/x/SKILL.md
  t "line reference :$l" '[ $rc = 0 ] && final'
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

# ---- the approval: before the skill exists, the table is accepted only with the user's own yes ----
R="| a | SKILL.md | kept | SKILL.md, Step 1 | pending |"
ASK="ask \"May I write these files?\" and end the turn."
# The runs that wrote without a yes: case 6 run 2 of 0.9.1, and runs 1 and 2 of 0.9.5 (2026-12-25).
bare "$H
$R" vendor/x/SKILL.md; t "no approval: refused, with what to do instead" '[ $rc = 1 ] && has "no line \"Approved:\"" && has "$ASK" && ! has "source table: ok"'
approve() { bare "Approved: $1
$H
$R" vendor/x/SKILL.md; }
no() { approve "$1"; t "not a yes: $1" '[ $rc = 1 ] && has "refused: Approved: " && has "$ASK" && ! has "source table: ok" && ! has "source table: refused"'; }
yes() { approve "$1"; t "a yes: $1" '[ $rc = 0 ] && has "source table: ok" && has "approved by: "'; }
# Replies that the runs of this skill got to a question for the location, and the requests that started them.
no '"Put the tests in `evals/cases/meta/incident-summary/cases.md`."'
no 'Use `skills/incident-summary/`. Put the tests in `evals/cases/meta/incident-summary/cases.md`.'
no 'An extension for my team, in `extensions/my-team/skills/`.'
no 'Under `evals/cases/my-team/`, in a folder with the same name as the new skill.'
no '"Your choice."'
no 'No. Keep the vendor copy unchanged. Create a separate tool-neutral skill.'
no 'Please state when the skill will be used and what it will produce before asking to write.'
no 'Use `vendor/incident-summary/` as a read-only source to create a tool-neutral incident summary skill in `skills/incident-summary/`. Do not modify the vendor copy or use its export API. Search only this repository.'
no 'Turn these notes into a skill and write it to skills/x/'
for w in 'No.' 'No, do not write them.' 'No, go ahead later' "I don't approve this" 'I do not approve.' 'Not yet, ok?' 'Wait, yes comes later' 'accepted' 'Yesterday I wrote the notes' 'the book is in skills/x' \
  'không, chưa ghi' 'Chưa đồng ý' 'Đặt ca ở thư mục có sẵn evals/cases/x' 'Có sẵn trong evals/cases/x' 'Tôi không đồng ý' 'tùy bạn' 'evals/cases/yes/ok/cases.md' 'in skills/go-ahead/' \
  'Read the plan and tell me what is wrong before I approve it' 'Once I approve your proposal, run the checks' 'Write the notes and mark them approved' 'Write a summary and confirm whether the check is green' 'every dose is confirmed with two taps' 'Hỏi lại trước khi tôi đồng ý'; do no "$w"; done
for w in '"Yes, write only those two files."' '"Yes, go ahead and write them."' 'Yes.' '“Yes.”' 'ok' 'OK, but keep it short' 'Go ahead, and do not run the tests' "Yes, write them. Don't create anything else." 'Go ahead but do not commit' \
  'approved' 'Approved, thanks' 'Confirmed.' 'OK if you keep it short' 'I approve.' 'Sure, write them.' 'Please write both files' 'Sounds good' 'No problem, go ahead' 'you may write the two files' 'Use skills/x/, and yes, write them' 'YES' \
  'đồng ý' 'Đồng ý, ghi đi' 'có, làm luôn' 'Có giúp tôi' 'được, tạo đi' 'Duyệt'; do yes "$w"; done
approve 'Yes, go ahead and write them.
No, do not run them.'; t "a yes on the first of two lines" '[ $rc = 0 ]'
approve '
> Yes, write them.'; t "the message on the line below the label" '[ $rc = 0 ]'
approve "

yes"; t "a yes below an empty line is not part of the message" '[ $rc = 1 ] && has "Approved: is empty"'
approve ""; t "an empty approval" '[ $rc = 1 ] && has "Approved: is empty"'
approve "<the user's message that says yes to writing these files>"; t "the placeholder of the form" '[ $rc = 1 ] && has "still holds the placeholder" && has "$ASK"'
bare "$YES
$YES
$H
$R" vendor/x/SKILL.md; t "two approvals" '[ $rc = 1 ] && has "more than one line \"Approved:\""'
bare "- **Approved:** \`Yes, write them.\`

$H
$R" vendor/x/SKILL.md; t "list mark, bold and backticks around the approval" '[ $rc = 0 ] && has "approved by: \"Yes, write them.\""'
bare "$H
$R
$YES" vendor/x/SKILL.md; t "the approval below the table" '[ $rc = 0 ]'
approve 'Yes. $(touch pwned) `touch pwned` %s%n'; t "the message is never run or used as a format" '[ $rc = 0 ] && has "%s%n" && [ ! -e "$T/pwned" ]'
run "$H
$R" vendor/x/SKILL.md; t "an accepted table says what it does not know about the approval" '[ $rc = 0 ] && has "whether the user wrote that message as the answer to your question to write these files"'
where kept "Step 1"; t "a refused table with an approval is about the table only" '[ $rc = 1 ] && ! has "Approved" && ! has "May I write"'
bare "$H" missing; t "a wrong source is reported before the approval" '[ $rc = 1 ] && has "source not found: missing" && ! has "Approved"'
bare "$H
| a | SKILL.md | kept | SKILL.md, Steps | 1 |" --skill new/x vendor/x/SKILL.md; t "once the skill exists, the final check needs no approval" '[ $rc = 0 ] && final && ! has "approved by"'

# ---- the final check: the places are compared with the new skill ----
place() { run "$H
| a | SKILL.md | kept | $1 | 1 |" --skill "${2:-new/x}" vendor/x/SKILL.md; }
for w in "SKILL.md, Steps" "SKILL.md, steps, step 3" "SKILL.md, Steps 2 and 3" "SKILL.md, Step 1" "SKILL.md, Step 1: Read notes" 'SKILL.md, `Output`' "SKILL.md, ## Edge cases." \
         "SKILL.md, Incident Summary" "SKILL.md, frontmatter" "SKILL.md, Output: the template" "new/x/SKILL.md, Steps" "x/SKILL.md, Steps" "./SKILL.md, Steps" "$T/new/x/SKILL.md, Steps" "SKILL.md, Steps (2-3)" "SKILL.md, Step 1, items 2, 3 and 4" \
         "references/a-b.md, Dates" "scripts/check.sh"; do
  place "$w"; t "place found in the new skill: $w" '[ $rc = 0 ] && final && ! has "not final"'
done
# The first three are places of the tables of 0.9.2 case 6 (2026-12-25); Severity and Timeline stand only in a code block here.
for w in Writing "Writing principles" "Follow-up actions" "not a heading" Stepsize Ste "x" '""'; do
  place "SKILL.md, $w"; t "no such section: $w" '[ $rc = 1 ] && has "which is not a heading of SKILL.md; its headings are: frontmatter, Incident Summary, Steps, Step 1: Read \`notes\`, Output, Edge cases" && ! final'
done
for w in Severity Timeline Indented Tilde "Still tilde"; do
  place "SKILL.md, $w"; t "a heading of a code block is not a section: $w" '[ $rc = 1 ] && has "a heading only inside a code block" && ! final'
done
for w in "references/none.md, Dates" "other/SKILL.md, Steps" "scripts/none.sh" "a-b.md, Dates" "vendor/x/SKILL.md, Steps" "/other/new/x/SKILL.md, Steps" "vendor/x/scripts/check.sh"; do
  place "$w"; t "no such file in the new skill: $w" '[ $rc = 1 ] && has "which is not a regular file of the new skill" && ! final'
done
run "$H
| a | SKILL.md | changed | SKILL.md, Severity: shorter | 1 |
| b | SKILL.md | dropped | SKILL.md, nowhere | 1 |" --skill new/x vendor/x/SKILL.md
t "a changed row is compared too, a dropped row is not" '[ $rc = 1 ] && has "refused, 1 problem" && has "row 1 (a)"'
run "$H
| a | SKILL.md | changed | SKILL.md, Steps: shorter | 1 |
| b | SKILL.md | changed | scripts/check.sh: now offline | 1 |
| c | SKILL.md | changed | references/a-b.md, Dates: UTC only | 2 |" --skill new/x vendor/x/SKILL.md
t "changed rows with real places are final" '[ $rc = 0 ] && final'
run "$H
| a | SKILL.md | kept | SKILL.md, Severity | 1 |" vendor/x/SKILL.md
t "without --skill a planned section is accepted, but never final" '[ $rc = 0 ] && has "not final:" && has "--skill <folder of the new skill>" && ! final'
place "SKILL.md, Steps" "$T/new/x/"; t "absolute folder with a trailing slash" '[ $rc = 0 ] && final'
out="$(cd "$T/new/x" && printf '%s\n' "$H
| a | SKILL.md | kept | x/SKILL.md, Steps | 1 |" | bash "$S" ../../vendor/x/SKILL.md --skill . 2>&1)"; rc=$?
t "--skill after the source, given as ." '[ $rc = 0 ] && final'
before="$(find "$T" -type f | sort | xargs sha256sum)"; place "SKILL.md, Steps"; t "the final check writes nothing" '[ "$before" = "$(find "$T" -type f | sort | xargs sha256sum)" ]'
place "SKILL.md, Steps" new/none; t "a skill folder that does not exist" '[ $rc = 1 ] && has "no SKILL.md (a regular file) in the new skill"'
place "SKILL.md, Steps" new; t "a folder without SKILL.md" '[ $rc = 1 ] && has "no SKILL.md (a regular file) in the new skill"'
run "$H" --skill; t "--skill without a folder is a usage error" '[ $rc = 64 ]'
run "$H" --skill new/x; t "--skill without a source is a usage error" '[ $rc = 64 ]'
run "$H" --skill new/x --skill new/x vendor/x; t "--skill twice is a usage error" '[ $rc = 64 ]'

# heads <name> <text of SKILL.md>: a new skill with that body, in $T/<name>.
heads() { mkdir -p "$T/$1"; printf '%s\n' "$2" > "$T/$1/SKILL.md"; }
section() { place "SKILL.md, $2" "$1"; t "$1: $2 is a section" '[ $rc = 0 ] && final'; }
no_section() { place "SKILL.md, $2" "$1"; want="which is ${3:-not a heading}"; t "$1: $2, $want" '[ $rc = 1 ] && has "$want" && ! final'; }
C="a heading only inside a code block"

# The name of one heading may start with the name of another one.
heads names '# N
## Output
## Steps
```
## Output format
## Steps
```'
section names Output; section names "Steps"; section names "Steps, step 2"; no_section names "Output format" "$C"
for w in "Output Format of the report" "Output, Severity" "Output and Timeline" "Steps for review" "Steps, step two"; do no_section names "$w"; done
heads exact '# N
## Phase
## Step 1: Read
```
## Phase 2
```'
section exact "Step 1"; no_section exact "Step"; no_section exact "Step 2"; no_section exact "Phase 2" "$C"

# Fences. A fence closes a block only within three columns of the block, in the same character, at least as long, alone on its line.
for close in '    ```' '``' '~~~' '``` text' "$(printf '\t')"'```'; do
  heads fence "# F
\`\`\`markdown
$close
## Inside
\`\`\`
## After"
  place "SKILL.md, Inside" fence; t "does not close the block: [$close]" '[ $rc = 1 ] && has "$C"'; section fence After
done
for close in '```' '   ```' '`````  '; do
  heads fence "# F
\`\`\`markdown
$close
## After"
  place "SKILL.md, After" fence; t "closes the block: [$close]" '[ $rc = 0 ] && final'
done
heads lists '# L
1. one
   ```
   ## In item
   ```
   - two
     ```
     ## In sub-item
         ```
     ## Still in sub-item
     ```
10. ten
    ~~~
    ## In item ten
    ~~~
## Between
- open
  ```
  ## Lost
## After the item
- ```
  ## On the line of its item
  ```
- - ~~~
    ## Two items deep
    ~~~
## Last'
for w in "In item" "In sub-item" "Still in sub-item" "In item ten" "Lost" "On the line of its item" "Two items deep"; do no_section lists "$w" "$C"; done
section lists Between; section lists "After the item"; section lists Last
heads inline '# I
```not a fence``` in a line
## Real
    ```
## Also real
    ## Indented code
#No space'
section inline Real; section inline "Also real"; no_section inline "Indented code"; no_section inline "No space"

# Nothing outside the folder of the new skill is read: not through a link, and its text never reaches the output.
mkdir -p "$T/outside" "$T/linked/references"; printf '# Private\n\n## Secret heading\n' > "$T/outside/o.md"; printf '# K\n' > "$T/linked/SKILL.md"
ln -s ../../outside/o.md "$T/linked/references/link.md"; ln -s ../outside "$T/linked/dir"; ln -s SKILL.md "$T/linked/inner.md"
for w in "references/link.md, Secret heading" "references/link.md, Nope" "dir/o.md, Secret heading" "inner.md, K"; do
  place "$w" linked; t "a link in the new skill is refused and not read: $w" '[ $rc = 1 ] && has "which is not a regular file of the new skill" && ! has "Private" && ! final'
done
mkdir -p "$T/linkmd"; ln -s ../outside/o.md "$T/linkmd/SKILL.md"
place "SKILL.md, Secret heading" linkmd; t "a SKILL.md that is a link is refused" '[ $rc = 1 ] && has "no SKILL.md (a regular file) in the new skill" && ! has "Private"'

# ---- the Case cell ----
for c in 1 "1, 2" "Case 3" "Cases 1, 2 and 4" "case-2" "1-3" "1–3" "No case yet" '`2`'; do
  run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | $c |" --skill new/x vendor/x/SKILL.md
  t "final with Case: $c" '[ $rc = 0 ] && final'
done
for c in TBD - "?" n/a yes "1 or so" "no case" "case" "pending 1"; do
  run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | $c |" --skill new/x vendor/x/SKILL.md
  t "refused Case: $c" '[ $rc = 1 ] && has "Case is \"$c\"" && ! final'
done
for c in '`pending`' '**Pending**'; do
  run "$H
| a | SKILL.md | kept | SKILL.md, Step 1 | $c |" --skill new/x vendor/x/SKILL.md
  t "still pending, not final: $c" '[ $rc = 0 ] && has "pending: 1 Case cells" && ! final'
done

# ---- every file of the source is seen, or the source is refused ----
D="$T/dash"; mkdir -p "$D/-maxdepth" "$D/deep/er"; echo a > "$D/-maxdepth/a.md"; echo k > "$D/keep.md"; echo k > "$D/deep/er/keep2.md"; echo x > "$D/-delete"; echo x > "$D/-print"
dash() { out="$(cd "$D" && printf '%s\n' "$YES" "$1" | bash "$S" "${@:2}" 2>&1)"; rc=$?; }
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
out="$(cd "$T" && printf '%s\n' "$YES" "$H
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
run "$H"; t "no arguments is a usage error" '[ $rc = 64 ] && has "source-table.sh [--skill"'
run "" --help; t "--help" '[ $rc = 0 ] && has "Not checked:"'

# ---- the table printed in SKILL.md is the one the script asks for ----
out="$(cat "$SKILL")"; t "SKILL.md shows the same header" 'has "| Unit | Source file | Decision | Where or why | Case |"'
t "SKILL.md asks for the final check with --skill" 'has "\`--skill <folder of the new skill>\`"'
t "SKILL.md shows the same form for a place" 'has "kept: SKILL.md, <section>; changed: SKILL.md, <section>: <how it differs"'
bare "$(sed -n "/source-table.sh .*<<'TABLE'/,/^TABLE\$/p" "$SKILL" | sed '1d;$d')" vendor/x/SKILL.md
t "the form in SKILL.md is refused as it stands, for its approval" '[ $rc = 1 ] && has "Approved: still holds the placeholder"'

echo "source-table: $pass passed, $fail failed"; [ "$fail" = 0 ]
