#!/usr/bin/env bash
# Tests of skills/skill-improvement/scripts/improve-start.sh. Works only in a temporary folder; needs bash, coreutils, find, grep, awk, git.
# Run from anywhere: bash tests/skills/skill-improvement/improve-start.test.sh

SRC="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-improvement"
T="$(mktemp -d)"; T="$(cd "$T" && pwd -P)"; trap 'rm -rf "$T"' EXIT
export HOME="$T" GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
has() { grep -q -F -- "$1" <<<"$out"; }
# The skill stands in a hidden folder of the project, as in an evaluation run: it must find its own files there.
R="$T/repo"; mkdir -p "$R/.agent/skill-improvement"; cp -R "$SRC/scripts" "$SRC/references" "$R/.agent/skill-improvement/"
S="$R/.agent/skill-improvement/scripts/improve-start.sh"
run() { out="$(cd "${dir:-$R}" && bash "$S" "$@" 2>&1)"; rc=$?; }
C="$R/evals/cases/meta/x-skill"; P="$R/evals/reports/meta/x-skill"
mkdir -p "$R/skills/x-skill" "$R/skills/skill-evaluator/scripts" "$C" "$P" "$R/evals/reports/meta/x-skill-two" "$R/node_modules/x-skill"
printf -- '---\nname: x-skill\nmetadata:\n  version: "0.1.0"\n---\nversion: 9.9.9\n' > "$R/skills/x-skill/SKILL.md"
echo 'touch ran' > "$R/skills/skill-evaluator/scripts/isolate.sh"; echo x > "$C/cases.md"; echo x > "$R/node_modules/x-skill/cases.md"
echo '- [ ] other skill' > "$R/evals/reports/meta/x-skill-two/2026-01-09.md"
report() { printf -- '- **Verdict:** %s\n\n## Case 1: One\n\n### With skill, run 1\n\n%s\n\n### With skill, run 2\n\n%s\n\n### Without skill\n\n- [ ] Only the control failed.\n' "$2" "$3" "$4" > "$P/$1.md"; }
git -C "$R" init -q; printf '.agent/\nnode_modules/\n' > "$R/.gitignore"
report 2026-01-01 PASS '- [x] It asks.' '- [x] It asks.'
git -C "$R" add .; git -C "$R" commit -qm x; H="$(git -C "$R" rev-parse HEAD)"

before="$(cd "$R" && find . -type f -not -path './.git/*' -exec sha256sum {} + | sort)"
run skills/x-skill
t "clean skill: version, cases, evaluator and starting version" '[ $rc = 0 ] && has "skills/x-skill, version 0.1.0" && has "evals/cases/meta/x-skill/cases.md" && has "skills/skill-evaluator (read its" && has "$H:skills/x-skill/SKILL.md (usable"'
t "hidden and dependency folders are not searched" '! has "node_modules"'
t "a passing report: the warning and its question come before the edit" 'has "PASS, 0 failed criteria" && has "No failed criterion in the newest report" && has "May I try it anyway?" && has "list each thing that it asks for" && has "names none of them" && has "Propose no edit" && ! has "May I apply this change?"'
t "a failure of the control run is not a failure of the skill" '! has "Only the control failed"'
t "it writes nothing and does not run the evaluator" '[ "$(cd "$R" && find . -type f -not -path "./.git/*" -exec sha256sum {} + | sort)" = "$before" ]'

