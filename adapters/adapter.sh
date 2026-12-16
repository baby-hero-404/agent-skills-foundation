#!/usr/bin/env bash
# Unified CLI entrypoint for Cross-agent Adapters (Skill Standard B7).
# Uses only bash, coreutils, git, and python3 stdlib; never accesses the network.
set -euo pipefail

ADAPTERS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
FOUNDATION_ROOT="$(cd "$ADAPTERS_DIR/.." && pwd -P)"
MANIFEST_PY="$ADAPTERS_DIR/lib/manifest.py"

usage() {
  cat <<'EOF'
Usage:
  adapter.sh install   --agent <id> [--source <dir>]... [--scope project|personal] [--root <dir>] [--skill <name>]... [--mode symlink|copy] [--principles] [--dry-run] [--yes]
  adapter.sh check     [--scope project|personal] [--root <dir>] [--measure]
  adapter.sh sync      [--agent <id>] [--scope project|personal] [--root <dir>] [--dry-run] [--yes]
  adapter.sh uninstall --agent <id> [--scope project|personal] [--root <dir>] [--dry-run] [--yes]
EOF
}

die() { echo "error: $*" >&2; exit 2; }

[ $# -ge 1 ] || { usage >&2; exit 2; }
cmd="$1"; shift

agent=""
sources=()
scope="project"
root=""
mode_override=""
dry_run=0
measure=0
yes_flag=0
principles=0
skills=()

while [ $# -gt 0 ]; do
  case "$1" in
    --agent) [ $# -ge 2 ] || die "--agent requires a value"; agent="$2"; shift 2 ;;
    --source) [ $# -ge 2 ] || die "--source requires a value"; sources+=("$2"); shift 2 ;;
    --scope) [ $# -ge 2 ] || die "--scope requires a value"; scope="$2"; shift 2 ;;
    --root) [ $# -ge 2 ] || die "--root requires a value"; root="$2"; shift 2 ;;
    --mode) [ $# -ge 2 ] || die "--mode requires a value"; mode_override="$2"; shift 2 ;;
    --skill) [ $# -ge 2 ] || die "--skill requires a value"; skills+=("$2"); shift 2 ;;
    --dry-run) dry_run=1; shift ;;
    --measure) measure=1; shift ;;
    --principles) principles=1; shift ;;
    --yes|-y) yes_flag=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "unknown option: $1" ;;
  esac
done

case "$scope" in
  project|personal) ;;
  *) die "unsupported scope '$scope' (expected project or personal)" ;;
esac

if [ ${#sources[@]} -eq 0 ]; then
  sources=("$FOUNDATION_ROOT/skills")
fi

if [ -z "$root" ]; then
  if [ "$scope" = "personal" ]; then
    root="$HOME"
  else
    root="$PWD"
  fi
fi

py_flags=()
[ "$dry_run" -eq 1 ] && py_flags+=(--dry-run)
[ "$yes_flag" -eq 1 ] && py_flags+=(--yes)

case "$cmd" in
  install)
    [ -n "$agent" ] || die "install requires --agent"
    env_file="$ADAPTERS_DIR/agents/$agent.env"
    [ -f "$env_file" ] || die "unsupported agent '$agent' (missing $env_file)"
    # shellcheck disable=SC1090
    source "$env_file"
    skills_dir="$PROJECT_SKILLS_DIR"
    [ "$scope" = "personal" ] && skills_dir="$PERSONAL_SKILLS_DIR"
    mode="${mode_override:-$SKILL_MODE}"
    skill_args=()
    for s in "${sources[@]}"; do
      skill_args+=(--source "$s")
    done
    [ "$principles" -eq 1 ] && skill_args+=(--principles)
    for s in "${skills[@]+"${skills[@]}"}"; do
      skill_args+=(--skill "$s")
    done
    exec python3 "$MANIFEST_PY" install \
      --agent "$AGENT_ID" \
      --scope "$scope" \
      --root "$root" \
      --skills-dir "$skills_dir" \
      --rule-file "$RULE_FILE" \
      --rule-line "$RULE_LINE" \
      --mode "$mode" \
      "${skill_args[@]+"${skill_args[@]}"}" \
      "${py_flags[@]+"${py_flags[@]}"}"
    ;;
  check)
    measure_flag=()
    [ "$measure" -eq 1 ] && measure_flag=(--measure)
    exec python3 "$MANIFEST_PY" check --root "$root" "${measure_flag[@]+"${measure_flag[@]}"}"
    ;;
  sync)
    sync_args=(--root "$root")
    [ -n "$agent" ] && sync_args+=(--agent "$agent")
    exec python3 "$MANIFEST_PY" sync "${sync_args[@]}" "${py_flags[@]+"${py_flags[@]}"}"
    ;;
  uninstall)
    [ -n "$agent" ] || die "uninstall requires --agent"
    exec python3 "$MANIFEST_PY" uninstall --agent "$agent" --root "$root" "${py_flags[@]+"${py_flags[@]}"}"
    ;;
  *)
    usage >&2
    exit 2
    ;;
esac

