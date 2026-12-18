#!/usr/bin/env bash
# Success and failure tests of `tools.py plan` and `tools.py install` (P1a) with fake artifacts in a temp folder.
# Nothing is downloaded: install reads --artifacts-dir, and every run goes through a guard that makes sockets and
# subprocesses fail, so a stray network call fails the test. Design: docs/openspecs/prompt-base-lessons/design.md section 6.
# Run: bash tests/scripts/tools/tools-install.test.sh
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
TOOLS="$ROOT/scripts/tools/tools.py"
T="$(mktemp -d)"; trap 'chmod -R u+w "$T" 2>/dev/null; rm -rf "$T"' EXIT
PY="$(command -v python3)"
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

cat > "$T/guard.py" <<'PY'
import os, runpy, socket, subprocess, sys
def deny(*a, **k): raise OSError("blocked by test")
socket.socket.connect = socket.socket.connect_ex = socket.create_connection = socket.getaddrinfo = deny   # keep the class: ssl subclasses it
subprocess.Popen = subprocess.run = subprocess.call = os.system = deny
tools = sys.argv[1]; sys.argv = [tools] + sys.argv[2:]
runpy.run_path(tools, run_name="__main__")
PY

# Fixture artifacts and catalogs for the platform this test runs on. Exit 3: the platform has no managed install.
cat > "$T/mkfix.py" <<'PY'
import hashlib, importlib.util, io, json, os, sys, tarfile
root, out = sys.argv[1], sys.argv[2]
spec = importlib.util.spec_from_file_location("tools", root + "/scripts/tools/tools.py")
tools = importlib.util.module_from_spec(spec); spec.loader.exec_module(tools)
plat = tools.current_platform()
if plat not in tools.PLATFORMS:
    sys.exit(3)
base = json.load(open(root + "/scripts/tools/catalog.json", encoding="utf-8"))
sha = lambda b: hashlib.sha256(b).hexdigest()
stub = lambda n: ("#!/bin/sh\necho %s-stub\n" % n).encode()

def tar_bytes(members):
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:gz") as tf:
        for name, data in members:
            ti = tarfile.TarInfo(name)
            if isinstance(data, tuple):
                ti.type = tarfile.SYMTYPE; ti.linkname = data[1]; tf.addfile(ti)
            else:
                ti.size = len(data); ti.mode = 0o755; tf.addfile(ti, io.BytesIO(data))
    return buf.getvalue()

def pin(cat, name, blob, status="none", env=None):
    tool = cat["tools"][name]; entry = tool["platforms"][plat]
    entry["sha256"] = sha(blob); entry["verified"] = True
    channels = {ch: {"state": "absent"} for ch in tools.CHANNELS}
    if env:
        channels["telemetry"] = {"state": "off-via-launcher", "disable": {"env": env}}
    tool["privacy"]["status"] = status; tool["privacy"]["channels"] = channels
    tool["privacy"]["evidence"].update({"source": ["s"], "version": tool["version"], "observation": {
        plat: {"version": tool["version"], "artifact_sha256": entry["sha256"], "reports": ["r"]}}})
    tool["runtime"] = {"network": "none", "writes": ["none"], "evidence": ["e"]}
    return entry["asset"]

def write(path, blob):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "wb").write(blob)

good_rg = tar_bytes([("ripgrep-x/rg", stub("rg")), ("ripgrep-x/doc/NOTES", b"not a command\n")])
jq_blob = stub("jq")
def catalog(rg_blob):
    cat = json.loads(json.dumps(base))
    rg_asset = pin(cat, "rg", rg_blob)
    jq_asset = pin(cat, "jq", jq_blob, "off-via-launcher", {"JQ_NO_TELEMETRY": "1"})
    cat["toolsets"]["pair"] = ["rg", "jq"]; cat["toolsets"]["mixed"] = ["rg", "uv"]; cat["toolsets"]["solo"] = ["rg"]
    return cat, rg_asset, jq_asset

