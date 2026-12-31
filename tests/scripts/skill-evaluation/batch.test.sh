#!/usr/bin/env bash
# Tests of batch.sh: success and failure paths, no model call. run-case.sh and stage-case.sh are replaced by fakes
# (BATCH_RUN_CASE, BATCH_STAGE_CASE); isolate.sh paths is the real one, run in a temporary repository.
# Run: bash tests/scripts/skill-evaluation/batch.test.sh

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
BATCH="$ROOT/scripts/skill-evaluation/batch.sh"
T="$(mktemp -d)"; trap 'chmod -R u+rwX "$T" 2>/dev/null; rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
rc() { "$@" >/dev/null 2>&1; echo $?; }

# A repository with one skill and three cases: should trigger, should not trigger, should trigger.
R="$T/repo"; mkdir -p "$R/skills/demo" "$R/evals/cases/meta/demo" "$R/.evals"; cd "$R" || exit 1
git init -q
printf -- '---\nname: demo\ndescription: Demo.\nmetadata:\n  version: "0.1.0"\n---\n# Demo\n' > skills/demo/SKILL.md
cat > evals/cases/meta/demo/cases.md <<'EOF2'
# Test Cases: demo

## Case 1: First
- **Type:** should trigger
- **Prompt:**
  > Do the thing.

## Case 2: Near miss
- **Type:** should not trigger
- **Prompt:**
  > Something else.

## Case 3: Third
- **Type:** should trigger
- **Prompt:**
  > Third thing.
EOF2
git add -A && git -c user.name=t -c user.email=t@t commit -qm init
printf 'skill_path=skills/demo\n' > .evals/session.env
printf 'skill_path=skills/demo\n' > .evals/session-demo.env
printf 'skill_path=skills/other\n' > .evals/session-other.env

# Fakes: prepare-only makes a run folder; a run writes one agent message; a reply writes the next turn.
cat > "$T/run-case.sh" <<'EOF2'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_LOG"
case_id=""; branch=""; rd=""; prep=0; resume=0
while [ $# -gt 0 ]; do
  case "$1" in --case) case_id="$2"; shift ;; --branch) branch="$2"; shift ;; --run-dir) rd="$2"; shift ;;
    --prepare-only) prep=1 ;; --resume) resume=1 ;; esac
  shift
done
if [ "$prep" = 1 ]; then
  [ "${FAKE_PREPARE_FAIL:-}" = "$case_id" ] && exit 2
  rd="$(mktemp -d "$FAKE_RUNS/run.XXXXXX")"; mkdir -p "$rd/repo" "$rd/out"; git -C "$rd/repo" init -q
  echo "run_dir=$rd"; exit 0
fi
if [ "$resume" = 1 ]; then
  mkdir -p "$rd/out/turn-2"
  printf '{"type":"item.completed","item":{"type":"agent_message","text":"second turn"}}\n' > "$rd/out/turn-2/events.jsonl"
  echo "turn=2 status=completed run_dir=$rd"; exit 0
fi
[ "${FAKE_RUN_FAIL:-}" = 1 ] && { echo "turn=1 status=failed run_dir=$rd"; exit 1; }
printf '{"type":"item.completed","item":{"type":"agent_message","text":"first turn"}}\n{"type":"item.completed","item":{"type":"command_execution","command":"echo hi","aggregated_output":"hi"}}\n' > "$rd/out/events.jsonl"
echo "turn=1 status=completed run_dir=$rd"
EOF2
cat > "$T/stage-case.sh" <<'EOF2'
#!/usr/bin/env bash
echo "stage $*" >> "$FAKE_LOG"
[ "${FAKE_STAGE_FAIL:-}" = 1 ] && exit 2
exit 0
EOF2
# Not executable on purpose: batch.sh must call them with bash (stage-case.sh is not executable in the repository).
chmod -x "$T/run-case.sh" "$T/stage-case.sh"
export FAKE_LOG="$T/fake.log" FAKE_RUNS="$T/runs"; mkdir -p "$FAKE_RUNS"
export BATCH_RUN_CASE="$T/run-case.sh" BATCH_STAGE_CASE="$T/stage-case.sh"
export ASF_EVAL_TMP_ROOT="$T/private/not-made-yet"; unset BATCH_SESSION_MB BATCH_SESSION_MB_MAX
b() { bash "$BATCH" "$@"; }
INIT=(init --skill-path skills/demo --model m1 --effort medium)

