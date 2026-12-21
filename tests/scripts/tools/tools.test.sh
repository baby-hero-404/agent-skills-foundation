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
PLAT="$(python3 -I -c 'import platform; s=platform.system().lower(); m=platform.machine().lower(); m={"amd64":"x86_64","arm64":"aarch64"}.get(m,m); print(f"{s}-{m}")')"
mut good '
for n in ("rg", "jq"):
    tool = cat["tools"][n]
    privacy = tool["privacy"]
    privacy["status"] = "none"
    for channel in privacy["channels"].values():
        channel["state"] = "absent"
    privacy["evidence"] = {
        "source": ["reviewed"], "version": tool["version"],
        "observation": {
            platform: {"version": tool["version"], "artifact_sha256": pin["sha256"],
                       "reports": ["isolated run on " + platform]}
            for platform, pin in tool["platforms"].items()
        },
    }
'
# Start each evidence test with an intact, verified jq release on all three platforms.
python3 -I "$T/mutate.py" "$T/good.json" "$T/goodv.json" '[e.update(verified=True) for e in cat["tools"]["jq"]["platforms"].values()]'
jq_catalog() {
  python3 -I "$T/mutate.py" "$T/goodv.json" "$T/$1.json" "tool=cat['tools']['jq']; ev=tool['privacy']['evidence']; obs=ev['observation']; host='$PLAT'; $2"
}
doctor --catalog "$T/good.json" --json; echo "$OUT" > "$T/good-out.json"
t "user install of a tool whose pinned release has evidence: still unknown, and says why" '[ "$(q $T/good-out.json "by[\"rg\"][\"privacy\"], by[\"rg\"][\"catalog_privacy\"]")" = "('"'"'unknown'"'"', '"'"'none'"'"')" ] && q $T/good-out.json "by[\"rg\"][\"notes\"]" | grep -q "covers only the pinned release 16.0.0"'

doctor --skill webapp-audit --json; echo "$OUT" > "$T/skill.json"
t "--skill webapp-audit: needs browser (required) and checks agent-browser only" 'q $T/skill.json "d[\"needs\"][0]" | grep -q "needs browser (required)" && [ "$(q $T/skill.json "[r[\"tool\"] for r in d[\"tools\"]]")" = "['"'"'agent-browser'"'"']" ]'
doctor --skill test-hygiene --json; echo "$OUT" > "$T/none.json"
t "--skill without tool needs: says so, checks nothing" 'q $T/none.json "d[\"needs\"][0]" | grep -q "needs no tool" && [ "$(q $T/none.json "len(d[\"tools\"])")" = 0 ]'
doctor --profile developer --json; echo "$OUT" > "$T/prof.json"
t "--profile developer: the essential and engineering toolsets (7 tools)" '[ "$(q $T/prof.json "len(d[\"tools\"])")" = 7 ]'
doctor --toolset nope
t "unknown toolset: exit 2" '[ $RC = 2 ] && echo "$OUT" | grep -q "unknown toolset nope"'
doctor
t "text report: header and one line per tool" '[ $RC = 0 ] && echo "$OUT" | grep -q "read-only" && [ "$(echo "$OUT" | grep -cE "^(rg|fd|jq|uv|ast-grep|gitleaks|agent-browser|shellcheck) ")" = 8 ]'

# ---- min_version and advisories from a fixture catalog
mut adv 'cat["tools"]["agent-browser"]["min_version"]="0.46.0"; cat["tools"]["rg"]["advisories"]=[{"id":"TEST-1","versions":["14.1.0"],"note":"fixture"}]'
doctor --catalog "$T/adv.json" --json; echo "$OUT" > "$T/adv-out.json"
t "older than min_version: incompatible" '[ "$(q $T/adv-out.json "by[\"agent-browser\"][\"state\"]")" = incompatible ]'
t "advisory matches the upstream part of the dpkg version" 'q $T/adv-out.json "by[\"rg\"][\"advisories\"]" | grep -q TEST-1'

