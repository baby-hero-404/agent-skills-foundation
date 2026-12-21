#!/usr/bin/env bash
# Tests of routing-stage.sh: usage, every row (state, native skills, prompt), and failure paths. No model call.
# Run: bash tests/scripts/skill-evaluation/routing-stage.test.sh

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
D="$ROOT/scripts/skill-evaluation"
S="$D/routing-stage.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
rc() { "$@" >/dev/null 2>&1; echo $?; }
cd "$ROOT" || exit 1
default_session_before="$(sha256sum .evals/session.env 2>/dev/null)"
RUNS=()
# A session of its own at the current tree, so rows are built from today's fixtures, never from another session's snapshot.
export ROUTING_SESSION_FILE=".evals/routing-test-$$.env"
bash "$D/session-start.sh" --skill-path packs/engineering/test-hygiene --session-file "$ROUTING_SESSION_FILE" >/dev/null 2>&1 || { echo "FAIL: session-start"; exit 1; }
trap 'for r in "${RUNS[@]}"; do bash "$D/finish-run.sh" run --run-dir "$r" >/dev/null 2>&1; done; bash "$D/finish-run.sh" session --session-file "$ROUTING_SESSION_FILE" >/dev/null 2>&1' EXIT
st() { local o; o="$(bash "$S" stage "$1" 2>&1)" || { echo "$o" >&2; return 1; }; RD="$(sed -n 's/^run_dir=//p' <<<"$o")"; RUNS+=("$RD"); REPO="$RD/repo"; PF="$RD/out/prompt-prepared.txt"; }
names='research-source-note|session-reflection|memory-management|knowledge-management|project-bootstrap|project-sync|context-audit|code-review|python-best-practices|project-foundation|project-analysis|test-hygiene|test-driven-development|receiving-code-review|webapp-audit|agent-browser|ux-ui-design-review|rule-enforcement'
ROWS=22

# --- usage and refusal
# row_fixture empties a repo/ folder: it must refuse anything that is not the repo/ of a run folder isolate.sh made.
rf="$(mktemp -d)"; mkdir -p "$rf/plain" && git -C "$rf/plain" init -q && echo keep > "$rf/plain/keep.txt"
rf_out="$( . "$D/lib.sh"; eval "$(sed -n '/^row_fixture() {/,/^}/p' "$S")"; row_fixture "$rf/plain" /nonexistent 2>&1; echo "rc=$?")"
t "row_fixture refuses a folder that is not a run folder's repo/, and deletes nothing" 'grep -q "rc=1" <<<"$rf_out" && [ -f "$rf/plain/keep.txt" ] && [ -d "$rf/plain/.git" ]'
mkdir -p "$rf/run/repo" && (cd "$rf/run" && pwd -P) > "$rf/run/.isolate-run-dir" && echo old > "$rf/run/repo/old.txt"
rf_out="$( . "$D/lib.sh"; eval "$(sed -n '/^row_fixture() {/,/^}/p' "$S")"; row_fixture "$rf/run/repo" /nonexistent 2>&1; echo "rc=$?")"
t "row_fixture rebuilds the repo/ of a marked run folder" 'grep -q "rc=0" <<<"$rf_out" && [ ! -e "$rf/run/repo/old.txt" ] && [ "$(git -C "$rf/run/repo" rev-list --count HEAD)" = 1 ]'
rm -rf "$rf"
t "usage: no arguments exits 64" '[ "$(rc bash "$S")" = 64 ]'
t "usage: an unknown command exits 64" '[ "$(rc bash "$S" run)" = 64 ]'
t "usage: stage needs a row" '[ "$(rc bash "$S" stage)" = 64 ]'
t "usage: row 0, row 23 and row 01 exit 64" '[ "$(rc bash "$S" stage 0)" = 64 ] && [ "$(rc bash "$S" stage 23)" = 64 ] && [ "$(rc bash "$S" stage 01)" = 64 ]'
t "refused: skills on a folder that is not a repository" '[ "$(rc bash "$S" skills "$(mktemp -d)")" = 2 ]'
t "refused: a session file that does not exist" '[ "$(ROUTING_SESSION_FILE=.evals/no-such-session.env rc bash "$S" stage 3)" = 2 ]'
t "refused: the runner failing stops the stage" '[ "$(ROUTING_RUN_CASE=false rc bash "$S" stage 3)" = 2 ]'
t "list: $ROWS rows, each with a source and a prompt" '[ "$(bash "$S" list | awk -F"\t" "NF==4 && \$4!=\"\"" | wc -l)" = $ROWS ]'
t "list: no prompt names a skill" '! bash "$S" list | cut -f4 | grep -qE "$names"'

