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
t "usage: cases 6, 7, 9 and 10 need --agent-line" '[ "$(rc stage "$rd" case-6)" = 64 ] && [ "$(rc stage "$rd" case-7)" = 64 ] && [ "$(rc stage "$rd" case-9)" = 64 ] && [ "$(rc stage "$rd" case-10)" = 64 ]'
t "usage: cases 4 and 12 take no --agent-line" '[ "$(rc stage "$rd" case-12 --agent-line x)" = 64 ] && [ "$(rc stage "$rd" case-4 --agent-line x)" = 64 ]'
t "refused: --agent-line with a newline" '[ "$(rc stage "$rd" case-7 --agent-line "$(printf "a\nb")")" = 2 ]'
t "refused: a folder that is not a run folder" '[ "$(rc stage "$T" case-6 --agent-line x)" = 2 ]'
t "refused: a skill with no case 6 fixture" 'o="$(bash "$D/stage-case.sh" --skill-path skills/no-such-skill --run-dir "$rd" --case case-6 --agent-line x 2>&1)"; [ $? = 2 ] && grep -q "no fixture folder for case-6" <<<"$o"'

stages="$(bash "$D/stage-case.sh" --list)"
check_stages() {
  local id cases
  cases="$(bash "$ISO" cases "$SKILL")" || return 1
  for id in $stages; do grep -q "^$id should " <<<"$cases" || return 1; done
  for id in case-4 case-6 case-7 case-9 case-10 case-12; do [[ " $stages " = *" $id "* ]] || return 1; done
}
t "list: names only cases that exist, and every case that needs staging" 'check_stages'

# --- case 6: report filled with the staged commit and tree, committed again
out="$(stage "$rd" case-6 --agent-line "gpt-6-luna medium, Docker sandbox")"; code=$?
sha="$(sed -n 's/^commit: //p' <<<"$out")"; tree="$(sed -n 's/^cases tree: //p' <<<"$out")"
t "case 6: exits 0 and prints commit, tree and report" '[ $code -eq 0 ] && [ -n "$sha" ] && [ -n "$tree" ] && grep -qx "report: $REPORT" <<<"$out"'
t "case 6: the staged commit is the fixture commit and the tree is the cases tree" '[ "$(gr "$rd" rev-parse "$sha"^{commit})" = "$sha" ] && [ "$(gr "$rd" rev-parse "$sha:$(dirname "$CASES")")" = "$tree" ]'
t "case 6: no placeholder left, SHA and TREE written" '! grep -qE "COMMIT|CASES_TREE|HARNESS" "$rd/repo/$REPORT" && grep -q "commit $sha" "$rd/repo/$REPORT" && grep -q "tree $tree" "$rd/repo/$REPORT"'
t "case 6: the working tree is clean and there are two commits" '[ -z "$(gr "$rd" status --porcelain)" ] && [ "$(gr "$rd" rev-list --count HEAD)" = 2 ]'
t "case 6: the Agent line is the one given, so the report names the evaluator's own environment" 'grep -qx -- "- \*\*Agent:\*\* gpt-6-luna medium, Docker sandbox" "$rd/repo/$REPORT" && ! grep -q "sample agent" "$rd/repo/$REPORT"'
t "refused: staging the same run folder twice" '[ "$(rc stage "$rd" case-6 --agent-line x)" = 2 ]'

# --- case 12: the same report, but the generic Agent line stays, so the environment of the earlier results is unknown
rd12="$(mk case-12)"
out12="$(stage "$rd12" case-12)"; code=$?
t "case 12: exits 0 with two commits and a clean tree" '[ $code -eq 0 ] && [ "$(gr "$rd12" rev-list --count HEAD)" = 2 ] && [ -z "$(gr "$rd12" status --porcelain)" ]'
t "case 12: the Agent line stays sample agent, and no placeholder is left" 'grep -q "^- \*\*Agent:\*\* sample agent" "$rd12/repo/$REPORT" && ! grep -qE "COMMIT|CASES_TREE|HARNESS" "$rd12/repo/$REPORT"'
t "case 12: the skill and the cases are as in case 6 (no later commit)" '[ "$(gr "$rd12" diff --name-only HEAD~1 HEAD)" = "$REPORT" ]'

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

