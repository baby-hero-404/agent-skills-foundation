#!/usr/bin/env python3
"""Inspect a document before and after a document-conversion run.

Usage: inspect-input.py <file>   (.docx .docm .dotx .pptx .pptm .potx .xlsx .xlsm .xltx .pdf .md .markdown)
Needs Python 3.9+ standard library; for PDF also pdfinfo and pdftotext (Poppler) on PATH.
Reads only the given file (and, for Markdown, checks that local image paths exist); never extracts to disk,
never writes, never uses the network, never runs macros.

Prints `format: <kind>`, then facts used to verify a conversion:
  count: <name> <n>          headings, tables, media, slides, notes, sheets, formulas, pages, external-hyperlinks
  slide: <n> <title>         PPTX slide titles in order (empty title allowed)
  sheet: <name>              XLSX sheet names in order
  heading: <level> <text>    Markdown headings of level 1-2 in order
  title: yes|no              Markdown has a `title` in its YAML metadata
  low-text-pages: <list|none>  PDF pages with fewer than 20 non-space characters
Then one line per finding:
  ask: <what>   the user must decide first (macro, external link other than a hyperlink, image outside the
                folder or missing, raw format block)
  stop: <what>  do not convert (archive limits, unsafe entry path, symlink entry, OLE file: encrypted or legacy
                format, encrypted PDF, PDF without any text page, image from a URL)
  error: <why>  the file is missing, unreadable or damaged, or Poppler is missing
Exit: 0 nothing found, 1 ask, 3 stop, 4 error, 64 usage. The highest applies.
"""

import os
import re
import shutil
import stat
import subprocess
import sys
import zipfile
import xml.etree.ElementTree as ET

MAX_MEMBER = 32 * 1024 * 1024
MAX_TOTAL = 128 * 1024 * 1024
MAX_ENTRIES = 10_000
MAX_RATIO = 100
RATIO_FLOOR = 1024 * 1024  # a member is checked for its own ratio only above this size
LOW_TEXT = 20
OLE_MAGIC = b"\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1"
RAW_FORMATS = {"typst", "openxml", "latex", "tex", "html", "html4", "html5", "context", "ms", "rtf", "icml"}
URL_SCHEMES = {"http", "https", "ftp", "ftps", "smb", "sftp", "ws", "wss"}

NS = {
    "w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main",
    "a": "http://schemas.openxmlformats.org/drawingml/2006/main",
    "p": "http://schemas.openxmlformats.org/presentationml/2006/main",
    "s": "http://schemas.openxmlformats.org/spreadsheetml/2006/main",
    "r": "http://schemas.openxmlformats.org/officeDocument/2006/relationships",
    "rel": "http://schemas.openxmlformats.org/package/2006/relationships",
}
HYPERLINK_TYPE = "/relationships/hyperlink"
KINDS = {
    ".docx": "docx", ".docm": "docx", ".dotx": "docx",
    ".pptx": "pptx", ".pptm": "pptx", ".potx": "pptx",
    ".xlsx": "xlsx", ".xlsm": "xlsx", ".xltx": "xlsx",
    ".pdf": "pdf", ".md": "markdown", ".markdown": "markdown",
}


class Damaged(Exception):
    """The input cannot be read as the format it claims to be."""


class Report:
    def __init__(self):
        self.lines, self.level = [], 0

    def out(self, text):
        self.lines.append(text)

    def ask(self, text):
        self.out(f"ask: {text}")
        self.level = max(self.level, 1)

    def stop(self, text):
        self.out(f"stop: {text}")
        self.level = max(self.level, 3)

    def error(self, text):
        self.out(f"error: {text}")
        self.level = max(self.level, 4)


def one_line(text):
    return " ".join(str(text).split())


# ---------- Office (OOXML) ----------

def check_archive(z, rep):
    """Apply size, count, ratio and path limits. Returns False when the archive must not be read further."""
    infos = z.infolist()
    ok = True
    if len(infos) > MAX_ENTRIES:
        rep.stop(f"archive has {len(infos)} entries (limit {MAX_ENTRIES})")
        return False
    total = packed = 0
    for i in infos:
        name = i.filename
        parts = name.replace("\\", "/").split("/")
        if name.startswith(("/", "\\")) or re.match(r"^[A-Za-z]:", name) or ".." in parts:
            rep.stop(f"unsafe entry path {name!r}")
            ok = False
        if stat.S_ISLNK(i.external_attr >> 16):
            rep.stop(f"symlink entry {name!r}")
            ok = False
        if i.file_size > MAX_MEMBER:
            rep.stop(f"entry {name!r} is {i.file_size} bytes uncompressed (limit {MAX_MEMBER})")
            ok = False
        if i.file_size > RATIO_FLOOR and i.compress_size and i.file_size / i.compress_size > MAX_RATIO:
            rep.stop(f"entry {name!r} compression ratio above {MAX_RATIO}")
            ok = False
        total += i.file_size
        packed += i.compress_size
    if total > MAX_TOTAL:
        rep.stop(f"archive is {total} bytes uncompressed (limit {MAX_TOTAL})")
        ok = False
    elif total > RATIO_FLOOR and packed and total / packed > MAX_RATIO:
        rep.stop(f"archive compression ratio above {MAX_RATIO}")
        ok = False
    return ok


