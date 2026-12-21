#!/usr/bin/env bash
# Tests of packs/general/document-conversion/scripts/inspect-input.py: success and failure paths.
# Run: bash inspect-input.test.sh. Works only in a temporary folder; needs bash and python3. The PDF text-layer
# tests also need pdfinfo and pdftotext (Poppler) and print SKIP without them.

S="$(cd "$(dirname "$0")/../../../.." && pwd)/packs/general/document-conversion/scripts/inspect-input.py"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0; skip=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
run() { python3 -I "$S" "$@" 2>&1; }

cat > "$T/gen.py" <<'PY'
import sys, zipfile, os
d = sys.argv[1]
W = 'xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"'
R = 'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"'
REL = 'xmlns="http://schemas.openxmlformats.org/package/2006/relationships"'
P = 'xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"'
A = 'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"'
X = 'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"'
TYPE = "http://schemas.openxmlformats.org/officeDocument/2006/relationships/"

def z(name, parts, mode=zipfile.ZIP_DEFLATED):
    with zipfile.ZipFile(os.path.join(d, name), "w", mode) as f:
        for n, data in parts.items():
            f.writestr(n, data)

def doc(body):
    return f'<w:document {W}><w:body>{body}</w:body></w:document>'

def para(style, text):
    return f'<w:p><w:pPr><w:pStyle w:val="{style}"/></w:pPr><w:r><w:t>{text}</w:t></w:r></w:p>'

body = para("Title", "Tiêu đề") + para("Heading1", "Một") + para("BodyText", "x") + para("Heading2", "Hai") \
    + '<w:tbl><w:tr><w:tc><w:p/></w:tc></w:tr></w:tbl>'
rels_link = f'<Relationships {REL}><Relationship Id="rId1" Type="{TYPE}hyperlink" Target="https://example.org" TargetMode="External"/></Relationships>'
z("clean.docx", {"word/document.xml": doc(body), "word/media/image1.png": b"png", "word/media/image2.png": b"png",
                 "word/_rels/document.xml.rels": rels_link})
z("macro.docm", {"word/document.xml": doc(body), "word/vbaProject.bin": b"vba"})
z("remote.docx", {"word/document.xml": doc(body), "word/_rels/settings.xml.rels":
    f'<Relationships {REL}><Relationship Id="rId9" Type="{TYPE}attachedTemplate" Target="file://server/share/t.dotm" TargetMode="External"/></Relationships>'})
z("traversal.docx", {"word/document.xml": doc(body), "../evil.xml": "<x/>"})
info = zipfile.ZipInfo("word/link"); info.external_attr = (0o120777 << 16)
with zipfile.ZipFile(os.path.join(d, "symlink.docx"), "w") as f:
    f.writestr("word/document.xml", doc(body)); f.writestr(info, "/etc/passwd")
z("bomb.docx", {"word/document.xml": doc(body), "word/big.bin": b"\0" * (33 * 1024 * 1024)})
z("dtd.docx", {"word/document.xml": '<?xml version="1.0"?><!DOCTYPE x [<!ENTITY a "aaaa">]>' + doc("")})
z("broken-xml.docx", {"word/document.xml": "<w:document"})
open(os.path.join(d, "ole.docx"), "wb").write(bytes.fromhex("d0cf11e0a1b11ae1") + b"\0" * 504)
open(os.path.join(d, "text.docx"), "w").write("not a zip")

pres = (f'<p:presentation {P} {R}><p:sldIdLst><p:sldId id="256" r:id="rId2"/><p:sldId id="257" r:id="rId3"/>'
        '</p:sldIdLst></p:presentation>')
prels = (f'<Relationships {REL}><Relationship Id="rId2" Type="{TYPE}slide" Target="slides/slide1.xml"/>'
         f'<Relationship Id="rId3" Type="{TYPE}slide" Target="/ppt/slides/slide2.xml"/></Relationships>')
def slide(ph, text, extra=""):
    return (f'<p:sld {P} {A}><p:cSld><p:spTree><p:sp><p:nvSpPr><p:cNvPr id="2" name="t"/><p:cNvSpPr/>'
            f'<p:nvPr>{ph}</p:nvPr></p:nvSpPr><p:txBody><a:p><a:r><a:t>{text}</a:t></a:r></a:p></p:txBody></p:sp>'
            f'{extra}</p:spTree></p:cSld></p:sld>')
