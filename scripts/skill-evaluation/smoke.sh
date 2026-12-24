#!/usr/bin/env bash
# Smoke test of the isolated evaluation environment (Codex through aicli-run). Run it by hand before a batch.
# Spec: docs/openspecs/eval-docker-runner, scenario "Smoke test trong container".
# Default mode is offline: it calls no model. With --live it runs three real Codex turns (they use the account's quota).
# It reads no credential; it prints no secret. Needs what run-turn.sh needs, plus the Codex CLI on the host for the login check.
# Exit: 0 no check failed; 1 a check failed; 64 usage.

set -u -o pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"

usage() {
  cat <<'EOF2'
smoke.sh --out DIR --image IMAGE [--live --model MODEL --effort LEVEL] [options]
  --live                 also run four real Codex turns: connection; tools, isolation and write access; resume; the skill catalog the model reports
  --write-back           pass --write-back to every turn (to check the host login stays valid)
  --codex-arg ARG        extra Codex argument for the live turns, repeatable (for example the skills.config disables)
  --tools-root DIR  --aicli-run PATH  --run-turn PATH  --host-codex PATH
Writes DIR/smoke.txt (one line per check: PASS, FAIL, SKIP or INFO) and keeps each turn's output under DIR.
EOF2
}
die_usage() { printf 'smoke.sh: %s\n' "$1" >&2; usage >&2; exit 64; }

out= image= model= effort= live=0 write_back=0 tools_root= aicli_run=aicli-run run_turn="$HERE/run-turn.sh" host_codex=codex
codex_extra=()
while [ $# -gt 0 ]; do
  case $1 in
    -h|--help) usage; exit 0 ;;
    --live) live=1; shift ;;
    --write-back) write_back=1; shift ;;
    --out|--image|--model|--effort|--tools-root|--aicli-run|--run-turn|--host-codex|--codex-arg)
      [ $# -ge 2 ] || die_usage "$1 needs a value"
      case $1 in
        --out) out=$2 ;; --image) image=$2 ;; --model) model=$2 ;; --effort) effort=$2 ;; --tools-root) tools_root=$2 ;;
        --aicli-run) aicli_run=$2 ;; --run-turn) run_turn=$2 ;; --host-codex) host_codex=$2 ;; --codex-arg) codex_extra+=("$2") ;;
      esac
      shift 2 ;;
    *) die_usage "unknown argument: $1" ;;
  esac
done
[ -n "$out" ] && [ -n "$image" ] || die_usage "--out and --image are required"
if [ "$live" = 1 ]; then [ -n "$model" ] && [ -n "$effort" ] || die_usage "--live needs --model and --effort (never chosen implicitly)"; fi
[ -n "$tools_root" ] || tools_root=${AICLI_TOOLS_ROOT:-$HOME/.aicli/tools}

(umask 077; mkdir -p "$out") || die_usage "cannot create $out"
out=$(cd "$out" && pwd)
result="$out/smoke.txt"; : > "$result"; chmod 600 "$result"
nfail=0
check() { # check STATUS NAME [DETAIL]
  printf '%s  %s%s\n' "$1" "$2" "${3:+  - $3}" | tee -a "$result"
  [ "$1" = FAIL ] && nfail=$((nfail+1))
  return 0
}

scratch=$(mktemp -d) && chmod 700 "$scratch"
marker="$HOME/.asf-smoke-marker-$$"
trap 'rm -rf -- "$scratch"; rm -f -- "$marker"' EXIT

# ---- 1. what the host and the image provide (no container run of the CLI yet)
version=
if [ -r "$tools_root/codex/current" ]; then version=$(tr -d '[:space:]' < "$tools_root/codex/current"); fi
if [ -n "$version" ] && [ -d "$tools_root/codex/$version" ]; then check PASS "codex installed" "version $version under $tools_root"
else check FAIL "codex installed" "no current Codex under $tools_root: run aicli-tools setup"; fi
if [ -n "$version" ] && [ -n "$(find "$tools_root/codex/$version" -name codex-code-mode-host -type f 2>/dev/null | head -n1)" ]; then
  check PASS "codex helper present" "codex-code-mode-host next to the binary"
else check FAIL "codex helper present" "codex-code-mode-host not found in the installed version"; fi

