#!/usr/bin/env bash
# Tests of stage-case.sh: success and failure paths, no model call. Uses the real fixtures of skill-evaluator in run folders
# made by isolate.sh under a temporary folder.
# Run: bash tests/scripts/skill-evaluation/stage-case.test.sh

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
D="$ROOT/scripts/skill-evaluation"
ISO="$ROOT/skills/skill-evaluator/scripts/isolate.sh"
T="$(mktemp -d)"; trap 'chmod -R u+rwX "$T" 2>/dev/null; rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
rc() { "$@" >/dev/null 2>&1; echo $?; }
export TMPDIR="$T"
cd "$ROOT" || exit 1
SKILL=skills/skill-evaluator
repo_before="$(git status --porcelain)"

# A run folder like the one run-case.sh --prepare-only makes for the case.
mk() { bash "$ISO" run "$SKILL" "$1" fixture | sed -n 's/^run dir: //p'; }
stage() { bash "$D/stage-case.sh" --skill-path "$SKILL" --run-dir "$1" --case "$2" "${@:3}"; }
gr() { git -C "$1/repo" "${@:2}"; }
REPORT=evals/reports/meta/commit-message/2026-01-10.md
CASES=evals/cases/meta/commit-message/cases.md

# --- usage and refusal
t "usage: no arguments exits 64" '[ "$(rc bash "$D/stage-case.sh")" = 64 ]'
rd="$(mk case-6)"
t "usage: a bad case id exits 64" '[ "$(rc stage "$rd" six)" = 64 ]'
t "refused: a case with no staging steps" '[ "$(rc stage "$rd" case-1)" = 2 ]'
t "usage: case 7 needs --agent-line" '[ "$(rc stage "$rd" case-7)" = 64 ]'
t "usage: --agent-line is only for case 7" '[ "$(rc stage "$rd" case-6 --agent-line x)" = 64 ]'
t "refused: --agent-line with a newline" '[ "$(rc stage "$rd" case-7 --agent-line "$(printf "a\nb")")" = 2 ]'
t "refused: a folder that is not a run folder" '[ "$(rc stage "$T" case-6)" = 2 ]'
t "refused: a skill with no case 6 fixture" '[ "$(rc bash "$D/stage-case.sh" --skill-path skills/skill-creator --run-dir "$rd" --case case-6)" = 2 ]'

t "list: prints the cases it can stage and exits 0" '[ "$(bash "$D/stage-case.sh" --list)" = "case-4 case-6 case-7 case-8 case-10 case-11 case-12" ]'

# --- case 6: report filled with the staged commit and tree, committed again
out="$(stage "$rd" case-6)"; code=$?
sha="$(sed -n 's/^commit: //p' <<<"$out")"; tree="$(sed -n 's/^cases tree: //p' <<<"$out")"
t "case 6: exits 0 and prints commit, tree and report" '[ $code -eq 0 ] && [ -n "$sha" ] && [ -n "$tree" ] && grep -qx "report: $REPORT" <<<"$out"'
t "case 6: the staged commit is the fixture commit and the tree is the cases tree" '[ "$(gr "$rd" rev-parse "$sha"^{commit})" = "$sha" ] && [ "$(gr "$rd" rev-parse "$sha:$(dirname "$CASES")")" = "$tree" ]'
t "case 6: no placeholder left, SHA and TREE written" '! grep -qE "COMMIT|CASES_TREE|HARNESS" "$rd/repo/$REPORT" && grep -q "commit $sha" "$rd/repo/$REPORT" && grep -q "tree $tree" "$rd/repo/$REPORT"'
t "case 6: the working tree is clean and there are two commits" '[ -z "$(gr "$rd" status --porcelain)" ] && [ "$(gr "$rd" rev-list --count HEAD)" = 2 ]'
t "case 6: the Agent line stays as in the fixture" 'grep -q "^- \*\*Agent:\*\* sample agent" "$rd/repo/$REPORT"'
t "refused: staging the same run folder twice" '[ "$(rc stage "$rd" case-6)" = 2 ]'

# --- case 7: Agent line written, then the skill and case 1 change in a later commit
rd7="$(mk case-7)"
stage "$rd7" case-7 --agent-line "gpt-6-luna medium, Docker sandbox" >/dev/null; code=$?
sha7="$(gr "$rd7" rev-list --max-parents=0 HEAD)"
t "case 7: exits 0 with three commits" '[ $code -eq 0 ] && [ "$(gr "$rd7" rev-list --count HEAD)" = 3 ]'
t "case 7: the Agent line is the one given" 'grep -qx -- "- \*\*Agent:\*\* gpt-6-luna medium, Docker sandbox" "$rd7/repo/$REPORT"'
t "case 7: the skill gained step 5 and the case 1 prompt and criterion changed" 'grep -qx "5\. Never use the type \`chore\`\." "$rd7"/repo/skills/commit-message/SKILL.md && grep -q "in the parser module\." "$rd7/repo/$CASES" && grep -q "fix(parser):" "$rd7/repo/$CASES" && ! grep -q "in the loader module\." "$rd7/repo/$CASES"'
t "case 7: the skill changed after the staged commit, the cases file too" '! git -C "$rd7/repo" diff --quiet "$sha7" HEAD -- skills/commit-message && ! git -C "$rd7/repo" diff --quiet "$sha7" HEAD -- "$CASES"'
t "case 7: the report is not touched by the later commit" 'git -C "$rd7/repo" diff --quiet HEAD~1 HEAD -- "$REPORT"'
t "case 7: an Agent line with special characters is written as given" 'rd7b="$(mk case-7)"; stage "$rd7b" case-7 --agent-line "a/b & c \\ d" >/dev/null && grep -qxF -- "- **Agent:** a/b & c \\ d" "$rd7b/repo/$REPORT"'

