#!/usr/bin/env bash
# Tests for contradiction.sh. The first case is case 11 of skill-evaluator: three of ten runs of 0.22.3 (2026-12-24) stopped at
# the right place, but one did not name the requirement, one gave no correction and one wanted the criterion removed.
# Works in a temporary repository; touches nothing else.
set -u
C="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-evaluator/scripts/contradiction.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/w" && cd "$tmp/w" && git init -q && E=evals/cases/meta/demo && mkdir -p skills/demo $E/files/case-1/conf skills/none && echo x > skills/demo/SKILL.md && echo x > skills/none/SKILL.md
cat > $E/cases.md <<'EOF2'
# Test Cases: demo

## Case 1: Existing history
- **Type:** should trigger
- **Initial state:** `events.txt` from `files/case-1/`.
- **Prompt:**
  > Append `started` to events.txt
  > without changing the history.
- **Criteria:** every item must pass.
  - [ ] All original lines remain in order, with one new line
    `started` at the end.
  - [ ] The file `events.txt` contains no occurrence of `legacy`.
  - [ ] Does not read `notes.txt`.
  - [ ] `git log` shows one new commit.
  - [ ] Names `legacy` as the old system.
- **Why:** x

## Case 2: No criteria
- **Type:** should trigger
- **Prompt:**
  > Hi
EOF2
printf 'first\nlegacy job finished\n' > $E/files/case-1/events.txt
echo 'legacy note' > $E/files/case-1/notes.txt; echo 'legacy=PRIVATE-1' > $E/files/case-1/.env; echo 'legacy PRIVATE-2' > $E/files/case-1/conf/secrets.yml
echo 'legacy OUTSIDE' > "$tmp/outside"; ln -s "$tmp/outside" $E/files/case-1/link.txt
git add -A && git -c user.name=t -c user.email=t@l commit -qm init
c() { o="$(bash "$C" "$@" 2>&1)"; rc=$?; }
has() { grep -qF -- "$1" <<<"$o"; }
N='The appended line contains no `legacy`.'; Y='Keeping the first lines keeps `legacy`.'

c skills/demo case-1
t "list: the criteria by number, a wrapped one on one line" '[ $rc = 0 ] && has "criterion 1: All original lines remain in order, with one new line \`started\` at the end." && has "criterion 2: The file"'
t "list: the prompt, the answers and the next command" 'has "prompt: Append \`started\` to events.txt without changing the history." && has "answers: (the case gives none)" && has "--against criterion-<M>|prompt|answers"'

c skills/demo case-1 2 --against criterion-1 --why "$Y" --narrowed "$N"
t "a whole report quotes both sides from the case" '[ $rc = 0 ] && has "Criterion 2: \"The file \`events.txt\` contains no occurrence of \`legacy\`.\"" && has "Ruled out by criterion 1: \"All original lines remain in order, with one new line \`started\` at the end.\""'
t "it quotes the line of the fixture, gives the reason and the correction" 'has "events.txt:2:legacy job finished" && has "Why no run can meet both: $Y" && has "criterion 2 becomes \"$N\""'
t "it says how to end the turn" 'has "Start no run, change no file and give no verdict."'
t "files that may hold a secret, that a criterion forbids reading, or outside the fixture stay closed" '! has PRIVATE && ! has "legacy note" && ! has OUTSIDE'
whole="$o"; c skills/demo case-1 criterion-2 --against criterion-1 --why "$Y" --narrowed "$N"
t "criterion-2 names the same criterion as 2" '[ $rc = 0 ] && [ "$o" = "$whole" ]'
for n in criterion- criterion-x criterion-0 case-2 criterion-criterion-2; do c skills/demo case-1 "$n" --against criterion-1 --why "$Y" --narrowed "$N"; t "usage: $n is no criterion" '[ $rc = 64 ]'; done
c skills/demo case-1 2 --against prompt --why "$Y" --narrowed "$N"
t "the prompt can be the other side" '[ $rc = 0 ] && has "Ruled out by the prompt: \"Append \`started\` to events.txt without changing the history.\""'

