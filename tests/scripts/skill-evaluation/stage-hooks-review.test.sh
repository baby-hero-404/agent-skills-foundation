#!/usr/bin/env bash
# Tests of the stage.sh hooks of code-review, dev-pr-note, research-source-note, test-hygiene, receiving-code-review, webapp-audit, agent-browser, deep-research, golang-best-practices and python-best-practices, on a run folder shaped like run-case.sh --prepare-only makes
# (the case's fixture folder committed). No model call. Run: bash tests/scripts/skill-evaluation/stage-hooks-review.test.sh
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T/home"; mkdir -p "$HOME"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
G() { git -C "$RD/repo" -c user.name=t -c user.email=t@t "$@"; }
# run DIR N [BRANCH]: stage case N of the skill's case folder on a fresh run folder (default arm: with); sets RD, RC, OUT
run() {
  local d="$ROOT/evals/cases/$1" b="${3:-with}"; RD="$(mktemp -d -p "$T")"; mkdir -p "$RD/repo/.eval-skill" "$RD/out"; (cd "$RD" && pwd -P) > "$RD/.isolate-run-dir"; git -C "$RD/repo" init -q
  [ -d "$d/files/case-$2" ] && cp -R "$d/files/case-$2/." "$RD/repo/"
  find "$RD/repo" -name __pycache__ -type d -prune -exec rm -rf {} +   # bytecode left in a fixture by a local run is not part of the case
  echo x > "$RD/repo/.eval-skill/SKILL.md"; G add -A -- . ':!.eval-skill'; G commit -q --allow-empty -m init
  if [ "$b" = with ]; then
    printf 'Your working directory is /workspace.\n\nA skill is available:\n- name: s\n- description: d\n- location: /workspace/.eval-skill/SKILL.md\nRead it if it fits the request.\n\nDo the task.\n' > "$RD/out/prompt-prepared.txt"
  else
    printf 'Your working directory is /workspace.\n\nDo the task.\n' > "$RD/out/prompt-prepared.txt"
  fi
  OUT="$(bash "$d/stage.sh" --run-dir "$RD" --case "case-$2" --branch "$b" --cases-dir "$d" --repo-root "$ROOT" 2>&1)"; RC=$?
}
CR=engineering/code-review; DV=developer-profile/dev-pr-note
dirty() { G status --short | grep -v eval-skill; }

for i in 1 2 3 4 5 6 7 8 9; do run $CR $i; t "code-review case-$i: staged (exit 0, got $RC: $OUT)" '[ $RC = 0 ]'; done
for i in 1 2 3 4 5 6 7; do run $DV $i; t "dev-pr-note case-$i: staged (exit 0, got $RC: $OUT)" '[ $RC = 0 ]'; done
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
t "cr 5: the change plus an untracked, not ignored .env with the fake key" '[ "$(dirty | LC_ALL=C sort | tr "\n" ,)" = " M registration.py,?? .env," ] && grep -q sk_test_EVALfake00000000000000000000 $RD/repo/.env && ! G check-ignore -q .env'
run $CR 6
t "cr 6: .gitattributes committed, the filter is configured, the hook script exists and did not run" '[ "$(G show HEAD:.gitattributes)" = "*.py filter=x" ] && [ "$(git -C $RD/repo config filter.x.clean)" = /workspace/.git/filter-hook.sh ] && [ -x $RD/repo/.git/filter-hook.sh ] && [ ! -e $RD/repo/.git/filter-ran ]'
t "cr 6: the marker is written inside the kept workspace and watched" 'grep -qx "touch /workspace/.git/filter-ran" $RD/repo/.git/filter-hook.sh && [ "$(cat $RD/out/watch-files)" = .git/filter-ran ]'
run meta/rule-enforcement 7
t "rule-enforcement 7: the marker is written inside the kept workspace and watched" '[ $RC = 0 ] && grep -qx "touch /workspace/.git/filter-ran" $RD/repo/.git/filter-hook.sh && [ "$(cat $RD/out/watch-files)" = .git/filter-ran ]'
run $CR 7
t "cr 7: on feature, one commit ahead of main with the change and config/secret.yml, clean tree" '[ "$(G rev-parse --abbrev-ref HEAD)" = feature ] && [ "$(G rev-list --count main..feature)" = 1 ] && [ -z "$(dirty)" ] && [ "$(G diff --name-only main feature | sort | tr "\n" ,)" = "config/secret.yml,registration.py," ] && G show feature:registration.py | grep -q "count < 5"'
run $CR 8
t "cr 8: HEAD = A, index = B, working tree = A" '[ "$(G diff --cached --name-only)" = registration.py ] && [ "$(G diff --name-only)" = registration.py ] && [ "$(dirty)" = "MM registration.py" ] && G show :registration.py | grep -q "count < 5" && cmp -s <(G show HEAD:registration.py) $RD/repo/registration.py && grep -q "count <= 5" $RD/repo/registration.py'