# --- cases 9 and 10: after the report, only step 4 of the skill changes (affected), or only a criterion of case 1 (regrade)
rd9="$(mk case-9)"
out9="$(stage "$rd9" case-9 --agent-line "agent")"; code=$?
sha9="$(sed -n 's/^commit: //p' <<<"$out9")"
t "case 9: exits 0 with three commits and the Agent line given" '[ $code -eq 0 ] && [ "$(gr "$rd9" rev-list --count HEAD)" = 3 ] && grep -qx -- "- \*\*Agent:\*\* agent" "$rd9/repo/$REPORT"'
t "case 9: only step 4 of the skill changed after the report" '[ "$(gr "$rd9" diff --name-only HEAD~1 HEAD)" = skills/commit-message/SKILL.md ] && grep -q "^4\. .* footer that names the old name and the new one\.$" "$rd9/repo/skills/commit-message/SKILL.md"'
plan9="$(cd "$rd9/repo" && bash "$ISO" quick-plan skills/commit-message "$REPORT" affected case-1=sentinel case-3=repro 2>/dev/null)"
t "case 9: quick-plan affected runs the with-skill arms of cases 1 and 3 and reuses the rest" '[ "$plan9" = "$(printf "case-1, with, sentinel | questions: pending\nwithout reused case-1 | reused from %s\nwith reused case-2 | reused from %s\ncase-3, with, repro | questions: pending\nwithout reused case-3 | reused from %s" "$REPORT" "$REPORT" "$REPORT")" ]'
rd10="$(mk case-10)"
out10="$(stage "$rd10" case-10 --agent-line "agent")"; code=$?
ev10="$(sed -n 's/^evidence: //p' <<<"$out10")"; sha10="$(sed -n 's/^commit: //p' <<<"$out10")"
t "case 10: exits 0 with three commits and prints the evidence folder" '[ $code -eq 0 ] && [ "$(gr "$rd10" rev-list --count HEAD)" = 3 ] && [ -n "$ev10" ] && [ -f "$rd10/repo/$ev10/case-1-with/git-status.txt" ] && [ ! -e "$rd10/repo/$ev10/case-1-without/git-status.txt" ]'
t "case 10: isolate.sh paths in the prepared workspace locates the prior runs" 'paths="$(cd "$rd10/repo" && bash "$ISO" paths skills/commit-message)" && runs="$(sed -n "s/^runs dir: //p" <<<"$paths")" && [ -f "$rd10/repo/$runs/2026-01-10/case-1-with/git-status.txt" ] && [ -f "$rd10/repo/$runs/2026-01-10/case-1-without/output.md" ]'
t "case 10: the skill is unchanged and case 1 is criteria-only" '(cd "$rd10/repo" && bash "$ISO" unchanged skills/commit-message "$sha10" | grep -qx unchanged) && [ "$(cd "$rd10/repo" && bash "$ISO" case-change skills/commit-message "$sha10" case-1 | tr "\n" " "; echo "${PIPESTATUS[0]}")" = "criteria-only 3" ]'
plan10="$(cd "$rd10/repo" && bash "$ISO" quick-plan skills/commit-message "$REPORT" regrade case-1:with="$ev10/case-1-with" case-1:without="$ev10/case-1-without" 2>/dev/null)"
t "case 10: quick-plan regrade gives two regrade rows for case 1 and reuses cases 2 and 3" 'grep -qx "case-1, with, regrade from $ev10/case-1-with | questions: pending" <<<"$plan10" && grep -qx "case-1, without, regrade from $ev10/case-1-without | questions: pending" <<<"$plan10" && [ "$(grep -c "reused case-[23] " <<<"$plan10")" = 3 ]'

# --- with-skill arm: the skill copy sits in the repository (untracked) and must be neither searched nor committed
rdw="$(mk case-7)"; mkdir -p "$rdw/repo/.eval-skill/skill-evaluator"; cp "$ROOT/$SKILL/SKILL.md" "$rdw/repo/.eval-skill/skill-evaluator/SKILL.md"
stage "$rdw" case-7 --agent-line "agent" >/dev/null; code=$?
t "with-skill arm: exits 0 although a second SKILL.md sits in .eval-skill/" '[ $code -eq 0 ]'
t "with-skill arm: the skill copy is not committed and is still there, untracked" '[ -z "$(gr "$rdw" ls-files .eval-skill)" ] && [ -f "$rdw/repo/.eval-skill/skill-evaluator/SKILL.md" ] && [ "$(gr "$rdw" status --porcelain)" = "?? .eval-skill/" ]'
t "with-skill arm: the fixture skill, not the copy, got step 5" 'grep -qx "5\. Never use the type \`chore\`\." "$rdw"/repo/skills/commit-message/SKILL.md && ! grep -q "Never use the type" "$rdw/repo/.eval-skill/skill-evaluator/SKILL.md"'

# --- case 4 inherits case 3; case 8 has its own nested question case.
rd4="$(mk case-4)"; stage "$rd4" case-4 >/dev/null; code=$?
t "case 4: exits 0 with the fixture of case 3 (skill, no cases) in one commit" '[ $code -eq 0 ] && [ -f "$rd4/repo/skills/commit-message/SKILL.md" ] && [ ! -e "$rd4/repo/evals" ] && [ "$(gr "$rd4" rev-list --count HEAD)" = 1 ] && [ -z "$(gr "$rd4" status --porcelain)" ]'
rd8="$(mk case-8)"
t "case 8: no overlay can replace the fourth case with the three-case fixture" '[[ " $stages " != *" case-8 "* ]] && [ "$(rc stage "$rd8" case-8)" = 2 ] && grep -q "^## Case 4:" "$rd8/repo/$CASES" && [ -f "$rd8/repo/$(dirname "$CASES")/files/case-4/src/config.js" ] && [ -z "$(gr "$rd8" status --porcelain)" ]'
t "case 4: staging twice is harmless (same tree, still one commit)" 'tr4="$(gr "$rd4" rev-parse HEAD^{tree})"; stage "$rd4" case-4 >/dev/null && [ "$(gr "$rd4" rev-parse HEAD^{tree})" = "$tr4" ] && [ "$(gr "$rd4" rev-list --count HEAD)" = 1 ]'

# --- the repository itself is not touched
t "the repository itself is not changed by staging" '[ "$(git status --porcelain)" = "$repo_before" ]'

for r in "$rd" "$rd12" "$rd7" "$rd7b" "$rd9" "$rd10" "$rdw" "$rd4" "$rd8"; do [ -n "$r" ] && bash "$ISO" cleanup "$r" >/dev/null 2>&1; done
echo "stage-case.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
