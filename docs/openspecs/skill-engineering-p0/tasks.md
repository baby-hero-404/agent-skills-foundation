# Implementation Map: Skill Engineering P0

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
- [x] Quyết định cách đưa mỗi lượt chạy về cùng trạng thái ban đầu, ví dụ chạy trong một bản sao sạch của workspace.
- [x] Quyết định có cần script hay không (mặc định là không). Nếu cần: viết ngắn, chỉ dùng thư viện chuẩn Python, và cho người dùng đọc trước khi chạy.

**Verify:**
- [x] Quyết định có lý do được ghi lại trong `docs/research/skill-evaluator-comparison.md`.

### 1c. Viết skill và chốt định dạng

**Depends on:**
- 1b

**Files:**
- `skills/skill-evaluator/`
- `core/standards/skill-standard.md` (B4)

**Changes:**
- [x] Viết `skills/skill-evaluator/` theo Skill Standard, kèm ca kiểm tra theo định dạng mới.
- [x] Ghi định dạng ca kiểm tra chính thức vào B4.

**Verify:**
- [x] `skills-ref validate skills/skill-evaluator` qua, và checklist đạt đủ.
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
- [x] Thêm một ca cho nhánh Extend: skill có sẵn được sửa tại chỗ, không bị template ghi đè.
- [x] Chạy `skill-evaluator` trên `skill-creator`. Đây là lần đánh giá thật đầu tiên.

**Verify:**
- [x] Có báo cáo đánh giá `skill-creator`, kết luận đạt hoặc không đạt. Nếu không đạt: ghi lại, sửa, rồi chạy lại trước khi sang Phase 3.

## Phase 3: `skill-discovery`

### 3a. So sánh nguồn và chốt danh sách nguồn

**Files:**
- `docs/research/skill-discovery-comparison.md`

**Changes:**
- [x] Đọc cách tìm và cài skill của `vercel-labs/skills`, cùng các danh mục skill công khai đang có. Ghi commit của từng nguồn.
- [x] Đọc phần nghiên cứu nguồn của `build-skill` trong `prompt_base` (xếp hạng nguồn theo mức tin cậy).
- [x] Đề xuất danh sách nguồn cho v0.1 (D5). Ứng viên: `anthropics/skills`, `obra/superpowers`, các nguồn của `vercel-labs/skills`.

**Verify:**
- [x] Mỗi nguồn trong danh sách có URL, giấy phép và lý do chọn.

### 3b. Công cụ

**Depends on:**
- 3a

**Changes:**
- [x] Quyết định có dùng CLI bên ngoài để tìm skill hay không. Mặc định là không: chỉ đọc qua `git` hoặc trang web. Nếu dùng, kiểm tra như một dependency, giống `skills-ref` ở bước 6b.

**Verify:**
- [x] Quyết định có lý do được ghi lại.

### 3c. Viết skill và đánh giá

**Depends on:**
- 3b

**Files:**
- `skills/skill-discovery/`

**Changes:**
- [x] Viết `skills/skill-discovery/` theo Skill Standard, kèm ca kiểm tra theo định dạng mới.
- [x] Chạy `skill-evaluator` trên `skill-discovery`.

**Verify:**
- [x] `skills-ref validate skills/skill-discovery` qua, và checklist đạt đủ.
- [x] Báo cáo đánh giá kết luận đạt.
- [x] Đọc lại skill theo từng scenario của `skill-discovery` trong [specs.md](specs.md), kể cả ba failure scenario.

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
- [x] Thêm ca nghiệm thu: máy chưa có skill, một nguồn đã duyệt có ứng viên phù hợp. Kết quả mong đợi: `skill-creator` gọi `skill-discovery` và đề xuất Adopt.
- [x] Nâng `metadata.version` lên `"0.3.0"`.

**Verify:**
- [x] `skills-ref validate skills/skill-creator` qua.
- [x] Chạy `skill-evaluator` trên `skill-creator`, kể cả ca mới. Kết luận đạt.
- [x] Đọc lại skill theo các scenario nối hai skill trong [specs.md](specs.md).

## Phase 4: Đóng

**Changes:**
- [x] Cập nhật lộ trình trong `AGENTS.md`. Đề xuất các bước tiếp theo cho người duy trì chọn.

**Verify:**
- [x] Mọi mục trong phần Success của [proposal.md](proposal.md#success) đều đạt.