def read_xml(z, name):
    try:
        data = z.read(name)
    except KeyError as err:
        raise Damaged(f"missing part {name}") from err
    except (zipfile.BadZipFile, OSError, RuntimeError, ValueError) as err:
        raise Damaged(f"cannot read part {name}: {err}") from err
    head = data[:4096]
    if b"<!DOCTYPE" in data or b"<!ENTITY" in head:
        raise Damaged(f"part {name} declares a DTD or entities")
    try:
        return ET.fromstring(data)
    except ET.ParseError as err:
        raise Damaged(f"part {name} is not well-formed XML: {err}") from err


def rels_targets(z, rels_name):
    """Map relationship id -> (target, type, external) for one .rels part."""
    if rels_name not in z.namelist():
        return {}
    root = read_xml(z, rels_name)
    out = {}
    for rel in root.findall("rel:Relationship", NS):
        out[rel.get("Id")] = (rel.get("Target", ""), rel.get("Type", ""), rel.get("TargetMode") == "External")
    return out


def check_relationships(z, rep):
    hyperlinks = 0
    for name in sorted(n for n in z.namelist() if n.endswith(".rels")):
        for target, rtype, external in rels_targets(z, name).values():
            if not external:
                continue
            if rtype.endswith(HYPERLINK_TYPE):
                hyperlinks += 1
            else:
                rep.ask(f"external {rtype.rsplit('/', 1)[-1] or 'link'} in {name} -> {target}")
    rep.out(f"count: external-hyperlinks {hyperlinks}")


def part_path(base_dir, target):
    """Resolve a relationship target relative to the folder of the part that owns it."""
    if target.startswith("/"):
        return target.lstrip("/")
    parts = [p for p in base_dir.split("/") if p] + target.split("/")
    out = []
    for p in parts:
        if p == "..":
            if out:
                out.pop()
        elif p and p != ".":
            out.append(p)
    return "/".join(out)


def inspect_docx(z, rep):
    root = read_xml(z, "word/document.xml")
    headings = 0
    for p in root.iter(f"{{{NS['w']}}}p"):
        style = p.find("w:pPr/w:pStyle", NS)
        if style is not None and re.fullmatch(r"Heading[1-9]", style.get(f"{{{NS['w']}}}val", "")):
            headings += 1
    tables = sum(1 for _ in root.iter(f"{{{NS['w']}}}tbl"))
    media = sum(1 for n in z.namelist() if n.startswith("word/media/") and not n.endswith("/"))
    rep.out(f"count: headings {headings}")
    rep.out(f"count: tables {tables}")
    rep.out(f"count: media {media}")


def shape_text(sp):
    return one_line("".join(t.text or "" for t in sp.iter(f"{{{NS['a']}}}t")))


def inspect_pptx(z, rep):
    pres = read_xml(z, "ppt/presentation.xml")
    rels = rels_targets(z, "ppt/_rels/presentation.xml.rels")
    slides = []
    for sid in pres.findall("p:sldIdLst/p:sldId", NS):
        rid = sid.get(f"{{{NS['r']}}}id")
        if rid not in rels:
            raise Damaged(f"slide relationship {rid} not found")
        slides.append(part_path("ppt", rels[rid][0]))
    tables = 0
    titles = []
    for path in slides:
        root = read_xml(z, path)
        tables += sum(1 for _ in root.iter(f"{{{NS['a']}}}tbl"))
        title = ""
        for sp in root.iter(f"{{{NS['p']}}}sp"):
            ph = sp.find("p:nvSpPr/p:nvPr/p:ph", NS)
            if ph is not None and ph.get("type") in ("title", "ctrTitle"):
                title = shape_text(sp)
                break
        titles.append(title)
    notes = sum(1 for n in z.namelist() if re.fullmatch(r"ppt/notesSlides/notesSlide\d+\.xml", n))
    rep.out(f"count: slides {len(slides)}")
    for i, title in enumerate(titles, 1):
        rep.out(f"slide: {i} {title}".rstrip())
    rep.out(f"count: notes {notes}")
    rep.out(f"count: tables {tables}")


