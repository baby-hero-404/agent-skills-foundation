#!/usr/bin/env bash
# Success and failure tests of scripts/tools/tools.py (P0: doctor, check-catalog) on fixture machines in a temp folder.
# doctor runs with sockets and subprocesses disabled, on a read-only tree, and must leave it unchanged. No network.
# Run: bash tests/scripts/tools/tools.test.sh
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
TOOLS="$ROOT/scripts/tools/tools.py"; CATALOG="$ROOT/scripts/tools/catalog.json"
T="$(mktemp -d)"; trap 'chmod -R u+w "$T" 2>/dev/null; rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

# A wrapper that runs tools.py with every socket and subprocess call failing.
cat > "$T/guard.py" <<'PY'
import os, runpy, socket, subprocess, sys
def deny(*a, **k): raise OSError("blocked by test")
socket.socket = socket.create_connection = socket.getaddrinfo = deny
subprocess.Popen = subprocess.run = subprocess.call = os.system = deny
for name in ("execv", "execve", "execvp", "execvpe", "spawnv", "spawnve", "posix_spawn", "posix_spawnp"):
    if hasattr(os, name): setattr(os, name, deny)
tools = sys.argv[1]; sys.argv = [tools] + sys.argv[2:]
runpy.run_path(tools, run_name="__main__")
PY
# mutate IN OUT CODE: copy a catalog, apply Python code to `cat`, write it
cat > "$T/mutate.py" <<'PY'
import json, sys
cat = json.load(open(sys.argv[1], encoding="utf-8")); exec(sys.argv[3])
json.dump(cat, open(sys.argv[2], "w", encoding="utf-8"), indent=1)
PY
mut() { python3 -I "$T/mutate.py" "$CATALOG" "$T/$1.json" "$2"; }
# q JSONFILE EXPR: evaluate a Python expression on the doctor report (d), tools by name in `by`
q() { python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); by={r["tool"]:r for r in d["tools"]}; print(eval(sys.argv[2]))' "$@"; }

# ---- a fixture machine
W="$T/world"; MARK="$T/ran"; PY="$(command -v python3)"
stub() { mkdir -p "$(dirname "$1")"; printf '#!/bin/sh\ntouch %s\n' "$MARK" > "$1"; chmod +x "$1"; }
stub "$W/bin-dpkg/rg"
mkdir -p "$W/sysroot/var/lib/dpkg/info"
printf '%s\n' "$W/bin-dpkg/rg" > "$W/sysroot/var/lib/dpkg/info/ripgrep.list"
printf 'Package: other\nStatus: install ok installed\nVersion: 1.0\n\nPackage: ripgrep\nStatus: install ok installed\nVersion: 14.1.0-1\n' > "$W/sysroot/var/lib/dpkg/status"
stub "$W/brew/Cellar/fd/10.5.2/bin/fd"; mkdir -p "$W/brewbin"; ln -s "$W/brew/Cellar/fd/10.5.2/bin/fd" "$W/brewbin/fd"
stub "$W/venv/bin/ast-grep"; : > "$W/venv/pyvenv.cfg"
mkdir -p "$W/venv/lib/python3.12/site-packages/ast_grep_cli-0.51.3.dist-info"
printf 'Metadata-Version: 2.1\nName: ast-grep-cli\nVersion: 0.51.3\n\nbody\n' > "$W/venv/lib/python3.12/site-packages/ast_grep_cli-0.51.3.dist-info/METADATA"
stub "$W/npm/lib/node_modules/agent-browser/bin/agent-browser"
printf '{"name": "agent-browser", "version": "0.45.0"}\n' > "$W/npm/lib/node_modules/agent-browser/package.json"
mkdir -p "$W/npmbin"; ln -s "$W/npm/lib/node_modules/agent-browser/bin/agent-browser" "$W/npmbin/agent-browser"
stub "$W/plain/jq"
mkdir -p "$W/broken"; ln -s "$W/nowhere/gitleaks" "$W/broken/gitleaks"
mkdir -p "$W/home" "$W/xdg" "$W/cwd"
FPATH="$W/bin-dpkg:$W/brewbin:$W/venv/bin:$W/npmbin:$W/plain:$W/broken"
snap() { (cd "$W" && find . -printf '%p %y %s %T@\n' | sort | sha256sum); }

