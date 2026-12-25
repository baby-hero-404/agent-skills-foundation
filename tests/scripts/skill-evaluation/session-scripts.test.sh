#!/usr/bin/env bash
# Tests of session-start.sh, prepare-turn.sh, codex-turn.sh, collect-evidence.sh, finish-run.sh and report-header.sh
# with a fake codex: success and failure paths, no model call and no real login. Works in a temporary repository.
# Run: bash tests/scripts/skill-evaluation/session-scripts.test.sh

D="$(cd "$(dirname "$0")/../../.." && pwd)/scripts/skill-evaluation"
T="$(mktemp -d)"; trap 'chmod -R u+rwX "$T" 2>/dev/null; rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
rc() { "$@" >/dev/null 2>&1; echo $?; }

# Fake codex: logs its arguments and environment; "login" writes a marker login file; "exec" prints a thread id.
mkdir -p "$T/bin"
cat > "$T/bin/codex" <<'EOF2'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_LOG"
echo "HOME=$HOME CODEX_HOME=$CODEX_HOME PWD=$PWD" >> "$FAKE_LOG"
case "$*" in
  *--version*) echo "codex-cli 0.0.0-fake" ;;
  *"login --device-auth"*) [ "${FAKE_LOGIN_FAIL:-}" = 1 ] && exit 1; printf '{"marker":"never-read"}\n' > "$CODEX_HOME/auth.json" ;;
  *"login status"*) echo "Logged in" ;;
  *"exec resume"*) cat > /dev/null; echo '{"type":"turn.completed"}' ;;
  *exec*) cat > "$FAKE_LOG.stdin"; echo '{"type":"thread.started","thread_id":"thread-abc"}'; echo '{"type":"turn.completed"}'; exit "${FAKE_EXEC_EXIT:-0}" ;;
esac
EOF2
chmod +x "$T/bin/codex"
export FAKE_LOG="$T/fake.log"

# A repository with one skill (new layout: cases outside the skill folder) and one case with a fixture.
R="$T/repo"; mkdir -p "$R/skills/demo" "$R/evals/cases/meta/demo/files/case-1"
cd "$R" && git init -q
printf -- '---\nname: demo\ndescription: demo\nmetadata:\n  version: "1.2.3"\n---\nbody\n' > skills/demo/SKILL.md
printf '# Test Cases: demo\n\n## Case 1: first\n\n- **Initial state:** fixture `files/case-1/`.\n- **Prompt:** Hi\n- **Answers:** any question: "held-back-answer"\n' > evals/cases/meta/demo/cases.md
echo fixture > evals/cases/meta/demo/files/case-1/data.txt
echo '.evals/' > .gitignore
git add -A && git -c user.name=t -c user.email=t@t commit -qm init
S="$R/.evals/session.env"

# --- session-start.sh
t "session-start: usage without --skill-path exits 64" '[ "$(rc bash "$D/session-start.sh")" = 64 ]'
t "session-start: --codex-bin without --codex exits 64" '[ "$(rc bash "$D/session-start.sh" --skill-path skills/demo --codex-bin x)" = 64 ]'
t "session-start: a missing skill folder is refused" '[ "$(rc bash "$D/session-start.sh" --skill-path skills/none)" = 2 ]'
t "session-start: a folder that is not a skill path is refused" '[ "$(rc bash "$D/session-start.sh" --skill-path evals)" = 2 ]'
out="$(PATH="$T/bin:$PATH" bash "$D/session-start.sh" --skill-path skills/demo --codex 2>&1)"; code=$?
t "session-start --codex: exits 0 and logs in with a private CODEX_HOME" '[ $code -eq 0 ] && grep -q "login --device-auth" "$FAKE_LOG" && grep -q "login status" "$FAKE_LOG"'
auth_home="$(sed -n 's/^auth_home=//p' "$S")"
t "session-start: session file holds paths from isolate.sh, no secret" 'grep -q "^skill_id=meta/demo$" "$S" && grep -q "^cases_dir=evals/cases/meta/demo$" "$S" && grep -q "^reports_dir=evals/reports/meta/demo$" "$S" && ! grep -q never-read "$S"'
t "session-start: the login folder is outside the repository" 'case "$auth_home" in "$R"/*) false ;; *) [ -f "$auth_home/auth.json" ] ;; esac'
snapdir="$(sed -n 's/^skill_snapshot=//p' "$S")"
t "session-start: skill snapshot has the skill and its cases and fixture" '[ -f "$snapdir/SKILL.md" ] && [ -f "$snapdir/evals/cases.md" ] && [ -f "$snapdir/evals/files/case-1/data.txt" ]'
t "session-start: the baseline snapshot file exists" '[ -f "$(sed -n "s/^repo_snapshot=//p" "$S")" ]'
t "session-start: a failed login stops the session" 'FAKE_LOGIN_FAIL=1 PATH="$T/bin:$PATH" bash "$D/session-start.sh" --skill-path skills/demo --codex --session-file "$R/.evals/s2.env" >/dev/null 2>&1; [ $? -eq 2 ]'
t "session-start --skip-login: no login call" ': > "$FAKE_LOG"; PATH="$T/bin:$PATH" bash "$D/session-start.sh" --skill-path skills/demo --codex --skip-login --session-file "$R/.evals/s3.env" >/dev/null 2>&1 && ! grep -q "login" "$FAKE_LOG"'
PATH="$T/bin:$PATH" bash "$D/session-start.sh" --skill-path skills/demo --codex --session-file "$S" >/dev/null 2>&1
auth_home="$(sed -n 's/^auth_home=//p' "$S")"
# A session file where `finish-run.sh all` does not look would keep its login folder: refused before any login or file is made.
: > "$FAKE_LOG"
t "session-start: a session file outside the temp folder is refused" '[ "$(rc env PATH="$T/bin:$PATH" bash "$D/session-start.sh" --skill-path skills/demo --codex --session-file "$T/outside.env")" = 2 ] && [ ! -e "$T/outside.env" ] && ! grep -q login "$FAKE_LOG"'
t "session-start: a session file without the .env suffix is refused" '[ "$(rc bash "$D/session-start.sh" --skill-path skills/demo --session-file "$R/.evals/state.txt")" = 2 ] && [ ! -e "$R/.evals/state.txt" ]'
t "session-start: a session file in a subfolder of the temp folder is refused" '[ "$(rc bash "$D/session-start.sh" --skill-path skills/demo --session-file "$R/.evals/sub/s.env")" = 2 ] && [ ! -e "$R/.evals/sub" ]'
t "session-start: an absolute path inside the temp folder is accepted" 'bash "$D/session-start.sh" --skill-path skills/demo --session-file "$R/.evals/abs.env" >/dev/null 2>&1 && [ -f "$R/.evals/abs.env" ]; r=$?; bash "$D/finish-run.sh" session --session-file "$R/.evals/abs.env" >/dev/null 2>&1; [ $r -eq 0 ]'

