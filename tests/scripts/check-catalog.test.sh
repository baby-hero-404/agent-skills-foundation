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

report() { # path version [verdict]: a saved report of the skill named by its folder, grading that version
  mkdir -p "$(dirname "$1")"
  printf '# Report\n\n- **Skill:** `x/%s`, version %s, commit abc, uncommitted changes: no\n- **Verdict:** %s\n' "$(basename "$(dirname "$1")")" "$2" "${3:-PASS}" > "$1"
}

mk() { # a fresh root: skills alpha 0.1.0 and beta 0.2.0 with a matching catalog; pack p with gamma 0.3.0 and an Adopt skill
  rm -rf "$tmp/r"; mkdir -p "$tmp/r/skills/alpha" "$tmp/r/skills/beta" "$tmp/r/docs" "$tmp/r/packs/p/gamma" "$tmp/r/packs/p/adopted"
  printf -- '---\nname: alpha\nmetadata:\n  version: "0.1.0"\n---\n' > "$tmp/r/skills/alpha/SKILL.md"
  printf -- '---\nname: beta\nmetadata:\n  version: "0.2.0"\n---\n' > "$tmp/r/skills/beta/SKILL.md"
  printf -- '---\nname: gamma\nmetadata:\n  version: "0.3.0"\n---\n' > "$tmp/r/packs/p/gamma/SKILL.md"
  printf -- '---\nname: adopted\n---\n' > "$tmp/r/packs/p/adopted/SKILL.md"
  report "$tmp/r/evals/reports/meta/alpha/a.md" 0.1.0
  report "$tmp/r/evals/reports/meta/beta/old.md" 0.1.9
  report "$tmp/r/evals/reports/p/gamma/g.md" 0.3.0
  report "$tmp/r/evals/reports/p/gamma/old.md" 0.2.0
  printf '%s\n' '| Skill | Nhóm | Priority | Phiên bản | Đánh giá |' '| --- | --- | --- | --- | --- |' \
    '| `alpha` | G | P0 | 0.1.0 | PASS: [a.md](../evals/reports/meta/alpha/a.md) |' \
    '| `beta` | G | P1 | 0.2.0 | PASS (bản 0.1.9): [old.md](../evals/reports/meta/beta/old.md) |' > "$tmp/r/docs/catalog.md"
  printf '%s\n' '# Pack p' '' '| Skill | Phương thức | Công việc và đánh giá |' '| --- | --- | --- |' \
    '| [gamma](gamma/SKILL.md) | Adapt | Does g. **0.3.0** [PASS, full](../../evals/reports/p/gamma/g.md). Bản 0.2.0 [PASS](../../evals/reports/p/gamma/old.md). |' \
    '| `adopted` | Adopt | Pinned in pins.md. |' > "$tmp/r/packs/p/README.md"
}
run() { out="$(bash "$script" "$tmp/r" 2>&1)"; code=$?; }

mk; run; check "matching catalog and pack" 0 $code "$out" "2 skills ok, 1 pack skills ok"
mk; sed -i '/`beta`/d' "$tmp/r/docs/catalog.md"; run; check "missing row" 1 $code "$out" "no row for skill beta"
mk; echo '| `beta` | G | P1 | 0.2.0 | PASS |' >> "$tmp/r/docs/catalog.md"; run; check "duplicate row" 1 $code "$out" "2 rows for skill beta"
mk; sed -i 's/| 0.2.0 |/| 0.1.9 |/' "$tmp/r/docs/catalog.md"; run; check "wrong version" 1 $code "$out" "beta: catalog says version '0.1.9'"
mk; echo '| `ghost` | G | P1 | 1.0.0 | PASS |' >> "$tmp/r/docs/catalog.md"; run; check "row without skill" 1 $code "$out" "row for ghost"
mk; rm "$tmp/r/docs/catalog.md"; run; check "missing catalog" 1 $code "$out" "missing"