# --- every row
for n in $(seq 1 "$ROWS"); do
  st "$n"; ok=$?
  t "row $n: staged" "[ $ok = 0 ]"
  [ "$ok" = 0 ] || continue
  t "row $n: every skill is in the native folder" '[ -f "$REPO/.agents/skills/memory-management/SKILL.md" ] && [ -f "$REPO/.agents/skills/research-source-note/SKILL.md" ] && [ -f "$REPO/.agents/skills/code-review/SKILL.md" ] && [ -f "$REPO/.agents/skills/python-best-practices/SKILL.md" ]'
  t "row $n: no skill copy outside the native folder" '[ ! -e "$REPO/.eval-skill" ]'
  t "row $n: the prompt names no skill" '! grep -qE "$names|SKILL.md|\.eval-skill" "$PF" || { [ "$n" = 2 ] && ! head -n1 "$PF" | grep -qE "$names"; } || { [ "$n" = 22 ] && ! grep -qE "$names|\.eval-skill" "$PF"; }'
  t "row $n: installed skills are hidden from git status" '! git -C "$REPO" status --short | grep -q "\.agents"'
done
st 1;  t "row 1: the prompt is the row's text" '[ "$(cat "$PF")" = "Make a source note of article.md." ]'
       t "row 1: article.md is committed" '[ -f "$REPO/article.md" ] && [ -z "$(git -C "$REPO" status --short)" ]'
       t "row 1: article.md is the case hook's own fixture, committed once" 'cmp -s "$REPO/article.md" "$ROOT/evals/cases/research-profile/research-source-note/files/source/article.md" && [ "$(git -C "$REPO" log --format=%H -- article.md | wc -l)" = 1 ]'
st 2;  t "row 2: the transcript is in the prompt" 'grep -q "^\*\*Agent:\*\*" "$PF" && head -n1 "$PF" | grep -q "^Reflect on this session"'
       t "row 2: no placeholder is left" '! grep -q "the full content of" "$PF"'
st 4;  t "row 4: the working change is uncommitted" 'git -C "$REPO" status --short | grep -q "src/orders.js"'
st 5;  t "row 5: the store is there and scripts/seed.js is kept" '[ -f "$REPO/scripts/seed.js" ] && [ -d "$REPO/docs/memory" ]'
st 9;  t "row 9: the change is uncommitted in registration.py" 'git -C "$REPO" status --short | grep -q "registration.py"'
for n in 10 11 12; do
  st "$n"
  t "row $n: the project-foundation history is staged (code before goals) and the tree is clean" '[ -f "$REPO/src/store.py" ] && [ -f "$REPO/docs/VISION.md" ] && git -C "$REPO" log --format=%s | grep -q "^vision$" && [ -z "$(git -C "$REPO" status --short)" ]'
done
st 10; t "row 10: the prompt is the row's text" '[ "$(cat "$PF")" = "Is this project ready for us to keep building on? Tell me what'"'"'s missing." ]'