# --- usage and refusal
t "usage: no arguments exits 64" '[ "$(rc b)" = 64 ]'
t "usage: an unknown subcommand exits 64" '[ "$(rc b nope)" = 64 ]'
t "usage: init without a model exits 64" '[ "$(rc b init --skill-path skills/demo)" = 64 ]'
t "refused: a model with a shell character" '[ "$(rc b init --skill-path skills/demo --model "m;x" --effort medium)" = 2 ]'
t "refused: repeats is not a number" '[ "$(rc b "${INIT[@]}" --repeats 0)" = 2 ]'
t "refused: a skill with no cases.md" '[ "$(rc b init --skill-path skills/none --model m --effort e)" = 2 ]'
t "refused: --stage names a case that is not there" '[ "$(rc b "${INIT[@]}" --stage case-9)" = 2 ]'
t "refused: case-7 without --agent-line" '[ "$(rc b "${INIT[@]}" --stage case-3,case-7)" = 2 ]'
t "refused: a folder that is not a batch" '[ "$(rc b status "$T")" = 2 ]'

# --- init: plan of 3 repeats
out="$(b "${INIT[@]}" --repeats 3 --stage case-3)"; code=$?
B="$(sed -n 's/^batch: //p' <<<"$out")"
t "init: exits 0 and prints the batch folder" '[ $code -eq 0 ] && [ -d "$R/$B" ]'
t "init: the folder is under .evals and holds batch.env, jobs.txt, plan.txt, logs, rundirs.tsv" '[[ $B = .evals/batch-demo-* ]] && [ -f "$B/batch.env" ] && [ -f "$B/jobs.txt" ] && [ -f "$B/plan.txt" ] && [ -d "$B/logs" ] && [ -f "$B/rundirs.tsv" ]'
t "init: should-trigger case = 3 with + 1 without; should-not-trigger = 3 with" '[ "$(wc -l < "$B/jobs.txt")" = 11 ] && grep -qx "case-1 without 1" "$B/jobs.txt" && ! grep -q "^case-2 without" "$B/jobs.txt" && [ "$(grep -c "^case-2 with " "$B/jobs.txt")" = 3 ]'
t "init: plan has one line per job, all pending" '[ "$(wc -l < "$B/plan.txt")" = 11 ] && [ "$(grep -c "| questions: pending$" "$B/plan.txt")" = 11 ]'
# The evaluator reads this file (tick, plan-check, verdict.sh), so its rows are the ones its own planner prints.
IS="$ROOT/skills/skill-evaluator/scripts/isolate.sh"
t "init: the plan is the one isolate.sh plan prints (3 repeats)" 'diff <(bash "$IS" plan skills/demo 3 2>/dev/null) "$B/plan.txt"'
t "init: batch.env holds the settings" 'grep -q "^MODEL=m1$" "$B/batch.env" && grep -q "^EFFORT=medium$" "$B/batch.env" && grep -q "^STAGE=case-3$" "$B/batch.env" && grep -q "^PARALLEL=3$" "$B/batch.env"'
t "refused: the same batch twice on one day" '[ "$(rc b "${INIT[@]}")" = 2 ]'
out="$(b "${INIT[@]}" --name one)"; B1="$(sed -n 's/^batch: //p' <<<"$out")"
t "init: default repeats is 1 (5 jobs)" '[ "$(wc -l < "$B1/jobs.txt")" = 5 ]'
t "init: the plan is the one isolate.sh plan prints (1 repeat)" '[ -s "$B1/plan.txt" ] && diff <(bash "$IS" plan skills/demo 2>/dev/null) "$B1/plan.txt"'
tick_all() { # <plan> <label...>: a graded run for each label
  local plan="$1" l d; shift
  for l in "$@"; do d="$T/graded/$l"; mkdir -p "$d"; echo "Done." > "$d/output.md"; bash "$IS" tick "$plan" "$l" pass "$d" "no question" || return 1; done
}
t "plan: every row can be ticked, with repeats and without" 'cp "$B/plan.txt" "$T/p3" && cp "$B1/plan.txt" "$T/p1" && tick_all "$T/p1" case-1-with case-1-without case-2-with case-3-with case-3-without >/dev/null && bash "$IS" plan-check "$T/p1" | grep -qx "plan: complete" && tick_all "$T/p3" case-{1,2,3}-with-r{1,2,3} case-{1,3}-without >/dev/null && bash "$IS" plan-check "$T/p3" | grep -qx "plan: complete"'

