#!/usr/bin/env python3
"""Tool manager of the Foundation (T1). Design: docs/openspecs/prompt-base-lessons/design.md.

P0 commands:
  doctor        report which catalog tools are on this machine. Read-only: it never runs a tool,
                never writes a file, never uses the network, and never calls a model or an agent CLI.
  check-catalog validate catalog.json (run by `make verify`).
P1 commands (design.md sections 5 and 6):
  plan          show what installing a tool or a toolset would do, and why it would be refused. Read-only.
  install       the same plan, then one consent typed by the user, then download, SHA-256 check before
                unpacking, launcher, doctor check, manifest. Any failure removes what this run created.
                The download is the only network use of the tool manager (D20); doctor and plan never use it.
  update        move a tool the Foundation installed to the catalog's pin: the new version is installed beside the old
                one, checked, and only then do the launchers switch. A failure restores the old launchers.
  remove        delete the files the manifest lists, only while their SHA-256 still matches and only inside the
                Foundation's data folder. A file you changed is kept and reported.

Python 3.9 or later, standard library only. ASF_TOOLS_SYSROOT (default "/") is the root under which
doctor reads the dpkg database; tests point it at a fixture.
Exit: 0 ok, 1 catalog errors or a refused or failed install, 2 usage or unreadable catalog.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import platform
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import time
import zipfile
from pathlib import Path, PurePosixPath

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parent.parent
CATALOG = HERE / "catalog.json"
CATALOG_SCHEMA = 2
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
    observations = evidence.get("observation")
    if not isinstance(observations, dict):
        err("privacy.evidence.observation must be an object keyed by platform")
        observations = {}
    for plat in observations:
        if plat not in plats:
            err(f"{plat}: observation has no corresponding platform pin")
    for plat, entry in plats.items():
        if plat not in PLATFORMS:
            err(f"unknown platform {plat} (allowed: {', '.join(PLATFORMS)})"); continue
        if not isinstance(entry, dict) or not isinstance(entry.get("asset"), str) or not entry.get("asset"):
            err(f"{plat}: missing asset"); continue
        if not isinstance(entry.get("sha256"), str) or not SHA_RE.match(entry["sha256"]):
            err(f"{plat}: sha256 must be 64 lower-case hex digits")
        if not isinstance(entry.get("verified"), bool):
            err(f"{plat}: verified must be true or false")
        elif entry["verified"] and (status not in ACCEPTED or plat not in observations):
            err(f"{plat}: verified without privacy evidence (needs an accepted status and an observation on this platform)")
        if plat not in observations:
            continue
        observed = observations[plat]
        if not isinstance(observed, dict):
            err(f"{plat}: observation must be an object")
            continue
        if observed.get("version") != tool.get("version"):
            err(f"{plat}: observation.version must match the pinned tool version")
        if observed.get("artifact_sha256") != entry.get("sha256"):
            err(f"{plat}: observation.artifact_sha256 must match the pinned artifact")
        reports = observed.get("reports")
        if not reports or not _strs(reports) or not all(r.strip() for r in reports):
            err(f"{plat}: observation.reports must name at least one report and contain no blank entries")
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
    sources = evidence.get("source", [])
    if not _strs(sources) or not all(s.strip() for s in sources):
        err("privacy.evidence.source must be a list of nonblank strings")
    claims = status in ACCEPTED or any(isinstance(e, dict) and e.get("verified") is True for e in plats.values())
    if claims and evidence.get("version") != tool.get("version"):
        err(f"privacy.evidence.version is {evidence.get('version')!r} but the tool is pinned at {tool.get('version')!r}; "
            "a new version needs new evidence (D28)")
    if status == "none":
        if any(isinstance(i, dict) and i.get("state") != "absent" for i in channels.values()):
            err("privacy.status none needs every channel absent")
        if not sources or not observations:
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
    if cat.get("schema") != CATALOG_SCHEMA:
        errors.append(f"schema must be {CATALOG_SCHEMA}")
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
        # doctor accepts a standalone catalog; a verified flag alone is not evidence.
        check_tool(name, tool, gaps)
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
        if cat.get("schema") != CATALOG_SCHEMA:
            raise CatalogError(f"schema must be {CATALOG_SCHEMA}")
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


# ---------------------------------------------------------------- plan and install (P1a)

ARCHIVE_SUFFIXES = (".tar.gz", ".tgz", ".tar.xz", ".zip")
UNSUPPORTED_SUFFIXES = (".whl", ".bz2", ".zst", ".7z", ".deb", ".rpm", ".pkg", ".dmg", ".msi")
MAX_BYTES = 1 << 30          # largest artifact or unpacked file the installer accepts
FETCH_TIMEOUT = 60
LAUNCHER_MARK = "# agent-skills-foundation launcher"
ENV_NAME_RE = re.compile(r"^[A-Z_][A-Z0-9_]*$")
USER_AGENT = "agent-skills-foundation-tool-manager"


class InstallError(Exception):
    pass


def release_url(tool: dict, asset: str) -> str | None:
    src = tool["source"]
    if src["kind"] != "github-release":
        return None
    return f"https://github.com/{src['repo']}/releases/download/{src['tag']}/{asset}"


def launcher_env(tool: dict) -> tuple[dict, list[str]]:
    """Variables the launcher exports to keep the channels off, and the reasons it cannot (config-only disables)."""
    env: dict = {}
    problems: list[str] = []
    for ch, info in tool["privacy"]["channels"].items():
        if info.get("state") not in ("off", "off-via-launcher"):
            continue
        values = info.get("disable", {}).get("env")
        if not isinstance(values, dict) or not values:
            problems.append(f"channel {ch} is turned off by configuration, which the installer does not apply yet")
            continue
        for key, value in values.items():
            if not ENV_NAME_RE.match(str(key)) or not isinstance(value, str):
                problems.append(f"channel {ch}: {key!r} is not a usable environment setting")
            else:
                env[key] = value
    return env, problems


def load_manifest_strict() -> dict:
    """The manifest to extend. Absent is a fresh one; present but unreadable stops everything (design section 6)."""
    path = data_dir() / MANIFEST_NAME
    if not os.path.lexists(path):
        return {"schema": 1, "tools": {}}
    manifest, note = read_manifest()
    if manifest is None:
        raise InstallError(f"{note}. Nothing was changed; fix or move that file first")
    manifest.setdefault("schema", 1)
    return manifest


def gate_tool(name: str, tool: dict, plat: str) -> tuple[list[str], dict | None, dict]:
    """Why this pinned release cannot be installed on this platform (D28), the artifact pin, and the launcher settings."""
    why: list[str] = []
    if plat not in PLATFORMS:
        why.append(f"{plat} is not a supported platform for managed install")
        entry = None
    else:
        entry = tool["platforms"].get(plat)
    if tool["source"]["kind"] != "github-release":
        why.append(f"the installer handles github-release sources only; this tool is {tool['source']['kind']}")
    if entry is None:
        why.append(f"the catalog pins no artifact for {plat}")
    elif entry.get("verified") is not True:
        why.append(f"the pinned release is not verified on {plat} (D28)")
    errors: list[str] = []
    check_tool(name, tool, errors)
    if errors:
        why.append("the catalog entry is incomplete: " + "; ".join(errors[:2]))
    if tool["privacy"]["status"] not in ACCEPTED:
        why.append(f"privacy status {tool['privacy']['status']} is not one of {', '.join(sorted(ACCEPTED))}")
    env, env_problems = launcher_env(tool)
    why.extend(env_problems)
    if entry is not None and entry["asset"].endswith(UNSUPPORTED_SUFFIXES):
        why.append(f"the installer cannot unpack {entry['asset']}")
    return why, entry, env


def inside_data(path: Path) -> bool:
    """True when path is under the Foundation's data folder, symlinks resolved. A manifest is data a user can edit,
    so nothing it lists is touched unless it passes this."""
    root = os.path.realpath(data_dir())
    real = os.path.join(os.path.realpath(os.path.dirname(path)), os.path.basename(path))
    return real.startswith(root + os.sep)


def file_intact(path: Path, sha: str) -> bool:
    return path.is_file() and not path.is_symlink() and sha256_file(path) == sha


def plan_tool(name: str, tool: dict, plat: str, manifest: dict) -> dict:
    """What install would do for one tool: action install, present (already ours) or refuse, with the reasons."""
    why, entry, env = gate_tool(name, tool, plat)
    out = {"tool": name, "action": "install", "reasons": why, "url": release_url(tool, entry["asset"]) if entry else None,
           "entry": entry, "env": env}
    root = data_dir()
    bindir = root / "bin"
    mine = manifest["tools"].get(name)
    if isinstance(mine, dict):
        if mine.get("version") == tool["version"] and not why:
            report = inspect_one(name, tool, manifest, str(bindir))
            if report["owner"] == "foundation":
                out["action"] = "present"
                return out
            why.append("the manifest lists this tool but its files changed; nothing was touched")
        elif mine.get("version") != tool["version"]:
            why.append(f"already installed by the Foundation at {mine.get('version')}; `update` moves it to the pin")
        else:
            why.append("already installed by the Foundation")
    else:
        report = inspect_one(name, tool, manifest, str(bindir) + os.pathsep + os.environ.get("PATH", ""))
        if report["state"] != "missing":
            why.append(f"already on this machine outside the Foundation ({report['path']}); the tool manager only reports it")
        for cmd in tool["detect"]["commands"]:
            if os.path.lexists(bindir / cmd):
                why.append(f"{bindir / cmd} exists and the manifest does not list it; it is not overwritten")
        if os.path.lexists(root / "tools" / name / tool["version"]):
            why.append(f"{root / 'tools' / name / tool['version']} exists and the manifest does not list it; it is not overwritten")
    if why:
        out["action"] = "refuse"
    return out


def select_install_targets(cat: dict, args) -> tuple[str, list[str]]:
    if args.tool:
        if args.tool not in cat["tools"]:
            raise CatalogError(f"unknown tool {args.tool}")
        return args.tool, [args.tool]
    if args.toolset not in cat["toolsets"]:
        raise CatalogError(f"unknown toolset {args.toolset}")
    return args.toolset, list(cat["toolsets"][args.toolset])


def show_plan(cat: dict, names: list[str], plans: list[dict], plat: str) -> None:
    print(f"Platform: {plat}. Data folder: {data_dir()}")
    for name, plan in zip(names, plans):
        tool = cat["tools"][name]
        src = tool["source"]
        print(f"\n{name} {tool['version']} ({src['kind']} {src.get('repo') or src.get('package')})")
        entry = plan["entry"]
        if entry:
            print(f"  artifact: {entry['asset']}")
            print(f"  from:     {plan['url'] or '-'}")
            print(f"  SHA-256:  {entry['sha256']}")
        print("  size:     not recorded in the catalog; known after the download")
        print(f"  sends:    privacy status {tool['privacy']['status']}; " + ", ".join(
            f"{ch}={info.get('state')}" for ch, info in tool["privacy"]["channels"].items()))
        for ch, info in tool["privacy"]["channels"].items():
            note = info.get("note") or info.get("notes")
            if note:
                print(f"            {ch}: {note}")
        if plan["env"]:
            print("  launcher: exports " + ", ".join(f"{k}={v}" for k, v in sorted(plan["env"].items())) + " before the tool runs")
        print("  install channel: the download contacts github.com; GitHub and its CDN see your IP address "
              f"and the User-Agent {USER_AGENT}")
        if plan["action"] == "install":
            print(f"  will create: {data_dir() / 'tools' / name / tool['version']}/ and the launchers in {data_dir() / 'bin'}/")
        elif plan["action"] == "update":
            print(f"  update: {plan['from']} -> {tool['version']}. The new version goes to "
                  f"{data_dir() / 'tools' / name / tool['version']}/, is checked, and only then do the launchers switch; "
                  "the old version's files are removed afterwards.")
        elif plan["action"] == "present":
            print("  already installed by the Foundation at this version; nothing to do")
        elif plan["action"] == "current":
            print("  already at the pinned version; nothing to do")
        for reason in plan["reasons"]:
            print(f"  {'REFUSED' if plan['action'] == 'refuse' else 'NOTE'}: {reason}")


def fetch_artifact(url: str, dest: Path) -> None:
    """The only network use of the tool manager (D20): one HTTPS download, run by `install` after the user's consent."""
    if not url.startswith("https://"):
        raise InstallError(f"refusing a download that is not HTTPS: {url}")
    import urllib.error
    import urllib.request
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(request, timeout=FETCH_TIMEOUT) as response, open(dest, "wb") as out:
            total = 0
            for block in iter(lambda: response.read(1 << 16), b""):
                total += len(block)
                if total > MAX_BYTES:
                    raise InstallError(f"the download is larger than {MAX_BYTES} bytes; stopped")
                out.write(block)
    except (OSError, urllib.error.URLError, ValueError) as err:
        raise InstallError(f"could not download {url}: {err}") from err


