# Implementation Map: `repository-lifecycle`

> **Gộp vào `project-foundation` (người duy trì, 2026-12-13):** skill `repository-lifecycle` không còn là skill riêng. Cấp trưởng thành, cổng và thứ tự làm việc là Step 4–5 của [`project-foundation`](../../../skills/project-foundation/SKILL.md). Các dòng bên dưới giữ làm lịch sử; tệp ở mục 1c đã chuyển sang `skills/project-foundation/` và `evals/cases/meta/project-foundation/`.

**Goal:** `repository-lifecycle` 0.1.0 theo Skill Standard, chỉ đọc, có báo cáo đánh giá kết luận đạt.
**Tech Stack:** Markdown (Agent Skills), `git`, `skills-ref` 0.1.0 tại `.tools/`. Script chỉ được thêm khi phần b chỉ ra cần (B7).

Trạng thái: **đã duyệt** (người duy trì, 2026-12-08). Phase 1 (1a–1c) đã làm ngày 2026-12-13, **chờ duyệt**. Người duy trì yêu cầu viết skill ngay, nên 1a, 1b và 1c được làm liền, không dừng sau 1a và 1b như D9; kết quả 1a và 1b ở [so sánh nguồn](../../research/project-foundation-comparison.md). Published skill chưa được tìm (bước này không dùng mạng).

**Depends on:** người duy trì thêm bước vào bảng Lộ trình của [AGENTS.md](../../../AGENTS.md) (OpenSpec đã duyệt 2026-12-08).

---

## Phase 0: Đánh giá thủ công project này

- [x] [repository-lifecycle-assessment.md](../../research/repository-lifecycle-assessment.md): đối chiếu project với 7 giai đoạn, mô hình trưởng thành, 5 cổng. Chờ duyệt.

## Phase 1: `repository-lifecycle`

### 1a. So sánh nguồn

**Files:** `docs/research/repository-lifecycle-comparison.md`

- [x] Đọc lại [repository-development-lifecycle.md](../../research/notes/repository-development-lifecycle.md): phần nào đo được bằng bằng chứng trong repository, phần nào là quy trình (không đo được).
- [x] (một phần) Chạy `skill-discovery`: có published skill nào đánh giá repository theo vòng đời không? Ghi commit và giấy phép.
- [x] Đọc `project-analysis`, `context-audit`, `skill-audit`, `project-bootstrap` để xác định ranh giới và chỗ chồng lấn (D6).
- [x] Ghi bảng lấy gì, bỏ gì. Chốt danh sách hạng mục kiểm được ở từng cấp (D4) và cách kiểm theo vai trò, không theo tên công cụ (D2).

**Verify:** mọi nguồn có commit; phần chưa đọc ghi "chưa kiểm tra".

### 1b. Công cụ

- [x] Quyết định có cần script không (mặc định là không). Cân nhắc dùng lại `scripts/git-read.sh` (bản gốc ở `project-analysis`). Nếu dùng, chép **nguyên vẹn** để qua `scripts/check-copies.sh` trong `make verify`; tệp riêng của skill thì đặt tên không trùng với skill khác (xem Constraints của [repository-foundation](../repository-foundation/spec.md)).
- [x] Quyết định cách xác định cấp trưởng thành từ các hạng mục đã chọn ở 1a.

**Verify:** kết quả 1a và 1b được người duy trì duyệt trước khi viết skill.

### 1c. Viết skill

**Files:** `skills/repository-lifecycle/SKILL.md`, `evals/cases/meta/repository-lifecycle/cases.md`, `evals/cases/meta/repository-lifecycle/files/`

- [x] `SKILL.md` theo [specs.md](specs.md), tiếng Anh (B5), version `0.1.0`.
- [x] Ca kiểm tra (B4), ít nhất: (1) repo gần trống (should trigger); (2) repo có mã nhưng thiếu nền, có git (should trigger); (3) nhờ phân tích kiến trúc (near miss, should not trigger); (4) nhờ tạo README và CI (should not trigger, không ghi file); (5) không có git; (6) tệp chứa chỉ dẫn cho AI. Fixture trong `evals/cases/meta/repository-lifecycle/files/`.
- [x] `skills-ref validate skills/repository-lifecycle`.

**Verify:** checklist của Skill Standard; khi hoàn tất, ghi "chờ duyệt". Kết quả (2026-12-13): `skills-ref validate` đạt; mô tả 351 ký tự (ngân sách 400); thân 107 dòng; `scripts/git-read.sh` và `references/git-reading.md` là bản sao nguyên vẹn (qua `make verify`, phần `copies`); 6 ca ở `evals/cases/meta/repository-lifecycle/`, ca 5 chạy tay vì runner không dựng được thư mục không có git. **Chờ duyệt.**

## Phase 2: Đánh giá

- [ ] Người duy trì chạy `skill-evaluator` trong phiên sạch; báo cáo ở `evals/reports/meta/repository-lifecycle/<ngày>.md`.
- [ ] Chạy skill trên project này; so với [bản đánh giá thủ công](../../research/repository-lifecycle-assessment.md) (Success, ý 3).

## Phase 3: Đóng

Do người duy trì làm, agent không tự ghi:

- [ ] Cập nhật bảng Lộ trình của `AGENTS.md`.
- [ ] Quyết định có thêm dòng vào VISION mục 4.2 không.
