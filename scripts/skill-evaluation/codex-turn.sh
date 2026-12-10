#!/usr/bin/env bash
# Run one Codex turn inside a run folder from prepare-turn.sh --runner codex: write the turn's config, run `codex exec`
# (or `exec resume` for a later turn of the same session) with a private HOME and CODEX_HOME, and keep each call's output.
# Replaces the hand-typed "Step 3" of the evaluation guide (Appendix A.1). Run it where the run folder is visible to Codex
# (inside the isolated environment); the config template is codex-config.toml.tmpl next to this script.
# Prints thread_id=... when the first turn announced one. Exit: Codex's exit code (0 only says the CLI finished),
# 2 refused, 64 usage.

set -u -o pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
  cat <<'EOF2'
codex-turn.sh --run-dir DIR [options]
  --run-dir DIR          the run folder, as seen from where Codex runs (it goes into the config as an absolute path)
  --prompt-file F        first turn: the prompt (default: DIR/out/prompt.txt)
  --resume THREAD_ID     a later turn of the same session; needs --answer-file
  --answer-file F        the answer to send on resume (read from the file, never put on a command line)
  --model M              default gpt-6-luna          --effort E   default medium (same for both arms)
  --disable-skill PATH   absolute SKILL.md of a built-in skill to switch off; repeatable (see the guide, step 4)
  --codex-bin PATH       Codex binary, as a path inside the environment where this runs. Default: codex_bin of the session file, which
                         exists only on the host; pass this option in an isolated environment
  --session-file F       session state (default: see lib.sh)
Output of call N goes to DIR/out/run.jsonl and run.stderr (first turn) or resume-N.jsonl and resume-N.stderr; none is overwritten.
EOF2
}
die_usage() { usage >&2; exit 64; }

run_dir="" prompt_file="" thread_id="" answer_file="" model=gpt-6-luna effort=medium codex_bin="" session_file="$EVAL_SESSION_FILE"
disabled=()
while [ $# -gt 0 ]; do
  case "$1" in
    --run-dir) [ $# -ge 2 ] || die_usage; run_dir="${2%/}"; shift 2 ;;
    --prompt-file) [ $# -ge 2 ] || die_usage; prompt_file="$2"; shift 2 ;;
    --resume) [ $# -ge 2 ] || die_usage; thread_id="$2"; shift 2 ;;
    --answer-file) [ $# -ge 2 ] || die_usage; answer_file="$2"; shift 2 ;;
    --model) [ $# -ge 2 ] || die_usage; model="$2"; shift 2 ;;
    --effort) [ $# -ge 2 ] || die_usage; effort="$2"; shift 2 ;;
    --disable-skill) [ $# -ge 2 ] || die_usage; disabled+=("$2"); shift 2 ;;
    --codex-bin) [ $# -ge 2 ] || die_usage; codex_bin="$2"; shift 2 ;;
    --session-file) [ $# -ge 2 ] || die_usage; session_file="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die_usage ;;
  esac
done
[ -n "$run_dir" ] || die_usage
{ [ -z "$thread_id" ] && [ -z "$answer_file" ]; } || { [ -n "$thread_id" ] && [ -n "$answer_file" ]; } || die_usage
case "$run_dir" in /*) ;; *) die "--run-dir must be absolute: $run_dir" ;; esac
[ -d "$run_dir/repo" ] && [ -d "$run_dir/codex-home" ] && [ -d "$run_dir/out" ] || die "not a codex run folder from prepare-turn.sh: $run_dir"
[ -n "$codex_bin" ] || codex_bin="$(kv_get codex_bin "$session_file")"
[ -x "$codex_bin" ] || die "no Codex binary: pass --codex-bin with the path inside the environment where this runs (the session file of the host is not visible there)"
umask 077

config="$run_dir/codex-home/config.toml"
if [ ! -f "$config" ]; then
  [ -f "$CODEX_CONFIG_TEMPLATE" ] || die "missing config template: $CODEX_CONFIG_TEMPLATE"
  skills_cfg=""
  for p in "${disabled[@]+"${disabled[@]}"}"; do
    case "$p" in /*) ;; *) die "--disable-skill needs an absolute path: $p" ;; esac
    skills_cfg="$skills_cfg"$'\n[[skills.config]]\npath = "'"$p"'"\nenabled = false'
  done
  tpl="$(cat "$CODEX_CONFIG_TEMPLATE")"
  tpl="${tpl//@MODEL@/$model}"; tpl="${tpl//@EFFORT@/$effort}"; tpl="${tpl//@RUN_DIR@/$run_dir}"; tpl="${tpl//@SKILLS_CONFIG@/$skills_cfg}"
  printf '%s\n' "$tpl" > "$config" || die "could not write $config"
fi

out="$run_dir/out"
if [ -z "$thread_id" ]; then
  [ -n "$prompt_file" ] || prompt_file="$out/prompt.txt"
  [ -f "$prompt_file" ] || die "no prompt: $prompt_file"
  [ ! -e "$out/run.jsonl" ] || die "the first turn already ran here; use --resume"
  jsonl="$out/run.jsonl"; err="$out/run.stderr"
  (cd "$run_dir/repo" && HOME="$run_dir/home" CODEX_HOME="$run_dir/codex-home" "$codex_bin" exec --ignore-rules --json - < "$prompt_file" > "$jsonl" 2> "$err")
  code=$?
  tid="$(grep -o '"thread_id":"[^"]*"' "$jsonl" 2>/dev/null | head -n 1 | sed 's/.*:"//; s/"$//')"
  [ -z "$tid" ] || echo "thread_id=$tid"
else
  [ -f "$answer_file" ] || die "no answer file: $answer_file"
  n=1; while [ -e "$out/resume-$n.jsonl" ]; do n=$((n + 1)); done
  jsonl="$out/resume-$n.jsonl"; err="$out/resume-$n.stderr"
  (cd "$run_dir/repo" && HOME="$run_dir/home" CODEX_HOME="$run_dir/codex-home" "$codex_bin" exec resume --ignore-rules --json "$thread_id" - < "$answer_file" > "$jsonl" 2> "$err")
  code=$?
fi
echo "jsonl=$jsonl"
echo "stderr=$err"
exit "$code"
