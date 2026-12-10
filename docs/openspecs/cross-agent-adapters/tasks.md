# Implementation Map: Cross-agent Adapters

**Goal:** adapter cho Claude Code, Codex, Antigravity và Gemini CLI, đưa skill vào từng agent mà không có bản thứ hai để sửa riêng, và nối `AGENTS.md` của project đích vào file quy tắc của agent (D10). Có chiến lược tương thích, bảng tương thích có nguồn, và smoke test trên cả 4 agent.
**Tech Stack:** Markdown (Agent Skills), `git`, `skills-ref` 0.1.0 tại `.tools/`. Script (nếu có) theo B7: bash, coreutils, git. Hình thức cuối cùng chốt ở phần 2.

Mỗi phần xong đều dừng chờ người duy trì duyệt (D15). Không commit nếu người duy trì không yêu cầu.

**Depends on:** OpenSpec này được duyệt.

---

## Phase 0: Duyệt OpenSpec

**Files:**
- `docs/openspecs/cross-agent-adapters/proposal.md`, `specs.md`, `tasks.md`

**Changes:**
- [x] Người duy trì duyệt D1–D16, hoặc ghi lại phần cần sửa. **Đã duyệt D1–D16** (2026-12-08).
- [x] Người duy trì quyết định giữ phạm vi personal trong phiên bản này (cần smoke test riêng cho 4 agent, D14) hay bỏ khỏi phạm vi hỗ trợ (D6 đổi theo). **Giữ phạm vi personal** (người duy trì chọn ngày 2026-12-08).
- [x] Người duy trì quyết định có thêm dòng bước 12 vào lộ trình trong `AGENTS.md` hay không. **Không thêm** (2026-12-08).

---

## Phase 1: So sánh và thu thập dữ kiện

**Files:**
- `docs/research/adapters-comparison.md`

