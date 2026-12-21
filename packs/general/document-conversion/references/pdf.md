# PDF ↔ Markdown

Tools: Poppler (`pdftotext`, `pdfinfo`, `pdffonts`) to read; Pandoc ≥ 3.8.3 with Typst ≥ 0.15.1 to write. Checked with Poppler 24.02, Pandoc 3.14 and Typst 0.15.1 on 2026-12-22.

## PDF → Markdown (`pdf-to-md`)

`inspect-input.py` has already given `count: pages` and `low-text-pages` (pages with fewer than 20 non-space characters), and stopped if no page has text.

**Command:** one page at a time, `pdftotext -layout -enc UTF-8 -f <n> -l <n> <in.pdf> -`, for every page that is not in `low-text-pages`. For a long PDF, read a few pages per call with a wider `-f`/`-l` range; the pages are separated by a form feed.

**Build the Markdown yourself from that text:**
- Keep the text and its order. Never add, reword or summarise text; the job is conversion.
- Make a heading only from a line that is clearly one: short, on its own, numbered or in capitals, or followed by body text. Keep the source's numbering.
- Make a GFM table only when columns line up in the `-layout` text; otherwise keep the lines as they are.
- Join lines broken inside a paragraph; keep list markers.
- Put `<!-- page <n> -->` before the text of each page.
- Drop a running header or footer repeated on every page only if you list it under "Lost".

**Check, for each converted page:** the first and the last line of its `pdftotext` text appear in the Markdown, compared after removing all whitespace (`pdftotext` can break a line inside a word). Report three groups of pages:
- Verified: both lines found.
- Not verified: a line not found, or a layout you could not follow (several columns, text in figures).
- Low text: the pages in `low-text-pages`, which may be a cover, a blank page or a figure; the user should look at the original.

**Lost in this direction:**
- Fonts, layout, columns, exact positions and page breaks (kept only as comments).
- Pictures and figures: not extracted.
- Footnotes may land at the end of the page text instead of next to their reference.
- Any page without a text layer.

## Markdown → PDF (`md-to-pdf`)

**Command:** `pandoc -f markdown --pdf-engine=typst -V lang=<language> -V mainfont="<font>" --resource-path=<folder of in.md> <in.md> -o <out.pdf>`

- Use `lang=vi` for Vietnamese. Take the font from the `font` lines of `check-tools.sh md-to-pdf` (Noto Sans, Noto Serif, DejaVu Sans or Liberation Serif all cover Vietnamese), or the user's choice. Without `-V mainfont`, Typst's built-in Libertinus Serif is used; it kept Vietnamese text intact in the 2026-12-22 check.
- No `--sandbox`, because it would block local images. `inspect-input.py` has already stopped on images from URLs.
- Never pass Typst packages from the internet, a Lua filter or a LaTeX engine.

**Check:**
- Stderr of the command has no `unknown font family`. Typst only warns and falls back to another font, still exiting 0.
- The check sentence: the longest text line of the Markdown that has a character outside ASCII, or, if there is none, the first text line of at least 20 characters. It must appear in `pdftotext -enc UTF-8 <out.pdf> -`, compared after removing all whitespace from both.
- `pdffonts <out.pdf>` shows `yes` in the `emb` column for every font.
- `inspect-input.py` on the PDF reports `count: pages` of at least 1.

**Lost in this direction:**
- The result cannot be edited as text.
- Raw HTML is ignored. Very wide tables may run past the page edge; say so if the Markdown has tables with many columns.

## Round trip

PDF → Markdown → PDF gives a new layout. Only the text and the structure rebuilt in the first step survive.
