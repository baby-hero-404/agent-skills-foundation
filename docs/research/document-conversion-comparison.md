# Nghiên cứu chuyển đổi tài liệu: Markdown ↔ DOCX / PPTX / XLSX / PDF (R1–R8)

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 2 (Shared Capabilities), mục 4 (thứ tự Adopt → Adapt → Build), mục 5 (Research & Review Requirements: kiểm chứng published skills và công cụ trước khi dùng) và mục 6 (Secure by Design, kiểm chứng trước khi tích hợp). |
| Ngày đọc | 2026-12-21 |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-22) |

> Các tệp trong `docs/research/notes/` chỉ là tài liệu tham khảo, không phải quyết định. Báo cáo này tổng hợp dữ kiện từ mã nguồn clone trực tiếp (`--depth 1`) của các repository ngày **2026-12-21**, tài liệu và mã nguồn upstream (`Pandoc`, `MarkItDown`, `Docling`, `Marker`), metadata trực tiếp từ PyPI/npm/GitHub/GitLab, và các nguồn tìm kiếm web về bảo mật. Các điểm chưa đo thực nghiệm trên mẫu tiếng Việt cục bộ được ghi rõ tại [Khoảng trống](#khoảng-trống-gaps).

---

## R1. Bốn skill `docx`, `xlsx`, `pptx`, `pdf` trong `anthropics/skills`

- **Nguồn:** `https://github.com/anthropics/skills`
- **Commit đã đọc:** `c82f95bc9d46711013adb11f692bcd915f559ce0`
- **Ngày đọc:** `2026-12-21`

### 1.1. License ở commit hiện tại

Tại commit `c82f95bc9d46711013adb11f692bcd915f559ce0`, **cả bốn skill (`docx`, `xlsx`, `pptx`, `pdf`) đều dùng `Apache-2.0`**:

- Cả bốn tệp `skills/{docx,xlsx,pptx,pdf}/LICENSE.txt` đều có nội dung **Apache License, Version 2.0 (January 2004)** giống hệt nhau (SHA-256: `58d1e17ffe5109a7ae296caafcadfdbe6a7d176f0bc4ab01e12a689b0499d8bd`).
- `README.md` của repository cũng xác nhận đã chuyển sang Apache 2.0: *"We've also included the document creation & editing skills that power Claude's document capabilities under the hood in the `skills/docx`, `skills/pdf`, `skills/pptx`, and `skills/xlsx` subfolders. These are also open source (Apache 2.0)"*, đồng thời giữ Disclaimer: *"These skills are provided for demonstration and educational purposes only."*
- **Ghi chú lịch sử:** Các bản công khai ban đầu trước đây từng dùng giấy phép "source-available" hạn chế tái phân phối và sử dụng thương mại (vẫn còn phản ánh trong một số bài viết cũ trên web), nhưng **bản tại commit `c82f95b` hiện nay đã là Apache-2.0** — đủ điều kiện pháp lý để Adopt/Adapt nếu giữ nguyên thông báo bản quyền và điều kiện Apache-2.0.

### 1.2. Chi tiết từng skill

| Skill | License | Danh sách file chính (tại `c82f95b`) | Công cụ cần cài | Chuyển sang Markdown | Chuyển từ Markdown / tạo mới |
| --- | --- | --- | --- | --- | --- |
| **`docx`** | Apache-2.0 (`LICENSE.txt`) | `SKILL.md`, `LICENSE.txt`, `scripts/accept_changes.py`, `scripts/comment.py`, `scripts/merge_runs.py`, `scripts/office/{soffice.py,validate.py}`, `scripts/office/validators/{base,docx,pptx,redlining}.py`, `scripts/office/helpers/pptx_*.py`, `scripts/office/schemas/...` (~36 tệp `.xsd`), `scripts/templates/{comments*,people}.xml` | `docx` (npm), `pandoc`, LibreOffice (`soffice`), `pdftoppm` (Poppler), Python (`defusedxml`, `lxml`) | Dùng trực tiếp `pandoc -t markdown file.docx` (hoặc `--track-changes=accept` khi cần xem bản sạch). | **Không dùng Pandoc để tạo mới.** Tạo mới bằng script Node.js (`docx` npm / `docx-js`). Sửa file sẵn có bằng giải nén ZIP (Python `zipfile`, không dùng `unzip` để tránh symlink) → `merge_runs.py` → sửa `word/document.xml` → nén lại → `validate.py` → render kiểm tra qua LibreOffice + `pdftoppm`. |
| **`xlsx`** | Apache-2.0 (`LICENSE.txt`) | `SKILL.md`, `LICENSE.txt`, `scripts/recalc.py`, cùng bộ `scripts/office/{soffice.py,validate.py,helpers/*,validators/*,schemas/*}` | `openpyxl`, `pandas`, `markitdown` (Python), LibreOffice (`soffice`) | Dùng `markitdown file.xlsx` (xuất `## SheetName` cho mỗi sheet, đọc được `.xlsm`) để xem nhanh; không có tọa độ ô nên khi sửa/đọc công thức phải tải 2 lượt bằng `openpyxl` (`data_only=True` và mặc định). | **Không chuyển từ Markdown sang XLSX.** Tạo/sửa bằng `openpyxl` (cho công thức & định dạng) hoặc `pandas` (`read_excel`/`to_excel`), sau đó bắt buộc chạy `scripts/recalc.py` qua LibreOffice để tính giá trị cached `<v>` cho các ô công thức. |
| **`pptx`** | Apache-2.0 (`LICENSE.txt`) | `SKILL.md`, `LICENSE.txt`, `scripts/{add_slide.py,apply_theme.js,clean.py,slide_text.py,thumbnail.py}`, cùng bộ `scripts/office/*` | `pptxgenjs` (npm), `react`, `react-dom`, `react-icons`, `sharp` (npm, cho icon), `python-pptx`, `Pillow`, `defusedxml`, `lxml` (Python), LibreOffice (`soffice`), `pdftoppm` | Dùng `python scripts/slide_text.py deck.pptx` — xuất Markdown theo từng slide (`<!-- Slide number: N -->`), gồm tiêu đề, text, bảng, dữ liệu biểu đồ, alt text và speaker notes; hỗ trợ `.potx`. Dùng `thumbnail.py` để tạo lưới ảnh layout. | **Không dùng Pandoc để tạo mới.** Tạo mới bằng `pptxgenjs` + `apply_theme.js`. Sửa deck có sẵn/template bằng giải nén ZIP → `add_slide.py`/`clean.py`/sửa `ppt/slides/slideN.xml` → nén → `validate.py` → render ảnh kiểm tra qua `soffice.py` + `pdftoppm`. |
| **`pdf`** | Apache-2.0 (`LICENSE.txt`) | `SKILL.md`, `FORMS.md`, `REFERENCE.md`, `LICENSE.txt`, `scripts/{check_bounding_boxes,check_fillable_fields,convert_pdf_to_images,create_validation_image,extract_form_field_info,extract_form_structure,fill_fillable_fields,fill_pdf_form_with_annotations}.py` | `pypdf`, `pdfplumber`, `reportlab`, `pypdfium2`, `pytesseract`, `pdf2image`, `Pillow`, `pandas`, `pdf-lib`/`pdfjs-dist` (JS, tùy chọn trong `REFERENCE.md`), `poppler-utils` (`pdftotext`, `pdfimages`), `qpdf`, `pdftk` | Không chuyển thẳng PDF → Markdown trong `SKILL.md`; trích xuất text/bảng bằng `pdfplumber`, `pypdf`, `pypdfium2`, hoặc CLI `pdftotext` (`-layout`), và `pytesseract` + `pdf2image` cho bản scan. | **Không chuyển từ Markdown sang PDF.** Tạo PDF mới bằng `reportlab` (Python) hoặc `pdf-lib` (JS); điền form bằng các script `pypdf`/annotation có sẵn. |

---

## R2. Skill tương tự ở các nguồn khác (ngày đọc: `2026-12-21`)

### 2.1. Các repository đã duyệt trong [sources.md](../../skills/skill-discovery/references/sources.md)

| Repo | Commit | License | Skill liên quan & file | Chiều chuyển đổi / phạm vi |
| --- | --- | --- | --- | --- |
| **`affaan-m/ecc`** (`https://github.com/affaan-m/ecc`) | `16726de9670960963ea7e8fac0253f3d23c89a5d` | MIT (`LICENSE`) | **`skills/nutrient-document-processing`** (`SKILL.md`) | PDF/DOCX/XLSX/PPTX/HTML/ảnh ↔ PDF/trích xuất/OCR qua API thương mại bên ngoài (**Nutrient DWS API**, `api.nutrient.io/build`, cần `NUTRIENT_API_KEY`). Không chạy local. |
| **`affaan-m/ecc`** | `16726de9670960963ea7e8fac0253f3d23c89a5d` | MIT (`LICENSE`) | **`skills/frontend-slides`** (`SKILL.md`, `STYLE_PRESETS.md`, `animation-patterns.md`, `html-template.md`, `viewport-base.css`, `scripts/{extract-pptx.py,export-pdf.sh}`) | `.ppt`/`.pptx` → HTML presentation (`extract-pptx.py`), và HTML → PDF (`export-pdf.sh`). |
| **`affaan-m/ecc`** | `16726de9670960963ea7e8fac0253f3d23c89a5d` | MIT (`LICENSE`) | **`skills/master-agreement-generator`** (`SKILL.md`, `references/{master-template.example.md,spec.example.json}`, `scripts/build-agreement.js`) | Markdown template + JSON spec → `.md` + `.docx` qua `pandoc` (gọi `pandoc` local với OpenXML page break). |
| **`affaan-m/ecc`** | `16726de9670960963ea7e8fac0253f3d23c89a5d` | MIT (`LICENSE`) | **`skills/visa-doc-translate`** (`SKILL.md`, `README.md`) | Ảnh (HEIC/PNG/JPG) → OCR (Vision/EasyOCR/Tesseract) → PDF song ngữ. |
| **`obra/superpowers`** (`https://github.com/obra/superpowers`) | `522986dabe61efd8bee711a6ffe30df679cf6195` | MIT (`LICENSE`) | Không có skill chuyển tài liệu. Chỉ nhắc ví dụ `pptx/pptxgenjs.md` trong `skills/writing-skills/SKILL.md`. | — |
| **`vercel-labs/agent-skills`** (`https://github.com/vercel-labs/agent-skills`) | `18e8440f8e9eebe072fe1617bf19af957e942a97` | Theo từng skill | Không có skill nào về `docx`, `pptx`, `xlsx`, `pdf`, `pandoc` hay `markitdown`. | — |
| **`Fission-AI/OpenSpec`** (`https://github.com/Fission-AI/OpenSpec`) | `b63cc4fb9a9c57b3685d2189113107eefca8ffcb` | MIT (`LICENSE`) | Không có skill chuyển đổi tài liệu Office/PDF (chỉ có `.agents/skills/*-openspec-docs` cho tài liệu OpenSpec nội bộ). | — |

### 2.2. Kết quả từ chỉ mục `skills.sh` (mở trực tiếp trong repo nguồn)

Đã truy vấn `https://skills.sh/api/search?q=<query>` cho 8 từ khóa (`docx`, `pptx`, `xlsx`, `pdf`, `markdown convert`, `document conversion`, `pandoc`, `markitdown`). Dưới đây là các repo GitHub thực tế đứng đầu (loại trừ các entry domain tổng hợp `*.surge.sh`, `modelscope.cn`, `smithery.ai` không có repo nguồn rõ ràng):

| Nguồn (`owner/repo`) | Commit đã đọc | License | Skill & danh sách file chính | Chiều chuyển đổi |
| --- | --- | --- | --- | --- |
| **`openai/skills`** (`https://github.com/openai/skills`) | `49f948faa9258a0c61caceaf225e179651397431` | Chưa xác định ở root (có `skills/.curated/pdf/LICENSE.txt` riêng) | `skills/.curated/pdf`: `SKILL.md`, `LICENSE.txt`, `agents/openai.yaml`, `assets/pdf.png` | PDF → text/ảnh (`pdfplumber`, `pypdf`, `pdftoppm`); tạo PDF (`reportlab`). |
| **`anthropics/financial-services`** (`https://github.com/anthropics/financial-services`) | `18162e3e891fc005e5e44523e392e73a1a202da8` | Apache-2.0 (`LICENSE`) | `xlsx-author/SKILL.md`, `pptx-author/SKILL.md` (trong nhiều `plugins/agent-plugins/*/skills/`) | Chỉ tạo file mới headless: dữ liệu/Python → `.xlsx` (`openpyxl`), `.pptx` (`python-pptx`). Không chuyển từ/sang Markdown. |
| **`anthropics/knowledge-work-plugins`** (`https://github.com/anthropics/knowledge-work-plugins`) | `cda82fc853026cda5cfac488ea6d931cf5c89859` | Apache-2.0 (`LICENSE`) | `pdf-viewer/skills/view-pdf/SKILL.md` | Xem/chú thích/điền form PDF qua MCP viewer tương tác; không chuyển đổi định dạng. |
| **`claude-office-skills/skills`** (`https://github.com/claude-office-skills/skills`) | `9c4c7d5cd2813a8936bf2c9fdb174ea883b85a11` | MIT (`LICENSE`) | `docx-manipulation/SKILL.md`, `pdf-to-docx/SKILL.md`, `pptx-manipulation/SKILL.md`, `xlsx-manipulation/SKILL.md` (+ 6 skill `pdf-*`, đều chỉ có `SKILL.md`) | Tạo/sửa DOCX (`python-docx`), PPTX, XLSX (`openpyxl`), và **PDF → DOCX** (`pdf2docx`); gắn chặt cấu hình `office-mcp`. |
| **`firecrawl/anydoc`** (`https://github.com/firecrawl/anydoc`) | `6feb6c2aedd69b97fa8af112ffeb187dcf79986e` | MIT (`LICENSE`) | `skills/convert-documents-to-markdown/SKILL.md` | Office (`.doc`, `.docx`, `.ppt`, `.pptx`, `.xls`, `.xlsx`, `.odt`, `.ods`, `.odp`), `.rtf`, `.epub`, `.csv`, `.pdf` → **GFM Markdown** (qua `@firecrawl/anydoc`; có cờ `--ocr hosted` gửi lên Firecrawl Parse nếu cần OCR). |
| **`intellectronica/agent-skills`** (`https://github.com/intellectronica/agent-skills`) | `9b0e00ad1b941165e2506545bbfddafa34cf2cb8` | CC0-1.0 (`LICENSE.txt`) | `skills/markdown-converter/SKILL.md` | PDF, DOCX, PPTX, XLSX/XLS, HTML, CSV, JSON, XML, ảnh, audio, EPUB, ZIP, YouTube → **Markdown** (qua `uvx markitdown`). |
| **`athola/claude-night-market`** (`https://github.com/athola/claude-night-market`) | `43ac7a87f2fa0dc4fac8621c6465899bb587cba4` | MIT (`LICENSE`) | `plugins/leyline/skills/document-conversion`: `SKILL.md`, `modules/{fallback-tiers,format-matrix,project-import,uri-construction}.md` | PDF, DOCX, PPTX, XLSX, HTML, ảnh, URL → **Markdown** theo chiến lược 3 tầng (MCP `markitdown` → native tools → thông báo người dùng). |
| **`wshobson/agents`** (`https://github.com/wshobson/agents`) | `ec7a90c03fcb6a453bf79e14de611b23d04c1c53` | MIT (`LICENSE`) | `plugins/file-conversion/skills/file-conversion/SKILL.md` | Định tuyến chuyển đổi **local-only** (không upload/API ngoài): Markdown/HTML/DOCX ↔ định dạng cấu trúc (`pandoc`), Office → PDF (`soffice`), ảnh (`magick`), audio/video (`ffmpeg`). |
| **`plinde/claude-plugins`** (`https://github.com/plinde/claude-plugins`) | `31d9ad17e3736c9929dc17b44ec44ef2ea1c419c` | Không có `LICENSE` ở root / thư mục `pandoc` (**unknown license**) | `pandoc/skills/pandoc/SKILL.md` | Markdown ↔ DOCX, PDF (LaTeX), HTML qua `pandoc` (`--reference-doc`). |
| **`terrylica/cc-skills`** (`https://github.com/terrylica/cc-skills`) | `f7a6f4ae4680e378c62c22f8749fc7f6af2b9096` | MIT (`plugins/doc-tools/LICENSE`) | `plugins/doc-tools/skills/pandoc-pdf-generation`: `SKILL.md`, `assets/{build-pdf.sh,build-pdf-example.sh,hide-details-for-pdf.lua,table-spacing-template.tex}`, `references/*.md`; và `academic-pdf-to-gfm/SKILL.md` | Markdown → PDF (Pandoc + XeLaTeX); PDF học thuật → GFM (`academic-pdf-to-gfm`). |
| **`mengbo/mengbo-skills`** (`https://github.com/mengbo/mengbo-skills`) | `6995f54c6316e2ff1a9dccb1a63bc4bff85675fe` | Không có `LICENSE` (**unknown license**) | `skills/pandoc-docx`: `SKILL.md`, `assets/templates.docx`, `references/pandoc-options.md`, `scripts/convert.sh` | Markdown/HTML/RST ↔ DOCX (và sang PDF/HTML) qua `pandoc` + `--reference-doc`. |
| **`k-dense-ai/scientific-agent-skills`** (`https://github.com/k-dense-ai/scientific-agent-skills`) | `e4e38c16181e688f379e7fbe287a9fae882b447d` | MIT (`LICENSE.md`) | `skills/markitdown`: `SKILL.md`, `references/*.md` (7 tệp), `scripts/{batch_convert,convert_literature,inspect_installation}.py` | PDF, DOCX, PPTX, XLSX, HTML, EPUB, ảnh, audio, ZIP → **Markdown** (nhắm tới MarkItDown 0.1.8, có hướng dẫn `markitdown-ocr` & security). |
| **`julianobarbosa/claude-code-skills`** (`https://github.com/julianobarbosa/claude-code-skills`) | `0fc5586af503f235ad980ad8f9744f563e5bbdd5` | MIT (`LICENSE`) | `skills/markitdown`: `SKILL.md`, `Intents/*.md`, `Tools/Markitdown.{ts,help.md,test.ts}`, `references/*.md`, `samples/*` | PDF, DOCX, PPTX, XLSX, HTML, CSV, JSON, XML, `.ipynb`, URL → **Markdown** qua `markitdown` + wrapper Bun/TS chống symlink/SSRF/ghi đè. |
| **`davila7/claude-code-templates`** (`https://github.com/davila7/claude-code-templates`) | `3a8472fa2cf869ed66292ca31a2a81bd18af1366` | MIT (`LICENSE`) | `cli-tool/components/skills/scientific/markitdown` (`SKILL.md`, `INSTALLATION_GUIDE.md`, `OPENROUTER_INTEGRATION.md`, `references/*`, `scripts/*`), cùng các bản sao `docx*`, `pdf*`, `pptx*` | Documents/PDF/Office → **Markdown** qua `markitdown` (nhánh `convert_with_ai.py` tích hợp OpenRouter). |
| **`minimax-ai/skills`** (`https://github.com/minimax-ai/skills`) | `02853d885acb1abc157477ce00c4d98a8ed14a71` | MIT (`LICENSE`, `skills/minimax-docx/LICENSE`) | `skills/minimax-docx` (25+ file: C# OpenXML SDK + `.xsd` + references), `skills/pptx-generator`, `skills/minimax-pdf`, `skills/minimax-xlsx` | Tạo/sửa DOCX (OpenXML SDK .NET), đọc PPTX bằng `markitdown` và tạo mới bằng `pptxgenjs`. |
| **`hustcer/pptx-nova`** (`https://github.com/hustcer/pptx-nova`) | `82edd5c11692d7a8267d7f74bb5a7b3377f3e9c9` | Apache-2.0 (`LICENSE`) | `pptx-nova/`: `SKILL.md`, `README*.md`, `assets/deckkits/*` | Tạo PPTX theo deckkits/brand profile (không tập trung chuyển Markdown). |
| **`smerchek/claude-epub-skill`** (`https://github.com/smerchek/claude-epub-skill`) | `7c0723087b9f6ec2352b42b73f61d224b542e059` | MIT (`LICENSE`) | `markdown-to-epub`: `SKILL.md`, `REFERENCE.md`, `requirements.txt`, `scripts/{epub_generator,markdown_processor}.py` | Chỉ Markdown → **EPUB3** (không xử lý Office/PDF). |

*(Lưu ý: Trên `skills.sh` còn nhiều mục có lượt cài cao từ `video-image-generation-audio-pdf-docx-xlsx-pptx-markdown-docs.surge.sh`, `fastapi-pydantic-kit.surge.sh`, `open.feishu.cn/lark-markdown`, `modelscope.cn`, `smithery.ai` nhưng không trỏ trực tiếp tới GitHub repository chuẩn nên chưa thể kiểm chứng license/mã nguồn trong đợt này.)*

---

## R3. Công cụ chuyển sang Markdown

### 3.1. Pandoc từ bản nào đọc được PPTX và XLSX?

- Theo changelog chính thức của `jgm/pandoc` (`https://raw.githubusercontent.com/jgm/pandoc/main/changelog.md`, dòng 3080–3112, đọc 2026-12-21):
  - **Pandoc `3.8.3` (phát hành 2025-12-01)** là phiên bản đầu tiên thêm **`xlsx`** (`Text.Pandoc.Readers.Xlsx`) và **`pptx`** (`Text.Pandoc.Readers.Pptx`) làm input format.
  - Phiên bản mới nhất tại thời điểm đọc là **Pandoc `3.15`** (phát hành 2026-12-17, `https://github.com/jgm/pandoc/releases/tag/3.15`).

### 3.2. Bảng so sánh 7 công cụ (phiên bản & license kiểm tra ngày `2026-12-21`)

| Công cụ | Phiên bản mới nhất & URL nguồn | License (lưu ý GPL/AGPL) | Dependency chính | Độ chính xác: bảng, heading, ảnh, ô gộp, công thức Excel, speaker notes | Tiếng Việt có dấu |
| --- | --- | --- | --- | --- | --- |
| **MarkItDown** | `0.1.10` (`https://pypi.org/pypi/markitdown/json`, `https://github.com/microsoft/markitdown`) | **MIT** | Core nhẹ (`beautifulsoup4`, `defusedxml`, `magika`, `markdownify`, `requests`); `[all]` thêm `mammoth`, `python-pptx`, `openpyxl`, `pandas`, `pdfminer.six`, `pdfplumber`, `xlrd`, `olefile`. | • **Bảng:** tốt cho DOCX/PPTX/XLSX đơn giản.<br>• **Heading:** tốt cho DOCX (`mammoth`), mỗi sheet XLSX thành `## SheetName`.<br>• **Ảnh:** mặc định giữ `alt`/link hoặc gọi `llm_client` mô tả.<br>• **Ô gộp (XLSX):** dùng `pd.read_excel(..., engine="openpyxl")` nên ô không phải neo thành `NaN`/trống.<br>• **Công thức Excel:** chỉ đọc **giá trị cached** (nếu file chưa recalc thì ra `NaN`), không xuất công thức.<br>• **Speaker notes:** có trích xuất (`_pptx_converter.py` thêm mục `### Notes:`). | Tốt trên file Office/digital PDF dùng UTF-8 chuẩn; PDF font lỗi ToUnicode hoặc scan cần plugin OCR/LLM. |
| **Pandoc** | `3.15` (cần `>=3.8.3` cho PPTX/XLSX; `https://github.com/jgm/pandoc`, `https://pandoc.org/MANUAL.html`) | **GPL-2.0-or-later** *(copyleft mạnh nếu link thư viện; gọi CLI riêng không ép license code gọi)* | Binary Haskell độc lập (không cần Python runtime). | • **Bảng:** rất tốt cho DOCX; XLSX (`Sheets.hs`) chuyển mỗi sheet thành heading + bảng.<br>• **Heading:** giữ cấu trúc heading chuẩn.<br>• **Ảnh:** trích qua `--extract-media=DIR`.<br>• **Ô gộp:** `Sheets.hs` tạo đúng `RowSpan`/`ColSpan` trong AST. Tuy nhiên xuất sang `gfm` sẽ rơi về HTML `<table>` vì pipe table không có merge.<br>• **Công thức Excel:** `Cells.hs` chỉ giữ `TextValue`/`NumberValue`/`BoolValue` (giá trị cached), không giữ công thức.<br>• **Speaker notes:** `Pptx/Slides.hs` đọc speaker notes thành `Div` lớp `notes` (`::: notes`), round-trip được sang PPTX.<br>• **Không đọc được PDF.** | Rất tốt với DOCX/PPTX/XLSX UTF-8. |
| **Docling** | `2.159.1` (`https://pypi.org/pypi/docling/json`, `https://github.com/docling-project/docling`) | **MIT** | Nặng (`docling-slim[standard]`, PyTorch / ONNX Runtime, `docling-parse`, model weights ~1.4–6 GB; extras `easyocr`/`rapidocr`/`tesserocr`/`vlm`). | • **Bảng & ô gộp:** rất mạnh trên PDF nhờ mô hình **TableFormer** (nhận diện `row_span`/`col_span`); hỗ trợ DOCX, PPTX, XLSX (`python-pptx`/`openpyxl`).<br>• **Heading & ảnh:** phân tích layout chuẩn, tách hình & chú thích.<br>• **Công thức Excel:** xử lý dạng bảng giá trị (nhận diện công thức toán chủ yếu cho PDF qua mô hình layout/formula).<br>• **Speaker notes:** có trích xuất từ PPTX qua `python-pptx`. | Tốt trên digital text; bản scan cần chọn OCR backend có tiếng Việt (như `lang=["vi"]` ở EasyOCR/PaddleOCR/Tesseract) và vẫn có thể gặp lỗi khoảng trắng dấu thanh trên một số trang phức tạp. |
| **`pdftotext`** (Poppler) | `poppler-26.12.0` (`https://gitlab.freedesktop.org/api/v4/projects/poppler%2Fpoppler/repository/tags`) | **GPL-2.0 / GPL-3.0** *(Poppler C++ library; wrapper Python `pdftotext` là MIT nhưng gọi Poppler GPL)* | C++ native (`poppler-utils`), không cần Python/ML. | • **Chỉ đọc PDF.**<br>• **Bảng/heading/ảnh/ô gộp:** không sinh cú pháp Markdown heading hay bảng; `-layout` chỉ căn khoảng trắng theo tọa độ. Không trích ảnh (phải dùng `pdfimages`).<br>• **XLSX/PPTX:** không hỗ trợ. | Rất tốt cho digital PDF UTF-8 chuẩn; bất lực với PDF scan hoặc PDF sai encoding ToUnicode. |
| **`pdfplumber`** | `0.11.11` (`https://pypi.org/pypi/pdfplumber/json`, `https://github.com/jsvine/pdfplumber`) | **MIT** | Python thuần + `pdfminer.six==20260107`, `Pillow`, `pypdfium2`. | • **Chỉ đọc PDF.**<br>• **Bảng:** rất tốt trên bảng có đường kẻ/cột rõ (`extract_tables()`), cho phép tinh chỉnh thuật toán cắt dòng/cột.<br>• **Heading/Markdown:** không tự xuất Markdown hoàn chỉnh (là thư viện trích ký tự/bảng, phải tự format sang Markdown).<br>• **Ô gộp:** phát hiện được qua tọa độ đường kẻ/ô trống, phải tự xử lý nối.<br>• **Ảnh:** phát hiện vùng ảnh, không tự OCR. | Tốt trên digital PDF UTF-8; không OCR. |
| **`pymupdf4llm`** | `2.3` (`https://pypi.org/pypi/pymupdf4llm/json`, `https://github.com/pymupdf/pymupdf4llm`) | **AGPL-3.0** (hoặc license thương mại Artifex — **lưu ý điều khoản mạng SaaS của AGPL-3.0**) | `pymupdf==2.3`, `pymupdf_layout==2.3` (~262 MB, rất nhẹ, không cần PyTorch). | • **Chỉ đọc PDF** (tùy năng lực MuPDF mở rộng cho XPS/EPUB, không phải chuyên Office như MarkItDown).<br>• **Heading:** suy luận theo cỡ chữ.<br>• **Bảng & ô gộp:** tốc độ rất nhanh trên CPU, nhưng kém ổn định trên bảng phức tạp có ô gộp ngang/dọc.<br>• **Ảnh:** hỗ trợ xuất ảnh ra thư mục & chèn link Markdown. | Tốt cho digital PDF UTF-8; bản scan phải nối thêm Tesseract (`vie.traineddata`) hoặc OCR ngoài. |
| **`marker` (`marker-pdf`)** | `2.2.1` (`https://pypi.org/pypi/marker-pdf/json`, `https://github.com/datalab-to/marker`) | **Code: Apache-2.0**; **Model weights: Modified AI Pubs OpenRAIL-M** *(miễn phí cho nghiên cứu, cá nhân, và startup doanh thu/vốn gọi dưới \$5M; vượt ngưỡng cần mua license thương mại)* | `surya-ocr`, `indra-ocr`, `pdftext`, `onnxruntime`/`vllm`, `openai`/`anthropic`/`google-genai`. Chế độ `fast`/`no_ocr` chạy CPU (~29 MB Indra ONNX); `vllm` dùng Surya 2.5 (~0.69B). | • Hỗ trợ PDF, ảnh, PPTX, DOCX, XLSX, HTML, EPUB.<br>• **Bảng/heading/ảnh/công thức toán PDF:** độ chính xác cao (đặc biệt chế độ hybrid/VLM cho bảng, toán LaTeX, tách ảnh, bỏ header/footer lặp).<br>• **Excel/PPTX:** xử lý qua tầng chuyển đổi tài liệu tương tự pipeline đọc nội dung, không chuyên cho kiểm toán công thức Excel hay speaker notes như thư viện gốc. | Hỗ trợ đa ngôn ngữ (Surya hỗ trợ 90+ ngôn ngữ gồm tiếng Việt); chế độ `no_ocr` phụ thuộc tầng chữ PDF, bản scan dùng Surya/Indra. |

---

## R4. Công cụ chuyển từ Markdown sang định dạng khác

### 4.1. Markdown → DOCX và PPTX bằng Pandoc (`--reference-doc`)

Theo `https://pandoc.org/MANUAL.html` (đọc `2026-12-21`):

- **Cách tạo file tham chiếu chuẩn:**
  - `pandoc -o custom-reference.docx --print-default-data-file reference.docx`
  - `pandoc -o custom-reference.pptx --print-default-data-file reference.pptx`
  - Sau đó mở bằng Word/PowerPoint/LibreOffice để chỉnh **style / slide master / layout**, **không cần giữ nội dung mẫu** (Pandoc bỏ qua phần nội dung của `reference-doc`, chỉ lấy stylesheet, kích thước trang, lề, header/footer đối với DOCX và master/layouts đối với PPTX).
  - Khi xuất: `pandoc input.md --reference-doc=custom-reference.docx -o out.docx` (hoặc `.pptx`).
- **Cơ chế áp layout trong PPTX:** Writer PPTX của Pandoc chọn slide layout theo đúng tên cố định trong `reference.pptx`:
  - `Title Slide` (slide bìa từ `title`, `author`, `date` ở YAML frontmatter)
  - `Section Header` (heading cấp cao hơn `slide-level`)
  - `Two Content` (div `.columns` chứa từ 2 div `.column` trở lên)
  - `Comparison` (như `Two Content` nhưng có ít nhất 1 cột chứa chữ kèm bảng/ảnh)
  - `Content with Caption` (slide 1 cột có chữ kèm bảng/ảnh)
  - `Blank` (slide chỉ có speaker notes hoặc khoảng trắng không ngắt)
  - `Title and Content` (tất cả slide thông thường còn lại).
- **Giới hạn:** Không nên thêm layout tên tự chế và mong Pandoc tự nhận; đồng thời cần giữ nguyên tên các style/layout mặc định trong file tham chiếu.

### 4.2. Markdown → XLSX

- **Pandoc không có XLSX writer** (`--list-output-formats` không có `xlsx`). Hiện **không có** một CLI chuẩn công nghiệp nào chuyển trực tiếp Markdown bất kỳ thành file Excel đa sheet giàu công thức; các công cụ phổ biến trên GitHub/PyPI chỉ dừng ở script nhỏ chuyển bảng GFM đơn giản.
- **Cách khả thi và khuyến nghị cho skill:**
  - Viết script Python riêng dùng **`openpyxl`** (`3.1.5`, MIT): parse bảng GFM (hoặc dùng `pandoc -t json` / HTML trung gian để lấy đủ `Table` AST nếu bảng phức tạp/có `colspan`/`rowspan`), tạo workbook nhiều sheet theo heading, ép kiểu số/ngày/tỷ lệ phần trăm, giữ công thức `=SUM(...)` thay vì hardcode, đặt `number_format`, và chạy `LibreOffice` recalc nếu có công thức.
  - Nếu bảng đơn giản không cần công thức/merge/format: có thể parse sang `pandas.DataFrame.to_excel(..., engine="openpyxl")`.

### 4.3. Markdown → PDF: Pandoc + Typst vs WeasyPrint vs LaTeX (`XeLaTeX`)

| Tiêu chí | **Pandoc + Typst** (`--pdf-engine=typst` hoặc Typst thuần) | **Pandoc + WeasyPrint** (`--pdf-engine=weasyprint`) | **Pandoc + LaTeX (`XeLaTeX`/`LuaLaTeX`)** |
| --- | --- | --- | --- |
| **Font tiếng Việt** | Hỗ trợ Unicode/OpenType gốc rất tốt (`-V mainfont="..."` hoặc `#set text(font: "...", lang: "vi")`). Bỏ dấu tiếng Việt chuẩn, tốc độ render mili-giây. | Dùng CSS `font-family` + Pango/Fontconfig của hệ điều hành. Bỏ dấu chuẩn **nếu** máy có sẵn font hỗ trợ tiếng Việt (trên Linux headless phải cài thêm e.g. `fonts-noto` / `fonts-liberation`, nếu không sẽ ra ô vuông `□`). | `XeLaTeX` / `LuaLaTeX` dùng `fontspec` hỗ trợ tiếng Việt rất tốt (`-V mainfont="Times New Roman" -V lang=vi`). Tránh `pdflatex` truyền thống vì cấu hình tiếng Việt (`vntex`/`utf8`) rườm rà hơn. |
| **Kích thước cài đặt** | Rất nhỏ: binary độc lập **~14–22 MB** (file nén `.tar.xz`/`.zip` Typst `v0.15.1` là ~14.4–22.5 MB; giải nén ~40–50 MB), không cần runtime phụ. | Trung bình (**~50–200 MB+**): gói Python `weasyprint` nhỏ (~1.5 MB) nhưng kéo theo Pango, Cairo, HarfBuzz, GObject, Pillow, fonttools. | Rất nặng (**1.2 GB – 4.5 GB+** cho TeX Live / MacTeX đầy đủ; bản tối thiểu BasicTeX/TinyTeX vẫn cần vài trăm MB và cài gói `fontspec`, `polyglossia`, `booktabs`, `longtable`...). |
| **Hệ điều hành (Linux / macOS / Windows)** | Chạy mượt và đồng nhất trên **cả Linux, macOS, Windows** (binary tĩnh 1 file). | Chạy tốt trên Linux và macOS (`apt`/`brew`); trên **Windows** phức tạp hơn vì phải cài bộ thư viện GTK/Pango DLL (hoặc dùng WSL/MSYS2). | Chạy được trên **cả Linux, macOS, Windows** (TeX Live / MiKTeX / MacTeX), nhưng chậm và nặng khi cài đặt trên CI/container. |

---

## R5. Phần bị mất khi chuyển qua lại & cách kiểm tra tự động

### 5.1. Ma trận mất mát theo từng chiều

| Chiều chuyển đổi | Thành phần dễ mất hoặc biến dạng |
| --- | --- |
| **DOCX → Markdown** | • **Comments & Tracked Changes:** `pandoc` mặc định (`--track-changes=accept`) **bỏ hết comments** và tự chấp nhận sửa đổi; phải dùng `--track-changes=all` mới giữ được `<span class="insertion\|deletion\|comment-*">`. MarkItDown bỏ qua cấu trúc tracked changes/comments phức tạp.<br>• **Header / Footer / Page numbering / Margins:** mất hoàn toàn trong Markdown.<br>• **Ảnh:** mất nếu quên `--extract-media=DIR` ở Pandoc; MarkItDown thường bỏ ảnh nhúng hoặc thay bằng placeholder/mô tả LLM.<br>• **Bảng phức tạp (ô gộp):** rơi về HTML `<table>` hoặc bị làm phẳng khi xuất GFM.<br>• **Font, màu, căn lề chi tiết, TOC tự động:** mất hoặc chỉ còn danh sách chữ tĩnh. |
| **Markdown → DOCX** | • Phụ thuộc `--reference-doc`: mất CSS/HTML tùy biến (trừ khi dùng raw OpenXML `\`\`\`{=openxml}`).<br>• Không tự sinh comment hay tracked changes chuẩn Word từ Markdown thuần. |
| **PPTX → Markdown** | • **Speaker notes:** Pandoc giữ được qua `::: notes`, MarkItDown giữ qua `### Notes:`, nhưng các công cụ PDF/HTML trung gian làm mất.<br>• **Layout, tọa độ, SmartArt, animation, theme màu, master slide:** mất gần như toàn bộ; chỉ còn văn bản, bảng và ảnh (nếu trích).<br>• **Chart:** chỉ giữ bảng số liệu thô hoặc tên series (`slide_text.py`), mất hình thức biểu đồ. |
| **Markdown → PPTX** | • Không kiểm soát được tọa độ pixel, độ dài tràn khung chữ (text overflow), hay đồ họa/biểu đồ native phong phú (đó là lý do `anthropics/skills/pptx` dùng `pptxgenjs` + visual QA thay vì Pandoc). |
| **XLSX → Markdown** | • **Công thức Excel (`=SUM(...)`):** **mất hoàn toàn** ở cả Pandoc và MarkItDown (chỉ còn giá trị cached `<v>`, hoặc `NaN`/`None` nếu file tạo bằng `openpyxl` chưa chạy `recalc`).<br>• **Ô gộp:** MarkItDown để trống/`NaN` ở ô con; Pandoc xuất GFM làm rớt sang HTML hoặc mất cấu trúc nếu dùng pipe table.<br>• **Nhiều sheet, freeze panes, conditional formatting, data validation, number format (`0.0%` vs `0.3`), biểu đồ, VBA macro:** mất khi sang Markdown. |
| **PDF → Markdown** | • Cấu trúc ngữ nghĩa (heading thật vs chữ in đậm, danh sách phân cấp, chú thích cuối trang), bảng đa trang/ô gộp không đường kẻ (đặc biệt với `pdftotext` hoặc `pymupdf4llm`), thứ tự đọc 2–3 cột, và độ chính xác dấu tiếng Việt trên file scan. |
| **Markdown → PDF** | • Mất khả năng chỉnh sửa cấu trúc; có thể bị tràn bảng ngang, gãy trang xấu, hoặc mất ký tự tiếng Việt (ô vuông `□`) nếu thiếu font hỗ trợ trên máy render. |

### 5.2. Cách kiểm tra kết quả tự động

1. **Kiểm tra cấu trúc AST / Round-trip (cho Pandoc):** Chuyển `input.docx` → `a.json` (`pandoc -t json`) và chuyển `input.docx` → `mid.md` → `back.docx` → `b.json`, rồi so sánh số lượng heading, đoạn, bảng, số ô bảng, liên kết và trích xuất text thuần (`diff`/so độ phủ token) để phát hiện rơi đoạn hoặc hỏng bảng.
2. **Kiểm tra toàn vẹn Office OOXML (schema & tính toán):**
   - Với DOCX/PPTX: chạy XSD & relationship/content-type validator (như mẫu `validate.py` trong `anthropics/skills` dùng `defusedxml` + schema ISO-IEC 29500-4).
   - Với XLSX: tải lại bằng `openpyxl` cả hai chế độ (`data_only=False` để kiểm tra công thức còn nguyên, và sau khi chạy LibreOffice recalc thì kiểm tra `data_only=True` không có `#REF!`, `#NAME?`, `#VALUE!`, `#DIV/0!`, `None`).
3. **Kiểm tra thị giác (Visual QA) cho DOCX/PPTX/PDF:** Render sang PDF qua LibreOffice headless (với DOCX/PPTX) → chuyển thành ảnh bằng `pdftoppm -png -r 150` → kiểm tra tràn chữ/lỗi font/thiếu trang (đếm số trang, phát hiện ký tự replacement `□`, hoặc so sánh perceptual diff với bản chuẩn).

---

## R6. An toàn

1. **Pandoc (`--sandbox`, Lua filter, `-shell-escape`):**
   - Theo `https://pandoc.org/MANUAL.html` (`--sandbox[=true|false]`): `--sandbox` giới hạn I/O **trong readers và writers**, chỉ cho đọc các file khai báo trên dòng lệnh (ngăn chỉ thị `\include`, đọc file local hay tải tài nguyên mạng ngoài ý muốn khi đọc HTML/LaTeX/Typst). Khi chạy `--sandbox` với `docx`, cần bản Pandoc biên dịch với `embed_data_files` (nếu không Pandoc sẽ báo lỗi vì không đọc được data file trên đĩa).
   - **Cảnh báo quan trọng từ Pandoc Manual:** `--sandbox` **KHÔNG giới hạn I/O của Lua/JSON filters và KHÔNG giới hạn quá trình sinh PDF.**
     - Một Lua filter vẫn có thể gọi `os.execute` hoặc `io.open` nếu không tự audit/cô lập trước. Vì vậy không bao giờ chạy Lua filter lạ trên hệ thống thật.
     - Với LaTeX (`xelatex`/`pdflatex`/`lualatex`), tuyệt đối **không** bật `--pdf-engine-opt=-shell-escape` (hay `--shell-escape`) trên input Markdown không tin cậy, vì mã LaTeX thô nhúng trong Markdown có thể gọi lệnh shell tùy ý qua `\write18{...}`.
2. **File Office (`.docm`/`.xlsm`, XXE, Zip bomb, link ngoài):**
   - **Macro (`.docm`, `.xlsm`, `.pptm`, `.dotm`):** Chứa `vbaProject.bin` trong gói ZIP; chỉ cần chính sách từ chối/cách ly hoặc dùng `openpyxl.load_workbook(..., keep_vba=False)` (mặc định của `openpyxl`) khi muốn loại bỏ macro, nhưng nếu mục tiêu là giữ nguyên macro hợp lệ thì phải kiểm soát nguồn gốc.
   - **XXE (XML External Entity):** File OOXML là các XML nén trong ZIP. Nếu tự viết script Python phân tích XML bằng `xml.etree.ElementTree` hoặc `lxml` cấu hình mặc định, parser có thể dính XXE hoặc entity expansion (Billion Laughs). Phải dùng **`defusedxml`** (như `markitdown 0.1.10` và `anthropics/skills` đều đã dùng `defusedxml`) hoặc tắt DTD/entity resolution (`resolve_entities=False, no_network=True` trên `lxml`).
   - **Zip bomb & Zip Slip (symlink traversal):** Không giải nén OOXML bằng lệnh `unzip` hệ thống (có thể khôi phục symlink trỏ ra ngoài) và không gọi `zipfile.extractall()` mù quáng với file lạ mà chưa kiểm giới hạn kích thước giải nén, tỷ lệ nén và số lượng entry. Tham khảo mẫu tốt: `MarkItDown` (`_archive.py`) áp dụng `ArchiveLimits` (`max_member_bytes=32 MiB`, `max_total_bytes=128 MiB`, `max_entries=10_000`, `max_compression_ratio=100.0`).
   - **Ảnh / template tải từ link ngoài:** Các file `.rels` trong OOXML có thể chứa `TargetMode="External"` (ảnh từ xa, `attachedTemplate` trỏ tới URL/SMB share), gây SSRF hoặc rò rỉ NTLM hash trên Windows khi mở hoặc render. Cần chặn mạng ra ngoài (network-isolated container) và từ chối/quét `TargetMode="External"` trước khi xử lý.
3. **Plugin OCR/LLM của MarkItDown:**
   - Đã kiểm tra trực tiếp `https://raw.githubusercontent.com/microsoft/markitdown/main/packages/markitdown-ocr/README.md` (`markitdown-ocr 0.1.3`): Plugin này **KHÔNG** dùng OCR cục bộ; nó dùng pattern `llm_client` / `llm_model` (ví dụ `OpenAI()`, `gpt-4o`) để **gửi ảnh nhúng trong DOCX/PPTX/XLSX và trang PDF scan ra mô hình thị giác**. Nếu `llm_client` trỏ tới API đám mây ngoài (OpenAI, Azure...), dữ liệu tài liệu nội bộ sẽ bị gửi ra ngoài. Chỉ an toàn về dữ liệu nếu tắt plugin (`enable_plugins=False`, không truyền `llm_client`) hoặc trỏ `base_url` tới endpoint nội bộ/local được phê duyệt.
4. **LibreOffice chạy `--headless` xử lý macro:**
   - LibreOffice `--headless --convert-to ...` tuân theo cấu hình macro security trong user profile (`registrymodifications.xcu`), không hiện hộp thoại hỏi người dùng. Để an toàn với tài liệu không tin cậy, phải đặt trước mức bảo mật **Very High** (chỉ cho chạy macro từ Trusted Locations — tức chặn toàn bộ macro nhúng trong file lạ) và tắt tự động cập nhật liên kết ngoài, chạy trong container không có mạng ngoài kèm `timeout` + giới hạn RAM/CPU chống Zip bomb, và dùng bản LibreOffice mới nhất để vá các CVE liên quan đến đường dẫn `.uno:` hoặc event binding.

---

## R7. Cài đặt (pin phiên bản, cô lập & offline)

*(Ghi chú: Phần đối chiếu với [developer-tools.md](developer-tools.md) — nơi đang pin Pandoc `3.14` — để người duy trì tự kiểm theo yêu cầu.)*

| Công cụ | Phiên bản mới nhất (2026-12-21) | Cách cài tách biệt khuyến nghị | Chạy hoàn toàn offline? |
| --- | --- | --- | --- |
| **Pandoc** | `3.15` (cần `>=3.8.3` cho PPTX/XLSX; `jgm/pandoc`) | Binary release / `brew install pandoc` / `apt` (tải trực tiếp release từ GitHub kèm checksum nếu cần pin). | **Có** (100% offline sau khi cài; riêng input có URL ảnh ngoài cần `--sandbox` hoặc tải trước). |
| **Typst** | `0.15.1` (`typst/typst`) | Binary release (tarball/zip ~15–22 MB) hoặc `brew install typst` / `winget install Typst.Typst`. | **Có** (nếu không `@import` package từ Typst Universe; nếu dùng package phải pre-cache). |
| **MarkItDown** | `0.1.10` (`markitdown[all]==0.1.10`) | `uv tool install "markitdown[all]==0.1.10"` hoặc `pipx install` / `uv venv`. | **Core `[all]` chạy offline** với DOCX/PPTX/XLSX/PDF digital. Không offline nếu dùng YouTube/URL/Azure DI/`markitdown-ocr` với cloud LLM. |
| **Docling** | `2.159.1` (`docling==2.159.1`) | `uv tool install "docling==2.159.1"` (trong venv riêng). | **Chỉ offline sau khi pre-download model weights** (mặc định lần chạy đầu tải weights từ HuggingFace; cần biến môi trường trỏ `artifacts_path` local). |
| **Marker** | `2.2.1` (`marker-pdf==2.2.1`) | `uv tool install "marker-pdf==2.2.1"`. | **Chỉ offline sau khi pre-download weights** (Indra/Surya ONNX/VLM) và dùng `fast`/`no_ocr` hoặc inference server local (`llama.cpp`/`vllm`); không bật chế độ gọi API `openai`/`anthropic`/`google-genai`. |
| **pdfplumber** | `0.11.11` | `uv pip install "pdfplumber==0.11.11"` (trong venv của skill/project). | **Có** (100% offline). |
| **pymupdf4llm** | `2.3` (`pymupdf==2.3`) | `uv pip install "pymupdf4llm==2.3"` (cẩn trọng **AGPL-3.0**). | **Có** (100% offline). |
| **pdftotext** | Poppler `26.12.0` (hoặc bản distro `poppler-utils`) | `apt install poppler-utils` / `brew install poppler` / conda-forge. | **Có** (100% offline). |
| **openpyxl / python-docx / python-pptx** | `3.1.5` / `1.2.0` / `1.0.2` | `uv pip install` trong venv riêng (MIT). | **Có** (100% offline). |
| **WeasyPrint** | `70.0` | `pipx install "weasyprint==70.0"` hoặc `apt install python3-weasyprint` (Linux); macOS `brew install weasyprint`. | **Có** (100% offline nếu HTML không trỏ CSS/font từ CDN ngoài). |
| **docx / pptxgenjs (npm)** | `9.18.0` / `4.0.1` | Cài cục bộ trong thư mục dự án/runner (`npm install --ignore-scripts docx@9.18.0 pptxgenjs@4.0.1`). | **Có** (100% offline sau khi cài). |

---

## R8. File mẫu để test (nhỏ, license sạch, có tiếng Việt)

1. **Tự sinh trong test (khuyến nghị mạnh nhất — license 100% sạch, không phụ thuộc repo ngoài, kiểm soát chính xác tiếng Việt & edge case):**
   - **DOCX tiếng Việt** (có heading, bảng có ô gộp, ảnh PNG nhúng, comment/tracked change): sinh trực tiếp bằng `python-docx` (`1.2.0`, MIT) hoặc `pandoc` từ fixture Markdown UTF-8 (có chuỗi kiểm dấu tiếng Việt đầy đủ như `"Định dạng tiếng Việt: ă, â, đ, ê, ô, ơ, ư — Ắ, Ằ, Ẳ, Ẵ, Ặ; Bảng tổng hợp quý IV"`).
   - **PPTX tiếng Việt** (có 2–3 slide, bảng, speaker notes): sinh trực tiếp bằng `python-pptx` (`1.0.2`, MIT) với `slide.notes_slide.notes_text_frame.text = "Ghi chú tiếng Việt..."`.
   - **XLSX tiếng Việt** (có 2 sheet, ô gộp, công thức `=SUM(B2:B4)`, **cần test cả 2 trạng thái**: file chưa recalc và file đã recalc qua LibreOffice để kiểm tra hành vi `None`/`NaN` trên giá trị cached). Sinh bằng `openpyxl` (`3.1.5`, MIT).
   - **PDF tiếng Việt** (cả digital PDF và PDF ảnh "giả scan"):
     - Digital PDF: sinh từ Markdown/HTML tiếng Việt bằng `Typst` (`0.15.1`, Apache-2.0) hoặc `reportlab` (`5.1.3`, BSD; nhúng font TTF có dấu tiếng Việt như Noto Sans / DejaVu Sans).
     - Scan PDF (không có lớp chữ): render PDF digital sang ảnh PNG (`pdftoppm -png`) rồi ghép lại thành PDF bằng `Pillow` / `reportlab` — kiểm thử được nhánh fallback OCR hoàn toàn offline.
2. **File mẫu nguồn mở có sẵn để tham khảo cấu trúc (không có sẵn tiếng Việt):**
   - Bộ test fixture trong `jgm/pandoc` (`https://github.com/jgm/pandoc/tree/main/test/docx`, `test/pptx`, `test/xlsx` — **GPL-2.0-or-later**): có sẵn nhiều case khó như `comments.docx`, `tables.docx`, `track_changes_*.docx`.
   - Lưu ý: nếu chọn file mẫu từ `jgm/pandoc` (GPL-2.0+) để phân phối cùng repo Foundation thì cần kiểm tra tương thích license; **tự sinh fixture bằng code test (MIT/Apache-2.0)** sạch nhất về license và bao phủ đúng tiếng Việt có dấu.

---

## Khoảng trống (Gaps)

1. **Chưa chạy benchmark thực nghiệm trên file tiếng Việt thật:** Độ chính xác của `MarkItDown`, `Docling`, `Marker`, `pymupdf4llm`, `pdfplumber`, `pdftotext` và `Typst`/`WeasyPrint`/`XeLaTeX` được tổng hợp từ tài liệu upstream, mã nguồn (`Sheets.hs`, `_xlsx_converter.py`, `_pptx_converter.py`) và mô tả chính thức, chưa chạy thử nghiệm trực tiếp trên tập mẫu tiếng Việt trong môi trường Docker của repo.
2. **Các mục `*.surge.sh` và `open.feishu.cn` trên `skills.sh`:** Không trỏ về GitHub repo chuẩn có file license kiểm chứng được nên không đưa vào bảng R2 chi tiết.
3. **`openai/skills` (`skills/.curated/pdf`):** Chưa đọc toàn bộ nội dung `skills/.curated/pdf/LICENSE.txt` nên mới ghi nhận có file `LICENSE.txt` trong thư mục skill nhưng không có `LICENSE` ở root repo.
4. **`pymupdf4llm` / `marker` với Office:** Độ ổn định của `marker 2.2.1` trên DOCX/PPTX/XLSX và xử lý speaker notes/công thức Excel chỉ ghi nhận ở mức README (`marker` liệt kê hỗ trợ các định dạng này), chưa kiểm tra mã converter Office cụ thể của `marker` (*unverified*).

---

## Nguồn đã đọc (2026-12-21)

1. `anthropics/skills` (`https://github.com/anthropics/skills`, commit `c82f95bc9d46711013adb11f692bcd915f559ce0`, Apache-2.0 tại `README.md` và `skills/{docx,xlsx,pptx,pdf}/LICENSE.txt`): R1.
2. `affaan-m/ecc` (`https://github.com/affaan-m/ecc`, commit `16726de9670960963ea7e8fac0253f3d23c89a5d`, MIT): R2.
3. `obra/superpowers` (`https://github.com/obra/superpowers`, commit `522986dabe61efd8bee711a6ffe30df679cf6195`, MIT): R2.
4. `vercel-labs/agent-skills` (`https://github.com/vercel-labs/agent-skills`, commit `18e8440f8e9eebe072fe1617bf19af957e942a97`, theo từng skill): R2.
5. `Fission-AI/OpenSpec` (`https://github.com/Fission-AI/OpenSpec`, commit `b63cc4fb9a9c57b3685d2189113107eefca8ffcb`, MIT): R2.
6. `skills.sh` API (`https://skills.sh/api/search?q=...`) và 17 GitHub repo tương ứng đã clone & đọc trực tiếp (commit & license liệt kê trong bảng R2): R2.
7. `jgm/pandoc` (`https://github.com/jgm/pandoc`, release `3.15`, `https://pandoc.org/MANUAL.html`, `changelog.md`, `Readers/Xlsx.hs`, `Readers/Xlsx/Cells.hs`, `Readers/Xlsx/Sheets.hs`, `Readers/Pptx/Slides.hs`, GPL-2.0-or-later): R3, R4, R5, R6, R7, R8.
8. `microsoft/markitdown` (`https://github.com/microsoft/markitdown`, release `v0.1.10`, `_xlsx_converter.py`, `_pptx_converter.py`, `_archive.py`, `packages/markitdown-ocr/README.md`, MIT): R3, R5, R6, R7.
9. `docling-project/docling` (`https://github.com/docling-project/docling`, release `v2.159.1`, PyPI `docling==2.159.1`, MIT): R3, R7.
10. `datalab-to/marker` (`https://github.com/datalab-to/marker`, release `v2.2.1`, `README.md`, PyPI `marker-pdf==2.2.1`, code Apache-2.0 / weights Modified AI Pubs OpenRAIL-M): R3, R7.
11. PyPI JSON API (`pdfplumber==0.11.11` MIT, `pymupdf4llm==2.3` / `pymupdf==2.3` AGPL-3.0, `openpyxl==3.1.5` MIT, `python-docx==1.2.0` MIT, `python-pptx==1.0.2` MIT, `weasyprint==70.0` BSD, `reportlab==5.1.3` BSD, `pypdf==7.4.2` BSD-3-Clause, `defusedxml==0.7.1` PSFL): R3, R4, R7, R8.
12. npm registry (`docx@9.18.0` MIT, `pptxgenjs@4.0.1` MIT), `typst/typst` (`v0.15.1` Apache-2.0), Poppler GitLab tags (`poppler-26.12.0` GPL-2.0/GPL-3.0): R3, R4, R7, R8.
13. OWASP / LibreOffice / PortSwigger tài liệu bảo mật OOXML & LibreOffice headless (qua kết quả tìm kiếm web ngày 2026-12-21): R6.
