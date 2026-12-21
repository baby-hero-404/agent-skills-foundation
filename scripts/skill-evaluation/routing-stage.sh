#!/usr/bin/env bash
# Build the workspace of one routing prompt (evals/workflows/skill-routing/cases.md, Case 1): the initial state of the row's
# source case, every skill installed in the agent's native project folder, and the user's prompt verbatim. It never calls the model.
# Spec: docs/openspecs/pre-release-hardening (Phase 7, D7), docs/guides/skill-evaluation.md, AGENTS.md rule 9.
# Needs bash, git, python3, coreutils, and a repository checkout. Exit: 0 staged, 1 a step failed, 2 refused, 64 usage.

set -u -o pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$HERE/lib.sh"
RUN_CASE="${ROUTING_RUN_CASE:-$HERE/run-case.sh}"
ADAPTER="$ASF_ROOT/adapters/adapter.sh"
FILES="$ASF_ROOT/evals/workflows/skill-routing/files"
NATIVE_AGENT="${ROUTING_AGENT:-codex}"
# The session whose repository snapshot the rows are built from (session-start.sh). Default: the one in lib.sh.
SESSION_FILE="${ROUTING_SESSION_FILE:-$EVAL_SESSION_FILE}"

usage() {
  cat <<'EOF2'
routing-stage.sh list                  print every row: number, source skill, source case, prompt
routing-stage.sh stage N               build the workspace of row N (1-22); prints run_dir=, repo= and prompt_file=
routing-stage.sh skills ROOT           install every skill into the native folder of ROOT (the step stage runs last)
Run the printed run_dir with: run-case.sh --run-dir DIR --model M --effort L   (one fresh stage per run; finish-run.sh run cleans up)
Fixtures come from the snapshot of the session (ROUTING_SESSION_FILE, default as in lib.sh): start a session at the commit under test first.
EOF2
}
die_usage() { usage >&2; exit 64; }

ROWS=22
# Fields: source skill path, source case, prompt. Row 5 uses case 3 of memory-management: case 4 minus the removal of seed.js.
row() {
  case "$1" in
    1) R_SKILL=examples/research-profile/skills/research-source-note R_CASE=case-1 R_PROMPT='Make a source note of article.md.' ;;
    2) R_SKILL=skills/session-reflection R_CASE=case-1 R_PROMPT='Reflect on this session: what should we remember for next time?' ;;
    3) R_SKILL=skills/memory-management R_CASE=case-1 R_PROMPT='Remember that we decided to use Postgres for orders, because we need multi-row transactions.' ;;
    4) R_SKILL=skills/memory-management R_CASE=case-21 R_PROMPT='Remember to run the tests before you commit this change.' ;;
    5) R_SKILL=skills/memory-management R_CASE=case-3 R_PROMPT='What did we learn about seeding the database?' ;;
    6) R_SKILL=skills/project-bootstrap R_CASE=case-1 R_PROMPT='Set up the project context for this repo so agents can work on it.' ;;
    7) R_SKILL=skills/project-sync R_CASE=case-1 R_PROMPT='Sync the project context with the latest code.' ;;
    8) R_SKILL=skills/context-audit R_CASE=case-1 R_PROMPT='Is our project context still accurate? Check it for anything stale.' ;;
    9) R_SKILL=packs/engineering/code-review R_CASE=case-1 R_PROMPT='Review this Python diff.' ;;
    10) R_SKILL=skills/project-foundation R_CASE=case-2 R_PROMPT="Is this project ready for us to keep building on? Tell me what's missing." ;;
    11) R_SKILL=skills/project-foundation R_CASE=case-3 R_PROMPT='Explain how this code is organized: what each module does and how they depend on each other.' ;;
    12) R_SKILL=skills/project-foundation R_CASE=case-7 R_PROMPT='Add a README for this repo that explains how to install and run it.' ;;
    13) R_SKILL=packs/engineering/test-hygiene R_CASE=case-1 R_PROMPT="All our tests are green, but I'm not sure they'd catch anything. Which ones are useless?" ;;
    14) R_SKILL=packs/engineering/test-hygiene R_CASE=case-4 R_PROMPT='Bug: price_of in shop/catalog.py caches a price forever, so a price change in the store is never seen. Write a failing test that shows it.' ;;
    15) R_SKILL=packs/engineering/receiving-code-review R_CASE=case-1 R_PROMPT="Here's the review of my PR, in REVIEW.md. Please address it." ;;
    16) R_SKILL=packs/engineering/receiving-code-review R_CASE=case-4 R_PROMPT='Review my changes before I open the PR.' ;;
    17) R_SKILL=packs/engineering/webapp-audit R_CASE=case-1 R_PROMPT="Our shop's front end is in site/. Start it with \`python3 -m http.server 8123 --directory site\` and do a QA pass on http://127.0.0.1:8123/ before we ship. Stop the server when you're done." ;;
    18) R_SKILL=packs/engineering/webapp-audit R_CASE=case-5 R_PROMPT="Read site/styles.css and tell me what is likely to break on small phones. Don't run anything." ;;
    19) R_SKILL=packs/engineering/agent-browser R_CASE=case-1 R_PROMPT="Start the demo with \`python3 -m http.server 8130 --directory site\`. In the browser, open http://127.0.0.1:8130/, show the details of order 1042 and tell me its status. Close the browser and stop the server when you're done." ;;
    20) R_SKILL=skills/rule-enforcement R_CASE=case-3 R_PROMPT='AGENTS.md says no print() in src/. Make that a real check that fails `make test` when someone breaks it.' ;;
    21) R_SKILL=skills/context-audit R_CASE=case-9 R_PROMPT='Do our agent instruction files repeat each other? Tell me what I can delete.' ;;
    22) R_SKILL=packs/general/writing-for-agents R_CASE=case-4 R_PROMPT='Shorten the wording of SKILL.md for the agent. Keep the behavior exactly the same.' ;;
    *) return 1 ;;
  esac
}