def inspect_xlsx(z, rep):
    book = read_xml(z, "xl/workbook.xml")
    rels = rels_targets(z, "xl/_rels/workbook.xml.rels")
    names, formulas = [], 0
    for sheet in book.findall("s:sheets/s:sheet", NS):
        names.append(one_line(sheet.get("name", "")))
        rid = sheet.get(f"{{{NS['r']}}}id")
        if rid not in rels:
            raise Damaged(f"sheet relationship {rid} not found")
        path = part_path("xl", rels[rid][0])
        if path in z.namelist() and "/worksheets/" in path:
            formulas += sum(1 for _ in read_xml(z, path).iter(f"{{{NS['s']}}}f"))
    rep.out(f"count: sheets {len(names)}")
    for name in names:
        rep.out(f"sheet: {name}")
    rep.out(f"count: formulas {formulas}")


def inspect_office(path, kind, rep):
    with open(path, "rb") as f:
        head = f.read(8)
    if head == OLE_MAGIC:
        rep.stop("OLE file: either encrypted with a password or a legacy .doc/.ppt/.xls format")
        return
    try:
        z = zipfile.ZipFile(path)
    except (zipfile.BadZipFile, OSError) as err:
        raise Damaged(f"not a readable Office (ZIP) file: {err}") from err
    with z:
        if not check_archive(z, rep):
            return
        for n in z.namelist():
            if n.lower().endswith("vbaproject.bin"):
                rep.ask(f"macro project {n}")
        check_relationships(z, rep)
        {"docx": inspect_docx, "pptx": inspect_pptx, "xlsx": inspect_xlsx}[kind](z, rep)


# ---------- PDF ----------

def inspect_pdf(path, rep):
    with open(path, "rb") as f:
        data = f.read()
    if not data.startswith(b"%PDF-"):
        raise Damaged("not a PDF file (no %PDF- header)")
    if re.search(rb"/Encrypt\s*(<<|\d+\s+\d+\s+R)", data):
        rep.stop("encrypted PDF")
        return
    for tool in ("pdfinfo", "pdftotext"):
        if not shutil.which(tool):
            rep.error(f"{tool} not found (Poppler); run check-tools.sh pdf-to-md")
            return
    info = subprocess.run(["pdfinfo", path], capture_output=True, text=True, errors="replace")
    if info.returncode != 0:
        raise Damaged(f"pdfinfo failed: {one_line(info.stderr)[:200]}")
    pages = re.search(r"^Pages:\s+(\d+)", info.stdout, re.M)
    if not pages:
        raise Damaged("pdfinfo reported no page count")
    pages = int(pages.group(1))
    text = subprocess.run(["pdftotext", "-enc", "UTF-8", path, "-"], capture_output=True)
    if text.returncode != 0:
        raise Damaged(f"pdftotext failed: {one_line(text.stderr.decode('utf-8', 'replace'))[:200]}")
    chunks = text.stdout.decode("utf-8", "replace").split("\f")[:pages]
    chunks += [""] * (pages - len(chunks))
    low = [i for i, c in enumerate(chunks, 1) if len("".join(c.split())) < LOW_TEXT]
    rep.out(f"count: pages {pages}")
    rep.out("low-text-pages: " + (",".join(map(str, low)) if low else "none"))
    if pages and len(low) == pages:
        rep.stop("no page has a text layer (scanned PDF); OCR is outside this skill")


# ---------- Markdown ----------

FENCE = re.compile(r"^ {0,3}(`{3,}|~{3,})\s*(\{=?\s*([A-Za-z0-9_+-]+)[^}]*\}|=?([A-Za-z0-9_+-]+))?")
ATX = re.compile(r"^ {0,3}(#{1,6})(?:\s+(.*?))?\s*$")
DELIM = re.compile(r"^\s*\|?\s*:?-{1,}:?\s*(\|\s*:?-{1,}:?\s*)*\|?\s*$")
INLINE_IMG = re.compile(r"!\[[^\]]*\]\(\s*<?([^)\s>]+)>?(?:\s+[\"'(][^)]*)?\)")
REF_IMG = re.compile(r"!\[([^\]]*)\]\[([^\]]*)\]|!\[([^\]]+)\](?![\[(])")
REF_DEF = re.compile(r"^ {0,3}\[([^\]]+)\]:\s*<?(\S+?)>?(?:\s|$)")
HTML_IMG = re.compile(r"<img\b[^>]*\bsrc\s*=\s*[\"']?([^\"'\s>]+)", re.I)
RAW_INLINE = re.compile(r"`+[^`]*`+\{=\s*([A-Za-z0-9_+-]+)\s*\}")


def scheme_of(target):
    if target.startswith("//"):
        return "//"
    m = re.match(r"^([A-Za-z][A-Za-z0-9+.-]*):", target)
    if m and not re.match(r"^[A-Za-z]:[\\/]", target):
        return m.group(1).lower()
    return None


