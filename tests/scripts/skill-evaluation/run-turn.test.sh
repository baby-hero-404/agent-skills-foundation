#!/usr/bin/env bash
# Tests of run-turn.sh with a fake aicli-run and a fake docker: success and failure paths.
# Run: bash scripts/skill-evaluation/run-turn.test.sh. Works only in a temporary folder; needs bash, git, python3.

S="$(cd "$(dirname "$0")/../../.." && pwd)/scripts/skill-evaluation/run-turn.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
jget() { python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); print(eval(sys.argv[2]))' "$1" "$2"; }

mkdir -p "$T/bin" "$T/tools/codex/0.175.0" "$T/ws" "$T/home"
echo 0.175.0 > "$T/tools/codex/current"
printf 'hello\n' > "$T/ws/file.txt"; (cd "$T/ws" && git init -q && git add . && git -c user.name=t -c user.email=t@t commit -qm init)
printf 'do it\n' > "$T/prompt.md"
MARKER="login-marker-value-never-read-9876"
mkdir -p "$T/home/.codex"; printf '{"refresh_token":"%s"}\n' "$MARKER" > "$T/home/.codex/auth.json"

# Stand in for Docker's inspect and the isolated, credential-free CLI probe.
cat > "$T/bin/docker" <<'EOF2'
#!/usr/bin/env bash
[ "$1 $2" = "image inspect" ] && [ "${@: -1}" = "asf-eval:test" ] && { echo sha256:fakeimageid; exit 0; }
if [ "$1" = run ]; then
  # The environment probe: FAKE_ENV is what the shell would see; FAIL makes the probe itself fail.
  if [ -n "${FAKE_ENV+x}" ]; then
    printf '%s\n' "$@" > "$FAKE_LOG.probe-args"
    [ "$FAKE_ENV" = FAIL ] && exit 1
    echo "env: $FAKE_ENV"; exit 0
  fi
  case "$FAKE_MODE" in
    offline) echo "ASF_TOOL_NETWORK_DENIED"; exit 0 ;;
    open) echo "socket creation permitted"; exit 0 ;;
    unsupported) exit 1 ;;
  esac
fi
exit 1
EOF2
# Fake aicli-run: records its arguments and environment, then behaves as FAKE_MODE says.
cat > "$T/bin/aicli-run" <<'EOF2'
#!/usr/bin/env bash
echo "called" >> "$FAKE_LOG.count"
printf '%s\n' "$@" > "$FAKE_LOG.args"
printf 'TMPDIR=%s\nTOOLS=%s\nPERM=%s\n' "$TMPDIR" "$AICLI_TOOLS_ROOT" "$(stat -c %a "$TMPDIR")" > "$FAKE_LOG.env"
[ "$FAKE_MODE" = pre ] && { echo "aicli-run: login file is missing" >&2; exit 2; }
out=; sdir=; prev=; for a in "$@"; do [ "$prev" = --out ] && out=$a; [ "$prev" = --session-dir ] && sdir=$a; prev=$a; done
if [[ "$FAKE_MODE" = offline || "$FAKE_MODE" = open || "$FAKE_MODE" = unsupported ]]; then
  echo "$FAKE_MODE" >> "$FAKE_LOG.dispatched"
  FAKE_MODE=ok
fi
# A session directory keeps the state of the first turn; a resume without it fails as Codex does.
if [ -n "$sdir" ]; then
  case " $* " in
    *" resume "*) [ -f "$sdir/state" ] || { echo "Error: no rollout found for thread id" > "$out/trace.log"; printf '{"profile":"openai_codex","exit_code":1,"success":false}\n' > "$out/run.json"; exit 1; } ;;
    *) mkdir -p "$sdir"; echo turn1 > "$sdir/state" ;;
  esac
fi
success=true; code=0
case $FAKE_MODE in
  ok) printf 'noise line\n{"type":"thread.started","thread_id":"11111111-2222-3333-4444-555555555555"}\n{"type":"turn.completed"}\nnot json {\n' > "$out/trace.log" ;;
  nocomplete) printf '{"type":"thread.started","thread_id":"t-2"}\n' > "$out/trace.log" ;;
  auth) printf '{"type":"thread.started","thread_id":"t-3"}\n' > "$out/trace.log"; success=false; code=1 ;;
  fail) printf '{"type":"thread.started","thread_id":"t-4"}\n' > "$out/trace.log"; success=false; code=1 ;;