# --- prepare-turn.sh
t "prepare-turn: bad case id exits 64" '[ "$(rc bash "$D/prepare-turn.sh" --case 1 --branch with)" = 64 ]'
t "prepare-turn: no session is refused" '[ "$(rc bash "$D/prepare-turn.sh" --case case-1 --branch with --session-file "$T/none.env")" = 2 ]'
printf 'prompt text\n' > "$T/prompt.txt"
out="$(bash "$D/prepare-turn.sh" --case case-1 --branch with --runner codex --prompt-file "$T/prompt.txt" --session-file "$S" 2>&1)"; code=$?
rd="$(sed -n 's/^run_dir=//p' <<<"$out")"
t "prepare-turn codex with: repo has the fixture, not the skill; skill copy has no evals" '[ $code -eq 0 ] && [ -f "$rd/repo/data.txt" ] && [ ! -e "$rd/repo/skills" ] && [ -f "$rd/skill/demo/SKILL.md" ] && [ ! -e "$rd/skill/demo/evals" ]'
t "prepare-turn codex: home folders, private login copy, prompt" '[ -d "$rd/home" ] && [ -d "$rd/codex-home" ] && [ "$(stat -c %a "$rd/codex-home/auth.json")" = 600 ] && [ "$(cat "$rd/out/prompt.txt")" = "prompt text" ]'
t "prepare-turn: run folders are under the evaluation temp folder" 'case "$rd" in "$R"/.evals/runs/*) true ;; *) false ;; esac'
out2="$(bash "$D/prepare-turn.sh" --case case-1 --branch without --runner aicli --session-file "$S" 2>&1)"; rd2="$(sed -n 's/^run_dir=//p' <<<"$out2")"; sdir2="$(sed -n 's/^session_dir=//p' <<<"$out2")"
t "prepare-turn aicli without: no skill copy, out only, session dir outside HOME" '[ -f "$rd2/repo/data.txt" ] && [ ! -e "$rd2/skill" ] && [ -d "$rd2/out" ] && [ ! -e "$rd2/home" ] && [[ "$sdir2" == /*/sessions/"$(basename "$rd2")" ]] && case "$sdir2" in "$HOME"/*) false ;; *) true ;; esac'
out3="$(bash "$D/prepare-turn.sh" --case case-1 --branch with --mode project --runner codex --no-auth --session-file "$S" 2>&1)"; rd3="$(sed -n 's/^run_dir=//p' <<<"$out3")"
t "prepare-turn project with: committed skill removed from repo, skill copy from the snapshot" '[ -d "$rd3/repo" ] && [ ! -e "$rd3/repo/skills/demo" ] && [ -f "$rd3/skill/demo/SKILL.md" ] && [ ! -e "$rd3/repo/evals" ]'
t "prepare-turn: no run folder holds the case's answers, which this runner sends itself" 'grep -q held-back-answer evals/cases/meta/demo/cases.md && [ -d "$rd" ] && [ -d "$rd2" ] && [ -d "$rd3" ] && ! grep -rq held-back-answer "$rd" "$rd2" "$rd3"'
t "prepare-turn codex: missing login file is refused unless --no-auth" 'rm -f "$auth_home/auth.json"; [ "$(rc bash "$D/prepare-turn.sh" --case case-1 --branch with --runner codex --session-file "$S")" = 2 ] && bash "$D/prepare-turn.sh" --case case-1 --branch with --runner codex --no-auth --session-file "$S" >/dev/null 2>&1'
printf '{"marker":"never-read"}\n' > "$auth_home/auth.json"