# --- run
: > "$FAKE_LOG"
t "refused: run without a session" 'mv .evals/session.env .evals/session.env.off; r=$(rc b run "$B1"); mv .evals/session.env.off .evals/session.env; [ "$r" = 2 ]'
out="$(b run "$B1")"; code=$?
t "run: exits 0 and says the wave is done" '[ $code -eq 0 ] && grep -q "^wave done" <<<"$out"'
t "run: every job has a run folder and a log with the status" '[ "$(wc -l < "$B1/rundirs.tsv")" = 5 ] && [ "$(grep -l "status=completed" "$B1"/logs/*.log | wc -l)" = 5 ]'
t "run: a job prepares first, then runs the prepared folder" 'grep -q -- "--case case-1 --branch with --prepare-only" "$FAKE_LOG" && grep -q -- "--run-dir .*--model m1 --effort medium --timeout 90m --idle-timeout 20m" "$FAKE_LOG"'
t "run: a case that is not staged never calls stage-case" '! grep -q "^stage" "$FAKE_LOG"'
# The disk of the session folders filled up in the middle of a batch (2026-12-24): the jobs went on and answered from failed commands.
: > "$FAKE_LOG"
out="$(BATCH_SESSION_MB=99999999 b run "$B1" 2>&1)"; code=$?
t "refused: a batch the disk has no room for, before any job" '[ $code = 2 ] && [ ! -s "$FAKE_LOG" ] && grep -q "a batch of 5 jobs needs about 499999995 MB" <<<"$out"'
t "refused: the message names the folder to clean" 'grep -qF "$ASF_EVAL_TMP_ROOT/sessions keeps one folder per run" <<<"$out"'
# df of this test: the free MB of each call from $T/free, one per line, the last one for every call after that.
# Jobs call it at the same time: mkdir gives each call its own number, a counter file lost some.
mkdir -p "$T/dfbin"; cat > "$T/dfbin/df" <<'EOF2'
#!/bin/sh
n=1; while ! mkdir "$FREE.calls/$n" 2>/dev/null; do n=$((n + 1)); [ "$n" -le 99 ] || exit 1; done
mb="$(sed -n "${n}p" "$FREE")"; printf 'head\nfs 1 1 %s 1%% /\n' "${mb:-$(tail -n 1 "$FREE")}"
EOF2
chmod +x "$T/dfbin/df"; export FREE="$T/free"
calls() { ls "$FREE.calls" | wc -l; }
with_free() { printf '%s\n' $1 > "$FREE"; rm -rf "$FREE.calls"; mkdir "$FREE.calls"; shift; PATH="$T/dfbin:$PATH" b "$@" 2>&1; }
printf 'case-1 with 1\ncase-1 without 1\n' > "$B1/two.txt"; printf '\n  \n' > "$B1/blank.txt"; : > "$B1/empty.txt"
out="$(with_free 99 run "$B1" two.txt)"; code=$?
t "refused: room for the average of two jobs, but not for two large ones; no job starts" '[ $code = 2 ] && [ ! -s "$FAKE_LOG" ] && [ "$(calls)" = 1 ] && grep -q "a batch of 2 jobs needs about 100 MB" <<<"$out"'
out="$(with_free 100 run "$B1" two.txt)"; code=$?
t "run: two jobs need room for two, not for PARALLEL" '[ $code = 0 ] && [ "$(calls)" = 3 ]'
for f in empty blank; do : > "$FAKE_LOG"; before="$(ls "$B1/logs")"; out="$(b run "$B1" $f.txt 2>&1)"; code=$?
  t "refused: a jobs file with no jobs ($f); no job without a name is made up" '[ $code = 2 ] && [ ! -s "$FAKE_LOG" ] && [ "$(ls "$B1/logs")" = "$before" ] && grep -q "^no jobs in .*/$f.txt" <<<"$out"'; done