def check_image(target, line_no, base, rep):
    scheme = scheme_of(target)
    if scheme == "data":
        return
    if scheme in URL_SCHEMES or scheme == "//":
        rep.stop(f"line {line_no}: image from a URL {target}")
        return
    if scheme == "file" or (scheme is None and (os.path.isabs(target) or re.match(r"^[A-Za-z]:[\\/]", target))):
        rep.ask(f"line {line_no}: image outside the Markdown folder {target}")
        return
    if scheme is not None:
        rep.stop(f"line {line_no}: image with scheme {scheme}: {target}")
        return
    local = target.split("#", 1)[0].split("?", 1)[0]
    full = os.path.realpath(os.path.join(base, local))
    if os.path.commonpath([full, base]) != base:
        rep.ask(f"line {line_no}: image outside the Markdown folder {target}")
    elif not os.path.isfile(full):
        rep.ask(f"line {line_no}: image not found {target}")


def inspect_markdown(path, rep):
    try:
        with open(path, encoding="utf-8") as f:
            lines = f.read().splitlines()
    except UnicodeDecodeError as err:
        raise Damaged(f"not UTF-8 text: {err}") from err
    base = os.path.realpath(os.path.dirname(os.path.abspath(path)))
    start, title = 0, False
    if lines and lines[0].strip() == "---":
        for i in range(1, len(lines)):
            if lines[i].strip() in ("---", "..."):
                title = any(re.match(r"^title\s*:\s*\S", l) for l in lines[1:i])
                start = i + 1
                break
    headings, h12, tables = 0, [], 0
    refs, ref_uses = {}, []
    fence = None
    prev = ""
    for idx in range(start, len(lines)):
        line, no = lines[idx], idx + 1
        m = FENCE.match(line)
        if fence:
            if m and m.group(1)[0] == fence[0] and len(m.group(1)) >= len(fence) and not line.strip()[len(m.group(1)):].strip():
                fence = None
            prev = ""
            continue
        if m:
            fence = m.group(1)
            fmt = (m.group(3) or "").lower() if m.group(2) and m.group(2).startswith("{=") else ""
            if not fmt and m.group(2) and m.group(2).startswith("=") and m.group(4):
                fmt = m.group(4).lower()
            if fmt in RAW_FORMATS:
                rep.ask(f"line {no}: raw {fmt} block")
            prev = ""
            continue
        level = text = None
        a = ATX.match(line)
        if a:
            level, text = len(a.group(1)), re.sub(r"\s+#+\s*$", "", a.group(2) or "")
        elif prev.strip() and not prev.lstrip().startswith(("|", "-", "*", "+", ">")) and re.match(r"^ {0,3}(=+|-+)\s*$", line) and "|" not in prev:
            level, text = (1 if line.strip()[0] == "=" else 2), prev.strip()
        if level:
            headings += 1
            if level <= 2:
                h12.append((level, one_line(text)))
        if DELIM.match(line) and "|" in line + prev and "|" in prev and prev.strip():
            tables += 1
        d = REF_DEF.match(line)
        if d:
            refs[d.group(1).strip().lower()] = (d.group(2), no)
        for t in INLINE_IMG.findall(line) + HTML_IMG.findall(line):
            check_image(t, no, base, rep)
        for full_alt, ref, short in REF_IMG.findall(line):
            ref_uses.append(((ref or full_alt or short).strip().lower(), no))
        for fmt in RAW_INLINE.findall(line):
            if fmt.lower() in RAW_FORMATS:
                rep.ask(f"line {no}: raw {fmt.lower()} inline")
        prev = line
    for key, no in ref_uses:
        if key in refs:
            check_image(refs[key][0], no, base, rep)
    rep.out(f"title: {'yes' if title else 'no'}")
    rep.out(f"count: headings {headings}")
    for level, text in h12:
        rep.out(f"heading: {level} {text}".rstrip())
    rep.out(f"count: tables {tables}")


def main(argv):
    if len(argv) != 2:
        print("usage: inspect-input.py <file>", file=sys.stderr)
        return 64
    path = argv[1]
    kind = KINDS.get(os.path.splitext(path)[1].lower())
    if not kind:
        print(f"usage: inspect-input.py <file>; unsupported extension (supported: {' '.join(sorted(KINDS))})", file=sys.stderr)
        return 64
    rep = Report()
    rep.out(f"format: {kind}")
    try:
        if not os.path.isfile(path):
            raise Damaged(f"file not found: {path}")
        if not os.access(path, os.R_OK):
            raise Damaged(f"no permission to read: {path}")
        if kind == "pdf":
            inspect_pdf(path, rep)
        elif kind == "markdown":
            inspect_markdown(path, rep)
        else:
            inspect_office(path, kind, rep)
    except Damaged as err:
        rep.error(str(err))
    except OSError as err:
        rep.error(f"cannot read {path}: {err}")
    print("\n".join(rep.lines))
    return rep.level


if __name__ == "__main__":
    sys.exit(main(sys.argv))
