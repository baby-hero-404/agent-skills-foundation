#!/usr/bin/env bash
# Tests for scripts/isolate.sh. Run: bash skills/skill-evaluator/evals/isolate.test.sh
# Works in a temporary repository; touches nothing else.
set -u
here="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-evaluator"
S="$here/scripts/isolate.sh"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
tmp="$(mktemp -d)"; outside="$(mktemp -d)"; mkdir "$outside/sk"; trap 'rm -rf "$tmp" "$outside"' EXIT
cd "$tmp" && git init -q && mkdir -p skills/demo/evals/files/case-1 && echo x > skills/demo/SKILL.md && echo secret > skills/demo/evals/cases.md \
  && echo fx > skills/demo/evals/files/case-1/a.txt && echo root > AGENTS.md && git add -A && git -c user.name=t -c user.email=t@l commit -qm init

out="$(bash "$S" baseline skills/demo)"; snap="$(sed -n 's/^snapshot: //p' <<<"$out")"
t "baseline: commit, clean, snapshot" '[ -f "$snap" ] && grep -q "uncommitted changes: no" <<<"$out"'
echo y >> skills/demo/SKILL.md
t "baseline: uncommitted skill change" 'bash "$S" baseline skills/demo | grep -q "uncommitted changes: yes"'
git checkout -q skills/demo/SKILL.md
t "baseline: missing skill refused" '! bash "$S" baseline skills/none >/dev/null'

rd="$(bash "$S" run skills/demo case-1 fixture with | sed -n 's/^run dir: //p')"
t "fixture: only fixture files, committed" '[ -f "$rd/repo/a.txt" ] && [ ! -e "$rd/repo/AGENTS.md" ] && [ -z "$(git -C "$rd/repo" status --porcelain)" ]'
t "fixture with skill: skill copied, evals removed" '[ -f "$rd/skill/demo/SKILL.md" ] && [ ! -e "$rd/skill/demo/evals" ]'
rd2="$(bash "$S" run skills/demo case-9 fixture | sed -n 's/^run dir: //p')"
t "fixture: no fixture folder gives empty repo, no skill copy" '[ -d "$rd2/repo/.git" ] && [ ! -e "$rd2/skill" ]'
echo staged > staged.txt && git add staged.txt; idx_before="$(git diff --cached --name-status)"
rd3="$(bash "$S" run skills/demo case-1 project with | sed -n 's/^run dir: //p')"
t "project: copy has project files, not the skill" '[ -f "$rd3/repo/AGENTS.md" ] && [ ! -e "$rd3/repo/skills/demo" ] && [ -f "$rd3/repo/a.txt" ]'
t "project: own repository with one commit, clean" '[ -d "$rd3/repo/.git" ] && [ "$(git -C "$rd3/repo" rev-list --all | wc -l)" -eq 1 ] && [ -z "$(git -C "$rd3/repo" status --porcelain)" ]'
t "project: the original history and criteria are not reachable" '! git -C "$rd3/repo" cat-file -e "$(git rev-parse HEAD)" 2>/dev/null && ! git -C "$rd3/repo" log --all -p | grep -q secret'
t "project: no worktree added, user index unchanged, staged file not copied" '[ "$(git worktree list | wc -l)" -eq 1 ] && [ "$(git diff --cached --name-status)" = "$idx_before" ] && [ ! -e "$rd3/repo/staged.txt" ] && [ ! -e "$rd3/index" ]'
git rm -q --cached staged.txt && rm -f staged.txt
printf 'ign.txt\n' > .gitignore && echo tracked > ign.txt && git add -f .gitignore ign.txt && git -c user.name=t -c user.email=t@l commit -qm ignored
rd3b="$(bash "$S" run skills/demo case-1 project | sed -n 's/^run dir: //p')"
t "project: a tracked file that .gitignore matches is still committed in the copy" '[ "$(git -C "$rd3b/repo" ls-files ign.txt)" = ign.txt ] && [ -z "$(git -C "$rd3b/repo" status --porcelain)" ]'
nohead="$(mktemp -d)"; scratch="$(mktemp -d)"
t "project: a failed build removes its run folder" '( cd "$nohead" && git init -q && mkdir -p skills/x && echo s > skills/x/SKILL.md && ! TMPDIR="$scratch" bash "$S" run skills/x case-1 project >/dev/null 2>&1 ) && [ -z "$(ls -A "$scratch")" ]'
rm -rf "$nohead" "$scratch"
rd4="$(bash "$S" run skills/demo case-1 plain | sed -n 's/^run dir: //p')"
t "plain: copy without the skill" '[ -f "$rd4/repo/AGENTS.md" ] && [ ! -e "$rd4/repo/skills/demo" ]'
t "plain: no .git in the copy, so the history of the removed evals cannot be read" '[ ! -e "$rd4/repo/.git" ] && ! grep -rqs secret "$rd4/repo"'
rd5="$(bash "$S" run skills/demo case-1 plain with | sed -n 's/^run dir: //p')"
t "plain with: skill copy present" '[ -f "$rd5/skill/demo/SKILL.md" ]'
# A private empty TMPDIR, so other tests running in parallel cannot change what is counted.
bad4="$outside/tmp4"; mkdir "$bad4"
t "bad 4th argument refused, no folder left" '! TMPDIR="$bad4" bash "$S" run skills/demo case-1 fixture wth >/dev/null 2>&1 && [ -z "$(ls -A "$bad4")" ]'
t "baseline outside the repository: not checked" 'o="$(bash "$S" baseline "$outside/sk")" && grep -q "not checked" <<<"$o"'
t "finish with extra argument refused" '! bash "$S" finish extra >/dev/null 2>&1'
t "bad mode refused" '! bash "$S" run skills/demo case-1 weird >/dev/null 2>&1'
t "preflight: tools present" 'bash "$S" preflight | grep -q "preflight: ok"'
t "preflight: a missing tool is named" 'o="$(PATH=/nonexistent /bin/bash "$S" preflight)"; [ $? -eq 1 ] && grep -q "^missing:.*awk" <<<"$o"'
printf '## Case 1: a\n- x\n\n## Case 2: b\n- y\n' > skills/demo/evals/cases.md && git add -A && git -c user.name=t -c user.email=t@l commit -qm cases
c1="$(git rev-parse HEAD)"
t "unchanged: skill and case at the same commit" 'bash "$S" unchanged skills/demo "$c1" | grep -q "^unchanged" && bash "$S" unchanged skills/demo "$c1" case-1 | grep -q "^unchanged"'
sed -i 's/- y/- z/' skills/demo/evals/cases.md
t "unchanged: an edit to case 2 does not change case 1" 'bash "$S" unchanged skills/demo "$c1" case-1 | grep -q "^unchanged"'
t "unchanged: an edit to case 2 is detected for case 2" 'o="$(bash "$S" unchanged skills/demo "$c1" case-2)"; [ $? -eq 1 ] && grep -q "case-2 text" <<<"$o"'
t "unchanged: evals/ edits do not count for the skill itself" 'bash "$S" unchanged skills/demo "$c1" | grep -q "^unchanged"'
echo z >> skills/demo/SKILL.md
t "unchanged: a SKILL.md edit is detected" 'o="$(bash "$S" unchanged skills/demo "$c1")"; [ $? -eq 1 ] && grep -q "skills/demo/SKILL.md" <<<"$o"'
git checkout -q skills/demo/SKILL.md skills/demo/evals/cases.md
echo new > skills/demo/evals/files/case-1/b.txt
t "unchanged: a new fixture file is detected for its case" 'o="$(bash "$S" unchanged skills/demo "$c1" case-1)"; [ $? -eq 1 ] && grep -q "b.txt" <<<"$o"'
rm skills/demo/evals/files/case-1/b.txt
nofix="$(mktemp -d)"
t "unchanged: a skill with no fixture folder gives no git warning" 'o="$(cd "$nofix" && git init -q && mkdir -p skills/n/evals && echo s > skills/n/SKILL.md && printf "# C\n\n## Case 1: a\n\n- **Prompt:** p\n" > skills/n/evals/cases.md && git add -A && git -c user.name=t -c user.email=t@l commit -qm i && bash "$S" unchanged skills/n "$(git rev-parse HEAD)" case-1 2>&1)"; [ "$o" = unchanged ]'
rm -rf "$nofix"
t "unchanged: unknown commit and unknown case refused" '! bash "$S" unchanged skills/demo deadbeef >/dev/null && o="$(bash "$S" unchanged skills/demo "$c1" case-9)"; [ $? -eq 1 ]'
t "usage exit 64" 'bash "$S" >/dev/null 2>&1; [ $? -eq 64 ]'

# The tests above committed fixture changes, which moves HEAD: take the snapshot a run would start from.
snap="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
t "check: unchanged" 'bash "$S" check "$snap" | grep -q unchanged'
echo stray > stray.txt
t "check: stray file detected" '! bash "$S" check "$snap" >/dev/null'
rm stray.txt
t "check: missing snapshot refused" '! bash "$S" check "$tmp/nope" >/dev/null'
# an already-modified file overwritten with other content keeps the same `git status` line
echo one > AGENTS.md; mkdir -p untracked/sub && echo a > untracked/sub/f.txt
snap2="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
t "check: modified file, same status" 'bash "$S" check "$snap2" | grep -q unchanged'
echo two > AGENTS.md
t "check: same status, different content detected" '! bash "$S" check "$snap2" >/dev/null'
echo one > AGENTS.md; echo b > untracked/sub/f.txt
t "check: content change inside an untracked folder detected" '! bash "$S" check "$snap2" >/dev/null'
git checkout -q AGENTS.md; rm -rf untracked
snap4="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
git -c user.name=t -c user.email=t@l commit -q --allow-empty -m "a run committed"
t "check: a commit made by a run moves HEAD and is detected although the tree is clean" 'out="$(bash "$S" check "$snap4")"; [ $? = 1 ] && grep -q "^[<>] head " <<<"$out"'
git reset -q --soft HEAD~1
t "check: back at the recorded HEAD the tree is unchanged again" 'bash "$S" check "$snap4" | grep -q unchanged'