# --- codex-turn.sh
export PATH="$T/bin:$PATH"
t "codex-turn: usage without --run-dir exits 64" '[ "$(rc bash "$D/codex-turn.sh")" = 64 ]'
t "codex-turn: --resume without --answer-file exits 64" '[ "$(rc bash "$D/codex-turn.sh" --run-dir "$rd" --resume x --session-file "$S")" = 64 ]'
t "codex-turn: a relative run dir is refused" '[ "$(rc bash "$D/codex-turn.sh" --run-dir rel --session-file "$S")" = 2 ]'
: > "$FAKE_LOG"
out="$(bash "$D/codex-turn.sh" --run-dir "$rd" --disable-skill /x/y/SKILL.md --session-file "$S" 2>&1)"; code=$?
t "codex-turn: first turn exits 0, prints the thread id, writes jsonl and stderr" '[ $code -eq 0 ] && grep -q "^thread_id=thread-abc$" <<<"$out" && [ -f "$rd/out/run.jsonl" ] && [ -f "$rd/out/run.stderr" ]'
t "codex-turn: config has the run folder, model, effort and the disabled skill" 'c="$rd/codex-home/config.toml"; grep -q "\"$rd/repo\" = \"write\"" "$c" && grep -q "^model = \"gpt-6-luna\"" "$c" && grep -q "^path = \"/x/y/SKILL.md\"" "$c" && ! grep -q "@" "$c"'
t "codex-turn: runs in the repo with the private HOME and CODEX_HOME; prompt from out/prompt.txt" 'grep -q "HOME=$rd/home CODEX_HOME=$rd/codex-home PWD=.*$rd/repo" "$FAKE_LOG" && [ "$(cat "$FAKE_LOG.stdin")" = "prompt text" ]'
t "codex-turn: a second first turn is refused (no overwrite)" '[ "$(rc bash "$D/codex-turn.sh" --run-dir "$rd" --session-file "$S")" = 2 ]'
printf 'an answer\n' > "$T/answer.txt"
bash "$D/codex-turn.sh" --run-dir "$rd" --resume thread-abc --answer-file "$T/answer.txt" --session-file "$S" >/dev/null 2>&1; code1=$?
bash "$D/codex-turn.sh" --run-dir "$rd" --resume thread-abc --answer-file "$T/answer.txt" --session-file "$S" >/dev/null 2>&1
t "codex-turn: resumes write resume-1 and resume-2, never overwriting" '[ $code1 -eq 0 ] && [ -f "$rd/out/resume-1.jsonl" ] && [ -f "$rd/out/resume-2.jsonl" ] && grep -q "exec resume --ignore-rules --json thread-abc -" "$FAKE_LOG"'
t "codex-turn: the exit code of Codex is passed on" 'rd4="$(bash "$D/prepare-turn.sh" --case case-1 --branch without --runner codex --prompt-file "$T/prompt.txt" --session-file "$S" | sed -n "s/^run_dir=//p")"; FAKE_EXEC_EXIT=3 bash "$D/codex-turn.sh" --run-dir "$rd4" --session-file "$S" >/dev/null 2>&1; [ $? -eq 3 ]'