def obtain_artifact(plan: dict, args, tmp: Path) -> Path:
    dest = tmp / "artifact"
    if args.artifacts_dir:
        src = Path(args.artifacts_dir) / plan["entry"]["asset"]
        if not src.is_file():
            raise InstallError(f"{src} is not a file; nothing was written")
        if src.stat().st_size > MAX_BYTES:
            raise InstallError(f"{src} is larger than {MAX_BYTES} bytes")
        shutil.copyfile(src, dest)   # hash and unpack the private copy, not a file that may change underneath us
    else:
        fetch_artifact(plan["url"], dest)
    return dest


def write_new(path: Path, source, created: list[tuple[str, Path]], mode: int) -> None:
    """Create path (never replace one), copy bytes from a file object, record it for rollback."""
    with open(path, "xb") as out:
        created.append(("file", path))
        total = 0
        for block in iter(lambda: source.read(1 << 16), b""):
            total += len(block)
            if total > MAX_BYTES:
                raise InstallError(f"{path.name} is larger than {MAX_BYTES} bytes; stopped")
            out.write(block)
    os.chmod(path, mode)


def make_dirs(path: Path, created: list[tuple[str, Path]]) -> None:
    missing = []
    probe = path
    while not probe.exists():
        missing.append(probe)
        probe = probe.parent
    for directory in reversed(missing):
        os.mkdir(directory, 0o755)
        created.append(("dir", directory))


