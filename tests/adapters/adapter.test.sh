#!/usr/bin/env bash
# Success and failure tests for adapters/adapter.sh in isolated temporary folders (Skill Standard B7).
set -euo pipefail

ADAPTER_SH="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)/adapters/adapter.sh"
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

make_skill() {
  local base="$1" name="$2"
  mkdir -p "$base/$name/scripts" "$base/$name/references"
  printf -- '---\nname: %s\ndescription: Test skill %s.\n---\n\n# %s\n' "$name" "$name" "$name" > "$base/$name/SKILL.md"
  printf '#!/usr/bin/env bash\necho ok\n' > "$base/$name/scripts/run.sh"
  printf 'ref\n' > "$base/$name/references/ref.md"
}

SRC_DIR="$TMP_ROOT/sources/skills"
make_skill "$SRC_DIR" "alpha"

# 1. Dry-run, install, check, uninstall (project with AGENTS.md)
P1="$TMP_ROOT/p1"
mkdir -p "$P1"
printf '# Project rules\n' > "$P1/AGENTS.md"
assert_ok "dry-run install" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P1" --skill alpha --dry-run
assert_eq "dry-run creates nothing" "0" "$([ -e "$P1/.claude" ] || [ -e "$P1/CLAUDE.md" ] || [ -e "$P1/.agents" ] && echo 1 || echo 0)"
assert_ok "install project" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P1" --skill alpha --yes
assert_eq "symlink created" "1" "$([ -L "$P1/.claude/skills/alpha" ] && echo 1 || echo 0)"
assert_eq "CLAUDE.md content" "@AGENTS.md" "$(cat "$P1/CLAUDE.md")"
assert_ok "check ok" bash "$ADAPTER_SH" check --root "$P1"
assert_ok "uninstall dry-run" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P1" --dry-run
assert_eq "uninstall dry-run keeps symlink" "1" "$([ -L "$P1/.claude/skills/alpha" ] && echo 1 || echo 0)"
assert_ok "uninstall project" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P1" --yes
assert_eq "clean after uninstall" "0" "$([ -e "$P1/.claude" ] || [ -e "$P1/CLAUDE.md" ] || [ -e "$P1/.agents" ] && echo 1 || echo 0)"

# 2. Missing write permission
P_RO="$TMP_ROOT/p_ro"
mkdir -p "$P_RO"
chmod 555 "$P_RO"
assert_fail "read-only root fails" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P_RO" --skill alpha --yes
chmod 755 "$P_RO"

# 3. Existing targets: custom CLAUDE.md, colliding skill dir, exact match adopted as user
P3="$TMP_ROOT/p3"
mkdir -p "$P3/.claude/skills/alpha"
printf '# Project rules\n' > "$P3/AGENTS.md"
printf 'Custom user CLAUDE\n' > "$P3/CLAUDE.md"
printf 'custom\n' > "$P3/.claude/skills/alpha/SKILL.md"
assert_ok "install with custom existing targets skips them" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P3" --skill alpha --yes
assert_eq "custom CLAUDE.md preserved" "Custom user CLAUDE" "$(cat "$P3/CLAUDE.md")"
assert_eq "custom skill preserved" "custom" "$(cat "$P3/.claude/skills/alpha/SKILL.md")"

P3B="$TMP_ROOT/p3b"
mkdir -p "$P3B/.claude/skills"
printf '# Project rules\n' > "$P3B/AGENTS.md"
printf '@AGENTS.md\n' > "$P3B/CLAUDE.md"
ln -s "$SRC_DIR/alpha" "$P3B/.claude/skills/alpha"
assert_ok "install adopts exact user matches" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P3B" --skill alpha --yes
assert_ok "uninstall keeps user-owned matches" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P3B" --yes
assert_eq "user CLAUDE.md kept" "1" "$([ -f "$P3B/CLAUDE.md" ] && echo 1 || echo 0)"
assert_eq "user symlink kept" "1" "$([ -L "$P3B/.claude/skills/alpha" ] && echo 1 || echo 0)"

