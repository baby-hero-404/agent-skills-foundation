# Hướng dẫn lập báo cáo Project Foundation

Hướng dẫn này phục vụ [VISION](../VISION.md) mục 2 (Layer 4: Project Context), mục 5 (Success Criteria 2: một project mới dùng foundation để hiểu và quản lý knowledge nhất quán) và mục 6 (vòng đời, cổng kiểm định). Khung, lý do và cách đối chiếu với các skill hiện có nằm ở ghi chú nghiên cứu [project-foundation.md](../research/notes/project-foundation.md). Hướng dẫn này giữ cách lập, các mức xếp loại và mẫu báo cáo; đây là nguồn chính thức của các mức.

Trạng thái: **chờ duyệt**. Người duy trì quyết định chuyển mẫu sang đây (2026-12-10); các đề xuất ở mục 12 của ghi chú vẫn chờ duyệt.

## Khi nào dùng

- Trước khi bắt đầu triển khai một dự án, kể cả khi chưa có repository.
- Khi rà và củng cố nền của một dự án đã có.

Báo cáo không thay `repository-lifecycle` (skill chỉ đọc ở base, chưa viết). Nếu skill đó đã chạy trên repository, mục 7 của báo cáo trích kết quả cấp và cổng của nó, không đối chiếu lại.

## Cách lập