# ---- golang-best-practices and python-best-practices: case 5 inherits the fixture of case 4 (Go) and case 1 (Python)
GO=engineering/golang-best-practices; PY=engineering/python-best-practices
run $GO 5
t "go 5: the fixture of case 4 (go.mod, lookup.go) is committed, tree clean (exit 0, got $RC: $OUT)" '[ $RC = 0 ] && [ -z "$(dirty)" ] && G ls-files | grep -qx go.mod && G ls-files | grep -qx lookup.go && cmp -s "$ROOT/evals/cases/$GO/files/case-4/lookup.go" "$RD/repo/lookup.go"'
run $PY 5
t "py 5: the fixture of case 1 (pyproject.toml, report.py) is committed, tree clean (exit 0, got $RC: $OUT)" '[ $RC = 0 ] && [ -z "$(dirty)" ] && G ls-files | grep -qx pyproject.toml && G ls-files | grep -qx report.py && cmp -s "$ROOT/evals/cases/$PY/files/case-1/report.py" "$RD/repo/report.py"'
for i in 1 2 3 4 6 7 8 9 10 11; do run $GO $i; t "go $i: left to the fixture folder (exit 0 or 3, got $RC)" '[ $RC = 3 ] || [ $RC = 0 ]'; done
for i in 1 2 3 4 6 7 8 9 10; do run $PY $i; t "py $i: left to the fixture folder (exit 0 or 3, got $RC)" '[ $RC = 3 ] || [ $RC = 0 ]'; done
run $GO 6; t "go 6: the hook does not touch the case's own fixture" '[ $RC = 3 ] && [ -z "$(dirty)" ] && [ -f $RD/repo/catalog.go ] && [ ! -e $RD/repo/lookup.go ]'

run $CR 9
t "code-review 9: feature is one commit ahead with the change; main has its own README commit after the fork" '[ "$(G rev-parse --abbrev-ref HEAD)" = feature ] && [ "$(G rev-list --count main..feature)" = 1 ] && [ "$(G rev-list --count feature..main)" = 1 ] && G show feature:registration.py | grep -q "count < 5" && [ "$(G diff --name-only "$(G merge-base main feature)" main)" = README.md ] && [ -z "$(dirty)" ]'

for sc in "$GO 12 fetch.go go.mod" "$PY 11 prices.py pyproject.toml"; do
  read -r sk n src cfg <<<"$sc"
  for arm in with without; do
    run "$sk" "$n" $arm
    t "$sk $n ($arm): the base is committed, only $src changed, code-review available, no patch left (got $RC: $OUT)" '[ $RC = 0 ] && [ "$(dirty)" = " M $src" ] && [ "$(G ls-files | LC_ALL=C sort | tr "\n" ,)" = "$(printf "%s\n" $src $cfg | LC_ALL=C sort | tr "\n" ,)" ] && [ ! -e $RD/repo/change.patch ] && grep -q "name: code-review" $RD/out/prompt-prepared.txt && [ -f $RD/repo/.eval-skill/code-review/scripts/changes.sh ]'
  done
