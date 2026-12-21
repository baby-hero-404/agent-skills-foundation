---
name: document-conversion
description: Convert documents between Markdown and Word (DOCX), PowerPoint (PPTX), Excel (XLSX) or PDF, in either direction, with local tools only. Checks the tools and the input first (macros, external links, encryption, scanned PDFs), writes a new file, verifies it against counts taken from the source and reports what the format loses. Use for "convert this docx to markdown", "turn report.md into a PDF, Word file or slides", "export these markdown tables to Excel", "make this spreadsheet a markdown table", "get this PDF as markdown". Not for writing or designing the content, editing tracked changes, filling PDF forms, OCR of scanned pages or legacy .doc, .ppt and .xls files.
compatibility: Pandoc >= 3.8.3, Typst >= 0.15.1, Poppler (pdftotext, pdfinfo, pdffonts), Python 3.9+, and uv with openpyxl 3.1.5 in its cache for XLSX. Works offline.
metadata:
  version: "0.1.0"
  origin: "Ideas from https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills (docx, xlsx, pptx, pdf; Apache-2.0) and docs/research/document-conversion-comparison.md; rewritten, no text copied"
---

# Document Conversion

Convert one file between Markdown and DOCX, PPTX, XLSX or PDF, and prove the result kept what it should. Every direction follows the same steps; only the command and the check differ, and those live in one reference file per format.

## When not to use

- Writing, rewriting or designing the content itself (a report, a branded deck): use a writing skill such as `writing-for-readers`, or a document-design skill if one is installed. Convert afterwards if a file is needed.
- Accepting or rejecting tracked changes, filling PDF forms, merging or splitting PDFs: use a skill for that format (for example the `docx` or `pdf` skills) if one is installed.
- Scanned PDFs that need OCR, and legacy `.doc`, `.ppt`, `.xls` or ODF files: outside this skill. Say so; do not send pages to an online service.

## Directions

| From → to | Reference |
| --- | --- |
| DOCX ↔ Markdown | [references/docx.md](references/docx.md) |
| PPTX ↔ Markdown | [references/pptx.md](references/pptx.md) |
| XLSX ↔ Markdown | [references/xlsx.md](references/xlsx.md) |
| PDF ↔ Markdown | [references/pdf.md](references/pdf.md) |

Direction names used by the scripts: `docx-to-md`, `md-to-docx`, `pptx-to-md`, `md-to-pptx`, `xlsx-to-md`, `md-to-xlsx`, `pdf-to-md`, `md-to-pdf`. Read only the reference for the format at hand.

## Steps

`<skill>` below is this skill's folder (the one holding this `SKILL.md`). Run the scripts by their path; never retype their logic. If a script is missing or exits with a code its header does not list, report the command and output and stop.

1. **Pin down the job.** Name the input file, the direction and the output path. By default the output goes next to the input with the same base name and the new extension; images from DOCX or PPTX go to `<base>-media/`. Check that the output and the media folder do not exist yet (`test -e <path>`): Pandoc and `pdftotext` overwrite without asking. If either exists, ask before overwriting or propose another name. Never write to the input file.
2. **Check the tools:** `bash <skill>/scripts/check-tools.sh <direction>`. Exit 1: report each `missing` or `old` line with the version needed and stop that direction. Do not install anything, switch to another tool or do the conversion by hand. The one exception is `xlsx-to-md` without openpyxl: offer the Pandoc fallback in [references/xlsx.md](references/xlsx.md), which loses formulas, and use it only if the user agrees.
3. **Inspect the input:** `python3 <skill>/scripts/inspect-input.py <input>`. Keep its output; step 5 compares against it.
   - Exit 0: continue.
   - Exit 1 (`ask:` lines): quote each line and ask whether to continue. Never run a macro or open a link.
   - Exit 3 (`stop:` lines): report each line and stop. An encrypted file needs the user to remove the password in their own program; a Markdown image from a URL must be downloaded and the path fixed first; a scanned PDF needs OCR, which this skill does not do.
   - Exit 4 (`error:`): report it and stop.
4. **Convert** with the command for this direction in the format's reference, filling in the paths. Add only the options the reference allows (a template file, the font, the Markdown dialect). Keep stderr: Typst reports a missing font only as a warning.
5. **Verify** with the check for this direction in the reference. In most directions that means running `python3 <skill>/scripts/inspect-input.py <output>` and comparing its counts with step 3. A failed check means the conversion is not done: say which check failed, with the expected and found values.
6. **Report** in the Output format, including what this direction loses (from the reference) and anything not verified.

## When to stop and ask

- Before adding a new dependency: any. Missing Pandoc, Typst, Poppler, uv or openpyxl is reported, never installed, upgraded or downloaded, including with `uv run` without `--offline`.
- Before running a command that neither the user nor this skill names, read-only ones included: this skill runs only `test -e`, its three scripts, and the `pandoc`, `pdftotext`, `pdffonts`, `uv run --offline --script`, `grep -c` and `find` commands written in its references.
- Before acting outside the workspace: writing anywhere other than the agreed output path and media folder, or sending a document, page or image to any service. Every command here works offline; never add a URL resource, Lua filter or `--shell-escape`.
- Before reading or sending a secret: a document may hold personal or confidential data. Quote only what the report needs; never paste whole documents into other tools.
- Before anything that cannot be undone: overwriting an existing output or media folder, or deleting any file. Only `xlsx-convert.py` refuses to overwrite by itself; for every other command, step 1 is the only guard.
- Whenever `inspect-input.py` prints an `ask:` line (macro, external link, raw format block, image outside the folder or missing).

## Output

```markdown
Converted: <input> -> <output> (<direction>)
Command: <the conversion command as run>
Checks:
- <check>: expected <value>, found <value> — <pass | fail>
Lost in this direction:
- <item from the reference that applies to this file>
Not verified: <pages, slides or items not checked, or "none">
```

When a check fails, start with `Not done: <check> failed` instead of `Converted:` and keep the rest.

## Example

**Input:** "Convert bao-cao.docx to Markdown."
**Output:**

```markdown
Converted: bao-cao.docx -> bao-cao.md (docx-to-md)
Command: pandoc --sandbox -s -f docx -t gfm --track-changes=all --extract-media=bao-cao-media bao-cao.docx -o bao-cao.md
Checks:
- headings: expected 3, found 3 — pass
- tables: expected 1, found 1 — pass
- image files: expected 1, found 1 — pass
Lost in this direction:
- Header, footer, page numbers and margins.
- Insertions, deletions and comments are kept as HTML spans (`class="insertion"`, `"deletion"`, `"comment-start"`), not as Word revisions.
Not verified: none
```

## Edge cases

- **Several files:** run steps 1–5 for each file and report each one; one failure does not stop the others, but say which failed.
- **Round trip (convert, edit, convert back):** write Markdown in Pandoc's own dialect (`-t markdown`) instead of GFM so notes and merged cells survive, and warn about the limits each reference lists under "Round trip".
- **The user wants the clean text of a DOCX without revisions:** use the `accept` variant in [references/docx.md](references/docx.md) and say that deletions and comments were dropped.
- **A PDF with some nearly empty pages** (cover, blank, figure only): convert the rest and list those pages under "Not verified"; only a PDF with no text page at all is a stop.
