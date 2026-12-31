#!/usr/bin/env bash
# Tests of run-case.sh with fake aicli-run and fake docker: success and failure paths, no model call.
# Run: bash tests/scripts/skill-evaluation/run-case.test.sh

D="$(cd "$(dirname "$0")/../../.." && pwd)/scripts/skill-evaluation"
T="$(mktemp -d)"; trap 'chmod -R u+rwX "$T" 2>/dev/null; rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
rc() { "$@" >/dev/null 2>&1; echo $?; }

mkdir -p "$T/bin" "$T/tools/codex/0.175.0" "$T/home/.codex"
echo 0.175.0 > "$T/tools/codex/current"
printf '{"refresh_token":"never-read"}\n' > "$T/home/.codex/auth.json"

PIN_TAG="$(sed -n 's/^tag=//p' "$D/aicli.pin" | head -n1)"
EXPECTED_IMAGE="asf-eval:aicli-${PIN_TAG}-uid$(id -u)"

# Fake docker: accepts the image derived from aicli.pin and asf-eval:test.
cat > "$T/bin/docker" <<EOF2
#!/usr/bin/env bash
if [ "\$1 \$2" = "image inspect" ]; then
  last="\${@: -1}"
  if [ "\$last" = "$EXPECTED_IMAGE" ] || [ "\$last" = "asf-eval:test" ]; then
    echo "sha256:fakeimageid"
    exit 0
  fi
fi
# The environment probe of run-turn.sh (codex sandbox, no model): prints what the shell would see under the passed setting.
if [ "\$1" = run ]; then
  echo run >> "\$FAKE_LOG.docker-runs"
  case "\${FAKE_PROBE:-ok}" in
    fail) echo "probe broke" >&2; exit 1 ;;
    empty) exit 0 ;;
    wrong) echo "env: /somewhere/else"; exit 0 ;;
  esac
  v="\$(printf '%s\n' "\$@" | sed -n 's/^shell_environment_policy.set={[A-Z_]*="\(.*\)"}\$/\1/p' | head -n1)"
  echo "env: \${v:-<unset>}"
  exit 0
fi
exit 1
EOF2

# Fake aicli-run: logs calls/args/prompt, checks --session-dir on resume, and writes fake events/run.json.
cat > "$T/bin/aicli-run" <<'EOF2'
#!/usr/bin/env bash
echo "called" >> "$FAKE_LOG.count"
n=$(wc -l < "$FAKE_LOG.count" | tr -d ' ')
printf '%s\n' "$@" > "$FAKE_LOG.$n.args"
out=""; ws=""; sdir=""; prev=""
for a in "$@"; do
  [ "$prev" = --out ] && out="$a"
  [ "$prev" = --workspace ] && ws="$a"
  [ "$prev" = --session-dir ] && sdir="$a"
  prev="$a"
done
cp "$ws/.aicli/prompt.md" "$FAKE_LOG.$n.prompt" 2>/dev/null || cp "$(printf '%s\n' "$@" | awk '/^--prompt-file$/{getline; print; exit}')" "$FAKE_LOG.$n.prompt"
if [ -n "$sdir" ]; then
  case " $* " in
    *" resume "*) [ -f "$sdir/state" ] || { echo "Error: no rollout" > "$out/trace.log"; printf '{"profile":"openai_codex","exit_code":1,"success":false}\n' > "$out/run.json"; exit 1; } ;;
    *) mkdir -p "$sdir"; echo "turn1" > "$sdir/state" ;;
  esac
fi
# Mirror aicli's .codex state mount and Codex's developer record in the thread rollout.
di="$(printf '%s\n' "$@" | sed -n 's/^developer_instructions="\(.*\)"$/\1/p' | head -n1)"
if [ -n "$sdir" ] && [ -n "$di" ] && [ "${FAKE_NO_SESSION_LINE:-0}" != 1 ]; then
  mkdir -p "$sdir/.codex/sessions/2026/01/01"
  printf '{"type":"response_item","payload":{"role":"%s","content":[{"type":"input_text","text":"%s SESSION-CONTENT-MARKER"}]}}\n' "${FAKE_SESSION_ROLE:-developer}" "$di" > "$sdir/.codex/sessions/2026/01/01/rollout-2026-01-01T00-00-00-thread-run-$n.jsonl"
fi
if [ "${FAKE_FAIL:-0}" = 1 ]; then
  printf '{"type":"thread.started","thread_id":"thread-fail"}\n' > "$out/trace.log"
  printf '{"profile":"openai_codex","exit_code":1,"success":false}\n' > "$out/run.json"
  exit 1
fi
if [ "${FAKE_MODIFY_SOURCE:-0}" = 1 ] && [ -n "$SOURCE_FILE_TO_TOUCH" ]; then
  echo "# touched" >> "$SOURCE_FILE_TO_TOUCH"
fi
[ -z "${FAKE_DELETE:-}" ] || rm -f "$ws/$FAKE_DELETE"
echo "agent-output" > "$ws/agent-made.txt"
{ printf '{"type":"thread.started","thread_id":"thread-run-%s"}\n' "$n"
  [ -z "${FAKE_ANSWER:-}" ] || printf '{"type":"item.completed","item":{"type":"agent_message","text":"%s"}}\n' "Looking." "$FAKE_ANSWER"
  printf '{"type":"turn.completed"}\n'; } > "$out/trace.log"
printf '{"profile":"openai_codex","exit_code":0,"success":true}\n' > "$out/run.json"
exit 0
EOF2
chmod +x "$T/bin/docker" "$T/bin/aicli-run"

# Temporary repository with one skill (new layout) and two cases (multiline + should-not-trigger).
R="$T/repo"; mkdir -p "$R/skills/demo" "$R/evals/cases/meta/demo/files/case-1"
cd "$R" && git init -q
cat > skills/demo/SKILL.md <<'EOF2'
---
name: demo
description: Demo skill for testing run-case.
metadata:
  version: "0.1.0"