esac
auth=false; [ "$FAKE_MODE" = auth ] && auth=true
printf '{"profile":"openai_codex","exit_code":%d,"success":%s,"auth_invalid":%s,"quota_exceeded":false,"idle_timeout":false,"loop_killed":false,"awaiting_input":false}\n' "$code" "$success" "$auth" > "$out/run.json"
exit "$code"
EOF2
chmod +x "$T/bin/docker" "$T/bin/aicli-run"

export PATH="$T/bin:$PATH" HOME="$T/home" XDG_RUNTIME_DIR= ASF_EVAL_TMP_ROOT="$T/tmproot" FAKE_LOG="$T/fake"
base=(--workspace "$T/ws" --prompt-file "$T/prompt.md" --image asf-eval:test --model gpt-test --effort medium --tools-root "$T/tools")
run() { FAKE_MODE=$1 bash "$S" "${base[@]}" --out "$T/out-$1" "${@:2}" 2>"$T/err-$1"; }

# usage errors: exit 64 and no container call
rm -f "$T/fake.count"
t "no arguments is a usage error" 'bash "$S" 2>/dev/null; [ $? -eq 64 ]'
t "model is required" 'bash "$S" --workspace "$T/ws" --prompt-file "$T/prompt.md" --out "$T/o" --image asf-eval:test --effort medium 2>"$T/e"; [ $? -eq 64 ] && grep -q "model" "$T/e"'
t "effort is required" 'bash "$S" --workspace "$T/ws" --prompt-file "$T/prompt.md" --out "$T/o" --image asf-eval:test --model m 2>"$T/e"; [ $? -eq 64 ] && grep -q "effort" "$T/e"'
t "relative workspace is refused" 'bash "$S" --workspace ws --prompt-file "$T/prompt.md" --out "$T/o" --image x --model m --effort e 2>/dev/null; [ $? -eq 64 ]'
t "unsafe model is refused" 'bash "$S" "${base[@]}" --out "$T/o" --model "-x;rm" 2>/dev/null; [ $? -eq 64 ]'
t "unsafe resume id is refused" 'bash "$S" "${base[@]}" --out "$T/o" --session-dir "$T/sess" --resume "-bad" 2>/dev/null; [ $? -eq 64 ]'
t "bad meta is refused" 'bash "$S" "${base[@]}" --out "$T/o" --meta BAD=1 2>/dev/null; [ $? -eq 64 ]'
rm -f "$T/fake.count"
t "--resume without --session-dir is a usage error" 'bash "$S" "${base[@]}" --out "$T/o" --resume 11111111-2222-3333-4444-555555555555 2>"$T/e"; [ $? -eq 64 ] && grep -q "session-dir" "$T/e"'
t "a relative --session-dir is a usage error" 'bash "$S" "${base[@]}" --out "$T/o" --session-dir rel/dir 2>"$T/e"; [ $? -eq 64 ] && grep -q "absolute" "$T/e"'
t "a key=value Codex setting without -c is refused" 'bash "$S" "${base[@]}" --out "$T/o" --codex-arg "skills.config=[]" 2>"$T/e"; [ $? -eq 64 ] && grep -q "needs -c" "$T/e"'
t "a key=value Codex setting after -c is accepted" 'rm -f "$T/fake.count"; FAKE_MODE=ok bash "$S" "${base[@]}" --out "$T/o-c" --codex-arg -c --codex-arg "skills.config=[]" 2>/dev/null; [ -e "$T/fake.count" ]'
rm -f "$T/fake.count"
t "no aicli-run call on usage errors" '[ ! -e "$T/fake.count" ]'

# refusals before any container (exit 2)
t "missing Codex install is refused" 'FAKE_MODE=ok bash "$S" "${base[@]}" --tools-root "$T/empty" --out "$T/o" 2>"$T/e"; [ $? -eq 2 ] && grep -q "aicli-tools setup" "$T/e"'
t "unknown image is refused" 'FAKE_MODE=ok bash "$S" "${base[@]}" --image nope --out "$T/o" 2>"$T/e"; [ $? -eq 2 ] && grep -q "image not found" "$T/e"'
t "pinned version that is not installed is refused" 'FAKE_MODE=ok bash "$S" "${base[@]}" --codex-version 9.9.9 --out "$T/o" 2>/dev/null; [ $? -eq 2 ]'
t "still no aicli-run call" '[ ! -e "$T/fake.count" ]'

