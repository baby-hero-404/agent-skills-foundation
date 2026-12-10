#!/usr/bin/env bash
# Enforces AGENTS.md rule 9 for the evaluation guide: it calls scripts and does not spell out paths that can change
# (the cases and reports folders, the evaluation temp folder) or the commands the scripts now wrap.
# Run: bash tests/scripts/skill-evaluation/guide-paths.test.sh
G="$(cd "$(dirname "$0")/../../.." && pwd)/docs/guides/skill-evaluation.md"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
t "guide exists" '[ -f "$G" ]'
for pat in 'evals/cases' 'evals/reports' '\.evals' 'mktemp' 'install -m' 'core\.hooksPath'; do
  t "guide does not spell out: $pat" '! grep -nE "$pat" "$G" >/dev/null'
done
# Inside code blocks only commands that call a script of this repository: no raw wrapped command.
t "code blocks do not run codex login, isolate.sh run or cleanup by hand" '! awk "/^\`\`\`/{f=!f; next} f" "$G" | grep -E "login --device-auth|isolate\.sh (run|cleanup|baseline)" >/dev/null'
t "guide names the scripts that own those paths" 'for s in session-start prepare-turn codex-turn collect-evidence finish-run report-header; do grep -q "$s\.sh" "$G" || exit 1; done'

# The rule holds beyond the guide: skill instructions and READMEs name no placeholder path of the cases or reports folders.
# core/standards/skill-standard.md is the one document that defines them, and the next tests tie it to the script.
R="$(cd "$(dirname "$0")/../../.." && pwd)"
files="$(ls "$R"/skills/*/SKILL.md "$R"/skills/*/references/*.md "$R"/packs/*/README.md "$R"/packs/*/*/SKILL.md "$R"/extensions/README.md "$R"/evals/README.md "$R"/docs/architecture/*.md "$R"/docs/guides/*.md 2>/dev/null)"
t "there are files to check" '[ -n "$files" ]'
t "no skill text, README or guide spells a placeholder cases/reports/workflows path" '! grep -nE "evals/(cases|reports|workflows)/<" $files'

# The standard's description of the layout agrees with what isolate.sh paths prints.
std="$R/core/standards/skill-standard.md"; iso="$R/skills/skill-evaluator/scripts/isolate.sh"
sample="$(cd "$R" && bash "$iso" paths skills/skill-creator)"
cases_shape="$(sed -n 's/^cases dir: //p' <<<"$sample" | sed 's#meta/skill-creator#<namespace>/<skill-name>#')"
reports_shape="$(sed -n 's/^reports dir: //p' <<<"$sample" | sed 's#meta/skill-creator#<namespace>/<skill-name>#')"
wf="$(cd "$R" && bash "$iso" paths --workflow SAMPLE)"
wf_cases_shape="$(sed -n 's/^cases dir: //p' <<<"$wf" | sed 's#SAMPLE#<name>#')"
t "the standard shows the cases folder the way isolate.sh paths prints it ($cases_shape)" 'grep -qF "$cases_shape" "$std"'
t "the standard shows the reports folder the way isolate.sh paths prints it ($reports_shape)" 'grep -qF "$reports_shape" "$std"'
t "the standard shows the workflow cases folder the way isolate.sh paths prints it ($wf_cases_shape)" 'grep -qF "$wf_cases_shape" "$std"'
echo "guide-paths tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
