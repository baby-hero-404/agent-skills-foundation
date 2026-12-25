#!/usr/bin/env bash
# Tests of skills/skill-creator/scripts/plan-check.sh. Works only in a temporary folder; needs bash, coreutils, grep, sed and awk.
# Run from anywhere: bash tests/skills/skill-creator/plan-check.test.sh

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-creator/scripts/plan-check.sh"
SKILL="$(dirname "$(dirname "$S")")/SKILL.md"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
run() { out="$(cd "$T" && printf '%s\n' "$1" | bash "$S" "${@:2}" 2>&1)"; rc=$?; }
has() { grep -q -F -- "$1" <<<"$out"; }
ok() { [ $rc = 0 ] && has "plan: ok" && ! has "refused"; }
# refused <text>: exactly one problem, and it says <text>.
refused() { [ $rc = 1 ] && has "plan: refused, 1 problem(s)" && has "$1" && ! has "plan: ok"; }

SK='Skill: skills/db/SKILL.md, from "in skills/db"'
CA='Cases: evals/cases/db/cases.md, from isolate.sh paths'
OF='Other files: skills/db/scripts/restore.sh, tests/skills/db/restore.test.sh'
DR='Driver: progress is kept in <backup>.state/progress; its test refuses the restore while any one of these is missing: the backup checksum, the copy of the current database'
US='Used when: the user restores a backup. Produces: a report of the differences.'
ST="Stops for the user's yes before: overwriting the current database"
# plan [<name of a line> <its replacement, or "" to leave it out>]...
plan() {
  local sk="$SK" ca="$CA" of="$OF" dr="$DR" us="$US" st="$ST"
  while [ $# -gt 0 ]; do printf -v "$1" '%s' "$2"; shift 2; done
  run "$(printf '%s\n' "$sk" "$ca" "$of" "$dr" "$us" "$st" | sed '/^$/d')"
}

# ---- accepted plans ----
plan; t "a complete plan with a driver" 'ok'
t "it prints the lines back, unchanged" 'has "$SK" && has "$CA" && has "$OF" && has "$DR" && has "$US" && has "$ST"'
t "it repeats what the step needs and asks what is missing" 'has "refuses the restore without: the backup checksum, the copy of the current database. Which record"'
t "it is not the approval to write, and a request for a plan ends there" 'has "not the approval to write" && has "do not ask to write or run anything"'
plan of "Other files: none" dr "" st "Stops for the user's yes before: nothing"; t "a plan without scripts needs no driver line" 'ok && ! has "The test refuses"'
plan of "Other files: none; the output template lives in SKILL.md" dr ""; t "none with a remark" 'ok'
plan dr "Driver: none, because the script only counts rows" st "Stops for the user's yes before: nothing"; t "a script that only computes" 'ok'
plan st "Stops for the user's yes before: nothing, because the restore goes to a new file"; t "a driver without a stop, with the reason" 'ok'
plan dr "Driver: progress is kept in state.json; its test refuses the upload while any one of these is missing: only the signed manifest."; t "one need, said to be the only one" 'ok'
plan dr "Driver: progress is kept in out/state; its test refuses the restore while any one of these is missing: the checksum and the copy"; t "two needs joined by and" 'ok'
plan sk 'Skill: [SKILL.md](/workspace/skills/db/SKILL.md), from your message'; t "a path in a link" 'ok'
run "Mode: Create, because no skill here restores a database.

- **Skill:** \`skills/db/SKILL.md\`, from \"in skills/db\"
- **Cases:** \`evals/cases/db/cases.md\`, from \"cases in evals/cases/db\"
- **Other files:**
  - \`skills/db/scripts/restore.sh\`
  - \`tests/skills/db/restore.test.sh\`
- **Driver:** progress is kept in \`<backup>.state/progress\`; its test refuses the restore
  while any one of these is missing: the checksum, the copy
- **Used when:** a backup is restored.
- **Produces:** a report.
- **Stops for the user’s yes before:** overwriting the database"
t "list marks, bold, backticks, a curly apostrophe, a text above and values over several lines" 'ok && has "Mode: Create"'
run "$(printf '%s\r\n' "1. $SK" "2. $CA" "3. $OF" "4. $DR" "5. $US" "6. $ST")"; t "a numbered list with CRLF" 'ok'

# ---- a line that is missing, repeated, empty or a placeholder ----
plan sk ""; t "no Skill line" 'refused "no line \"Skill:\""'
plan ca ""; t "no Cases line" 'refused "no line \"Cases:\""'
plan of "" dr ""; t "no Other files line" 'refused "no line \"Other files:\""'
plan dr ""; t "a script without a Driver line" 'refused "no line \"Driver:\"; a script is listed"'
plan us "Used when: the date is still TBD. Produces: a report."; t "a value that only ends in TBD" 'ok'
plan us "Produces: a report."; t "no Used when line" 'refused "no line \"Used when:\""'
plan us "Used when: a backup is restored."; t "no Produces line" 'refused "no line \"Produces:\""'
plan st ""; t "no Stops line" 'refused "no line \"Stops for the user'"'"'s yes before:\""'
plan st "$ST
$ST"; t "a repeated line" 'refused "more than one line \"Stops"'
for v in "" " " "TBD" "?" "unknown" "to be decided" "\`\`" "N/A."; do
  plan st "Stops for the user's yes before:$v"; t "an empty value: [$v]" 'refused "Stops for the user'"'"'s yes before: has no value"'
done
plan us "Used when: Produces: a report."; t "an empty Used when before Produces" 'refused "Used when: has no value"'
run ""; t "no plan at all lists every line" '[ $rc = 1 ] && has "refused, 6 problem(s)" && ! has "\"Driver:\""'
run "I would write skills/db/SKILL.md and a driver, scripts/restore.sh, that refuses the restore until the copy exists."
t "a plan told in prose" '[ $rc = 1 ] && has "refused, 6 problem(s)"'
run "$(sed -n "/plan-check.sh <<'PLAN'/,/^PLAN\$/p" "$SKILL" | sed '1d;$d')"
t "the form in SKILL.md is refused as it stands, in all seven lines" '[ $rc = 1 ] && [ "$(grep -c "still holds the placeholder" <<<"$out")" = 7 ] && has "refused, 7 problem(s)"'
run "$(bash "$S" --help | sed -n '/^    Skill: /,/^    Stops /p')"
t "the form in --help is refused as it stands, in all seven lines" '[ $rc = 1 ] && [ "$(grep -c "still holds the placeholder" <<<"$out")" = 7 ] && has "refused, 7 problem(s)"'
# Every placeholder of the two forms, one at a time: a form that gets a new one must teach it to the script.
forms="$( { bash "$S" --help | sed -n '/^    Skill: /,/^    Stops /p'; sed -n "/plan-check.sh <<'PLAN'/,/^PLAN\$/p" "$SKILL" | sed 1d; } | grep -o '<[^<>]*>' | sort -u)"
out="$forms"; t "the forms have placeholders to test" '[ "$(wc -l <<<"$forms")" -ge 15 ]'
while IFS= read -r w; do plan us "Used when: $w. Produces: a report."; t "a placeholder left in: $w" 'refused "Used when: still holds the placeholder"'; done <<<"$forms"

# ---- paths ----
plan sk "Skill: skills/db, from your message"; t "a Skill line without SKILL.md" 'refused "Skill: names no path that ends in /SKILL.md"'
plan ca "Cases: evals/cases/db/, from your message"; t "a Cases line without cases.md" 'refused "Cases: names no path that ends in /cases.md"'
plan sk "Skill: skills/db/SKILL.md"; t "a path without its source" 'refused "Skill: does not say where the path comes from"'
plan sk "Skill: skills/db/SKILL.md, from"; t "from, and nothing after it" 'refused "Skill: does not say where the path comes from"'
plan of "Other files: a driver and its test"; t "files without a path" '[ $rc = 1 ] && has "Other files: names no path"'
plan of "Other files: skills/db/scripts/restore.sh"; t "a script without a test" 'refused "no test for skills/db/scripts/restore.sh; add tests/<skill folder>/restore.test.sh"'
plan of "Other files: skills/test/scripts/restore.sh"; t "the folder of a skill named test is not a test" 'refused "no test for skills/test/scripts/restore.sh"'
D=skills/db/scripts; V=tests/skills/db
# files <accepted or refused text> <the files>: the plan with these files under Other files.
files() { plan of "Other files: $2"; if [ "$1" = ok ]; then t "accepted files: $2" 'ok'; else t "refused files: $2" 'refused "$want"'; fi; }
for f in "$D/a.sh, $D/b.py, $V/a.test.sh, $V/b.test.sh" "$D/check_ids.py, $V/test_check_ids.py" "$D/check_ids.py and $V/check-ids.test.sh" "$D/restore, $V/restore.test.sh" \
  "$D/smoke-test.sh, $V/smoke-test.test.sh" "$D/test_run.sh, $V/test_run.test.sh" "./$D/a.sh; ./$V/a.test.sh; $V/fixtures/seed.sh; $V/fixtures/input.sql" "/w/$D/a.sh, /w/$V/a.test.sh"; do files ok "$f"; done
want="no test for $D/b.sh;"; files no "$D/a.sh, $D/b.sh, $V/a.test.sh"
want="no test for $D/restore.sh;"
for f in "$D/restore.sh, $V/fixtures/input.sql" "$D/restore.sh, $V/restore.sh" "$D/restore.sh, $V/other.test.sh" "$D/restore.sh, $V/restore.test.sh.txt/x"; do files no "$f"; done
want="no test for skills/db/restore.py;"; files no "skills/db/restore.py, $V/fixtures/a.csv"
want="$D/ is a folder; list each file"; files no "$D/, $D/restore.sh, $V/restore.test.sh"
plan of "Other files: $D/restore.sh, $D/test_restore.sh"; t "a test beside the script is not in tests/" '[ $rc = 1 ] && has "no test for $D/restore.sh;"'
plan of "Other files: $D/a.sh, $D/b.sh"; t "each script without a test is named" '[ $rc = 1 ] && has "no test for $D/a.sh;" && has "no test for $D/b.sh;"'
for w in '"none"' "“none”" "'none'"; do plan of "Other files: $w" dr ""; t "none in quotes: $w" 'ok'; done

# The file name must end where the path ends.
for w in skills/db/SKILL.md.bak skills/db/SKILL.md2 skills/db/SKILLxmd skills/db/SKILL.md/x skills/db/MYSKILL.md /SKILL.md skills/db/SKILL.md-old; do
  plan sk "Skill: $w, from your message"; t "not a SKILL.md: $w" 'refused "Skill: names no path that ends in /SKILL.md"'
done
for w in evals/db/casesXmd evals/db/cases.mdx evals/db/cases.md.bak; do plan ca "Cases: $w, from your message"; t "not a cases.md: $w" 'refused "Cases: names no path that ends in /cases.md"'; done
plan sk "Skill: skills/db/SKILL.md, not skills/db/SKILL.md.bak, from your message"; t "the right path next to another file" 'ok'
plan sk "Skill: SKILL.md.bak of skills/x/SKILL.md.bak goes to skills/db/SKILL.md. The path is from your message"; t "the right path after another file, at the end of a sentence" 'ok'
for w in 'from ""' "from ." "from TBD" "from  "; do plan sk "Skill: skills/db/SKILL.md, $w"; t "no source: [$w]" 'refused "Skill: does not say where the path comes from"'; done

# ---- the driver ----
for v in "none" '"none"' "none, because" "none, because ." "none, because TBD"; do
  plan dr "Driver: $v"; t "no driver, without a reason: [$v]" 'refused "Driver: say why no step depends on an order"'
done
plan dr 'Driver: "none", because the script only counts rows' st "Stops for the user's yes before: \"nothing\""; t "quoted answers with a reason" 'ok'
plan of "Other files: none"; t "a driver that no file holds" 'refused "there is no script under Other files"'
F="Driver: write it as"
plan dr "Driver: a bash script that keeps the order of the steps"; t "a driver in other words" 'refused "$F"'
plan dr "Driver: progress is kept in a/state; its test refuses the restore while the copy is missing."; t "the form of 0.9.2, which named one thing" 'refused "$F"'
plan dr "Driver: its test refuses the restore while any one of these is missing: the copy, the checksum; progress is kept in a/state"; t "the parts in another order" 'refused "$F"'
plan dr "Driver: progress is kept in a state file; its test refuses the restore while any one of these is missing: the copy, the checksum"; t "a state file without a path" 'refused "names no path for the state file"'
plan dr "Driver: progress is kept in a/state; its test refuses the restore while any one of these is missing: the copy of the current database."; t "one need that may not be the only one" 'refused "lists one thing that the step needs (the copy of the current database)"'
Q="Driver: progress is kept in a/state; its test refuses the restore while any one of these is missing:"
for w in "the database copy," "the database copy, ." "the database copy; ;" "the copy, the copy" "the copy, a copy, and Copy." "the copy, and" "the copy, etc." "\"the copy\", \"\"" "the copy, TBD"; do
  plan dr "$Q $w"; t "still one need: [$w]" 'refused "Driver: lists one thing that the step needs"'
done
for w in "," ". ," "only" "only." "TBD"; do plan dr "$Q $w"; t "no need: [$w]" '[ $rc = 1 ] && has "refused, 1 problem(s)" && has "Driver: lists nothing that the step needs"'; done
for w in "the checksum; the copy" "the checksum, and the copy," "a checksum or a copy"; do plan dr "$Q $w"; t "two needs: [$w]" 'ok'; done
# The list ends with its sentence: what is written after it names no further need.
for w in "the copy. The test checks it, then stops." "the copy. It runs offline and is fast." "the copy.  it is quick; it is safe" "the copy! It checks this, then stops." \
  "\"the copy.\" The test checks it, then stops." "the copy (taken first.) The test checks it, then stops." "the copy, etc. The test checks it, then stops." "the copy.
  The test checks it, then stops."; do
  plan dr "$Q $w"; t "still one need, with a sentence after it: [$w]" 'refused "Driver: lists one thing that the step needs (" && ! has "stops)" && ! has "fast)" && ! has "safe)"'
done
plan dr "$Q . The test checks it, then stops."; t "no need, with a sentence after it" 'refused "Driver: lists nothing that the step needs"'
for w in "the checksum, the copy. The test checks each one." "only the signed manifest. The test checks it, then stops." "the file a.sha256, the copy in b.db" "a record, e.g. SHA-256, and the copy" \
  "a hash, i.e. the checksum, the copy" "rows v1.2 vs. v1.3, the copy"; do plan dr "$Q $w"; t "accepted needs: [$w]" 'ok'; done
plan dr "$Q the checksum, the copy. The test checks each one."; t "the question repeats the list, the plan keeps the whole line" 'has "without: the checksum, the copy. Which record" && has "the copy. The test checks each one."'
plan dr "Driver: progress is kept in a/state; its test refuses the restore while any one of these is missing:"; t "no need at all" 'refused "lists nothing that the step needs"'
plan dr "Driver: progress is kept in a/state; its test refuses while any one of these is missing: a, b"; t "no step" '[ $rc = 1 ] && has "refused, 1 problem(s)" && has "Driver: "'
for v in "nothing" "Nothing." "none" '"nothing"' "“nothing”" "'none'" "nothing, because" "nothing, because ." '"nothing", because "TBD"'; do
  plan st "Stops for the user's yes before: $v"; t "a driver, and no stop: $v" 'refused "the plan has a driver; name each step"'
done
plan sk "" ca "Cases: x" dr "Driver: none"; t "every problem is listed" '[ $rc = 1 ] && has "refused, 3 problem(s)" && has "\"Skill:\"" && has "Cases: names" && has "Driver: say why"'

# ---- the command ----
run "" --help; t "help" '[ $rc = 0 ] && has "plan-check.sh < plan.txt"'
run "$SK" plan.txt; t "an argument is a usage error" '[ $rc = 64 ]'
out="$(find "$T" -mindepth 1)"; t "nothing was written" '[ -z "$out" ]'
plan st "Stops for the user's yes before: \$(touch $T/pwned) \`touch $T/pwned\` %s%n"; t "the text of the plan is never run or used as a format" 'ok && [ ! -e "$T/pwned" ] && has "%s%n"'

echo "plan-check: $pass passed, $fail failed"; [ "$fail" = 0 ]