# 4. Parent dir is symlink escaping allowed root
P4="$TMP_ROOT/p4"
OUTSIDE="$TMP_ROOT/outside"
mkdir -p "$P4/.claude" "$OUTSIDE"
ln -s "$OUTSIDE" "$P4/.claude/skills"
assert_fail "reject escaping parent symlink" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P4" --skill alpha --yes
assert_eq "nothing written outside" "0" "$([ -e "$OUTSIDE/alpha" ] && echo 1 || echo 0)"

# 5. Source outside allowed root (valid checkout) vs escaping link / missing SKILL.md
BAD_SRC="$TMP_ROOT/bad_src"
mkdir -p "$BAD_SRC/noskill" "$BAD_SRC/escape"
ln -s "$OUTSIDE" "$BAD_SRC/escape/leak"
printf -- '---\nname: escape\ndescription: bad\n---\n' > "$BAD_SRC/escape/SKILL.md"
assert_fail "reject missing SKILL.md" bash "$ADAPTER_SH" install --agent claude-code --source "$BAD_SRC" --root "$P1" --skill noskill --yes
assert_fail "reject escaping internal symlink in source" bash "$ADAPTER_SH" install --agent claude-code --source "$BAD_SRC" --root "$P1" --skill escape --yes

# 6. Reinstall idempotent + preserves ownership + uninstall removes all
assert_ok "reinstall 1" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P1" --skill alpha --yes
assert_ok "reinstall 2" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P1" --skill alpha --yes
assert_ok "uninstall after reinstall" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P1" --yes
assert_eq "clean after reinstall+uninstall" "0" "$([ -e "$P1/.claude" ] || [ -e "$P1/CLAUDE.md" ] && echo 1 || echo 0)"

# 7. Two simulated adapters sharing a path + user-owned path preserved
P7="$TMP_ROOT/p7"
mkdir -p "$P7"
MANIFEST_PY="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)/adapters/lib/manifest.py"
assert_ok "agent A install shared path" python3 "$MANIFEST_PY" install --agent sim-a --source "$SRC_DIR" --scope project --root "$P7" --skills-dir ".agents/skills" --skill alpha --yes
assert_ok "agent B install shared path" python3 "$MANIFEST_PY" install --agent sim-b --source "$SRC_DIR" --scope project --root "$P7" --skills-dir ".agents/skills" --skill alpha --yes
assert_ok "uninstall A keeps shared" python3 "$MANIFEST_PY" uninstall --agent sim-a --root "$P7" --yes
assert_eq "shared still exists after A removed" "1" "$([ -L "$P7/.agents/skills/alpha" ] && echo 1 || echo 0)"
assert_ok "uninstall B removes shared" python3 "$MANIFEST_PY" uninstall --agent sim-b --root "$P7" --yes
assert_eq "shared removed after last adapter" "0" "$([ -e "$P7/.agents/skills/alpha" ] && echo 1 || echo 0)"

# 8. Post-install parent turned into escaping symlink -> check/uninstall refuse
P8="$TMP_ROOT/p8"
mkdir -p "$P8"
assert_ok "install p8" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P8" --skill alpha --yes
rm -rf "$P8/.claude/skills"
ln -s "$OUTSIDE" "$P8/.claude/skills"
assert_fail "check refuses escaped parent" bash "$ADAPTER_SH" check --root "$P8"
assert_fail "uninstall refuses escaped parent" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P8" --yes

# 9. Project without AGENTS.md
P9="$TMP_ROOT/p9"
mkdir -p "$P9"
assert_ok "install without AGENTS.md" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P9" --skill alpha --yes
assert_eq "no AGENTS.md created" "0" "$([ -e "$P9/AGENTS.md" ] && echo 1 || echo 0)"
assert_eq "no CLAUDE.md created" "0" "$([ -e "$P9/CLAUDE.md" ] && echo 1 || echo 0)"

