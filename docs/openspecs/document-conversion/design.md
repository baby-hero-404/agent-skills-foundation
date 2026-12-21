# Design: `document-conversion`

Trạng thái: Người duy trì đồng ý các đề xuất (a)–(e), chọn phương án A cho ba câu hỏi mở và yêu cầu tạo skill (2026-12-22). Người duy trì duyệt Phase 1–3 và báo cáo research (2026-12-22). Eval và Phase 4 để sau.

## Cách làm

Mỗi lần chuyển đi qua năm bước như nhau, bất kể định dạng. Chỉ lệnh ở bước 3 và cách kiểm ở bước 4 thay đổi theo chiều, và hai phần đó nằm trong file reference của từng định dạng. `SKILL.md` giữ quy trình chung, nên agent chỉ phải đọc một file reference cho mỗi lần chuyển.

```text
1. Xác định chiều, file vào, file ra   ──► file ra hoặc thư mục ảnh đã có? ──► hỏi
2. check-tools.sh <chiều>              ──► thiếu/cũ? ──► báo và dừng
   inspect-input.py <file vào>         ──► macro, link ngoài, ảnh ngoài thư mục, raw block? ──► hỏi
                                       ──► mã hóa, vượt giới hạn, đường dẫn lạ, ảnh URL,
                                           PDF không trang nào có chữ, file hỏng? ──► dừng
3. Chạy lệnh của chiều đó (references/<định dạng>.md)
4. Kiểm đầu ra: chạy inspect-input.py trên đầu ra, so với kết quả của bước 2
5. Báo cáo: file ra, lệnh, bằng chứng, phần bị mất
```

Kết quả của bước 2 dùng lại ở bước 4. `inspect-input.py` đếm trực tiếp từ file: heading, bảng, ảnh, slide, notes, sheet, ô công thức, trang. Vì vậy việc kiểm đầu ra không dựa vào chính công cụ đã chuyển. Dựa vào chính công cụ đó thì kiểm vòng tròn, không phát hiện được lỗi.

## Cấu trúc file

```text
packs/general/document-conversion/
├── SKILL.md               quy trình 5 bước, điểm dừng, mẫu báo cáo (tiếng Anh)
├── references/
│   ├── docx.md            DOCX ↔ MD: lệnh, cờ, phần bị mất, cách kiểm
│   ├── pptx.md            PPTX ↔ MD
│   ├── xlsx.md            XLSX ↔ MD
│   └── pdf.md             PDF ↔ MD, font tiếng Việt
└── scripts/
    ├── check-tools.sh     kiểm công cụ và phiên bản cho một chiều
    ├── inspect-input.py   soát file vào (chỉ thư viện chuẩn của Python)
    └── xlsx-convert.py    XLSX ↔ MD bằng openpyxl
tests/packs/general/document-conversion/
    ├── check-tools.test.sh
    ├── inspect-input.test.sh
    └── xlsx-convert.test.sh
evals/cases/general/document-conversion/
    ├── cases.md
    └── files/
        ├── case-<N>/      file mẫu nhỏ của từng ca (chép vào lượt chạy)
        └── sources/       nguồn và lệnh tạo file mẫu (không chép vào lượt chạy)
```

Đường dẫn thư mục ca lấy từ `bash skills/skill-evaluator/scripts/isolate.sh paths packs/general/document-conversion`. Ngày 2026-12-21, lệnh này in `cases dir: evals/cases/general/document-conversion`.

Frontmatter dự kiến:

- `name: document-conversion`
- `metadata.version: "0.1.0"`
- `metadata.origin`: ghi ý tưởng lấy từ `anthropics/skills` @ `c82f95b` (Apache-2.0), không chép văn bản.
- `compatibility`: Pandoc ≥3.8.3, Typst ≥0.15.1, Poppler (`pdftotext`, `pdfinfo`, `pdffonts`), Python 3, và `uv` có sẵn `openpyxl` 3.1.5 trong cache cho XLSX; chạy offline.
- Mô tả nêu 8 chiều, câu người dùng hay gõ, và các việc không thuộc skill (soạn nội dung, tracked changes, form PDF, OCR).

## Lệnh cho từng chiều

