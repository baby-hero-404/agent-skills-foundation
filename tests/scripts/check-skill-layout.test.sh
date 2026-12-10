#!/usr/bin/env bash
# Success and failure tests for scripts/check-skill-layout.sh (E9, E12, E15).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
SCRIPT="$ROOT_DIR/scripts/check-skill-layout.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

pass=0
fail=0

assert_ok() {
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then
    pass=$((pass + 1))
  else
    echo "FAIL (expected ok): $name" >&2
    fail=$((fail + 1))
  fi
}

assert_fail_msg() {
  local name="$1" needle="$2"; shift 2
  local out
  if out="$("$@" 2>&1)"; then
    echo "FAIL (expected failure): $name" >&2
    fail=$((fail + 1))
  elif grep -qF "$needle" <<<"$out"; then
    pass=$((pass + 1))
  else
    echo "FAIL ($name): expected '$needle' in '$out'" >&2
    fail=$((fail + 1))
  fi
}

make_valid_repo() {
  local r="$1"
  rm -rf "$r"
  mkdir -p "$r/skills/alpha/references" "$r/skills/alpha/scripts" "$r/skills/alpha/assets" \
    "$r/packs/engineering/beta" "$r/extensions/myext/skills/gamma" \
    "$r/evals/cases/meta/alpha" "$r/evals/cases/engineering/beta" "$r/evals/cases/myext/gamma" \
    "$r/evals/workflows/onboard" "$r/evals/reports/meta/orphan-old" \
    "$r/tests/skills/alpha" "$r/tests/packs/engineering/beta" "$r/tests/scripts" "$r/tests/adapters"
  printf -- '---\nname: alpha\ndescription: Alpha.\n---\nSee [ref](references/x.md) and [sc](scripts/run.sh).\n' > "$r/skills/alpha/SKILL.md"
  printf 'See [script](../scripts/run.sh).\n' > "$r/skills/alpha/references/x.md"
  printf '#!/usr/bin/env bash\ncase "$1" in /*|*/../*|../*) exit 1 ;; esac\n' > "$r/skills/alpha/scripts/run.sh"
  printf 'MIT\n' > "$r/skills/alpha/LICENSE"
  printf -- '---\nname: beta\ndescription: Beta.\n---\n' > "$r/packs/engineering/beta/SKILL.md"
  printf -- '---\nname: gamma\ndescription: Gamma.\n---\n' > "$r/extensions/myext/skills/gamma/SKILL.md"
  printf '# cases\n' > "$r/evals/cases/meta/alpha/cases.md"
  printf '# cases\n' > "$r/evals/cases/engineering/beta/cases.md"
  printf '# cases\n' > "$r/evals/cases/myext/gamma/cases.md"
  printf '# wf\n' > "$r/evals/workflows/onboard/cases.md"
  printf 'old report\n' > "$r/evals/reports/meta/orphan-old/2026-01-01.md"
  printf '#!/usr/bin/env bash\n' > "$r/tests/skills/alpha/run.test.sh"
  printf '#!/usr/bin/env bash\n' > "$r/tests/packs/engineering/beta/b.test.sh"
}

R="$TMP/repo"

# 1. Valid repo passes (including ../scripts/run.sh inside references/x.md, glob */../* in scripts, and orphan historical reports)
make_valid_repo "$R"
assert_ok "valid layout passes" bash "$SCRIPT" "$R"

# 2. Skill folder containing evals/ or tests/ fails (E12a)
make_valid_repo "$R"
mkdir -p "$R/skills/alpha/evals"
assert_fail_msg "evals/ inside skill rejected" "forbidden 'evals/' inside skill folder" bash "$SCRIPT" "$R"

make_valid_repo "$R"
mkdir -p "$R/skills/alpha/tests"
assert_fail_msg "tests/ inside skill rejected" "forbidden 'tests/' inside skill folder" bash "$SCRIPT" "$R"

# 3. Unexpected file in skill folder fails (E12a)
make_valid_repo "$R"
printf 'x\n' > "$R/skills/alpha/notes.txt"
assert_fail_msg "unexpected file in skill rejected" "unexpected entry in skill folder" bash "$SCRIPT" "$R"

# 4. Relative path escaping skill folder fails (E12b)
make_valid_repo "$R"
printf '\nSee [leak](../z).\n' >> "$R/skills/alpha/SKILL.md"
assert_fail_msg "SKILL.md ../z link rejected" "escapes skill folder" bash "$SCRIPT" "$R"

make_valid_repo "$R"
printf '\nSee `../z`.\n' >> "$R/skills/alpha/SKILL.md"
assert_fail_msg "SKILL.md plain ../z token rejected" "escapes skill folder" bash "$SCRIPT" "$R"

make_valid_repo "$R"
printf '\nSee ../../z.\n' >> "$R/skills/alpha/references/x.md"
assert_fail_msg "references/ ../../z rejected" "escapes skill folder" bash "$SCRIPT" "$R"

# 5. Duplicate skill name fails (E9)
make_valid_repo "$R"
mkdir -p "$R/packs/engineering/alpha" "$R/evals/cases/engineering/alpha"
printf -- '---\nname: alpha\ndescription: Dup.\n---\n' > "$R/packs/engineering/alpha/SKILL.md"
printf '# cases\n' > "$R/evals/cases/engineering/alpha/cases.md"
assert_fail_msg "duplicate skill name rejected" "duplicate skill name 'alpha'" bash "$SCRIPT" "$R"

# 6. Reserved namespaces & pack collision fail (E12d)
for bad_ns in meta workflows comparisons; do
  make_valid_repo "$R"
  mkdir -p "$R/extensions/$bad_ns"
  assert_fail_msg "reserved namespace $bad_ns rejected" "reserved namespace '$bad_ns'" bash "$SCRIPT" "$R"
done

make_valid_repo "$R"
mkdir -p "$R/extensions/engineering"
assert_fail_msg "extension colliding with pack name rejected" "namespace collision 'engineering'" bash "$SCRIPT" "$R"

# 7. Orphan cases, workflow missing cases.md, orphan tests fail (E15)
make_valid_repo "$R"
mkdir -p "$R/evals/cases/meta/ghost"
assert_fail_msg "orphan evals cases rejected" "orphan evals cases" bash "$SCRIPT" "$R"

make_valid_repo "$R"
mkdir -p "$R/evals/workflows/empty-wf"
assert_fail_msg "workflow missing cases.md rejected" "workflow folder missing cases.md" bash "$SCRIPT" "$R"

make_valid_repo "$R"
mkdir -p "$R/tests/skills/ghost"
assert_fail_msg "orphan skill tests rejected" "orphan skill tests" bash "$SCRIPT" "$R"

make_valid_repo "$R"
mkdir -p "$R/tests/packs/engineering/ghost"
assert_fail_msg "orphan pack skill tests rejected" "orphan pack skill tests" bash "$SCRIPT" "$R"

# 8. Usage exit 64
if bash "$SCRIPT" "$R" extra >/dev/null 2>&1; then
  echo "FAIL: extra arg should exit 64" >&2
  fail=$((fail + 1))
else
  rc=$?
  if [ "$rc" -eq 64 ]; then pass=$((pass + 1)); else echo "FAIL: expected exit 64, got $rc" >&2; fail=$((fail + 1)); fi
fi

echo "check-skill-layout.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]