# Catalog: a PASS claim must link a report of the version it claims.
mk; report "$tmp/r/evals/reports/meta/alpha/a.md" 0.0.9; run; check "catalog PASS links an older report" 1 $code "$out" "docs/catalog.md:3: alpha: PASS for 0.1.0 links ../evals/reports/meta/alpha/a.md, which grades 0.0.9"
mk; report "$tmp/r/evals/reports/meta/beta/old.md" 0.1.8; run; check "catalog 'PASS (bản X)' links another version" 1 $code "$out" "beta: PASS for 0.1.9 links .*, which grades 0.1.8"
mk; rm "$tmp/r/evals/reports/meta/alpha/a.md"; run; check "catalog PASS links a missing report" 1 $code "$out" "alpha: PASS for 0.1.0 links .*, which does not exist"
mk; report "$tmp/r/evals/reports/meta/alpha/a.md" 0.1.0 FAIL; run; check "catalog PASS links a FAIL report" 1 $code "$out" "alpha: PASS links .*, whose Verdict line is not PASS"
mk; report "$tmp/r/evals/reports/meta/alpha/a.md" 0.1.0 "PASS (quick)"; run; check "catalog PASS links a quick PASS" 1 $code "$out" "whose Verdict line is not PASS"
mk; mkdir -p "$tmp/r/evals/reports/meta/other"; report "$tmp/r/evals/reports/meta/other/a.md" 0.1.0; sed -i 's#meta/alpha/a.md#meta/other/a.md#' "$tmp/r/docs/catalog.md"; run; check "catalog PASS links another skill's report" 1 $code "$out" "whose Skill line names another skill"
mk; printf '# No header\n' > "$tmp/r/evals/reports/meta/alpha/a.md"; run; check "catalog PASS links a report without version" 1 $code "$out" "which grades no version"
mk; sed -i 's/| PASS: \[a.md\]/| FAIL: [a.md]/' "$tmp/r/docs/catalog.md"; report "$tmp/r/evals/reports/meta/alpha/a.md" 0.0.9; run; check "catalog FAIL cell is not checked" 0 $code "$out" "skills ok"

# Pack README: the row shows the SKILL.md version, and a PASS right after it links a report of that version.
mk; sed -i 's/"0.3.0"/"0.3.1"/' "$tmp/r/packs/p/gamma/SKILL.md"; run; check "pack row version is stale" 1 $code "$out" "packs/p/README.md:5: gamma: row says 0.3.0, SKILL.md says 0.3.1"
mk; sed -i 's#\*\*0.3.0\*\* \[PASS, full\](../../evals/reports/p/gamma/g.md)#**0.3.0** [PASS, full](../../evals/reports/p/gamma/old.md)#' "$tmp/r/packs/p/README.md"; run; check "pack PASS links an older report" 1 $code "$out" "packs/p/README.md:5: gamma: PASS for 0.3.0 links ../../evals/reports/p/gamma/old.md, which grades 0.2.0"
mk; sed -i 's#\*\*0.3.0\*\* \[PASS, full\](../../evals/reports/p/gamma/g.md)\. ##' "$tmp/r/packs/p/README.md"; run; check "pack row without version" 1 $code "$out" "packs/p/README.md:5: gamma: no version in row"
mk; sed -i '/\[gamma\]/d' "$tmp/r/packs/p/README.md"; run; check "pack skill without row" 1 $code "$out" "packs/p/README.md: no row for skill gamma"
mk; echo '| [ghost](ghost/SKILL.md) | Adapt | **1.0.0** |' >> "$tmp/r/packs/p/README.md"; run; check "pack row without skill" 1 $code "$out" "row for ghost, but packs/p/ghost/SKILL.md does not exist"
mk; sed -i 's/\*\*0.3.0\*\* \[PASS, full\]/**0.3.0** [FAIL, full]/' "$tmp/r/packs/p/README.md"; report "$tmp/r/evals/reports/p/gamma/g.md" 0.2.9; run; check "pack FAIL link is not checked" 0 $code "$out" "1 pack skills ok"

