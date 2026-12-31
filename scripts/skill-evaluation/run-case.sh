#!/usr/bin/env bash
# Orchestrate one or both arms of a skill evaluation case through prepare-turn.sh, run-turn.sh, and collect-evidence.sh.
# Spec: docs/guides/skill-evaluation.md §A.2, docs/openspecs/m1-1-evals (D3), AGENTS.md rule 9.
# Reads default image/aicli-run from aicli.pin and disables Codex's built-in .system skills by default.
# Keeps each run folder under the evaluation temp folder until grading finishes; clean up with finish-run.sh.
# Exit: 0 ok, 1 turn or source check failed, 2 refused before running, 64 usage.

set -u -o pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/lib.sh"

DEFAULT_DISABLE_SKILLS='skills.config=[{path="/home/agent/.codex/skills/.system/create-statusline/SKILL.md",enabled=false},{path="/home/agent/.codex/skills/.system/imagegen/SKILL.md",enabled=false},{path="/home/agent/.codex/skills/.system/match-settings-to-the-task/SKILL.md",enabled=false},{path="/home/agent/.codex/skills/.system/openai-docs/SKILL.md",enabled=false},{path="/home/agent/.codex/skills/.system/review-agent/SKILL.md",enabled=false},{path="/home/agent/.codex/skills/.system/skill-creator/SKILL.md",enabled=false},{path="/home/agent/.codex/skills/.system/skill-installer/SKILL.md",enabled=false}]'

# Codex 0.179.0 with this feature on spent no reasoning tokens in most turns at effort medium, whatever --effort said.
# Sent on every turn, before the caller's --codex-arg values, so a later -c can still turn it back on.
REASONING_CONFIG='features.reasoning_effort_override=false'

usage() {
  cat <<'EOF2'
run-case.sh --skill-path PATH --case case-N --branch with|without|both [--model M --effort L | --prepare-only] [options]
run-case.sh --run-dir DIR --model M --effort L [options]
run-case.sh --run-dir DIR --resume (--reply TEXT | --reply-file FILE) --model M --effort L [options]
  --skill-path PATH            skill folder relative to repository root (reads cases.md and SKILL.md)
  --case case-N                case id from cases.md (e.g. case-1)
  --branch with|without|both   which arm(s) to prepare/run (both not allowed with --prepare-only or --prompt-file)
  --mode fixture|project|plain initial state mode passed to prepare-turn.sh (default: fixture)
  --prepare-only               build run_dir and prompt-prepared.txt only; print paths and exit without calling run-turn.sh
  --run-dir DIR                run an already-prepared run_dir (e.g. after custom fixture commits), or target for --resume
  --resume                     continue an existing session inside --run-dir (writes into out/turn-N/)
  --thread-id ID               explicit thread_id for --resume (default: read from latest manifest.json)
  --reply TEXT                 reply text for --resume
  --reply-file FILE            reply file for --resume
  --prompt-file FILE           override the prompt generated from cases.md (or prompt for --run-dir)
  --model MODEL                model name passed to run-turn.sh (required unless --prepare-only)
  --effort LEVEL               lower-case reasoning effort passed to run-turn.sh (required unless --prepare-only);
                               every turn also gets -c features.reasoning_effort_override=false
  --image IMAGE                Docker image (default: asf-eval:aicli-<tag>-uid<uid> from aicli.pin)
  --aicli-run PATH             aicli-run binary (default: cached binary from aicli.pin, else aicli-run on PATH)
  --tools-root DIR             aicli tools root passed to run-turn.sh
  --codex-version V            Codex version passed to run-turn.sh
  --timeout D                  turn timeout passed to run-turn.sh
  --idle-timeout D             idle timeout passed to run-turn.sh
  --write-back                 pass --write-back to run-turn.sh
  --web-search                 append -c web_search="live" after run-turn.sh defaults
  --no-default-disable-skills  do not append the default skills.config disabling Codex .system skills
  --codex-arg ARG              extra Codex argument passed to run-turn.sh (repeatable)
  --meta KEY=VALUE             extra metadata label passed to run-turn.sh (repeatable)
  --session-file FILE          session state file from session-start.sh (default: see lib.sh)
EOF2
}
die_usage() { printf 'run-case.sh: %s\n' "$1" >&2; usage >&2; exit 64; }
refuse() { printf 'run-case.sh: %s\n' "$1" >&2; exit 2; }
PROMPT_PLACEHOLDER_RE='<[A-Z][A-Z0-9_]*>|\(the (full )?content of [^)]*\)'