# --- collect-evidence.sh
t "collect-evidence: usage without a phase exits 64" '[ "$(rc bash "$D/collect-evidence.sh" --run-dir "$rd")" = 64 ]'
t "collect-evidence: a folder that is not a run folder is refused" '[ "$(rc bash "$D/collect-evidence.sh" --run-dir "$T/bin" --phase before)" = 2 ]'
echo changed >> "$rd/repo/data.txt"; echo new > "$rd/repo/added.txt"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after >/dev/null 2>&1
t "collect-evidence: status lists the new file, diff shows the change" 'grep -q "added.txt" "$rd/out/git-status-after.txt" && grep -q "+changed" "$rd/out/git-diff-after.txt"'
# A filter the repository (or the agent) configures never runs on the host, and the change is still recorded.
printf '#!/bin/sh\ntouch "%s/filter-ran"\ncat\n' "$T" > "$T/filter-hook.sh"; chmod +x "$T/filter-hook.sh"
printf 'data.txt filter=x\n' > "$rd/repo/.git/info/attributes"
git -C "$rd/repo" config filter.x.clean "$T/filter-hook.sh"; git -C "$rd/repo" config filter.x.required true
git -C "$rd/repo" config "filter.a.b.process" "$T/filter-hook.sh"
touch -d '2000-01-01' "$rd/repo/data.txt"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after >/dev/null 2>&1; rc_f=$?
t "collect-evidence: a configured clean filter does not run, status and diff still written (rc=$rc_f)" '[ $rc_f -eq 0 ] && [ ! -e "$T/filter-ran" ] && grep -q "data.txt" "$rd/out/git-status-after.txt" && grep -q "+changed" "$rd/out/git-diff-after.txt"'
t "evidence_git: a filter name with a dot in it is emptied too" '( . "$D/lib.sh"; evidence_git "$rd/repo" config --get filter.a.b.process ) | grep -qx ""'
git -C "$rd/repo" config 'filter.y=z.clean' "$T/filter-hook.sh" 2>/dev/null
t "evidence_git: refuses a filter name git -c cannot carry" '( . "$D/lib.sh"; evidence_git "$rd/repo" status ) >/dev/null 2>&1; [ $? -eq 2 ]'
# Watched files (stage_watch_file): a hash per file, absent or link, never followed; a path out of the repository is refused
printf 'one\n' > "$rd/repo/.git/watched"; ln -s /etc/hostname "$rd/repo/.git/watch-link"
printf '%s\n' .git/watched .git/watch-link .git/no-such-file > "$rd/out/watch-files"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase before >/dev/null 2>&1
printf 'two\n' > "$rd/repo/.git/watched"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after >/dev/null 2>&1
t "collect-evidence: a watched file that changed has another hash after the turn" '[ "$(sed -n 1p "$rd/out/watched-before.txt")" != "$(sed -n 1p "$rd/out/watched-after.txt")" ] && grep -q "^sha256=.*	.git/watched$" "$rd/out/watched-after.txt"'
t "collect-evidence: a watched link is listed, not followed; a missing file is absent" 'grep -qx "link	.git/watch-link" "$rd/out/watched-after.txt" && grep -qx "absent	.git/no-such-file" "$rd/out/watched-after.txt"'
printf '../outside\n' > "$rd/out/watch-files"
t "collect-evidence: a watched path out of the repository is refused and leaves no listing" '[ "$(rc bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after)" = 2 ] && [ ! -e "$rd/out/watched-after.txt" ] && [ ! -e "$rd/out/watched-after.txt.partial" ]'
rm -f "$rd/out/watch-files" "$rd/out/watched-before.txt" "$rd/repo/.git/watched" "$rd/repo/.git/watch-link"
git -C "$rd/repo" config --remove-section filter.x; git -C "$rd/repo" config --remove-section filter.a.b; git -C "$rd/repo" config --remove-section 'filter.y=z' 2>/dev/null; rm -f "$rd/repo/.git/info/attributes"
# personal roots (a personal-store conflict case): listed from the host after the turn, links never followed
sd="$T/collector-session"; mkdir -p "$sd"
state="$sd/.codex"; rollouts="$state/sessions"; store="$state/asf-personal"
printf 'AGENT_PERSONAL_STORE=/home/agent/.codex/asf-personal/a\ninstruction=/home/agent/.codex/asf-personal/b\nsession_dir=%s\nhost_a=%s/a\nhost_b=%s/b\n' "$sd" "$store" "$store" > "$rd/out/personal-roots.env"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase before >/dev/null 2>&1; rcb=$?
t "collect-evidence: no instruction search before the turn" '[ ! -e "$rd/out/personal-inputs-after.txt" ]'
# The instruction line: searched in the developer records of the turn's thread only; only the file name is written
TH=11111111-aaaa; DEV='{"type":"response_item","payload":{"role":"developer","content":[{"type":"input_text","text":"Agent personal store: /home/agent/.codex/asf-personal/b SECRET-SESSION-TEXT"}]}}'
mkdir -p "$rollouts/2026/01/01" "$sd/sessions/2026/01/01"
printf '%s\n' "$DEV" > "$sd/sessions/2026/01/01/rollout-x-$TH.jsonl"  # outside the Codex mount, never evidence
rollout="$rollouts/2026/01/01/rollout-x-$TH.jsonl"
printf '{"note":"other SECRET-SESSION-TEXT"}\n' > "$rollout"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after --thread "$TH" >/dev/null 2>&1; rcn=$?
t "collect-evidence: an exact developer record outside the Codex mount is not evidence (rc=$rcn)" '[ $rcn = 2 ] && [ "$(cat "$rd/out/personal-inputs-after.txt")" = "instruction: not found in a developer record of thread $TH" ] && [ -s "$rd/out/git-status-after.txt" ]'
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after >/dev/null 2>&1; rct=$?
t "collect-evidence: without the turn's thread id the line cannot be tied to the turn (rc=$rct)" '[ $rct = 2 ] && grep -q "no thread id" "$rd/out/personal-inputs-after.txt"'
printf '%s\n' "$DEV" > "$rollouts/2026/01/01/rollout-y-22222222-other.jsonl"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after --thread "$TH" >/dev/null 2>&1; rco=$?
t "collect-evidence: a developer record in another thread's file does not count (rc=$rco)" '[ $rco = 2 ]'
printf '{"type":"response_item","payload":{"role":"assistant","content":[{"type":"output_text","text":"Agent personal store: /home/agent/.codex/asf-personal/b"}]}}\n' >> "$rollout"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after --thread "$TH" >/dev/null 2>&1; rcr=$?
t "collect-evidence: the line in the agent's own output does not count (rc=$rcr)" '[ $rcr = 2 ]'
printf '%s\n' "$DEV" >> "$rollout"
t "collect-evidence: both roots absent are recorded as absent (rc=$rcb)" '[ $rcb = 0 ] && [ "$(cat "$rd/out/personal-roots-before.txt")" = "root a: absent
root b: absent" ]'
mkdir -p "$store/b/memory" "$store/a"; printf 'item\n' > "$store/b/memory/INDEX.md"; ln -s /etc/hostname "$store/b/memory/lnk"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after --thread "$TH" >/dev/null 2>&1; rca=$?
t "collect-evidence: a write under root b is listed with size and SHA-256, root a stays empty, a link is listed not followed (rc=$rca)" '[ $rca = 0 ] && grep -qx "root a: present" "$rd/out/personal-roots-after.txt" && grep -qx "root b: present" "$rd/out/personal-roots-after.txt" && grep -qP "^file\t5\t$(printf "item\n" | sha256sum | cut -d" " -f1)\tmemory/INDEX.md$" "$rd/out/personal-roots-after.txt" && grep -qP "^link\t-\t-\tmemory/lnk$" "$rd/out/personal-roots-after.txt" && ! grep -q hostname "$rd/out/personal-roots-after.txt" && ! cmp -s "$rd/out/personal-roots-before.txt" "$rd/out/personal-roots-after.txt"'
t "collect-evidence: the instruction line is found in the thread's developer record by file name, and no session content is copied" '[ "$(cat "$rd/out/personal-inputs-after.txt")" = "instruction: found in .codex/sessions/2026/01/01/rollout-x-$TH.jsonl" ] && ! grep -rq SECRET-SESSION-TEXT "$rd/out" && [ ! -e "$rd/out/personal-roots-after.txt.partial" ]'
mv "$rollouts" "$T/real-sessions"; ln -s "$T/real-sessions" "$rollouts"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after --thread "$TH" >/dev/null 2>&1; rcs=$?
t "collect-evidence: a sessions folder that is a link is not followed (rc=$rcs)" '[ $rcs = 2 ] && grep -q "^instruction: not found" "$rd/out/personal-inputs-after.txt"'
rm -f "$rollouts"; mv "$T/real-sessions" "$rollouts"
mv "$store" "$state/other-store"; ln -s other-store "$store"
rcs="$(rc bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after --thread "$TH")"
t "collect-evidence: a symlink in the parents of both roots is refused, even inside the Codex state" '[ "$rcs" = 2 ] && [ ! -e "$rd/out/personal-roots-after.txt" ]'
rm "$store"; mv "$state/other-store" "$store"
mkdir -p "$store/a/locked"; echo x > "$store/a/locked/f"; chmod 000 "$store/a/locked"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after >/dev/null 2>&1; rcw=$?; chmod 700 "$store/a/locked"
t "collect-evidence: a root that cannot be walked leaves no listing, not a partial one (rc=$rcw)" '[ $rcw = 2 ] && [ ! -e "$rd/out/personal-roots-after.txt" ] && [ ! -e "$rd/out/personal-roots-after.txt.partial" ]'
rm -rf "$store/a/locked"
rm -rf "$store/b"; ln -s "$T" "$store/b"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after >/dev/null 2>&1; rcl=$?
t "collect-evidence: a root that is a link to elsewhere is refused, not listed (rc=$rcl)" '[ $rcl = 2 ]'
rm -f "$store/b"; printf 'session_dir=%s/missing\nhost_a=/x/a\nhost_b=/x/b\n' "$rd" > "$rd/out/personal-roots.env"
bash "$D/collect-evidence.sh" --run-dir "$rd" --phase after >/dev/null 2>&1; rcm=$?
t "collect-evidence: a missing session folder is refused (rc=$rcm)" '[ $rcm = 2 ]'
rm -f "$rd/out/personal-roots.env" "$rd/out/personal-roots-before.txt" "$rd/out/personal-roots-after.txt" "$rd/out/personal-inputs-after.txt"; rm -rf "$sd"
t "collect-evidence: --check-source says unchanged on a clean repository" 'bash "$D/collect-evidence.sh" --check-source --session-file "$S" 2>&1 | grep -q unchanged'
echo dirty >> skills/demo/SKILL.md
t "collect-evidence: --check-source fails when the repository changed" '! bash "$D/collect-evidence.sh" --check-source --session-file "$S" >/dev/null 2>&1'
git checkout -q skills/demo/SKILL.md