# doctor ARGS...: run on the fixture machine, read-only, guarded; sets RC, OUT
doctor() {
  chmod -R a-w "$W"
  OUT="$(cd "$W/cwd" && env -i PATH="$FPATH" HOME="$W/home" XDG_DATA_HOME="$W/xdg" ASF_TOOLS_SYSROOT="$W/sysroot" \
    PYTHONDONTWRITEBYTECODE=1 "$PY" -I -B "$T/guard.py" "$TOOLS" doctor "$@" 2>&1)"; RC=$?
  chmod -R u+w "$W"
}
before="$(snap)"
doctor --json; echo "$OUT" > "$T/all.json"
t "doctor --json: exit 0 (got $RC: $(echo "$OUT" | tail -1))" '[ $RC = 0 ]'
t "doctor: ran no tool (no marker), wrote nothing (tree unchanged)" '[ ! -e "$MARK" ] && [ "$(snap)" = "$before" ]'
t "dpkg: rg present, version 14.1.0-1 from dpkg:ripgrep, owned by the user" '[ "$(q $T/all.json "by[\"rg\"][\"state\"], by[\"rg\"][\"version\"], by[\"rg\"][\"source\"], by[\"rg\"][\"owner\"]")" = "('"'"'present'"'"', '"'"'14.1.0-1'"'"', '"'"'dpkg:ripgrep'"'"', '"'"'user'"'"')" ]'
t "homebrew: fd version 10.5.2 from the Cellar path" '[ "$(q $T/all.json "by[\"fd\"][\"version\"], by[\"fd\"][\"source\"]")" = "('"'"'10.5.2'"'"', '"'"'homebrew:fd'"'"')" ]'
t "pypi: ast-grep 0.51.3 from the venv dist-info" '[ "$(q $T/all.json "by[\"ast-grep\"][\"version\"], by[\"ast-grep\"][\"source\"]")" = "('"'"'0.51.3'"'"', '"'"'pypi:ast-grep-cli'"'"')" ]'
t "npm: agent-browser 0.45.0 from package.json" '[ "$(q $T/all.json "by[\"agent-browser\"][\"version\"], by[\"agent-browser\"][\"source\"]")" = "('"'"'0.45.0'"'"', '"'"'npm:agent-browser'"'"')" ]'
t "no metadata: jq present, version unknown, says doctor does not run tools" '[ "$(q $T/all.json "by[\"jq\"][\"state\"], by[\"jq\"][\"version\"]")" = "('"'"'present'"'"', None)" ] && q $T/all.json "by[\"jq\"][\"notes\"]" | grep -q "does not run tools"'
t "broken link: gitleaks state unknown, and the run goes on" '[ "$(q $T/all.json "by[\"gitleaks\"][\"state\"]")" = unknown ]'
t "missing: uv" '[ "$(q $T/all.json "by[\"uv\"][\"state\"]")" = missing ]'
t "privacy of each found install is unknown, and the catalog status is shown apart" '[ "$(q $T/all.json "sorted(set(r[\"privacy\"] for r in d[\"tools\"] if r[\"state\"] != \"missing\"))")" = "['"'"'unknown'"'"']" ] && [ "$(q $T/all.json "by[\"uv\"][\"privacy\"], by[\"uv\"][\"catalog_privacy\"]")" = "(None, '"'"'unknown'"'"')" ]'
# a catalog whose evidence says rg and jq send nothing, for the pinned versions
mut good 'for n in ("rg","jq"): p=cat["tools"][n]["privacy"]; p["status"]="none"; [c.update(state="absent") for c in p["channels"].values()]; p["evidence"]={"source":["reviewed"],"observation":["isolated run"],"version":cat["tools"][n]["version"]}'
doctor --catalog "$T/good.json" --json; echo "$OUT" > "$T/good-out.json"
t "user install of a tool whose pinned release has evidence: still unknown, and says why" '[ "$(q $T/good-out.json "by[\"rg\"][\"privacy\"], by[\"rg\"][\"catalog_privacy\"]")" = "('"'"'unknown'"'"', '"'"'none'"'"')" ] && q $T/good-out.json "by[\"rg\"][\"notes\"]" | grep -q "covers only the pinned release 16.0.0"'

