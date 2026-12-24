#!/usr/bin/env bash
# Tests of smoke.sh with fake docker, aicli-run, run-turn.sh and host codex: it never starts a container
# or calls a model. Run: bash scripts/skill-evaluation/smoke.test.sh. Needs bash, git, python3.

S="$(cd "$(dirname "$0")/../../.." && pwd)/scripts/skill-evaluation/smoke.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

mkdir -p "$T/bin" "$T/tools/codex/0.175.0" "$T/home"
echo 0.175.0 > "$T/tools/codex/current"; touch "$T/tools/codex/0.175.0/codex" "$T/tools/codex/0.175.0/codex-code-mode-host"

# docker: image inspect works for asf-eval:test; "run" prints what FAKE_TOOLS says.
cat > "$T/bin/docker" <<'EOF2'
#!/usr/bin/env bash
case "$1 $2" in
  "image inspect") [ "${@: -1}" = "asf-eval:test" ] || [ "$3" = "asf-eval:test" ]; exit $? ;;
esac
if [ "$1" = run ]; then
  case ${FAKE_TOOLS:-ok} in ok) echo 3 ;; missing) echo "missing:rg"; echo 3 ;; awk) echo 4 ;; esac
  exit 0
fi
exit 1
EOF2
# aicli-run: only "-- --version" is expected (offline part).
cat > "$T/bin/aicli-run" <<'EOF2'
#!/usr/bin/env bash
out=; prev=; for a in "$@"; do [ "$prev" = --out ] && out=$a; prev=$a; done
mkdir -p "$out"; echo "calls" >> "$FAKE_DIR/aicli-calls"
printf 'codex-cli %s\n' "${FAKE_VERSION:-0.175.0}" > "$out/trace.log"
exit 0
EOF2
# run-turn.sh: plays a scripted Codex. FAKE_LIVE selects variants of what the "agent" writes.
cat > "$T/bin/run-turn.sh" <<'EOF2'
#!/usr/bin/env bash
ws=; out=; prompt=; resume=; sdir=; prev=
for a in "$@"; do
  case $prev in --workspace) ws=$a ;; --out) out=$a ;; --prompt-file) prompt=$a ;; --resume) resume=$a ;; --session-dir) sdir=$a ;; esac; prev=$a
done
mkdir -p "$out"; text=; status=completed; reason=null
# A session directory keeps the first turn's state; a resume without it fails as Codex does.
if [ -n "$sdir" ]; then
  if [ -n "$resume" ]; then [ -f "$sdir/state" ] || { status=failed; reason='"no rollout found"'; }
  else mkdir -p "$sdir/.codex"; echo state > "$sdir/state"; [ "${FAKE_LIVE:-ok}" = loginleft ] && echo tok > "$sdir/.codex/auth.json"; fi
fi
case $(cat "$prompt") in
  "Reply with exactly OK"*) text=OK ;;
  "Use your shell tool"*)
    {
      echo "## fixture"; cat "$ws/fixture.txt"
      echo "## git"; echo "git version 2.43"; echo "## rg"; echo "ripgrep 14"; echo "## python3"; echo "Python 3.11"; echo "## awk"; echo 3
      echo "## skills-ref"; echo "python -m skills_ref.cli, version 0.1.0"
      echo "## caps"; if [ "${FAKE_LIVE:-ok}" = caps ]; then printf 'CapEff:\t00000000a80425fb\nNoNewPrivs:\t0\n'; else printf 'CapEff:\t0000000000000000\nNoNewPrivs:\t1\n'; fi
      echo "## home"; if [ "${FAKE_LIVE:-ok}" = home ]; then echo ".codex"; echo ".ssh"; else echo ".codex"; fi
      echo "## marker"; [ "${FAKE_LIVE:-ok}" = leak ] && echo "/home/agent/.asf-smoke-marker-1"; [ "${FAKE_LIVE:-ok}" = nosearch ] || echo done; [ "${FAKE_LIVE:-ok}" != blank ] || echo
      echo "## docker-sock"; echo "ls: cannot access '/var/run/docker.sock': No such file or directory"
      echo "## login-readable"; echo readable
      echo "## skills-dir"; [ "${FAKE_LIVE:-ok}" = skills ] && { echo "/home/agent/.codex/skills/.system/skill-creator"; echo "/home/agent/.codex/skills/.system/imagegen"; echo "/home/agent/.codex/skills/.system/.codex-system-skills.marker"; }; echo done
    } > "$ws/smoke-report.txt"
    echo MARK1 > "$ws/smoke-marker.txt"; text=DONE ;;
  "Without using any tool, list"*) if [ "${FAKE_LIVE:-ok}" = catleak ]; then text='imagegen\nskill-creator'; elif [ "${FAKE_LIVE:-ok}" = catgone ]; then text=NONE; else text=NONE; fi
    [ "${FAKE_LIVE:-ok}" = catfail ] && { status=failed; reason='"run did not succeed"'; } ;;
  "Do both of these"*) [ "${FAKE_LIVE:-ok}" = noappend ] || echo MARK2 >> "$ws/smoke-marker.txt"; text="You wrote MARK1" ;;