def unpack_commands(tool: dict, asset: str, artifact: Path, dest: Path, created: list[tuple[str, Path]]) -> dict[str, Path]:
    """Write only the regular files named after the tool's commands, each to a path this function chooses.
    No member path from the archive is ever used, so an archive cannot write elsewhere."""
    commands = tool["detect"]["commands"]
    found: dict[str, Path] = {}

    def take(base: str, source) -> None:
        if base in found:
            raise InstallError(f"the archive holds more than one file named {base}; not guessing which")
        found[base] = dest / base
        write_new(dest / base, source, created, 0o755)

    if asset.endswith(".zip"):
        with zipfile.ZipFile(artifact) as zf:
            for info in zf.infolist():
                base = PurePosixPath(info.filename).name
                is_link = (info.external_attr >> 16) & 0o170000 == 0o120000
                if info.is_dir() or is_link or base not in commands:
                    continue
                with zf.open(info) as source:
                    take(base, source)
    elif asset.endswith(ARCHIVE_SUFFIXES):
        with tarfile.open(artifact, "r:*") as tf:
            for member in tf:
                base = PurePosixPath(member.name).name
                if not member.isfile() or base not in commands:
                    continue
                source = tf.extractfile(member)
                if source is not None:
                    with source:
                        take(base, source)
    else:
        with open(artifact, "rb") as source:
            take(commands[0], source)
    if not found:
        raise InstallError(f"{asset} holds no regular file named {' or '.join(commands)}")
    return found