out="$(with_free "9999 0" run "$B1")"; code=$?
t "run: a job that finds the disk full is not started, and the batch fails" '[ $code = 1 ] && [ ! -s "$FAKE_LOG" ] && [ "$(grep -l "^SETUP FAILED" "$B1"/logs/*.log | wc -l)" = 5 ]'
t "status: such a job is listed as not completed" 'b status "$B1" | grep -q "^5 status=none"'
mkdir -p "$T/fakebin"; printf '#!/bin/sh\necho nonsense\n' > "$T/fakebin/df"; chmod +x "$T/fakebin/df"
out="$(PATH="$T/fakebin:$PATH" b run "$B1" 2>&1)"; code=$?
t "run: an unreadable free space is a note, not a refusal" '[ $code = 0 ] && grep -q "^note: could not read the free space" <<<"$out"'
: > "$FAKE_LOG"
b run "$B" >/dev/null 2>&1
t "run: a staged case is staged with its run folder, the others are not" '[ "$(grep -c "^stage" "$FAKE_LOG")" = 4 ] && grep "^stage" "$FAKE_LOG" | grep -q -- "--case case-3" && ! grep "^stage" "$FAKE_LOG" | grep -q -- "--case case-1"'

# --- failures
out="$(b "${INIT[@]}" --name prepfail --repeats 1)"; B2="$(sed -n 's/^batch: //p' <<<"$out")"
FAKE_PREPARE_FAIL=case-1 b run "$B2" >/dev/null 2>&1; code=$?
t "run: a job whose prepare fails is logged and the batch exits 1" '[ $code -eq 1 ] && grep -q "PREPARE FAILED" "$B2/logs/case-1-with-r1.log" && grep -q "status=completed" "$B2/logs/case-2-with-r1.log"'
out="$(b "${INIT[@]}" --name stagefail --stage case-1)"; B3="$(sed -n 's/^batch: //p' <<<"$out")"
FAKE_STAGE_FAIL=1 b run "$B3" >/dev/null 2>&1
t "run: a job whose staging fails is logged and its run is not started" 'grep -q "STAGE FAILED" "$B3/logs/case-1-with-r1.log" && ! grep -q "status=" "$B3/logs/case-1-with-r1.log"'
out="$(b "${INIT[@]}" --name runfail)"; B4="$(sed -n 's/^batch: //p' <<<"$out")"
FAKE_RUN_FAIL=1 b run "$B4" >/dev/null 2>&1; code=$?
t "run: a failed turn makes the batch exit 1" '[ $code -eq 1 ]'

# --- status
out="$(b status "$B1")"
t "status: counts completed turns" 'grep -q "^5 status=completed" <<<"$out" && ! grep -q "not completed" <<<"$out"'
out="$(b status "$B3")"
t "status: lists jobs that did not complete" 'grep -q "not completed" <<<"$out" && grep -q "case-1-with-r1" <<<"$out"'

# --- reply
echo "Not yet." > "$T/reply.txt"
: > "$FAKE_LOG"
t "reply: sends the file to the run of the job" 'b reply "$B1" case-1-with-r1 "$T/reply.txt" >/dev/null 2>&1 && grep -q -- "--resume --reply-file $T/reply.txt" "$FAKE_LOG"'
t "reply: a reply file given as a name in the batch folder is found" 'echo x > "$B1/r.txt"; b reply "$B1" case-1-with-r1 r.txt >/dev/null 2>&1 && grep -q -- "--reply-file $R/$B1/r.txt\|--reply-file .*/r.txt" "$FAKE_LOG"'
t "refused: reply for a job with no run folder" '[ "$(rc b reply "$B1" case-9-with-r1 "$T/reply.txt")" = 2 ]'
t "refused: a reply when the disk is full; the runner is not called" ': > "$FAKE_LOG"; out="$(with_free 49 reply "$B1" case-1-with-r1 "$T/reply.txt")"; [ $? = 2 ] && [ ! -s "$FAKE_LOG" ] && grep -q "a reply needs about 50 MB" <<<"$out"'
t "refused: reply with a missing file" '[ "$(rc b reply "$B1" case-1-with-r1 "$T/none.txt")" = 2 ]'