cat, rg_asset, jq_asset = catalog(good_rg)
json.dump(cat, open(out + "/cat.json", "w"), indent=1)
write(out + "/art/" + rg_asset, good_rg); write(out + "/art/" + jq_asset, jq_blob)
write(out + "/art-bad/" + rg_asset, good_rg + b"tampered")          # pinned hash is the good one
for label, members in (("evil", [("ripgrep-x/rg", ("link", "/etc/passwd")), ("../../escape", b"x")]),
                       ("dup", [("a/rg", stub("one")), ("b/rg", stub("two"))])):
    blob = tar_bytes(members)
    c, a, _ = catalog(blob)
    json.dump(c, open("%s/cat-%s.json" % (out, label), "w"), indent=1)
    write("%s/art-%s/%s" % (out, label, a), blob)
# a newer pin of rg (16.0.1) for update: good, tampered, and not verified
def bump(c, blob):
    tool = c["tools"]["rg"]; entry = tool["platforms"][plat]; was = tool["version"]
    tool["version"] = "16.0.1"; tool["source"]["tag"] = "16.0.1"
    entry["asset"] = entry["asset"].replace(was, "16.0.1"); entry["sha256"] = sha(blob)
    ev = tool["privacy"]["evidence"]; ev["version"] = "16.0.1"
    ev["observation"][plat].update(version="16.0.1", artifact_sha256=entry["sha256"])
    return entry["asset"]
new_rg = tar_bytes([("ripgrep-x/rg", stub("rg2"))])
cat2 = json.loads(json.dumps(cat)); asset2 = bump(cat2, new_rg)
json.dump(cat2, open(out + "/cat-v2.json", "w"), indent=1)
write(out + "/art-v2/" + asset2, new_rg); write(out + "/art-v2/" + jq_asset, jq_blob)
write(out + "/art-v2-bad/" + asset2, new_rg + b"tampered"); write(out + "/art-v2-bad/" + jq_asset, jq_blob)
cat3 = json.loads(json.dumps(cat2)); cat3["tools"]["rg"]["platforms"][plat]["verified"] = False
json.dump(cat3, open(out + "/cat-v2-unverified.json", "w"), indent=1)
open(out + "/rg-asset", "w").write(rg_asset)
open(out + "/rg-sha", "w").write(sha(good_rg))
PY
"$PY" -I -B "$T/mkfix.py" "$ROOT" "$T"; mk=$?
if [ "$mk" = 3 ]; then echo "tools-install tests: skipped, this platform has no managed install"; exit 0; fi
[ "$mk" = 0 ] || { echo "tools-install tests: fixture build failed ($mk)"; exit 1; }

NOPATH="$T/nopath"; mkdir -p "$NOPATH" "$T/home"
CAT="$T/cat.json"; ART="$T/art"
# run_tool STDIN CMD ARGS...: runs tools.py guarded on a clean machine (XDG_DATA_HOME=$XDG, PATH=$PATHX); sets RC, OUT, ERR
run_tool() {
  local input="$1"; shift
  printf '%s' "$input" | env -i PATH="${PATHX:-$NOPATH}" HOME="$T/home" XDG_DATA_HOME="$XDG" PYTHONDONTWRITEBYTECODE=1 \
    "$PY" -I -B "$T/guard.py" "$TOOLS" "$@" >"$T/out" 2>"$T/err"; RC=$?
  OUT="$(cat "$T/out")"; ERR="$(cat "$T/err")"
}
fresh() { XDG="$T/x$1"; D="$XDG/agent-skills-foundation"; rm -rf "$XDG"; }
nothing() { [ ! -e "$D" ]; }

# ---- the real catalog verifies nothing yet, so nothing can be installed (D28)
fresh 1
run_tool "" plan --tool rg
t "plan on the real catalog refuses: no platform is verified" '[ $RC -eq 1 ] && grep -q "REFUSED: the pinned release is not verified" <<<"$OUT"'
run_tool "" plan --tool ast-grep
t "plan refuses a pypi source" 'grep -q "github-release sources only" <<<"$OUT"'
run_tool "rg
" install --tool rg
t "install on the real catalog refuses without asking and creates nothing" '[ $RC -eq 1 ] && ! grep -q "Type" <<<"$OUT" && nothing'
run_tool "" plan --tool nosuch
t "an unknown tool is a usage error" '[ $RC -eq 2 ]'