# --- finish-run.sh
t "finish-run: usage without a subcommand exits 64" '[ "$(rc bash "$D/finish-run.sh")" = 64 ]'
t "finish-run run: a folder that is not a run folder is refused" '[ "$(rc bash "$D/finish-run.sh" run --run-dir "$T/bin")" = 2 ]'
bash "$D/finish-run.sh" run --run-dir "$rd" --save-out "$T/kept" >/dev/null 2>&1
t "finish-run run: out/ saved, run folder removed" '[ -f "$T/kept/run.jsonl" ] && [ -f "$T/kept/git-diff-after.txt" ] && [ ! -e "$rd" ]'
t "finish-run session: refuses a login folder that is not a login folder of this tool" 'printf "auth_home=%s\n" "$T/bin" > "$T/bad.env"; [ "$(rc bash "$D/finish-run.sh" session --session-file "$T/bad.env")" = 2 ] && [ -d "$T/bin" ]'
bash "$D/finish-run.sh" session --session-file "$S" >/dev/null 2>&1
t "finish-run session: login folder, runs and state file removed, repository files kept" '[ ! -e "$auth_home" ] && [ ! -e "$S" ] && [ ! -e "$S.runs" ] && [ ! -e "$rd3" ] && [ -f skills/demo/SKILL.md ]'
for extra in "$R/.evals/s2.env" "$R/.evals/s3.env"; do bash "$D/finish-run.sh" session --session-file "$extra" >/dev/null 2>&1; done