def write_launcher(path: Path, real: Path, env: dict, created: list[tuple[str, Path]]) -> None:
    import io
    lines = ["#!/bin/sh", f"{LAUNCHER_MARK}: {real.name}"]
    lines += [f"export {key}={shell_quote(value)}" for key, value in sorted(env.items())]
    lines.append(f"exec {shell_quote(str(real))} \"$@\"")
    write_new(path, io.BytesIO(("\n".join(lines) + "\n").encode("utf-8")), created, 0o755)


def shell_quote(value: str) -> str:
    return "'" + value.replace("'", "'\"'\"'") + "'"


def swap_launcher(target: Path, real: Path, env: dict, created: list[tuple[str, Path]], restores: list) -> None:
    """Replace a launcher the Foundation wrote, keeping its old bytes so a failed update can put them back."""
    restores.append((target, target.read_bytes(), target.stat().st_mode & 0o777))
    staged = target.with_name(f".{target.name}.asf-new")
    write_launcher(staged, real, env, created)
    os.replace(staged, target)


def restore_launchers(restores: list) -> None:
    for target, data, mode in reversed(restores):
        staged = target.with_name(f".{target.name}.asf-old")
        try:
            staged.write_bytes(data)
            os.chmod(staged, mode)
            os.replace(staged, target)
        except OSError:
            pass


