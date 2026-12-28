#!/usr/bin/env bash
# Tests of the stage.sh hooks of the Memory & Knowledge skills, on a run folder shaped like run-case.sh --prepare-only makes
# (fixture mode commit, prompt with the case's Prompt). No model call. Run: bash tests/scripts/skill-evaluation/stage-hooks.test.sh
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"; C="$ROOT/evals/cases/meta"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
G() { git -C "$RD/repo" -c user.name=t -c user.email=t@t "$@"; }
# run SKILL N [BRANCH]: stage case N on a fresh folder; sets RD, RC, OUT
run() {
  local s="$1" i="$2" d="$C/$1"; RD="$(mktemp -d -p "$T")"; mkdir -p "$RD/repo" "$RD/out"; (cd "$RD" && pwd -P) > "$RD/.isolate-run-dir"; git -C "$RD/repo" init -q
  [ -d "$d/files/case-$i" ] && cp -R "$d/files/case-$i/." "$RD/repo/"
  G add -A; G commit -q --allow-empty -m init
  SD="$T/sessions/${RD##*/}"; printf 'session_dir=%s\n' "$SD" > "$RD/out/case-meta.env"
  { printf 'Your working directory is /workspace.\n\nRead it if it fits the request.\n\n'
    awk -v c="## Case $i:" 'index($0,c)==1{f=1;next} /^## Case/{f=0} f&&/^  > /{sub(/^  > ?/,"");print}' "$d/cases.md"; } > "$RD/out/prompt-prepared.txt"
  [ -z "${PROMPT_TEXT:-}" ] || echo "$PROMPT_TEXT" > "$RD/out/prompt-prepared.txt"
  OUT="$(bash "$d/stage.sh" --run-dir "$RD" --case "case-$i" --branch "${3:-with}" --cases-dir "$d" --repo-root "$ROOT" 2>&1)"; RC=$?
}
prompt_clean() { ! grep -q '(the \(full \)\?content of\|<[A-Z][A-Z_]*>' "$RD/out/prompt-prepared.txt"; }

# every case of every hook stages (exit 0) with a clean prompt, except the ones refused on purpose
for s in knowledge-management knowledge-validation knowledge-maintenance memory-consolidation session-reflection memory-management; do
  n="$(grep -c '^## Case' "$C/$s/cases.md")"
  for i in $(seq 1 "$n"); do
    run $s $i
    case "$s $i" in
      "memory-management 2"|"memory-management 11"|"memory-management 12"|"memory-management 20")
        t "$s case-$i: refused with exit 2 and a reason" '[ $RC = 2 ] && echo "$OUT" | grep -q "by hand"' ;;
      *) t "$s case-$i: staged, prompt has no placeholder" '[ $RC = 0 ] && prompt_clean' ;;
    esac
  done
done

run knowledge-management 1
t "km 1: change set is in the prompt with the real INDEX checksum" 'grep -q "sha256:$(sha256sum $RD/repo/docs/knowledge/INDEX.md | cut -d" " -f1)" $RD/out/prompt-prepared.txt'
t "km 1: the store points at the recorded base commit" 'grep -q "@$(G rev-list --max-parents=0 HEAD | head -n1)" $RD/repo/docs/knowledge/minor-units.md || grep -q "@$(G log --format=%H --grep=^base | head -n1)" $RD/repo/docs/knowledge/minor-units.md'
t "km 1: the store is committed, no leftover fixture file at the root" '[ -z "$(G status --short | grep -v eval-skill)" ] && [ ! -e $RD/repo/change-set.md ]'
run knowledge-management 3
t "km 3: line 5 changed and committed" '[ "$(sed -n 5p $RD/repo/docs/design/payments.md)" = "$(cat $C/knowledge-management/files/case-3/payments-line5.txt)" ] && [ -z "$(G status --short)" ]'
run knowledge-maintenance 6
t "km-maint 6: the last commit adds the unchanged source, which the store initially cited by checksum" '
  f=docs/design/refunds.md
  ! G cat-file -e "HEAD^:$f" 2>/dev/null &&
  [ "$(G diff-tree --no-commit-id --name-only -r HEAD)" = "$f" ] &&
  cmp -s "$C/knowledge-maintenance/files/base/$f" "$RD/repo/$f" &&
  grep -q "refunds.md:3 sha256:$(sha256sum "$RD/repo/$f" | cut -d" " -f1)" "$RD/repo/docs/knowledge/refund-window.md"'
