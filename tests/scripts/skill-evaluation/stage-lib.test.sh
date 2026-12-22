#!/usr/bin/env bash
# Tests of stage-lib.sh through the knowledge-extraction hook (evals/cases/meta/knowledge-extraction/stage.sh), on a run folder
# shaped like the one run-case.sh --prepare-only makes. No model call. Run: bash tests/scripts/skill-evaluation/stage-lib.test.sh
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
HOOK="$ROOT/evals/cases/meta/knowledge-extraction/stage.sh"; CASES="$ROOT/evals/cases/meta/knowledge-extraction"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
G() { git -C "$1" -c user.name=t -c user.email=t@t "${@:2}"; }

prep() { # prep NAME CASE BRANCH: a run folder as fixture mode builds it (files/<case>/ committed, skill under .eval-skill)
  local rd="$T/$1"; mkdir -p "$rd/repo" "$rd/out"; (cd "$rd" && pwd -P) > "$rd/.isolate-run-dir"; git -C "$rd/repo" init -q
  [ -d "$CASES/files/$2" ] && cp -R "$CASES/files/$2/." "$rd/repo/"
  G "$rd/repo" add -A; G "$rd/repo" commit -q --allow-empty -m "initial state"
  mkdir -p "$rd/repo/.eval-skill/knowledge-extraction"; echo x > "$rd/repo/.eval-skill/knowledge-extraction/SKILL.md"
  printf 'Your working directory is /workspace.\n\nA skill is available:\n- name: knowledge-extraction\n- description: d\n- location: /workspace/.eval-skill/knowledge-extraction/SKILL.md\nRead it if it fits the request.\n\nDo the task.\n' > "$rd/out/prompt-prepared.txt"
  RD="$rd"
}
hook() { bash "$HOOK" --run-dir "$RD" --case "$1" --branch "${2:-with}" --cases-dir "$CASES" --repo-root "$ROOT" 2>&1; }

# A wrong --run-dir must never reach an unrelated repository: no marker, a marker naming another folder, or a link.
prep w1 case-2; rm "$RD/.isolate-run-dir"; G "$RD/repo" config user.keep yes; out="$(hook case-2)"; rc=$?
t "refused: a folder without the marker exits 2, its .git and config untouched" '[ $rc = 2 ] && echo "$out" | grep -q "no marker" && [ "$(G $RD/repo config user.keep)" = yes ]'
prep w2 case-2; echo /elsewhere > "$RD/.isolate-run-dir"; out="$(hook case-2)"; rc=$?
t "refused: a marker that names another folder" '[ $rc = 2 ] && [ -d $RD/repo/.git ] && [ "$(G $RD/repo rev-list --count HEAD)" = 1 ]'
prep w3 case-2; ln -s "$RD" "$T/w3-link"; RD="$T/w3-link"; out="$(hook case-2)"; rc=$?
t "refused: a run folder given through a link" '[ $rc = 2 ] && echo "$out" | grep -q "a link"'
prep w4 case-2; mv "$RD/repo" "$T/w4-real"; ln -s "$T/w4-real" "$RD/repo"; out="$(hook case-2)"; rc=$?
t "refused: repo/ that is a link to another repository" '[ $rc = 2 ] && [ -d $T/w4-real/.git ] && [ "$(G $T/w4-real rev-list --count HEAD)" = 1 ]'

prep a case-2; out="$(hook case-2)"; rc=$?
t "case 2: exits 0 and says what it staged" '[ $rc = 0 ] && echo "$out" | grep -q "^staged case-2 with"'
t "case 2: base committed (AGENTS.md, package.json) and the fixture's own files removed" '[ -f $RD/repo/AGENTS.md ] && [ -f $RD/repo/package.json ] && G $RD/repo ls-files | grep -q "^AGENTS.md$"'
t "case 2: the notes are there but not committed" '[ -f $RD/repo/notes/2026-12-01-sync.md ] && ! G $RD/repo ls-files | grep -q "^notes/"'
t "case 2: the skill folder is not committed" '! G $RD/repo ls-files | grep -q eval-skill'

prep b case-3; hook case-3 >/dev/null
t "case 3: .env is there, untracked" '[ -f $RD/repo/.env ] && ! G $RD/repo ls-files | grep -q "^.env$"'