# ---- plan and consent
fresh 2
run_tool "" plan --catalog "$CAT" --tool rg
t "plan shows the pinned SHA-256 and the install channel, and writes nothing" '[ $RC -eq 0 ] && grep -q "$(cat "$T/rg-sha")" <<<"$OUT" && grep -q "install channel" <<<"$OUT" && nothing'
run_tool "no
" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"
t "a wrong answer cancels and changes nothing" '[ $RC -eq 1 ] && grep -q "Cancelled" <<<"$OUT" && nothing'
run_tool "" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"
t "no answer at all (end of input) cancels and changes nothing" '[ $RC -eq 1 ] && nothing'
run_tool "pair
" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"
t "a tool install is not consented by typing a toolset name" '[ $RC -eq 1 ] && nothing'

# ---- a successful install
run_tool "rg
" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"
t "install succeeds after the typed consent" '[ $RC -eq 0 ] && grep -q "rg 16.0.0: installed" <<<"$OUT"'
t "the real binary is under tools/ and the launcher under bin/" '[ -x "$D/tools/rg/16.0.0/rg" ] && [ -x "$D/bin/rg" ]'
t "only the command was unpacked, not the other archive members" '[ "$(ls "$D/tools/rg/16.0.0")" = "rg" ]'
t "the launcher carries the Foundation mark on its second line and runs the real binary" \
  'sed -n 2p "$D/bin/rg" | grep -q "agent-skills-foundation launcher" && [ "$("$D/bin/rg")" = "rg-stub" ]'
t "the manifest records platform, artifact hash and file hashes" \
  '"$PY" -I -c "import json,sys; m=json.load(open(sys.argv[1]))[\"tools\"][\"rg\"]; assert m[\"artifact_sha256\"]==open(sys.argv[2]).read() and len(m[\"files\"])==2 and m[\"platform\"] and m[\"launcher\"].endswith(\"/bin/rg\")" "$D/tools-manifest.json" "$T/rg-sha"'
t "it tells the user to add bin/ to PATH and does not do it" 'grep -q "$D/bin" <<<"$OUT" && [ ! -e "$T/home/.profile" ] && [ ! -e "$T/home/.bashrc" ]'
PATHX="$D/bin" run_tool "" doctor --catalog "$CAT" --tool rg --json
t "doctor then reports a Foundation install with privacy none" \
  '"$PY" -I -c "import json,sys; r=json.loads(sys.argv[1])[\"tools\"][0]; assert r[\"owner\"]==\"foundation\" and r[\"privacy\"]==\"none\", r" "$OUT"'
before="$(sha256sum "$D/tools-manifest.json")"
run_tool "" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"
t "installing again is a no-op and asks nothing" '[ $RC -eq 0 ] && grep -q "already installed" <<<"$OUT" && [ "$(sha256sum "$D/tools-manifest.json")" = "$before" ]'

# ---- a toolset: one consent, a launcher that switches a channel off, shared tool keeps both toolsets
run_tool "pair
" install --catalog "$CAT" --toolset pair --artifacts-dir "$ART"
t "a toolset installs after one consent; the tool already there stays" '[ $RC -eq 0 ] && grep -q "rg: already installed" <<<"$OUT" && grep -q "jq 1.8.2: installed" <<<"$OUT"'
t "the launcher exports the setting that turns the channel off" "grep -q \"^export JQ_NO_TELEMETRY='1'\$\" \"\$D/bin/jq\" && [ \"\$(\"\$D/bin/jq\")\" = jq-stub ]"
t "the manifest lists the toolset on both tools" \
  '"$PY" -I -c "import json,sys; t=json.load(open(sys.argv[1]))[\"tools\"]; assert t[\"rg\"][\"toolsets\"]==[\"pair\"] and t[\"jq\"][\"toolsets\"]==[\"pair\"], t" "$D/tools-manifest.json"'