# 10. User edits CLAUDE.md and retargets symlink -> uninstall keeps both and warns
P10="$TMP_ROOT/p10"
mkdir -p "$P10"
printf '# rules\n' > "$P10/AGENTS.md"
assert_ok "install p10" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P10" --skill alpha --yes
printf '@AGENTS.md\n# user edit\n' > "$P10/CLAUDE.md"
rm "$P10/.claude/skills/alpha"
mkdir -p "$TMP_ROOT/other_target"
ln -s "$TMP_ROOT/other_target" "$P10/.claude/skills/alpha"
assert_fail "uninstall warns and keeps modified files" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P10" --yes
assert_eq "edited CLAUDE.md kept" "1" "$([ -f "$P10/CLAUDE.md" ] && echo 1 || echo 0)"
assert_eq "retargeted symlink kept" "1" "$([ -L "$P10/.claude/skills/alpha" ] && echo 1 || echo 0)"

# 11. Missing or corrupt manifest
P11="$TMP_ROOT/p11"
mkdir -p "$P11/.agents"
assert_fail "uninstall missing manifest fails" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P11" --yes
printf '{corrupt' > "$P11/.agents/.foundation-adapter-manifest.json"
assert_fail "check corrupt manifest fails" bash "$ADAPTER_SH" check --root "$P11"
assert_fail "uninstall corrupt manifest fails" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P11" --yes

# 12. Copy mode + D12 3-way sync (source change, local change, conflict, add/delete)
P12="$TMP_ROOT/p12"
SRC12="$TMP_ROOT/src12"
mkdir -p "$P12"
make_skill "$SRC12" "beta"
assert_ok "install copy mode" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC12" --root "$P12" --skill beta --mode copy --yes
# 12a. Source only changes + adds file + deletes file
printf 'updated ref\n' > "$SRC12/beta/references/ref.md"
printf 'new\n' > "$SRC12/beta/references/extra.md"
rm "$SRC12/beta/scripts/run.sh"
assert_ok "sync source changes" bash "$ADAPTER_SH" sync --root "$P12" --yes
assert_eq "synced updated file" "updated ref" "$(cat "$P12/.claude/skills/beta/references/ref.md")"
assert_eq "synced added file" "new" "$(cat "$P12/.claude/skills/beta/references/extra.md")"
assert_eq "synced deleted file" "0" "$([ -e "$P12/.claude/skills/beta/scripts/run.sh" ] && echo 1 || echo 0)"
# 12b. Local only edit preserved
printf 'local edit\n' > "$P12/.claude/skills/beta/references/extra.md"
assert_ok "sync keeps local edit" bash "$ADAPTER_SH" sync --root "$P12" --yes
assert_eq "local edit preserved" "local edit" "$(cat "$P12/.claude/skills/beta/references/extra.md")"
# 12c. Both sides change -> conflict exits non-zero and preserves copy
printf 'src conflict\n' > "$SRC12/beta/references/extra.md"
assert_fail "sync detects both-sides conflict" bash "$ADAPTER_SH" sync --root "$P12" --yes
assert_eq "conflict keeps local copy" "local edit" "$(cat "$P12/.claude/skills/beta/references/extra.md")"

# 13. Phase 4b agents: codex and antigravity sharing .agents/skills + personal paths
P13="$TMP_ROOT/p13"
mkdir -p "$P13"
printf '# Project rules\n' > "$P13/AGENTS.md"
assert_ok "install codex project" bash "$ADAPTER_SH" install --agent codex --source "$SRC_DIR" --root "$P13" --skill alpha --yes
assert_eq "codex no rule file created" "0" "$([ -e "$P13/CLAUDE.md" ] || [ -e "$P13/GEMINI.md" ] && echo 1 || echo 0)"
assert_ok "install antigravity project" bash "$ADAPTER_SH" install --agent antigravity --source "$SRC_DIR" --root "$P13" --skill alpha --yes
assert_ok "check shared .agents/skills" bash "$ADAPTER_SH" check --root "$P13"
assert_ok "uninstall codex keeps shared skill" bash "$ADAPTER_SH" uninstall --agent codex --root "$P13" --yes
assert_eq "shared skill still present for antigravity" "1" "$([ -L "$P13/.agents/skills/alpha" ] && echo 1 || echo 0)"
assert_ok "uninstall antigravity removes shared skill" bash "$ADAPTER_SH" uninstall --agent antigravity --root "$P13" --yes
assert_eq "p13 clean after all uninstalled" "0" "$([ -e "$P13/.agents" ] && echo 1 || echo 0)"

