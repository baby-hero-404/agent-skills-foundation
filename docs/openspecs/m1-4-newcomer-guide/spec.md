# Spec: M1.4 — Hướng dẫn cho người mới

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 3 (`README.md`), mục 5 (Expected Deliverables: Research & Evidence Report, Foundational Skills Catalog, Skill Development & Maintenance Lifecycle, Target Repository Structure; Success Criteria 1). [ROADMAP](../../ROADMAP.md) chặng G; cổng M1, việc 1 và 3. |
| Quy mô | Small |
| Trạng thái | **Đang làm** (người duy trì cho sang M1.4 sau khi duyệt M1.3, 2026-12-13) |
| Ngày lập | 2026-12-10, theo yêu cầu của người duy trì |
| Điều kiện bắt đầu | [M1.3](../m1-3-real-project-trial/spec.md) xong và được duyệt: tài liệu viết sau khi đã dùng thật, từ cấu trúc và vướng mắc thật |
| Nguồn | [onboarding-docs](../onboarding-docs/spec.md): các quyết định D1–D6 và danh sách việc **vẫn là nguồn** của spec này, không chép lại ở đây |

## Goal

Một người chưa từng thấy repository cài được Foundation trên agent của mình, dùng được skill, và tự thêm skill riêng qua extension mà không sửa `core/` và `skills/`, chỉ bằng `README.md` và `examples/`. Mỗi deliverable còn thiếu ở VISION mục 5 có một tài liệu.

Khác với spec onboarding-docs: spec này **thêm bước thử từ môi trường sạch** và gắn với cổng M1 (việc 1 và 3).

## Việc (theo onboarding-docs, D1–D6)

1. `README.md`: Foundation là gì, cài cho từng agent, 5 skill đầu tiên, thêm skill riêng, gỡ cài, `make verify`. Ghi rõ giới hạn của từng agent, kể cả Claude Code "chưa xác minh việc nạp quy tắc của project".
2. Trang catalog 20 skill (cộng skill của hai pack, nếu người duy trì muốn): nhóm, priority, phiên bản, **trạng thái đánh giá lấy từ bảng tổng hợp của [M1.1](../m1-1-evals/tasks.md)**. Kèm script kiểm catalog (B7) nếu onboarding-docs D3 giữ.
3. Research & Evidence Report: một trang trỏ tới các file `docs/research/*-comparison.md`.
4. Skill Development & Maintenance Lifecycle: discover → create → evaluate → improve → audit → compose.
5. Target Repository Structure: cấu trúc thật, cột "khác VISION mục 3 ở đâu và vì sao".
6. Hướng dẫn gỡ cài và thêm skill riêng qua extension, dựa trên vướng mắc thật ghi ở M1.2 và M1.3.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | **Thử onboarding từ môi trường sạch:** một thư mục hoặc máy chưa từng cài Foundation, làm theo `README.md`, không dùng tài liệu nào khác, cho từng agent. | Cổng M1, việc 1. |
| D2 | **Người thử là người duy trì hoặc một người chưa từng thấy repo** (ưu tiên). Nếu là người duy trì thì ghi rõ đây là bằng chứng yếu hơn. | Success Criteria 1 nói "người dùng mới". Người duy trì đã biết quá nhiều. |
| D3 | **Thử thêm một skill riêng qua extension** theo tài liệu: không sửa `core/` và `skills/`, `make verify` xanh. | Cổng M1, việc 3; đóng nốt hai việc không làm của chặng D (người chưa thấy repo làm theo `extensions/README.md`). |
| D4 | Catalog không ghi "PASS" cho skill mà [M1.1](../m1-1-evals/tasks.md) chưa có báo cáo PASS cho phiên bản cuối; ghi đúng trạng thái. | Không khẳng định hơn bằng chứng. |
| D5 | Vướng mắc khi thử onboarding sửa ở tài liệu; lỗi skill vào mục "Mở lại" của M1.1 (D6 của M1.1). | Một chỗ cho mọi lỗi. |

## Câu hỏi cho người duy trì

1. `README.md` viết bằng tiếng Anh hay tiếng Việt? (Câu hỏi 1 của onboarding-docs.)

   **Trả lời (người duy trì, 2026-12-13):** tiếng Anh. Chỉ `README.md`; các tài liệu khác vẫn tiếng Việt theo `AGENTS.md`.
2. Người thử onboarding ở D2 là ai, và thử trên agent nào ngoài Claude Code?

   **Trả lời (người duy trì, 2026-12-13):** người duy trì tự thử, trên Codex và Claude Code. Ghi là bằng chứng yếu hơn (D2). Antigravity không thử ở bước này.

## Verify

- [ ] `README.md` và 4 tài liệu còn lại có mặt, mỗi deliverable ở bảng Expected Deliverables của ROADMAP có một tài liệu được duyệt.
- [ ] Catalog khớp danh sách skill thật; `make verify` bắt được khi lệch (nếu có script).
- [ ] Onboarding từ môi trường sạch xong trên từng agent theo D1, kèm ghi chép; Claude Code chỉ cần cài chạy được.
- [ ] Thêm một skill riêng qua extension theo tài liệu, không sửa `core/` và `skills/` (D3).
- [ ] Mọi link tương đối trong tài liệu mới trỏ tới tệp có thật.
- [ ] Cổng M1: cả 3 việc đã được người duy trì xác nhận bằng tài liệu trong repo. Báo cáo; dừng chờ duyệt. Sau đó mới sang M2 ([release-v0.1.0](../release-v0.1.0/spec.md)).
