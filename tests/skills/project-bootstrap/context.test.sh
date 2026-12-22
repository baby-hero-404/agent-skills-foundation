#!/usr/bin/env bash
# Tests of scripts/context.sh: success and failure paths. Run: bash skills/project-bootstrap/evals/context.test.sh
# Works only in a temporary folder; needs bash, coreutils, awk, sed, grep, diff and git.

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/project-bootstrap/scripts/context.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(cd "$R" && bash "$S" "$@" 2>&1)"; rc=$?; }
has() { printf '%s\n' "$out" | grep -q -F -- "$1"; }

ctx() { # $1 file, $2 anchor sha, $3 rules line count
  { echo '# Project context'; echo; echo 'Written by people: keep this.'; echo
    echo '<!-- context:anchor begin -->'; echo "Commit: \`$2\`"; echo 'Written: 2026-12-01'; echo '<!-- context:anchor end -->'
    for k in stack commands structure rules boundaries; do
      echo "<!-- context:$k begin -->"
      if [ "$k" = rules ]; then i=0; while [ "$i" -lt "$3" ]; do echo "- rule $i"; i=$((i+1)); done; else echo "- $k line"; fi
      echo "<!-- context:$k end -->"; echo
    done
    echo 'Human footer.'; } > "$1"
}

R="$T/repo"; mkdir -p "$R/docs"; cd "$R" || exit 1
git init -q; echo a > a.txt; git add -A; git -c user.name=t -c user.email=t@localhost commit -q -m one
A1="$(git rev-parse HEAD)"; echo b >> a.txt; git -c user.name=t -c user.email=t@localhost commit -q -am two; A2="$(git rev-parse HEAD)"
ctx docs/project-context.md "$A1" 3

# ---- find and safe ----
run find; ok "$([ $rc = 0 ] && has 'file: docs/project-context.md' && has 'pointer block: none'; echo $?)" "find: the default file"
printf '# A\n\n<!-- project-context begin -->\nProject context: [docs/ctx.md](docs/ctx.md)\n<!-- project-context end -->\n' > AGENTS.md
run find; ok "$([ $rc = 1 ] && has 'names docs/ctx.md, which does not exist'; echo $?)" "find: a pointer to a missing file"
cp docs/project-context.md docs/ctx.md
run find; ok "$([ $rc = 0 ] && has 'file: docs/ctx.md' && has 'AGENTS.md lines 3-5'; echo $?)" "find: through the pointer block"
rm AGENTS.md docs/ctx.md; echo outside > "$T/elsewhere.md"; ln -s "$T/elsewhere.md" AGENTS.md
run find; ok "$([ $rc = 1 ] && has 'unsafe: AGENTS.md' && ! has 'outside'; echo $?)" "find: AGENTS.md as a link is not read"
rm AGENTS.md; mv docs/project-context.md docs/other.md
run find; ok "$([ $rc = 1 ] && has 'none' && has 'docs/other.md'; echo $?)" "find: none, and names a file holding an anchor marker"
# An installed skill ships reference files that hold the marker as an example: they are not a project context.
mkdir -p .agents/skills/demo/references; echo '# demo' > .agents/skills/demo/SKILL.md; cp docs/other.md .agents/skills/demo/references/context-file.md
run find; ok "$([ $rc = 1 ] && has 'docs/other.md' && ! has '.agents/skills/demo'; echo $?)" "find: a marker inside a skill folder is not named, one outside still is"
echo '# root skill' > SKILL.md; run find; ok "$([ $rc = 1 ] && has 'docs/other.md'; echo $?)" "find: a SKILL.md at the repository root hides nothing"
rm -r .agents SKILL.md
mv docs/other.md docs/project-context.md
run safe ../x.md; ok "$([ $rc = 1 ] && has 'unsafe'; echo $?)" "safe refuses .."
run safe .git/x.md; ok "$([ $rc = 1 ]; echo $?)" "safe refuses .git"
run safe docs/a.txt; ok "$([ $rc = 1 ]; echo $?)" "safe refuses a file that is not .md"
ln -s "$T" docs/out; run safe docs/out/x.md; ok "$([ $rc = 1 ]; echo $?)" "safe refuses a path through a link"; rm docs/out
run safe docs/new/x.md; ok "$([ $rc = 0 ]; echo $?)" "safe accepts a new file in the repository"

