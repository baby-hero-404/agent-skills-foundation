#!/usr/bin/env python3
"""The working-principles block: built from the `**Rule:**` lines of core/policies/, and found, replaced or removed
inside a rule file (working-principles OpenSpec D2, D3; design.md sections 2-4).

Usage: principles.py build [--policies-dir <dir>] [--omit <id>]...   prints the block; exit 0 ok, 1 invalid source or
       unknown id, 64 usage. --omit drops one rule line, only to build the third arm of an A/B case (a block without the
       line under test); the adapter never passes it.
Uses only the Python standard library; never uses the network, never writes.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

BEGIN = "<!-- working-principles begin -->"
END = "<!-- working-principles end -->"
SOURCES = ("safety-policies.md", "working-principles.md")
TITLE = "## Working principles"
NOTE = ("Installed by the Agent Skills Foundation adapter. "
        "If you edit this block, the adapter no longer updates or removes it.")
MAX_RULE_CHARS = 200
MAX_LINES = 20   # lines between the markers (design.md section 2)
DEFAULT_POLICIES = Path(__file__).resolve().parent.parent.parent / "core" / "policies"

HEADING = re.compile(r"^## ([PW][0-9]+)\. \S")
RULE = "**Rule:** "


class PrinciplesError(Exception):
    """The source files or a rule file cannot be used; the caller writes nothing."""


def extract_rules(policies_dir: Path) -> list[tuple[str, str]]:
    """(id, sentence) for every `## P<n>.` / `## W<n>.` section, in file order: safety policies, then principles."""
    rules: list[tuple[str, str]] = []
    seen: set[str] = set()
    for name in SOURCES:
        path = policies_dir / name
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except (OSError, UnicodeDecodeError) as err:
            raise PrinciplesError(f"cannot read {path}: {err}") from err
        current = None
        found_rule = False
        for line in lines + ["## end"]:
            if line.startswith("## "):
                if current and not found_rule:
                    raise PrinciplesError(f"{path}: section {current} has no '{RULE.strip()}' line")
                m = HEADING.match(line)
                current = m.group(1) if m else None
                found_rule = False
                if current:
                    if current in seen:
                        raise PrinciplesError(f"{path}: duplicate section {current}")
                    seen.add(current)
                continue
            if current and not found_rule and line.startswith(RULE):
                text = line[len(RULE):].strip()
                if not text:
                    raise PrinciplesError(f"{path}: the rule of {current} is empty")
                if len(text) > MAX_RULE_CHARS:
                    raise PrinciplesError(f"{path}: the rule of {current} has {len(text)} characters (limit {MAX_RULE_CHARS})")
                rules.append((current, text))
                found_rule = True
    if not rules:
        raise PrinciplesError(f"no rules found in {policies_dir}")
    return rules


def build_block(policies_dir: Path = DEFAULT_POLICIES, omit: tuple[str, ...] = ()) -> str:
    """The block, markers included, ending with a newline. `omit` drops the lines of those rule ids."""
    rules = extract_rules(policies_dir)
    unknown = sorted(set(omit) - {rid for rid, _ in rules})
    if unknown:
        raise PrinciplesError(f"no rule {', '.join(unknown)} in {policies_dir}")
    rules = [(rid, text) for rid, text in rules if rid not in omit]
    if not rules:
        raise PrinciplesError("--omit leaves no rule in the block")
    inner = [TITLE, NOTE] + [f"- {rid}. {text}" for rid, text in rules]
    if len(inner) > MAX_LINES:
        raise PrinciplesError(f"the block has {len(inner)} lines between the markers (limit {MAX_LINES})")
    return "\n".join([BEGIN, *inner, END]) + "\n"


def find_block(text: str) -> tuple[int, int] | None:
    """Line indexes (begin, end) of the block, or None when there is none. Raises on broken markers (rule-standard C3)."""
    begins: list[int] = []
    ends: list[int] = []
    for i, line in enumerate(text.split("\n")):
        if line == BEGIN:
            begins.append(i)
        elif line == END:
            ends.append(i)
        elif "working-principles begin" in line or "working-principles end" in line:
            raise PrinciplesError(f"line {i + 1}: marker line has other characters")
    if not begins and not ends:
        return None
    if len(begins) != 1 or len(ends) != 1:
        where = ", ".join(str(i + 1) for i in sorted(begins + ends))
        raise PrinciplesError(f"lines {where}: expected exactly one begin and one end marker")
    if ends[0] < begins[0]:
        raise PrinciplesError(f"line {ends[0] + 1}: end marker before the begin marker")
    return begins[0], ends[0]


def newline_of(text: str) -> str:
    """The rule file's line break: CRLF when every line ends with one, LF otherwise. A file with both is refused, because
    the block could not match the file's own line breaks."""
    crlf = text.count("\r\n")
    if crlf and text.count("\n") != crlf:
        raise PrinciplesError("the file mixes CRLF and LF line endings")
    return "\r\n" if crlf else "\n"


