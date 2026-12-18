#!/usr/bin/env bash
# Tests of scripts/git-read.sh: success and failure paths. Run: bash skills/project-analysis/evals/git-read.test.sh
# Works only in a temporary folder; needs bash, coreutils, awk, grep and git.

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/project-analysis/scripts/git-read.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(cd "$R" && bash "$S" "$@" 2>&1)"; rc=$?; }
has() { printf '%s\n' "$out" | grep -q -F -- "$1"; }

R="$T/repo"; mkdir -p "$R/src" "$R/config"; cd "$R" || exit 1
git init -q
echo 'const token = process.env.API_TOKEN // needle' > src/a.js
echo 'needle=real-value' > .env
echo 'needle' > config/secret.json
echo 'needle' > .env.example
head -c 1100000 /dev/zero > big.bin
ln -s src/a.js link.js
git add -A && git -c user.name=t -c user.email=t@localhost commit -q -m init
SHA="$(git rev-parse HEAD)"
printf '#!/bin/sh\ntouch "%s/fsmonitor-ran"\n' "$T" > "$T/mon.sh"; chmod +x "$T/mon.sh"
git config core.fsmonitor "$T/mon.sh"
git config alias.st 'status --short'
printf '#!/bin/sh\nexit 0\n' > .git/hooks/pre-commit; chmod +x .git/hooks/pre-commit

# ---- config ----
run config
ok "$([ $rc = 0 ] && has 'risky: core.fsmonitor' && has 'risky: alias.st' && has 'hook: pre-commit' && ! has 'mon.sh' && ! has 'status --short'; echo $?)" "config names risky settings and hooks, never their values"

# ---- secret-files ----
run secret-files "$SHA"
ok "$([ $rc = 0 ] && has '.env' && has 'config/secret.json' && ! has 'src/a.js' && ! has '.env.example'; echo $?)" "secret-files lists .env and secret.json only"
run secret-files nope
ok "$([ $rc = 1 ] && has 'not a commit'; echo $?)" "secret-files refuses a missing commit"

# ---- grep ----
run grep "$SHA" needle
ok "$([ $rc = 0 ] && has 'src/a.js:1:' && ! has '.env:' && ! has 'secret.json'; echo $?)" "grep excludes files that may hold secrets"
run grep "$SHA" -F needle src
ok "$([ $rc = 0 ] && has 'src/a.js' ; echo $?)" "grep with an option and a path"
run grep "$SHA" absent-word-xyz
ok "$([ $rc = 1 ] && has 'no match'; echo $?)" "grep with no match exits 1"
run grep "$SHA" -P needle
ok "$([ $rc = 64 ] && has 'option not allowed: -P'; echo $?)" "grep refuses other options"
run grep "$SHA" -e -x
ok "$([ $rc = 1 ]; echo $?)" "grep takes a pattern starting with - through -e"

# ---- tree ----
run tree "$SHA" src
ok "$([ $rc = 0 ] && has 'entries: 6' && has 'inside src/' && has 'big.bin' && has 'link.js'; echo $?)" "tree summary lists big files and symlinks"

# ---- status ----
rm -f "$T/fsmonitor-ran"; echo change >> src/a.js
run status
ok "$([ $rc = 0 ] && has 'M src/a.js' && [ ! -e "$T/fsmonitor-ran" ]; echo $?)" "status lists changes without running core.fsmonitor"
git config filter.x.clean cat
run status
ok "$([ $rc = 1 ] && has 'Uncommitted changes were not checked' && has 'filter.x.clean'; echo $?)" "status refuses when a filter is configured"
run config
ok "$(has 'filter: set'; echo $?)" "config reports the filter"
run grep "$SHA" needle
ok "$([ $rc = 0 ] && [ ! -e "$T/fsmonitor-ran" ]; echo $?)" "grep at a commit runs no configured program"

# A broken include makes Git refuse to enumerate configuration. No "safe" verdict or attempt at status.
printf '[not-a-section\n' > "$T/broken"
for sub in config status; do
  GIT_CONFIG_GLOBAL="$T/broken" run "$sub"
  ok "$([ "$rc" = 1 ] && has 'cannot read Git configuration' && ! has 'risky: none' && ! has "$T/broken"; echo $?)" "$sub refuses an unreadable configuration without leaking Git diagnostics"
done

run bogus; ok "$([ $rc = 64 ]; echo $?)" "unknown command exits 64"

echo "git-read.sh tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