# 14. Personal scope paths (no rule files created)
HOME14="$TMP_ROOT/home14"
mkdir -p "$HOME14"
assert_ok "codex personal install" bash "$ADAPTER_SH" install --agent codex --scope personal --source "$SRC_DIR" --root "$HOME14" --skill alpha --yes
assert_eq "codex personal path" "1" "$([ -L "$HOME14/.agents/skills/alpha" ] && echo 1 || echo 0)"
assert_ok "antigravity personal install" bash "$ADAPTER_SH" install --agent antigravity --scope personal --source "$SRC_DIR" --root "$HOME14" --skill alpha --yes
assert_eq "antigravity personal path" "1" "$([ -L "$HOME14/.gemini/config/skills/alpha" ] && echo 1 || echo 0)"
assert_ok "codex personal uninstall" bash "$ADAPTER_SH" uninstall --agent codex --scope personal --root "$HOME14" --yes
assert_ok "antigravity personal uninstall" bash "$ADAPTER_SH" uninstall --agent antigravity --scope personal --root "$HOME14" --yes
assert_eq "home14 clean" "0" "$([ -e "$HOME14/.agents" ] || [ -e "$HOME14/.gemini" ] && echo 1 || echo 0)"

# 15. A lock left by a killed process is reclaimed; a lock held by a live process is not
make_skill "$SRC_DIR" "beta"; make_skill "$SRC_DIR" "gamma"; make_skill "$SRC_DIR" "delta"
P15="$TMP_ROOT/p15"
mkdir -p "$P15"
LOCK15="$P15/.agents/.foundation-adapter-manifest.lock"
assert_ok "install before lock tests" bash "$ADAPTER_SH" install --agent codex --source "$SRC_DIR" --root "$P15" --skill alpha --yes
assert_eq "normal run leaves no lock" "0" "$([ -e "$LOCK15" ] && echo 1 || echo 0)"
sleep 0 & dead_pid=$!
wait "$dead_pid"
mkdir "$LOCK15"; printf '%s' "$dead_pid" > "$LOCK15/pid"
assert_ok "lock of a dead process is reclaimed" bash "$ADAPTER_SH" install --agent codex --source "$SRC_DIR" --root "$P15" --skill beta --yes
assert_eq "reclaimed lock is released" "0" "$([ -e "$LOCK15" ] && echo 1 || echo 0)"
mkdir "$LOCK15"; printf '%s' "$$" > "$LOCK15/pid"
assert_fail "lock of a live process is respected" bash "$ADAPTER_SH" install --agent codex --source "$SRC_DIR" --root "$P15" --skill gamma --yes
assert_eq "live lock is left in place" "1" "$([ -d "$LOCK15" ] && echo 1 || echo 0)"
rm -rf "$LOCK15"; mkdir "$LOCK15"
assert_fail "fresh lock without a pid is respected" bash "$ADAPTER_SH" install --agent codex --source "$SRC_DIR" --root "$P15" --skill gamma --yes
touch -d '5 minutes ago' "$LOCK15"
assert_ok "old lock without a pid is reclaimed" bash "$ADAPTER_SH" install --agent codex --source "$SRC_DIR" --root "$P15" --skill delta --yes
assert_eq "old lock is released" "0" "$([ -e "$LOCK15" ] && echo 1 || echo 0)"

