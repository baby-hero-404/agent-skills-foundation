# Spec: M1.2 — Thử `examples/` trên agent thật

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 3 (`examples/`), mục 5 (Success Criteria 1 và 2). [ROADMAP](../../ROADMAP.md) chặng E, mục 1–2. |
| Quy mô | Small |
| Trạng thái | **Chờ duyệt** |
| Ngày lập | 2026-12-10, theo yêu cầu của người duy trì |
| Điều kiện bắt đầu | [M1.1](../m1-1-evals/proposal.md) xong và được duyệt (tuần tự có cổng). Skill nào chưa PASS ở M1.1 thì kết quả M1.2 liên quan tới nó ghi là "chưa chắc" |
| Nguồn | Phase 2–3 của [examples-and-trial](../examples-and-trial/tasks.md) (phần chưa chạy trên agent) |

## Goal

Các ví dụ đã viết trong `examples/` chạy được trên agent thật, theo tài liệu của chúng, và cho kết quả khớp với kết quả mong đợi. Hiện chúng mới được kiểm tĩnh và bằng test cài đặt; chưa có lần nào chạy trên agent.

## Phạm vi

- `examples/project-context/`: chuỗi `project-bootstrap` → `project-analysis` → `rule-discovery` → `knowledge-management` trên repo mẫu do `setup.sh` dựng (Success Criteria 2).
- `examples/developer-profile/` và `examples/research-profile/`: cài base cùng profile qua adapter, dùng thử skill của profile trên agent (Success Criteria 1).
- `examples/starter-profile/`: chỉ đọc, kiểm các lệnh cài và tên skill trong README còn đúng. (Chưa có trong examples-and-trial; ghi lại để tránh sót.)

Không thuộc M1.2: project thật (M1.3), viết README gốc (M1.4).

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | **Người duy trì chạy agent**, agent của repository này chuẩn bị môi trường, ghi nhật ký và phân loại vướng mắc. | Cùng cách làm của đợt thử đầu (examples-and-trial D3). |
| D2 | Mỗi vướng mắc được phân loại: lỗi của skill (→ mục "Mở lại" của M1.1, D6), lỗi của ví dụ (sửa ở đây), giới hạn của agent (ghi vào bảng tương thích), hoặc chưa rõ. | Mỗi lỗi có đích, không để rơi. |
| D3 | Nhật ký lưu ở nơi các nhật ký thử nghiệm hiện đã nằm. Ví dụ dùng repo mẫu trung lập nên không cần kiểm ẩn danh; nếu nhật ký nhắc project thật thì chuyển sang M1.3. | Không lẫn thông tin project thật vào bước này. |
| D4 | Kiểm "profile chỉ gồm extension" bằng đối chiếu: sau khi chạy, `core/` và `skills/` không đổi (kiểm bằng git), `make verify` xanh. | Success Criteria 1: không sửa core. |

## Câu hỏi cho người duy trì

1. Chạy ví dụ trên agent nào? Đề xuất: chuỗi `project-context` trên Antigravity (như README của nó đã ghi) và cả hai profile trên Codex CLI (nơi lát cắt extension đã chạy); Claude Code theo quyết định chặng C (cài chạy được là đủ).

## Verify

- [ ] Chuỗi bốn skill chạy hết trên repo mẫu; đối chiếu từng bước với kết quả mong đợi trong README của `project-context`; chênh lệch được ghi và phân loại (D2).
- [ ] Mỗi profile: cài base và profile qua adapter, `check` xanh, dùng thử một skill của profile trên agent; `core/` và `skills/` không đổi.
- [ ] `starter-profile` không còn lệnh hay tên skill sai.
- [ ] Mọi vướng mắc có đích. Lỗi của skill đã vào mục "Mở lại" của M1.1 (nếu có).
- [ ] `make verify` xanh. Báo cáo; dừng chờ duyệt để sang [M1.3](../m1-3-real-project-trial/spec.md).