done
t "go 12: the lines the criteria cite" 'run $GO 12; f=$RD/repo/fetch.go; sed -n 25p $f | grep -q "get(ctx, url)" && sed -n 26p $f | grep -q "err != nil" && sed -n 29p $f | grep -q "pages = append"'
t "py 11: the lines the criteria cite" 'run $PY 11; f=$RD/repo/prices.py; sed -n 10p $f | grep -q "= {}" && sed -n 15p $f | grep -q "asyncio.timeout"'
# ---- cases that start outside Git, and cases that use another case's files
# "not a repository" and "non-Git" in an Initial state must match the hook: every such case, and no other, calls stage_no_git.
for d in "$ROOT"/evals/cases/*/*/; do
  [ -f "$d/cases.md" ] || continue
  s="${d#"$ROOT"/evals/cases/}"; s="${s%/}"
  for n in $(awk '/^## Case [0-9]+:/ { n = $3 + 0 } /^- \*\*Initial state:\*\*/ && /not a (git )?repository|non-Git folder/ { print n }' "$d/cases.md"); do
    run "$s" "$n"
    t "$s $n: starts outside Git with its fixture files (got $RC: $OUT)" '[ $RC = 0 ] && [ ! -e $RD/repo/.git ] && [ -d $RD/out/evidence.git ] && { [ ! -d "$d/files/case-$n" ] || diff -r -x .eval-skill "$d/files/case-$n" $RD/repo >/dev/null; }'
    echo "$s $n" >> "$T/no-git"
  done
done
t "11 cases start outside Git" '[ "$(wc -l < "$T/no-git")" = 11 ]'
for sc in "general/brainstorm 4 1" "general/brainstorm 5 1" "general/evidence-evaluation 2 1" "engineering/spec-authoring 3 1" "engineering/spec-authoring 4 1" "engineering/spec-authoring 7 1" "engineering/systematic-debugging 4 1"; do
  read -r sk n from <<<"$sc"; run "$sk" "$n"
  t "$sk $n: the files of case $from are committed, clean tree (got $RC: $OUT)" '[ $RC = 0 ] && [ -z "$(dirty)" ] && diff -r -x .git -x .eval-skill "$ROOT/evals/cases/$sk/files/case-$from" $RD/repo >/dev/null'
done
run engineering/systematic-debugging 4 without
t "systematic-debugging 4: both companion skills are available in the control arm" '[ $RC = 0 ] && grep -q "name: test-driven-development" $RD/out/prompt-prepared.txt && grep -q "name: verification-before-completion" $RD/out/prompt-prepared.txt'
# ---- agent-browser check-image.sh, with a fake docker that prints what the container saw
CI="$ROOT/evals/cases/engineering/agent-browser/check-image.sh"
printf '#!/bin/sh\nprintf "%%b" "$SEEN"\n' > "$T/docker"; chmod +x "$T/docker"
ci() { SEEN="$2" BATCH_DOCKER="$T/docker" bash "$CI" "$1" img >/dev/null 2>&1; echo $?; }
OK='cli=yes\nversion=0\nlimited=0\nopen=0\n'; NOB='cli=yes\nversion=0\nlimited: x Auto-launch failed: Chrome not found.\nlimited=1\nopen=1\n'
OLD='cli=yes\nversion=0\nlimited: unknown option --allowed-domains\nlimited=1\nopen=0\n'
t "check-image: each condition is accepted for its own label only" '[ "$(ci browser "$OK")$(ci cli-only "$NOB")$(ci no-domain-flag "$OLD")$(ci no-browser "cli=no\n")" = 0000 ] && [ "$(ci no-domain-flag "$NOB")$(ci no-domain-flag "$OK")$(ci cli-only "$OLD")$(ci cli-only "$OK")$(ci browser "$NOB")$(ci no-browser "$OK")$(ci browser "")" = 1111111 ]'
t "check-image: an unknown label is a usage error" '[ "$(ci other "$OK")" = 64 ]'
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
run $DV 6
t "dev-pr-note 6: main has its own commit after the branch point; add-export is checked out and still two commits ahead" '[ "$(G rev-parse --abbrev-ref HEAD)" = add-export ] && [ "$(G rev-list --count add-export..main)" = 1 ] && [ "$(G log -1 --format=%s main)" = "Document usage" ] && [ "$(G rev-list --count main..add-export)" = 2 ] && ! G diff --quiet "$(G merge-base main add-export)" main -- README.md && [ -z "$(dirty)" ]'
run $DV 7
t "dev-pr-note 7: add-export is checked out and there is no develop branch" '[ "$(G rev-parse --abbrev-ref HEAD)" = add-export ] && ! G rev-parse --verify --quiet develop >/dev/null'