# 16. E1/E12/B8: symlink and copy produce identical file trees without evals/ or tests/ across all three agents;
#     copy mode also strips legacy evals/ and tests/ if present in an external source.
tree_rel_files() { (cd "$1" && find -L . -type f | LC_ALL=C sort); }
LEGACY_SRC="$TMP_ROOT/legacy_src"
make_skill "$LEGACY_SRC" "leg"
mkdir -p "$LEGACY_SRC/leg/evals/files/case-1" "$LEGACY_SRC/leg/tests"
printf '# cases\n' > "$LEGACY_SRC/leg/evals/cases.md"
printf 'fx\n' > "$LEGACY_SRC/leg/evals/files/case-1/a.txt"
printf '#!/usr/bin/env bash\n' > "$LEGACY_SRC/leg/tests/leg.test.sh"

for ag in claude-code codex antigravity; do
  case "$ag" in
    claude-code) sdir=".claude/skills" ;;
    codex|antigravity) sdir=".agents/skills" ;;
  esac
  P_SYM="$TMP_ROOT/p16_sym_$ag"
  P_CPY="$TMP_ROOT/p16_cpy_$ag"
  P_LEG="$TMP_ROOT/p16_leg_$ag"
  mkdir -p "$P_SYM" "$P_CPY" "$P_LEG"
  assert_ok "$ag symlink install (clean skill)" bash "$ADAPTER_SH" install --agent "$ag" --source "$SRC_DIR" --root "$P_SYM" --skill alpha --mode symlink --yes
  assert_ok "$ag copy install (clean skill)" bash "$ADAPTER_SH" install --agent "$ag" --source "$SRC_DIR" --root "$P_CPY" --skill alpha --mode copy --yes
  assert_eq "$ag symlink no evals/ or tests/" "0" "$([ -e "$P_SYM/$sdir/alpha/evals" ] || [ -e "$P_SYM/$sdir/alpha/tests" ] && echo 1 || echo 0)"
  assert_eq "$ag copy no evals/ or tests/" "0" "$([ -e "$P_CPY/$sdir/alpha/evals" ] || [ -e "$P_CPY/$sdir/alpha/tests" ] && echo 1 || echo 0)"
  assert_eq "$ag symlink and copy identical tree" "$(tree_rel_files "$P_SYM/$sdir/alpha")" "$(tree_rel_files "$P_CPY/$sdir/alpha")"
  assert_ok "$ag copy install strips legacy evals/ and tests/" bash "$ADAPTER_SH" install --agent "$ag" --source "$LEGACY_SRC" --root "$P_LEG" --skill leg --mode copy --yes
  assert_eq "$ag legacy copy no evals/ or tests/" "0" "$([ -e "$P_LEG/$sdir/leg/evals" ] || [ -e "$P_LEG/$sdir/leg/tests" ] && echo 1 || echo 0)"
done

# 17. User-added files under tests/ or evals/ in a copy-installed skill are detected and preserved on uninstall & install
P17="$TMP_ROOT/p17"
mkdir -p "$P17"
assert_ok "install copy for user-added tests/ protection" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P17" --skill alpha --mode copy --yes
mkdir -p "$P17/.claude/skills/alpha/tests" "$P17/.claude/skills/alpha/evals"
printf 'user test\n' > "$P17/.claude/skills/alpha/tests/user.test.sh"
printf 'user eval\n' > "$P17/.claude/skills/alpha/evals/notes.md"
assert_fail "uninstall refuses to remove copy with user-added tests/ and evals/" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$P17" --yes
assert_eq "user file in tests/ preserved" "user test" "$(cat "$P17/.claude/skills/alpha/tests/user.test.sh")"
assert_eq "user file in evals/ preserved" "user eval" "$(cat "$P17/.claude/skills/alpha/evals/notes.md")"