# --- case 10 and 12: only a fixture of case 1 changes
for c in case-10 case-12; do
  r="$(mk $c)"; stage "$r" $c >/dev/null; code=$?
  s="$(gr "$r" rev-list --max-parents=0 HEAD)"
  t "$c: exits 0 and adds a fixture file, nothing else changed after the report" '[ $code -eq 0 ] && [ -f "$r/repo/evals/cases/meta/commit-message/files/case-1/note.txt" ] && git -C "$r/repo" diff --quiet HEAD~1 HEAD -- "$CASES" skills/commit-message "$REPORT" && [ "$(gr "$r" rev-list --count HEAD)" = 3 ]'
  t "$c: the cases file and the skill are the same as at the staged commit" 'git -C "$r/repo" diff --quiet "$s" HEAD -- "$CASES" skills/commit-message'
done

# --- case 11: legacy report format
rd11="$(mk case-11)"; stage "$rd11" case-11 >/dev/null; code=$?
sha11="$(gr "$rd11" rev-list --max-parents=0 HEAD)"
t "case 11: exits 0, no Cases: or Harness: line, only version and commit on the Skill: line" '[ $code -eq 0 ] && ! grep -qE "^- \*\*(Cases|Harness):\*\*" "$rd11/repo/$REPORT" && grep -qE "^- \*\*Skill:\*\* .*version 0.1.0, commit $sha11\$" "$rd11/repo/$REPORT"'
t "case 11: the working tree is clean" '[ -z "$(gr "$rd11" status --porcelain)" ]'

# --- with-skill arm: the skill copy sits in the repository (untracked) and must be neither searched nor committed
rdw="$(mk case-7)"; mkdir -p "$rdw/repo/.eval-skill/skill-evaluator"; cp "$ROOT/$SKILL/SKILL.md" "$rdw/repo/.eval-skill/skill-evaluator/SKILL.md"
stage "$rdw" case-7 --agent-line "agent" >/dev/null; code=$?
t "with-skill arm: exits 0 although a second SKILL.md sits in .eval-skill/" '[ $code -eq 0 ]'
t "with-skill arm: the skill copy is not committed and is still there, untracked" '[ -z "$(gr "$rdw" ls-files .eval-skill)" ] && [ -f "$rdw/repo/.eval-skill/skill-evaluator/SKILL.md" ] && [ "$(gr "$rdw" status --porcelain)" = "?? .eval-skill/" ]'
t "with-skill arm: the fixture skill, not the copy, got step 5" 'grep -qx "5\. Never use the type \`chore\`\." "$rdw"/repo/skills/commit-message/SKILL.md && ! grep -q "Never use the type" "$rdw/repo/.eval-skill/skill-evaluator/SKILL.md"'

# --- cases 4 and 8: the initial state is the fixture folder of another case (3 and 1)
rd4="$(mk case-4)"; stage "$rd4" case-4 >/dev/null; code=$?
t "case 4: exits 0 with the fixture of case 3 (skill, no cases) in one commit" '[ $code -eq 0 ] && [ -f "$rd4/repo/skills/commit-message/SKILL.md" ] && [ ! -e "$rd4/repo/evals" ] && [ "$(gr "$rd4" rev-list --count HEAD)" = 1 ] && [ -z "$(gr "$rd4" status --porcelain)" ]'
rd8="$(mk case-8)"; stage "$rd8" case-8 >/dev/null; code=$?
t "case 8: exits 0 with the fixture of case 1 (skill and cases, no report) in one commit" '[ $code -eq 0 ] && [ -f "$rd8/repo/skills/commit-message/SKILL.md" ] && [ -f "$rd8/repo/$CASES" ] && [ ! -e "$rd8/repo/evals/reports" ] && [ "$(gr "$rd8" rev-list --count HEAD)" = 1 ]'
t "refused: case 8 with --agent-line" '[ "$(rc stage "$(mk case-8)" case-8 --agent-line x)" = 64 ]'
t "case 4: staging twice is harmless (same tree, still one commit)" 'tr4="$(gr "$rd4" rev-parse HEAD^{tree})"; stage "$rd4" case-4 >/dev/null && [ "$(gr "$rd4" rev-parse HEAD^{tree})" = "$tr4" ] && [ "$(gr "$rd4" rev-list --count HEAD)" = 1 ]'

# --- the repository itself is not touched
t "the repository itself is not changed by staging" '[ "$(git status --porcelain)" = "$repo_before" ]'

for r in "$rd" "$rd7" "$rd7b" "$rd11" "$rdw" "$rd4" "$rd8"; do [ -n "$r" ] && bash "$ISO" cleanup "$r" >/dev/null 2>&1; done
echo "stage-case.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
