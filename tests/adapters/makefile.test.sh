#!/usr/bin/env bash
# Success and failure tests for Makefile adapter targets (install, uninstall, reinstall, sync, check).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
TMP_ROOT="$(mktemp -d)"
trap 'chmod -R u+rwX "$TMP_ROOT" 2>/dev/null || true; rm -rf "$TMP_ROOT"' EXIT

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

assert_fail() {
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then
    echo "FAIL (expected failure): $name" >&2
    fail=$((fail + 1))
  else
    pass=$((pass + 1))
  fi
}

assert_eq() {
  local name="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    pass=$((pass + 1))
  else
    echo "FAIL ($name): expected '$expected', got '$actual'" >&2
    fail=$((fail + 1))
  fi
}

# 1. make help lists the 5 adapter targets
help_out="$(make -s -C "$REPO" help)"
for tgt in install uninstall reinstall sync check; do
  assert_eq "help lists $tgt" "1" "$(printf '%s\n' "$help_out" | grep -E "^[[:space:]]+$tgt[[:space:]]" >/dev/null && echo 1 || echo 0)"
done

# 2. Project scope with ROOT: dry-run, install (defaults: PRINCIPLES=1, SCOPE=project), check, reinstall, uninstall
P1="$TMP_ROOT/p1"
mkdir -p "$P1"
assert_ok "install dry-run project" make -s -C "$REPO" install DRY_RUN=1 ROOT="$P1" AGENTS="antigravity codex" SKILLS="skill-audit" SOURCES="skills"
assert_eq "dry-run writes nothing" "0" "$([ -e "$P1/.agents" ] || [ -e "$P1/AGENTS.md" ] && echo 1 || echo 0)"

assert_ok "install project" make -s -C "$REPO" install ROOT="$P1" YES=1 AGENTS="antigravity codex" SKILLS="skill-audit" SOURCES="skills"
assert_eq "symlink created" "1" "$([ -L "$P1/.agents/skills/skill-audit" ] && echo 1 || echo 0)"
assert_eq "working-principles block written" "1" "$(grep -q 'working-principles begin' "$P1/AGENTS.md" && echo 1 || echo 0)"
assert_ok "check project with measure" make -s -C "$REPO" check ROOT="$P1" MEASURE=1

assert_ok "reinstall project" make -s -C "$REPO" reinstall ROOT="$P1" YES=1 AGENTS="antigravity codex" SKILLS="skill-audit" SOURCES="skills"
assert_eq "symlink present after reinstall" "1" "$([ -L "$P1/.agents/skills/skill-audit" ] && echo 1 || echo 0)"
assert_eq "block present after reinstall" "1" "$(grep -q 'working-principles begin' "$P1/AGENTS.md" && echo 1 || echo 0)"

assert_ok "uninstall project" make -s -C "$REPO" uninstall ROOT="$P1" YES=1 AGENTS="antigravity codex"
assert_eq "symlink removed after uninstall" "0" "$([ -e "$P1/.agents/skills/skill-audit" ] && echo 1 || echo 0)"
assert_eq "AGENTS.md removed after uninstall" "0" "$([ -e "$P1/AGENTS.md" ] && echo 1 || echo 0)"

# 3. MODE=copy, PRINCIPLES=0, and sync
P2="$TMP_ROOT/p2"
mkdir -p "$P2"
assert_ok "install copy without principles" make -s -C "$REPO" install ROOT="$P2" MODE=copy PRINCIPLES=0 YES=1 AGENTS="codex" SKILLS="skill-audit" SOURCES="skills"
assert_eq "copy dir created" "1" "$([ -d "$P2/.agents/skills/skill-audit" ] && [ ! -L "$P2/.agents/skills/skill-audit" ] && echo 1 || echo 0)"
assert_eq "no AGENTS.md when PRINCIPLES=0" "0" "$([ -e "$P2/AGENTS.md" ] && echo 1 || echo 0)"
assert_ok "sync copy project" make -s -C "$REPO" sync ROOT="$P2" YES=1 AGENTS="codex"

# 4. Personal scope defaults in isolated HOME (dry-run checks 3 agents, 3 sources, and principles)
FAKE_HOME="$TMP_ROOT/home"
mkdir -p "$FAKE_HOME"
dry_personal="$(HOME="$FAKE_HOME" make -s -C "$REPO" install DRY_RUN=1)"
assert_eq "default personal antigravity" "1" "$([[ "$dry_personal" == *"install plan (agent=antigravity, scope=personal, root=$FAKE_HOME)"* ]] && echo 1 || echo 0)"
assert_eq "default personal claude-code" "1" "$([[ "$dry_personal" == *"install plan (agent=claude-code, scope=personal, root=$FAKE_HOME)"* ]] && echo 1 || echo 0)"
assert_eq "default personal codex" "1" "$([[ "$dry_personal" == *"install plan (agent=codex, scope=personal, root=$FAKE_HOME)"* ]] && echo 1 || echo 0)"
assert_eq "default includes engineering pack" "1" "$([[ "$dry_personal" == *"packs/engineering/ux-ui-design-review"* ]] && echo 1 || echo 0)"
assert_eq "default includes general pack" "1" "$([[ "$dry_personal" == *"packs/general/deep-research"* ]] && echo 1 || echo 0)"
assert_eq "default includes principles" "1" "$([[ "$dry_personal" == *"working-principles block for"* ]] && echo 1 || echo 0)"
assert_eq "dry-run personal writes nothing" "0" "$([ -e "$FAKE_HOME/.agents" ] || [ -e "$FAKE_HOME/.claude" ] || [ -e "$FAKE_HOME/.gemini" ] && echo 1 || echo 0)"

# 5. Failure cases
assert_fail "unknown agent fails" make -s -C "$REPO" install ROOT="$P1" YES=1 AGENTS="unknown-agent"
assert_fail "uninstall on empty dir fails" make -s -C "$REPO" uninstall ROOT="$TMP_ROOT/empty" YES=1 AGENTS="codex"

echo "makefile.test.sh: $pass passed, $fail failed"
[ "$fail" -eq 0 ]