# a case that needs the web overrides the default setting with a later one
FAKE_MODE=ok bash "$S" "${base[@]}" --out "$T/out-web" --codex-arg -c --codex-arg 'web_search="live"' 2>/dev/null; rcweb=$?
t "an extra web_search setting comes after the default one, so a case that needs the web can override it" '[ $rcweb -eq 0 ] && l1=$(grep -nx "web_search=\"disabled\"" "$T/fake.args" | cut -d: -f1) && l2=$(grep -nx "web_search=\"live\"" "$T/fake.args" | cut -d: -f1) && [ -n "$l1" ] && [ -n "$l2" ] && [ "$l2" -gt "$l1" ] && [ "$(sed -n "$((l2-1))p" "$T/fake.args")" = "-c" ]'

offline_args=(--codex-arg -c --codex-arg 'default_permissions="offline"' --codex-arg -c --codex-arg 'permissions.offline.filesystem={":root"="write"}' --codex-arg -c --codex-arg 'permissions.offline.network.enabled=false' --codex-arg -c --codex-arg 'web_search="disabled"')
for mode in open unsupported; do
  run "$mode" "${offline_args[@]}"; rc=$?
  t "offline tools: $mode cannot reach model dispatch" '[ "$rc" = 2 ] && [ ! -e "$FAKE_LOG.dispatched" ] && grep -q "blocked (setup)" "$T/err-$mode"'
done
run offline "${offline_args[@]}" --session-dir "$T/isolated"; rc=$?
t "offline tools: one effective profile, no conflicting full-access flag, probe preserved" '[ "$rc" = 0 ] && grep -qx "offline" "$FAKE_LOG.dispatched" && grep -qx "ASF_TOOL_NETWORK_DENIED" "$T/out-offline/tool-network/trace.log" && grep -qxF "permissions.offline.network.enabled=false" "$FAKE_LOG.args" && ! grep -q "^sandbox_mode=" "$FAKE_LOG.args"'
run open "${offline_args[@]}" --session-dir "$T/isolated" --resume t-1; rc=$?
t "offline tools: resume cannot silently open the network" '[ "$rc" = 2 ] && [ "$(wc -l < "$FAKE_LOG.dispatched")" = 1 ]'

# --expect-env: the shell's view of one variable is checked without a model before the turn
env_args=(--codex-arg -c --codex-arg 'shell_environment_policy.set={AGENT_PERSONAL_STORE="/p/a"}' --codex-arg -c --codex-arg 'developer_instructions="x"')
t "expect-env: a lower-case name is a usage error" 'bash "$S" "${base[@]}" --out "$T/o" "${env_args[@]}" --expect-env "bad=1" 2>"$T/e"; [ $? -eq 64 ] && grep -q "upper-case" "$T/e"'
t "expect-env: an empty value is a usage error" 'bash "$S" "${base[@]}" --out "$T/o" "${env_args[@]}" --expect-env "AGENT_PERSONAL_STORE=" 2>/dev/null; [ $? -eq 64 ]'
t "expect-env: without a shell_environment_policy setting it is a usage error" 'bash "$S" "${base[@]}" --out "$T/o" --expect-env "AGENT_PERSONAL_STORE=/p/a" 2>"$T/e"; [ $? -eq 64 ] && grep -q "shell_environment_policy" "$T/e"'
rm -f "$T/fake.count"
FAKE_ENV=/p/a run ok "${env_args[@]}" --expect-env "AGENT_PERSONAL_STORE=/p/a"; rc=$?
t "expect-env: a matching value is recorded and the turn runs" '[ $rc = 0 ] && [ "$(cat "$T/out-ok/env-probe.txt")" = "env: /p/a" ] && [ -e "$T/fake.count" ]'
t "expect-env: the probe gets only the environment setting, the full-access mode and no network" 'grep -qxF "shell_environment_policy.set={AGENT_PERSONAL_STORE=\"/p/a\"}" "$FAKE_LOG.probe-args" && grep -qxF "sandbox_mode=\"danger-full-access\"" "$FAKE_LOG.probe-args" && ! grep -q developer_instructions "$FAKE_LOG.probe-args" && grep -qx -- "--network" "$FAKE_LOG.probe-args" && grep -qx none "$FAKE_LOG.probe-args"'
rm -f "$T/fake.count"
FAKE_ENV="<unset>" run ok "${env_args[@]}" --expect-env "AGENT_PERSONAL_STORE=/p/a"; rc=$?
t "expect-env: another value refuses before the model call" '[ $rc = 2 ] && [ ! -e "$T/fake.count" ] && grep -q "blocked (setup)" "$T/err-ok" && grep -q "expected '\''/p/a'\''" "$T/err-ok" && [ "$(cat "$T/out-ok/env-probe.txt")" = "env: <unset>" ]'
FAKE_ENV=FAIL run ok "${env_args[@]}" --expect-env "AGENT_PERSONAL_STORE=/p/a"; rc=$?
t "expect-env: a failed probe refuses before the model call" '[ $rc = 2 ] && [ ! -e "$T/fake.count" ] && grep -q "environment probe failed" "$T/err-ok"'