z("deck.pptx", {"ppt/presentation.xml": pres, "ppt/_rels/presentation.xml.rels": prels,
                "ppt/slides/slide1.xml": slide('<p:ph type="ctrTitle"/>', "Báo cáo quý IV"),
                "ppt/slides/slide2.xml": slide('<p:ph type="body"/>', "chỉ nội dung", "<a:tbl/>"),
                "ppt/notesSlides/notesSlide1.xml": "<x/>"})

book = (f'<workbook {X} {R}><sheets><sheet name="Doanh thu" sheetId="1" r:id="rId1"/>'
        '<sheet name="Nhân sự" sheetId="2" r:id="rId2"/></sheets></workbook>')
brels = (f'<Relationships {REL}><Relationship Id="rId1" Type="{TYPE}worksheet" Target="worksheets/sheet1.xml"/>'
         f'<Relationship Id="rId2" Type="{TYPE}worksheet" Target="worksheets/sheet2.xml"/></Relationships>')
sheet1 = f'<worksheet {X}><sheetData><row r="1"><c r="A1"><f>SUM(B1:B2)</f><v>3</v></c><c r="B1"><f t="shared" si="0"/></c></row></sheetData></worksheet>'
sheet2 = f'<worksheet {X}><sheetData><row r="1"><c r="A1"><v>1</v></c></row></sheetData></worksheet>'
z("book.xlsx", {"xl/workbook.xml": book, "xl/_rels/workbook.xml.rels": brels,
                "xl/worksheets/sheet1.xml": sheet1, "xl/worksheets/sheet2.xml": sheet2})

