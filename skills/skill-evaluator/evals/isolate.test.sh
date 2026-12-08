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
t "usage exit 64" 'bash "$S" >/dev/null 2>&1; [ $? -eq 64 ]'

t "check: unchanged" 'bash "$S" check "$snap" | grep -q unchanged'
echo stray > stray.txt
t "check: stray file detected" '! bash "$S" check "$snap" >/dev/null'
rm stray.txt
t "check: missing snapshot refused" '! bash "$S" check "$tmp/nope" >/dev/null'

for d in "$rd" "$rd2" "$rd3" "$rd4" "$rd5"; do bash "$S" cleanup "$d" >/dev/null; done
t "cleanup removes folders" '[ ! -e "$rd" ] && [ ! -e "$rd3" ]'
t "cleanup refuses a non-run folder" '! bash "$S" cleanup "$tmp" >/dev/null'
t "finish lists only the main tree" '[ "$(bash "$S" finish | wc -l)" -eq 1 ]'

echo "isolate.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
