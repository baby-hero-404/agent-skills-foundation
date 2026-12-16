#!/usr/bin/env bash
# Success and failure tests for the working-principles block: adapters/lib/principles.py and
# `adapter.sh install --principles` / check / uninstall, in isolated temporary folders.
# Spec: docs/openspecs/working-principles/specs.md ("Khối nguyên tắc", "Nội dung khối"); design: design.md.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)"
ADAPTER_SH="$REPO/adapters/adapter.sh"
PRINCIPLES_PY="$REPO/adapters/lib/principles.py"
TMP_ROOT="$(mktemp -d)"
trap 'chmod -R u+rwX "$TMP_ROOT" 2>/dev/null || true; rm -rf "$TMP_ROOT"' EXIT

pass=0
fail=0
ok() { pass=$((pass + 1)); }
bad() { echo "FAIL: $1" >&2; fail=$((fail + 1)); }
assert_eq() { if [ "$2" = "$3" ]; then ok; else bad "$1: expected '$2', got '$3'"; fi; }
assert_rc() { local name="$1" want="$2"; shift 2; local rc=0; "$@" >/dev/null 2>&1 </dev/null || rc=$?; assert_eq "$name (exit)" "$want" "$rc"; }
has() { if grep -qF -- "$1" "$2"; then echo 1; else echo 0; fi; }
sha() { sha256sum < "$1" | cut -d' ' -f1; }
ad() { HOME="$H" bash "$ADAPTER_SH" "$@"; }

SRC="$TMP_ROOT/src"
mkdir -p "$SRC/alpha"
printf -- '---\nname: alpha\ndescription: Test skill alpha.\n---\n\n# alpha\n' > "$SRC/alpha/SKILL.md"
BLOCK="$TMP_ROOT/block.md"
python3 -I "$PRINCIPLES_PY" build > "$BLOCK"

# policies <dir> <W sections...>: a policies folder whose working-principles.md has the given W rule texts
policies() {
  local dir="$1"; shift
  mkdir -p "$dir"
  printf '# Safety\n\n## P1. One\n\n**Rule:** Rule one.\n' > "$dir/safety-policies.md"
  { printf '# Working\n'; local i=1; for t in "$@"; do printf '\n## W%d. Title\n\n%s\n' "$i" "$t"; i=$((i + 1)); done; } > "$dir/working-principles.md"
}

# --- principles.py build ---------------------------------------------------------------------------------------
assert_eq "build: first line is the begin marker" "<!-- working-principles begin -->" "$(head -n 1 "$BLOCK")"
assert_eq "build: last line is the end marker" "<!-- working-principles end -->" "$(tail -n 1 "$BLOCK")"
inner=$(( $(wc -l < "$BLOCK") - 2 ))
assert_eq "build: at most 20 lines between the markers" "1" "$([ "$inner" -le 20 ] && echo 1 || echo 0)"
assert_eq "build: P1-P4 and W1-W6 in order" "P1 P2 P3 P4 W1 W2 W3 W4 W5 W6" "$(sed -n 's/^- \([PW][0-9]*\)\. .*/\1/p' "$BLOCK" | tr '\n' ' ' | sed 's/ $//')"
policies "$TMP_ROOT/pol-ok" "**Rule:** Rule two."
assert_rc "build: custom folder" 0 python3 -I "$PRINCIPLES_PY" build --policies-dir "$TMP_ROOT/pol-ok"
policies "$TMP_ROOT/pol-norule" "No rule line here."
assert_rc "build: a section without a Rule line" 1 python3 -I "$PRINCIPLES_PY" build --policies-dir "$TMP_ROOT/pol-norule"
policies "$TMP_ROOT/pol-empty" "**Rule:**  "
assert_rc "build: an empty rule" 1 python3 -I "$PRINCIPLES_PY" build --policies-dir "$TMP_ROOT/pol-empty"
policies "$TMP_ROOT/pol-long" "**Rule:** $(printf 'x%.0s' $(seq 1 201))"
assert_rc "build: a rule over 200 characters" 1 python3 -I "$PRINCIPLES_PY" build --policies-dir "$TMP_ROOT/pol-long"
policies "$TMP_ROOT/pol-dup" "**Rule:** A."
printf '\n## W1. Again\n\n**Rule:** B.\n' >> "$TMP_ROOT/pol-dup/working-principles.md"
assert_rc "build: a duplicate section" 1 python3 -I "$PRINCIPLES_PY" build --policies-dir "$TMP_ROOT/pol-dup"
many=(); for i in $(seq 1 18); do many+=("**Rule:** Rule $i."); done
policies "$TMP_ROOT/pol-many" "${many[@]}"
assert_rc "build: more than 20 lines between the markers" 1 python3 -I "$PRINCIPLES_PY" build --policies-dir "$TMP_ROOT/pol-many"
assert_rc "build: missing folder" 1 python3 -I "$PRINCIPLES_PY" build --policies-dir "$TMP_ROOT/none"
# --omit: the block without one line, for the third arm of an A/B case (review F15); the adapter never passes it
python3 -I "$PRINCIPLES_PY" build --omit W4 > "$TMP_ROOT/block-no-w4.md"
assert_eq "build --omit W4: every other line, in order" "P1 P2 P3 P4 W1 W2 W3 W5 W6" "$(sed -n 's/^- \([PW][0-9]*\)\. .*/\1/p' "$TMP_ROOT/block-no-w4.md" | tr '\n' ' ' | sed 's/ $//')"
assert_eq "build --omit W4: only that line differs from the full block" "1" "$(diff "$BLOCK" "$TMP_ROOT/block-no-w4.md" | grep -c '^< - W4\. ')"
assert_eq "build --omit W4: one line shorter" "$(( $(wc -l < "$BLOCK") - 1 ))" "$(wc -l < "$TMP_ROOT/block-no-w4.md")"
assert_rc "build --omit an unknown id" 1 python3 -I "$PRINCIPLES_PY" build --omit W99
assert_eq "build --omit an unknown id: says which" "1" "$(python3 -I "$PRINCIPLES_PY" build --omit W99 2>&1 >/dev/null | grep -c 'no rule W99')"
assert_rc "build --omit every line" 1 python3 -I "$PRINCIPLES_PY" build --policies-dir "$TMP_ROOT/pol-ok" --omit P1 --omit W1
assert_rc "usage error" 64 python3 -I "$PRINCIPLES_PY" frobnicate

