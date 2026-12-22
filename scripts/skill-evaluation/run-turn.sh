#!/usr/bin/env bash
# Run one Codex turn for a skill evaluation in a throwaway, hardened container, through aicli-run.
# Spec: docs/openspecs/eval-docker-runner (D1, D3, D6, D7, D10, D11, D13, D14).
# The workspace comes from skills/skill-evaluator/scripts/isolate.sh. This script reads no credential:
# aicli-run reads the host Codex login and keeps it out of every output.
# Needs bash, coreutils, git, python3, docker (image ID and optional tool sandbox probe) and aicli-run (make tools in aicli).
# Exit: 0 the turn succeeded; 1 it ran and did not succeed; 2 refused before the model call; 64 usage.

set -u -o pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
  cat <<'EOF2'
run-turn.sh --workspace DIR --prompt-file FILE --out DIR --image IMAGE --model MODEL --effort LEVEL [options]
  --resume THREAD_ID     continue a previous turn (the thread_id from its events.jsonl); needs --session-dir
  --session-dir DIR      absolute host directory that keeps Codex state between the turns of one session. Pass the
                         same DIR to every turn of the session, from the first; one DIR per session, never shared.
                         It holds the conversation and is not scrubbed: do not publish it (the login is removed by aicli-run)
  --codex-version V      pin the Codex version (default: the installed "current", see aicli-tools setup)
  --tools-root DIR       aicli tools root (default: $AICLI_TOOLS_ROOT, else ~/.aicli/tools)
  --aicli-run PATH       aicli-run binary (default: aicli-run on PATH)
  --timeout D            absolute limit, e.g. 30m          --idle-timeout D   silence limit
  --write-back           let aicli-run write a refreshed login back to the host (only if the host file is unchanged)
  --codex-arg ARG        extra Codex argument, repeatable (for example -c 'skills.config=[...]')
  --meta KEY=VALUE       free label stored in the manifest, repeatable (skill, case, branch, iteration)
  --expect-env NAME=VALUE  before the model call, check without a model that the agent's shell sees NAME=VALUE under the
                         shell_environment_policy settings of --codex-arg; writes env-probe.txt ("env: <seen>"); a probe
                         error or another value refuses the turn (blocked (setup), exit 2)
Writes into --out: prompt.txt, trace.log, run.json (aicli-run), events.jsonl, git-status-before.txt, manifest.json.
EOF2
}
die_usage() { printf 'run-turn.sh: %s\n' "$1" >&2; usage >&2; exit 64; }
refuse() { printf 'run-turn.sh: %s\n' "$1" >&2; exit 2; }

workspace= prompt_file= out= image= model= effort= resume= session_dir= codex_version= tools_root= aicli_run=aicli-run
timeout= idle_timeout= write_back=0 expect_env=
codex_extra=() meta=()
while [ $# -gt 0 ]; do
  case $1 in
    -h|--help) usage; exit 0 ;;
    --workspace|--prompt-file|--out|--image|--model|--effort|--resume|--session-dir|--codex-version|--tools-root|--aicli-run|--timeout|--idle-timeout|--codex-arg|--meta|--expect-env)
      [ $# -ge 2 ] || die_usage "$1 needs a value"
      case $1 in
        --expect-env) expect_env=$2 ;;
        --workspace) workspace=$2 ;; --prompt-file) prompt_file=$2 ;; --out) out=$2 ;; --image) image=$2 ;;
        --model) model=$2 ;; --effort) effort=$2 ;; --resume) resume=$2 ;; --session-dir) session_dir=$2 ;; --codex-version) codex_version=$2 ;;
        --tools-root) tools_root=$2 ;; --aicli-run) aicli_run=$2 ;; --timeout) timeout=$2 ;; --idle-timeout) idle_timeout=$2 ;;
        --codex-arg) codex_extra+=("$2") ;; --meta) meta+=("$2") ;;
      esac
      shift 2 ;;
    --write-back) write_back=1; shift ;;
    *) die_usage "unknown argument: $1" ;;
  esac
done

for v in workspace prompt_file out image model effort; do
  [ -n "${!v}" ] || die_usage "--${v//_/-} is required (model and effort are never chosen implicitly)"