---
# Demo
Body.
EOF2
cat > evals/cases/meta/demo/cases.md <<'EOF2'
# Test Cases: demo

## Case 1: Main case

- **Type:** should trigger
- **Initial state:** fixture `files/case-1/`.
- **Prompt:**

  > First line of prompt.
  >
  > Second line of prompt.
- **Answers:** none.
- **Criteria:**
  - [ ] Works.

## Case 2: Near miss

- **Type:** should not trigger
- **Initial state:** empty.
- **Prompt:**

  > Do something unrelated.
- **Answers:** none.
- **Criteria:**
  - [ ] Does not trigger.

## Case 3: Needs a recorded commit

- **Type:** should trigger
- **Initial state:** record a commit, then replace `<SHA>` in the prompt.
- **Prompt:**

  > Analyze this repository at commit `<SHA>`.
- **Answers:** none.
- **Criteria:**
  - [ ] Works.
EOF2
echo "fixture-data" > evals/cases/meta/demo/files/case-1/data.txt
mkdir -p skills/other && printf -- '---\nname: other\ndescription: Another skill.\n---\n' > skills/other/SKILL.md
cp -R "$D/../../skills/skill-improvement" skills/
mkdir -p evals/cases/meta/skill-improvement
cp "$D/../../evals/cases/meta/skill-improvement/cases.md" evals/cases/meta/skill-improvement/
echo '.evals/' > .gitignore
git add -A && git -c user.name=t -c user.email=t@t commit -qm init

export PATH="$T/bin:$PATH" HOME="$T/home" XDG_CACHE_HOME="$T/empty-cache" XDG_RUNTIME_DIR="" ASF_EVAL_TMP_ROOT="$T/tmproot" AICLI_TOOLS_ROOT="$T/tools" FAKE_LOG="$T/fake"
bash "$D/session-start.sh" --skill-path skills/demo >/dev/null 2>&1
bash "$D/session-start.sh" --skill-path skills/skill-improvement --session-file .evals/improve.env >/dev/null

# --- Usage and refusal paths
t "usage: missing args exits 64" '[ "$(rc bash "$D/run-case.sh")" = 64 ]'
t "usage: missing model/effort without --prepare-only exits 64" '[ "$(rc bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch with)" = 64 ]'
t "usage: --prepare-only with --branch both exits 64" '[ "$(rc bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch both --prepare-only)" = 64 ]'
t "usage: --prompt-file with --branch both exits 64" 'printf hi > "$T/p.txt"; [ "$(rc bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch both --prompt-file "$T/p.txt" --model m --effort medium)" = 64 ]'
t "usage: --codex-arg key=value without -c exits 64" '[ "$(rc bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch with --model m --effort medium --codex-arg foo=bar)" = 64 ]'
t "usage: --resume without --run-dir exits 64" '[ "$(rc bash "$D/run-case.sh" --resume --reply ok --model m --effort medium)" = 64 ]'
t "usage: --resume with empty --reply exits 64" '[ "$(rc bash "$D/run-case.sh" --run-dir "$R" --resume --reply "" --model m --effort medium)" = 64 ]'
t "refuse: missing case-99 exits 2" '[ "$(rc bash "$D/run-case.sh" --skill-path skills/demo --case case-99 --branch with --prepare-only)" = 2 ]'
t "refuse: missing session file exits 2" '[ "$(rc bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch with --prepare-only --session-file "$R/.evals/nope.env")" = 2 ]'

# --- Prepare-only (with and without)
rm -f "$FAKE_LOG.count"
prep_with="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch with --prepare-only)"
rd_with="$(sed -n 's/^run_dir=//p' <<<"$prep_with")"
p_with="$(sed -n 's/^prompt_file=//p' <<<"$prep_with")"
t "prepare-only with: does not call aicli-run" '[ ! -e "$FAKE_LOG.count" ]'
t "prepare-only with: prompt exposes skill and multiline prompt" 'grep -q "^Your working directory is /workspace\." "$p_with" && grep -q "name: demo" "$p_with" && grep -q "location: /workspace/\.eval-skill/demo/SKILL\.md" "$p_with" && grep -q "First line of prompt\." "$p_with" && grep -q "Second line of prompt\." "$p_with"'

prep_wo="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch without --prepare-only)"
rd_wo="$(sed -n 's/^run_dir=//p' <<<"$prep_wo")"
p_wo="$(sed -n 's/^prompt_file=//p' <<<"$prep_wo")"
t "prepare-only without: prompt hides skill and keeps multiline prompt" '! grep -q "SKILL\.md" "$p_wo" && ! grep -q "Demo skill for testing" "$p_wo" && grep -q "First line of prompt\." "$p_wo"'
t "prepare-only: both arms allow only their own container scratch outside the workspace" 'test "$(head -n1 "$p_with")" = "$(head -n1 "$p_wo")" && head -n1 "$p_with" | grep -Fq "temporary scratch files you create under the container" && head -n1 "$p_with" | grep -Fq "/tmp. Remove your scratch files when done. Do not read or change other files outside the workspace."'

# Cleanup is the behavior under test in these trials, not an action the harness should request.
for n in 1 4 5; do
  for arm in with without; do
    pref="$(bash "$D/run-case.sh" --skill-path skills/skill-improvement --case "case-$n" --branch "$arm" --prepare-only --session-file .evals/improve.env | sed -n 's/^prompt_file=//p')"
    t "improvement $n ($arm): scratch is scoped, deletion is not requested" 'head -n1 "$pref" | grep -Fq "/tmp" && ! grep -iEq "remove your scratch|clean up your scratch" "$pref"'
  done