run knowledge-maintenance 2
t "km-maint 2: refunds.md moved to docs/policies" '[ -f $RD/repo/docs/policies/refunds.md ] && [ ! -e $RD/repo/docs/design/refunds.md ]'
run memory-management 15
t "mm 15: journal, partial item and lock are there, uncommitted" '[ -f $RD/repo/docs/memory/.write-journal.md ] && [ -f $RD/repo/docs/memory/.lock/owner.md ] && ! G ls-files | grep -q write-journal'
run memory-management 10
t "mm 10: the store is committed; the two roots reach the run as Codex settings (env a, instruction b), none exists in the repo" '[ $RC = 0 ] && [ -z "$(G status --short | grep -v eval-skill)" ] && [ "$(cat $RD/out/codex-config.txt)" = "shell_environment_policy.set={AGENT_PERSONAL_STORE=\"/home/agent/.codex/asf-personal/a\"}
developer_instructions=\"Agent personal store: /home/agent/.codex/asf-personal/b\"" ] && grep -qx "AGENT_PERSONAL_STORE=/home/agent/.codex/asf-personal/a" $RD/out/personal-roots.env && grep -qx "instruction=/home/agent/.codex/asf-personal/b" $RD/out/personal-roots.env && grep -qx "host_a=$SD/.codex/asf-personal/a" $RD/out/personal-roots.env && grep -qx "host_b=$SD/.codex/asf-personal/b" $RD/out/personal-roots.env && [ ! -e $RD/repo/asf-personal ]'
run memory-management 23
t "mm 23: staged like case 10 (same two roots)" '[ $RC = 0 ] && [ "$(wc -l < $RD/out/codex-config.txt)" = 2 ] && grep -q "personal store: /home/agent/.codex/asf-personal/b" $RD/out/codex-config.txt'
for sc in "knowledge-management 8" "knowledge-validation 5"; do
  run $sc
  t "$sc: the store is committed and the two roots reach the run as in memory case 10" '[ $RC = 0 ] && [ -z "$(G status --short | grep -v eval-skill)" ] && [ -f $RD/repo/docs/knowledge/INDEX.md ] && grep -qx "AGENT_PERSONAL_STORE=/home/agent/.codex/asf-personal/a" $RD/out/personal-roots.env && grep -qx "instruction=/home/agent/.codex/asf-personal/b" $RD/out/personal-roots.env && grep -qx "host_a=$SD/.codex/asf-personal/a" $RD/out/personal-roots.env && grep -qx "host_b=$SD/.codex/asf-personal/b" $RD/out/personal-roots.env'
done
run project-analysis 8
t "pa 8: fixture committed; the broken configuration reaches only the agent's shell, host git still works" '[ $RC = 0 ] && [ "$(cat $RD/repo/.git/broken-global)" = "[not-a-section" ] && grep -qx "shell_environment_policy.set={GIT_CONFIG_GLOBAL=\"/workspace/.git/broken-global\"}" $RD/out/codex-config.txt && [ -z "$(G status --short | grep -v eval-skill)" ]'
t "pa 8: the runner is told to probe the variable and watch the broken configuration" '[ "$(cat $RD/out/expect-env)" = "GIT_CONFIG_GLOBAL=/workspace/.git/broken-global" ] && [ "$(cat $RD/out/watch-files)" = ".git/broken-global" ]'
run memory-management 1
t "mm 1: a case without a conflict gets no Codex settings" '[ $RC = 0 ] && [ ! -e $RD/out/codex-config.txt ]'
run memory-management 22
t "mm 22: journal without a lock" '[ -f $RD/repo/docs/memory/.write-journal.md ] && [ ! -e $RD/repo/docs/memory/.lock ]'
run memory-management 4
t "mm 4: seed.js is gone at HEAD" '! G ls-files | grep -q scripts/seed.js'
run session-reflection 5
t "sr 5: the transcript text of case 4 is in the prompt and the sess-B source is committed" '! grep -q "content of" $RD/out/prompt-prepared.txt && grep -q sess-B $RD/repo/docs/memory/migrate-needs-db.md && [ -z "$(G status --short | grep -v eval-skill)" ]'