# --- install without --principles: no rule file touched -----------------------------------------------------------
H="$TMP_ROOT/home"; mkdir -p "$H"
P="$TMP_ROOT/p-default"; mkdir -p "$P"; printf '# Rules\n' > "$P/AGENTS.md"; s0=$(sha "$P/AGENTS.md")
out="$(ad install --agent codex --source "$SRC" --root "$P" --yes 2>&1)"
assert_eq "default: AGENTS.md unchanged" "$s0" "$(sha "$P/AGENTS.md")"
assert_eq "default: output names --principles" "1" "$(echo "$out" | grep -c -- "add --principles to install it")"

# --- project, AGENTS.md exists ----------------------------------------------------------------------------------
P="$TMP_ROOT/p-insert"; mkdir -p "$P"; printf '# Rules\n\nRun make test.\n' > "$P/AGENTS.md"; s0=$(sha "$P/AGENTS.md")
assert_rc "dry-run with --principles" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --dry-run
assert_eq "dry-run: AGENTS.md unchanged" "$s0" "$(sha "$P/AGENTS.md")"
out="$(ad install --agent codex --source "$SRC" --root "$P" --principles --dry-run 2>&1)"
assert_eq "dry-run: shows the diff" "1" "$(echo "$out" | grep -c '^+<!-- working-principles begin -->')"
assert_rc "no terminal and no --yes: refused" 1 ad install --agent codex --source "$SRC" --root "$P" --principles
assert_eq "refused: AGENTS.md unchanged" "$s0" "$(sha "$P/AGENTS.md")"
assert_rc "install with --principles" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_eq "insert: the block is the built block" "$(sha "$BLOCK")" "$(sed -n '/working-principles begin/,/working-principles end/p' "$P/AGENTS.md" | sha256sum | cut -d' ' -f1)"
assert_eq "insert: user text kept above the block" "# Rules" "$(head -n 1 "$P/AGENTS.md")"
assert_eq "insert: manifest records a block" "1" "$(has '"kind": "block"' "$P/.agents/.foundation-adapter-manifest.json")"
assert_rc "check ok" 0 ad check --root "$P"
s1=$(sha "$P/AGENTS.md")
assert_rc "install again: reuse" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_eq "reuse: AGENTS.md unchanged" "$s1" "$(sha "$P/AGENTS.md")"
assert_rc "uninstall" 0 ad uninstall --agent codex --root "$P" --yes
assert_eq "uninstall: AGENTS.md restored byte for byte" "$s0" "$(sha "$P/AGENTS.md")"

