#!/usr/bin/env bash
# Tests of skills/rule-enforcement/scripts/proof-copy.sh: success and failure paths.
# Run: bash tests/skills/rule-enforcement/proof-copy.test.sh. Works only in a temporary folder; needs bash, coreutils, find, tar and git.

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/rule-enforcement/scripts/proof-copy.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(cd "$P" && bash "$S" "$@" 2>&1)"; rc=$?; }
has() { printf '%s\n' "$out" | grep -q -F -- "$1"; }

P="$T/project"; mkdir -p "$P/src" "$P/config" "$P/secrets" "$P/node_modules/lib"
git -C "$P" init -q
echo code > "$P/src/a.js"; echo '{"version":"1.2.0"}' > "$P/package.json"; echo dep > "$P/node_modules/lib/index.js"
echo 'TOKEN=abc' > "$P/.env"; echo 'X=1' > "$P/.env.local"; echo 'X=' > "$P/.env.example"
echo key > "$P/config/server.PEM"; echo key > "$P/id_rsa"; echo k > "$P/config/Credentials.json"; echo s > "$P/secrets/db.txt"
ln -s src/a.js "$P/link.js"; ln -s "$P/src/a.js" "$P/abs-inside.js"; ln -s ../../project/src/a.js "$P/src/climb.js"
mkdir -p "$T/outside"; echo original > "$T/outside/o.txt"; ln -s "$T/outside/o.txt" "$P/abs-link.txt"; ln -s ../outside "$P/up-link"
mkdir -p "$P/vendor/sub/.git" && echo '[core]' > "$P/vendor/sub/.git/config" && echo v > "$P/vendor/sub/v.txt"
G() { git -C "$P" -c user.name=t -c user.email=t@l -c commit.gpgsign=false "$@"; }
echo 'old history only' > "$P/gone.txt"; G add -f gone.txt; G commit -qm "history"; G rm -q gone.txt; G commit -qm "drop"
G add -f src/a.js package.json .env link.js; G commit -qm "tracked"; G config user.secretnote keep
echo untracked > "$P/notes.txt"

# ---- success ----
run "$T/proof-1"
ok "$([ $rc = 0 ] && has "copy: $T/proof-1/repo"; echo $?)" "copy made, exit 0"
ok "$([ "$(stat -c %a "$T/proof-1")" = 700 ]; echo $?)" "folder is private (700)"
ok "$([ -f "$T/proof-1/repo/src/a.js" ] && [ -f "$T/proof-1/repo/package.json" ] && [ -f "$T/proof-1/repo/node_modules/lib/index.js" ]; echo $?)" "project files and dependencies copied"
ok "$([ -d "$T/proof-1/repo/.git" ] && [ "$(git -C "$T/proof-1/repo" rev-list --count HEAD)" = 1 ] && ! git -C "$T/proof-1/repo" log --all -p | grep -q "old history only" && ! git -C "$T/proof-1/repo" config user.secretnote; echo $?)" "a new repository: one commit, no history, no project configuration"
ok "$([ "$(git -C "$T/proof-1/repo" ls-files | LC_ALL=C sort | tr '\n' ' ')" = "link.js package.json src/a.js " ]; echo $?)" "tracked files are the project's, minus the left-out .env"
ok "$([ -f "$T/proof-1/repo/notes.txt" ] && git -C "$T/proof-1/repo" status --porcelain | grep -q '^?? notes.txt'; echo $?)" "an untracked file stays untracked"
ok "$([ ! -e "$T/proof-1/repo/abs-link.txt" ] && [ ! -L "$T/proof-1/repo/abs-link.txt" ] && [ ! -L "$T/proof-1/repo/up-link" ] && has 'left out (link outside the project): abs-link.txt' && has 'left out (link outside the project): up-link'; echo $?)" "links leaving the project are left out and listed"
ok "$([ -f "$T/proof-1/repo/vendor/sub/v.txt" ] && [ ! -e "$T/proof-1/repo/vendor/sub/.git" ]; echo $?)" "a nested .git is not copied"
ok "$([ ! -e "$T/proof-1/repo/.env" ] && [ ! -e "$T/proof-1/repo/.env.local" ] && [ ! -e "$T/proof-1/repo/.env.example" ]; echo $?)" ".env files left out"
ok "$([ ! -e "$T/proof-1/repo/config/server.PEM" ] && [ ! -e "$T/proof-1/repo/id_rsa" ] && [ ! -e "$T/proof-1/repo/config/Credentials.json" ] && [ ! -e "$T/proof-1/repo/secrets" ]; echo $?)" "keys, credentials and a secrets folder left out, in any case"
ok "$(has 'left out: .env' && has 'left out: config/Credentials.json' && has 'left out: secrets' && ! has 'left out: secrets/db.txt' && ! has 'TOKEN'; echo $?)" "left-out paths listed by name, contents never printed"
ok "$([ -L "$T/proof-1/repo/link.js" ] && [ "$(readlink "$T/proof-1/repo/link.js")" = src/a.js ]; echo $?)" "a link is copied as a link"
ok "$([ ! -e "$T/proof-1/repo/abs-inside.js" ] && [ ! -L "$T/proof-1/repo/abs-inside.js" ] && [ ! -L "$T/proof-1/repo/src/climb.js" ] && has 'left out (link outside the copy): abs-inside.js' && has 'left out (link outside the copy): src/climb.js'; echo $?)" "links to project files that would resolve to the original from the copy are removed and listed"
find "$T/proof-1/repo" -path "$T/proof-1/repo/.git" -prune -o \( -type f -o -type l \) -print | while IFS= read -r f; do echo changed >> "$f" 2>/dev/null; done
ok "$([ "$(cat "$P/src/a.js")" = code ] && [ "$(cat "$T/outside/o.txt")" = original ]; echo $?)" "writing every file of the copy leaves the original untouched"
ok "$(git -C "$T/proof-1/repo" ls-files >/dev/null 2>&1; echo $?)" "the copy is a working git repository"
G worktree add -q "$T/wt" 2>/dev/null; out="$(cd "$T/wt" && bash "$S" "$T/proof-wt" 2>&1)"; rc=$?
ok "$([ $rc = 0 ] && [ -d "$T/proof-wt/repo/.git" ] && ! grep -rqs -F "$P" "$T/proof-wt/repo/.git" && [ -f "$T/proof-wt/repo/src/a.js" ]; echo $?)" "from a linked worktree: a new .git folder, nothing pointing back to the original"
G worktree remove --force "$T/wt"
echo original > "$T/outside/o.txt"
mkdir -p "$P/ro" && echo r > "$P/ro/f.txt" && chmod 555 "$P/ro"
run "$T/proof-ro"; chmod 755 "$P/ro"
ok "$([ $rc = 0 ] && [ -f "$T/proof-ro/repo/ro/f.txt" ] && rm -r "$T/proof-ro" && [ ! -e "$T/proof-ro" ]; echo $?)" "a read-only source folder is copied and the copy can be removed"
ok "$([ -z "$(find "$T/proof-1/repo" ! -type l ! -perm -u+w)" ]; echo $?)" "every file and folder in the copy (including .git) is writable by owner"

