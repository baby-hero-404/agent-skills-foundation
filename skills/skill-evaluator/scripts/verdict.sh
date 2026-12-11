#!/usr/bin/env bash
# Read a completed run plan; print the report verdict. Needs bash and awk.
if [[ $# != 2 || ( $1 != full && $1 != quick ) ]]; then
  echo 'usage: verdict.sh full|quick <plan>' >&2; exit 64
fi
[[ -r $2 && -f $2 ]] || { echo "cannot read plan: $2" >&2; exit 1; }
awk -v mode="$1" '
  !NF { next }
  NF < 3 || $1 !~ /^(with|without)$/ || $2 !~ /^(pass|fail|blocked|reused)$/ || ($2 == "reused" && mode != "quick") {
    print "unfinished or invalid plan row: " NR > "/dev/stderr"; invalid = 1; exit 1
  }
  $2 != "reused" { selected++ }
  $1 == "with" { with_rows++; if ($2 == "fail") failed = 1; if ($2 == "blocked") blocked = 1 }
  END {
    if (invalid) exit 1
    if (!selected || (mode == "full" && !with_rows)) { print "no eligible run plan" > "/dev/stderr"; exit 1 }
    print (failed ? "FAIL" : blocked ? "INCOMPLETE" : "PASS") (mode == "quick" ? " (quick)" : "")
  }
' < "$2"