# success path
run ok --meta skill=brainstorm --meta case=case-1 --codex-arg -c --codex-arg 'skills.config=[]'; rc=$?
t "success exits 0" '[ $rc -eq 0 ]'
t "aicli-run gets the profile, the pinned version and replaced arguments" 'grep -qx -- "--profile" "$T/fake.args" && grep -qx "codex=0.175.0" "$T/fake.args" && grep -qx -- "--" "$T/fake.args" && grep -qx "exec" "$T/fake.args" && grep -qx -- "--json" "$T/fake.args" && grep -qx "approval_policy=\"never\"" "$T/fake.args" && grep -qx "sandbox_mode=\"danger-full-access\"" "$T/fake.args" && grep -qx "model_reasoning_effort=\"medium\"" "$T/fake.args" && grep -qx -- "-m" "$T/fake.args" && grep -qx "gpt-test" "$T/fake.args"'
t "extra Codex arguments are passed before the final dash" 'grep -qx "skills.config=\[\]" "$T/fake.args" && [ "$(tail -n1 "$T/fake.args")" = "-" ]'
t "no --session-dir flag and a null session_dir without the option" '! grep -qx -- "--session-dir" "$T/fake.args" && [ "$(jget "$T/out-ok/manifest.json" "d[\"session_dir\"]")" = None ]'
t "no resume subcommand on a fresh turn" '! grep -qx "resume" "$T/fake.args"'
t "TMPDIR is private, per run, and removed afterwards" 'tmp=$(sed -n "s/^TMPDIR=//p" "$T/fake.env"); [ "$(sed -n "s/^PERM=//p" "$T/fake.env")" = 700 ] && [[ $tmp = $T/tmproot/run.* ]] && [ ! -e "$tmp" ]'
t "tools root is passed to aicli-run" '[ "$(sed -n "s/^TOOLS=//p" "$T/fake.env")" = "$T/tools" ]'
m="$T/out-ok/manifest.json"
t "manifest records CLI version, model, reasoning, image id" '[ "$(jget "$m" "d[\"cli\"][\"version\"]")" = 0.175.0 ] && [ "$(jget "$m" "d[\"model\"]")" = gpt-test ] && [ "$(jget "$m" "d[\"reasoning\"]")" = medium ] && [ "$(jget "$m" "d[\"image\"][\"id\"]")" = sha256:fakeimageid ]'
t "manifest has thread id, completed status and meta" '[ "$(jget "$m" "d[\"thread_id\"]")" = 11111111-2222-3333-4444-555555555555 ] && [ "$(jget "$m" "d[\"status\"]")" = completed ] && [ "$(jget "$m" "d[\"meta\"][\"skill\"]")" = brainstorm ] && [ "$(jget "$m" "d[\"meta\"][\"case\"]")" = case-1 ]'
t "manifest has the workspace state and the git head" '[ -n "$(jget "$m" "d[\"workspace\"][\"tree_sha256\"]")" ] && [ "$(jget "$m" "d[\"workspace\"][\"git_head\"]")" = "$(git -C "$T/ws" rev-parse HEAD)" ] && [ -e "$T/out-ok/git-status-before.txt" ]'
t "events.jsonl keeps only JSON event lines" '[ "$(wc -l < "$T/out-ok/events.jsonl")" = 2 ] && ! grep -q "noise" "$T/out-ok/events.jsonl"'
t "prompt is copied to the output directory" 'cmp -s "$T/prompt.md" "$T/out-ok/prompt.txt"'
t "output directory is private" '[ "$(stat -c %a "$T/out-ok")" = 700 ] && [ "$(stat -c %a "$m")" = 600 ]'
t "the login value is nowhere in the outputs" '! grep -rq "$MARKER" "$T/out-ok" "$T/err-ok"'
t "the workspace is not modified" '[ -z "$(git -C "$T/ws" status --porcelain)" ]'