# keep: the evidence of a run is copied to the runs dir before cleanup removes the run folder
t "paths: a runs dir next to the cases and reports dirs, and a runs root" '[ "$(bash "$S" paths skills/demo | sed -n "s/^runs dir: //p")" = "evals/runs/meta/demo" ] && bash "$S" paths --roots | grep -qx "runs root: evals/runs" && bash "$S" paths --workflow wf1 | grep -qx "runs dir: evals/runs/workflows/wf1"'
printf 'the prompt\n' > "$rd/prompt.md"; printf 'the answer\n' > "$rd/output.md"; printf '0\n' > "$rd/exit.txt"
echo made > "$rd/repo/new.txt"; echo edited >> "$rd/repo/AGENTS.md" 2>/dev/null || echo edited > "$rd/repo/AGENTS.md"
snap5="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
t "keep: refused before the working-tree check is recorded, nothing published" 'out="$(bash "$S" keep "$rd" skills/demo case-1-with 2026-02-03)"; [ $? = 1 ] && grep -q "isolate.sh check <snapshot>" <<<"$out" && [ ! -e evals/runs ]'
bash "$S" check "$snap5" "$rd" >/dev/null
t "keep: an answer that exec did not write needs its maker" 'out="$(bash "$S" keep "$rd" skills/demo case-1-with 2026-02-03)"; [ $? = 1 ] && grep -q -- "--made-by self" <<<"$out" && [ ! -e evals/runs ]'
kout="$(bash "$S" keep "$rd" skills/demo case-1-with 2026-02-03 --made-by subagent)"; krc=$?
kdir=evals/runs/meta/demo/2026-02-03/case-1-with
t "keep: copies prompt, output and exit code and prints the folder" '[ $krc = 0 ] && grep -qx "kept: $kdir" <<<"$kout" && [ "$(cat $kdir/output.md)" = "the answer" ] && [ "$(cat $kdir/prompt.md)" = "the prompt" ] && [ "$(cat $kdir/exit.txt)" = 0 ] && [ ! -e $kdir/stderr.txt ] && [ "$(cat $kdir/made-by.txt)" = "made by: subagent" ]'
t "keep: git-status.txt and changes.diff hold the run copy changes, a new file included" 'grep -q "new.txt" $kdir/git-status.txt && grep -q "^+made$" $kdir/changes.diff'
t "keep: the run copy itself is untouched (its index and files)" '[ -f "$rd/repo/new.txt" ] && [ -n "$(git -C "$rd/repo" status --porcelain)" ] && git -C "$rd/repo" diff --cached --quiet'
t "keep: evidence under the runs root is not a change a run made" 'bash "$S" check "$snap5" | grep -q unchanged'
t "keep: never overwrites kept evidence" 'out="$(bash "$S" keep "$rd" skills/demo case-1-with 2026-02-03)"; [ $? = 1 ] && grep -q "never overwritten" <<<"$out" && [ "$(cat $kdir/output.md)" = "the answer" ]'
keep_new() { # <arm> <keep arguments...>: keep a new run of case 1, already checked
  local d; d="$(bash "$S" run skills/demo case-1 fixture ${1/without/} | sed -n 's/^run dir: //p')"; echo "answer of ${*:2}" > "$d/output.md"; echo unchanged > "$d/check.txt"
  bash "$S" keep "$d" "${@:2}" --made-by subagent >/dev/null; local r=$?; bash "$S" cleanup "$d" >/dev/null; return $r
}
t "keep: a without arm and a repeat get their own folders" 'keep_new without skills/demo case-1-without 2026-02-03 && keep_new with skills/demo case-1-with-r2 2026-02-03 >/dev/null && [ -d evals/runs/meta/demo/2026-02-03/case-1-without ] && [ -d evals/runs/meta/demo/2026-02-03/case-1-with-r2 ]'
t "keep: two evaluations on one day keep apart when named after their report" 'keep_new with skills/demo case-1-with 2026-02-03-rerun && [ -d evals/runs/meta/demo/2026-02-03-rerun/case-1-with ] && [ -d evals/runs/meta/demo/2026-02-03/case-1-with ]'
t "keep: a failed step publishes nothing, leaves no temporary folder and keeps the run folder" 'e="$(bash "$S" run skills/demo case-9 fixture with | sed -n "s/^run dir: //p")"; echo x > "$e/output.md"; echo unchanged > "$e/check.txt"; echo garbage > "$e/repo/.git/HEAD"; out="$(bash "$S" keep "$e" skills/demo case-9-with 2026-02-04 --made-by self)"; r=$?; [ $r = 1 ] && grep -q "keep failed" <<<"$out" && grep -q "the run folder is kept" <<<"$out" && [ ! -e evals/runs/meta/demo/2026-02-04/case-9-with ] && [ -z "$(ls -A evals/runs/meta/demo/2026-02-04 2>/dev/null)" ] && [ -f "$e/output.md" ]; bash "$S" cleanup "$e" >/dev/null'
t "keep: a label or date that is not well formed is refused" '! bash "$S" keep "$rd" skills/demo ../x 2026-02-03 >/dev/null 2>&1 && ! bash "$S" keep "$rd" skills/demo case-1-with 3-2-2026 >/dev/null 2>&1 && ! bash "$S" keep "$rd" skills/demo case-1 2026-02-03 >/dev/null 2>&1'
t "keep: a folder that run did not make is refused" '! bash "$S" keep "$outside/fake" skills/demo case-2-with 2026-02-03 >/dev/null 2>&1 && [ ! -e evals/runs/meta/demo/2026-02-03/case-2-with ]'
t "keep: a run folder with nothing to keep is refused" 'e="$(bash "$S" run skills/demo case-9 fixture with | sed -n "s/^run dir: //p")"; ! bash "$S" keep "$e" skills/demo case-9-with 2026-02-03 >/dev/null 2>&1 && [ ! -e evals/runs/meta/demo/2026-02-03/case-9-with ]; bash "$S" cleanup "$e" >/dev/null'
# A repeated answer: the old one copied is refused; a session's own, or one whose maker is stated, is kept
again() { bash "$S" run skills/demo case-1 fixture "$@" 2>/dev/null | sed -n 's/^run dir: //p'; }
e="$(again with)"; printf 'the answer\n\n' > "$e/output.md"; echo unchanged > "$e/check.txt"
t "keep: an answer copied from an earlier evaluation is refused and names it" 'out="$(bash "$S" keep "$e" skills/demo case-1-with 2026-02-05)"; [ $? = 1 ] && grep -q "same text as $kdir/output.md" <<<"$out" && [ ! -e evals/runs/meta/demo/2026-02-05/case-1-with ]'
t "keep: a repeat label does not get round it" 'e2="$(again with)"; cp "$e/output.md" "$e/check.txt" "$e2/"; ! bash "$S" keep "$e2" skills/demo case-1-with-r3 2026-02-05 >/dev/null; r=$?; bash "$S" cleanup "$e2" >/dev/null; [ $r = 0 ]'
t "keep: an unknown --made-by, or --same-answer alone, is a usage error" 'for o in "--made-by someone" "--made-by" "--same-answer"; do bash "$S" keep "$e" skills/demo case-1-with 2026-02-05 $o >/dev/null 2>&1; [ $? = 64 ] || break; o=""; done; [ -z "$o" ]'
t "keep: naming the maker does not make a copied answer a run" 'out="$(bash "$S" keep "$e" skills/demo case-1-with 2026-02-05 --made-by subagent)"; [ $? = 1 ] && grep -q -- "--same-answer" <<<"$out" && [ ! -e evals/runs/meta/demo/2026-02-05/case-1-with ]'
t "keep: a stated maker keeps the repeated answer and records it" 'out="$(bash "$S" keep "$e" skills/demo case-1-with 2026-02-05 --made-by subagent --same-answer)" && grep -q "^note: the same answer as $kdir/output.md" <<<"$out" && grep -qx "made by: subagent; same text as $kdir/output.md" evals/runs/meta/demo/2026-02-05/case-1-with/made-by.txt'
bash "$S" cleanup "$e" >/dev/null
e="$(again with)"; echo p > "$e/prompt.md"; bash "$S" exec "$e" -- echo "the answer" >/dev/null; echo unchanged > "$e/check.txt"
t "keep: a repeated answer that exec wrote is kept with a note" 'out="$(bash "$S" keep "$e" skills/demo case-1-with 2026-02-06)" && grep -q "^note: the same answer.*exec started" <<<"$out" && grep -q "^made by: a session that exec started; same text as" evals/runs/meta/demo/2026-02-06/case-1-with/made-by.txt'
bash "$S" cleanup "$e" >/dev/null
e="$(again with)"; echo p > "$e/prompt.md"; bash "$S" exec "$e" -- echo "another answer" >/dev/null; echo "the answer" > "$e/output.md"; echo unchanged > "$e/check.txt"
t "keep: an old answer pasted over the session's own is refused" '! bash "$S" keep "$e" skills/demo case-1-with 2026-02-07 >/dev/null'
echo "typed in" > "$e/output.md"; echo unchanged > "$e/check.txt"; t "keep: so is any other text in place of what exec wrote" 'out="$(bash "$S" keep "$e" skills/demo case-1-with 2026-02-07)"; [ $? = 1 ] && grep -q -- "--made-by self" <<<"$out"'
bash "$S" cleanup "$e" >/dev/null
e="$(again)"; echo "the answer" > "$e/output.md"; echo unchanged > "$e/check.txt"
t "keep: the same text in the other arm is no repeat" 'bash "$S" keep "$e" skills/demo case-1-without 2026-02-05 --made-by subagent >/dev/null'
bash "$S" cleanup "$e" >/dev/null
e="$(again with)"; : > "$e/output.md"; echo unchanged > "$e/check.txt"; mkdir -p evals/runs/meta/demo/2026-02-01/case-1-with; : > evals/runs/meta/demo/2026-02-01/case-1-with/output.md
t "keep: an empty output is not a repeated answer" 'bash "$S" keep "$e" skills/demo case-1-with 2026-02-08 --made-by self >/dev/null && grep -qx "made by: self" evals/runs/meta/demo/2026-02-08/case-1-with/made-by.txt'
bash "$S" cleanup "$e" >/dev/null
# runner: which agent can start fresh sessions
rb="$outside/bin"; mkdir "$rb" "$rb/both" "$rb/cl" "$rb/no"
for c in bash git sed wc cat dirname basename mktemp awk grep; do ln -s "$(command -v $c)" "$rb/no/$c"; done; cp -P "$rb/no/"* "$rb/both/"; cp -P "$rb/no/"* "$rb/cl/"
printf '#!/bin/sh\n' | tee "$rb/both/codex" "$rb/both/claude" > "$rb/cl/claude"; chmod +x "$rb/both/codex" "$rb/both/claude" "$rb/cl/claude"
rn() { env -u CLAUDECODE -u CODEX_THREAD_ID -u CODEX_CI -u CODEX_SANDBOX "$@"; } # <VAR=value...> <command>: outside any agent
t "runner: inside Codex, only the Codex command" 'out="$(rn PATH="$rb/both" CODEX_THREAD_ID=1 bash "$S" runner)" && grep -q "exec <run-dir> -- codex exec --ephemeral --skip-git-repo-check -$" <<<"$out" && ! grep -q "^runner: claude" <<<"$out"'
t "runner: inside Claude Code, a subagent first, then the command" 'out="$(rn PATH="$rb/both" CLAUDECODE=1 bash "$S" runner)" && grep -q "first choice: a fresh subagent" <<<"$out" && grep -q -- "-- claude -p --no-session-persistence$" <<<"$out" && ! grep -q "^runner: codex" <<<"$out"'
t "runner: agent unknown or two signalled, both are listed" '( for v in A=1 "CLAUDECODE=1 CODEX_CI=1"; do out="$(rn PATH="$rb/both" $v bash "$S" runner)" && [ "$(grep -c "^runner: " <<<"$out")" = 2 ] && grep -q "of the agent you are" <<<"$out" || exit 1; done )'
t "runner: a CLI that is not installed is not listed" 'out="$(rn PATH="$rb/cl" bash "$S" runner)" && [ "$(grep "^runner: " <<<"$out")" = "runner: claude" ]'
t "runner: none exits 1 and says it is no reason to stop" 'out="$(rn PATH="$rb/no" bash "$S" runner)"; [ $? = 1 ] && grep -q "^runner: none.*no reason to stop" <<<"$out"'
t "runner: no printed command skips permissions" '! rn PATH="$rb/both" bash "$S" runner | grep -qiE -- "--(dangerously|yolo|full-auto|permission-mode)"'
t "runner: an argument is a usage error" 'bash "$S" runner x >/dev/null 2>&1; [ $? = 64 ]'
t "run: stdout is only the run dir, the next step is on stderr" 'out="$(CLAUDECODE= CODEX_CI=1 bash "$S" run skills/demo case-1 fixture 2>"$outside/next")"; d="${out#run dir: }"; bash "$S" cleanup "$d" >/dev/null; [ "$(wc -l <<<"$out")" = 1 ] && grep -q "^next: write $d/prompt.md" "$outside/next"'
t "keep: usage exit 64" 'bash "$S" keep "$rd" skills/demo >/dev/null 2>&1; [ $? -eq 64 ]'
# Kept evidence is immutable, whether Git ignores it or not: new evidence is fine, a changed, removed or renamed file is not.
echo 'evals/runs' >> .git/info/exclude
t "evidence: the folder is ignored by Git here, so only the snapshot can protect it" '[ -z "$(git status --porcelain --untracked-files=all | grep evals/runs)" ]'
snap6="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
t "evidence: nothing changed since the snapshot" 'bash "$S" check "$snap6" | grep -q unchanged'
keep_new with skills/demo case-1-with-r3 2026-02-03
t "evidence: a new kept folder after the snapshot is not a change" 'bash "$S" check "$snap6" | grep -q unchanged'
cp -R evals/runs "$tmp/evidence.bak"
echo tampered >> evals/runs/meta/demo/2026-02-03/case-1-with/output.md
t "evidence: a changed kept file is detected, although Git ignores the folder" 'out="$(bash "$S" check "$snap6")"; [ $? = 1 ] && grep -q "kept evidence was modified, removed or renamed" <<<"$out" && grep -q "case-1-with/output.md" <<<"$out"'
rm -rf evals/runs && cp -R "$tmp/evidence.bak" evals/runs
rm evals/runs/meta/demo/2026-02-03/case-1-with/git-status.txt
t "evidence: a removed kept file is detected" '! bash "$S" check "$snap6" >/dev/null'
rm -rf evals/runs && cp -R "$tmp/evidence.bak" evals/runs
mv evals/runs/meta/demo/2026-02-03/case-1-with evals/runs/meta/demo/2026-02-03/case-1-moved
t "evidence: a renamed kept folder is detected" '! bash "$S" check "$snap6" >/dev/null'
rm -rf evals/runs && cp -R "$tmp/evidence.bak" evals/runs
rm evals/runs/meta/demo/2026-02-03/case-1-with/output.md && ln -s /etc/hostname evals/runs/meta/demo/2026-02-03/case-1-with/output.md
t "evidence: a kept file replaced by a link is detected" '! bash "$S" check "$snap6" >/dev/null'
rm -rf evals/runs "$tmp/evidence.bak"
t "evidence: a snapshot taken with no evidence lets new evidence in" 'snap7="$(bash "$S" baseline skills/demo | sed -n "s/^snapshot: //p")"; keep_new with skills/demo case-1-with 2026-03-01 && bash "$S" check "$snap7" | grep -q unchanged'
rm -rf evals/runs
sed -i '/^evals\/runs$/d' .git/info/exclude

# cleanup removes only folders that `run` made
mkdir -p "$outside/fake/repo" "$outside/empty" "$outside/copied/repo"; echo keep > "$outside/fake/repo/keep.txt"
t "cleanup refuses a folder with repo/ but no marker" '! bash "$S" cleanup "$outside/fake" >/dev/null && [ -f "$outside/fake/repo/keep.txt" ]'
t "cleanup refuses an empty folder" '! bash "$S" cleanup "$outside/empty" >/dev/null && [ -d "$outside/empty" ]'
cp "$rd/.isolate-run-dir" "$outside/copied/"
t "cleanup refuses a marker copied from another run folder" '! bash "$S" cleanup "$outside/copied" >/dev/null && [ -d "$outside/copied/repo" ]'

for d in "$rd" "$rd2" "$rd3" "$rd4" "$rd5"; do bash "$S" cleanup "$d" >/dev/null; done
t "cleanup removes folders" '[ ! -e "$rd" ] && [ ! -e "$rd3" ]'
t "cleanup refuses a non-run folder" '! bash "$S" cleanup "$tmp" >/dev/null'
t "finish lists only the main tree" '[ "$(bash "$S" finish | wc -l)" -eq 1 ]'

mkdir -p packs/starter/adopted packs/starter/evals/adopted/files/case-1
echo p > packs/starter/adopted/SKILL.md
printf '## Case 1: a\n- x\n' > packs/starter/evals/adopted/cases.md
echo pfx > packs/starter/evals/adopted/files/case-1/p.txt
git add -A && git -c user.name=t -c user.email=t@l commit -qm pack
c2="$(git rev-parse HEAD)"
rd_pack="$(bash "$S" run packs/starter/adopted case-1 fixture with | sed -n 's/^run dir: //p')"
t "pack external evals: fixture copied and skill copied" '[ -f "$rd_pack/repo/p.txt" ] && [ -f "$rd_pack/skill/adopted/SKILL.md" ]'
bash "$S" cleanup "$rd_pack" >/dev/null
t "pack external evals: unchanged matches" 'bash "$S" unchanged packs/starter/adopted "$c2" case-1 | grep -q "^unchanged"'
echo changed >> packs/starter/evals/adopted/files/case-1/p.txt
t "pack external evals: fixture edit detected" 'o="$(bash "$S" unchanged packs/starter/adopted "$c2" case-1)"; [ $? -eq 1 ] && grep -q "p.txt" <<<"$o"'

mkdir -p skills/shared/evals/files/base skills/shared/evals/files/case-3 skills/shared/evals/files/case-2
echo sk > skills/shared/SKILL.md
echo base0 > skills/shared/evals/files/base/cfg.txt
echo secret0 > skills/shared/evals/files/case-3/env.txt
echo c2 > skills/shared/evals/files/case-2/only2.txt
cat > skills/shared/evals/cases.md <<'EOF'
# Test Cases: shared
## Setup
Use base/.
## Case 1: uses base
- **Initial state:** base
## Case 2: own fixture
- **Initial state:** case-2/only2.txt
- **Why:** unlike case-3, tests isolated file
## Case 4: uses case-3 fixture
- **Initial state:** copy case-3/env.txt
EOF
git add -A && git -c user.name=t -c user.email=t@l commit -qm shared
c3="$(git rev-parse HEAD)"
echo secret1 > skills/shared/evals/files/case-3/env.txt
t "unchanged: shared cross-case fixture edit detected on case-4" 'o="$(bash "$S" unchanged skills/shared "$c3" case-4)"; [ $? -eq 1 ] && grep -q "case-3/env.txt" <<<"$o"'
t "unchanged: unrelated case-2 stays unchanged when case-3 changes" 'bash "$S" unchanged skills/shared "$c3" case-2 | grep -q "^unchanged"'
git checkout -q skills/shared/evals/files/case-3/env.txt
echo base1 > skills/shared/evals/files/base/cfg.txt
t "unchanged: shared base/ fixture edit detected on case-1 and case-4" 'o1="$(bash "$S" unchanged skills/shared "$c3" case-1)"; [ $? -eq 1 ] && grep -q "base/cfg.txt" <<<"$o1" && o4="$(bash "$S" unchanged skills/shared "$c3" case-4)"; [ $? -eq 1 ]'
git checkout -q skills/shared/evals/files/base/cfg.txt
sed -i 's/Use base\//Use base\/ and git/' skills/shared/evals/cases.md
t "unchanged: setup preamble change detected" 'o="$(bash "$S" unchanged skills/shared "$c3" case-1)"; [ $? -eq 1 ] && grep -q "(setup)" <<<"$o"'

# an upstream evals/ folder without cases.md does not hide external cases
mkdir -p packs/starter/adopted2/evals packs/starter/evals/adopted2/files/case-1
echo up > packs/starter/adopted2/SKILL.md; echo notes > packs/starter/adopted2/evals/notes.txt
printf '## Case 1: a\n- x\n' > packs/starter/evals/adopted2/cases.md; echo pfx2 > packs/starter/evals/adopted2/files/case-1/q.txt
rd="$(bash "$S" run packs/starter/adopted2 case-1 fixture | sed -n 's/^run dir: //p')"
t "pack evals: upstream evals/ without cases.md still uses the pack's fixtures" '[ -f "$rd/repo/q.txt" ]'
bash "$S" cleanup "$rd" >/dev/null

# a case whose initial state is the project itself depends on the repository
mkdir -p skills/proj/evals
echo pk > skills/proj/SKILL.md
printf '## Case 1: on the project\n- **Initial state:** this repository\n## Case 2: on a fixture\n- **Initial state:** a repository with only case-2/f.txt\n' > skills/proj/evals/cases.md
mkdir -p skills/proj/evals/files/case-2 skills/proj/evals/files/shared && echo f > skills/proj/evals/files/case-2/f.txt && echo sh > skills/proj/evals/files/shared/s.txt
git add -A && git -c user.name=t -c user.email=t@l commit -qm proj
c4="$(git rev-parse HEAD)"
t "unchanged: project case at the same commit" 'bash "$S" unchanged skills/proj "$c4" case-1 | grep -q "^unchanged"'
echo more >> AGENTS.md; git add -A && git -c user.name=t -c user.email=t@l commit -qm "project change"
t "unchanged: a project change is detected for a project case" 'o="$(bash "$S" unchanged skills/proj "$c4" case-1)"; [ $? -eq 1 ] && grep -q "AGENTS.md" <<<"$o"'
t "unchanged: a project change does not affect a fixture case" 'bash "$S" unchanged skills/proj "$c4" case-2 | grep -q "^unchanged"'
c5="$(git rev-parse HEAD)"
# a shared fixture folder deleted since the commit is a change
git rm -rq skills/proj/evals/files/shared && git -c user.name=t -c user.email=t@l commit -qm "drop shared"
t "unchanged: a deleted shared fixture folder is detected" 'o="$(bash "$S" unchanged skills/proj "$c5" case-2)"; [ $? -eq 0 ] || true; o="$(bash "$S" unchanged skills/proj "$c4" case-2)"; [ $? -eq 1 ] && grep -q "shared/s.txt" <<<"$o"'

# a case whose initial state says "same as Case 6" inherits case 6's initial state and fixtures
mkdir -p skills/inherit/evals/files/case-6 skills/inherit/evals/files/case-8
echo ik > skills/inherit/SKILL.md; echo r0 > skills/inherit/evals/files/case-6/report.md; echo o > skills/inherit/evals/files/case-8/own.txt
printf '%s\n' '## Case 6: base' '- **Initial state:** the fixture files from `evals/files/case-6/`, committed.' \
  '## Case 7: builds on 6' '- **Initial state:** same as Case 6, then edit the skill.' \
  '## Case 8: unrelated' '- **Initial state:** the fixture files from `evals/files/case-8/`.' > skills/inherit/evals/cases.md
git add -A && git -c user.name=t -c user.email=t@l commit -qm inherit
c6="$(git rev-parse HEAD)"
t "unchanged: inheriting case at the same commit" 'bash "$S" unchanged skills/inherit "$c6" case-7 | grep -q "^unchanged"'
echo r1 > skills/inherit/evals/files/case-6/report.md
t "unchanged: a fixture edit of Case 6 changes Case 7" 'o="$(bash "$S" unchanged skills/inherit "$c6" case-7)"; [ $? -eq 1 ] && grep -q "case-6/report.md" <<<"$o"'
t "unchanged: a fixture edit of Case 6 leaves unrelated Case 8 unchanged" 'bash "$S" unchanged skills/inherit "$c6" case-8 | grep -q "^unchanged"'
git checkout -q skills/inherit/evals/files/case-6/report.md
sed -i 's/, committed\./, committed twice./' skills/inherit/evals/cases.md
t "unchanged: an initial-state edit of Case 6 changes Case 7" 'o="$(bash "$S" unchanged skills/inherit "$c6" case-7)"; [ $? -eq 1 ] && grep -q "inherited by case-7" <<<"$o"'
t "unchanged: an initial-state edit of Case 6 leaves Case 8 unchanged" 'bash "$S" unchanged skills/inherit "$c6" case-8 | grep -q "^unchanged"'
git checkout -q skills/inherit/evals/cases.md
# the same, written in lower case ("same files as case 6"), as several case files do
printf '%s\n' '## Case 9: lower case' '- **Initial state:** same files as case 6, committed.' >> skills/inherit/evals/cases.md
git add -A && git -c user.name=t -c user.email=t@l commit -qm lower; c9="$(git rev-parse HEAD)"
echo r2 > skills/inherit/evals/files/case-6/report.md
t "unchanged: \"same files as case 6\" in lower case inherits Case 6's fixtures" 'o="$(bash "$S" unchanged skills/inherit "$c9" case-9)"; [ $? -eq 1 ] && grep -q "case-6/report.md" <<<"$o"'
git checkout -q skills/inherit/evals/files/case-6/report.md
git checkout -q skills/inherit/evals/cases.md