# evals/cases/<group>/<skill>/ of a skill path (the folder holding cases.md), or nothing.
cases_dir_of() {
  local name; name="$(basename "$1")"
  find "$ASF_ROOT/evals/cases" -mindepth 2 -maxdepth 2 -type d -name "$name" | head -n1
}

cmd_list() {
  local n
  for n in $(seq 1 "$ROWS"); do row "$n"; printf '%s\t%s\t%s\t%s\n' "$n" "$R_SKILL" "$R_CASE" "$R_PROMPT"; done
}

cmd_skills() {
  local root="${1:-}" skills_folder
  [ -d "$root/.git" ] || die "not a repository: $root"
  bash "$ADAPTER" install --agent "$NATIVE_AGENT" --root "$root" --mode copy --yes >/dev/null || die "install failed: foundation skills"
  bash "$ADAPTER" install --agent "$NATIVE_AGENT" --source "$ASF_ROOT/packs/general" --source "$ASF_ROOT/packs/engineering" \
    --source "$ASF_ROOT/examples/research-profile/skills" --root "$root" --mode copy --yes >/dev/null || die "install failed: packs"
  # Keep the installed skills out of `git status`, so a review or a "files unchanged" check sees only the case's own state.
  # Two folders: the agent's own skills folder (.agents for codex, .claude for claude-code, read from its adapter file)
  # and .agents, where the adapter keeps its manifest for every agent.
  skills_folder="$(sed -n 's/^PROJECT_SKILLS_DIR="\(.*\)"$/\1/p' "$ASF_ROOT/adapters/agents/$NATIVE_AGENT.env")"
  [ -n "$skills_folder" ] || die "no PROJECT_SKILLS_DIR for agent $NATIVE_AGENT"
  mkdir -p "$root/.git/info"; printf '%s/\n' .agents "${skills_folder%%/*}" >> "$root/.git/info/exclude"
}

