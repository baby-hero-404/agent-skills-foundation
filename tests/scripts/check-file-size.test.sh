#!/usr/bin/env bash
# Tests for scripts/check-file-size.sh in temporary folders: success and failure paths.
# Run: bash tests/scripts/check-file-size.test.sh
C="$(cd "$(dirname "$0")/../.." && pwd)/scripts/check-file-size.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
mk() { rm -rf "$T/r"; mkdir -p "$T/r/docs" "$T/r/scripts"; }
fill() { head -c "$2" /dev/zero | tr '\0' 'x' > "$1"; echo >> "$1"; }

mk; printf '# Notes\n' > "$T/r/docs/a.md"; fill "$T/r/scripts/b.sh" 1000
t "small files pass" 'bash "$C" "$T/r" >/dev/null'

mk; fill "$T/r/docs/big.md" 600000
out="$(bash "$C" "$T/r")"; code=$?
t "a Markdown file over the limit fails with its path and size" '[ $code -eq 1 ] && grep -q "docs/big.md: 600001 bytes" <<<"$out"'

mk; fill "$T/r/docs/edge.md" 524287
t "a file exactly at the limit passes" 'bash "$C" "$T/r" >/dev/null'

mk; fill "$T/r/scripts/big.py" 600000; fill "$T/r/scripts/big.sh" 600000; fill "$T/r/docs/big.json" 600000
out="$(bash "$C" "$T/r")"
t "scripts and JSON are checked too, every offender is listed" '[ "$(grep -c "bytes" <<<"$out")" = 3 ]'

mk; mkdir -p "$T/r/my docs"; fill "$T/r/my docs/big file.md" 600000
out="$(bash "$C" "$T/r")"
t "a name with spaces is reported whole, with its real size" 'grep -q "^my docs/big file.md: 600001 bytes" <<<"$out"'

mk; fill "$T/r/docs/big.md" 600000
t "the code does not use GNU-only find -printf (macOS find lacks it)" '! grep -v "^[[:space:]]*#" "$C" | grep -q -- "-printf"'
t "ASF_MAX_FILE_BYTES raises the limit" 'ASF_MAX_FILE_BYTES=700000 bash "$C" "$T/r" >/dev/null'
t "ASF_MAX_FILE_BYTES lowers the limit" '! ASF_MAX_FILE_BYTES=100 bash "$C" "$T/r" >/dev/null'

mk; mkdir -p "$T/r/.git" "$T/r/node_modules/p" "$T/r/.evals" "$T/r/.tools/x" "$T/r/graphify-out"
for d in .git node_modules/p .evals .tools/x graphify-out; do fill "$T/r/$d/big.md" 600000; done
t "git, dependency, run and generated folders are skipped" 'bash "$C" "$T/r" >/dev/null'

mk; printf 'x' > "$T/r/docs/a.txt"; fill "$T/r/docs/big.txt" 600000
t "other file types are not checked" 'bash "$C" "$T/r" >/dev/null'

t "a missing folder exits 64" 'bash "$C" "$T/none" >/dev/null 2>&1; [ $? = 64 ]'
t "two arguments exit 64" 'bash "$C" a b >/dev/null 2>&1; [ $? = 64 ]'
t "a limit that is not a number exits 64" 'mk; ASF_MAX_FILE_BYTES=abc bash "$C" "$T/r" >/dev/null 2>&1; [ $? = 64 ]'

echo "check-file-size.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