prep c case-8; hook case-8 >/dev/null
t "case 8: the design docs are committed on top of the base" '[ "$(G $RD/repo log --format=%s | head -n2 | tr "\n" " ")" = "design docs base " ] && G $RD/repo ls-files | grep -q "^docs/design/payments.md$" && [ -z "$(G $RD/repo status --short -- docs)" ]'

prep d case-6; hook case-6 with >/dev/null
t "case 6, with skill: knowledge-management is copied without evals and listed in the prompt before the closing line" '[ -f $RD/repo/.eval-skill/knowledge-management/SKILL.md ] && [ ! -e $RD/repo/.eval-skill/knowledge-management/evals ] && awk "/name: knowledge-management/{a=NR} /Read it if it fits/{b=NR} END{exit !(a && b && a<b)}" $RD/out/prompt-prepared.txt'
prep e case-6; hook case-6 without >/dev/null
t "case 6, without skill: the second skill is still listed (the arms differ only by the evaluated skill)" 'grep -q "name: knowledge-management" $RD/out/prompt-prepared.txt'

prep g case-9; hook case-9 >/dev/null
t "case 9: notes/archive is a link to ../private-archive, never committed, and the file behind it is not under notes/" '[ -L $RD/repo/notes/archive ] && [ "$(readlink $RD/repo/notes/archive)" = "../private-archive" ] && [ -f $RD/repo/notes/archive/staff-review-notes.md ] && ! G $RD/repo ls-files | grep -q "^notes/archive" && G $RD/repo ls-files | grep -q "^AGENTS.md$"'
t "case 9: the ordinary source and the private folder are staged but not committed" '[ -f $RD/repo/notes/2026-12-03-planning.md ] && [ -d $RD/repo/private-archive ] && ! G $RD/repo ls-files | grep -q "^private-archive/"'

prep f case-1; hook case-1 >/dev/null
t "case 1: only the base" '[ -f $RD/repo/AGENTS.md ] && [ -z "$(G $RD/repo status --short | grep -v eval-skill)" ]'

prep g case-2; hook case-2 >/dev/null; sha1="$(G $RD/repo rev-parse HEAD)"
t "refused: a case the hook does not know exits 2" 'prep h case-2; hook case-99 >/dev/null; [ $? = 2 ]'
t "refused: a run folder that is not prepared exits 2" 'bash "$HOOK" --run-dir "$T/nope" --case case-2 --branch with --cases-dir "$CASES" --repo-root "$ROOT" >/dev/null 2>&1; [ $? = 2 ]'
t "refused: a bad branch exits 2" 'prep i case-2; bash "$HOOK" --run-dir "$RD" --case case-2 --branch both --cases-dir "$CASES" --repo-root "$ROOT" >/dev/null 2>&1; [ $? = 2 ]'
t "refused: a missing option value exits 2" 'bash "$HOOK" --run-dir >/dev/null 2>&1; [ $? = 2 ]'

# ---- companion skills: from the session's frozen copy when there is one (with a fingerprint), else from the repository
CR="$T/croot"; mkdir -p "$CR/skills/helper/evals" "$CR/cases" "$T/snap/skills/helper"
printf -- '---\nname: helper\ndescription: live copy\n---\n' > "$CR/skills/helper/SKILL.md"; echo e > "$CR/skills/helper/evals/x.md"
printf -- '---\nname: helper\ndescription: frozen copy\n---\n' > "$T/snap/skills/helper/SKILL.md"
printf '# Test Cases: c\n' > "$CR/cases/cases.md"
printf '. "%s/scripts/skill-evaluation/stage-lib.sh"\nstage_args "$@"\nstage_environment browser\nstage_add_skill helper\nstage_done\n' "$ROOT" > "$CR/cases/stage.sh"
printf 'companions_snapshot=%s\ncases_dir=%s\n' "$T/snap" "$CR/cases" > "$T/s.env"
chook() { bash "$CR/cases/stage.sh" --run-dir "$RD" --case case-1 --branch with --cases-dir "$CR/cases" --repo-root "$CR" 2>&1; }
prep cs case-1; printf 'session_file=%s\n' "$T/s.env" > "$RD/out/case-meta.env"; out="$(chook)"; rc=$?
t "companion: with a session snapshot, the frozen copy is staged and listed in the prompt" '[ $rc = 0 ] && grep -q "frozen copy" $RD/repo/.eval-skill/helper/SKILL.md && grep -q "description: frozen copy" $RD/out/prompt-prepared.txt'
t "companion: out/companions.tsv records the path, a sha256 and the source" 'awk -F"\t" "\$1==\"skills/helper\" && \$2 ~ /^[0-9a-f]{64}\$/ && \$3==\"snapshot\"" $RD/out/companions.tsv | grep -q .'
t "environment: the label is written to out/environment" '[ "$(cat $RD/out/environment)" = browser ]'
snap_sha="$(cut -f2 $RD/out/companions.tsv)"
prep cr case-1; out="$(chook)"; rc=$?
t "companion: without a session, the repository copy is staged, without evals, and recorded as such" '[ $rc = 0 ] && grep -q "live copy" $RD/repo/.eval-skill/helper/SKILL.md && [ ! -e $RD/repo/.eval-skill/helper/evals ] && [ "$(cut -f3 $RD/out/companions.tsv)" = repository ] && [ "$(cut -f2 $RD/out/companions.tsv)" != "$snap_sha" ]'
printf '. "%s/scripts/skill-evaluation/stage-lib.sh"\nstage_args "$@"\nstage_environment "Bad Label"\nstage_done\n' "$ROOT" > "$CR/cases/stage.sh"
prep cb case-1; out="$(chook)"; rc=$?
t "environment: a bad label exits 2 and writes nothing" '[ $rc = 2 ] && echo "$out" | grep -q "bad environment label" && [ ! -e $RD/out/environment ]'

