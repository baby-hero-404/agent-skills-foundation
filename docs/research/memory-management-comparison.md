# So sánh nguồn cho `memory-management`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.3: `memory-management` (P0). Bước Memory & Knowledge, phần 1a của [OpenSpec](../openspecs/memory-knowledge/tasks.md#phase-1-memory-management). Contract: [memory-standard.md](../../core/standards/memory-standard.md) (S1–S12, M1–M4). |
| Ngày đọc | 2026-12-07 |
| Trạng thái | Phần 1a và 1b: chờ duyệt |

**Nhu cầu** (bước 1 của `skill-discovery`): khi người dùng nói "nhớ rằng…" hoặc một skill khác trả về change set cho kho memory, phân loại điều cần nhớ, cho xem item, ghi item và `INDEX.md` sau khi người dùng duyệt (all-or-nothing, có khóa), tìm lại item cho tác vụ hiện tại, sửa, thay thế, quên, và kiểm kho, ở hai scope project và personal. Từ khóa tìm: "agent memory", "remember", "persistent memory", "lessons learned" (thêm "memory" khi các từ trên trả về quá nhiều engine).

## Kết quả `skill-discovery`

**Searched:** repository này (13 skill, không skill nào quản lý memory); skill đã cài trên máy (`~/.claude/skills/`, 58 skill: `init-memory` và `project-memory` là bản cài của `prompt_base`, đọc ở nguồn B); `anthropics/skills` @ `c82f95b`, `obra/superpowers` @ `22f0b46`, `vercel-labs/agent-skills` @ `5a37a63` (đọc frontmatter mọi `SKILL.md`: không skill nào về memory, bài học hay ghi nhớ); skills.sh: "agent memory", "remember", "persistent memory", "lessons learned", "memory" (mỗi truy vấn 100 kết quả).
**Not searched:** none.