doctor --skill webapp-audit --json; echo "$OUT" > "$T/skill.json"
t "--skill webapp-audit: needs browser (required) and checks agent-browser only" 'q $T/skill.json "d[\"needs\"][0]" | grep -q "needs browser (required)" && [ "$(q $T/skill.json "[r[\"tool\"] for r in d[\"tools\"]]")" = "['"'"'agent-browser'"'"']" ]'
doctor --skill test-hygiene --json; echo "$OUT" > "$T/none.json"
t "--skill without tool needs: says so, checks nothing" 'q $T/none.json "d[\"needs\"][0]" | grep -q "needs no tool" && [ "$(q $T/none.json "len(d[\"tools\"])")" = 0 ]'
doctor --profile developer --json; echo "$OUT" > "$T/prof.json"
t "--profile developer: the essential and engineering toolsets (6 tools)" '[ "$(q $T/prof.json "len(d[\"tools\"])")" = 6 ]'
doctor --toolset nope
t "unknown toolset: exit 2" '[ $RC = 2 ] && echo "$OUT" | grep -q "unknown toolset nope"'
doctor
t "text report: header and one line per tool" '[ $RC = 0 ] && echo "$OUT" | grep -q "read-only" && [ "$(echo "$OUT" | grep -cE "^(rg|fd|jq|uv|ast-grep|gitleaks|agent-browser) ")" = 7 ]'

# ---- min_version and advisories from a fixture catalog
mut adv 'cat["tools"]["agent-browser"]["min_version"]="0.46.0"; cat["tools"]["rg"]["advisories"]=[{"id":"TEST-1","versions":["14.1.0"],"note":"fixture"}]'
doctor --catalog "$T/adv.json" --json; echo "$OUT" > "$T/adv-out.json"
t "older than min_version: incompatible" '[ "$(q $T/adv-out.json "by[\"agent-browser\"][\"state\"]")" = incompatible ]'
t "advisory matches the upstream part of the dpkg version" 'q $T/adv-out.json "by[\"rg\"][\"advisories\"]" | grep -q TEST-1'

# ---- the Foundation manifest
mkdir -p "$W/xdg/agent-skills-foundation"
printf '{"tools": {"jq": {"version": "1.8.2", "launcher": "%s", "files": {"%s": "%s"}}}}\n' "$W/plain/jq" "$W/plain/jq" "$(sha256sum "$W/plain/jq" | cut -d" " -f1)" > "$W/xdg/agent-skills-foundation/tools-manifest.json"
before="$(snap)"; doctor --tool jq --json; echo "$OUT" > "$T/man.json"
t "manifest: jq owned by the Foundation, version from the manifest, nothing written" '[ "$(q $T/man.json "by[\"jq\"][\"owner\"], by[\"jq\"][\"version\"]")" = "('"'"'foundation'"'"', '"'"'1.8.2'"'"')" ] && [ "$(snap)" = "$before" ]'
doctor --catalog "$T/good.json" --tool jq --json; echo "$OUT" > "$T/man-good.json"
t "Foundation install of the pinned version: inherits the catalog status" '[ "$(q $T/man-good.json "by[\"jq\"][\"privacy\"]")" = none ]'
printf '{"tools": {"jq": {"version": "1.8.1", "launcher": "%s", "files": {"%s": "%s"}}}}\n' "$W/plain/jq" "$W/plain/jq" "$(sha256sum "$W/plain/jq" | cut -d" " -f1)" > "$W/xdg/agent-skills-foundation/tools-manifest.json"
doctor --catalog "$T/good.json" --tool jq --json; echo "$OUT" > "$T/man-old.json"
t "Foundation install of an older version: unknown, and asks for an update" '[ "$(q $T/man-old.json "by[\"jq\"][\"privacy\"]")" = unknown ] && q $T/man-old.json "by[\"jq\"][\"notes\"]" | grep -q "not the pin 1.8.2"'
printf '{"tools": {"jq": {"version": "1.8.2", "launcher": "%s", "files": {"%s": "%064d"}}}}\n' "$W/plain/jq" "$W/plain/jq" 0 > "$W/xdg/agent-skills-foundation/tools-manifest.json"
doctor --tool jq --json; echo "$OUT" > "$T/conf.json"
t "manifest hash differs: owner conflict, file untouched" '[ "$(q $T/conf.json "by[\"jq\"][\"owner\"]")" = conflict ] && [ -f "$W/plain/jq" ]'
echo '{broken' > "$W/xdg/agent-skills-foundation/tools-manifest.json"
before="$(snap)"; doctor --tool jq --json; echo "$OUT" > "$T/bad.json"
t "corrupt manifest: reported, exit 0, nothing deleted or rewritten" '[ $RC = 0 ] && q $T/bad.json "d[\"manifest_note\"]" | grep -q unreadable && [ "$(snap)" = "$before" ]'