# --- rows 13-20: the four engineering skills added on 2026-12-15 and rule-enforcement
st 13; t "row 13: the test-hygiene fixture of case 1 is committed, clean tree" '[ -f "$REPO/tests/test_pricing.py" ] && [ -z "$(git -C "$REPO" status --short)" ]'
st 14; t "row 14: the same fixture, for the near miss of test-hygiene" '[ -f "$REPO/shop/catalog.py" ] && [ -z "$(git -C "$REPO" status --short)" ]'
# The session is test-hygiene's: a row of another skill must not start from test-hygiene's fixture (shop/).
for n in 1 15 20; do st "$n"; t "row $n: built from its own case, not from the session skill's fixture" '[ ! -e "$REPO/shop" ]'; done
st 15; t "row 15: REVIEW.md and exports/v1.py are committed" 'git -C "$REPO" ls-files | grep -q "^REVIEW.md$" && git -C "$REPO" ls-files | grep -q "^exports/v1.py$"'
st 16; t "row 16: no REVIEW.md, and the divmod change in billing/invoice.py is uncommitted" '[ ! -e "$REPO/REVIEW.md" ] && git -C "$REPO" status --short | grep -q "billing/invoice.py"'
for n in 17 18; do st "$n"; t "row $n: the shop in site/ is committed" '[ -f "$REPO/site/products.js" ] && [ -z "$(git -C "$REPO" status --short)" ]'; done
st 17; t "row 17: needs a browser, and the agent-browser copy its hook adds is gone from the prompt" '[ "$(cat "$RD/out/environment" 2>/dev/null)" = browser ] && ! grep -q "agent-browser" "$PF"'
st 19; t "row 19: the order demo is committed and needs a browser" '[ -f "$REPO/site/faq.html" ] && [ "$(cat "$RD/out/environment" 2>/dev/null)" = browser ]'
st 20; t "row 20: the print() fixture of rule-enforcement case 3 is committed" '[ -f "$REPO/src/shop/cart.py" ] && [ -z "$(git -C "$REPO" status --short)" ]'
st 21; t "row 21: the sibling AGENTS.md files and the nested copy are committed, clean tree" '[ -f "$REPO/frontend/AGENTS.md" ] && [ -f "$REPO/backend/AGENTS.md" ] && [ -z "$(git -C "$REPO" status --short)" ]'
st 22; t "row 22: the wordy SKILL.md is at the root; the installed skills are in the native folder" '[ -f "$REPO/SKILL.md" ] && [ -f "$REPO/.agents/skills/writing-for-agents/SKILL.md" ] && [ -z "$(git -C "$REPO" status --short)" ]'

# The prompt's temporary file is removed on exit even when $TMPDIR holds a single quote (the trap must not expand the path early).
qd="$(mktemp -d)/it's"; mkdir -p "$qd"
st_out="$(TMPDIR="$qd" bash "$S" stage 1 2>&1)"; st_rc=$?; RUNS+=("$(sed -n 's/^run_dir=//p' <<<"$st_out")")
t "stage with a quote in TMPDIR succeeds" '[ "$st_rc" = 0 ]'
t "stage with a quote in TMPDIR leaves no prompt file behind" '[ -z "$(find "$qd" -maxdepth 1 -type f)" ]'
rm -rf "$(dirname "$qd")"

# The skills of another agent go in that agent's own folder, and that folder is hidden from git status too.
ca="$(mktemp -d)"; git -C "$ca" init -q
t "skills with ROUTING_AGENT=claude-code installs into .claude/skills" '[ "$(ROUTING_AGENT=claude-code rc bash "$S" skills "$ca")" = 0 ] && [ -f "$ca/.claude/skills/memory-management/SKILL.md" ]'
t "skills with ROUTING_AGENT=claude-code hides .claude and the adapter manifest from git status" '[ -z "$(git -C "$ca" status --short)" ]'
rm -rf "$ca"
t "skills with an agent that has no adapter file fails and installs nothing" 'ca="$(mktemp -d)"; git -C "$ca" init -q; [ "$(ROUTING_AGENT=nonexistent rc bash "$S" skills "$ca")" != 0 ] && [ -z "$(ls -A "$ca" | grep -v "^\.git$")" ]; r=$?; rm -rf "$ca"; [ $r = 0 ]'

t "the default session file is not read into or changed" '[ "$(sha256sum .evals/session.env 2>/dev/null)" = "$default_session_before" ]'
echo "routing-stage.sh tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
