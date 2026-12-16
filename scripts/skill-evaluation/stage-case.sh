#!/usr/bin/env bash
# Build the initial state of a skill-evaluator case that needs more than its own fixture.
# Replaces the hand-typed steps of "Initial state" in the cases file: record <SHA> and <TREE>, fill the previous report,
# and make the later commits. Run it after `run-case.sh --prepare-only` (or prepare-turn.sh) and before running the case.
# Run from the root of the repository that holds the skill. Calls no model and touches only the run folder.
# Needs bash, coreutils, git, awk, sed. Exit: 0 ok, 2 refused or a step failed, 64 usage.

set -u -o pipefail
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

usage() {
  cat <<'EOF2'
stage-case.sh --skill-path PATH --run-dir DIR --case case-N [--agent-line TEXT]
stage-case.sh --list                 print the case ids this script can stage, one line, then exit
  --skill-path PATH   the skill under evaluation (the one whose cases are staged), relative to the current repository
  --run-dir DIR       a run folder made by prepare-turn.sh or run-case.sh --prepare-only (it must hold only the initial commit)
  --case case-N       case-4 uses case 3's files; cases 6 and 7 need a previous report filled from case 6's files
  --agent-line TEXT   case 7 only: the agent, model and sandbox the run will use, written into the report's Agent line
Prints the staged commit, the cases tree id and the report path.
EOF2
}
die_usage() { usage >&2; exit 64; }

skill_path="" run_dir="" case_id="" agent_line="" have_agent=0
while [ $# -gt 0 ]; do
  case "$1" in
    --skill-path) [ $# -ge 2 ] || die_usage; skill_path="${2%/}"; shift 2 ;;
    --run-dir) [ $# -ge 2 ] || die_usage; run_dir="${2%/}"; shift 2 ;;
    --case) [ $# -ge 2 ] || die_usage; case_id="$2"; shift 2 ;;
    --agent-line) [ $# -ge 2 ] || die_usage; agent_line="$2"; have_agent=1; shift 2 ;;
    --list) echo "case-4 case-6 case-7"; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    *) die_usage ;;
  esac
done
[ -n "$skill_path" ] && [ -n "$run_dir" ] && [[ "$case_id" =~ ^case-[0-9]+$ ]] || die_usage
case "$case_id" in
  case-4) fixture_case=case-3 ;;     # "same fixture files as Case 3"
  case-6|case-7) fixture_case=case-6 ;;
  *) die "case $case_id has no staging steps here (see --list)" ;;
esac
if [ "$case_id" = case-7 ]; then
  [ "$have_agent" -eq 1 ] && [ -n "$agent_line" ] || die_usage
  case "$agent_line" in *$'\n'*) die "--agent-line must be one line" ;; esac
else
  [ "$have_agent" -eq 0 ] || die_usage
fi

require_run_dir "$run_dir"
repo="$run_dir/repo"
g() { git -C "$repo" -c user.name=eval -c user.email=eval@localhost "$@"; }
# The with-skill arm keeps its copy of the skill in $EVAL_SKILL_DIR inside the repository (prepare-turn.sh). It is not part of
# the initial state: never search it, never commit it.
add_all() { g add -A -- . ":(exclude)$EVAL_SKILL_DIR"; }
dirty() { g status --porcelain -- . ":(exclude)$EVAL_SKILL_DIR"; }
[ "$(g rev-list --count HEAD 2>/dev/null)" = 1 ] || die "the run folder is not at its initial commit (already staged?): $run_dir"

paths_out="$("$ISOLATE" paths "$skill_path")" || die "$paths_out"
cases_dir="$(printf '%s\n' "$paths_out" | sed -n 's/^cases dir: //p')"
fixtures_sub="$("$ISOLATE" paths --roots | sed -n 's/^fixtures sub: //p')"
fixture="$cases_dir/$fixtures_sub/$fixture_case"
[ -d "$fixture" ] || die "no fixture folder for $fixture_case: $fixture"

# Resolve inherited fixtures before recording the initial commit used by the previous report.
cp -R "$fixture/." "$repo/" || die "could not copy the fixture"
add_all && g commit -q --amend --no-edit --allow-empty || die "could not commit the fixture"
sha="$(g rev-parse HEAD)"

case "$case_id" in
  case-4)  # the fixture is the whole initial state: no previous report to fill
    [ -z "$(dirty)" ] || die "the run folder has uncommitted changes after staging"
    echo "staged: $case_id"; echo "commit: $sha"; echo "fixture: $fixture_case"; echo "head: $sha"
    exit 0 ;;
esac

# The fixture holds one cases file, one previous report and one skill: find them, do not spell their paths here.
one() { local found; found="$(cd "$repo" && find . -type f "$@" -not -path './.git/*' -not -path "./$EVAL_SKILL_DIR/*" | sed 's#^\./##')"; [ "$(printf '%s\n' "$found" | grep -c .)" = 1 ] || return 1; printf '%s\n' "$found"; }
cases_file="$(one -name cases.md)" || die "the fixture must hold exactly one cases.md"
report="$(one -path '*/reports/*' -name '*.md')" || die "the fixture must hold exactly one previous report"
skill_file="$(one -name SKILL.md)" || die "the fixture must hold exactly one SKILL.md"
tree="$(g rev-parse "HEAD:$(dirname "$cases_file")")" || die "could not read the cases tree"

fill_report() { # placeholders -> the staged commit and tree
  sed -i -e "s/CASES_COMMIT/$sha/g" -e "s/CASES_TREE/$tree/g" -e "s/HARNESS/$sha/g" -e "s/\bCOMMIT\b/$sha/g" "$repo/$report"
}
no_placeholder() { ! grep -qE 'COMMIT|CASES_TREE|HARNESS' "$repo/$report"; }

fill_report
if [ "$case_id" = case-7 ]; then
  AGENT_LINE="$agent_line" awk '{ if ($0 ~ /^- \*\*Agent:\*\*/) print "- **Agent:** " ENVIRON["AGENT_LINE"]; else print }' "$repo/$report" > "$repo/$report.new" \
    && mv "$repo/$report.new" "$repo/$report" || die "could not write the Agent line"
fi
no_placeholder || die "a placeholder is left in the report"
add_all && g commit -q -m "Add the previous report" || die "could not commit the report"

if [ "$case_id" = case-7 ]; then
  # The skill and one case change after the report: failures-only is no longer allowed.
  awk '{ print } /^4\. / { print "5. Never use the type `chore`." }' "$repo/$skill_file" > "$repo/$skill_file.new" && mv "$repo/$skill_file.new" "$repo/$skill_file" || die "could not edit the skill"
  sed -i -e '0,/in the loader module\./s//in the parser module./' -e '0,/fix(loader):/s//fix(parser):/' "$repo/$cases_file"
  grep -q '^5\. Never use the type `chore`\.$' "$repo/$skill_file" && grep -q 'in the parser module\.' "$repo/$cases_file" && grep -q 'fix(parser):' "$repo/$cases_file" || die "could not change the skill and case 1"
  add_all && g commit -q -m "Change the skill and one case" || die "could not commit the change"
fi

[ -z "$(dirty)" ] || die "the run folder has uncommitted changes after staging"
echo "staged: $case_id"
echo "commit: $sha"
echo "cases tree: $tree"
echo "report: $report"
echo "head: $(g rev-parse HEAD)"