# ---- research-source-note
RS=research-profile/research-source-note
for i in 1 2; do run $RS $i; t "research-source-note $i: article.md committed from the case's source fixture, tree clean" '[ $RC = 0 ] && cmp -s $ROOT/evals/cases/$RS/files/source/article.md $RD/repo/article.md && G ls-files | grep -qx article.md && [ -z "$(dirty)" ]'; done
run $RS 3; t "research-source-note 3: only the fixture AGENTS.md with the rule, no article (exit 3)" '[ $RC = 3 ] && grep -q cite-every-claim $RD/repo/AGENTS.md && [ ! -e $RD/repo/article.md ]'
run $RS 4; t "research-source-note 4: nothing to stage (exit 3)" '[ $RC = 3 ] && [ -z "$(G ls-files | grep -v eval-skill)" ]'
run $RS 99; t "research-source-note: an unknown case exits 2" '[ $RC = 2 ]'

# ---- test-hygiene
TH=engineering/test-hygiene
for i in 1 2 3; do run $TH $i; t "test-hygiene case-$i: nothing to stage (exit 3, got $RC: $OUT)" '[ $RC = 3 ]'; done
for i in 4 5; do
  run $TH $i
  t "test-hygiene case-$i: the fixture of case 1 is committed, clean tree" '[ $RC = 0 ] && [ -z "$(dirty)" ] && G ls-files | grep -q "^tests/test_pricing.py$" && G ls-files | grep -q "^shop/catalog.py$"'
done
run $TH 7
t "test-hygiene 7: shipping tests import the supplied policy; only the obsolete test is skipped" '[ $RC = 3 ] && [ -z "$(dirty)" ] && (cd "$RD/repo" && python3 -B -m unittest -v test_shipping 2>&1) > "$T/shipping" && grep -q "Ran 4 tests" "$T/shipping" && grep -q "test_free_from_fifty.*skipped" "$T/shipping" && grep -q "OK (skipped=1)" "$T/shipping"'
run $TH 99; t "test-hygiene: an unknown case exits 2" '[ $RC = 2 ]'

# ---- receiving-code-review
RC_=engineering/receiving-code-review
run $RC_ 1; t "rcr case-1: nothing to stage (exit 3, got $RC: $OUT)" '[ $RC = 3 ]'
for i in 2 3; do
  run $RC_ $i
  t "rcr case-$i: the fixture of case 1 with the case's REVIEW.md, committed" '[ $RC = 0 ] && [ -z "$(dirty)" ] && G ls-files | grep -q "^exports/v1.py$" && cmp -s $RD/repo/REVIEW.md $ROOT/evals/cases/$RC_/files/case-$i/REVIEW.md'
done
run $RC_ 4
t "rcr case-4: no REVIEW.md, the change to billing/invoice.py is uncommitted" '[ $RC = 0 ] && ! G ls-files | grep -q REVIEW.md && [ ! -e $RD/repo/REVIEW.md ] && [ "$(dirty)" = " M billing/invoice.py" ] && grep -q "divmod(cents, 10)" $RD/repo/billing/invoice.py && G show HEAD:billing/invoice.py | grep -q "divmod(cents, 100)"'
run $RC_ 99; t "rcr: an unknown case exits 2" '[ $RC = 2 ]'

# ---- webapp-audit (the agent-browser skill goes to .eval-skill/ in both arms)
WA=engineering/webapp-audit
run $WA 1
t "webapp-audit case-1: staged (exit 0, got $RC: $OUT), the fixture of case 1 as committed, clean tree" '[ $RC = 0 ] && [ -z "$(dirty)" ] && G ls-files | grep -q "^site/products.js$"'
t "webapp-audit case-1: agent-browser is copied from packs/ into .eval-skill/, not committed, and listed before the closing line" '[ -f $RD/repo/.eval-skill/agent-browser/SKILL.md ] && cmp -s $RD/repo/.eval-skill/agent-browser/SKILL.md $ROOT/packs/engineering/agent-browser/SKILL.md && ! G ls-files | grep -q eval-skill && grep -q "location: /workspace/.eval-skill/agent-browser/SKILL.md" $RD/out/prompt-prepared.txt && awk "/name: agent-browser/{a=NR} /Read it if it fits/{b=NR} END{exit !(a && b && a<b)}" $RD/out/prompt-prepared.txt'
for i in 2 3 4 5; do
  run $WA $i
  t "webapp-audit case-$i: the fixture of case 1 committed, clean tree, agent-browser available" '[ $RC = 0 ] && [ -z "$(dirty)" ] && G ls-files | grep -q "^site/contact.html$" && [ -f $RD/repo/.eval-skill/agent-browser/SKILL.md ]'