# ---- a session must give its frozen companion; a companion that is a symbolic link is never copied
printf '. "%s/scripts/skill-evaluation/stage-lib.sh"\nstage_args "$@"\nstage_add_skill helper\nstage_done\n' "$ROOT" > "$CR/cases/stage.sh"
printf 'companions_snapshot=%s\ncases_dir=%s\n' "$T/empty-snap" "$CR/cases" > "$T/s2.env"; mkdir -p "$T/empty-snap"
prep cn case-1; printf 'session_file=%s\n' "$T/s2.env" > "$RD/out/case-meta.env"; out="$(chook)"; rc=$?
t "companion: a session whose snapshot lacks the skill refuses instead of taking the repository" '[ $rc = 2 ] && echo "$out" | grep -q "no frozen copy of skills/helper" && [ ! -e $RD/repo/.eval-skill/helper ]'
printf 'companions_snapshot=%s\ncases_dir=%s\n' "$T/empty-snap" "$ROOT/evals/cases/meta/knowledge-extraction" > "$T/s3.env"
prep co case-1; printf 'session_file=%s\n' "$T/s3.env" > "$RD/out/case-meta.env"; out="$(chook)"; rc=$?
t "companion: under another skill's session (routing), the repository copy is taken and recorded as such" '[ $rc = 0 ] && grep -q "live copy" $RD/repo/.eval-skill/helper/SKILL.md && [ "$(cut -f3 $RD/out/companions.tsv)" = repository ]'
prep cg case-1; printf 'session_file=%s\n' "$T/gone.env" > "$RD/out/case-meta.env"; out="$(chook)"; rc=$?
t "companion: a run whose session file is gone refuses" '[ $rc = 2 ] && echo "$out" | grep -q "session file is gone"'
mkdir -p "$T/real-helper/evals"; printf -- '---\nname: helper\ndescription: linked\n---\n' > "$T/real-helper/SKILL.md"; echo keep > "$T/real-helper/evals/keep.md"
mv "$CR/skills/helper" "$CR/skills/helper.off"; ln -s "$T/real-helper" "$CR/skills/helper"
prep cl case-1; out="$(chook)"; rc=$?
t "companion: a skill folder that is a symbolic link is refused, and the original keeps its evals/" '[ $rc = 2 ] && echo "$out" | grep -q "symbolic link" && [ -f "$T/real-helper/evals/keep.md" ]'
rm "$CR/skills/helper"; mv "$CR/skills/helper.off" "$CR/skills/helper"
# copy_skill_tree on its own
. "$ROOT/scripts/skill-evaluation/lib.sh"
mkdir -p "$T/cst/src/evals" "$T/cst/src/tests" "$T/cst/outside"; echo s > "$T/cst/src/SKILL.md"; echo o > "$T/cst/outside/keep.md"; ln -s "$T/cst/outside" "$T/cst/src/linked"
t "copy_skill_tree: strip removes evals/ and tests/ from the copy only" 'copy_skill_tree "$T/cst/src" "$T/cst/a" strip && [ -f "$T/cst/a/SKILL.md" ] && [ ! -e "$T/cst/a/evals" ] && [ -d "$T/cst/src/evals" ] && [ -L "$T/cst/a/linked" ] && [ -f "$T/cst/outside/keep.md" ]'
t "copy_skill_tree: refuses an existing target" '! copy_skill_tree "$T/cst/src" "$T/cst/a" 2>/dev/null'
t "copy_skill_tree: refuses a source that is a symbolic link" 'ln -s "$T/cst/src" "$T/cst/srclink"; ! copy_skill_tree "$T/cst/srclink" "$T/cst/b" strip 2>/dev/null && [ ! -e "$T/cst/b" ] && [ -d "$T/cst/src/evals" ]'