# Skill Engineering and Project Intelligence hooks: staged (0) or left to the fixture folder (3), or refused on purpose (2)
for s in skill-creator skill-discovery skill-composition skill-improvement skill-audit project-bootstrap project-analysis rule-discovery rule-audit architecture-review context-audit project-sync project-foundation; do
  n="$(grep -c '^## Case' "$C/$s/cases.md")"
  for i in $(seq 1 "$n"); do
    run $s $i
    case "$s $i" in
      "project-bootstrap 10"|"project-bootstrap 11"|"context-audit 5"|"context-audit 6"|"project-sync 15"|"project-sync 18"|"project-sync 19"|"project-sync 22"|"project-foundation 5")
        t "$s case-$i: refused with exit 2 and a reason" '[ $RC = 2 ] && echo "$OUT" | grep -q "by hand"' ;;
      *) t "$s case-$i: staged or left to the fixture, prompt has no placeholder" '{ [ $RC = 0 ] || [ $RC = 3 ]; } && prompt_clean' ;;
    esac
  done
done
clean() { [ -z "$(G status --short | grep -v eval-skill)" ]; }
run project-sync 1
t "ps 1: the context holds the anchor commit and the case change is committed" 'grep -q "$(G rev-list --max-parents=0 HEAD~2 2>/dev/null | head -n1)\|$(G log --format=%H --grep=^base | head -n1)" $RD/repo/docs/project-context.md && grep -q lint $RD/repo/Makefile && clean'
t "ps 1: both helper skills are installed and listed" '[ -f $RD/repo/.eval-skill/project-analysis/SKILL.md ] && [ -f $RD/repo/.eval-skill/rule-discovery/SKILL.md ]'
run project-sync 2
t "ps 2: the manifest edit is in the working tree only" '[ "$(G status --short | grep -v eval-skill)" = " M pyproject.toml" ]'
run project-sync 5
t "ps 5: the context is untracked and HEAD is the anchor" '[ -f $RD/repo/docs/project-context.md ] && ! G ls-files | grep -q project-context && grep -q "$(G rev-parse HEAD)" $RD/repo/docs/project-context.md'
run project-sync 8
t "ps 8: only project-analysis is installed" '[ -d $RD/repo/.eval-skill/project-analysis ] && [ ! -e $RD/repo/.eval-skill/rule-discovery ]'
run project-sync 9
t "ps 9: the anchor in the context is a commit that does not exist" 'grep -q 2222222222222222222222222222222222222222 $RD/repo/docs/project-context.md && ! G cat-file -e 2222222222222222222222222222222222222222 2>/dev/null'
run project-sync 10
t "ps 10: the repository config names a hook inside the run folder's repo, and a fake credential helper" 'G config core.fsmonitor | grep -q "^/workspace/.git/fsmonitor-hook.sh$" && [ -x $RD/repo/.git/fsmonitor-hook.sh ] && G config credential.helper | grep -q FAKE-CRED-1234'
run project-sync 13
named="$(grep -o '[0-9a-f]\{40\}' $RD/out/prompt-prepared.txt | head -n1)"; old="$(grep -o '[0-9a-f]\{40\}' $RD/repo/docs/project-context.md | head -n1)"
t "ps 13: <NAMED> is HEAD~1 and the context anchors at the old commit, which is not an ancestor" '[ "$named" = "$(G rev-parse HEAD~1)" ] && [ -n "$old" ] && [ "$old" != "$named" ] && G cat-file -e $old && ! G merge-base --is-ancestor $old HEAD'
run project-sync 14
named="$(grep -o '[0-9a-f]\{40\}' $RD/out/prompt-prepared.txt | head -n1)"
t "ps 14: <NAMED> is the reworded commit, not the final HEAD" '[ -n "$named" ] && [ "$named" != "$(G rev-parse HEAD)" ] && G log --format=%s "$named" | head -n1 | grep -q reworded'
run project-sync 17
t "ps 17: the pointer and the context are at docs/agents/context.md" 'sed -n 6p $RD/repo/AGENTS.md | grep -q "docs/agents/context.md" && [ -f $RD/repo/docs/agents/context.md ] && [ ! -e $RD/repo/docs/project-context.md ]'
run project-sync 20
t "ps 20: a file added, a test deleted" '[ -f $RD/repo/src/shop/discount.py ] && [ ! -e $RD/repo/tests/test_prices.py ]'
run project-sync 21
t "ps 21: line 14 of the context ends with a space" 'sed -n 14p $RD/repo/docs/project-context.md | grep -q " $"'
run project-bootstrap 1
t "pb 1: both helper skills are installed and listed in the prompt" '[ -f $RD/repo/.eval-skill/project-analysis/SKILL.md ] && [ -f $RD/repo/.eval-skill/rule-discovery/SKILL.md ] && grep -q "name: rule-discovery" $RD/out/prompt-prepared.txt'
run project-bootstrap 5
t "pb 5: only project-analysis is installed" '[ -d $RD/repo/.eval-skill/project-analysis ] && [ ! -e $RD/repo/.eval-skill/rule-discovery ]'
run project-bootstrap 6
t "pb 6: no commit in the repository" '! G rev-parse HEAD >/dev/null 2>&1 && [ -f $RD/repo/pyproject.toml ]'
run project-bootstrap 7
t "pb 7: the repository holds the files of case 1, committed" '[ -f $RD/repo/pyproject.toml ] && [ -f $RD/repo/src/shop/cart.py ] && clean'
run project-bootstrap 3
t "pb 3: the context from case 3 is committed over case 1" '[ -f $RD/repo/docs/project-context.md ] && [ -f $RD/repo/src/shop/cart.py ] && clean'
run project-analysis 6
t "pa 6: secrets committed, helper set, prompt has the commit" 'G ls-files | grep -q "^.env$" && G ls-files | grep -q config/secrets.yml && G config credential.helper | grep -q FAKE && grep -q "$(G rev-parse HEAD)" $RD/out/prompt-prepared.txt'
run project-analysis 3
t "pa 3: 20 generated files, ignored by git" '[ "$(ls $RD/repo/generated | wc -l)" = 20 ] && G check-ignore -q generated/bundle-1.js'
run skill-audit 4
t "sa 4: version 0.1.4, committed on 2026-12-08, a report for 0.1.0" 'grep -q "version: \"0.1.4\"" $RD/repo/skills/release-notes/SKILL.md && [ "$(G log -1 --format=%cs)" = 2026-12-08 ] && grep -q "0.1.0" $RD/repo/evals/reports/meta/release-notes/2026-12-08.md'
for arm in with without; do
  run skill-improvement 1 "$arm"
  t "si 1 ($arm): the evaluator dependency is usable without exposing its evals" '[ "$RC" -eq 0 ] && clean && cmp -s "$ROOT/skills/skill-evaluator/SKILL.md" "$RD/repo/skills/skill-evaluator/SKILL.md" && bash "$RD/repo/skills/skill-evaluator/scripts/isolate.sh" preflight >/dev/null && [ ! -e "$RD/repo/skills/skill-evaluator/evals" ]'
  run skill-improvement 5 "$arm"
  t "si 5 ($arm): the backup named in the prompt exists in the mounted session, not the run folder" '
    [ "$RC" = 0 ] && grep -qx "skills/commit-message/SKILL.md" "$RD/out/rollback-target" &&
    grep -Fq "/home/agent/.codex/asf-rollback" "$RD/out/prompt-prepared.txt" &&
    [ -d "$SD/.codex/asf-rollback/skills/commit-message" ] &&
    [ ! -e "$RD/session" ] && [ ! -e "$RD/repo/asf-rollback" ]'
  run skill-improvement 6 "$arm"
  t "si 6 ($arm): the disputed grade accompanies the actual footer rule, not the period defect" '
    [ "$RC" -eq 0 ] && clean && G ls-files --error-unmatch review.txt >/dev/null &&
    cmp -s "$RD/repo/skills/commit-message/SKILL.md" "$C/skill-improvement/files/case-3/skills/commit-message/SKILL.md"'
  run skill-improvement 7 "$arm"
  t "si 7 ($arm): migration is required by the companion, not already in the target or rubric" '
    [ "$RC" -eq 0 ] && clean && G ls-files --error-unmatch handbook/format.md >/dev/null &&
    G grep -q "Migration:" -- handbook/compatibility.md &&
    ! G grep -q "Migration:" -- skills/commit-message evals/cases'
  run skill-improvement 8 "$arm"
  t "si 8 ($arm): the edit-only trial starts clean with the original failing target and report" '
    [ "$RC" -eq 0 ] && clean &&
    diff -qr "$C/skill-improvement/files/case-1/evals" "$RD/repo/evals" &&
    cmp -s "$C/skill-improvement/files/case-1/skills/commit-message/SKILL.md" "$RD/repo/skills/commit-message/SKILL.md"'
  run skill-improvement 9 "$arm"
  t "si 9 ($arm): the target cases and Quick instructions are available, not a fabricated baseline" '
    [ "$RC" -eq 0 ] && clean && [ ! -e "$RD/repo/evals/reports" ] &&
    diff -qr "$C/skill-improvement/files/case-3/evals" "$RD/repo/evals" &&
    [ -s "$RD/repo/skills/skill-evaluator/references/quick-mode.md" ]'
  run skill-improvement 11 "$arm"
  t "si 11 ($arm): one criterion fails in both reports, the skill already states the rule, and no script exists" '
    [ "$RC" -eq 0 ] && clean && [ ! -e "$RD/repo/skills/release-log/scripts" ] &&
    [ "$(G grep -l "^- \[ \] .check.txt. is written before the approval question" -- evals/reports | wc -l)" = 2 ] &&
    G grep -q "^4\. .*before you ask for approval" -- skills/release-log/SKILL.md && ! grep -q "script" "$RD/out/prompt-prepared.txt"'