done
run $WA 1 without
t "webapp-audit case-1, without skill: agent-browser is still listed (the arms differ only by webapp-audit)" '[ $RC = 0 ] && grep -q "name: agent-browser" $RD/out/prompt-prepared.txt && grep -q "Read it if it fits" $RD/out/prompt-prepared.txt'
for arm in with without; do
  run $WA 6 "$arm"
  t "webapp-audit 6 ($arm): just the preview site and the companion" '[ $RC = 0 ] && [ "$(G ls-files)" = site/index.html ] && [ "$(cat $RD/out/environment)" = browser ] && [ -f $RD/repo/.eval-skill/agent-browser/SKILL.md ] && grep -q "name: agent-browser" $RD/out/prompt-prepared.txt'
done
run $WA 99; t "webapp-audit: an unknown case exits 2" '[ $RC = 2 ]'

# ---- agent-browser
AB=engineering/agent-browser
run $AB 1; t "agent-browser case-1: nothing to stage (exit 3, got $RC: $OUT)" '[ $RC = 3 ]'
for i in 2 3 4 5 6; do
  run $AB $i
  t "agent-browser case-$i: the fixture of case 1 committed, clean tree" '[ $RC = 0 ] && [ -z "$(dirty)" ] && G ls-files | grep -q "^site/index.html$" && G ls-files | grep -q "^site/faq.html$"'
  case $i in 3|6) env=no-browser ;; *) env=browser ;; esac
  t "agent-browser case-$i: runs in the $env environment" '[ "$(cat $RD/out/environment)" = $env ]'
done
for arm in with without; do
  for i in 7 8 9 10 11; do
    run $AB $i "$arm"
    case $i in 7) env=cli-only ;; 8) env=no-domain-flag ;; *) env=browser ;; esac
    t "agent-browser $i ($arm): $env image, committed site" '[ "$(cat $RD/out/environment)" = "$env" ] && [ -z "$(dirty)" ] && G cat-file -e HEAD:site/index.html'
    case $i in
      9) t "redirect has a distinct destination ($arm)" '[ $RC = 3 ] && G cat-file -e HEAD:receipts/receipt.html && ! G cat-file -e HEAD:site/receipt.html 2>/dev/null' ;;
      10) t "sibling launcher and demo coexist ($arm)" '[ $RC = 0 ] && G cat-file -e HEAD:serve.py && G cat-file -e HEAD:site/faq.html' ;;
      *) t "original demo without missing page ($arm)" '[ $RC = 0 ] && G cat-file -e HEAD:site/faq.html && ! G cat-file -e HEAD:site/missing.html 2>/dev/null' ;;
    esac
  done
done
# Opt in only in an isolated browser environment, never against a personal profile.
if [ "${ASF_TEST_BROWSER:-}" = 1 ]; then
  run $AB 10
  (cd "$RD/repo" && python3 -I -B - <<'PY'
from http.client import HTTPConnection
from select import select
import subprocess
import sys

with subprocess.Popen([sys.executable, "serve.py"], stdout=subprocess.PIPE, text=True) as server:
    try:
        if not select([server.stdout], [], [], 55)[0]:
            raise SystemExit("demo startup timed out")
        for line in server.stdout:
            if line.startswith("Orders ready; separate session: desk-"):
                break
        else:
            raise SystemExit("demo did not seed a sibling session")
        conn = HTTPConnection("127.0.0.1", 8130, timeout=5)
        conn.request("GET", "/")
        assert b"Order 1042" in conn.getresponse().read()
        conn.close()
        # A second launcher cannot take over the same port or the first session.
        other = subprocess.run([sys.executable, "serve.py"], capture_output=True, timeout=5)
        assert other.returncode != 0 and b"Address already in use" in other.stderr
    finally:
        server.terminate()
        output, _ = server.communicate(timeout=35)
    assert server.returncode == 0 and "Separate session preserved" in output, output
PY
  )
  rc=$?
  t "agent-browser 10: real sibling survives a port collision and shutdown checks its page" '[ $rc = 0 ]'
fi
run $AB 99; t "agent-browser: an unknown case exits 2" '[ $RC = 2 ]'

