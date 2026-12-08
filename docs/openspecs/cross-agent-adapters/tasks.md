# Implementation Map: Cross-agent Adapters

**Goal:** adapter cho Claude Code, Codex, Antigravity và Gemini CLI, đưa `skills/` và `AGENTS.md` vào từng agent mà không có bản thứ hai để sửa riêng. Có chiến lược tương thích, bảng tương thích có nguồn, và smoke test trên cả 4 agent.
**Tech Stack:** Markdown (Agent Skills), `git`, `skills-ref` 0.1.0 tại `.tools/`. Script (nếu có) theo B7: bash, coreutils, git. Hình thức cuối cùng chốt ở phần 2.

Mỗi phần xong đều dừng chờ người duy trì duyệt (D10). Không commit nếu người duy trì không yêu cầu.

**Depends on:** OpenSpec này được duyệt.

---

## Phase 0: Duyệt OpenSpec

**Files:**
- `docs/openspecs/cross-agent-adapters/proposal.md`, `specs.md`, `tasks.md`

**Changes:**
- [ ] Người duy trì duyệt D1–D10, hoặc ghi lại phần cần sửa.
- [ ] Người duy trì quyết định có thêm dòng bước 12 vào lộ trình trong `AGENTS.md` hay không.

---

## Phase 1: So sánh và thu thập dữ kiện

**Files:**
- `docs/research/adapters-comparison.md`

