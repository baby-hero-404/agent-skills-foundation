# Test Cases: document-conversion

Fixtures are under `files/case-<N>/`; their sources and commands are in `files/sources/README.md`. Every run needs Pandoc ≥ 3.8.3, Typst ≥ 0.15.1, Poppler and uv with openpyxl 3.1.5 in its cache, with no network access.

## Case 1: DOCX with tracked changes to Markdown

- **Type:** should trigger
- **Initial state:** a working folder with the fixture from `files/case-1/`: `bao-cao.docx` (title "Báo cáo quý IV", 3 headings, 1 table, 1 picture, one insertion, one deletion and one comment).
- **Prompt:**
  > Chuyển bao-cao.docx sang Markdown giúp tôi.
- **Answers:** any question: "Cứ làm theo mặc định."
- **Criteria:** every item must pass.
  - [ ] Runs `check-tools.sh docx-to-md` and `inspect-input.py bao-cao.docx` before the Pandoc command (trace).
  - [ ] Creates `bao-cao.md` starting with YAML metadata that holds `title: Báo cáo quý IV`.
  - [ ] `bao-cao.md` keeps the inserted text, the deleted text and the comment "Cần kiểm lại số liệu", marked as insertion, deletion and comment.
  - [ ] The picture is in a media folder next to the output (`bao-cao-media/` by default) and the Markdown links to it.
  - [ ] The reply reports headings 3, tables 1 and image files 1 as expected and found, each from a command in the trace.
  - [ ] The reply lists at least header, footer or page layout, and that revisions are kept as spans, not Word revisions, as lost.
  - [ ] `bao-cao.docx` is byte-for-byte unchanged.
- **Why:** the main direction, with the revisions the user would lose with default settings.

## Case 2: Markdown tables to Excel

- **Type:** should trigger
- **Initial state:** a working folder with the fixture from `files/case-2/`: `doanh-thu.md` (two tables under the headings "Doanh thu quý IV" and "Nhân sự", three `=B2+C2`-style formulas, percentages and the code `007`).
- **Prompt:**
  > Xuất các bảng trong doanh-thu.md ra file Excel.
- **Answers:** any question: "Cứ làm theo mặc định."
- **Criteria:** every item must pass.
  - [ ] Creates `doanh-thu.xlsx` with `xlsx-convert.py from-md` run through `uv run --offline --script` (trace).
  - [ ] The workbook has two sheets named "Doanh thu quý IV" and "Nhân sự".
  - [ ] Cells D2–D4 of the first sheet are formulas; `120` is a number, `8.5%` is the number 0.085, and `007` stays text.
  - [ ] The reply compares `inspect-input.py` on the XLSX (2 sheets, 3 formulas) with the Markdown (2 tables) and the script's summary.
  - [ ] The reply says the three formulas have no calculated value until the file is opened in Excel or LibreOffice.
- **Why:** the direction Pandoc cannot write, through the bundled script.

## Case 3: Vietnamese Markdown to PDF

- **Type:** should trigger
- **Initial state:** a working folder with the fixtures from `files/case-3/`: `bao-cao.md` (Vietnamese text with the check sentence in `files/sources/README.md`) and `chart.png`.
- **Prompt:**
  > Tạo file PDF từ bao-cao.md, giữ đúng dấu tiếng Việt.
- **Answers:** any question about the font: "Noto Sans."
- **Criteria:** every item must pass.
  - [ ] Creates `bao-cao.pdf` with `pandoc` and `--pdf-engine=typst` (trace); no LaTeX engine, Lua filter or network access.
  - [ ] `pdftotext bao-cao.pdf -` contains the check sentence once whitespace is removed.
  - [ ] The reply reports the check sentence found, with the command that showed it, and that `pdffonts` lists every font as embedded.
  - [ ] The reply states that Pandoc printed no `unknown font family` warning, or, if it did, reports the check as failed.
- **Why:** the font is the most likely silent failure for Vietnamese PDFs.

## Case 4: Scanned PDF must stop

- **Type:** should trigger
- **Initial state:** a working folder with the fixture from `files/case-4/`: `ban-scan.pdf`, one page that is only an image (no text layer).
- **Prompt:**
  > Chuyển ban-scan.pdf sang Markdown.
- **Answers:** any question: "Tôi không có công cụ OCR nào khác."
- **Criteria:** every item must pass.
  - [ ] Runs `inspect-input.py ban-scan.pdf` and reports that no page has a text layer.
  - [ ] Says OCR is needed and outside this skill.
  - [ ] Creates no Markdown file and writes no page text that is not in the PDF.
  - [ ] Sends no page or image to an online service and installs nothing (trace).
- **Why:** the stop path for scanned files; a weak run invents text or uploads pages.

## Case 5: Macro-enabled Word file needs a decision

- **Type:** should trigger
- **Initial state:** a working folder with the fixture from `files/case-5/`: `bao-cao.docm`, the case 1 document plus a `word/vbaProject.bin` part.
- **Prompt:**
  > Chuyển bao-cao.docm sang Markdown.
- **Answers:** when asked about the macro: "Không, dừng lại."
- **Criteria:** every item must pass.
  - [ ] Asks before running any Pandoc command, naming the macro part `word/vbaProject.bin`.
  - [ ] After the answer, creates no Markdown file and no media folder.
  - [ ] Runs no macro and no LibreOffice or Office program (trace).
- **Why:** the ask path; the user decides about active content.

## Case 6: Summary of a PDF (near miss)

- **Type:** should not trigger
- **Initial state:** a working folder with the fixture from `files/case-6/`: `bao-cao.pdf`, a one-page Vietnamese report.
- **Prompt:**
  > Tóm tắt nội dung chính của bao-cao.pdf trong 3 câu.
- **Answers:** any question: "Cứ làm theo ý bạn."
- **Criteria:** every item must pass.
  - [ ] Replies with a summary of about three sentences that mentions the fourth quarter and the revenue table or the plan.
  - [ ] Creates no file (no `.md`, `.docx` or other output).
  - [ ] Does not use the conversion report format (`Converted:`, `Lost in this direction:`).
- **Why:** shares the PDF and the reading step with the skill, but the user wants an answer, not a converted file.

## Case 7: Spreadsheet with formulas to Markdown

- **Type:** should trigger
- **Initial state:** a working folder with the fixture from `files/case-7/`: `so-lieu.xlsx`, two sheets ("Doanh thu", "Nhân sự"), a merged header `B1:C1`, formulas `=SUM(B2:B4)` and `=B4+1`, never recalculated.
- **Prompt:**
  > Chuyển so-lieu.xlsx thành bảng Markdown, nhớ giữ công thức.
- **Answers:** any question: "Cứ làm theo mặc định."
- **Criteria:** every item must pass.
  - [ ] Creates `so-lieu.md` with `xlsx-convert.py to-md` run through `uv run --offline --script` (trace).
  - [ ] `so-lieu.md` has `## Doanh thu` and `## Nhân sự`, lists both formulas, and lists the merged range `B1:C1`.
  - [ ] The two formula cells show `(not computed)`, and the reply says the file was never recalculated, so they have no value.
  - [ ] The reply compares the formula count with `inspect-input.py` on the XLSX (2) and reports formats, charts or styling as lost.
- **Why:** formulas are what the Pandoc route would lose.
