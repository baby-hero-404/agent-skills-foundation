# R1 · File quy tắc mà từng agent luôn nạp

**Đã duyệt (người duy trì, 2026-12-16) · 2026-12-16 · Linux x86-64** · [VISION](../VISION.md) mục 5 ("Đảm bảo tính tương thích giữa nhiều coding agent"). Phase 0 của [working-principles](../openspecs/working-principles/tasks.md#phase-0-research-người-duy-trì-hoặc-agent-được-giao-một-lượt), đầu vào của D3. Kế thừa [adapters-comparison.md](adapters-comparison.md) (2026-12-08) và kiểm lại tài liệu chính thức ngày 2026-12-16.

**Kết luận.** Ở scope `project`, cả ba agent đọc được `AGENTS.md` ở gốc repository (Claude Code qua `CLAUDE.md` có `@AGENTS.md` mà adapter đã tạo). Ở scope `personal`, mỗi agent có một chỗ khác nhau. Claude Code có thư mục rule toàn cục, nên adapter ghi **một tệp riêng** thay vì sửa `~/.claude/CLAUDE.md` của người dùng. Codex và Antigravity chỉ có file toàn cục dùng chung, nên adapter ghi khối giữa marker vào file đó. Chưa agent nào được smoke test với khối; mọi ô dưới đây là theo tài liệu.

## 1. Bảng

Phiên bản trên máy kiểm: Claude Code `2.1.332`, Codex CLI `0.177.0`, Antigravity (`agy`) `1.5.31`.

| Agent | Scope | File được nạp mọi phiên | Ghép với scope khác | Giới hạn | Nguồn |
| --- | --- | --- | --- | --- | --- |
| Claude Code | `project` | `./CLAUDE.md` hoặc `./.claude/CLAUDE.md`. `AGENTS.md` chỉ được đọc thẳng khi không có `CLAUDE.md` nào ở thư mục hiện tại hay thư mục cha; có `CLAUDE.md` thì phải import `@AGENTS.md` | Mọi file được nối vào context, không file nào thay file nào. Rule của user nạp trước rule của project; mâu thuẫn thì "Claude may follow either one" | Nên dưới 200 dòng mỗi `CLAUDE.md` | [memory.md](https://code.claude.com/docs/en/memory.md), 2026-12-16 |
| Claude Code | `personal` | `~/.claude/CLAUDE.md`, và mọi tệp trong `~/.claude/rules/` không có frontmatter `paths` ("loaded at launch with the same priority as `.claude/CLAUDE.md`"). Có `CLAUDE_CONFIG_DIR` thì dùng thư mục đó | Như trên. `~/.claude/CLAUDE.md` không làm tắt việc đọc `AGENTS.md` của project | Như trên | cùng nguồn |
| Codex CLI | `project` | Từ gốc project (thường là gốc git) xuống thư mục hiện tại, mỗi thư mục lấy **một** tệp: `AGENTS.override.md`, nếu không có thì `AGENTS.md` | Nối từ trên xuống, file gần thư mục hiện tại đứng sau. File toàn cục đứng đầu | Dừng thêm file khi tổng đạt `project_doc_max_bytes` (mặc định 32 KiB). Bỏ qua file rỗng | [agents-md](https://learn.chatgpt.com/docs/agent-configuration/agents-md), 2026-12-16 |
| Codex CLI | `personal` | `$CODEX_HOME/AGENTS.override.md`, nếu không có thì `$CODEX_HOME/AGENTS.md` (mặc định `~/.codex`). Chỉ dùng file không rỗng đầu tiên | Như trên | Như trên | cùng nguồn |
| Antigravity | `project` | `AGENTS.md` hoặc `GEMINI.md`, `.agents/AGENTS.md` hoặc `.agents/GEMINI.md`, `.agents/rules/*.md` (phải có `trigger`), ở thư mục workspace và các thư mục cha tới gốc repository | Cộng dồn mọi rule tìm được; không nêu thứ tự ưu tiên. Rule trùng chỉ áp một lần mỗi cuộc hội thoại | Mỗi file tối đa 24.000 byte (sau khi mở `@[label](path)`); rule toàn cục và `always_on` chung ngân sách 20.000 token, vượt thì file lớn nhất bị thay bằng con trỏ | [rules.md](https://antigravity.google/docs/rules.md), 2026-12-16; tài liệu đi kèm `agy` 1.5.31 |
| Antigravity | `personal` | `~/.gemini/AGENTS.md`, `~/.gemini/GEMINI.md` (có trong danh sách của CLI lẫn IDE); `~/.gemini/config/{AGENTS,GEMINI}.md` (chỉ có trong danh sách CLI); `~/.gemini/config/rules/*.md` (phải có frontmatter) | Như trên | Như trên | [rules.md](https://antigravity.google/docs/rules.md), 2026-12-16. Tài liệu đi kèm `agy` 1.5.31 không liệt kê file toàn cục |

**Symlink.** Claude Code: `.claude/rules/` hỗ trợ symlink; symlink trỏ ra ngoài thư mục làm việc được coi như import ngoài và cần duyệt; symlink tới đường dẫn mạng không được đi theo. Codex và Antigravity: tài liệu không nói. Khối nguyên tắc không phụ thuộc điểm này, vì adapter từ chối ghi qua link (Rule Standard C1).

## 2. Hệ quả cho D3

| Agent | Scope `project` | Scope `personal` | Trường hợp phải từ chối hoặc cảnh báo |
| --- | --- | --- | --- |
| Claude Code | Khối trong `AGENTS.md`; adapter giữ việc nối `CLAUDE.md` (`@AGENTS.md`) như hiện nay | Tệp riêng `~/.claude/rules/working-principles.md`, chỉ chứa khối. Không sửa `~/.claude/CLAUDE.md` | `CLAUDE.md` của project có sẵn mà không import `AGENTS.md`: adapter đã xử lý bằng dòng nối hiện có. `CLAUDE_CONFIG_DIR` được đặt: chưa hỗ trợ ở bản đầu, báo và dừng |
| Codex CLI | Khối trong `AGENTS.md` | Khối trong `$CODEX_HOME/AGENTS.md` (mặc định `~/.codex/AGENTS.md`) | Có `AGENTS.override.md` cùng thư mục: file `AGENTS.md` bị bỏ qua, nên khối không có hiệu lực. Adapter báo và không ghi. Có `CODEX_HOME` khác mặc định: bản đầu chưa hỗ trợ, báo và dừng |
| Antigravity | Khối trong `AGENTS.md` | Khối trong `~/.gemini/AGENTS.md` | Không thấy trường hợp chặn trong tài liệu |

**Ngân sách.** Khối 20 dòng ngắn nằm xa dưới mọi giới hạn trên (32 KiB của Codex, 24.000 byte mỗi file của Antigravity, 200 dòng của Claude Code). Thứ cần giữ thấp là chi phí token ở mọi phiên, không phải giới hạn của agent (D9).

## 3. Chưa kiểm

- Chưa smoke test khối ở bất kỳ cặp (agent, scope) nào. Đó là việc của Phase 3 ([tasks.md](../openspecs/working-principles/tasks.md#phase-3-khối-nguyên-tắc-trong-adapter)).
- Antigravity: tài liệu web và tài liệu đi kèm bản cài khác nhau về file toàn cục; cần smoke test để biết `~/.gemini/AGENTS.md` có được nạp trong CLI và IDE không.
- Claude Code ở scope `project`: việc nạp `AGENTS.md` qua `@AGENTS.md` vẫn `blocked/unverified` trong smoke test cô lập ([bảng tương thích](../architecture/cross-agent-compatibility.md)).