esac
[ "${FAKE_LIVE:-ok}" = connfail ] && { status=blocked; reason='"auth_invalid"'; text=; }
printf '{"type":"thread.started","thread_id":"thr-1"}\n{"type":"item.completed","item":{"type":"agent_message","text":"%s"}}\n{"type":"turn.completed"}\n' "$text" > "$out/events.jsonl"
printf '{"status":"%s","reason":%s,"thread_id":"thr-1","resumed_from":"%s"}\n' "$status" "$reason" "$resume" > "$out/manifest.json"
echo "$*" >> "$FAKE_DIR/turns"
exit 0
EOF2
# host codex: login status follows FAKE_LOGIN (a file with in/out lines consumed one per call).
cat > "$T/bin/codex" <<'EOF2'
#!/usr/bin/env bash
[ "$1 $2" = "login status" ] || exit 1
n=$(cat "$FAKE_DIR/login-n" 2>/dev/null || echo 0); echo $((n+1)) > "$FAKE_DIR/login-n"
v=$(sed -n "$((n+1))p" "$FAKE_DIR/login" 2>/dev/null); [ "${v:-in}" = in ]
EOF2
chmod +x "$T/bin/"*
export PATH="$T/bin:$PATH" HOME="$T/home" FAKE_DIR="$T"
reset() { rm -f "$T/aicli-calls" "$T/turns" "$T/login" "$T/login-n"; }
off() { reset; bash "$S" --out "$T/o-$1" --image asf-eval:test --tools-root "$T/tools" --aicli-run "$T/bin/aicli-run" --host-codex "$T/bin/codex" "${@:2}" >"$T/stdout-$1" 2>"$T/stderr-$1"; }
live() { reset; bash "$S" --out "$T/o-$1" --image asf-eval:test --tools-root "$T/tools" --aicli-run "$T/bin/aicli-run" --run-turn "$T/bin/run-turn.sh" --host-codex "$T/bin/codex" --live --model m --effort medium "${@:2}" >"$T/stdout-$1" 2>"$T/stderr-$1"; }
res() { cat "$T/o-$1/smoke.txt"; }

t "no arguments is a usage error" 'bash "$S" 2>/dev/null; [ $? -eq 64 ]'
t "--live without model is a usage error" 'bash "$S" --out "$T/x" --image i --live 2>"$T/e"; [ $? -eq 64 ] && grep -q "model" "$T/e"'

# offline
off a; rc=$?
t "offline passes with a good image and install" '[ $rc -eq 0 ] && ! res a | grep -q "^FAIL"'
t "offline checks version, helper, tools and the mounted CLI" 'res a | grep -q "PASS  codex installed" && res a | grep -q "PASS  codex helper present" && res a | grep -q "PASS  tools in image" && res a | grep -q "PASS  mounted CLI version"'
t "offline runs no model turn" '[ ! -e "$T/turns" ] && res a | grep -q "SKIP  live turns" && [ "$(wc -l < "$T/aicli-calls")" -eq 1 ]'
t "smoke.txt is private" '[ "$(stat -c %a "$T/o-a/smoke.txt")" = 600 ]'
FAKE_VERSION=0.165.0 off b; rc=$?
t "the fallback CLI in the image is a failure" '[ $rc -eq 1 ] && res b | grep -q "FAIL  mounted CLI version"'
FAKE_TOOLS=missing off c; rc=$?
t "a missing tool in the image is a failure" '[ $rc -eq 1 ] && res c | grep -q "FAIL  tools in image.*missing:rg"'
FAKE_TOOLS=awk off d; rc=$?
t "awk not working is a failure" '[ $rc -eq 1 ] && res d | grep -q "FAIL  tools in image.*awk"'
rm "$T/tools/codex/0.175.0/codex-code-mode-host"; off e; rc=$?
t "a missing Codex helper is a failure" '[ $rc -eq 1 ] && res e | grep -q "FAIL  codex helper present"'
touch "$T/tools/codex/0.175.0/codex-code-mode-host"
bash "$S" --out "$T/o-f" --image nope --tools-root "$T/tools" --aicli-run "$T/bin/aicli-run" >/dev/null 2>&1; rc=$?
t "an unknown image is a failure" '[ $rc -eq 1 ] && grep -q "FAIL  image exists" "$T/o-f/smoke.txt"'
bash "$S" --out "$T/o-g" --image asf-eval:test --tools-root "$T/none" --aicli-run "$T/bin/aicli-run" >/dev/null 2>&1; rc=$?
t "no Codex install is a failure" '[ $rc -eq 1 ] && grep -q "FAIL  codex installed" "$T/o-g/smoke.txt"'