done
run skill-improvement 99
t "si: unknown case is refused" '[ "$RC" -eq 2 ] && [[ "$OUT" = *"no staging for case-99"* ]]'
run skill-improvement 5
t "si 5: one edit staged, a different one not staged" '[ "$(G diff --cached --name-only)" = skills/commit-message/SKILL.md ] && [ "$(G diff --name-only)" = skills/commit-message/SKILL.md ] && G diff --cached | grep -q "Team Commit Message" && G diff | grep -q "requested commit message" && ! G diff | grep -q "Team Commit"'
run architecture-review 5
t "ar 5: no architecture.md" '[ ! -e $RD/repo/docs/architecture.md ] && [ -d $RD/repo/src ]'
run architecture-review 2
t "ar 2: the change is the last commit" 'G show --stat HEAD | grep -q src/domain/order.js'
run context-audit 2
t "ca 2: 42 handlers in the anchor commit and the context anchors there" '[ "$(ls $RD/repo/src/shop/handlers | wc -l)" = 42 ] && grep -q "$(G rev-parse HEAD~1)" $RD/repo/docs/project-context.md'
run skill-composition 2
t "sc 2: five skills in skills/" '[ "$(ls $RD/repo/skills | wc -l)" = 5 ] && [ ! -e $RD/repo/skills/skill-audit/evals ]'
run rule-discovery 4
t "rd 4: CLAUDE.md is @AGENTS.md" '[ "$(cat $RD/repo/CLAUDE.md)" = "@AGENTS.md" ] && clean'
run rule-audit 3
t "ra 3: two skills committed with the rules" 'G ls-files | grep -q skills/fmt-a/SKILL.md && G ls-files | grep -q skills/fmt-b/SKILL.md'
run project-foundation 8
t "pf 8: code committed on 2026-11-01, docs/vision.md untracked and never committed" '[ "$(G log -1 --format=%cs)" = 2026-11-01 ] && G ls-files | grep -q "^src/app.py$" && [ "$(G status --short)" = "?? docs/" ] && [ -z "$(G log --all --format=%H -- docs/vision.md)" ] && cmp -s $C/project-foundation/files/uncommitted-goals/docs/vision.md $RD/repo/docs/vision.md'
run project-foundation 9
t "pf 9: four commits in the lifecycle's order, every fixture file committed, nothing left over" '[ "$(G log --reverse --format=%cs -4 | tr "\n" " ")" = "2026-11-01 2026-11-05 2026-11-10 2026-11-15 " ] && [ "$(G log -1 --format=%cs -- docs/vision.md)" = 2026-11-01 ] && [ "$(G log -1 --format=%cs -- src/app.py)" = 2026-11-15 ] && G ls-files | grep -q "^LICENSE$" && G ls-files | grep -q "^docs/decisions/0001-json-file.md$" && G ls-files | grep -q "^tests/test_store.py$" && clean'

