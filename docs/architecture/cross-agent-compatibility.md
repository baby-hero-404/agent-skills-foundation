# Chiến lược và Bảng tương thích Đa Agent (Cross-agent Compatibility)

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 5: Expected Deliverables ("Cross-agent Compatibility Strategy"), Architecture Requirements ("5. Adapters: lớp tương thích với từng AI agent"), Core Objectives ("Đảm bảo tính tương thích giữa nhiều coding agent"), Success Criteria ("Published skills có thể được bổ sung, thay thế hoặc cập nhật mà không phá vỡ toàn bộ hệ thống"). Phase 3 của [OpenSpec Cross-agent Adapters](../openspecs/cross-agent-adapters/tasks.md#phase-3-chiến-lược-và-bảng-tương-thích). |
| Đầu vào | [adapters-comparison.md](../research/adapters-comparison.md) (đã duyệt), [design.md](../openspecs/cross-agent-adapters/design.md) (đã duyệt 2026-12-08). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08; Phase 3). |

## 1. Chiến lược tương thích

### 1.1. Nguồn duy nhất (Single Source of Truth, D3)

- `skills/` (của Foundation) và thư mục skill của các extension là **nguồn duy nhất**. Không tạo bản sao thứ hai để chỉnh sửa riêng cho từng agent.
- Adapter ưu tiên dùng cơ chế trỏ trực tiếp tới nguồn (symlink hoặc manifest trỏ đường dẫn như `.agents/skills.json`).
- Chỉ dùng bản chép khi agent không hỗ trợ trỏ nguồn (sẽ xác minh qua smoke test ở Phase 4). Khi dùng bản chép, mọi cập nhật đi qua lệnh đồng bộ ba phía (D12: nguồn hiện tại, bản chép hiện tại, snapshot lúc cài/đồng bộ cuối trong manifest) để không ghi đè thay đổi tại chỗ của người dùng.
- `evals/` không nằm trong luồng kích hoạt runtime của skill; adapter không sao chép hay sửa file trong thư mục skill nguồn.

### 1.2. Phạm vi của Adapter (D2, D6, D10, D11)

- **Chỉ quản lý skill và nối file quy tắc:** Adapter chỉ đưa đường dẫn skill vào nơi agent tìm thấy và nối `AGENTS.md` sẵn có của project đích vào file quy tắc agent đọc (`CLAUDE.md` chứa `@AGENTS.md`).
- **Không đụng điều khiển của agent (D2):** Không tạo, sửa hoặc đồng bộ hooks, `settings.json`, quyền (permissions), MCP servers hay memory riêng của agent.
- **Không sửa `AGENTS.md` của project đích (D10):** Project không có `AGENTS.md` thì chỉ cài skill và báo; không tự tạo `AGENTS.md` và không chép `AGENTS.md` của Foundation sang.
- **Phạm vi mặc định là `project` (D6):** Cài ở phạm vi `personal` (`$HOME`) chỉ thực hiện khi người dùng yêu cầu rõ, báo trước toàn bộ đường dẫn sẽ ghi, và **chỉ cài skill** (không nối file quy tắc toàn cục).
- **Ngoại lệ cho hai ý trên (người duy trì duyệt 2026-12-16; đã implement, có test, chưa smoke test):** khi người dùng chọn rõ, adapter ghi khối `working-principles` vào `AGENTS.md` của project hoặc file quy tắc toàn cục của agent, theo D3 của [working-principles](../openspecs/working-principles/proposal.md). Cài mặc định không đổi.
- **Quyền sở hữu và gỡ an toàn (D11):** Mọi gốc được phép dùng chung một manifest để theo dõi mục nào do adapter tạo và nhiều adapter cùng dùng chung (như `.agents/skills/`). Mục `"của người dùng"` hoặc mục đã bị sửa đổi ngoài manifest không bao giờ bị xóa khi gỡ.

### 1.3. Skill trung lập với agent (D7)