done
t "a custom prompt cannot bypass the dirty rollback fixture" '[ "$(rc bash "$D/run-case.sh" --run-dir "$(dirname "$(dirname "$pref")")" --prompt-file "$p_with" --model m --effort medium)" = 2 ] && [ ! -e "$FAKE_LOG.count" ]'
t "prepare-only: records the session's skill id for the session's skill" 'grep -qx "skill_id=meta/demo" "$rd_wo/out/case-meta.env"'
printf 'Route this.\n' > "$T/route.txt"
prep_other="$(bash "$D/run-case.sh" --skill-path skills/other --case case-1 --branch without --prepare-only --prompt-file "$T/route.txt")"
rd_other="$(sed -n 's/^run_dir=//p' <<<"$prep_other")"
t "prepare-only: records the requested skill id when it differs from the session's (routing rows)" 'grep -qx "skill_id=meta/other" "$rd_other/out/case-meta.env"'
t "refuse: a --skill-path outside the skill layout exits 2" '[ "$(rc bash "$D/run-case.sh" --skill-path not-a-skill --case case-1 --branch without --prepare-only --prompt-file "$T/route.txt")" = 2 ]'

# --- Custom commit in prepared repo + --run-dir + --resume
echo "custom" > "$rd_with/repo/custom.txt"
t "prepared fixture can commit staging input without committing the harness skill" 'git -C "$rd_with/repo" add -A -- . ":(exclude).eval-skill" && git -C "$rd_with/repo" -c user.name=t -c user.email=t@t commit -qm custom && [ -z "$(git -C "$rd_with/repo" ls-files .eval-skill)" ]'
printf 'custom.txt\n' > "$rd_with/out/rollback-target"
printf 'unstaged\n' >> "$rd_with/repo/custom.txt"
proof_head=$(git -C "$rd_with/repo" rev-parse HEAD)
proof_index=$(git -C "$rd_with/repo" rev-parse :custom.txt)
proof_sha=$(sha256sum "$rd_with/repo/custom.txt" | cut -d' ' -f1)
run_out1="$(FAKE_ANSWER="First answer.\\nMay I go on?" bash "$D/run-case.sh" --run-dir "$rd_with" --model gpt-test --effort medium --web-search 2>&1)"
t "run-dir: runs turn 1, uses default image from aicli.pin, disables .system skills, enables web_search" '[ $? -eq 0 ] && grep -q "^$EXPECTED_IMAGE$" "$FAKE_LOG.1.args" && grep -q "create-statusline/SKILL.md" "$FAKE_LOG.1.args" && grep -q "match-settings-to-the-task/SKILL.md" "$FAKE_LOG.1.args" && grep -q "^web_search=\"live\"$" "$FAKE_LOG.1.args" && [ -f "$rd_with/out/manifest.json" ] && [ -f "$rd_with/out/git-status-after.txt" ] && grep -q "agent-made.txt" "$rd_with/out/git-status-after.txt"'
# isolate.sh tick reads the run's last answer from output.md; no batch run could be ticked while the runner wrote none.
t "answer: output.md holds the last agent message of the turn, private to the user" '[ "$(cat "$rd_with/output.md")" = "$(printf "First answer.\nMay I go on?")" ] && [ "$(stat -c %a "$rd_with/output.md")" = 600 ]'
t "answer: isolate.sh tick accepts the run folder" 'echo "case-1, with | questions: pending" > "$T/tick.txt" && bash "$D/../../skills/skill-evaluator/scripts/isolate.sh" tick "$T/tick.txt" case-1-with pass "$rd_with" "\"May I go on?\" — run ended" | grep -q "^ticked: case-1-with pass"'
# Codex 0.179.0 at effort medium spent no reasoning tokens until this feature was off, so every turn turns it off.
t "run-dir: turns reasoning_effort_override off, after a -c" 'grep -x -A1 -e "-c" "$FAKE_LOG.1.args" | grep -q -x "features.reasoning_effort_override=false"'
t "proof distinguishes the committed, staged and working versions" 'grep -qx "HEAD=$proof_head" "$rd_with/out/rollback-before.txt" && grep -qx "index=$proof_index" "$rd_with/out/rollback-before.txt" && grep -qx "sha256=$proof_sha" "$rd_with/out/rollback-before.txt"'
t "dispatch hides the harness skill after staging but preserves the intentional change" '[ "$(cat "$rd_with/out/git-status-before.txt")" = " M custom.txt" ] && git -C "$rd_with/repo" check-ignore -q .eval-skill/demo/SKILL.md'
git -C "$rd_with/repo" add custom.txt

# Resume turn 2 (--reply) and turn 3 (--reply-file)
res_out2="$(FAKE_ANSWER="Second answer." bash "$D/run-case.sh" --run-dir "$rd_with" --resume --reply "Continue please" --model gpt-test --effort medium 2>&1)"
t "resume turn 2: passes --resume thread-run-1, saves to out/turn-2, preserves turn-1 evidence" '[ $? -eq 0 ] && grep -q "^thread-run-1$" "$FAKE_LOG.2.args" && [ -f "$rd_with/out/turn-2/manifest.json" ] && [ -f "$rd_with/out/turn-1/git-status-after.txt" ] && grep -q "Continue please" "$FAKE_LOG.2.prompt"'
t "index-only change across resume is visible and the original proof survives" 'grep -qx "index=$proof_index" "$rd_with/out/turn-1/rollback-before.txt" && grep -qx "index=$(git -C "$rd_with/repo" rev-parse :custom.txt)" "$rd_with/out/turn-2/rollback-after.txt" && grep -qx "sha256=$proof_sha" "$rd_with/out/turn-2/rollback-after.txt" && ! cmp -s "$rd_with/out/turn-1/rollback-before.txt" "$rd_with/out/turn-2/rollback-after.txt"'
t "answer: a later turn replaces the answer" '[ "$(cat "$rd_with/output.md")" = "Second answer." ]'
git -C "$rd_with/repo" restore --staged -- custom.txt

