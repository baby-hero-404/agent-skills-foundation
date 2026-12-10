# Implementation Map: Skill Engineering P0

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này (đánh giá, báo cáo và duyệt) được theo dõi ở [m1-1-evals](../m1-1-evals/tasks.md). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

**Goal:** `skill-evaluator` và `skill-discovery` 0.1.0 theo Skill Standard; `skill-creator` lên 0.2.0 với định dạng ca kiểm tra chính thức, rồi lên 0.3.0 khi nối với `skill-discovery`.
**Tech Stack:** Markdown (Agent Skills), `skills-ref` 0.1.0 tại `.tools/`.

Mỗi phần xong đều dừng chờ người duy trì duyệt (D6).

---

## Phase 1: `skill-evaluator`

### 1a. So sánh nguồn

**Why:**
Không tự xây khi đã có cách làm tốt. Lấy ý tưởng đánh giá đã được kiểm chứng.

**Files:**
- `docs/research/skill-evaluator-comparison.md`

**Changes:**
- [x] Đọc phần chạy thử và chấm điểm trong `skill-creator` của `anthropics/skills` (commit `e4bb5d9`), gồm cả `agents/grader.md` và `references/schemas.md`.
- [x] Đọc `golden_eval.py` và `trigger_test.py` của `prompt_base` (commit `6e2c070`), chỉ để lấy ý tưởng.
- [x] Đối chiếu với phần "Measure Before You Manage" trong [ghi chú 2026](../../research/notes/context-skill-lifecycle-2026.md).
- [x] Ghi bảng: lấy gì, bỏ gì, vì sao. Đề xuất định dạng ca kiểm tra chính thức. Kết quả: [skill-evaluator-comparison.md](../../research/skill-evaluator-comparison.md).

**Verify:**
- [x] Mọi nguồn được trích dẫn đều đã mở ra đọc, có ghi commit. Phần chưa đọc được ghi "chưa kiểm tra".
- [x] Định dạng đề xuất có đủ ba loại ca: nên kích hoạt, không nên kích hoạt, đầu ra mong đợi. "Đầu ra mong đợi" nằm trong mỗi ca (câu hỏi 1 của tài liệu so sánh).
- [x] Định dạng có chỗ ghi điều kiện ban đầu và câu trả lời định sẵn cho các câu hỏi của skill.

### 1b. Công cụ

**Why:**
Chỉ thêm script khi agent không tự làm chính xác được.

**Depends on:**
- 1a

**Changes:**
- [x] Quyết định cách đưa mỗi lượt chạy về cùng trạng thái ban đầu, ví dụ chạy trong một bản sao sạch của workspace. Kết quả: một `git worktree` sạch cho mỗi lượt.
- [x] Quyết định có cần script hay không (mặc định là không). Nếu cần: viết ngắn, chỉ dùng thư viện chuẩn Python, và cho người dùng đọc trước khi chạy. Kết quả: không cần.

