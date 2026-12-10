#!/usr/bin/env bash
# Check skill package boundaries (E12), skill name uniqueness (E9), reserved namespaces (E12d),
# and cases/tests consistency (E15). Reads only; never writes, never uses the network.
# Usage: check-skill-layout.sh [<repository-root>]. Exit: 0 ok, 1 layout error, 64 usage.

set -o pipefail
[ $# -le 1 ] || { echo "usage: check-skill-layout.sh [<repository-root>]" >&2; exit 64; }
root="${1:-.}"
[ -d "$root" ] || { echo "usage: check-skill-layout.sh [<repository-root>] (missing $root)" >&2; exit 64; }

# Where skills and namespaces live is defined once, in isolate.sh (the `layout` command); this checker asks it.
isolate="${ASF_ISOLATE:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/skills/skill-evaluator/scripts/isolate.sh}"
[ -f "$isolate" ] || { echo "check-skill-layout.sh: isolate.sh not found: $isolate" >&2; exit 64; }
layout="$(bash "$isolate" layout "$root")" || { echo "check-skill-layout.sh: isolate.sh layout failed for $root" >&2; exit 64; }
roots="$(bash "$isolate" paths --roots)" || { echo "check-skill-layout.sh: isolate.sh paths --roots failed" >&2; exit 64; }

exec python3 - "$root" "$layout" "$roots" <<'PY'
import os
import re
import sys
from pathlib import Path

root = Path(sys.argv[1]).resolve()
LAYOUT = [ln.split(" ") for ln in sys.argv[2].splitlines() if ln.strip()]
ROOTS = dict(ln.split(": ", 1) for ln in sys.argv[3].splitlines() if ": " in ln)
RESERVED_NAMESPACES = {"meta", "workflows", "comparisons"}
ALLOWED_TOP_DIRS = {"references", "scripts", "assets"}
LICENSE_RE = re.compile(r"^(licen[cs]e|copying)(\.[a-z0-9]+)?$", re.IGNORECASE)
MD_LINK_RE = re.compile(r"\[[^\]]*\]\(([^)\s]+)(?:\s+\"[^\"]*\")?\)")
REL_ESCAPE_RE = re.compile(r"(?:^|[\s\"'`(\[])(\.\.(?:/[A-Za-z0-9._-]+)+/?)")
FRONTMATTER_NAME_RE = re.compile(r"^name:\s*['\"]?([A-Za-z0-9-]+)['\"]?\s*$", re.MULTILINE)

errors: list[str] = []


def err(msg: str) -> None:
    errors.append(msg)


def parse_skill_name(skill_md: Path) -> str:
    try:
        text = skill_md.read_text(encoding="utf-8")
    except OSError as exc:
        err(f"unreadable SKILL.md: {skill_md.relative_to(root)} ({exc})")
        return ""
    parts = text.split("---", 2)
    if len(parts) < 3 or not text.startswith("---"):
        return skill_md.parent.name
    m = FRONTMATTER_NAME_RE.search(parts[1])
    return m.group(1) if m else skill_md.parent.name


def discover_skills() -> dict[str, Path]:
    """Return mapping skill_id (<ns>/<name>) -> skill_dir, from the layout table of isolate.sh."""
    return {f[1]: root / f[2] for f in LAYOUT if f[0] == "skill"}


def check_namespaces() -> None:
    seen_ns: dict[str, tuple[str, str]] = {}
    for f in LAYOUT:
        if f[0] != "namespace":
            continue
        kind, ns, rel = f[1], f[2], f[3]
        if ns in RESERVED_NAMESPACES:
            err(f"reserved namespace '{ns}' used by {kind} directory: {rel}")
        if ns in seen_ns:
            prev_kind, prev_rel = seen_ns[ns]
            err(f"namespace collision '{ns}' between {prev_kind} ({prev_rel}) and {kind} ({rel})")
        else:
            seen_ns[ns] = (kind, rel)


def check_relative_escapes(skill_dir: Path) -> None:
    skill_real = skill_dir.resolve()
    for p in sorted(skill_dir.rglob("*")):
        if p.is_symlink():
            target = p.resolve()
            if not target.is_relative_to(skill_real):
                err(f"symlink escapes skill folder: {p.relative_to(root)} -> {target}")
            continue
        if not p.is_file():
            continue
        if p.suffix.lower() not in {".md", ".sh", ".py", ".txt", ".json", ".yaml", ".yml"}:
            continue
        try:
            text = p.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        rel_file = p.relative_to(root).as_posix()

        # 1. Markdown links
        if p.suffix.lower() == ".md":
            for m in MD_LINK_RE.finditer(text):
                raw = m.group(1)
                if "://" in raw or raw.startswith(("mailto:", "#", "<")):
                    continue
                path_part = raw.split("#", 1)[0].split("?", 1)[0]
                if not path_part:
                    continue
                if path_part.startswith("/"):
                    continue
                resolved = Path(os.path.normpath(p.parent / path_part))
                if not resolved.is_relative_to(skill_real):
                    err(f"relative link escapes skill folder: {rel_file} -> {raw}")

        # 2. Concrete relative ../<segment> path tokens
        for m in REL_ESCAPE_RE.finditer(text):
            token = m.group(1)
            resolved = Path(os.path.normpath(p.parent / token))
            if not resolved.is_relative_to(skill_real):
                err(f"relative path escapes skill folder: {rel_file} -> {token}")


def check_skill_package(skill_id: str, skill_dir: Path) -> None:
    rel_skill = skill_dir.relative_to(root).as_posix()
    for entry in sorted(skill_dir.iterdir()):
        name = entry.name
        if name == "SKILL.md" and entry.is_file():
            continue
        if entry.is_dir() and name in ALLOWED_TOP_DIRS:
            continue
        if entry.is_file() and LICENSE_RE.match(name):
            continue
        if name in {"evals", "tests"}:
            err(f"forbidden '{name}/' inside skill folder: {rel_skill}/{name}")
        else:
            err(f"unexpected entry in skill folder (B8): {rel_skill}/{name}")
    check_relative_escapes(skill_dir)


def check_consistency(skills: dict[str, Path]) -> None:
    # Check <cases_root>/<ns>/<name>/
    cases_root = root.joinpath(*ROOTS.get("cases root", "evals/cases").split("/"))
    if cases_root.is_dir():
        for ns_dir in sorted(cases_root.iterdir()):
            if not ns_dir.is_dir():
                continue
            ns = ns_dir.name
            for skill_case_dir in sorted(ns_dir.iterdir()):
                if not skill_case_dir.is_dir():
                    continue
                sid = f"{ns}/{skill_case_dir.name}"
                if sid not in skills:
                    err(f"orphan evals cases without matching skill '{sid}': {skill_case_dir.relative_to(root)}")

    # Check <workflows_root>/<wf>/
    wf_root = root.joinpath(*ROOTS.get("workflows root", "evals/workflows").split("/"))
    if wf_root.is_dir():
        for wf_dir in sorted(wf_root.iterdir()):
            if wf_dir.is_dir() and not (wf_dir / "cases.md").is_file():
                err(f"workflow folder missing cases.md: {wf_dir.relative_to(root)}")

    # Check tests/ skill test folders
    tests_root = root / "tests"
    if tests_root.is_dir():
        if (tests_root / "skills").is_dir():
            for d in sorted((tests_root / "skills").iterdir()):
                if d.is_dir() and f"meta/{d.name}" not in skills:
                    err(f"orphan skill tests without matching skill 'meta/{d.name}': {d.relative_to(root)}")
        if (tests_root / "packs").is_dir():
            for pack_dir in sorted((tests_root / "packs").iterdir()):
                if not pack_dir.is_dir():
                    continue
                for d in sorted(pack_dir.iterdir()):
                    sid = f"{pack_dir.name}/{d.name}"
                    if d.is_dir() and sid not in skills:
                        err(f"orphan pack skill tests without matching skill '{sid}': {d.relative_to(root)}")
        for kind, sub in [("extensions", tests_root / "extensions"), ("examples", tests_root / "examples")]:
            if not sub.is_dir():
                continue
            for ns_dir in sorted(sub.iterdir()):
                if not ns_dir.is_dir():
                    continue
                sk_sub = ns_dir / "skills"
                if sk_sub.is_dir():
                    for d in sorted(sk_sub.iterdir()):
                        sid = f"{ns_dir.name}/{d.name}"
                        if d.is_dir() and sid not in skills:
                            err(f"orphan {kind} skill tests without matching skill '{sid}': {d.relative_to(root)}")


check_namespaces()
skills = discover_skills()

seen_names: dict[str, str] = {}
for sid, sdir in sorted(skills.items()):
    sname = parse_skill_name(sdir / "SKILL.md")
    rel = sdir.relative_to(root).as_posix()
    if sname in seen_names:
        err(f"duplicate skill name '{sname}': {seen_names[sname]} and {rel}")
    elif sname:
        seen_names[sname] = rel
    check_skill_package(sid, sdir)

check_consistency(skills)

if errors:
    for e in errors:
        print(f"layout error: {e}", file=sys.stderr)
    sys.exit(1)

print(f"skill layout: {len(skills)} skills ok")
PY