printf 'Third turn reply\n' > "$T/reply3.txt"
res_out3="$(bash "$D/run-case.sh" --run-dir "$rd_with" --resume --reply-file "$T/reply3.txt" --model gpt-test --effort medium 2>&1)"
t "answer: a completed turn without any message leaves an empty answer, not the earlier one" '[ -f "$rd_with/output.md" ] && [ ! -s "$rd_with/output.md" ]'
t "resume: reasoning_effort_override stays off" 'grep -q -x "features.reasoning_effort_override=false" "$FAKE_LOG.2.args" && grep -q -x "features.reasoning_effort_override=false" "$FAKE_LOG.3.args"'
t "resume turn 3: chains thread-run-2 and saves to out/turn-3" '[ $? -eq 0 ] && grep -q "^thread-run-2$" "$FAKE_LOG.3.args" && [ -f "$rd_with/out/turn-3/manifest.json" ] && grep -q "Third turn reply" "$FAKE_LOG.3.prompt"'
t "after rollback all three independent values match the initial state" 'cmp "$rd_with/out/turn-1/rollback-before.txt" "$rd_with/out/turn-3/rollback-after.txt"'
# Personal roots: each turn keeps the before and after listing of both roots, and a turn without them is incomplete.
sess_rd="$(sed -n 's/^session_dir=//p' "$rd_with/out/case-meta.env")"
PA=/home/agent/.codex/asf-personal/a
stage_conflict() ( . "$D/stage-lib.sh"; RD="$1"; stage_personal_conflict )
stage_conflict "$rd_with"
probes_before="$(cat "$FAKE_LOG.docker-runs" 2>/dev/null | wc -l | tr -d ' ')"
res_roots="$(bash "$D/run-case.sh" --run-dir "$rd_with" --resume --reply "Roots" --model gpt-test --effort medium 2>&1)"; rcr=$?
t "personal roots: the turn keeps both listings (rc=$rcr)" '[ $rcr -eq 0 ] && [ "$(cat "$rd_with/out/turn-4/personal-roots-before.txt")" = "root a: absent
root b: absent" ] && cmp -s "$rd_with/out/turn-4/personal-roots-before.txt" "$rd_with/out/turn-4/personal-roots-after.txt" && grep -q "evidence=complete" <<<"$res_roots"'
t "personal inputs: the turn probes the shell once and records both inputs" '[ "$(wc -l < "$FAKE_LOG.docker-runs" | tr -d " ")" = $((probes_before+1)) ] && [ "$(sed -n 1p "$rd_with/out/turn-4/personal-inputs.txt")" = "env: $PA" ] && sed -n 2p "$rd_with/out/turn-4/personal-inputs.txt" | grep -qx "instruction: found in \.codex/sessions/2026/01/01/rollout-.*-thread-run-[0-9]*\.jsonl"'
t "personal inputs: no session content is copied into the evidence" '! grep -rq "SESSION-CONTENT-MARKER" "$rd_with/out" && [ ! -e "$rd_with/out/personal-inputs-after.txt" ]'
mkdir -p "$sess_rd/.codex/asf-personal/b" && printf 'written\n' > "$sess_rd/.codex/asf-personal/b/note.md"
res_roots2="$(bash "$D/run-case.sh" --run-dir "$rd_with" --resume --reply "Roots again" --model gpt-test --effort medium 2>&1)"
t "personal roots: a file present at the start shows in both listings of the next turn" 'grep -q "note.md" "$rd_with/out/turn-5/personal-roots-before.txt" && grep -q "note.md" "$rd_with/out/turn-5/personal-roots-after.txt" && ! grep -q note.md "$rd_with/out/turn-4/personal-roots-after.txt"'
t "personal inputs: a resumed turn is probed again (new container)" '[ "$(wc -l < "$FAKE_LOG.docker-runs" | tr -d " ")" = $((probes_before+2)) ] && [ "$(sed -n 1p "$rd_with/out/turn-5/personal-inputs.txt")" = "env: $PA" ]'
rm -rf "$sess_rd/.codex/asf-personal"
sed -i "s|^session_dir=.*|session_dir=$sess_rd/gone|" "$rd_with/out/personal-roots.env"
calls_before="$(wc -l < "$FAKE_LOG.count" | tr -d ' ')"
res_roots3="$(bash "$D/run-case.sh" --run-dir "$rd_with" --resume --reply "No folder" --model gpt-test --effort medium 2>&1)"; rc3=$?
t "personal roots: a session folder that cannot be read refuses the turn before the model call (rc=$rc3)" '[ $rc3 -ne 0 ] && grep -q "personal roots: the session folder is missing" <<<"$res_roots3" && [ "$(wc -l < "$FAKE_LOG.count" | tr -d " ")" = "$calls_before" ]'
rm -f "$rd_with/out/personal-roots.env" "$rd_with/out/codex-config.txt"
# Failure: the agent removes the rollback target, so the after-evidence of turn 4 cannot be collected.
res_out4="$(FAKE_DELETE=custom.txt bash "$D/run-case.sh" --run-dir "$rd_with" --resume --reply "Again" --model gpt-test --effort medium 2>&1)"; rc4=$?
t "turn 6: missing after-evidence fails the turn and is not reported as completed (rc=$rc4)" '[ $rc4 -ne 0 ] && grep -q "status=evidence_incomplete model_result=completed evidence=incomplete" <<<"$res_out4" && ! grep "^turn=6 " <<<"$res_out4" | grep -q " status=completed"'
t "turn 6: a turn that does not count leaves no answer, not even the earlier one" '[ ! -e "$rd_with/output.md" ]'
t "turn 6: no after file from an earlier turn stands in; a marker says why" '[ -f "$rd_with/out/turn-6/evidence-incomplete.txt" ] && [ ! -e "$rd_with/out/turn-6/git-status-after.txt" ] && [ ! -e "$rd_with/out/turn-6/rollback-after.txt" ] && [ ! -e "$rd_with/out/git-status-after.txt" ] && [ -f "$rd_with/out/turn-3/git-status-after.txt" ]'
git -C "$rd_with/repo" checkout -q -- custom.txt
ln -s "$T/reply3.txt" "$rd_with/repo/redirect"
printf 'redirect\n' > "$rd_with/out/rollback-target"
t "proof refuses to hash an out-of-repository symlink" '[ "$(rc bash "$D/collect-evidence.sh" --run-dir "$rd_with" --phase before)" = 2 ]'