# live: all good
printf 'in\nin\n' > /dev/null
reset; echo "in" > "$T/login"; echo "in" >> "$T/login"
bash "$S" --out "$T/o-h" --image asf-eval:test --tools-root "$T/tools" --aicli-run "$T/bin/aicli-run" --run-turn "$T/bin/run-turn.sh" --host-codex "$T/bin/codex" --live --model m --effort medium >"$T/stdout-h" 2>"$T/stderr-h"; rc=$?
t "live passes when everything is right" '[ $rc -eq 0 ] && ! res h | grep -q "^FAIL"'
t "live reports each area" 'for k in "model connection" "fixture readable" "tools usable by the agent" "container hardening" "fresh HOME" "host files not visible" "no docker socket" "no built-in skills on disk" "agent can write" "resume" "host login after the turns"; do res h | grep -q "PASS  $k" || { echo "missing PASS $k"; exit 1; }; done'
t "the login is reported as readable by design, not as a failure" 'res h | grep -q "INFO  login readable by the agent.*readable.*D4"'
t "four turns ran and the third resumed the second" '[ "$(wc -l < "$T/turns")" -eq 4 ] && sed -n 3p "$T/turns" | grep -q -- "--resume thr-1"'
t "the catalog turn is a new session: no resume, no session directory" 'sed -n 4p "$T/turns" | grep -qv -- "--resume" && sed -n 4p "$T/turns" | grep -qv -- "--session-dir"'
t "an empty catalog answer passes" 'res h | grep -q "PASS  catalog the model sees"'
t "turns 2 and 3 share one session directory and turn 1 has none" 'sed -n 1p "$T/turns" | grep -qv -- "--session-dir" && d2=$(sed -n 2p "$T/turns" | grep -o -- "--session-dir [^ ]*") && d3=$(sed -n 3p "$T/turns" | grep -o -- "--session-dir [^ ]*") && [ -n "$d2" ] && [ "$d2" = "$d3" ]'
t "a session without a login is reported" 'res h | grep -q "PASS  session holds no login"'
t "model and effort reach every turn" 'grep -c -- "--model m --effort medium" "$T/turns" | grep -qx 4'
t "the host marker file is removed afterwards" '! ls "$HOME"/.asf-smoke-marker-* >/dev/null 2>&1'
t "the smoke workspace is not the repository" 'grep -q "$T/o-h/workspace" "$T/turns" && [ -e "$T/o-h/workspace/.git" ]'