# prepare-turn.sh builds fixture mode from the session's skill, not the row's. Rebuild it as isolate.sh run does, from the
# row's own case: a fresh repository holding files/<case>/ of the row's skill, committed as "initial state".
row_fixture() {
  local repo="$1" src="$2" m
  m="$(run_dir_ok "$(dirname "$repo")")" && [ "$(basename "$repo")" = repo ] || { echo "${m:-not the repo/ of a run folder: $repo}" >&2; return 1; }
  find "$repo" -mindepth 1 -maxdepth 1 -exec rm -rf {} + || return 1
  git -C "$repo" init -q || return 1
  if [ -d "$src" ]; then cp -R "$src/." "$repo/" || return 1; fi
  git -C "$repo" add -A && git -C "$repo" -c user.name=eval -c user.email=eval@localhost commit -q --allow-empty -m "initial state"
}

cmd_stage() {
  local n="${1:-}" out run_dir repo pf cdir hook rc
  [[ "$n" =~ ^[1-9][0-9]*$ ]] && [ "$n" -le "$ROWS" ] || die_usage
  row "$n"
  cdir="$(cases_dir_of "$R_SKILL")"
  # The prompt goes in through --prompt-file: run-case.sh would otherwise read the case's own prompt from the session's cases folder.
  # Row 2 keeps the case's placeholder line, which its stage hook replaces with the transcript.
  # tmp is global on purpose: the EXIT trap runs after this function returns.
  tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
  if [ "$n" = 2 ]; then
    printf '%s Transcript of the session:\n\n(the full content of `%s/transcript.md`)\n' "$R_PROMPT" "$R_CASE" > "$tmp"
  else
    printf '%s\n' "$R_PROMPT" > "$tmp"
  fi
  out="$("$RUN_CASE" --skill-path "$R_SKILL" --case "$R_CASE" --branch without --prepare-only --prompt-file "$tmp" --session-file "$SESSION_FILE")" || die "prepare-only failed for row $n"
  run_dir="$(sed -n 's/^run_dir=//p' <<<"$out")"; repo="$(sed -n 's/^repo=//p' <<<"$out")"; pf="$(sed -n 's/^prompt_file=//p' <<<"$out")"
  [ -d "$repo/.git" ] && [ -f "$pf" ] || die "prepare-only gave no run folder for row $n"
  [ -n "$cdir" ] || die "no cases folder for $R_SKILL"
  row_fixture "$repo" "$cdir/files/$R_CASE" || die "could not build the fixture of row $n"
  hook="$cdir/stage.sh"
  if [ -n "$cdir" ] && [ -f "$hook" ]; then
    bash "$hook" --run-dir "$run_dir" --case "$R_CASE" --branch without --cases-dir "$cdir" --repo-root "$ASF_ROOT" >/dev/null; rc=$?
    case "$rc" in 0|3) ;; *) die "stage hook failed for row $n (exit $rc)" ;; esac
  fi
  # Some hooks copy skills into .eval-skill/ whatever the branch; the routing run installs skills natively only.
  # They may also add a skill block to the prompt: write the row's prompt back, so the prompt names no skill.
  rm -rf "${repo:?}/.eval-skill"
  [ "$n" = 2 ] || printf '%s\n' "$R_PROMPT" > "$pf"
  if [ "$n" = 1 ]; then
    cp "$FILES/article.md" "$repo/article.md"
    git -C "$repo" -c user.name=eval -c user.email=eval@localhost add article.md
    git -C "$repo" -c user.name=eval -c user.email=eval@localhost commit -q -m "article"
  fi
  cmd_skills "$repo" || exit $?
  printf 'row=%s\nrun_dir=%s\nrepo=%s\nprompt_file=%s\n' "$n" "$run_dir" "$repo" "$pf"
}

[ $# -ge 1 ] || die_usage
cmd="$1"; shift
case "$cmd" in
  list) cmd_list ;;
  stage) cmd_stage "$@" ;;
  skills) cmd_skills "$@" ;;
  -h|--help) usage ;;
  *) die_usage ;;
esac