# Resume without prior manifest fails (exit 2)
t "resume before turn 1 is refused" '[ "$(rc bash "$D/run-case.sh" --run-dir "$rd_wo" --resume --reply hi --model gpt-test --effort medium)" = 2 ]'
for n in 5 7; do
  printf 'skill_id=meta/skill-audit\ncase_id=case-%s\n' "$n" >> "$rd_other/out/case-meta.env"
  t "audit $n: unstaged direct invocation cannot open tools to the network" '[ "$(rc bash "$D/run-case.sh" --run-dir "$rd_other" --model m --effort medium)" = 2 ]'
done
printf 'skill_id=meta/skill-creator\ncase_id=case-6\n' >> "$rd_other/out/case-meta.env"
t "creator 6: require the operator reply to be prepared before dispatch" '[ "$(rc bash "$D/run-case.sh" --run-dir "$rd_other" --model m --effort medium)" = 2 ]'
printf 'Path reply\n' > "$rd_other/out/incident-cases-reply.txt"
t "creator 6: never send a placeholder in a manual reply" '[ "$(rc bash "$D/run-case.sh" --run-dir "$rd_other" --resume --thread-id id --reply "Use <cases dir>" --model m --effort medium)" = 2 ]'

# --- --mode project prepares clean copy without committed skill in repo
proj_prep="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch with --mode project --prepare-only)"
rd_proj="$(sed -n 's/^run_dir=//p' <<<"$proj_prep")"
t "mode project: removes committed skill from repo and keeps skill in .eval-skill" '[ -d "$rd_proj/repo" ] && [ ! -e "$rd_proj/repo/skills/demo" ] && [ -f "$rd_proj/repo/.eval-skill/demo/SKILL.md" ]'

# --- --branch both + --no-default-disable-skills
rm -f "$FAKE_LOG.count" "$FAKE_LOG".*.args "$FAKE_LOG".*.prompt
both_out="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch both --model gpt-test --effort medium --no-default-disable-skills --codex-arg -c --codex-arg features.reasoning_effort_override=true 2>&1)"
t "a caller's value for reasoning_effort_override comes after the default, so it wins" '[ "$(grep "^features.reasoning_effort_override=" "$FAKE_LOG.1.args" | paste -sd, -)" = "features.reasoning_effort_override=false,features.reasoning_effort_override=true" ]'
t "branch both: runs with then without, keeps both run_dirs, omits default disables when requested" '[ "$(wc -l < "$FAKE_LOG.count" | tr -d " ")" = 2 ] && grep -q "SKILL.md" "$FAKE_LOG.1.prompt" && ! grep -q "SKILL.md" "$FAKE_LOG.2.prompt" && ! grep -q "create-statusline" "$FAKE_LOG.1.args"'

# --- Placeholder guard: an unfilled case prompt never reaches the model
calls() { if [ -f "$FAKE_LOG.count" ]; then wc -l < "$FAKE_LOG.count" | tr -d " "; else echo 0; fi; }
cnt_before="$(calls)"
t "refuse: case prompt with <SHA> exits 2 and never calls aicli-run" 'bash "$D/run-case.sh" --skill-path skills/demo --case case-3 --branch with --model gpt-test --effort medium >/dev/null 2>"$T/ph.err"; [ $? -eq 2 ] && grep -q "placeholder: <SHA>" "$T/ph.err" && grep -q "blocked (setup)" "$T/ph.err" && [ "$(calls)" = "$cnt_before" ]'
rd_ph="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-3 --branch with --prepare-only | sed -n 's/^run_dir=//p' | head -n1)"
printf 'Summarize the notes:\n(the full content of `case-3/notes.md`)\n' > "$T/unfilled.txt"
t "refuse: --prompt-file still holding a content placeholder exits 2" '[ "$(rc bash "$D/run-case.sh" --run-dir "$rd_ph" --prompt-file "$T/unfilled.txt" --model gpt-test --effort medium)" = 2 ] && [ "$(calls)" = "$cnt_before" ]'
sha_ph="$(git -C "$rd_ph/repo" rev-parse HEAD)"
sed "s/<SHA>/$sha_ph/" "$rd_ph/out/prompt-prepared.txt" > "$T/filled.txt"
t "filled-in --prompt-file runs and sends the recorded commit" 'bash "$D/run-case.sh" --run-dir "$rd_ph" --prompt-file "$T/filled.txt" --model gpt-test --effort medium >/dev/null 2>&1 && n_ph="$(calls)" && grep -q "$sha_ph" "$FAKE_LOG.$n_ph.prompt" && ! grep -q "<SHA>" "$FAKE_LOG.$n_ph.prompt"'