P17_OWN="$TMP_ROOT/p17_own"
mkdir -p "$P17_OWN/.claude/skills/alpha/tests"
cp -R "$SRC_DIR/alpha/." "$P17_OWN/.claude/skills/alpha/"
printf 'custom\n' > "$P17_OWN/.claude/skills/alpha/tests/custom.sh"
assert_ok "install copy skips existing dir with extra tests/ file instead of adopting" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P17_OWN" --skill alpha --mode copy --yes
assert_eq "user-owned dir not added to manifest" "0" "$(grep -q '"alpha"' "$P17_OWN/.claude/.foundation-adapter-manifest.json" 2>/dev/null && echo 1 || echo 0)"

# 18. Copy and sync use one rule for what a source skill leaves out: evals/ and tests/ at the root of the skill only.
#     A nested folder named tests/ (assets/tests/) is skill content: installed by copy, and not "new" for sync afterwards.
NEST_SRC="$TMP_ROOT/nest_src"
make_skill "$NEST_SRC" "nest"
mkdir -p "$NEST_SRC/nest/assets/tests" "$NEST_SRC/nest/tests" "$NEST_SRC/nest/scripts/__pycache__"
printf 'asset\n' > "$NEST_SRC/nest/assets/tests/data.txt"
printf 'root test\n' > "$NEST_SRC/nest/tests/t.test.sh"
printf 'bytecode\n' > "$NEST_SRC/nest/scripts/__pycache__/x.pyc"
P18="$TMP_ROOT/p18"; mkdir -p "$P18"
assert_ok "copy install of a skill with assets/tests/" bash "$ADAPTER_SH" install --agent claude-code --source "$NEST_SRC" --root "$P18" --skill nest --mode copy --yes
assert_eq "assets/tests/ is installed by copy" "asset" "$(cat "$P18/.claude/skills/nest/assets/tests/data.txt" 2>/dev/null)"
assert_eq "root tests/ is still left out by copy" "0" "$([ -e "$P18/.claude/skills/nest/tests" ] && echo 1 || echo 0)"
assert_eq "bytecode is still left out by copy" "0" "$([ -e "$P18/.claude/skills/nest/scripts/__pycache__" ] && echo 1 || echo 0)"
printf 'asset v2\n' > "$NEST_SRC/nest/assets/tests/data.txt"
assert_ok "sync picks up a change under assets/tests/" bash "$ADAPTER_SH" sync --root "$P18" --yes
assert_eq "sync updated assets/tests/ file" "asset v2" "$(cat "$P18/.claude/skills/nest/assets/tests/data.txt")"

