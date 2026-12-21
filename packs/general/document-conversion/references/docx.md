# DOCX ↔ Markdown

Tool: Pandoc ≥ 3.8.3. Checked with Pandoc 3.14 on 2026-12-22.

## DOCX → Markdown (`docx-to-md`)

**Command:** `pandoc --sandbox -s -f docx -t gfm --track-changes=all --extract-media=<base>-media <in.docx> -o <out.md>`

- `-s` keeps the document title, author and date as YAML metadata at the top; without it they are dropped.
- `--track-changes=all` keeps insertions, deletions and comments as HTML spans. When the user asks for the clean, accepted text, use `--track-changes=accept` instead and report that deletions and comments were dropped.
- Use `-t markdown` instead of `-t gfm` when the user will edit the Markdown and convert it back to DOCX.
- `--sandbox` stops Pandoc from reading anything but the input; images are still written to the media folder.

**Check:** run `inspect-input.py` on the output and compare with the DOCX counts from step 3.
- `count: headings` equal. The DOCX count covers paragraphs styled Heading 1–9; the title is metadata and counted in neither.
- `count: tables` equal. A table with merged cells becomes an HTML `<table>`, which `inspect-input.py` does not count: if the DOCX has such tables, expect fewer and check those tables by eye, then say so under "Not verified".
- Image files: `find <base>-media -type f` lists as many files as `count: media`. With `count: media 0`, Pandoc creates no folder and this check is skipped.

**Lost in this direction:**
- Header, footer, page numbers, margins, columns and section breaks.
- Fonts, colours, alignment and exact spacing; a table of contents becomes plain text or disappears.
- Word revisions: they become HTML spans with `class="insertion"`, `"deletion"` or `"comment-start"`, not revisions Word can accept.
- Image size and position; images appear as `<img>` tags pointing into the media folder.
- Merged table cells in GFM: the table is written as HTML.

## Markdown → DOCX (`md-to-docx`)

**Command:** `pandoc -f markdown -t docx --resource-path=<folder of in.md> <in.md> -o <out.docx>`

- Pandoc's own `markdown` reader also reads GFM tables, YAML metadata, `::: notes` and change spans, so use it for both dialects.
- When the user gives a template, add `--reference-doc=<template.docx>`: Pandoc takes its styles, page size, margins, header and footer, and ignores its text. The template must keep Word's built-in style names (Heading 1, Title, Normal).
- No `--sandbox` here, because it would block local images. `inspect-input.py` has already stopped on images from URLs, so nothing is fetched.

**Check:** run `inspect-input.py` on both files.
- `count: headings` of the DOCX equals `count: headings` of the Markdown.
- `count: tables` equal.
- A YAML `title` becomes the DOCX title paragraph, not a heading, so it does not change the counts.

**Lost in this direction:**
- Raw HTML blocks and CSS are ignored.
- Comments and tracked changes are created only from Pandoc change spans, never from plain Markdown.
- Without a template, Pandoc's default styles are used.

## Round trip

DOCX → Markdown → DOCX keeps text, headings, lists, tables, footnotes, links and images, but not anything under "Lost" for DOCX → Markdown. Use `-t markdown` for the first step and the same `--reference-doc` for the second to get close to the original look.
