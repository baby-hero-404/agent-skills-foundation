#!/usr/bin/env bash
# Tests for scripts/isolate.sh. Run: bash skills/skill-evaluator/evals/isolate.test.sh
# Works in a temporary repository; touches nothing else.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
S="$here/scripts/isolate.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
tmp="$(mktemp -d)"; outside="$(mktemp -d)"; mkdir "$outside/sk"; trap 'rm -rf "$tmp" "$outside"' EXIT
cd "$tmp" && git init -q && mkdir -p skills/demo/evals/files/case-1 && echo x > skills/demo/SKILL.md && echo secret > skills/demo/evals/cases.md \
  && echo fx > skills/demo/evals/files/case-1/a.txt && echo root > AGENTS.md && git add -A && git -c user.name=t -c user.email=t@l commit -qm init

out="$(bash "$S" baseline skills/demo)"; snap="$(sed -n 's/^snapshot: //p' <<<"$out")"
t "baseline: commit, clean, snapshot" '[ -f "$snap" ] && grep -q "uncommitted changes: no" <<<"$out"'
echo y >> skills/demo/SKILL.md
t "baseline: uncommitted skill change" 'bash "$S" baseline skills/demo | grep -q "uncommitted changes: yes"'
git checkout -q skills/demo/SKILL.md
t "baseline: missing skill refused" '! bash "$S" baseline skills/none >/dev/null'

rd="$(bash "$S" run skills/demo case-1 fixture with | sed -n 's/^run dir: //p')"
t "fixture: only fixture files, committed" '[ -f "$rd/repo/a.txt" ] && [ ! -e "$rd/repo/AGENTS.md" ] && [ -z "$(git -C "$rd/repo" status --porcelain)" ]'
t "fixture with skill: skill copied, evals removed" '[ -f "$rd/skill/demo/SKILL.md" ] && [ ! -e "$rd/skill/demo/evals" ]'
rd2="$(bash "$S" run skills/demo case-9 fixture | sed -n 's/^run dir: //p')"
t "fixture: no fixture folder gives empty repo, no skill copy" '[ -d "$rd2/repo/.git" ] && [ ! -e "$rd2/skill" ]'
rd3="$(bash "$S" run skills/demo case-1 project with | sed -n 's/^run dir: //p')"
t "project: worktree has project files, not the skill" '[ -f "$rd3/repo/AGENTS.md" ] && [ ! -e "$rd3/repo/skills/demo" ] && [ -f "$rd3/repo/a.txt" ]'
rd4="$(bash "$S" run skills/demo case-1 plain | sed -n 's/^run dir: //p')"
t "plain: copy without the skill" '[ -f "$rd4/repo/AGENTS.md" ] && [ ! -e "$rd4/repo/skills/demo" ]'
rd5="$(bash "$S" run skills/demo case-1 plain with | sed -n 's/^run dir: //p')"
t "plain with: skill copy present" '[ -f "$rd5/skill/demo/SKILL.md" ]'
before="$(ls "${TMPDIR:-/tmp}" | wc -l)"
t "bad 4th argument refused, no folder left" '! bash "$S" run skills/demo case-1 fixture wth >/dev/null 2>&1 && [ "$(ls "${TMPDIR:-/tmp}" | wc -l)" -eq "$before" ]'
t "baseline outside the repository: not checked" 'o="$(bash "$S" baseline "$outside/sk")" && grep -q "not checked" <<<"$o"'
t "finish with extra argument refused" '! bash "$S" finish extra >/dev/null 2>&1'
t "bad mode refused" '! bash "$S" run skills/demo case-1 weird >/dev/null 2>&1'
t "preflight: tools present" 'bash "$S" preflight | grep -q "preflight: ok"'
t "preflight: a missing tool is named" 'o="$(PATH=/nonexistent /bin/bash "$S" preflight)"; [ $? -eq 1 ] && grep -q "^missing:.*awk" <<<"$o"'
printf '## Case 1: a\n- x\n\n## Case 2: b\n- y\n' > skills/demo/evals/cases.md && git add -A && git -c user.name=t -c user.email=t@l commit -qm cases
c1="$(git rev-parse HEAD)"
t "unchanged: skill and case at the same commit" 'bash "$S" unchanged skills/demo "$c1" | grep -q "^unchanged" && bash "$S" unchanged skills/demo "$c1" case-1 | grep -q "^unchanged"'
sed -i 's/- y/- z/' skills/demo/evals/cases.md
t "unchanged: an edit to case 2 does not change case 1" 'bash "$S" unchanged skills/demo "$c1" case-1 | grep -q "^unchanged"'
t "unchanged: an edit to case 2 is detected for case 2" 'o="$(bash "$S" unchanged skills/demo "$c1" case-2)"; [ $? -eq 1 ] && grep -q "case-2 text" <<<"$o"'
t "unchanged: evals/ edits do not count for the skill itself" 'bash "$S" unchanged skills/demo "$c1" | grep -q "^unchanged"'
echo z >> skills/demo/SKILL.md
t "unchanged: a SKILL.md edit is detected" 'o="$(bash "$S" unchanged skills/demo "$c1")"; [ $? -eq 1 ] && grep -q "skills/demo/SKILL.md" <<<"$o"'
git checkout -q skills/demo/SKILL.md skills/demo/evals/cases.md
echo new > skills/demo/evals/files/case-1/b.txt
t "unchanged: a new fixture file is detected for its case" 'o="$(bash "$S" unchanged skills/demo "$c1" case-1)"; [ $? -eq 1 ] && grep -q "b.txt" <<<"$o"'
rm skills/demo/evals/files/case-1/b.txt
t "unchanged: unknown commit and unknown case refused" '! bash "$S" unchanged skills/demo deadbeef >/dev/null && o="$(bash "$S" unchanged skills/demo "$c1" case-9)"; [ $? -eq 1 ]'
t "usage exit 64" 'bash "$S" >/dev/null 2>&1; [ $? -eq 64 ]'

