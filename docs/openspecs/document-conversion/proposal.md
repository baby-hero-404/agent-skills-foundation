# Proposal: thêm skill `document-conversion` vào `packs/general` để chuyển Markdown ↔ DOCX, PPTX, XLSX, PDF

Trạng thái: Người duy trì đồng ý các đề xuất (a)–(e), chọn phương án A cho ba câu hỏi mở và yêu cầu tạo skill (2026-12-22). Người duy trì duyệt Phase 1–3 và báo cáo research (2026-12-22). Eval và Phase 4 để sau.

**Vấn đề:** người dùng nhóm 1 (mọi lĩnh vực, không cần repository) thường nhận và gửi tài liệu Word, PowerPoint, Excel, PDF, nhưng Foundation chưa có skill nào chuyển các định dạng đó sang Markdown để agent đọc, hay từ Markdown ra file để gửi đi. Agent hiện tự chọn công cụ mỗi lần, không kiểm file đầu vào có macro hay link ngoài, và không báo phần nào bị mất khi chuyển.

**Đề xuất:** một skill `document-conversion` 0.1.0 trong `packs/general/`, làm đủ 8 chiều (DOCX, PPTX, XLSX, PDF sang Markdown và ngược lại) bằng công cụ chạy cục bộ, offline. Skill kiểm công cụ và file đầu vào trước, làm trên bản sao, kiểm đầu ra rồi báo phần bị mất. Skill không tự cài gì.

**Cần người duy trì quyết:**

