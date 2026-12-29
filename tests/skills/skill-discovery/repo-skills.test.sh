#!/usr/bin/env bash
# Tests for scripts/repo-skills.sh. Run: bash tests/skills/skill-discovery/repo-skills.test.sh
set -u
here="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-discovery"; R="$here/scripts/repo-skills.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
tmp="$(mktemp -d)"; empty="$(mktemp -d)"; many="$(mktemp -d)"; trap 'rm -rf "$tmp" "$empty" "$many"' EXIT
cd "$tmp" && git init -q && mkdir -p skills/demo node_modules/x skills/demo/evals/files/fx evals/cases/meta/demo/files/case-1/skills/nested .evals/runs/skills/scratch \
  && echo f > skills/demo/evals/files/fx/SKILL.md \
  && echo g > evals/cases/meta/demo/files/case-1/skills/nested/SKILL.md \
  && echo h > .evals/runs/skills/scratch/SKILL.md \
  && echo a > skills/demo/SKILL.md && echo b > node_modules/x/SKILL.md \
  && git add -A && git -c user.name=t -c user.email=t@l commit -qm init
out="$(bash "$R" "$tmp")"
t "repo-skills: commit and SKILL.md list, node_modules skipped" 'grep -q "^commit: " <<<"$out" && grep -q "skills/demo/SKILL.md" <<<"$out" && ! grep -q node_modules <<<"$out"'
t "repo-skills: legacy */evals/files/* fixtures skipped" '! grep -q evals/files <<<"$out"'
t "repo-skills: root evals/ and .evals/ fixtures skipped" '! grep -qE "/(evals/cases|\.evals)/" <<<"$out"'
mkdir -p "$tmp/qa/scenarios/meta/demo/files/case-1/skills/fake" && echo f2 > "$tmp/qa/scenarios/meta/demo/files/case-1/skills/fake/SKILL.md"
out_ex="$(bash "$R" --exclude qa "$tmp")"
t "repo-skills: --exclude skips relocated evals/cases fixtures" 'grep -q "skills/demo/SKILL.md" <<<"$out_ex" && ! grep -q "qa/scenarios" <<<"$out_ex"'
t "repo-skills: non-clone refused" '! bash "$R" "$empty" >/dev/null'
t "repo-skills: usage exit 64" 'bash "$R" >/dev/null 2>&1; [ $? -eq 64 ]'
t "repo-skills: unknown option and --exclude without a value exit 64" 'bash "$R" --all "$tmp" >/dev/null 2>&1; a=$?; bash "$R" --exclude >/dev/null 2>&1; [ "$a $?" = "64 64" ]'

# --- several clones: the folder that holds them, or each one
clone() { mkdir -p "$many/$1/skills/$2" && echo x > "$many/$1/skills/$2/SKILL.md" && git -C "$many/$1" init -q && git -C "$many/$1" add -A && git -C "$many/$1" -c user.name=t -c user.email=t@l commit -qm init; }
clone w/one alpha; clone w/two beta; clone "w/deep/three x" gamma
run() { out="$(bash "$R" "$@")"; rc=$?; }
run "$many/w"
t "a folder with clones: each one is listed with its own commit, one level deeper too" '[ $rc = 0 ] && [ "$(grep -c "^clone: " <<<"$out")" = 3 ] && grep -qx "commit: $(git -C "$many/w/two" rev-parse HEAD)" <<<"$out" && grep -qx "$many/w/one/skills/alpha/SKILL.md" <<<"$out" && grep -qx "$many/w/two/skills/beta/SKILL.md" <<<"$out" && grep -qx "$many/w/deep/three x/skills/gamma/SKILL.md" <<<"$out"'
t "a folder with clones: the last lines name what was listed" 'grep -qx "listed: 3 clone(s)" <<<"$out" && [ "$(tail -n 1 <<<"$out")" = "  $many/w/deep/three x" ] && ! grep -q "NOT LISTED" <<<"$out"'
run "$many/w/one" "$many/w/two/"
t "several clones as arguments" '[ $rc = 0 ] && grep -qx "listed: 2 clone(s)" <<<"$out" && ! grep -q gamma <<<"$out"'
run "$many/w/one" "$many/w"
t "a clone given twice is listed once" '[ $rc = 0 ] && grep -qx "listed: 3 clone(s)" <<<"$out" && [ "$(grep -c "alpha/SKILL.md" <<<"$out")" = 1 ]'
mkdir -p "$many/w/one/sub" && git -C "$many/w/one/sub" init -q
run "$many/w"
t "a repository inside a clone is not a clone of its own" '[ $rc = 0 ] && grep -qx "listed: 3 clone(s)" <<<"$out"'
run --exclude skills "$many/w"
t "--exclude holds for every clone" '[ $rc = 0 ] && ! grep -q "SKILL.md" <<<"$out"'

# --- a clone that is not finished
git init -q "$many/w/half"
run "$many/w"
t "no commit yet: exit 1, the clone is named, the others are listed" '[ $rc = 1 ] && grep -q "^NOT LISTED: $many/w/half: it has no commit" <<<"$out" && ! grep -qx "clone: $many/w/half" <<<"$out" && grep -qx "listed: 3 clone(s)" <<<"$out" && grep -q "beta/SKILL.md" <<<"$out"'
t "no commit yet: the last line says what to do" 'tail -n 1 <<<"$out" | grep -q "^NEXT: wait until every git clone has ended.*do not name it under Searched"'
git clone -q --no-checkout "$many/w/two" "$many/w/late"
run "$many/w/late"
t "files not written yet (HEAD is set, the index is not): exit 1 and no list" '[ $rc = 1 ] && grep -q "^NOT LISTED: $many/w/late: its files are not all written" <<<"$out" && ! grep -q "^commit: " <<<"$out"'
git -C "$many/w/late" checkout -q
run "$many/w/late"
t "the same clone when it is finished: listed" '[ $rc = 0 ] && grep -q "late/skills/beta/SKILL.md" <<<"$out"'
git clone -q --no-checkout "$many/w/two" "$many/w/one/broken"; rm "$many/w/one/broken/.git/HEAD"
run "$many/w/one/broken"
t "a broken clone inside another repository does not show the commit of that one" '[ $rc = 1 ] && ! grep -q "^commit: " <<<"$out"'
mkdir "$many/w/one/plain"
run "$many/w/one/plain"
t "a plain folder inside a repository is no clone" '[ $rc = 1 ] && grep -q "^NOT LISTED: .*plain: not a git clone, and no clone in it" <<<"$out"'
run "$many/w/one" "$empty"
t "one of two folders holds no clone: exit 1, the other is listed" '[ $rc = 1 ] && grep -qx "listed: 1 clone(s)" <<<"$out" && grep -q "^NOT LISTED: $empty: not a git clone" <<<"$out"'
git -C "$many/w/two" worktree add -q "$many/tree" 2>/dev/null
run "$many/tree"
t "a .git that is a file (worktree) is read" '[ $rc = 0 ] && grep -q "$many/tree/skills/beta/SKILL.md" <<<"$out"'
echo "repo-skills.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
