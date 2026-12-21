# Fixture sources: `document-conversion`

Sources and commands for the binary fixtures under `../case-<N>/`. This folder is not copied into evaluation runs. Made on 2026-12-22 with Pandoc 3.14, Typst 0.15.1, Poppler 24.02 and openpyxl 3.1.5, from the folder above this one (`files/`).

| Fixture | Source | Command |
| --- | --- | --- |
| `case-1/bao-cao.docx` | `bao-cao.md`, `chart.png` | `pandoc -f markdown -t docx --resource-path=sources sources/bao-cao.md -o case-1/bao-cao.docx` |
| `case-2/doanh-thu.md` | `doanh-thu.md` | copied |
| `case-3/bao-cao.md`, `case-3/chart.png` | `bao-cao.md`, `chart.png` | copied |
| `case-4/ban-scan.pdf` | page 1 of `case-6/bao-cao.pdf` as an image, `scan.typ` | `pdftoppm -r 80 -png -f 1 -l 1 case-6/bao-cao.pdf <tmp>/page`, copy `<tmp>/page-1.png` to `sources/page.png`, `typst compile sources/scan.typ case-4/ban-scan.pdf`, delete `sources/page.png` |
| `case-5/bao-cao.docm` | `case-1/bao-cao.docx` | every part of the DOCX copied into a new ZIP, plus `word/vbaProject.bin` holding a placeholder text (not a real macro) |
| `case-6/bao-cao.pdf` | `bao-cao.md`, `chart.png` | `pandoc -f markdown --pdf-engine=typst -V lang=vi --resource-path=sources sources/bao-cao.md -o case-6/bao-cao.pdf` |
| `case-7/so-lieu.xlsx` | `make-xlsx.py` | `uv run --offline --script sources/make-xlsx.py case-7/so-lieu.xlsx` |

`bao-cao.md` holds the Vietnamese check sentence used by case 3: `Định dạng tiếng Việt: ă, â, đ, ê, ô, ơ, ư — Ắ, Ằ, Ẳ, Ẵ, Ặ; Bảng tổng hợp quý IV.`