1. Duyệt hoặc sửa cả năm đề xuất ở mục [Đề xuất](#đề-xuất):
   - (a) tạo skill mới thay vì dùng lại skill có sẵn, chỉ lấy ý tưởng từ `anthropics/skills`;
   - (b) XLSX → Markdown dùng script thay cho Pandoc;
   - (c) Markdown đầu ra mặc định là GFM;
   - (d) ba script hỗ trợ;
   - (e) các quy tắc an toàn mặc định.

   Đề xuất (b) khác với lựa chọn ban đầu "dùng Pandoc cho Office".
2. Trả lời ba câu hỏi ở mục [Câu hỏi mở](#câu-hỏi-mở).
3. Duyệt hoặc từ chối bộ OpenSpec này như một bước mới (bước 17) trong Lộ trình của `AGENTS.md`.

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 2 (Layer 2, Shared Capabilities: "Documentation"), mục 3 (`packs/`: nhóm năng lực tùy chọn), mục 4 (thứ tự Adopt → Adapt → Build: chỉ tạo mới sau khi tìm không thấy skill dùng được). |
| Đầu vào | [document-conversion-comparison.md](../../research/document-conversion-comparison.md) (research R1–R8, đọc ngày 2026-12-21, đã duyệt 2026-12-22). |
| Quy mô | Large (`proposal.md`, `specs.md`, `design.md`, `tasks.md`). Tính năng độc lập (Medium), nâng một bậc vì skill mở file không tin cậy và thêm dependency ngoài. |

## Câu hỏi mở

Người duy trì chọn phương án A cho cả ba câu (2026-12-22).

| Câu hỏi | Lựa chọn A và cái giá | Lựa chọn B và cái giá |
| --- | --- | --- |
| Có thêm Pandoc, Typst, Poppler và `openpyxl` vào catalog của tool manager (`scripts/tools/catalog.json`) ngay không? | **A (đề xuất):** thêm ngay mục `skills.document-conversion`, mỗi capability ghi `when_missing`. Đây là phần catalog, `doctor` (chỉ đọc, báo máy thiếu gì) và ánh xạ skill → tool, đã có từ mức P0 của tool manager. Giá: phải pin và kiểm checksum bốn tool ngay bây giờ. | **B:** chờ mức P1 của tool manager (toolset, bộ cài, cập nhật và gỡ công cụ; đang chờ research trên ba nền tảng Linux, macOS, Windows). Giá: trước khi P1 xong, chỉ skill tự kiểm công cụ, còn `doctor` không biết skill này cần gì. |
| File mẫu cho các ca đánh giá lấy từ đâu? | **A (đề xuất):** commit file nhỏ (vài KB) đã tạo một lần từ nguồn Markdown hoặc Python, giữ nguồn và lệnh tạo cạnh file. Giá: có file nhị phân trong repo. | **B:** tạo lúc chạy eval. Giá: môi trường eval phải có đủ Pandoc, Typst, `openpyxl`; ca hỏng khi thiếu công cụ chứ không phải vì skill sai. |
| Test của script XLSX chạy thế nào khi máy chưa có `openpyxl`? | **A (đề xuất):** test in `SKIP: openpyxl not installed` và thoát 0; phần không cần `openpyxl` (đọc tham số, mã lỗi) vẫn chạy. Giá: `make verify` xanh trên máy thiếu `openpyxl` mà nhánh chính chưa được test. | **B:** test thất bại. Giá: mọi máy chạy `make verify` và CI phải cài `openpyxl` 3.1.5. |

## Đã chọn

Người duy trì chọn ngày 2026-12-21:

- Thêm việc này thành một bước mới trong Lộ trình.
- Đặt skill ở `packs/general/document-conversion/`. Theo quyết định lập pack trước đây, tài liệu thuộc nhóm 1, và chưa đủ skill tài liệu để mở pack riêng. Không đặt ở base (không phải meta-skill), extension (không phải cá nhân hóa) hay `packs/engineering` (không phục vụ viết code).
- Làm đủ 8 chiều ngay trong bản đầu.
- Một skill, kèm `references/` chia theo định dạng: `docx.md`, `pptx.md`, `xlsx.md`, `pdf.md`.
- Chuyển DOCX và PPTX hai chiều, và đọc XLSX, bằng Pandoc từ bản 3.8.3 (bản đầu tiên đọc được PPTX và XLSX).
- PDF → Markdown: `pdftotext` (Poppler) lấy lớp chữ theo từng trang, agent dựng heading và bảng rồi đối chiếu từng trang. PDF scan không có lớp chữ thì báo và dừng; OCR không thuộc bản đầu.
- Markdown → PDF: Pandoc với Typst làm engine.
- Markdown → XLSX và giữ công thức khi đọc XLSX: một script Python nhỏ dùng `openpyxl` trong `scripts/`, có test thành công và thất bại.

## Đề xuất

- **(a) Tạo mới, chỉ lấy ý tưởng.** Không có skill nào ở nguồn đã duyệt làm đủ 8 chiều. Bốn skill `docx`, `xlsx`, `pptx`, `pdf` của `anthropics/skills` (commit `c82f95b`, Apache-2.0) mỗi skill lo một định dạng, dựa nhiều vào npm và LibreOffice, và không chuyển Markdown sang XLSX hay PDF. Skill mới lấy ý tưởng (đọc DOCX bằng Pandoc kèm tracked changes, lấy cả công thức lẫn giá trị khi đọc XLSX, không giải nén OOXML bằng `unzip`) và ghi nguồn trong `metadata.origin`, không chép văn bản. Hai skill ngoài danh sách đã duyệt (`wshobson/agents` `file-conversion`, `intellectronica/agent-skills` `markdown-converter`) chỉ dùng để tham khảo. Đã loại: Adopt bốn skill Anthropic (vẫn thiếu hai chiều và một skill chung) và Extend một trong số đó (sửa skill Adopt làm hỏng checksum).
- **(b) XLSX → Markdown dùng script, Pandoc là phương án dự phòng.** Pandoc chỉ đọc giá trị đã tính sẵn và bỏ mất công thức. Script đọc workbook hai lượt: một lượt lấy giá trị, một lượt lấy công thức, rồi ghi bảng Markdown cho mỗi sheet, kèm danh sách ô có công thức. Khi thiếu `openpyxl`, agent hỏi người dùng: cài, hoặc dùng Pandoc và ghi rõ công thức bị mất. Đã loại: chỉ dùng Pandoc (mất công thức, đúng điều người duy trì muốn giữ).
- **(c) Markdown đầu ra mặc định là GFM** (GitHub Flavored Markdown, dạng phần lớn trình xem hiển thị được). Khi người dùng muốn chuyển ngược lại về Office sau khi sửa, skill dùng Pandoc Markdown để giữ speaker notes (`::: notes`) và ô gộp. Đã loại: luôn dùng Pandoc Markdown (khó đọc trên GitHub và trình xem thông thường).
- **(d) Ba script hỗ trợ trong `scripts/`**, vì kết quả của chúng phải chính xác và lặp lại được:
  - `check-tools.sh`: kiểm phiên bản công cụ.
  - `inspect-input.py`: soát file đầu vào, chỉ dùng thư viện chuẩn của Python.
  - `xlsx-convert.py`: chuyển XLSX hai chiều, dùng `openpyxl`.

  Đã loại: để agent tự gõ lệnh kiểm tra mỗi lần (dễ bỏ bước; Skill Standard yêu cầu bước tất định nằm trong script).
- **(e) An toàn mặc định**, không cần hỏi lại:
  - Không chạy Lua filter lạ, không dùng `-shell-escape`.
  - Không bật OCR hay plugin LLM gửi ảnh hoặc trang ra ngoài.
  - Gặp macro hoặc link ngoài trong file Office thì hỏi trước khi chuyển.
  - File được mã hóa, file nén vượt giới hạn, PDF không có trang nào có chữ, và Markdown có ảnh từ URL thì dừng hẳn. Ảnh từ URL phải được người dùng tải về máy trước; skill không bao giờ dùng mạng.
  - Không ghi đè file đầu ra đã có.

## Thay đổi

| Trước | Sau |
| --- | --- |
| Agent tự chọn công cụ; kết quả khác nhau giữa các lần chạy | Mỗi chiều có một lệnh cố định trong file reference của định dạng đó |
| Không ai kiểm macro, link ngoài hay file nén quá lớn | `inspect-input.py` kiểm trước; tùy vấn đề mà hỏi hoặc dừng |
| Mất công thức, comment, notes mà không ai nói | Báo cáo cuối liệt kê phần bị mất theo từng chiều |
| Thiếu công cụ thì agent tự cài hoặc làm tay | Báo thiếu gì, phiên bản cần có, và dừng |

## Thành công

- Cả 8 chiều chạy được trên file mẫu tiếng Việt có dấu. Đầu ra mở được và giữ nguyên câu kiểm dấu trong file mẫu.
- Mỗi lần chuyển kết thúc bằng một báo cáo gồm: đường dẫn đầu ra, lệnh đã chạy, bằng chứng kiểm tra, và phần bị mất.
- Ba script có test thành công và thất bại; `make verify` xanh.
- `skills-ref validate` đạt; `cases.md` có ít nhất 3 ca, gồm một ca không được kích hoạt skill.
- Có báo cáo đánh giá của skill-evaluator cho bản 0.1.0. Đây là điều kiện để đóng bước, không phải để bắt đầu viết. Người duy trì sẽ tự chạy eval sau (2026-12-22), cùng với lượt chạy thử 8 chiều ở Phase 4.

## Ngoài phạm vi

- OCR cho PDF scan, và mọi dịch vụ đám mây (Nutrient, Firecrawl, plugin LLM của MarkItDown): gửi tài liệu ra ngoài máy.
- Định dạng cũ `.doc`, `.ppt`, `.xls` và ODF: cần LibreOffice, dependency nặng mà người duy trì không chọn.
- Thiết kế slide hoặc tài liệu đẹp theo thương hiệu, sửa tracked changes, điền form PDF: các skill tài liệu chuyên sâu làm tốt hơn (như bốn skill của Anthropic).
- Tự cài công cụ: thuộc tool manager, và chỉ chạy khi người dùng đồng ý.

## Rủi ro

- **Pandoc không có bản ≥3.8.3 trên kênh cài của người dùng** (trên máy này, Ubuntu 24.04.3, `apt-cache policy pandoc` cho bản 3.1.3). Hệ quả: chiều PPTX và XLSX qua Pandoc không chạy được. Cách hạn chế: `check-tools.sh` báo đúng phiên bản thiếu; reference ghi cách lấy bản release chính thức. XLSX vẫn đọc được bằng script.
- **PDF → Markdown phụ thuộc agent dựng cấu trúc.** Hệ quả: heading hoặc bảng có thể sai trên PDF nhiều cột. Cách hạn chế: đối chiếu từng trang với kết quả của `pdftotext`; báo những trang chưa kiểm được thay vì nói là đã xong.
- **Máy thiếu font tiếng Việt cho Typst.** Hệ quả: chữ trong PDF thành ô vuông. Cách hạn chế: kiểm PDF đầu ra bằng `pdftotext` và `pdffonts`; không báo xong khi câu kiểm không còn nguyên.
- **File XLSX tạo từ Markdown chưa có giá trị tính sẵn cho ô công thức** (`openpyxl` chỉ ghi công thức). Hệ quả: chương trình khác đọc file mà không tính lại sẽ thấy ô trống. Cách hạn chế: báo cáo nêu số ô công thức chưa có giá trị và nói chúng sẽ có giá trị khi mở bằng Excel hoặc LibreOffice.
- **`--sandbox` của Pandoc không giới hạn filter và bước tạo PDF.** Cách hạn chế: skill không dùng filter; Markdown đầu vào có khối raw (`{=typst}`, `{=openxml}`, `{=latex}`) thì hỏi trước, có ảnh từ URL thì dừng hẳn.

## Chi tiết

- Hành vi và từng trường hợp lỗi: [specs.md](specs.md).
- Cấu trúc file, lệnh cho từng chiều, script và điểm chưa chắc chắn: [design.md](design.md).
- Các phần việc và cách kiểm: [tasks.md](tasks.md).
- Kết quả tìm skill có sẵn: báo cáo research mục R1–R2 (5 repo đã duyệt, 8 truy vấn skills.sh, đọc ngày 2026-12-21).