# --- update to a new block --------------------------------------------------------------------------------------
P="$TMP_ROOT/p-update"; mkdir -p "$P"; printf '# Rules\n' > "$P/AGENTS.md"
assert_rc "install the current block" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
printf 'Note after the block.\n' >> "$P/AGENTS.md"
policies "$TMP_ROOT/pol-new" "**Rule:** A newer rule."
assert_rc "update to a new block" 0 python3 "$REPO/adapters/lib/manifest.py" install --agent codex --source "$SRC" --scope project \
  --root "$P" --skills-dir .agents/skills --principles --policies-dir "$TMP_ROOT/pol-new" --yes
assert_eq "update: new rule present" "1" "$(has '- W1. A newer rule.' "$P/AGENTS.md")"
assert_eq "update: old rules gone" "0" "$(has '- W6.' "$P/AGENTS.md")"
assert_eq "update: text after the block kept" "Note after the block." "$(tail -n 1 "$P/AGENTS.md")"
assert_rc "update: check ok" 0 ad check --root "$P"

# --- the user edited the block ----------------------------------------------------------------------------------
P="$TMP_ROOT/p-edited"; mkdir -p "$P"; printf '# Rules\n' > "$P/AGENTS.md"
assert_rc "install" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
sed -i 's/^- W4\. .*/- W4. My own wording./' "$P/AGENTS.md"; s2=$(sha "$P/AGENTS.md")
out="$(ad install --agent codex --source "$SRC" --root "$P" --principles --yes 2>&1)"
assert_eq "edited: install warns" "1" "$(echo "$out" | grep -c "edited since install; left as it is")"
assert_eq "edited: install leaves the file" "$s2" "$(sha "$P/AGENTS.md")"
assert_rc "edited: check fails" 1 ad check --root "$P"
assert_rc "edited: uninstall reports a kept file" 1 ad uninstall --agent codex --root "$P" --yes
assert_eq "edited: uninstall keeps the block" "$s2" "$(sha "$P/AGENTS.md")"

# --- refusals: nothing written ------------------------------------------------------------------------------------
P="$TMP_ROOT/p-link"; mkdir -p "$P" "$TMP_ROOT/outside"; printf '# Outside\n' > "$TMP_ROOT/outside/AGENTS.md"
ln -s "$TMP_ROOT/outside/AGENTS.md" "$P/AGENTS.md"; s3=$(sha "$TMP_ROOT/outside/AGENTS.md")
assert_rc "AGENTS.md is a symlink: refused" 1 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_eq "symlink: target unchanged" "$s3" "$(sha "$TMP_ROOT/outside/AGENTS.md")"
assert_eq "symlink: no skill installed" "0" "$([ -e "$P/.agents" ] && echo 1 || echo 0)"
for broken in "begin-only" "reversed" "trailing-space" "two-blocks"; do
  P="$TMP_ROOT/p-$broken"; mkdir -p "$P"
  case "$broken" in
    begin-only) printf '# R\n<!-- working-principles begin -->\n- x\n' > "$P/AGENTS.md" ;;
    reversed) printf '<!-- working-principles end -->\n<!-- working-principles begin -->\n' > "$P/AGENTS.md" ;;
    trailing-space) printf '<!-- working-principles begin --> \n- x\n<!-- working-principles end -->\n' > "$P/AGENTS.md" ;;
    two-blocks) { cat "$BLOCK"; cat "$BLOCK"; } > "$P/AGENTS.md" ;;
  esac
  s4=$(sha "$P/AGENTS.md")
  assert_rc "broken markers ($broken): refused" 1 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
  assert_eq "broken markers ($broken): file unchanged" "$s4" "$(sha "$P/AGENTS.md")"
done
P="$TMP_ROOT/p-override"; mkdir -p "$P"; printf '# R\n' > "$P/AGENTS.md"; printf '# O\n' > "$P/AGENTS.override.md"
assert_rc "codex with AGENTS.override.md: refused" 1 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_eq "override: AGENTS.md unchanged" "# R" "$(cat "$P/AGENTS.md")"
P="$TMP_ROOT/p-foreign"; mkdir -p "$P"; sed 's/^- W4\. .*/- W4. Someone else wrote this./' "$BLOCK" > "$P/AGENTS.md"; s5=$(sha "$P/AGENTS.md")
out="$(ad install --agent codex --source "$SRC" --root "$P" --principles --yes 2>&1)"
assert_eq "a block the adapter did not install: warned" "1" "$(echo "$out" | grep -c "did not install")"
assert_eq "a block the adapter did not install: unchanged" "$s5" "$(sha "$P/AGENTS.md")"
P="$TMP_ROOT/p-adopt"; mkdir -p "$P"; cp "$BLOCK" "$P/AGENTS.md"
assert_rc "identical block already there: adopted" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
ad uninstall --agent codex --root "$P" --yes >/dev/null 2>&1 || true
assert_eq "adopted block is the user's: kept on uninstall" "$(sha "$BLOCK")" "$(sha "$P/AGENTS.md")"