# --- digest
out="$(b digest "$B1")"; code=$?
t "digest: exits 0 and writes one file per job" '[ $code -eq 0 ] && [ "$(ls "$B1/digest" | wc -l)" = 5 ]'
t "digest: holds the agent messages of both turns and the commands" 'f="$B1/digest/case-1-with-r1.txt"; grep -q "AGENT> first turn" "$f" && grep -q "AGENT> second turn" "$f" && grep -q "CMD> echo hi" "$f" && grep -q "^WORKTREES" "$f"'

# --- a skill's own stage.sh hook runs for every case, with its run folder; exit 3 means nothing to stage; others stop the job
cat > evals/cases/meta/demo/stage.sh <<'EOF2'
#!/usr/bin/env bash
echo "hook $*" >> "$FAKE_LOG"
[ "${FAKE_HOOK_RC:-0}" != 0 ] && exit "$FAKE_HOOK_RC"
exit 0
EOF2
: > "$FAKE_LOG"
out="$(b "${INIT[@]}" --name hook)"; B4="$(sed -n 's/^batch: //p' <<<"$out")"
t "init: the cases folder is recorded for the hook" 'grep -q "^CASES_DIR=.*evals/cases/meta/demo$" "$B4/batch.env"'
b run "$B4" >/dev/null 2>&1
t "hook: runs once for every job, without --stage, with the run folder, case, branch and folders" '[ "$(grep -c "^hook" "$FAKE_LOG")" = 5 ] && grep "^hook" "$FAKE_LOG" | grep -q -- "--run-dir .* --case case-1 --branch with --cases-dir .*evals/cases/meta/demo --repo-root $R"'
t "hook: runs before the model turn of the same job" 'awk "/^hook.*--case case-1 --branch with/{h=NR} /^--run-dir .*--model/{r=NR} END{exit !(h && r && h<r)}" "$FAKE_LOG"'
: > "$FAKE_LOG"; FAKE_HOOK_RC=3 b run "$B4" >/dev/null 2>&1
t "hook: exit 3 (nothing to stage) is not a failure and the run goes on" '! grep -q "STAGE FAILED" "$B4"/logs/*.log && grep -q -- "^--run-dir .*--model" "$FAKE_LOG"'
: > "$FAKE_LOG"; FAKE_HOOK_RC=2 b run "$B4" >/dev/null 2>&1; code=$?
t "hook: any other exit stops the job before the model call and fails the batch" '[ $code -eq 1 ] && grep -q "STAGE FAILED (stage.sh exit 2)" "$B4/logs/case-1-with-r1.log" && ! grep -q -- "^--run-dir .*--model" "$FAKE_LOG"'

# A named batch must never borrow the default session, even when it has cases with the same IDs.
out="$(b "${INIT[@]}" --name both --both-arms --session-file .evals/session-demo.env)"; code=$?
BN="$(sed -n 's/^batch: //p' <<<"$out")"
t "both arms: a near miss gets one job and one plan row per arm" '[ $code -eq 0 ] && [ "$(wc -l < "$BN/jobs.txt")" = 6 ] && [ "$(wc -l < "$BN/plan.txt")" = 6 ] && grep -qx "case-2 without 1" "$BN/jobs.txt" && grep -qx "case-2, without | questions: pending" "$BN/plan.txt"'
if [ "$code" -eq 0 ]; then
  mv .evals/session.env .evals/session.env.off
  : > "$FAKE_LOG"
  t "named session: run and reply work without the default session" 'b run "$BN" >/dev/null && b reply "$BN" case-2-without-r1 "$T/reply.txt" >/dev/null'
  t "named session: prepare and resume use the selected file, and the near-miss control is staged" 'grep -q -- "--case case-2 --branch without .*--session-file $R/.evals/session-demo.env" "$FAKE_LOG" && grep -q "^hook .*--case case-2 --branch without " "$FAKE_LOG" && grep -q -- "--resume .*--session-file $R/.evals/session-demo.env" "$FAKE_LOG"'
  mv .evals/session.env.off .evals/session.env
  mv .evals/session-demo.env .evals/session-demo.env.off
  t "named session: a missing file never falls back to the default" '[ "$(rc b run "$BN")" = 2 ] && [ "$(rc b reply "$BN" case-2-without-r1 "$T/reply.txt")" = 2 ]'
  mv .evals/session-demo.env.off .evals/session-demo.env
