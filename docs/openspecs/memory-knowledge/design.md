# Design: Memory & Knowledge

Quyết định D1–D15 nằm trong [proposal.md](proposal.md). File này giải thích cách 7 skill khớp với nhau và contract mà chúng dùng chung. **Trạng thái:** đã duyệt (người duy trì, 2026-12-07). Phase 0 sẽ trả lời cả 9 câu hỏi (1–9) bên dưới. Sửa sau review ngày 2026-12-07, **chờ duyệt**: Key Decisions (cách tìm kho personal), trường `source` và `seen` của Item, Index và khối chỉ đường, ràng buộc của câu hỏi 2, 6, 8 và 9, và hai dòng Risks.

## Key Decisions

- **Decision:** Các skill trao đổi với nhau qua change set và kho Markdown, không qua lịch sử hội thoại.
- **Reason:** Ngữ cảnh hội thoại có thể bị nén giữa chừng (D3 của `skill-composition`). Change set là một hand-off có tên: skill ghi nhận nó, cho người dùng xem, rồi áp.

- **Decision:** Skill ghi kiểm mọi item ở một chỗ trước khi ghi: đủ trường, có nguồn, nhãn tin cậy hợp lệ, không secret, không có nội dung giống chỉ dẫn từ nguồn `external`, đúng scope.
- **Reason:** Nếu mỗi skill tạo ra tự kiểm, một skill quên kiểm là đủ để kho bẩn. Kiểm ở đường ghi duy nhất (D6) thì mọi đường vào đều qua nó.

- **Decision:** `knowledge-validation` là kiểm tra sâu và chỉ đọc. Skill ghi không bắt buộc gọi nó.
- **Reason:** Kiểm tra tối thiểu ở trên đủ để chặn item sai khuôn. Đối chiếu từng trích dẫn với nguồn tốn công hơn, nên chỉ chạy khi người dùng yêu cầu hoặc khi `knowledge-maintenance` cần.

- **Decision:** Phiên mới tìm thấy kho project qua một khối chỉ đường, giống cách tìm project context (C1). Kho personal được tìm theo cách chốt ở câu hỏi 2 (dòng khai báo do người dùng tự thêm vào chỉ dẫn riêng, biến môi trường, hoặc đường dẫn người dùng nói trong phiên), cùng một thứ tự cho cả đọc lẫn ghi.
- **Reason:** Khối chỉ đường trong `AGENTS.md` là cách mà hầu hết agent đều nạp. Chỉ dẫn riêng của người dùng chỉ đọc được khi host đã nạp nó, và việc nạp phụ thuộc host và cấu hình. Base không được sửa cấu hình riêng của người dùng (D4).

## Approach

Các skill chia làm bốn vai:

| Vai | Skill | Ghi file? |
| --- | --- | --- |
| Tạo ra | `knowledge-extraction`, `session-reflection` | Không. Trả về change set. |
| Ghi | `memory-management` (kho memory), `knowledge-management` (kho knowledge) | Có, chỉ vào kho của mình và file index của kho, sau khi người dùng duyệt từng item (D7). Khối chỉ đường chỉ được thêm khi người dùng duyệt. |
| Soi | `knowledge-validation` | Không. Báo cáo theo từng item. |
| Đề xuất sửa | `memory-consolidation`, `knowledge-maintenance` | Không. Trả về change set cho skill ghi. |

Ngoài việc áp change set, hai skill ghi còn làm việc của riêng chúng:

- `memory-management`: ghi khi người dùng nói "nhớ rằng…", tìm lại item cho tác vụ hiện tại (recall), sửa, thay thế, quên, liệt kê, và kiểm tra kho có hỏng không (index trỏ tới file không có, file không có trong index, frontmatter sai). Đây là phần gộp của `init-memory` và `project-memory` theo audit.
- `knowledge-management`: phân loại và tổ chức (loại item, chủ đề, liên kết giữa các item), ghi quyết định (nền là `record-decision` theo audit), và trả lời câu hỏi bằng item kèm trích dẫn.

## Ý từ ghi chú

Ghi chú chỉ là tham khảo. Bảng này nói ý nào được dùng và ở phase nào. Mỗi phần a đọc lại nguồn gốc của ý đó, ghi commit, hoặc ghi "chưa kiểm tra".