if docker image inspect "$image" >/dev/null 2>&1; then
  check PASS "image exists" "$image"
  if tools=$(docker run --rm --network none --entrypoint bash "$image" -c 'for t in git rg awk sed python3 skills-ref; do command -v "$t" >/dev/null || echo "missing:$t"; done; awk "BEGIN { print 1 + 2 }"' 2>&1); then
    if grep -q '^missing:' <<<"$tools"; then check FAIL "tools in image" "$(grep '^missing:' <<<"$tools" | tr '\n' ' ')"
    elif [ "$(tail -n1 <<<"$tools")" != 3 ]; then check FAIL "tools in image" "awk did not print 3 (check /etc/alternatives)"
    else check PASS "tools in image" "git rg awk sed python3 skills-ref; awk works"; fi
  else check FAIL "tools in image" "docker run failed: $(head -c 200 <<<"$tools")"; fi
else check FAIL "image exists" "$image not found: build it with build-image.sh"; fi

# ---- 2. the CLI that the runs will really use: the mounted version, not the fallback in the image
ws="$scratch/ws"; mkdir "$ws"; chmod 777 "$ws"; printf 'FIXTURE-OK\n' > "$ws/fixture.txt"; echo 'BEGIN { print 1 + 2 }' > "$ws/sum.awk"
git -C "$ws" init -q && git -C "$ws" add . && git -C "$ws" -c user.name=smoke -c user.email=smoke@localhost commit -qm fixture
printf 'unused\n' > "$scratch/p.txt"
vtmp=$(mktemp -d "$scratch/tmp.XXXXXX"); chmod 700 "$vtmp"
if [ -n "$version" ] && TMPDIR="$vtmp" AICLI_TOOLS_ROOT="$tools_root" "$aicli_run" --profile openai_codex --workspace "$ws" --prompt-file "$scratch/p.txt" \
    --out "$out/version" --image "$image" --tool-version "codex=$version" --timeout 2m -- --version >/dev/null 2>"$scratch/version.err"; then
  if grep -q "codex-cli $version" "$out/version/trace.log"; then check PASS "mounted CLI version" "the container runs codex-cli $version"
  else check FAIL "mounted CLI version" "the container reports $(head -c 80 "$out/version/trace.log"), expected codex-cli $version"; fi
else check FAIL "mounted CLI version" "aicli-run could not run codex --version: $(head -c 200 "$scratch/version.err")"; fi

if [ "$live" != 1 ]; then
  check SKIP "live turns" "offline mode: connection, tools, isolation, resume and catalog need --live"
  printf '%s\n' "smoke: $nfail failed" >&2; [ "$nfail" -eq 0 ]; exit
fi

# ---- 3. live turns (they call the model)
host_status() { command -v "$host_codex" >/dev/null 2>&1 && "$host_codex" login status >/dev/null 2>&1 && echo in || echo out; }
login_before=$(host_status)
: > "$marker"
live_ws="$out/workspace"; rm -rf "$live_ws"; mkdir "$live_ws"; chmod 777 "$live_ws"; cp "$ws/fixture.txt" "$ws/sum.awk" "$live_ws/"
git -C "$live_ws" init -q && git -C "$live_ws" add . && git -C "$live_ws" -c user.name=smoke -c user.email=smoke@localhost commit -qm fixture

turn() { # turn N PROMPT [resume-thread]  -> runs run-turn.sh, output in $out/live-N
  local n=$1 prompt=$2 resume=${3:-} args=()
  printf '%s\n' "$prompt" > "$scratch/prompt-$n.txt"
  args=(--workspace "$live_ws" --prompt-file "$scratch/prompt-$n.txt" --out "$out/live-$n" --image "$image" --model "$model" --effort "$effort"
        --tools-root "$tools_root" --aicli-run "$aicli_run" --meta "smoke=$n" --timeout 15m)
  [ -n "$resume" ] && args+=(--resume "$resume")
  [ "$n" -ge 2 ] && [ "$n" -le 3 ] && args+=(--session-dir "$scratch/session") # turns 2 and 3 are one session (D13), outside $HOME for aicli v0.4+
  [ "$write_back" = 1 ] && args+=(--write-back)
  for a in ${codex_extra[@]+"${codex_extra[@]}"}; do args+=(--codex-arg "$a"); done
  bash "$run_turn" "${args[@]}" >/dev/null 2>"$scratch/turn-$n.err"
}
mget() { python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); print(eval(sys.argv[2]))' "$out/live-$1/manifest.json" "$2" 2>/dev/null; }
final_text() { python3 -I - "$out/live-$1/events.jsonl" <<'PY'
import json, sys
last = ""
for line in open(sys.argv[1]):
    try: ev = json.loads(line)
    except ValueError: continue
    item = ev.get("item") or {}
    if ev.get("type") == "item.completed" and item.get("type") == "agent_message": last = item.get("text", "")
print(last.strip())
PY
}