fi
out="$(b "${INIT[@]}" --name wrong-session --session-file "$R/.evals/session-other.env")"; code=$?
BW="$(sed -n 's/^batch: //p' <<<"$out")"
t "named session: another skill's session is refused before creating a run" '[ $code -eq 0 ] && [ "$(rc b run "$BW")" = 2 ] && [ ! -s "$BW/rundirs.tsv" ]'
rm -f evals/cases/meta/demo/stage.sh

# --- environments: a case's hook names the environment it needs; init maps each to an image and records its ID
cat > "$T/docker" <<'EOF2'
#!/usr/bin/env bash
# Fake: "image inspect --format '{{.Id}}' IMAGE" prints the ID that $FAKE_IMAGES lists for IMAGE ("IMAGE ID" lines).
[ "$1 $2" = "image inspect" ] || exit 1
id="$(awk -v i="${@: -1}" '$1==i{print $2}' "$FAKE_IMAGES")"; [ -n "$id" ] || exit 1; echo "$id"
EOF2
chmod +x "$T/docker"; export BATCH_DOCKER="$T/docker" FAKE_IMAGES="$T/images.txt"
printf 'img-browser sha256:aaa\nimg-plain sha256:bbb\n' > "$FAKE_IMAGES"
cat > evals/cases/meta/demo/stage.sh <<'EOF2'
#!/usr/bin/env bash
rd=""; c=""; while [ $# -gt 0 ]; do case "$1" in --run-dir) rd="$2" ;; --case) c="$2" ;; esac; shift 2; done
stage_environment() { echo "$1" > "$rd/out/environment"; }
case "$c" in case-3) stage_environment no-browser ;; *) stage_environment browser ;; esac
exit 0
EOF2
t "environment: init refuses when a label the hook names has no image" 'o="$(b "${INIT[@]}" --name env0 --image browser=img-browser 2>&1)"; [ $? = 2 ] && grep -q "needs the environment .no-browser." <<<"$o"'
t "environment: init refuses a label no hook uses" '[ "$(rc b "${INIT[@]}" --name env0 --image browser=img-browser --image no-browser=img-plain --image gpu=img-plain)" = 2 ]'
t "environment: init refuses an image that does not exist" '[ "$(rc b "${INIT[@]}" --name env0 --image browser=img-none --image no-browser=img-plain)" = 2 ]'
t "environment: init refuses a value that is not LABEL=IMAGE" '[ "$(rc b "${INIT[@]}" --name env0 --image browser)" = 2 ]'
out="$(b "${INIT[@]}" --name env --image browser=img-browser --image no-browser=img-plain)"; code=$?
BE="$(sed -n 's/^batch: //p' <<<"$out")"
t "environment: init records each label, image and ID, and prints them" '[ $code = 0 ] && [ "$(wc -l < "$BE/images.tsv")" = 2 ] && grep -q "^browser	img-browser	sha256:aaa$" "$BE/images.tsv" && grep -q "environment no-browser: img-plain (sha256:bbb)" <<<"$out"'
: > "$FAKE_LOG"; b run "$BE" >/dev/null 2>&1
t "environment: each run gets the image of its environment" 'grep -q -- "^--run-dir .*--model .*--image img-plain" <<<"$(grep -- "--run-dir $(awk -F"\t" "\$1==\"case-3-with-r1\"{print \$2}" "$BE/rundirs.tsv") " "$FAKE_LOG")" && grep -- "--run-dir $(awk -F"\t" "\$1==\"case-1-with-r1\"{print \$2}" "$BE/rundirs.tsv") " "$FAKE_LOG" | grep -q -- "--image img-browser"'
: > "$FAKE_LOG"
t "environment: a reply runs in the image of the first turn" 'b reply "$BE" case-1-with-r1 "$T/reply.txt" >/dev/null 2>&1 && grep -q -- "--resume .*--image img-browser" "$FAKE_LOG"'
printf 'img-browser sha256:ccc\nimg-plain sha256:bbb\n' > "$FAKE_IMAGES"
: > "$FAKE_LOG"; b run "$BE" >/dev/null 2>&1; code=$?
t "environment: an image changed since init stops the job before the model call" '[ $code = 1 ] && grep -q "changed since batch init" "$BE/logs/case-1-with-r1.log" && grep -q "STAGE FAILED (environment)" "$BE/logs/case-1-with-r1.log" && ! grep -q -- "--image img-browser" "$FAKE_LOG"'
t "environment: LABEL=none blocks only the cases of that label" 'o="$(b "${INIT[@]}" --name envnone --image browser=img-browser --image no-browser=none)" && bn="$(sed -n "s/^batch: //p" <<<"$o")" && : > "$FAKE_LOG" && { b run "$bn" >/dev/null 2>&1; true; } && grep -q "blocked (setup)" "$bn/logs/case-3-with-r1.log" && ! grep -q -- "--image none" "$FAKE_LOG" && grep -q -- "--image img-browser" "$FAKE_LOG"'
cat > evals/cases/meta/demo/check-image.sh <<'EOF2'
echo "$1 $2" >> "$CHECKED"; [ "$2" != img-plain ]
EOF2
export CHECKED="$T/checked"
t "environment: init refuses an image that the case folder's check-image.sh rejects, and leaves no batch" 'o="$(b "${INIT[@]}" --name envck --image browser=img-browser --image no-browser=img-plain 2>&1)"; [ $? = 2 ] && grep -q "blocked (setup): img-plain" <<<"$o" && [ "$(tr "\n" , < "$CHECKED")" = "browser img-browser,no-browser img-plain," ] && ! ls -d .evals/batch-demo-envck* 2>/dev/null'
t "environment: an environment without an image is not checked" ': > "$CHECKED"; b "${INIT[@]}" --name envck2 --image browser=img-browser --image no-browser=none >/dev/null && [ "$(cat "$CHECKED")" = "browser img-browser" ]'
rm -f evals/cases/meta/demo/check-image.sh
t "environment: and refuses a reply" '[ "$(rc b reply "$BE" case-1-with-r1 "$T/reply.txt")" = 2 ]'
rm -f evals/cases/meta/demo/stage.sh

