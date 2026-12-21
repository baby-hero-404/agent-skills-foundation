#!/usr/bin/env python3
# /// script
# requires-python = ">=3.9"
# dependencies = ["openpyxl==3.1.5"]
# ///
"""Convert XLSX <-> Markdown for document-conversion, keeping formulas.

Usage:
  uv run --offline --script xlsx-convert.py to-md   <in.xlsx> <out.md>   [--force]
  uv run --offline --script xlsx-convert.py from-md <in.md>   <out.xlsx> [--force]
  uv run --offline --script xlsx-convert.py --check            (prints "openpyxl <version>")
Needs Python 3.9+ and openpyxl 3.1.5 (declared above; `uv run --offline` uses the uv cache and never downloads).
Reads only <in>; writes only <out> (through a temporary file next to it); never uses the network.

to-md:   one `## <sheet>` per worksheet with a GFM table of values (first row is the header), then `### Formulas`
         (`cell`: `formula`) and `### Merged` (ranges). A merged range keeps its value in the first cell.
         A formula with no cached value shows `(not computed)`.
from-md: every GFM table becomes a sheet named after the nearest heading above it, or `Table <n>` when none.
         Plain numbers (123, -4.5, 1e3, 12.5%) become numbers; text starting with `=` becomes a formula;
         numbers with leading zeros, commas or other text stay text. `Formulas` and `Merged` lists are not read
         back, so XLSX -> MD -> XLSX keeps formulas only where a cell holds `=...`, and loses merged cells.
         Formulas written here have no cached value until Excel or LibreOffice opens the file.
Prints one `sheet:` summary line per sheet and `wrote: <out>`.
Exit: 0 ok, 3 openpyxl missing, 4 invalid input (unreadable workbook, no table, uneven table row),
      5 output exists without --force, 64 usage.
"""

import datetime
import os
import re
import sys
import tempfile

USAGE = "usage: xlsx-convert.py to-md <in.xlsx> <out.md> [--force] | from-md <in.md> <out.xlsx> [--force] | --check"
BAD_SHEET_CHARS = re.compile(r"[\[\]:*?/\\]")
DELIM = re.compile(r"^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$")
INT = re.compile(r"^[+-]?(0|[1-9]\d*)$")
FLOAT = re.compile(r"^[+-]?(?!0\d)(\d+\.\d*|\.\d+|\d+)([eE][+-]?\d+)?$")  # no leading zero: 0123 is a code
PERCENT = re.compile(r"^([+-]?(\d+\.?\d*|\.\d+))%$")


class Invalid(Exception):
    pass


def load_openpyxl():
    try:
        import openpyxl  # noqa: PLC0415 (imported late so usage errors work without it)
    except ImportError:
        print("error: openpyxl is not installed; run check-tools.sh xlsx-to-md", file=sys.stderr)
        sys.exit(3)
    return openpyxl


# ---------- XLSX -> Markdown ----------

def cell_text(value):
    if value is None:
        return ""
    if isinstance(value, bool):
        return "TRUE" if value else "FALSE"
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    if isinstance(value, (datetime.datetime, datetime.date, datetime.time)):
        return value.isoformat()
    text = str(value).replace("\r\n", "\n").replace("\n", "<br>")
    return text.replace("|", "\\|")


def code(text):
    ticks = "`"
    while ticks in text:
        ticks += "`"
    pad = " " if text.startswith("`") or text.endswith("`") else ""
    return f"{ticks}{pad}{text}{pad}{ticks}"


def formula_of(value):
    """Return the formula text of a cell value, or None when the cell holds no formula."""
    if isinstance(value, str) and value.startswith("=") and len(value) > 1:
        return value
    text = getattr(value, "text", None)  # ArrayFormula and DataTableFormula
    if isinstance(text, str):
        return text if text.startswith("=") else "=" + text
    return None