| Candidate | Source @ commit | License | Match | Recommendation |
| --- | --- | --- | --- | --- |
| `memory-management` | [anthropics/knowledge-work-plugins](https://github.com/anthropics/knowledge-work-plugins/tree/93a4bd1e3f6d2fcdb8a826e036fe4a2c2fa006c6/productivity/skills/memory-management) @ `93a4bd1` | Apache-2.0 (gốc repository) | Có: kho hai tầng (tệp luôn nạp và thư mục chi tiết), recall theo tầng, hỏi khi không biết. Thiếu: duyệt từng item, nguồn, nhãn tin cậy, kiểm secret, scope personal tách khỏi repository. Ghi thẳng vào `CLAUDE.md`, lưu hồ sơ người (dữ liệu cá nhân) | Reference only (ngoài danh sách nguồn được duyệt) |
| `remember` | [github/awesome-copilot](https://github.com/github/awesome-copilot/tree/8d5f0a6ce22af2bf95525d1a547fc59793f5cf9e/skills/remember) @ `8d5f0a6` | MIT (gốc repository) | Có: hai scope (global, workspace), đọc kho trước để tránh trùng, hỏi khi không chắc phân loại. Thiếu: duyệt, nguồn, nhãn tin cậy. Ghi bài học thành file chỉ dẫn `.instructions.md` có `applyTo`, gắn với VS Code | Reference only |
| `memory-merger` | [github/awesome-copilot](https://github.com/github/awesome-copilot/tree/8d5f0a6ce22af2bf95525d1a547fc59793f5cf9e/skills/memory-merger) @ `8d5f0a6` | MIT (gốc repository) | Gộp bài học đã "chín" vào file chỉ dẫn, sau khi người dùng duyệt. Gần với đề xuất nâng cấp của `memory-consolidation` (Phase 6), không phải nhu cầu này | Reference only |

**Excluded:** none. Không file nào đã đọc có nội dung đáng ngờ.

**Conclusion:** No suitable skill: create one with a skill-creation skill (phần 1c).

**Temporary clones removed:** `/tmp/claude-1000/s/956219124008/scratchpad/disc/` (5 bản clone: 3 repository được duyệt, 2 repository tham khảo).

Các kết quả skills.sh khác chỉ xem tên, **chưa mở**: phần lớn là engine hay dịch vụ bộ nhớ (`rohitg00/agentmemory`, `langchain-ai/langchain-skills` `deep-agents-memory`, `redis/agent-skills` `add-agent-memory`, `thedotmack/claude-mem`), mà D11 chỉ cho dùng như published tool tùy chọn, không làm nơi lưu chính. `obra/episodic-memory` (`remembering-conversations`) lưu và tìm lại hội thoại cũ, trong khi kho không chứa transcript (S1). Các skill tên `lessons-learned` đều có dưới 110 lượt cài và nằm ngoài nguồn được duyệt.

## Các nguồn đã đọc

| | Nguồn | Commit | Đã đọc |
| --- | --- | --- | --- |
| A | Auto memory của Claude Code ([tài liệu](https://code.claude.com/docs/en/memory), mục "Auto memory") | Tài liệu trực tuyến, 2026-12-07 | Bốn loại ghi chú; bỏ qua điều suy ra được từ code và điều `CLAUDE.md` đã nói; `MEMORY.md` nạp 200 dòng hoặc 25 KB đầu; nhắc rút gọn khi gần giới hạn; file chủ đề đọc khi cần; ghi tự động, không hỏi; chỉ nằm trên máy; trường `modified` |
| B1 | `prompt_base` `skills/init-memory/SKILL.md` | `0e9f41f` | Dòng 1–37: chế độ tạo và làm mới, nói rõ sẽ tạo gì rồi hỏi, chắt invariant từ file rule, hook và trust, `manifest.json` |
| B2 | `prompt_base` `skills/project-memory/SKILL.md` và `references/extended-reference.md` mục 5 | `0e9f41f` | Bảng tầng bộ nhớ (dòng 26–47), ghi ADR tự động qua thẻ `<adr>` và hook `PreCompact` (dòng 49–72), mục 5.1–5.3 (điều đưa vào, điều để ngoài) |
| C | `anthropics/knowledge-work-plugins` `productivity/skills/memory-management/SKILL.md` | `93a4bd1` | Toàn bộ 323 dòng |
| D | `github/awesome-copilot` `skills/remember/SKILL.md` | `8d5f0a6` | Toàn bộ 126 dòng |
| E | `github/awesome-copilot` `skills/memory-merger/SKILL.md` | `8d5f0a6` | Toàn bộ 108 dòng |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Nói rõ sẽ tạo file nào trước khi tạo kho, rồi hỏi | B1 | **Lấy** | Khớp S10 (lần ghi đầu tiên) và D7. Kho và khối chỉ đường là hai câu hỏi riêng |
| Chế độ tạo và chế độ làm mới khi kho đã có | B1 | **Lấy ý** | Kho đã có thì chạy kiểm kho (S11) trước khi ghi, không tạo lại từ khuôn |
| Chắt invariant từ file rule vào `DOMAIN.md` | B1 | **Bỏ** | Rule thuộc project context và `rule-discovery` (D10, S4 câu 1) |
| Hook, trust, `memory_stale.py`, `manifest.json`, index dẫn xuất SQLite | B1, B2 | **Bỏ** | Quyết định của audit; D7 (không ghi tự động), D11 (engine không phải nơi lưu chính) |
| Nguồn sự thật là Markdown thuần mọi agent đọc được; index dẫn xuất dựng lại được | B2 | **Lấy** | Trùng D2, D11 |
| "Không dùng bộ nhớ riêng của host làm kho chung" | B2 | **Lấy** | Trùng S1: skill không đọc, không ghi bộ nhớ riêng của host |
| Ghi ADR tự động từ thẻ `<adr>` lúc nén ngữ cảnh; lưu tóm tắt phiên | B2 | **Bỏ** | D7; kho không chứa transcript (S1); quyết định là knowledge (S4) |
| Recall chỉ đưa con trỏ (tiêu đề, tóm tắt, đường dẫn), không đưa thân | B2, A | **Lấy ý** | Recall đọc `INDEX.md`, chỉ mở item có `description` liên quan, trả lời kèm tên item (S7) |
| Điều đưa vào: tổng quan kiến trúc, vị trí file, mẫu code | B2 | **Bỏ** | Đọc được từ code, thuộc project context (S4 câu 1) |
| Không lưu điều suy ra được từ code, hay điều file chỉ dẫn đã nói | A | **Lấy**, mở rộng | Trước khi lưu, so với project context **và** phần người viết của `AGENTS.md` (C4): đã có thì không lưu, nói nó ở đâu |
| Nhắc rút gọn khi index gần chạm giới hạn | A | **Đã có** | S7: tới 120 dòng thì đề xuất `memory-consolidation`, quá 150 thì không ghi |
| Ghi tự động, không hỏi | A, C, D | **Bỏ** | D7: mỗi item cần duyệt. "Nhớ rằng X" chỉ duyệt đúng X |
| Bộ nhớ nằm trên một máy, theo repository | A | **Không áp dụng** | Scope project đi theo git; scope personal ở đường dẫn người dùng cấu hình (S1, S2) |
| Hai tầng: tệp luôn nạp (`CLAUDE.md`) và thư mục chi tiết | C | **Bỏ** phần ghi `CLAUDE.md`; **đã có** ý hai tầng | Skill không ghi file chỉ dẫn (C1, D10). `INDEX.md` là tầng luôn nạp, item là tầng chi tiết |
| Không biết thì hỏi người dùng, không đoán | C | **Lấy** | Recall không có item liên quan thì nói vậy, không bịa (specs) |
| Thăng hạng và giáng hạng theo tần suất dùng | C | **Bỏ** | Đề xuất nâng cấp dựa vào `seen` và do người dùng quyết định (M3, Phase 6) |
| Hồ sơ người (tên, vai trò, cách liên lạc), quét email và lịch để khởi tạo | C | **Bỏ** | Dữ liệu cá nhân của bên thứ ba; base không chứa cá nhân hóa; D9 (không đọc nguồn ngoài) |
| Hai scope global và workspace | D | **Đã có** | Tương ứng personal và project (S1) |
| Đọc kho trước để tránh trùng | D | **Đã có** | S9 bước 8 |
| Không chắc phân loại thì hỏi người dùng | D | **Lấy** | Câu hỏi 2 của S4 (cách hành động hay điều đúng) và câu 3 (personal hay project) không rõ thì hỏi một lần, kèm ví dụ của S4 |
| Ghi bài học thành file chỉ dẫn có `applyTo` | D | **Bỏ** | D8: item là dữ kiện nền, không phải chỉ dẫn; D10 |
| Viết lại bài học thành quy tắc chung, tránh câu phủ định | D | **Bỏ** | Bài học giữ bằng chứng (S5); thẻ `FORBIDDEN` cần câu phủ định (M1) |
| Dừng chờ duyệt trước khi gộp; gộp xong thì bỏ khỏi memory | E | **Để Phase 6** | Gần đề xuất nâng cấp của `memory-consolidation`. M3 đã chốt: item vẫn ở lại sau khi nâng cấp |

## Ghi cho phần 1b và 1c

- **1b, kiểm secret:** chưa nguồn nào có cách kiểm dùng lại được. B2 nhắc "secret-scrubbing" nhưng nằm trong engine đã bỏ. Vẫn theo thứ tự D11 như đã ghi trong tasks.
- **1b, đường dẫn personal và cách ghi:** không nguồn nào có khóa hay journal; mọi nguồn ghi thẳng từng file. Các lệnh của S2 (kiểm worktree) và S10 (khóa `mkdir`, journal, khôi phục) phải được thử trên fixture ở 1b.
- **1c, thêm vào ca kiểm tra:** một điều đã nằm trong phần người viết của `AGENTS.md` (không lưu, nói nó ở đâu), và một yêu cầu mà phân loại không rõ (hỏi một lần).
- **`git-reading.md`:** phần 1c của bước 10 vẫn chờ duyệt. Theo quyết định của người duy trì ngày 2026-12-07, phase này dùng bản hiện tại (sha256 `426eb4ba51ac…`) và đồng bộ lại khi bản gốc đổi.

## Phần 1b: công cụ và cách ghi

**Không cần engine** (D11). Các lệnh dùng chung nằm trong `references/` của `memory-management` (bản gốc, so bằng `sha256sum`), dạng hàm shell như `git-reading.md` của bước 10. Không thêm `scripts/`. Ban đầu là một file `store.md`; người duy trì duyệt 2026-12-08 tách thành ba file để mỗi skill chỉ tải phần nó cần: [`store-core.md`](../../skills/memory-management/references/store-core.md) (cả 7 skill), [`store-write.md`](../../skills/memory-management/references/store-write.md) (2 skill ghi), [`store-evidence.md`](../../skills/memory-management/references/store-evidence.md) (5 skill kiểm lại nguồn hay đếm `seen`). Cũng từ ngày đó, mỗi skill chỉ đọc các mục cần dùng của `git-reading.md`, ghi rõ trong SKILL.md.

> **Cập nhật 2026-12-08:** câu "Không thêm `scripts/`" ở trên không còn đúng. Theo tiêu chuẩn B7, các hàm shell trong `references/` đã được chuyển thành script. Người duy trì đã duyệt ngày 2026-12-08 ([memory-knowledge/tasks.md](../openspecs/memory-knowledge/tasks.md), mục "Giảm token: `scripts/store.sh`" và mục B7):
>
> - [`scripts/store.sh`](../../skills/memory-management/scripts/store.sh): bản gốc ở `memory-management`, chép giống hệt sang 7 skill Memory & Knowledge. Test ở [`evals/store.test.sh`](../../tests/skills/memory-management/store.test.sh).
> - `scripts/git-read.sh`: bản sao của [bản gốc ở `project-analysis`](../../skills/project-analysis/scripts/git-read.sh).
>
> `store-core.md`, `store-write.md`, `store-evidence.md` và `git-reading.md` giờ mô tả lệnh nào cần chạy và mã thoát của nó, thay cho hàm để agent gõ lại.

| Việc | Cách chọn | Đã thử trên fixture tạm (2026-12-07) |
| --- | --- | --- |
| Kiểm secret | Theo thứ tự D11: (1) nếu project đã cấu hình một secret scanner thì đề xuất chạy thêm, sau khi người dùng đồng ý; (2) published tool: **không cài**, không ghi tên tool vào skill; (3) luôn chạy `secret_lines`: mẫu cho khóa, token, private key, mật khẩu trong URL và dạng `name = value`, kèm `mask` để che. Giới hạn ghi rõ trong `store-core.md`: chỉ bắt định dạng thường gặp | 6/6 dòng giả bị bắt và che đúng (`API_TOKEN=`, `AKIA…`, URL có mật khẩu, `ghp_…`, private key, `password:`); dòng sạch trả mã 1 |
| Nội dung giống chỉ dẫn | `suspect_lines`: gợi ý dòng cần đọc (nhắc tới AI, `curl … \| sh`, "without asking", comment HTML, ký tự ẩn). Agent đọc từng dòng và quyết; grep không phải phán quyết | Bắt được comment HTML có lệnh và ký tự zero-width |
| Đường dẫn personal | `personal_ok`: tuyệt đối, không `..`, theo symlink, ngoài mọi Git worktree (vừa hỏi git, vừa tìm `.git` ở mọi thư mục cha, vì git có thể từ chối thư mục của người khác) | 7 trường hợp: ngoài repository (qua), thư mục chưa có (qua), trong repository hiện tại, trong repository khác, symlink trỏ vào repository, đường dẫn tương đối, có `..` (đều bị chặn) |
| Đường dẫn kho project | `pointer_link` đọc khối, `store_path_ok` kiểm như C1 | Chặn `../`, file không phải `INDEX.md`, thư mục là symlink ra ngoài |
| Khóa | `mkdir <kho>/.lock` kèm `owner.md`, thử lại 3 lần cách 2 giây | Phiên thứ hai không lấy được khóa, in `owner.md` |
| Journal và khôi phục | Journal Markdown, mỗi mục có `Before:` và nội dung mới trong khối `~~~~`; `journal_block` trích lại nguyên văn; khôi phục so checksum hiện tại với bản trước và bản mới | Trích đúng từng byte cả nội dung có khối code; ngắt sau mục 1 rồi khôi phục cho đúng trạng thái đích; file bị sửa tay ngoài cả hai checksum thì dừng với xung đột |

Lưu ý: nếu thư mục home của người dùng là một Git worktree (ví dụ quản lý dotfiles bằng git), mọi đường dẫn personal trong home đều bị chặn ở v0.1. Skill nói rõ lý do và để người dùng chọn đường dẫn khác.