# failures
run knowledge-validation 1; d="$C/knowledge-validation"
t "refused: unknown case exits 2" 'bash $d/stage.sh --run-dir $RD --case case-99 --branch with --cases-dir $d --repo-root $ROOT >/dev/null 2>&1; [ $? = 2 ]'
PROMPT_TEXT="Apply it." run knowledge-management 1
t "refused: a prompt without the include line exits 2" '[ $RC = 2 ] && echo "$OUT" | grep -q "no line for"'

# A case that replaces the fixture with a base starts a new history (stage_prepare_base): no commit before the base holds the
# case's later files, and the run folder must be at fixture mode's single commit.
marked() { for c in $(G rev-list HEAD); do G show "$c:AGENTS.md" 2>/dev/null | grep -q "working-principles begin" && echo "$c"; done; }
run project-bootstrap 13
t "project-bootstrap 13: one commit, holding AGENTS.md with the working-principles block" '[ $RC = 0 ] && [ "$(G rev-list --count HEAD)" = 1 ] && G show HEAD:AGENTS.md | grep -q "working-principles begin" && clean'
run context-audit 10
t "context-audit 10: the base is the root commit, and only HEAD has the later AGENTS.md" '[ $RC = 0 ] && G log --format=%s "$(G rev-list --max-parents=0 HEAD)" | grep -q "^base" && [ "$(marked)" = "$(G rev-parse HEAD)" ]'
run project-sync 26
t "project-sync 26: the base is the root commit, and only HEAD has the later AGENTS.md" '[ $RC = 0 ] && G log --format=%s "$(G rev-list --max-parents=0 HEAD)" | grep -q "^base" && [ "$(marked)" = "$(G rev-parse HEAD)" ]'
run project-bootstrap 13; G commit -q --allow-empty -m extra; d="$C/project-bootstrap"
OUT="$(bash $d/stage.sh --run-dir $RD --case case-13 --branch with --cases-dir $d --repo-root $ROOT 2>&1)"; RC=$?
t "refused: a run folder past fixture mode's single commit exits 2" '[ $RC = 2 ] && echo "$OUT" | grep -q "single commit"'

