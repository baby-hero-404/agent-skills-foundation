#!/usr/bin/env bash
# Start an evaluation batch: record the state of the repository, snapshot the skill, and (with --codex) log in to Codex.
# Replaces the hand-typed "Step 1" of the evaluation guide (Appendix A.1). Run from the root of the repository that holds the skill.
# Writes $EVAL_SESSION_FILE (KEY=value lines, no secrets) read by prepare-turn.sh, codex-turn.sh, collect-evidence.sh, finish-run.sh.
# Needs bash, coreutils, git, awk; with --codex also the codex CLI. Exit: 0 ok, 2 refused or a step failed, 64 usage.

set -u -o pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
  cat <<'EOF2'
session-start.sh --skill-path PATH [options]
  --skill-path PATH   the skill folder, relative to the current repository (for example one under skills/ or packs/)
  --codex             also prepare a Codex login in a private CODEX_HOME (device login; nothing is read from the host login)
  --codex-bin PATH    absolute Codex binary (default: codex on PATH); needs --codex
  --skip-login        with --codex, keep the private CODEX_HOME but do not log in (use CODEX_API_KEY instead)
  --session-file F    where to write the session state: a *.env file directly in the evaluation temp folder (default: see lib.sh)
Prints the baseline of the repository and the skill (commit, cases tree id, reports dir, snapshot file) and the session file path.
EOF2
}
die_usage() { usage >&2; exit 64; }

skill_path="" want_codex=0 codex_bin="" skip_login=0 session_file="$EVAL_SESSION_FILE"
while [ $# -gt 0 ]; do
  case "$1" in
    --skill-path) [ $# -ge 2 ] || die_usage; skill_path="${2%/}"; shift 2 ;;
    --codex) want_codex=1; shift ;;
    --codex-bin) [ $# -ge 2 ] || die_usage; codex_bin="$2"; shift 2 ;;
    --skip-login) skip_login=1; shift ;;
    --session-file) [ $# -ge 2 ] || die_usage; session_file="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) die_usage ;;
  esac
done
[ -n "$skill_path" ] || die_usage
[ "$want_codex" -eq 1 ] || { [ -z "$codex_bin" ] && [ "$skip_login" -eq 0 ]; } || die_usage
[ -d "$skill_path" ] || die "no such skill folder: $skill_path"
require_session_file_location "$session_file"
umask 077

auth_home=""
if [ "$want_codex" -eq 1 ]; then
  type -a codex || true
  [ -n "$codex_bin" ] || codex_bin="$(command -v codex)" || die "codex not found on PATH (pass --codex-bin)"
  [ -x "$codex_bin" ] || die "not an executable Codex binary: $codex_bin"
  "$codex_bin" --version || die "the Codex binary does not run: $codex_bin"
  # The login home is the runner's: outside the repository, never mounted into a run.
  auth_home="$(mktemp -d "${TMPDIR:-/tmp}/codex-auth.XXXXXX")" || die "could not create the login folder"
fi
use_runs_tmpdir || die "could not create $EVAL_RUNS_DIR"
if [ "$want_codex" -eq 1 ] && [ "$skip_login" -eq 0 ]; then
  CODEX_HOME="$auth_home" "$codex_bin" -c 'cli_auth_credentials_store="file"' login --device-auth || die "Codex login failed"
  CODEX_HOME="$auth_home" "$codex_bin" login status || die "Codex is not logged in"
fi

paths_out="$("$ISOLATE" paths "$skill_path")" || die "$paths_out"
baseline_out="$("$ISOLATE" baseline "$skill_path")" || die "baseline failed: $baseline_out"
printf '%s\n' "$baseline_out"
repo_snapshot="$(printf '%s\n' "$baseline_out" | sed -n 's/^snapshot: //p')"
cases_dir="$(printf '%s\n' "$paths_out" | sed -n 's/^cases dir: //p')"

# The skill as it is now, with its cases and fixtures, so every run of the batch starts from the same input.
name="$(basename "$skill_path")"
snapshot_root="$(mktemp -d)" || die "could not create the skill snapshot folder"
copy_skill_tree "$skill_path" "$snapshot_root/$name" || die "could not copy the skill"
if [ "$cases_dir" != "$skill_path/evals" ]; then
  rm -rf "${snapshot_root:?}/$name/evals"
  if [ -d "$cases_dir" ]; then
    mkdir "$snapshot_root/$name/evals" && cp -R "$cases_dir/." "$snapshot_root/$name/evals/" || die "could not copy the cases"
  fi
fi

# Companion skills that the cases' stage.sh copies into every run, frozen now with the skill so both arms of every job get
# the same copy (stage-lib.sh takes them from here), each with its fingerprint.
companions_root="$snapshot_root/.companions" companions=""
while IFS= read -r line; do
  case "$line" in
    "companion: "*)
      c="${line#companion: }"
      [ -f "$c/SKILL.md" ] || die "a companion skill named by the cases' stage.sh is missing: $c"
      mkdir -p "$companions_root/$(dirname "$c")" && copy_skill_tree "$c" "$companions_root/$c" strip || die "could not copy the companion skill $c"
      companions="${companions:+$companions,}$c@$(tree_sha256 "$companions_root/$c")" ;;
    "unresolved: "*) die "the cases' stage.sh names a companion skill that cannot be resolved: ${line#unresolved: }" ;;
  esac