def to_md(src, dst):
    openpyxl = load_openpyxl()
    try:
        wb_f = openpyxl.load_workbook(src)
        wb_v = openpyxl.load_workbook(src, data_only=True)
    except Exception as err:  # openpyxl raises many types for damaged files
        raise Invalid(f"cannot read workbook {src}: {err}") from err
    out, summary = [], []
    for ws in wb_f.worksheets:
        wv = wb_v[ws.title]
        out.append(f"## {ws.title}\n")
        merged = sorted(str(r) for r in ws.merged_cells.ranges)
        covered = set()
        for rng in ws.merged_cells.ranges:
            for row in ws.iter_rows(min_row=rng.min_row, max_row=rng.max_row, min_col=rng.min_col, max_col=rng.max_col):
                for c in row:
                    if (c.row, c.column) != (rng.min_row, rng.min_col):
                        covered.add((c.row, c.column))
        rows, formulas, not_computed = [], [], 0
        max_row, max_col = ws.max_row, ws.max_column
        empty = max_row == 1 and max_col == 1 and ws.cell(1, 1).value is None
        if not empty:
            for r in range(1, max_row + 1):
                row = []
                for c in range(1, max_col + 1):
                    if (r, c) in covered:
                        row.append("")
                        continue
                    raw = ws.cell(r, c).value
                    f = formula_of(raw)
                    if f is not None:
                        formulas.append((ws.cell(r, c).coordinate, f))
                        val = wv.cell(r, c).value
                        if val is None:
                            not_computed += 1
                            row.append("(not computed)")
                        else:
                            row.append(cell_text(val))
                    else:
                        row.append(cell_text(raw))
                rows.append(row)
            out.append("| " + " | ".join(rows[0]) + " |")
            out.append("|" + "|".join(" --- " for _ in rows[0]) + "|")
            out.extend("| " + " | ".join(r) + " |" for r in rows[1:])
            out.append("")
        else:
            out.append("_Empty sheet._\n")
        if formulas:
            out.append("### Formulas\n")
            out.extend(f"- {code(ref)}: {code(f)}" for ref, f in formulas)
            out.append("")
        if merged:
            out.append("### Merged\n")
            out.extend(f"- {code(m)}" for m in merged)
            out.append("")
        summary.append(f"sheet: {ws.title} rows {0 if empty else max_row} cols {0 if empty else max_col} "
                       f"formulas {len(formulas)} not-computed {not_computed} merged {len(merged)}")
    write_atomic(dst, "\n".join(out).rstrip("\n") + "\n")
    return summary


# ---------- Markdown -> XLSX ----------

def split_row(line):
    s = line.strip()
    if s.startswith("|"):
        s = s[1:]
    if s.endswith("|") and not s.endswith("\\|"):
        s = s[:-1]
    cells, cur, i = [], "", 0
    while i < len(s):
        if s[i] == "\\" and i + 1 < len(s) and s[i + 1] == "|":
            cur += "|"
            i += 2
            continue
        if s[i] == "|":
            cells.append(cur.strip())
            cur = ""
        else:
            cur += s[i]
        i += 1
    cells.append(cur.strip())
    return cells


def parse_tables(text):
    """Return a list of (heading or None, header cells, body rows, first line number)."""
    lines = text.splitlines()
    i, tables, heading, used = 0, [], None, False
    if lines and lines[0].strip() == "---":
        for j in range(1, len(lines)):
            if lines[j].strip() in ("---", "..."):
                i = j + 1
                break
    fence = None
    while i < len(lines):
        line = lines[i]
        m = re.match(r"^ {0,3}(`{3,}|~{3,})", line)
        if fence:
            if m and m.group(1)[0] == fence[0] and len(m.group(1)) >= len(fence):
                fence = None
            i += 1
            continue
        if m:
            fence = m.group(1)
            i += 1
            continue
        h = re.match(r"^ {0,3}#{1,6}\s+(.*?)\s*#*\s*$", line)
        if h:
            heading, used = h.group(1).strip(), False
            i += 1
            continue
        if "|" in line and i + 1 < len(lines) and DELIM.match(lines[i + 1]) and "|" in lines[i + 1]:
            header = split_row(line)
            if len(split_row(lines[i + 1])) != len(header):
                raise Invalid(f"line {i + 2}: delimiter row has {len(split_row(lines[i + 1]))} cells, header has {len(header)}")
            body, j = [], i + 2
            while j < len(lines) and lines[j].strip() and "|" in lines[j]:
                row = split_row(lines[j])
                if len(row) != len(header):
                    raise Invalid(f"line {j + 1}: row has {len(row)} cells, header has {len(header)}")
                body.append(row)
                j += 1
            tables.append((None if used else heading, header, body, i + 1))
            used = True
            i = j
            continue
        i += 1
    return tables


def sheet_name(wanted, index, taken):
    name = BAD_SHEET_CHARS.sub("", wanted or "").strip().strip("'")[:31].strip()
    if not name:
        name = f"Table {index}"
    base, n = name, 2
    while name.lower() in taken:
        suffix = f" {n}"
        name = base[: 31 - len(suffix)].rstrip() + suffix
        n += 1
    taken.add(name.lower())
    return name