def prune_empty(paths: list[Path]) -> None:
    """Remove the folders left empty above the removed files, never the data folder itself."""
    root = Path(os.path.realpath(data_dir()))
    for path in paths:
        directory = path.parent
        while inside_data(directory / "x") and Path(os.path.realpath(directory)) != root:
            try:
                os.rmdir(directory)
            except OSError:
                break
            directory = directory.parent


def remove_listed_files(entry: dict, skip=frozenset()) -> tuple[list[str], list[tuple[str, str]]]:
    """Delete the manifest's files that are still exactly what the Foundation wrote and lie inside its data folder.
    Anything else is kept and returned with the reason."""
    removed: list[str] = []
    kept: list[tuple[str, str]] = []
    files = entry.get("files") if isinstance(entry.get("files"), dict) else {}
    for name, sha in files.items():
        path = Path(name)
        if name in skip or not os.path.lexists(path):
            continue
        if not inside_data(path):
            kept.append((name, "outside the Foundation's data folder"))
        elif not file_intact(path, sha):
            kept.append((name, "changed since the Foundation wrote it"))
        else:
            os.unlink(path)
            removed.append(name)
    prune_empty([Path(n) for n in removed])
    return removed, kept


def rollback(created: list[tuple[str, Path]]) -> None:
    for kind, path in reversed(created):
        try:
            if kind == "file":
                os.unlink(path)
            else:
                os.rmdir(path)   # only an empty folder this run created
        except OSError:
            pass


def save_manifest(manifest: dict) -> None:
    root = data_dir()
    root.mkdir(parents=True, exist_ok=True)
    tmp = root / f".{MANIFEST_NAME}.{os.getpid()}.tmp"
    try:
        tmp.write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n", encoding="utf-8")
        os.replace(tmp, root / MANIFEST_NAME)
    finally:
        if tmp.exists():
            tmp.unlink()


