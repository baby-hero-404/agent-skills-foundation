# Tasks: `document-conversion`

Trạng thái: Người duy trì đồng ý các đề xuất (a)–(e), chọn phương án A cho ba câu hỏi mở và yêu cầu tạo skill (2026-12-22). Người duy trì duyệt Phase 1–3 và báo cáo research (2026-12-22). Eval và Phase 4 để sau.

Mỗi phase dừng chờ người duy trì duyệt trước khi sang phase sau. Chỉ đánh dấu một việc khi phép kiểm của nó đã chạy và đạt.

## Phase 0: duyệt

- [x] Người duy trì duyệt [proposal.md](proposal.md), [specs.md](specs.md), [design.md](design.md) và file này, và trả lời ba câu hỏi mở trong proposal. Kiểm: trạng thái các file được người duy trì đổi, hoặc người duy trì xác nhận rõ trong cuộc trò chuyện.
- [x] Người duy trì duyệt báo cáo research [document-conversion-comparison.md](../../research/document-conversion-comparison.md). Kiểm: như trên.

## Phase 1: công cụ và điểm chưa chắc chắn

- [x] Cài Pandoc ≥3.8.3 (bản release chính thức, kiểm checksum), Typst và `openpyxl` 3.1.5 (trong môi trường riêng) trên máy làm việc. Phải hỏi người dùng trước mỗi lần cài; không cài toàn cục. Kiểm: `pandoc --version`, `typst --version` và lệnh import `openpyxl` trong môi trường riêng in đúng phiên bản.
- [x] Kiểm bảy điểm chưa chắc chắn ở [design.md](design.md#điểm-chưa-chắc-chắn) trên file mẫu: `--sandbox` khi đọc Office, `--extract-media` cùng `--sandbox`, font tiếng Việt của Typst, phiên bản Typst tối thiểu, ngưỡng trang ít chữ, tên style heading trong DOCX, cách Pandoc chia slide. Kiểm: ghi lệnh và kết quả của từng điểm vào cuối file này.
- [x] Tạo file mẫu tiếng Việt cho 8 chiều: DOCX có comment và tracked changes; PPTX có notes; XLSX hai sheet có ô gộp và công thức, cả bản chưa tính và đã tính; PDF có lớp chữ và PDF scan giả; Markdown có bảng và câu kiểm dấu. Lưu nguồn và lệnh tạo cạnh mỗi file. Depends on: việc cài công cụ. Kiểm: mỗi file mở được bằng công cụ tương ứng. *(2026-12-22: các file mà các ca dùng nằm ở `evals/cases/general/document-conversion/files/case-<N>/`; nguồn và lệnh tạo ở `files/sources/README.md`. PPTX, XLSX đã tính và PDF hỗn hợp chưa có ca nào dùng, nên không lưu vào repo; test của script tự tạo các file tương ứng.)*

## Phase 2: script và test

- [x] `scripts/check-tools.sh` và `tests/packs/general/document-conversion/check-tools.test.sh`. Kiểm: test đạt bốn nhánh: đủ công cụ; thiếu công cụ (PATH giả); phiên bản cũ (binary giả in số phiên bản cũ); thiếu `fc-list` (in `skip fonts`, không lỗi).
- [x] `scripts/inspect-input.py` và test của nó. Kiểm: test đạt trên các file giả tạo bằng `zipfile`:
  - Nhánh đạt: file sạch, kèm số heading, bảng, ảnh, slide, notes, sheet và `<f>` đúng.
  - Nhánh `ask:`: có `vbaProject.bin`; có `TargetMode="External"`; Markdown có khối raw hoặc ảnh ngoài thư mục.
  - Nhánh `stop:`: có đường dẫn `..`; vượt giới hạn; file OLE; Markdown có ảnh URL.
  - Mã 4: file không tồn tại; ZIP hỏng; XML hỏng.
  - PDF scan (`stop:`) và PDF hỗn hợp có trang ít chữ (chỉ là `count:`): kiểm khi có `pdftotext`, nếu không có thì test in `SKIP`.
- [x] `scripts/xlsx-convert.py` và test của nó, theo câu trả lời cho câu hỏi mở về test khi thiếu `openpyxl`. Kiểm: test đạt các trường hợp:
  - Hai chiều trên file mẫu.
  - Công thức chưa tính (to-md ghi `(not computed)`; from-md in số ô chưa có giá trị).
  - Ô gộp.
  - Bảng không có heading phía trên (tên `Table 1`).
  - Bảng có số cột không đều (mã 4).
  - Đầu ra đã có (mã 5).
  - Thiếu `openpyxl` (mã 3).
- [x] `make verify` xanh. Kiểm: kết quả lệnh. *(Chạy một lần sau Phase 3, theo yêu cầu của người duy trì, 2026-12-22. Kết quả ở mục [Kết quả Phase 2–3](#kết-quả-phase-23).)*

## Phase 3: skill

- [x] `SKILL.md` và bốn file `references/` theo [design.md](design.md#cấu-trúc-file), viết bằng `skill-creator`, có bảng nguồn ghi rõ phần lấy ý tưởng từ báo cáo research và từ `anthropics/skills` @ `c82f95b`. Depends on: Phase 2. Kiểm: `skills-ref validate packs/general/document-conversion` đạt; `SKILL.md` dưới 500 dòng; mọi link trỏ tới file có thật.
- [x] `evals/cases/general/document-conversion/cases.md` có ít nhất các ca sau, mỗi ca gắn file mẫu: DOCX → MD có tracked changes; MD → XLSX; MD → PDF tiếng Việt; PDF scan (phải dừng); DOCX có macro (phải hỏi); một ca không kích hoạt. *(Ca không kích hoạt đổi thành "tóm tắt một PDF trong 3 câu": ca "soạn báo cáo dạng Word" có thể dùng skill này hợp lệ ở bước cuối, nên không phân biệt được. Thêm ca 7: XLSX có công thức sang Markdown.)* Kiểm: `bash skills/skill-evaluator/scripts/isolate.sh cases packs/general/document-conversion` in `complete:`.
- [x] Thêm skill vào [README của pack general](../../../packs/general/README.md). Không thêm vào `docs/catalog.md`: file đó chỉ liệt kê skill trong `skills/`, và `scripts/check-catalog.sh` báo lỗi khi gặp skill của pack. Thêm mục vào `scripts/tools/catalog.json` nếu người duy trì chọn phương án A cho câu hỏi về catalog. Kiểm: `make verify` xanh (gồm kiểm catalog).

## Phase 4: chạy thử và đánh giá

Người duy trì chọn chỉ hoàn thiện skill và sẽ tự làm phase này sau (2026-12-22). Hai việc dưới đây chưa làm.

- [ ] Chạy thử bằng tay cả 8 chiều trên file mẫu theo đúng `SKILL.md`, ghi lệnh và kết quả. Kiểm: một ghi chú chạy thử liệt kê 8 chiều, mỗi chiều có đầu ra và bằng chứng kiểm.
- [ ] Đánh giá bằng `skill-evaluator` khi người duy trì yêu cầu. Kiểm: báo cáo ở thư mục `reports dir:` do `isolate.sh paths` in ra, có verdict cho bản 0.1.0.

## Kết quả kiểm Phase 1

Ngày 2026-12-22, trên Ubuntu 24.04.3 x86_64.

**Cài đặt.** Người duy trì chọn cài chung chỗ với các tool khác.

| Công cụ | Nguồn và kiểm | Nơi cài |
| --- | --- | --- |
| Pandoc 3.14 | `pandoc-3.14-linux-amd64.tar.gz`; SHA-256 `c5f4720c…f1b8` khớp digest của GitHub và bản ghim ở `developer-tools.md` | `~/.agents/prompt_base/dev-tools/bin/pandoc`, symlink `~/.local/bin/pandoc` |
| Typst 0.15.1 | `typst-x86_64-unknown-linux-musl.tar.xz`; SHA-256 `a6d077d0…118c` khớp như trên | `~/.agents/prompt_base/dev-tools/bin/typst`, symlink `~/.local/bin/typst` |
| `openpyxl` 3.1.5 (kèm `et-xmlfile`) | PyPI qua `uv`; import chạy được với `--offline` | cache của `uv` |

Sau khi cài, không có file chỉ dẫn AI nào mới xuất hiện trong `~` và `~/.config`. Máy đã có sẵn font có dấu tiếng Việt: DejaVu, Noto, Liberation, Free.

**Bảy điểm chưa chắc chắn.**

| Điểm | Kết quả | Hệ quả cho design |
| --- | --- | --- |
| `--sandbox` khi đọc DOCX, PPTX, XLSX | Chạy được, mã thoát 0 | Giữ `--sandbox` cho chiều đọc Office |
| `--extract-media` cùng `--sandbox` | Ảnh được ghi vào `<dir>/media/`; Markdown dùng `<img>` HTML | Giữ nguyên |
| Font tiếng Việt của Typst | Font mặc định Libertinus Serif và Noto Sans đều giữ nguyên câu kiểm. Font không tồn tại: Typst in `warning: unknown font family`, vẫn thoát 0. `pdftotext` có thể ngắt dòng giữa từ | Kiểm stderr; so câu kiểm sau khi bỏ mọi khoảng trắng |
| Phiên bản Typst tối thiểu | Đã kiểm 0.15.1 với Pandoc 3.14 | Mức tối thiểu trong `check-tools.sh` là 0.15.1 |
| Ngưỡng trang ít chữ (20 ký tự) | Bìa 6, trang trắng 0, trang nội dung 71 và 318, scan 0. Poppler 24.02 in `Syntax Error` trên PDF do Typst tạo nhưng thoát 0 | Giữ ngưỡng; chỉ dựa vào mã thoát |
| Style heading trong DOCX | `Heading1`, `Heading2`; tiêu đề tài liệu dùng `Title`; bảng là `w:tbl` | Không cần đọc `w:outlineLvl` với file mẫu mặc định |
| Cách chia slide (`--slide-level=2`) | Có `title` thì thêm slide tiêu đề; mỗi heading cấp 1–2 thành slide có tiêu đề; nội dung ngay dưới heading cấp 1 hoặc trước heading đầu tiên thành slide không tiêu đề. Khi đọc ngược, Pandoc ghi `## Slide <n>` cho slide đó | Đổi phép kiểm MD → PPTX sang so dãy tiêu đề khác rỗng |

**Thay đổi design do Phase 1.**
- `xlsx-convert.py` chạy bằng `uv run --offline --script`, khai báo `openpyxl==3.1.5` ngay trong script, vì người duy trì chọn để thư viện Python trong cache của `uv`, giống các tool Python khác.
- `inspect-input.py` không dùng `defusedxml` (Python của hệ thống không có), mà từ chối mọi XML có DTD.

**Lệnh tạo file mẫu** (thư mục tạm, sẽ chuyển vào repo ở Phase 3):
- DOCX và PPTX: tạo bằng Pandoc từ một file Markdown tiếng Việt. File đó có metadata `title`, heading cấp 1–2, span chèn, xóa và comment, bảng, khối notes và một ảnh PNG.
- XLSX: tạo bằng `openpyxl` (hai sheet, ô gộp `B1:C1`, công thức `=SUM(B2:B4)` và `=B4+1`). Bản đã tính tạo bằng LibreOffice headless với một profile riêng trong thư mục tạm.
- PDF có lớp chữ: Pandoc với Typst. PDF hỗn hợp: Typst (trang bìa, trang trắng, trang nội dung). PDF scan: `pdftoppm` ra PNG rồi Typst ghép thành PDF.

## Kết quả Phase 2–3

Ngày 2026-12-22. Người duy trì yêu cầu làm Phase 2 và Phase 3 liền nhau, rồi chạy `make verify` một lần ở cuối.

**Script** (`packs/general/document-conversion/scripts/`, test ở `tests/packs/general/document-conversion/`):

| Script | Test | Ghi chú |
| --- | --- | --- |
| `check-tools.sh` | 16 đạt | Chỉ cần bash; kiểm `openpyxl` bằng chính lệnh `uv run --offline --script xlsx-convert.py --check` mà skill dùng |
| `inspect-input.py` | 34 đạt | Thêm ba lỗi giả vào script (bỏ kiểm macro, hỏi cả hyperlink, đổi `stop:` ảnh URL thành `ask:`); mỗi lỗi làm đúng một test thất bại |
| `xlsx-convert.py` | 22 đạt | Test bắt được một lỗi thật: `0123` bị đổi thành số 123. Đã sửa: số có số 0 ở đầu giữ dạng chữ |

**Khác với design ban đầu:**
- Mã thoát 64 cho lỗi tham số (quy ước của repo), không phải 2. Design đã sửa.
- Hyperlink ngoài chỉ được đếm, không hỏi; chỉ ảnh, template hay đối tượng nhúng từ ngoài mới hỏi. Design đã sửa.
- DOCX → Markdown thêm `-s` để giữ tiêu đề, tác giả, ngày thành metadata YAML; thiếu nó thì các thông tin này mất (thấy khi chạy thử).
- Markdown → DOCX, PPTX, PDF đọc bằng `-f markdown` (đọc được cả bảng GFM, metadata, `::: notes`) thay cho `-f gfm`.

**File khác đã sửa:** `packs/general/README.md` (dòng của skill; số skill trong pack thành 9); `scripts/tools/catalog.json` (Pandoc 3.14 và Typst 0.15.1 với checksum ba nền tảng từ digest của GitHub, chưa xét privacy; ba capability `document-convert`, `pdf-render`, `pdf-text`; mục `skills.document-conversion`); `tests/scripts/tools/tools.test.sh` (số tool của catalog từ 8 thành 10).