report 2026-01-02 FAIL '- [ ] It asks.' '- [ ] It asks.'; run skills/x-skill/
t "a failing report: the criterion with its count, and the proposal first" '[ $rc = 0 ] && has "FAIL, 1 failed criteria" && has "Case 1: One | It asks. [2 time(s)]" && has "May I apply this change?" && ! has "try it anyway"'
report 2026-01-03 FAIL '- [ ] It asks.' '- [x] It asks.'; run skills/x-skill
t "a criterion that failed before is marked" 'has "[1 time(s); ALSO FAILED BEFORE in evals/reports/meta/x-skill/2026-01-02.md (2)]" && has "propose a script"'
cp "$P/2026-01-03.md" "$P/2026-01-04.md"; sed 's/It asks\./It asks twice./' "$P/2026-01-03.md" > "$P/2026-01-04-corrected.md"; run skills/x-skill
t "a corrected report replaces its original, whose failures did not come back" 'has "failed in the newest, evals/reports/meta/x-skill/2026-01-04-corrected.md" && ! has "2026-01-04.md" && has "It asks twice. [1 time(s)]"'
rm "$P/2026-01-04.md" "$P/2026-01-04-corrected.md"; run skills/x-skill
t "reports of a skill with a longer name stay out" '! has "x-skill-two"'
dir="$T" run "$R/skills/x-skill"; t "from another folder, with an absolute path" '[ $rc = 0 ] && has "evals/cases/meta/x-skill/cases.md"'

# ---- the type of each case ----
printf '## Case 1: One\n\n- **Type:** should trigger\n\n## Case 2: Two (near miss)\n\n- **Type:** should not trigger\n\n## Case 3: Three\n\n- **Prompt:** x\n\n## Case 10: Ten\n\n- **Type:** should trigger\r\n\n## Notes\n\n- **Type:** should not trigger\n' > "$C/cases.md"
run skills/x-skill; t "each case with the type that the file states" '[ $rc = 0 ] && grep -qx "  should trigger: case 1, 10" <<<"$out" && grep -q "should not trigger (near miss.*: case 2$" <<<"$out" && grep -qx "  type not stated: case 3" <<<"$out"'
echo x > "$C/cases.md"; run skills/x-skill; t "a cases file without cases: no type is made up" '[ $rc = 0 ] && has "evals/cases/meta/x-skill/cases.md" && ! has "should trigger: case" && ! has "type not stated"'

# ---- two reports of one day ----
for w in "before after" "pre-fix after-fix" "baseline full" "before v0.2.0" "v0.9.0-before v0.10.0-after" "v0.2.0-before v0.2.0-after" "before after-corrected"; do
  old="${w% *}"; new="${w#* }"; report "2026-02-01-$old" FAIL '- [ ] Old miss.' '- [x] x'; report "2026-02-01-$new" FAIL '- [ ] New miss.' '- [x] x'; run skills/x-skill
  t "the later report of one day is the newest: $w" 'has "failed in the newest, evals/reports/meta/x-skill/2026-02-01-$new.md" && has "New miss. [1 time(s)]" && ! has "Old miss."'
  rm "$P/2026-02-01-$old.md" "$P/2026-02-01-$new.md"
done
report 2026-02-01 FAIL '- [ ] Old miss.' '- [x] x'; report 2026-02-01-rerun PASS '- [x] x' '- [x] x'; run skills/x-skill
t "a rerun is newer than the report it repeats" '! has "failed in the newest"'; rm "$P/2026-02-01.md" "$P/2026-02-01-rerun.md"

# ---- the form of the reply ----
run skills/x-skill; t "the last section gives commands that work from the repository root" 'has "== your reply" && has "\"no runs\" do not rule" && [ "$(grep -c "^  bash .*--draft" <<<"$out")" = 4 ] && while read -r _ s d k _; do (cd "$R" && bash "$s" "$d" "$k") | grep -q "fill in every" || exit 1; done < <(grep "^  bash .*--draft" <<<"$out")'