- Phần thân và tài nguyên trong `skills/` giữ **trung lập với agent**: không hardcode tên CLI, cờ dòng lệnh, đường dẫn cấu hình hay tên công cụ riêng của một agent trong chỉ dẫn thực thi.
- **Ngoại lệ duy nhất:** Tên file quy tắc đặc thù mà skill cần nhận diện như dữ liệu đầu vào (ví dụ `rule-discovery` đọc `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`).
- Mọi khác biệt về đường dẫn cài đặt, cách nối quy tắc, hoặc hạn chế phiên bản của từng agent nằm hoàn toàn trong `adapters/` và bảng tương thích bên dưới. Không sửa `skills/` để chiều riêng một agent; nếu phát hiện chỗ gắn với agent trong `skills/`, xử lý qua quy trình rà duyệt (Phase 5).

### 1.4. Cách thêm một agent mới

Theo D1 của [proposal.md](../openspecs/cross-agent-adapters/proposal.md#decisions), việc thêm agent ngoài 3 agent nền hiện hỗ trợ (`Claude Code`, `Codex CLI`, `Antigravity`; `Gemini CLI` đã được người duy trì loại bỏ ngày 2026-12-08) thực hiện bằng một OpenSpec riêng theo quy trình 4 bước:

1. **Khảo sát dữ kiện chính thức:** Ghi rõ thư mục skill (`project` & `personal`), file quy tắc mặc định và cách import/nối, hỗ trợ `scripts/`, các trường frontmatter tùy chọn, hành vi với symlink, và cách cô lập cho smoke test khởi động lạnh (kèm URL tài liệu và phiên bản CLI).
2. **Bổ sung cấu hình nhẹ trong `adapters/agents/`:** Thêm file `<agent>.env` theo chuẩn thiết kế trong [design.md](../openspecs/cross-agent-adapters/design.md#2-bố-cục-thư-mục-adapters) (chỉ chọn `symlink`, `copy` + D12, hoặc cơ chế native tương ứng; không đụng D2).
3. **Bổ sung test & smoke test D13:** Chạy bộ test tự động (`adapters/tests/adapter.test.sh`) và smoke test khởi động lạnh + lượt đối chứng cho cả phạm vi `project` và `personal` (D6, D14).
4. **Cập nhật bảng tương thích:** Chỉ chuyển trạng thái sang `supported` khi smoke test đạt và có báo cáo kiểm chứng kèm phiên bản cụ thể.

---

## 2. Bảng tương thích (D9, D14)

> **Quy ước trạng thái (D14):** Ở thời điểm Phase 3, mọi cặp `(agent, phạm vi)` chưa chạy smoke test khởi động lạnh (thuộc Phase 4) đều ghi trạng thái `blocked/unverified` (*chưa xác minh bằng smoke test*), và mỗi ô ghi rõ nguồn tài liệu chính thức cùng phiên bản CLI kiểm tra ngày `2026-12-08`.

| Agent | Phạm vi | Trạng thái (D14) | Thư mục skill | File quy tắc | Cơ chế cài | Hỗ trợ `scripts/` | Frontmatter tùy chọn | Symlink | Phiên bản & Ngày | Nguồn / Bằng chứng |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Claude Code** | `project` | `blocked/unverified` *(smoke test 2026-12-08, `2.1.332`, xác thực bằng file credential copy vào `CLAUDE_CONFIG_DIR` cô lập với sự cho phép của người duy trì: đối chứng harness đạt; skill tự được tìm và nạp từ `.claude/skills/memory-management`, đọc `references/`, chạy `scripts/store.sh` từ thư mục đã cài; lượt đối chứng chưa cài adapter không nạp skill. **Chưa xác minh được việc nạp quy tắc**: agent không thấy quy tắc của fixture kể cả khi đặt thẳng vào `CLAUDE.md`, và câu trả lời cuối không có `[CHECK: project-rule-ok]`)* | `.claude/skills/<name>/SKILL.md` *(nguồn: [skills.md](https://code.claude.com/docs/en/skills.md), `2.1.332`)* | `CLAUDE.md` chứa `@AGENTS.md` (`v2.1.277+` đọc `AGENTS.md` khi không có `CLAUDE.md` ở CWD/cha) *(nguồn: [memory.md](https://code.claude.com/docs/en/memory.md), `2.1.332`)* | `symlink` *(theo [design.md](../openspecs/cross-agent-adapters/design.md#3-cơ-chế-theo-từng-agent-và-cách-nối-quy-tắc-d3-d6-d10))* | Có (`${CLAUDE_SKILL_DIR}`) *(nguồn: [skills.md](https://code.claude.com/docs/en/skills.md), `2.1.332`)* | Chấp nhận `license`, `compatibility`, `metadata`, `allowed-tools` *(nguồn: [skills.md](https://code.claude.com/docs/en/skills.md), `2.1.332`)* | Có *(nguồn: [skills.md](https://code.claude.com/docs/en/skills.md), `2.1.332`)* | `2.1.332` (2026-12-08) | Adapter test `54/54` PASS; `skills-ref validate` PASS; smoke test cô lập `blocked/unverified` (`Not logged in · Please run /login` trong `CLAUDE_CONFIG_DIR` riêng) |
| **Claude Code** | `personal` | `blocked/unverified` *(smoke test 2026-12-08, `2.1.332`, `HOME` và `CLAUDE_CONFIG_DIR` cô lập: skill tự được tìm và nạp từ `~/.claude/skills/memory-management`, đọc `references/`, chạy `scripts/store.sh` từ thư mục đã cài; đối chứng chưa cài adapter không nạp skill; máy host không bị ghi. Tiêu chí kỹ thuật của personal đạt, chưa chốt `supported` vì cặp (agent, phạm vi) chờ người duy trì quyết định cùng cặp `project`)* | `~/.claude/skills/<name>/SKILL.md` *(nguồn: [skills.md](https://code.claude.com/docs/en/skills.md), `2.1.332`)* | Không nối (D10) *(tài liệu: `~/.claude/CLAUDE.md` trong [memory.md](https://code.claude.com/docs/en/memory.md), `2.1.332`)* | `symlink` *(theo [design.md](../openspecs/cross-agent-adapters/design.md#3-cơ-chế-theo-từng-agent-và-cách-nối-quy-tắc-d3-d6-d10))* | Có (`${CLAUDE_SKILL_DIR}`) *(nguồn: [skills.md](https://code.claude.com/docs/en/skills.md), `2.1.332`)* | Chấp nhận `license`, `compatibility`, `metadata`, `allowed-tools` *(nguồn: [skills.md](https://code.claude.com/docs/en/skills.md), `2.1.332`)* | Có *(nguồn: [skills.md](https://code.claude.com/docs/en/skills.md), `2.1.332`)* | `2.1.332` (2026-12-08) | Tài liệu chính thức ([adapters-comparison.md](../research/adapters-comparison.md)); chưa chạy smoke test Phase 4a |
| **Codex CLI** | `project` | **`supported`** *(smoke test D13 đạt)* | `.agents/skills/<name>/SKILL.md` *(nguồn: `learn.chatgpt.com/docs/build-skills` & smoke test, `0.173.0`)* | `AGENTS.md` trực tiếp (không tạo file mới) *(nguồn: smoke test `0.173.0`)* | `symlink` *(đã xác minh `0.173.0` đi theo symlink)* | Có *(đã chạy `scripts/store.sh`)* | Chưa xác minh từ tài liệu chính thức (ngoài `name`, `description`; `0.173.0`) | **Có** *(xác minh trên `0.173.0`)* | `0.173.0` (2026-12-08) | Smoke test D13 PASS; quick eval PASS ([skill-creator](../../evals/reports/meta/skill-creator/2026-12-08-codex.md), [memory-management](../../evals/reports/meta/memory-management/2026-12-08-codex.md)) |
| **Codex CLI** | `personal` | **`supported`** *(smoke test D13 đạt)* | `~/.agents/skills/<name>/SKILL.md` *(nguồn: smoke test `0.173.0`)* | Không nối (D10) | `symlink` *(đã xác minh `0.173.0` đi theo symlink)* | Có *(đã chạy `scripts/store.sh`)* | Chưa xác minh từ tài liệu chính thức (`0.173.0`) | **Có** *(xác minh trên `0.173.0`)* | `0.173.0` (2026-12-08) | Smoke test personal D13 PASS (`$HOME/.agents/skills/memory-management`, `0.173.0`) |
| **Antigravity** | `project` | **`supported`** *(smoke test D13 đạt)* | `.agents/skills/<name>/SKILL.md` (và `.agents/skills.json`) *(nguồn: [customization-discovery.md](https://antigravity.google/docs/customization-discovery.md) & smoke test, `1.5.25`)* | `AGENTS.md` trực tiếp (không tạo file mới) *(nguồn: smoke test `1.5.25`)* | `symlink` *(đã xác minh `1.5.25` đi theo symlink)* | Có *(đã chạy `scripts/store.sh`)* | Chưa xác minh hành vi riêng (`1.5.25`) | **Có** *(xác minh trên `1.5.25`)* | `1.5.25` (2026-12-08) | Smoke test D13 PASS; quick eval PASS ([skill-creator](../../evals/reports/meta/skill-creator/2026-12-08-antigravity.md), [memory-management](../../evals/reports/meta/memory-management/2026-12-08-antigravity.md)) |
| **Antigravity** | `personal` | **`supported`** *(smoke test D13 đạt)* | `~/.gemini/config/skills/<name>/SKILL.md` (App & CLI; **không** đọc `~/.agents/skills/`) *(nguồn: [customization-discovery.md](https://antigravity.google/docs/customization-discovery.md) & smoke test, `1.5.25`)* | Không nối (D10) | `symlink` *(đã xác minh `1.5.25` đi theo symlink)* | Có *(đã chạy `scripts/store.sh`)* | Chưa xác minh hành vi riêng (`1.5.25`) | **Có** *(xác minh trên `1.5.25`)* | `1.5.25` (2026-12-08) | Smoke test personal D13 PASS (`$HOME/.gemini/config/skills/memory-management`, `1.5.25`) |


### 2.1. Giới hạn quan sát khi dùng skill

Các dòng dưới đây ghi điều thấy khi chạy skill trên agent thật. Chúng không đổi cột "Trạng thái (D14)" của bảng trên. Nguồn: [nhật ký M1.2](../research/trials/2026-12-12-m1-2-example-trial.md).

| Agent | Phiên bản & Ngày | Giới hạn | Cách làm | Nguồn |
| --- | --- | --- | --- | --- |
| **Codex CLI** | `0.175.0`, 2026-12-12 (một lần chạy cho mỗi bước) | Danh sách skill Codex đưa cho model chỉ có tên và đường dẫn, không có `description`, kể cả skill dựng sẵn của Codex. Vì vậy một câu hỏi tự nhiên không kích hoạt skill: `project-analysis` không chạy, agent tự đọc repository. Gọi đúng tên (`$project-analysis`) thì skill chạy. | Với Codex, gọi skill bằng `$<tên-skill>` thay vì trông vào việc tự khớp từ `description`. Hướng dẫn ví dụ nên nhắc điều này. | S1 trong [nhật ký M1.2](../research/trials/2026-12-12-m1-2-example-trial.md#vướng-mắc-đã-ghi) |
| **Codex CLI**, trong container | `0.175.0`, 2026-12-12 | Cài bằng symlink không dùng được vì đường dẫn đích nằm ngoài thư mục được mount. | Cài bằng `adapter.sh install … --mode copy`. | S4 trong cùng nhật ký |
| **Claude Code**, quy tắc của project | `2.1.334`, 2026-12-13 (một lần chạy) | Không phải giới hạn: trên một project thật, `claude -p` ở chế độ `plan`, với `CLAUDE.md` chỉ chứa `@AGENTS.md`, trả lời đúng lệnh phải pass và hai tệp không được sửa, đều chỉ có trong `AGENTS.md`. Đây là lần đầu thấy việc nạp quy tắc chạy được. Khác smoke test 2026-12-08: cấu hình Claude Code thường của máy, không phải `CLAUDE_CONFIG_DIR` cô lập. | Không cần cách làm riêng. Cột "Trạng thái (D14)" giữ `blocked/unverified` cho tới khi người duy trì quyết định có chạy lại smoke test cô lập hay chấp nhận lần quan sát này. | [Nhật ký M1.3](../research/trials/2026-12-13-m1-3-real-project-trial.md), mục "Giai đoạn 4" |
