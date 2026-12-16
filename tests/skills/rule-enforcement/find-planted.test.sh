#!/usr/bin/env bash
# Tests of skills/rule-enforcement/scripts/find-planted.sh: success and failure paths.
# Run: bash tests/skills/rule-enforcement/find-planted.test.sh. Works only in a temporary folder; needs bash, coreutils and find.

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/rule-enforcement/scripts/find-planted.sh"
T="$(mktemp -d)"; trap 'chmod -R u+rw "$T" 2>/dev/null; rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(cd "$R" && bash "$S" "$@" 2>"$T/err")"; rc=$?; err="$(cat "$T/err")"; }
has() { printf '%s\n' "$out" | grep -q -x -F -- "$1"; }

M='# Planted violation of no-print (rule-enforcement proof). Delete after the proof.'
R="$T/repo"; mkdir -p "$R/src/deep" "$R/.git" "$R/node_modules/x" "$R/config" "$T/outside"; cd "$R" || exit 1
printf '%s\nprint("x")\n' "$M" > src/zz_probe.py
printf '%s\n' "$M" > "src/deep/with space.py"
printf 'x = 1\n%s\n' "$M" > src/second_line.py
printf '%s\n' "$M" > .git/kept.py
printf '%s\n' "$M" > node_modules/x/dep.js
printf '%s\nTOKEN=real-value\n' "$M" > .env
printf '%s\n' "$M" > config/My-Secret.txt
printf '%s\n' "$M" > config/Credentials.json
printf '%s\n' "$M" > "$T/outside/far.py"
ln -s "$T/outside/far.py" src/link.py
ln -s "$T/outside" src/linkdir

# ---- success paths ----
run
ok "$([ $rc = 0 ] && has 'planted: src/zz_probe.py' && has 'planted: src/deep/with space.py'; echo $?)" "lists files whose first line holds the marker, names with spaces too"
ok "$(! has 'planted: src/second_line.py'; echo $?)" "ignores a marker that is not on the first line"
ok "$(! printf '%s\n' "$out" | grep -q -e '\.git/' -e 'node_modules'; echo $?)" "skips .git/ and node_modules/"
ok "$(! printf '%s\n' "$out" | grep -q -e 'link' -e 'far.py'; echo $?)" "never follows symbolic links"
ok "$(has 'skipped: .env' && has 'skipped: config/My-Secret.txt' && has 'skipped: config/Credentials.json' && ! has 'planted: .env'; echo $?)" "lists files that may hold secrets as skipped, in any case, never as planted"
ok "$(! printf '%s\n' "$out" | grep -q 'real-value'; echo $?)" "never prints file content"

if [ "$(id -u)" != 0 ]; then
  chmod 000 .env config/My-Secret.txt
  run
  ok "$([ $rc = 0 ] && [ -z "$err" ] && has 'skipped: .env'; echo $?)" "never opens a file that may hold secrets (unreadable, no error)"
  chmod 644 .env config/My-Secret.txt
  mkdir -p locked/inner; printf '%s\n' "$M" > locked/inner/p.py; printf 'x\n' > noread.py; chmod 000 locked noread.py
  run
  ok "$([ $rc = 1 ] && has 'unreadable: locked' && has 'unreadable: noread.py' && has 'planted: src/zz_probe.py' && ! has none; echo $?)" "an unreadable folder or file makes the search incomplete: listed, exit 1, never none"
  run src/deep
  ok "$([ $rc = 0 ] && has 'planted: src/deep/with space.py'; echo $?)" "a complete search of other paths is still exit 0"
  chmod 755 locked; chmod 644 noread.py; rm -rf locked noread.py
fi

run src/deep
ok "$([ $rc = 0 ] && has 'planted: src/deep/with space.py' && ! has 'planted: src/zz_probe.py'; echo $?)" "searches only the paths given"

mkdir -p "$R/clean"; printf 'x\n' > "$R/clean/a.py"
run clean
ok "$([ $rc = 0 ] && [ "$out" = none ]; echo $?)" "prints none when no file holds the marker"

# ---- the skill's own folder is skipped ----
mkdir -p "$R/skills"; cp -R "$(dirname "$S")/.." "$R/skills/rule-enforcement"
printf '%s\n' "$M" > "$R/skills/rule-enforcement/probe.py"
out="$(cd "$R" && bash skills/rule-enforcement/scripts/find-planted.sh 2>&1)"; rc=$?
ok "$([ $rc = 0 ] && ! printf '%s\n' "$out" | grep -q 'skills/rule-enforcement'; echo $?)" "skips the folder of the skill that runs it"

# ---- failure paths ----
run ../outside
ok "$([ $rc = 2 ] && printf '%s' "$err" | grep -q 'outside'; echo $?)" "refuses a path outside the project root"
run src/linkdir
ok "$([ $rc = 2 ] && printf '%s' "$err" | grep -q 'symbolic link'; echo $?)" "refuses a path that is a symbolic link"
run nope
ok "$([ $rc = 2 ] && printf '%s' "$err" | grep -q 'does not exist'; echo $?)" "refuses a missing path"
run -x
ok "$([ $rc = 64 ] && printf '%s' "$err" | grep -q usage; echo $?)" "refuses an option"

echo "find-planted.sh tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