# ---- markers, anchor, sizes, section ----
F=docs/project-context.md
run markers "$F"; ok "$([ $rc = 0 ]; echo $?)" "markers: ok"
cp "$F" "$T/bad.md"; sed -i 's/^<!-- context:rules end -->$/<!-- context:rules end --> /' "$T/bad.md"
run markers "$T/bad.md"; ok "$([ $rc = 1 ] && has 'rules end --> $'; echo $?)" "markers: a trailing space is shown and refused"
run anchor "$F" "$A2"; ok "$([ $rc = 0 ] && has "anchor: $A1" && has 'commits since the anchor: 1'; echo $?)" "anchor: found, one commit since"
ctx "$T/lost.md" 0123456789012345678901234567890123456789 3
run anchor "$T/lost.md" "$A2"; ok "$([ $rc = 1 ] && has 'anchor lost'; echo $?)" "anchor: a missing commit is lost"
run section rules "$F"; ok "$([ "$(printf '%s\n' "$out" | wc -l)" = 3 ]; echo $?)" "section prints one section"
ctx "$T/big.md" "$A1" 121
run sizes "$T/big.md"; ok "$([ $rc = 1 ] && has 'rules: 121 lines, over the limit of 120'; echo $?)" "sizes: over the limit"

# ---- splice and check-draft ----
cp "$F" "$T/before.md"; cp "$F" "$T/draft.md"
printf -- '- node 22\n' > "$T/stack.txt"; printf 'Commit: `%s`\nWritten: 2026-12-08\n' "$A2" > "$T/anchor.txt"
run splice "$T/draft.md" stack "$T/stack.txt"; run splice "$T/draft.md" anchor "$T/anchor.txt"
run check-draft "$T/before.md" "$T/draft.md"
ok "$([ $rc = 0 ] && has '+- node 22' && has 'rules: unchanged' && has 'text outside the markers: unchanged'; echo $?)" "check-draft: diffs per section, outside unchanged"
sed -i 's/Human footer./Changed footer./' "$T/draft.md"
run check-draft "$T/before.md" "$T/draft.md"; ok "$([ $rc = 1 ] && has 'CHANGED'; echo $?)" "check-draft: text outside the markers changed"
sed -i 's/Changed footer./Human footer./' "$T/draft.md"
run splice "$T/draft.md" nope "$T/stack.txt"; ok "$([ $rc = 64 ]; echo $?)" "splice refuses an unknown key"
ctx "$T/nonl.md" "$A1" 2; printf '%s' "$(cat "$T/nonl.md")" > "$T/nonl2.md"; cp "$T/nonl2.md" "$T/nonl-draft.md"
run splice "$T/nonl-draft.md" stack "$T/stack.txt"
ok "$([ $rc = 0 ] && [ -n "$(tail -c 1 "$T/nonl-draft.md")" ]; echo $?)" "splice keeps a file without a final newline without one"
run check-draft "$T/nonl2.md" "$T/nonl-draft.md"; ok "$([ $rc = 0 ] && has 'text outside the markers: unchanged'; echo $?)" "check-draft: same final byte is unchanged"
printf '\n' >> "$T/nonl-draft.md"
run check-draft "$T/nonl2.md" "$T/nonl-draft.md"; ok "$([ $rc = 1 ] && has 'added a newline at the end'; echo $?)" "check-draft: an added final newline is a change"
run check-draft "$T/nonl-draft.md" "$T/nonl2.md"; ok "$([ $rc = 1 ] && has 'lost the newline at the end'; echo $?)" "check-draft: a lost final newline is a change"

