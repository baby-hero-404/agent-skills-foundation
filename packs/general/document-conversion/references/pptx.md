# PPTX ↔ Markdown

Tool: Pandoc ≥ 3.8.3 (the first version that reads PPTX). Checked with Pandoc 3.14 on 2026-12-22.

## PPTX → Markdown (`pptx-to-md`)

**Command:** `pandoc --sandbox -f pptx -t gfm --extract-media=<base>-media <in.pptx> -o <out.md>`

- Each slide becomes a level-2 heading with its title; a slide without a title becomes `## Slide <n>`.
- Speaker notes stay under their slide: as `<div class="notes">` in GFM, or as a `::: notes` block with `-t markdown`. Use `-t markdown` when the Markdown will be converted back to PPTX.
- Pictures go to `<base>-media/ppt/media/` and are linked from the Markdown.

**Check:**
- `count: headings` of the output (from `inspect-input.py`) equals `count: slides` of the PPTX.
- Notes: `grep -c 'class="notes"' <out.md>` (GFM) or `grep -c '^::: notes' <out.md>` (Pandoc Markdown) equals `count: notes`.
- The `heading: 2` lines of the output follow the `slide:` titles of the PPTX in order, with `Slide <n>` for each untitled slide.

**Lost in this direction:**
- Layout, positions, theme, colours, fonts, slide masters, transitions and animations.
- SmartArt and charts as graphics; a chart keeps at most its text.
- Text boxes outside the placeholders may appear out of reading order.

## Markdown → PPTX (`md-to-pptx`)

**Command:** `pandoc -f markdown -t pptx --slide-level=2 --resource-path=<folder of in.md> <in.md> -o <out.pptx>`

- A YAML `title` (with `author`, `date`) makes a title slide. Each level-1 heading makes a section slide, each level-2 heading a content slide.
- Text directly under a level-1 heading, or before the first heading, goes on a slide without a title.
- `::: notes` blocks become speaker notes. A `::: columns` block with `::: column` children makes a two-column slide.
- When the user gives a template, add `--reference-doc=<template.pptx>`. Pandoc picks layouts by their built-in names (Title Slide, Section Header, Title and Content, Two Content, Comparison, Content with Caption, Blank), so the template must keep those names.

**Check:** run `inspect-input.py` on both files.
- The non-empty `slide:` titles of the PPTX, in order, equal: the YAML title (only when the Markdown reports `title: yes`), then the `heading:` lines of the Markdown. Untitled slides are allowed.
- `count: tables` equal.
- Notes: `count: notes` of the PPTX equals the number of `::: notes` blocks (`grep -c '^::: notes' <in.md>`).

**Lost in this direction:**
- Pandoc does not check whether text overflows a slide; long slides need to be checked in PowerPoint or LibreOffice by the user. Say so under "Not verified".
- Native charts, SmartArt, animations and custom positions cannot be made from Markdown.

## Round trip

PPTX → Markdown → PPTX keeps titles, text, tables, pictures and notes (with `-t markdown`), but rebuilds every slide from the default layouts, or from the template if one is given.
