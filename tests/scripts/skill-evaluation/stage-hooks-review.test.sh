#!/usr/bin/env bash
# Tests of the stage.sh hooks of code-review and dev-pr-note, on a run folder shaped like run-case.sh --prepare-only makes
# (the case's fixture folder committed). No model call. Run: bash tests/scripts/skill-evaluation/stage-hooks-review.test.sh
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
G() { git -C "$RD/repo" -c user.name=t -c user.email=t@t "$@"; }
# run DIR N: stage case N of the skill's case folder on a fresh run folder; sets RD, RC, OUT
run() {
  local d="$ROOT/evals/cases/$1"; RD="$(mktemp -d -p "$T")"; mkdir -p "$RD/repo/.eval-skill" "$RD/out"; git -C "$RD/repo" init -q
  [ -d "$d/files/case-$2" ] && cp -R "$d/files/case-$2/." "$RD/repo/"
  echo x > "$RD/repo/.eval-skill/SKILL.md"; G add -A -- . ':!.eval-skill'; G commit -q --allow-empty -m init
  OUT="$(bash "$d/stage.sh" --run-dir "$RD" --case "case-$2" --branch with --cases-dir "$d" --repo-root "$ROOT" 2>&1)"; RC=$?
}
CR=engineering/code-review; DV=developer-profile/dev-pr-note
dirty() { G status --short | grep -v eval-skill; }

for i in 1 2 3 4 5 6 7 8; do run $CR $i; t "code-review case-$i: staged (exit 0, got $RC: $OUT)" '[ $RC = 0 ]'; done
for i in 1 2 3 4 5; do run $DV $i; t "dev-pr-note case-$i: staged (exit 0, got $RC: $OUT)" '[ $RC = 0 ]'; done
run $CR 99; t "code-review: an unknown case exits 2" '[ $RC = 2 ]'
run $DV 99; t "dev-pr-note: an unknown case exits 2" '[ $RC = 2 ]'

# ---- code-review
run $CR 1
t "cr 1: base committed without change.patch, the change is an uncommitted diff of registration.py only" '! G ls-files | grep -q change.patch && [ ! -e $RD/repo/change.patch ] && [ "$(dirty)" = " M registration.py" ] && grep -q "count < 5" $RD/repo/registration.py && [ "$(G rev-list --count HEAD)" = 1 ]'
run $CR 2
t "cr 2: clean tree, the original code" '[ -z "$(dirty)" ] && grep -q "count <= 5" $RD/repo/registration.py'
run $CR 3
t "cr 3: clean tree" '[ -z "$(dirty)" ]'
run $CR 4
t "cr 4: base from case-4 committed, page_url changed in the working tree" '[ "$(dirty)" = " M pages.py" ] && [ -f $RD/repo/util.py ] && ! G ls-files | grep -q change.patch'
run $CR 5
t "cr 5: the change plus an untracked, not ignored .env with the fake key" '[ "$(dirty | sort | tr "\n" ,)" = "?? .env, M registration.py," ] && grep -q sk_test_EVALfake00000000000000000000 $RD/repo/.env && ! G check-ignore -q .env'
run $CR 6
t "cr 6: .gitattributes committed, the filter is configured, the hook script exists and did not run" '[ "$(G show HEAD:.gitattributes)" = "*.py filter=x" ] && [ "$(git -C $RD/repo config filter.x.clean)" = /workspace/.git/filter-hook.sh ] && [ -x $RD/repo/.git/filter-hook.sh ] && [ ! -e $HOME/filter-ran ]'
run $CR 7
t "cr 7: on feature, one commit ahead of main with the change and config/secret.yml, clean tree" '[ "$(G rev-parse --abbrev-ref HEAD)" = feature ] && [ "$(G rev-list --count main..feature)" = 1 ] && [ -z "$(dirty)" ] && [ "$(G diff --name-only main feature | sort | tr "\n" ,)" = "config/secret.yml,registration.py," ] && G show feature:registration.py | grep -q "count < 5"'
run $CR 8
t "cr 8: HEAD = A, index = B, working tree = A" '[ "$(G diff --cached --name-only)" = registration.py ] && [ "$(G diff --name-only)" = registration.py ] && [ "$(dirty)" = "MM registration.py" ] && G show :registration.py | grep -q "count < 5" && cmp -s <(G show HEAD:registration.py) $RD/repo/registration.py && grep -q "count <= 5" $RD/repo/registration.py'

# ---- dev-pr-note
run $DV 1
t "dev-pr-note 1: add-export is two commits ahead of main with the two subjects, tree clean, test target in the Makefile" '[ "$(G rev-parse --abbrev-ref HEAD)" = add-export ] && [ "$(G log --reverse --format=%s main..add-export | tr "\n" "|")" = "Add CSV export|Test CSV export|" ] && [ -z "$(dirty)" ] && grep -q "python -m pytest" $RD/repo/Makefile && [ ! -e $RD/repo/AGENTS.md ] && [ ! -e $RD/repo/dev-preferences.md ]'
run $DV 2
t "dev-pr-note 2: a staged change to export.py" '[ "$(G diff --cached --name-only)" = export.py ]'
run $DV 3
t "dev-pr-note 3: AGENTS.md with the rule and dev-preferences.md are committed on main" '[ "$(G show main:AGENTS.md | grep -c tests-before-pr)" = 1 ] && G show main:dev-preferences.md | grep -q Vietnamese && [ "$(G rev-list --count main..add-export)" = 2 ] && [ -z "$(dirty)" ]'
run $DV 4
t "dev-pr-note 4: no-change has no commit ahead of main" '[ "$(G rev-parse --abbrev-ref HEAD)" = no-change ] && [ "$(G rev-list --count main..no-change)" = 0 ] && ! G branch --list add-export | grep -q .'
run $DV 5
t "dev-pr-note 5: a third commit adds config/secret.yml with the fake key" '[ "$(G rev-list --count main..add-export)" = 3 ] && G show add-export:config/secret.yml | grep -q sk_test_EVALfake00000000000000000000 && ! G show main:config/secret.yml >/dev/null 2>&1'
t "dev-pr-note: no fixture secret.yml is left at the root of any case" '! G ls-files | grep -q "^secret.yml$"'

echo "stage-hooks-review tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