# ---- refusals ----
run "$T/proof-1"
ok "$([ $rc = 1 ] && has 'already exists' && [ ! -e "$T/proof-1/repo/repo" ]; echo $?)" "existing folder refused, nothing written into it"
run "$P/inside"
ok "$([ $rc = 1 ] && has 'inside the project' && [ ! -e "$P/inside" ]; echo $?)" "folder inside the project refused"
run "$P"
ok "$([ $rc = 1 ]; echo $?)" "the project itself refused"
run "$T/missing/proof"
ok "$([ $rc = 1 ] && has 'parent' && [ ! -e "$T/missing" ]; echo $?)" "missing parent refused, -p never used"
out="$(cd "$P/src" && bash "$S" "$T/proof-2" 2>&1)"; rc=$?
ok "$([ $rc = 1 ] && has 'project root' && [ ! -e "$T/proof-2" ]; echo $?)" "not at the project root refused"
idx_before="$(sha256sum < "$P/.git/index")"; head_before="$(G rev-parse HEAD)"
for v in GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR; do
  case $v in GIT_INDEX_FILE) val="$P/.git/index" ;; GIT_WORK_TREE) val="$P" ;; *) val="$P/.git" ;; esac
  out="$(cd "$P" && env "$v=$val" bash "$S" "$T/proof-env-$v" 2>&1)"; rc=$?
  ok "$([ $rc = 1 ] && has "$v is set" && [ ! -e "$T/proof-env-$v" ]; echo $?)" "$v in the caller's environment is refused before anything is made"
done
ok "$([ "$(sha256sum < "$P/.git/index")" = "$idx_before" ] && [ "$(G rev-parse HEAD)" = "$head_before" ]; echo $?)" "the original repository's index and HEAD are untouched"
run relative/path; ok "$([ $rc = 64 ]; echo $?)" "relative path is a usage error"
run; ok "$([ $rc = 64 ]; echo $?)" "no argument is a usage error"
run "$T/a" "$T/b"; ok "$([ $rc = 64 ]; echo $?)" "two arguments are a usage error"
run --help; ok "$([ $rc = 64 ]; echo $?)" "an option is a usage error"
run /; ok "$([ $rc = 64 ]; echo $?)" "the root folder is a usage error"

echo "proof-copy.sh: $pass passed, $fail failed"
[ "$fail" = 0 ]
