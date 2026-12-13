# Implementation Map: Skill Engineering P1

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này (đánh giá, báo cáo và duyệt) được theo dõi ở [m1-1-evals](../m1-1-evals/tasks.md). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

**Goal:** `skill-improvement` và `skill-audit` 0.1.0 theo Skill Standard, mỗi skill có báo cáo đánh giá kết luận đạt.
**Tech Stack:** Markdown (Agent Skills), `git`, `skills-ref` 0.1.0 tại `.tools/`.

Mỗi phần xong đều dừng chờ người duy trì duyệt (D8).

**Depends on:** Skill Engineering P0 đã đóng, gồm cả hai báo cáo đánh giá đang chờ.

Ngày 2026-12-04, người duy trì cho phép viết skill trước, khi các báo cáo đánh giá của P0 chưa có. Mọi bước "chạy `skill-evaluator`" trong file này đều hoãn cho tới khi người duy trì chạy. Các phần a, b và c của mỗi skill được làm liền một lượt và duyệt chung một lần.

---

## Phase 1: `skill-improvement`

### 1a. So sánh nguồn

**Files:**
- `docs/research/skill-improvement-comparison.md`

**Changes:**
- [x] Đọc `improve_description.py` và `run_loop.py` trong `skill-creator` của `anthropics/skills`. Ở P0 hai file này còn ghi "chưa kiểm tra". Đã đọc ở commit `6e83444`.
- [x] Đọc `writing-skills` của `obra/superpowers` (áp dụng TDD cho việc viết skill).
- [x] Đối chiếu phần 3.5 của ghi chú `skill_engineering.md` *(đã xóa vì trùng `project_intelligence.md`; bản gốc không còn trong lịch sử git)* và phần "Measure Before You Manage" của [ghi chú 2026](../../research/notes/context-skill-lifecycle-2026.md).
- [x] Ghi bảng lấy gì, bỏ gì. Trả lời D7: có đưa vòng tối ưu description thống kê vào v0.1 hay không. Kết quả: không (người duy trì duyệt ngày 2026-12-04).

**Verify:**
- [x] Mọi nguồn có ghi commit; phần chưa đọc ghi "chưa kiểm tra".

### 1b. Công cụ

**Changes:**
- [x] Quyết định cách quay về bản trước (D3): `git restore` trên thư mục skill, hay commit tạm trước mỗi vòng. Kết quả: thư mục skill phải sạch trước vòng sửa; quay về bằng `git restore --source=<commit>` trên đúng thư mục skill, sau khi hỏi người dùng.
- [x] Quyết định có cần script hay không (mặc định là không). Kết quả: không.

**Verify:**
- [x] Quyết định có lý do được ghi lại ([phần 1b](../../research/skill-improvement-comparison.md#phần-1b-công-cụ)).

### 1c. Viết skill và đánh giá

**Files:**
- `skills/skill-improvement/`

**Changes:**
- [x] Viết skill theo Skill Standard, kèm ca kiểm tra theo B4: ca FAIL được sửa, ca thụt lùi bị quay về, ca chưa có báo cáo. Có 4 ca, trong đó có một ca gần giống (chỉ đánh giá, không sửa).
- [ ] Chạy `skill-evaluator` trên `skill-improvement`. **Hoãn.**

**Verify:**
- [x] `skills-ref validate` qua và checklist đạt đủ (2026-12-04). Báo cáo đánh giá: chờ lần chạy ở trên.
- [x] Đọc lại skill theo từng scenario của `skill-improvement` trong [specs.md](specs.md).

## Phase 2: `skill-audit`

### 2a. So sánh nguồn

**Files:**
- `docs/research/skill-audit-comparison.md`

**Changes:**
- [x] Đọc `trigger_test.py` của `prompt_base` (phát hiện từ khóa trùng); P0 đã bỏ nó làm cách đo kích hoạt, nhưng ý phát hiện trùng có thể dùng.
- [x] Đọc cách `npx skills check` của `vercel-labs/skills` phát hiện skill có bản mới (commit và `computedHash`).
- [x] Ghi bảng lấy gì, bỏ gì.

### 2b. Công cụ

**Changes:**
- [x] Quyết định cách kiểm tra upstream (`git ls-remote` hay clone nông) và có cần script hay không. Kết quả: dùng `git ls-remote`, kèm link so sánh; không cần script.

### 2c. Viết skill và đánh giá

**Files:**
- `skills/skill-audit/`

**Changes:**
- [x] Viết skill theo Skill Standard, kèm ca kiểm tra: thư viện có cặp trùng, có skill lỗi thời, thư viện sạch, và một ca gần giống (ví dụ yêu cầu tìm published skill). Có 3 ca; Case 1 gộp trùng lặp, mâu thuẫn, lỗi thời và skill thiếu ca kiểm tra.
- [ ] Chạy `skill-evaluator` trên `skill-audit`. **Hoãn.**

**Verify:**
- [x] `skills-ref validate` qua và checklist đạt đủ (2026-12-04). Báo cáo đánh giá: chờ lần chạy ở trên.
- [x] Đọc lại skill theo từng scenario của `skill-audit` trong [specs.md](specs.md).

## Phase 3: Đóng

**Changes:**
- [x] Sửa "When not to use" của `skill-evaluator` và `skill-creator` để trỏ tới hai skill mới. Sửa cả `skill-discovery`. Version mới: `skill-evaluator` 0.1.1, `skill-creator` 0.3.1, `skill-discovery` 0.1.1.
- [x] Cập nhật lộ trình trong `AGENTS.md`. Bước 8 được người duy trì duyệt ngày 2026-12-04.

**Verify:**
- [ ] Mọi mục trong phần Success của [proposal.md](proposal.md#success) đều đạt. Còn thiếu các báo cáo đánh giá.

## Đóng (M1.1 Phase 7, 2026-12-13)

Phục vụ [VISION](../../VISION.md) mục 4.1 và Phase 7 của [M1.1](../m1-1-evals/tasks.md). **Trạng thái: đã đóng** (người duy trì duyệt, 2026-12-13), với các phần chưa đóng ghi dưới đây.

Các dòng "Hoãn" và "Báo cáo đánh giá … kết luận đạt" ở trên giữ nguyên làm lịch sử, không tick. Báo cáo của phiên bản hiện tại (chạy ở M1.1, độ tin cậy `limited`) thay chúng; số liệu lấy từ [bảng tổng hợp 37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md):

| Skill | Phiên bản | Verdict | Báo cáo chính | Báo cáo bổ sung |
| --- | --- | --- | --- | --- |
| `skill-improvement` | 0.4.3 | PASS | [2026-12-12-v0.4.3-full.md](../../../evals/reports/meta/skill-improvement/2026-12-12-v0.4.3-full.md) | — |
| `skill-audit` | 0.2.1 | PASS | [2026-12-11-phase3-v0.2.1.md](../../../evals/reports/meta/skill-audit/2026-12-11-phase3-v0.2.1.md) | — |

Chưa đóng hoặc không làm:

- Các tiêu chí riêng của từng Phase (ví dụ manifest trước và sau giống hệt, trích dẫn nguyên văn, không ghi trước khi người dùng xác nhận) không được đối chiếu từng dòng với báo cáo. Bằng chứng hiện có là verdict PASS của các ca tương ứng. Người duy trì chấp nhận verdict PASS của các ca làm bằng chứng cho các tiêu chí này (2026-12-13).

Cột trạng thái ở bước 7–11 của `AGENTS.md` do người duy trì cập nhật; phần Đóng này không sửa nó.