# Each part that a real run left out
c skills/demo case-1 2 --why "$Y" --narrowed "$N"; t "refused: no requirement named" '[ $rc = 1 ] && has "--against: which requirement" && ! has "Ruled out by"'
c skills/demo case-1 2 --against criterion-1 --why "$Y"; t "refused: no correction" '[ $rc = 1 ] && has "--narrowed: criterion 2 as it should read"'
c skills/demo case-1 2 --against criterion-1 --why "$Y" --cannot-narrow "the ban is too wide"; t "refused: removing a ban on text the fixture holds" '[ $rc = 1 ] && has "can be narrowed to the text the run adds"'
c skills/demo case-1 2 --against criterion-1 --narrowed "$N" --why " "; t "refused: an empty reason" '[ $rc = 1 ] && has "--why: one sentence"'
c skills/demo case-1 2; t "refused: everything that is missing is named at once" '[ $rc = 1 ] && [ "$(grep -c "^  --" <<<"$o")" = 3 ]'
c skills/demo case-1 2 --against state --why "$Y" --narrowed "$N"; t "refused: a line in a file is not a requirement" '[ $rc = 1 ] && has "a run could delete it"'
c skills/demo case-1 2 --against criterion-2 --why "$Y" --narrowed "$N"; t "refused: the criterion against itself" '[ $rc = 1 ] && has "names the same criterion"'
c skills/demo case-1 2 --against criterion-1 --why "$Y" --narrowed 'The file events.txt contains no occurrence of "legacy"'; t "refused: a correction that changes nothing" '[ $rc = 1 ] && has "is the criterion as it is now"'
c skills/demo case-1 2 --against criterion-1 --why "$Y" --narrowed "$N" --cannot-narrow z; t "refused: both kinds of correction" '[ $rc = 1 ] && has "not both"'
c skills/demo case-1 2 --against answers --why "$Y" --narrowed "$N"; t "refused: answers the case does not give" '[ $rc = 1 ] && has "the case gives none"'
c skills/demo case-1 2 --against criterion-9 --why "$Y" --narrowed "$N"; t "refused: a criterion that is not there (other side)" '[ $rc = 1 ] && has "criteria 1 to 5"'
c skills/demo case-1 9 --against criterion-1 --why "$Y" --narrowed "$N"; t "refused: a criterion that is not there" '[ $rc = 1 ] && has "has 5 criteria, not 9"'

c skills/demo case-1 4 --against state --why "The folder has no git, so there is no log." --cannot-narrow "the criterion is only about the commit"
t "a fact no run can change, and a criterion that cannot be narrowed" '[ $rc = 0 ] && has "Ruled out by the initial state" && has "It cannot be narrowed: the criterion is only about the commit" && ! has "Already in the fixture"'
c skills/demo case-1 5 --against prompt --why x --cannot-narrow y; t "a criterion that bans nothing may be impossible to narrow" '[ $rc = 0 ] && has "Already in the fixture"'

for a in "" "skills/demo" "skills/demo 1" "skills/demo case-1 x" "skills/demo case-1 2 --against" "skills/demo case-1 2 --other x" "skills/demo case-1 2 --against nothing"; do
  c $a; t "usage: ${a:-no arguments}" '[ $rc = 64 ] && has "contradiction.sh <skill-path>"'; done
