# Implementation Map: Published Skills và Packs

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này (đánh giá, báo cáo và duyệt) được theo dõi ở [m1-1-evals](../m1-1-evals/tasks.md). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

Trạng thái: **đã duyệt** (người duy trì, 2026-12-08); Phase 1 đã duyệt (2026-12-09); **Phase 2–4 đã hoàn thành phần cài cơ chế và lát cắt `packs/engineering/verification-before-completion`, chờ duyệt**. Các đợt tiếp theo (Đợt 2–8) của `starter-profile` theo dõi tại [shared-capability-packs/proposal.md](../shared-capability-packs/tasks.md).

**Depends on:** chặng D xong (thứ tự D trước F đã được duyệt).

## Phase 1: Replacement Matrix

- [x] Phạm vi theo câu hỏi 1: đối chiếu hết cả 9 skill nhóm Replace (người duy trì chọn, 2026-12-09).
- [x] Đối chiếu từng ứng viên bằng `skill-discovery` (D1); kết quả ở [replacement-matrix.md](../../research/replacement-matrix.md). (Đã duyệt, 2026-12-09.)

## Phase 2: Ghim, cập nhật, rollback

- [x] Thiết kế bảng `pins` của pack (D2): `packs/<pack>/pins.md` (5 cột `skill`, `repo`, `commit`, `license`, `sha256`); thêm kiểm tra tự động [check-pins.sh](../../../scripts/check-pins.sh) (`6 passed, 0 failed` trong [check-pins.test.sh](../../../tests/scripts/check-pins.test.sh)) chạy qua target `pins` của `make verify` và `make verify-fast`. Cập nhật [adapters/README.md](../../../adapters/README.md) cho `--source packs/<tên>`. (Chờ duyệt.)
- [x] Mở rộng [Makefile](../../../Makefile) để `validate`, `pins` và `test` quét `packs/*/*/SKILL.md` và test của `packs/`, và cập nhật nhẹ [skill-evaluator](../../../skills/skill-evaluator/SKILL.md) (`0.4.1`) + [isolate.sh](../../../skills/skill-evaluator/scripts/isolate.sh) (`32 passed, 0 failed`) để đọc ca kiểm tra tại `packs/<pack>/evals/<skill>/cases.md`. (Chờ duyệt.)
- [x] Thử thật trên một skill (`verification-before-completion` từ `obra/superpowers`): Adopt `9d8630d` → cập nhật `22f0b46` → rollback `9d8630d` (`make verify` xanh cả 3 lần) → giữ bản `22f0b46`, kèm thử cài qua `adapter.sh --agent codex --source packs/starter`. Bằng chứng ở [pack-pin-trial.md](../../research/pack-pin-trial.md). (Chờ duyệt.)

## Phase 3: Packs

- [x] `packs/engineering/` cho skill đầu tiên (`packs/engineering/verification-before-completion/`, không chứa cá nhân hóa, giữ nguyên thư mục gốc theo D4, kèm [README.md](../../../packs/engineering/README.md), [pins.md](../../../packs/engineering/pins.md) và giấy phép MIT). (Chờ duyệt.)
- [x] Ca kiểm tra tại [cases.md](../../../evals/cases/engineering/verification-before-completion/cases.md) và báo cáo PASS (confidence `limited`) tại [2026-12-09.md](../../../evals/reports/engineering/verification-before-completion/2026-12-09.md). (Chờ duyệt.)

## Phase 4: Đóng

- [x] Success Criteria 3 có bằng chứng từ lần thay thật ở Phase 2 ([pack-pin-trial.md](../../research/pack-pin-trial.md)). Chờ người duy trì duyệt kết quả Phase 2–4 để đóng chặng F (và quyết định có chạy thêm baseline trên Codex CLI sạch cho `verification-before-completion` không).