# ---- failures leave nothing behind
fresh 3
run_tool "rg
" install --catalog "$CAT" --tool rg --artifacts-dir "$T/art-bad"
t "a wrong checksum fails before unpacking and leaves no file or folder" '[ $RC -eq 1 ] && grep -q "SHA-256" <<<"$ERR" && nothing'
run_tool "rg
" install --catalog "$CAT" --tool rg --artifacts-dir "$T/empty"
t "a missing artifact fails and leaves nothing" '[ $RC -eq 1 ] && nothing'
run_tool "rg
" install --catalog "$CAT" --tool rg
t "with no artifacts folder the download fails cleanly when the network is blocked" '[ $RC -eq 1 ] && grep -q "could not download" <<<"$ERR" && nothing'
run_tool "rg
" install --catalog "$T/cat-evil.json" --tool rg --artifacts-dir "$T/art-evil"
t "an archive whose only rg is a symlink is refused, and nothing escapes" '[ $RC -eq 1 ] && grep -q "no regular file" <<<"$ERR" && nothing && [ ! -e "$T/escape" ] && [ ! -e "$T/x3/escape" ]'
run_tool "rg
" install --catalog "$T/cat-dup.json" --tool rg --artifacts-dir "$T/art-dup"
t "an archive with two files named rg is refused, not guessed" '[ $RC -eq 1 ] && grep -q "more than one file named rg" <<<"$ERR" && nothing'
run_tool "rg
" install --catalog "$CAT" --toolset mixed --artifacts-dir "$ART"
t "a toolset with a member that cannot be installed is refused as a whole" '[ $RC -eq 1 ] && grep -q "Install refused for uv" <<<"$OUT" && nothing'

# ---- what is not the Foundation's is never touched
fresh 4
mkdir -p "$D/bin"; echo "mine" > "$D/bin/rg"
run_tool "rg
" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"
t "a launcher the manifest does not list is not overwritten" '[ $RC -eq 1 ] && [ "$(cat "$D/bin/rg")" = mine ] && [ ! -e "$D/tools" ]'
fresh 5
mkdir -p "$T/userbin"; printf '#!/bin/sh\n' > "$T/userbin/rg"; chmod +x "$T/userbin/rg"
PATHX="$T/userbin" run_tool "rg
" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"
t "a tool the user installed is only reported, never replaced" '[ $RC -eq 1 ] && grep -q "outside the Foundation" <<<"$OUT" && nothing'
fresh 6
mkdir -p "$D"; printf '{ this is not json' > "$D/tools-manifest.json"; before="$(sha256sum "$D/tools-manifest.json")"
run_tool "rg
" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"
t "an unreadable manifest stops the install and nothing is deleted or written" \
  '[ $RC -eq 1 ] && [ "$(sha256sum "$D/tools-manifest.json")" = "$before" ] && [ ! -e "$D/tools" ] && [ ! -e "$D/bin" ]'

# ---- doctor says the privacy is not known after the install: it is undone and the manifest is as before
cat > "$T/rollback.py" <<'PY'
import hashlib, importlib.util, io, os, sys
root, cat, art, xdg = sys.argv[1:5]
os.environ["XDG_DATA_HOME"] = xdg
os.environ["PATH"] = sys.argv[5]     # a machine with none of the tools
spec = importlib.util.spec_from_file_location("tools", root + "/scripts/tools/tools.py")
tools = importlib.util.module_from_spec(spec); spec.loader.exec_module(tools)
def run(tool, label):
    sys.stdin = io.StringIO(label + "\n")
    return tools.main(["install", "--catalog", cat, "--tool", tool, "--artifacts-dir", art])
assert run("jq", "jq") == 0                       # an earlier, good install
d = tools.data_dir(); m = d / "tools-manifest.json"; before = hashlib.sha256(m.read_bytes()).hexdigest()
real = tools.inspect_one
tools.inspect_one = lambda *a: dict(real(*a), owner="foundation", privacy="unknown", notes=["forced for the test"])   # plan still sees the real report
rc = run("rg", "rg")
tools.inspect_one = real
print("rc", rc)
print("manifest-same", hashlib.sha256(m.read_bytes()).hexdigest() == before)
print("rg-gone", not (d / "tools" / "rg").exists() and not (d / "bin" / "rg").exists())
print("jq-kept", (d / "bin" / "jq").exists() and (d / "tools" / "jq" / "1.8.2" / "jq").exists())
PY
fresh 7
RES="$("$PY" -I -B "$T/rollback.py" "$ROOT" "$CAT" "$ART" "$XDG" "$NOPATH" 2>"$T/rb.err")"
t "doctor unknown after the install: rc 1" 'grep -q "rc 1$" <<<"$RES"'   # the consent prompt has no newline of its own, so "rc 1" ends that line
t "doctor unknown after the install: the manifest is unchanged" 'grep -qx "manifest-same True" <<<"$RES"'
t "doctor unknown after the install: the new files are removed" 'grep -qx "rg-gone True" <<<"$RES"'
t "doctor unknown after the install: the earlier install is untouched" 'grep -qx "jq-kept True" <<<"$RES"'
t "doctor unknown after the install: the reason is reported" 'grep -q "doctor reports privacy unknown" "$T/rb.err"'