done
[[ $workspace = /* ]] || die_usage "--workspace must be an absolute path"
[ -d "$workspace" ] || die_usage "workspace is not a directory: $workspace"
[ -f "$prompt_file" ] || die_usage "prompt file not found: $prompt_file"
[[ $model =~ ^[A-Za-z0-9._:/-]+$ && $model != -* ]] || die_usage "--model has characters outside A-Za-z0-9._:/-"
[[ $effort =~ ^[a-z]+$ ]] || die_usage "--effort must be lower-case letters (for example medium)"
if [ -n "$session_dir" ]; then [[ $session_dir = /* ]] || die_usage "--session-dir must be an absolute path"; fi
if [ -n "$resume" ] && [ -z "$session_dir" ]; then die_usage "--resume needs --session-dir: a new container has no state of the earlier turn (use the directory of the first turn)"; fi
if [ -n "$resume" ]; then [[ $resume =~ ^[A-Za-z0-9._-]+$ && $resume != -* ]] || die_usage "--resume has unsafe characters"; fi
# A key=value Codex setting needs "-c" before it (--codex-arg -c --codex-arg 'key=value'); alone, Codex rejects it as a stray argument.
prev_extra= offline_tools=0
env_policy=()
for a in ${codex_extra[@]+"${codex_extra[@]}"}; do
  if [[ $a =~ ^[A-Za-z_][A-Za-z0-9_.]*= ]] && [ "$prev_extra" != -c ] && [ "$prev_extra" != --config ]; then
    die_usage "--codex-arg '$a' needs -c before it: --codex-arg -c --codex-arg '$a'"
  fi
  if [ "$a" = 'default_permissions="offline"' ]; then offline_tools=1; fi
  if [[ $a = shell_environment_policy* ]]; then env_policy+=("$a"); fi
  prev_extra=$a
done
expect_name= expect_value=
if [ -n "$expect_env" ]; then
  [[ $expect_env =~ ^[A-Z_][A-Z0-9_]*= ]] || die_usage "--expect-env wants NAME=VALUE with an upper-case NAME: $expect_env"
  expect_name=${expect_env%%=*}; expect_value=${expect_env#*=}
  [ -n "$expect_value" ] || die_usage "--expect-env needs a value: $expect_env"
  [ "${#env_policy[@]}" -gt 0 ] || die_usage "--expect-env needs a shell_environment_policy setting in --codex-arg"
fi
for m in ${meta[@]+"${meta[@]}"}; do [[ $m =~ ^[a-z_]+=.*$ ]] || die_usage "--meta wants key=value with a lower-case key: $m"; done

# D1: pin the Codex version once per batch. Default to the installed "current".
[ -n "$tools_root" ] || tools_root=${AICLI_TOOLS_ROOT:-$HOME/.aicli/tools}
if [ -z "$codex_version" ]; then
  [ -r "$tools_root/codex/current" ] || refuse "no Codex installed under $tools_root: run aicli-tools setup first"
  codex_version=$(tr -d '[:space:]' < "$tools_root/codex/current")
fi
[[ $codex_version =~ ^[0-9][0-9A-Za-z.+_-]*$ ]] || refuse "unusable Codex version: $codex_version"
[ -d "$tools_root/codex/$codex_version" ] || refuse "Codex $codex_version is not installed under $tools_root"
command -v "$aicli_run" >/dev/null 2>&1 || refuse "aicli-run not found: $aicli_run (run make tools in aicli)"
image_id=$(docker image inspect --format '{{.Id}}' "$image" 2>/dev/null) || refuse "image not found: $image (build it with build-image.sh)"

(umask 077; mkdir -p "$out") || refuse "cannot create $out"
cp "$prompt_file" "$out/prompt.txt" && chmod 600 "$out/prompt.txt"

# State of the workspace before the turn (D10). Nothing here changes the workspace.
tree_sha=$( (cd "$workspace" && find . -type f -not -path './.git/*' -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum) | sha256sum | awk '{print $1}')
git_head=
if evidence_git_dir "$workspace" >/dev/null 2>&1; then
  [ ! -e "$workspace/.git" ] || git_head=$(evidence_git "$workspace" rev-parse HEAD 2>/dev/null || true)
  evidence_status "$workspace" > "$out/git-status-before.txt" 2>/dev/null
fi
instruction_files=
for f in AGENTS.md CLAUDE.md GEMINI.md .cursorrules .windsurfrules .clinerules .github/copilot-instructions.md; do
  [ -e "$workspace/$f" ] && instruction_files="$instruction_files $f"
done

# D3: aicli stages the login in $TMPDIR for the run. Give each run a private directory (0700) and
# remove it afterwards; sweep the ones left by a run that was killed (its pid is gone).
tmp_root=${ASF_EVAL_TMP_ROOT:-${XDG_RUNTIME_DIR:-/tmp}/asf-eval-$(id -u)}
(umask 077; mkdir -p "$tmp_root") || refuse "cannot create $tmp_root"
for d in "$tmp_root"/run.*; do
  [ -d "$d" ] || continue
  pid=$(cat "$d/pid" 2>/dev/null || true)
  if [ -z "$pid" ] || ! kill -0 "$pid" 2>/dev/null; then rm -rf -- "$d"; fi
done
run_tmp=$(mktemp -d "$tmp_root/run.XXXXXX") || refuse "cannot create a private temporary directory"
printf '%s\n' "$$" > "$run_tmp/pid"
trap 'rm -rf -- "$run_tmp"' EXIT

# The named permission profile and the legacy sandbox_mode are mutually exclusive.
boundary=(-c 'sandbox_mode="danger-full-access"')
if [ "$offline_tools" = 1 ]; then
  probe="$out/tool-network"
  boundary=()
  (umask 077; mkdir -p "$probe") || refuse "cannot create network probe"
  payload="$(cd "$tools_root/codex/$codex_version" && pwd -P)" || refuse "cannot resolve Codex payload"
  probe_offline_tools "$image_id" "$payload" > "$probe/trace.log" 2>&1 \
    && grep -qxF 'ASF_TOOL_NETWORK_DENIED' "$probe/trace.log" ||
    refuse "blocked (setup): cannot verify the offline tool sandbox; see $probe"
fi
# A case that hands the agent an environment variable (a personal-store conflict) is graded only if the shell really sees it.
if [ -n "$expect_name" ]; then
  payload="$(cd "$tools_root/codex/$codex_version" && pwd -P)" || refuse "cannot resolve Codex payload"
  probe_shell_env "$image_id" "$payload" "$expect_name" "${env_policy[@]}" > "$out/env-probe.log" 2>&1 ||
    refuse "blocked (setup): the environment probe failed; see $out/env-probe.log"
  seen="$(grep '^env: ' "$out/env-probe.log" | tail -n 1)"
  [ -n "$seen" ] || refuse "blocked (setup): the environment probe printed no value; see $out/env-probe.log"
  printf '%s\n' "$seen" > "$out/env-probe.txt"
  [ "$seen" = "env: $expect_value" ] ||
    refuse "blocked (setup): the agent's shell would see $expect_name as '${seen#env: }', expected '$expect_value'; the model was not called"
fi

# D7: the container is the default boundary (D4). A staged offline case overrides the
# default sandbox setting below; the same configuration follows exec and exec resume.
common=(--json --skip-git-repo-check --ignore-rules -m "$model"
  -c "model_reasoning_effort=\"$effort\"" -c 'approval_policy="never"' "${boundary[@]}"
  -c 'web_search="disabled"' -c 'features.skip_host_skill_discovery=true' -c 'features.apps=false' -c 'features.plugins=false')
if [ -n "$resume" ]; then
  codex_args=(exec resume "${common[@]}" ${codex_extra[@]+"${codex_extra[@]}"} "$resume" -)
else
  codex_args=(exec "${common[@]}" ${codex_extra[@]+"${codex_extra[@]}"} -)
fi
args=(--profile openai_codex --workspace "$workspace" --prompt-file "$out/prompt.txt" --out "$out" --image "$image" --tool-version "codex=$codex_version")
[ -n "$timeout" ] && args+=(--timeout "$timeout")
[ -n "$idle_timeout" ] && args+=(--idle-timeout "$idle_timeout")
[ "$write_back" = 1 ] && args+=(--write-back)
[ -n "$session_dir" ] && args+=(--session-dir "$session_dir")

TMPDIR="$run_tmp" AICLI_TOOLS_ROOT="$tools_root" "$aicli_run" "${args[@]}" -- "${codex_args[@]}" &
child=$!
interrupted=0
trap 'interrupted=1; trap "" INT TERM; kill -TERM "$child" 2>/dev/null || true' INT TERM
wait "$child"; rc=$?
# Only a trapped signal can interrupt wait. PID existence does not establish child ownership.
if [ "$interrupted" -eq 1 ] && [ "$rc" -gt 128 ]; then
  wait "$child" 2>/dev/null
  child_rc=$?
  [ "$child_rc" -eq 127 ] || rc=$child_rc
fi
trap - INT TERM

# manifest.json and events.jsonl. The status is a mechanical first reading of the run; the guide's
# classification of blocked turns (section 4 and appendix A) still applies on top of it.
export RT_CODEX_VERSION="$codex_version" RT_MODEL="$model" RT_EFFORT="$effort" RT_IMAGE="$image" RT_IMAGE_ID="$image_id" \
  RT_RESUME="$resume" RT_SESSION_DIR="$session_dir" RT_WORKSPACE="$workspace" RT_TREE_SHA="$tree_sha" RT_GIT_HEAD="$git_head" RT_INSTRUCTION_FILES="${instruction_files# }"
RT_META=$(printf '%s\n' ${meta[@]+"${meta[@]}"}); export RT_META
RT_CODEX_ARGS=$(python3 -I -c 'import json,sys; print(json.dumps(sys.argv[1:]))' "${codex_args[@]}"); export RT_CODEX_ARGS
python3 -I - "$out" "$rc" <<'PY' || exit 1
import json, os, sys, datetime
out, rc = sys.argv[1], int(sys.argv[2])
e = os.environ
def read_json(name):
    try:
        with open(os.path.join(out, name)) as f:
            return json.load(f)
    except (OSError, ValueError):
        return None
run = read_json('run.json')
events, thread_id, completed = [], None, False
try:
    with open(os.path.join(out, 'trace.log'), errors='replace') as f:
        for line in f:
            line = line.strip()
            if not line.startswith('{'):
                continue
            try:
                ev = json.loads(line)
            except ValueError:
                continue
            if isinstance(ev, dict) and 'type' in ev:
                events.append(line)
                if ev['type'] == 'thread.started' and thread_id is None:
                    thread_id = ev.get('thread_id')
                if ev['type'] == 'turn.completed':
                    completed = True
except OSError:
    pass
with open(os.path.join(out, 'events.jsonl'), 'w') as f:
    f.write(''.join(l + '\n' for l in events))
os.chmod(os.path.join(out, 'events.jsonl'), 0o600)

blocked = None
if rc == 2 or run is None:
    blocked = 'preflight' if rc == 2 else 'no run.json'
elif any(run.get(k) for k in ('auth_invalid', 'quota_exceeded', 'idle_timeout', 'loop_killed', 'awaiting_input')):
    blocked = next(k for k in ('auth_invalid', 'quota_exceeded', 'idle_timeout', 'loop_killed', 'awaiting_input') if run.get(k))
if blocked:
    status = 'blocked'
elif run and run.get('success') and completed:
    status = 'completed'
else:
    status = 'failed'
reason = blocked or (None if status == 'completed' else ('no turn.completed event' if run and run.get('success') else 'run did not succeed'))

meta = dict(m.split('=', 1) for m in e.get('RT_META', '').split('\n') if m)
manifest = {
    'schema_version': 1,
    'created_at': datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds'),
    'status': status, 'reason': reason, 'aicli_run_exit': rc,
    'cli': {'name': 'codex', 'version': e['RT_CODEX_VERSION']},
    'model': e['RT_MODEL'], 'reasoning': e['RT_EFFORT'],
    'image': {'ref': e['RT_IMAGE'], 'id': e['RT_IMAGE_ID']},
    'thread_id': thread_id, 'resumed_from': e.get('RT_RESUME') or None, 'session_dir': e.get('RT_SESSION_DIR') or None,
    'workspace': {'path': e['RT_WORKSPACE'], 'tree_sha256': e['RT_TREE_SHA'], 'git_head': e.get('RT_GIT_HEAD') or None,
                  'instruction_files_present': e.get('RT_INSTRUCTION_FILES', '').split()},
    'codex_args': json.loads(e['RT_CODEX_ARGS']),
    'aicli_run': run,
    'meta': meta,
    'limitations': ['trace.log is redacted, not byte-exact',
                    'the agent can read the Codex login file inside the container (the container is the boundary)']
                   + (['session_dir holds the conversation state and is not scrubbed: do not publish it'] if e.get('RT_SESSION_DIR') else []),
}
with open(os.path.join(out, 'manifest.json'), 'w') as f:
    json.dump(manifest, f, indent=2); f.write('\n')
os.chmod(os.path.join(out, 'manifest.json'), 0o600)
print('run-turn: status=%s%s thread_id=%s manifest=%s' % (status, ' (%s)' % reason if reason else '', thread_id, os.path.join(out, 'manifest.json')), file=sys.stderr)
PY
exit "$rc"