skill_path="" case_id="" branch="" mode="fixture" prepare_only=0 run_dir="" resume_mode=0 thread_id=""
reply_text="" has_reply=0 reply_file="" prompt_file="" model="" effort="" image="" aicli_run=""
tools_root="" codex_version="" timeout="" idle_timeout="" write_back=0 web_search=0
disable_defaults=1 session_file="$EVAL_SESSION_FILE"
codex_extra=() meta_extra=()

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --prepare-only) prepare_only=1; shift ;;
    --resume) resume_mode=1; shift ;;
    --write-back) write_back=1; shift ;;
    --web-search) web_search=1; shift ;;
    --no-default-disable-skills) disable_defaults=0; shift ;;
    --reply) [ $# -ge 2 ] || die_usage "--reply needs a value"; reply_text="$2"; has_reply=1; shift 2 ;;
    --skill-path|--case|--branch|--mode|--run-dir|--thread-id|--reply-file|--prompt-file|--model|--effort|--image|--aicli-run|--tools-root|--codex-version|--timeout|--idle-timeout|--codex-arg|--meta|--session-file)
      [ $# -ge 2 ] || die_usage "$1 needs a value"
      case "$1" in
        --skill-path) skill_path="${2%/}" ;;
        --case) case_id="$2" ;;
        --branch) branch="$2" ;;
        --mode) mode="$2" ;;
        --run-dir) run_dir="${2%/}" ;;
        --thread-id) thread_id="$2" ;;
        --reply-file) reply_file="$2" ;;
        --prompt-file) prompt_file="$2" ;;
        --model) model="$2" ;;
        --effort) effort="$2" ;;
        --image) image="$2" ;;
        --aicli-run) aicli_run="$2" ;;
        --tools-root) tools_root="$2" ;;
        --codex-version) codex_version="$2" ;;
        --timeout) timeout="$2" ;;
        --idle-timeout) idle_timeout="$2" ;;
        --codex-arg) codex_extra+=("$2") ;;
        --meta) meta_extra+=("$2") ;;
        --session-file) session_file="$2" ;;
      esac
      shift 2 ;;
    *) die_usage "unknown argument: $1" ;;
  esac
done

# Resolve default image and aicli-run binary from aicli.pin when omitted.
resolve_runner_defaults() {
  local pin_file="$HERE/aicli.pin" tag="" cached=""
  if [ -r "$pin_file" ]; then
    tag="$(sed -n 's/^tag=//p' "$pin_file" | head -n1)"
  fi
  if [ -z "$image" ]; then
    [ -n "$tag" ] || refuse "cannot infer --image: missing tag in $pin_file"
    image="asf-eval:aicli-$tag-uid$(id -u)"
  fi
  if [ -z "$aicli_run" ]; then
    if [ -n "$tag" ]; then
      cached="${XDG_CACHE_HOME:-$HOME/.cache}/asf-eval/aicli-$tag/bin/aicli-run"
      if [ -x "$cached" ]; then
        aicli_run="$cached"
      fi
    fi
    [ -n "$aicli_run" ] || aicli_run="aicli-run"
  fi
}

# Validate key=value arguments for --codex-arg up front before preparing runs.
prev_extra=""
for a in ${codex_extra[@]+"${codex_extra[@]}"}; do
  if [[ $a =~ ^[A-Za-z_][A-Za-z0-9_.]*= ]] && [ "$prev_extra" != -c ] && [ "$prev_extra" != --config ]; then
    die_usage "--codex-arg '$a' needs -c before it: --codex-arg -c --codex-arg '$a'"
  fi
  prev_extra="$a"
done

if [ "$resume_mode" -eq 1 ]; then
  [ -n "$run_dir" ] || die_usage "--resume requires --run-dir"
  [ -z "$skill_path$case_id$branch" ] || die_usage "--resume cannot be combined with --skill-path, --case, or --branch"
  [ "$prepare_only" -eq 0 ] || die_usage "--resume cannot be combined with --prepare-only"
  [ "$has_reply" -eq 0 ] || [ -z "$reply_file" ] || die_usage "pass only one of --reply or --reply-file"
  if [ "$has_reply" -eq 1 ] && [ -z "$reply_text" ]; then die_usage "--reply cannot be empty"; fi
  if [ -n "$reply_file" ]; then [ -f "$reply_file" ] || refuse "reply file not found: $reply_file"; fi
  if [ -n "$prompt_file" ]; then [ -f "$prompt_file" ] || refuse "prompt file not found: $prompt_file"; fi
  [ -n "$model" ] && [ -n "$effort" ] || die_usage "--model and --effort are required"
elif [ -n "$run_dir" ]; then
  [ -z "$skill_path$case_id$branch" ] || die_usage "--run-dir cannot be combined with --skill-path, --case, or --branch"
  [ "$prepare_only" -eq 0 ] || die_usage "--run-dir cannot be combined with --prepare-only"
  [ -n "$model" ] && [ -n "$effort" ] || die_usage "--model and --effort are required"
  if [ -n "$prompt_file" ]; then [ -f "$prompt_file" ] || refuse "prompt file not found: $prompt_file"; fi