# A live PID isn't proof that it is still a waitable child. Reproduce that disagreement without PID reuse.
(
  kill() { if [ "$1" = -0 ]; then return 0; fi; builtin kill "$@"; }
  wait() { if [ "${waited:-0}" = 1 ]; then return 127; fi; waited=1; builtin wait "$@"; }
  export -f kill wait
  run ok >/dev/null
)
rc=$?
t "a completed turn preserves exit 0 even if its PID still appears live" '[ $rc -eq 0 ] && [ "$(jget "$T/out-ok/manifest.json" "d[\"aicli_run_exit\"]")" = 0 ]'

# resume
SESS="$T/sess"
run ok --session-dir "$SESS" >/dev/null
t "a fresh turn with --session-dir passes the directory to aicli-run" 'grep -qx -- "--session-dir" "$T/fake.args" && grep -qx -- "$SESS" "$T/fake.args"'
t "the manifest records session_dir and warns that it is not scrubbed" 'mf="$T/out-ok/manifest.json"; [ "$(jget "$mf" "d[\"session_dir\"]")" = "$SESS" ] && jget "$mf" "d[\"limitations\"]" | grep -q "not scrubbed"'
run ok --resume 11111111-2222-3333-4444-555555555555 --session-dir "$SESS" >/dev/null; mr="$T/out-ok/manifest.json"
t "resume builds the exec resume subcommand with the id before the dash" 'grep -qx "resume" "$T/fake.args" && tail -n2 "$T/fake.args" | head -n1 | grep -qx "11111111-2222-3333-4444-555555555555" && [ "$(tail -n1 "$T/fake.args")" = "-" ]'
t "a resume with the first turn's directory succeeds" '[ "$(jget "$mr" "d[\"status\"]")" = completed ]'
run fail --resume 11111111-2222-3333-4444-555555555555 --session-dir "$T/other-sess" >/dev/null
t "a resume with another directory fails visibly, as Codex would" '[ "$(jget "$T/out-fail/manifest.json" "d[\"status\"]")" = failed ] && grep -q "no rollout" "$T/out-fail/trace.log"'
t "manifest records the thread resumed from" '[ "$(jget "$mr" "d[\"resumed_from\"]")" = 11111111-2222-3333-4444-555555555555 ]'

# classification
run auth; rc=$?
t "login failure passes the exit status through" '[ $rc -eq 1 ]'
t "login failure is blocked, with the reason" '[ "$(jget "$T/out-auth/manifest.json" "d[\"status\"]")" = blocked ] && [ "$(jget "$T/out-auth/manifest.json" "d[\"reason\"]")" = auth_invalid ]'
run pre; rc=$?
t "pre-flight failure exits 2 and is blocked" '[ $rc -eq 2 ] && [ "$(jget "$T/out-pre/manifest.json" "d[\"status\"]")" = blocked ] && [ "$(jget "$T/out-pre/manifest.json" "d[\"reason\"]")" = preflight ]'
run nocomplete; rc=$?
t "success without turn.completed is failed, not completed" '[ $rc -eq 0 ] && [ "$(jget "$T/out-nocomplete/manifest.json" "d[\"status\"]")" = failed ]'
run fail; rc=$?
t "a failed run is failed" '[ $rc -eq 1 ] && [ "$(jget "$T/out-fail/manifest.json" "d[\"status\"]")" = failed ]'
t "TMPDIR removed after a failed run" 'tmp=$(sed -n "s/^TMPDIR=//p" "$T/fake.env"); [ ! -e "$tmp" ]'

# write-back and timeouts are passed through only when asked
run ok --write-back --timeout 5m --idle-timeout 1m >/dev/null
t "write-back and timeouts are passed" 'grep -qx -- "--write-back" "$T/fake.args" && grep -qx "5m" "$T/fake.args" && grep -qx "1m" "$T/fake.args"'
run ok >/dev/null
t "write-back is off by default" '! grep -qx -- "--write-back" "$T/fake.args"'

# leftovers of killed runs: a dead pid is swept, a live one is kept
mkdir -p "$T/tmproot/run.dead" "$T/tmproot/run.live" "$T/tmproot/run.nopid"
echo 999999999 > "$T/tmproot/run.dead/pid"
sleep 30 & live=$!; echo "$live" > "$T/tmproot/run.live/pid"
run ok >/dev/null
t "a run with a dead pid is swept" '[ ! -e "$T/tmproot/run.dead" ] && [ ! -e "$T/tmproot/run.nopid" ]'
t "a run with a live pid is kept" '[ -d "$T/tmproot/run.live" ]'
kill "$live" 2>/dev/null; wait "$live" 2>/dev/null

echo "run-turn.test.sh: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
