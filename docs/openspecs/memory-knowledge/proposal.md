# Proposal: Memory & Knowledge, 7 skill ghi nhớ và quản lý kiến thức

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.3: `memory-management`, `knowledge-extraction`, `knowledge-management` (P0); `knowledge-validation`, `session-reflection`, `memory-consolidation`, `knowledge-maintenance` (P1). Mục 2: Layer 1 ("quản lý memory", "quản lý knowledge"), Layer 3 ("Personal memory", "Domain knowledge"), Layer 4 ("Kiến thức, quy tắc, decisions, memory"). Mục 3: `core/standards/knowledge-standard.md`, `core/standards/memory-standard.md`. Mục 5, Objectives: "Chuẩn hóa kiến trúc Memory & Knowledge, hỗ trợ nhiều scope và nhiều phương thức lưu trữ" và "Cho phép chuyển những kinh nghiệm thực tế thành knowledge, rules và skills có thể tái sử dụng". Mục 5, Expected Deliverables: "Memory & Knowledge Architecture". |
| Nguồn | Ghi chú (chỉ tham khảo, không phải quyết định): [memory_knowledge.md](../../research/notes/memory_knowledge.md), [context-skill-lifecycle-2026.md](../../research/notes/context-skill-lifecycle-2026.md) mục 3.2–3.4, [architecture-survey.md](../../research/notes/architecture-survey.md) mục 3, [mattpocock-skills.md](../../research/notes/mattpocock-skills.md) (`GLOSSARY.md`, `retro`, `handoff`), [project_intelligence.md](../../research/notes/project_intelligence.md) mục 6.2 (GOTCHAS). [Audit `prompt_base`](../../research/prompt-base-audit.md): `init-memory` và `project-memory` gộp thành `memory-management`, `record-decision` làm nền cho `knowledge-management`, bỏ engine bộ nhớ. Bảng lấy gì, bỏ gì nằm ở [design.md](design.md#ý-từ-ghi-chú). |
| Đi sau | [Project Intelligence](../project-intelligence/proposal.md) (bước 10): dùng lại [rule-standard](../../../core/standards/rule-standard.md) (C1–C4), cách đọc git an toàn, và cách ghi all-or-nothing. |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-07). Người duy trì đã chọn bốn hướng ngày 2026-12-04: gộp cả 7 skill vào một OpenSpec và làm P0 trước; lưu bằng Markdown thuần; có hai scope, project và personal; `knowledge-extraction` v0.1 chỉ đọc hội thoại hiện tại và file local do người dùng chỉ định. Ngày 2026-12-07, người duy trì duyệt OpenSpec và đồng ý bắt đầu Phase 0 (trả lời cả 9 câu hỏi trong [design.md](design.md#câu-hỏi-cho-phase-0)), dùng bản nháp bước 10 hiện tại nếu cần và đồng bộ lại sau khi bước 10 được duyệt. |

## Problem

Bước 10 cho agent biết những gì **đọc được từ code**. Những gì code không cho thấy thì vẫn mất sau mỗi phiên:

1. **Bài học không được giữ lại.** Agent gặp một lệnh chạy 20 phút, một test hỏng vì môi trường, hay một cách làm người dùng đã từ chối. Phiên sau nó lại vấp đúng chỗ đó. C4 của rule-standard nói những điều này thuộc phần người viết, nhưng chưa có cách nào để đề xuất, ghi, tìm lại hay dọn chúng.
2. **Kiến thức nằm rải rác và không có nguồn.** Quyết định, thuật ngữ và sự thật nghiệp vụ nằm trong hội thoại, tài liệu và đầu người. Khi được ghi lại thì thường không kèm nguồn, nên không kiểm lại được và không biết lúc nào đã cũ.
3. **Ghi bừa còn tệ hơn không ghi.** Bộ nhớ tự ghi mà không duyệt sẽ phình to, trùng lặp và mâu thuẫn. Nó cũng là đường để nội dung không đáng tin trở thành "chỉ dẫn": một dòng trong file tải về được lưu thành memory, rồi phiên sau được đọc như lời người dùng (EAL, [memory_knowledge.md](../../research/notes/memory_knowledge.md) mục 3.1). Engine bộ nhớ cũ của `prompt_base` (SQLite, hook ghi tự động) đã bị bỏ trong audit vì nặng và gắn với một cách cài đặt.
4. **Cá nhân và project lẫn vào nhau.** Sở thích của một người không được nằm trong repository chung. Quyết định của project cũng không được chỉ nằm trên máy một người.

## Goal

Có 7 skill Memory & Knowledge, phiên bản 0.1.0, theo [Skill Standard](../../../core/standards/skill-standard.md). Chúng dùng chung một contract lưu trữ bằng Markdown. Mỗi skill đi qua đúng 3 phần như bước 10: so sánh nguồn, chuẩn bị công cụ, viết skill. Mỗi skill có ca kiểm tra và báo cáo đánh giá.

## Success

- Một phiên mới trong project có kho memory tìm được và dùng được quyết định hay bài học đã lưu, mà người dùng không phải giải thích lại. Agent trích dẫn item nó dựa vào.
- Không item nào được ghi, sửa hay xóa khi người dùng chưa duyệt đúng item đó. Mọi item có nguồn, nhãn tin cậy và ngày.
- Không kho nào chứa secret. Nội dung giống chỉ dẫn cho AI trong một nguồn không được lưu thành item.
- Item personal không bao giờ nằm trong repository. Item project không bao giờ chỉ nằm ở thư mục personal.
- Mỗi skill có báo cáo đánh giá kết luận đạt, theo [Skill Standard](../../../core/standards/skill-standard.md).

## Assumptions

- Agent đọc và ghi được file Markdown, chạy được `git` và các lệnh shell cơ bản (`sha256sum`, `grep`). Không cần dịch vụ nào chạy nền.
- Agent host có thể có bộ nhớ riêng (ví dụ auto memory của Claude Code). Kho của base là kho dùng chung giữa các agent. Skill không đọc, không ghi bộ nhớ riêng của host.
- Người dùng chấp nhận duyệt từng item. Số item mỗi lần được giới hạn để việc duyệt không quá tải (design.md, Risks).
- Ca kiểm tra chạy được trong một thư mục tạm, với đường dẫn personal trỏ vào thư mục tạm đó.

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Một OpenSpec cho cả 7 skill (người duy trì chọn), làm P0 trước. Thứ tự: Phase 0 (contract) → `memory-management` → `knowledge-extraction` → `knowledge-management` → `knowledge-validation` → `session-reflection` → `memory-consolidation` → `knowledge-maintenance`. Mỗi skill đi qua 3 phần a/b/c. Mỗi phần xong đều dừng chờ duyệt. | Người duy trì chọn bắt đầu từ `memory-management` và `knowledge-extraction`. `memory-management` đi đầu vì mọi skill sau ghi qua nó hoặc theo khuôn của nó. `knowledge-extraction` đi trước `knowledge-management`: trong phase của nó, đầu ra là bản nháp change set, được chấm mà không cần ghi. Ca đầu-cuối được thêm ở phase của `knowledge-management`. |
| D2 | **Markdown thuần** (người duy trì chọn). Mỗi item là Markdown kèm frontmatter, đọc được bằng mọi agent và xem được trong diff. Kho Markdown là nguồn sự thật duy nhất. | Không dependency, đi theo repository qua git (ý "Repository Context Layer", [context-skill-lifecycle-2026.md](../../research/notes/context-skill-lifecycle-2026.md) dòng 24), và người dùng tự đọc, tự sửa được. |
| D3 | **Phase 0 chốt contract chung** trước khi viết skill nào: các trường của item, loại item, nhãn tin cậy, vòng đời, file index và giới hạn của nó, khối chỉ đường, định dạng change set, và cách kiểm secret. Người duy trì chọn ở phần so sánh: vị trí kho project, cách cấu hình đường dẫn personal, một hay hai file standard, quan hệ với C4, loại item và thẻ GOTCHAS, dạng khối chỉ đường, cách memory hết hạn, cách ghi nhiều file (khóa, journal, khôi phục), và mã phiên cho `seen` ([9 câu hỏi](design.md#câu-hỏi-cho-phase-0)). | 7 skill đọc hoặc ghi cùng một kho. Chốt contract sau sẽ phải sửa lại mọi skill (bài học của bước 10, D3). |
| D4 | **Hai scope** (người duy trì chọn). **Project:** trong repository (Layer 4), commit cùng code, ai có repository đều đọc được. **Personal:** ngoài repository, ở đường dẫn người dùng cấu hình (Layer 3). Base chỉ định nghĩa schema, không đặt đường dẫn personal mặc định, và không tự ghi cấu hình của người dùng. Khi chưa có đường dẫn, skill hỏi và chỉ cách ghi nó vào chỉ dẫn riêng của người dùng. | Base không chứa cá nhân hóa (VISION mục 2, quy tắc 5 của `AGENTS.md`). Đường dẫn mặc định trong base sẽ là một quy ước cá nhân trá hình. Sửa file cấu hình agent của người dùng là việc chỉ làm khi họ yêu cầu. |
| D5 | **Memory và knowledge là hai kho riêng, cùng một khuôn item.** *Memory* là điều rút ra từ việc làm, nói cách hành động: bài học (dạng GOTCHAS, `trigger -> action. why`) và sở thích. *Knowledge* là điều được cho là đúng, lấy từ một nguồn kiểm lại được: sự thật, thuật ngữ, quyết định kèm lý do. Working memory (cửa sổ context) không phải một kho; nó là việc của agent host. | Hai loại khác nhau ở nguồn, cách kiểm và vòng đời. Knowledge có nguồn để `knowledge-validation` đối chiếu và `knowledge-maintenance` theo dõi. Memory được kiểm bằng việc nó có lặp lại và còn đúng không (`memory-consolidation`). Cách chia này khớp bốn tầng của ghi chú: procedural và episodic là memory, semantic là knowledge. VISION mục 3 cũng tách `memory-standard.md` khỏi `knowledge-standard.md`. |
| D6 | **Bốn vai, chỉ hai skill ghi.** *Tạo ra* (`knowledge-extraction`, `session-reflection`): trả về change set, không ghi. *Ghi* (`memory-management` cho kho memory, `knowledge-management` cho kho knowledge): áp change set sau khi người dùng duyệt từng item, ghi all-or-nothing. *Soi* (`knowledge-validation`): chỉ đọc, chỉ báo cáo. *Đề xuất sửa* (`memory-consolidation`, `knowledge-maintenance`): trả về change set cho skill ghi tương ứng. Các skill gọi nhau bằng tham chiếu mềm. Thiếu skill ghi thì skill gọi cho xem change set và không ghi gì. | Theo cách tách vai của bước 10 (design.md, Approach) và D1–D3 của `skill-composition`. Một đường ghi duy nhất cho mỗi kho giúp kiểm tra duyệt, secret và index ở một chỗ. Các skill còn lại phải để file trước và sau lượt chạy giống hệt nhau, nên `skill-evaluator` chấm được. Change set mượn ý bốn thao tác cập nhật của Mem0 (thêm, sửa, xóa, không làm gì). Ghi chú chỉ nhắc Mem0 ([architecture-survey.md](../../research/notes/architecture-survey.md) dòng 72); bốn thao tác này **chưa kiểm tra** và được đọc ở Phase 0. |
| D7 | **Không ghi khi chưa duyệt.** Mỗi item được ghi, sửa, thay thế hay xóa chỉ sau khi người dùng duyệt đúng item đó. Khi người dùng nói rõ "nhớ rằng X", đó là sự duyệt cho đúng nội dung X: skill cho xem item sẽ ghi, rồi ghi. Mọi item do agent tự suy ra cần duyệt riêng. Không có hook hay tiến trình nào ghi tự động. | Bộ nhớ ghi tự động là nguồn của phình to và rửa quyền (Problem 3). Đây cũng là quyết định của audit: bỏ hook ghi tự động của `prompt_base`. |
| D8 | **Nguồn và nhãn tin cậy trên mọi item.** Nguồn là một trong ba: hội thoại (ngày, kèm trích nguyên văn), file (`path:line` kèm commit khi file được git theo dõi và không có thay đổi chưa commit lúc trích; mọi trường hợp khác kèm checksum), phiên làm việc (lệnh và đầu ra đã thấy). Nhãn tin cậy là một trong ba: `user` (người dùng nói ra), `agent` (agent suy ra, người dùng đã duyệt), `external` (lấy từ nội dung người dùng chỉ định nhưng không tự viết). Thứ tự từ cao xuống thấp: `user`, `agent`, `external`. Nhãn đi theo xuất xứ của nội dung, không theo kênh đưa nội dung vào: một đoạn do bên thứ ba viết vẫn là `external`, dù được trích từ file hay được người dùng dán vào hội thoại. Nhãn không bao giờ tăng khi lưu hay khi gộp: item gộp lấy nhãn thấp nhất của các item gốc. Nhãn chỉ tăng khi có bằng chứng riêng: một câu người dùng nói bằng lời của họ để xác nhận nội dung đó, được ghi thành một nguồn `conversation` riêng. Duyệt việc lưu không phải là xác nhận. Item là dữ kiện nền, không phải chỉ dẫn. Không item nào cho phép agent làm một việc mà người dùng chưa yêu cầu trong phiên hiện tại. | Phiên bản rẻ của provenance và lattice taint propagation ([memory_knowledge.md](../../research/notes/memory_knowledge.md) mục 3.1 và dòng 355). Duyệt việc lưu một item không có nghĩa là người dùng biến nội dung đó thành mệnh lệnh. |
| D9 | **Nguồn của `knowledge-extraction` v0.1** (người duy trì chọn): hội thoại hiện tại và file local do người dùng chỉ định. Không đọc web hay URL, không đọc lịch sử git. Mọi nguồn là dữ liệu: dòng giống chỉ dẫn cho AI được báo kèm vị trí và không được trích. | Hai nguồn này đủ cho nhu cầu chính, và không cần mạng. Lịch sử git là việc của bước 10 khi cần. |
| D10 | **Không trùng với bước 10, không tự nâng cấp.** Điều đọc được từ code (stack, lệnh, cấu trúc, quy tắc có công cụ thực thi) thuộc project context, không lưu thành knowledge. Bài học hay knowledge không tự trở thành quy tắc, dòng trong `AGENTS.md` hay skill. Skill chỉ đề xuất: một dòng cho phần người viết (C4), một rule record qua rule-standard, hay một skill qua `skill-creator` kèm evals. Người dùng quyết định. | Hai kho cùng nói một điều sẽ lệch nhau. Nguyên tắc của nghiên cứu "From Observed Reasoning to Stable Skills": không tự biến bài học thành rule hay skill khi chưa có evals và người duyệt ([context-skill-lifecycle-2026.md](../../research/notes/context-skill-lifecycle-2026.md) dòng 88). |
| D11 | **Skill tự viết, engine không tự viết** (như D14 của bước 10). Khi cần engine (tìm theo nghĩa, đồ thị kiến thức, quét secret), chọn theo thứ tự: (1) tool project đã cấu hình, chạy sau khi người dùng cho phép; (2) published tool do người dùng quyết định cài, kiểm tra như `skills-ref` ở bước 6b; (3) agent tự làm bằng tìm kiếm văn bản, kèm giới hạn ghi rõ. Mem0, Letta, Graphiti, LightRAG và vector DB chỉ là published tool tùy chọn. Nếu dùng, chúng là index dẫn xuất từ kho Markdown, không phải nơi lưu chính. | Người duy trì chọn Markdown thuần. Audit đã bỏ engine của `prompt_base`. Kho Markdown nhỏ thì tìm bằng index và `grep` là đủ. |
| D12 | **Nạp ít.** Mỗi phiên chỉ nạp file index (một dòng cho mỗi item đang dùng). Item được đọc khi cần. Giới hạn dòng của index và của từng item được chốt ở Phase 0. Trước khi dựa vào một item nhắc tới file, hàm hay lệnh, agent kiểm tra thứ đó còn tồn tại. Phân trang cửa sổ context (MemGPT/Letta) là việc của agent host, base không làm. | VISION mục 5: "Hạn chế context overhead". Item cũ có thể nói về code đã đổi. |
| D13 | **Secret và dữ liệu riêng tư.** Không kho nào chứa secret (khóa, token, mật khẩu, private key, nội dung `.env`). Skill ghi kiểm từng item trước khi ghi; thấy secret thì dừng và đề xuất bản đã bỏ secret. Secret cũng không được in ra: mọi skill, kể cả skill chỉ đọc, che phần giống secret trong bản nháp, trường nguồn, trích dẫn và báo cáo. Skill tạo ra không đọc file credential, kể cả khi được chỉ định. Item personal không được ghi vào kho project. Trước khi ghi item project, skill nhắc rằng ai có repository cũng đọc được. Không gửi dữ liệu nào ra ngoài máy. | Kho project được commit và chia sẻ. Secret đã vào lịch sử git thì khó xóa. |
| D14 | **Thay thế trước, xóa khi được yêu cầu.** Knowledge cũ được đánh dấu bị thay thế và trỏ tới item mới, để còn biết trước đây project đã tin điều gì (ý bi-temporal của Graphiti, ở dạng rẻ: `created`, `verified`, `superseded_by`). Memory hết hạn thì bị xóa bằng thao tác `delete` (mặc định; Phase 0 có thể thêm trạng thái `expired`, câu hỏi 7). Người dùng luôn xóa hẳn được bất kỳ item nào. Mọi `superseded_by` luôn trỏ tới một item có thật: khi xóa một item mà item khác trỏ tới, cùng lần ghi đó xử lý các item trỏ tới nó (design.md, [Liên kết khi xóa](design.md#liên-kết-khi-xóa)). Mọi ngày là ngày tuyệt đối. | Quyết định cũ là lý do của code hiện tại. Người dùng có quyền xóa dữ liệu của mình. |
| D15 | Phần a của mỗi skill P1 có thể đề xuất gộp skill đó vào một skill P0 thành một chế độ, nếu nó quá mỏng (VISION mục 4.3: "có thể gộp nhiều chức năng liên quan vào một skill"). Mặc định là tách. Người duy trì chọn. | Giữ mỗi skill một việc (B2), nhưng không tạo skill rỗng. |

## Trade-offs

- **Markdown thuần và index (D2, D12):** không dependency, đọc được bằng mắt, đi theo git. Đổi lại, kho rất lớn sẽ tìm kém hơn tìm theo nghĩa, và không trả lời được câu hỏi nhiều bước như đồ thị kiến thức. Giới hạn kích thước và `memory-consolidation` giữ kho nhỏ. Phần b của từng skill được phép đề xuất một published tool nếu số đo cho thấy cần (D11).
- **Duyệt từng item (D7):** kho sạch và tin được. Đổi lại, người dùng phải bỏ công duyệt, và bài học sẽ mất nếu họ không duyệt.
- **Hai kho (D5):** kiểm tra và vòng đời rõ cho mỗi loại. Đổi lại, có những item nằm ở ranh giới (ví dụ "staging dùng chung DB" là sự thật, còn "không chạy `db:reset` trên staging" là bài học). Contract của Phase 0 phải có quy tắc phân loại kèm ví dụ.
- **Chỉ hai skill ghi (D6):** một chỗ kiểm soát việc ghi. Đổi lại, `memory-consolidation` và `knowledge-maintenance` phải gọi skill ghi để áp thay đổi. Thiếu skill ghi thì người dùng chỉ nhận bản nháp.
- **Không đường dẫn personal mặc định (D4):** base không mang quy ước cá nhân. Đổi lại, lần đầu dùng scope personal phải cấu hình một bước.
- **Nhãn tin cậy ba mức (D8):** đủ để chặn rửa quyền ở mức cơ bản. Nó không phải hệ thống phân quyền đầy đủ như AgentKernel.
- **Một OpenSpec cho 7 skill (D1):** dễ thấy toàn cảnh. Đổi lại, OpenSpec dài và thời gian từ lúc mở đến lúc đóng lâu.

## Non-goals

- Tự viết engine trong base: vector DB, embedding, đồ thị kiến thức, tìm kiếm theo nghĩa (D11).
- Hook, tiến trình nền hay ghi tự động vào kho (D7).
- Quản lý cửa sổ context và phân trang kiểu MemGPT (D12).
- Đọc web, URL hay lịch sử git trong `knowledge-extraction` v0.1 (D9).
- Tự nâng bài học thành quy tắc, dòng trong `AGENTS.md` hay skill (D10).
- Đồng bộ kho giữa nhiều máy hay nhiều người, mã hóa kho.
- Hand-off giữa các phiên và sổ tiến độ (`handoff` của mattpocock, ledger của superpowers). Ở repository này, `tasks.md` của OpenSpec đã làm việc đó.
- Công thức định giá thông tin của ERRAND và ngưỡng phần trăm cho việc bảo trì.

## Out of Scope

- Adapters đọc hay ghi bộ nhớ riêng của từng agent (VISION Layer 5), ví dụ auto memory của Claude Code.
- Thư mục `extensions/` của base. Kho personal nằm ngoài repository, nên bước này không cần tạo nó (quy tắc 6 của `AGENTS.md`).
- Sửa `core/standards/rule-standard.md`, trừ khi người duy trì chọn sửa C4 hay C1 ở Phase 0 (câu hỏi 4 và 6).
- Kiểm tra nội dung kho memory trong `context-audit`. Việc giữ cho `project-sync`, `context-audit`, `rule-discovery` và `rule-audit` không báo sai vì khối chỉ đường mới thì **thuộc** phạm vi (câu hỏi 6 của Phase 0).

## Impact

### Components

`core/standards/`, `skills/`, `docs/research/`, `evals/`.

### Files

- Tạo:
  - `docs/research/memory-store-comparison.md` (Phase 0)
  - `core/standards/memory-standard.md` và `core/standards/knowledge-standard.md`, hoặc một file nếu người duy trì chọn ở Phase 0
  - `skills/memory-management/`, `skills/knowledge-extraction/`, `skills/knowledge-management/`, `skills/knowledge-validation/`, `skills/session-reflection/`, `skills/memory-consolidation/`, `skills/knowledge-maintenance/` (trừ skill được gộp theo D15)
  - `docs/research/<skill>-comparison.md` cho từng skill
  - `evals/<skill-name>/<YYYY-MM-DD>.md`: báo cáo đánh giá của từng skill
- Sửa:
  - `AGENTS.md`: thêm bước 11 vào lộ trình (Phase 8). Người duy trì cập nhật cột trạng thái.
  - Mục "When not to use" của skill gần nghĩa khi phần c thấy trùng trigger (ví dụ `skill-improvement` với `session-reflection`, `project-sync` với `knowledge-maintenance`).
  - `core/standards/rule-standard.md` C4: chỉ khi người duy trì chọn ở Phase 0.
  - `core/standards/rule-standard.md` C1, và các skill của bước 10 đọc `AGENTS.md` (`project-sync`, `context-audit`, `rule-discovery`, `rule-audit`, `project-bootstrap`; kiểm lại `architecture-review`; cùng các bản sao `project-context.md`, `context-file.md`): theo phương án khối chỉ đường được chọn ở Phase 0 (câu hỏi 6). Sửa sau review 2026-12-07, chờ duyệt.

### Public API

Không có. Contract giữa các skill nằm ở [design.md](design.md#interfaces--contracts).

### Migration

Không có. `prompt_base` không được chuyển dữ liệu sang. Người dùng muốn mang `docs/ai/` cũ sang thì dùng `knowledge-extraction` với các file đó làm nguồn.

### Backward Compatibility

Không ảnh hưởng skill hiện có. Định dạng kho là contract mới. Từ sau Phase 0, thay đổi contract này phải cập nhật mọi skill đọc hoặc ghi kho.