t "check: unchanged" 'bash "$S" check "$snap" | grep -q unchanged'
echo stray > stray.txt
t "check: stray file detected" '! bash "$S" check "$snap" >/dev/null'
rm stray.txt
t "check: missing snapshot refused" '! bash "$S" check "$tmp/nope" >/dev/null'
# an already-modified file overwritten with other content keeps the same `git status` line
echo one > AGENTS.md; mkdir -p untracked/sub && echo a > untracked/sub/f.txt
snap2="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
t "check: modified file, same status" 'bash "$S" check "$snap2" | grep -q unchanged'
echo two > AGENTS.md
t "check: same status, different content detected" '! bash "$S" check "$snap2" >/dev/null'
echo one > AGENTS.md; echo b > untracked/sub/f.txt
t "check: content change inside an untracked folder detected" '! bash "$S" check "$snap2" >/dev/null'
git checkout -q AGENTS.md; rm -rf untracked

# cleanup removes only folders that `run` made
mkdir -p "$outside/fake/repo" "$outside/empty" "$outside/copied/repo"; echo keep > "$outside/fake/repo/keep.txt"
t "cleanup refuses a folder with repo/ but no marker" '! bash "$S" cleanup "$outside/fake" >/dev/null && [ -f "$outside/fake/repo/keep.txt" ]'
t "cleanup refuses an empty folder" '! bash "$S" cleanup "$outside/empty" >/dev/null && [ -d "$outside/empty" ]'
cp "$rd/.isolate-run-dir" "$outside/copied/"
t "cleanup refuses a marker copied from another run folder" '! bash "$S" cleanup "$outside/copied" >/dev/null && [ -d "$outside/copied/repo" ]'

for d in "$rd" "$rd2" "$rd3" "$rd4" "$rd5"; do bash "$S" cleanup "$d" >/dev/null; done
t "cleanup removes folders" '[ ! -e "$rd" ] && [ ! -e "$rd3" ]'
t "cleanup refuses a non-run folder" '! bash "$S" cleanup "$tmp" >/dev/null'
t "finish lists only the main tree" '[ "$(bash "$S" finish | wc -l)" -eq 1 ]'

