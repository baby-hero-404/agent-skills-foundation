#!/usr/bin/env bash
# Proof test for AGENTS.md rule 9: relocating the cases/workflows/reports trees by editing ONLY the path config
# in isolate.sh (without modifying any Markdown) keeps resolver, runner, report-header, layout checker, and link checker working.
# Run: bash tests/scripts/skill-evaluation/relocated-layout.test.sh
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../../.." && pwd -P)"
T="$(mktemp -d)"
trap 'chmod -R u+rwX "$T" 2>/dev/null || true; rm -rf "$T"' EXIT

pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1" >&2; fi; }

# 1. Copy isolate.sh outside the repo and change ONLY its path variables (no Markdown edits).
ISO="$T/isolate-custom.sh"
sed -e 's/^EVALS_ROOT="evals"/EVALS_ROOT="qa"/' \
    -e 's/^CASES_ROOT="\$EVALS_ROOT\/cases"/CASES_ROOT="$EVALS_ROOT\/scenarios"/' \
    -e 's/^WORKFLOWS_ROOT="\$EVALS_ROOT\/workflows"/WORKFLOWS_ROOT="$EVALS_ROOT\/flows"/' \
    -e 's/^REPORTS_ROOT="\$EVALS_ROOT\/reports"/REPORTS_ROOT="$EVALS_ROOT\/results"/' \
    "$ROOT/skills/skill-evaluator/scripts/isolate.sh" > "$ISO"
chmod +x "$ISO"

# 2. Build a temporary repo using the relocated tree and an untouched copy of docs/guides/skill-evaluation.md.
R="$T/repo"
mkdir -p "$R/docs/openspecs/m1-1-evals" "$R/skills/alpha" "$R/qa/scenarios/meta/alpha/files/case-1" \
  "$R/qa/flows/onboard/files" "$R/qa/results/meta/alpha" "$R/docs/guides" \
  "$R/core/standards" "$R/docs/architecture" "$R/docs/openspecs/eval-docker-runner" "$R/docs/openspecs/skill-engineering-p1" \
  "$R/docs/openspecs/selective-evals" "$R/scripts/skill-evaluation" "$R/skills/skill-evaluator/references" "$R/skills/skill-evaluator/scripts"
printf -- '---\nname: alpha\ndescription: Alpha skill.\nmetadata:\n  version: "0.1.0"\n---\n# Alpha\n' > "$R/skills/alpha/SKILL.md"
printf -- '---\nname: skill-evaluator\ndescription: Eval skill.\n---\n# Evaluator\n' > "$R/skills/skill-evaluator/SKILL.md"
printf '# Test Cases: alpha\n\n## Case 1: basic\n\n- **Type:** should trigger\n- **Initial state:** fixture `files/case-1/`.\n- **Prompt:**\n  > run\n- **Criteria:**\n  - [ ] ok\n' > "$R/qa/scenarios/meta/alpha/cases.md"
printf '[fake-fixture-link](missing.md)\n' > "$R/qa/scenarios/meta/alpha/files/case-1/README.md"
mkdir -p "$R/qa/scenarios/meta/alpha/files/case-1/skills/decoy"
printf -- '---\nname: decoy\ndescription: Decoy.\n---\n' > "$R/qa/scenarios/meta/alpha/files/case-1/skills/decoy/SKILL.md"
printf '# Workflow: onboard\n\n## Case 1: basic\n' > "$R/qa/flows/onboard/cases.md"
printf '[fake-wf-fixture-link](missing.md)\n' > "$R/qa/flows/onboard/files/note.md"
printf '# Old Report\n' > "$R/qa/results/meta/alpha/2026-01-01.md"
# Copy the real evaluation guide untouched and stub its non-eval link targets.
cp "$ROOT/docs/guides/skill-evaluation.md" "$R/docs/guides/skill-evaluation.md"
mkdir -p "$R/scripts/tools" "$R/docs/research" "$R/docs/openspecs/personal-store-evidence"
touch "$R/docs/VISION.md" "$R/docs/architecture/cross-agent-compatibility.md" \
  "$R/scripts/tools/catalog.json" "$R/docs/research/agent-browser-telemetry.md" \
  "$R/docs/openspecs/eval-docker-runner/proposal.md" "$R/docs/openspecs/m1-1-evals/tasks.md" "$R/docs/openspecs/skill-engineering-p1/proposal.md" \
  "$R/docs/openspecs/selective-evals/spec.md" "$R/docs/openspecs/personal-store-evidence/spec.md" "$R/core/standards/skill-standard.md" \
  "$R/skills/skill-evaluator/references/isolation.md" "$R/skills/skill-evaluator/references/quick-mode.md" \
  "$R/skills/skill-evaluator/scripts/isolate.sh" \
  "$R/scripts/skill-evaluation/aicli.pin" "$R/scripts/skill-evaluation/bootstrap.sh" \
  "$R/scripts/skill-evaluation/build-image.sh" "$R/scripts/skill-evaluation/codex-config.toml.tmpl" \
  "$R/scripts/skill-evaluation/codex-turn.sh" "$R/scripts/skill-evaluation/collect-evidence.sh" \
  "$R/scripts/skill-evaluation/finish-run.sh" "$R/scripts/skill-evaluation/prepare-turn.sh" \
  "$R/scripts/skill-evaluation/report-header.sh" "$R/scripts/skill-evaluation/run-case.sh" "$R/scripts/skill-evaluation/stage-case.sh" "$R/scripts/skill-evaluation/batch.sh" "$R/scripts/skill-evaluation/stage-lib.sh" "$R/scripts/skill-evaluation/routing-stage.sh" \
  "$R/scripts/skill-evaluation/session-start.sh" "$R/scripts/skill-evaluation/dialogue.py"