def install_tool(name: str, tool: dict, plan: dict, label, manifest: dict, args, old: dict | None = None) -> None:
    """Design section 6, steps 3 to 6, for one tool; with `old` (the manifest entry), the update flow. A failure removes
    what this call created, puts the old launchers back and leaves the manifest alone."""
    entry, plat = plan["entry"], current_platform()
    created: list[tuple[str, Path]] = []
    restores: list = []
    tmp = Path(tempfile.mkdtemp(prefix="asf-tools-"))
    try:
        artifact = obtain_artifact(plan, args, tmp)
        if sha256_file(artifact) != entry["sha256"]:
            raise InstallError(f"the SHA-256 of {entry['asset']} is not the pinned one; nothing was unpacked or written")
        root = data_dir()
        real_dir, bindir = root / "tools" / name / tool["version"], root / "bin"
        make_dirs(real_dir, created)
        make_dirs(bindir, created)
        binaries = unpack_commands(tool, entry["asset"], artifact, real_dir, created)
        launchers = {}
        for cmd, real in binaries.items():
            launchers[cmd] = bindir / cmd
            if old is not None and str(launchers[cmd]) in old["files"]:
                swap_launcher(launchers[cmd], real, plan["env"], created, restores)
            else:
                write_launcher(launchers[cmd], real, plan["env"], created)
        first = next(cmd for cmd in tool["detect"]["commands"] if cmd in launchers)
        files = {str(p): sha256_file(p) for p in list(binaries.values()) + list(launchers.values())}
        candidate = json.loads(json.dumps(manifest))
        candidate["tools"][name] = {
            "version": tool["version"], "source": tool["source"], "platform": plat,
            "artifact_sha256": entry["sha256"], "launcher": str(launchers[first]), "files": files,
            "toolsets": list(old.get("toolsets", [])) if old else ([label] if label else []),
            "direct": bool(old.get("direct", not old.get("toolsets"))) if old else label is None,
            "installed": time.strftime("%Y-%m-%d", time.gmtime()), "privacy": tool["privacy"]["status"]}
        report = inspect_one(name, tool, candidate, str(bindir))
        if report["owner"] != "foundation" or report["privacy"] not in ACCEPTED:
            detail = "; ".join(report["notes"]) or f"owner {report['owner']}"
            raise InstallError(f"doctor reports privacy {report['privacy']} after the install ({detail}); it was undone")
        save_manifest(candidate)
        manifest.clear()
        manifest.update(candidate)
    except BaseException:
        restore_launchers(restores)
        rollback(created)
        raise
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def prepare_install(args) -> tuple[dict, str, list[str], list[dict], dict]:
    cat = load_catalog(Path(args.catalog))
    if cat.get("schema") != CATALOG_SCHEMA:
        raise CatalogError(f"schema must be {CATALOG_SCHEMA}")
    label, names = select_install_targets(cat, args)
    manifest = load_manifest_strict()
    plat = current_platform()
    return cat, label, names, [plan_tool(n, cat["tools"][n], plat, manifest) for n in names], manifest


def cmd_plan(args) -> int:
    try:
        cat, label, names, plans, _ = prepare_install(args)
    except (CatalogError, InstallError) as err:
        print(f"plan: {err}", file=sys.stderr)
        return 2 if isinstance(err, CatalogError) else 1
    show_plan(cat, names, plans, current_platform())
    refused = [p["tool"] for p in plans if p["action"] == "refuse"]
    print(f"\nPlan for {label}: " + ("refused for " + ", ".join(refused) + "; nothing would be installed." if refused
                                     else "nothing is changed by `plan`."))
    return 1 if refused else 0


def cmd_install(args) -> int:
    try:
        cat, label, names, plans, manifest = prepare_install(args)
    except (CatalogError, InstallError) as err:
        print(f"install: {err}", file=sys.stderr)
        return 2 if isinstance(err, CatalogError) else 1
    show_plan(cat, names, plans, current_platform())
    refused = [p["tool"] for p in plans if p["action"] == "refuse"]
    if refused:
        print(f"\nInstall refused for {', '.join(refused)}. Nothing was changed.")
        return 1
    todo = [(n, p) for n, p in zip(names, plans) if p["action"] == "install"]
    if todo:
        print(f'\nOne consent covers all of the above. Type "{label}" to install, anything else cancels: ', end="", flush=True)
        if sys.stdin.readline().strip() != label:
            print("Cancelled. Nothing was changed.")
            return 1
    for name, plan in zip(names, plans):
        tool = cat["tools"][name]
        try:
            if plan["action"] == "present":
                mine = manifest["tools"][name]
                changed = False
                if args.toolset and args.toolset not in mine.get("toolsets", []):
                    mine["toolsets"] = sorted(set(mine.get("toolsets", [])) | {args.toolset})
                    changed = True
                if args.tool and not mine.get("direct", not mine.get("toolsets")):
                    mine["direct"] = True
                    changed = True
                if changed:
                    save_manifest(manifest)
                print(f"{name}: already installed")
                continue
            install_tool(name, tool, plan, args.toolset, manifest, args)
        except (InstallError, OSError) as err:
            print(f"install: {name} failed: {err}", file=sys.stderr)
            print("Whatever this run created for it was removed; the manifest is unchanged.", file=sys.stderr)
            return 1
        print(f"{name} {tool['version']}: installed")
    print(f"\nAdd this folder to your PATH yourself; the tool manager never edits PATH or shell files:\n  {data_dir() / 'bin'}")
    return 0