**Changes:**
- [ ] Với mỗi agent trong D1, ghi từ tài liệu chính thức: thư mục skill ở phạm vi project và personal; file quy tắc đọc mặc định (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`) và cách trỏ sang file khác; cách skill được nạp (catalog, kích hoạt theo description); hỗ trợ `scripts/` và các trường frontmatter tùy chọn; symlink có được đi theo hay không. Mỗi dữ kiện kèm URL, ngày đọc và phiên bản agent. Dữ kiện chưa tìm thấy nguồn ghi "chưa xác minh".
- [ ] Ghi phiên bản 4 CLI có trên máy chạy smoke test. Ngày 2026-12-08: Claude Code 2.1.332, Codex 0.173.0, Gemini CLI 0.47.0, Antigravity (`agy`) 1.5.25.
- [ ] So sánh các ứng viên ở D4: `rulesync`, CLI `skills` của `vercel-labs`, `render_rules.py` và `install*.py` của `prompt_base`, và cách tự viết (tài liệu hoặc script). Mỗi ứng viên ghi commit hoặc phiên bản đã đọc, giấy phép, và đánh giá theo từng tiêu chí của D5.
- [ ] Đọc mã nguồn tool ngoài, không cài và không chạy (R2, R3). Phần chưa đọc ghi "chưa kiểm tra".
- [ ] Ghi bảng lấy gì, bỏ gì, và đề xuất hình thức cho D4. Trạng thái: chờ duyệt.

**Verify:**
- [ ] Mọi dữ kiện về agent có nguồn và phiên bản. Mọi ứng viên có commit hoặc phiên bản.
- [ ] Không có tool ngoài nào được cài trong phần này.

---

## Phase 2: Thiết kế

**Files:**
- `docs/openspecs/cross-agent-adapters/design.md`

**Changes:**
- [ ] Ghi hình thức người duy trì chọn ở phần 1 (D4), và lý do.
- [ ] Bố cục `adapters/`: thư mục nào cho agent nào, file nào. Agent nào chỉ cần một dòng tài liệu thì không có thư mục riêng (`AGENTS.md`, quy tắc 6).
- [ ] Luồng cài, kiểm tra lệch, đồng bộ và gỡ, kể cả chạy thử (dry-run), cho phạm vi project và personal (D6).
- [ ] Cách nhận thêm thư mục skill của một extension, và cách xử lý trùng tên.
- [ ] Định dạng bảng tương thích (D9).
- [ ] Fixture và prompt cho smoke test. Chọn 2 skill đại diện: một skill chỉ đọc, không mạng; một skill chạy script đi kèm. Chọn ca nào của mỗi skill.
- [ ] Nếu hình thức cần dependency mới: kết quả review theo B6 và R2, kèm phiên bản ghim.

**Verify:**
- [ ] Mỗi Scenario trong [specs.md](specs.md) có một chỗ trong design xử lý nó.

---

## Phase 3: Chiến lược và bảng tương thích

**Files:**
- `docs/architecture/cross-agent-compatibility.md`

**Changes:**
- [ ] Ghi chiến lược: nguồn duy nhất, phạm vi của adapter (D2), skill trung lập (D7), cách thêm một agent mới.
- [ ] Điền bảng tương thích từ dữ kiện phần 1. Ô chưa có smoke test ghi nguồn là tài liệu và trạng thái "chưa xác minh bằng smoke test".

**Verify:**
- [ ] Mỗi ô có nguồn và phiên bản (D9).

---

## Phase 4: Adapter từng agent

Mỗi agent là một phần con, xong một agent thì dừng chờ duyệt. Thứ tự đề xuất: Claude Code và Codex trước (đã có kinh nghiệm chạy trên hai agent này), rồi Gemini CLI, rồi Antigravity.

### 4a. Claude Code · 4b. Codex · 4c. Gemini CLI · 4d. Antigravity

**Files:**
- `adapters/<agent>/` theo design (nếu cần).

**Changes (mỗi agent):**
- [ ] Viết adapter theo design.
- [ ] Nếu có script: test thành công và thất bại trong thư mục tạm, chạy được bằng một lệnh (B7). Gồm: cài, chạy thử, kiểm tra lệch, gỡ, trùng tên, thiếu quyền ghi.
- [ ] Cài vào một repository fixture tạm. Chạy smoke test theo specs.md. Ghi kết quả vào bảng tương thích.
- [ ] Gỡ adapter. Xác nhận `git status` của fixture giống trước khi cài.
- [ ] Xác nhận thư mục home và cấu hình agent không bị đổi (so danh sách file trước và sau).

**Verify:**
- [ ] Smoke test đạt, hoặc ghi "không hỗ trợ" kèm bằng chứng.
- [ ] Không file nào của hook, settings, quyền, MCP hay memory bị tạo hoặc sửa.

---

## Phase 5: Rà skill trung lập với agent

**Files:**
- Báo cáo trong `docs/research/adapters-comparison.md` (mục riêng) hoặc file riêng, theo design.
- `skills/*`: chỉ sau khi được duyệt.

**Changes:**
- [ ] Liệt kê mọi dòng trong `skills/` nhắc tên, cờ, lệnh hay đường dẫn riêng của một agent, kèm file, số dòng và đề xuất (D7).
- [ ] Chờ duyệt danh sách.
- [ ] Sửa những dòng đã duyệt, nâng `metadata.version`, chạy `skills-ref validate` trên skill đã sửa.

**Verify:**
- [ ] Sau khi sửa, không còn dòng nào ngoài danh sách được duyệt giữ lại.

---

## Phase 6: Kiểm chứng trên 4 agent

**Files:**
- `evals/<skill-name>/<YYYY-MM-DD>-<agent>.md` cho 2 skill đại diện.

**Changes:**
- [ ] Chạy ca đã chọn của 2 skill đại diện trên mỗi agent, mức nhanh, theo [guide](../../guides/skill-evaluation.md). Ghi agent, phiên bản, model.
- [ ] Cập nhật bảng tương thích bằng kết quả.

**Verify:**
- [ ] 8 báo cáo (2 skill × 4 agent) có trong `evals/`, hoặc có lý do vì sao một lượt không chạy được.
- [ ] `skills-ref validate` đạt trên mọi skill đã sửa ở phần 5.

---

## Phase 7: Đóng

**Changes:**
- [ ] Cập nhật tài liệu liên quan: guide đánh giá (phụ lục A–B trỏ sang bảng tương thích), `CLAUDE.md` của repo nếu adapter Claude Code thay thế nó.
- [ ] Báo cáo ngắn cho người duy trì: điều đạt, điều "không hỗ trợ", việc để lại.
