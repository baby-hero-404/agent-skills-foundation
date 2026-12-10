#!/usr/bin/env bash
# Tests for scripts/check-doc-links.sh in temporary folders: success and failure paths.
# Run: bash tests/scripts/check-doc-links.test.sh
C="$(cd "$(dirname "$0")/../.." && pwd)/scripts/check-doc-links.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
mk() { rm -rf "$T/r"; mkdir -p "$T/r/docs" "$T/r/skills/a"; touch "$T/r/skills/a/SKILL.md" "$T/r/docs/exists.md"; }

mk; printf '[ok](exists.md) [dir](../skills/a/) [anchor](exists.md#sec) [self](#top) [web](https://x.example/y) [mail](mailto:a@b.c)\n' > "$T/r/docs/a.md"
t "good, directory, anchor, self-anchor and external links pass" 'bash "$C" "$T/r" >/dev/null'

mk; printf '[gone](missing.md)\n' > "$T/r/docs/a.md"
out="$(bash "$C" "$T/r")"; code=$?
t "a link to a missing file fails with file, line and target" '[ $code -eq 1 ] && grep -q "docs/a.md:1: broken link: missing.md" <<<"$out"'

mk; printf 'x\n\n[gone](missing.md#sec)\n' > "$T/r/docs/a.md"
t "a broken link with an anchor is still reported, on its own line" 'bash "$C" "$T/r" | grep -q "docs/a.md:3: broken link: missing.md#sec"'

mk; printf '[up](../../outside.md)\n' > "$T/r/docs/a.md"
t "a link that escapes the folder to a missing file fails" '! bash "$C" "$T/r" >/dev/null'

mk; printf '```\n[gone](missing.md)\n```\n~~~\n[gone](missing.md)\n~~~\nuse `[gone](missing.md)` inline\n' > "$T/r/docs/a.md"
t "links in code blocks and code spans are ignored" 'bash "$C" "$T/r" >/dev/null'

mk; printf 'text\n```\ncode\n```\n[gone](missing.md)\n' > "$T/r/docs/a.md"
t "a link after a closed code block is checked again" '! bash "$C" "$T/r" >/dev/null'

mk; printf '[a](<name>.md) [b](...) [c](x/$y) [d](*.md) [e](dir/{a,b})\n' > "$T/r/docs/a.md"
t "placeholders are skipped" 'bash "$C" "$T/r" >/dev/null'

mk; mkdir -p "$T/r/evals/cases/meta/a/files/case-1" "$T/r/.git" "$T/r/node_modules/x"
printf '[fake](references/none.md)\n' > "$T/r/evals/cases/meta/a/files/case-1/README.md"; printf '[x](none.md)\n' > "$T/r/.git/n.md"; printf '[x](none.md)\n' > "$T/r/node_modules/x/n.md"
t "case fixtures, .git and node_modules are not checked" 'bash "$C" "$T/r" >/dev/null'

mk; mkdir -p "$T/r/evals/cases/meta/a"; printf '[gone](none.md)\n' > "$T/r/evals/cases/meta/a/cases.md"
t "cases.md itself is checked (only files/ is a fixture)" '! bash "$C" "$T/r" >/dev/null'

mk; printf '[sp](with%%20space.md)\n' > "$T/r/docs/a.md"; touch "$T/r/docs/with space.md"
t "percent-encoded targets are decoded" 'bash "$C" "$T/r" >/dev/null'

mk; printf '[root](/docs/exists.md)\n' > "$T/r/docs/a.md"
t "a root-relative link resolves from the repository root" 'bash "$C" "$T/r" >/dev/null'

t "a missing root exits 64" 'bash "$C" "$T/nope" >/dev/null 2>&1; [ $? -eq 64 ]'
t "two arguments exit 64" 'bash "$C" a b >/dev/null 2>&1; [ $? -eq 64 ]'
echo "check-doc-links.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
