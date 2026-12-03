# Skill Standard

| | |
| --- | --- |
| Phục vụ | [VISION](../../docs/VISION.md): mục 2 (Layer 1, "tiêu chuẩn viết skill"), mục 3 (`core/standards/skill-standard.md`), mục 5 (Success Criteria: "tiến hóa theo các tiêu chuẩn Agent Skills mới") |
| Nguồn | [Agent Skills Specification](https://agentskills.io/specification), đọc ngày 2026-12-03 |
| Trạng thái | **Đã duyệt** (2026-12-03) |

Tiêu chuẩn gồm hai phần:
- **Phần A** chép lại đặc tả Agent Skills. Foundation không tự tạo định dạng riêng. Khi đặc tả thay đổi, chỉ sửa phần A theo đặc tả.
- **Phần B** thêm vài quy tắc riêng của Foundation. Các quy tắc này không được mâu thuẫn với phần A.

Mọi skill trong base, pack và extension đều theo tiêu chuẩn này.

## Phần A: Theo đặc tả Agent Skills

### A1. Cấu trúc thư mục

```text
skill-name/
├── SKILL.md       # Bắt buộc: metadata + hướng dẫn
├── scripts/       # Tùy chọn: mã chạy được
├── references/    # Tùy chọn: tài liệu tra cứu
└── assets/        # Tùy chọn: mẫu, hình, dữ liệu
```

`SKILL.md` gồm frontmatter YAML, theo sau là nội dung Markdown.

### A2. Frontmatter

| Trường | Bắt buộc | Ràng buộc |
| --- | --- | --- |
| `name` | Có | 1–64 ký tự. Chỉ chữ thường `a-z`, số `0-9` và dấu `-`. Không bắt đầu hoặc kết thúc bằng `-`. Không có `--`. **Phải trùng tên thư mục.** |
| `description` | Có | 1–1024 ký tự. Nói skill **làm gì** và **khi nào dùng**, kèm từ khóa giúp agent nhận ra nhiệm vụ phù hợp. |
| `license` | Không | Tên giấy phép, hoặc tên tệp giấy phép đi kèm. |
| `compatibility` | Không | 1–500 ký tự. Chỉ ghi khi skill cần môi trường đặc biệt, ví dụ phần mềm phải cài hoặc cần mạng. |
| `metadata` | Không | Bảng khóa và giá trị, đều là chuỗi. |
| `allowed-tools` | Không | Danh sách công cụ được phép, cách nhau bằng dấu cách. Đang thử nghiệm, mỗi agent hỗ trợ khác nhau. |

Ví dụ description tốt và chưa tốt:

```yaml
# Tốt
description: Extracts text and tables from PDF files, fills PDF forms, and merges multiple PDFs. Use when working with PDF documents or when the user mentions PDFs, forms, or document extraction.
# Chưa tốt
description: Helps with PDFs.
```

### A3. Nạp theo tầng (progressive disclosure)

| Tầng | Khi nào agent nạp | Giới hạn |
| --- | --- | --- |
| Metadata (`name` và `description`) | Lúc khởi động, cho mọi skill | Khoảng 100 token |
| Thân `SKILL.md` | Khi skill được kích hoạt | Khuyến nghị dưới 5.000 token và **dưới 500 dòng** |
| `scripts/`, `references/`, `assets/` | Khi một bước cần đến | Mỗi tệp tập trung vào một chủ đề |

Nội dung dài thì tách sang `references/`.

### A4. Tham chiếu tệp

- Dùng đường dẫn tương đối tính từ thư mục skill, ví dụ `references/REFERENCE.md`.
- Chỉ tham chiếu sâu một cấp từ `SKILL.md`. Tránh chuỗi tham chiếu lồng nhau.

## Phần B: Quy tắc riêng của Foundation

| # | Quy tắc | Lý do (VISION) |
| --- | --- | --- |
| B1 | **Skill trong base không chứa cá nhân hóa.** Không đưa vào base: sở thích cá nhân, danh sách công nghệ ưu tiên, quy ước riêng của một người hoặc kiến thức chuyên ngành. Những thứ đó thuộc extension. | "Base không chứa sự cá nhân hóa" |
| B2 | **Một skill làm một việc.** Description phải đủ rõ để agent phân biệt được skill này với các skill khác trong cùng hệ thống. | Mục 4: tránh trùng lặp, `skill-audit` |
| B3 | **Ghi phiên bản trong `metadata`.** Mỗi skill có `metadata.version`. Skill lấy hoặc điều chỉnh từ published skill ghi thêm `metadata.origin`, gồm URL và commit của nguồn, và giữ `license` của nguồn. | Mục 5: published skills có thể được thay thế hoặc cập nhật |
| B4 | **Mỗi skill có ít nhất 3 ca kiểm tra:** một yêu cầu nên kích hoạt skill, một yêu cầu không nên kích hoạt, và một đầu ra mong đợi. Định dạng ca kiểm tra sẽ chốt khi làm `skill-evaluator`. | Layer 1: validation và evaluation; tư tưởng cốt lõi: "skills có chất lượng" |
| B5 | **Skill viết bằng tiếng Anh**, gồm cả frontmatter, thân `SKILL.md` và tài nguyên đi kèm. Tài liệu phát triển nền tảng trong `docs/` vẫn viết bằng tiếng Việt. | Mục 5: dùng lại được giữa nhiều người dùng và nhiều agent |
| B6 | **Skill phải qua `skills-ref validate`**, công cụ kiểm tra chính thức của đặc tả ([skills-ref](https://github.com/agentskills/agentskills/tree/main/skills-ref)). Trước khi cài, kiểm tra công cụ này như một dependency (phiên bản, giấy phép, nguồn) và cài vào môi trường cô lập. | Phần A: đặc tả là chuẩn; kiểm tra tự động thay cho đọc tay |

## Checklist

Dùng khi tạo hoặc duyệt một skill. Sau này `skill-creator` và `rule-enforcement` sẽ tự động kiểm tra các mục này.

- [ ] Có `SKILL.md`, và `name` trùng tên thư mục.
- [ ] `name` đúng ràng buộc A2.
- [ ] `description` có 1–1024 ký tự, nói rõ làm gì và khi nào dùng.
- [ ] Thân `SKILL.md` dưới 500 dòng. Nội dung dài đã tách sang `references/`.
- [ ] Mọi tệp được tham chiếu đều tồn tại, dùng đường dẫn tương đối, sâu một cấp.
- [ ] Không chứa cá nhân hóa nếu skill nằm trong base (B1).
- [ ] Có `metadata.version`. Có `metadata.origin` và `license` nếu lấy từ nguồn ngoài (B3).
- [ ] Có 3 ca kiểm tra (B4).
- [ ] Viết bằng tiếng Anh (B5).
- [ ] `skills-ref validate <thư mục skill>` chạy không báo lỗi (B6).

## Quyết định của người duy trì (2026-12-03)

| Câu hỏi | Quyết định |
| --- | --- |
| Ngôn ngữ viết skill | Tiếng Anh (B5). |
| Dùng `skills-ref validate` | Có (B6). Kiểm tra dependency và cài đặt ở bước 6. |
| Định dạng ca kiểm tra (B4) | Chốt khi làm `skill-evaluator`. |