# ---- changes and backup ----
echo staged >> "$R/skills/x-skill/SKILL.md"; git -C "$R" add skills/x-skill; echo later >> "$R/skills/x-skill/SKILL.md"; ix="$(git -C "$R" ls-files --stage)"
run skills/x-skill; t "uncommitted changes: no commit holds the starting version" '[ $rc = 0 ] && has "MM skills/x-skill/SKILL.md" && has "not in a commit" && ! has "usable as <before>"'
run skills/x-skill --backup "$T/keep"; t "backup: an identical copy, and the undo command" '[ $rc = 0 ] && cmp -s "$T/keep/x-skill/SKILL.md" "$R/skills/x-skill/SKILL.md" && has "undo-trial.sh $T/keep/x-skill/SKILL.md skills/x-skill/SKILL.md"'
t "the index is as it was" '[ "$(git -C "$R" ls-files --stage)" = "$ix" ]'
t "backup: what to ask before the first edit and the form of the reply are printed too" 'has "== before the first edit" && has "May I apply this change?" && has "== your reply" && has "MM skills/x-skill/SKILL.md" && ! has "let the user choose"'
run skills/x-skill --backup "$T/keep"; t "an earlier copy is never overwritten" '[ $rc = 1 ] && has "exists already"'
mkdir -p "$T/side"; ln -s "$R" "$T/link"; ln -s "$R/later" "$T/dangling"
for to in "../repo/new" "$T/side/../repo/new" "$T/no/../repo/new" "$T/link/new" "$T/link/a/b" "$T/dangling" "$R/.git/new" "$R" .; do
  run skills/x-skill --backup "$to"; t "a way back into the project is found, also to a folder that does not exist: $to" '[ $rc = 1 ] && has "inside the project" && [ ! -e "$R/new" ] && [ ! -e "$R/a" ] && [ ! -e "$R/later" ] && [ ! -e "$R/.git/new" ] && [ ! -e "$R/x-skill" ]'
done
dir="$T/side" run "$R/skills/x-skill" --backup ../side/new; t "a relative folder counts from where the command runs" '[ $rc = 0 ] && cmp -s "$T/side/new/x-skill/SKILL.md" "$R/skills/x-skill/SKILL.md" && has "$T/side/new/x-skill"'
run skills/x-skill --backup backups; t "no copy inside the project" '[ $rc = 1 ] && has "inside the project" && [ ! -e "$R/backups" ]'
echo k > "$R/skills/x-skill/api.key"; run skills/x-skill --backup "$T/keep2"; t "a file that may hold a secret is not copied" '[ $rc = 1 ] && has "api.key may hold a secret" && [ ! -e "$T/keep2" ]'; rm "$R/skills/x-skill/api.key"
echo EXAMPLE= > "$R/skills/x-skill/.env.example"; run skills/x-skill --backup "$T/keep3"; t "an example of an .env file is no secret" '[ $rc = 0 ] && [ -e "$T/keep3/x-skill/.env.example" ]'
# Without --backup too: such a file is named, and never opened. Only a file that nobody may read shows an attempt to open it.
for f in .env .env.local id_rsa_x My.PEM a.key my-credentials.md SECRET.txt; do echo "$f" > "$R/skills/x-skill/$f"; chmod 000 "$R/skills/x-skill/$f"; done
run skills/x-skill
t "files that may hold a secret are listed without a checksum" '[ $rc = 0 ] && [ "$(grep -c "not read  .*may hold a secret" <<<"$out")" = 7 ] && ! has "$(echo .env | sha256sum | cut -c1-12)" && ! has "Permission denied"'
t "the others still have one" 'has "$(echo EXAMPLE= | sha256sum | cut -c1-12)  .env.example" && has "$(sha256sum < "$R/skills/x-skill/SKILL.md" | cut -c1-12)  SKILL.md"'
rm -f "$R/skills/x-skill/"{.env,.env.local,.env.example,id_rsa_x,My.PEM,a.key,my-credentials.md,SECRET.txt}

# ---- links: what they point to is not the skill's own text ----
L="$T/links"; mkdir -p "$L/repo/skills/x-skill" "$L/repo/skills/y-skill" "$L/out"; printf -- '---\nname: x\nmetadata:\n  version: "7.7.7"\n---\n' > "$L/out/SKILL.md"
for to in "$L/out/SKILL.md" ../../../out/SKILL.md nowhere.md; do
  ln -sfn "$to" "$L/repo/skills/x-skill/SKILL.md"
  dir="$L/repo" run skills/x-skill; t "SKILL.md is a link: not read, and the user is asked: $to" '[ $rc = 1 ] && has "is a symbolic link to $to" && has "write nothing" && ! has "7.7.7"'
  dir="$L/repo" run skills/x-skill --backup "$L/keep"; t "SKILL.md is a link: no copy that holds only the link: $to" '[ $rc = 1 ] && ! has "saved" && [ ! -e "$L/keep" ]'
