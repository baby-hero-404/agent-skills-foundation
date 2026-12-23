#!/usr/bin/env bash
# Compare the with-skill and without-skill arms of saved evaluation reports: criteria passed and tokens.
# Reads only the report files it is given, never writes, never uses the network. Needs bash, coreutils and awk.
# Input: the Results table (| <N>. <title> | <type> | <with> | <without> |, cells like "fail (9/10, 0/1)")
# and the run table (| Run | ... | Tokens | ... |, rows | Case <N>, with skill | ...), with the Tokens column found by its header.

set -o pipefail

usage() {
  cat <<'EOF'
compare.sh <report.md>...
  One row per report, then a total row when there are two or more reports.
  Only should-trigger cases whose two arms both ran (pass or fail) are compared; blocked and not-run arms are
  listed under "excluded". Tokens are compared only for paired cases where both arms report a number.
  Criteria are compared only when both arms give their own count; each arm keeps its own total. A cell with no
  count, or with a repeat rate such as "fail (2/3 runs)", leaves its case out of the criteria figures and is listed
  under "excluded" as "no criteria count". "Token overhead" is (with - without) / without. "Tokens per passed
  criterion" divides tokens by criteria passed in cases with tokens and criteria counts in both arms. When an arm
  of a case has several run rows (repeats), its tokens are the mean per run, rounded, so an arm run twice is not
  compared as if it cost twice as much. Tokens spent on blocked runs are counted separately, in full.
Exit: 0 ok, 1 a report has no Results table, 64 usage.
EOF
}
case "${1:-}" in ''|-h|--help) [ -n "${1:-}" ] && { usage; exit 0; }; usage >&2; exit 64 ;; -*) usage >&2; exit 64 ;; esac
for f in "$@"; do [ -f "$f" ] || { echo "not a file: $f" >&2; exit 1; }; done