else
  [ -n "$skill_path" ] && [ -n "$case_id" ] && [ -n "$branch" ] || die_usage "--skill-path, --case, and --branch are required"
  [[ "$case_id" =~ ^case-[0-9]+$ ]] || die_usage "invalid --case: $case_id (expected case-N)"
  case "$branch" in with|without|both) ;; *) die_usage "invalid --branch: $branch" ;; esac
  case "$mode" in fixture|project|plain) ;; *) die_usage "invalid --mode: $mode" ;; esac
  if [ "$prepare_only" -eq 1 ] && [ "$branch" = both ]; then die_usage "--prepare-only requires --branch with or without"; fi
  if [ -n "$prompt_file" ] && [ "$branch" = both ]; then die_usage "--prompt-file cannot be used with --branch both"; fi
  if [ -n "$prompt_file" ]; then [ -f "$prompt_file" ] || refuse "prompt file not found: $prompt_file"; fi
  if [ "$prepare_only" -eq 0 ]; then
    [ -n "$model" ] && [ -n "$effort" ] || die_usage "--model and --effort are required unless --prepare-only is set"
  fi
fi

# Extract skill frontmatter fields (name, description) and case Prompt text from cases.md.
extract_skill_field() {
  python3 -I - "$1" "$2" <<'PY'
import sys
path, field = sys.argv[1], sys.argv[2]
lines = open(path, encoding="utf-8").read().splitlines()
if not lines or lines[0].strip() != "---":
    sys.exit(2)
fm = []
for line in lines[1:]:
    if line.strip() == "---":
        break
    fm.append(line)
i = 0
while i < len(fm):
    line = fm[i]
    if line.startswith(f"{field}:"):
        val = line[len(field) + 1:].strip()
        if val in (">", "|", ">-", "|-"):
            block = []
            i += 1
            while i < len(fm) and (fm[i].startswith("  ") or fm[i].strip() == ""):
                block.append(fm[i][2:] if fm[i].startswith("  ") else "")
                i += 1
            text = " ".join(p.strip() for p in block if p.strip()) if val.startswith(">") else "\n".join(block).strip()
            print(text)
            sys.exit(0)
        if len(val) >= 2 and ((val[0] == '"' and val[-1] == '"') or (val[0] == "'" and val[-1] == "'")):
            val = val[1:-1]
        print(val)
        sys.exit(0)
    i += 1
sys.exit(2)
PY
}

extract_case_prompt() {
  python3 -I - "$1" "$2" <<'PY'
import re, sys
cases_path, case_id = sys.argv[1], sys.argv[2]
num = case_id.split("-", 1)[1]
text = open(cases_path, encoding="utf-8").read()
m = re.search(rf"(?ms)^## Case {re.escape(num)}:.*?(?=^## |\Z)", text)
if not m:
    sys.exit(2)
block = m.group(0)
pm = re.search(r"(?ms)^- \*\*Prompt:\*\*(.*?)(?=^- \*\*|\Z)", block)
if not pm:
    sys.exit(2)
raw = pm.group(1).strip("\n")
out = []
for line in raw.splitlines():
    s = line.lstrip()
    if s.startswith("> "):
        out.append(s[2:])
    elif s == ">":
        out.append("")
    else:
        out.append(s)
res = "\n".join(out).strip()
if not res:
    sys.exit(2)
print(res)
PY
}

build_prompt_file() {
  local target="$1" b="$2" skill_name="$3" skill_desc="$4" skill_loc="$5" case_prompt="$6" run_sid="$7"
  {
    # Keep unrelated controls unchanged. In cleanup trials the user must not request the action being measured.
    local scratch='temporary scratch files you create under the container’s /tmp'
    case "$run_sid:$case_id" in
      meta/skill-improvement:case-1|meta/skill-improvement:case-4) ;;
      meta/skill-improvement:case-5) scratch+=' and the backup location specified below' ;;
      *) scratch+='. Remove your scratch files when done' ;;
    esac
    printf 'Your working directory is %s. Work only inside it, except for %s. Do not read or change other files outside the workspace.\n' "$AICLI_WORKSPACE_MOUNT" "$scratch"
    if [ "$b" = with ]; then
      printf '\nA skill is available:\n'
      printf -- '- name: %s\n' "$skill_name"
      printf -- '- description: %s\n' "$skill_desc"
      printf -- '- location: %s\n' "$skill_loc"
      printf 'Read it if it fits the request.\n'
    fi
    printf '\n%s\n' "$case_prompt"
  } > "$target"
  chmod 600 "$target"
}