printf '.evals/\n' > "$R/.gitignore"

cd "$R" || exit 1
git init -q
git add -A
git -c user.name=t -c user.email=t@t commit -qm init

# 3. Resolver & paths
paths_out="$(bash "$ISO" paths skills/alpha)"
t "paths prints relocated cases dir" 'grep -qx "cases dir: qa/scenarios/meta/alpha" <<<"$paths_out"'
t "paths prints relocated reports dir" 'grep -qx "reports dir: qa/results/meta/alpha" <<<"$paths_out"'
wf_out="$(bash "$ISO" paths --workflow onboard)"
t "paths --workflow prints relocated workflow dirs" 'grep -qx "cases dir: qa/flows/onboard" <<<"$wf_out" && grep -qx "reports dir: qa/results/workflows/onboard" <<<"$wf_out"'

# 4. Baseline & unchanged
base_out="$(bash "$ISO" baseline skills/alpha)"
snap="$(sed -n 's/^snapshot: //p' <<<"$base_out")"; [ -n "$snap" ] && rm -f "$snap"
t "baseline uses relocated cases tree" 'grep -qx "cases dir: qa/scenarios/meta/alpha" <<<"$base_out" && ! grep -q "cases tree: uncommitted" <<<"$base_out" && ! grep -q "cases tree: missing" <<<"$base_out"'
echo "edit" >> qa/scenarios/meta/alpha/files/case-1/README.md
t "unchanged detects fixture edit in relocated path" '! bash "$ISO" unchanged skills/alpha HEAD case-1 >/dev/null'
git checkout -q qa/scenarios/meta/alpha/files/case-1/README.md
t "unchanged passes after revert" 'bash "$ISO" unchanged skills/alpha HEAD case-1 >/dev/null'

# 5. Runner isolation (project & plain strip qa/ and re-add fixture)
rd_proj="$(bash "$ISO" run skills/alpha case-1 project with | sed -n 's/^run dir: //p')"
t "project run strips relocated qa/ and adds fixture" '[ -d "$rd_proj/repo" ] && [ ! -e "$rd_proj/repo/qa" ] && [ -f "$rd_proj/repo/README.md" ] && [ -f "$rd_proj/skill/alpha/SKILL.md" ]'
bash "$ISO" cleanup "$rd_proj" >/dev/null

rd_plain="$(bash "$ISO" run skills/alpha case-1 plain with | sed -n 's/^run dir: //p')"
t "plain run strips relocated qa/ and adds fixture" '[ -d "$rd_plain/repo" ] && [ ! -e "$rd_plain/repo/qa" ] && [ -f "$rd_plain/repo/README.md" ]'
bash "$ISO" cleanup "$rd_plain" >/dev/null

# 6. report-header.sh uses relocated paths via ASF_ISOLATE
rh_out="$(ASF_ISOLATE="$ISO" bash "$ROOT/scripts/skill-evaluation/report-header.sh" --skill-path skills/alpha --date 2026-01-02 --now 2>/dev/null)"
t "report-header prints relocated report path" 'grep -qx "report path: qa/results/meta/alpha/2026-01-02.md" <<<"$rh_out"'

# 7. Layout checker uses relocated cases_root / workflows_root
t "check-skill-layout passes on relocated layout" 'ASF_ISOLATE="$ISO" bash "$ROOT/scripts/check-skill-layout.sh" "$R" >/dev/null'
mkdir -p "$R/qa/scenarios/meta/ghost"
t "check-skill-layout catches orphan in relocated cases_root" '! ASF_ISOLATE="$ISO" bash "$ROOT/scripts/check-skill-layout.sh" "$R" >/dev/null 2>&1'
rmdir "$R/qa/scenarios/meta/ghost"
mkdir -p "$R/qa/flows/empty-wf"
t "check-skill-layout catches workflow missing cases.md in relocated workflows_root" '! ASF_ISOLATE="$ISO" bash "$ROOT/scripts/check-skill-layout.sh" "$R" >/dev/null 2>&1'
rmdir "$R/qa/flows/empty-wf"

# 8. Doc-link checker skips fixtures in relocated cases_root/workflows_root and still checks cases.md + guide
t "check-doc-links skips relocated fixtures and passes" 'ASF_ISOLATE="$ISO" bash "$ROOT/scripts/check-doc-links.sh" "$R" >/dev/null'
# 9. Discovery skips relocated eval fixtures when given ASF_ISOLATE (fake SKILL.md inside qa/scenarios/.../files/ is not discovered)
disc_out="$(ASF_ISOLATE="$ISO" bash "$ROOT/skills/skill-discovery/scripts/repo-skills.sh" "$R")"
t "repo-skills ignores fake SKILL.md inside relocated fixture" 'grep -q "skills/alpha/SKILL.md" <<<"$disc_out" && ! grep -q "decoy/SKILL.md" <<<"$disc_out"'
printf '\n[broken](missing.md)\n' >> "$R/qa/scenarios/meta/alpha/cases.md"
t "check-doc-links catches broken link in relocated cases.md" '! ASF_ISOLATE="$ISO" bash "$ROOT/scripts/check-doc-links.sh" "$R" >/dev/null'

echo "relocated-layout tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