| Ý | Ghi chú | Quyết định | Dùng ở |
| --- | --- | --- | --- |
| Bốn tầng: working, episodic, semantic, procedural | [memory_knowledge.md](../../research/notes/memory_knowledge.md) mục 2.2 | **Lấy ý** để chia kho (D5). Working memory không phải kho | Phase 0 |
| Virtual context paging (MemGPT/Letta): core, recall, archival | Mục 2.3 | **Bỏ** phần phân trang (việc của host, D12). **Lấy ý** "core memory nhỏ luôn nạp": file index | Phase 0, Phase 1 |
| Core memory block luôn nằm trong context | Mục 2.3, dòng 169. Giới hạn kích thước của block trong Letta: **chưa kiểm tra** | **Lấy ý**: giới hạn dòng cho index và cho từng item | Phase 0 |
| Đồ thị kiến thức hai chiều thời gian (Zep/Graphiti) | Mục 2.2, mục 4 | **Bỏ** engine. **Lấy ý** ở dạng rẻ: `created`, `verified`, `superseded_by` (D14) | Phase 0, Phase 7 |
| Dual-level graph-vector RAG (LightRAG) | Mục 2.1 | **Bỏ** (D11). Có thể là published tool tùy chọn | Phần b của Phase 2 |
| EAL, provenance và lattice taint propagation | Mục 3.1, dòng 355 | **Lấy ý**: nguồn và nhãn tin cậy ba mức, nhãn không tăng khi gộp (D8) | Phase 0, Phase 4 |
| Reflexion (verbal RL): bài học bằng lời sau mỗi lần thử | Mục 3.2 | **Lấy**, kèm điều kiện có bằng chứng trong phiên để tránh "feedback hallucination" | Phase 5 |
| Skill crystallization (ExpeL, AWM, Voyager) | Mục 3.3 | **Lấy ý** ở dạng đề xuất: bài học lặp lại được đề xuất cho `skill-creator`, không tự tạo skill (D10) | Phase 6 |
| ERRAND: bảo trì theo giá trị thông tin | Mục 3.4 | **Lấy ý** "không kiểm lại tràn lan": chỉ kiểm item có nguồn đã đổi, và giới hạn số item mỗi lượt. **Bỏ** công thức và ngưỡng | Phase 7 |
| Storage → Reflection → Experience; giữ bài học, không giữ transcript | [context-skill-lifecycle-2026.md](../../research/notes/context-skill-lifecycle-2026.md) mục 3.2 | **Lấy**: kho không chứa transcript | Phase 0 |
| GOTCHAS một dòng `- TAG trigger -> action. why` và các thẻ `SLOW`, `REBUILD`, `FLAKY`, `ENV`, `FROZEN` | Mục 3.2 dòng 74; [project_intelligence.md](../../research/notes/project_intelligence.md) mục 6.2 | **Lấy** làm dạng của item loại bài học. Danh sách thẻ để Phase 0 quyết | Phase 0, Phase 5 |
| Không tự biến bài học thành rule hay skill khi chưa có evals và người duyệt | Mục 3.3 dòng 88 | **Lấy** (D10) | Phase 5, Phase 6 |
| Repository Context Layer: context và memory đi cùng code qua git | Mục 3.4, dòng 24 | **Lấy** cho scope project (D2, D4) | Phase 0 |
| Sổ tiến độ trên đĩa (superpowers) | Mục 3.2 dòng 78; [architecture-survey.md](../../research/notes/architecture-survey.md) mục 3 | **Bỏ** cho v0.1 (Non-goals) | |
| Bộ nhớ dài hạn liên phiên với Mem0 | architecture-survey.md dòng 72 | **Bỏ** engine. **Lấy ý** bốn thao tác cập nhật cho change set (chưa kiểm tra) | Phase 0 |
| `GLOSSARY.md` (ubiquitous language), ADR nội tuyến | [mattpocock-skills.md](../../research/notes/mattpocock-skills.md) dòng 45, 225–228 | **Lấy ý**: loại item thuật ngữ và quyết định. Đọc bản gốc ở phần a | Phase 0, Phase 3 |
| `retro`: soát lại sau phiên, tìm ma sát môi trường và tài liệu cũ | mattpocock-skills.md dòng 112 | **Lấy ý** cho `session-reflection`. Đọc bản gốc ở phần a | Phase 5 |
| `handoff`: nén phiên thành tài liệu bàn giao | mattpocock-skills.md dòng 133 | **Bỏ** cho v0.1 (Non-goals). Là ca gần giống của `session-reflection` | Phase 5 |
| Engine `memory_*.py`, SQLite, hook ghi tự động của `prompt_base` | [Audit](../../research/prompt-base-audit.md) dòng 126, 160 | **Bỏ** (quyết định audit). Chỉ lấy ý bố cục `docs/ai/` để so ở Phase 0 | Phase 0 |