mkdir -p packs/starter/adopted packs/starter/evals/adopted/files/case-1
echo p > packs/starter/adopted/SKILL.md
printf '## Case 1: a\n- x\n' > packs/starter/evals/adopted/cases.md
echo pfx > packs/starter/evals/adopted/files/case-1/p.txt
git add -A && git -c user.name=t -c user.email=t@l commit -qm pack
c2="$(git rev-parse HEAD)"
rd_pack="$(bash "$S" run packs/starter/adopted case-1 fixture with | sed -n 's/^run dir: //p')"
t "pack external evals: fixture copied and skill copied" '[ -f "$rd_pack/repo/p.txt" ] && [ -f "$rd_pack/skill/adopted/SKILL.md" ]'
bash "$S" cleanup "$rd_pack" >/dev/null
t "pack external evals: unchanged matches" 'bash "$S" unchanged packs/starter/adopted "$c2" case-1 | grep -q "^unchanged"'
echo changed >> packs/starter/evals/adopted/files/case-1/p.txt
t "pack external evals: fixture edit detected" 'o="$(bash "$S" unchanged packs/starter/adopted "$c2" case-1)"; [ $? -eq 1 ] && grep -q "p.txt" <<<"$o"'

mkdir -p skills/shared/evals/files/base skills/shared/evals/files/case-3 skills/shared/evals/files/case-2
echo sk > skills/shared/SKILL.md
echo base0 > skills/shared/evals/files/base/cfg.txt
echo secret0 > skills/shared/evals/files/case-3/env.txt
echo c2 > skills/shared/evals/files/case-2/only2.txt
cat > skills/shared/evals/cases.md <<'EOF'
# Test Cases: shared
## Setup
Use base/.
## Case 1: uses base
- **Initial state:** base
## Case 2: own fixture
- **Initial state:** case-2/only2.txt
- **Why:** unlike case-3, tests isolated file
## Case 4: uses case-3 fixture
- **Initial state:** copy case-3/env.txt
EOF
git add -A && git -c user.name=t -c user.email=t@l commit -qm shared
c3="$(git rev-parse HEAD)"
echo secret1 > skills/shared/evals/files/case-3/env.txt
t "unchanged: shared cross-case fixture edit detected on case-4" 'o="$(bash "$S" unchanged skills/shared "$c3" case-4)"; [ $? -eq 1 ] && grep -q "case-3/env.txt" <<<"$o"'
t "unchanged: unrelated case-2 stays unchanged when case-3 changes" 'bash "$S" unchanged skills/shared "$c3" case-2 | grep -q "^unchanged"'
git checkout -q skills/shared/evals/files/case-3/env.txt
echo base1 > skills/shared/evals/files/base/cfg.txt
t "unchanged: shared base/ fixture edit detected on case-1 and case-4" 'o1="$(bash "$S" unchanged skills/shared "$c3" case-1)"; [ $? -eq 1 ] && grep -q "base/cfg.txt" <<<"$o1" && o4="$(bash "$S" unchanged skills/shared "$c3" case-4)"; [ $? -eq 1 ]'
git checkout -q skills/shared/evals/files/base/cfg.txt
sed -i 's/Use base\//Use base\/ and git/' skills/shared/evals/cases.md
t "unchanged: setup preamble change detected" 'o="$(bash "$S" unchanged skills/shared "$c3" case-1)"; [ $? -eq 1 ] && grep -q "(setup)" <<<"$o"'

# pack skills: the cases (criteria) outside the skill folder must not reach a project or plain run
rd="$(bash "$S" run packs/starter/adopted case-1 project with | sed -n 's/^run dir: //p')"
t "pack project run: skill, its external cases and criteria removed; fixture present" '[ ! -e "$rd/repo/packs/starter/adopted" ] && [ ! -e "$rd/repo/packs/starter/evals/adopted" ] && [ -f "$rd/repo/p.txt" ]'
bash "$S" cleanup "$rd" >/dev/null
rd="$(bash "$S" run packs/starter/adopted case-1 plain | sed -n 's/^run dir: //p')"
t "pack plain run: skill and its external cases removed" '[ ! -e "$rd/repo/packs/starter/adopted" ] && [ ! -e "$rd/repo/packs/starter/evals/adopted" ]'
bash "$S" cleanup "$rd" >/dev/null