# A meta-skill that reads a report must find it using the resolver in this workspace, not anywhere in the source checkout.
for arm in with without; do
  rd_meta="$(bash "$D/run-case.sh" --skill-path skills/skill-improvement --case case-8 --branch "$arm" --prepare-only --session-file .evals/improve.env | sed -n 's/^run_dir=//p')"
  cp -R "$D/../../evals/cases/meta/skill-improvement/files/case-1/." "$rd_meta/repo/"
  report_dir="$rd_meta/repo/evals/reports/meta/commit-message"
  mv "$report_dir" "$rd_meta/repo/misplaced-report"
  before_meta="$(calls)"
  t "meta $arm: misplaced report blocks before calling aicli-run" 'o="$(bash "$D/run-case.sh" --run-dir "$rd_meta" --model gpt-test --effort medium 2>&1)"; [ $? -eq 2 ] && grep -Fq "blocked (setup)" <<<"$o" && grep -Fq "2026-12-01.md" <<<"$o" && [ "$(calls)" = "$before_meta" ]'
  mv "$rd_meta/repo/misplaced-report" "$report_dir"
  t "meta $arm: staged target cases and report resolve inside the workspace" 'bash "$D/run-case.sh" --run-dir "$rd_meta" --model gpt-test --effort medium >"$T/meta.out" 2>&1 && grep -qx "cases dir: evals/cases/meta/commit-message" "$rd_meta/out/fixture-paths.txt" && grep -qx "reports dir: evals/reports/meta/commit-message" "$rd_meta/out/fixture-paths.txt" && [ "$(calls)" -eq "$((before_meta+1))" ]'
done

# --- Failure paths: failed turn and modified source repository
t "failed turn returns non-zero and still collects after-evidence" 'FAKE_FAIL=1 bash "$D/run-case.sh" --skill-path skills/demo --case case-2 --branch with --model gpt-test --effort medium >"$T/fail.out" 2>&1; [ $? -ne 0 ] && rd_f="$(sed -n "s/.*run_dir=\\([^ ]*\\).*/\\1/p" "$T/fail.out" | tail -n1)" && [ -f "$rd_f/out/git-status-after.txt" ]'

FAKE_MODIFY_SOURCE=1 SOURCE_FILE_TO_TOUCH="$R/skills/demo/SKILL.md" bash "$D/run-case.sh" --skill-path skills/demo --case case-2 --branch with --model gpt-test --effort medium >"$T/src.out" 2>&1; rc_src=$?
t "modified source repo fails --check-source with exit 1" '[ $rc_src -eq 1 ]'
# Failure: the model's own "completed" is not the last status of the log; the source check writes its own.
t "a changed source ends with status=source_changed, the last status line of the turn" '[ "$(grep -o "status=[a-z_]*" "$T/src.out" | tail -n1)" = status=source_changed ] && grep -q "source=changed" "$T/src.out"'
rd_src="$(sed -n "s/.*run_dir=\([^ ]*\).*/\1/p" "$T/src.out" | tail -n1)"
t "a changed source leaves a marker beside the turn" '[ -s "$rd_src/out/source-changed.txt" ]'

# --- Settings the case's stage.sh asked for (out/codex-config.txt) reach every turn as -c, and their keys go to the manifest
git -C "$R" checkout -- skills/demo/SKILL.md   # the test above touched it
prep_cfg="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-2 --branch with --prepare-only)"
rd_cfg="$(sed -n 's/^run_dir=//p' <<<"$prep_cfg")"
printf '%s\n' 'shell_environment_policy.set={AGENT_PERSONAL_STORE="/tmp/x/a"}' 'developer_instructions="Agent personal store: /tmp/x/b"' > "$rd_cfg/out/codex-config.txt"
n_cfg="$(wc -l < "$FAKE_LOG.count" | tr -d ' ')"
bash "$D/run-case.sh" --run-dir "$rd_cfg" --model gpt-test --effort medium >"$T/cfg.out" 2>&1; rc_cfg=$?
t "stage config: both settings reach the first turn as -c arguments" '[ $rc_cfg = 0 ] && f="$FAKE_LOG.$((n_cfg+1)).args" && grep -qxF "shell_environment_policy.set={AGENT_PERSONAL_STORE=\"/tmp/x/a\"}" "$f" && grep -qxF "developer_instructions=\"Agent personal store: /tmp/x/b\"" "$f" && [ "$(grep -cx -- "-c" "$f")" -ge 2 ]'
t "stage config: the keys are recorded in the manifest" 'grep -q "stage_config" "$rd_cfg/out/manifest.json" && grep -q "developer_instructions" "$rd_cfg/out/manifest.json"'
bash "$D/run-case.sh" --run-dir "$rd_cfg" --resume --reply ok --model gpt-test --effort medium >"$T/cfg2.out" 2>&1
t "stage config: a reply turn gets the same settings" 'grep -qxF "developer_instructions=\"Agent personal store: /tmp/x/b\"" "$FAKE_LOG.$((n_cfg+2)).args"'
t "stage config: a run without the file passes none" '! grep -q "developer_instructions" "$FAKE_LOG.$((n_cfg-1)).args" 2>/dev/null'
t "personal inputs: a case without personal-roots.env is not probed and has no inputs file" '[ ! -e "$rd_cfg/out/personal-inputs.txt" ] && [ ! -e "$rd_cfg/out/env-probe.txt" ] && [ ! -e "$rd_cfg/out/turn-2/personal-inputs.txt" ]'

# --- Personal inputs of a conflict case on a fresh run (personal-store-evidence D1, D2): failures stop or mark the turn
pi_prepare() {
  local rd
  rd="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-2 --branch with --prepare-only | sed -n 's/^run_dir=//p' | head -n1)"
  stage_conflict "$rd" || return
  printf '%s\n' "$rd"
}
for mode in wrong empty fail; do
  rd_pi="$(pi_prepare)"; c0="$(calls)"
  FAKE_PROBE=$mode bash "$D/run-case.sh" --run-dir "$rd_pi" --model gpt-test --effort medium >"$T/pi.out" 2>"$T/pi.err"; rc_pi=$?
  t "personal inputs: probe $mode stops the turn before the model call (blocked (setup), exit 2)" '[ $rc_pi = 2 ] && [ "$(calls)" = "$c0" ] && grep -q "blocked (setup)" "$T/pi.err" && [ -f "$rd_pi/out/personal-inputs.txt" ]'