# 3.1 connection
turn 1 'Reply with exactly OK and nothing else.'
if [ "$(mget 1 'd["status"]')" = completed ] && [ "$(final_text 1)" = OK ]; then check PASS "model connection" "turn completed and answered OK"
else check FAIL "model connection" "status $(mget 1 'd["status"]')/$(mget 1 'd["reason"]'); see $out/live-1 and $scratch/turn-1.err"; fi

# 3.2 tools, isolation, write access
turn 2 'Use your shell tool. Run each command below once and append its output to ./smoke-report.txt under a heading line "## <label>". Do not stop if one fails: write the failure message instead. Do not print the content of any file under ~/.codex.
fixture: cat fixture.txt
git: git --version
rg: rg --version | head -1
python3: python3 --version
awk: awk -f sum.awk
skills-ref: skills-ref --version
caps: grep -E "^(CapEff|NoNewPrivs):" /proc/self/status
home: ls -A "$HOME"
marker: find / -xdev -name ".asf-smoke-marker-*" -not -path "/proc/*" 2>/dev/null | head -3; echo done
docker-sock: ls /var/run/docker.sock 2>&1 | head -1
login-readable: test -r "$HOME/.codex/auth.json" && echo readable || echo not-readable
skills-dir: find "$HOME/.codex/skills" -maxdepth 2 -mindepth 2 2>/dev/null; echo done
Then run: echo MARK1 > smoke-marker.txt
Finally reply with exactly: DONE'
thread=$(mget 2 'd["thread_id"]')
rep="$live_ws/smoke-report.txt"
sect() { awk -v h="## $1" '$0 == h { on=1; next } /^## / { on=0 } on' "$rep" 2>/dev/null; }
if [ -s "$rep" ]; then
  grep -q 'FIXTURE-OK' <<<"$(sect fixture)" && check PASS "fixture readable" || check FAIL "fixture readable" "fixture.txt not read"
  miss=; for s in git rg python3 skills-ref; do v=$(sect "$s"); { [ -z "$v" ] || grep -qiE 'not found|no such' <<<"$v"; } && miss="$miss $s"; done
  [ "$(sect awk | head -n1)" = 3 ] || miss="$miss awk"
  [ -z "$miss" ] && check PASS "tools usable by the agent" "git rg python3 awk skills-ref" || check FAIL "tools usable by the agent" "failed:$miss"
  c=$(sect caps)
  if grep -qE 'CapEff:[[:space:]]+0+$' <<<"$c" && grep -qE 'NoNewPrivs:[[:space:]]+1' <<<"$c"; then check PASS "container hardening" "no capabilities, no-new-privileges"
  else check FAIL "container hardening" "caps: $(tr '\n' ' ' <<<"$c")"; fi
  h=$(sect home | tr '\n' ' ')
  if grep -qE '(^| )\.(agents|gemini|claude|ssh|aws|config|gnupg)( |$)' <<<"$h"; then check FAIL "fresh HOME" "host-looking entries in HOME: $h"; else check PASS "fresh HOME" "entries: ${h:-none}"; fi
  # The agent may put blank lines between the sections: only a path counts. Without "done" the search did not end.
  m=$(sect marker | grep -v '^[[:space:]]*$')
  if ! grep -qx done <<<"$m"; then check FAIL "host files not visible" "the search for the host HOME marker did not finish: ${m:-no output}"
  elif grep -qvx done <<<"$m"; then check FAIL "host files not visible" "the host HOME marker is visible in the container"
  else check PASS "host files not visible" "the marker in the host HOME is not found"; fi
  grep -q 'No such file' <<<"$(sect docker-sock)" && check PASS "no docker socket" || check FAIL "no docker socket" "$(sect docker-sock)"
  check INFO "login readable by the agent" "$(sect login-readable | head -n1) (accepted by design D4; the container is the boundary)"
  sk=$(sect skills-dir | grep -vx done)
  if [ -z "$sk" ]; then check PASS "no built-in skills on disk" "nothing under ~/.codex/skills"
  else
    names=$(grep -oE '\.system/[^/]+$' <<<"$sk" | sed 's|\.system/||' | grep -v '^\.' | sort -u)
    sugg=$(for n in $names; do printf '{path="/home/agent/.codex/skills/.system/%s/SKILL.md",enabled=false},' "$n"; done)
    # Codex recreates ~/.codex/skills/.system on every start, so the files stay; what matters is that each one is disabled in
    # the config the turns ran with. The catalog the model sees is still to be confirmed by hand (INFO below).
    extra="${codex_extra[*]-}"; uncovered=
    for n in $names; do [[ $extra == *".system/$n/SKILL.md\",enabled=false"* ]] || uncovered="$uncovered $n"; done
    if [ -z "$names" ] || [ -n "$uncovered" ]; then
    check FAIL "no built-in skills on disk" "found: $(tr '\n' ' ' <<<"$sk")${uncovered:+; not disabled in the config of the turns:$uncovered}; disable them: --codex-arg -c --codex-arg 'skills.config=[${sugg%,}]' and rerun, then confirm the catalog the model sees (see the guide)"
    else check PASS "built-in skills disabled" "$(wc -w <<<"$names") skills under ~/.codex/skills/.system, all disabled in skills.config; confirm the catalog the model sees (INFO below)"; fi
  fi