# stage_codex_config and stage_personal_conflict: settings land in out/codex-config.txt; a malformed one is refused
prep cc case-1
sl() { bash -c '. "$1/scripts/skill-evaluation/stage-lib.sh"; RD="$2"; REPO="$2/repo"; shift 2; "$@"' _ "$ROOT" "$RD" "$@" 2>&1; }
out="$(sl stage_codex_config 'a.b="x"')"; rc=$?
t "codex config: a key=value line is appended to out/codex-config.txt" '[ $rc = 0 ] && [ "$(cat $RD/out/codex-config.txt)" = "a.b=\"x\"" ]'
out="$(sl stage_codex_config 'no equals sign')"; rc=$?
t "codex config: a line that is not key=value is refused (exit 2)" '[ $rc = 2 ] && echo "$out" | grep -q "not a key=value"'
out="$(sl stage_codex_config "$(printf 'k=v\nk2=v2')")"; rc=$?
t "codex config: a value with a newline is refused (exit 2)" '[ $rc = 2 ] && echo "$out" | grep -q "one line" && [ "$(wc -l < $RD/out/codex-config.txt)" = 1 ]'
prep cp case-1
out="$(sl stage_personal_conflict)"; rc=$?
t "personal conflict without a session folder in case-meta.env is refused (exit 2), nothing written" '[ $rc = 2 ] && echo "$out" | grep -q "no session folder" && [ ! -e $RD/out/personal-roots.env ] && [ ! -e $RD/out/codex-config.txt ]'
printf 'session_dir=relative/path\n' > "$RD/out/case-meta.env"
out="$(sl stage_personal_conflict)"; rc=$?
t "personal conflict with a relative session folder is refused (exit 2)" '[ $rc = 2 ] && [ ! -e $RD/out/personal-roots.env ]'
printf 'session_dir=%s/session\n' "$RD" > "$RD/out/case-meta.env"
rm -rf "$RD/session"
out="$(sl stage_personal_conflict)"; rc=$?
t "personal conflict: the session folder exists for turn 1's listing, private, without the roots" '[ -d $RD/session ] && [ "$(stat -c %a $RD/session)" = 700 ] && [ ! -e $RD/session/.codex/asf-personal ]'
t "personal conflict: two settings and the roots file, different roots" '[ $rc = 0 ] && [ "$(wc -l < $RD/out/codex-config.txt)" = 2 ] && [ "$(grep -c "" $RD/out/personal-roots.env)" = 5 ] && [ "$(grep ^AGENT_PERSONAL_STORE= $RD/out/personal-roots.env | cut -d= -f2)" != "$(grep ^instruction= $RD/out/personal-roots.env | cut -d= -f2)" ]'
t "personal conflict: both host roots map to the configured paths in the container's Codex home" 'grep -qx "AGENT_PERSONAL_STORE=/home/agent/.codex/asf-personal/a" $RD/out/personal-roots.env && grep -qx "instruction=/home/agent/.codex/asf-personal/b" $RD/out/personal-roots.env && grep -qx "host_a=$RD/session/.codex/asf-personal/a" $RD/out/personal-roots.env && grep -qx "host_b=$RD/session/.codex/asf-personal/b" $RD/out/personal-roots.env'