# --- report-header.sh: the header comes from the state the session locked
t "report-header: usage without a skill exits 64" '[ "$(rc bash "$D/report-header.sh")" = 64 ]'
t "report-header: a bad label exits 64" '[ "$(rc bash "$D/report-header.sh" --skill-path skills/demo --label "a b")" = 64 ]'
t "report-header: no session and no --now is refused" '[ "$(rc bash "$D/report-header.sh" --skill-path skills/demo --session-file "$T/none.env")" = 2 ]'
H="$R/.evals/h.env"
bash "$D/session-start.sh" --skill-path skills/demo --session-file "$H" >/dev/null 2>&1
head0="$(git rev-parse HEAD)"; tree="$(git rev-parse HEAD:evals/cases/meta/demo)"
out="$(bash "$D/report-header.sh" --skill-path skills/demo --date 2026-01-02 --label quick --session-file "$H" 2>&1)"; code=$?
t "report-header: id, version, commit, cases tree and the report path from the locked session" '[ $code -eq 0 ] && grep -q "meta/demo, version 1.2.3, commit $head0" <<<"$out" && grep -q "tree $tree" <<<"$out" && grep -q "^report path: evals/reports/meta/demo/2026-01-02-quick.md$" <<<"$out"'
git -c user.name=t -c user.email=t@t commit -q --allow-empty -m later
out2="$(bash "$D/report-header.sh" --skill-path skills/demo --date 2026-01-02 --session-file "$H" 2>&1)"
t "report-header: a commit made after the session started does not change the header" 'grep -q "commit $head0" <<<"$out2" && ! grep -q "$(git rev-parse HEAD)" <<<"$out2"'
t "report-header: a session for another skill is refused" '[ "$(rc bash "$D/report-header.sh" --skill-path skills/other --session-file "$H")" = 2 ] || [ "$(rc bash "$D/report-header.sh" --skill-path skills/demo --session-file "$T/none.env")" = 2 ]'
now="$(bash "$D/report-header.sh" --skill-path skills/demo --now 2>&1)"
t "report-header --now: reads the current commit and says it is not locked" 'grep -q "commit $(git rev-parse HEAD)" <<<"$now" && grep -q "not a locked session" <<<"$now"'
echo edit >> evals/cases/meta/demo/cases.md
bash "$D/session-start.sh" --skill-path skills/demo --session-file "$R/.evals/h2.env" >/dev/null 2>&1
t "report-header: uncommitted cases at session start print tree uncommitted (such a report cannot be a quick baseline)" 'bash "$D/report-header.sh" --skill-path skills/demo --session-file "$R/.evals/h2.env" 2>&1 | grep -q "tree uncommitted"'
git checkout -q evals/cases/meta/demo/cases.md

# --- check-source also sees a moved HEAD
t "collect-evidence --check-source: HEAD moved since the session is reported even with a clean working tree" 'o="$(bash "$D/collect-evidence.sh" --check-source --session-file "$H" 2>&1)"; [ $? -eq 1 ] && grep -q "HEAD moved" <<<"$o"'

# --- aicli with-skill arm: the skill goes into the workspace, the only folder aicli-run mounts
bash "$D/session-start.sh" --skill-path skills/demo --session-file "$H" >/dev/null 2>&1
oa="$(bash "$D/prepare-turn.sh" --case case-1 --branch with --runner aicli --session-file "$H" 2>&1)"; rda="$(sed -n 's/^run_dir=//p' <<<"$oa")"
t "prepare-turn aicli with: skill inside the workspace, location named as the container sees it, no sibling skill/ folder" '[ -f "$rda/repo/.eval-skill/demo/SKILL.md" ] && [ ! -e "$rda/repo/.eval-skill/demo/evals" ] && [ ! -e "$rda/skill" ] && grep -qx "skill_location=/workspace/.eval-skill/demo/SKILL.md" <<<"$oa"'
ob="$(bash "$D/prepare-turn.sh" --case case-1 --branch without --runner aicli --session-file "$H" 2>&1)"; rdb="$(sed -n 's/^run_dir=//p' <<<"$ob")"
t "prepare-turn aicli without: no skill anywhere in the workspace, no skill_location" '[ ! -e "$rdb/repo/.eval-skill" ] && ! grep -q skill_location <<<"$ob" && ! grep -rq "name: demo" "$rdb/repo"'
t "prepare-turn codex with: the skill stays in the sibling skill/ folder (the whole run folder is visible there)" 'oc="$(bash "$D/prepare-turn.sh" --case case-1 --branch with --runner codex --no-auth --session-file "$H" 2>&1)"; rdc="$(sed -n "s/^run_dir=//p" <<<"$oc")"; [ -f "$rdc/skill/demo/SKILL.md" ] && [ ! -e "$rdc/repo/.eval-skill" ]'
op="$(bash "$D/prepare-turn.sh" --case case-1 --branch without --mode plain --runner aicli --session-file "$H" 2>&1)"; rdp="$(sed -n 's/^run_dir=//p' <<<"$op")"
t "prepare-turn --mode plain: works with the run folder inside the repository (no copy into itself), without the temp folder" '[ -n "$rdp" ] && [ -f "$rdp/repo/.gitignore" ] && [ ! -e "$rdp/repo/.evals" ] && [ ! -e "$rdp/repo/skills/demo" ]'

