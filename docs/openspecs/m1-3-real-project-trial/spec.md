# Spec: M1.3 — Thử Foundation trên một project thật

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 6 (bảy giai đoạn và cổng kiểm định), mục 5 (Success Criteria 2). [ROADMAP](../../ROADMAP.md) chặng E, mục 3; cổng M1, việc 1 và 2. |
| Quy mô | Small |
| Trạng thái | **Chờ duyệt** (người duy trì cho bắt đầu sau khi duyệt M1.2, 2026-12-13; câu hỏi 1 còn mở) |
| Ngày lập | 2026-12-10, theo yêu cầu của người duy trì |
| Điều kiện bắt đầu | [M1.2](../m1-2-example-trial/spec.md) xong và được duyệt |
| Nguồn | Phase 1, 4, 5 của [examples-and-trial](../examples-and-trial/tasks.md); nhật ký [đợt 1](../../research/trials/2026-12-08-trial.md) |

## Goal

Dùng Foundation trong một project thật, ngoài repository này, đi qua **ít nhất giai đoạn 1–4** của vòng đời (VISION mục 6), và chứng minh người duy trì làm được bằng tài liệu trong repo, không cần ai chỉ. Kết quả là bằng chứng cho cổng M1 (việc 1 và 2) và danh sách vướng mắc có đích.

Project thử nghiệm đã chọn, chưa có mã, và Foundation đã được cài bằng Antigravity (nhật ký đợt 1). Thông tin về project **không** thuộc tài liệu của Foundation.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | **Ẩn danh trước khi lưu.** Nhật ký không có tên, đường dẫn hay nội dung chuyên ngành của project. Người duy trì đọc và xác nhận trước khi commit. | Quyết định D1 của examples-and-trial; `AGENTS.md`, quy tắc 5. |
| D2 | **Người duy trì chạy agent trong project**; agent của repository này chuẩn bị, ghi nhật ký theo lời báo lại, phân loại vướng mắc. | Cùng cách làm của đợt 1. |
| D3 | Mỗi vướng mắc ghi **nghi nguyên nhân**: lỗi của skill (với verdict M1.1 của skill đó), lỗi của luồng, giới hạn của agent, hoặc chưa rõ; và có đích: mục "Mở lại" của [M1.1](../m1-1-evals/tasks.md) (lỗi skill), sửa standard hoặc tài liệu, hoặc lý do không xử lý. | Phản hồi đi vào `skill-improvement`, không rơi. |
| D4 | Với project chưa có mã, bắt đầu bằng Vision, Problem và nền repository. `project-bootstrap` → `project-analysis` chỉ chạy khi đã có mã. | Roadmap chặng E, mục 3. |
| D5 | Giai đoạn 3–4: dùng `memory-management`, `knowledge-management` để ghi quyết định và bài học; `rule-discovery` khi đã đủ bằng chứng. Nếu skill `repository-lifecycle` đã có thì chạy nó trên project và ghi kết quả; chưa có thì không chặn. | Đúng tinh thần "đi từng giai đoạn, ghi chỗ không đủ dùng". |
| D6 | Phải **thử cả 3 agent**? Không bắt buộc ở bước này: cổng M1 việc 1 (cài trên từng agent) được kiểm riêng ở [M1.4](../m1-4-newcomer-guide/spec.md), từ môi trường sạch. | Tránh lặp; M1.3 tập trung vào dùng, M1.4 tập trung vào cài. |

## Câu hỏi cho người duy trì

1. Project đã đi tới giai đoạn nào (nhật ký đợt 1 ghi "chờ chạy giai đoạn 1–2")? Spec này giữ nguyên các giai đoạn 1–2 chưa làm của đợt 1.

   **Trả lời (2026-12-13, người duy trì chỉ ra project; trạng thái dưới đây do agent đọc thư mục, chờ người duy trì xác nhận):** project nằm trong một repository riêng, ngoài repository này. Đã có một tệp Vision, vài tài liệu nghiên cứu, hai OpenSpec nhỏ và hướng dẫn dùng ba agent; hai commit; chưa có mã; chưa có `AGENTS.md`, `CLAUDE.md` hay `docs/project-context.md`. Đã cài 20 skill base bằng symlink (chưa cài pack). Theo D4: bắt đầu từ Vision, Problem và nền repository; `project-bootstrap` và `project-analysis` chưa chạy vì chưa có mã. Tên, đường dẫn và nội dung của project không được ghi vào tài liệu của Foundation (D1).

## Verify

- [ ] Giai đoạn 1–2 xong, nhật ký đủ (từ examples-and-trial Phase 1).
- [ ] Giai đoạn 3–4 xong, nhật ký đủ (từ examples-and-trial Phase 4).
- [ ] Cổng của từng giai đoạn trong VISION mục 6 (Definition, Design, Engineering, AI Agent) được đánh giá có/chưa kèm lý do.
- [ ] Mọi vướng mắc có đích hoặc lý do không xử lý (D3); lỗi skill đã vào mục "Mở lại" của M1.1 và, nếu đã sửa, skill đó đã chạy lại eval.
- [ ] Người duy trì xác nhận ẩn danh (D1) trước khi commit nhật ký.
- [ ] Cổng M1, việc 2: dùng Foundation xây project từ ban đầu qua ít nhất giai đoạn 1–4, bằng tài liệu trong repo. Người duy trì xác nhận.
- [ ] `make verify` xanh. Báo cáo; dừng chờ duyệt để sang [M1.4](../m1-4-newcomer-guide/spec.md).