# a chain of inherited cases (9 -> 4 -> 3, and 3 uses case 1's fixtures) is followed to the end
mkdir -p skills/chain/evals/files/case-1 skills/chain/evals/files/case-3 skills/chain/evals/files/case-8
echo ck > skills/chain/SKILL.md; echo a0 > skills/chain/evals/files/case-1/app.txt; echo c0 > skills/chain/evals/files/case-3/ctx.txt
echo o > skills/chain/evals/files/case-8/own.txt
printf '%s\n' '## Case 1: base' '- **Initial state:** the fixture files from `evals/files/case-1/`.' \
  '## Case 3: on top' '- **Initial state:** the files from `evals/files/case-1/`, then `evals/files/case-3/` over them.' \
  '## Case 4: like 3' '- **Initial state:** same as Case 3, with a copy saved.' \
  '## Case 8: unrelated' '- **Initial state:** the fixture files from `evals/files/case-8/`.' \
  '## Case 9: like 4' '- **Initial state:** same as Case 4.' > skills/chain/evals/cases.md
git add -A && git -c user.name=t -c user.email=t@l commit -qm chain
c7="$(git rev-parse HEAD)"
t "unchanged: chained case at the same commit" 'bash "$S" unchanged skills/chain "$c7" case-9 | grep -q "^unchanged"'
echo a1 > skills/chain/evals/files/case-1/app.txt
t "unchanged: a fixture two levels down (case-1 via Case 4 and Case 3) changes Case 9" 'o="$(bash "$S" unchanged skills/chain "$c7" case-9)"; [ $? -eq 1 ] && grep -q "case-1/app.txt" <<<"$o"'
t "unchanged: that fixture leaves unrelated Case 8 unchanged" 'bash "$S" unchanged skills/chain "$c7" case-8 | grep -q "^unchanged"'
git checkout -q skills/chain/evals/files/case-1/app.txt
sed -i 's/over them\./over them, committed./' skills/chain/evals/cases.md
t "unchanged: an initial-state edit of Case 3 changes Case 9" 'o="$(bash "$S" unchanged skills/chain "$c7" case-9)"; [ $? -eq 1 ] && grep -q "Case 3 initial state, inherited by case-9" <<<"$o"'
git checkout -q skills/chain/evals/cases.md
sed -i 's/same as Case 4\./same as Case 5./' skills/chain/evals/cases.md
t "unchanged: an inherited case that does not exist counts as changed" 'o="$(bash "$S" unchanged skills/chain "$c7" case-9)"; [ $? -eq 1 ] && grep -q "Case 5, inherited by case-9, missing" <<<"$o"'
git checkout -q skills/chain/evals/cases.md

# file names Git quotes (non-ASCII) are still hashed: an overwrite of an already-modified file is seen
printf 'v1\n' > "tệp mới.txt"; git add -A && git -c user.name=t -c user.email=t@l commit -qm vi
printf 'v2\n' > "tệp mới.txt"
snap3="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"
printf 'v3\n' > "tệp mới.txt"
t "check: overwrite of a modified file with a Vietnamese name detected" '! bash "$S" check "$snap3" >/dev/null'
git checkout -q -- "tệp mới.txt"

# run removes the skill only inside the copy, and only for a skill inside this repository
t "run: case name with a path refused" 'bash "$S" run skills/demo "case-1/../.." fixture >/dev/null 2>&1; [ $? -eq 64 ]'
t "run: a project run of a skill outside the repository refused, the folder kept" '! bash "$S" run "$outside/sk" case-1 project >/dev/null 2>&1 && [ -d "$outside/sk" ]'
t "run: a plain run of a skill path that leaves the repository refused" '! bash "$S" run "../$(basename "$outside")/sk" case-1 plain >/dev/null 2>&1 && [ -d "$outside/sk" ]'
t "run: a plain run of the repository root refused" '! bash "$S" run "skills/.." case-1 plain >/dev/null 2>&1 && [ -f AGENTS.md ]'

# --- New layout (evals/cases/<ns>/<name>) tests (E1, E3, E10, E13, E16) ---
mkdir -p skills/newmeta evals/cases/meta/newmeta/files/case-6 evals/reports/meta/newmeta evals/workflows/wf
echo nm > skills/newmeta/SKILL.md
printf '# Test Cases: newmeta\n\n## Case 6: nested\n- **Initial state:** fixture files from `files/case-6/`\n' > evals/cases/meta/newmeta/cases.md
mkdir -p evals/cases/meta/newmeta/files/case-6/evals/reports/meta/commit-message evals/cases/meta/newmeta/files/case-6/evals/cases/meta/commit-message
echo nested_rpt > evals/cases/meta/newmeta/files/case-6/evals/reports/meta/commit-message/2026-01-10.md
echo nested_case > evals/cases/meta/newmeta/files/case-6/evals/cases/meta/commit-message/cases.md
echo host_rpt > evals/reports/meta/newmeta/2026-12-01.md
echo wf_case > evals/workflows/wf/cases.md

mkdir -p packs/eng/pkskill evals/cases/eng/pkskill/files/case-1
echo pk > packs/eng/pkskill/SKILL.md
printf '## Case 1: a\n- **Initial state:** fixture files\n' > evals/cases/eng/pkskill/cases.md
echo pkfx > evals/cases/eng/pkskill/files/case-1/pk.txt

mkdir -p packs/eng/adoptnew evals/cases/eng/adoptnew/files/case-1
echo ad > packs/eng/adoptnew/SKILL.md
printf '## Case 1: a\n- **Initial state:** fixture files\n' > evals/cases/eng/adoptnew/cases.md
echo adfx > evals/cases/eng/adoptnew/files/case-1/ad.txt

git add -A && git -c user.name=t -c user.email=t@l commit -qm newlayout
c_new="$(git rev-parse HEAD)"

# E13: baseline prints skill id and cases tree id, or "uncommitted" when cases change
b_new="$(bash "$S" baseline skills/newmeta)"
expected_tree="$(git rev-parse HEAD:evals/cases/meta/newmeta)"
t "baseline new layout: prints skill id and cases tree" 'grep -q "^skill id: meta/newmeta$" <<<"$b_new" && grep -q "^cases tree: $expected_tree$" <<<"$b_new"'
echo edit >> evals/cases/meta/newmeta/files/case-6/evals/cases/meta/commit-message/cases.md
t "baseline new layout: uncommitted cases change prints uncommitted" 'bash "$S" baseline skills/newmeta | grep -q "^cases tree: uncommitted$"'
git checkout -q evals/cases/meta/newmeta/files/case-6/evals/cases/meta/commit-message/cases.md

# paths: the one definition of a skill's id, cases dir and reports dir; baseline prints the same reports dir
p_new="$(bash "$S" paths skills/newmeta)"
t "paths: id, cases dir and reports dir of a meta skill" 'grep -q "^skill id: meta/newmeta$" <<<"$p_new" && grep -q "^cases dir: evals/cases/meta/newmeta$" <<<"$p_new" && grep -q "^reports dir: evals/reports/meta/newmeta$" <<<"$p_new"'
t "paths: baseline prints the same reports dir" 'bash "$S" baseline skills/newmeta | grep -q "^reports dir: evals/reports/meta/newmeta$"'
p_wf="$(bash "$S" paths --workflow new-staff-onboarding)"
t "paths --workflow: cases dir and reports dir of a workflow" 'grep -qx "cases dir: evals/workflows/new-staff-onboarding" <<<"$p_wf" && grep -qx "reports dir: evals/reports/workflows/new-staff-onboarding" <<<"$p_wf"'
t "paths --workflow: a name with a slash or without a name exits 64" 'bash "$S" paths --workflow ../x >/dev/null 2>&1; [ $? -eq 64 ] && bash "$S" paths --workflow >/dev/null 2>&1; [ $? -eq 64 ]'
t "paths: a folder that is not a skill path is refused" '! bash "$S" paths docs >/dev/null 2>&1'
t "paths: usage exit 64 without an argument" 'bash "$S" paths >/dev/null 2>&1; [ $? -eq 64 ]'

# plain run with the run folder INSIDE the project (TMPDIR under the repository): the copy must not recurse into itself
mkdir -p .evals/runs
rd_in="$(TMPDIR="$PWD/.evals/runs" bash "$S" run skills/demo case-1 plain | sed -n 's/^run dir: //p')"
t "plain run with the run folder inside the repository: copy succeeds, run folder not copied into itself" '[ -n "$rd_in" ] && case "$rd_in" in "$PWD"/.evals/runs/*) true ;; *) false ;; esac && [ -f "$rd_in/repo/AGENTS.md" ] && [ ! -e "$rd_in/repo/.evals" ] && [ ! -e "$rd_in/repo/skills/demo" ] && [ -f "$rd_in/repo/a.txt" ]'
[ -z "$rd_in" ] || bash "$S" cleanup "$rd_in" >/dev/null
rm -rf .evals

# layout: the table of where skills and namespaces live; `paths` must agree with it for every skill it lists
lay_root="$(mktemp -d)"; mkdir -p "$lay_root/skills/s1" "$lay_root/skills/nodoc" "$lay_root/packs/pk/p1" "$lay_root/extensions/ex/skills/e1" "$lay_root/examples/pr/skills/x1" "$lay_root/packs/pk/notaskill"
for f in skills/s1 packs/pk/p1 extensions/ex/skills/e1 examples/pr/skills/x1; do echo x > "$lay_root/$f/SKILL.md"; done
lay="$(bash "$S" layout "$lay_root")"
t "layout: one skill line per SKILL.md folder, with id and relative path" 'for l in "skill meta/s1 skills/s1" "skill pk/p1 packs/pk/p1" "skill ex/e1 extensions/ex/skills/e1" "skill pr/x1 examples/pr/skills/x1"; do grep -qx "$l" <<<"$lay" || exit 1; done; [ "$(grep -c "^skill " <<<"$lay")" -eq 4 ]'
t "layout: namespace lines for pack, extension and example" 'for l in "namespace pack pk packs/pk" "namespace extension ex extensions/ex" "namespace example pr examples/pr"; do grep -qx "$l" <<<"$lay" || exit 1; done'
t "layout: a missing root is refused" '! bash "$S" layout "$lay_root/none" >/dev/null 2>&1'
t "layout: empty root prints nothing and succeeds" 'e="$(mktemp -d)"; [ -z "$(bash "$S" layout "$e")" ]; r=$?; rmdir "$e"; [ $r -eq 0 ]'
t "layout and paths agree on the id of every skill layout lists" 'while read -r k id path; do [ "$k" = skill ] || continue; [ "$(cd "$lay_root" && bash "$S" paths "$path" | sed -n "s/^skill id: //p")" = "$id" ] || exit 1; done < <(sed -n "s/^skill //p" <<<"$lay" | sed "s/^/skill /")'
rm -rf "$lay_root"

# E16: host evals/ is stripped in project & plain runs (both with and without), while nested fixture evals/ survives intact
tree_hash_list() { (cd "$1" && find . -type f -not -path './.git/*' -not -path './.git' -print0 | LC_ALL=C sort -z | xargs -0 -r sha256sum); }
for mode in project plain; do
  for arm in with without; do
    extra=""; [ "$arm" = with ] && extra="with"
    rd_e16="$(bash "$S" run skills/newmeta case-6 "$mode" $extra | sed -n 's/^run dir: //p')"
    t "E16 newmeta $mode $arm: host evals stripped, nested fixture evals intact" '
      [ ! -e "$rd_e16/repo/skills/newmeta" ] &&
      [ ! -e "$rd_e16/repo/evals/reports/meta/newmeta" ] &&
      [ ! -e "$rd_e16/repo/evals/workflows" ] &&
      [ ! -e "$rd_e16/repo/evals/cases/eng" ] &&
      [ "$(cat "$rd_e16/repo/evals/reports/meta/commit-message/2026-01-10.md")" = "nested_rpt" ] &&
      [ "$(cat "$rd_e16/repo/evals/cases/meta/commit-message/cases.md")" = "nested_case" ] &&
      ( [ "$arm" = without ] && [ ! -e "$rd_e16/skill" ] || [ -f "$rd_e16/skill/newmeta/SKILL.md" ] )
    '
    # Exact tree check: host repo minus skills/newmeta and minus host evals/, plus fixture files
    expected_list="$( (cd "$tmp" && find . -type f -not -path './.git/*' -not -path './skills/newmeta/*' -not -path './evals/*' -print0 | xargs -0 -r sha256sum; cd "$tmp/evals/cases/meta/newmeta/files/case-6" && find . -type f -print0 | xargs -0 -r sha256sum) | LC_ALL=C sort )"
    actual_list="$(tree_hash_list "$rd_e16/repo" | LC_ALL=C sort)"
    t "E16 newmeta $mode $arm: full repo tree & sha256 match" '[ "$expected_list" = "$actual_list" ]'
    bash "$S" cleanup "$rd_e16" >/dev/null
  done
done

# E16: fixture mode with nested evals/
rd_fx16="$(bash "$S" run skills/newmeta case-6 fixture with | sed -n 's/^run dir: //p')"
t "E16 newmeta fixture with: nested evals intact, no host evals" '[ "$(cat "$rd_fx16/repo/evals/reports/meta/commit-message/2026-01-10.md")" = "nested_rpt" ] && [ ! -e "$rd_fx16/repo/evals/workflows" ] && [ -f "$rd_fx16/skill/newmeta/SKILL.md" ]'
bash "$S" cleanup "$rd_fx16" >/dev/null

# E16: pack skill and adopt skill in new layout
for psk in packs/eng/pkskill packs/eng/adoptnew; do
  rd_p="$(bash "$S" run "$psk" case-1 project with | sed -n 's/^run dir: //p')"
  t "E16 $psk project with: skill & host evals removed, fixture kept" '[ ! -e "$rd_p/repo/$psk" ] && [ ! -e "$rd_p/repo/evals" ] && [ -f "$rd_p/repo/$(basename "$psk" | sed "s/pkskill/pk.txt/;s/adoptnew/ad.txt/")" ] && [ -f "$rd_p/skill/$(basename "$psk")/SKILL.md" ]'
  bash "$S" cleanup "$rd_p" >/dev/null
done

# E16: project-type case unchanged ignores host evals/
mkdir -p skills/projnew evals/cases/meta/projnew
echo pn > skills/projnew/SKILL.md
printf '## Case 1: on the project\n- **Initial state:** this repository\n' > evals/cases/meta/projnew/cases.md
git add -A && git -c user.name=t -c user.email=t@l commit -qm projnew
c_projnew="$(git rev-parse HEAD)"
echo extra_rpt > evals/reports/meta/newmeta/extra.md
t "E16 unchanged project case ignores host evals/ changes" 'bash "$S" unchanged skills/projnew "$c_projnew" case-1 | grep -q "^unchanged"'
rm evals/reports/meta/newmeta/extra.md

# E3: unchanged across migration boundary (old layout at commit, new layout in working tree) -> changed
mkdir -p skills/migrated/evals/files/case-1
echo mg > skills/migrated/SKILL.md
printf '## Case 1: a\n- **Initial state:** files/case-1/\n' > skills/migrated/evals/cases.md
echo mfx > skills/migrated/evals/files/case-1/m.txt
git add -A && git -c user.name=t -c user.email=t@l commit -qm pre_migrate
c_pre_mig="$(git rev-parse HEAD)"
mkdir -p evals/cases/meta/migrated
git mv skills/migrated/evals/cases.md evals/cases/meta/migrated/cases.md
git mv skills/migrated/evals/files evals/cases/meta/migrated/files
t "E3 unchanged across old->new migration boundary reports changed" 'o="$(bash "$S" unchanged skills/migrated "$c_pre_mig" case-1)"; [ $? -eq 1 ] && grep -q "missing at the commit" <<<"$o"'

# Legacy Adopt layout (packs/starter/evals/adopted/) AND staged Adopt migration (HEAD has old path, working tree has new path):
# project & plain runs must strip BOTH legacy packs/starter/evals/adopted/ and root evals/
for mode in project plain; do
  rd_leg="$(bash "$S" run packs/starter/adopted case-1 "$mode" with | sed -n 's/^run dir: //p')"
  t "legacy Adopt $mode: packs/starter/evals/adopted removed, fixture kept" '[ ! -e "$rd_leg/repo/packs/starter/adopted" ] && [ ! -e "$rd_leg/repo/packs/starter/evals/adopted" ] && [ ! -e "$rd_leg/repo/evals" ] && [ -f "$rd_leg/repo/p.txt" ]'
  bash "$S" cleanup "$rd_leg" >/dev/null
done

mkdir -p packs/starter/adoptstaged packs/starter/evals/adoptstaged/files/case-1
echo as > packs/starter/adoptstaged/SKILL.md
printf '## Case 1: a\n- **Initial state:** files/case-1/\n' > packs/starter/evals/adoptstaged/cases.md
echo asfx > packs/starter/evals/adoptstaged/files/case-1/as.txt
git add -A && git -c user.name=t -c user.email=t@l commit -qm adopt_pre_migrate
mkdir -p evals/cases/starter/adoptstaged
git mv packs/starter/evals/adoptstaged/cases.md evals/cases/starter/adoptstaged/cases.md
git mv packs/starter/evals/adoptstaged/files evals/cases/starter/adoptstaged/files
rd_staged="$(bash "$S" run packs/starter/adoptstaged case-1 project with | sed -n 's/^run dir: //p')"
t "staged Adopt project run: HEAD legacy packs/starter/evals/adoptstaged stripped, fixture kept" '[ ! -e "$rd_staged/repo/packs/starter/adoptstaged" ] && [ ! -e "$rd_staged/repo/packs/starter/evals/adoptstaged" ] && [ ! -e "$rd_staged/repo/evals" ] && [ -f "$rd_staged/repo/as.txt" ]'
bash "$S" cleanup "$rd_staged" >/dev/null