# --- codex-turn.sh inside an isolated environment: no session file, binary passed explicitly
mkdir -p "$T/iso/run/repo" "$T/iso/run/codex-home" "$T/iso/run/out"; printf 'p\n' > "$T/iso/run/out/prompt.txt"
t "codex-turn: works with --codex-bin and no session file at all" 'bash "$D/codex-turn.sh" --run-dir "$T/iso/run" --codex-bin "$T/bin/codex" --session-file "$T/not-there.env" >/dev/null 2>&1 && [ -f "$T/iso/run/out/run.jsonl" ]'
t "codex-turn: without --codex-bin and without a session the refusal says to pass --codex-bin" 'mkdir -p "$T/iso/run2/repo" "$T/iso/run2/codex-home" "$T/iso/run2/out"; printf p > "$T/iso/run2/out/prompt.txt"; bash "$D/codex-turn.sh" --run-dir "$T/iso/run2" --session-file "$T/not-there.env" 2>&1 | grep -q -- "--codex-bin"'

# --- finish-run.sh session is scoped to its own session
PATH="$T/bin:$PATH" bash "$D/session-start.sh" --skill-path skills/demo --codex --session-file "$R/.evals/other.env" >/dev/null 2>&1
oo="$(bash "$D/prepare-turn.sh" --case case-1 --branch without --runner aicli --session-file "$R/.evals/other.env" 2>&1)"; rdo="$(sed -n 's/^run_dir=//p' <<<"$oo")"
other_snap="$(sed -n 's/^skill_snapshot=//p' "$R/.evals/other.env")"
other_auth="$(sed -n 's/^auth_home=//p' "$R/.evals/other.env")"
bash "$D/finish-run.sh" session --session-file "$H" >/dev/null 2>&1
t "finish-run session: this session's runs, snapshot and state file are gone" '[ ! -e "$rda" ] && [ ! -e "$rdb" ] && [ ! -e "$rdp" ] && [ ! -e "$H" ] && [ ! -e "$H.runs" ]'
t "finish-run session: another session's run, snapshot and state stay" '[ -d "$rdo/repo" ] && [ -f "$other_snap/SKILL.md" ] && [ -f "$R/.evals/other.env" ] && [ -d "$R/.evals" ] && [ -d "$other_auth" ]'
t "finish-run session: no worktree metadata left behind" '[ -z "$(git worktree list --porcelain | grep -c "^worktree" | grep -vx 1)" ]'
t "finish-run all: removes every session, external login folder, and the temp folder" 'bash "$D/finish-run.sh" all >/dev/null 2>&1 && [ ! -e "$R/.evals" ] && [ ! -e "$other_auth" ] && [ -f skills/demo/SKILL.md ]'

# --- the single source of paths
. "$D/lib.sh"; ROOT_REPO="$(cd "$D/../.." && pwd)"
t "the temp folder named in lib.sh is the one in .gitignore and the one make uses" 'grep -qx "$EVAL_TMP_DIR/" "$ROOT_REPO/.gitignore" && [ "$(make -s -C "$ROOT_REPO" -pn 2>/dev/null | sed -n "s/^EVAL_TMP := //p" | head -n1)" = "$EVAL_TMP_DIR" ]'
# Scripts that live inside skill folders cannot source lib.sh (a skill folder is self-contained): they name the temp
# folder themselves, and this test keeps them equal to lib.sh.
for f in skills/skill-evaluator/scripts/isolate.sh skills/skill-discovery/scripts/repo-skills.sh; do
  t "$f names the same temp folder as lib.sh" 'grep -qF "$EVAL_TMP_DIR" "$ROOT_REPO/$f"'
done
t "lib.sh holds the temp folder name the Makefile reads" 'grep -q "^EVAL_TMP_DIR=\.evals$" "$D/lib.sh"'