# ============================================================ update
CAT2="$T/cat-v2.json"; ART2="$T/art-v2"
install_rg() { run_tool "rg
" install --catalog "$CAT" --tool rg --artifacts-dir "$ART"; }
mhash() { sha256sum "$D/tools-manifest.json"; }
fresh 10; install_rg
run_tool "rg
" update --catalog "$CAT2" --tool rg --artifacts-dir "$ART2"
t "update moves the tool to the new pin" '[ $RC -eq 0 ] && grep -q "updated 16.0.0 -> 16.0.1" <<<"$OUT"'
t "the launcher now runs the new binary" '[ "$("$D/bin/rg")" = rg2-stub ] && [ -x "$D/tools/rg/16.0.1/rg" ]'
t "the old version is gone, and the folder holds only the new one" '[ ! -e "$D/tools/rg/16.0.0" ] && [ "$(ls "$D/tools/rg")" = 16.0.1 ]'
t "the manifest records the new version and keeps the install intent" \
  '"$PY" -I -c "import json,sys; m=json.load(open(sys.argv[1]))[\"tools\"][\"rg\"]; assert m[\"version\"]==\"16.0.1\" and m[\"direct\"] is True and all(__import__(\"os\").path.exists(f) for f in m[\"files\"]), m" "$D/tools-manifest.json"'
PATHX="$D/bin" run_tool "" doctor --catalog "$CAT2" --tool rg --json
t "doctor reports the updated install as the Foundation's, privacy none" \
  '"$PY" -I -c "import json,sys; r=json.loads(sys.argv[1])[\"tools\"][0]; assert r[\"owner\"]==\"foundation\" and r[\"privacy\"]==\"none\" and r[\"version\"]==\"16.0.1\", r" "$OUT"'
before="$(mhash)"
run_tool "" update --catalog "$CAT2" --tool rg --artifacts-dir "$ART2"
t "updating at the pin changes nothing and asks nothing" '[ $RC -eq 0 ] && grep -q "Nothing to update" <<<"$OUT" && [ "$(mhash)" = "$before" ]'

fresh 11; install_rg; before="$(mhash)"
run_tool "rg
" update --catalog "$CAT2" --tool rg --artifacts-dir "$T/art-v2-bad"
t "an update whose checksum is wrong leaves the old version working" \
  '[ $RC -eq 1 ] && grep -q "SHA-256" <<<"$ERR" && [ "$("$D/bin/rg")" = rg-stub ] && [ "$(mhash)" = "$before" ] && [ ! -e "$D/tools/rg/16.0.1" ]'
run_tool "rg
" update --catalog "$T/cat-v2-unverified.json" --tool rg --artifacts-dir "$ART2"
t "an update to a pin that is not verified is refused and changes nothing" \
  '[ $RC -eq 1 ] && grep -q "REFUSED: the pinned release is not verified" <<<"$OUT" && [ "$("$D/bin/rg")" = rg-stub ] && [ "$(mhash)" = "$before" ]'
run_tool "no
" update --catalog "$CAT2" --tool rg --artifacts-dir "$ART2"
t "a wrong answer cancels the update" '[ $RC -eq 1 ] && grep -q Cancelled <<<"$OUT" && [ "$("$D/bin/rg")" = rg-stub ]'
echo "# edited by the user" >> "$D/bin/rg"; edited="$(sha256sum "$D/bin/rg")"
run_tool "rg
" update --catalog "$CAT2" --tool rg --artifacts-dir "$ART2"
t "a launcher the user edited is not replaced" '[ $RC -eq 1 ] && grep -q "changed since the Foundation wrote it" <<<"$OUT" && [ "$(sha256sum "$D/bin/rg")" = "$edited" ]'
fresh 12
run_tool "" update --catalog "$CAT2" --tool rg --artifacts-dir "$ART2"
t "a tool the Foundation did not install is not updated" '[ $RC -eq 1 ] && grep -q "not installed by the Foundation" <<<"$OUT" && nothing'

# a failure after the launchers switched: the old launcher comes back
cat > "$T/rollback-update.py" <<'PY'
import hashlib, importlib.util, io, os, subprocess, sys
root, cat, cat2, art, art2, xdg, nopath = sys.argv[1:8]
os.environ["XDG_DATA_HOME"] = xdg; os.environ["PATH"] = nopath
spec = importlib.util.spec_from_file_location("tools", root + "/scripts/tools/tools.py")
tools = importlib.util.module_from_spec(spec); spec.loader.exec_module(tools)
def run(*argv, answer):
    sys.stdin = io.StringIO(answer + "\n"); return tools.main(list(argv))
assert run("install", "--catalog", cat, "--tool", "rg", "--artifacts-dir", art, answer="rg") == 0
d = tools.data_dir(); m = d / "tools-manifest.json"; before = hashlib.sha256(m.read_bytes()).hexdigest()
real = tools.inspect_one
calls = []
def forced(name, tool, manifest, path_env):
    r = real(name, tool, manifest, path_env)
    if str(d / "bin") == path_env:                     # only the check after the install, not the plan
        calls.append(subprocess.run([str(d / "bin" / "rg")], capture_output=True, text=True).stdout.strip())   # the new launcher is live here
        return dict(r, privacy="unknown", notes=["forced for the test"])
    return r
tools.inspect_one = forced
rc = run("update", "--catalog", cat2, "--tool", "rg", "--artifacts-dir", art2, answer="rg")
tools.inspect_one = real
print("rc", rc)
print("was-live", calls == ["rg2-stub"])
print("old-launcher-back", subprocess.run([str(d / "bin" / "rg")], capture_output=True, text=True).stdout.strip() == "rg-stub")
print("manifest-same", hashlib.sha256(m.read_bytes()).hexdigest() == before)
print("new-gone", not (d / "tools" / "rg" / "16.0.1").exists())
print("old-intact", (d / "tools" / "rg" / "16.0.0" / "rg").exists())
print("no-temp", not [p for p in (d / "bin").iterdir() if p.name.startswith(".")])
PY
fresh 13
RES="$("$PY" -I -B "$T/rollback-update.py" "$ROOT" "$CAT" "$CAT2" "$ART" "$ART2" "$XDG" "$NOPATH" 2>"$T/rbu.err")"
for key in "rc 1$" "was-live True" "old-launcher-back True" "manifest-same True" "new-gone True" "old-intact True" "no-temp True"; do
  t "doctor unknown after an update: $key" 'grep -q "$key" <<<"$RES"'
done

# a toolset update: the member already at the pin is left alone
fresh 14
run_tool "pair
" install --catalog "$CAT" --toolset pair --artifacts-dir "$ART"
run_tool "pair
" update --catalog "$CAT2" --toolset pair --artifacts-dir "$ART2"
t "a toolset update changes the tool behind the pin and leaves the rest" \
  '[ $RC -eq 0 ] && grep -q "rg: updated" <<<"$OUT" && grep -q "jq 1.8.2" <<<"$OUT" && [ "$("$D/bin/rg")" = rg2-stub ] && [ "$("$D/bin/jq")" = jq-stub ]'

# ============================================================ remove
fresh 20; install_rg
run_tool "no
" remove --catalog "$CAT" --tool rg
t "a wrong answer cancels the removal" '[ $RC -eq 1 ] && grep -q Cancelled <<<"$OUT" && [ -x "$D/bin/rg" ]'
run_tool "rg
" remove --catalog "$CAT" --tool rg
t "remove deletes the files and the folders it leaves empty" '[ $RC -eq 0 ] && [ ! -e "$D/tools" ] && [ ! -e "$D/bin" ] && [ -f "$D/tools-manifest.json" ]'
t "the manifest no longer lists the tool" '"$PY" -I -c "import json,sys; assert \"rg\" not in json.load(open(sys.argv[1]))[\"tools\"]" "$D/tools-manifest.json"'
fresh 21; install_rg
echo "# edited by the user" >> "$D/bin/rg"; edited="$(sha256sum "$D/bin/rg")"
run_tool "rg
" remove --catalog "$CAT" --tool rg
t "a launcher the user edited is kept and reported as a conflict" \
  '[ $RC -eq 1 ] && [ "$(sha256sum "$D/bin/rg")" = "$edited" ] && [ ! -e "$D/tools/rg" ] && grep -q "changed since the Foundation wrote it" <<<"$ERR"'
fresh 22
run_tool "pair
" install --catalog "$CAT" --toolset pair --artifacts-dir "$ART"
run_tool "solo
" install --catalog "$CAT" --toolset solo --artifacts-dir "$ART"
run_tool "pair
" remove --catalog "$CAT" --toolset pair
t "removing a toolset keeps a tool another toolset still uses" \
  '[ $RC -eq 0 ] && [ -x "$D/bin/rg" ] && [ ! -e "$D/bin/jq" ] && grep -q "still used by the toolset solo" <<<"$OUT"'
t "the kept tool lists only the remaining toolset" '"$PY" -I -c "import json,sys; assert json.load(open(sys.argv[1]))[\"tools\"][\"rg\"][\"toolsets\"]==[\"solo\"]" "$D/tools-manifest.json"'
run_tool "solo
" remove --catalog "$CAT" --toolset solo
t "removing the last toolset removes the tool" '[ $RC -eq 0 ] && [ ! -e "$D/bin/rg" ] && [ ! -e "$D/tools" ]'
fresh 23; install_rg
run_tool "pair
" install --catalog "$CAT" --toolset pair --artifacts-dir "$ART"
run_tool "pair
" remove --catalog "$CAT" --toolset pair
t "a tool installed on its own survives the removal of a toolset that also lists it" '[ $RC -eq 0 ] && [ -x "$D/bin/rg" ] && [ ! -e "$D/bin/jq" ]'
run_tool "rg
" remove --catalog "$CAT" --tool rg
t "and goes when it is removed on its own" '[ $RC -eq 0 ] && [ ! -e "$D/bin/rg" ]'

# what is not the Foundation's
fresh 24
mkdir -p "$T/userbin"; printf '#!/bin/sh\n' > "$T/userbin/rg"; chmod +x "$T/userbin/rg"
PATHX="$T/userbin" run_tool "rg
" remove --catalog "$CAT" --tool rg
t "remove never touches a tool the Foundation did not install" '[ $RC -eq 1 ] && grep -q "not installed by the Foundation" <<<"$OUT" && [ -x "$T/userbin/rg" ]'
fresh 25; install_rg
printf '{ not json' > "$D/tools-manifest.json"
run_tool "rg
" remove --catalog "$CAT" --tool rg
t "an unreadable manifest stops remove and deletes nothing" '[ $RC -eq 1 ] && [ -x "$D/bin/rg" ] && [ -x "$D/tools/rg/16.0.0/rg" ]'
fresh 26; install_rg
echo precious > "$T/victim"
"$PY" -I -c "
import hashlib, json, sys
p = sys.argv[1]; m = json.load(open(p)); v = sys.argv[2]
m['tools']['rg']['files'][v] = hashlib.sha256(open(v, 'rb').read()).hexdigest()
json.dump(m, open(p, 'w'))" "$D/tools-manifest.json" "$T/victim"
run_tool "rg
" remove --catalog "$CAT" --tool rg
t "a manifest that lists a file outside the data folder cannot make remove delete it" \
  '[ -f "$T/victim" ] && [ "$(cat "$T/victim")" = precious ] && [ $RC -eq 1 ] && grep -q "outside the Foundation" <<<"$ERR"'
fresh 27; install_rg
rm "$D/tools/rg/16.0.0/rg"
run_tool "rg
" remove --catalog "$CAT" --tool rg
t "a listed file that is already gone is not an error" '[ $RC -eq 0 ] && [ ! -e "$D/bin/rg" ]'

echo "tools install tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