# Temporary .evals/ scratch directory in repo root must be stripped in plain and project runs
mkdir -p .evals/smoke .evals/runs
printf 'smoke\n' > .evals/smoke/smoke.txt
printf 'secret trace\n' > .evals/runs/trace.log
for mode in project plain; do
  rd_dot="$(bash "$S" run skills/newmeta case-6 "$mode" with | sed -n 's/^run dir: //p')"
  t ".evals stripped in $mode run" '[ ! -e "$rd_dot/repo/.evals" ]'
  bash "$S" cleanup "$rd_dot" >/dev/null
done
rm -rf .evals

# quick-baseline: a full report whose snapshot header verifies
qb_commit="$(git rev-parse HEAD)"; qb_tree="$(git rev-parse HEAD:skills/demo/evals)"; qb_dir="$(bash "$S" paths skills/demo | sed -n 's/^reports dir: //p')"
t "quick-baseline: no report gives none, exit 1" '! bash "$S" quick-baseline skills/demo >/dev/null && bash "$S" quick-baseline skills/demo | grep -q "^baseline: none"'
mkdir -p "$qb_dir"
printf -- '- **Skill:** `meta/demo`, version 0.1.0, commit %s, uncommitted changes: no\n- **Cases:** commit %s, tree %s\n- **Mode:** full\n' "$qb_commit" "$qb_commit" "$qb_tree" > "$qb_dir/2026-01-10.md"
out="$(bash "$S" quick-baseline skills/demo)"; code=$?
t "quick-baseline: verified header is ok (backticks allowed)" '[ $code -eq 0 ] && grep -q "^baseline: ok" <<<"$out" && grep -q "^skill commit: $qb_commit" <<<"$out"'
printf -- '- **Skill:** meta/demo, version 0.1.0, commit %s\n- **Mode:** full\n' "$qb_commit" > "$qb_dir/legacy.md"
t "quick-baseline: legacy report without Cases line refused" 'bash "$S" quick-baseline skills/demo "$qb_dir/legacy.md" | grep -q "no Cases line"'
printf -- '- **Skill:** meta/demo, commit %s\n- **Cases:** commit %s, tree %040d\n- **Mode:** full\n' "$qb_commit" "$qb_commit" 0 > "$qb_dir/badtree.md"
t "quick-baseline: wrong tree id refused" '! bash "$S" quick-baseline skills/demo "$qb_dir/badtree.md" >/dev/null'
printf -- '- **Skill:** meta/demo, commit %s\n- **Cases:** commit %s, tree %s\n- **Mode:** quick: failures only\n' "$qb_commit" "$qb_commit" "$qb_tree" > "$qb_dir/q.md"
t "quick-baseline: a quick report is not a baseline" 'bash "$S" quick-baseline skills/demo "$qb_dir/q.md" | grep -q "Mode line is not full"'
t "quick-baseline: other skill id refused" 'sed "s#meta/demo#meta/other#" "$qb_dir/2026-01-10.md" > "$qb_dir/o.md"; bash "$S" quick-baseline skills/demo "$qb_dir/o.md" | grep -q "no skill id"'
cp "$qb_dir/2026-01-10.md" "$qb_dir/2026-01-11.md"
sed 's#meta/demo#meta/demo-extra#' "$qb_dir/2026-01-10.md" > "$qb_dir/2026-01-12.md"
sed 's/Mode:\*\* full/Mode:** partial/' "$qb_dir/2026-01-10.md" > "$qb_dir/2026-01-13.md"
sed '1s/commit [0-9a-f]*/commit 0000000000000000000000000000000000000000/' "$qb_dir/2026-01-10.md" > "$qb_dir/2026-01-14.md"
t "quick-baseline: a named prefix collision fails without falling back" '! bash "$S" quick-baseline skills/demo "$qb_dir/2026-01-12.md" >/dev/null'
out="$(bash "$S" quick-baseline skills/demo)"
t "quick-baseline: newest verified Full survives newer partial, wrong id and missing commit" '[ "$out" = "$(bash "$S" quick-baseline skills/demo "$qb_dir/2026-01-11.md")" ]'
cp "$qb_dir/2026-01-11.md" "$qb_dir/2026-01-11-v0.9.0-full.md"
cp "$qb_dir/2026-01-11.md" "$qb_dir/2026-01-11-v0.10.0-full.md"
out="$(bash "$S" quick-baseline skills/demo)"
t "quick-baseline: a later same-day version beats both the first report and v0.9" 'grep -Fxq "baseline: ok $qb_dir/2026-01-11-v0.10.0-full.md" <<<"$out"'
rm -rf evals

# cases and quick-plan
t "cases: a cases.md without typed cases counts 0" 'bash "$S" cases skills/demo | grep -q "^cases: 0 "'
printf '## Case 1: A\n- **Type:** should trigger\n\n## Case 2: B\n- **Type:** should not trigger\n' > skills/demo/evals/cases.md
git add -A && git -c user.name=t -c user.email=t@l commit -qm cases
out="$(bash "$S" cases skills/demo)"
t "cases: count and types" 'grep -q "^cases: 2 .*(1 should trigger, 1 should not trigger)" <<<"$out" && grep -q "^case-2 should not trigger$" <<<"$out"'
t "cases: cases without fields are incomplete" 'bash "$S" cases skills/demo | grep -q "^incomplete: case-1 lacks Initial state Prompt Criteria$"'
t "plan: a final should-not-trigger case succeeds with only its with-skill run" 'out="$(bash "$S" plan skills/demo)" && [ "$out" = "$(printf "case-1, with | questions: pending\ncase-1, without | questions: pending\ncase-2, with | questions: pending\n")" ]'
printf '## Case 1: A\n- **Type:** should trigger\n- **Initial state:** x\n- **Prompt:** p\n- **Criteria:** c\n\n## Case 2: B\n- **Type:** should not trigger\n- **Prompt:** p\n- **Criteria:** c\n\n## Case 3: C\n- **Type:** should trigger\n- **Initial state:** x\n- **Prompt:** p\n- **Criteria:** c\n' > cases-tmp.md
cp skills/demo/evals/cases.md cases-keep.md; cp cases-tmp.md skills/demo/evals/cases.md
t "cases: a missing field is named" 'bash "$S" cases skills/demo | grep -q "^incomplete: case-2 lacks Initial state$"'
sed -i '/^## Case 2/a - **Initial state:** x' skills/demo/evals/cases.md
t "cases: complete set" 'bash "$S" cases skills/demo | grep -q "^complete:"'
t "plan: with rows per repeat, one without row per should-trigger case" '[ "$(bash "$S" plan skills/demo 2 | grep -c ", with, repeat")" = 6 ] && [ "$(bash "$S" plan skills/demo | grep -c ", without |")" = 2 ]'
t "plan: bad repeats refused" '! bash "$S" plan skills/demo 0 >/dev/null'
cp cases-keep.md skills/demo/evals/cases.md; rm -f cases-tmp.md cases-keep.md
mkdir -p skills/none2 && t "cases: no cases.md exits 1" '! bash "$S" cases skills/none2 >/dev/null'; rmdir skills/none2
qp_c="$(git rev-parse HEAD)"; qp_t="$(git rev-parse HEAD:skills/demo/evals)"; mkdir -p "$qb_dir"
qp_head="$(printf -- '- **Skill:** meta/demo, version 0.1.0, commit %s, uncommitted changes: no\n- **Cases:** commit %s, tree %s\n- **Mode:** full\n' "$qp_c" "$qp_c" "$qp_t")"
printf '%s\n' "$qp_head" > "$qb_dir/2026-01-10.md"
t "quick-plan: a header-only report reuses nothing" 'o="$(bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" failures-only 2>&1)"; ! grep -q " reused " <<<"$o" && grep -q "^case-2, with | questions: pending$" <<<"$o" && grep -q "case-2:with: no pass or fail result" <<<"$o"'
printf '%s\n\n## Summary\n\n| Case | Type | With skill | Without skill |\n| --- | --- | --- | --- |\n| 1. A | should trigger | pass (2/2) | fail (0/2) |\n| 2. B | should not trigger | pass (1/1) | not run |\n' "$qp_head" > "$qb_dir/2026-01-10.md"
echo note > skills/demo/evals/files/case-1/note.txt && git add -A skills && git -c user.name=t -c user.email=t@l commit -qm fixture
out="$(bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" failures-only 2>/dev/null)"
t "quick-plan: a named arm of a changed case needs no agreement" 'bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" failures-only case-1:without 2>/dev/null | grep -q "^case-1, without | questions: pending$"'
t "quick-plan failures-only: changed case runs both arms, unchanged case reused" '[ "$out" = "$(printf "case-1, with | questions: pending\ncase-1, without | questions: pending\nwith reused case-2 | reused from %s" "$qb_dir/2026-01-10.md")" ]'
out="$(bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" with-skill-only 2>/dev/null)"
t "quick-plan with-skill-only: every with arm runs" '[ "$(grep -c ", with | questions: pending" <<<"$out")" = 2 ]'
git checkout -q "$qp_c" -- skills/demo/evals/files 2>/dev/null; git rm -q --cached skills/demo/evals/files/case-1/note.txt 2>/dev/null; rm -f skills/demo/evals/files/case-1/note.txt; git -c user.name=t -c user.email=t@l commit -qm "drop note"
# Case 6, run 1, of the 0.23.1 evaluation (2026-12-24): the without-skill arm was named, and run again, although the report had its result.
qpl() { out="$(bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" "$@" 2>"$outside/qpe")"; qrc=$?; }
qpl failures-only case-1:without
t "quick-plan: a named arm with a reusable result is refused, with the way out" '[ $qrc = 1 ] && grep -q "Leave out: case-1:without\." <<<"$out" && grep -q -- "--fresh" <<<"$out" && ! grep -q "questions: pending\|^with reused" <<<"$out"'
qpl failures-only case-1:without case-2:with case-1:with; t "quick-plan: every such arm is named at once" '[ $qrc = 1 ] && grep -q "Leave out: case-1:with case-1:without case-2:with\." <<<"$out"'
qpl with-skill-only case-1:without; t "quick-plan with-skill-only: a reusable control is refused too" '[ $qrc = 1 ] && grep -q "Leave out: case-1:without\." <<<"$out"'
qpl with-skill-only case-1:with; t "quick-plan with-skill-only: naming a with arm, which runs anyway, is fine" '[ $qrc = 0 ] && grep -q "^without reused case-1 " <<<"$out"'
qpl failures-only case-1:without --fresh "yes, run it again"
t "quick-plan --fresh: the arm runs, the rest is reused, and the words are shown" '[ $qrc = 0 ] && grep -q "^case-1, without | questions: pending$" <<<"$out" && grep -q "^with reused case-1 " <<<"$out" && grep -q "^# case-1:without: run again although .* agreed: yes, run it again$" "$outside/qpe"'
qpl failures-only --fresh "yes"; t "quick-plan --fresh: needs its arms" '[ $qrc = 1 ] && grep -q "needs the arms" <<<"$out"'
for w in "" "  "; do qpl failures-only case-1:without --fresh "$w"; t "quick-plan --fresh: empty words are a usage error" '[ $qrc = 64 ]'; done
qpl affected case-1=sentinel --fresh "yes"; t "quick-plan --fresh: not for affected or regrade" '[ $qrc = 1 ] && grep -q "only for failures-only and with-skill-only" <<<"$out"'
printf '%s\n\n## Summary\n\n| Case | Type | With skill | Without skill |\n| --- | --- | --- | --- |\n| 1. A | should trigger | blocked (could not run) | fail (0/2) |\n| 2. B | should not trigger | pass (1/1) | not run |\n' "$qp_head" > "$qb_dir/2026-01-10.md"
out="$(bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" failures-only 2>/dev/null)"
t "quick-plan: a blocked cell in the report's Summary is re-run, its other arm reused" 'grep -q "^case-1, with | questions: pending$" <<<"$out" && grep -q "^without reused case-1 " <<<"$out"'
qpl failures-only case-1:with; t "quick-plan: a named blocked arm needs no agreement" '[ $qrc = 0 ] && grep -q "^case-1, with | questions: pending$" <<<"$out"'
printf '%s\n\n## Summary\n\n| Case | Type | With skill | Without skill |\n| --- | --- | --- | --- |\n| 1. A | should trigger | pass (2/2) | fail (0/2) |\n| 2. B | should not trigger | failed to start | not run |\n\n## Diagnostics\n\n| Case | Type | With skill | Without skill |\n| --- | --- | --- | --- |\n| 2. B | should not trigger | pass (1/1) | not run |\n' "$qp_head" > "$qb_dir/2026-01-10.md"
out="$(bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" failures-only 2>/dev/null)"
t "quick-plan: \"failed to start\" is no result, and a row outside the Summary table is ignored" 'grep -q "^case-2, with | questions: pending$" <<<"$out" && grep -q "^with reused case-1 " <<<"$out"'
echo y >> skills/demo/SKILL.md && git -c user.name=t -c user.email=t@l commit -qam skill
t "quick-plan: failures-only refused after a skill change" 'bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" failures-only 2>/dev/null | grep -q "not allowed"'
t "quick-plan: bad arm and bad scope refused" '! bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" failures-only case-1:both >/dev/null 2>&1 && [ "$(bash "$S" quick-plan skills/demo "$qb_dir/2026-01-10.md" everything >/dev/null 2>&1; echo $?)" = 64 ]'
rm -rf evals