# 19. check --measure also reports, read-only and without changing the exit code: the same skill in the personal scope of the
#     same agent, and estimated metadata tokens per agent against a published budget (prompt-base-lessons D22, D29)
SRC19="$TMP_ROOT/src19"; make_skill "$SRC19" "alpha"; make_skill "$SRC19" "omega"
P19="$TMP_ROOT/p19"; HOME19="$TMP_ROOT/home19"
mkdir -p "$P19" "$HOME19/.claude/skills/alpha"
printf '# Project rules\n' > "$P19/AGENTS.md"
assert_ok "install two skills for claude-code" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC19" --root "$P19" --skill alpha --skill omega --yes
plain19="$(HOME="$HOME19" bash "$ADAPTER_SH" check --root "$P19" 2>&1)"
assert_eq "plain check still prints only OK lines" "0" "$(echo "$plain19" | grep -vc "^OK ")"
rc19=0; out19="$(HOME="$HOME19" bash "$ADAPTER_SH" check --root "$P19" --measure 2>&1)" || rc19=$?
assert_eq "check exit code unchanged by warnings" "0" "$rc19"
assert_eq "duplicate in the personal scope is reported" "1" "$(echo "$out19" | grep -c "^WARN claude-code: skill alpha is installed in the project")"
assert_eq "no duplicate reported for omega" "0" "$(echo "$out19" | grep -c "skill omega is installed")"
assert_eq "tokens: (23 + 23 + 2) // 4 = 12 for two skills, no published budget" "1" "$(echo "$out19" | grep -c "^INFO claude-code: ~12 metadata tokens estimated from 2 skills .*no published budget$")"
P20="$TMP_ROOT/p20"; HOME20="$TMP_ROOT/home20"; mkdir -p "$P20" "$HOME20"
assert_ok "install for antigravity" bash "$ADAPTER_SH" install --agent antigravity --source "$SRC19" --root "$P20" --skill alpha --yes
out20="$(HOME="$HOME20" bash "$ADAPTER_SH" check --root "$P20" --measure 2>&1)"
assert_eq "antigravity: percentage of the published 20000-token budget with its source" "1" "$(echo "$out20" | grep -c "% of the 20000-token budget published at https://antigravity.google/docs/skills")"
assert_eq "antigravity: no warning under the budget" "0" "$(echo "$out20" | grep -c "^WARN")"
assert_ok "personal install" bash "$ADAPTER_SH" install --agent claude-code --scope personal --source "$SRC19" --root "$HOME19" --skill omega --yes
out21="$(HOME="$HOME19" bash "$ADAPTER_SH" check --root "$HOME19" --measure 2>&1)"
assert_eq "personal scope checked on its own: no duplicate warning" "0" "$(echo "$out21" | grep -c "^WARN")"
# 22. --measure reads only entries check accepted: a link moved to another target is FAIL and is not measured
OTHER22="$TMP_ROOT/other22"; make_skill "$OTHER22" "omega"
ln -sfn "$OTHER22/omega" "$P19/.claude/skills/omega"
rc22=0; out22="$(HOME="$HOME19" bash "$ADAPTER_SH" check --root "$P19" --measure 2>&1)" || rc22=$?
assert_eq "moved link: check fails" "1" "$rc22"
assert_eq "moved link: reported FAIL" "1" "$(echo "$out22" | grep -c "^FAIL .claude/skills/omega")"
assert_eq "moved link: not measured, only the accepted skill is counted" "1" "$(echo "$out22" | grep -c "^INFO claude-code: .* estimated from 1 skills")"
# 23. --measure never reads a SKILL.md that was replaced by a link, even in a copied folder check reports as edited
P23="$TMP_ROOT/p23"; mkdir -p "$P23"; printf '# Project rules\n' > "$P23/AGENTS.md"
assert_ok "install a copy for claude-code" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC19" --root "$P23" --skill alpha --mode copy --yes
OUT23="$TMP_ROOT/outside23"; mkdir -p "$OUT23"; printf -- '---\nname: %s\ndescription: %s\n---\n' "$(head -c 400 /dev/zero | tr '\0' x)" "outside" > "$OUT23/SKILL.md"
rm "$P23/.claude/skills/alpha/SKILL.md"; ln -s "$OUT23/SKILL.md" "$P23/.claude/skills/alpha/SKILL.md"
out23="$(HOME="$TMP_ROOT/home23" bash "$ADAPTER_SH" check --root "$P23" --measure 2>&1)" || true
assert_eq "linked SKILL.md: not read, counted as unreadable" "1" "$(echo "$out23" | grep -c "^INFO claude-code: .* estimated from 0 skills")"
over="$(python3 -I -c 'import sys; sys.path.insert(0, sys.argv[1]); import manifest; print("\n".join(manifest.metadata_lines("x", 1, 100, 0, {"METADATA_BUDGET_TOKENS": "10", "METADATA_BUDGET_SOURCE": "s"})))' "$(dirname "$ADAPTER_SH")/lib")"
assert_eq "over the budget: a warning line" "1" "$(echo "$over" | grep -c "^WARN x: estimated metadata exceeds the published budget (25 > 10)")"