# Catalog: "PASS (bản X, áp cho Y)" applies an earlier PASS after a scripts/-only change (selective-evals spec D11).
mki() { # alpha graded PASS 0.1.0 at a commit, then 0.1.1 with a scripts/ edit, a ticket, and a cell applying the PASS
  mk; mkdir -p "$tmp/r/skills/alpha/scripts" "$tmp/r/skills/alpha/references"
  echo a > "$tmp/r/skills/alpha/scripts/s.sh"; echo r > "$tmp/r/skills/alpha/references/r.md"
  git -C "$tmp/r" init -q && git -C "$tmp/r" add -A && git -C "$tmp/r" -c user.name=t -c user.email=t@l commit -qm i
  sed -i "s/commit abc/commit $(git -C "$tmp/r" rev-parse --short HEAD)/" "$tmp/r/evals/reports/meta/alpha/a.md"
  sed -i 's/"0.1.0"/"0.1.1"/' "$tmp/r/skills/alpha/SKILL.md"; echo b >> "$tmp/r/skills/alpha/scripts/s.sh"
  printf '# Inherit\n\nPASS of 0.1.0 applied to 0.1.1.\n' > "$tmp/r/evals/reports/meta/alpha/2026-12-18-inherit.md"
  sed -i 's#| 0.1.0 | PASS: \[a.md\](../evals/reports/meta/alpha/a.md) |#| 0.1.1 | PASS (bản 0.1.0, áp cho 0.1.1): [a.md](../evals/reports/meta/alpha/a.md), [phiếu](../evals/reports/meta/alpha/2026-12-18-inherit.md) |#' "$tmp/r/docs/catalog.md"
}
mki; run; check "inherited PASS after a scripts/-only change and a version bump" 0 $code "$out" "2 skills ok"
mki; echo s > "$tmp/r/skills/alpha/references/r.md"; run; check "inherited PASS refused when references/ changed" 1 $code "$out" "alpha: PASS of 0.1.0 applied to 0.1.1, but skills/alpha/references/r.md changed since"
mki; echo 'Body.' >> "$tmp/r/skills/alpha/SKILL.md"; run; check "inherited PASS refused when SKILL.md changed beyond its version" 1 $code "$out" "skills/alpha/SKILL.md changed since"
mki; echo n > "$tmp/r/skills/alpha/new.md"; run; check "inherited PASS refused for an untracked file outside scripts/" 1 $code "$out" "skills/alpha/new.md changed since"
mki; sed -i 's#, \[phiếu\]([^)]*)##' "$tmp/r/docs/catalog.md"; run; check "inherited PASS refused without a ticket link" 1 $code "$out" "has no link to a <date>-inherit.md ticket"
mki; rm "$tmp/r/evals/reports/meta/alpha/2026-12-18-inherit.md"; run; check "inherited PASS refused when the ticket is missing" 1 $code "$out" "2026-12-18-inherit.md does not exist"
mki; printf '# Inherit\n\nPASS of 0.1.0.\n' > "$tmp/r/evals/reports/meta/alpha/2026-12-18-inherit.md"; run; check "inherited PASS refused when the ticket does not name Y" 1 $code "$out" "does not name both 0.1.0 and 0.1.1"
mki; mv "$tmp/r/evals/reports/meta/alpha/2026-12-18-inherit.md" "$tmp/r/docs/2026-12-18-inherit.md"; sed -i 's#\[phiếu\]([^)]*)#[phiếu](2026-12-18-inherit.md)#' "$tmp/r/docs/catalog.md"; run; check "inherited PASS refused when the ticket is not beside the report" 1 $code "$out" "is not beside the report"
mki; sed -i 's/áp cho 0.1.1/áp cho 0.1.2/' "$tmp/r/docs/catalog.md"; run; check "inherited PASS refused when Y is not the row version" 1 $code "$out" "applied to 0.1.2, but the row is version 0.1.1"
mki; sed -i 's/uncommitted changes: no/uncommitted changes: yes/' "$tmp/r/evals/reports/meta/alpha/a.md"; run; check "inherited PASS refused when the report graded uncommitted changes" 1 $code "$out" "does not record a commit with \"uncommitted changes: no\""
mki; sed -i 's/version 0.1.0/version 0.0.9/' "$tmp/r/evals/reports/meta/alpha/a.md"; run; check "inherited PASS refused when the report grades another version" 1 $code "$out" "which grades 0.0.9"
mki; sed -i 's/commit [0-9a-f]*,/commit 0000000,/' "$tmp/r/evals/reports/meta/alpha/a.md"; run; check "inherited PASS refused when the report commit is unknown" 1 $code "$out" "commit 0000000 of .* is unknown here"

out="$(bash "$script" "$tmp/none" 2>&1)"; check "no skills dir" 64 $? "$out" "usage"
out="$(bash "$script" a b 2>&1)"; check "too many arguments" 64 $? "$out" "usage"
out="$(bash "$script" "$here" 2>&1)"; check "this repository" 0 $? "$out" "pack skills ok"

echo "check-catalog.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