# ---- the Foundation manifest
mkdir -p "$W/xdg/agent-skills-foundation"
JQ_FILE_SHA="$(sha256sum "$W/plain/jq" | cut -d" " -f1)"
JQ_ART="$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))["tools"]["jq"]["platforms"].get(sys.argv[2],{}).get("sha256",""))' "$CATALOG" "$PLAT")"
# man VERSION PLATFORM ARTIFACT FILE: a manifest entry for jq whose launcher is $W/plain/jq, hashing FILE
man() { printf '{"tools": {"jq": {"version": "%s", "platform": "%s", "artifact_sha256": "%s", "launcher": "%s", "files": {"%s": "%s"}}}}\n' "$1" "$2" "$3" "$W/plain/jq" "$4" "$(sha256sum "$4" | cut -d" " -f1)" > "$W/xdg/agent-skills-foundation/tools-manifest.json"; }
man 1.8.2 "$PLAT" "$JQ_ART" "$W/plain/jq"
before="$(snap)"; doctor --tool jq --json; echo "$OUT" > "$T/man.json"
t "manifest: jq owned by the Foundation, version from the manifest, nothing written" '[ "$(q $T/man.json "by[\"jq\"][\"owner\"], by[\"jq\"][\"version\"]")" = "('"'"'foundation'"'"', '"'"'1.8.2'"'"')" ] && [ "$(snap)" = "$before" ]'
doctor --catalog "$T/goodv.json" --tool jq --json; echo "$OUT" > "$T/man-good.json"
t "Foundation install of the pinned artifact on a verified platform, launcher hashed: inherits the catalog status" '[ -n "$JQ_ART" ] && [ "$(q $T/man-good.json "by[\"jq\"][\"privacy\"]")" = none ]'
jq_catalog foreign 'del obs[host]'
doctor --catalog "$T/foreign.json" --tool jq --json; echo "$OUT" > "$T/man-foreign.json"
t "doctor: observations on other platforms cannot cover this install even when verified is true" '[ $RC = 0 ] && [ "$(q $T/man-foreign.json "by[\"jq\"][\"privacy\"]")" = unknown ] && q $T/man-foreign.json "by[\"jq\"][\"notes\"]" | grep -Fq "$PLAT: verified without privacy evidence"'
jq_catalog repacked 'obs[host]["artifact_sha256"]="0"*64'
doctor --catalog "$T/repacked.json" --tool jq --json; echo "$OUT" > "$T/man-repacked.json"
t "doctor: a matching manifest cannot rescue an observation of a different build" '[ $RC = 0 ] && [ "$(q $T/man-repacked.json "by[\"jq\"][\"privacy\"]")" = unknown ] && q $T/man-repacked.json "by[\"jq\"][\"notes\"]" | grep -q "artifact_sha256"'
jq_catalog legacy 'cat["schema"]=1; ev["observation"]=["isolated run"]'
doctor --catalog "$T/legacy.json" --tool jq --json
t "doctor: refuses a legacy catalog instead of inferring a platform" '[ $RC = 2 ] && grep -q "schema" <<<"$OUT"'
doctor --catalog "$T/good.json" --tool jq --json; echo "$OUT" > "$T/man-unver.json"
t "platform not verified in the catalog: privacy unknown, and says why" '[ "$(q $T/man-unver.json "by[\"jq\"][\"privacy\"]")" = unknown ] && q $T/man-unver.json "by[\"jq\"][\"notes\"]" | grep -q "has not verified the pinned release on $PLAT"'
man 1.8.2 "" "$JQ_ART" "$W/plain/jq"; doctor --catalog "$T/goodv.json" --tool jq --json; echo "$OUT" > "$T/man-noplat.json"
t "manifest without the platform: privacy unknown" '[ "$(q $T/man-noplat.json "by[\"jq\"][\"privacy\"]")" = unknown ] && q $T/man-noplat.json "by[\"jq\"][\"notes\"]" | grep -q "does not record this install as built for"'
man 1.8.2 "$PLAT" "$(printf '%064d' 1)" "$W/plain/jq"; doctor --catalog "$T/goodv.json" --tool jq --json; echo "$OUT" > "$T/man-art.json"
t "manifest artifact is not the pinned one: privacy unknown" '[ "$(q $T/man-art.json "by[\"jq\"][\"privacy\"]")" = unknown ] && q $T/man-art.json "by[\"jq\"][\"notes\"]" | grep -q "artifact SHA-256 is not the pinned"'
printf 'other\n' > "$W/xdg/real-jq"; man 1.8.2 "$PLAT" "$JQ_ART" "$W/xdg/real-jq"; doctor --catalog "$T/goodv.json" --tool jq --json; echo "$OUT" > "$T/man-launch.json"
t "launcher not among the hashed files: privacy unknown" '[ "$(q $T/man-launch.json "by[\"jq\"][\"privacy\"]")" = unknown ] && q $T/man-launch.json "by[\"jq\"][\"notes\"]" | grep -q "launcher is not among the files"'
rm -f "$W/xdg/real-jq"; man 1.8.2 "$PLAT" "$JQ_ART" "$W/plain/jq"
printf '{"tools": {"jq": {"version": "1.8.1", "launcher": "%s", "files": {"%s": "%s"}}}}\n' "$W/plain/jq" "$W/plain/jq" "$(sha256sum "$W/plain/jq" | cut -d" " -f1)" > "$W/xdg/agent-skills-foundation/tools-manifest.json"
doctor --catalog "$T/good.json" --tool jq --json; echo "$OUT" > "$T/man-old.json"
t "Foundation install of an older version: unknown, and asks for an update" '[ "$(q $T/man-old.json "by[\"jq\"][\"privacy\"]")" = unknown ] && q $T/man-old.json "by[\"jq\"][\"notes\"]" | grep -q "not the pin 1.8.2"'
printf '{"tools": {"jq": {"version": "1.8.2", "launcher": "%s", "files": {"%s": "%064d"}}}}\n' "$W/plain/jq" "$W/plain/jq" 0 > "$W/xdg/agent-skills-foundation/tools-manifest.json"
doctor --tool jq --json; echo "$OUT" > "$T/conf.json"
t "manifest hash differs: owner conflict, file untouched" '[ "$(q $T/conf.json "by[\"jq\"][\"owner\"]")" = conflict ] && [ -f "$W/plain/jq" ]'
echo '{broken' > "$W/xdg/agent-skills-foundation/tools-manifest.json"
before="$(snap)"; doctor --tool jq --json; echo "$OUT" > "$T/bad.json"
t "corrupt manifest: reported, exit 0, nothing deleted or rewritten" '[ $RC = 0 ] && q $T/bad.json "d[\"manifest_note\"]" | grep -q unreadable && [ "$(snap)" = "$before" ]'
if [ "$(id -u)" != 0 ]; then
  mkdir -p "$W/venv/lib/python3.12/site-packages/aaa_other-1.0.dist-info"; printf 'Name: aaa-other\nVersion: 1.0\n\n' > "$W/venv/lib/python3.12/site-packages/aaa_other-1.0.dist-info/METADATA"
  chmod 000 "$W/venv/lib/python3.12/site-packages/aaa_other-1.0.dist-info/METADATA"
  printf 'x\n' > "$W/xdg/extra"; sha_extra="$(sha256sum "$W/xdg/extra" | cut -d" " -f1)"; chmod 000 "$W/xdg/extra"
  printf '{"tools": {"jq": {"version": "1.8.2", "launcher": "%s", "files": {"%s": "%s", "%s": "%s"}}}}\n' "$W/plain/jq" "$W/plain/jq" "$JQ_FILE_SHA" "$W/xdg/extra" "$sha_extra" > "$W/xdg/agent-skills-foundation/tools-manifest.json"
  OUT="$(cd "$W/cwd" && env -i PATH="$FPATH" HOME="$W/home" XDG_DATA_HOME="$W/xdg" ASF_TOOLS_SYSROOT="$W/sysroot" PYTHONDONTWRITEBYTECODE=1 "$PY" -I -B "$T/guard.py" "$TOOLS" doctor --json 2>&1)"; RC=$?; echo "$OUT" > "$T/unread.json"
  t "unreadable package metadata: doctor goes on, exit 0, and still reads the wanted package" '[ $RC = 0 ] && [ "$(q $T/unread.json "by[\"ast-grep\"][\"version\"]")" = 0.51.3 ]'
  t "a file doctor cannot read makes only that tool unknown, with a note, and the others are reported" '[ "$(q $T/unread.json "by[\"jq\"][\"state\"], by[\"jq\"][\"privacy\"]")" = "('"'"'unknown'"'"', '"'"'unknown'"'"')" ] && q $T/unread.json "by[\"jq\"][\"notes\"]" | grep -q "could not read" && [ "$(q $T/unread.json "by[\"fd\"][\"version\"]")" = 10.5.2 ]'
  chmod 644 "$W/xdg/extra"; rm -f "$W/xdg/extra"; rm -rf "$W/venv/lib/python3.12/site-packages/aaa_other-1.0.dist-info"
