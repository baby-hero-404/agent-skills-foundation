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

# ---- thousands separators, as agents print them ----
sed -e 's/| 300 |/| 2,673 |/' -e 's/| 100 |/| 1,002,596 |/' -e 's/alpha/zeta/' "$T/a.md" > "$T/k.md"
run "$T/k.md"; r="$(row zeta)"
ok "$(printf '%s' "$r" | grep -q -F '| 2/2 | 2873 | 2005192 |'; echo $?)" "2,673 and 1,002,596 are numbers (got: $r)"
sed -e 's/| 300 |/| 2,67 |/' -e 's/alpha/eta/' "$T/a.md" > "$T/k2.md"
run "$T/k2.md"; r="$(row eta)"
ok "$(printf '%s' "$r" | grep -q -F '| 1/2 | 200 | 100 |'; echo $?)" "2,67 is not a number and its case is left out (got: $r)"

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

# ---- repeat rates and missing counts are not criteria ----
cat > "$T/r.md" <<'EOF2'
# Evaluation: rates

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Repeated | should trigger | fail (2/3 runs) | fail |
| 2. Counted | should trigger | pass (4/4) | fail (1/4) |
| 3. No count without | should trigger | pass (3/3) | fail |

| Run | Tokens |
| --- | --- |
| Case 1, with skill | 1000 |
| Case 1, without skill | 500 |
| Case 2, with skill | 300 |
| Case 2, without skill | 100 |
EOF2
run "$T/r.md"; r="$(row rates)"
ok "$(printf '%s' "$r" | grep -q -F '| rates | 3 | 4/4 (100%) | 1/4 (25%) | +75 pp | 2/3 | 0/3 | 2/3 | 1300 | 600 | 75 / 100 | +117% |'; echo $?)" "repeat rates and count-less cells stay out of criteria and tokens per criterion (got: $r)"
ok "$(printf '%s' "$r" | grep -q -F '1 (no criteria count: both arms), 3 (no criteria count: without)'; echo $?)" "cases without criteria counts are listed as excluded (got: $r)"
printf '# Evaluation: onlyrates
| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Repeated | should trigger | fail (2/3 runs) | fail (0/3 runs) |
' > "$T/o.md"
run "$T/o.md"; r="$(row onlyrates)"
ok "$(printf '%s' "$r" | grep -q -F '| onlyrates | 1 | 0/0 (n/a) | 0/0 (n/a) | not available | 0/1 | 0/1 |'; echo $?)" "only repeat rates: no criteria difference, not +N pp (got: $r)"
printf '# Evaluation: totals
| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Main | should trigger | pass (4/4) | fail (1/2) |
' > "$T/t.md"
run "$T/t.md"; r="$(row totals)"
ok "$(printf '%s' "$r" | grep -q -F '| 4/4 (100%) | 1/2 (50%) | +50 pp |'; echo $?)" "each arm keeps its own criteria total (got: $r)"
run "$T/r.md" "$T/t.md"
ok "$(has '| **Total (2 reports)** | 4 | 8/8 (100%) | 2/6 (33%) | +67 pp |'; echo $?)" "total row keeps separate totals per arm"

# ---- repeats: tokens are the mean per run of each arm; blocked runs still count in full ----
cat > "$T/rep.md" <<'EOF2'
# Evaluation: repeats

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Repeated | should trigger | pass (2/2 runs) | fail |
| 2. Odd mean | should trigger | pass (2/2 runs) | fail |
| 3. Broke | should trigger | blocked (blocked) | fail |

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | --- | --- | --- |
| Case 1, with skill | yes · r1 | 300 | none | none |
| Case 1, with skill | yes · r2 | 500 | none | none |
| Case 1, without skill | no | 100 | none | none |
| Case 2, with skill | yes · r1 | 301 | none | none |
| Case 2, with skill | yes · r2 | 300 | none | none |
| Case 2, without skill | no | 100 | none | none |
| Case 3, with skill | not measurable · r1 | 70 | none | none |
| Case 3, with skill | not measurable · r2 | 80 | none | none |
| Case 3, without skill | no | 50 | none | none |
EOF2
run "$T/rep.md"; r="$(row repeats)"
ok "$(printf '%s' "$r" | grep -q -F '| 2/2 | 701 | 200 |'; echo $?)" "repeat rows: each arm counts its mean per run, rounded (400 + 301) (got: $r)"
ok "$(printf '%s' "$r" | grep -q -F '| +250% | 150 |'; echo $?)" "overhead from the means, not the sums; blocked runs keep their full tokens (got: $r)"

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
sed -e 's/# Evaluation: quick/# Evaluation: regraded/' -e 's/ (reused) |/ (regraded) |/' "$T/q.md" > "$T/rg.md"
printf '| Case 1, without skill (regraded) | `t0` | no | not available | none | none |\n' >> "$T/rg.md"
run "$T/rg.md"; ok "$([ $rc = 0 ] && row regraded | grep -q '4/4 (100%) | 1/4 (25%)' && row regraded | grep -q 'not available'; echo $?)" "a regraded cell reads as its status and counts; a regraded run adds no tokens"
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