**Verify:**
- [x] Quyết định có lý do được ghi lại trong `docs/research/skill-evaluator-comparison.md` ([phần 1b](../../research/skill-evaluator-comparison.md#phần-1b-công-cụ)).

### 1c. Viết skill và chốt định dạng

**Depends on:**
- 1b

**Files:**
- `skills/skill-evaluator/`
- `core/standards/skill-standard.md` (B4)

**Changes:**
- [x] Viết `skills/skill-evaluator/` theo Skill Standard, kèm ca kiểm tra theo định dạng mới. Có 5 ca: 3 ca nên kích hoạt, 2 ca gần giống; fixture là skill `commit-message`.
- [x] Ghi định dạng ca kiểm tra chính thức vào B4. Phần 1c đã được người duy trì duyệt ngày 2026-12-04, kể cả câu chữ trong B4.

**Verify:**
- [x] `skills-ref validate skills/skill-evaluator` qua, và checklist đạt đủ (2026-12-04).
- [x] Đọc lại skill theo từng scenario của `skill-evaluator` trong [specs.md](specs.md), kể cả hai failure scenario.

## Phase 2: Cập nhật `skill-creator` lên 0.2.0

**Why:**
`skill-creator` đang tạo ca kiểm tra theo định dạng tạm (D2).

**Depends on:**
- 1c

**Files:**
- `skills/skill-creator/SKILL.md`
- `skills/skill-creator/evals/`

**Changes:**
- [x] Sửa bước 4 theo định dạng mới. Nâng `metadata.version` lên `"0.2.0"`.
- [x] Chuyển ca kiểm tra của chính `skill-creator` sang định dạng mới, kèm điều kiện ban đầu và câu trả lời định sẵn cho các bước xác nhận.
- [x] Thêm một ca cho nhánh Extend: skill có sẵn được sửa tại chỗ, không bị template ghi đè. Đây là Case 3, fixture ở `evals/files/case-3/`.
- [ ] Chạy `skill-evaluator` trên `skill-creator`. Đây là lần đánh giá thật đầu tiên. **Hoãn** (người duy trì, 2026-12-04): người duy trì sẽ tự chạy trong một phiên sạch. Lý do: trên máy hiện tại, subagent vẫn thấy các skill tạo skill ở global, nên lượt "không có skill" không phải đối chứng thật.

**Verify:**
- [ ] Có báo cáo đánh giá `skill-creator`, kết luận đạt hoặc không đạt. Nếu không đạt: ghi lại, sửa, rồi chạy lại trước khi sang Phase 3.

## Phase 3: `skill-discovery`

Người duy trì cho phép bắt đầu Phase 3 ngày 2026-12-04, khi báo cáo đánh giá ở Phase 2 vẫn chưa có. Báo cáo đó vẫn phải có trước khi đóng Phase 4.

### 3a. So sánh nguồn và chốt danh sách nguồn

**Files:**
- `docs/research/skill-discovery-comparison.md`

**Changes:**
- [x] Đọc cách tìm và cài skill của `vercel-labs/skills`, cùng các danh mục skill công khai đang có. Ghi commit của từng nguồn.
- [x] Đọc phần nghiên cứu nguồn của `build-skill` trong `prompt_base` (xếp hạng nguồn theo mức tin cậy). Đọc ở commit `e00a031`, vì bản clone trên máy không có `6e2c070`.
- [x] Đề xuất danh sách nguồn cho v0.1 (D5). Ứng viên: `anthropics/skills`, `obra/superpowers`, các nguồn của `vercel-labs/skills`. Kết quả: [skill-discovery-comparison.md](../../research/skill-discovery-comparison.md).

**Verify:**
- [x] Mỗi nguồn trong danh sách có URL, giấy phép và lý do chọn.

### 3b. Công cụ

**Depends on:**
- 3a

**Changes:**
- [x] Quyết định có dùng CLI bên ngoài để tìm skill hay không. Mặc định là không: chỉ đọc qua `git` hoặc trang web. Nếu dùng, kiểm tra như một dependency, giống `skills-ref` ở bước 6b. Kết quả: không dùng; chỉ dùng `git` và `curl`.

**Verify:**
- [x] Quyết định có lý do được ghi lại ([phần 3b](../../research/skill-discovery-comparison.md#phần-3b-công-cụ)).

### 3c. Viết skill và đánh giá

**Depends on:**
- 3b

**Files:**
- `skills/skill-discovery/`

**Changes:**
- [x] Viết `skills/skill-discovery/` theo Skill Standard, kèm ca kiểm tra theo định dạng mới. Có 4 ca, trong đó Case 4 dùng fixture là một skill có chỉ dẫn đáng ngờ.
- [ ] Chạy `skill-evaluator` trên `skill-discovery`. **Hoãn**, cùng lý do và cách làm với Phase 2: người duy trì sẽ chạy trong một phiên sạch.

**Verify:**
- [x] `skills-ref validate skills/skill-discovery` qua, và checklist đạt đủ (2026-12-04).
- [ ] Báo cáo đánh giá kết luận đạt. Chờ lần chạy ở trên.
- [x] Đọc lại skill theo từng scenario của `skill-discovery` trong [specs.md](specs.md), kể cả ba failure scenario.

Phần 3c đã được người duy trì duyệt ngày 2026-12-04.

### 3d. Nối `skill-creator` với `skill-discovery`

**Why:**
Đây là vấn đề 2 của proposal. Nếu không nối, bước 1 của `skill-creator` vẫn chỉ tìm skill trên máy (D7).

**Depends on:**
- 3c

**Files:**
- `skills/skill-creator/SKILL.md`
- `skills/skill-creator/evals/`

**Changes:**
- [x] Sửa bước 1 và mục "When not to use" để `skill-creator` dùng `skill-discovery` khi có. Khi không có, nó nói rõ là chưa tìm published skill.
- [x] Thêm ca nghiệm thu: máy chưa có skill, một nguồn đã duyệt có ứng viên phù hợp. Kết quả mong đợi: `skill-creator` gọi `skill-discovery` và đề xuất Adopt. Đây là Case 4. Case 1 thêm điều kiện "không có discovery skill" để kiểm tra luôn failure scenario.
- [x] Nâng `metadata.version` lên `"0.3.0"`.

**Verify:**
- [x] `skills-ref validate skills/skill-creator` qua (2026-12-04).
- [ ] Chạy `skill-evaluator` trên `skill-creator`, kể cả ca mới. Kết luận đạt. **Hoãn**, gộp với lần chạy của Phase 2.
- [x] Đọc lại skill theo các scenario nối hai skill trong [specs.md](specs.md).

Phần 3d đã được người duy trì duyệt ngày 2026-12-04.

## Phase 4: Đóng

**Changes:**
- [x] Cập nhật lộ trình trong `AGENTS.md`. Đề xuất các bước tiếp theo cho người duy trì chọn.
- [x] Đề xuất bước 8 ([OpenSpec](../skill-engineering-p1/proposal.md), chờ duyệt): OpenSpec cho `skill-audit` và `skill-improvement` (P1), dùng các ý được ghi "để cho P1" trong [skill-evaluator-comparison.md](../../research/skill-evaluator-comparison.md). Người duy trì đã chọn hướng này ngày 2026-12-04. `skill-composition` (P2) để sau.

**Verify:**
- [ ] Mọi mục trong phần Success của [proposal.md](proposal.md#success) đều đạt. Mục 1 (`skill-evaluator` cho ra kết quả trên `skill-creator`) và phần "đánh giá đạt" của các skill còn chờ hai lần chạy đã hoãn. Các mục còn lại đã đạt: hai skill qua `skills-ref validate`, và Case 4 của `skill-creator` mô tả việc nối hai skill.