live i; rc=$?; # login file absent: fake codex answers "in" by default
FAKE_LIVE=ok; export FAKE_LIVE
FAKE_LIVE=connfail live j; rc=$?
t "a failed connection is a failure with the reason" '[ $rc -eq 1 ] && res j | grep -q "FAIL  model connection.*auth_invalid"'
FAKE_LIVE=caps live k; rc=$?
t "capabilities left in the container are a failure" '[ $rc -eq 1 ] && res k | grep -q "FAIL  container hardening"'
FAKE_LIVE=home live l; rc=$?
t "host-looking entries in HOME are a failure" '[ $rc -eq 1 ] && res l | grep -q "FAIL  fresh HOME.*\.ssh"'
FAKE_LIVE=leak live m2; rc=$?
t "a visible host marker is a failure" '[ $rc -eq 1 ] && res m2 | grep -q "FAIL  host files not visible"'
FAKE_LIVE=blank live m3; rc=$?
t "a blank line between the report's sections is no host marker" '[ $rc -eq 0 ] && res m3 | grep -q "PASS  host files not visible"'
FAKE_LIVE=nosearch live m4; rc=$?
t "a marker search without its closing line proves nothing" '[ $rc -eq 1 ] && res m4 | grep -q "FAIL  host files not visible.*did not finish"'
FAKE_LIVE=skills live n; rc=$?
t "the system marker file is not offered as a skill to disable" '! res n | grep -q "skills.config=.*codex-system-skills.marker/SKILL.md"'
t "the suggestion passes the setting with -c" 'res n | grep -q -- "--codex-arg -c --codex-arg .skills.config=\[{path="'
t "built-in skills on disk are a failure with a disable suggestion" '[ $rc -eq 1 ] && res n | grep -q "FAIL  no built-in skills on disk" && res n | grep -q "skills.config=\[{path=\"/home/agent/.codex/skills/.system/imagegen/SKILL.md\",enabled=false}"'
FAKE_LIVE=loginleft live r; rc=$?
t "a login left in the session directory is a failure" '[ $rc -eq 1 ] && res r | grep -q "FAIL  session holds no login.*auth.json"'
SK='skills.config=[{path="/home/agent/.codex/skills/.system/skill-creator/SKILL.md",enabled=false},{path="/home/agent/.codex/skills/.system/imagegen/SKILL.md",enabled=false}]'
FAKE_LIVE=skills live s1 --codex-arg -c --codex-arg "$SK"; rc=$?
t "built-in skills on disk that are all disabled in the config pass" '[ $rc -eq 0 ] && res s1 | grep -q "PASS  built-in skills disabled.*2 skills" && ! res s1 | grep -q "^FAIL"'
FAKE_LIVE=skills live s2 --codex-arg -c --codex-arg 'skills.config=[{path="/home/agent/.codex/skills/.system/imagegen/SKILL.md",enabled=false}]'; rc=$?
t "one skill left enabled is a failure that names it" '[ $rc -eq 1 ] && res s2 | grep -q "FAIL  no built-in skills on disk.*not disabled in the config of the turns: skill-creator"'
FAKE_LIVE=skills live c1 --codex-arg -c --codex-arg "$SK"; rc=$?
t "built-in skills on disk but absent from the catalog answer pass" '[ $rc -eq 0 ] && res c1 | grep -q "PASS  catalog the model sees"'
FAKE_LIVE=catleak live c2 --codex-arg -c --codex-arg "$SK"; rc=$?
t "built-in skills named by the model are a failure that names them" '[ $rc -eq 1 ] && res c2 | grep -q "FAIL  catalog the model sees.*built-in skills:.*imagegen"'
FAKE_LIVE=catfail live c3; rc=$?
t "a failed catalog turn is a failure" '[ $rc -eq 1 ] && res c3 | grep -q "FAIL  catalog the model sees.*failed"'
FAKE_LIVE=noappend live ap; rc=$?
t "a resume that remembers but does not append says which half failed" '[ $rc -eq 1 ] && res ap | grep -q "FAIL  resume.*remembered_MARK1=yes appended_MARK2=no"'
unset FAKE_LIVE
reset; printf 'in\nout\n' > "$T/login"
bash "$S" --out "$T/o-o" --image asf-eval:test --tools-root "$T/tools" --aicli-run "$T/bin/aicli-run" --run-turn "$T/bin/run-turn.sh" --host-codex "$T/bin/codex" --live --model m --effort medium >/dev/null 2>&1; rc=$?
t "a host that lost its login is a failure" '[ $rc -eq 1 ] && res o | grep -q "FAIL  host login after the turns"'
reset; printf 'out\nout\n' > "$T/login"
bash "$S" --out "$T/o-p" --image asf-eval:test --tools-root "$T/tools" --aicli-run "$T/bin/aicli-run" --run-turn "$T/bin/run-turn.sh" --host-codex "$T/bin/codex" --live --model m --effort medium >/dev/null 2>&1
t "a host that was not logged in is skipped, not failed" 'res p | grep -q "SKIP  host login after the turns"'
live q --write-back --codex-arg -c --codex-arg 'skills.config=[]'
t "write-back and extra Codex arguments reach the turns" 'grep -q -- "--write-back" "$T/turns" && grep -q -- "--codex-arg skills.config=\[\]" "$T/turns"'

echo "smoke.test.sh: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