fi

# ---- check-catalog
chk() { OUT="$(python3 -I -B "$TOOLS" check-catalog --catalog "$1" 2>&1)"; RC=$?; }
chk "$CATALOG"
t "the repository catalog passes" '[ $RC = 0 ] && echo "$OUT" | grep -q "10 tools"'
echo '{' > "$T/broken.json"; chk "$T/broken.json"
t "unreadable JSON: exit 2" '[ $RC = 2 ]'
mut sha 'cat["tools"]["rg"]["platforms"]["linux-x86_64"]["sha256"]="abc"'; chk "$T/sha.json"
t "bad sha256: exit 1, names the tool and platform" '[ $RC = 1 ] && echo "$OUT" | grep -q "tool rg: linux-x86_64: sha256"'
mut ver 'cat["tools"]["fd"]["platforms"]["linux-x86_64"]["verified"]=True'; chk "$T/ver.json"
t "verified platform without privacy evidence: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "verified without privacy evidence"'
jq_catalog none 'ev["observation"]={}; [e.update(verified=False) for e in tool["platforms"].values()]'; chk "$T/none.json"
t "status none without an observation: rejected (D28)" '[ $RC = 1 ] && echo "$OUT" | grep -q "needs both source and observation"'
jq_catalog ok 'ev["observation"]={"linux-x86_64":obs["linux-x86_64"]}; [e.update(verified=(p=="linux-x86_64")) for p,e in tool["platforms"].items()]'; chk "$T/ok.json"
t "status none with both kinds of evidence: a verified platform is accepted" '[ $RC = 0 ]'
chk "$T/goodv.json"
t "separate matching observations can verify multiple platforms" '[ $RC = 0 ]'
for arm in linux-aarch64 darwin-aarch64; do
  python3 -I "$T/mutate.py" "$T/ok.json" "$T/cross.json" "cat['tools']['jq']['platforms']['$arm']['verified']=True"
  chk "$T/cross.json"
  t "Linux x86-64 evidence does not verify $arm" '[ $RC = 1 ] && grep -Fq "tool jq: $arm: verified without privacy evidence" <<<"$OUT"'