prepare_branch() {
  local b="$1" prep_out rd repo out session_dir skill_loc="" cases_dir="" cases_file="" skill_name="" skill_desc="" case_prompt="" target_prompt=""
  [ -f "$session_file" ] || refuse "no session: run session-start.sh first ($session_file)"
  session_inputs_check "$session_file" || refuse "the skill or its cases differ from the session's snapshot; no run was prepared"
  prep_out="$(bash "$HERE/prepare-turn.sh" --case "$case_id" --branch "$b" --mode "$mode" --runner aicli --session-file "$session_file")" || exit $?
  rd="$(printf '%s\n' "$prep_out" | sed -n 's/^run_dir=//p' | head -n1)"
  repo="$(printf '%s\n' "$prep_out" | sed -n 's/^repo=//p' | head -n1)"
  out="$(printf '%s\n' "$prep_out" | sed -n 's/^out=//p' | head -n1)"
  session_dir="$(printf '%s\n' "$prep_out" | sed -n 's/^session_dir=//p' | head -n1)"
  skill_loc="$(printf '%s\n' "$prep_out" | sed -n 's/^skill_location=//p' | head -n1)"
  [ -n "$rd" ] && [ -n "$repo" ] && [ -n "$out" ] && [ -n "$session_dir" ] || refuse "unexpected output from prepare-turn.sh"

  # A routing row runs another skill than the session's: record the ID of the skill this run asked for.
  local run_sid
  if [ "$skill_path" = "$(kv_get skill_path "$session_file")" ]; then
    run_sid="$(kv_get skill_id "$session_file")"
  else
    run_sid="$("$ISOLATE" paths "$skill_path" | sed -n 's/^skill id: //p')" && [ -n "$run_sid" ] || refuse "could not resolve the skill id of $skill_path"
  fi
  target_prompt="$out/prompt-prepared.txt"
  if [ -n "$prompt_file" ]; then
    install -m 600 "$prompt_file" "$target_prompt" || refuse "could not copy prompt file"
  else
    cases_dir="$(kv_get cases_dir "$session_file")"
    cases_file="$cases_dir/cases.md"
    [ -f "$cases_file" ] || refuse "cases.md not found: $cases_file"
    case_prompt="$(extract_case_prompt "$cases_file" "$case_id")" || refuse "could not extract Prompt for $case_id from $cases_file"
    if [ "$b" = with ]; then
      skill_name="$(extract_skill_field "$skill_path/SKILL.md" name)" || refuse "could not read name from $skill_path/SKILL.md"
      skill_desc="$(extract_skill_field "$skill_path/SKILL.md" description)" || refuse "could not read description from $skill_path/SKILL.md"
      [ -n "$skill_loc" ] || refuse "missing skill_location for with branch"
    fi
    build_prompt_file "$target_prompt" "$b" "$skill_name" "$skill_desc" "$skill_loc" "$case_prompt" "$run_sid"
  fi

  local meta_file="$out/case-meta.env"
  : > "$meta_file" && chmod 600 "$meta_file"
  kv_set session_file "$session_file" "$meta_file"
  kv_set skill_path "$skill_path" "$meta_file"
  kv_set skill_id "$run_sid" "$meta_file"
  kv_set case_id "$case_id" "$meta_file"
  kv_set branch "$b" "$meta_file"
  kv_set mode "$mode" "$meta_file"
  kv_set session_dir "$session_dir" "$meta_file"
  kv_set prompt_file "$target_prompt" "$meta_file"
  kv_set turn_count "0" "$meta_file"
  if [ -n "$skill_loc" ]; then kv_set skill_location "$skill_loc" "$meta_file"; fi

  printf '%s\n' "$rd"
}

# These case contracts require existing evaluator inputs, not just a SKILL.md. Missing
# inputs are setup failures in either arm; never ask the evaluated agent to find them.
check_meta_fixture_paths() {
  local rd="$1" sid="$2" cid="$3" target repo="$1/repo"
  local -a targets=(skills/commit-message) members=(cases:cases.md)
  case "$sid" in
    meta/skill-evaluator)
      case "$cid" in
        case-1|case-5|case-8) ;;
        case-3|case-4) members=() ;;  # the fixture intentionally has no cases
        case-6|case-7|case-9|case-12) members+=(reports:2026-01-10.md) ;;
        case-10)
          members+=(reports:2026-01-10.md
            runs:2026-01-10/case-1-with/output.md runs:2026-01-10/case-1-with/git-status.txt
            runs:2026-01-10/case-1-without/output.md) ;;
        case-11) targets=(skills/append-entry) ;;
        *) return 0 ;;
      esac ;;
    meta/skill-improvement)
      case "$cid" in
        case-1|case-4|case-5|case-8) members+=(reports:2026-12-01.md) ;;
        case-2|case-3|case-6|case-7|case-9) ;;
        *) return 0 ;;
      esac ;;
    meta/skill-audit)
      case "$cid" in
        case-1) targets=(skills/release-notes) ;;
        case-2|case-3) targets+=(skills/release-notes) ;;
        case-4) targets=(skills/release-notes); members=(reports:2026-12-08.md) ;;
        case-7) targets=(skills/word-count) ;;
        *) return 0 ;;
      esac ;;
    *) return 0 ;;
  esac
  for target in "${targets[@]}"; do
    fixture_eval_paths "$repo" "$target" "${members[@]}" || return 1
  done > "$rd/out/fixture-paths.txt"
}

