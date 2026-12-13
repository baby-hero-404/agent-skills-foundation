#!/usr/bin/env bash
# Tests for scripts/check-catalog.sh: success, and each failure it must catch.
set -u
here="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
script="$here/scripts/check-catalog.sh"
pass=0; fail=0
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

check() { # name expected_exit actual_exit [grep-pattern output]
  if [ "$2" = "$3" ] && { [ -z "${5:-}" ] || printf '%s' "$4" | grep -q -- "$5"; }; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $1 (exit $3, want $2)"; printf '%s\n' "$4" | head -3; fi
}

mk() { # build a fresh root with skills alpha 0.1.0 and beta 0.2.0 and a matching catalog
  rm -rf "$tmp/r"; mkdir -p "$tmp/r/skills/alpha" "$tmp/r/skills/beta" "$tmp/r/docs"
  printf -- '---\nname: alpha\nmetadata:\n  version: "0.1.0"\n---\n' > "$tmp/r/skills/alpha/SKILL.md"
  printf -- '---\nname: beta\nmetadata:\n  version: "0.2.0"\n---\n' > "$tmp/r/skills/beta/SKILL.md"
  printf '| Skill | Nhóm | Priority | Phiên bản | Đánh giá |\n| --- | --- | --- | --- | --- |\n| `alpha` | G | P0 | 0.1.0 | PASS |\n| `beta` | G | P1 | 0.2.0 | PASS |\n' > "$tmp/r/docs/catalog.md"
}

mk; out="$(bash "$script" "$tmp/r" 2>&1)"; check "matching catalog" 0 $? "$out" "2 skills ok"
mk; sed -i '/`beta`/d' "$tmp/r/docs/catalog.md"; out="$(bash "$script" "$tmp/r" 2>&1)"; check "missing row" 1 $? "$out" "no row for skill beta"
mk; echo '| `beta` | G | P1 | 0.2.0 | PASS |' >> "$tmp/r/docs/catalog.md"; out="$(bash "$script" "$tmp/r" 2>&1)"; check "duplicate row" 1 $? "$out" "2 rows for skill beta"
mk; sed -i 's/| 0.2.0 |/| 0.1.9 |/' "$tmp/r/docs/catalog.md"; out="$(bash "$script" "$tmp/r" 2>&1)"; check "wrong version" 1 $? "$out" "beta: catalog says version '0.1.9'"
mk; echo '| `ghost` | G | P1 | 1.0.0 | PASS |' >> "$tmp/r/docs/catalog.md"; out="$(bash "$script" "$tmp/r" 2>&1)"; check "row without skill" 1 $? "$out" "row for ghost"
mk; rm "$tmp/r/docs/catalog.md"; out="$(bash "$script" "$tmp/r" 2>&1)"; check "missing catalog" 1 $? "$out" "missing"
out="$(bash "$script" "$tmp/none" 2>&1)"; check "no skills dir" 64 $? "$out" "usage"
out="$(bash "$script" a b 2>&1)"; check "too many arguments" 64 $? "$out" "usage"
out="$(bash "$script" "$here" 2>&1)"; check "this repository" 0 $? "$out" "skills ok"

echo "check-catalog.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