# ---- check-catalog
chk() { OUT="$(python3 -I -B "$TOOLS" check-catalog --catalog "$1" 2>&1)"; RC=$?; }
chk "$CATALOG"
t "the repository catalog passes" '[ $RC = 0 ] && echo "$OUT" | grep -q "7 tools"'
echo '{' > "$T/broken.json"; chk "$T/broken.json"
t "unreadable JSON: exit 2" '[ $RC = 2 ]'
mut sha 'cat["tools"]["rg"]["platforms"]["linux-x86_64"]["sha256"]="abc"'; chk "$T/sha.json"
t "bad sha256: exit 1, names the tool and platform" '[ $RC = 1 ] && echo "$OUT" | grep -q "tool rg: linux-x86_64: sha256"'
mut ver 'cat["tools"]["fd"]["platforms"]["linux-x86_64"]["verified"]=True'; chk "$T/ver.json"
t "verified platform without privacy evidence: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "verified without privacy evidence"'
mut none 'p=cat["tools"]["jq"]["privacy"]; p["status"]="none"; [c.update(state="absent") for c in p["channels"].values()]; p["evidence"]={"source":["reviewed"],"observation":[]}'; chk "$T/none.json"
t "status none without an observation: rejected (D28)" '[ $RC = 1 ] && echo "$OUT" | grep -q "needs both source and observation"'
mut ok 'p=cat["tools"]["jq"]["privacy"]; p["status"]="none"; [c.update(state="absent") for c in p["channels"].values()]; p["evidence"]={"source":["reviewed"],"observation":["isolated run"],"version":"1.8.2"}; cat["tools"]["jq"]["platforms"]["linux-x86_64"]["verified"]=True'; chk "$T/ok.json"
t "status none with both kinds of evidence: a verified platform is accepted" '[ $RC = 0 ]'
mut stale 'p=cat["tools"]["jq"]["privacy"]; p["status"]="none"; [c.update(state="absent") for c in p["channels"].values()]; p["evidence"]={"source":["reviewed"],"observation":["isolated run"],"version":"1.8.1"}; cat["tools"]["jq"]["platforms"]["linux-x86_64"]["verified"]=True'; chk "$T/stale.json"
t "evidence for an older version after a version bump: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "evidence.version is .1.8.1. but the tool is pinned at .1.8.2."'
mut nover 'cat["tools"]["fd"]["platforms"]["linux-x86_64"]["verified"]=True; p=cat["tools"]["fd"]["privacy"]; p["status"]="none"; [c.update(state="absent") for c in p["channels"].values()]; p["evidence"]={"source":["r"],"observation":["o"]}'; chk "$T/nover.json"
t "evidence that names no version: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "evidence.version is None"'
mut contra 'cat["tools"]["uv"]["privacy"]["status"]="off"'; chk "$T/contra.json"
t "status off while a channel is unknown: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "contradicts channel"'
mut ts 'cat["toolsets"]["essential"].append("nope")'; chk "$T/ts.json"
t "toolset with an unknown tool: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "toolset essential: unknown tool nope"'
mut sk 'cat["skills"]["no-such-skill"]=[{"capability":"browser","required":True,"when_missing":"x"}]; cat["skills"]["webapp-audit"][0]["capability"]="nope"'; chk "$T/sk.json"
t "skill that does not exist, and an unknown capability: both rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "skill no-such-skill: no such skill" && echo "$OUT" | grep -q "skill webapp-audit: unknown capability nope"'
mut prof 'cat["profiles"]["developer"]["example"]="examples/nope"'; chk "$T/prof.json"
t "profile whose example folder is missing: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "example folder not found"'
mut plat 'cat["tools"]["rg"]["platforms"]["windows-x86_64"]={"asset":"a","sha256":"0"*64,"verified":False}'; chk "$T/plat.json"
t "unknown platform: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "unknown platform windows-x86_64"'

echo "tools.py tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