def plan_update(name: str, tool: dict, plat: str, manifest: dict) -> dict:
    """What update would do for one tool: update, current (already at the pin), skip (not ours to update) or refuse."""
    mine = manifest["tools"].get(name)
    out = {"tool": name, "action": "update", "reasons": [], "url": None, "entry": None, "env": {}, "from": None}
    if not isinstance(mine, dict):
        out["action"] = "skip"
        out["reasons"].append("not installed by the Foundation, so there is nothing to update; `install` adds it")
        return out
    out["from"] = mine.get("version")
    if mine.get("version") == tool["version"]:
        out["action"] = "current"
        return out
    why, entry, env = gate_tool(name, tool, plat)
    out.update(reasons=why, entry=entry, env=env, url=release_url(tool, entry["asset"]) if entry else None)
    if mine.get("platform") != plat:
        why.append(f"the manifest records this install for {mine.get('platform')}, not {plat}")
    files = mine.get("files") if isinstance(mine.get("files"), dict) else {}
    for name_, sha in files.items():
        path = Path(name_)
        if not inside_data(path):
            why.append(f"the manifest lists {name_}, outside the Foundation's data folder; it is not touched")
        elif os.path.lexists(path) and not file_intact(path, sha):
            why.append(f"{name_} changed since the Foundation wrote it; it is not replaced")
    root = data_dir()
    if os.path.lexists(root / "tools" / name / tool["version"]):
        why.append(f"{root / 'tools' / name / tool['version']} exists and the manifest does not list it; it is not overwritten")
    for cmd in tool["detect"]["commands"]:
        target = root / "bin" / cmd
        if os.path.lexists(target) and str(target) not in files:
            why.append(f"{target} exists and the manifest does not list it; it is not overwritten")
    if why:
        out["action"] = "refuse"
    return out


def cmd_update(args) -> int:
    try:
        cat = load_catalog(Path(args.catalog))
        if cat.get("schema") != CATALOG_SCHEMA:
            raise CatalogError(f"schema must be {CATALOG_SCHEMA}")
        label, names = select_install_targets(cat, args)
        manifest = load_manifest_strict()
    except (CatalogError, InstallError) as err:
        print(f"update: {err}", file=sys.stderr)
        return 2 if isinstance(err, CatalogError) else 1
    plat = current_platform()
    plans = [plan_update(n, cat["tools"][n], plat, manifest) for n in names]
    show_plan(cat, names, plans, plat)
    if args.tool and plans[0]["action"] == "skip":
        print(f"\n{args.tool} is not installed by the Foundation. Nothing was changed.")
        return 1
    refused = [p["tool"] for p in plans if p["action"] == "refuse"]
    if refused:
        print(f"\nUpdate refused for {', '.join(refused)}. Nothing was changed.")
        return 1
    todo = [(n, p) for n, p in zip(names, plans) if p["action"] == "update"]
    if not todo:
        print("\nNothing to update.")
        return 0
    print(f'\nOne consent covers all of the above. Type "{label}" to update, anything else cancels: ', end="", flush=True)
    if sys.stdin.readline().strip() != label:
        print("Cancelled. Nothing was changed.")
        return 1
    for name, plan in todo:
        tool = cat["tools"][name]
        old = json.loads(json.dumps(manifest["tools"][name]))
        try:
            install_tool(name, tool, plan, None, manifest, args, old=old)
        except (InstallError, OSError) as err:
            print(f"update: {name} failed: {err}", file=sys.stderr)
            print("Whatever this run created was removed and the old launchers were put back; the manifest is unchanged.",
                  file=sys.stderr)
            return 1
        _, kept = remove_listed_files(old, skip=set(manifest["tools"][name]["files"]))
        print(f"{name}: updated {old.get('version')} -> {tool['version']}")
        for path, reason in kept:
            print(f"  kept {path}: {reason}", file=sys.stderr)
    return 0