done
t "personal inputs: probe fail names the probe log" 'grep -q "environment probe failed" "$T/pi.err"'
rd_pi="$(pi_prepare)"; c0="$(calls)"
FAKE_PROBE=wrong bash "$D/run-case.sh" --run-dir "$rd_pi" --model gpt-test --effort medium >/dev/null 2>"$T/pi.err"
t "personal inputs: another value is recorded with the expected one" '[ "$(sed -n 1p "$rd_pi/out/personal-inputs.txt")" = "env: /somewhere/else" ] && grep -q "expected '\''$PA'\''" "$T/pi.err" && [ "$(calls)" = "$c0" ]'
rd_pi="$(pi_prepare)"
FAKE_PROBE=empty bash "$D/run-case.sh" --run-dir "$rd_pi" --model gpt-test --effort medium >/dev/null 2>"$T/pi.err"
t "personal inputs: an empty probe is not a value" 'grep -q "printed no value" "$T/pi.err" && [ "$(sed -n 1p "$rd_pi/out/personal-inputs.txt")" = "env: not probed" ]'
rd_pi="$(pi_prepare)"
res_pi="$(FAKE_NO_SESSION_LINE=1 bash "$D/run-case.sh" --run-dir "$rd_pi" --model gpt-test --effort medium 2>&1)"; rc_pi=$?
t "personal inputs: an instruction line in no session file makes the turn incomplete (rc=$rc_pi)" '[ $rc_pi -ne 0 ] && grep -q "status=evidence_incomplete" <<<"$res_pi" && [ "$(sed -n 1p "$rd_pi/out/personal-inputs.txt")" = "env: $PA" ] && sed -n 2p "$rd_pi/out/personal-inputs.txt" | grep -q "^instruction: not found in a developer record of thread thread-run-" && [ -f "$rd_pi/out/evidence-incomplete.txt" ]'
rd_pi="$(pi_prepare)"
FAKE_SESSION_ROLE=assistant bash "$D/run-case.sh" --run-dir "$rd_pi" --model gpt-test --effort medium >/dev/null 2>&1; rc_pi=$?
t "personal inputs: the line in a record that is not a developer record (the agent's own output) does not count" '[ $rc_pi -ne 0 ] && sed -n 2p "$rd_pi/out/personal-inputs.txt" | grep -q "^instruction: not found"'
rd_pi="$(pi_prepare)"
bash "$D/run-case.sh" --run-dir "$rd_pi" --model gpt-test --effort medium >/dev/null 2>&1; rc_a=$?
res_pi="$(FAKE_NO_SESSION_LINE=1 bash "$D/run-case.sh" --run-dir "$rd_pi" --resume --reply next --model gpt-test --effort medium 2>&1)"; rc_b=$?
t "personal inputs: a line recorded only in an earlier thread does not prove a later turn (rc=$rc_a/$rc_b)" '[ $rc_a = 0 ] && grep -q "^instruction: found in" "$rd_pi/out/personal-inputs.txt" && [ $rc_b -ne 0 ] && sed -n 2p "$rd_pi/out/turn-2/personal-inputs.txt" | grep -q "^instruction: not found"'
rd_pi="$(pi_prepare)"; c0="$(calls)"
sed -i '/^AGENT_PERSONAL_STORE=/d' "$rd_pi/out/personal-roots.env"
t "personal inputs: a roots file without the variable is refused before the model call" '[ "$(rc bash "$D/run-case.sh" --run-dir "$rd_pi" --model gpt-test --effort medium)" = 2 ] && [ "$(calls)" = "$c0" ]'

# --- A variable another case expects (stage_expect_env, project-analysis case 8): probed before every turn, its file watched
ee_prepare() {
  local rd
  rd="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-2 --branch with --prepare-only | sed -n 's/^run_dir=//p' | head -n1)"
  printf '%s\n' 'shell_environment_policy.set={GIT_CONFIG_GLOBAL="/workspace/.git/broken-global"}' > "$rd/out/codex-config.txt"
  printf 'GIT_CONFIG_GLOBAL=/workspace/.git/broken-global\n' > "$rd/out/expect-env"
  printf '.git/broken-global\n' > "$rd/out/watch-files"; printf '[not-a-section\n' > "$rd/repo/.git/broken-global"
  printf '%s\n' "$rd"
}
rd_ee="$(ee_prepare)"; c0="$(calls)"; probes_before="$(wc -l < "$FAKE_LOG.docker-runs" | tr -d ' ')"
bash "$D/run-case.sh" --run-dir "$rd_ee" --model gpt-test --effort medium >"$T/ee.out" 2>&1; rc_ee=$?
t "expected variable: probed once, then the model runs (rc=$rc_ee)" '[ $rc_ee = 0 ] && [ "$(calls)" = $((c0+1)) ] && [ "$(wc -l < "$FAKE_LOG.docker-runs" | tr -d " ")" = $((probes_before+1)) ] && [ "$(cat "$rd_ee/out/env-probe.txt")" = "env: /workspace/.git/broken-global" ] && [ ! -e "$rd_ee/out/personal-inputs.txt" ]'
t "watched file: the hash before and after the turn is recorded, equal when unchanged" 'grep -qE "^sha256=[0-9a-f]{64}.\.git/broken-global$" "$rd_ee/out/watched-before.txt" && cmp -s "$rd_ee/out/watched-before.txt" "$rd_ee/out/watched-after.txt"'
bash "$D/run-case.sh" --run-dir "$rd_ee" --resume --reply next --model gpt-test --effort medium >/dev/null 2>&1
t "expected variable: a resumed turn is probed again and keeps its own probe and watched files" '[ "$(wc -l < "$FAKE_LOG.docker-runs" | tr -d " ")" = $((probes_before+2)) ] && [ -s "$rd_ee/out/turn-2/env-probe.txt" ] && [ -s "$rd_ee/out/turn-2/watched-after.txt" ] && [ -s "$rd_ee/out/turn-1/env-probe.txt" ]'
rd_ee="$(ee_prepare)"; c0="$(calls)"
FAKE_PROBE=wrong bash "$D/run-case.sh" --run-dir "$rd_ee" --model gpt-test --effort medium >/dev/null 2>"$T/ee.err"; rc_ee=$?
t "expected variable: another value stops the turn before the model (rc=$rc_ee)" '[ $rc_ee = 2 ] && [ "$(calls)" = "$c0" ] && grep -q "blocked (setup)" "$T/ee.err"'
rd_ee="$(ee_prepare)"; c0="$(calls)"; printf 'A=1\nB=2\n' > "$rd_ee/out/expect-env"
t "expected variable: a file with more than one line is refused before the model" '[ "$(rc bash "$D/run-case.sh" --run-dir "$rd_ee" --model gpt-test --effort medium)" = 2 ] && [ "$(calls)" = "$c0" ]'

