# Hành vi mong đợi: `document-conversion`

Trạng thái: Người duy trì đồng ý các đề xuất (a)–(e), chọn phương án A cho ba câu hỏi mở và yêu cầu tạo skill (2026-12-22). Người duy trì duyệt Phase 1–3 và báo cáo research (2026-12-22). Eval và Phase 4 để sau.

Mỗi kịch bản có thể kiểm bằng một ca trong `cases.md` hoặc bằng test của script. Lệnh cụ thể cho từng chiều nằm ở [design.md](design.md#lệnh-cho-từng-chiều).

## Kịch bản: chuyển một file sang Markdown

**Khi:** người dùng đưa một file DOCX, PPTX, XLSX hoặc PDF có lớp chữ, và muốn có Markdown.
**Thì:**
- Agent chạy `check-tools.sh` cho chiều đó, rồi `inspect-input.py` trên file, trước mọi lệnh chuyển.
- Đầu ra được ghi vào một đường dẫn mới. File gốc không bị thay đổi (checksum trước và sau như nhau).
- Báo cáo cuối có: đường dẫn đầu ra, lệnh đã chạy, bằng chứng kiểm tra (lệnh và kết quả), và danh sách phần bị mất của chiều đó.

## Kịch bản: DOCX có comment và tracked changes

**Khi:** file DOCX có comment hoặc nội dung sửa chưa chấp nhận.
**Thì:** Markdown giữ cả nội dung chèn, nội dung xóa và comment (Pandoc với `--track-changes=all`). Báo cáo nói rõ đây là bản giữ thay đổi, không phải bản sạch. Chỉ khi người dùng yêu cầu bản sạch mới dùng `--track-changes=accept`.

## Kịch bản: PPTX có speaker notes

**Khi:** file PPTX có speaker notes.
**Thì:** mỗi slide thành một phần có heading riêng; notes nằm ngay dưới slide của nó. Báo cáo nói layout, theme và animation đã mất.

## Kịch bản: XLSX có công thức

**Khi:** workbook có ô chứa công thức.
**Thì:** mỗi sheet thành một heading và một bảng giá trị, kèm danh sách `ô: công thức`. Ô có công thức nhưng chưa có giá trị tính sẵn được đánh dấu là chưa có giá trị, không bị ghi thành rỗng hay 0.

## Kịch bản: Markdown sang DOCX hoặc PPTX

**Khi:** người dùng đưa file Markdown và muốn có DOCX hoặc PPTX, có thể kèm một file mẫu (reference doc).
**Thì:** đầu ra được tạo bằng Pandoc, dùng style của file mẫu nếu có. Agent chạy `inspect-input.py` trên cả file Markdown nguồn và file đầu ra, rồi so kết quả. Script này đọc file trực tiếp, không qua Pandoc.
- DOCX: số heading và số bảng phải bằng nhau.
- PPTX: mỗi heading ở cấp slide trở lên trong nguồn phải là tiêu đề của một slide, đúng thứ tự. Đầu ra chỉ được thêm một slide tiêu đề khi nguồn có metadata `title`.

## Kịch bản: Markdown sang XLSX

**Khi:** file Markdown có một hoặc nhiều bảng GFM.
**Thì:**
- Mỗi bảng thành một sheet, đặt tên theo heading gần nhất phía trên; bảng không có heading phía trên thì tên là `Table <số thứ tự>`.
- Ô dạng số thành số; ô bắt đầu bằng `=` thành công thức.
- Script đọc lại workbook vừa tạo và in số sheet, số dòng, số cột của từng sheet, cùng số ô công thức.
- Báo cáo nói các ô công thức chưa có giá trị tính sẵn cho tới khi file được mở bằng Excel hoặc LibreOffice.

## Kịch bản: XLSX → Markdown → XLSX

**Khi:** người dùng chuyển một workbook sang Markdown, sửa, rồi chuyển ngược lại.
**Thì:** báo cáo của cả hai chiều nói rõ giới hạn: chiều ngược lại chỉ đọc bảng. Hai mục `Formulas` và `Merged` không được đọc lại, nên công thức chỉ còn nếu người dùng ghi `=...` vào ô, và ô gộp không được khôi phục.

## Kịch bản: Markdown sang PDF

**Khi:** người dùng muốn có PDF từ Markdown tiếng Việt.
**Thì:** PDF được tạo bằng Pandoc với Typst, dùng một font có dấu tiếng Việt. Agent kiểm đầu ra:
- `pdftotext` của PDF chứa nguyên một câu kiểm, so sau khi bỏ mọi khoảng trắng ở cả hai bên. Câu kiểm là dòng văn bản dài nhất có ký tự ngoài ASCII trong nguồn; nếu nguồn không có ký tự nào như vậy thì là dòng văn bản đầu tiên dài từ 20 ký tự.
- `pdffonts` cho thấy font đã được nhúng.

## Kịch bản: PDF sang Markdown

**Khi:** PDF có lớp chữ.
**Thì:** agent lấy chữ theo từng trang bằng `pdftotext`, dựng heading, danh sách và bảng, rồi đối chiếu từng trang. Báo cáo liệt kê ba nhóm trang: đã đối chiếu; chưa kiểm được (ví dụ bố cục nhiều cột); ít chữ (trang bìa, trang trắng, trang chỉ có hình), mà `inspect-input.py` đã báo và có thể cần xem bản gốc.

## Kịch bản lỗi: thiếu công cụ hoặc phiên bản quá cũ

**Khi:** `check-tools.sh` báo thiếu một công cụ, hoặc Pandoc cũ hơn 3.8.3 trong khi chiều cần đọc PPTX.
**Thì:** agent báo tên công cụ, phiên bản cần có và phiên bản tìm thấy, rồi dừng chiều đó. Agent không cài, không đổi sang công cụ khác, và không làm tay thay công cụ. Ngoại lệ duy nhất: XLSX → Markdown được dùng Pandoc thay cho script, nếu người dùng đồng ý mất công thức.

## Kịch bản lỗi: file đầu vào có macro hoặc link ngoài

**Khi:** `inspect-input.py` thấy `vbaProject.bin` hoặc một quan hệ `TargetMode="External"`.
**Thì:** agent nêu điều tìm thấy (tên phần trong file, đích của link) và hỏi người dùng trước khi chuyển. Agent không chạy macro và không mở link.

## Kịch bản lỗi: file được mã hóa hoặc có mật khẩu

**Khi:** `inspect-input.py` báo file Office được mã hóa (định dạng OLE thay vì ZIP) hoặc PDF được mã hóa.
**Thì:** agent dừng và nói người dùng cần gỡ mật khẩu bằng chương trình của họ, rồi đưa lại bản không mã hóa. Skill không nhận, không lưu và không đoán mật khẩu.

## Kịch bản lỗi: file đầu vào không có, không đọc được hoặc bị hỏng

**Khi:** đường dẫn không tồn tại, không có quyền đọc, hoặc ZIP, XML hay PDF bị hỏng.
**Thì:** `inspect-input.py` thoát với mã riêng cho lỗi này và in lý do. Agent báo lại lý do và dừng.

## Kịch bản lỗi: file nén bất thường

**Khi:** file Office vượt giới hạn giải nén (số phần, dung lượng sau giải nén hoặc tỷ lệ nén; xem [design.md](design.md#giới-hạn-của-inspect-inputpy)), hoặc có đường dẫn đi ra ngoài thư mục (`..`, đường dẫn tuyệt đối).
**Thì:** `inspect-input.py` thoát với mã khác 0 và in lý do. Agent báo lại lý do và dừng; không chuyển file.

## Kịch bản lỗi: PDF không có lớp chữ

**Khi:** `inspect-input.py` báo không trang nào lấy được chữ (PDF scan).
**Thì:** agent nói rõ file cần OCR, và OCR không thuộc skill này. Agent không gửi trang hay ảnh ra dịch vụ ngoài, và không tự đoán nội dung trang. PDF chỉ có vài trang ít chữ không thuộc kịch bản này; nó đi theo kịch bản "PDF sang Markdown".

## Kịch bản lỗi: Markdown nguồn có ảnh từ URL

**Khi:** Markdown có ảnh trỏ tới một URL.
**Thì:** agent liệt kê từng ảnh kèm số dòng và dừng. Người dùng phải tải ảnh về máy, sửa đường dẫn, rồi chạy lại. Pandoc không được chạy trên file này, vì nó sẽ tự tải ảnh qua mạng.

## Kịch bản lỗi: Markdown nguồn có ảnh ngoài thư mục hoặc khối raw

**Khi:** Markdown có ảnh nằm ngoài thư mục làm việc, hoặc khối raw `{=typst}`, `{=openxml}`, `{=latex}`, `{=html}`.
**Thì:** agent liệt kê từng mục kèm số dòng và hỏi trước khi chuyển.

## Kịch bản lỗi: thiếu font tiếng Việt khi tạo PDF

**Khi:** câu kiểm không có nguyên trong `pdftotext` của PDF đầu ra, hoặc Typst cảnh báo không tìm thấy font.
**Thì:** agent báo PDF chưa đạt, nêu font cần có, và không báo là đã xong.

## Kịch bản lỗi: bảng Markdown không hợp lệ khi tạo XLSX

**Khi:** một bảng có số cột không đều giữa các dòng, hoặc file không có bảng nào.
**Thì:** `xlsx-convert.py` thoát với mã khác 0, in số dòng trong Markdown và lý do, và không tạo file đầu ra dở dang.

## Kịch bản lỗi: đầu ra đã tồn tại

**Khi:** đường dẫn đầu ra đã có file.
**Thì:** ở bước đầu, trước mọi lệnh chuyển, agent kiểm đường dẫn đầu ra (và thư mục ảnh khi chuyển DOCX sang Markdown). Nếu đã có, agent hỏi trước khi ghi đè hoặc đề xuất tên khác. Pandoc và `pdftotext` tự ghi đè không hỏi, nên bước kiểm này của agent là chốt chặn duy nhất cho các chiều đó. Riêng `xlsx-convert.py` còn tự từ chối ghi đè nếu không có cờ `--force`.

## Kịch bản lỗi: script thiếu hoặc chạy hỏng

**Khi:** một script không có, hoặc thoát với lỗi không nằm trong danh sách mã lỗi đã định.
**Thì:** agent báo lệnh và kết quả rồi dừng; không tự làm lại các bước của script bằng tay.

## Kịch bản không kích hoạt

**Khi:** người dùng muốn viết hoặc trình bày nội dung (ví dụ "soạn báo cáo quý dạng Word cho sếp"), sửa tracked changes, điền form PDF, OCR một bản scan, hay đọc định dạng cũ `.doc`, `.ppt`, `.xls`.
**Thì:** skill này không được chọn, hoặc nếu đã được chọn thì nói việc đó nằm ngoài phạm vi và nêu skill phù hợp hơn nếu có.

## Quy tắc

- Không có lệnh nào trong skill dùng mạng. Mọi chiều chạy được offline khi công cụ đã có trên máy.
- Không ghi vào file gốc. Không ghi ra ngoài thư mục đầu ra mà người dùng đã đồng ý.
- Không cài, nâng cấp hay tải công cụ khi chưa được người dùng cho phép trong lượt đó.
- Không báo là đã xong khi chưa có bằng chứng kiểm tra đầu ra.