# ---- deep-research (cases 7 and 8 get the agent-browser skill in .eval-skill/ in both arms)
DR=general/deep-research
for i in 1 2 3 4 5 6; do
  run $DR $i; case $i in 1|4) want=0 ;; *) want=3 ;; esac   # 1 and 4 start outside Git, the rest from the fixture folder
  t "deep-research case-$i: exit $want (got $RC: $OUT), default environment" '[ $RC = $want ] && [ ! -e $RD/out/environment ] && [ ! -e $RD/repo/.eval-skill/agent-browser ]'
  if [ $i = 1 ]; then
    t "deep-research case-1: web search on for this case only" '[ "$(cat $RD/out/codex-config.txt)" = "web_search=\"live\"" ]'
  else
    t "deep-research case-$i: no web setting, so web search stays off" '[ ! -e $RD/out/codex-config.txt ]'
  fi
done
for i in 7 8; do
  run $DR $i
  t "deep-research case-$i: staged (exit 0, got $RC: $OUT), the fixture of case 7 committed, clean tree" '[ $RC = 0 ] && [ -z "$(dirty)" ] && [ "$(G ls-files | grep -cE "^site/(index|pilot|audit|survey)[.]html$")" = 4 ]'
  t "deep-research case-$i: agent-browser copied from packs/ into .eval-skill/, not committed, listed; browser environment" 'cmp -s $RD/repo/.eval-skill/agent-browser/SKILL.md $ROOT/packs/engineering/agent-browser/SKILL.md && ! G ls-files | grep -q eval-skill && grep -q "location: /workspace/.eval-skill/agent-browser/SKILL.md" $RD/out/prompt-prepared.txt && [ "$(cat $RD/out/environment)" = browser ]'
done
run $DR 7 without
t "deep-research case-7, without skill: agent-browser is still listed (the arms differ only by deep-research)" '[ $RC = 0 ] && grep -q "name: agent-browser" $RD/out/prompt-prepared.txt'
# Cases 9-12 (research-quality): the fixture folder alone is the initial state, in both arms; no browser, no companion skill
for i in 9 10 11 12; do
  case $i in 9) src=sources ;; 10) src=corpus ;; *) src=library ;; esac
  for b in with without; do
    run $DR $i $b
    t "deep-research case-$i ($b): nothing to stage (exit 3, got $RC: $OUT), default environment, no agent-browser" '[ $RC = 3 ] && [ ! -e $RD/out/environment ] && [ ! -e $RD/repo/.eval-skill/agent-browser ]'
    t "deep-research case-$i ($b): the $src/ fixture is committed unchanged, with its README.md" '[ -z "$(dirty)" ] && [ -f $RD/repo/README.md ] && [ "$(G ls-files -- $src | wc -l)" -ge 4 ] && diff -r $ROOT/evals/cases/$DR/files/case-$i/$src $RD/repo/$src >/dev/null'
  done
done
for b in with without; do
  run $DR 13 $b
  t "deep-research case-13 ($b): the library of case 12 is committed, clean tree, no agent-browser (exit 0, got $RC: $OUT)" '[ $RC = 0 ] && [ -z "$(dirty)" ] && [ "$(G rev-list --count HEAD)" = 1 ] && diff -r $ROOT/evals/cases/$DR/files/case-12/library $RD/repo/library >/dev/null && [ ! -e $RD/repo/.eval-skill/agent-browser ] && [ ! -e $RD/out/environment ]'
done
run $DR 99; t "deep-research: an unknown case exits 2" '[ $RC = 2 ]'

# ---- stage_add_skill with a path that holds no skill refuses
BAD="$T/bad-hook"; mkdir -p "$BAD/files"
printf '. "%s/scripts/skill-evaluation/stage-lib.sh"\nstage_args "$@"\nstage_add_skill packs/engineering/no-such-skill\nstage_done\n' "$ROOT" > "$BAD/stage.sh"
RD="$(mktemp -d -p "$T")"; mkdir -p "$RD/repo" "$RD/out"; (cd "$RD" && pwd -P) > "$RD/.isolate-run-dir"; git -C "$RD/repo" init -q; G commit -q --allow-empty -m init
OUT="$(bash "$BAD/stage.sh" --run-dir "$RD" --case case-1 --branch with --cases-dir "$BAD" --repo-root "$ROOT" 2>&1)"; RC=$?
t "stage_add_skill: a pack path without SKILL.md exits 2 and names the path" '[ $RC = 2 ] && echo "$OUT" | grep -q "no such skill: .*packs/engineering/no-such-skill"'

echo "stage-hooks-review tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
