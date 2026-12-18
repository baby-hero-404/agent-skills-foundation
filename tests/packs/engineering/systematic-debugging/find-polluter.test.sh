#!/usr/bin/env bash
# Tests of scripts/find-polluter.sh: success and failure paths. Run: bash find-polluter.test.sh
# Works only in a temporary folder; needs bash and coreutils.

S="$(cd "$(dirname "$0")/../../../.." && pwd)/packs/engineering/systematic-debugging/scripts/find-polluter.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
run() { (cd "$T" && bash "$S" "$@" 2>&1); }

mkdir -p "$T/tests"
printf 'true\n' > "$T/tests/test_a.sh"
printf 'touch leftover.tmp\n' > "$T/tests/test_b.sh"
printf 'true\n' > "$T/tests/test_c.sh"

out="$(run leftover.tmp 'tests/test_*.sh' bash)"; code=$?
t "finds the test that creates the file (exit 0)" '[ $code -eq 0 ] && grep -q "FOUND: ./tests/test_b.sh" <<<"$out"'
t "stops after the polluter" '! grep -q test_c.sh <<<"$out"'

rm -f "$T/leftover.tmp"
out="$(run other.tmp 'tests/test_*.sh' bash)"; code=$?
t "reports no polluter with exit 1" '[ $code -eq 1 ] && grep -q "No test file created other.tmp" <<<"$out"'

touch "$T/leftover.tmp"
out="$(run leftover.tmp 'tests/test_*.sh' bash)"; code=$?
t "path that exists before the run is not conclusive (exit 2)" '[ $code -eq 2 ] && grep -q "already exists" <<<"$out"'
rm -f "$T/leftover.tmp"
ln -s missing "$T/leftover.tmp"
out="$(run leftover.tmp 'tests/test_*.sh' bash)"; code=$?
t "a broken symlink is an occupied target, not a path to create through" '[ $code -eq 2 ] && [ -L "$T/leftover.tmp" ] && [ ! -e "$T/missing" ]'
rm "$T/leftover.tmp"

printf 'if [[ $- == *e* ]]; then touch args.tmp; fi\n' > "$T/tests/args.sh"
out="$(run args.tmp 'tests/args.sh' bash -e --)"; code=$?
t "runner flags are passed before the filename" '[ $code -eq 0 ] && [ -f "$T/args.tmp" ] && grep -q "FOUND: ./tests/args.sh" <<<"$out"'
out="$(run unsafe.tmp 'tests/test_a.sh' 'touch unsafe.tmp; bash')"; code=$?
t "the runner is an executable, not a shell expression" '[ $code -eq 2 ] && [ ! -e "$T/unsafe.tmp" ]'

out="$(run leftover.tmp 'nothing/*.sh' bash)"; code=$?
t "no matching file is not conclusive (exit 2)" '[ $code -eq 2 ] && grep -q "no test file matches" <<<"$out"'

out="$(run other.tmp 'tests/test_*.sh' no-such-command-xyz)"; code=$?
t "no run succeeded is not conclusive, not clean (exit 2)" '[ $code -eq 2 ] && grep -q "none exited with success" <<<"$out"'

mkdir -p "$T/src/deep"
printf 'touch deep.tmp\n' > "$T/src/top.test.sh"
out="$(run deep.tmp 'src/**/*.test.sh' bash)"; code=$?
t "a ** pattern also matches a file directly under the base folder" '[ $code -eq 0 ] && grep -q "src/top.test.sh" <<<"$out"'

out="$(run onlyone 2>&1)"; code=$?
t "wrong number of arguments is a usage error (exit 64)" '[ $code -eq 64 ] && grep -q usage <<<"$out"'

echo "find-polluter.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
