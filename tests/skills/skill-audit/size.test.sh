#!/usr/bin/env bash
# Tests of scripts/size.sh: success and failure paths. Run: bash skills/skill-audit/evals/size.test.sh
# Works only in a temporary folder; needs bash, coreutils and awk.

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-audit/scripts/size.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(bash "$S" "$@" 2>&1)"; rc=$?; }
has() { printf '%s\n' "$out" | grep -q -F -- "$1"; }

skill() { # $1 folder, $2 description line (as written in the frontmatter), $3 body lines
  mkdir -p "$1"
  { printf -- '---\nname: %s\n%s\n---\n' "$(basename "$1")" "$2"; for ((i = 0; i < $3; i++)); do echo "line $i"; done; } > "$1/SKILL.md"
}
long() { head -c "$1" /dev/zero | tr '\0' 'a'; }

# ---- within budget ----
skill "$T/a/small" "description: $(long 100)" 10
skill "$T/a/medium" "description: $(long 300)" 20
run "$T/a"
ok "$([ $rc = 0 ] && has $'medium\t300\t20\tok' && has $'small\t100\t10\tok'; echo $?)" "two skills within budget exit 0"
ok "$(printf '%s\n' "$out" | sed -n 2p | grep -q '^medium'; echo $?)" "longest description is listed first"
ok "$(has 'total description characters: 400 in 2 skills (budget per skill: 400)'; echo $?)" "total line"

run "$T/a/small"
ok "$([ $rc = 0 ] && has $'small\t100\t10\tok' && ! has medium; echo $?)" "one skill folder"

# ---- description formats ----
skill "$T/b/quoted" "description: \"$(long 50)\"" 1
skill "$T/b/folded" "$(printf 'description: >\n  %s\n  %s' "$(long 10)" "$(long 10)")" 1
skill "$T/b/accent" "description: Kiểm tra độ dài" 1
run "$T/b"
ok "$(has $'quoted\t50\t'; echo $?)" "quotes are not counted"
ok "$(has $'folded\t21\t'; echo $?)" "folded block joins lines with one space"
ok "$(has $'accent\t15\t'; echo $?)" "counts characters, not bytes"

# ---- over budget ----
skill "$T/c/wordy" "description: $(long 401)" 5
skill "$T/c/huge" "description: $(long 1025)" 5
skill "$T/c/longbody" "description: short" 501
skill "$T/c/nodesc" "license: MIT" 5
run "$T/c"
ok "$([ $rc = 1 ]; echo $?)" "over budget exits 1"
ok "$(has $'wordy\t401\t5\tover: description > 400'; echo $?)" "description over the soft budget"
ok "$(has 'huge' && has 'description > 1024 (spec limit)' && ! has 'description > 1024 (spec limit); description > 400'; echo $?)" "spec limit reported once"
ok "$(has $'longbody\t5\t501\tover: body > 500 lines'; echo $?)" "body over 500 lines"
ok "$(has $'nodesc\t0\t5\tover: description missing'; echo $?)" "missing description"

run --desc-max 1100 --body-max 600 "$T/c/wordy" "$T/c/longbody"
ok "$([ $rc = 0 ]; echo $?)" "limits can be raised"

# ---- unreadable and usage ----
mkdir -p "$T/d/raw"; printf 'no frontmatter\n' > "$T/d/raw/SKILL.md"
run "$T/d"; ok "$([ $rc = 1 ] && has 'unreadable: no frontmatter'; echo $?)" "file without frontmatter"
mkdir -p "$T/e"
run "$T/e"; ok "$([ $rc = 1 ] && has 'no SKILL.md under'; echo $?)" "empty folder exits 1"
run "$T/missing"; ok "$([ $rc = 1 ] && has 'not a folder'; echo $?)" "missing path exits 1"
run; ok "$([ $rc = 64 ]; echo $?)" "no arguments exits 64"
run --desc-max x "$T/a"; ok "$([ $rc = 64 ]; echo $?)" "non-numeric limit exits 64"
run --bogus; ok "$([ $rc = 64 ]; echo $?)" "unknown option exits 64"

echo "size.test.sh: $pass passed, $fail failed"
[ "$fail" = 0 ]
