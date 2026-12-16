#!/usr/bin/env python3
"""Manifest, D3 path safety, D11 ownership, and D12 3-way sync for adapters."""
from __future__ import annotations

import argparse
import difflib
import hashlib
import json
import os
import shutil
import sys
import tempfile
import time
from pathlib import Path

import principles

MANIFEST_REL = Path(".agents/.foundation-adapter-manifest.json")
LOCK_REL = Path(".agents/.foundation-adapter-manifest.lock")


class AdapterError(Exception):
    """Fatal validation or manifest error; caller exits non-zero without mutating."""


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    return sha256_bytes(path.read_bytes())


def is_non_skill_path(rel: str) -> bool:
    """The one rule for what a copy leaves out of a source skill folder (B8). `rel` is relative to the skill folder.

    evals/ and tests/ are excluded only at the root of the skill: a folder named tests/ deeper down (assets/tests/) is skill content.
    Python bytecode is excluded at every level.
    """
    parts = rel.split("/")
    return parts[0] in {"evals", "tests"} or "__pycache__" in parts or rel.endswith(".pyc")


def tree_hashes(root_dir: Path, *, exclude_non_skill: bool = False) -> dict[str, str]:
    out: dict[str, str] = {}
    for p in sorted(root_dir.rglob("*")):
        if p.is_symlink() or not p.is_file():
            continue
        rel = p.relative_to(root_dir).as_posix()
        # Only when reading a source skill folder: a copy already left these out (copy_skill_tree uses the same rule).
        if exclude_non_skill and is_non_skill_path(rel):
            continue
        out[rel] = sha256_file(p)
    return out


def check_dest_in_root(allowed_root: Path, dest: Path) -> tuple[bool, str]:
    """Verify dest's existing parent chain never escapes realpath(allowed_root) (D3)."""
    real_root = Path(os.path.realpath(allowed_root))
    rel = dest.relative_to(allowed_root) if dest.is_relative_to(allowed_root) else None
    if rel is None:
        return False, f"{dest} is outside allowed root {allowed_root}"
    cur = allowed_root
    for part in rel.parent.parts:
        cur = cur / part
        if cur.is_symlink() or cur.exists():
            real_cur = Path(os.path.realpath(cur))
            if not real_cur.is_relative_to(real_root):
                return False, f"parent {cur} resolves outside {real_root} (-> {real_cur})"
            if cur.is_symlink() and not cur.exists():
                return False, f"broken symlink in parent path: {cur}"
    return True, ""


def check_source_skill(source_root: Path, skill_dir: Path) -> tuple[bool, str]:
    """Verify skill_dir resolves inside realpath(source_root) and has SKILL.md (D3)."""
    real_src_root = Path(os.path.realpath(source_root))
    if not skill_dir.exists():
        return False, f"skill source does not exist: {skill_dir}"
    real_skill = Path(os.path.realpath(skill_dir))
    if not real_skill.is_relative_to(real_src_root):
        return False, f"source {skill_dir} resolves outside {real_src_root} (-> {real_skill})"
    if not real_skill.is_dir():
        return False, f"source is not a directory: {skill_dir}"
    skill_md = real_skill / "SKILL.md"
    if not skill_md.is_file() or not Path(os.path.realpath(skill_md)).is_relative_to(real_src_root):
        return False, f"missing valid SKILL.md in {skill_dir}"
    for cur, dirs, files in os.walk(real_skill):
        cur_p = Path(cur)
        for name in dirs + files:
            item = cur_p / name
            if item.is_symlink():
                real_item = Path(os.path.realpath(item))
                if not item.exists() or not real_item.is_relative_to(real_src_root):
                    return False, f"internal symlink {item} escapes {real_src_root} (-> {real_item})"
    return True, ""


def discover_skills(source_roots: list[Path], only: list[str] | None) -> list[tuple[Path, Path]]:
    """Return (source_root, skill_dir) pairs across one or more --source roots."""
    deduped: list[Path] = []
    seen_roots: set[str] = set()
    for sr in source_roots:
        if not sr.is_dir():
            raise AdapterError(f"source directory not found: {sr}")
        real = os.path.realpath(sr)
        if real not in seen_roots:
            seen_roots.add(real)
            deduped.append(sr)

    if only:
        pairs: list[tuple[Path, Path]] = []
        for name in only:
            matches = [(sr, sr / name) for sr in deduped if (sr / name).exists() or (sr / name).is_symlink()]
            if not matches:
                joined = ", ".join(str(sr) for sr in deduped)
                raise AdapterError(f"requested skill not found in {joined}: {name}")
            if len(matches) > 1:
                raise AdapterError(f"duplicate skill name '{name}': {matches[0][1]} and {matches[1][1]}")
            pairs.append(matches[0])
        return pairs

    pairs = []
    for sr in deduped:
        for d in sorted(
            d for d in sr.iterdir()
            if (d.is_dir() or (d.is_symlink() and d.is_dir())) and (d / "SKILL.md").is_file()
        ):
            pairs.append((sr, d))
    return pairs