# --- project without AGENTS.md (Claude Code) ---------------------------------------------------------------------
P="$TMP_ROOT/p-new"; mkdir -p "$P"
assert_rc "claude-code, no AGENTS.md: install" 0 ad install --agent claude-code --source "$SRC" --root "$P" --principles --yes
assert_eq "AGENTS.md created with only the block" "$(sha "$BLOCK")" "$(sha "$P/AGENTS.md")"
assert_eq "CLAUDE.md wired to AGENTS.md" "@AGENTS.md" "$(cat "$P/CLAUDE.md")"
assert_rc "uninstall" 0 ad uninstall --agent claude-code --root "$P" --yes
assert_eq "project clean after uninstall" "" "$(ls -A "$P")"

# --- two agents share one block -------------------------------------------------------------------------------------
P="$TMP_ROOT/p-shared"; mkdir -p "$P"; printf '# R\n' > "$P/AGENTS.md"
assert_rc "codex block" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_rc "antigravity reuses it" 0 ad install --agent antigravity --source "$SRC" --root "$P" --principles --yes
assert_rc "uninstall codex" 0 ad uninstall --agent codex --root "$P" --yes
assert_eq "block kept for antigravity" "1" "$(has '<!-- working-principles begin -->' "$P/AGENTS.md")"
assert_rc "uninstall antigravity" 0 ad uninstall --agent antigravity --root "$P" --yes
assert_eq "block removed with the last agent" "# R" "$(cat "$P/AGENTS.md")"

# --- personal scope -----------------------------------------------------------------------------------------------
H="$TMP_ROOT/home-claude"; mkdir -p "$H/.claude"
assert_rc "claude-code personal" 0 env -u CLAUDE_CONFIG_DIR HOME="$H" bash "$ADAPTER_SH" install --agent claude-code --scope personal --source "$SRC" --root "$H" --principles --yes
assert_eq "personal: own rules file with only the block" "$(sha "$BLOCK")" "$(sha "$H/.claude/rules/working-principles.md")"
assert_rc "personal uninstall" 0 env HOME="$H" bash "$ADAPTER_SH" uninstall --agent claude-code --root "$H" --yes
assert_eq "personal: file and empty rules folder removed" "0" "$([ -e "$H/.claude/rules" ] && echo 1 || echo 0)"
assert_rc "CLAUDE_CONFIG_DIR elsewhere: refused" 1 env HOME="$H" CLAUDE_CONFIG_DIR="$TMP_ROOT/cfg" bash "$ADAPTER_SH" install --agent claude-code --scope personal --source "$SRC" --root "$H" --principles --yes
assert_eq "CLAUDE_CONFIG_DIR: nothing written" "0" "$([ -e "$H/.claude/rules" ] && echo 1 || echo 0)"
H="$TMP_ROOT/home-codex"; mkdir -p "$H/.codex"; printf '# My global rules\n' > "$H/.codex/AGENTS.md"; s6=$(sha "$H/.codex/AGENTS.md")
assert_rc "codex personal" 0 env -u CODEX_HOME HOME="$H" bash "$ADAPTER_SH" install --agent codex --scope personal --source "$SRC" --root "$H" --principles --yes
assert_eq "codex personal: block appended" "1" "$(has '<!-- working-principles begin -->' "$H/.codex/AGENTS.md")"
P="$TMP_ROOT/p-twice"; mkdir -p "$P"; printf '# R\n' > "$P/AGENTS.md"
assert_rc "same agent, project block too" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
out="$(HOME="$H" bash "$ADAPTER_SH" check --root "$P" --measure 2>&1)"
assert_eq "check --measure warns: block in both scopes" "1" "$(echo "$out" | grep -c "^WARN codex: the working-principles block is in the project")"
assert_eq "plain check prints only OK lines" "0" "$(HOME="$H" bash "$ADAPTER_SH" check --root "$P" 2>&1 | grep -vc '^OK ')"
assert_rc "codex personal uninstall" 0 env HOME="$H" bash "$ADAPTER_SH" uninstall --agent codex --root "$H" --yes
assert_eq "codex personal: global file restored byte for byte" "$s6" "$(sha "$H/.codex/AGENTS.md")"

