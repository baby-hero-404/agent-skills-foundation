#!/usr/bin/env bash
# Tests of examples/project-context/setup.sh: success and failure paths. Run: bash examples/project-context/setup.test.sh
S="$(cd "$(dirname "$0")" && pwd)/setup.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

sha="$(bash "$S" "$T/new")"
t "creates a repository with one commit" '[ "$(git -C "$T/new" rev-list --count HEAD)" = 1 ] && [ "$sha" = "$(git -C "$T/new" rev-parse HEAD)" ]'
t "working tree is clean" '[ -z "$(git -C "$T/new" status --porcelain)" ]'
t "sample files are committed" 'git -C "$T/new" cat-file -e HEAD:pyproject.toml && git -C "$T/new" cat-file -e HEAD:AGENTS.md && git -C "$T/new" cat-file -e HEAD:src/tasklist/store.py'
t "AGENTS.md rule is on line 3" '[ "$(git -C "$T/new" show HEAD:AGENTS.md | sed -n 3p)" = "- Read and write the task file only through \`src/tasklist/store.py\`." ]'
t "an empty existing folder is accepted" 'mkdir "$T/empty" && bash "$S" "$T/empty" >/dev/null'
t "a non-empty folder is refused" 'bash "$S" "$T/new" >/dev/null 2>&1; [ $? -eq 1 ]'
t "no argument: exit 64" 'bash "$S" >/dev/null 2>&1; [ $? -eq 64 ]'

mkdir -p "$T/hooks"
printf '#!/usr/bin/env bash\nexit 1\n' > "$T/hooks/pre-commit"
chmod +x "$T/hooks/pre-commit"
t "failed commit leaves dest empty and retry succeeds after hook removed" '
  ! GIT_CONFIG_PARAMETERS="'\''core.hooksPath=$T/hooks'\''" bash "$S" "$T/retry" >/dev/null 2>&1 \
  && [ ! -e "$T/retry" ] \
  && sha_r="$(bash "$S" "$T/retry")" \
  && [ "$sha_r" = "$(git -C "$T/retry" rev-parse HEAD)" ]
'

echo "setup.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