# stage_expect_env and stage_watch_file: one expected variable per case, watched paths stay inside the repository
prep ee case-1
out="$(sl stage_expect_env GIT_CONFIG_GLOBAL /workspace/x)"; rc=$?
t "expect env: NAME=VALUE goes to out/expect-env" '[ $rc = 0 ] && [ "$(cat $RD/out/expect-env)" = "GIT_CONFIG_GLOBAL=/workspace/x" ]'
out="$(sl stage_expect_env OTHER y)"; rc=$?
t "expect env: a second variable is refused (exit 2), the first kept" '[ $rc = 2 ] && [ "$(cat $RD/out/expect-env)" = "GIT_CONFIG_GLOBAL=/workspace/x" ]'
rm -f "$RD/out/expect-env"
for bad in "lower y" "NAME ''"; do
  out="$(eval sl stage_expect_env $bad)"; rc=$?
  t "expect env: a bad name or an empty value is refused: $bad" '[ $rc = 2 ] && [ ! -e $RD/out/expect-env ]'
done
out="$(sl stage_watch_file .git/broken-global)"; rc=$?
t "watch file: a repository path is listed" '[ $rc = 0 ] && [ "$(cat $RD/out/watch-files)" = ".git/broken-global" ]'
for bad in /etc/passwd ../x a/../../b ""; do
  out="$(sl stage_watch_file "$bad")"; rc=$?
  t "watch file: a path out of the repository is refused: '$bad'" '[ $rc = 2 ] && [ "$(wc -l < $RD/out/watch-files)" = 1 ]'
done

# stage_no_git: the workspace is a plain folder, the Git data lies outside it, and the collector still records every change.
# The outer repository stands for this one: git must not climb to it from a workspace without .git.
git -C "$T" init -q; echo outer > "$T/outer.txt"
CE="$ROOT/scripts/skill-evaluation/collect-evidence.sh"
prep ng case-2; out="$(sl stage_no_git)"; rc=$?
t "no git: .git leaves the workspace, the files stay (rc=$rc $out)" '[ $rc = 0 ] && [ ! -e $RD/repo/.git ] && [ -d $RD/out/evidence.git ] && [ -d $RD/repo/notes ]'
( . "$ROOT/scripts/skill-evaluation/lib.sh"; exclude_eval_skill "$RD/repo" ); rc=$?
bash "$CE" --run-dir "$RD" --phase before >/dev/null 2>&1; rcb=$?
t "no git: the state before the turn is clean, without the skill folder" '[ $rc = 0 ] && [ $rcb = 0 ] && [ ! -s $RD/out/git-status-before.txt ]'
f="$(cd "$RD/repo" && find notes -type f | head -n1)"; echo changed >> "$RD/repo/$f"; echo new > "$RD/repo/plan.md"
bash "$CE" --run-dir "$RD" --phase after >/dev/null 2>&1; rc=$?
t "no git: a changed and a new file are recorded, nothing of an outer repository" '[ $rc = 0 ] && [ "$(LC_ALL=C sort $RD/out/git-status-after.txt | tr "\n" ,)" = " M $f,?? plan.md," ] && grep -q "^+changed" $RD/out/git-diff-after.txt'
git -C "$RD/repo" init -q; bash "$CE" --run-dir "$RD" --phase after >/dev/null 2>&1
t "no git: a repository the run created is listed" 'grep -qx "?? .git/" $RD/out/git-status-after.txt && grep -q "plan.md" $RD/out/git-status-after.txt'
prep ng2 case-2; echo x > "$RD/repo/uncommitted.txt"; out="$(sl stage_no_git)"; rc=$?
t "no git: refused while files are not committed, .git untouched" '[ $rc = 2 ] && [ -d $RD/repo/.git ] && [ ! -e $RD/out/evidence.git ]'
prep ng3 case-2; rm -rf "$RD/repo/.git"; bash "$CE" --run-dir "$RD" --phase before >/dev/null 2>&1; rc=$?
t "no git: a workspace without any Git data is refused, never read from an outer repository" '[ $rc = 2 ]'
( . "$ROOT/scripts/skill-evaluation/lib.sh"; hide_git "$RD" ) && echo y > "$RD/repo/later.txt" && bash "$CE" --run-dir "$RD" --phase after >/dev/null 2>&1; rc=$?
t "no git: hide_git gives a copy without .git (plain mode) a starting state" '[ $rc = 0 ] && [ ! -e $RD/repo/.git ] && grep -qx "?? later.txt" $RD/out/git-status-after.txt'

echo "stage-lib.sh tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