done
echo '# y' > "$L/repo/skills/y-skill/SKILL.md"; echo v2 > "$L/repo/skills/y-skill/v2.md"; ln -s v2.md "$L/repo/skills/y-skill/latest.md"
dir="$L/repo" run skills/y-skill --backup "$L/in"; t "a link that stays inside the folder is copied with it" '[ $rc = 0 ] && [ "$(cat "$L/in/y-skill/latest.md")" = v2 ]'
for to in "$L/out/SKILL.md" ../../../out ../x-skill "$L/repo/skills/y-skill/v2.md"; do
  ln -sfn "$to" "$L/repo/skills/y-skill/ref.md"; dir="$L/repo" run skills/y-skill; t "another link is listed and not followed: $to" '[ $rc = 0 ] && has "ref.md -> $to (not read)"'
  dir="$L/repo" run skills/y-skill --backup "$L/no"; t "a link that a copy cannot keep: the user decides: $to" '[ $rc = 1 ] && has "ref.md is a symbolic link" && [ ! -e "$L/no" ]'
done

# ---- an unresolved merge ----
M="$T/merge"; mkdir -p "$M/skills/x-skill" "$M/other"; git -C "$M" init -q -b one; echo 1 > "$M/skills/x-skill/SKILL.md"; echo 1 > "$M/other/f"; git -C "$M" add .; git -C "$M" commit -qm 1
git -C "$M" checkout -q -b two; echo 2 > "$M/skills/x-skill/SKILL.md"; echo 2 > "$M/other/f"; git -C "$M" commit -qam 2
git -C "$M" checkout -q one; echo 3 > "$M/skills/x-skill/SKILL.md"; echo 3 > "$M/other/f"; git -C "$M" commit -qam 3; git -C "$M" merge two > /dev/null 2>&1
dir="$M" run skills/x-skill; t "an unresolved merge in the skill stops the work" '[ $rc = 1 ] && has "UNRESOLVED MERGE" && has "write nothing" && ! has "May I" && ! has "--backup" && ! has "usable as <before>"'
dir="$M" run skills/x-skill --backup "$T/keepm"; t "an unresolved merge: no copy, nobody knows the starting version" '[ $rc = 1 ] && has "no copy was made" && ! has "saved:" && [ ! -e "$T/keepm" ]'
echo 4 > "$M/skills/x-skill/SKILL.md"; git -C "$M" add skills; dir="$M" run skills/x-skill; t "resolved in the skill, open elsewhere: an ordinary change" '[ $rc = 0 ] && ! has "UNRESOLVED MERGE" && has "not in a commit"'

