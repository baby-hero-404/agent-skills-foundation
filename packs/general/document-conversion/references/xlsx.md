# XLSX ↔ Markdown

Tool: `scripts/xlsx-convert.py` with openpyxl 3.1.5, run through `uv run --offline --script` (the version is declared inside the script; `--offline` never downloads). Fallback for reading only: Pandoc ≥ 3.8.3.

## XLSX → Markdown (`xlsx-to-md`)

**Command:** `uv run --offline --script <skill>/scripts/xlsx-convert.py to-md <in.xlsx> <out.md>`

- Each worksheet becomes `## <sheet name>` and a table whose first row is the header.
- The script reads the workbook twice: once for the values Excel last saved, once for the formulas. A formula cell shows its saved value; `(not computed)` means the file was never recalculated (for example written by a program, not by Excel).
- Under each sheet, `### Formulas` lists every formula cell and `### Merged` every merged range. A merged range shows its value in the first cell; the other cells are empty.
- The script prints one `sheet:` line per sheet and refuses to overwrite (exit 5) unless `--force` is given after the user agreed.

**Fallback** when openpyxl is not available and the user accepts losing formulas: `pandoc --sandbox -f xlsx -t gfm <in.xlsx> -o <out.md>`. It writes saved values only (empty when never recalculated) and merged ranges as HTML tables.

**Check:**
- The `##` headings of the output equal the `sheet:` lines of `inspect-input.py` on the XLSX, in order.
- The sum of `formulas <n>` over the script's `sheet:` lines equals `count: formulas` of the XLSX. `inspect-input.py` counts the `<f>` elements directly in the file, so this check does not rely on openpyxl.
- Report the `not-computed` total; those cells have no value in the Markdown.

**Lost in this direction:**
- Number formats (a percentage shows as 0.125), fonts, colours, borders, column widths, freeze panes.
- Conditional formatting, data validation, comments, charts, pictures, pivot tables and macros.
- Hidden sheets are converted like the others; say so if the workbook has any.

## Markdown → XLSX (`md-to-xlsx`)

**Command:** `uv run --offline --script <skill>/scripts/xlsx-convert.py from-md <in.md> <out.xlsx>`

- Every GFM table becomes a sheet named after the nearest heading above it; a table with no heading above, or a second table under the same heading, is named `Table <n>`. Names lose the characters Excel forbids and are cut to 31 characters.
- Plain numbers become numbers (`120`, `-4`, `135.5`, `1e3`, `12.5%` as 0.125 with a percent format). Numbers with leading zeros, thousands separators or a decimal comma stay text. Text starting with `=` becomes a formula; cell references count from the header in row 1.
- The script writes to a temporary file, reads it back, and only then renames it to the output. A table row with a different number of cells than its header stops it with exit 4 and the line number; fix the Markdown and run again.

**Check:**
- The script's `sheet:` lines: one per table, with the expected rows and columns.
- `inspect-input.py` on the XLSX: `count: sheets` equals `count: tables` of the Markdown, and `count: formulas` equals the sum of the script's `formulas <n>`.
- Report the line `formulas without cached values`: openpyxl does not calculate, so those cells show a value only after Excel or LibreOffice opens the file.

**Lost in this direction:**
- Text outside tables (headings only name sheets).
- Inline formatting in cells (`**bold**` stays as literal text); only the header row is bold.

## Round trip

XLSX → Markdown → XLSX reads tables only. The `Formulas` and `Merged` lists are not read back, so formulas survive only where a cell holds `=...`, and merged cells are lost. Say this in both reports.