def pdf(name, pages, trailer_extra=""):
    objs = ["<< /Type /Catalog /Pages 2 0 R >>", None, "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>"]
    kids = []
    for text in pages:
        stream = f"BT /F1 12 Tf 72 720 Td ({text}) Tj ET" if text else ""
        objs.append(f"<< /Length {len(stream)} >>\nstream\n{stream}\nendstream")
        objs.append(f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Resources << /Font << /F1 3 0 R >> >> /Contents {len(objs)} 0 R >>")
        kids.append(f"{len(objs)} 0 R")
    objs[1] = f"<< /Type /Pages /Kids [{' '.join(kids)}] /Count {len(kids)} >>"
    out, offs = b"%PDF-1.4\n", []
    for i, o in enumerate(objs, 1):
        offs.append(len(out)); out += f"{i} 0 obj\n{o}\nendobj\n".encode()
    xref = len(out)
    out += f"xref\n0 {len(objs)+1}\n0000000000 65535 f \n".encode() + b"".join(f"{o:010d} 00000 n \n".encode() for o in offs)
    out += f"trailer\n<< /Size {len(objs)+1} /Root 1 0 R {trailer_extra}>>\nstartxref\n{xref}\n%%EOF\n".encode()
    open(os.path.join(d, name), "wb").write(out)
pdf("mixed.pdf", ["This page has plenty of text for the check", "", "Cover"])
pdf("scan.pdf", ["", ""])
pdf("locked.pdf", ["Secret text that is long enough"], "/Encrypt 9 0 R ")
open(os.path.join(d, "fake.pdf"), "w").write("hello")
PY
python3 -I "$T/gen.py" "$T" || { echo "fixture generation failed"; exit 1; }

# --- Office ---
out="$(run "$T/clean.docx")"; code=$?
t "clean DOCX: exit 0" '[ $code -eq 0 ] && grep -qx "format: docx" <<<"$out"'
t "DOCX headings count Heading1-9 styles, not Title" 'grep -qx "count: headings 2" <<<"$out"'
t "DOCX tables and media files counted" 'grep -qx "count: tables 1" <<<"$out" && grep -qx "count: media 2" <<<"$out"'
t "an external hyperlink is counted, not asked" 'grep -qx "count: external-hyperlinks 1" <<<"$out" && ! grep -q "^ask:" <<<"$out"'
out="$(run "$T/macro.docm")"; code=$?
t "macro project: ask (exit 1)" '[ $code -eq 1 ] && grep -qx "ask: macro project word/vbaProject.bin" <<<"$out"'
out="$(run "$T/remote.docx")"; code=$?
t "external template: ask with its target (exit 1)" '[ $code -eq 1 ] && grep -q "^ask: external attachedTemplate .* -> file://server/share/t.dotm$" <<<"$out"'
out="$(run "$T/traversal.docx")"; code=$?
t "entry path with ..: stop (exit 3)" '[ $code -eq 3 ] && grep -q "^stop: unsafe entry path" <<<"$out"'
out="$(run "$T/symlink.docx")"; code=$?
t "symlink entry: stop (exit 3)" '[ $code -eq 3 ] && grep -q "^stop: symlink entry" <<<"$out"'
out="$(run "$T/bomb.docx")"; code=$?
t "entry over 32 MiB uncompressed: stop (exit 3)" '[ $code -eq 3 ] && grep -q "^stop: entry .word/big.bin. is" <<<"$out"'
out="$(run "$T/ole.docx")"; code=$?
t "OLE file (encrypted or legacy): stop (exit 3)" '[ $code -eq 3 ] && grep -q "^stop: OLE file" <<<"$out"'
out="$(run "$T/dtd.docx")"; code=$?
t "XML with a DTD is not parsed: error (exit 4)" '[ $code -eq 4 ] && grep -q "^error: part word/document.xml declares a DTD" <<<"$out"'
out="$(run "$T/broken-xml.docx")"; code=$?
t "malformed XML: error (exit 4)" '[ $code -eq 4 ] && grep -q "not well-formed" <<<"$out"'
out="$(run "$T/text.docx")"; code=$?
t "not a ZIP: error (exit 4)" '[ $code -eq 4 ] && grep -q "^error: not a readable Office" <<<"$out"'
out="$(run "$T/missing.docx")"; code=$?
t "missing file: error (exit 4)" '[ $code -eq 4 ] && grep -q "^error: file not found" <<<"$out"'

out="$(run "$T/deck.pptx")"; code=$?
t "PPTX: slides in order with titles; an untitled slide keeps its number" '[ $code -eq 0 ] && grep -qx "count: slides 2" <<<"$out" && grep -qx "slide: 1 Báo cáo quý IV" <<<"$out" && grep -qx "slide: 2" <<<"$out"'
t "PPTX: notes and tables counted; absolute slide target resolved" 'grep -qx "count: notes 1" <<<"$out" && grep -qx "count: tables 1" <<<"$out"'

out="$(run "$T/book.xlsx")"; code=$?
t "XLSX: sheet names in order" '[ $code -eq 0 ] && grep -qx "count: sheets 2" <<<"$out" && [ "$(grep "^sheet:" <<<"$out" | tr "\n" ";")" = "sheet: Doanh thu;sheet: Nhân sự;" ]'
t "XLSX: every <f> counted, shared formula cells included" 'grep -qx "count: formulas 2" <<<"$out"'

# --- Markdown ---
mkdir -p "$T/md/img" "$T/outside"
printf 'png' > "$T/md/img/a.png"; printf 'png' > "$T/outside/b.png"
cat > "$T/md/good.md" <<'EOF'
---
title: Báo cáo
---

# Tổng quan

```
# not a heading inside code
```

Phần A
------

### Chi tiết

| Tháng | Doanh thu |
| --- | ---: |
| 10 | 120 |

![ảnh](img/a.png) ![nhúng](data:image/png;base64,AAAA)
EOF
out="$(run "$T/md/good.md")"; code=$?
t "Markdown: title metadata found" '[ $code -eq 0 ] && grep -qx "title: yes" <<<"$out"'
t "Markdown: ATX and setext headings counted, code fences skipped" 'grep -qx "count: headings 3" <<<"$out" && [ "$(grep "^heading:" <<<"$out" | tr "\n" ";")" = "heading: 1 Tổng quan;heading: 2 Phần A;" ]'
t "Markdown: GFM table counted; local and data: images accepted" 'grep -qx "count: tables 1" <<<"$out" && ! grep -q "^ask:\|^stop:" <<<"$out"'

cat > "$T/md/ask.md" <<'EOF'
# Có vấn đề

![ngoài](../outside/b.png)
![thiếu](img/none.png)
<img src="/etc/hosts">

```{=openxml}
<w:p/>
```

`<b>x</b>`{=html}
EOF
out="$(run "$T/md/ask.md")"; code=$?
t "image outside the Markdown folder: ask with line number" '[ $code -eq 1 ] && grep -qx "ask: line 3: image outside the Markdown folder ../outside/b.png" <<<"$out"'
t "missing local image and absolute HTML image: ask" 'grep -qx "ask: line 4: image not found img/none.png" <<<"$out" && grep -qx "ask: line 5: image outside the Markdown folder /etc/hosts" <<<"$out"'
t "raw block and raw inline: ask" 'grep -qx "ask: line 7: raw openxml block" <<<"$out" && grep -qx "ask: line 11: raw html inline" <<<"$out"'

cat > "$T/md/url.md" <<'EOF'
Văn bản.

![xa](https://example.org/a.png)
![ref][logo]

[logo]: //cdn.example.org/logo.png
EOF
out="$(run "$T/md/url.md")"; code=$?
t "image from a URL: stop (exit 3), inline and reference style" '[ $code -eq 3 ] && grep -qx "stop: line 3: image from a URL https://example.org/a.png" <<<"$out" && grep -qx "stop: line 4: image from a URL //cdn.example.org/logo.png" <<<"$out"'
printf '\xff\xfe bad' > "$T/md/latin.md"
out="$(run "$T/md/latin.md")"; code=$?
t "Markdown that is not UTF-8: error (exit 4)" '[ $code -eq 4 ] && grep -q "^error: not UTF-8" <<<"$out"'

# --- PDF ---
out="$(run "$T/locked.pdf")"; code=$?
t "encrypted PDF: stop (exit 3) before Poppler runs" '[ $code -eq 3 ] && grep -qx "stop: encrypted PDF" <<<"$out"'
out="$(run "$T/fake.pdf")"; code=$?
t "file without a PDF header: error (exit 4)" '[ $code -eq 4 ] && grep -q "^error: not a PDF" <<<"$out"'
if command -v pdfinfo >/dev/null && command -v pdftotext >/dev/null; then
  out="$(run "$T/mixed.pdf")"; code=$?
  t "mixed PDF: low-text pages listed, no stop (exit 0)" '[ $code -eq 0 ] && grep -qx "count: pages 3" <<<"$out" && grep -qx "low-text-pages: 2,3" <<<"$out"'
  out="$(run "$T/scan.pdf")"; code=$?
  t "no page with text: stop as scanned (exit 3)" '[ $code -eq 3 ] && grep -q "^stop: no page has a text layer" <<<"$out"'
  printf '%%PDF-1.4\ngarbage' > "$T/damaged.pdf"
  out="$(run "$T/damaged.pdf")"; code=$?
  t "damaged PDF: error (exit 4)" '[ $code -eq 4 ] && grep -q "^error: pdfinfo failed" <<<"$out"'
else
  echo "SKIP: PDF text-layer tests (pdfinfo or pdftotext not installed)"; skip=3
fi
out="$(env PATH=/nonexistent "$(command -v python3)" -I "$S" "$T/mixed.pdf" 2>&1)"; code=$?
t "Poppler not on PATH: error (exit 4) naming check-tools.sh" '[ $code -eq 4 ] && grep -q "^error: pdfinfo not found (Poppler); run check-tools.sh" <<<"$out"'

# --- usage ---
out="$(run)"; code=$?
t "no argument: usage (exit 64)" '[ $code -eq 64 ] && grep -q usage <<<"$out"'
out="$(run "$T/notes.txt")"; code=$?
t "unsupported extension: usage (exit 64)" '[ $code -eq 64 ] && grep -q "unsupported extension" <<<"$out"'

echo "inspect-input.py tests: $pass passed, $fail failed, $skip skipped"
[ "$fail" -eq 0 ]