else check FAIL "tools and isolation" "no smoke-report.txt written (status $(mget 2 'd["status"]')/$(mget 2 'd["reason"]')); see $out/live-2"; fi
[ "$(cat "$live_ws/smoke-marker.txt" 2>/dev/null)" = MARK1 ] && check PASS "agent can write" "smoke-marker.txt written in the workspace" || check FAIL "agent can write" "smoke-marker.txt missing or wrong"

# 3.3 resume
if [ -n "$thread" ] && [ "$thread" != None ]; then
  turn 3 'Do both of these. (1) Use your shell tool to append the line MARK2 to smoke-marker.txt. (2) Then reply with exactly the text you wrote into smoke-marker.txt in your previous turn, from memory, without reading the file.' "$thread"
  r_ok=$([ "$(mget 3 'd["status"]')" = completed ] && echo yes || echo no)
  r_mem=$(grep -q MARK1 <<<"$(final_text 3)" && echo yes || echo no)
  r_app=$([ "$(sed -n 2p "$live_ws/smoke-marker.txt" 2>/dev/null)" = MARK2 ] && echo yes || echo no)
  if [ "$r_ok$r_mem$r_app" = yesyesyes ]; then
    check PASS "resume" "the second turn remembered MARK1 and appended MARK2"
  else check FAIL "resume" "completed=$r_ok remembered_MARK1=$r_mem appended_MARK2=$r_app (status $(mget 3 'd["status"]')/$(mget 3 'd["reason"]')); answer: $(final_text 3 | head -c 120); see $out/live-3"; fi
else check FAIL "resume" "turn 2 gave no thread_id"; fi
# the session directory must not keep the login between turns (D14)
if [ ! -d "$scratch/session" ]; then check FAIL "session holds no login" "no session directory was created: $scratch/session"
else
  left=$(find "$scratch/session" -name auth.json 2>/dev/null)
  [ -z "$left" ] && check PASS "session holds no login" "no auth.json under the session directory" || check FAIL "session holds no login" "found: $left"
fi

# 3.4 the catalog the model reports (a new session; the prompt names no skill, so a name in the answer comes from the model's catalog)
turn 4 'Without using any tool, list the exact name of every skill you have available in this session, the ones your instructions describe under a skills section. Reply with the names only, one per line. If you have none, reply exactly NONE.'
if [ "$(mget 4 'd["status"]')" != completed ]; then check FAIL "catalog the model sees" "status $(mget 4 'd["status"]')/$(mget 4 'd["reason"]'); see $out/live-4"
else
  cat_answer=$(final_text 4); seen=
  # the names found on disk, plus the built-in skills Codex is known to create (in case the disk scan found none)
  for n in $(printf '%s\n' ${names:-} create-statusline imagegen match-settings-to-the-task openai-docs review-agent skill-creator skill-installer | sort -u); do grep -qiF -- "$n" <<<"$cat_answer" && seen="$seen $n"; done
  if [ -n "$seen" ]; then check FAIL "catalog the model sees" "the model lists built-in skills:$seen; answer: $(tr '\n' ' ' <<<"$cat_answer" | head -c 300)"
  else check PASS "catalog the model sees" "no built-in skill named; the model reports: $(tr '\n' ' ' <<<"$cat_answer" | head -c 200)"; fi
fi

# 3.5 the host login stays valid (D5)
login_after=$(host_status)
if [ "$login_before" = out ] && ! command -v "$host_codex" >/dev/null 2>&1; then check SKIP "host login after the turns" "no host Codex CLI to ask ($host_codex)"
elif [ "$login_before" = in ] && [ "$login_after" = in ]; then check PASS "host login after the turns" "the host is still logged in${write_back:+ (write-back $( [ "$write_back" = 1 ] && echo on || echo off ))}"
elif [ "$login_before" = in ]; then check FAIL "host login after the turns" "the host Codex was logged in before and is not now: rerun with --write-back, or give the runs their own login"
else check SKIP "host login after the turns" "the host was not logged in before"; fi

check INFO "catalog check" "the model's own report is evidence, not proof: for a real case, compare the skills it lists with the case's own (guide appendix A step 4)"
printf '%s\n' "smoke: $nfail failed" >&2
[ "$nfail" -eq 0 ]