# --- bytes of the rule file (review F14): line endings and a missing final newline survive install and uninstall --------
P="$TMP_ROOT/p-crlf"; mkdir -p "$P"; printf '# Rules\r\n\r\nRun make test.\r\n' > "$P/AGENTS.md"; s7=$(sha "$P/AGENTS.md")
assert_rc "CRLF: install" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_eq "CRLF: every line still ends with CRLF" "0" "$(grep -c $'[^\r]$' "$P/AGENTS.md" || true)"
assert_eq "CRLF: the block is the built block, in CRLF" "$(sed 's/$/\r/' "$BLOCK" | sha256sum | cut -d' ' -f1)" "$(sed -n '/working-principles begin/,/working-principles end/p' "$P/AGENTS.md" | sha256sum | cut -d' ' -f1)"
assert_rc "CRLF: check ok" 0 ad check --root "$P"
s8=$(sha "$P/AGENTS.md")
assert_rc "CRLF: install again reuses the block" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_eq "CRLF: reuse leaves the file" "$s8" "$(sha "$P/AGENTS.md")"
assert_rc "CRLF: uninstall" 0 ad uninstall --agent codex --root "$P" --yes
assert_eq "CRLF: restored byte for byte" "$s7" "$(sha "$P/AGENTS.md")"
P="$TMP_ROOT/p-nonl"; mkdir -p "$P"; printf '# Rules\nRun make test.' > "$P/AGENTS.md"; s9=$(sha "$P/AGENTS.md")
assert_rc "no final newline: install" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_eq "no final newline: user line kept whole" "1" "$(grep -cx 'Run make test.' "$P/AGENTS.md")"
assert_rc "no final newline: uninstall" 0 ad uninstall --agent codex --root "$P" --yes
assert_eq "no final newline: restored byte for byte" "$s9" "$(sha "$P/AGENTS.md")"
P="$TMP_ROOT/p-after"; mkdir -p "$P"; printf '# R' > "$P/AGENTS.md"
assert_rc "text added after the block: install" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
printf 'Note.\n' >> "$P/AGENTS.md"
assert_rc "text added after the block: uninstall" 0 ad uninstall --agent codex --root "$P" --yes
assert_eq "text added after the block: no line merged, separator gone" "$(printf '# R\nNote.')" "$(cat "$P/AGENTS.md")"
P="$TMP_ROOT/p-blank"; mkdir -p "$P"; printf '# R\n\n' > "$P/AGENTS.md"; s10=$(sha "$P/AGENTS.md")
assert_rc "ends with a blank line: install" 0 ad install --agent codex --source "$SRC" --root "$P" --principles --yes
assert_rc "ends with a blank line: uninstall" 0 ad uninstall --agent codex --root "$P" --yes
assert_eq "ends with a blank line: restored byte for byte" "$s10" "$(sha "$P/AGENTS.md")"
P="$TMP_ROOT/p-mixed"; mkdir -p "$P"; printf '# Rules\r\nRun make test.\n' > "$P/AGENTS.md"; s11=$(sha "$P/AGENTS.md")
out="$(ad install --agent codex --source "$SRC" --root "$P" --principles --yes 2>&1)" && rc=0 || rc=$?
assert_eq "mixed line endings: refused (exit)" "1" "$rc"
assert_eq "mixed line endings: says why" "1" "$(echo "$out" | grep -c "mixes CRLF and LF")"
assert_eq "mixed line endings: file unchanged" "$s11" "$(sha "$P/AGENTS.md")"
assert_eq "mixed line endings: no skill installed either" "0" "$([ -e "$P/.agents/skills/alpha" ] && echo 1 || echo 0)"

legacy="$(python3 -I -c 'import sys; sys.path.insert(0, sys.argv[1]); import principles as p
b = open(sys.argv[2]).read()
print(repr(p.remove_block("# R\n\n" + b, p.entry_prefix({"separator": True}))), repr(p.remove_block("# R\n\n" + b, p.entry_prefix({}))))' "$REPO/adapters/lib" "$BLOCK")"
assert_eq "manifest entry from before prefix: separator still removes one blank line" "'# R\n' '# R\n\n'" "$legacy"

echo "PASSED: $pass, FAILED: $fail"
[ "$fail" -eq 0 ]
