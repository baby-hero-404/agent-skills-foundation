#!/usr/bin/env python3
"""Tool manager of the Foundation (T1). Design: docs/openspecs/prompt-base-lessons/design.md.

P0 commands:
  doctor        report which catalog tools are on this machine. Read-only: it never runs a tool,
                never writes a file, never uses the network, and never calls a model or an agent CLI.
  check-catalog validate catalog.json (run by `make verify`).

Python 3.9 or later, standard library only. ASF_TOOLS_SYSROOT (default "/") is the root under which
doctor reads the dpkg database; tests point it at a fixture.
Exit: 0 ok, 1 catalog errors, 2 usage or unreadable catalog.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import platform
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parent.parent
CATALOG = HERE / "catalog.json"
DATA_DIR_NAME = "agent-skills-foundation"
MANIFEST_NAME = "tools-manifest.json"

PLATFORMS = ("linux-x86_64", "linux-aarch64", "darwin-aarch64")
CHANNELS = ("telemetry", "crash", "update", "background")
CHANNEL_STATES = {"absent", "off", "off-via-launcher", "on", "unknown"}
STATUSES = ("none", "off", "off-via-launcher", "on", "unknown")
ACCEPTED = {"none", "off", "off-via-launcher"}
SOURCE_KINDS = {"github-release": ("repo", "tag"), "pypi": ("package", "identity"), "npm": ("package", "identity")}
DETECT_KEYS = {"commands", "dpkg", "homebrew", "pypi", "npm"}
NETWORK_STATES = {"none", "optional", "required", "unknown"}   # does the tool use the network when it runs (T1 P0)
NAME_RE = re.compile(r"^[a-z0-9][a-z0-9-]*$")
SHA_RE = re.compile(r"^[0-9a-f]{64}$")


class CatalogError(Exception):
    pass


def load_catalog(path: Path) -> dict:
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as err:
        raise CatalogError(f"cannot read catalog {path}: {err}") from err
    if not isinstance(data, dict):
        raise CatalogError(f"catalog {path} is not a JSON object")
    return data


# ---------------------------------------------------------------- check-catalog

def _strs(value) -> bool:
    return isinstance(value, list) and all(isinstance(v, str) and v for v in value)


def repo_skill_names(root: Path) -> set[str]:
    """Skill names from the one place that knows the layout (isolate.sh layout, AGENTS.md rule 9)."""
    script = root / "skills" / "skill-evaluator" / "scripts" / "isolate.sh"
    out = subprocess.run(["bash", str(script), "layout", str(root)], capture_output=True, text=True, check=True).stdout
    return {Path(parts[2]).name for parts in (line.split() for line in out.splitlines()) if len(parts) >= 3 and parts[0] == "skill"}


def check_tool(name: str, tool, errors: list[str]) -> None:
    def err(msg: str) -> None:
        errors.append(f"tool {name}: {msg}")

    if not NAME_RE.match(name):
        err("name must be lower-case letters, digits and hyphens")
    if not isinstance(tool, dict):
        err("must be an object"); return
    for key in ("license", "version"):
        if not isinstance(tool.get(key), str) or not tool.get(key):
            err(f"missing {key}")
    src = tool.get("source")
    if not isinstance(src, dict) or src.get("kind") not in SOURCE_KINDS:
        err(f"source.kind must be one of {', '.join(sorted(SOURCE_KINDS))}")
    else:
        for key in SOURCE_KINDS[src["kind"]]:
            if not isinstance(src.get(key), str) or not src.get(key):
                err(f"source.{key} is required for {src['kind']}")
    plats = tool.get("platforms")
    if not isinstance(plats, dict) or not plats:
        err("platforms must list at least one platform")
        plats = {}
    priv = tool.get("privacy") if isinstance(tool.get("privacy"), dict) else None
    if priv is None:
        err("missing privacy")
        priv = {}
    status = priv.get("status")
    evidence = priv.get("evidence") if isinstance(priv.get("evidence"), dict) else {}
    for plat, entry in plats.items():
        if plat not in PLATFORMS:
            err(f"unknown platform {plat} (allowed: {', '.join(PLATFORMS)})"); continue
        if not isinstance(entry, dict) or not isinstance(entry.get("asset"), str) or not entry.get("asset"):
            err(f"{plat}: missing asset"); continue
        if not isinstance(entry.get("sha256"), str) or not SHA_RE.match(entry["sha256"]):
            err(f"{plat}: sha256 must be 64 lower-case hex digits")
        if not isinstance(entry.get("verified"), bool):
            err(f"{plat}: verified must be true or false")
        elif entry["verified"] and (status not in ACCEPTED or not evidence.get("observation")):
            err(f"{plat}: verified without privacy evidence (status {status!r}, needs an accepted status and an observation)")
    detect = tool.get("detect")
    if not isinstance(detect, dict) or not _strs(detect.get("commands")):
        err("detect.commands must list at least one command")
    else:
        for key, value in detect.items():
            if key not in DETECT_KEYS or not _strs(value):
                err(f"detect.{key} must be one of {', '.join(sorted(DETECT_KEYS))} with a list of names")
    if status not in STATUSES:
        err(f"privacy.status must be one of {', '.join(STATUSES)}")
    channels = priv.get("channels")
    if not isinstance(channels, dict) or set(channels) != set(CHANNELS):
        err(f"privacy.channels must have exactly {', '.join(CHANNELS)}")
        channels = {}
    for ch, info in channels.items():
        state = info.get("state") if isinstance(info, dict) else None
        if state not in CHANNEL_STATES:
            err(f"privacy.channels.{ch}.state must be one of {', '.join(sorted(CHANNEL_STATES))}"); continue
        if state in ("off", "off-via-launcher") and not isinstance(info.get("disable"), dict):
            err(f"privacy.channels.{ch}: state {state} needs disable")
        if state in ("on", "unknown") and status in ACCEPTED:
            err(f"privacy.status {status} contradicts channel {ch} = {state}")
    for key in ("source", "observation"):
        value = evidence.get(key, [])
        if not isinstance(value, list) or not all(isinstance(v, str) and v for v in value):
            err(f"privacy.evidence.{key} must be a list of strings")
    claims = status in ACCEPTED or any(isinstance(e, dict) and e.get("verified") is True for e in plats.values())
    if claims and evidence.get("version") != tool.get("version"):
        err(f"privacy.evidence.version is {evidence.get('version')!r} but the tool is pinned at {tool.get('version')!r}; "
            "a new version needs new evidence (D28)")
    if status == "none":
        if any(isinstance(i, dict) and i.get("state") != "absent" for i in channels.values()):
            err("privacy.status none needs every channel absent")
        if not evidence.get("source") or not evidence.get("observation"):
            err("privacy.status none needs both source and observation evidence (D28)")
    if status == "off-via-launcher" and not any(
            isinstance(i, dict) and i.get("state") == "off-via-launcher" and isinstance(i.get("disable", {}).get("env"), dict)
            for i in channels.values()):
        err("privacy.status off-via-launcher needs a channel turned off by an environment variable")
    runtime = tool.get("runtime")
    if not isinstance(runtime, dict):
        err("missing runtime (network and writes)")
    else:
        net, writes = runtime.get("network"), runtime.get("writes")
        if net not in NETWORK_STATES:
            err(f"runtime.network must be one of {', '.join(sorted(NETWORK_STATES))}")
        if not _strs(writes) or not writes:
            err('runtime.writes must list the places the tool writes, ["none"], or ["unknown"]')
        if not isinstance(runtime.get("evidence"), list) or not all(isinstance(v, str) and v for v in runtime.get("evidence", [])):
            err("runtime.evidence must be a list of strings")
        net_known = net != "unknown"
        writes_known = isinstance(writes, list) and bool(writes) and "unknown" not in writes
        known = net_known and writes_known
        # Any value that is known is a claim, and a claim needs evidence, even when the other one is still unknown.
        if (net_known or writes_known) and not runtime.get("evidence"):
            err("runtime.network and runtime.writes need evidence when they are known")
        if claims and not known:
            err("a tool whose privacy is accepted or verified needs its runtime network and writes known (T1 P0)")
    adv = tool.get("advisories")
    if not isinstance(adv, list) or not all(isinstance(a, dict) and isinstance(a.get("id"), str) and a.get("id")
                                            and _strs(a.get("versions")) for a in adv):
        err("advisories must be a list of {id, versions, note}")
    if "min_version" in tool and (not isinstance(tool["min_version"], str) or not tool["min_version"]):
        err("min_version must be a version string")


def check_catalog(cat: dict, skill_names: set[str] | None, root: Path) -> list[str]:
    errors: list[str] = []
    if cat.get("schema") != 1:
        errors.append("schema must be 1")
    tools = cat.get("tools")
    if not isinstance(tools, dict) or not tools:
        return errors + ["tools must be a non-empty object"]
    for name, tool in tools.items():
        check_tool(name, tool, errors)
    caps = cat.get("capabilities") if isinstance(cat.get("capabilities"), dict) else {}
    for name, cap in caps.items():
        if not isinstance(cap, dict) or not isinstance(cap.get("description"), str):
            errors.append(f"capability {name}: needs a description"); continue
        if not isinstance(cap.get("tools"), list) or not isinstance(cap.get("alternatives"), list):
            errors.append(f"capability {name}: tools and alternatives must be lists"); continue
        if not cap["tools"] and not cap["alternatives"]:
            errors.append(f"capability {name}: needs a tool or an alternative")
        for t in cap["tools"]:
            if t not in tools:
                errors.append(f"capability {name}: unknown tool {t}")
    skills = cat.get("skills") if isinstance(cat.get("skills"), dict) else {}
    for name, needs in skills.items():
        if skill_names is not None and name not in skill_names:
            errors.append(f"skill {name}: no such skill in the repository")
        if not isinstance(needs, list) or not needs:
            errors.append(f"skill {name}: needs must be a non-empty list"); continue
        for need in needs:
            if not isinstance(need, dict) or need.get("capability") not in caps:
                errors.append(f"skill {name}: unknown capability {need.get('capability') if isinstance(need, dict) else need}")
            elif not isinstance(need.get("required"), bool) or not isinstance(need.get("when_missing"), str):
                errors.append(f"skill {name}: each need has required (true/false) and when_missing")
    toolsets = cat.get("toolsets") if isinstance(cat.get("toolsets"), dict) else {}
    for name, members in toolsets.items():
        if not _strs(members) or not members:
            errors.append(f"toolset {name}: must list tools"); continue
        for t in members:
            if t not in tools:
                errors.append(f"toolset {name}: unknown tool {t}")
    profiles = cat.get("profiles") if isinstance(cat.get("profiles"), dict) else {}
    for name, prof in profiles.items():
        if not isinstance(prof, dict) or not _strs(prof.get("toolsets")):
            errors.append(f"profile {name}: must list toolsets"); continue
        for ts in prof["toolsets"]:
            if ts not in toolsets:
                errors.append(f"profile {name}: unknown toolset {ts}")
        if not isinstance(prof.get("example"), str) or not (root / prof["example"]).is_dir():
            errors.append(f"profile {name}: example folder not found: {prof.get('example')}")
    for section in ("capabilities", "skills", "toolsets", "profiles"):
        if not isinstance(cat.get(section), dict):
            errors.append(f"{section} must be an object")
    return errors


def cmd_check_catalog(args) -> int:
    try:
        cat = load_catalog(Path(args.catalog))
    except CatalogError as err:
        print(f"tool catalog: {err}", file=sys.stderr)
        return 2
    root = Path(args.root).resolve()
    errors = check_catalog(cat, repo_skill_names(root), root)
    for e in errors:
        print(f"tool catalog: {e}")
    if errors:
        return 1
    print(f"tool catalog: {len(cat['tools'])} tools, {len(cat['capabilities'])} capabilities, "
          f"{len(cat['toolsets'])} toolsets ok")
    return 0


# ---------------------------------------------------------------- doctor (read-only)

def current_platform() -> str:
    system = platform.system().lower()
    machine = platform.machine().lower()
    machine = {"amd64": "x86_64", "arm64": "aarch64"}.get(machine, machine)
    return f"{system}-{machine}"


def version_key(version: str) -> list[int]:
    return [int(n) for n in re.findall(r"\d+", version)]


def upstream_version(version: str, source: str) -> str:
    if source.startswith("dpkg"):
        version = re.sub(r"^\d+:", "", version).split("-")[0].split("+")[0]
    return version


def find_command(names: list[str], path_env: str) -> tuple[str, Path] | None:
    for directory in path_env.split(os.pathsep):
        if not directory:
            continue
        for name in names:
            candidate = Path(directory) / name
            if os.path.lexists(candidate):
                return name, candidate
    return None


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for block in iter(lambda: f.read(1 << 16), b""):
            h.update(block)
    return h.hexdigest()


def data_dir() -> Path:
    base = os.environ.get("XDG_DATA_HOME") or str(Path.home() / ".local" / "share")
    return Path(base) / DATA_DIR_NAME


def read_manifest() -> tuple[dict | None, str | None]:
    path = data_dir() / MANIFEST_NAME
    if not path.exists():
        return None, None
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        if not isinstance(data, dict) or not isinstance(data.get("tools"), dict):
            raise ValueError("no tools object")
        return data, None
    except (OSError, ValueError) as err:
        return None, f"tool manifest {path} is unreadable ({err}); treated as absent, nothing changed"


def from_manifest(tool: str, cmd_path: Path, manifest: dict | None):
    entry = (manifest or {}).get("tools", {}).get(tool)
    if not isinstance(entry, dict) or os.path.abspath(entry.get("launcher", "")) != os.path.abspath(cmd_path):
        return None
    files = entry.get("files") if isinstance(entry.get("files"), dict) else {}
    intact = bool(files) and all(Path(p).is_file() and sha256_file(Path(p)) == sha for p, sha in files.items())
    return entry.get("version"), "foundation", ("foundation" if intact else "conflict")


def from_dpkg(packages: list[str], paths: list[Path]):
    base = Path(os.environ.get("ASF_TOOLS_SYSROOT", "/")) / "var" / "lib" / "dpkg"
    wanted = {str(p) for p in paths}
    for pkg in packages:
        lists = sorted((base / "info").glob(f"{pkg}.list")) + sorted((base / "info").glob(f"{pkg}:*.list"))
        for lst in lists:
            try:
                owned = set(lst.read_text(encoding="utf-8", errors="replace").splitlines())
            except OSError:
                continue
            if wanted & owned:
                return dpkg_version(base / "status", pkg), f"dpkg:{pkg}"
    return None


def dpkg_version(status: Path, pkg: str) -> str | None:
    try:
        text = status.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return None
    for block in text.split("\n\n"):
        fields = dict(line.split(": ", 1) for line in block.splitlines() if ": " in line and not line.startswith(" "))
        if fields.get("Package") == pkg and "installed" in fields.get("Status", ""):
            return fields.get("Version")
    return None


def from_homebrew(real: Path, formulas: list[str]):
    parts = real.parts
    if "Cellar" in parts:
        i = parts.index("Cellar")
        if len(parts) > i + 2 and parts[i + 1] in formulas:
            return parts[i + 2], f"homebrew:{parts[i + 1]}"
    return None


def norm_dist(name: str) -> str:
    return re.sub(r"[-_.]+", "-", name).lower()


def from_pypi(real: Path, dists: list[str]):
    wanted = {norm_dist(d) for d in dists}
    for env in list(real.parents)[:4]:
        if not (env / "pyvenv.cfg").is_file():
            continue
        for meta in sorted(env.glob("lib/python*/site-packages/*.dist-info/METADATA")):
            name = version = None
            try:
                text = meta.read_text(encoding="utf-8", errors="replace")
            except OSError:
                continue   # another package's metadata; the wanted one may still be readable
            for line in text.splitlines():
                if line.startswith("Name: "):
                    name = line[6:].strip()
                elif line.startswith("Version: "):
                    version = line[9:].strip()
                elif not line.strip():
                    break
            if name and norm_dist(name) in wanted:
                return version, f"pypi:{name}"
    return None


def from_npm(real: Path, packages: list[str]):
    parts = real.parts
    if "node_modules" not in parts:
        return None
    i = len(parts) - 1 - parts[::-1].index("node_modules")
    if len(parts) <= i + 1:
        return None
    pkg = "/".join(parts[i + 1:i + 3]) if parts[i + 1].startswith("@") else parts[i + 1]
    if pkg not in packages:
        return None
    try:
        version = json.loads((Path(*parts[:i + 1]) / pkg / "package.json").read_text(encoding="utf-8")).get("version")
    except (OSError, ValueError):
        version = None
    return version, f"npm:{pkg}"


def foundation_privacy_gaps(tool: dict, entry, launcher: Path, plat: str) -> list[str]:
    """What keeps a Foundation install of the pinned version from inheriting the catalog's privacy status (D21, D28):
    the evidence covers one artifact on verified platforms, and the launcher that turns channels off must be hashed."""
    gaps = []
    pinned = tool["platforms"].get(plat)
    if not isinstance(pinned, dict):
        gaps.append(f"the catalog pins no artifact for {plat}")
    elif pinned.get("verified") is not True:
        gaps.append(f"the catalog has not verified the pinned release on {plat}")
    entry = entry if isinstance(entry, dict) else {}
    if entry.get("platform") != plat:
        gaps.append(f"the manifest does not record this install as built for {plat}")
    elif not isinstance(pinned, dict) or entry.get("artifact_sha256") != pinned.get("sha256"):
        gaps.append("the manifest's artifact SHA-256 is not the pinned artifact's")
    files = entry.get("files") if isinstance(entry.get("files"), dict) else {}
    if os.path.abspath(launcher) not in {os.path.abspath(p) for p in files}:
        gaps.append("the launcher is not among the files the manifest hashes")
    return gaps


def inspect_one(name: str, tool: dict, manifest: dict | None, path_env: str) -> dict:
    """inspect_tool, but a file doctor cannot read makes only this tool unknown; the others are still reported (T1)."""
    try:
        return inspect_tool(name, tool, manifest, path_env)
    except OSError as error:
        return {"tool": name, "state": "unknown", "command": None, "path": None, "version": None, "source": None,
                "owner": None, "pinned": tool["version"], "privacy": "unknown", "catalog_privacy": tool["privacy"]["status"],
                "advisories": [], "notes": [f"could not read what doctor needs for this tool ({error}); nothing changed"]}


def inspect_tool(name: str, tool: dict, manifest: dict | None, path_env: str) -> dict:
    detect = tool["detect"]
    report = {"tool": name, "state": "missing", "command": None, "path": None, "version": None, "source": None,
              "owner": None, "pinned": tool["version"], "privacy": None, "catalog_privacy": tool["privacy"]["status"],
              "advisories": [], "notes": []}
    found = find_command(detect["commands"], path_env)
    if not found:
        return report
    report["command"], path = found[0], found[1]
    report["path"] = str(path)
    real = Path(os.path.realpath(path))
    if not real.is_file() or not os.access(real, os.X_OK):
        report["state"], report["privacy"] = "unknown", "unknown"
        report["notes"].append(f"{path} does not resolve to an executable file")
        return report
    report["state"] = "present"
    result = (from_manifest(name, path, manifest)
              or from_dpkg(detect.get("dpkg", []), [path, real])
              or from_homebrew(real, detect.get("homebrew", []))
              or from_pypi(real, detect.get("pypi", []))
              or from_npm(real, detect.get("npm", [])))
    if result:
        report["version"], report["source"] = result[0], result[1]
        report["owner"] = result[2] if len(result) > 2 else "user"
        if not report["version"]:
            report["notes"].append(f"version unknown: {report['source']} metadata has no version for it")
    else:
        report["source"], report["owner"] = "unknown", "user"
        report["notes"].append("version unknown: no package-manager metadata for this file, and doctor does not run tools")
    if report["owner"] == "conflict":
        report["notes"].append("the Foundation manifest lists this tool but its files changed; nothing was touched")
    if report["owner"] == "user":
        report["notes"].append("installed outside the Foundation: doctor only reports it and changes nothing")
    # The catalog's evidence covers the pinned release artifact only (D28), so only the Foundation's intact install of
    # that version inherits it. Any other build or version is unknown, whatever the catalog says.
    cat_status = tool["privacy"]["status"]
    gaps = foundation_privacy_gaps(tool, (manifest or {}).get("tools", {}).get(name), path, current_platform()) \
        if report["owner"] == "foundation" and report["version"] == tool["version"] else None
    if gaps == []:
        report["privacy"] = cat_status
    elif gaps:
        report["privacy"] = "unknown"
        report["notes"] += [f"privacy unknown: {g}" for g in gaps]
    else:
        report["privacy"] = "unknown"
        if cat_status != "unknown":
            report["notes"].append(f"the catalog's privacy evidence ({cat_status}) covers only the pinned release "
                                   f"{tool['version']} installed by the Foundation; this install is not covered")
        if report["owner"] == "foundation":
            report["notes"].append(f"the Foundation install is {report['version']}, not the pin {tool['version']}; "
                                   "update it with the tool manager")
    if report["version"]:
        version = upstream_version(report["version"], report["source"])
        if tool.get("min_version") and version_key(version) < version_key(tool["min_version"]):
            report["state"] = "incompatible"
            report["notes"].append(f"older than the minimum {tool['min_version']}")
        for adv in tool.get("advisories", []):
            if version in adv["versions"]:
                report["advisories"].append(f"{adv['id']}: {adv.get('note', '')}".rstrip(": "))
    return report


def select_tools(cat: dict, args) -> tuple[list[str], list[str]]:
    """Return (tool names, lines describing the skill's needs)."""
    names: list[str] = []
    needs_lines: list[str] = []
    for t in args.tool or []:
        if t not in cat["tools"]:
            raise CatalogError(f"unknown tool {t}")
        names.append(t)
    toolsets = list(args.toolset or [])
    for p in args.profile or []:
        if p not in cat["profiles"]:
            raise CatalogError(f"unknown profile {p}")
        toolsets += cat["profiles"][p]["toolsets"]
    for ts in toolsets:
        if ts not in cat["toolsets"]:
            raise CatalogError(f"unknown toolset {ts}")
        names += cat["toolsets"][ts]
    for s in args.skill or []:
        if s not in cat["skills"]:
            needs_lines.append(f"skill {s}: needs no tool from the catalog")
            continue
        for need in cat["skills"][s]:
            cap = cat["capabilities"][need["capability"]]
            kind = "required" if need["required"] else "optional"
            alt = "; or " + "; or ".join(cap["alternatives"]) if cap["alternatives"] else ""
            needs_lines.append(f"skill {s}: needs {need['capability']} ({kind}): {', '.join(cap['tools'])}{alt}. "
                               f"If missing: {need['when_missing']}")
            names += cap["tools"]
    if not (args.tool or args.toolset or args.profile or args.skill):
        names = list(cat["tools"])
    return list(dict.fromkeys(names)), needs_lines


def cmd_doctor(args) -> int:
    try:
        cat = load_catalog(Path(args.catalog))
        names, needs_lines = select_tools(cat, args)
    except CatalogError as err:
        print(f"doctor: {err}", file=sys.stderr)
        return 2
    manifest, manifest_note = read_manifest()
    plat = current_platform()
    path_env = os.environ.get("PATH", "")
    reports = [inspect_one(n, cat["tools"][n], manifest, path_env) for n in names]
    if args.json:
        print(json.dumps({"platform": plat, "manifest_note": manifest_note, "needs": needs_lines,
                          "advisories_reviewed": cat.get("meta", {}).get("advisories_reviewed", False),
                          "tools": reports}, indent=2, ensure_ascii=False))
        return 0
    print("Tool doctor (read-only: no tool run, no file written, no network)")
    supported = "supported" if plat in PLATFORMS else "not supported for managed install"
    print(f"Platform: {plat} ({supported})")
    if manifest_note:
        print(f"Note: {manifest_note}")
    if not cat.get("meta", {}).get("advisories_reviewed", False):
        print("Note: the catalog's advisories have not been reviewed yet; no advisory warning means nothing.")
    for line in needs_lines:
        print(line)
    for r in reports:
        version = r["version"] or ("unknown" if r["state"] != "missing" else "-")
        print(f"{r['tool']:<14} {r['state']:<12} version={version:<10} pinned={r['pinned']:<8} "
              f"source={r['source'] or '-'} owner={r['owner'] or '-'} privacy={r['privacy'] or '-'} "
              f"(pinned release: {r['catalog_privacy']})"
              + (f" path={r['path']}" if r["path"] else ""))
        for adv in r["advisories"]:
            print(f"  WARNING advisory {adv}")
        for note in r["notes"]:
            print(f"  {note}")
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="tools.py", description="Foundation tool manager (P0: doctor, check-catalog).")
    sub = parser.add_subparsers(dest="cmd", required=True)
    doc = sub.add_parser("doctor", help="read-only report of catalog tools on this machine")
    doc.add_argument("--catalog", default=str(CATALOG))
    doc.add_argument("--tool", action="append")
    doc.add_argument("--toolset", action="append")
    doc.add_argument("--profile", action="append")
    doc.add_argument("--skill", action="append")
    doc.add_argument("--json", action="store_true")
    chk = sub.add_parser("check-catalog", help="validate the catalog")
    chk.add_argument("--catalog", default=str(CATALOG))
    chk.add_argument("--root", default=str(REPO_ROOT))
    args = parser.parse_args(argv)
    return cmd_doctor(args) if args.cmd == "doctor" else cmd_check_catalog(args)


if __name__ == "__main__":
    sys.exit(main())