# report-check: the verdict alone cannot catch a wrong or missing Questions cell.
# A Summary table that agrees with plan $1: what report-check must accept (its negative cases follow below).
rc_summary() {
  printf '| Case | Type | With skill | Without skill |\n| --- | --- | --- | --- |\n'
  awk '
    function cell(id, arm,   k, w) {
      k = id SUBSEP arm
      if (reused[k]) return "pass (1/1) (reused)"
      if (regr[k]) return (rp[k] ? "pass (1/1)" : "fail (0/1)") " (regraded)"
      if (!n[k]) return "not run"
      if (b[k] == n[k]) return "blocked"
      if (arm == "with") {
        if (trig[id]) w = (p[k] * 3 >= n[k] * 2) ? "pass" : (((p[k] + b[k]) * 3 < n[k] * 2) ? "fail" : "blocked")
        else w = (p[k] + b[k] < n[k]) ? "fail" : (b[k] ? "blocked" : "pass")
      } else w = (p[k] == n[k]) ? "pass" : "fail"
      if (w == "blocked") return w
      return w (n[k] > 1 ? " (" p[k] + 0 "/" n[k] " runs)" : (w == "pass" ? " (1/1)" : " (0/1)"))
    }
    {
      id = $3; sub(/,$/, "", id)
      if (id !~ /^case-[0-9]+$/ || ($1 != "with" && $1 != "without")) next
      meta = $0; sub(/[|].*/, "", meta); k = id SUBSEP $1; ids[id] = 1
      if ($1 == "without") trig[id] = 1
      if ($2 == "reused") { reused[k]++; next }
      if (meta ~ /, regrade from /) { regr[k]++; if ($2 == "pass") rp[k]++; next }
      n[k]++; if ($2 == "pass") p[k]++; if ($2 == "blocked") b[k]++
    }
    END { for (i = 1; i <= 99; i++) { id = "case-" i; if (id in ids) printf "| %d. Case %d | should trigger | %s | %s |\n", i, i, cell(id, "with"), cell(id, "without") } }' "$1"
}
# The Diagnostics rows `isolate.sh diagnostics` prints for the blocked and reused rows of plan $1.
rc_skipped() {
  awk '$1 ~ /^(with|without)$/ && $2 ~ /^(blocked|reused)$/ { id = $3; sub(/,$/, "", id); meta = $0; sub(/[|].*/, "", meta); r = ""
    if (match(meta, /repeat [0-9]+/)) r = " · r" substr(meta, RSTART + 7, RLENGTH - 7)
    printf "| Case %d, %s skill (%s) | not measurable%s | not available | none | none |\n", substr(id, 6), $1, $2, r }' "$1"
}
# One criterion per run of plan $1 that passed or failed, under the headings report-check reads.
rc_cases() {
  awk '$1 ~ /^(with|without)$/ && $2 ~ /^(pass|fail)$/ { id = $3; sub(/,$/, "", id); meta = $0; sub(/[|].*/, "", meta); r = ""
    if (match(meta, /repeat [0-9]+/)) r = " · r" substr(meta, RSTART + 7, RLENGTH - 7)
    printf "## Case %d: x\n\n### %s skill: %s%s\n\n- [%s] c\n  Evidence: `x`\n\n", substr(id, 6), ($1 == "with" ? "With" : "Without"), $2, r, ($2 == "pass" ? "x" : " ") }' "$1"
}
rc_hdr() {
  local row f; f="$(mktemp)"
  {
  printf -- '# Evaluation: demo\n\n- **Date:** d\n- **Skill:** s\n- **Cases:** c\n- **Mode:** %s\n- **Verdict:** %s\n- **Confidence:** limited\n\n## Summary\n\n' "$1" "$2"
  [ -z "${RC_PLAN:-}" ] || { rc_summary "$RC_PLAN"; echo; rc_cases "$RC_PLAN"; }
  printf '\n## Diagnostics\n\n'
  printf '%s\n' '| Run | Skill loaded | Tokens | Questions | Step-ins |' '| --- | --- | --- | --- | --- |' "${@:3}"
  if [ -n "${RC_PLAN:-}" ]; then   # a row for each blocked or reused plan row the caller did not write itself
    while IFS= read -r row; do
      [[ "$*" == *"${row%% | not*}"* ]] || printf '%s\n' "$row"
    done < <(rc_skipped "$RC_PLAN")
  fi
  } > "$f"
  cat "$f"; echo; bash "$(dirname "$S")/compare.sh" "$f"; rm -f "$f"
  printf '\n- **Evidence kept:** not kept\n\n## Notes on the criteria\n'
}
# The reports that plans reuse results from ("reused from r"): a Summary with one result per arm.
printf '## Summary\n\n| Case | Type | With | Without |\n| --- | --- | --- | --- |\n| 1. A | should trigger | pass (1/1) | pass (1/1) |\n| 2. B | should trigger | pass (1/1) | pass (1/1) |\n| 3. C | should trigger | pass (1/1) | pass (1/1) |\n' > r
RC_PLAN=rc-plan.txt
printf 'with pass case-1, with | questions: no question\nwithout fail case-1, without | questions: "What task?" — run ended\n' > rc-plan.txt
rc_with='| Case 1, with skill | yes | 50 | none | none |'
rc_without='| Case 1, without skill | no | 40 | "What task?" — run ended | none |'
rc_hdr full PASS "$rc_with" "$rc_without" > rc-full.md
t "report-check: a complete full report is ok" 'bash "$S" report-check rc-full.md rc-plan.txt full | grep -q "^report: ok$"'
sed 's/^## Summary$/## Results/' rc-full.md > rc-nosum.md
# The Summary table must agree with the plan, arm by arm (rc-full.md holds a Summary built from rc-plan.txt).
sum_bad() { # <sed expression> <expected message part>: a Summary edited by sed is refused with that message
  sed "$1" rc-full.md > rc-sum.md; out="$(bash "$S" report-check rc-sum.md rc-plan.txt full)"; [ $? = 1 ] && grep -q -- "$2" <<<"$out"
}
t "report-check: a Summary cell that contradicts the plan is caught" 'sum_bad "s/| pass (1\/1) | fail (0\/1) |/| fail (1\/1) | fail (1\/1) |/" "case-1, with skill: the plan gives pass"'
t "report-check: a Summary without a table is caught" 'sed "/^| [0-9]*\. /d" rc-full.md > rc-sum.md; out="$(bash "$S" report-check rc-sum.md rc-plan.txt full)"; [ $? = 1 ] && grep -q "Summary: no row for case-1" <<<"$out"'
t "report-check: an arm the plan ran cannot be not run in the Summary" 'sum_bad "s/| fail (0\/1) |$/| not run |/" "case-1, without skill: the cell must start with pass, fail or blocked"'
t "report-check: a fresh run cannot be marked reused in the Summary" 'sum_bad "s/| fail (0\/1) |$/| fail (0\/1) (reused) |/" "marked reused or regraded"'
t "report-check: a Summary row for a case the plan does not have is caught" 'sum_bad "/^| 1\\. /a | 9. Extra | should trigger | pass (1\/1) | not run |" "row for case-9, which the plan does not have"'
printf 'with pass case-1, repeat 1 | questions: no question\nwith fail case-1, repeat 2 | questions: no question\nwith pass case-1, repeat 3 | questions: no question\nwithout fail case-1 | questions: no question\nwith blocked case-2 | blocked: no awk\n' > rc-sp.txt
RC_PLAN=rc-sp.txt rc_hdr full INCOMPLETE '| Case 1, with skill | yes · r1 | 1 | none | none |' > rc-sp.md
t "report-check: repeats and a blocked arm in the Summary agree with the plan" 'grep -q "pass (2/3 runs)" rc-sp.md && grep -q "| blocked |" rc-sp.md && ! bash "$S" report-check rc-sp.md rc-sp.txt full | grep -q "^Summary:"'
t "report-check: the run count in a Summary cell must match the plan" 'sed "s/pass (2\/3 runs)/pass (3\/3 runs)/" rc-sp.md > rc-sum.md; bash "$S" report-check rc-sum.md rc-sp.txt full | grep -q "the plan has 2 of 3 runs passing"'
t "report-check: a blocked arm cannot show pass in the Summary" 'sed "s/| blocked |$/| pass (1\/1) |/; s/| blocked | not run |/| pass (1\/1) | not run |/" rc-sp.md > rc-sum.md; bash "$S" report-check rc-sum.md rc-sp.txt full | grep -q "case-2, with skill: every planned run is blocked"'
# Hand-written expectations, independent of rc_summary: what the Summary must say for a fixed plan.
lit_report() { # <summary rows, one per line> <diagnostics rows...>
  printf -- '- **Date:** d\n- **Skill:** s\n- **Cases:** c\n- **Mode:** full\n- **Verdict:** x\n- **Confidence:** full\n\n## Summary\n\n| Case | Type | With | Without |\n| --- | --- | --- | --- |\n%s\n\n## Diagnostics\n\n| Run | Skill loaded | Tokens | Questions | Step-ins |\n| --- | --- | --- | --- | --- |\n' "$1"
  printf '%s\n' "${@:2}"; printf '\n## Notes on the criteria\n'
}
lit() { lit_report "$1" > lit.md; bash "$S" report-check lit.md lit-plan.txt "${3:-full}" 2>&1 | grep -F -- "$2" >/dev/null; }
printf '%s\n' 'with fail case-1, repeat 1 | questions: no question' 'with fail case-1, repeat 2 | questions: no question' 'with blocked case-1, repeat 3 | blocked: no tool' 'without fail case-1 | questions: no question' > lit-plan.txt
t "report-check: two fails and one blocked repeat make the with arm fail, not pass" 'lit "| 1. A | should trigger | pass (0/3 runs) | fail (1/1) |" "case-1, with skill: the plan gives fail (0 of 3 runs pass, 1 blocked)"'
t "report-check: repeats need their (A/B runs) count" 'lit "| 1. A | should trigger | fail | fail (1/1) |" "3 runs are planned, the cell must give their count as (A/B runs)"'
t "report-check: the hand-written correct Summary of that plan has no Summary error" 'lit_report "| 1. A | should trigger | fail (0/3 runs) | fail (1/1) |" > lit.md; ! bash "$S" report-check lit.md lit-plan.txt full 2>&1 | grep -q "^Summary:"'
printf '## Summary\n\n| 1. A | should trigger | pass (4/4) | fail (0/1) |\n' > lit-base.md
printf '%s\n' 'with pass case-1 | questions: no question' 'without reused case-1 | reused from lit-base.md' > lit-plan.txt
t "report-check: a reused arm must repeat the result of the report it comes from" 'lit "| 1. A | should trigger | pass (1/1) | pass (0/1) (reused) |" "reused from lit-base.md where the cell says \"fail (0/1)\"" quick'
t "report-check: a reused arm that repeats the earlier result is ok" 'lit_report "| 1. A | should trigger | pass (1/1) | fail (0/1) (reused) |" > lit.md; ! bash "$S" report-check lit.md lit-plan.txt quick 2>&1 | grep -q "^Summary:"'
t "report-check: reusing from a report that cannot be read is refused" 'printf "%s\n" "with pass case-1 | questions: no question" "without reused case-1 | reused from nowhere.md" > lit-plan.txt; lit "| 1. A | should trigger | pass (1/1) | fail (0/1) (reused) |" "which has no Summary result for it" quick'
printf '%s\n' 'with pass case-1 | questions: no question' 'without reused case-1 | reused from lit-base.md' 'with blocked case-2 | blocked: no awk' > lit-plan.txt
t "report-check: Diagnostics must hold a row for each blocked and reused plan row" 'lit_report "| 1. A | should trigger | pass (1/1) | fail (0/1) (reused) |
| 2. B | should trigger | blocked | not run |" "| Case 1, with skill | yes | 1 | none | none |" > lit.md; out="$(bash "$S" report-check lit.md lit-plan.txt quick 2>&1)"; grep -q "missing Diagnostics row for the reused run: Case 1, without skill" <<<"$out" && grep -q "missing Diagnostics row for the blocked run: Case 2, with skill" <<<"$out"'
t "report-check: a renamed Summary heading is caught" 'bash "$S" report-check rc-nosum.md rc-plan.txt full | grep -q "missing section heading (exact): ## Summary"'
rc_hdr full FAIL "$rc_with" "$rc_without" > rc-wrongv.md
t "report-check: a verdict that differs from verdict.sh is caught" '! bash "$S" report-check rc-wrongv.md rc-plan.txt full >/dev/null'
rc_reject() {
  rc_hdr full PASS "$@" > rc-bad.md
  local msg
  msg="$(bash "$S" report-check rc-bad.md rc-plan.txt full)" && return 1
  grep -q 'Questions' <<<"$msg"
}
t "report-check: rejects the plan sentinel in Diagnostics even with the right verdict" 'rc_reject "${rc_with/none/no question}" "$rc_without"'
t "report-check: missing row cannot be supplied by another section" 'rc_hdr full PASS "$rc_with" > rc-bad.md && echo "$rc_without" >> rc-bad.md && ! bash "$S" report-check rc-bad.md rc-plan.txt full >/dev/null'
t "report-check: requires the Questions header and a nonempty cell" 'sed "s/Questions/Notes/" rc-full.md > rc-bad.md && ! bash "$S" report-check rc-bad.md rc-plan.txt full >/dev/null && rc_reject "${rc_with/none/}" "$rc_without"'
t "report-check: the same question on the wrong arm or case fails" 'rc_reject "${rc_with/with skill/without skill}" "${rc_without/without skill/with skill}" && rc_reject "$rc_with" "${rc_without/Case 1/Case 2}"'
t "report-check: a reply is not interchangeable with run ended" 'rc_reject "$rc_with" "${rc_without/run ended/\"Your choice.\"}"'
t "report-check: duplicate row refused" 'rc_reject "$rc_with" "$rc_without" "$rc_with"'
t "report-check: a row labelled reused cannot stand in for a fresh run" 'rc_reject "${rc_with/with skill/with skill (reused)}" "$rc_without"'
cat > rc-plan.txt <<'EOF'
with pass case-2, with, repeat 1 | run_dir: a | questions: "A | B or no question?" — "A | B"; "pending?" — run ended
with blocked case-2, repeat 2 | questions: blocked: missing tool
with pass case-2, repeat 3 | questions: no question
without fail case-2 | questions: no question
EOF
first='| Case 2, with skill | yes · r1 | 10 | "A \| B or no question?" — "A \| B"; "pending?" — run ended | none |'
third='| Case 2, with skill | yes · r3 | 12 | none | none |'
ctrl='| Case 2, without skill | no | 20 | none | none |'
rc_hdr full PASS "$third" "$ctrl" "$first" > rc-repeats.md
t "report-check: match repeats by id, skip blocked, preserve quoted sentinels and escaped pipes" 'bash "$S" report-check rc-repeats.md rc-plan.txt full | grep -q "^report: ok$"'
t "report-check: swapping repeats is not an equivalent question log" 'rc_reject "${third/r3/r1}" "$ctrl" "${first/r1/r3}"'
t "report-check: cannot lose a question or its exact wording" 'rc_reject "$third" "$ctrl" "${first/; *run ended/}" && rc_reject "$third" "$ctrl" "${first/no question/none}"'
t "report-check: a literal pipe must not split a table cell" 'rc_reject "$third" "$ctrl" "${first/\\|/|}"'
printf 'with reused case-1 | reused from r\nwithout reused case-1 | reused from r\nwith reused case-2 | reused from r\nwith pass case-3, with | questions: no question\nwithout reused case-3 | reused from r\n' > rc-qplan.txt
rc_quick='| Case 3, with skill | yes | 10 | none | none |'
RC_PLAN=rc-qplan.txt
rc_hdr "quick: failures only; previous report r; cases not run: none" "PASS (quick)" "$rc_quick" > rc-x-quick.md
t "report-check: quick Mode must list fully reused cases" 'out="$(bash "$S" report-check rc-x-quick.md rc-qplan.txt quick)"; grep -q "case-1 had every arm reused" <<<"$out" && grep -q "case-2 had every arm reused" <<<"$out"'
rc_hdr "quick: failures only; previous report r; cases not run: 1 and 2" "PASS (quick)" "$rc_quick" '| Case 3, without skill (reused) | no | not available | not available | none |' > rc-y-quick.md
t "report-check: a correct quick report is ok" 'bash "$S" report-check rc-y-quick.md rc-qplan.txt quick | grep -q "^report: ok$"'
t "report-check: a reused arm cannot cover a missing new run" 'rc_hdr "quick: failures only; previous report r; cases not run: 1 and 2" "PASS (quick)" "${rc_quick/with skill/without skill (reused)}" > rc-x-quick.md && ! bash "$S" report-check rc-x-quick.md rc-qplan.txt quick >/dev/null'
rc_hdr "quick: failures only; previous report r" "PASS (quick)" "$rc_quick" '| Case 3, without skill (reused) | no | not available | not available | none |' > rc-nolist-quick.md
t "report-check: a Mode line without not run: gives one error, not follow-up ones" 'out="$(bash "$S" report-check rc-nolist-quick.md rc-qplan.txt quick)"; ! bash "$S" report-check rc-nolist-quick.md rc-qplan.txt quick >/dev/null && grep -q "does not list the cases not run" <<<"$out" && ! grep -q "invalid not run list\|must list exactly" <<<"$out"'
rc_hdr "quick: failures only; previous report r; cases not run: 1, and 2" "PASS (quick)" "$rc_quick" '| Case 3, without skill (reused) | no | not available | not available | none |' > rc-oxford-quick.md
t "report-check: a not run list with a comma before and is read as 1 and 2" 'bash "$S" report-check rc-oxford-quick.md rc-qplan.txt quick | grep -q "^report: ok$"'
cp rc-y-quick.md rc-y.md
t "report-check: quick report name must end in -quick.md" 'bash "$S" report-check rc-y.md rc-qplan.txt quick | grep -q -- "-quick.md"'
printf 'case-1, with | questions: pending\n' > rc-open.txt
t "report-check: an open plan is refused" '! bash "$S" report-check rc-full.md rc-open.txt full >/dev/null'
for field in '' ' | questions: pending' ' | questions: ' ' | questions: none'; do
  printf 'with pass case-1%s\n' "$field" > rc-open.txt
  RC_PLAN=rc-open.txt rc_hdr full PASS "$rc_with" > rc-bad.md
  t "unfinished question log after a pass: $field" '! bash "$S" plan-check rc-open.txt >/dev/null && ! bash "$S" report-check rc-bad.md rc-open.txt full >/dev/null'
done
# Sentinel spellings, a pipe escaped in the plan, and messages that say what to change.
for field in 'no question.' 'No question' 'no questions'; do
  printf 'with pass case-1 | questions: %s\n' "$field" > rc-v.txt
  RC_PLAN=rc-v.txt rc_hdr full PASS '| Case 1, with skill | yes | 1 | none | none |' > rc-v.md
  t "report-check: plan sentinel \"$field\" means none" 'bash "$S" report-check rc-v.md rc-v.txt full | grep -q "^report: ok$"'
done
printf 'with pass case-1 | questions: "A \\| B?" — run ended\n' > rc-v.txt
RC_PLAN=rc-v.txt rc_hdr full PASS '| Case 1, with skill | yes | 1 | "A \| B?" — run ended | none |' > rc-v.md
t "report-check: a pipe escaped in the plan matches the escaped cell" 'bash "$S" report-check rc-v.md rc-v.txt full | grep -q "^report: ok$"'
printf 'with pass case-1 | questions: no question\n' > rc-v.txt
RC_PLAN=rc-v.txt rc_hdr full PASS '| Case 1, with skill | yes | 1 | no question | none |' > rc-v.md
t "report-check: a wrong cell names what it found" 'bash "$S" report-check rc-v.md rc-v.txt full | grep -q "expected none, found no question$"'
printf 'with pass case-1, with, repeat 1 | questions: no question\n' > rc-v.txt
RC_PLAN=rc-v.txt rc_hdr full PASS '| Case 1, with skill, repeat 1 | yes | 1 | none | none |' > rc-v.md
t "report-check: a repeat in the Run cell says where it goes" 'bash "$S" report-check rc-v.md rc-v.txt full | grep -q "end of Skill loaded"'
RC_PLAN=rc-v.txt rc_hdr full PASS '| Case 1, with skill | <yes: evidence, no, or not measurable> · r1 | 1 | none | none |' > rc-v.md
t "report-check: a placeholder left in a run row is refused" 'bash "$S" report-check rc-v.md rc-v.txt full | grep -q "fill the placeholder in Case 1, with skill · r1"'

