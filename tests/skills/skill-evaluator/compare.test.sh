#!/usr/bin/env bash
# Tests of scripts/compare.sh: success and failure paths. Run: bash skills/skill-evaluator/evals/compare.test.sh
# Works only in a temporary folder; needs bash, coreutils and awk.

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-evaluator/scripts/compare.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(bash "$S" "$@" 2>&1)"; rc=$?; }
has() { printf '%s\n' "$out" | grep -q -F -- "$1"; }
row() { printf '%s\n' "$out" | grep -F "| $1 |"; }

cat > "$T/a.md" <<'EOF'
# Evaluation: alpha

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Main path | should trigger | pass (4/4, 1/1) | fail (1/4, 0/1) |
| 2. Near miss | should not trigger | pass (2/2, 1/1) | not run |
| 3. Second path | should trigger | fail (2/4, 0/1) | fail (1/4, 0/1) |
| 4. Harness broke | should trigger | blocked (blocked) | fail (1/2, 0/1) |

| Run | Thread ID | Skill loaded | Tokens | Questions outside the case | Step-ins |
| --- | --- | --- | --- | --- | --- |
| Case 1, with skill | `t1` | yes | 300 | none | none |
| Case 1, without skill | `t2` | no | 100 | none | none |
| Case 2, with skill | `t3` | no | 50 | none | none |
| Case 3, with skill | `t4` | yes | 200 | none | none |
| Case 3, without skill | `t5` | no | 100 | none | none |
| Case 4, with skill | `t6` | yes | 900 | none | none |
| Case 4, without skill | `t7` | no | 80 | none | none |
EOF

# ---- one report ----
run "$T/a.md"
ok "$([ $rc = 0 ]; echo $?)" "one report exits 0"
r="$(row alpha)"
ok "$(printf '%s' "$r" | grep -q -F '| alpha | 2 | 6/8 (75%) | 2/8 (25%) | +50 pp | 1/2 | 0/2 | 2/2 | 500 | 200 |'; echo $?)" "pairs cases 1 and 3 only (got: $r)"
ok "$(printf '%s' "$r" | grep -q -F '| 83 / 100 | +150% | 900 | 4 (with: blocked) |'; echo $?)" "tokens per passed criterion, overhead, blocked tokens, excluded (got: $r)"
ok "$(! has 'Total'; echo $?)" "no total row for one report"

# ---- tokens missing in one arm ----
sed '/Case 3, without skill/d' "$T/a.md" | sed 's/# Evaluation: alpha/# Evaluation: beta/' > "$T/b.md"
run "$T/b.md"; r="$(row beta)"
ok "$(printf '%s' "$r" | grep -q -F '| 1/2 | 300 | 100 | 75 / 100 | +200% |'; echo $?)" "case without tokens in both arms is left out of token figures (got: $r)"

# ---- no tokens at all ----
awk '!/^\| Case [0-9]+, /' "$T/a.md" | sed 's/alpha/gamma/' > "$T/c.md"
run "$T/c.md"; r="$(row gamma)"
ok "$(printf '%s' "$r" | grep -q -F '| 0/2 | not available | not available | not available / not available | not available | 0 |'; echo $?)" "tokens not available (got: $r)"

# ---- no criterion passed without the skill ----
sed -e 's/fail (1\/4, 0\/1)/fail (0\/4, 0\/1)/g' -e 's/alpha/delta/' "$T/a.md" > "$T/d.md"
run "$T/d.md"; r="$(row delta)"
ok "$(printf '%s' "$r" | grep -q -F '83 / no criterion passed'; echo $?)" "no criterion passed in an arm (got: $r)"

# ---- template layout: no Thread ID column ----
sed -e 's/ | `t[0-9]` | / | /' -e 's/| Run | Thread ID |/| Run |/' -e 's/^| --- | --- | --- | --- | --- | --- |$/| --- | --- | --- | --- | --- |/' -e 's/alpha/epsilon/' "$T/a.md" > "$T/f.md"
run "$T/f.md"; r="$(row epsilon)"
ok "$(printf '%s' "$r" | grep -q -F '| 2/2 | 500 | 200 |'; echo $?)" "Tokens column found by its header (got: $r)"

# ---- several reports ----
run "$T/a.md" "$T/b.md"
ok "$([ $rc = 0 ] && has '| **Total (2 reports)** | 4 | 12/16 (75%) | 4/16 (25%) | +50 pp | 2/4 | 0/4 | 3/4 | 800 | 300 |'; echo $?)" "total row sums the reports"

# ---- failure paths ----
printf '# Evaluation: empty\n\nNo table here.\n' > "$T/e.md"
cat > "$T/q.md" <<'EOF2'
# Evaluation: quick

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Main path | should trigger | pass (4/4, 1/1) | fail (1/4, 0/1) (reused) |

| Run | Thread ID | Skill loaded | Tokens | Questions outside the case | Step-ins |
| --- | --- | --- | --- | --- | --- |
| Case 1, with skill | `t1` | yes | 300 | none | none |
EOF2
run "$T/q.md"; ok "$([ $rc = 0 ] && row quick | grep -q '4/4 (100%) | 1/4 (25%)' && row quick | grep -q 'not available'; echo $?)" "a reused without-skill cell is paired; tokens of a reused arm are not available"
cat > "$T/np.md" <<'EOF2'
# Evaluation: nopair
| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Main path | should trigger | pass (4/4) | not run |
EOF2
run "$T/np.md"; ok "$([ $rc = 0 ] && row nopair | grep -q -F '| 0/0 (n/a) | 0/0 (n/a) | not available |'; echo $?)" "no paired case: difference is not available, not +0 pp"
run "$T/np.md" "$T/np.md"; ok "$([ $rc = 0 ] && has '| **Total (2 reports)** | 0 | 0/0 (n/a) | 0/0 (n/a) | not available |'; echo $?)" "no paired case in any report: total difference is not available"
run "$T/e.md"; ok "$([ $rc = 1 ] && has 'no Results table'; echo $?)" "report without a Results table exits 1"
run "$T/missing.md"; ok "$([ $rc = 1 ] && has 'not a file'; echo $?)" "missing file exits 1"
run; ok "$([ $rc = 64 ]; echo $?)" "no arguments exits 64"
run --bogus; ok "$([ $rc = 64 ]; echo $?)" "unknown option exits 64"
run --help; ok "$([ $rc = 0 ] && has 'compare.sh <report.md>'; echo $?)" "help exits 0"

echo "compare.test.sh: $pass passed, $fail failed"
[ "$fail" = 0 ]