awk '
function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function cell(s,   r) {            # "fail (9/10, 0/1)" -> status, crit passed, crit total; "fail (2/3 runs)" -> no count
  s = trim(s); r = s; sub(/[ (].*/, "", r); st = r
  cp = ""; ct = ""
  if (s ~ /\([0-9]+\/[0-9]+ runs?[,)]/) return
  if (match(s, /\([0-9]+\/[0-9]+/)) { split(substr(s, RSTART + 1, RLENGTH - 1), a, "/"); cp = a[1] + 0; ct = a[2] + 0 }
}
function pct(a, b) { return b > 0 ? sprintf("%.0f%%", 100 * a / b) : "n/a" }
function pp(a, ta, b, tb) { return (ta > 0 && tb > 0) ? sprintf("%+.0f pp", 100 * a / ta - 100 * b / tb) : "not available" }   # no paired criteria: no difference to show
function num(n) { return n == "" ? "not available" : n }
function flush(   i, n, k, line, ex, tpw, tpo, ov, cc) {
  if (file == "") return
  if (!seen) { bad = 1; printf "%s: no Results table\n", file > "/dev/stderr"; return }
  cw = 0; co = 0; ttw = 0; tto = 0; kw = 0; ko = 0; k = 0; tw = 0; to = 0; twc = 0; toc = 0; tcw = 0; tco = 0; tk = 0; tkc = 0; ex = ""; bt = 0
  for (n = 1; n <= maxn; n++) { if (!(n in typ)) continue
    if (stw[n] == "blocked" && (n SUBSEP "w") in tok) bt += tok[n, "w"]
    if (sto[n] == "blocked" && (n SUBSEP "o") in tok) bt += tok[n, "o"]
    if ((n SUBSEP "w") in tok) tok[n, "w"] = int(tok[n, "w"] / tkn[n, "w"] + 0.5)   # mean per run: repeats compare fairly
    if ((n SUBSEP "o") in tok) tok[n, "o"] = int(tok[n, "o"] / tkn[n, "o"] + 0.5)
    if (typ[n] !~ /^should trigger/) continue
    if (stw[n] !~ /^(pass|fail)$/ || sto[n] !~ /^(pass|fail)$/) {
      ex = ex (ex == "" ? "" : ", ") n " (" (stw[n] ~ /^(pass|fail)$/ ? "without: " sto[n] : "with: " stw[n]) ")"; continue
    }
    k++; kw += (stw[n] == "pass"); ko += (sto[n] == "pass")
    cc = (pw[n] != "" && po[n] != "")
    if (cc) { cw += pw[n]; co += po[n]; ttw += tw_[n]; tto += to_[n] }
    else ex = ex (ex == "" ? "" : ", ") n " (no criteria count: " (pw[n] == "" && po[n] == "" ? "both arms" : (pw[n] == "" ? "with" : "without")) ")"
    if ((n SUBSEP "w") in tok && (n SUBSEP "o") in tok) {
      tk++; tw += tok[n, "w"]; to += tok[n, "o"]
      if (cc) { tkc++; twc += tok[n, "w"]; toc += tok[n, "o"]; tcw += pw[n]; tco += po[n] }
    }
  }
  ov  = (tk && to > 0) ? sprintf("%+.0f%%", 100 * (tw - to) / to) : "not available"
  tpw = (tkc && tcw > 0) ? sprintf("%.0f", twc / tcw) : (tkc ? "no criterion passed" : "not available")
  tpo = (tkc && tco > 0) ? sprintf("%.0f", toc / tco) : (tkc ? "no criterion passed" : "not available")
  printf "| %s | %d | %d/%d (%s) | %d/%d (%s) | %s | %d/%d | %d/%d | %s | %s | %s | %s / %s | %s | %s | %s |\n", \
    skill, k, cw, ttw, pct(cw, ttw), co, tto, pct(co, tto), pp(cw, ttw, co, tto), kw, k, ko, k, \
    (tk ? tk "/" k : "0/" k), (tk ? tw : "not available"), (tk ? to : "not available"), tpw, tpo, ov, bt, (ex == "" ? "none" : ex)
  S_k += k; S_cw += cw; S_co += co; S_ttw += ttw; S_tto += tto; S_kw += kw; S_ko += ko; S_tk += tk; S_tw += tw; S_to += to
  S_twc += twc; S_toc += toc; S_tcw += tcw; S_tco += tco; S_bt += bt; S_n++
}
BEGIN {
  print "| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |"
  print "| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |"
}
FNR == 1 { flush(); file = FILENAME; skill = FILENAME; seen = 0; maxn = 0; tc = 0; delete typ; delete stw; delete sto; delete pw; delete po; delete tw_; delete to_; delete tok; delete tkn }
/^# Evaluation: / { skill = $0; sub(/^# Evaluation: /, "", skill); skill = trim(skill) }
/^\| [0-9]+\. / {
  split($0, c, "|"); n = trim(c[2]); sub(/\..*/, "", n); typ[n] = trim(c[3]); seen = 1; if (n + 0 > maxn) maxn = n + 0
  cell(c[4]); stw[n] = st; pw[n] = cp; tw_[n] = ct
  cell(c[5]); sto[n] = st; po[n] = cp; to_[n] = ct
}
/^\| Run \|/ { tc = 0; n = split($0, c, "|"); for (i = 2; i < n; i++) if (trim(c[i]) == "Tokens") tc = i }
/^\| Case [0-9]+, (with|without) skill \|/ {
  split($0, c, "|"); n = trim(c[2]); arm = (n ~ /without/) ? "o" : "w"; sub(/^Case /, "", n); sub(/,.*/, "", n)
  if (tc) { t = trim(c[tc]); if (t ~ /^[0-9][0-9]?[0-9]?(,[0-9][0-9][0-9])+$/) gsub(/,/, "", t); if (t ~ /^[0-9]+$/) { tok[n, arm] += t; tkn[n, arm]++ } }
}
END {
  flush()
  if (S_n > 1) {
    printf "| **Total (%d reports)** | %d | %d/%d (%s) | %d/%d (%s) | %s | %d/%d | %d/%d | %d/%d | %d | %d | %s / %s | %s | %d | |\n", \
      S_n, S_k, S_cw, S_ttw, pct(S_cw, S_ttw), S_co, S_tto, pct(S_co, S_tto), pp(S_cw, S_ttw, S_co, S_tto), S_kw, S_k, S_ko, S_k, \
      S_tk, S_k, S_tw, S_to, (S_tcw ? sprintf("%.0f", S_twc / S_tcw) : "n/a"), (S_tco ? sprintf("%.0f", S_toc / S_tco) : "n/a"), \
      (S_to > 0 ? sprintf("%+.0f%%", 100 * (S_tw - S_to) / S_to) : "not available"), S_bt
  }
  exit bad
}
' "$@"
