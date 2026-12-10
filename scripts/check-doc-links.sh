#!/usr/bin/env bash
# Check that every relative Markdown link points at a file or folder that exists, so a moved or renamed path is caught
# by `make verify` instead of by a reader (AGENTS.md rule 9). Reads only; never uses the network.
# Checked: [text](target) in every *.md under <root>. Not checked: URLs, #anchors-only, the anchor part of a link,
# links inside code blocks or code spans, placeholders (targets with < > ... $ * { }), and test fixtures
# (evals/cases/*/*/files/, which hold made-up skills). Usage: check-doc-links.sh [<repository-root>]. Exit: 0 ok, 1 broken link, 64 usage.

set -o pipefail
[ $# -le 1 ] || { echo "usage: check-doc-links.sh [<repository-root>]" >&2; exit 64; }
root="${1:-.}"
[ -d "$root" ] || { echo "usage: check-doc-links.sh [<repository-root>] (missing $root)" >&2; exit 64; }

# Where cases, workflows, and fixture subfolders live is defined once, in isolate.sh (the `paths --roots` command).
isolate="${ASF_ISOLATE:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/skills/skill-evaluator/scripts/isolate.sh}"
[ -f "$isolate" ] || { echo "check-doc-links.sh: isolate.sh not found: $isolate" >&2; exit 64; }
roots="$(bash "$isolate" paths --roots)" || { echo "check-doc-links.sh: isolate.sh paths --roots failed" >&2; exit 64; }

exec python3 - "$root" "$roots" <<'PY'
import re
import sys
from pathlib import Path
from urllib.parse import unquote

root = Path(sys.argv[1]).resolve()
ROOTS = dict(ln.split(": ", 1) for ln in sys.argv[2].splitlines() if ": " in ln)


def root_parts(key: str, default: str) -> tuple[str, ...]:
    return tuple(p for p in ROOTS.get(key, default).split("/") if p)


CASES_PARTS = root_parts("cases root", "evals/cases")
WORKFLOWS_PARTS = root_parts("workflows root", "evals/workflows")
FIXTURES_SUB = root_parts("fixtures sub", "files")[0]
SKIP_DIRS = {".git", "node_modules", ".tools", ".evals", ".venv"}
FENCE_RE = re.compile(r"^(\s*)(`{3,}|~{3,})")
CODE_SPAN_RE = re.compile(r"`+[^`\n]*`+")
LINK_RE = re.compile(r"!?\[[^\]]*\]\(\s*<?([^)\s>]+)>?(?:\s+\"[^\"]*\")?\s*\)")
PLACEHOLDER_RE = re.compile(r"[<>$*{}]|\.\.\.")
EXTERNAL_RE = re.compile(r"^(?:[A-Za-z][A-Za-z0-9+.-]*:|//|#)")


def skipped(rel: Path) -> bool:
    parts = rel.parts
    if any(p in SKIP_DIRS for p in parts):
        return True
    # fixtures of skill cases: <cases_root>/<ns>/<name>/<fixtures_sub>/
    cn = len(CASES_PARTS)
    if len(parts) > cn + 2 and parts[:cn] == CASES_PARTS and parts[cn + 2] == FIXTURES_SUB:
        return True
    # fixtures of workflow cases: <workflows_root>/<wf>/<fixtures_sub>/
    wn = len(WORKFLOWS_PARTS)
    if len(parts) > wn + 1 and parts[:wn] == WORKFLOWS_PARTS and parts[wn + 1] == FIXTURES_SUB:
        return True
    return False


errors = []
checked = 0
for md in sorted(root.rglob("*.md")):
    rel = md.relative_to(root)
    if skipped(rel) or md.is_symlink():
        continue
    try:
        lines = md.read_text(encoding="utf-8", errors="ignore").splitlines()
    except OSError:
        continue
    fence = None
    for n, line in enumerate(lines, 1):
        m = FENCE_RE.match(line)
        if m:
            if fence is None:
                fence = m.group(2)[0]
            elif m.group(2)[0] == fence:
                fence = None
            continue
        if fence is not None:
            continue
        for lm in LINK_RE.finditer(CODE_SPAN_RE.sub("", line)):
            target = lm.group(1)
            if EXTERNAL_RE.match(target) or PLACEHOLDER_RE.search(target):
                continue
            path = unquote(target.split("#", 1)[0].split("?", 1)[0])
            if not path:
                continue
            base = root if path.startswith("/") else md.parent
            checked += 1
            if not (base / path.lstrip("/")).exists():
                errors.append(f"{rel.as_posix()}:{n}: broken link: {target}")

if errors:
    print("\n".join(errors))
    print(f"doc links: {len(errors)} broken")
    sys.exit(1)
print(f"doc links: {checked} relative links ok")
PY
