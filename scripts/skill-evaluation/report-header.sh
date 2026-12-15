#!/usr/bin/env bash
# Print the header of a new evaluation report and the path to save it at, so neither is typed by hand.
# The header describes the state the session LOCKED when the batch started (session-start.sh): skill id and version, repository
# commit, cases commit and tree, harness commit. It is not read again at saving time, so a commit made during the batch cannot
# change what the report claims. `--now` reads the current state instead, for a report outside a session, and says so.
# Run from the root of the repository that holds the skill. Exit: 0 ok, 2 refused, 64 usage.

set -u -o pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
  cat <<'EOF2'
report-header.sh --skill-path PATH [--label LABEL] [--date YYYY-MM-DD] [--session-file F | --now]
  --label L        short label after the date (for example quick), only when that day already has a report or for a partial re-run
  --session-file F the locked session (default: see lib.sh); its skill-path must be PATH
  --now            no session: read the state now (a note is printed: such a header is not locked to a batch)
Prints the header lines, then "report path: <reports dir>/<date>[-label].md".
EOF2
}
die_usage() { usage >&2; exit 64; }

skill_path="" label="" day="$(date +%Y-%m-%d)" session_file="$EVAL_SESSION_FILE" now=0
while [ $# -gt 0 ]; do
  case "$1" in
    --skill-path) [ $# -ge 2 ] || die_usage; skill_path="${2%/}"; shift 2 ;;
    --label) [ $# -ge 2 ] || die_usage; label="$2"; shift 2 ;;
    --date) [ $# -ge 2 ] || die_usage; day="$2"; shift 2 ;;
    --session-file) [ $# -ge 2 ] || die_usage; session_file="$2"; shift 2 ;;
    --now) now=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die_usage ;;
  esac
done
[ -n "$skill_path" ] || die_usage
[[ "$day" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || die_usage
[ -z "$label" ] || [[ "$label" =~ ^[A-Za-z0-9._-]+$ ]] || die_usage
[ -f "$skill_path/SKILL.md" ] || die "no SKILL.md in $skill_path"

if [ "$now" -eq 0 ]; then
  [ -f "$session_file" ] || die "no session to take the header from ($session_file): run session-start.sh before the batch, or pass --now"
  [ "$(kv_get skill_path "$session_file")" = "$skill_path" ] || die "the session is for $(kv_get skill_path "$session_file"), not $skill_path"
  get() { kv_get "$1" "$session_file"; }
  skill_id="$(get skill_id)"; version="$(get skill_version)"; head_commit="$(get head_commit)"; unc="$(get uncommitted_changes)"
  cases_commit="$(get cases_commit)"; cases_tree="$(get cases_tree)"; harness="$(get harness_commit)"
  harness_dirty="$(get harness_dirty)"; harness_sha256="$(get harness_sha256)"; reports_dir="$(get reports_dir)"
  companions="$(get companions)"
else
  echo "note: --now: this header reads the current state, not a locked session" >&2
  b="$("$ISOLATE" baseline "$skill_path")" || die "baseline failed: $b"
  snap="$(printf '%s\n' "$b" | sed -n 's/^snapshot: //p')"; [ -z "$snap" ] || rm -f "$snap"
  field() { printf '%s\n' "$b" | sed -n "s/^$1: //p" | head -n 1; }
  skill_id="$(field 'skill id')"; unc="$(field 'uncommitted changes')"; cases_commit="$(field 'cases commit')"; cases_tree="$(field 'cases tree')"
  reports_dir="$(field 'reports dir')"; head_commit="$(git rev-parse HEAD)"
  version="$(sed -n 's/^[[:space:]]*version:[[:space:]]*"\{0,1\}\([^"]*\)"\{0,1\}[[:space:]]*$/\1/p' "$skill_path/SKILL.md" | head -n 1)"
  h_state="$(harness_state)"
  harness="$(printf '%s\n' "$h_state" | sed -n 's/^harness_commit=//p' | head -n 1)"
  harness_dirty="$(printf '%s\n' "$h_state" | sed -n 's/^harness_dirty=//p' | head -n 1)"
  harness_sha256="$(printf '%s\n' "$h_state" | sed -n 's/^harness_sha256=//p' | head -n 1)"
  companions=""
  while IFS= read -r line; do
    case "$line" in
      "companion: "*) c="${line#companion: }"; companions="${companions:+$companions,}$c@$(tree_sha256 "$c")" ;;
      "unresolved: "*) die "the cases' stage.sh names a companion skill that cannot be resolved: ${line#unresolved: }" ;;
    esac
  done < <("$ISOLATE" companions "$skill_path")
fi
[ -n "$cases_tree" ] || die "no cases tree recorded (is the skill inside this repository?)"
[ -n "$reports_dir" ] || die "no reports dir recorded"
echo "- **Skill:** $skill_id, version ${version:-unknown}, commit $head_commit, uncommitted changes: $unc"
echo "- **Cases:** commit $cases_commit, tree $cases_tree"
echo "- **Harness:** commit ${harness:-unknown}, uncommitted changes: ${harness_dirty:-unknown}, sha256 ${harness_sha256:-unknown}"
# The companion skills both arms ran with (session-start.sh froze them): quick mode compares these, not the commit.
[ -z "${companions:-}" ] || echo "- **Companion skills:** $(printf '%s' "$companions" | sed 's/@/ sha256 /g; s/,/, /g')"
echo "- **Date:** $day"
echo "report path: $reports_dir/$day${label:+-$label}.md"
