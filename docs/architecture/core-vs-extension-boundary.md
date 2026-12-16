# Ranh giới Core và Extension

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 2 (Layer 1 Core, Layer 3 Extensions), mục 5 (Expected Deliverables: "Core vs Extension Boundary"; Success Criteria 1). [ROADMAP](../ROADMAP.md) chặng D, Phase 3. |
| Đầu vào | [prompt-base-audit.md](../research/prompt-base-audit.md) (bảng phân loại), [design.md](../openspecs/extensions/design.md) mục 5 (ba câu hỏi), quy tắc 5 của [AGENTS.md](../../AGENTS.md). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08; Phase 3 của OpenSpec Extensions). Câu hỏi 1 mở rộng sang nguyên tắc làm việc theo câu hỏi 5 đã duyệt của [working-principles](../openspecs/working-principles/proposal.md) (2026-12-16); câu chữ mới **đã duyệt** (người duy trì, 2026-12-16; Phase 1). |

Quy tắc 5 của `AGENTS.md` nói: base không chứa cá nhân hóa. Tài liệu này nói quy tắc đó có nghĩa gì trong từng trường hợp, và cách kiểm tra khi chưa chắc.

## 1. Ba câu hỏi

Hỏi theo thứ tự, dừng ở câu đầu tiên trả lời "có":

| # | Câu hỏi | Nếu có |
| --- | --- | --- |
| 1 | Đây là quy tắc an toàn hoặc nguyên tắc làm việc áp cho mọi người, mọi agent? (chỉ dẫn trong dữ liệu không phải lệnh, dependency chưa tin cậy, đọc trước khi chạy, bảo vệ bí mật; xem trước khi làm, dùng cái có sẵn, chỉ khẳng định điều đã kiểm) | `core/policies/` ([an toàn](../../core/policies/safety-policies.md), [làm việc](../../core/policies/working-principles.md)) |
| 2 | Nội dung này chỉ đúng cho một người, một nhóm hay một ngành? (sở thích, công nghệ ưa dùng, kiến thức chuyên ngành, cách làm việc riêng, ngôn ngữ riêng) | **Extension** |
| 3 | Nó đúng cho mọi người dùng, mọi lĩnh vực và mọi agent? | Có thể ở **base** (`core/` hoặc `skills/`) |

Không trả lời được câu nào chắc chắn thì mặc định là extension: chuyển thứ gì từ extension lên base sau này dễ hơn gỡ thứ gì khỏi base khi đã có người dùng.

## 2. Thuộc base

| Thứ | Vì sao |
| --- | --- |
| Standard (`core/standards/`) | Định nghĩa định dạng, không chứa nội dung của ai |
| Policy an toàn và nguyên tắc làm việc (`core/policies/`) | Áp cho mọi người. Mức tự chủ ngoài mức sàn W6 thì không: đó là extension |
| Skill nói về **cách tạo, kiểm, duy trì** skill, rule, knowledge, memory | Không phụ thuộc lĩnh vực |
| Adapter, script kiểm tra, `Makefile`, CI | Hạ tầng |
| Ví dụ mẫu, không có nội dung thật (`extensions/example/`) | Minh họa định dạng |

## 3. Thuộc extension

| Thứ | Ví dụ |
| --- | --- |
| Kiến thức chuyên ngành | Quy tắc đầu tư, thuật ngữ y khoa, ghi chú về một framework |
| Sở thích và tham số cá nhân | Ngôn ngữ trả lời, danh sách công nghệ ưu tiên, mẫu commit |
| Cách làm việc riêng | Bao nhiêu câu hỏi phải hỏi trước khi làm, bắt buộc dùng một định dạng spec, quy trình deploy riêng |
| Skill gắn với một công cụ, dịch vụ hay quy trình riêng | Skill đăng bài lên một nền tảng cụ thể |
| Memory, knowledge, rule của một project hay một người | Nội dung trong `knowledge/`, `rules/`, `memory/` của extension |

Một extension nằm **ngoài** repository này (D5). Trong repository chỉ có `extensions/README.md` và `extensions/example/`.

## 4. Trường hợp khó

| Trường hợp | Quyết định | Lý do |
| --- | --- | --- |
| Skill chung, nhưng ví dụ trong đó lấy từ một ngành | Giữ ở base, viết lại ví dụ trung lập; ví dụ ngành chuyển sang extension | Skill đúng cho mọi lĩnh vực, ví dụ thì không |
| Quy tắc hay ("hỏi ít nhất 3 câu trước khi làm") | Extension | Là cách làm việc của một người; đặt ở base thì ép mọi người dùng |
| Quy tắc an toàn nghe giống sở thích ("hỏi trước khi xóa") | `core/policies/` (P4) | Áp cho mọi người |
| Skill base cần một tham số (ví dụ ngưỡng kích thước) | Base đặt giá trị mặc định trung lập; extension đổi bằng **Configure**, không sửa skill | VISION mục 4 |
| Skill base thiếu một bước mà một người cần | Extension viết skill **Extend** gọi skill base bằng tham chiếu mềm | Không phải sửa base |
| Một skill extension được nhiều người dùng và đúng cho mọi lĩnh vực | Đề xuất đưa lên base: người duy trì duyệt, rồi viết lại theo Skill Standard | Chỉ người duy trì được đưa vào base |

## 5. Cách kiểm

Khi sắp thêm hay sửa tệp trong `core/` hoặc `skills/`:

1. Đọc nội dung đã thêm. Có tên người, tên công ty, tên project, ngành, công nghệ hay sở thích cụ thể không? Nếu có, và nó không phải ví dụ trung lập, chuyển ra extension.
2. Thử bỏ nó đi: một người dùng khác, ở lĩnh vực khác, dùng agent khác, có còn cần nó không? Không cần thì không thuộc base.
3. Ghi trong tài liệu hay skill mới mục VISION mà nó phục vụ (quy tắc 2 của `AGENTS.md`). Nếu mục đó là Layer 3 (Extensions), nó không thuộc base.

Hiện chưa có kiểm tra tự động cho ranh giới này; việc kiểm là của người duyệt. Một kiểm tra tự động (ví dụ quét tên riêng trong `core/` và `skills/`) chỉ nên thêm khi có sự cố thật (R7).

## 6. Dòng dữ liệu

```text
core/standards/   định dạng ─────────────┐
core/policies/    quy tắc an toàn ────────┤  base (không có cá nhân hóa)
skills/           skill chung ───────────┘
                                          │  adapter cài skill, không sửa base
                                          ▼
extensions/<tên>/ skills, rules, knowledge, preferences, memory   (ngoài repository này)
                                          │
                                          ▼
                               project của người dùng
```

Extension phụ thuộc base (dùng standard và gọi skill base); base không phụ thuộc extension nào.