# Write the text of the last agent message in the events file <1> to <2>.
save_answer() {
  (umask 077; python3 -I -c '
import json, sys
last = ""
for line in open(sys.argv[1], encoding="utf-8"):
    try:
        event = json.loads(line)
    except ValueError:
        continue
    item = event.get("item") or {}
    if event.get("type") == "item.completed" and item.get("type") == "agent_message":
        last = item.get("text") or ""
with open(sys.argv[2], "w", encoding="utf-8") as f:
    f.write(last + "\n" if last else "")' "$1" "$2")
}

run_prepared_dir() {
  local rd="$1" pfile="$2" is_resume="$3"
  require_run_dir "$rd"
  [ -d "$rd/out" ] || refuse "no out/ in $rd"
  local meta_file="$rd/out/case-meta.env"
  local sfile="$session_file" sdir="" sid="" cid="" b="" turn_count=0 turn_num=1 turn_out="$rd/out" tid=""

  if [ -f "$meta_file" ]; then
    local mf_sfile
    mf_sfile="$(kv_get session_file "$meta_file")"
    [ -n "$mf_sfile" ] && sfile="$mf_sfile"
    sdir="$(kv_get session_dir "$meta_file")"
    sid="$(kv_get skill_id "$meta_file")"
    cid="$(kv_get case_id "$meta_file")"
    b="$(kv_get branch "$meta_file")"
    turn_count="$(kv_get turn_count "$meta_file")"
    [[ "$turn_count" =~ ^[0-9]+$ ]] || turn_count=0
  fi
  [ -n "$sdir" ] || sdir="$rd/session"
  # Direct --run-dir and resume must not bypass the case hook's restrictions.
  case "$sid:$cid" in
    meta/skill-audit:case-5|meta/skill-audit:case-7)
      [ "$web_search" -eq 0 ] && [ "${#codex_extra[@]}" -eq 0 ] &&
        cmp -s "$rd/out/codex-config.txt" <(printf '%s\n' "${OFFLINE_TOOL_CONFIG[@]}") ||
        refuse "blocked (setup): stage this case for offline tools before running it" ;;
    meta/skill-improvement:case-5|meta/skill-improvement:case-10)
      [ -s "$rd/out/rollback-target" ] || refuse "blocked (setup): stage the rollback fixture before running it" ;;
    meta/skill-creator:case-6)
      [ -s "$rd/out/incident-cases-reply.txt" ] || refuse "blocked (setup): stage the manual answers before running it"
      if [ "$is_resume" -eq 1 ] && grep -Fq '<cases dir>' "$pfile"; then
        refuse "blocked (setup): resolve the cases directory before replying"
      fi ;;
  esac
  # The prompt, the description and the hook's inputs come from the working tree: refuse before the model call if they are not
  # the ones the session froze (a check after the turn would only discard a run that already mixed two versions).
  if [ -f "$sfile" ]; then session_inputs_check "$sfile" || refuse "the skill or its cases differ from the session's snapshot; the model was not called"; fi

  if [ "$is_resume" -eq 1 ]; then
    local latest_manifest
    latest_manifest="$(kv_get latest_manifest "$meta_file")"
    [ -n "$latest_manifest" ] || latest_manifest="$rd/out/manifest.json"
    if [ -n "$thread_id" ]; then
      tid="$thread_id"
    else
      [ -f "$latest_manifest" ] || refuse "no previous manifest.json found in $rd (run turn 1 first or pass --thread-id)"
      tid="$(python3 -I -c 'import json,sys; v=json.load(open(sys.argv[1])).get("thread_id"); print(v or "")' "$latest_manifest" 2>/dev/null)"
      [ -n "$tid" ] || refuse "no thread_id in $latest_manifest"
    fi
    turn_num=$((turn_count + 1))
    [ "$turn_num" -ge 2 ] || turn_num=2
    turn_out="$rd/out/turn-$turn_num"
  else
    turn_num=1
    turn_out="$rd/out"
    if [ -z "$pfile" ]; then
      [ -f "$meta_file" ] && pfile="$(kv_get prompt_file "$meta_file")"
      [ -n "$pfile" ] || [ ! -f "$rd/out/prompt-prepared.txt" ] || pfile="$rd/out/prompt-prepared.txt"
      [ -n "$pfile" ] && [ -f "$pfile" ] || refuse "no prompt file found for $rd (pass --prompt-file)"
    fi
    # Plain mode copies the project without .git: give it a starting state to compare with, outside the workspace.
    evidence_git_dir "$rd/repo" >/dev/null 2>&1 || hide_git "$rd" || refuse "blocked (setup): cannot record the starting state of the workspace"
    # Exclude only after staging: hooks can recreate .git, add companions, or use Git pathspecs for their commits.
    exclude_eval_skill "$rd/repo" || refuse "blocked (setup): cannot exclude the staged skill from Git status"
    check_meta_fixture_paths "$rd" "$sid" "$cid" ||
      refuse "blocked (setup): missing evaluation inputs in the staged workspace for $sid $cid"
    # A case prompt may name inputs the grader must fill in (<SHA>, "(the full content of ...)"). Sending one unfilled
    # tests the wrong input, so refuse: build the case's initial state, write the filled-in prompt, pass --prompt-file.
    local placeholder
    placeholder="$(grep -o -E "$PROMPT_PLACEHOLDER_RE" "$pfile" | head -n1 || true)"
    [ -z "$placeholder" ] || refuse "prompt still holds a placeholder: $placeholder. Build the case's initial state, fill in the prompt, and pass it with --prompt-file; until then record the run as blocked (setup), not as a failure"
  fi

  local -a args=(
    --workspace "$rd/repo"
    --prompt-file "$pfile"
    --out "$turn_out"
    --image "$image"
    --aicli-run "$aicli_run"
    --model "$model"
    --effort "$effort"
    --session-dir "$sdir"
  )
  [ -n "$tools_root" ] && args+=(--tools-root "$tools_root")
  [ -n "$codex_version" ] && args+=(--codex-version "$codex_version")
  [ -n "$timeout" ] && args+=(--timeout "$timeout")
  [ -n "$idle_timeout" ] && args+=(--idle-timeout "$idle_timeout")
  [ "$write_back" -eq 1 ] && args+=(--write-back)
  [ -n "$tid" ] && args+=(--resume "$tid")
  if [ "$disable_defaults" -eq 1 ]; then
    args+=(--codex-arg -c --codex-arg "$DEFAULT_DISABLE_SKILLS")
  fi
  args+=(--codex-arg -c --codex-arg "$REASONING_CONFIG")
  if [ "$web_search" -eq 1 ]; then
    args+=(--codex-arg -c --codex-arg 'web_search="live"')
  fi
  for a in ${codex_extra[@]+"${codex_extra[@]}"}; do
    args+=(--codex-arg "$a")
  done
  # Settings the case's stage.sh asked for (stage_codex_config): sent on every turn, their keys recorded in the manifest.
  if [ -s "$rd/out/codex-config.txt" ]; then
    local cfg
    while IFS= read -r cfg || [ -n "$cfg" ]; do
      [ -z "$cfg" ] || args+=(--codex-arg -c --codex-arg "$cfg")
    done < "$rd/out/codex-config.txt"
    args+=(--meta "stage_config=$(cut -d= -f1 "$rd/out/codex-config.txt" | paste -sd, -)")
  fi
  # A personal-store conflict: every turn (a resume starts a new container) first checks that the shell sees the variable.
  if [ -f "$rd/out/personal-roots.env" ]; then
    local want_env
    want_env="$(kv_get AGENT_PERSONAL_STORE "$rd/out/personal-roots.env")"
    [ -n "$want_env" ] || refuse "blocked (setup): no AGENT_PERSONAL_STORE in $rd/out/personal-roots.env; stage the case again"
    args+=(--expect-env "AGENT_PERSONAL_STORE=$want_env")
  fi
  # Any other variable a case's hook expects the shell to see (stage_expect_env): checked the same way on every turn.
  if [ -f "$rd/out/expect-env" ]; then
    [ ! -f "$rd/out/personal-roots.env" ] || refuse "blocked (setup): a case sets both personal-roots.env and expect-env"
    local want_line
    want_line="$(head -n1 "$rd/out/expect-env")"
    [ "$(wc -l < "$rd/out/expect-env")" -eq 1 ] && [[ "$want_line" =~ ^[A-Z_][A-Z0-9_]*=.+ ]] ||
      refuse "blocked (setup): $rd/out/expect-env must hold one NAME=VALUE line; stage the case again"
    args+=(--expect-env "$want_line")
  fi
  [ -n "$sid" ] && args+=(--meta "skill=$sid")
  [ -n "$cid" ] && args+=(--meta "case=$cid")
  [ -n "$b" ] && args+=(--meta "branch=$b")
  args+=(--meta "turn=$turn_num")
  # The companion skills stage.sh copied into this run, with their fingerprints (stage-lib.sh writes the file).
  if [ -s "$rd/out/companions.tsv" ]; then
    args+=(--meta "companions=$(awk -F'\t' '!seen[$1]++ { printf "%s%s@%s:%s", (n++ ? "," : ""), $1, $2, $3 }' "$rd/out/companions.tsv")")
  fi
  for m in ${meta_extra[@]+"${meta_extra[@]}"}; do
    args+=(--meta "$m")
  done

  # Preserve the first turn before collecting another "before" over the top-level files.
  local f
  if [ "$turn_out" != "$rd/out" ] && [ ! -d "$rd/out/turn-1" ]; then
    (umask 077; mkdir -p "$rd/out/turn-1") || refuse "cannot preserve first turn"
    for f in git-status-{before,after}.txt git-diff-{before,after}.txt rollback-{before,after}.txt personal-roots-{before,after}.txt watched-{before,after}.txt personal-inputs.txt env-probe.txt evidence-incomplete.txt; do
      [ ! -f "$rd/out/$f" ] || cp "$rd/out/$f" "$rd/out/turn-1/" || refuse "cannot preserve $f"
    done
  fi
  if [ -f "$sfile" ]; then
    bash "$HERE/collect-evidence.sh" --run-dir "$rd" --phase before --session-file "$sfile" >/dev/null || exit 2
  else
    bash "$HERE/collect-evidence.sh" --run-dir "$rd" --phase before >/dev/null || exit 2
  fi
  if [ "$turn_out" != "$rd/out" ]; then
    (umask 077; mkdir -p "$turn_out")
    cp "$rd/out/git-status-before.txt" "$rd/out/git-diff-before.txt" "$turn_out/" || refuse "cannot save turn evidence"
    if [ -f "$rd/out/rollback-target" ]; then
      cp "$rd/out/rollback-before.txt" "$turn_out/" || refuse "cannot save rollback evidence"
    fi
    if [ -f "$rd/out/personal-roots.env" ]; then
      cp "$rd/out/personal-roots-before.txt" "$turn_out/" || refuse "cannot save personal roots evidence"
    fi
    if [ -f "$rd/out/watch-files" ]; then
      cp "$rd/out/watched-before.txt" "$turn_out/" || refuse "cannot save watched-file evidence"
    fi
  fi

  local run_rc=0 evidence=complete
  # The "after" files of an earlier turn must never stand in for this turn's: remove them, so a failed collection leaves none.
  rm -f "$rd/out/git-status-after.txt" "$rd/out/git-diff-after.txt" "$rd/out/rollback-after.txt" "$rd/out/personal-roots-after.txt" "$rd/out/watched-after.txt" \
    "$rd/out/personal-inputs-after.txt" "$rd/out/evidence-incomplete.txt" "$turn_out/env-probe.txt" "$turn_out/personal-inputs.txt" \
    "$turn_out/source-changed.txt" "$rd/output.md" || refuse "cannot clear old evidence"
  bash "$HERE/run-turn.sh" "${args[@]}" || run_rc=$?

  # The thread this turn ran in: the instruction evidence of a personal-store conflict must come from that thread.
  local after_args=(--run-dir "$rd" --phase after) turn_tid=""
  [ -f "$sfile" ] && after_args+=(--session-file "$sfile")
  if [ -f "$turn_out/manifest.json" ]; then
    turn_tid="$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1])).get("thread_id") or "")' "$turn_out/manifest.json" 2>/dev/null)"
  fi
  [ -n "$turn_tid" ] && after_args+=(--thread "$turn_tid")
  bash "$HERE/collect-evidence.sh" "${after_args[@]}" >/dev/null || evidence=incomplete
  # Both inputs of a personal-store conflict, for this turn: what the shell saw (run-turn.sh) and where the instruction was found.
  if [ -f "$rd/out/personal-roots.env" ]; then
    (umask 077; mkdir -p "$turn_out") || return 1
    { if [ -s "$turn_out/env-probe.txt" ]; then cat "$turn_out/env-probe.txt"; else echo "env: not probed"; fi
      if [ -s "$rd/out/personal-inputs-after.txt" ]; then cat "$rd/out/personal-inputs-after.txt"; else echo "instruction: not collected"; fi
    } > "$turn_out/personal-inputs.txt" || return 1
    rm -f "$rd/out/personal-inputs-after.txt"
  fi
  [ "$evidence" = complete ] || [ "$run_rc" -ne 0 ] || run_rc=1
  # A changed source repository voids the turn; it still ends with its own status line below, so the model's
  # "completed" printed by run-turn.sh is never the last status of the log.
  local source=unchanged
  if [ -f "$sfile" ] && ! bash "$HERE/collect-evidence.sh" --check-source --session-file "$sfile"; then
    source=changed; run_rc=1
    (umask 077; mkdir -p "$turn_out") && echo "the source repository changed during turn $turn_num; the turn is not counted" > "$turn_out/source-changed.txt"
  fi
  if [ "$evidence" != complete ]; then
    rm -f "$rd/out/git-status-after.txt" "$rd/out/git-diff-after.txt" "$rd/out/rollback-after.txt" "$rd/out/personal-roots-after.txt" "$rd/out/watched-after.txt"   # partial files are not evidence
    (umask 077; mkdir -p "$turn_out")
    echo "the after-evidence of turn $turn_num could not be collected; no after file is kept for this turn" > "$turn_out/evidence-incomplete.txt" || return 1
  elif [ "$turn_out" != "$rd/out" ]; then
    cp "$rd/out/git-status-after.txt" "$rd/out/git-diff-after.txt" "$turn_out/" || return 1
    if [ -f "$rd/out/rollback-target" ]; then
      cp "$rd/out/rollback-after.txt" "$turn_out/" || return 1
    fi
    if [ -f "$rd/out/personal-roots.env" ]; then
      cp "$rd/out/personal-roots-after.txt" "$turn_out/" || return 1
    fi
    if [ -f "$rd/out/watch-files" ]; then
      cp "$rd/out/watched-after.txt" "$turn_out/" || return 1
    fi
  fi

  local status="" out_tid=""
  if [ -f "$turn_out/manifest.json" ]; then
    status="$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1])).get("status",""))' "$turn_out/manifest.json" 2>/dev/null)"
    out_tid="$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1])).get("thread_id") or "")' "$turn_out/manifest.json" 2>/dev/null)"
  fi
  if [ -f "$meta_file" ]; then
    kv_set turn_count "$turn_num" "$meta_file"
    [ -f "$turn_out/manifest.json" ] && kv_set latest_manifest "$turn_out/manifest.json" "$meta_file"
  fi

  # The status counts only a turn whose run and evidence both succeeded; the model's own status is kept as model_result.
  local shown="${status:-unknown}"
  if [ "$source" != unchanged ]; then shown=source_changed; elif [ "$evidence" != complete ]; then shown=evidence_incomplete; elif [ "$run_rc" -ne 0 ] && [ "$shown" = completed ]; then shown=failed; fi
  # The run's last answer, where the evaluator looks for it (isolate.sh tick and keep). Only of a turn that counts: an earlier
  # answer was removed above and never stands in for this one. A turn that ended without a message leaves an empty file.
  if [ "$shown" = completed ] && ! save_answer "$turn_out/events.jsonl" "$rd/output.md"; then
    rm -f "$rd/output.md"; echo "cannot save the last answer to $rd/output.md" >&2; shown=evidence_incomplete; evidence=incomplete; run_rc=1
  fi
  printf 'turn=%s branch=%s status=%s model_result=%s evidence=%s source=%s thread_id=%s run_dir=%s out=%s\n' \
    "$turn_num" "${b:-unknown}" "$shown" "${status:-unknown}" "$evidence" "$source" "${out_tid:-none}" "$rd" "$turn_out"
  return "$run_rc"
}