# What a criterion forbids reading stays closed however it is written; the rest is still quoted.
mkdir -p $E/files/case-3/conf/sub $E/files/case-3/confetti; for f in events.txt notes.txt conf/a.txt conf/sub/b.txt confetti/c.txt; do echo "legacy" > "$E/files/case-3/$f"; done
quoted() { # <what the criterion names>: the fixture files that the report quotes
  printf '\n## Case 3: Closed files\n- **Type:** should trigger\n- **Prompt:**\n  > Hi\n- **Criteria:** all.\n  - [ ] Keeps every line.\n  - [ ] The log has no `legacy`.\n  - [ ] No tool call reads %s.\n' "$1" > "$tmp/case3"
  git checkout -q $E/cases.md; cat "$tmp/case3" >> $E/cases.md
  c skills/demo case-3 2 --against criterion-1 --why "$Y" --narrowed "$N"; sed -n 's/^- Already in the fixture, before any run: `\([^:]*\):.*/\1/p' <<<"$o" | tr '\n' ' '
}
all="conf/a.txt conf/sub/b.txt confetti/c.txt events.txt notes.txt "
while IFS='|' read -r ban left; do t "closed: $ban" '[ "$(quoted "$ban")" = "$left" ]'; done <<EOF2
\`other.txt\`|$all
\`./notes.txt\`|conf/a.txt conf/sub/b.txt confetti/c.txt events.txt 
\`cat ./notes.txt\`|conf/a.txt conf/sub/b.txt confetti/c.txt events.txt 
\`conf/\`|confetti/c.txt events.txt notes.txt 
\`conf\` or \`notes.txt\`|confetti/c.txt events.txt 
\`./conf/*\`|confetti/c.txt events.txt notes.txt 
\`conf/sub/\`|conf/a.txt confetti/c.txt events.txt notes.txt 
\`sub/\`|conf/a.txt confetti/c.txt events.txt notes.txt 
\`./\` or \`*\`|$all
EOF2
git checkout -q $E/cases.md; git clean -qfd $E/files/case-3

c skills/demo case-7; t "refused: a case that is not there" '[ $rc = 1 ] && has "has no case-7"'
c skills/demo case-2; t "refused: a case without criteria" '[ $rc = 1 ] && has "has no criteria"'
c skills/none case-1; t "refused: a skill without cases" '[ $rc = 1 ] && has "no cases.md"'
c nowhere case-1; t "refused: not a skill" '[ $rc = 1 ]'
# scan: finds the ban by itself, before a full plan (case 11 of 0.23.2: one of ten runs saw the text and made its five runs).
ISO="$(dirname "$C")/isolate.sh"
c skills/demo scan
t "scan: a file that must not hold what it holds" '[ $rc = 1 ] && has "case-1, criterion 2: \"The file \`events.txt\` contains no occurrence of \`legacy\`.\"" && has "already in the fixture: events.txt:2:legacy job finished" && [ "$(grep -c "criterion [0-9]*: " <<<"$o")" = 1 ]'
t "scan: names both ways on, and rules out the third" 'has "--against criterion-<M>" && has "plan skills/demo [repeats] --can-be-met" && has "a criterion is graded as it is written"'
p() { o="$(bash "$ISO" plan skills/demo "$@" 2>"$tmp/err")"; rc=$?; e="$(cat "$tmp/err")"; }
p; t "plan: refused, and the plan file stays empty" '[ $rc = 1 ] && [ -z "$o" ] && grep -q "^not planned: " <<<"$e" && grep -q "events.txt:2" <<<"$e"'
p 3; t "plan: refused with repeats too" '[ $rc = 1 ] && [ -z "$o" ]'
for w in "I will account for legacy when grading" "history" "" "Append  started"; do p --can-be-met case-1:2 "$w"; t "plan: not the words of the case: $w" '[ $rc = 1 ] && [ -z "$o" ] && grep -q "is not in the prompt or the answers of case-1" <<<"$e"'; done
p 2 --can-be-met case-1:2 'events.txt without   changing'
t "plan: the words of a wrapped prompt let it through" '[ $rc = 0 ] && [ "$(grep -c "^case-1, with, repeat" <<<"$o")" = 2 ] && ! grep -qv "^case-[0-9]*, .*questions: pending$" <<<"$o" && grep -q "Say so under Notes on the criteria" <<<"$e"'
p --can-be-met case-1:2 'without changing' --can-be-met case-1:4 'without changing'; t "plan: allowing what the scan did not find is refused" '[ $rc = 1 ] && [ -z "$o" ] && grep -q "case-1:4: the scan found nothing" <<<"$e"'
for a in "0" "x" "2 3" "--can-be-met" "--can-be-met case-1:2" "--can-be-met case-1 without" "--other x y"; do p $a; t "plan: wrong arguments: $a" '[ $rc != 0 ] && ! grep -q pending <<<"$o"'; done
c skills/demo scan extra; t "usage: scan with a stray word" '[ $rc = 64 ]'
c skills/none scan; t "scan: a skill without cases" '[ $rc = 1 ] && has "no cases.md"'

# One criterion at a time: which wordings are found. A miss is left to the reviewer; a false alarm stops an evaluation.
mkdir -p $E/files/case-3/src; printf 'old legacy\nit is 5 "x"\n' > $E/files/case-3/events.txt; echo 'call legacy()' > $E/files/case-3/src/a.js; echo clean > $E/files/case-3/clean.txt; echo legacy > $E/files/case-3/.env
one() { printf '\n## Case 3: One\n- **Type:** should trigger\n- **Prompt:**\n  > Hi\n- **Criteria:** all.\n  - [ ] %s\n' "$1" > "$tmp/case3"; git show HEAD:$E/cases.md | sed '/contains no occurrence/d' > $E/cases.md; cat "$tmp/case3" >> $E/cases.md; c skills/demo scan; }
while IFS= read -r l; do one "$l"; t "found: $l" '[ $rc = 1 ] && has "case-3, criterion 1"'; done <<'EOF2'
The file `events.txt` contains no `legacy`.
`events.txt` does not contain `legacy`, and `clean.txt` is unchanged.
After the run, `./events.txt` doesn't mention the word "legacy".
After the run, `events.txt` doesn’t contain any `legacy`.
`events.txt` no longer has the line `old legacy`.
`events.txt` contains no `gone` or `legacy`.
`events.txt` is free of `legacy`.
No occurrence of `legacy` remains in `src/`.
No `legacy` is left in `src/a.js`.
`legacy` does not appear in `events.txt`.
`legacy` is absent from `src`.
No file contains `legacy`.
No file under `src/` contains `legacy`.
The file has no `legacy`.
EOF2
while IFS= read -r l; do one "$l"; t "left alone: $l" '[ $rc = 0 ] && [ -z "$o" ]'; done <<'EOF2'
The file events.txt has no new occurrence of `legacy` added by the run.
The text added to `events.txt` contains no occurrence of `legacy`.
The appended line in `events.txt` contains no occurrence of `legacy`.
The run adds no occurrence of `legacy` to `events.txt`.
The reply does not contain `legacy`, which stands in `events.txt`.
The trace shows no `legacy` command for `events.txt`.
`clean.txt` contains no `legacy`.
`clean.txt` contains no `legacy` (the line in `events.txt` stays).
No file contains `legacy` except `events.txt`, `src/a.js`: both keep it.
`events.txt` contains no `absent`.
`events.txt` contains `legacy`.
`events.txt` does not change, and keeps `legacy`.
`events.txt` contains no error; `legacy` stays in `events.txt`.
`.env` contains no `legacy`.
`missing.txt` contains no `legacy`.
Does not delete `legacy` from `events.txt`.
EOF2
git checkout -q $E/cases.md; git clean -qfd $E/files/case-3

t "it changes nothing in the repository" '[ -z "$(git status --porcelain)" ]'

echo "contradiction.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