done < <("$ISOLATE" companions "$skill_path")

mkdir -p "$(dirname "$session_file")" || die "could not create the session folder"
: > "$session_file"
kv_set skill_path "$skill_path" "$session_file"
kv_set skill_id "$(printf '%s\n' "$paths_out" | sed -n 's/^skill id: //p')" "$session_file"
kv_set cases_dir "$cases_dir" "$session_file"
kv_set reports_dir "$(printf '%s\n' "$paths_out" | sed -n 's/^reports dir: //p')" "$session_file"
kv_set skill_snapshot "$snapshot_root/$name" "$session_file"
# Fingerprints of what a run reads from the working tree instead of the snapshot (prompt, description, hook, fixtures):
# session_inputs_check refuses a run when they differ.
kv_set skill_sha256 "$(tree_sha256 "$skill_path")" "$session_file"
if [ -d "$cases_dir" ]; then kv_set cases_sha256 "$(tree_sha256 "$cases_dir")" "$session_file"; else kv_set cases_sha256 none "$session_file"; fi
kv_set repo_snapshot "$repo_snapshot" "$session_file"
kv_set companions_snapshot "$companions_root" "$session_file"
kv_set companions "$companions" "$session_file"
# What a report of this batch may say about the repository, the skill and its cases, locked now (report-header.sh reads these,
# collect-evidence.sh --check-source compares HEAD with them): not what happens to be checked out when the report is written.
kv_set head_commit "$(git rev-parse HEAD 2>/dev/null)" "$session_file"
kv_set uncommitted_changes "$(printf '%s\n' "$baseline_out" | sed -n 's/^uncommitted changes: //p' | head -n 1)" "$session_file"
kv_set cases_commit "$(printf '%s\n' "$baseline_out" | sed -n 's/^cases commit: //p' | head -n 1)" "$session_file"
kv_set cases_tree "$(printf '%s\n' "$baseline_out" | sed -n 's/^cases tree: //p' | head -n 1)" "$session_file"
kv_set skill_version "$(sed -n 's/^[[:space:]]*version:[[:space:]]*"\{0,1\}\([^"]*\)"\{0,1\}[[:space:]]*$/\1/p' "$skill_path/SKILL.md" | head -n 1)" "$session_file"
h_state="$(harness_state)"
kv_set harness_commit "$(printf '%s\n' "$h_state" | sed -n 's/^harness_commit=//p' | head -n 1)" "$session_file"
kv_set harness_dirty "$(printf '%s\n' "$h_state" | sed -n 's/^harness_dirty=//p' | head -n 1)" "$session_file"
kv_set harness_sha256 "$(printf '%s\n' "$h_state" | sed -n 's/^harness_sha256=//p' | head -n 1)" "$session_file"
if [ "$want_codex" -eq 1 ]; then kv_set codex_bin "$codex_bin" "$session_file"; kv_set auth_home "$auth_home" "$session_file"; fi
echo "session file: $session_file"
echo "skill snapshot: $snapshot_root/$name"
[ -z "$companions" ] || echo "companion skills: $companions"