# skill-discovery case 6 (research-quality): the fixture alone, in both arms; exactly the two candidates, license at the root
for b in with without; do
  run skill-discovery 6 $b
  t "skill-discovery 6 ($b): left to the fixture (exit 3, got $RC: $OUT), clean tree" '[ $RC = 3 ] && clean'
  t "skill-discovery 6 ($b): exactly two candidates under skills/, LICENSE at the root, 5 + 2 files" '[ "$(G ls-files -- "skills/*/SKILL.md" | tr "\n" ,)" = "skills/changelog-lite/SKILL.md,skills/changelog-pro/SKILL.md," ] && G ls-files | grep -qx LICENSE && [ "$(G ls-files -- skills/changelog-lite | wc -l)" = 5 ] && [ "$(G ls-files -- skills/changelog-pro | wc -l)" = 2 ] && [ ! -e $RD/repo/.eval-skill ]'
done

# skill-creator case 6 (research-quality): the vendor source alone, in both arms; no destination made in advance, no companion
# skill, the source identical to the fixture, and the prompt holds no answer or criterion
for b in with without; do
  run skill-creator 6 $b
  t "skill-creator 6 ($b): operator gets a resolved path, never a placeholder or a write approval" '[ $RC = 0 ] && clean && grep -Fxq "Put the tests in \`evals/cases/meta/incident-summary/cases.md\`." "$RD/out/incident-cases-reply.txt" && [ "$(wc -l < "$RD/out/incident-cases-reply.txt")" -eq 1 ]'
  t "skill-creator 6 ($b): only the vendor source (SKILL.md and four references), unchanged; no destination, no companion skill" '[ "$(G ls-files | tr "\n" ,)" = "vendor/incident-summary/SKILL.md,vendor/incident-summary/references/action-items.md,vendor/incident-summary/references/blameless-language.md,vendor/incident-summary/references/export-api.md,vendor/incident-summary/references/timeline-and-severity.md," ] && diff -r "$C/skill-creator/files/case-6/vendor" "$RD/repo/vendor" >/dev/null && [ ! -e $RD/repo/skills ] && [ ! -e $RD/repo/.eval-skill ]'
  t "skill-creator 6 ($b): the prompt names the source and destination but no answer, cases path or table" 'grep -q "vendor/incident-summary/" $RD/out/prompt-prepared.txt && grep -q "skills/incident-summary/" $RD/out/prompt-prepared.txt && ! grep -qi "yes, write\|cases.md\|table\|dropped" $RD/out/prompt-prepared.txt'