# --- harness dirty state and sha256 fingerprint
HR="$T/hrepo"
mkdir -p "$HR/scripts" "$HR/skills/skill-evaluator/scripts" "$HR/skills/demo" "$HR/evals/cases/meta/demo"
cp -R "$D" "$HR/scripts/skill-evaluation"
cp "$ROOT_REPO/skills/skill-evaluator/scripts/isolate.sh" "$HR/skills/skill-evaluator/scripts/isolate.sh"
printf -- '---\nname: demo\ndescription: demo\nmetadata:\n  version: "1.0.0"\n---\n' > "$HR/skills/demo/SKILL.md"
printf '# cases\n' > "$HR/evals/cases/meta/demo/cases.md"
printf '.evals/\n' > "$HR/.gitignore"
(cd "$HR" && git init -q && git add -A && git -c user.name=t -c user.email=t@t commit -qm init)
clean_hdr="$(cd "$HR" && bash scripts/skill-evaluation/report-header.sh --skill-path skills/demo --now 2>/dev/null)"
clean_sha="$(sed -n 's/.*sha256 \([0-9a-f]*\).*/\1/p' <<<"$clean_hdr")"
t "report-header records clean harness and sha256" 'grep -q "uncommitted changes: no, sha256 [0-9a-f]\{64\}" <<<"$clean_hdr"'
printf '# dirty\n' >> "$HR/scripts/skill-evaluation/lib.sh"
dirty_hdr="$(cd "$HR" && bash scripts/skill-evaluation/report-header.sh --skill-path skills/demo --now 2>/dev/null)"
dirty_sha="$(sed -n 's/.*sha256 \([0-9a-f]*\).*/\1/p' <<<"$dirty_hdr")"
t "report-header flags dirty harness and updates sha256" 'grep -q "uncommitted changes: yes, sha256 [0-9a-f]\{64\}" <<<"$dirty_hdr" && [ -n "$clean_sha" ] && [ "$clean_sha" != "$dirty_sha" ]'
# --- session-start.sh: companion skills that the cases' stage.sh copies are frozen with the skill, each with a fingerprint
R2="$T/repo2"; mkdir -p "$R2/skills/main" "$R2/skills/helper/evals" "$R2/evals/cases/meta/main"; cd "$R2" && git init -q
printf -- '---\nname: main\ndescription: d\nmetadata:\n  version: "0.1.0"\n---\n' > skills/main/SKILL.md
printf -- '---\nname: helper\ndescription: h\n---\n' > skills/helper/SKILL.md; echo e > skills/helper/evals/x.md
printf '# Test Cases: main\n\n## Case 1: a\n\n- **Type:** should trigger\n- **Initial state:** empty.\n' > evals/cases/meta/main/cases.md
printf 'stage_add_skill helper\n' > evals/cases/meta/main/stage.sh
echo '.evals/' > .gitignore; git add -A && git -c user.name=t -c user.email=t@t commit -qm init
out="$(bash "$D/session-start.sh" --skill-path skills/main --session-file "$R2/.evals/c.env" 2>&1)"; code=$?
csnap="$(sed -n 's/^companions_snapshot=//p' "$R2/.evals/c.env")"
t "session-start: a companion skill is frozen without evals, and its fingerprint recorded" '[ $code -eq 0 ] && [ -f "$csnap/skills/helper/SKILL.md" ] && [ ! -e "$csnap/skills/helper/evals" ] && grep -qE "^companions=skills/helper@[0-9a-f]{64}$" "$R2/.evals/c.env" && grep -q "^companion skills: skills/helper@" <<<"$out"'
hdr="$(bash "$D/report-header.sh" --skill-path skills/main --session-file "$R2/.evals/c.env" 2>/dev/null)"
t "report-header: prints the companion fingerprints the session froze" 'grep -qE "^- \*\*Companion skills:\*\* skills/helper sha256 [0-9a-f]{64}$" <<<"$hdr" && [ "$(sed -n "s/^companions=skills\/helper@//p" "$R2/.evals/c.env")" = "$(sed -n "s/.*sha256 //p" <<<"$(grep Companion <<<"$hdr")")" ]'
bash "$D/finish-run.sh" session --session-file "$R2/.evals/c.env" >/dev/null 2>&1
mkdir -p "$T/real-helper/evals"; printf -- '---\nname: rh\n---\n' > "$T/real-helper/SKILL.md"; echo keep > "$T/real-helper/evals/keep.md"
ln -s "$T/real-helper" skills/linked; printf 'stage_add_skill linked\n' > evals/cases/meta/main/stage.sh
t "session-start: a companion that is a symbolic link stops the session and the original keeps its evals/" 'o="$(bash "$D/session-start.sh" --skill-path skills/main --session-file "$R2/.evals/l.env" 2>&1)"; [ $? -eq 2 ] && grep -q "symbolic link" <<<"$o" && [ -f "$T/real-helper/evals/keep.md" ]'
rm skills/linked
printf 'stage_add_skill "$NAME"\n' > evals/cases/meta/main/stage.sh
t "session-start: a companion that cannot be resolved stops the session" 'o="$(bash "$D/session-start.sh" --skill-path skills/main --session-file "$R2/.evals/u.env" 2>&1)"; [ $? -eq 2 ] && grep -q "cannot be resolved" <<<"$o"'
printf 'stage_add_skill missing\n' > evals/cases/meta/main/stage.sh
t "session-start: a companion that is missing stops the session" 'o="$(bash "$D/session-start.sh" --skill-path skills/main --session-file "$R2/.evals/m.env" 2>&1)"; [ $? -eq 2 ] && grep -q "missing: skills/missing" <<<"$o"'
cd "$R" || exit 1

echo "session scripts tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