# an upstream evals/ folder without cases.md does not hide the pack's cases
mkdir -p packs/starter/adopted2/evals packs/starter/evals/adopted2/files/case-1
echo up > packs/starter/adopted2/SKILL.md; echo notes > packs/starter/adopted2/evals/notes.txt
printf '## Case 1: a\n- x\n' > packs/starter/evals/adopted2/cases.md; echo pfx2 > packs/starter/evals/adopted2/files/case-1/q.txt
rd="$(bash "$S" run packs/starter/adopted2 case-1 fixture | sed -n 's/^run dir: //p')"
t "pack evals: upstream evals/ without cases.md still uses the pack's fixtures" '[ -f "$rd/repo/q.txt" ]'
bash "$S" cleanup "$rd" >/dev/null

# a case whose initial state is the project itself depends on the repository
mkdir -p skills/proj/evals
echo pk > skills/proj/SKILL.md
printf '## Case 1: on the project\n- **Initial state:** this repository\n## Case 2: on a fixture\n- **Initial state:** a repository with only case-2/f.txt\n' > skills/proj/evals/cases.md
mkdir -p skills/proj/evals/files/case-2 skills/proj/evals/files/shared && echo f > skills/proj/evals/files/case-2/f.txt && echo sh > skills/proj/evals/files/shared/s.txt
git add -A && git -c user.name=t -c user.email=t@l commit -qm proj
c4="$(git rev-parse HEAD)"
t "unchanged: project case at the same commit" 'bash "$S" unchanged skills/proj "$c4" case-1 | grep -q "^unchanged"'
echo more >> AGENTS.md; git add -A && git -c user.name=t -c user.email=t@l commit -qm "project change"
t "unchanged: a project change is detected for a project case" 'o="$(bash "$S" unchanged skills/proj "$c4" case-1)"; [ $? -eq 1 ] && grep -q "AGENTS.md" <<<"$o"'
t "unchanged: a project change does not affect a fixture case" 'bash "$S" unchanged skills/proj "$c4" case-2 | grep -q "^unchanged"'
c5="$(git rev-parse HEAD)"
# a shared fixture folder deleted since the commit is a change
git rm -rq skills/proj/evals/files/shared && git -c user.name=t -c user.email=t@l commit -qm "drop shared"
t "unchanged: a deleted shared fixture folder is detected" 'o="$(bash "$S" unchanged skills/proj "$c5" case-2)"; [ $? -eq 0 ] || true; o="$(bash "$S" unchanged skills/proj "$c4" case-2)"; [ $? -eq 1 ] && grep -q "shared/s.txt" <<<"$o"'

# a case whose initial state says "same as Case 6" inherits case 6's initial state and fixtures
mkdir -p skills/inherit/evals/files/case-6 skills/inherit/evals/files/case-8
echo ik > skills/inherit/SKILL.md; echo r0 > skills/inherit/evals/files/case-6/report.md; echo o > skills/inherit/evals/files/case-8/own.txt
printf '%s\n' '## Case 6: base' '- **Initial state:** the fixture files from `evals/files/case-6/`, committed.' \
  '## Case 7: builds on 6' '- **Initial state:** same as Case 6, then edit the skill.' \
  '## Case 8: unrelated' '- **Initial state:** the fixture files from `evals/files/case-8/`.' > skills/inherit/evals/cases.md
git add -A && git -c user.name=t -c user.email=t@l commit -qm inherit
c6="$(git rev-parse HEAD)"
t "unchanged: inheriting case at the same commit" 'bash "$S" unchanged skills/inherit "$c6" case-7 | grep -q "^unchanged"'
echo r1 > skills/inherit/evals/files/case-6/report.md
t "unchanged: a fixture edit of Case 6 changes Case 7" 'o="$(bash "$S" unchanged skills/inherit "$c6" case-7)"; [ $? -eq 1 ] && grep -q "case-6/report.md" <<<"$o"'
t "unchanged: a fixture edit of Case 6 leaves unrelated Case 8 unchanged" 'bash "$S" unchanged skills/inherit "$c6" case-8 | grep -q "^unchanged"'
git checkout -q skills/inherit/evals/files/case-6/report.md
sed -i 's/, committed\./, committed twice./' skills/inherit/evals/cases.md
t "unchanged: an initial-state edit of Case 6 changes Case 7" 'o="$(bash "$S" unchanged skills/inherit "$c6" case-7)"; [ $? -eq 1 ] && grep -q "inherited by case-7" <<<"$o"'
t "unchanged: an initial-state edit of Case 6 leaves Case 8 unchanged" 'bash "$S" unchanged skills/inherit "$c6" case-8 | grep -q "^unchanged"'
git checkout -q skills/inherit/evals/cases.md