Cột "Kiểm" là bước 4. Các cờ đã được chạy thử trên Pandoc 3.14 và Typst 0.15.1 ở Phase 1 (2026-12-22, kết quả ở cuối [tasks.md](tasks.md#kết-quả-kiểm-phase-1)). `xlsx-convert.py` chạy bằng `uv run --offline --script`; `openpyxl` được khai báo ngay trong script theo chuẩn PEP 723 (dependency viết trong khối chú thích ở đầu file).

| Chiều | Lệnh | Kiểm |
| --- | --- | --- |
| DOCX → MD | `pandoc --sandbox -f docx -t gfm --track-changes=all --extract-media=<dir>` | Số tệp ảnh trong `<dir>` bằng số tệp trong `word/media/` mà `inspect-input` đếm (đếm theo tệp, không theo số lần dùng, nên một ảnh dùng lại nhiều lần vẫn tính một). Nếu DOCX có 0 ảnh: không cần `<dir>`, bỏ qua phép kiểm này. Số heading và bảng trong Markdown (`inspect-input` trên đầu ra) bằng số trong DOCX |
| PPTX → MD | `pandoc --sandbox -f pptx -t gfm` (Pandoc Markdown nếu cần chuyển ngược lại) | Số phần slide bằng số slide (Pandoc đặt `## Slide <n>` cho slide không có tiêu đề); số khối notes bằng số notes `inspect-input` đếm được |
| XLSX → MD | `xlsx-convert.py to-md`; dự phòng `pandoc -f xlsx -t gfm` khi người dùng chấp nhận mất công thức | Số heading sheet bằng số sheet; số dòng trong mục `Formulas` bằng số thẻ công thức `<f>` mà `inspect-input` đếm trong XML của các sheet |
| PDF → MD | `pdfinfo` lấy số trang; `pdftotext -layout -enc UTF-8 -f N -l N` cho từng trang; agent dựng Markdown | Mỗi trang nằm trong Markdown, trong danh sách trang chưa kiểm, hoặc trong danh sách trang ít chữ |
| MD → DOCX | `pandoc -f gfm -t docx [--reference-doc=<mẫu>] --resource-path=<thư mục md>` | `inspect-input` trên nguồn và đầu ra: số heading (đoạn có style `Heading1`–`Heading9`) và số bảng (`w:tbl`) bằng nhau |
| MD → PPTX | `pandoc -t pptx --slide-level=2 [--reference-doc=<mẫu>] --resource-path=<thư mục md>` | `inspect-input` liệt kê tiêu đề slide của đầu ra và các heading cấp 1–2 của nguồn. Dãy tiêu đề khác rỗng của các slide phải đúng bằng: tiêu đề tài liệu (chỉ khi nguồn có metadata `title`), rồi các heading cấp 1–2 theo thứ tự. Slide không có tiêu đề được phép; Pandoc tạo loại slide này cho nội dung nằm ngay dưới heading cấp 1 hoặc trước heading đầu tiên. Số bảng bằng nhau |
| MD → XLSX | `xlsx-convert.py from-md` | Script đọc lại workbook và in số sheet, dòng, cột, số ô công thức; `inspect-input` trên đầu ra đếm số sheet và số `<f>` để đối chiếu độc lập |
| MD → PDF | `pandoc --pdf-engine=typst -V mainfont=<font> -V lang=vi --resource-path=<thư mục md>` | `pdftotext` chứa nguyên câu kiểm (cách chọn câu ở specs, kịch bản "Markdown sang PDF"), so sau khi bỏ mọi khoảng trắng ở cả hai bên, vì `pdftotext` có thể ngắt dòng giữa một từ; `pdffonts` báo font đã nhúng; stderr của Pandoc không có `unknown font family` (Typst chỉ cảnh báo, vẫn thoát 0) |

MD → DOCX, PPTX, PDF không dùng `--sandbox`, vì sandbox chặn đọc ảnh cục bộ mà Markdown trỏ tới. Vì không có sandbox, Pandoc sẽ tự tải ảnh có URL. Do đó `inspect-input.py` coi ảnh từ URL là `stop:`: Pandoc không bao giờ được chạy trên Markdown có ảnh từ URL, và skill không dùng mạng.

## Script

Ba script tuân theo quy tắc script của Skill Standard:
- Chỉ đọc và ghi đường dẫn được truyền vào, không dùng mạng.
- Ghi rõ công cụ cần có ở đầu file.
- Có test thành công và thất bại ở `tests/packs/general/document-conversion/`.

Hai mã thoát dùng chung cho cả ba script:

- `0`: đạt.
- `64`: sai tham số (theo quy ước của các script khác trong repo, không phải `2` như bản design đầu).

### `check-tools.sh <chiều | all>`

- In một dòng cho mỗi công cụ: `ok <tool> <version>`, `old <tool> <found> need >=<min>` hoặc `missing <tool> need >=<min>`. Mức tối thiểu: Pandoc 3.8.3, Typst 0.15.1 (bản đã kiểm ở Phase 1), Python 3.9 (mọi chiều đều chạy `inspect-input.py`); Poppler chấp nhận mọi phiên bản. Với các chiều XLSX, kiểm `uv` và `openpyxl` 3.1.5 đã có trong cache bằng một lần import với `--offline`.
- Với chiều MD → PDF, in thêm các font có hỗ trợ tiếng Việt mà `fc-list :lang=vi` tìm thấy. Nếu không có `fc-list` (thường gặp trên Windows và macOS), in `skip fonts: fc-list not found` và không tính là lỗi. Khi đó font được kiểm ở bước 4, qua câu kiểm.
- Thoát `1` khi có công cụ thiếu hoặc cũ.

### `inspect-input.py <file>`

In `format:` và các dòng `count:`, tùy định dạng:

| Định dạng | Đếm |
| --- | --- |
| DOCX | heading (đoạn có style `Heading1`–`Heading9`), bảng (`w:tbl`), tệp ảnh trong `word/media/` |
| PPTX | slide, tiêu đề từng slide theo thứ tự, notes, bảng |
| XLSX | tên sheet, số thẻ công thức `<f>` |
| PDF | số trang, danh sách trang ít chữ |
| Markdown | heading cấp 1–2 theo thứ tự, tổng số heading, bảng GFM, metadata `title` có hay không |

Mỗi vấn đề tìm thấy là một dòng:

- `ask:` khi cần hỏi người dùng:
  - macro `vbaProject.bin`
  - quan hệ `TargetMode="External"` kèm đích của link, trừ hyperlink. Hyperlink không bị tải khi chuyển, nên chỉ được đếm ở dòng `count: external-hyperlinks`; ảnh, template hay đối tượng nhúng từ ngoài thì phải hỏi
  - Markdown có ảnh ngoài thư mục, hoặc khối raw
- `stop:` khi phải dừng hẳn:
  - vượt giới hạn giải nén
  - đường dẫn có `..` hoặc là đường dẫn tuyệt đối
  - file OLE: được mã hóa, hoặc là định dạng cũ `.doc`, `.ppt`, `.xls`
  - PDF được mã hóa
  - PDF không có trang nào có chữ (scan). Vài trang ít chữ không phải `stop:`; chúng chỉ nằm trong dòng `count:` trang ít chữ
  - Markdown có ảnh từ URL

Không giải nén ra đĩa; chỉ đọc danh mục và nội dung XML trong bộ nhớ bằng `zipfile` và trình parse XML của thư viện chuẩn. Phần XML có `<!DOCTYPE` hoặc `<!ENTITY` bị coi là hỏng (mã 4) và không được parse, nên không cần `defusedxml` (Python của hệ thống không có nó). Với PDF, script gọi `pdfinfo` và `pdftotext`, và chỉ dựa vào mã thoát của chúng: Poppler 24.02 in `Syntax Error` trên PDF do Typst tạo nhưng vẫn thoát 0.

Mã thoát:

- `1`: có dòng `ask:`.
- `3`: có dòng `stop:`.
- `4`: file không tồn tại, không có quyền đọc, hoặc ZIP, XML hay PDF bị hỏng; với PDF, cả khi thiếu `pdfinfo` hay `pdftotext`. In `error: <lý do>`.

#### Giới hạn của `inspect-input.py`

Lấy theo `ArchiveLimits` của MarkItDown 0.1.10 (báo cáo research mục R6):

- Mỗi phần tối đa 32 MiB sau giải nén.
- Tổng tối đa 128 MiB.
- Tối đa 10.000 phần.
- Tỷ lệ nén tối đa 100, xét cho cả file và cho từng phần lớn hơn 1 MiB. Phần nhỏ hơn không xét riêng, vì XML nhỏ thường nén được hơn 100 lần mà vẫn bình thường.

Trang PDF có dưới 20 ký tự không phải khoảng trắng là trang ít chữ. Chỉ khi mọi trang đều ít chữ thì file mới bị coi là scan (`stop:`). Phase 1 xác nhận ngưỡng này: trang bìa có 6 ký tự, trang trắng 0, trang nội dung 71 trở lên, bản scan 0.

### `xlsx-convert.py to-md|from-md <vào> <ra> [--force]` và `xlsx-convert.py --check`

- `--check` in `openpyxl <phiên bản>`; `check-tools.sh` gọi đúng lệnh này qua `uv run --offline --script`, nên phép kiểm công cụ đi cùng đường với lần chuyển thật.

- `to-md` đọc workbook hai lượt: `data_only=True` lấy giá trị, mặc định lấy công thức. Mỗi sheet ghi thành `## <tên sheet>`, một bảng GFM và mục `Formulas` liệt kê `ô: công thức`. Ô gộp ghi giá trị ở ô đầu; các ô con để trống và được liệt kê trong mục `Merged`. Ô có công thức chưa tính sẵn ghi `(not computed)`.
- `from-md` đọc từng bảng GFM thành một sheet, đặt tên theo heading gần nhất phía trên (cắt còn 31 ký tự, bỏ ký tự Excel cấm, thêm số khi trùng). Bảng không có heading phía trên thì tên là `Table <số thứ tự>`. Ô số được ép thành số, ô bắt đầu bằng `=` thành công thức. Ghi vào file tạm, đọc lại, rồi mới đổi tên thành đầu ra. In số ô công thức chưa có giá trị tính sẵn: `openpyxl` không tính công thức, nên giá trị chỉ có khi file được mở bằng Excel hoặc LibreOffice.
- **Giới hạn khi chuyển qua lại:** `from-md` chỉ đọc bảng, không đọc mục `Formulas` và `Merged` mà `to-md` tạo ra. Vì vậy XLSX → MD → XLSX mất công thức (trừ ô người dùng ghi `=...`) và mất ô gộp. Chấp nhận giới hạn này ở bản 0.1.0 để script đơn giản; báo cáo nêu rõ nó.
- Mã thoát riêng của script này:
  - `3`: thiếu `openpyxl`.
  - `4`: đầu vào không hợp lệ (không có bảng, số cột không đều; in số dòng).
  - `5`: đầu ra đã tồn tại và không có `--force`.

## Phương án đã cân nhắc

- **MarkItDown để đọc mọi định dạng:** thêm một dependency Python, vẫn mất công thức XLSX và đọc bảng PDF yếu. Không chọn: người duy trì chọn Pandoc.
- **Docling hoặc Marker cho PDF:** đọc bảng tốt hơn, nhưng cần model 1,4–6 GB, và trọng số model của Marker có giới hạn thương mại. Không chọn: quá nặng cho bản đầu.
- **WeasyPrint hoặc XeLaTeX cho PDF:** WeasyPrint khó cài trên Windows; TeX Live nặng 1,2–4,5 GB và có nguy cơ `shell-escape`. Không chọn.
- **LibreOffice cho MD → XLSX (qua HTML):** không cần `openpyxl`, nhưng LibreOffice nặng, chưa kiểm được kiểu dữ liệu từng ô, và vẫn mất công thức khi đọc. Không chọn.
- **Một skill riêng cho mỗi định dạng:** trùng phần quy trình và an toàn ở cả bốn skill, và khó chọn đúng skill. Không chọn: người duy trì chọn một skill kèm references.

## Điểm chưa chắc chắn

Mỗi điểm được kiểm ở Phase 1 trước khi viết reference. Kết quả ghi vào tasks.md.

- **`--sandbox` của Pandoc đọc DOCX/PPTX được không?** Research ghi bản Pandoc phải được biên dịch kèm data file. Cách kiểm: chạy trên bản release chính thức với file mẫu. Nếu không được, bỏ `--sandbox` cho chiều đọc Office và ghi lý do.
- **`--extract-media` có chạy cùng `--sandbox` không?** Cách kiểm như trên.
- **Font tiếng Việt mặc định của Typst.** Chưa biết font nhúng sẵn của Typst có đủ dấu tiếng Việt không. Cách kiểm: tạo PDF từ câu kiểm dấu, khi có và khi không có `-V mainfont`.
- **Phiên bản Typst tối thiểu mà Pandoc ≥3.8.3 chấp nhận.** Cách kiểm: ghi phiên bản đã kiểm ở Phase 1 và dùng làm mức tối thiểu trong `check-tools.sh`.
- **Ngưỡng 20 ký tự cho trang ít chữ.** Cách kiểm: chạy trên PDF mẫu có trang bìa ít chữ, PDF hỗn hợp, và PDF scan giả.
- **Tên style heading trong DOCX.** Phép đếm heading giả định style id là `Heading1`–`Heading9`. File mẫu (reference doc) bản địa hóa có thể dùng id khác. Cách kiểm: tạo DOCX bằng Pandoc, có và không có file mẫu, rồi xem `word/styles.xml`. Nếu id khác, `inspect-input` đọc thêm thuộc tính mức dàn ý (`w:outlineLvl`) của style.
- **Cách Pandoc chia slide với `--slide-level=2`.** Quy tắc kiểm ở bảng trên giả định heading cấp 1 thành slide mở đầu phần, và slide tiêu đề chỉ có khi có metadata `title`. Cách kiểm: tạo PPTX từ Markdown có và không có `title`, có và không có heading cấp 1, rồi so tiêu đề slide.
