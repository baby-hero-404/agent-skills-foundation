# Implementation Map: Examples và thử nghiệm thật

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này được chia ra: Phase 2–3 (chạy ví dụ và profile trên agent thật) sang [m1-2-example-trial](../m1-2-example-trial/spec.md); Phase 1, 4, 5 (thử trên project thật) sang [m1-3-real-project-trial](../m1-3-real-project-trial/spec.md). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

Trạng thái: **đã duyệt** (người duy trì, 2026-12-08). **Chặng E đã bắt đầu:** Phase 1 đang làm (đã chọn agent và cài; chờ người duy trì chạy giai đoạn 1–2 bằng Antigravity). Mỗi phase xong đều dừng chờ người duy trì duyệt.

**Depends on:** chặng A và C xong (Phase 1); chặng D xong (Phase 3).

## Phase 1: Thử nghiệm, đợt đầu (sau A và C)

- [x] Chọn agent cho đợt đầu (câu hỏi 1): Antigravity (người duy trì, 2026-12-08). Nhật ký ở `docs/research/trials/` (câu hỏi 2, người duy trì chọn phương án D3).
- [x] Cài Foundation vào project thử nghiệm qua adapter; ghi bằng chứng cài. (20 skill, `check` 20 OK; xem [nhật ký](../../research/trials/2026-12-08-trial.md).)
- [ ] Đi qua giai đoạn 1–2 của vòng đời; ghi nhật ký (D3).
- [ ] Phân loại vướng mắc và chuyển tới đích (D4); với mỗi vướng mắc ghi nghi nguyên nhân: lỗi nền của skill (chưa có báo cáo PASS), lỗi của luồng, hay giới hạn của agent.
- [ ] **Kiểm ẩn danh trước khi lưu nhật ký (D1):** người duy trì đọc nhật ký và xác nhận không có tên, đường dẫn hay nội dung chuyên ngành của project thử nghiệm, trước khi commit.

## Phase 2: `examples/project-context/`

- [x] Repo mẫu nhỏ, trung lập (D6): `examples/project-context/sample-repo/` (CLI danh sách việc bằng Python, 4 test đạt trong venv tạm) và `setup.sh` dựng nó thành git repo một commit (7 test, chạy trong `make verify`).
- [x] `README.md` hướng dẫn chạy chuỗi bốn skill; kết quả mong đợi. **Chưa chạy chuỗi trên repo mẫu**: kết quả mong đợi suy ra từ định nghĩa của skill và ca kiểm tra của `project-bootstrap`; người duy trì chạy chuỗi bằng Antigravity và đối chiếu (đã nhận, 2026-12-08). Chặng E chỉ đạt "chuỗi project-context chạy hết" sau lượt chạy đó.

## Phase 3: Profile ví dụ (sau chặng D)

- [x] `examples/developer-profile/` (Configure + Extend: skill `dev-pr-note`, rule, preferences), `examples/research-profile/` (Create: skill `research-source-note`, rule, knowledge store, preferences). Mỗi profile chỉ gồm extension; `core/` và `skills/` không đổi. Kiểm: cả hai skill qua `skills-ref validate` (nay nằm trong `make validate`); cài base rồi hai profile qua adapter trên codex trong project tạm, `check` 22 OK, `source_dir` đúng; knowledge store của research qua `store.sh health`. **Chưa chạy 6 ca kiểm tra của hai skill trên agent nào**, và chưa cài-rồi-dùng profile trên agent; chờ người duy trì duyệt.

## Phase 4: Thử nghiệm, tới giai đoạn 4

- [ ] Giai đoạn 3 (nền repository) và giai đoạn 4 (AI Agent Foundation): dùng `memory-management` và `knowledge-management` để ghi lại quyết định và bài học; dùng `rule-discovery` để rút quy tắc khi đã có đủ bằng chứng.
- [ ] Khi project thử nghiệm đã có mã: chạy `project-bootstrap` → `project-analysis`.
- [ ] Nếu skill `repository-lifecycle` đã có: chạy nó trên project thử nghiệm và ghi kết quả.

## Phase 5: Đóng

- [ ] Mọi vướng mắc trong nhật ký đã có đích hoặc lý do không xử lý.
