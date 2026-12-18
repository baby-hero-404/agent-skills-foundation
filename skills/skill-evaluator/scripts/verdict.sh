#!/usr/bin/env bash
# Read a completed run plan; print the report verdict. Needs bash and awk.
# A case with a without line (run, blocked or reused) is should-trigger: it passes when at least two thirds of its
# with-skill runs pass. Any other case needs every with-skill run to pass. Blocked runs count as unknown: a case they
# could still tip either way is undecided (INCOMPLETE). Across should-trigger cases, a with-skill pass rate below the
# without-skill pass rate is FAIL: the skill made the task worse. Reused rows (quick mode) never count. A quick plan with
# a blocked row and no with-skill row that ran or was regraded is INCOMPLETE, never PASS.
if [[ $# != 2 || ( $1 != full && $1 != quick ) ]]; then
  echo 'usage: verdict.sh full|quick <plan>' >&2; exit 64
fi
[[ -r $2 && -f $2 ]] || { echo "cannot read plan: $2" >&2; exit 1; }
awk -v mode="$1" '
  !NF { next }
  NF < 3 || $1 !~ /^(with|without)$/ || $2 !~ /^(pass|fail|blocked|reused)$/ || ($2 == "reused" && mode != "quick") || !match($3, /^case-[0-9]+/) {
    print "unfinished or invalid plan row: " NR > "/dev/stderr"; invalid = 1; exit 1
  }
  {
    c = substr($3, RSTART, RLENGTH)
    if ($1 == "without") trigger[c] = 1
    if ($2 == "reused") next
    selected++
    if ($2 == "blocked") blocked_rows++
    if ($1 == "with") { with_rows++; seen[c] = 1; n[c]++; if ($2 == "pass") p[c]++; if ($2 == "blocked") b[c]++ }
    else if ($2 == "pass") wo_pass++
    else if ($2 == "fail") wo_fail++
  }
  END {
    if (invalid) exit 1
    if (!selected || (mode == "full" && !with_rows)) { print "no eligible run plan" > "/dev/stderr"; exit 1 }
    # Quick: a needed run was blocked and no with-skill run ran or was regraded, so nothing decides anything: not PASS.
    if (!with_rows && blocked_rows) blocked = 1
    for (c in seen) {
      if (trigger[c]) {
        if (p[c] * 3 >= n[c] * 2) { } else if ((p[c] + b[c]) * 3 < n[c] * 2) failed = 1; else blocked = 1
        w_pass += p[c]; w_fail += n[c] - p[c] - b[c]
      } else if (p[c] + b[c] < n[c]) failed = 1
      else if (b[c]) blocked = 1
    }
    # Compare pass rates: w_pass / (w_pass + w_fail) < wo_pass / (wo_pass + wo_fail), cross-multiplied.
    if (w_pass + w_fail && wo_pass + wo_fail && w_pass * (wo_pass + wo_fail) < wo_pass * (w_pass + w_fail)) failed = 1
    print (failed ? "FAIL" : blocked ? "INCOMPLETE" : "PASS") (mode == "quick" ? " (quick)" : "")
  }
' < "$2"