# ---- replace, changed, verify ----
run replace "$F" "$T/draft.md" "$T/before.md"
ok "$([ $rc = 0 ] && cmp -s "$F" "$T/draft.md" && [ -z "$(ls -A docs | grep '^\.project-context\.')" ]; echo $?)" "replace writes and leaves no temporary file"
run verify "$F" "$T/before.md" "$A2"
ok "$([ $rc = 0 ] && has "anchor: holds $A2" && has 'text outside the markers: unchanged' && has 'temporary files: none'; echo $?)" "verify: all checks pass"
cp "$F" "$T/before2.md"; echo 'A note added meanwhile.' >> "$F"; cp "$F" "$T/now.md"
run replace "$F" "$T/draft.md" "$T/before2.md"
ok "$([ $rc = 2 ] && cmp -s "$F" "$T/now.md"; echo $?)" "replace: the file changed since the draft, nothing written"
run changed "$T/before2.md" "$F"; ok "$([ $rc = 0 ] && has 'only text people wrote changed'; echo $?)" "changed: only text people wrote"
sed -i 's/- node 22/- node 24/' "$F"
run changed "$T/before2.md" "$F"; ok "$([ $rc = 1 ] && has 'generated section changed'; echo $?)" "changed: a generated section changed"
run replace docs/new.md "$T/draft.md" new; ok "$([ $rc = 0 ] && [ -f docs/new.md ]; echo $?)" "replace creates a new file"
run replace docs/new.md "$T/draft.md" new; ok "$([ $rc = 2 ]; echo $?)" "replace new: a file appeared, nothing written"
ln -s "$T/elsewhere.md" docs/link.md; run replace docs/link.md "$T/draft.md" new
ok "$([ $rc = 1 ] && [ "$(cat "$T/elsewhere.md")" = outside ]; echo $?)" "replace never writes through a link"
touch docs/.project-context.abc; run verify "$F" "$T/before.md" "$A2"; ok "$([ $rc = 1 ] && has 'temporary files left'; echo $?)" "verify: a temporary file left behind"
rm -f docs/.project-context.abc
# Two writes from the same before copy: the lock makes check and write one step, so only one of them writes.
cp "$F" "$T/same.md"; printf 'draft A\n' > "$T/dA.md"; printf 'draft B\n' > "$T/dB.md"
( cd "$R" && bash "$S" replace "$F" "$T/dA.md" "$T/same.md" >/dev/null 2>&1; echo $? > "$T/rcA" ) &
( cd "$R" && bash "$S" replace "$F" "$T/dB.md" "$T/same.md" >/dev/null 2>&1; echo $? > "$T/rcB" ) &
wait
ok "$([ "$(cat "$T/rcA" "$T/rcB" | sort | tr '\n' ' ')" = "0 2 " ] && { cmp -s "$F" "$T/dA.md" || cmp -s "$F" "$T/dB.md"; } && [ ! -e docs/.project-context.lock ]; echo $?)" "replace: two writes from one draft, exactly one writes, no lock left"
cp "$F" "$T/same2.md"; cp "$F" "$T/kept.md"; mkdir docs/.project-context.lock
run replace "$F" "$T/draft.md" "$T/same2.md"
ok "$([ $rc = 2 ] && has 'another write holds' && cmp -s "$F" "$T/kept.md" && [ -d docs/.project-context.lock ]; echo $?)" "replace: a held lock writes nothing and is not removed"
rmdir docs/.project-context.lock

printf '# Agents\n\n- Run `pnpm test` before every commit please.\nshort line\n' > AGENTS.md
printf '# Claude\n\n* run pnpm test before   every commit please.\n' > CLAUDE.md
git add AGENTS.md CLAUDE.md; git -c user.name=t -c user.email=t@localhost commit -q -m ctx; A3="$(git rev-parse HEAD)"
run repeats "$A3" AGENTS.md CLAUDE.md
ok "$([ $rc = 0 ] && has 'run pnpm test before every commit please. | AGENTS.md:3 CLAUDE.md:3' && ! has 'short line'; echo $?)" "repeats finds a line repeated across files, normalized"
run repeats "$A3" --worktree docs/project-context.md AGENTS.md
ok "$([ $rc = 0 ] && has 'no exact repeats'; echo $?)" "repeats: none"
run repeats nope AGENTS.md; ok "$([ $rc = 1 ]; echo $?)" "repeats refuses a missing commit"

run bogus; ok "$([ $rc = 64 ]; echo $?)" "unknown command exits 64"

echo "context.sh tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