def load_manifest(allowed_root: Path, require_exists: bool = False) -> dict:
    mpath = allowed_root / MANIFEST_REL
    if not mpath.exists():
        if require_exists:
            raise AdapterError(f"manifest missing: {mpath}")
        return {"version": 1, "entries": {}}
    try:
        data = json.loads(mpath.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as err:
        raise AdapterError(f"manifest unreadable or corrupt JSON ({mpath}): {err}") from err
    if not isinstance(data, dict) or data.get("version") != 1 or not isinstance(data.get("entries"), dict):
        raise AdapterError(f"invalid manifest schema in {mpath}")
    return data


STALE_LOCK_SECONDS = 30


def _pid_alive(pid: int) -> bool:
    try:
        os.kill(pid, 0)
    except ProcessLookupError:
        return False
    except PermissionError:
        return True
    return True


class ManifestLock:
    """A lock directory that records the pid of its holder, so a lock left by a killed process can be told from a live one."""

    def __init__(self, allowed_root: Path) -> None:
        self.lock_dir = allowed_root / LOCK_REL
        self.pid_file = self.lock_dir / "pid"

    def _stale(self) -> bool:
        try:
            pid = int(self.pid_file.read_text(encoding="utf-8").strip())
        except (OSError, ValueError):
            # Another process may be between mkdir and writing its pid: wait for the lock to age.
            try:
                return time.time() - self.lock_dir.stat().st_mtime > STALE_LOCK_SECONDS
            except OSError:
                return False
        return not _pid_alive(pid)

    def _reclaim(self) -> None:
        try:
            self.pid_file.unlink()
        except OSError:
            pass
        try:
            self.lock_dir.rmdir()
        except OSError:
            pass

    def __enter__(self) -> None:
        self.lock_dir.parent.mkdir(parents=True, exist_ok=True)
        reclaimed = False
        for _ in range(50):
            try:
                self.lock_dir.mkdir()
                self.pid_file.write_text(str(os.getpid()), encoding="utf-8")
                return
            except FileExistsError:
                if not reclaimed and self._stale():
                    reclaimed = True
                    self._reclaim()
                    continue
                time.sleep(0.05)
        raise AdapterError(f"could not acquire manifest lock: {self.lock_dir} (held by a running process, or left by one that was killed less than {STALE_LOCK_SECONDS} seconds ago without recording its pid)")

    def __exit__(self, *args) -> None:
        try:
            self.pid_file.unlink()
        except OSError:
            pass
        try:
            self.lock_dir.rmdir()
        except OSError:
            pass
        agents_dir = self.lock_dir.parent
        mpath = agents_dir / MANIFEST_REL.name
        try:
            if not mpath.exists() and agents_dir.is_dir() and not any(agents_dir.iterdir()):
                agents_dir.rmdir()
        except OSError:
            pass


def save_manifest(allowed_root: Path, data: dict) -> None:
    mpath = allowed_root / MANIFEST_REL
    if not data["entries"]:
        if mpath.exists():
            mpath.unlink()
        agents_dir = mpath.parent
        if agents_dir.is_dir() and not any(agents_dir.iterdir()):
            agents_dir.rmdir()
        return
    mpath.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(prefix=".manifest.", suffix=".tmp", dir=mpath.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(json.dumps(data, indent=2, sort_keys=True) + "\n")
        os.replace(tmp_name, mpath)
    finally:
        if os.path.exists(tmp_name):
            os.unlink(tmp_name)


def prune_empty_parents(path: Path, stop_at: Path) -> None:
    cur = path
    while cur != stop_at and cur.is_relative_to(stop_at):
        if cur.is_dir() and not cur.is_symlink() and not any(cur.iterdir()):
            cur.rmdir()
            cur = cur.parent
        else:
            break


def entry_matches_disk(allowed_root: Path, rel_path: str, entry: dict) -> tuple[bool, str]:
    dest = allowed_root / rel_path
    kind = entry.get("kind")
    if kind == "symlink":
        if not dest.is_symlink():
            return False, "not a symlink" if dest.exists() else "missing"
        expected = entry.get("target")
        actual = os.path.realpath(dest) if dest.exists() else os.readlink(dest)
        if not dest.exists():
            return False, f"broken symlink -> {os.readlink(dest)}"
        if actual != expected:
            return False, f"target changed: {actual} (manifest: {expected})"
        return True, "ok"
    if kind == "file":
        if dest.is_symlink() or not dest.is_file():
            return False, "not a regular file" if dest.exists() or dest.is_symlink() else "missing"
        actual_hash = sha256_file(dest)
        if actual_hash != entry.get("sha256"):
            return False, f"sha256 changed: {actual_hash} (manifest: {entry.get('sha256')})"
        return True, "ok"
    if kind == "block":
        if dest.is_symlink() or not dest.is_file():
            return False, "not a regular file" if dest.exists() or dest.is_symlink() else "missing"
        try:
            current = principles.block_text(dest.read_bytes().decode("utf-8"))
        except (principles.PrinciplesError, UnicodeDecodeError, OSError) as err:
            return False, f"block unreadable ({err})"
        if current is None:
            return False, "block missing"
        if sha256_bytes(current.encode("utf-8")) != entry.get("sha256"):
            return False, "block edited since install"
        return True, "ok"
    if kind == "dir_copy":
        if dest.is_symlink() or not dest.is_dir():
            return False, "not a directory" if dest.exists() or dest.is_symlink() else "missing"
        expected_map = entry.get("sha256") or {}
        actual_map = tree_hashes(dest)
        if actual_map != expected_map:
            return False, "directory contents differ from manifest"
        return True, "ok"
    return False, f"unknown entry kind: {kind}"


def copy_skill_tree(src: Path, dest: Path) -> dict[str, str]:
    if dest.exists():
        shutil.rmtree(dest)
    dest.parent.mkdir(parents=True, exist_ok=True)
    # Skill folders in Foundation exclude evals/ and tests/ (B8); keep ignoring them for external/legacy sources.
    def ignore(directory: str, names: list[str]) -> list[str]:
        rel_dir = Path(directory).relative_to(src).as_posix()
        prefix = "" if rel_dir == "." else f"{rel_dir}/"
        return [n for n in names if is_non_skill_path(prefix + n)]

    shutil.copytree(src, dest, ignore=ignore)
    return tree_hashes(dest)


def atomic_write_text(dest: Path, text: str) -> None:
    """Write a temporary file in the same folder and rename it over `dest`, so a failure leaves the old file whole."""
    dest.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(prefix=f".{dest.name}.", suffix=".tmp", dir=dest.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as f:
            f.write(text)
        if dest.exists():
            shutil.copymode(dest, tmp_name)
        os.replace(tmp_name, dest)
    finally:
        if os.path.exists(tmp_name):
            os.unlink(tmp_name)


def plan_principles(args: argparse.Namespace, allowed_root: Path, manifest: dict,
                    warnings: list[str]) -> dict | None:
    """The working-principles block action for this install (working-principles D3, design.md section 3), or None."""
    env = read_agent_env(args.agent)
    if args.scope == "project":
        rel = env.get("PRINCIPLES_PROJECT_FILE", "")
        shadow = env.get("PRINCIPLES_SHADOW_PROJECT", "")
    else:
        rel = env.get("PRINCIPLES_PERSONAL_FILE", "")
        shadow = env.get("PRINCIPLES_SHADOW_PERSONAL", "")
        home_var = env.get("PRINCIPLES_PERSONAL_HOME_VAR", "")
        if home_var and os.environ.get(home_var):
            default_home = allowed_root / env.get("PRINCIPLES_PERSONAL_HOME_DIR", "")
            if os.path.realpath(os.environ[home_var]) != os.path.realpath(default_home):
                raise AdapterError(
                    f"{home_var} is set to {os.environ[home_var]}: the working-principles block for {args.agent} "
                    f"supports only the default {default_home}"
                )
    if not rel:
        raise AdapterError(f"working-principles block: no rule file declared for {args.agent} in the {args.scope} scope")
    dest = allowed_root / rel
    ok, msg = check_dest_in_root(allowed_root, dest)
    if not ok:
        raise AdapterError(msg)
    if dest.is_symlink():
        raise AdapterError(f"{dest} is a symlink: the working-principles block is never written through a link")
    if shadow and os.path.lexists(allowed_root / shadow):
        raise AdapterError(
            f"{allowed_root / shadow} exists, so {args.agent} ignores {dest}: the working-principles block would have no effect"
        )
    try:
        block = principles.build_block(Path(args.policies_dir))
    except principles.PrinciplesError as err:
        raise AdapterError(f"working-principles block: {err}") from err
    block_sha = sha256_bytes(block.encode("utf-8"))

    # Read bytes, not text: text mode turns CRLF into LF, so the file's hash and its line breaks would not survive (F14).
    text = None
    raw = None
    if dest.exists():
        if not dest.is_file():
            raise AdapterError(f"{dest} is not a regular file")
        raw = dest.read_bytes()
        try:
            text = raw.decode("utf-8")
        except UnicodeDecodeError as err:
            raise AdapterError(f"{dest} is not UTF-8 text: {err}") from err
    try:
        current = principles.block_text(text) if text is not None else None
    except principles.PrinciplesError as err:
        raise AdapterError(f"{dest}: {err}; nothing written") from err
    base_sha = sha256_bytes(raw) if raw is not None else None
    action = {"rel": rel, "kind": "block", "sha256": block_sha, "base_sha": base_sha, "block": block,
              "owner": "adapter", "created_file": False, "prefix": ""}

    entry = manifest["entries"].get(rel)
    if entry and entry.get("kind") != "block":
        raise AdapterError(f"{rel} is in the manifest as {entry.get('kind')}, not as a working-principles block")
    if entry:
        if current is None or sha256_bytes(current.encode("utf-8")) != entry.get("sha256"):
            state = "missing" if current is None else "edited since install"
            warnings.append(f"skip working-principles block in {rel}: {state}; left as it is")
            return None
        action.update(owner=entry["owner"], created_file=entry.get("created_file", False),
                      prefix=principles.entry_prefix(entry))
        if entry.get("sha256") == block_sha:
            action["op"] = "reuse"
        else:
            action.update(op="update", new_text=principles.replace_block(text, block))
    elif current is not None:
        if sha256_bytes(current.encode("utf-8")) != block_sha:
            warnings.append(f"skip working-principles block in {rel}: a block the adapter did not install is there; left as it is")
            return None
        action.update(op="adopt_user", owner="user")
    elif text is None:
        action.update(op="create", new_text=block, created_file=True)
    else:
        new_text, prefix = principles.insert_block(text, block)
        action.update(op="insert", new_text=new_text, prefix=prefix)
    if "new_text" in action:
        action["diff"] = "".join(difflib.unified_diff(
            (text or "").splitlines(keepends=True), action["new_text"].splitlines(keepends=True),
            fromfile=f"a/{rel}", tofile=f"b/{rel}"))
    return action


def plan_install(args: argparse.Namespace) -> tuple[list[dict], list[str], list[str]]:
    allowed_root = Path(os.path.abspath(args.root))
    raw_sources = args.source if isinstance(args.source, list) else [args.source]
    source_roots = [Path(os.path.abspath(s)) for s in raw_sources]
    if not allowed_root.is_dir():
        raise AdapterError(f"allowed root does not exist: {allowed_root}")
    manifest = load_manifest(allowed_root, require_exists=False)
    skill_pairs = discover_skills(source_roots, args.skill)
    if not skill_pairs:
        joined = ", ".join(str(sr) for sr in source_roots)
        raise AdapterError(f"no valid skills (with SKILL.md) found in {joined}")

    actions: list[dict] = []
    warnings: list[str] = []
    notes: list[str] = []

    seen_names: dict[str, Path] = {}
    for source_root, skill_dir in skill_pairs:
        ok, msg = check_source_skill(source_root, skill_dir)
        if not ok:
            raise AdapterError(msg)
        if skill_dir.name in seen_names:
            raise AdapterError(f"duplicate skill name '{skill_dir.name}': {seen_names[skill_dir.name]} and {skill_dir}")
        seen_names[skill_dir.name] = skill_dir

        real_skill = str(Path(os.path.realpath(skill_dir)))
        rel_dest = f"{args.skills_dir}/{skill_dir.name}"
        dest = allowed_root / rel_dest
        ok, msg = check_dest_in_root(allowed_root, dest)
        if not ok:
            raise AdapterError(msg)

        existing = manifest["entries"].get(rel_dest)
        if existing:
            if existing.get("source_dir") and existing["source_dir"] != real_skill:
                raise AdapterError(
                    f"skill name conflict for '{skill_dir.name}': already installed from {existing['source_dir']} vs {real_skill}"
                )
            matched, reason = entry_matches_disk(allowed_root, rel_dest, existing)
            if matched:
                actions.append({
                    "rel": rel_dest, "op": "reuse", "kind": existing["kind"],
                    "target": existing.get("target"), "source_dir": real_skill,
                    "owner": existing["owner"],
                })
            else:
                if reason == "missing":
                    warnings.append(f"skip {rel_dest}: listed in the manifest but missing on disk")
                else:
                    warnings.append(f"skip {rel_dest}: exists and differs from manifest ({reason})")
            continue

        if dest.exists() or dest.is_symlink():
            if args.mode == "symlink" and dest.is_symlink() and dest.exists() and str(Path(os.path.realpath(dest))) == real_skill:
                actions.append({
                    "rel": rel_dest, "op": "adopt_user", "kind": "symlink",
                    "target": real_skill, "source_dir": real_skill, "owner": "user",
                })
            elif args.mode == "copy" and dest.is_dir() and not dest.is_symlink() and tree_hashes(dest) == tree_hashes(Path(real_skill), exclude_non_skill=True):
                actions.append({
                    "rel": rel_dest, "op": "adopt_user", "kind": "dir_copy",
                    "target": None, "source_dir": real_skill, "owner": "user",
                    "sha256": tree_hashes(dest),
                })
            else:
                existing_src = os.path.realpath(dest) if dest.is_symlink() else str(dest)
                warnings.append(f"skip {rel_dest}: target already exists ({existing_src} vs {real_skill})")
            continue

        actions.append({
            "rel": rel_dest,
            "op": "create",
            "kind": "symlink" if args.mode == "symlink" else "dir_copy",
            "target": real_skill if args.mode == "symlink" else None,
            "source_dir": real_skill,
            "owner": "adapter",
        })

    agents_md_planned = False
    if args.principles:
        block_action = plan_principles(args, allowed_root, manifest, warnings)
        if block_action:
            actions.append(block_action)
            agents_md_planned = block_action["rel"] == "AGENTS.md" and block_action["op"] == "create"
    elif not any(e.get("kind") == "block" and args.agent in e.get("adapters", []) for e in manifest["entries"].values()):
        notes.append("working-principles block not installed; add --principles to install it (adapters/README.md)")

    if args.scope == "project" and args.rule_file:
        agents_md = allowed_root / "AGENTS.md"
        if not agents_md.is_file() and not agents_md_planned:
            notes.append("no AGENTS.md at repository root: installed skills only, skipped rule wiring")
        else:
            rule_dest = allowed_root / args.rule_file
            ok, msg = check_dest_in_root(allowed_root, rule_dest)
            if not ok:
                raise AdapterError(msg)
            expected_text = args.rule_line + "\n"
            expected_hash = sha256_bytes(expected_text.encode("utf-8"))
            existing_rule = manifest["entries"].get(args.rule_file)
            if existing_rule:
                matched, reason = entry_matches_disk(allowed_root, args.rule_file, existing_rule)
                if matched:
                    actions.append({
                        "rel": args.rule_file, "op": "reuse", "kind": "file",
                        "sha256": expected_hash, "owner": existing_rule["owner"],
                    })
                else:
                    warnings.append(
                        f"skip {args.rule_file}: modified ({reason}). Add manually: {args.rule_line}"
                    )
            elif rule_dest.exists() or rule_dest.is_symlink():
                if rule_dest.is_file() and not rule_dest.is_symlink() and sha256_file(rule_dest) == expected_hash:
                    actions.append({
                        "rel": args.rule_file, "op": "adopt_user", "kind": "file",
                        "sha256": expected_hash, "owner": "user",
                    })
                else:
                    warnings.append(
                        f"skip {args.rule_file}: already exists with custom content. Add manually: {args.rule_line}"
                    )
            else:
                actions.append({
                    "rel": args.rule_file, "op": "create", "kind": "file",
                    "content": expected_text, "sha256": expected_hash, "owner": "adapter",
                })
    elif args.scope == "personal" and args.rule_file:
        notes.append(f"personal scope: skipped global rules (add '{args.rule_line}' manually if desired)")

    return actions, warnings, notes


def cmd_install(args: argparse.Namespace) -> int:
    allowed_root = Path(os.path.abspath(args.root))
    actions, warnings, notes = plan_install(args)

    for n in notes:
        print(f"note: {n}")
    for w in warnings:
        print(f"warning: {w}", file=sys.stderr)

    print(f"install plan (agent={args.agent}, scope={args.scope}, root={allowed_root}):")
    for act in actions:
        dest = allowed_root / act["rel"]
        extra = f" -> {act['target']}" if act.get("target") else ""
        print(f"  [{act['op']}] {dest} ({act['kind']}){extra}")
    for act in actions:
        if act["kind"] == "block" and act.get("diff"):
            print(f"working-principles block for {allowed_root / act['rel']}:")
            print(act["block"], end="")
            print("diff:")
            print(act["diff"], end="" if act["diff"].endswith("\n") else "\n")

    if args.dry_run:
        print("dry-run: no changes written")
        return 0

    if not args.yes:
        if args.scope == "personal":
            print("personal scope writes under home/personal root listed above.")
        if not sys.stdin.isatty():
            raise AdapterError("confirmation required (pass --yes for non-interactive install)")
        reply = input("Proceed? [y/N] ").strip().lower()
        if reply not in {"y", "yes"}:
            print("aborted")
            return 1

    with ManifestLock(allowed_root):
        manifest = load_manifest(allowed_root, require_exists=False)
        for act in actions:
            if act["kind"] == "block" and "new_text" in act:
                dest = allowed_root / act["rel"]
                now = sha256_file(dest) if dest.is_file() and not dest.is_symlink() else None
                if dest.is_symlink() or now != act["base_sha"]:
                    raise AdapterError(f"{dest} changed since the plan was shown; nothing written. Run install again")
        for act in actions:
            dest = allowed_root / act["rel"]
            ok, msg = check_dest_in_root(allowed_root, dest)
            if not ok:
                raise AdapterError(msg)
            if act["kind"] == "block":
                if "new_text" in act:
                    atomic_write_text(dest, act["new_text"])
                entry = manifest["entries"].get(act["rel"])
                if entry:
                    entry["sha256"] = act["sha256"]
                    if args.agent not in entry["adapters"]:
                        entry["adapters"].append(args.agent)
                else:
                    manifest["entries"][act["rel"]] = {
                        "kind": "block", "target": None, "sha256": act["sha256"], "owner": act["owner"],
                        "adapters": [args.agent], "source_dir": None,
                        "created_file": act["created_file"], "prefix": act["prefix"],
                    }
                continue
            if act["op"] == "create":
                dest.parent.mkdir(parents=True, exist_ok=True)
                if act["kind"] == "symlink":
                    os.symlink(act["target"], dest)
                elif act["kind"] == "file":
                    dest.write_text(act["content"], encoding="utf-8")
                elif act["kind"] == "dir_copy":
                    act["sha256"] = copy_skill_tree(Path(act["source_dir"]), dest)
            entry = manifest["entries"].get(act["rel"])
            if entry:
                if args.agent not in entry["adapters"]:
                    entry["adapters"].append(args.agent)
            else:
                manifest["entries"][act["rel"]] = {
                    "kind": act["kind"],
                    "target": act.get("target"),
                    "sha256": act.get("sha256"),
                    "owner": act["owner"],
                    "adapters": [args.agent],
                    "source_dir": act.get("source_dir"),
                }
        save_manifest(allowed_root, manifest)
    print("installed")
    return 0


def three_way_diff(src_dir: Path, copy_dir: Path, snap: dict[str, str]) -> dict[str, list[str]]:
    src_map = tree_hashes(src_dir, exclude_non_skill=True)
    copy_map = tree_hashes(copy_dir)
    all_files = sorted(set(src_map) | set(copy_map) | set(snap))
    result: dict[str, list[str]] = {"sync": [], "keep_local": [], "conflict": []}
    for rel in all_files:
        s, c, b = src_map.get(rel), copy_map.get(rel), snap.get(rel)
        if s == c:
            continue
        if c == b and s != b:
            result["sync"].append(rel)
        elif s == b and c != b:
            result["keep_local"].append(rel)
        else:
            result["conflict"].append(rel)
    return result


AGENTS_DIR = Path(__file__).resolve().parent.parent / "agents"


def read_agent_env(agent_id: str) -> dict[str, str]:
    """KEY="value" lines of adapters/agents/<agent>.env; a missing file gives {}."""
    values: dict[str, str] = {}
    try:
        lines = (AGENTS_DIR / f"{agent_id}.env").read_text(encoding="utf-8").splitlines()
    except OSError:
        return values
    for line in lines:
        line = line.strip()
        if line and not line.startswith("#") and "=" in line:
            key, _, value = line.partition("=")
            values[key.strip()] = value.strip().strip('"')
    return values


def skill_md_leaf_ok(skill_dir: Path) -> bool:
    """True when <skill_dir>/SKILL.md is a regular file in that folder, not a link that may lead anywhere.

    check accepts a copied folder even when its files were edited, so the leaf itself must be checked before --measure reads it.
    """
    leaf = skill_dir / "SKILL.md"
    if leaf.is_symlink() or not leaf.is_file():
        return False
    return os.path.realpath(leaf.parent) == os.path.realpath(skill_dir)


def metadata_chars(skill_md: Path) -> int | None:
    """Characters of `name + " " + description` in the frontmatter, or None when unreadable."""
    try:
        lines = skill_md.read_text(encoding="utf-8").splitlines()
    except (OSError, UnicodeDecodeError):
        return None
    if not lines or lines[0].strip() != "---":
        return None
    fields: dict[str, str] = {}
    key = None
    for line in lines[1:]:
        if line.strip() == "---":
            break
        if line[:1] in (" ", "\t") and key in ("name", "description"):
            fields[key] = (fields[key] + " " + line.strip()).strip()
            continue
        k, sep, v = line.partition(":")
        key = k.strip() if sep else None
        if key in ("name", "description"):
            v = v.strip()
            if v in (">", "|", ">-", "|-"):
                v = ""
            elif len(v) >= 2 and v[0] == v[-1] and v[0] in "\"'":
                v = v[1:-1]
            fields[key] = v
    if not fields.get("name") or not fields.get("description"):
        return None
    return len(fields["name"]) + 1 + len(fields["description"])


def estimate_tokens(chars: int) -> int:
    """Characters / 4, rounded to the nearest, half up (docs/research/skill-context-and-routing.md)."""
    return (chars + 2) // 4


def metadata_lines(agent: str, skills: int, chars: int, unreadable: int, env: dict[str, str]) -> list[str]:
    tokens = estimate_tokens(chars)
    line = f"INFO {agent}: ~{tokens} metadata tokens estimated from {skills} skills (name + description, characters / 4)"
    if unreadable:
        line += f"; {unreadable} SKILL.md unreadable, not counted"
    budget = env.get("METADATA_BUDGET_TOKENS", "")
    if not budget.isdigit() or int(budget) == 0:
        return [line + "; no published budget"]
    limit = int(budget)
    line += f"; {tokens * 100 / limit:.1f}% of the {limit}-token budget published at {env.get('METADATA_BUDGET_SOURCE', '?')}"
    out = [line]
    if tokens > limit:
        out.append(f"WARN {agent}: estimated metadata exceeds the published budget ({tokens} > {limit})")
    return out


def report_installed_skills(allowed_root: Path, manifest: dict, home: Path, checked: set[str]) -> None:
    """Read-only measurements of the skills the adapter manages here (prompt-base-lessons D22, D29):
    the same name in the personal scope of the same agent, and estimated metadata tokens per agent.
    Reads only the entries in `checked`: those cmd_check found inside the root and as recorded, never one it rejected."""
    per_agent: dict[str, list[str]] = {}
    for rel, entry in sorted(manifest["entries"].items()):
        if rel in checked and entry.get("kind") in ("symlink", "dir_copy"):
            for agent in entry.get("adapters", []):
                per_agent.setdefault(agent, []).append(rel)
    project_scope = os.path.realpath(allowed_root) != os.path.realpath(home)
    for agent, rels in sorted(per_agent.items()):
        env = read_agent_env(agent)
        personal_dir = env.get("PERSONAL_SKILLS_DIR")
        chars = unreadable = 0
        for rel in rels:
            name = Path(rel).name
            other = home / personal_dir / name if personal_dir else None
            if project_scope and other is not None and os.path.lexists(other):
                print(f"WARN {agent}: skill {name} is installed in the project ({rel}) and in the personal scope ({other})")
            n = metadata_chars(allowed_root / rel / "SKILL.md") if skill_md_leaf_ok(allowed_root / rel) else None
            if n is None:
                unreadable += 1
            else:
                chars += n
        for line in metadata_lines(agent, len(rels) - unreadable, chars, unreadable, env):
            print(line)


def report_principles_scopes(allowed_root: Path, manifest: dict, home: Path, checked: set[str]) -> None:
    """WARN when an agent has the working-principles block in this project and in its personal scope (D8)."""
    if os.path.realpath(allowed_root) == os.path.realpath(home):
        return
    for rel, entry in sorted(manifest["entries"].items()):
        if rel not in checked or entry.get("kind") != "block":
            continue
        for agent in entry.get("adapters", []):
            personal = read_agent_env(agent).get("PRINCIPLES_PERSONAL_FILE", "")
            other = home / personal if personal else None
            if other is None or other.is_symlink() or not other.is_file():
                continue
            try:
                lines = other.read_text(encoding="utf-8").split("\n")
            except (OSError, UnicodeDecodeError):
                continue
            if principles.BEGIN in lines:
                print(f"WARN {agent}: the working-principles block is in the project ({rel}) and in the personal scope ({other}); the agent loads it twice")


def cmd_check(args: argparse.Namespace) -> int:
    allowed_root = Path(os.path.abspath(args.root))
    manifest = load_manifest(allowed_root, require_exists=True)
    issues = 0
    checked: set[str] = set()   # entries inside the root whose files are the recorded ones: the only ones --measure reads
    for rel, entry in sorted(manifest["entries"].items()):
        dest = allowed_root / rel
        ok, msg = check_dest_in_root(allowed_root, dest)
        if not ok:
            print(f"FAIL {rel}: {msg}")
            issues += 1
            continue
        if entry["kind"] == "dir_copy" and entry.get("source_dir"):
            src_dir = Path(entry["source_dir"])
            if not src_dir.is_dir():
                print(f"FAIL {rel}: source missing ({src_dir})")
                issues += 1
                continue
            if not dest.is_dir() or dest.is_symlink():
                print(f"FAIL {rel}: copy missing or not a directory")
                issues += 1
                continue
            diff = three_way_diff(src_dir, dest, entry.get("sha256") or {})
            checked.add(rel)   # a real folder inside the root; a sync or local edit does not move it elsewhere
            if not any(diff.values()):
                print(f"OK   {rel} (dir_copy, adapters={','.join(entry['adapters'])})")
            else:
                if diff["sync"]:
                    print(f"SYNC {rel}: needs sync from source: {', '.join(diff['sync'])}")
                if diff["keep_local"]:
                    print(f"EDIT {rel}: local modifications: {', '.join(diff['keep_local'])}")
                if diff["conflict"]:
                    print(f"CONF {rel}: both sides changed: {', '.join(diff['conflict'])}")
                issues += 1
        else:
            matched, reason = entry_matches_disk(allowed_root, rel, entry)
            if matched:
                checked.add(rel)
                print(f"OK   {rel} ({entry['kind']}, owner={entry['owner']}, adapters={','.join(entry['adapters'])})")
            else:
                print(f"FAIL {rel}: {reason}")
                issues += 1
    if getattr(args, "measure", False):
        report_installed_skills(allowed_root, manifest, Path.home(), checked)
        report_principles_scopes(allowed_root, manifest, Path.home(), checked)
    return 1 if issues else 0


def cmd_sync(args: argparse.Namespace) -> int:
    allowed_root = Path(os.path.abspath(args.root))
    manifest = load_manifest(allowed_root, require_exists=True)
    had_conflict = False
    with ManifestLock(allowed_root):
        manifest = load_manifest(allowed_root, require_exists=True)
        for rel, entry in sorted(manifest["entries"].items()):
            if entry["kind"] != "dir_copy":
                continue
            if args.agent and args.agent not in entry["adapters"]:
                continue
            dest = allowed_root / rel
            ok, msg = check_dest_in_root(allowed_root, dest)
            if not ok:
                print(f"refused {rel}: {msg}", file=sys.stderr)
                had_conflict = True
                continue
            src_dir = Path(entry["source_dir"])
            ok, msg = check_source_skill(src_dir.parent, src_dir)
            if not ok:
                print(f"refused {rel}: {msg}", file=sys.stderr)
                had_conflict = True
                continue
            diff = three_way_diff(src_dir, dest, entry.get("sha256") or {})
            for f in diff["keep_local"]:
                print(f"kept local edit: {rel}/{f}")
            for f in diff["conflict"]:
                print(f"conflict (both changed): {rel}/{f}", file=sys.stderr)
                had_conflict = True
            for f in diff["sync"]:
                src_file = src_dir / f
                dst_file = dest / f
                if args.dry_run:
                    op = "update" if src_file.is_file() else "delete"
                    print(f"dry-run [{op}]: {dst_file}")
                    continue
                if src_file.is_file():
                    dst_file.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(src_file, dst_file)
                    entry["sha256"][f] = sha256_file(dst_file)
                    print(f"synced: {rel}/{f}")
                else:
                    if dst_file.exists():
                        dst_file.unlink()
                    entry["sha256"].pop(f, None)
                    prune_empty_parents(dst_file.parent, dest)
                    print(f"deleted (removed in source): {rel}/{f}")
        if not args.dry_run:
            save_manifest(allowed_root, manifest)
    return 1 if had_conflict else 0


def cmd_uninstall(args: argparse.Namespace) -> int:
    allowed_root = Path(os.path.abspath(args.root))
    manifest = load_manifest(allowed_root, require_exists=True)

    targets = [
        (rel, entry) for rel, entry in sorted(manifest["entries"].items())
        if args.agent in entry.get("adapters", [])
    ]
    if not targets:
        print(f"nothing installed for agent '{args.agent}' in {allowed_root}")
        return 0

    plan: list[tuple[str, str, str]] = []
    for rel, entry in targets:
        dest = allowed_root / rel
        ok, msg = check_dest_in_root(allowed_root, dest)
        if not ok:
            plan.append((rel, "refuse_escape", msg))
            continue
        remaining = [a for a in entry["adapters"] if a != args.agent]
        if remaining:
            plan.append((rel, "detach", f"still used by: {', '.join(remaining)}"))
            continue
        if entry["owner"] == "user":
            plan.append((rel, "keep_user", "owned by user"))
            continue
        matched, reason = entry_matches_disk(allowed_root, rel, entry)
        if not matched:
            plan.append((rel, "keep_modified", reason))
            continue
        plan.append((rel, "remove", entry["kind"]))

    print(f"uninstall plan (agent={args.agent}, root={allowed_root}):")
    for rel, action, detail in plan:
        print(f"  [{action}] {allowed_root / rel} ({detail})")

    if args.dry_run:
        print("dry-run: no changes written")
        return 0

    if not args.yes:
        if not sys.stdin.isatty():
            raise AdapterError("confirmation required (pass --yes for non-interactive uninstall)")
        reply = input("Proceed? [y/N] ").strip().lower()
        if reply not in {"y", "yes"}:
            print("aborted")
            return 1

    removed_paths: list[Path] = []
    had_warning = False
    with ManifestLock(allowed_root):
        manifest = load_manifest(allowed_root, require_exists=True)
        for rel, action, detail in plan:
            entry = manifest["entries"].get(rel)
            if not entry:
                continue
            dest = allowed_root / rel
            if action == "refuse_escape":
                print(f"refused {dest}: {detail}", file=sys.stderr)
                had_warning = True
                continue
            if action == "detach":
                entry["adapters"] = [a for a in entry["adapters"] if a != args.agent]
                continue
            if action == "keep_user":
                entry["adapters"] = [a for a in entry["adapters"] if a != args.agent]
                if not entry["adapters"]:
                    manifest["entries"].pop(rel, None)
                continue
            if action == "keep_modified":
                print(f"kept modified target {dest}: {detail}", file=sys.stderr)
                had_warning = True
                continue
            if action == "remove":
                ok, msg = check_dest_in_root(allowed_root, dest)
                if not ok:
                    print(f"refused {dest}: {msg}", file=sys.stderr)
                    had_warning = True
                    continue
                if entry["kind"] == "block":
                    matched, reason = entry_matches_disk(allowed_root, rel, entry)
                    if not matched:
                        print(f"kept modified target {dest}: {reason}", file=sys.stderr)
                        had_warning = True
                        continue
                    remaining_text = principles.remove_block(dest.read_bytes().decode("utf-8"), principles.entry_prefix(entry))
                    if entry.get("created_file") and not remaining_text.strip():
                        dest.unlink()
                        prune_empty_parents(dest.parent, allowed_root)
                        removed_paths.append(dest)
                    else:
                        atomic_write_text(dest, remaining_text)
                    manifest["entries"].pop(rel, None)
                    continue
                if dest.is_symlink() or dest.is_file():
                    dest.unlink()
                elif dest.is_dir():
                    shutil.rmtree(dest)
                prune_empty_parents(dest.parent, allowed_root)
                manifest["entries"].pop(rel, None)
                removed_paths.append(dest)
        save_manifest(allowed_root, manifest)

    for p in removed_paths:
        if os.path.lexists(p):
            raise AdapterError(f"post-uninstall check failed: {p} still exists")
    return 1 if had_warning else 0


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest="cmd", required=True)

    p_in = sub.add_parser("install")
    p_in.add_argument("--agent", required=True)
    p_in.add_argument("--source", action="append", required=True)
    p_in.add_argument("--scope", choices=["project", "personal"], required=True)
    p_in.add_argument("--root", required=True)
    p_in.add_argument("--skills-dir", required=True)
    p_in.add_argument("--rule-file", default="")
    p_in.add_argument("--rule-line", default="")
    p_in.add_argument("--mode", choices=["symlink", "copy"], default="symlink")
    p_in.add_argument("--skill", action="append", default=[])
    p_in.add_argument("--dry-run", action="store_true")
    p_in.add_argument("--yes", action="store_true")
    p_in.add_argument("--principles", action="store_true",
                      help="also write the working-principles block into the agent's rule file")
    p_in.add_argument("--policies-dir", default=str(principles.DEFAULT_POLICIES), help=argparse.SUPPRESS)

    p_chk = sub.add_parser("check")
    p_chk.add_argument("--root", required=True)
    p_chk.add_argument("--measure", action="store_true",
                       help="also report same-name skills in the personal scope and estimated metadata tokens")

    p_sync = sub.add_parser("sync")
    p_sync.add_argument("--agent", default="")
    p_sync.add_argument("--root", required=True)
    p_sync.add_argument("--dry-run", action="store_true")
    p_sync.add_argument("--yes", action="store_true")

    p_un = sub.add_parser("uninstall")
    p_un.add_argument("--agent", required=True)
    p_un.add_argument("--root", required=True)
    p_un.add_argument("--dry-run", action="store_true")
    p_un.add_argument("--yes", action="store_true")
    return p


def main() -> int:
    args = build_parser().parse_args()
    try:
        if args.cmd == "install":
            return cmd_install(args)
        if args.cmd == "check":
            return cmd_check(args)
        if args.cmd == "sync":
            return cmd_sync(args)
        if args.cmd == "uninstall":
            return cmd_uninstall(args)
        return 2
    except AdapterError as err:
        print(f"error: {err}", file=sys.stderr)
        return 1
    except OSError as err:
        print(f"os error: {err}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
