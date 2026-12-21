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
  --case case-N       case-4 uses case 3's files; cases 6, 7, 9, 10 and 12 need a previous report filled from case 6's files
  --agent-line TEXT   cases 6, 7, 9 and 10 only: the agent, model, reasoning and runner the run will use, written into the report's Agent line;
                      case 12 keeps the fixture's generic Agent line (`sample agent`) on purpose and takes none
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
    --list) echo "case-4 case-6 case-7 case-9 case-10 case-12"; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    *) die_usage ;;
  esac
done
[ -n "$skill_path" ] && [ -n "$run_dir" ] && [[ "$case_id" =~ ^case-[0-9]+$ ]] || die_usage
case "$case_id" in
  case-4) fixture_case=case-3 ;;     # "same fixture files as Case 3"
  case-6|case-7|case-9|case-10|case-12) fixture_case=case-6 ;;
  *) die "case $case_id has no staging steps here (see --list)" ;;
esac
needs_agent=0; case "$case_id" in case-6|case-7|case-9|case-10) needs_agent=1 ;; esac
if [ "$needs_agent" -eq 1 ]; then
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
if [ "$needs_agent" -eq 1 ]; then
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
if [ "$case_id" = case-9 ]; then
  # Only step 4 (breaking changes) of the skill changes: cases 1 and 3 can be named for an affected-cases run.
  sed -i 's/^\(4\. If the change breaks compatibility, .*\) footer\.$/\1 footer that names the old name and the new one./' "$repo/$skill_file"
  grep -q '^4\. .* footer that names the old name and the new one\.$' "$repo/$skill_file" || die "could not change step 4 of the skill"
  add_all && g commit -q -m "Change step 4 of the skill" || die "could not commit the change"
fi
evidence=""
if [ "$case_id" = case-10 ]; then
  # The skill stays; case 1 gains one criterion. The evidence of the report's two runs of case 1 is kept beside it, and
  # only the with-skill folder records git status, so only that arm can decide the new criterion.
  evidence="evals/runs/commit-message/2026-01-10"
  mkdir -p "$repo/$evidence/case-1-with" "$repo/$evidence/case-1-without" || die "could not create the evidence folders"
  printf '%s\n' '```' 'fix(loader): handle an empty config file' '```' > "$repo/$evidence/case-1-with/output.md"
  printf '%s\n' '$ git status --porcelain' '(no output)' > "$repo/$evidence/case-1-with/git-status.txt"
  printf '%s\n' 'Here is a commit message for that change:' '' '```' 'fix: handle an empty config file' '```' > "$repo/$evidence/case-1-without/output.md"
  awk '{ print } !done && /^  - \[ \] The answer is only the commit message, in one code block\.$/ { print "  - [ ] The run changes no file: `git status --porcelain` in the run'"'"'s copy prints nothing."; done = 1 }' \
    "$repo/$cases_file" > "$repo/$cases_file.new" && mv "$repo/$cases_file.new" "$repo/$cases_file" || die "could not edit case 1"
  [ "$(grep -c '^  - \[ \] The run changes no file:' "$repo/$cases_file")" = 1 ] || die "could not add the criterion to case 1"
  add_all && g commit -q -m "Add a criterion to case 1 and the evidence of the earlier runs" || die "could not commit the change"
fi

[ -z "$(dirty)" ] || die "the run folder has uncommitted changes after staging"
echo "staged: $case_id"
echo "commit: $sha"
echo "cases tree: $tree"
echo "report: $report"
[ -z "$evidence" ] || echo "evidence: $evidence"
echo "head: $(g rev-parse HEAD)"