# diagnostics: the table is printed from the plan, so Run and Questions are never typed by hand.
cat > rc-d.txt <<'EOF'
with pass case-1, with, repeat 1 | questions: "A | B?" — "A"
with blocked case-1, repeat 2 | blocked: no awk
with fail case-1, with, repeat 3 | questions: no question
without fail case-1, without | questions: "What task?" — run ended
without reused case-2 | reused from r
EOF
out="$(bash "$S" diagnostics rc-d.txt)"; code=$?
t "diagnostics: prints the header and one row per plan row" '[ $code -eq 0 ] && [ "$(grep -c "^| Case " <<<"$out")" = 5 ] && head -n1 <<<"$out" | grep -qx "| Run | Skill loaded | Tokens | Questions | Step-ins |"'
t "diagnostics: Questions come from the plan, escaped, with the repeat on Skill loaded" 'grep -qF "| Case 1, with skill | <yes: evidence, no, or not measurable> · r1 | <number or not available> | \"A \| B?\" — \"A\" |" <<<"$out" && grep -qF "· r3 | <number or not available> | none |" <<<"$out" && grep -qF "| Case 1, without skill | <yes: evidence, no, or not measurable> | <number or not available> | \"What task?\" — run ended |" <<<"$out"'
t "diagnostics: blocked and reused rows are labelled and need no filling" 'grep -qF "| Case 1, with skill (blocked) | not measurable · r2 | not available | blocked: no awk | none |" <<<"$out" && grep -qF "| Case 2, without skill (reused) | not measurable | not available | reused from r | none |" <<<"$out"'
# With the evidence folder of the evaluation, what the runs' own files show is filled in too.
ev="$tmp/dg/runs/meta/demo/2026-01-01"; for l in with-r1 with-r3 without; do mkdir -p "$ev/case-1-$l"; done
printf "exec\n/bin/bash -lc 'cat /r/skill/demo/SKILL.md' in /r\n succeeded in 0ms:\nname: demo\ntokens used\n1,234\n" > "$ev/case-1-with-r1/stderr.txt"
printf 'codex\nHi\ntokens used\n99\n' > "$ev/case-1-without/stderr.txt"; printf 'Hi\nIf you need to ask me something: a\n' | tee "$ev/case-1-with-r1/prompt.md" > "$ev/case-1-without/prompt.md"
out="$(bash "$S" diagnostics rc-d.txt "$ev")"; code=$?
t "diagnostics: Skill loaded and Tokens come from the kept trace" '[ $code = 0 ] && grep -qF "| Case 1, with skill | yes: the trace shows \`/r/skill/demo/SKILL.md\` read · r1 | 1234 | \"A \| B?\"" <<<"$out" && grep -qF "| Case 1, without skill | no | 99 |" <<<"$out"'
t "diagnostics: what the files do not show stays a placeholder" 'grep -qF "| Case 1, with skill | <yes: evidence, no, or not measurable> · r3 | <number or not available> | none |" <<<"$out" && [ "$(grep -c "^| Case " <<<"$out")" = 5 ]'
t "diagnostics: the reason for limited confidence is printed for the header" '[ "$(grep -A1 "^For the header" <<<"$out" | tail -n1)" = "- **Confidence:** limited. The case'"'"'s answers were added to its prompt: case-1-with-r1, case-1-without." ]'
t "diagnostics: no such line without a reason" 'rm "$ev"/*/prompt.md; ! bash "$S" diagnostics rc-d.txt "$ev" | grep -q Confidence'
t "diagnostics: a folder without kept runs is refused" 'n=0; for d in "$ev/case-1-without" "$tmp/none"; do ! o="$(bash "$S" diagnostics rc-d.txt "$d")" && grep -q "holds case-1-with" <<<"$o" && n=$((n+1)); done; [ $n = 2 ]'
t "diagnostics: without the folder it says how to fill more, not in the table" 'bash "$S" diagnostics rc-d.txt 2>&1 >/dev/null | grep -q "evidence folder"'
# A full plan has no reused row: drop it, then build the report from the printed table.
head -n4 rc-d.txt > rc-df.txt; out="$(bash "$S" diagnostics rc-df.txt)"
filled="$(printf '%s\n' "$out" | tail -n +3 | sed -e 's/<yes: evidence, no, or not measurable>/yes/' -e 's/<number or not available>/10/' -e 's/<none or "Continue." after what the run said>/none/')"
mapfile -t rows <<<"$filled"
RC_PLAN=rc-df.txt rc_hdr full "$(bash "$(dirname "$S")/verdict.sh" full rc-df.txt)" "${rows[@]}" > rc-d.md
t "diagnostics: its table, once filled, passes report-check" 'bash "$S" report-check rc-d.md rc-df.txt full | grep -q "^report: ok$"'
sed 's/^| Case 1, with skill | yes · r3 | 10 |/| Case 1, with skill | <yes: evidence, no, or not measurable> · r3 | 10 |/' rc-d.md > rc-d2.md
t "diagnostics: an unfilled placeholder fails report-check" '! bash "$S" report-check rc-d2.md rc-df.txt full >/dev/null'
printf 'with pass case-1 | questions: pending\n' > rc-d.txt
t "diagnostics: an unfinished plan is refused with the plan-check lines" 'o="$(bash "$S" diagnostics rc-d.txt)"; [ $? -eq 1 ] && grep -q "unfinished Questions" <<<"$o"'
t "diagnostics: usage" '[ "$(bash "$S" diagnostics >/dev/null 2>&1; echo $?)" = 64 ]'
rm -f rc-*.md rc-*.txt

# plan-check: an outcome and a completed question log for every actual run.
printf 'with pass case-1, repeat 1 | questions: no question\n\nwithout fail case-1 | questions: "pending?" — run ended\n' > plan-ok.txt
printf 'with pass case-1 | questions: no question\n02. case-2, with | run_dir: pending | questions: pending\ncase-3, without | questions: pending\n' > plan-left.txt
t "plan-check: all rows done" 'bash "$S" plan-check plan-ok.txt | grep -q "^plan: complete$"'
out="$(bash "$S" plan-check plan-left.txt)"; code=$?
t "plan-check: pending rows listed, exit 1" '[ $code -eq 1 ] && [ "$(grep -c "^pending row" <<<"$out")" = 2 ] && grep -q "2 of 3 rows not done" <<<"$out"'
: > plan-empty.txt
t "plan-check: empty plan refused" '! bash "$S" plan-check plan-empty.txt >/dev/null'
t "plan-check: missing plan refused" '! bash "$S" plan-check no-such-plan.txt >/dev/null'
rm -f plan-ok.txt plan-left.txt plan-empty.txt

# exec: runs the command in repo/ with prompt.md on stdin
rdx="$(bash "$S" run skills/demo case-1 fixture with | sed -n 's/^run dir: //p')"
t "exec: refused without prompt.md" '! bash "$S" exec "$rdx" -- cat >/dev/null'
printf 'hello run\n' > "$rdx/prompt.md"
t "exec: output, exit code, working dir" 'bash "$S" exec "$rdx" -- sh -c "cat; pwd" >/dev/null && grep -q "^hello run$" "$rdx/output.md" && grep -q "/repo$" "$rdx/output.md" && [ "$(cat "$rdx/exit.txt")" = 0 ]'
t "exec: failing command exits 1 and records its code" '! bash "$S" exec "$rdx" -- sh -c "echo bad >&2; exit 3" >/dev/null && [ "$(cat "$rdx/exit.txt")" = 3 ] && grep -q bad "$rdx/stderr.txt"'
t "exec: prints the model the session names" 'bash "$S" exec "$rdx" -- sh -c "printf \"model: m-1\nreasoning effort: medium\n\" >&2; echo a" | grep -qx "exec: model: m-1; reasoning effort: medium"'
t "exec: no model line when the session names none" '[ "$(bash "$S" exec "$rdx" -- echo a | grep -c "^exec: ")" = 1 ]'
# A sandbox that refuses every command still lets a with-skill run answer with exit 0.
t "exec: no refusal warning for a run without the skill" '! bash "$S" exec "$rdx" -- sh -c "echo \"bwrap: No permissions to create a new namespace\" >&2" | grep -q warning'
printf 'A skill is available:\n- name: demo\n\nhello run\n' > "$rdx/prompt.md"
t "exec: a with-skill run whose command was refused gets a warning, exit code unchanged" 'out="$(bash "$S" exec "$rdx" -- sh -c "echo \"bwrap: No permissions to create a new namespace\" >&2; echo answer")"; [ $? = 0 ] && grep -q "warning: with-skill run.*bwrap: No permissions" <<<"$out" && grep -qx answer "$rdx/output.md"'
t "exec: a with-skill run with nothing refused gets no warning" 'out="$(bash "$S" exec "$rdx" -- sh -c "echo note >&2; echo answer")"; [ $? = 0 ] && ! grep -q warning <<<"$out"'
t "exec: not a run folder refused" '! bash "$S" exec "$outside" -- true >/dev/null'
t "exec: missing -- is a usage error" '[ "$(bash "$S" exec "$rdx" true >/dev/null 2>&1; echo $?)" = 64 ]'
bash "$S" cleanup "$rdx" >/dev/null

# ---- companions: the skills the cases' stage.sh copies into every run, and unchanged watching them and stage.sh
c2="$(mktemp -d)"; trap 'rm -rf "$tmp" "$outside" "$c2"' EXIT
cd "$c2" && git init -q && mkdir -p skills/main skills/helper/evals skills/other packs/p/tool skills/plain evals/cases/meta/main/files/case-1 \
  && echo m > skills/main/SKILL.md && echo h > skills/helper/SKILL.md && echo n > skills/helper/evals/notes.md && echo o > skills/other/SKILL.md \
  && echo t > packs/p/tool/SKILL.md && echo p > skills/plain/SKILL.md && echo f > evals/cases/meta/main/files/case-1/a.txt \
  && printf '# Test Cases: main\n\n## Case 1: a\n\n- **Type:** should trigger\n- **Initial state:** fixture `files/case-1/`.\n' > evals/cases/meta/main/cases.md \
  && printf '#!/usr/bin/env bash\n# stage_add_skill commented-out\ncase "$CASE" in case-1) stage_add_skill helper; stage_repo_skills other ;; esac\n[ "$CASE" = case-2 ] || stage_add_skill packs/p/tool\n' > evals/cases/meta/main/stage.sh \
  && git add -A && git -c user.name=t -c user.email=t@l commit -qm init
H2="$(git rev-parse HEAD)"
t "companions: lists every skill stage.sh copies, bare names under skills/, paths as written, comments ignored" '[ "$(bash "$S" companions skills/main)" = "$(printf "companion: packs/p/tool\ncompanion: skills/helper\ncompanion: skills/other")" ]'
t "companions: a skill whose cases have no stage.sh has none, exit 0" 'o="$(bash "$S" companions skills/plain)"; [ $? = 0 ] && [ -z "$o" ]'
t "unchanged: case and companions at the same commit" 'bash "$S" unchanged skills/main "$H2" case-1 | grep -qx unchanged'
echo h2 >> skills/helper/SKILL.md
t "unchanged: a companion edit changes every case and the skill form" 'o="$(bash "$S" unchanged skills/main "$H2" case-1)"; [ $? = 1 ] && grep -q "skills/helper/SKILL.md" <<<"$o" && bash "$S" unchanged skills/main "$H2" | grep -q "skills/helper/SKILL.md"'
git checkout -q -- skills/helper/SKILL.md; echo n2 >> skills/helper/evals/notes.md
t "unchanged: the evals/ of a companion is not copied into runs, so it does not count" 'bash "$S" unchanged skills/main "$H2" case-1 | grep -qx unchanged'
git checkout -q -- skills/helper/evals/notes.md; echo "# edit" >> evals/cases/meta/main/stage.sh
t "unchanged: a stage.sh edit changes the case form, not the skill form" 'bash "$S" unchanged skills/main "$H2" case-1 | grep -q "evals/cases/meta/main/stage.sh" && bash "$S" unchanged skills/main "$H2" | grep -qx unchanged'
git checkout -q -- evals/cases/meta/main/stage.sh; printf 'stage_add_skill "$X"\n' >> evals/cases/meta/main/stage.sh
t "companions: an argument no reader can resolve is listed, and counts as a change" 'bash "$S" companions skills/main | grep -q "^unresolved: \"\$X\"" && bash "$S" unchanged skills/main "$H2" | grep -q "companion skill not resolvable"'
git checkout -q -- evals/cases/meta/main/stage.sh
t "companions: usage without a skill path exits 64" '[ "$(bash "$S" companions >/dev/null 2>&1; echo $?)" = 64 ]'
# ---- quick-baseline compares the companion fingerprints the report recorded with the folders now
cd "$c2" || exit 1
q_tree="$(git rev-parse HEAD:evals/cases/meta/main)"; q_dir="$(bash "$S" paths skills/main | sed -n 's/^reports dir: //p')"; mkdir -p "$q_dir"
lib_sha() { bash -c '. "$1"; tree_sha256 "$2"' _ "$here/../../scripts/skill-evaluation/lib.sh" "$1"; }
iso_sha() { bash -c 'source <(sed -n "/^tree_digest()/p" "$1"); tree_digest "$2"' _ "$S" "$1"; }
t "tree digest: isolate.sh and lib.sh give the same fingerprint" '[ -n "$(lib_sha skills/helper)" ] && [ "$(lib_sha skills/helper)" = "$(iso_sha skills/helper)" ]'
hdr() { printf -- '- **Skill:** meta/main, version 0.1.0, commit %s, uncommitted changes: no\n- **Cases:** commit %s, tree %s\n%s- **Mode:** full\n' "$H2" "$H2" "$q_tree" "$1" > "$q_dir/$2"; }
comp="- **Companion skills:** packs/p/tool sha256 $(lib_sha packs/p/tool), skills/helper sha256 $(lib_sha skills/helper), skills/other sha256 $(lib_sha skills/other)"$'\n'
hdr "$comp" ok.md
t "quick-baseline: a report whose companion fingerprints match is ok" 'bash "$S" quick-baseline skills/main "$q_dir/ok.md" | grep -q "^baseline: ok"'
hdr "" nocomp.md
t "quick-baseline: cases with companions and no fingerprints in the report: not usable" 'o="$(bash "$S" quick-baseline skills/main "$q_dir/nocomp.md")"; [ $? = 1 ] && grep -q "no Companion skills line" <<<"$o"'
echo changed >> skills/helper/SKILL.md
t "quick-baseline: a companion that differs from the report's (even uncommitted): not usable" 'o="$(bash "$S" quick-baseline skills/main "$q_dir/ok.md")"; [ $? = 1 ] && grep -q "skills/helper differs" <<<"$o"'
git checkout -q -- skills/helper/SKILL.md
hdr "- **Companion skills:** skills/helper sha256 $(lib_sha skills/helper)"$'\n' part.md
t "quick-baseline: a companion missing from the report's line: not usable" 'bash "$S" quick-baseline skills/main "$q_dir/part.md" | grep -q "no fingerprint for the companion skill packs/p/tool"'
rm -rf "${q_dir:?}"
cd "$tmp" || exit 1

# ---- selective evaluation (docs/openspecs/selective-evals/spec.md): case-change, quick-plan affected|regrade, report-check
c3="$(mktemp -d)"; trap 'rm -rf "$tmp" "$outside" "$c2" "$c3"' EXIT
cd "$c3" && git init -q && mkdir -p skills/sel evals/cases/meta/sel/files/case-2 && echo s > skills/sel/SKILL.md \
  && echo f > evals/cases/meta/sel/files/case-2/a.txt && cat > evals/cases/meta/sel/cases.md <<'EOF'
# Test Cases: sel

## Case 1: First

- **Type:** should trigger
- **Initial state:** empty.
- **Prompt:**
  > one
- **Criteria:** every item must pass.
  - [ ] Says one.
- **Why:** the main path.

## Case 2: Second

- **Type:** should trigger
- **Initial state:** fixture `files/case-2/`.
- **Prompt:**
  > two
- **Criteria:** every item must pass.
  - [ ] Says two.

## Case 3: Near miss

- **Type:** should not trigger
- **Initial state:** empty.
- **Prompt:**
  > three
- **Criteria:** every item must pass.
  - [ ] Does nothing.

## Case 4: Inherits

- **Type:** should trigger
- **Initial state:** same as Case 2.
- **Prompt:**
  > four
- **Criteria:** every item must pass.
  - [ ] Says four.
EOF
git add -A && git -c user.name=t -c user.email=t@l commit -qm init
H3="$(git rev-parse HEAD)"; C3="evals/cases/meta/sel/cases.md"
cc() { CC_OUT="$(bash "$S" case-change skills/sel "${2:-$H3}" "$1" 2>&1)"; CC_RC=$?; }
reset_sel() { git checkout -q -- . ; rm -rf evals/cases/meta/sel/stage.sh evals/cases/meta/sel/files/case-2/b.txt; }
sed -i '/^  > one/d; /Says one\./d' "$C3"
t "cases: empty quoted prompt and empty checklist block a run despite present labels" 'bash "$S" cases skills/sel | grep -qx "incomplete: case-1 lacks Prompt Criteria"'
reset_sel
sed -i 's/^  - \[ \] Says one/  1. [ ] Says one/' "$C3"
t "cases: a numbered checklist for a multi-turn rubric counts" 'bash "$S" cases skills/sel | grep -q "^complete:"'
sed -i 's/1\. \[ \] Says one\./1. [ ] /' "$C3"
t "cases: an empty numbered checkbox is not a criterion" 'bash "$S" cases skills/sel | grep -qx "incomplete: case-1 lacks Criteria"'
reset_sel
sed -i 's/## Case 4:/## Case 1:/' "$C3"
t "cases: duplicate id cannot silently merge two cases in a plan" 'bash "$S" cases skills/sel | grep -qx "incomplete: duplicate case-1"'
reset_sel
cc case-1
t "case-change: no change is unchanged, exit 0" '[ "$CC_OUT" = unchanged ] && [ $CC_RC = 0 ]'
sed -i 's/the main path\./the main path, reworded./' "$C3"; cc case-1
t "case-change: a Why-only edit is unchanged" '[ "$CC_OUT" = unchanged ] && [ $CC_RC = 0 ]'
sed -i 's/Says one\./Says one, exactly./' "$C3"; cc case-1
t "case-change: a criterion edit is criteria-only, exit 3" '[ "$CC_OUT" = criteria-only ] && [ $CC_RC = 3 ]'
reset_sel; sed -i -e 's/  > two/  > two, please/' -e 's/Says two\./Says two twice./' "$C3"; cc case-2
t "case-change: prompt and criteria together are both named, exit 4" '[ "$CC_OUT" = "changed: prompt, criteria" ] && [ $CC_RC = 4 ]'
reset_sel; sed -i '0,/should trigger/s//should not trigger/' "$C3"; cc case-1
t "case-change: a Type edit is changed: type" '[ "$CC_OUT" = "changed: type" ] && [ $CC_RC = 4 ]'
reset_sel; sed -i 's/## Case 1: First/## Case 1: Primary/' "$C3"; cc case-1
t "case-change: a heading edit is changed: heading" '[ "$CC_OUT" = "changed: heading" ]'
reset_sel; sed -i 's#fixture `files/case-2/`.#fixture `files/case-2/` plus a note.#' "$C3"; cc case-4
t "case-change: the initial state of an inherited case is named" '[ "$CC_OUT" = "changed: inherited case 2" ] && [ $CC_RC = 4 ]'
reset_sel; echo g > evals/cases/meta/sel/files/case-2/b.txt; cc case-2
t "case-change: a fixture edit is changed: fixtures" '[ "$CC_OUT" = "changed: fixtures" ]'
reset_sel; printf '#!/usr/bin/env bash\n' > evals/cases/meta/sel/stage.sh; cc case-1
t "case-change: a stage.sh edit is changed: stage.sh" '[ "$CC_OUT" = "changed: stage.sh" ]'
reset_sel; printf '\n## Case 5: New\n\n- **Type:** should trigger\n- **Prompt:** five\n' >> "$C3"; cc case-5
t "case-change: a case missing at the commit is changed: new case" '[ "$CC_OUT" = "changed: new case" ] && [ $CC_RC = 4 ]'
reset_sel; cc case-9
t "case-change: a case not in cases.md now is an error, exit 1" '[ $CC_RC = 1 ] && grep -q "no case-9" <<<"$CC_OUT"'
cc case-1 0000000000000000000000000000000000000000
t "case-change: an unknown commit is an error, exit 1" '[ $CC_RC = 1 ] && grep -q "unknown commit" <<<"$CC_OUT"'
t "case-change: usage" '[ "$(bash "$S" case-change skills/sel "$H3" 1 >/dev/null 2>&1; echo $?)" = 64 ]'