def convert_cell(text):
    if text == "":
        return None, None
    if text.startswith("=") and len(text) > 1:
        return text, None
    if INT.match(text):
        return int(text), None
    if FLOAT.match(text):
        return float(text), None
    p = PERCENT.match(text)
    if p:
        return float(p.group(1)) / 100, "0.0#%"
    return text, None


def from_md(src, dst):
    openpyxl = load_openpyxl()
    try:
        with open(src, encoding="utf-8") as f:
            text = f.read()
    except UnicodeDecodeError as err:
        raise Invalid(f"{src} is not UTF-8 text: {err}") from err
    tables = parse_tables(text)
    if not tables:
        raise Invalid(f"no GFM table in {src}")
    wb = openpyxl.Workbook()
    wb.remove(wb.active)
    taken, summary = set(), []
    bold = openpyxl.styles.Font(bold=True)
    for n, (heading, header, body, _line) in enumerate(tables, 1):
        ws = wb.create_sheet(sheet_name(heading, n, taken))
        formulas = 0
        for r, row in enumerate([header] + body, 1):
            for c, cell in enumerate(row, 1):
                value, fmt = convert_cell(cell) if r > 1 else (cell or None, None)
                target = ws.cell(r, c, value)
                if r == 1:
                    target.font = bold
                if fmt:
                    target.number_format = fmt
                if isinstance(value, str) and value.startswith("="):
                    formulas += 1
        summary.append((ws.title, len(body) + 1, len(header), formulas))
    tmp = temp_path(dst)
    try:
        wb.save(tmp)
        check = openpyxl.load_workbook(tmp)
        got = [(ws.title, ws.max_row, ws.max_column) for ws in check.worksheets]
        if got != [(t, r, c) for t, r, c, _ in summary]:
            raise Invalid(f"read-back mismatch: wrote {summary}, read {got}")
        os.replace(tmp, dst)
    finally:
        if os.path.exists(tmp):
            os.remove(tmp)
    lines = [f"sheet: {t} rows {r} cols {c} formulas {f}" for t, r, c, f in summary]
    total = sum(f for *_, f in summary)
    lines.append(f"formulas without cached values: {total} (computed when the file is opened in Excel or LibreOffice)")
    return lines


# ---------- shared ----------

def temp_path(dst):
    fd, tmp = tempfile.mkstemp(prefix=".xlsx-convert-", suffix=os.path.splitext(dst)[1], dir=os.path.dirname(os.path.abspath(dst)))
    os.close(fd)
    return tmp


def write_atomic(dst, text):
    tmp = temp_path(dst)
    try:
        with open(tmp, "w", encoding="utf-8") as f:
            f.write(text)
        os.replace(tmp, dst)
    finally:
        if os.path.exists(tmp):
            os.remove(tmp)


def main(argv):
    args = argv[1:]
    if args == ["--check"]:
        openpyxl = load_openpyxl()
        print(f"openpyxl {openpyxl.__version__}")
        return 0
    force = "--force" in args
    args = [a for a in args if a != "--force"]
    if len(args) != 3 or args[0] not in ("to-md", "from-md"):
        print(USAGE, file=sys.stderr)
        return 64
    mode, src, dst = args
    ins, outs = ((".xlsx", ".xlsm"), (".md",)) if mode == "to-md" else ((".md", ".markdown"), (".xlsx",))
    if not src.lower().endswith(ins) or not dst.lower().endswith(outs):
        print(f"{USAGE}\n{mode} reads {'/'.join(ins)} and writes {'/'.join(outs)}", file=sys.stderr)
        return 64
    if (os.path.exists(dst) or os.path.islink(dst)) and not force:
        print(f"error: {dst} exists; choose another name or pass --force", file=sys.stderr)
        return 5
    if not os.path.isfile(src):
        print(f"error: input not found: {src}", file=sys.stderr)
        return 4
    if not os.path.isdir(os.path.dirname(os.path.abspath(dst))):
        print(f"error: output folder does not exist: {os.path.dirname(os.path.abspath(dst))}", file=sys.stderr)
        return 4
    try:
        lines = to_md(src, dst) if mode == "to-md" else from_md(src, dst)
    except Invalid as err:
        print(f"error: {err}", file=sys.stderr)
        return 4
    print("\n".join(lines))
    print(f"wrote: {dst}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