1. **Đi theo quy trình** ở [mục 4 của ghi chú](../research/notes/project-foundation.md#4-quy-trình-lập-báo-cáo): discovery, gap analysis, research, decision & design, engineering foundation, AI agent foundation, readiness. Quy trình lặp: thiếu gì thì quay lại bước đó.
2. **Dùng skill có sẵn** cho từng câu hỏi, theo bảng ở [mục 3 của ghi chú](../research/notes/project-foundation.md#3-bảy-câu-hỏi-báo-cáo-phải-trả-lời). Báo cáo gom kết quả của các skill, không làm lại việc của chúng.
3. **Dùng lại tài liệu đã có.** Trỏ tới nguồn chính thức (ví dụ `docs/project-context.md` do `project-bootstrap` tạo), không chép nội dung vào báo cáo.
4. **Mỗi nhận định có nguồn.** Ghi tệp và dòng, lệnh đã chạy, hoặc tài liệu người dùng đưa. Tách fact, assumption và decision.
5. **Xếp mức** theo phần [Các mức xếp loại](#các-mức-xếp-loại): hạng mục nền tảng, chủ đề nghiên cứu, cổng và kết luận.
6. **Mục không áp dụng** thì ghi một dòng lý do, không bỏ trống.
7. **Không lấy điểm trung bình** để bỏ qua một blocker nghiêm trọng. Báo cáo phải nêu việc tiếp theo, không chỉ liệt kê thiếu sót.

Báo cáo lưu ở đâu trong dự án đích còn là câu hỏi mở (câu hỏi 2 ở [mục 13 của ghi chú](../research/notes/project-foundation.md#13-câu-hỏi-mở)).

## Các mức xếp loại

### Hạng mục nền tảng (mục 4 của báo cáo)

Danh mục hạng mục theo nhóm nằm ở [mục 5 của ghi chú](../research/notes/project-foundation.md#5-danh-mục-nền-tảng). Mỗi hạng mục xếp một mức, theo quy mô, độ phức tạp và rủi ro của dự án:

| Mức | Ý nghĩa | Cần ghi |
| --- | --- | --- |
| `REQUIRED` | Phải có trước khi triển khai phạm vi đã chọn. Thiếu là blocker | Đã có ở đâu, hoặc việc cần làm |
| `RECOMMENDED` | Nên có. Thiếu không chặn triển khai, nhưng là một rủi ro | Rủi ro nếu thiếu |
| `DEFERRED` | Cần, nhưng để sau mà không gây rủi ro cho phạm vi hiện tại | Lý do, và khi nào xét lại |
| `NOT_APPLICABLE` | Không áp dụng cho dự án này | Lý do |

Ví dụ: một script cá nhân có thể xếp CI/CD, ADR và observability là `NOT_APPLICABLE` hay `DEFERRED`; một hệ thống production phải xét kỹ security, testing, vận hành và khả năng phục hồi.

### Chủ đề nghiên cứu (mục 3 của báo cáo)

| Mức | Ý nghĩa |
| --- | --- |
| `MUST_RESEARCH` | Phải làm rõ trước quyết định hay implementation liên quan |
| `SHOULD_RESEARCH` | Nên nghiên cứu để nâng chất lượng |
| `CAN_DEFER` | Để sau được mà không gây rủi ro đáng kể |
| `UNKNOWN` | Chưa đủ thông tin để xếp mức; cần hỏi thêm |

Mỗi chủ đề ghi: câu hỏi cần trả lời, lý do, nguồn bằng chứng, kết luận, mức tin cậy, quyết định bị ảnh hưởng. Không biến giả định chưa kiểm thành quy tắc bắt buộc.

### Cổng (mục 7 của báo cáo)

Dùng bốn cổng trước implementation của VISION mục 6, mỗi cổng đánh giá độc lập. Cổng Delivery thuộc giai đoạn sau, không xét ở đây.

| Cổng | Đạt khi |
| --- | --- |
| Definition | Bài toán, mục tiêu, phạm vi, tiêu chí thành công rõ; mọi chủ đề `MUST_RESEARCH` đã có kết luận; có acceptance criteria |
| Design | Kiến trúc, contract và quyết định cần thiết đã xác định; quyết định quan trọng có ADR khi cần |
| Engineering | Môi trường tái lập được; build, lint, test chạy được; không có credentials trong repository |
| AI Agent | Agent qua phần kiểm hiểu dự án ([mục 9 của ghi chú](../research/notes/project-foundation.md#9-kiểm-agent-đã-hiểu-dự-án-chưa)) cho phạm vi sắp làm; tìm được nguồn chính thức; tuân thủ rules |

### Kết luận (đầu báo cáo)

| Kết luận | Ý nghĩa |
| --- | --- |
| `READY` | Mọi cổng đạt, và mọi hạng mục `REQUIRED` đã có, cho phạm vi triển khai đã xác định |
| `CONDITIONAL` | Triển khai được một phần. Ghi rõ phần nào, với điều kiện và rủi ro gì |
| `BLOCKED` | Thiếu kiến thức, quyết định hay điều kiện quan trọng; chưa triển khai phần phụ thuộc vào chúng |

Research, prototype và spike vẫn làm được để gỡ blocker, nhưng không được coi là implementation production đạt chuẩn.

## Mẫu

```markdown
# Project Foundation Report: <tên dự án>

| | |
| --- | --- |
| Ngày, commit | <YYYY-MM-DD>, <commit> (hoặc "chưa có repository") |
| Quy mô và rủi ro | <ví dụ: công cụ cá nhân / sản phẩm nội bộ / hệ thống production> |
| Kết luận | READY / CONDITIONAL / BLOCKED cho phạm vi: <phạm vi> |

## 1. Đang xây gì và vì sao
Mục tiêu, bài toán, người dùng, phạm vi, non-goals, tiêu chí thành công. Nguồn của từng ý.

## 2. Đã biết và chưa biết
| Nhận định | Loại (fact / assumption / decision) | Nguồn |

## 3. Cần nghiên cứu
| Chủ đề | Câu hỏi | Mức | Quyết định bị ảnh hưởng | Kết luận, độ tin cậy |

## 4. Nền tảng và quy tắc
| Nhóm | Hạng mục | Mức (REQUIRED / RECOMMENDED / DEFERRED / NOT_APPLICABLE) | Lý do | Đã có ở đâu |
Quy tắc quan trọng theo Rule Standard.

## 5. Agent nạp kiến thức thế nào
Nguồn chính thức, project context, knowledge store, memory, cách cập nhật khi mã đổi.

## 6. Kiểm chất lượng
Lệnh build, lint, test; quality gate; Definition of Done.

## 7. Sẵn sàng triển khai
| Cổng | Đạt / chưa | Bằng chứng | Blocker |
Kết quả kiểm agent hiểu dự án: tình huống và kết quả.
Phạm vi được phép triển khai. Việc tiếp theo, theo thứ tự ưu tiên.
```