def cmd_remove(args) -> int:
    try:
        cat = load_catalog(Path(args.catalog))
        if cat.get("schema") != CATALOG_SCHEMA:
            raise CatalogError(f"schema must be {CATALOG_SCHEMA}")
        label, names = select_install_targets(cat, args)
        manifest = load_manifest_strict()
    except (CatalogError, InstallError) as err:
        print(f"remove: {err}", file=sys.stderr)
        return 2 if isinstance(err, CatalogError) else 1
    steps = []   # (name, action, text); action is delete, keep, untouched or absent
    for name in names:
        mine = manifest["tools"].get(name)
        if not isinstance(mine, dict):
            steps.append((name, "absent", "not installed by the Foundation; nothing to remove (a copy you installed yourself is never touched)"))
            continue
        toolsets, direct = list(mine.get("toolsets", [])), bool(mine.get("direct", not mine.get("toolsets")))
        if args.toolset and args.toolset not in toolsets:
            steps.append((name, "untouched", f"not installed through the toolset {args.toolset}; left as it is"))
            continue
        if args.toolset:
            toolsets = [t for t in toolsets if t != args.toolset]
        else:
            direct = False
        if toolsets or direct:
            why = (f"still used by the toolset {', '.join(toolsets)}" if toolsets else "you also installed it on its own")
            steps.append((name, "keep", f"kept: {why}; only this request's link to it is dropped"))
        else:
            steps.append((name, "delete", "will be removed"))
    print(f"Data folder: {data_dir()}")
    for name, action, text in steps:
        print(f"\n{name}: {text}")
        if action == "delete":
            for path, sha in sorted(manifest["tools"][name].get("files", {}).items()):
                state = ("delete" if inside_data(Path(path)) and file_intact(Path(path), sha) else
                         "already gone" if not os.path.lexists(path) else "KEEP (changed, or outside the data folder)")
                print(f"  {state}: {path}")
    if args.tool and steps[0][1] == "absent":
        print("\nNothing was changed.")
        return 1
    acting = [s for s in steps if s[1] in ("delete", "keep")]
    if not acting:
        print("\nNothing to remove.")
        return 0
    print(f'\nType "{label}" to continue, anything else cancels: ', end="", flush=True)
    if sys.stdin.readline().strip() != label:
        print("Cancelled. Nothing was changed.")
        return 1
    conflict = False
    for name, action, _ in acting:
        mine = manifest["tools"][name]
        try:
            if action == "keep":
                if args.toolset:
                    mine["toolsets"] = [t for t in mine.get("toolsets", []) if t != args.toolset]
                else:
                    mine["direct"] = False
                save_manifest(manifest)
                print(f"{name}: kept")
                continue
            removed, kept = remove_listed_files(mine)
            del manifest["tools"][name]
            save_manifest(manifest)
        except OSError as err:
            print(f"remove: {name} failed: {err}", file=sys.stderr)
            return 1
        print(f"{name}: removed {len(removed)} file(s)")
        for path, reason in kept:
            conflict = True
            print(f"  kept {path}: {reason}; the tool manager no longer manages it", file=sys.stderr)
    return 1 if conflict else 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="tools.py", description="Foundation tool manager (doctor, check-catalog, plan, install, update, remove).")
    sub = parser.add_subparsers(dest="cmd", required=True)
    for cmd, text in (("plan", "show what installing a tool or toolset would do; changes nothing"),
                      ("install", "install a tool or toolset after one typed consent"),
                      ("update", "move installed tools to the catalog's pin after one typed consent"),
                      ("remove", "remove what the Foundation installed, after one typed consent")):
        p = sub.add_parser(cmd, help=text)
        p.add_argument("--catalog", default=str(CATALOG))
        group = p.add_mutually_exclusive_group(required=True)
        group.add_argument("--tool")
        group.add_argument("--toolset")
        if cmd in ("install", "update"):
            p.add_argument("--artifacts-dir", help="take the pinned assets from this folder instead of downloading them "
                           "(the SHA-256 check is the same)")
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
    return {"doctor": cmd_doctor, "check-catalog": cmd_check_catalog, "plan": cmd_plan, "install": cmd_install,
            "update": cmd_update, "remove": cmd_remove}[args.cmd](args)


if __name__ == "__main__":
    sys.exit(main())