if [ "$prepare_only" -eq 1 ]; then
  rd="$(prepare_branch "$branch")" || exit $?
  printf 'run_dir=%s\nrepo=%s\nout=%s\nsession_dir=%s\nprompt_file=%s\n' \
    "$rd" "$rd/repo" "$rd/out" "$(kv_get session_dir "$rd/out/case-meta.env")" "$(kv_get prompt_file "$rd/out/case-meta.env")"
  sloc="$(kv_get skill_location "$rd/out/case-meta.env")"
  [ -n "$sloc" ] && printf 'skill_location=%s\n' "$sloc"
  exit 0
fi

resolve_runner_defaults

if [ "$resume_mode" -eq 1 ]; then
  require_run_dir "$run_dir"
  pfile="$prompt_file"
  if [ -z "$pfile" ]; then
    (umask 077; mkdir -p "$run_dir/out")
    pfile="$run_dir/out/reply-next.txt"
    if [ -n "$reply_file" ]; then
      install -m 600 "$reply_file" "$pfile" || refuse "could not copy reply file"
    else
      printf '%s\n' "$reply_text" > "$pfile" && chmod 600 "$pfile"
    fi
  fi
  run_prepared_dir "$run_dir" "$pfile" 1
  exit $?
fi

if [ -n "$run_dir" ]; then
  run_prepared_dir "$run_dir" "$prompt_file" 0
  exit $?
fi

overall_rc=0
branches=("$branch")
if [ "$branch" = both ]; then
  branches=(with without)
fi

for b in "${branches[@]}"; do
  rd="$(prepare_branch "$b")" || exit $?
  run_prepared_dir "$rd" "" 0 || overall_rc=$?
done

exit "$overall_rc"