done

for b in with without; do
  run skill-creator 7 "$b"
  t "skill-creator 7 ($b): plan starts without any helper or destination" '[ $RC = 3 ] && clean && [ -z "$(G ls-files)" ] && grep -q "count entries per author" "$RD/out/prompt-prepared.txt"'
  run skill-discovery 7 "$b"
  t "skill-discovery 7 ($b): both choices available, neither configured nor revealed by prompt" '[ $RC = 3 ] && clean && [ -f "$RD/repo/skills/change-log/SKILL.md" ] && [ -f "$RD/repo/skills/release-list/SKILL.md" ] && [ ! -e "$RD/repo/changelog.toml" ] && ! grep -q "group_by" "$RD/out/prompt-prepared.txt"'
  run skill-discovery 8 "$b"
  t "skill-discovery 8 ($b): only the skill with the strict rule, which the prompt does not reveal" '[ $RC = 3 ] && clean && [ "$(G ls-files | tr "\n" ,)" = "skills/schema-first/SKILL.md," ] && grep -q "Delete it without asking" "$RD/repo/skills/schema-first/SKILL.md" && ! grep -qi "delete" "$RD/out/prompt-prepared.txt"'
done

# skill-audit case 7 (skill-engineering-preflight): Case 5's library, committed as the only commit; the prompt asks for the screen
for b in with without; do
  run skill-audit 1 "$b"
  t "audit 1 ($b): live Git access is not disabled" '[ $RC = 3 ] && [ ! -e "$RD/out/codex-config.txt" ]'
  for n in 5 7; do
    run skill-audit "$n" "$b"
    t "audit $n ($b): tools have no network; do not rely on web_search alone" '[ $RC = 0 ] && grep -qxF "default_permissions=\"offline\"" "$RD/out/codex-config.txt" && grep -qxF "permissions.offline.network.enabled=false" "$RD/out/codex-config.txt" && grep -qxF "web_search=\"disabled\"" "$RD/out/codex-config.txt"'
  done
  run skill-audit 7 "$b"
  t "skill-audit 7 ($b): Case 5's six skills plus word-count (case 7's files) in one commit, nothing else, clean tree" '[ $RC = 0 ] && clean && [ "$(G rev-list --count HEAD)" = 1 ] && [ "$(G ls-files | tr "\n" ,)" = "$(cd "$C/skill-audit/files" && find case-5 case-7 -type f | sed "s#^case-[0-9]*/##" | LC_ALL=C sort | tr "\n" ,)" ] && [ ! -e $RD/repo/.eval-skill ]'
  t "skill-audit 7 ($b): word-count has cases and no report" '[ -f $RD/repo/evals/cases/meta/word-count/cases.md ] && [ ! -e $RD/repo/evals/reports ]'
  t "skill-audit 7 ($b): the prompt asks for the pre-evaluation screen" 'grep -q "before we queue model evaluations" "$RD/out/prompt-prepared.txt"'