# a chain of inherited cases (9 -> 4 -> 3, and 3 uses case 1's fixtures) is followed to the end
mkdir -p skills/chain/evals/files/case-1 skills/chain/evals/files/case-3 skills/chain/evals/files/case-8
echo ck > skills/chain/SKILL.md; echo a0 > skills/chain/evals/files/case-1/app.txt; echo c0 > skills/chain/evals/files/case-3/ctx.txt
echo o > skills/chain/evals/files/case-8/own.txt
printf '%s\n' '## Case 1: base' '- **Initial state:** the fixture files from `evals/files/case-1/`.' \
  '## Case 3: on top' '- **Initial state:** the files from `evals/files/case-1/`, then `evals/files/case-3/` over them.' \
  '## Case 4: like 3' '- **Initial state:** same as Case 3, with a copy saved.' \
  '## Case 8: unrelated' '- **Initial state:** the fixture files from `evals/files/case-8/`.' \
  '## Case 9: like 4' '- **Initial state:** same as Case 4.' > skills/chain/evals/cases.md
git add -A && git -c user.name=t -c user.email=t@l commit -qm chain
c7="$(git rev-parse HEAD)"
t "unchanged: chained case at the same commit" 'bash "$S" unchanged skills/chain "$c7" case-9 | grep -q "^unchanged"'
echo a1 > skills/chain/evals/files/case-1/app.txt
t "unchanged: a fixture two levels down (case-1 via Case 4 and Case 3) changes Case 9" 'o="$(bash "$S" unchanged skills/chain "$c7" case-9)"; [ $? -eq 1 ] && grep -q "case-1/app.txt" <<<"$o"'
t "unchanged: that fixture leaves unrelated Case 8 unchanged" 'bash "$S" unchanged skills/chain "$c7" case-8 | grep -q "^unchanged"'
git checkout -q skills/chain/evals/files/case-1/app.txt
sed -i 's/over them\./over them, committed./' skills/chain/evals/cases.md
t "unchanged: an initial-state edit of Case 3 changes Case 9" 'o="$(bash "$S" unchanged skills/chain "$c7" case-9)"; [ $? -eq 1 ] && grep -q "Case 3 initial state, inherited by case-9" <<<"$o"'
git checkout -q skills/chain/evals/cases.md
sed -i 's/same as Case 4\./same as Case 5./' skills/chain/evals/cases.md
t "unchanged: an inherited case that does not exist counts as changed" 'o="$(bash "$S" unchanged skills/chain "$c7" case-9)"; [ $? -eq 1 ] && grep -q "Case 5, inherited by case-9, missing" <<<"$o"'
git checkout -q skills/chain/evals/cases.md

# file names Git quotes (non-ASCII) are still hashed: an overwrite of an already-modified file is seen
printf 'v1\n' > "tệp mới.txt"; git add -A && git -c user.name=t -c user.email=t@l commit -qm vi
printf 'v2\n' > "tệp mới.txt"
snap3="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
printf 'v3\n' > "tệp mới.txt"
t "check: overwrite of a modified file with a Vietnamese name detected" '! bash "$S" check "$snap3" >/dev/null'
git checkout -q -- "tệp mới.txt"

# run removes the skill only inside the copy, and only for a skill inside this repository
t "run: case name with a path refused" 'bash "$S" run skills/demo "case-1/../.." fixture >/dev/null 2>&1; [ $? -eq 64 ]'
t "run: a project run of a skill outside the repository refused, the folder kept" '! bash "$S" run "$outside/sk" case-1 project >/dev/null 2>&1 && [ -d "$outside/sk" ]'
t "run: a plain run of a skill path that leaves the repository refused" '! bash "$S" run "../$(basename "$outside")/sk" case-1 plain >/dev/null 2>&1 && [ -d "$outside/sk" ]'
t "run: a plain run of the repository root refused" '! bash "$S" run "skills/.." case-1 plain >/dev/null 2>&1 && [ -f AGENTS.md ]'

echo "isolate.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