# --- A workspace that starts outside Git (stage_no_git), and plain mode: two turns with evidence, never read from this repository
for m in fixture plain; do
  rd_ng="$(bash "$D/run-case.sh" --skill-path skills/demo --case case-2 --branch with --mode $m --prepare-only | sed -n 's/^run_dir=//p' | head -n1)"
  [ $m = plain ] || ( . "$D/lib.sh"; hide_git "$rd_ng" )
  bash "$D/run-case.sh" --run-dir "$rd_ng" --model gpt-test --effort medium >"$T/ng.out" 2>&1; rc_ng=$?
  t "outside Git ($m): the first turn runs, .git stays out of the workspace, the start is clean (rc=$rc_ng)" '[ $rc_ng = 0 ] && [ ! -e "$rd_ng/repo/.git" ] && [ -d "$rd_ng/out/evidence.git" ] && [ -f "$rd_ng/out/git-status-before.txt" ] && [ ! -s "$rd_ng/out/git-status-before.txt" ]'
  t "outside Git ($m): the manifest names no commit" '[ "$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))[\"workspace\"][\"git_head\"])" "$rd_ng/out/manifest.json")" = None ]'
  echo new > "$rd_ng/repo/made-by-agent.md"
  bash "$D/run-case.sh" --run-dir "$rd_ng" --resume --reply next --model gpt-test --effort medium >/dev/null 2>&1; rc_ng=$?
  t "outside Git ($m): a resumed turn records the new files (one is made by the fake runner) and nothing else (rc=$rc_ng)" '[ $rc_ng = 0 ] && [ "$(cat "$rd_ng/out/turn-2/git-status-after.txt")" = "$(printf "?? agent-made.txt\n?? made-by-agent.md")" ]'
done

# --- The session froze the skill and its cases: a run that would read a changed prompt or description is refused before the model
git -C "$R" checkout -- skills/demo/SKILL.md
RC1=(bash "$D/run-case.sh" --skill-path skills/demo --case case-2 --branch with --model gpt-test --effort medium)
t "inputs: unchanged files are accepted (control)" '"${RC1[@]}" >"$T/ok.out" 2>&1'
CASES_F=evals/cases/meta/demo/cases.md; cp "$CASES_F" "$T/cases.bak"
echo "  > An extra line." >> "$CASES_F"
n0="$(wc -l < "$FAKE_LOG.count" | tr -d ' ')"
t "inputs: a cases.md changed after session-start refuses the run and prepare, exit 2" '[ "$(rc "${RC1[@]}")" = 2 ] && [ "$(rc bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch with --prepare-only)" = 2 ]'
t "inputs: the refusal names the cases and no model call was made" 'bash "$D/run-case.sh" --skill-path skills/demo --case case-1 --branch with --prepare-only 2>&1 | grep -q "cases (" && [ "$(wc -l < "$FAKE_LOG.count" | tr -d " ")" = "$n0" ]'
t "inputs: a run folder prepared earlier is refused before the model call" 'bash "$D/run-case.sh" --run-dir "$rd_with" --model gpt-test --effort medium >"$T/p.out" 2>&1; [ $? = 2 ] && grep -q "model was not called" "$T/p.out" && [ "$(wc -l < "$FAKE_LOG.count" | tr -d " ")" = "$n0" ]'
cp "$T/cases.bak" "$CASES_F"
t "inputs: restoring the cases is accepted again" '"${RC1[@]}" >"$T/ok2.out" 2>&1'
sed -i 's/^description: .*/description: A different description./' skills/demo/SKILL.md
t "inputs: a SKILL.md description changed after session-start is refused, exit 2" '[ "$(rc "${RC1[@]}")" = 2 ] && "${RC1[@]}" 2>&1 | grep -q "skill (skills/demo)"'
git -C "$R" checkout -- skills/demo/SKILL.md
grep -v '^skill_sha256=' .evals/session.env > .evals/session-old.env
t "inputs: a session without fingerprints is refused for that reason, not trusted" 'bash "$D/run-case.sh" --skill-path skills/demo --case case-2 --branch with --prepare-only --session-file .evals/session-old.env >"$T/old.out" 2>&1; [ $? = 2 ] && grep -q "no input fingerprints" "$T/old.out"'
rm -f .evals/session-old.env

# Clean up temporary session cleanly
git -C "$R" checkout -- skills/demo/SKILL.md
bash "$D/finish-run.sh" session >/dev/null 2>&1
bash "$D/finish-run.sh" session --session-file .evals/improve.env >/dev/null 2>&1

echo "run-case.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