done
chk "$T/repacked.json"
t "observation must match the pinned SHA-256 even if the version did not change" '[ $RC = 1 ] && grep -Fq "$PLAT: observation.artifact_sha256" <<<"$OUT"'
chk "$T/legacy.json"
t "catalog schema 1 is not silently reused" '[ $RC = 1 ] && grep -q "schema" <<<"$OUT"'
jq_catalog shared 'ev["observation"]=["isolated run"]'; chk "$T/shared.json"
t "a shared observation list cannot verify a platform" '[ $RC = 1 ] && grep -Fq "privacy.evidence.observation" <<<"$OUT"'
jq_catalog phantom 'obs["windows-x86_64"]=obs[host]'; chk "$T/phantom.json"
t "observation with no corresponding pin is rejected" '[ $RC = 1 ] && grep -Fq "windows-x86_64" <<<"$OUT"'
jq_catalog oldrun 'obs[host]["version"]="1.8.1"'; chk "$T/oldrun.json"
t "a new source review cannot renew an old observation" '[ $RC = 1 ] && grep -Fq "$PLAT: observation.version" <<<"$OUT"'
jq_catalog empty 'obs[host]["reports"]=["  "]'; chk "$T/empty.json"
t "whitespace is not an observation report" '[ $RC = 1 ] && grep -Fq "$PLAT: observation.reports" <<<"$OUT"'
jq_catalog invalid 'obs[host]=["isolated run"]'; chk "$T/invalid.json"
t "unbound observation without an artifact is rejected without crashing" '[ $RC = 1 ] && grep -Fq "$PLAT: observation must be an object" <<<"$OUT"'
jq_catalog nosource 'ev["source"]=[]'; chk "$T/nosource.json"
t "per-platform observations cannot substitute for the source review" '[ $RC = 1 ] && grep -q "needs both source and observation" <<<"$OUT"'
jq_catalog okrt 'tool["runtime"]={"network":"unknown","writes":["unknown"],"evidence":[]}'; chk "$T/okrt.json"
t "accepted privacy with runtime network and writes unknown: rejected (T1 P0)" '[ $RC = 1 ] && echo "$OUT" | grep -q "tool jq: a tool whose privacy is accepted or verified needs its runtime network and writes known"'
mut halfrt 'cat["tools"]["rg"]["runtime"]={"network":"none","writes":["unknown"],"evidence":[]}'; chk "$T/halfrt.json"
t "runtime network known, writes unknown, no evidence: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "tool rg: runtime.network and runtime.writes need evidence when they are known"'
mut halfrt2 'cat["tools"]["rg"]["runtime"]={"network":"unknown","writes":["none"],"evidence":[]}'; chk "$T/halfrt2.json"
t "runtime writes known, network unknown, no evidence: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "need evidence when they are known"'
mut nort 'del cat["tools"]["rg"]["runtime"]'; chk "$T/nort.json"
t "a tool without runtime: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "tool rg: missing runtime"'
mut badrt 'cat["tools"]["rg"]["runtime"]={"network":"sometimes","writes":[],"evidence":[]}'; chk "$T/badrt.json"
t "runtime with a bad network value and no writes: both rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "runtime.network must be one of" && echo "$OUT" | grep -q "runtime.writes must list"'
mut noev 'cat["tools"]["rg"]["runtime"]={"network":"none","writes":["~/.cache/rg"],"evidence":[]}'; chk "$T/noev.json"
t "runtime known without evidence: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "need evidence when they are known"'
jq_catalog stale 'ev["version"]="1.8.1"'; chk "$T/stale.json"
t "evidence for an older version after a version bump: rejected" '[ $RC = 1 ] && echo "$OUT" | grep -q "evidence.version is .1.8.1. but the tool is pinned at .1.8.2."'
jq_catalog nover 'del ev["version"]'; chk "$T/nover.json"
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