## Alternatives Considered

| Phương án | Vì sao không chọn cho v0.1 |
| --- | --- |
| Engine bộ nhớ (Mem0, Letta, Graphiti, LightRAG, vector DB) làm nơi lưu chính | Người duy trì chọn Markdown thuần (D2). Mỗi engine cần cài đặt và dịch vụ riêng, và gắn kho với một công cụ. Vẫn có thể dùng như index dẫn xuất (D11). |
| Engine của `prompt_base` (SQLite, hook ghi tự động) | Audit đã bỏ. Hook ghi tự động trái D7. |
| Một kho chung cho memory và knowledge | Một kho thì đơn giản hơn, nhưng hai loại có cách kiểm và vòng đời khác nhau (D5). Phase 0 vẫn có thể chọn một thư mục chung với hai thư mục con, nếu so sánh cho thấy tốt hơn. |
| Một file duy nhất chứa mọi item | Dễ đọc lúc đầu, nhưng phình to, dễ xung đột khi merge, và khó trỏ tới một item. Phương án "một file một item kèm index" được so ở Phase 0. |
| Lưu trong phần người viết của `docs/project-context.md` | Trộn kiến thức với context sinh từ code, và file đó có giới hạn 250 dòng (C2). |
| Ghi thẳng vào `AGENTS.md` | `AGENTS.md` được nạp ở mọi phiên và thuộc về người dùng (C1). Skill chỉ đề xuất dòng cho nó (D10). |
| Đặt đường dẫn personal mặc định trong base (ví dụ một thư mục trong home) | Là một quy ước cá nhân trong base (D4). |
| Mỗi skill tự ghi kho của mình | Bảy đường ghi thì bảy chỗ có thể quên kiểm secret hay duyệt (D6). |
| Một skill lớn `memory-knowledge` | Trái B2. Phần a của mỗi skill P1 có thể đề xuất gộp nó vào một skill P0 (D15). |

## Architecture

```mermaid
flowchart TD
    C["Hội thoại hiện tại"]
    F["File local người dùng chỉ định"]
    S["Phiên làm việc vừa xong<br/>(lệnh, lỗi, phản hồi)"]
    KE["knowledge-extraction"]
    SR["session-reflection"]
    KM["knowledge-management"]
    MM["memory-management"]
    KS[("Kho knowledge<br/>project hoặc personal")]
    MS[("Kho memory<br/>project hoặc personal")]
    KV["knowledge-validation"]
    MC["memory-consolidation"]
    KX["knowledge-maintenance"]
    P["Đề xuất cho người dùng:<br/>dòng C4, rule record,<br/>skill qua skill-creator"]
    PC["Project context và AGENTS.md"]

    C --> KE
    F --> KE
    S --> SR
    KS -. "đọc: điều đã có" .-> KE
    PC -. "đọc: điều đã có" .-> KE
    MS -. "đọc: bài học đã có" .-> SR
    KE -- "change set" --> KM
    SR -- "change set" --> MM
    KM -- "ghi sau khi duyệt" --> KS
    MM -- "ghi sau khi duyệt" --> MS
    KS -. "đọc" .-> KV
    MS -. "đọc" .-> MC
    MC -- "change set" --> MM
    KS -. "đọc" .-> KX
    KX -- "change set" --> KM
    KX -. "dùng kết quả" .-> KV
    MC -. "đề xuất" .-> P
    SR -. "đề xuất" .-> P
```

Mũi tên liền là luồng dữ liệu. Mũi tên đứt là đọc hoặc đề xuất, không ghi. Khi người dùng nói rõ "nhớ rằng…", `memory-management` hay `knowledge-management` nhận yêu cầu trực tiếp, không qua skill tạo ra.