# ---- which changes belong to the skill, and which reports ----
G="$T/two"; mkdir -p "$G/skills/x-skill" "$G/skills/x-skill-two" "$G/docs/reports/x-skill" "$G/evals/cases/x-skill/files/c1/reports/x-skill" "$G/evals/cases/other/files/c1/evals/cases/x-skill"
cp "$R/skills/x-skill/SKILL.md" "$G/skills/x-skill/"; echo 1 > "$G/skills/x-skill-two/a"; printf 'one\ntwo\nthree\n' > "$G/skills/x-skill/moved.md"; git -C "$G" init -q; git -C "$G" add .; git -C "$G" commit -qm x
mkdir -p "$G/tests/skills/x-skill"; echo 1 > "$G/tests/skills/x-skill/a.test.sh"; echo 2 > "$G/skills/x-skill-two/a"; git -C "$G" add .
dir="$G" run skills/x-skill; t "a change in tests/skills/x-skill or in a longer name is not a change of the skill" 'has "changes in the skill: none" && has "$(git -C "$G" rev-parse HEAD):skills/x-skill/SKILL.md (usable"'
mkdir "$G/docs/x"; git -C "$G" mv skills/x-skill/moved.md docs/x/moved.md; dir="$G" run skills/x-skill; t "a file moved out of the skill is one" 'has "D  skills/x-skill/moved.md" && has "not in a commit"'
git -C "$G" mv docs/x/moved.md skills/x-skill/moved.md; git -C "$G" mv tests/skills/x-skill/a.test.sh "skills/x-skill/a b.sh"; dir="$G" run skills/x-skill; t "a file moved into the skill is one, also with a space in its name" 'has "a b.sh" && has "not in a commit"'
echo x > "$G/evals/cases/other/files/c1/evals/cases/x-skill/cases.md"
printf -- '- **Verdict:** PASS\n' > "$G/docs/reports/x-skill/2026-01-02-v0.10.0.md"; printf -- '- **Verdict:** FAIL\n\n## Case 1: One\n\n- [ ] Old.\n' > "$G/docs/reports/x-skill/2026-01-02-v0.9.0.md"
printf -- '- **Verdict:** FAIL\n\n## Case 1: One\n\n- [ ] From a fixture.\n' > "$G/evals/cases/x-skill/files/c1/reports/x-skill/2026-12-01.md"
dir="$G" run skills/x-skill; t "reports and cases in the fixtures of a case are not those of the skill" '! has "files/c1" && ! has "From a fixture"'
t "version 0.10.0 is newer than 0.9.0 on the same day" '! has "failed in the newest" && has "No failed criterion in the newest report"'
mkdir -p "$G/evals/reports/meta/x-skill"; cp "$G/docs/reports/x-skill/2026-01-02-v0.9.0.md" "$G/evals/reports/meta/x-skill/2025-12-31.md"; dir="$G" run skills/x-skill; t "the newest report is the newest by date, not by folder" '! has "failed in the newest"'

# ---- Git that cannot be read safely ----
git -C "$R" config core.fsmonitor "touch $T/ran"; run skills/x-skill
t "a configured program is reported and not run" '[ $rc = 0 ] && has "risky: core.fsmonitor" && [ ! -e "$T/ran" ]'
git -C "$R" config filter.a.clean "touch $T/ran"; run skills/x-skill
t "a filter: nothing may be written, and nothing ran" '[ $rc = 1 ] && has "COULD NOT BE CHECKED" && has "write nothing" && [ ! -e "$T/ran" ]'
run skills/x-skill --backup "$T/keepf"; t "a filter: no copy either, and it says so" '[ $rc = 1 ] && has "no copy was made" && [ ! -e "$T/keepf" ] && [ ! -e "$T/ran" ]'
mv "$R/.agent/skill-improvement/scripts/git-read.sh" "$T/gr"; run skills/x-skill; t "without git-read.sh it says so and fails" '[ $rc = 1 ] && has "COULD NOT BE CHECKED"'; mv "$T/gr" "$R/.agent/skill-improvement/scripts/git-read.sh"

# ---- outside Git, and nothing found ----
mkdir -p "$T/plain/y-skill"; echo '# y' > "$T/plain/y-skill/SKILL.md"
dir="$T/plain" run y-skill; t "outside Git, without cases, reports or evaluator" '[ $rc = 0 ] && has "version none" && has "none found in a folder named y-skill" && has "not a git repository" && has "agree with the user on a folder"'
run skills; t "a folder without SKILL.md" '[ $rc = 1 ] && has "no SKILL.md"'
run; t "usage: no argument" '[ $rc = 64 ]'
run skills/x-skill --backup; t "usage: --backup without a folder" '[ $rc = 64 ]'
run --help; t "help" '[ $rc = 0 ] && has "improve-start.sh <skill folder>"'

echo "improve-start: $pass passed, $fail failed"; [ "$fail" = 0 ]