# --- the cases that stage-case.sh gives an Agent line (7, 9, 10): the batch must pass it, or the job stops before the model
mkdir -p skills/agent evals/cases/meta/agent
printf -- '---\nname: agent\ndescription: Agent.\nmetadata:\n  version: "0.1.0"\n---\n# Agent\n' > skills/agent/SKILL.md
{ echo "# Test Cases: agent"; for i in 1 2 3 4 5 6 7 8 9 10 11 12; do printf '\n## Case %s: C\n\n- **Type:** should trigger\n- **Prompt:**\n  > Do it.\n' "$i"; done; } > evals/cases/meta/agent/cases.md
git add -A && git -c user.name=t -c user.email=t@t commit -qm agent
printf 'skill_path=skills/agent\n' > .evals/session-agent.env
AINIT=(init --skill-path skills/agent --model m1 --effort medium --name agent --session-file .evals/session-agent.env)
for c in case-6 case-7 case-9 case-10; do t "refused: $c without --agent-line" '[ "$(rc b "${AINIT[@]}" --stage $c)" = 2 ]'; done
out="$(b "${AINIT[@]}" --stage case-6,case-7,case-9,case-10,case-12 --agent-line "agent, sandbox")"; code=$?
BA="$(sed -n 's/^batch: //p' <<<"$out")"
t "agent line: init accepts cases 6, 7, 9 and 10 with --agent-line" '[ $code = 0 ] && [ -d "$BA" ]'
: > "$FAKE_LOG"; b run "$BA" >/dev/null 2>&1
for c in case-6 case-7 case-9 case-10; do t "agent line: a staged $c gets --agent-line from the batch" 'grep "^stage" "$FAKE_LOG" | grep -- "--case $c" | grep -q -- "--agent-line agent, sandbox"'; done
t "agent line: a staged case that takes none (case-12) gets none" 'grep "^stage" "$FAKE_LOG" | grep -q -- "--case case-12" && ! grep "^stage" "$FAKE_LOG" | grep -- "--case case-12" | grep -q -- "--agent-line"'
t "agent line: no job of the batch failed to stage" '! grep -l "STAGE FAILED" "$BA"/logs/*.log >/dev/null 2>&1'

echo "batch.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