# 24. Multiple --source flags in one command, duplicate rejection across sources, and --scope personal on check/uninstall
SRC24A="$TMP_ROOT/src24a"; make_skill "$SRC24A" "alpha"
SRC24B="$TMP_ROOT/src24b"; make_skill "$SRC24B" "beta"
SRC24_DUP="$TMP_ROOT/src24_dup"; make_skill "$SRC24_DUP" "alpha"
P24="$TMP_ROOT/p24"; mkdir -p "$P24"
assert_ok "multi-source dry-run" bash "$ADAPTER_SH" install --agent codex --source "$SRC24A" --source "$SRC24B" --root "$P24" --dry-run
assert_eq "multi-source dry-run creates nothing" "0" "$([ -e "$P24/.agents" ] && echo 1 || echo 0)"
assert_ok "multi-source install" bash "$ADAPTER_SH" install --agent codex --source "$SRC24A" --source "$SRC24B" --root "$P24" --yes
assert_eq "multi-source installed alpha" "1" "$([ -L "$P24/.agents/skills/alpha" ] && echo 1 || echo 0)"
assert_eq "multi-source installed beta" "1" "$([ -L "$P24/.agents/skills/beta" ] && echo 1 || echo 0)"
P24_SEL="$TMP_ROOT/p24_sel"; mkdir -p "$P24_SEL"
assert_ok "multi-source with --skill from second source" bash "$ADAPTER_SH" install --agent codex --source "$SRC24A" --source "$SRC24B" --root "$P24_SEL" --skill beta --yes
assert_eq "selected skill from second source installed" "1" "$([ -L "$P24_SEL/.agents/skills/beta" ] && [ ! -e "$P24_SEL/.agents/skills/alpha" ] && echo 1 || echo 0)"
P24_DUP="$TMP_ROOT/p24_dup"; mkdir -p "$P24_DUP"
assert_fail "multi-source rejects duplicate skill name across sources" bash "$ADAPTER_SH" install --agent codex --source "$SRC24A" --source "$SRC24_DUP" --root "$P24_DUP" --yes
assert_eq "multi-source duplicate writes nothing" "0" "$([ -e "$P24_DUP/.agents" ] && echo 1 || echo 0)"
HOME24="$TMP_ROOT/home24"; mkdir -p "$HOME24"
assert_ok "personal install via HOME without --root" env HOME="$HOME24" bash "$ADAPTER_SH" install --agent codex --source "$SRC24A" --source "$SRC24B" --scope personal --yes
assert_ok "personal check via --scope personal without --root" env HOME="$HOME24" bash "$ADAPTER_SH" check --scope personal --measure
assert_ok "personal uninstall via --scope personal without --root" env HOME="$HOME24" bash "$ADAPTER_SH" uninstall --agent codex --scope personal --yes
assert_eq "home24 clean after personal uninstall" "0" "$([ -e "$HOME24/.agents" ] && echo 1 || echo 0)"
assert_fail "invalid scope rejected" bash "$ADAPTER_SH" check --scope bogus --root "$P24"

# 25. A skill deleted by hand after install: the skip warning says it is missing, not that it "differs"
P25="$TMP_ROOT/p25"
mkdir -p "$P25"
assert_ok "install p25" bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P25" --skill alpha --yes
rm "$P25/.claude/skills/alpha"
out25="$(bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P25" --skill alpha --dry-run 2>&1)"
assert_eq "missing entry warns it is missing on disk" "1" "$(grep -q 'skip .*alpha: listed in the manifest but missing on disk' <<<"$out25" && echo 1 || echo 0)"
assert_eq "missing entry is not reported as differing" "0" "$(grep -q 'differs from manifest' <<<"$out25" && echo 1 || echo 0)"
mkdir -p "$TMP_ROOT/other_target25"
ln -s "$TMP_ROOT/other_target25" "$P25/.claude/skills/alpha"
out25="$(bash "$ADAPTER_SH" install --agent claude-code --source "$SRC_DIR" --root "$P25" --skill alpha --dry-run 2>&1)"
assert_eq "retargeted entry still says it differs" "1" "$(grep -q 'differs from manifest (target changed' <<<"$out25" && echo 1 || echo 0)"

echo "PASSED: $pass, FAILED: $fail"
[ "$fail" -eq 0 ]