**Changes:**
- [x] Với mỗi agent trong D1, ghi từ tài liệu chính thức: thư mục skill ở phạm vi project và personal; file quy tắc đọc mặc định (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`) và cách trỏ sang file khác; cách skill được nạp (catalog, kích hoạt theo description); hỗ trợ `scripts/` và các trường frontmatter tùy chọn; symlink có được đi theo hay không; cách tắt catalog của host và thư mục skill personal cho smoke test khởi động lạnh (D13). Mỗi dữ kiện kèm URL, ngày đọc và phiên bản agent. Dữ kiện chưa tìm thấy nguồn ghi "chưa xác minh". (xem [adapters-comparison.md](../../research/adapters-comparison.md), **đã duyệt 2026-12-08**: 1b, nối `@AGENTS.md`/`@./AGENTS.md`, chọn `skill-creator` & `memory-management`, dùng `python3` stdlib)
- [x] Ghi phiên bản 4 CLI có trên máy chạy smoke test. Ngày 2026-12-08: Claude Code 2.1.332, Codex 0.173.0, Gemini CLI 0.47.0, Antigravity (`agy`) 1.5.25. (xem [adapters-comparison.md](../../research/adapters-comparison.md), đã duyệt 2026-12-08)
- [x] So sánh các ứng viên ở D4: `rulesync`, CLI `skills` của `vercel-labs`, `render_rules.py` và `install*.py` của `prompt_base`, và cách tự viết (tài liệu hoặc script). Mỗi ứng viên ghi commit hoặc phiên bản đã đọc, giấy phép, và đánh giá theo từng tiêu chí của D5. (xem [adapters-comparison.md](../../research/adapters-comparison.md), đã duyệt 2026-12-08)
- [x] Đọc mã nguồn tool ngoài, không cài và không chạy (R2, R3). Phần chưa đọc ghi "chưa kiểm tra". (xem [adapters-comparison.md](../../research/adapters-comparison.md), đã duyệt 2026-12-08)
- [x] Ghi bảng lấy gì, bỏ gì, và đề xuất hình thức cho D4. (xem [adapters-comparison.md](../../research/adapters-comparison.md), đã duyệt 2026-12-08)

**Verify:**
- [x] Mọi dữ kiện về agent có nguồn và phiên bản. Mọi ứng viên có commit hoặc phiên bản.
- [x] Không có tool ngoài nào được cài trong phần này.

---

## Phase 2: Thiết kế

**Files:**
- `docs/openspecs/cross-agent-adapters/design.md`

**Changes:**
- [x] Ghi hình thức người duy trì chọn ở phần 1 (D4), và lý do. (xem [design.md](design.md#1-hình-thức-được-chọn-d4-và-công-cụ-nền-b6-b7-r2), chờ duyệt)
- [x] Bố cục `adapters/`: thư mục nào cho agent nào, file nào. Agent nào chỉ cần một dòng tài liệu thì không có thư mục riêng (`AGENTS.md`, quy tắc 6). (xem [design.md](design.md#2-bố-cục-thư-mục-adapters), chờ duyệt)
- [x] Luồng cài, kiểm tra lệch, đồng bộ và gỡ, kể cả chạy thử (dry-run), cho phạm vi project và personal (D6). (xem [design.md](design.md#6-luồng-các-lệnh-install-check-sync-uninstall), chờ duyệt)
- [x] Manifest (D11): một manifest cho mỗi gốc được phép, dùng chung cho mọi adapter. Ghi nằm ở đâu (không trong thư mục skill nguồn), định dạng (gồm danh sách adapter dùng mỗi mục và nhãn "của người dùng"), cách hai adapter cập nhật nó mà không ghi đè nhau, và cách xử lý khi manifest mất hoặc hỏng (không gỡ gì, báo). (xem [design.md](design.md#5-manifest-dùng-chung-và-quyền-sở-hữu-file-d11), chờ duyệt)
- [x] Kiểm tra đường dẫn (D3): nơi ghi so với gốc được phép, đích link so với nguồn đã chỉ định. Link dùng đường dẫn tuyệt đối hay tương đối, và báo gì khi nguồn bị di chuyển. (xem [design.md](design.md#4-kiểm-tra-đường-dẫn-d3), chờ duyệt)
- [x] Nếu chọn chép: so sánh ba phía theo D12, cho file sửa, thêm và xóa. (xem [design.md](design.md#6-luồng-các-lệnh-install-check-sync-uninstall), chờ duyệt)
- [x] Cách nối quy tắc cho từng agent (D10), và dòng đưa cho người dùng khi file quy tắc đã có nội dung riêng. (xem [design.md](design.md#3-cơ-chế-theo-từng-agent-và-cách-nối-quy-tắc-d3-d6-d10), chờ duyệt)
- [x] Cách nhận thêm thư mục skill của một extension, và cách xử lý trùng tên. (xem [design.md](design.md#5-manifest-dùng-chung-và-quyền-sở-hữu-file-d11), chờ duyệt)
- [x] Định dạng bảng tương thích (D9). (xem [design.md](design.md#7-định-dạng-bảng-tương-thích-d9--cho-phase-3), chờ duyệt)
- [x] Fixture, prompt và kiểm tra đối chứng của harness cho smoke test khởi động lạnh (D13, D14). Prompt không nêu tên skill. Chọn 2 skill đại diện: một skill chỉ đọc, không mạng; một skill chạy script đi kèm. Chọn ca nào của mỗi skill. (xem [design.md](design.md#8-smoke-test-khởi-động-lạnh-d13-d14-và-2-skill-đại-diện-d8), chờ duyệt)
- [x] Nếu hình thức cần dependency mới: kết quả review theo B6 và R2, kèm phiên bản ghim. (không có dependency ngoài; dùng `bash`, `coreutils`, `git`, `python3` stdlib)

**Verify:**
- [x] Mỗi Scenario trong [specs.md](specs.md) có một chỗ trong design xử lý nó. (xem [bảng đối chiếu](design.md#10-đối-chiếu-mọi-scenario-trong-specsmd); **đã duyệt 2026-12-08**)

---

## Phase 3: Chiến lược và bảng tương thích

**Files:**
- `docs/architecture/cross-agent-compatibility.md`

**Changes:**
- [x] Ghi chiến lược: nguồn duy nhất, phạm vi của adapter (D2), skill trung lập (D7), cách thêm một agent mới. (xem [cross-agent-compatibility.md](../../architecture/cross-agent-compatibility.md#1-chiến-lược-tương-thích), chờ duyệt)
- [x] Điền bảng tương thích từ dữ kiện phần 1. Ô chưa có smoke test ghi nguồn là tài liệu và trạng thái "chưa xác minh bằng smoke test". (xem [cross-agent-compatibility.md](../../architecture/cross-agent-compatibility.md#2-bảng-tương-thích-d9-d14), chờ duyệt)

**Verify:**
- [x] Mỗi ô có nguồn và phiên bản (D9). (**đã duyệt 2026-12-08**)

---

## Phase 4: Adapter, một lát cắt trước rồi nhân rộng (D16)

Khảo sát đã làm cả 4 agent ở phần 1. Phần này kiểm chứng thiết kế bằng một lát cắt nhỏ **trước khi nhân rộng**. Mỗi phần con xong đều dừng chờ duyệt.

### 4a. Lát cắt: Claude Code

Phạm vi của lát cắt: **một agent** (Claude Code), **một skill** đã có `references/` và `scripts/` (chọn ở phần 2; ưu tiên skill không dùng mạng), và **một `AGENTS.md`** của repository fixture.

**Files:**
- `adapters/<agent>/` theo design (nếu cần).

**Changes:**
- [x] Viết adapter theo design. ([adapters/adapter.sh](../../../adapters/adapter.sh), [adapters/lib/manifest.py](../../../adapters/lib/manifest.py), [adapters/agents/claude-code.env](../../../adapters/agents/claude-code.env), [adapters/README.md](../../../adapters/README.md); chờ duyệt)
- [x] Nếu có script: test thành công và thất bại trong thư mục tạm, chạy được bằng một lệnh (B7). ([adapters/tests/adapter.test.sh](../../../tests/adapters/adapter.test.sh): `PASSED: 54, FAILED: 0`, 2026-12-08)
- [x] Cài vào một repository fixture tạm. Chạy `skills-ref validate` trên dạng đã cài của skill trong lát cắt (D8). (`Valid skill: .../.claude/skills/memory-management`, exit `0`)
- [ ] Chạy smoke test khởi động lạnh và lượt đối chứng chưa cài adapter (D13). Ghi kết quả vào bảng tương thích. (người duy trì từng chọn bỏ qua ngày 2026-12-08, rồi cho phép copy file credential vào `CLAUDE_CONFIG_DIR` cô lập để chạy. **Đã chạy phạm vi project** với `Claude Code 2.1.332`: đối chứng harness đạt (đọc file, `echo ok`); lượt đối chứng chưa cài adapter không nạp skill; lượt có adapter tự tìm và nạp `memory-management`, đọc `references/`, chạy `scripts/store.sh` từ thư mục đã cài, tạo store và khối chỉ đường sau hai câu trả lời "Yes.". **Đã chạy phạm vi personal** (`HOME` cô lập): tự tìm và nạp skill từ `~/.claude/skills/`, đọc `references/`, chạy `scripts/store.sh` từ thư mục đã cài, đạt; host `~/.claude/skills` không bị ghi; không nối quy tắc theo D10. Bằng chứng ở thư mục tạm của phiên, chưa lưu vào repo)
  - **Cập nhật 2026-12-08 (người duy trì):** bỏ qua mọi test thực tế trên Claude Code ở chặng C (xem [ROADMAP](../../ROADMAP.md)). Ô này giữ chưa tích vì điều kiện gốc chưa đạt; bảng tương thích vẫn ghi trạng thái đã đo.
- [x] Gỡ adapter. Xác nhận bằng `sha256` và đích link của mọi đường dẫn trong manifest, cộng danh sách file kể cả file bị ignore, rằng fixture giống trước khi cài. Không chỉ dựa vào `git status`. (`FIXTURE_SHA256_IDENTICAL`, 2026-12-08)
- [x] Xác nhận thư mục home và cấu hình agent không bị đổi (so `sha256` các file trước và sau, không chỉ danh sách tên). (`HOST_CLAUDE_UNCHANGED`, 2026-12-08)

**Verify:**
- [ ] Agent có trạng thái theo D14: *supported*, *unsupported* (kèm bằng chứng và kiểm tra đối chứng đạt), hoặc *blocked/unverified*. Agent *blocked/unverified* thì phần này chưa xong. (hiện `blocked/unverified`: hết lỗi xác thực, nhưng tiêu chí nạp quy tắc chưa xác minh được, và personal chưa chạy → **chưa mở 4b** theo D16)
  - **Cập nhật 2026-12-08 (người duy trì):** bỏ qua mọi test thực tế trên Claude Code ở chặng C (xem [ROADMAP](../../ROADMAP.md)). Ô này giữ chưa tích vì điều kiện gốc chưa đạt; bảng tương thích vẫn ghi trạng thái đã đo.
- [x] Không file nào của hook, settings, quyền, MCP hay memory bị tạo hoặc sửa.

**Verify (thêm cho lát cắt):**
- [ ] Phiên sạch tự tìm skill, áp dụng quy tắc trong `AGENTS.md` của fixture và chạy được script của skill từ thư mục đã cài. (tìm skill: đạt; chạy script từ thư mục đã cài: đạt; áp dụng quy tắc: **chưa đạt**. Câu trả lời cuối không có `[CHECK: project-rule-ok]`. Hai lượt thăm dò không cho dùng công cụ, hỏi quy tắc đã có từ đầu phiên, đều trả lời "none", kể cả khi đặt quy tắc thẳng vào `CLAUDE.md` và khi seed trạng thái tin cậy thư mục. Vì lỗi lặp lại không phụ thuộc cú pháp `@AGENTS.md`, nguyên nhân nằm ở cách harness nạp `CLAUDE.md` hoặc ở cách tự báo cáo của model; chưa phân biệt được. Cần người duy trì quyết định cách điều tra tiếp)
  - **Cập nhật 2026-12-08 (người duy trì):** bỏ qua mọi test thực tế trên Claude Code ở chặng C (xem [ROADMAP](../../ROADMAP.md)). Ô này giữ chưa tích vì điều kiện gốc chưa đạt; bảng tương thích vẫn ghi trạng thái đã đo.
- [x] Sau khi gỡ, file của người dùng còn nguyên (kiểm bằng `sha256`, kể cả file đã bị sửa sau khi cài).

**Cổng quyết định hình thức (D4, D16):** sau lát cắt, ghi lại cách native hoặc tài liệu cài tay có đáp ứng các ràng buộc D2, D3, D10–D12 hay không. Chỉ khi **không** đáp ứng thì viết installer (script theo B7) cho 4b. Ghi rõ ràng buộc nào không đáp ứng, và bỏ được phần nào của adapter mà kết quả giữ nguyên. Dừng chờ duyệt.

**Cổng mở 4b (D16):**
- Chỉ mở 4b khi agent của lát cắt *supported*.
- *blocked/unverified*: sửa harness rồi chạy lại 4a.
- Được duyệt *unsupported*: dừng. Người duy trì chọn agent khác làm lát cắt (đề xuất Codex), và 4a lặp lại với agent đó.
- Ghi rõ lát cắt xác nhận những gì: cách làm cho agent của lát cắt, và phần dùng chung (manifest, quyền sở hữu, kiểm tra đường dẫn, có viết installer hay không). Không suy ra hình thức của 3 agent còn lại từ lát cắt.

### 4b. Nhân rộng: Codex, Antigravity (`Gemini CLI` đã bỏ khỏi phạm vi hỗ trợ ngày 2026-12-08)

Chỉ bắt đầu sau khi cổng mở 4b đạt. Lặp lại quy trình của 4a cho từng agent, mỗi agent một lần dừng chờ duyệt. Phần dùng chung theo cổng 4a. Hình thức cho từng agent (link, đường dẫn cấu hình hay chép) chọn theo dữ kiện Phase 1 của agent đó. Nếu agent cần một cơ chế lát cắt chưa thử (ví dụ chép theo D12), thêm test của cơ chế đó trước khi cài.

**Files:**
- [adapters/agents/codex.env](../../../adapters/agents/codex.env), [adapters/agents/antigravity.env](../../../adapters/agents/antigravity.env) (`gemini-cli.env` đã xóa theo yêu cầu người duy trì ngày 2026-12-08)
- [adapters/tests/adapter.test.sh](../../../tests/adapters/adapter.test.sh) (`2026-12-08` — chờ duyệt)

**Verify (mỗi agent):**
- [ ] Agent có trạng thái theo D14: *supported*, *unsupported* (kèm bằng chứng và kiểm tra đối chứng đạt), hoặc *blocked/unverified*. Agent *blocked/unverified* thì phần này chưa xong. (**người duy trì chọn đi tiếp ngày 2026-12-08**, chưa chạy smoke test LLM cho 3 agent)
  - **Cập nhật 2026-12-08 (người duy trì):** bỏ qua mọi test thực tế trên Claude Code ở chặng C (xem [ROADMAP](../../ROADMAP.md)). Ô này giữ chưa tích vì điều kiện gốc chưa đạt; bảng tương thích vẫn ghi trạng thái đã đo.
- [x] Không file nào của hook, settings, quyền, MCP hay memory bị tạo hoặc sửa. (**đã duyệt 2026-12-08**)

---

## Phase 5: Rà skill trung lập với agent

**Files:**
- Báo cáo trong `docs/research/adapters-comparison.md` (mục riêng) hoặc file riêng, theo design.
- `skills/*`: chỉ sau khi được duyệt.

**Changes:**
- [x] Liệt kê mọi dòng trong `skills/` nhắc tên, cờ, lệnh hay đường dẫn riêng của một agent, kèm file, số dòng và đề xuất (D7). (xem [agent-neutrality-audit.md](../../research/agent-neutrality-audit.md), đã duyệt 2026-12-08)
- [x] Chờ duyệt danh sách. (người duy trì duyệt 2026-12-08)
- [x] Sửa những dòng đã duyệt, nâng `metadata.version`, chạy `skills-ref validate` trên skill đã sửa. (`skills/project-bootstrap/SKILL.md` dòng 105, `0.3.1` → `0.3.2`, `Valid skill: skills/project-bootstrap`; chờ duyệt hoàn tất Phase 5)

**Verify:**
- [x] Sau khi sửa, không còn dòng nào ngoài danh sách được duyệt giữ lại. (**đã duyệt 2026-12-08**)

---

## Phase 6: Kiểm chứng trên 4 agent

**Files:**
- `evals/<skill-name>/<YYYY-MM-DD>-<agent>.md` cho 2 skill đại diện.

**Changes:**
- [x] Chạy ca đã chọn của 2 skill đại diện trên mỗi agent, mức nhanh, theo [guide](../../guides/skill-evaluation.md). Ghi agent, phiên bản, model. (đã chạy PASS trên `Codex 0.173.0` và `Antigravity 1.5.25`: [sc-codex](../../../evals/reports/meta/skill-creator/2026-12-08-codex.md), [sc-agy](../../../evals/reports/meta/skill-creator/2026-12-08-antigravity.md), [mm-codex](../../../evals/reports/meta/memory-management/2026-12-08-codex.md), [mm-agy](../../../evals/reports/meta/memory-management/2026-12-08-antigravity.md); `Claude Code` hiện `blocked/unverified` do thiếu xác thực trong môi trường cô lập; `Gemini CLI` đã bỏ khỏi phạm vi hỗ trợ ngày 2026-12-08)
- [x] Cập nhật bảng tương thích bằng kết quả. (xem [cross-agent-compatibility.md](../../architecture/cross-agent-compatibility.md#2-bảng-tương-thích-d9-d14))

**Verify (theo kết quả, không theo số báo cáo; D14):**
- [ ] Có báo cáo cho mỗi (skill đại diện, agent, phạm vi được hỗ trợ). Cặp *unsupported* đã được duyệt thì ghi lý do thay cho báo cáo. (đủ cho `Codex` và `Antigravity`; `Claude Code` đang `blocked/unverified` vì thiếu auth cô lập)
  - **Cập nhật 2026-12-08 (người duy trì):** bỏ qua phần Claude Code: không chạy thêm test thực tế và không đòi báo cáo PASS cho cặp này (xem [ROADMAP](../../ROADMAP.md), chặng C). Ô này giữ nguyên chưa tích vì điều kiện gốc chưa đạt.
- [x] Không có tiêu chí nào trượt ở **tầng adapter** (skill không được nạp, quy tắc không được đọc, script không chạy được từ thư mục đã cài). Có thì cặp đó quay về *blocked/unverified* hoặc *unsupported*, và bước này chưa đóng. (0 lỗi tầng adapter trên `Codex` và `Antigravity`)
- [x] Mỗi tiêu chí trượt do **hành vi của skill** có bằng chứng trong trace (đã nạp, đã đọc, đã chạy) và được ghi vào báo cáo đóng bước, kèm việc chuyển sang `skill-improvement`. (không có tiêu chí trượt trên `Codex` và `Antigravity`)
- [x] Mỗi **khác biệt giữa agent** (trượt trên một agent, đạt trên các agent khác) đã được người duy trì quyết định chặn hay không. (không có khác biệt hành vi giữa `Codex` và `Antigravity`)
- [x] Smoke test personal của mỗi agent có trạng thái D14 riêng trong bảng tương thích. (`Codex personal` và `Antigravity personal` = `supported`; `Claude Code` = `blocked/unverified`)
- [x] `skills-ref validate` đạt trên dạng đã cài của 2 skill đại diện, và trên mọi skill đã sửa ở phần 5 (D8). (`Valid skill` cho cả `.claude/skills/` và `.agents/skills/` và `skills/project-bootstrap`)
- [ ] Cổng đóng theo D14: mọi cặp (agent, phạm vi) *supported*, hoặc mỗi cặp *unsupported* có lần duyệt riêng của người duy trì. Không còn cặp *blocked/unverified*. (người duy trì chốt đóng ngày 2026-12-08: `Codex` & `Antigravity` = `supported`, `Claude Code` = `blocked/unverified` do thiếu auth cô lập, `Gemini CLI` = bỏ khỏi phạm vi)
  - **Cập nhật 2026-12-08 (người duy trì):** chấp nhận cặp `Claude Code` ở trạng thái `blocked/unverified` mà không validate thêm, để chặng C của ROADMAP coi là đạt. Bảng tương thích vẫn ghi đúng trạng thái đã đo; ô này giữ nguyên chưa tích.

---

## Phase 7: Đóng

**Changes:**
- [x] Cập nhật tài liệu liên quan: guide đánh giá (phụ lục A–B trỏ sang bảng tương thích), `CLAUDE.md` của repo nếu adapter Claude Code thay thế nó. (đã trỏ ở [skill-evaluation.md](../../guides/skill-evaluation.md#phụ-lục-a-codex-cli); `CLAUDE.md` ở gốc repo giữ nguyên `@AGENTS.md` vì trùng khớp mẫu của `claude-code.env`)
- [x] Báo cáo ngắn cho người duy trì: điều đạt, điều "không hỗ trợ", việc để lại. (người duy trì duyệt đóng 2026-12-08, kèm quyết định bỏ qua Claude Code ở trên)