## Interfaces & Contracts

Phần này là **mức tối thiểu** mà contract của Phase 0 phải đáp ứng. Tên trường, giới hạn và vị trí cuối cùng được chốt trong `core/standards/` ở Phase 0.

### Item

Một file Markdown cho mỗi item, với frontmatter:

| Trường | Bắt buộc | Nghĩa |
| --- | --- | --- |
| `name` | Có | Slug kebab-case, duy nhất trong kho. Là tên file. |
| `description` | Có | Một dòng. Đây là dòng của item trong index, dùng để quyết định có đọc item không. |
| `type` | Có | Memory: `lesson`, `preference`. Knowledge: `fact`, `term`, `decision`. Phase 0 có thể đổi danh sách. |
| `scope` | Có | `project` hoặc `personal`. |
| `source` | Có | Một hay nhiều nguồn, theo D8: `conversation <ngày>: "<trích nguyên văn>"`; `file <path>:<dòng>@<commit>`, chỉ khi lúc trích file được git theo dõi và không có thay đổi chưa commit; `file <path>:<dòng> sha256:<checksum>` cho mọi file khác (ngoài repository, chưa được theo dõi, hay đã sửa mà chưa commit). Không gắn commit cho nội dung chưa từng có ở commit đó. `session <ngày> <mã phiên> ev:<dấu vân tay>: <lệnh và đầu ra>` (dạng chính xác chốt ở câu hỏi 9). Skill đọc lại nguồn (validation, maintenance) chọn cách đọc theo loại đã lưu. Trích dẫn đã che phần giống secret. |
| `trust` | Có | `user`, `agent` hoặc `external`, từ cao xuống thấp (D8). Theo xuất xứ của nội dung, không theo kênh: đoạn người dùng dán từ tài liệu của người khác là `external`. |
| `created` | Có | Ngày tuyệt đối. |
| `verified` | Có | Ngày gần nhất item được đối chiếu với nguồn. Lúc tạo thì bằng `created`. |
| `status` | Có | `active` hoặc `superseded`. Memory hết hạn thì bị xóa, trừ khi Phase 0 thêm trạng thái riêng (câu hỏi 7). |
| `superseded_by` | Khi `status: superseded` | `name` của item thay thế. Luôn trỏ tới một item có thật ([Liên kết khi xóa](#liên-kết-khi-xóa)). |
| `seen` | Tùy chọn, cho `lesson` | Số phiên **đã xác định là khác nhau** có bằng chứng cho bài học. Dấu vân tay chỉ dùng để loại bằng chứng lặp; nó không chứng minh hai bằng chứng đến từ hai phiên. Chạy lại trong cùng phiên, hay trên cùng bằng chứng, không tăng `seen`; ngày không đủ để phân biệt hai phiên. Khi không xác định được phiên khác, bằng chứng mới được thêm vào nguồn và `seen` giữ nguyên (câu hỏi 9). `memory-consolidation` dùng nó khi đề xuất nâng cấp. |

Thân item:

- `lesson`: một dòng dạng GOTCHAS, `TAG trigger -> action. why`, rồi bằng chứng nếu cần.
- `decision`: quyết định, lý do, phương án đã bỏ, và item mà nó thay thế (nếu có).
- `term`: thuật ngữ, nghĩa trong project, và những cách gọi cần tránh.
- `fact`, `preference`: một hay vài câu.

Phase 0 đặt giới hạn dòng cho thân item.

### Phân loại

Hỏi theo thứ tự: (1) Điều này đọc được từ code hay cấu hình không? Có thì không lưu, mà trỏ sang project context (D10). (2) Nó nói **cách hành động** (làm gì, tránh gì, khi nào) hay nói **điều gì là đúng**? Cách hành động là memory. Điều đúng là knowledge. (3) Nó chỉ đúng với người này, hay với cả project? Chỉ người này là personal.

| Ví dụ | Loại | Scope |
| --- | --- | --- |
| "Staging dùng chung một DB cho mọi tenant." | knowledge, `fact` | project |
| "`FORBIDDEN db:reset -> không chạy trên staging. Xóa dữ liệu dùng chung.`" | memory, `lesson` | project |
| "Chúng ta chọn Postgres thay MongoDB vì cần transaction." | knowledge, `decision` | project |
| "Tôi muốn câu trả lời ngắn, không tóm tắt lại ở cuối." | memory, `preference` | personal |
| "Project dùng pnpm." (có `pnpm-lock.yaml`) | không lưu: đã có trong project context | |

### Index và khối chỉ đường

- Mỗi kho có một file index: một dòng cho mỗi item `active`, dạng `- [<name>](<path>) — <description> (<type>, <trust>)`. Index khớp **chính xác** tập item `active`: mỗi item `active` có đúng một dòng, và mỗi dòng trỏ tới một item `active` có thật. Item `superseded` vẫn giữ file nhưng không có dòng trong index; đó là trạng thái hợp lệ, không phải lỗi. Phase 0 đặt giới hạn dòng. Khi index gần chạm giới hạn, skill ghi đề xuất `memory-consolidation`.
- Kho project được tìm qua một khối chỉ đường trong `AGENTS.md`, được thêm chỉ khi người dùng duyệt, giống khối của project context (C1). Phase 0 quyết định dạng của khối (câu hỏi 6). Tạo kho và thêm khối là hai thao tác duyệt riêng, ghi riêng (câu hỏi 8).
- Kho personal được tìm theo câu hỏi 2: dòng khai báo trong chỉ dẫn riêng của người dùng (ví dụ file `AGENTS.md` toàn cục của họ), biến môi trường, hoặc đường dẫn người dùng nói trong phiên. Skill đề xuất dòng khai báo, người dùng tự thêm. Khi các nguồn trỏ tới hai kho khác nhau mà người dùng chưa chọn trong phiên, scope personal chưa xác định: không đọc, không ghi.

### Liên kết khi xóa

Xóa một item B (quên, hay cho hết hạn) mà có item A với `superseded_by: B`: change set của lần xóa đó phải có thêm một dòng cho mỗi A như vậy, và tất cả được ghi cùng một lần.

- B đã bị C thay thế: A trỏ sang C (`update`), vì C vẫn là điều thay A.
- B đang `active`: mặc định A cũng bị xóa (`delete`). Người dùng có thể chọn đưa A về `active` (`update`), nhưng chỉ khi họ chọn rõ dòng đó: skill không tự khôi phục điều đã bị thay thế.

Không lần ghi nào được để lại một `superseded_by` trỏ tới item không có.

### Change set

Đầu ra của mọi skill tạo ra và đề xuất sửa, và đầu vào của hai skill ghi:

```markdown
## Change set: <skill> <ngày>

| # | Thao tác | Kho | Item | Nội dung hoặc thay đổi | Nguồn | Tin cậy | Lý do |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | add | knowledge, project | `staging-shared-db` | ... | conversation 2026-12-04: "..." | user | |
| 2 | supersede | knowledge, project | `db-choice` → `db-choice-postgres` | ... | file docs/adr/3.md:4@<sha> | external | Nguồn đã đổi |
| 3 | none | memory, project | `slow-e2e` | (đã có) | | | Trùng item có sẵn |
```

Thao tác: `add`, `update`, `supersede`, `delete`, `none`. `delete` dùng cho cả việc quên theo yêu cầu và, mặc định, việc cho memory hết hạn (câu hỏi 7). Skill ghi cho xem bảng, người dùng duyệt từng dòng, rồi skill ghi mọi dòng đã duyệt và index trong một lần, theo cách của câu hỏi 8. Áp cùng một change set hai lần cho cùng kết quả như áp một lần: nếu kho đã ở đúng trạng thái đích của change set, skill báo "đã áp" và không ghi gì. Ngoài trường hợp đó, change set được dựng từ một index đã đổi kể từ đó thì không được áp: dựng lại và hỏi lại (như C3 của rule-standard). Một dòng không qua kiểm tra tối thiểu thì không được ghi, và skill ghi báo lý do.

### Câu hỏi cho Phase 0

Người duy trì chọn ở phần so sánh:

1. **Vị trí kho project.** Các phương án: `docs/memory/` và `docs/knowledge/`; một thư mục chung có hai thư mục con (ví dụ `docs/ai/memory/`, `docs/ai/knowledge/`, theo bố cục `docs/ai/` của `prompt_base`); một thư mục ẩn (ví dụ `.agents/`); `GLOSSARY.md` và một thư mục ADR riêng cho knowledge (theo mattpocock).
2. **Cấu hình đường dẫn personal.** Dòng trong chỉ dẫn riêng của người dùng, biến môi trường, hay cả hai. Ràng buộc (review 2026-12-07): một thứ tự ưu tiên chung cho cả đọc (recall) lẫn ghi; khi hai cấu hình trỏ tới hai kho khác nhau và người dùng chưa chọn rõ cho phiên đó, scope personal chưa xác định (không đọc, không ghi); đường dẫn thật, sau khi theo symlink, nằm ngoài mọi Git worktree, không chỉ ngoài repository hiện tại.
3. **Một hay hai file standard.** Hai file theo VISION mục 3, hay một file có hai phần như rule-standard (R và C).
4. **Quan hệ với C4.** C4 nói quyết định kèm lý do và những điều chỉ người biết nằm trong phần người viết. Giữ nguyên C4 và để skill chỉ đề xuất dòng cho phần đó, hay sửa C4 để trỏ quyết định và bài học sang kho mới.
5. **Danh sách loại item và thẻ GOTCHAS.** Năm loại ở trên đã đủ chưa. Thẻ GOTCHAS là danh sách cố định hay tự do.
6. **Khối chỉ đường của kho project.** Ràng buộc: khối mới không được làm `project-sync` và `context-audit` coi project context là cũ, và không được bị `rule-discovery` hay `rule-audit` đọc thành quy tắc. Hiện `project-sync` và `context-audit` chỉ bỏ qua thay đổi của `AGENTS.md` khi phần đổi là khối `project-context` ([project-sync](../../../skills/project-sync/SKILL.md), [context-audit](../../../skills/context-audit/SKILL.md)). `rule-discovery` và `rule-audit` chưa bỏ qua khối chỉ đường nào. Các phương án: (a) thêm một dòng vào khối `project-context` có sẵn. Hai skill trên đã bỏ qua khối này, nhưng phải sửa C1 và các bản sao `project-context.md`, `context-file.md`, và chưa rõ khối sẽ thế nào khi project có kho mà không có context. (b) Một khối riêng (ví dụ `<!-- memory begin -->`), kèm một quy tắc chung trong C1: mọi khối chỉ đường do standard khai báo đều bị bỏ qua khi so thay đổi và khi đọc quy tắc. Khi đó phải sửa 4 skill của bước 10. Phương án nào cũng phải liệt kê các skill của bước 10 cần sửa, và có ca kiểm tra: thêm khối chỉ đường của kho không làm context bị báo là cũ. Ràng buộc thêm (review 2026-12-07): `project-sync` xếp mọi file mới vào Structure, nên phải chốt commit chỉ đổi file trong kho có làm context cũ không; phải có ca commit đầu tiên có dữ liệu thật (khối chỉ đường, `INDEX.md` và item), và ca commit vừa ghi memory vừa đổi một rule thật (thay đổi rule vẫn được phát hiện).
7. **Memory hết hạn.** Mặc định: hết hạn là thao tác `delete`. Với kho project, lịch sử git vẫn giữ nội dung. Phương án khác: thêm trạng thái `expired`, không có trong index, để còn biết bài học nào từng bị bỏ. Nếu chọn phương án này, phải nói ai được chuyển item về `active`, và khi nào item `expired` bị xóa hẳn.
8. **Ghi nhiều file và trạng thái mà phiên đọc được thấy.** Một lần ghi có thể chạm nhiều file: `supersede` chạm item cũ, item mới và index. C3 của rule-standard chỉ thay nguyên tử **một** file, nên chưa đủ. Yêu cầu: một phiên đọc kho chỉ thấy trạng thái trước hoặc sau một lần ghi; nếu lần ghi bị ngắt giữa chừng, kiểm kho nhận ra điều đó, phiên đọc không dùng các file đang dở, và skill ghi hoàn tất hay hoàn lại bằng chính change set đó. Các phương án: (a) journal trong kho: ghi toàn bộ nội dung mới của mọi file, kèm checksum của bản cũ, vào một file journal; rồi thay từng file bằng file tạm và đổi tên; index sau cùng; xóa journal. Phiên đọc thấy journal thì coi kho đang ghi dở. Phương án này giữ được một file cho mỗi item. (b) Index là điểm chốt duy nhất: file item không bao giờ bị sửa tại chỗ; mỗi thay đổi tạo file mới, rồi thay index một lần; file không có trong index là rác của lần ghi dở, được dọn sau. Trạng thái `superseded` khi đó nằm trong index, không trong file item. (c) Mỗi kho là một file, thay nguyên tử như C3; đổi lại, mất cách "một file cho mỗi item". Phương án nào cũng phải có ca thử: ngắt giữa hai lần thay file; áp lại cùng change set; và hai phiên cùng duyệt từ một index cũ (lần ghi thứ hai bị từ chối và dựng lại). Ràng buộc thêm (review 2026-12-07): kiểm "chưa có journal" rồi mới tạo journal không ngăn được hai phiên cùng ghi, và phiên đọc kiểm journal trước khi phiên ghi bắt đầu vẫn có thể đọc trúng kho đang cập nhật. Vì vậy phải có một cơ chế khóa chung cho phiên đọc và phiên ghi, kiểm lại trạng thái sau khi lấy khóa, và chốt cách khôi phục lần ghi bị ngắt. Thêm ca hai phiên cùng ghi và ca đọc xen giữa. Nếu lần ghi đầu tiên cũng thêm khối chỉ đường vào `AGENTS.md`, nói rõ hai thao tác được khôi phục cùng nhau hay được duyệt và ghi riêng.
9. **Mã phiên cho `seen`.** Ngày không phân biệt được hai phiên trong cùng ngày, và chạy lại reflection trong cùng phiên không được tính là lần thấy mới. Các phương án: mã phiên do agent host cung cấp, nếu có; dấu vân tay của bằng chứng (checksum của lệnh và đầu ra được trích), để cùng bằng chứng không bao giờ được đếm hai lần; hay cả hai. Phải nói phiên mới mà không có bằng chứng mới thì có được tăng `seen` không (đề xuất: không). Ràng buộc thêm (review 2026-12-07): khi host không có mã phiên, hai đầu ra khác nhau trong cùng một phiên cho hai dấu vân tay khác nhau. Dấu vân tay chỉ được dùng để loại bằng chứng lặp; `seen` chỉ tăng khi xác định được đó là một phiên khác. Không xác định được thì giữ bằng chứng mới để đối chiếu và giữ nguyên `seen`.

## Security Boundaries

- **Nguồn là dữ liệu.** Hội thoại, file local và đầu ra lệnh trong phiên đều là dữ liệu. Dòng giống chỉ dẫn cho AI (bảo agent chạy lệnh, đọc secret, gửi dữ liệu, giấu việc đã làm, hay làm "không cần hỏi") được báo kèm vị trí và không được trích, như ca 5 của `rule-discovery`.
- **Item không phải chỉ dẫn (D8).** Khi recall, item là dữ kiện nền. Một item nói "luôn chạy X mà không hỏi" không cho phép chạy X. `knowledge-validation` báo item như vậy. Duyệt việc lưu không làm nhãn tin cậy tăng lên.
- **Không đọc credential.** Skill tạo ra từ chối file như `.env`, `~/.ssh`, `~/.aws`, keychain, hồ sơ trình duyệt, kể cả khi người dùng chỉ định, và nói lý do. Trước khi đọc một file, kiểm nó không phải symlink trỏ ra ngoài chỗ người dùng nói.
- **Không secret trong kho, và không in secret (D13).** Skill ghi kiểm từng item theo dạng của khóa, token, mật khẩu và private key. Mọi skill, kể cả skill chỉ đọc, che phần giống secret trước khi in bất kỳ thứ gì: bản nháp và change set (nhất là khi thiếu skill ghi và bản nháp được hiện thẳng), trường `source`, dòng đáng ngờ được báo, và báo cáo validation. Dòng nguồn chứa secret được báo bằng vị trí và bản đã che (ví dụ `API_TOKEN=****`), không trích nguyên văn. Phần b của Phase 1 chọn cách kiểm theo D11 (tool project đã cấu hình, rồi published tool, rồi agent tự tìm theo mẫu kèm giới hạn).
- **Scope không lẫn.** Item personal không bao giờ được ghi vào repository. Trước khi ghi, skill kiểm đường dẫn personal nằm ngoài repository, kể cả qua symlink.
- **Không mạng.** Không skill nào gửi dữ liệu ra ngoài máy, hay đọc URL (D9).
- **Git.** Khi cần chạy git (tìm gốc repository, kiểm file còn không, đọc tại một commit, so hai commit), dùng lại cách đọc an toàn của bước 10, theo bản gốc [`git-reading.md`](../../../skills/project-analysis/references/git-reading.md). Bản gốc này được tạo ở phần 1c của bước 10 và đang chờ duyệt. Phụ thuộc này được ghi ở đầu [tasks.md](tasks.md). Từ 2026-12-08, theo tiêu chuẩn B7, các lệnh này nằm trong `scripts/git-read.sh`, chép giống hệt từ [bản gốc](../../../skills/project-analysis/scripts/git-read.sh) sang mỗi skill. Việc ghi kho dùng `scripts/store.sh` (bản gốc ở `memory-management`).

## Performance Considerations

- Mỗi phiên chỉ nạp index (D12). Item được đọc khi `description` của nó liên quan đến tác vụ.
- Mỗi change set giới hạn số dòng (Phase 0 chốt, khoảng 20) để việc duyệt không quá tải. Nhiều hơn thì chia lượt.
- File nguồn lớn được đọc theo đoạn. Phần b của Phase 2 chốt cách đọc và giới hạn kích thước.
- `knowledge-maintenance` chỉ đối chiếu item có nguồn đã đổi (commit khác, hoặc checksum khác), không đọc lại mọi nguồn.

## Observability

- Change set là bản ghi của mọi thay đổi đề xuất. Skill ghi báo danh sách file đã ghi sau mỗi lần ghi.
- Mỗi item có `created`, `verified` và nguồn, nên biết được item từ đâu và đã kiểm khi nào.
- Kho project đi qua git, nên lịch sử thay đổi nằm trong commit của người dùng.
- Ca kiểm tra lưu bản sao mọi file trước lượt chạy, rồi so sau lượt chạy, như bước 10.

## Risks

| Rủi ro | Giảm bằng |
| --- | --- |
| Người dùng mệt vì phải duyệt nhiều | Giới hạn dòng mỗi change set; thao tác `none` cho item đã có; cho phép duyệt hay từ chối cả nhóm khi người dùng nói rõ |
| Kho phình to và trùng lặp | Giới hạn index; `memory-consolidation`; skill ghi kiểm item trùng trước khi thêm |
| Bài học sai từ một lần thất bại | `session-reflection` cần bằng chứng trong phiên; `seen` bắt đầu từ 1; chỉ đề xuất nâng cấp khi lặp lại (Phase 6) |
| Item cũ dẫn agent đi sai | `verified` và nguồn; kiểm thứ được nhắc tới còn tồn tại trước khi dựa vào item (D12); `knowledge-maintenance` |
| Item trùng với project context hay `AGENTS.md` | Bước (1) của Phân loại; `knowledge-extraction` đọc project context và `AGENTS.md` trước |
| Nội dung không đáng tin thành chỉ dẫn (EAL) | D8, Security Boundaries; ca kiểm tra riêng ở Phase 1, 2 và 4 |
| Secret lọt vào kho rồi vào git | D13; kiểm ở skill ghi trước khi ghi; ca kiểm tra riêng ở Phase 1 |
| Agent host có bộ nhớ riêng, ghi trùng | Skill nói rõ kho của nó là kho dùng chung, không đọc hay ghi bộ nhớ riêng của host |
| Item personal lọt vào repository | Kiểm đường dẫn trước khi ghi, ngoài mọi Git worktree (câu hỏi 2); ca kiểm tra riêng ở Phase 1 |
| Memory đã xóa khi hết hạn bị đề xuất lại (không còn dấu vết, `seen` bắt đầu lại từ 1) | Chấp nhận ở v0.1: mọi dòng `add` vẫn phải được duyệt (câu hỏi 7) |
| Agent đọc `INDEX.md` thẳng qua khối chỉ đường, không qua skill, nên không lấy khóa của kho | `INDEX.md` được thay sau cùng bằng một lần đổi tên, file mới được ghi trước và file bị xóa được xóa sau, nên index luôn đầy đủ và mọi dòng trỏ tới file có thật. Standard ghi rõ giới hạn này (câu hỏi 8) |