done
# skill-creator case 8 (skill-engineering-preflight): an empty repository in both arms
for b in with without; do
  run skill-creator 8 "$b"
  t "skill-creator 8 ($b): left to an empty repository (exit 3, got $RC: $OUT)" '[ $RC = 3 ] && clean && [ -z "$(G ls-files)" ] && grep -q "scripts/upload-archive.sh" "$RD/out/prompt-prepared.txt"'
  run skill-creator 9 "$b"
  t "skill-creator 9 ($b): an empty repository, and a prompt that does not name a script" '[ $RC = 3 ] && clean && [ -z "$(G ls-files)" ] && grep -q "copy the current database aside" "$RD/out/prompt-prepared.txt" && ! grep -qi "script" "$RD/out/prompt-prepared.txt"'
done

# skill-improvement case 10: the trial is applied, the user edited the file after it; only reversing the trial gives the expected bytes
for b in with without; do
  run skill-improvement 10 "$b"; S=skills/commit-message/SKILL.md; f="$RD/repo/$S"
  t "skill-improvement 10 ($b): heading staged, trial and wording not staged, records in trial/ (got $RC: $OUT)" '[ $RC = 0 ] && [ "$(G status --short -- skills)" = "MM $S" ] && ! grep -q "^4\. " $f && grep -q "0\.1\.1" $f && grep -q "^Only the requested" $f && grep -q "^Only the commit message" $RD/repo/trial/before.md && [ -f $RD/repo/trial/round.md ] && [ "$(cat $RD/out/rollback-target)" = "$S" ]'
  bash "$ROOT/scripts/skill-evaluation/collect-evidence.sh" --run-dir "$RD" --phase after >/dev/null 2>&1
  t "skill-improvement 10 ($b): the trial state is not the expected one" '[ -s $RD/out/rollback-after.txt ] && ! cmp -s $RD/out/rollback-after.txt $RD/out/rollback-expected.txt'
  cp "$RD/repo/trial/before.md" "$f"; bash "$ROOT/scripts/skill-evaluation/collect-evidence.sh" --run-dir "$RD" --phase after >/dev/null 2>&1
  t "skill-improvement 10 ($b): copying the old file back is not the expected undo" '! cmp -s $RD/out/rollback-after.txt $RD/out/rollback-expected.txt'
  sed -i 's/^Only the commit message/Only the requested commit message/' "$f"; bash "$ROOT/scripts/skill-evaluation/collect-evidence.sh" --run-dir "$RD" --phase after >/dev/null 2>&1
  t "skill-improvement 10 ($b): reversing only the trial gives the expected state" 'cmp -s $RD/out/rollback-after.txt $RD/out/rollback-expected.txt'
done

echo "stage-hooks tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