def _to_lf(text: str) -> tuple[str, str]:
    nl = newline_of(text)
    return (text.replace("\r\n", "\n") if nl == "\r\n" else text), nl


def _from_lf(text: str, nl: str) -> str:
    return text.replace("\n", "\r\n") if nl == "\r\n" else text


def block_text(text: str) -> str | None:
    """The block as it stands in `text` (markers included, LF line breaks, newline-terminated), or None."""
    lf, _ = _to_lf(text)
    span = find_block(lf)
    if span is None:
        return None
    lines = lf.split("\n")
    return "\n".join(lines[span[0]:span[1] + 1]) + "\n"


def insert_block(text: str, block: str) -> tuple[str, str]:
    """`text` with the block appended, in the file's line breaks. Returns (new text, prefix): the LF text added between the
    old end of the file and the block, kept in the manifest so that remove_block gives back the same bytes."""
    if text == "":
        return block, ""
    lf, nl = _to_lf(text)
    prefix = "" if lf.endswith("\n\n") else "\n" if lf.endswith("\n") else "\n\n"
    return _from_lf(lf + prefix + block, nl), prefix


def replace_block(text: str, block: str) -> str:
    lf, nl = _to_lf(text)
    begin, end = find_block(lf)  # type: ignore[misc]
    lines = lf.split("\n")
    return _from_lf("\n".join(lines[:begin] + block.rstrip("\n").split("\n") + lines[end + 1:]), nl)


def remove_block(text: str, prefix: str) -> str:
    """`text` without the block and without what insert_block added before it (`prefix`). When the block is still last,
    the result is the file as it was before the install, byte for byte. When text follows the block, only the blank
    separator line goes, so that no two lines are joined."""
    lf, nl = _to_lf(text)
    begin, end = find_block(lf)  # type: ignore[misc]
    lines = lf.split("\n")
    start = sum(len(line) + 1 for line in lines[:begin])
    stop = min(sum(len(line) + 1 for line in lines[:end + 1]), len(lf))
    head, tail = lf[:start], lf[stop:]
    if prefix and not tail and head.endswith(prefix):
        head = head[:-len(prefix)]
    elif prefix and tail and head.endswith("\n\n"):
        head = head[:-1]
    return _from_lf(head + tail, nl)


def entry_prefix(entry: dict) -> str:
    """The prefix a manifest entry recorded; entries written before it existed hold `separator` (one blank line)."""
    prefix = entry.get("prefix")
    if prefix is None:
        prefix = "\n" if entry.get("separator") else ""
    return prefix


def main() -> int:
    parser = argparse.ArgumentParser(prog="principles.py")
    sub = parser.add_subparsers(dest="cmd", required=True)
    p_build = sub.add_parser("build")
    p_build.add_argument("--policies-dir", default=str(DEFAULT_POLICIES))
    p_build.add_argument("--omit", action="append", default=[], metavar="ID")
    try:
        args = parser.parse_args()
    except SystemExit:
        return 64
    try:
        sys.stdout.write(build_block(Path(args.policies_dir), tuple(args.omit)))
    except PrinciplesError as err:
        print(f"error: {err}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
