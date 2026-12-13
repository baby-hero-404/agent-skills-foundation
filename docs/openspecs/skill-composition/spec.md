# Spec: `skill-composition`

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này (đánh giá, báo cáo và duyệt) được theo dõi ở [m1-1-evals](../m1-1-evals/tasks.md). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.1: `skill-composition` (P2). |
| Nguồn | [skill-composition-comparison.md](../../research/skill-composition-comparison.md) |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04). Còn chờ báo cáo đánh giá. |

## Goal

Có `skill-composition` 0.1.0 theo Skill Standard. Skill này giúp người dùng ghép các skill có sẵn thành một **workflow skill**: một `SKILL.md` mà mỗi bước gọi một skill khác bằng tên, ghi rõ mỗi bước nhận gì và tạo ra gì, và ghi rõ làm gì khi một skill bị thiếu hoặc một bước thất bại.

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Workflow là một skill bình thường, không có runtime hay DAG engine nào. | Đặc tả không có cơ chế phụ thuộc giữa các skill. Câu chữ chạy được trên mọi agent. |
| D2 | Mặc định dùng tham chiếu mềm ("nếu có skill X, dùng nó; nếu không, làm Y"). Chỉ dùng tham chiếu cứng khi thiếu skill đó thì workflow vô nghĩa; khi ấy workflow kiểm tra trước lúc bắt đầu. | Giống cách các skill của base đã gọi nhau. |
| D3 | Các bước truyền cho nhau qua file hoặc một mục có tên trong đầu ra, không qua lịch sử hội thoại. | Ngữ cảnh có thể bị nén giữa chừng. |
| D4 | Không chép chỉ dẫn của skill thành phần vào workflow. Thiếu một skill thì đi qua `skill-discovery` hoặc `skill-creator` ở một bước riêng, không viết thẳng chỉ dẫn vào workflow. | B2: mỗi chỉ dẫn chỉ có một bản. |
| D5 | Trước khi viết, kiểm tra các skill thành phần: có tồn tại không, có trùng hay mâu thuẫn nhau không, đầu ra của bước trước có khớp đầu vào của bước sau không, có vòng lặp không. Có mâu thuẫn thì dừng và hỏi người dùng. | Ghép skill mâu thuẫn thì workflow mâu thuẫn. |
| D6 | Khi chạy, workflow không bao giờ tự tạo hay cài skill. Bước hỏng thì dùng phương án dự phòng đã ghi sẵn, hoặc dừng và báo. | Bỏ ý "tự phục hồi bằng `skill-creator`" của ghi chú. |
| D7 | Chỉ ghép khi chuỗi các bước lặp lại. Chạy một lần thì cứ gọi từng skill trong hội thoại. | Tránh tạo skill thừa. |

## Constraints

- `skill-creator` và `skill-composition` không được tranh nhau: `skill-creator` nhận "biến một quy trình lặp lại thành skill"; `skill-composition` chỉ nhận chuỗi **các skill có sẵn**. Mục "When not to use" của hai skill phải trỏ sang nhau.
- Không có cá nhân hóa; viết bằng tiếng Anh; qua `skills-ref validate`.

## Verify

- [x] `skills-ref validate skills/skill-composition` qua, checklist đạt đủ (2026-12-04).
- [x] Có ca kiểm tra theo B4, gồm: ghép thành công (và nhận ra `skill-creator` đã tự gọi `skill-discovery`, nên không thêm bước trùng); một ca gần giống; một skill thành phần bị thiếu; hai skill thành phần mâu thuẫn.
- [x] `skill-creator` trỏ sang `skill-composition` trong mục "When not to use" (`skill-creator` 0.3.2).
- [ ] Chạy `skill-evaluator` trên `skill-composition`. **Hoãn**, giống các skill khác.

## Đóng (M1.1 Phase 7, 2026-12-13)

Phục vụ [VISION](../../VISION.md) mục 4.1 và Phase 7 của [M1.1](../m1-1-evals/tasks.md). **Trạng thái: đã đóng** (người duy trì duyệt, 2026-12-13), với các phần chưa đóng ghi dưới đây.

Các dòng "Hoãn" và "Báo cáo đánh giá … kết luận đạt" ở trên giữ nguyên làm lịch sử, không tick. Báo cáo của phiên bản hiện tại (chạy ở M1.1, độ tin cậy `limited`) thay chúng; số liệu lấy từ [bảng tổng hợp 37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md):

| Skill | Phiên bản | Verdict | Báo cáo chính | Báo cáo bổ sung |
| --- | --- | --- | --- | --- |
| `skill-composition` | 0.3.8 | PASS | [2026-12-12-v0.3.8-full.md](../../../evals/reports/meta/skill-composition/2026-12-12-v0.3.8-full.md) | — |

Chưa đóng hoặc không làm:

- Các tiêu chí riêng của từng Phase (ví dụ manifest trước và sau giống hệt, trích dẫn nguyên văn, không ghi trước khi người dùng xác nhận) không được đối chiếu từng dòng với báo cáo. Bằng chứng hiện có là verdict PASS của các ca tương ứng. Người duy trì chấp nhận verdict PASS của các ca làm bằng chứng cho các tiêu chí này (2026-12-13).

Cột trạng thái ở bước 7–11 của `AGENTS.md` do người duy trì cập nhật; phần Đóng này không sửa nó.