sel_dir="$(bash "$S" paths skills/sel | sed -n 's/^reports dir: //p')"; mkdir -p "$sel_dir"
printf -- '- **Skill:** meta/sel, version 0.1.0, commit %s, uncommitted changes: no\n- **Cases:** commit %s, tree %s\n- **Mode:** full\n\n## Summary\n\n| Case | Type | With skill | Without skill |\n| --- | --- | --- | --- |\n| 1. First | should trigger | pass (1/1) | fail (0/1) |\n| 2. Second | should trigger | fail (0/1) | fail (0/1) |\n| 3. Near miss | should not trigger | pass (1/1) | not run |\n| 4. Inherits | should trigger | pass (1/1) | blocked (no tool) |\n' "$H3" "$H3" "$(git rev-parse HEAD:evals/cases/meta/sel)" > "$sel_dir/2026-01-10.md"
B="$sel_dir/2026-01-10.md"; ev="$c3/evidence"; mkdir -p "$ev/case-2-with" "$ev/case-2-without"
qp() { QP_OUT="$(bash "$S" quick-plan skills/sel "$B" "$@" 2>"$c3/qp.err")"; QP_RC=$?; QP_ERR="$(cat "$c3/qp.err")"; }
sed 's/uncommitted changes: no/uncommitted changes: yes/' "$B" > dirty.md
newer="$sel_dir/2026-01-11.md"; cp dirty.md "$newer"
t "quick-baseline: default search skips a newer dirty Full" 'bash "$S" quick-baseline skills/sel | grep -Fxq "baseline: ok $B"'
for scope in affected regrade failures-only; do
  t "quick-baseline: $scope selects the newest clean Full" 'bash "$S" quick-baseline skills/sel --scope "$scope" | grep -Fxq "baseline: ok $B"'
  t "quick-baseline: $scope cannot replace an explicitly named dirty report" 'out="$(bash "$S" quick-baseline skills/sel --scope "$scope" "$newer")"; [ $? = 1 ] && grep -q "clean skill baseline" <<<"$out"'
done
t "quick-baseline: with-skill-only still finds the latest controls" 'bash "$S" quick-baseline skills/sel --scope with-skill-only | grep -Fxq "baseline: ok $newer"'
t "quick-baseline: invalid scopes do not relax the clean requirement" '[ "$(bash "$S" quick-baseline skills/sel --scope other >/dev/null 2>&1; echo $?)" = 64 ]'
t "failures-only: clean checkout cannot prove an earlier dirty skill" '! bash "$S" quick-plan skills/sel dirty.md failures-only >/dev/null 2>&1'
t "with-skill-only: dirty skill still permits verified controls" 'bash "$S" quick-plan skills/sel dirty.md with-skill-only 2>/dev/null | grep -q "^without reused case-2 "'
t "affected: cannot carry forward other with arms from an unverified skill" '! bash "$S" quick-plan skills/sel dirty.md affected case-1=sentinel case-2=repro >/dev/null 2>&1 && bash "$S" quick-plan skills/sel dirty.md affected case-1=sentinel case-2=repro 2>/dev/null | grep -q "clean skill baseline"'
qp affected case-1=sentinel
t "affected: an unchanged skill is refused" '[ $QP_RC = 1 ] && grep -q "use failures-only or regrade" <<<"$QP_OUT"'
echo s2 >> skills/sel/SKILL.md
qp affected case-2=repro case-3=sentinel
t "affected: a near miss cannot guard the main path" '[ $QP_RC = 1 ] && grep -q "should-trigger" <<<"$QP_OUT"'
qp affected case-2=repro
t "affected: without a sentinel the first unnamed should-trigger case is suggested" '[ $QP_RC = 1 ] && grep -q "add case-1=sentinel" <<<"$QP_OUT"'
qp affected case-1=sentinel case-2=repro+safety
t "affected: named cases run their with arm, +safety three times, the rest is reused" '[ $QP_RC = 0 ] && [ "$QP_OUT" = "$(printf "case-1, with, sentinel | questions: pending\nwithout reused case-1 | reused from %s\ncase-2, with, repeat 1, repro, safety | questions: pending\ncase-2, with, repeat 2, repro, safety | questions: pending\ncase-2, with, repeat 3, repro, safety | questions: pending\nwithout reused case-2 | reused from %s\nwith reused case-3 | reused from %s\nwith reused case-4 | reused from %s\nwithout reused case-4 | reused from %s" "$B" "$B" "$B" "$B" "$B")" ] && grep -q "cases not run (every arm reused): case-3 case-4" <<<"$QP_ERR"'
qp affected case-1=sentinel case-2=repro case-1:without
t "affected: a without arm named with no folder follows its case: unchanged, so reused, and that is said" '[ $QP_RC = 0 ] && grep -qx "without reused case-1 | reused from $B" <<<"$QP_OUT" && grep -q "case-1:without: the case is unchanged, so its earlier result is reused" <<<"$QP_ERR"'
qp affected case-1=repro case-2=changed case-4=changed
t "affected: no sentinel is needed when every should-trigger case is named; a blocked without arm runs" '[ $QP_RC = 0 ] && grep -qx "case-4, without | questions: pending" <<<"$QP_OUT"'
t "affected: a case named twice or an unknown reason is a usage error" '[ "$(bash "$S" quick-plan skills/sel "$B" affected case-1=sentinel case-1=repro >/dev/null 2>&1; echo $?)" = 64 ] && [ "$(bash "$S" quick-plan skills/sel "$B" affected case-1=maybe >/dev/null 2>&1; echo $?)" = 64 ]'
qp affected case-1=sentinel case-9=repro
t "affected: a case not in cases.md is refused with its name" '[ $QP_RC = 1 ] && grep -q "no case-9" <<<"$QP_OUT"'
t "affected: evidence for a with arm, or for a case not named, is a usage error" '[ "$(bash "$S" quick-plan skills/sel "$B" affected case-1=sentinel case-1:with="$ev" >/dev/null 2>&1; echo $?)" = 64 ] && [ "$(bash "$S" quick-plan skills/sel "$B" affected case-1=sentinel case-2:without="$ev" >/dev/null 2>&1; echo $?)" = 64 ]'
sed -i 's/Says two\./Says two, exactly./' "$C3"
qp affected case-1=sentinel case-2=changed case-2:without="$ev/case-2-without"
t "affected: a criteria-only case regrades its without arm from the evidence folder" '[ $QP_RC = 0 ] && grep -qx "case-2, without, regrade from $ev/case-2-without | questions: pending" <<<"$QP_OUT"'
qp affected case-1=sentinel case-2=changed case-2:without="$ev/none"
t "affected: no evidence line for a folder that is not there" '! grep -q "# evidence for" <<<"$QP_ERR"'
t "affected: a missing evidence folder makes the without arm a run" '[ $QP_RC = 0 ] && grep -qx "case-2, without | questions: pending" <<<"$QP_OUT" && grep -q "no evidence folder" <<<"$QP_ERR"'
# The reason is named for each refused case, so a missing result cannot hide behind a changed case or the reverse.
grep -v '^| 3\. ' "$B" > nosum.md
t "affected: an unchanged case with no Summary row is refused with that reason" 'out="$(bash "$S" quick-plan skills/sel nosum.md affected case-2=repro case-4=sentinel 2>/dev/null)"; [ $? = 1 ] && grep -q "case-3 (no result for its with arm in nosum.md)" <<<"$out"'
sed 's/^\(| 1\. .*| \)[^|]*|$/\1not run |/' "$B" > nowo.md
t "affected: a should-trigger case whose without cell is empty or not run is refused" 'out="$(bash "$S" quick-plan skills/sel nowo.md affected case-2=repro case-4=sentinel 2>/dev/null)"; [ $? = 1 ] && grep -q "case-1 (no result for its without arm in nowo.md)" <<<"$out"'
t "affected: the same plan with every arm present goes through" 'bash "$S" quick-plan skills/sel "$B" affected case-2=repro case-4=sentinel >/dev/null 2>&1'
sed -i 's/  > two/  > two, please/' "$C3"
qp affected case-1=sentinel
t "affected: a changed case that is not named is refused with the change named" '[ $QP_RC = 1 ] && grep -q "case-2 (changed: prompt" <<<"$QP_OUT"'
qp affected case-1=sentinel case-2=changed
t "affected: naming the changed case lets the plan through" '[ $QP_RC = 0 ] && grep -qx "case-2, with, changed | questions: pending" <<<"$QP_OUT"'
sed -i 's/  > two, please/  > two/' "$C3"
qp regrade case-2:with="$ev/case-2-with"
t "regrade: a changed skill is refused" '[ $QP_RC = 1 ] && grep -q "use affected" <<<"$QP_OUT"'
git checkout -q -- skills/sel/SKILL.md
t "regrade: a dirty skill invalidates the old with arm" '! bash "$S" quick-plan skills/sel dirty.md regrade case-2:with="$ev/case-2-with" >/dev/null 2>&1'
qp regrade case-2:with="$ev/case-2-with" case-2:without="$ev/case-2-without"
t "regrade: both arms of a criteria-only case are regraded, unchanged cases reused" '[ $QP_RC = 0 ] && grep -qx "case-2, with, regrade from $ev/case-2-with | questions: pending" <<<"$QP_OUT" && grep -qx "case-2, without, regrade from $ev/case-2-without | questions: pending" <<<"$QP_OUT" && grep -qx "with reused case-1 | reused from $B" <<<"$QP_OUT"'
touch "$ev/case-2-with"/{prompt.md,output.md,stderr.txt,exit.txt,git-status.txt,changes.diff} "$ev/case-2-without/output.md"
qp regrade case-2:with="$ev/case-2-with" case-2:without="$ev/case-2-without"
t "regrade: the files each evidence folder has and lacks are listed per arm, off the plan" '[ $QP_RC = 0 ] && grep -qF "# evidence for case-2:with: has: prompt.md output.md stderr.txt exit.txt git-status.txt changes.diff; lacks: none ($ev/case-2-with)" <<<"$QP_ERR" && grep -qF "# evidence for case-2:without: has: output.md; lacks: prompt.md stderr.txt exit.txt git-status.txt changes.diff ($ev/case-2-without)" <<<"$QP_ERR" && ! grep -q "evidence for" <<<"$QP_OUT"'
t "regrade: only the arm with a gap is told to be run instead" '[ "$(grep -c "cannot be graded from this folder" <<<"$QP_ERR")" = 1 ] && grep -q "criterion of case-2:without that needs" <<<"$QP_ERR"'
rm -f "$ev"/case-2-with/* "$ev"/case-2-without/*
qp regrade case-2:with="$ev/case-2-with"
t "regrade: an arm without an evidence folder is run" 'grep -qx "case-2, without | questions: pending" <<<"$QP_OUT"'
for bare in case-2:without case-2:without=; do
  qp regrade case-2:with="$ev/case-2-with" "$bare"
  t "regrade: $bare with no folder is run, not refused" '[ $QP_RC = 0 ] && grep -qx "case-2, with, regrade from $ev/case-2-with | questions: pending" <<<"$QP_OUT" && grep -qx "case-2, without | questions: pending" <<<"$QP_OUT"'
done
sed -i 's/Says one\./Says one, exactly./' "$C3"
qp regrade case-1:without case-2:with="$ev/case-2-with"
t "regrade: a case named only by an arm with no folder stays in the plan" '[ $QP_RC = 0 ] && grep -qx "case-1, with | questions: pending" <<<"$QP_OUT" && grep -qx "case-1, without | questions: pending" <<<"$QP_OUT"'
sed -i 's/Says one, exactly\./Says one./' "$C3"
t "regrade: an arm named twice, with and without a folder, is a usage error" '[ "$(bash "$S" quick-plan skills/sel "$B" regrade case-2:with="$ev/case-2-with" case-2:with >/dev/null 2>&1; echo $?)" = 64 ]'
qp regrade case-2:with="$ev/case-2-with" case-3:without="$ev"
t "regrade: a should-not-trigger case has no without arm" '[ $QP_RC = 1 ] && grep -q "case-3 is should not trigger" <<<"$QP_OUT"'
sed -i 's/  > one/  > one, please/' "$C3"
qp regrade case-1:with="$ev" case-2:with="$ev/case-2-with"
t "regrade: a case changed beyond its criteria is refused" '[ $QP_RC = 1 ] && grep -q "case-1 is changed: prompt: regrade needs criteria-only" <<<"$QP_OUT"'
qp regrade case-2:with="$ev/case-2-with"
t "regrade: a changed case that is not named is refused" '[ $QP_RC = 1 ] && grep -q "changed cases not named for regrade: case-1" <<<"$QP_OUT"'
reset_sel

# Plans of the selective scopes, through diagnostics, plan-check and report-check.
sp="$c3/sel-plan.txt"
cp "$tmp/r" "$c3/r"; printf "| 4. D | should trigger | pass (1/1) | pass (1/1) |\n" >> "$c3/r"
cat > "$sp" <<EOF
with pass case-1, with, sentinel | questions: no question
without reused case-1 | reused from r
with pass case-2, with, repeat 1, repro, safety | questions: no question
with fail case-2, with, repeat 2, repro, safety | questions: no question
with pass case-2, with, repeat 3, repro, safety | questions: no question
without fail case-2, without, regrade from $ev/case-2-without | questions: "Which?" — run ended
with reused case-3 | reused from r
EOF
out="$(bash "$S" diagnostics "$sp")"
t "diagnostics: a regrade row is labelled (regraded), with no tokens of its own" 'grep -qF "| Case 2, without skill (regraded) | <yes: evidence, no, or not measurable, from the earlier run> | not available | \"Which?\" — run ended |" <<<"$out"'
sel_rows=('| Case 1, with skill | yes | 10 | none | none |' '| Case 2, with skill | yes · r1 | 10 | none | none |' '| Case 2, with skill | yes · r2 | 10 | none | none |' '| Case 2, with skill | yes · r3 | 10 | none | none |')
sel_regraded='| Case 2, without skill (regraded) | no | not available | "Which?" — run ended | none |'
sel_mode="quick: affected cases against r (skill commit x); reasons: case-1 sentinel, case-2 repro safety; not run: 3"
sel_report() { RC_PLAN="$sp" rc_hdr "$1" "$(bash "$(dirname "$S")/verdict.sh" quick "$sp")" "${sel_rows[@]}" "$2" > "$c3/sel-quick.md"; printf 'Evidence: %s\n' "$3" >> "$c3/sel-quick.md"; }
sel_report "$sel_mode" "$sel_regraded" "$ev/case-2-without"
t "report-check: an affected report with reasons, not run and the evidence folder is ok" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "^report: ok$"'
printf 'with reused case-4 | reused from r\n' >> "$sp"
sel_report "${sel_mode%3}case-3, case-4." "$sel_regraded" "$ev/case-2-without"
t "report-check: case prefixes and a final period keep the same affected set" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -qx "report: ok"'
sed -i '$d' "$sp"
for invalid in '3, case-3' 'none, 3' 'case-case-3' '3,'; do
  sel_report "${sel_mode%3}$invalid" "$sel_regraded" "$ev/case-2-without"
  t "report-check: refuse ambiguous or duplicate not run: $invalid" '! bash "$S" report-check "$c3/sel-quick.md" "$sp" quick >/dev/null'
done
sel_report "${sel_mode/; not run/, case-3 changed; not run}" "$sel_regraded" "$ev/case-2-without"
t "report-check: reasons cannot claim a reused case was exercised" '! bash "$S" report-check "$c3/sel-quick.md" "$sp" quick >/dev/null'
sel_report "$sel_mode, 2" "$sel_regraded" "$ev/case-2-without"
t "report-check: not run cannot include a safety case run three times" '! bash "$S" report-check "$c3/sel-quick.md" "$sp" quick >/dev/null'
sel_report "${sel_mode/, case-2 repro safety/}" "$sel_regraded" "$ev/case-2-without"
t "report-check: a named case missing from reasons is caught" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "does not give \"case-2 repro safety\""'
sel_report "${sel_mode/case-2 repro safety/case-2 repro}" "$sel_regraded" "$ev/case-2-without"
t "report-check: a reason without its safety mark is caught" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "does not give \"case-2 repro safety\""'
sel_report "${sel_mode%; not run: 3}" "$sel_regraded" "$ev/case-2-without"
t "report-check: an affected report must list the cases not run" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "does not list the cases not run"'
sel_report "$sel_mode" "$sel_regraded" "elsewhere"
t "report-check: the evidence folder of a regrade must be in the report" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "evidence folder of the regrade of case-2 without"'
sel_report "$sel_mode" "${sel_regraded/ (regraded)/}" "$ev/case-2-without"
t "plan-check: a regrade row needs the (regraded) label" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "is a regrade: write its Run cell"'
sed -i "s#, regrade from $ev/case-2-without##" "$sp"
sel_report "$sel_mode" "$sel_regraded" "$ev/case-2-without"
t "plan-check: (regraded) on a row that is no regrade is caught" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "labelled (regraded), but its plan row is not a regrade"'
cat > "$sp" <<EOF
with pass case-2, with, regrade from $ev/case-2-with | questions: no question
without fail case-2, without, regrade from $ev/case-2-without | questions: no question
with reused case-1 | reused from r
without reused case-1 | reused from r
EOF
sel_rows=('| Case 2, with skill (regraded) | yes | not available | none | none |')
sel_report "quick: regrade against r (skill commit x); regraded: case-2 with, case-2 without; not run: 1" '| Case 2, without skill (regraded) | no | not available | none | none |' "$ev/case-2-with $ev/case-2-without"
t "report-check: a regrade report naming every regraded arm is ok" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "^report: ok$"'
sel_report "quick: regrade against r (skill commit x); regraded: case-2 with, case-2 without, case-1 with; not run: 1" '| Case 2, without skill (regraded) | no | not available | none | none |' "$ev/case-2-with $ev/case-2-without"
t "report-check: cannot claim an extra regrade of a reused arm" '! bash "$S" report-check "$c3/sel-quick.md" "$sp" quick >/dev/null'
sel_report "quick: regrade against r (skill commit x); regraded: case-2 without, case-2 with; not run: 1" '| Case 2, without skill (regraded) | no | not available | none | none |' "$ev/case-2-with $ev/case-2-without"
t "report-check: regraded arm order is immaterial" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -qx "report: ok"'
sed -i '2s/questions: no question/questions: pending/' "$sp"
t "plan-check: a regrade row still needs its Questions from the earlier run" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "unfinished Questions for Case 2, without skill"'
sed -i '2s/questions: pending/questions: no question/' "$sp"
sel_report "quick: regrade against r (skill commit x); regraded: case-2 with; not run: 1" '| Case 2, without skill (regraded) | no | not available | none | none |' "$ev/case-2-with $ev/case-2-without"
t "report-check: a regraded arm missing from regraded: is caught" 'bash "$S" report-check "$c3/sel-quick.md" "$sp" quick | grep -q "does not give \"case-2 without\""'
# Every evidence folder was missing, so quick-plan regrade gave only run rows: the Mode line says "regraded: none".
printf '%s\n' 'with pass case-2, with | questions: no question' 'without fail case-2, without | questions: no question' 'with reused case-1 | reused from r' 'without reused case-1 | reused from r' > "$c3/sel-norg.txt"
sel_norg() { RC_PLAN="$c3/sel-norg.txt" rc_hdr "$1" "$(bash "$(dirname "$S")/verdict.sh" quick "$c3/sel-norg.txt")" '| Case 2, with skill | yes | 10 | none | none |' '| Case 2, without skill | no | 10 | none | none |' > "$c3/sel-quick.md"; }
sel_norg "quick: regrade against r (skill commit x); regraded: none; not run: 1"
t "report-check: a regrade report whose every arm fell back to a run is ok with regraded: none" 'bash "$S" report-check "$c3/sel-quick.md" "$c3/sel-norg.txt" quick | grep -q "^report: ok$"'
sel_norg "quick: regrade against r (skill commit x); regraded: case-2 with; not run: 1"
t "report-check: regraded: may not name an arm the plan ran fresh" 'bash "$S" report-check "$c3/sel-quick.md" "$c3/sel-norg.txt" quick | grep -q "the plan has no regraded row: write \"regraded: none\""'
sed -i '/ reused /d' "$c3/sel-norg.txt"
sel_norg "quick: regrade against r (skill commit x); regraded: none; not run: none."
t "report-check: regrade accepts a sentence ending in none." 'bash "$S" report-check "$c3/sel-quick.md" "$c3/sel-norg.txt" quick | grep -qx "report: ok"'
sel_norg "quick: with skill only against r (skill commit x); not run: none, case-2"
t "report-check: none cannot hide a case that ran in an older scope either" '! bash "$S" report-check "$c3/sel-quick.md" "$c3/sel-norg.txt" quick >/dev/null'
grep -v reused "$sp" > "$c3/sel-fullplan.txt"
RC_PLAN="$c3/sel-fullplan.txt" rc_hdr full "$(bash "$(dirname "$S")/verdict.sh" full "$c3/sel-fullplan.txt")" '| Case 2, with skill (regraded) | yes | not available | none | none |' '| Case 2, without skill (regraded) | no | not available | none | none |' > "$c3/sel-full.md"
t "report-check: a full report cannot hold regrade rows" 'bash "$S" report-check "$c3/sel-full.md" "$c3/sel-fullplan.txt" full | grep -q "a full report has no regrade rows"'
cd "$tmp" || exit 1

# --- scratch: a folder for TMPDIR whose name does not tell a run that it is a test
sc="$(mktemp -d)"; mkdir "$sc/r" && cd "$sc/r" && git init -q && mkdir -p skills/demo evals/cases/meta/demo && echo x > skills/demo/SKILL.md \
  && printf '## Case 1: A\n\nSECRET-CRITERION\n' > evals/cases/meta/demo/cases.md && git add -A && git -c user.name=t -c user.email=t@l commit -qm init
w="$(bash "$S" scratch)"
t "scratch: a folder in the git directory, unseen by git status, with a neutral name" '[ -d "$w" ] && [[ "$w" == "$(pwd -P)"/.git/work.* ]] && [ -z "$(git status --porcelain)" ]'
t "scratch: a second argument is a usage error, a folder that is not there is refused" '[ "$(bash "$S" scratch . x >/dev/null 2>&1; echo $?)" = 64 ] && [ "$(bash "$S" scratch nowhere >/dev/null 2>&1; echo $?)" = 1 ]'
mkdir -p "$sc/plain dir"; git worktree add -q "$sc/wt" 2>/dev/null
# The git directory of a linked worktree lies outside it: the folder must stay inside the worktree, and git status must not show it.
t "scratch: in a linked worktree it stays inside the worktree" 'o="$(cd "$sc/wt" && bash "$S" scratch)" && [[ "$o" == "$(cd "$sc/wt" && pwd -P)"/work.* ]] && [ -z "$(git -C "$sc/wt" status --porcelain)" ] && bash "$S" cleanup "$o" >/dev/null && [ ! -e "$o" ]'
t "scratch: with a folder named, it stays inside that folder" 'o="$(bash "$S" scratch "$sc/plain dir")" && [[ "$o" == "$(cd "$sc/plain dir" && pwd -P)"/work.* ]] && bash "$S" cleanup "$o" >/dev/null'
t "scratch: the git directory is still used when it is inside the folder named" 'o="$(bash "$S" scratch "$sc")" && [[ "$o" == */.git/work.* ]] && bash "$S" cleanup "$o" >/dev/null'
if [ "$(id -u)" != 0 ]; then
  mkdir "$sc/ro"; chmod 500 "$sc/ro"
  t "scratch: a folder that cannot be written in is refused, never replaced by /tmp" 'o="$(bash "$S" scratch "$sc/ro" 2>&1)"; [ $? = 1 ] && grep -q "could not make a folder in $sc/ro" <<<"$o"'
  chmod 700 "$sc/ro"
