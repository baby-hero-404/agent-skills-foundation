#!/usr/bin/env bash
# Tests of skills/skill-discovery/scripts/local-skills.sh. Works only in a temporary folder; needs bash, coreutils, find and awk.
# Run from anywhere: bash tests/skills/skill-discovery/local-skills.test.sh

R="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-discovery"
T="$(mktemp -d)"; trap 'chmod -R u+rwx "$T"; rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
has() { grep -q -F -- "$1" <<<"$out"; }
skill() { local d="$1"; shift; mkdir -p "$d"; printf "%s\n" "$@" > "$d/SKILL.md"; }
# The skill is supplied inside the workspace, as in an evaluation.
W="$T/my work"; mkdir -p "$W/.agent/skill-discovery"; cp -R "$R/scripts" "$R/SKILL.md" "$W/.agent/skill-discovery/"; S="$W/.agent/skill-discovery/scripts/local-skills.sh"
run() { out="$(cd "$W" && bash "$S" "$@" 2>&1)"; rc=$?; }

run; t "no skill: says so, and that the search goes on" '[ $rc = 0 ] && has "local skills: 0 (" && has "NEXT: no skill in this folder. This is not the answer yet." && has "search the approved sources now (Step 3" && has "report-check.sh --draft"'
t "the next step names the exceptions" 'has "only the user can limit it" && has "no network" && has "Only a question to the user, or a Step 4 pause"'

skill "$W/skills/log" '---' 'name: log' 'description: "Writes a changelog: by type."' '---' 'Body line.'
skill "$W/skills/fold" '---' "name: 'fold'" 'description: >-' '  First part' '  and second part.' 'metadata:' '  version: "1"' '---' 'description: from the body'
skill "$W/skills/bare" 'No frontmatter.' 'name: body-name'
skill "$W/skills/with space" '---' 'name: spaced' 'description:' '---'
printf '%s\r\n' '---' 'name: crlf' 'description: Windows ends.' '---' > "$W/skills/crlf.md"; mkdir "$W/skills/crlf"; mv "$W/skills/crlf.md" "$W/skills/crlf/SKILL.md"
skill "$W" '---' 'name: rooted' 'description: At the root.' '---'
skill "$W/evals/cases/x/skills/fixture1" '---' 'name: f1' '---'; skill "$W/.evals/run/fixture2" '---' 'name: f2' '---'
skill "$W/skills/log/evals/files/case-1/fixture3" '---' 'name: f3' '---'; skill "$W/node_modules/p/fixture4" '---' 'name: f4' '---'; skill "$W/.git/fixture5" '---' 'name: f5' '---'
before="$(cd "$T" && find . -type f -exec cksum {} + | sort)"; run
t "every skill is counted once" '[ $rc = 0 ] && has "local skills: 6 (" && [ "$(grep -c "^- .*: .*: " <<<"$out")" = 6 ]'
t "path, name and description" 'has "- skills/log: log: Writes a changelog: by type." && ! has "Body line"'
t "a description over several lines" 'has "- skills/fold: fold: First part and second part." && ! has "from the body" && ! has "version"'
t "no frontmatter, no description" 'has "- skills/bare: (no name): (no description)" && has "- skills/with space: spaced: (no description)"'
t "Windows line ends, and a skill at the root" 'has "- skills/crlf: crlf: Windows ends." && has "- .: rooted: At the root."'
t "test fixtures, node_modules and .git are left out" '! grep -q "fixture[0-9]" <<<"$out"'
t "this skill itself is left out" '! has "skill-discovery: skill-discovery"'
t "with skills: read them first, and still go on when none fits" 'has "read its files (Step 4) before any outside request" && has "When none fits, that is not the answer yet." && ! has "no skill in this folder"'
t "writes nothing" '[ "$before" = "$(cd "$T" && find . -type f -exec cksum {} + | sort)" ]'
skill "$W/other/skill-discovery" '---' 'name: skill-discovery' 'description: Another copy.' '---'
run; t "another copy of the discovery skill is a skill of the repository" 'has "- other/skill-discovery: skill-discovery: Another copy."'
skill "$T/two/long" '---' 'name: long' "description: $(printf 'word %.0s' $(seq 300))end." '---'
run "$T/two"; t "another folder; a very long description is cut" '[ $rc = 0 ] && has "local skills: 1 (" && has "word ..." && ! has "end."'
if [ "$(id -u)" != 0 ]; then # root reads everything
  mkdir "$T/two/shut"; chmod 000 "$T/two/shut"; run "$T/two"; t "a folder that cannot be read" '[ $rc = 1 ] && has "WARNING" && has "- long: long:"'
  chmod 700 "$T/two/shut"; chmod 000 "$T/two/long/SKILL.md"; run "$T/two"; t "a SKILL.md that cannot be read is still named" '[ $rc = 1 ] && has "- long: (cannot be read)" && has "WARNING"'
fi
for a in "no/such" "--other" "a b"; do run $a; t "usage: $a" '[ $rc = 64 ] && ! has "NEXT"'; done
run --help; t "help" '[ $rc = 0 ] && has "Usage: local-skills.sh"'

echo "local-skills.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
