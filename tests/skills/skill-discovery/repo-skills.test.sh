#!/usr/bin/env bash
# Tests for scripts/repo-skills.sh. Run: bash skills/skill-discovery/evals/repo-skills.test.sh
set -u
here="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-discovery"; R="$here/scripts/repo-skills.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
tmp="$(mktemp -d)"; empty="$(mktemp -d)"; trap 'rm -rf "$tmp" "$empty"' EXIT
cd "$tmp" && git init -q && mkdir -p skills/demo node_modules/x skills/demo/evals/files/fx evals/cases/meta/demo/files/case-1/skills/nested .evals/runs/skills/scratch \
  && echo f > skills/demo/evals/files/fx/SKILL.md \
  && echo g > evals/cases/meta/demo/files/case-1/skills/nested/SKILL.md \
  && echo h > .evals/runs/skills/scratch/SKILL.md \
  && echo a > skills/demo/SKILL.md && echo b > node_modules/x/SKILL.md \
  && git add -A && git -c user.name=t -c user.email=t@l commit -qm init
out="$(bash "$R" "$tmp")"
t "repo-skills: commit and SKILL.md list, node_modules skipped" 'grep -q "^commit: " <<<"$out" && grep -q "skills/demo/SKILL.md" <<<"$out" && ! grep -q node_modules <<<"$out"'
t "repo-skills: legacy */evals/files/* fixtures skipped" '! grep -q evals/files <<<"$out"'
t "repo-skills: root evals/ and .evals/ fixtures skipped" '! grep -qE "/(evals/cases|\.evals)/" <<<"$out"'
mkdir -p "$tmp/qa/scenarios/meta/demo/files/case-1/skills/fake" && echo f2 > "$tmp/qa/scenarios/meta/demo/files/case-1/skills/fake/SKILL.md"
out_ex="$(bash "$R" --exclude qa "$tmp")"
t "repo-skills: --exclude skips relocated evals/cases fixtures" 'grep -q "skills/demo/SKILL.md" <<<"$out_ex" && ! grep -q "qa/scenarios" <<<"$out_ex"'
t "repo-skills: non-clone refused" '! bash "$R" "$empty" >/dev/null'
t "repo-skills: usage exit 64" 'bash "$R" >/dev/null 2>&1; [ $? -eq 64 ]'
echo "repo-skills.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