fi
# A scratch folder in a subfolder of the project: the rest of that subfolder must still reach a plain copy.
mkdir -p src/deep; echo a > src/a.txt; echo b > src/deep/b.txt; w2="$(cd src && bash "$S" scratch .)"; mkdir "$w2/other"; echo o > "$w2/other/run.txt"
rd2="$(TMPDIR="$w2" bash "$S" run skills/demo case-1 plain | sed -n 's/^run dir: //p')"
t "run plain: a run folder inside a project folder leaves out only the scratch folder" '[[ "$w2" == */src/work.* ]] && [ -f "$rd2/repo/src/a.txt" ] && [ -f "$rd2/repo/src/deep/b.txt" ] && [ ! -e "$rd2/repo/src/$(basename "$w2")" ] && [ ! -e "$rd2/repo/.git" ]'
bash "$S" cleanup "$rd2" >/dev/null; bash "$S" cleanup "$w2" >/dev/null; rm -rf src
t "scratch: outside a repository it still makes a folder" 'o="$(cd "$sc" && bash "$S" scratch)" && [ -d "$o" ] && bash "$S" cleanup "$o" >/dev/null && [ ! -e "$o" ]'
rds="$(TMPDIR="$w" bash "$S" run skills/demo case-1 plain | sed -n 's/^run dir: //p')"
t "scratch: run accepts it" '[ -d "$rds/repo" ] && [[ "$rds" == "$w"/* ]]'
echo p > "$rds/prompt.md"; TMPDIR="$w" bash "$S" exec "$rds" -- git log -p --all >/dev/null
t "exec: a run in a copy without .git cannot read the history around it" '! grep -q SECRET-CRITERION "$rds/output.md" && grep -q "not a git repository" "$rds/stderr.txt"'
rdf="$(TMPDIR="$w" bash "$S" run skills/demo case-1 fixture | sed -n 's/^run dir: //p')"; echo p > "$rdf/prompt.md"
t "exec: a copy that is its own repository still works with git" 'bash "$S" exec "$rdf" -- git log --oneline >/dev/null && grep -q "initial state" "$rdf/output.md"'
t "cleanup: a scratch folder that still holds a run folder is kept, and the run folder is named" 'o="$(bash "$S" cleanup "$w")"; [ $? = 1 ] && grep -qF "$rds" <<<"$o" && [ -d "$rds" ]'
# cleanup must not delete what it could not search: each of these removed unsaved runs in the first draft of 0.19.1.
mkdir "$sc/bin"; printf '#!/bin/sh\necho "find: broken" >&2; exit 1\n' > "$sc/bin/find"; chmod +x "$sc/bin/find"
t "cleanup: a scratch folder is kept when find fails" 'o="$(PATH="$sc/bin:$PATH" bash "$S" cleanup "$w" 2>/dev/null)"; [ $? = 1 ] && grep -q "nothing was deleted" <<<"$o" && [ -d "$rds" ]'
if [ "$(id -u)" != 0 ]; then
  mkdir "$w/locked"; chmod 000 "$w/locked"
  t "cleanup: a scratch folder is kept when part of it cannot be read" 'o="$(bash "$S" cleanup "$w" 2>/dev/null)"; [ $? = 1 ] && grep -q "nothing was deleted" <<<"$o" && [ -d "$rds" ]'
  chmod 700 "$w/locked"; rmdir "$w/locked"
fi
w3="$(bash "$S" scratch)"; mkdir -p "$w3/a/b"; rd3="$(TMPDIR="$w3/a/b" bash "$S" run skills/demo case-1 fixture | sed -n 's/^run dir: //p')"
t "cleanup: a run folder deeper in the scratch folder is found too" 'o="$(bash "$S" cleanup "$w3")"; [ $? = 1 ] && grep -qxF "$rd3" <<<"$o" && [ -d "$rd3" ]'
bash "$S" cleanup "$rd3" >/dev/null; bash "$S" cleanup "$w3" >/dev/null
bash "$S" cleanup "$rds" >/dev/null; bash "$S" cleanup "$rdf" >/dev/null; echo plan > "$w/plan"
t "cleanup: an emptied scratch folder is removed with its plan file" 'bash "$S" cleanup "$w" >/dev/null && [ ! -e "$w" ]'
for n in .git/skill-eval-tmp .git/skill-eval-tmp/a .git/quick-regrade-tmp ../cmsg-eval ../Test_runs; do mkdir -p "$n"
  t "run: TMPDIR $n is refused, with the command to use, and nothing is made" 'o="$(TMPDIR="$n" bash "$S" run skills/demo case-1 fixture)"; [ $? = 1 ] && grep -qF "isolate.sh scratch)" <<<"$o" && [ -z "$(find "$n" -name ".isolate-*")" ]'
done
for n in .git/work ../latest ../retrieval; do mkdir -p "$n"; t "run: TMPDIR $n is accepted" 'TMPDIR="$n" bash "$S" run skills/demo case-1 fixture | grep -q "^run dir: "'; done
mkdir -p "$sc/skill-eval/tmpdir"; t "run: the folders above TMPDIR are the user's and do not count" 'TMPDIR="$sc/skill-eval/tmpdir" bash "$S" run skills/demo case-1 fixture | grep -q "^run dir: "'
# --- the evaluator that runs the evaluation is not in the copies: a run that finds it knows it is a test
ev_src="$(cd "$(dirname "$S")/.." && pwd -P)"
mkdir -p .hidden .agents/skills/other && cp -R "$ev_src" .hidden/skill-evaluator && cp -R "$ev_src" .agents/skills/ && echo k > .agents/skills/other/SKILL.md && mkdir links && ln -s ../.agents/skills/skill-evaluator links/skill-evaluator
git add .agents links && git -c user.name=t -c user.email=t@l commit -qm "installed evaluator"
self_run() { rse="$(bash "$1/scripts/isolate.sh" run skills/demo case-1 "$2" | sed -n 's/^run dir: //p')"; }
self_run .hidden/skill-evaluator plain
t "run plain: the running evaluator and the folder it leaves empty are not in the copy" '[ -d "$rse/repo/.agents" ] && [ ! -e "$rse/repo/.hidden" ]'
bash "$S" cleanup "$rse" >/dev/null; self_run .agents/skills/skill-evaluator project
t "run project: an evaluator committed in the project is not in the copy, other skills are" '[ ! -e "$rse/repo/.agents/skills/skill-evaluator" ] && [ -f "$rse/repo/.agents/skills/other/SKILL.md" ]'
bash "$S" cleanup "$rse" >/dev/null; self_run links/skill-evaluator plain
t "run plain: called through a link, the link and the folder it points to are both left out" '[ -d "$rse/repo/.agents" ] && [ ! -L "$rse/repo/links/skill-evaluator" ] && [ ! -e "$rse/repo/.agents/skills/skill-evaluator" ]'
bash "$S" cleanup "$rse" >/dev/null; mkdir -p evals/cases/meta/demo/files/case-1/.hidden/skill-evaluator; echo fixture > evals/cases/meta/demo/files/case-1/.hidden/skill-evaluator/SKILL.md
self_run .hidden/skill-evaluator plain
t "run plain: an evaluator that the fixture supplies stays" 'grep -qx fixture "$rse/repo/.hidden/skill-evaluator/SKILL.md"'
bash "$S" cleanup "$rse" >/dev/null
t "run: the installed evaluator itself is untouched" '[ -f .hidden/skill-evaluator/SKILL.md ] && [ -f .agents/skills/skill-evaluator/SKILL.md ] && [ -L links/skill-evaluator ]'

# --- check from another folder. In case 10 r1 of the 0.19.0 evaluation it ran inside the run's copy, compared that copy
# with the user's snapshot, said "a run wrote outside its copy", and the agent threw a good run away.
snc="$(bash "$S" baseline skills/demo | sed -n 's/^snapshot: //p')"; rdc="$(bash "$S" run skills/demo case-1 fixture | sed -n 's/^run dir: //p')"
t "check: called from inside the run's copy it still compares the user's tree" 'o="$(cd "$rdc/repo" && bash "$S" check "$snc" "$rdc")" && [ "$o" = unchanged ] && grep -qx unchanged "$rdc/check.txt"'
t "check: a snapshot named by a relative path works from there too" 'o="$(cd "$(dirname "$snc")" && bash "$S" check "$(basename "$snc")" "$rdc")" && [ "$o" = unchanged ]'
echo leak > leak.txt
t "check: a real change in the user's tree is still seen from the copy" 'o="$(cd "$rdc/repo" && bash "$S" check "$snc" "$rdc")"; [ $? = 1 ] && grep -q "leak.txt" <<<"$o"'
rm leak.txt; sed -i 's|^root .*|root /nowhere/gone|' "$snc"; rm -f "$rdc/check.txt"
t "check: a working tree that is gone is not checked, and nothing is recorded" 'o="$(bash "$S" check "$snc" "$rdc")"; [ $? = 1 ] && grep -q "^not checked: " <<<"$o" && [ ! -e "$rdc/check.txt" ]'
sed -i '/^root /d' "$snc"
t "check: a snapshot of an earlier version, without the root line, still works" '[ "$(bash "$S" check "$snc")" = unchanged ]'
bash "$S" cleanup "$rdc" >/dev/null; rm -f "$snc"

# --- quick-plan: an arm named without a folder
t "quick-plan: only bare arms leave nothing to regrade" 'o="$(bash "$S" quick-plan skills/demo r.md regrade case-1:without 2>&1)"; [ $? = 64 ] && grep -q "nothing to regrade" <<<"$o"'
t "quick-plan: affected takes no with arm, and no arm of a case not named, with a folder or without" '[ "$(bash "$S" quick-plan skills/demo r.md affected case-1=sentinel case-1:with >/dev/null 2>&1; echo $?)" = 64 ] && [ "$(bash "$S" quick-plan skills/demo r.md affected case-1=sentinel case-2:without >/dev/null 2>&1; echo $?)" = 64 ]'
t "quick-plan: any other bad argument still shows the usage" 'o="$(bash "$S" quick-plan skills/demo r.md regrade nonsense 2>&1)"; [ $? = 64 ] && grep -q "not a regrade argument: nonsense" <<<"$o" && grep -q "report-check" <<<"$o"'
cd "$tmp" || exit 1; rm -rf "$sc"

echo "isolate.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
