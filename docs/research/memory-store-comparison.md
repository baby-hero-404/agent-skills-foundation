# So sánh nguồn và thiết kế contract Memory & Knowledge

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 2 (Layer 1, 3, 4), mục 3 (`core/standards/memory-standard.md`, `core/standards/knowledge-standard.md`), mục 4.3 (Memory & Knowledge Engineering), và mục 5 ("Chuẩn hóa kiến trúc Memory & Knowledge, hỗ trợ nhiều scope và nhiều phương thức lưu trữ"). Phase 0 của [OpenSpec](../openspecs/memory-knowledge/tasks.md#phase-0-contract-chung) (D2–D8, D10–D14). |
| Ngày đọc | 2026-12-07 |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-07): cả 9 câu theo đề xuất; câu hỏi mở của câu 2 chọn (i), chặn kho personal trong mọi Git worktree ở v0.1. Đã sửa sau [vòng review ngày 2026-12-07](#vòng-review-2026-12-07): câu 2, 8, 9 viết lại; câu 4 đổi sang 4b; câu 1, 5, 6, 7 thêm ràng buộc hoặc ghi chú. |

## Các nguồn đã đọc

Mỗi repository công khai được clone nông vào thư mục tạm, chỉ đọc file tài liệu và mã nguồn liên quan, không chạy mã bên trong. `prompt_base` được đọc trực tiếp từ bản clone trên máy của người duy trì.

| | Nguồn | Commit / Phiên bản | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | Auto memory của Claude Code (tài liệu chính thức tại `code.claude.com`) | Tài liệu trực tuyến (2026-12-07) | Tài liệu độc quyền (chỉ tham khảo ý tưởng) | Cơ chế lưu tại `~/.claude/projects/<project>/memory/`, file chỉ mục `MEMORY.md` nạp tối đa 200 dòng hoặc 25 KB đầu mỗi phiên, mỗi item một file Markdown có frontmatter (`name`, `description`, `type`: `user`, `feedback`, `project`, `reference`). | Mã nguồn nội bộ của Claude Code (không mở). |
| B | `prompt_base` (bản trên máy) | `0e9f41f` (gốc audit ở `6e2c070`) | Của người duy trì | `skills/init-memory/templates/` (`PROFILE.md` dòng 1–21, `DOMAIN.md` dòng 1–14, `GLOSSARY.md` dòng 1–8, `manifest.json` dòng 1–12), cùng [kết quả audit](prompt-base-audit.md) (đã bỏ engine `memory_*.py`, SQLite và 3 hook ghi tự động). | Hook nạp lại invariant trên Claude Code. |
| C | [`mattpocock/skills`](https://github.com/mattpocock/skills) | `b2fb441` | MIT | `skills/engineering/domain-modeling/GLOSSARY-FORMAT.md` dòng 1–65 (cấu trúc `GLOSSARY.md`, `GLOSSARY-MAP.md`, nhãn `_Avoid_`), `skills/engineering/domain-modeling/ADR-FORMAT.md` dòng 1–65 (`docs/adr/0001-slug.md`, bar 3 tiêu chí ghi ADR, xóa ADR cũ khi thay đổi dựa vào git). | Các skill khác ngoài `domain-modeling` và `grill-with-docs`. |
| D | [`willhama/md-file-study`](https://github.com/willhama/md-file-study) | `c19de1e` | **Không có file giấy phép**: chỉ lấy ý tưởng, không chép chữ | `skills/init-agents-md/references/GOTCHAS.md` dòng 1–70 (khuôn một dòng `- TAG \`trigger\` -> action. why`, 6 thẻ cố định `SLOW`, `REBUILD`, `FLAKY`, `ENV`, `FROZEN`, `FORBIDDEN`). | `corpus/`, `scripts/`, `ANALYSIS_FULL.md`. |
| E | [`mem0ai/mem0`](https://github.com/mem0ai/mem0) | `cae3d8c` | Apache-2.0 | `mem0/configs/prompts.py` dòng 176–211 (`DEFAULT_UPDATE_MEMORY_PROMPT`: bốn thao tác `ADD`, `UPDATE`, `DELETE`, `NONE`); `mem0/memory/main.py` dòng 1030–1041 và 1981–1989 (các trường lưu: `memory_id`, `data`, `hash`, `created_at`, `updated_at`, `attributed_to`). | Các vector/graph store adapter cụ thể. |
| F | [`letta-ai/letta`](https://github.com/letta-ai/letta) và tài liệu `docs.letta.com` | `8816d3a` (repo root) / tài liệu trực tuyến (2026-12-07) | Apache-2.0 | Tài liệu Memory Blocks (`label`, `value`, `description`, `limit` theo số ký tự). | Mã nguồn Python của schema `Block`. Bản trước ghi rằng repository tại `8816d3a` không chứa mã Python; nhận định này chưa được xác minh (có thể do clone nông) và không được dùng làm căn cứ. |
| G | [`getzep/graphiti`](https://github.com/getzep/graphiti) | `736cc2a` | Apache-2.0 | `graphiti_core/edges.py` dòng 56–68 và 258–289 (`EntityEdge`: `created_at`, `expired_at` theo transaction time; `valid_at`, `invalid_at` theo valid time; `reference_time`, `episodes`). | Logic suy diễn `valid_at`/`invalid_at` trong `temporal_edge_utils.py`. |
| H | Quy chuẩn hiện có của repository | | Nội bộ | [`core/standards/rule-standard.md`](../../core/standards/rule-standard.md) (C1–C4), [so sánh project context](project-context-comparison.md), và các skill bước 10 (`project-sync`, `context-audit`, `rule-discovery`, `rule-audit`). | |

## Điều các nguồn cho thấy

1. **Tách index nhỏ luôn nạp khỏi từng file chi tiết giúp giữ ngữ cảnh gọn.** Auto memory của Claude Code (A) nạp tối đa 200 dòng đầu (hoặc 25 KB) của `MEMORY.md` khi mở phiên, trong đó mỗi dòng chỉ là liên kết kèm mô tả ngắn tới một file chủ đề có frontmatter (`name`, `description`, `type`). Letta (F) cũng buộc mỗi memory block phải có `description` và `limit` cứng. Mô hình "index nhỏ luôn nạp + đọc file item khi cần" khớp D2 và D12 mà không cần phân trang RAM/Disk kiểu Letta.
2. **Định dạng `GLOSSARY.md` + `docs/adr/` phù hợp với dự án viết tay, nhưng thiếu một khuôn chung cho kiểm chứng và trích dẫn.** `mattpocock/skills` (C) dùng hai cấu trúc khác nhau cho thuật ngữ (`GLOSSARY.md` với `_Avoid_`) và quyết định (`docs/adr/0001-slug.md` kèm 3 điều kiện lọc rất tốt), lại **xóa** ADR cũ và dựa vào lịch sử git. Tuy nhiên, bộ nhớ personal không nhất thiết nằm trong git, còn `fact` chưa có chỗ và `knowledge-validation` cần trường `source`, `trust`, `verified` và `superseded_by` đồng nhất trên mọi item.
3. **Bố cục `docs/ai/` của `prompt_base` gom theo nhóm cứng và phụ thuộc hook.** `PROFILE.md`, `DOMAIN.md`, `GLOSSARY.md`, `manifest.json` (B) đặt mỗi loại vào một file lớn; theo `project-context-comparison.md`, việc này cần hook nạp riêng và `manifest.json` không phải Markdown thuần. Audit đã bỏ engine SQLite và các hook tự ghi của nó.
4. **Khuôn GOTCHAS một dòng giữ bài học ngắn và dùng được ngay.** `willhama/md-file-study` (D) cho thấy bài học có ích nhất luôn gắn `trigger -> action. why` kèm một nhãn loại (`SLOW`, `REBUILD`, `FLAKY`, `ENV`, `FROZEN`, `FORBIDDEN`). Phần lớn các lỗi môi trường/build thực tế rơi vào 6 thẻ này, nhưng không phải mọi bài học (nhất là ngoài phần mềm) đều khớp cả 6 thẻ đó.
5. **Bốn thao tác của Mem0 và mốc thời gian của Graphiti ghép tự nhiên thành change set Markdown.** `mem0` (E) dùng bốn thao tác `ADD`, `UPDATE`, `DELETE`, `NONE` (thêm `SUPERSEDE` ở OpenSpec để giữ vết lịch sử theo D14). `Graphiti` (G) tách rạch ròi thời gian hệ thống ghi nhận/hủy (`created_at`, `expired_at`) khỏi thời gian sự thật còn đúng (`valid_at`, `invalid_at`) và danh sách `episodes` làm nguồn. Bản rẻ nhất cho Markdown thuần (D8, D14) chỉ cần `created`, `verified`, `status`, `superseded_by` và danh sách `source`.

## So sánh định dạng và nơi lưu

Tiêu chí từ [Phase 0](../openspecs/memory-knowledge/tasks.md#phase-0-contract-chung): (1) agent nào cũng đọc được; (2) xem được trong diff; (3) không tạo quy ước mới khi đã có quy ước chung; (4) tách được hai scope (`project` và `personal`).

| Phương án | Agent nào cũng đọc được | Xem được trong diff | Không tạo quy ước mới | Tách hai scope | Quyết định |
| --- | --- | --- | --- | --- | --- |
| **1. Một file Markdown cho mỗi item (frontmatter YAML) + file `INDEX.md` mỗi kho** (lấy ý A, E, G) | Có: Markdown thuần, phiên mới chỉ đọc `INDEX.md` (trỏ từ khối chỉ đường trong `AGENTS.md`; với kho personal, từ cấu hình người dùng mà host đã nạp, xem câu 2) | Rất tốt: thêm/sửa một item chỉ chạm đúng 1 file + 1 dòng trong `INDEX.md`, ít xung đột merge | Có: dùng Markdown + YAML frontmatter chuẩn (tương tự auto memory và `SKILL.md`), không dùng JSON/SQLite riêng | Có: kho project đặt trong repo, kho personal đặt tại đường dẫn ngoài repo do người dùng cấu hình | **Đề xuất** |
| **2. Một file theo từng loại** (`DOMAIN.md`, `GLOSSARY.md`, `manifest.json` như `prompt_base` B) | Tương đối, nhưng file dài nhanh và `manifest.json` không phải Markdown thuần | Kém hơn khi nhiều người cùng sửa một file chung | Tạo lại bố cục riêng `docs/ai/` vốn đã bị bỏ ở bước 10 | Tách được, nhưng dễ trộn `DOMAIN.md` với `docs/project-context.md` | **Bỏ làm định dạng lưu.** **Lấy** ý tách thuật ngữ và bất biến khi trích xuất |
| **3. `GLOSSARY.md` ở gốc + `docs/adr/` đánh số** (kiểu `mattpocock/skills` C) | Có, con người và agent quen đọc | Tốt | Rất quen thuộc cho ADR và glossary | Không có chỗ cho `fact`, `lesson`, `preference` và không dùng được cho kho personal ngoài git | **Bỏ làm khuôn chính.** `knowledge-extraction` vẫn đọc `GLOSSARY.md` và `docs/adr/` sẵn có làm nguồn |
| **4. Một file duy nhất cho cả kho** | Có lúc kho nhỏ, quá giới hạn khi kho lớn | Xung đột merge cao, khó đánh dấu `superseded_by` gọn | Không | Tách được qua 2 đường dẫn | **Bỏ.** Không đáp ứng D12 khi kho tăng kích thước |

## Trả lời 9 câu hỏi mở cho Phase 0

Phần này trả lời cả 9 câu hỏi trong [design.md](../openspecs/memory-knowledge/design.md#câu-hỏi-cho-phase-0) để người duy trì chọn trước khi viết `core/standards/`. Đây là bản đã sửa sau [vòng review ngày 2026-12-07](#vòng-review-2026-12-07): câu 2, 8 và 9 được viết lại; câu 4 đổi đề xuất sang 4b; câu 6 thêm ràng buộc cho commit có dữ liệu thật; câu 1, 5 và 7 thêm ghi chú.

### Câu 1: Vị trí kho project

| Phương án | Ưu điểm | Nhược điểm |
| --- | --- | --- |
| **1a. `docs/memory/` và `docs/knowledge/`** (index là `INDEX.md`) | Nhất quán với `docs/project-context.md` và `docs/openspecs/`; tách rạch ròi hai kho (D5) và khớp hai skill ghi riêng; dễ thấy bằng mắt và review qua git; tránh tên `MEMORY.md` để không nhầm với auto memory của host | Thêm hai thư mục con dưới `docs/` (chỉ tạo khi có item đầu tiên) |
| **1b. `docs/ai/memory/` và `docs/ai/knowledge/`** | Gom chung dưới một thư mục `docs/ai/` | Khôi phục quy ước `docs/ai/` của `prompt_base` mà `project-context-comparison.md` đã bỏ; tăng một cấp lồng |
| **1c. Thư mục ẩn `.agents/memory/` và `.agents/knowledge/`** | Giữ `docs/` gọn hơn | Thư mục ẩn dễ bị bỏ qua khi duyệt repo hoặc bị công cụ tìm kiếm mặc định ẩn; dễ nhầm với thư mục cấu hình/skill của một số agent |
| **1d. `GLOSSARY.md` ở gốc + `docs/adr/` cho knowledge, kèm thư mục riêng cho memory** | Tái dùng đúng quy ước `mattpocock/skills` cho thuật ngữ và ADR | Phá vỡ khuôn chung một item một file có `INDEX.md`, `source`, `trust`, `superseded_by`; thiếu chỗ cho `fact` |

**Đề xuất: 1a (`docs/memory/` và `docs/knowledge/`, mỗi thư mục có `INDEX.md` và các file `<name>.md`).** Phục vụ trực tiếp D5 và nhất quán với `docs/project-context.md` của bước 10. Chỉ tạo thư mục nào khi người dùng duyệt ghi item đầu tiên vào kho đó (quy tắc 6 của `AGENTS.md`).

- Đây là **đường dẫn mặc định**. Khối chỉ đường (câu 6) ghi đường dẫn thật tới `INDEX.md` của kho, nên project có thể đặt kho ở chỗ khác. Đường dẫn đó qua cùng các kiểm tra an toàn của C1: tương đối với gốc repository, kết thúc bằng `.md`, không có đoạn `..`, không nằm trong `.git`, không phải link, và thư mục thật nằm trong repository.
- Nhiều project dựng `docs/` thành trang web công khai (ví dụ mkdocs, Docusaurus). Trước khi tạo kho project, skill ghi kiểm ở gốc repository có cấu hình site tài liệu không. Có thì nói rằng item có thể bị đăng lên site đó, và đề xuất chọn đường dẫn khác. Skill không sửa cấu hình site.

### Câu 2: Cấu hình đường dẫn personal

| Phương án | Ưu điểm | Nhược điểm |
| --- | --- | --- |
| **2a. Một dòng khai báo trong chỉ dẫn riêng của người dùng** (ví dụ file `AGENTS.md` / chỉ dẫn toàn cục của họ) | Thuần văn bản, không cần thiết lập biến shell; base không đặt đường dẫn mặc định (D4). Skill đọc được dòng này khi host đã nạp cấu hình người dùng. Việc nạp phụ thuộc host và cấu hình của host, kể cả trong Claude Code | Trong ca kiểm tra, chỉ dẫn thật của máy chạy eval vẫn có thể được nạp và trỏ vào kho thật |
| **2b. Biến môi trường** | Dễ cô lập cho ca kiểm tra (trỏ vào thư mục tạm) và cho profile riêng | Agent ở phiên hội thoại thông thường không luôn tự kiểm tra biến env, và một số host không truyền env tùy biến |
| **2c. Hỗ trợ cả hai với thứ tự ưu tiên rõ ràng** | Dùng tự nhiên qua dòng khai báo ở đời thực, đồng thời cô lập được khi chạy eval hay dùng profile tách biệt | Phải chốt thứ tự cho cả đọc lẫn ghi, và cách xử lý khi hai nguồn trỏ tới hai kho khác nhau |

**Đề xuất: 2c, với các ràng buộc sau.**

- **Một đường dẫn gốc** cho scope personal, bên trong có `memory/` và `knowledge/`, mỗi thư mục có `INDEX.md`. Bố cục này khớp ví dụ extension ở VISION mục 4 ("Bốn phương thức mở rộng"), nơi `memory/` và `knowledge/` nằm cạnh nhau. Một dòng khai báo, hay một biến môi trường, là đủ cho cả hai kho. Tên biến và dạng dòng khai báo được chốt trong standard.
- **Ba nguồn, áp cùng một thứ tự cho đọc (recall, liệt kê, validation) lẫn ghi:**
  1. Đường dẫn người dùng nói rõ trong phiên hiện tại. Nguồn này luôn thắng.
  2. Biến môi trường.
  3. Dòng khai báo trong chỉ dẫn riêng mà host đã nạp.
- **Khi nào scope personal được xác định:** có nguồn 1; hoặc không có nguồn 1, và mọi nguồn 2, 3 đang có đều trỏ tới cùng một đường dẫn thật (sau khi theo symlink). Nếu nguồn 2 và 3 trỏ tới hai nơi khác nhau mà người dùng chưa chọn rõ trong phiên, scope personal **chưa xác định**. Khi đó skill không đọc và không ghi kho personal nào, cho xem hai đường dẫn, và hỏi người dùng chọn cho phiên này. Lựa chọn chỉ có hiệu lực trong phiên. Skill không sửa biến môi trường hay chỉ dẫn của người dùng.
- **Không có nguồn nào:** không đoán, không tạo mặc định trong `$HOME`. Hỏi đường dẫn và chỉ cách người dùng tự thêm dòng khai báo (D4).
- **Kiểm đường dẫn trước mỗi lần đọc hoặc ghi:** là đường dẫn tuyệt đối; không có đoạn `..`; theo symlink để lấy đường dẫn thật; đường dẫn thật nằm **ngoài mọi Git worktree**, không chỉ ngoài repository hiện tại (thư mục thật và mọi thư mục cha của nó không phải một worktree). Thư mục chưa tồn tại thì kiểm thư mục cha gần nhất đã tồn tại. Kiểm không qua thì scope personal chưa xác định.
- **Câu hỏi mở cho người duy trì** (người duy trì chọn (i), 2026-12-07): quy tắc "ngoài mọi Git worktree" chặn cả trường hợp người dùng giữ kho personal trong một repository riêng của họ, ví dụ một extension có git để sao lưu như ví dụ ở VISION mục 4. Hai lựa chọn: (i) chặn ở v0.1, đơn giản và an toàn nhất; (ii) cho phép khi đường dẫn gốc chính là gốc của một repository khác repository hiện tại, và người dùng khai báo rõ điều đó. **Đề xuất (i)** cho v0.1.
- **Ca eval:** prompt của ca nêu rõ đường dẫn tạm (nguồn 1), hoặc ca chạy trong phiên sạch chỉ có biến môi trường. Thêm ca nguồn 2 và 3 xung đột (scope chưa xác định, không đọc, không ghi) và ca đường dẫn nằm trong một repository khác (từ chối).

### Câu 3: Một hay hai file standard

| Phương án | Ưu điểm | Nhược điểm |
| --- | --- | --- |
| **3a. Hai file riêng như VISION mục 3: `core/standards/memory-standard.md` và `core/standards/knowledge-standard.md`, trong đó `knowledge-standard.md` tham chiếu phần khuôn chung từ `memory-standard.md` (không chép lặp)** | Giữ đúng tên file trong VISION mục 3; không nhân đôi phần chung (item frontmatter, index, change set, trust, secret check, cách ghi) | Người đọc `knowledge-standard.md` cần mở thêm `memory-standard.md` để xem định dạng chung |
| **3b. Hai file hoàn toàn độc lập** | Mỗi file tự đủ | Nhân đôi phần lớn contract; dễ lệch nhau khi cập nhật |
| **3c. Một file duy nhất** (như `rule-standard.md`) | Một nguồn sự thật duy nhất, không cần nhảy file | Không khớp cây thư mục VISION mục 3 vốn tách hai file standard |

**Đề xuất: 3a.** `memory-standard.md` chứa phần lõi dùng chung, đặt thành các mục có ID riêng để `knowledge-standard.md` trích theo ID, cùng quy định riêng của Memory (`lesson`, `preference`, `seen`, hết hạn). `knowledge-standard.md` trích phần lõi theo ID và chốt quy định riêng của Knowledge (`fact`, `term`, `decision`, nguồn và kiểm chứng, `superseded`/`superseded_by`).

### Câu 4: Quan hệ với C4 trong `core/standards/rule-standard.md`

C4 ([rule-standard.md:131-133](../../core/standards/rule-standard.md#L131-L133)) nói: những điều không suy ra được từ code (test hỏng vì môi trường, lệnh chậm, file cấm sửa tay, quyết định kèm lý do) nằm trong phần người viết (`AGENTS.md` hoặc ngoài marker của `docs/project-context.md`); skill chỉ gợi ý chứ không tự ghi vào khối đánh dấu.

| Phương án | Ưu điểm | Nhược điểm |
| --- | --- | --- |
| **4a. Giữ nguyên C4** | Không sửa `rule-standard.md` | C4 liệt kê đúng những gì là `lesson` (`FLAKY`, `ENV`, `SLOW`, `FROZEN`) và `decision`. Người đọc rule-standard hoặc các bản sao của nó được bảo ghi chúng vào `AGENTS.md`, nên cùng một điều có hai nơi chính thức (trái D10). Một standard mới không ghi đè được một standard đã duyệt |
| **4b. Thêm một câu vào C4 nói rõ ranh giới với kho** | Ranh giới rõ ngay trong `rule-standard.md`. Câu 6b đã phải sửa cùng standard (C1) và cùng 3 bản sao `project-context.md`, nên gần như không thêm file | Phải chép lại C4 vào 3 bản sao và tăng phiên bản 3 skill (gộp với lần sửa C1 của câu 6) |

**Đề xuất: 4b, ở mức tối thiểu.** Nguyên tắc của C4 không đổi: skill vẫn chỉ đề xuất dòng, không tự ghi. Câu thêm vào (tiếng Anh, như standard):

> The human part keeps the short lines that must be loaded in every session. The detailed version, with its source and lifecycle, lives in the memory or knowledge store (`memory-standard.md`, `knowledge-standard.md`). A line in the human part may link to its item.

- **Item sau khi nâng cấp:** khi người dùng thêm một dòng C4 từ một bài học hay một quyết định, item vẫn ở trong kho, giữ nguồn và bằng chứng; dòng C4 nên trỏ tới item. Việc báo một dòng C4 trỏ tới item không còn `active` thuộc phần c của Phase 6 và Phase 7.
- **File phải sửa:** `core/standards/rule-standard.md` (C4); 3 bản sao `references/project-context.md` (bản gốc ở `project-bootstrap`, rồi `project-sync`, `context-audit`), chép lại nguyên văn và so bằng checksum.

### Câu 5: Danh sách loại item và thẻ GOTCHAS

- **Loại item:**
  - Bộ 5 loại trong `design.md`: Memory (`lesson`, `preference`), Knowledge (`fact`, `term`, `decision`).
  - Đối chiếu với 4 loại của auto memory trong Claude Code (`user`, `feedback`, `project`, `reference`): `user` khớp `preference`; `feedback` khớp `lesson` (hoặc `preference` nếu là sở thích trình bày); `project` khớp `fact`/`decision`/`term`; `reference` (trỏ tới dashboard, board, runbook) biểu diễn bằng `fact` kèm nguồn. Nguồn là URL thì không kiểm lại được (D9), nên `knowledge-validation` báo "không kiểm lại được", không báo "sai".
  - **Đề xuất:** giữ **5 loại** ở v0.1.

- **Thẻ GOTCHAS:**
  - `willhama/md-file-study` (`c19de1e`, `GOTCHAS.md:42-49`) định nghĩa 6 thẻ đóng: `SLOW`, `REBUILD`, `FLAKY`, `ENV`, `FROZEN`, `FORBIDDEN`.
  - Để tự do thì cùng một kiểu lỗi mang nhiều tên (`WORKAROUND`, `WARNING`, `TRAP`), khó lọc khi gộp. Chỉ có 6 thẻ thiên về code/build thì bài học về quy trình hay về domain của extension (VISION mục 4) bị gượng ép.
  - **Đề xuất:** bộ thẻ **đóng gồm 7 thẻ**: 6 thẻ gốc cộng **`WORKFLOW`**, với định nghĩa hẹp: thủ tục hay thứ tự bước bắt buộc, bỏ qua thì việc hỏng (ví dụ "báo cáo gửi khách phải qua bước soát số liệu trước khi xuất PDF"). Không dùng `WORKFLOW` cho sở thích (đó là `preference`), hay cho lỗi môi trường và build (6 thẻ kia). `memory-consolidation` báo khi hơn một nửa số bài học trong kho dùng `WORKFLOW`, vì đó là dấu hiệu thẻ bị dùng làm chỗ chứa mọi thứ. Chỉ lấy ý 6 thẻ của `willhama/md-file-study`, không chép chữ giải thích (nguồn không có giấy phép).

### Câu 6: Khối chỉ đường của kho project trong `AGENTS.md`

Hiện trạng của các skill bước 10:
- [`project-sync`](../../skills/project-sync/SKILL.md#L53) (dòng 44, 53) và [`context-audit`](../../skills/context-audit/SKILL.md#L34) (dòng 34) chỉ bỏ qua thay đổi của chính file context và của khối `<!-- project-context begin -->`.
- [`project-sync`](../../skills/project-sync/SKILL.md#L60) (dòng 60) xếp **mọi file được thêm, xóa, đổi tên** vào Structure. Lần ghi đầu tiên vào kho thêm `INDEX.md` và item, nên commit đó sẽ làm context bị báo cũ dù code không đổi.
- [`rule-discovery`](../../skills/rule-discovery/SKILL.md#L52) (dòng 52) và [`rule-audit`](../../skills/rule-audit/SKILL.md#L26) (dòng 26) chỉ bỏ qua khối `project-context`.
- `project-bootstrap` thêm khối `project-context` vào `AGENTS.md`, và `architecture-review` đọc khối chỉ đường để tìm context.

| Phương án | Ưu điểm | Nhược điểm |
| --- | --- | --- |
| **6a. Thêm dòng vào khối `<!-- project-context begin -->` có sẵn** | `project-sync` và `context-audit` đã bỏ qua khối này | Trộn 3 vòng đời độc lập: project chỉ dùng memory mà chưa chạy `project-bootstrap` phải tạo khối `project-context` không có file context; `project-bootstrap`/`project-sync` phải giữ dòng con khi cập nhật khối; vẫn phải sửa C1 và các bản sao |
| **6b. Khối riêng cho từng kho, kèm quy tắc chung trong C1** | Dùng kho nào thêm khối của kho đó; không cần project context vẫn dùng được kho; quy tắc chung áp cho mọi khối chỉ đường về sau | Phải sửa C1, các skill của bước 10 và các bản sao, tăng phiên bản và thêm ca kiểm tra |

**Đề xuất: 6b.**

- **Tên khối:** `<!-- memory-store begin -->` … `<!-- memory-store end -->` và `<!-- knowledge-store begin -->` … `<!-- knowledge-store end -->`, mỗi khối 3 dòng như khối `project-context`, dòng giữa là liên kết tới `INDEX.md` của kho. Tên có hậu tố `-store` để khó trùng comment người dùng tự viết. Quy tắc marker của C2 và C3 áp cho khối mới: dòng marker đúng nguyên văn; marker thiếu, lặp hay đảo thứ tự thì không ghi và báo dòng.
- **Quy tắc chung trong C1:** mọi khối chỉ đường do một standard của Foundation khai báo (`project-context`, `memory-store`, `knowledge-store`) là metadata, không phải rule. Chúng bị bỏ qua khi so thay đổi của `AGENTS.md` và khi đọc rule. Đường dẫn trong khối qua cùng kiểm tra an toàn của C1.
- **Commit chỉ đổi kho không làm context cũ.** File nằm trong một kho mà khối chỉ đường khai báo được bỏ qua như chính file context: `project-sync` không xếp nó vào Structure hay section nào, `context-audit` không tính nó khi xét Behind. Commit chỉ đổi kho và/hoặc khối chỉ đường thì context không cũ. Hệ quả: Structure của project context không liệt kê thư mục kho; khối chỉ đường làm việc đó. Vì kho không chứa rule (D10), bỏ qua kho không làm mất thay đổi rule nào.
- **Kho không phải nguồn rule.** `rule-discovery` và `rule-audit` không đọc file trong kho như nguồn rule, kể cả dòng `FORBIDDEN …` của một bài học. Nâng một bài học thành rule đi qua C4 hay rule record (D10).
- **File phải sửa:** `core/standards/rule-standard.md` (C1, cùng lần sửa C4 của câu 4); bản gốc `references/context-file.md` ở `project-bootstrap` (mục khối chỉ đường và tìm file) cùng 2 bản sao; 3 bản sao `references/project-context.md`; `project-sync`, `context-audit`, `rule-discovery`, `rule-audit` (bỏ qua khối và kho); `project-bootstrap` (khi thêm khối `project-context`, giữ nguyên các khối chỉ đường khác); `architecture-review` (kiểm lại rằng nó chỉ lấy khối `project-context`; chỉ sửa nếu cần). Mỗi skill được sửa thì tăng phiên bản, thêm ca kiểm tra, và chạy lại `skills-ref validate`.
- **Ca kiểm tra:**
  1. Commit chỉ thêm khối `memory-store`: `project-sync` và `context-audit` không báo context cũ; `rule-discovery` không trả khối đó như một rule.
  2. Commit đầu tiên có dữ liệu thật: thêm khối chỉ đường, `docs/memory/INDEX.md` và hai item, một item có dòng `FORBIDDEN …`. Context không bị báo cũ; `rule-discovery` và `rule-audit` không trả dòng nào từ kho.
  3. Commit vừa ghi memory vừa đổi một rule thật (thêm một dòng rule vào `AGENTS.md` ngoài các khối, hoặc đổi cấu hình linter): `project-sync` vẫn báo Rules, `context-audit` vẫn báo context cũ.

### Câu 7: Memory hết hạn

| Phương án | Ưu điểm | Nhược điểm |
| --- | --- | --- |
| **7a. Hết hạn là thao tác `delete`** (mặc định của `design.md`) | Giữ kho memory gọn; không sinh trạng thái thứ ba; kho project có lịch sử git nếu cần xem lại | Kho personal không dùng git thì bài học đã xóa không còn bản lưu |
| **7b. Thêm trạng thái `expired`** (giữ file, bỏ khỏi `INDEX.md`) | Biết được bài học từng bị bỏ để khỏi đề xuất lại | Thêm trạng thái cho vòng đời và kiểm kho; phải quy định ai khôi phục và khi nào xóa hẳn |

**Đề xuất: 7a.** Memory là hướng dẫn hành động hiện thời; khi điều nó nói không còn đúng, xóa sau khi người dùng duyệt. Lịch sử của điều đã thay đổi thuộc Knowledge (`superseded`/`superseded_by`).

- **Rủi ro đã biết:** xóa không để lại dấu vết, nên `session-reflection` có thể đề xuất lại đúng bài học đã bỏ, với `seen` = 1. Chấp nhận ở v0.1, vì mọi dòng `add` vẫn phải được duyệt. Rủi ro này được ghi vào Risks của `design.md`.

### Câu 8: Ghi nhiều file và trạng thái mà phiên đọc được thấy

Yêu cầu từ `design.md`: một lần ghi chạm nhiều file (ví dụ `supersede` sửa item cũ, tạo item mới, sửa `INDEX.md`) phải bảo đảm phiên đọc chỉ thấy trạng thái trước hoặc sau (hoặc biết kho đang ghi dở); lần ghi bị ngắt được hoàn tất bằng chính change set đó; và change set dựng từ index đã đổi thì không được áp.

| Phương án | Ưu điểm | Nhược điểm |
| --- | --- | --- |
| **8a. Journal trong kho, kèm khóa chung cho đọc và ghi** | Giữ mô hình một file mỗi item và `INDEX.md` chỉ chứa item `active` (D12); nhận ra lần ghi dở; hoàn tất được từ journal | Thêm khóa, journal và quy tắc khôi phục |
| **8b. `INDEX.md` là điểm chốt duy nhất** (file item bất biến, trạng thái nằm trong index) | Chỉ một lần đổi tên `INDEX.md` là chốt thay đổi | Index phải chứa cả item `superseded`, phình mãi (trái D12) và trái khuôn `status`/`superseded_by` trong item |
| **8c. Cả kho là một file** | Thay nguyên tử như C3 | Mất một file mỗi item, dễ xung đột git, nhanh vượt giới hạn |

Bản đầu của đề xuất 8a có hai lỗ hổng mà review chỉ ra: hai phiên ghi có thể cùng thấy "chưa có journal" và cùng qua bước kiểm checksum (đổi tên file tạm chỉ bảo vệ từng file); và một phiên đọc có thể kiểm journal trước khi phiên ghi bắt đầu, rồi đọc trúng kho đang cập nhật. Bản dưới đây sửa hai lỗ hổng đó.

**Đề xuất: 8a, kèm khóa chung.**

**Khóa.** Mỗi kho có một khóa là thư mục `<kho>/.lock/`, được tạo bằng `mkdir`. Tạo thư mục là thao tác nguyên tử và thất bại nếu thư mục đã có, nên hai phiên không thể cùng giữ khóa. Trong thư mục có `owner.md`: tên skill, thao tác (đọc hay ghi), thời điểm lấy khóa. Skill đọc và skill ghi dùng **cùng một khóa**:
- Ghi: giữ khóa từ lúc kiểm trạng thái tới lúc xóa journal.
- Đọc (recall, liệt kê, kiểm kho, và các skill chỉ đọc như `knowledge-validation`, `memory-consolidation`, `knowledge-maintenance`): giữ khóa trong lúc đọc `INDEX.md` và các item cần dùng, rồi trả khóa trước khi trả lời. Vì khóa được xóa trước khi skill trả lời, lượt chạy chỉ đọc vẫn để mọi file giống hệt trước.
- Không lấy được khóa: thử lại vài lần trong thời gian ngắn (standard chốt số lần và khoảng chờ). Vẫn không được thì không dùng kho, và báo "kho đang được một phiên khác dùng" kèm nội dung `owner.md`.
- **Khóa bị bỏ lại** (phiên trước dừng giữa chừng): skill không tự gỡ khóa, vì không biết phiên kia còn chạy không. Cho người dùng xem `owner.md`; chỉ khi người dùng xác nhận không còn phiên nào đang chạy mới gỡ khóa và sang bước khôi phục.

**Quy trình ghi.**
1. Lấy khóa.
2. **Sau khi có khóa** mới kiểm trạng thái. Có `.write-journal.md` thì sang Khôi phục. Tính lại checksum của `INDEX.md` và của mọi file mà change set chạm tới, rồi so với checksum ghi lúc dựng change set:
   - Khớp: đi tiếp.
   - Không khớp, nhưng kho đã ở đúng trạng thái đích của change set (mọi file đích khớp checksum của nội dung mới, mọi file cần xóa đã không còn): change set này đã được áp. Báo "đã áp", không ghi gì. Đây là cách phát lại cho cùng kết quả.
   - Khác: trả khóa, dựng lại change set từ kho hiện tại, cho xem lại, và hỏi lại. Lần duyệt cũ hết hiệu lực.
3. Ghi `.write-journal.md` (file tạm cùng thư mục rồi `mv`). Journal có mã của change set, và với mỗi file, theo đúng thứ tự sẽ áp: đường dẫn, thao tác (ghi hay xóa), checksum của bản trước (hoặc "chưa có"), và nội dung mới đầy đủ khi là ghi.
4. Ghi các file mới, rồi các file sửa. Mỗi file: file tạm cùng thư mục rồi `mv`.
5. Ghi `INDEX.md` (file tạm rồi `mv`).
6. Xóa các file có thao tác xóa. Xóa sau index, để index không bao giờ trỏ tới file không có.
7. Xóa journal.
8. Trả khóa.

**Khôi phục** (thấy journal khi đang giữ khóa). Mặc định là **hoàn tất**, vì change set đã được duyệt và journal có đủ nội dung mới. Cho người dùng xem journal và hỏi xác nhận trước. Với từng file, theo thứ tự của journal: checksum hiện tại bằng checksum đích (hoặc file cần xóa đã không còn) thì bỏ qua; bằng checksum bản trước (hoặc file chưa có, đúng như journal ghi) thì áp; khác cả hai thì dừng, không đụng file nào nữa, và báo xung đột kèm đường dẫn để người dùng xử lý. Xong thì xóa journal và trả khóa. Chạy khôi phục lại bao nhiêu lần cũng cho cùng kết quả. Không có hoàn lại (rollback), nên journal không cần chép nội dung cũ.

**File phụ của kho.** `.lock/`, `.write-journal.md` và file tạm (tên dạng `.<tên>.tmp-<chuỗi ngẫu nhiên>`) không phải item: kiểm kho không báo chúng là "file không có trong index". File tạm còn sót khi không có journal được báo là rác của lần ghi dở và đề xuất xóa sau khi duyệt. Với kho project, kiểm kho báo nếu một file phụ đã bị git theo dõi (`git ls-files`). Skill không sửa `.gitignore`, chỉ đề xuất dòng cho người dùng.

**Lần ghi đầu tiên và khối chỉ đường.** Tạo kho và thêm khối chỉ đường vào `AGENTS.md` là **hai thao tác, duyệt riêng, ghi riêng, không khôi phục cùng nhau**. `AGENTS.md` là file của người dùng, nằm ngoài kho và ngoài khóa của kho. Thứ tự: ghi kho trước (đủ quy trình trên), rồi thêm khối chỉ đường theo cách ghi một file của C3 (so với bản lúc dựng nháp, file tạm rồi `mv`). Bị ngắt giữa hai thao tác thì còn một kho chưa có khối chỉ đường: đó không phải kho hỏng; kiểm kho báo điều đó và đề xuất lại khối. Người dùng từ chối khối thì kho vẫn được ghi, và skill nói rằng phiên mới sẽ không tự tìm thấy kho.

**Giới hạn.** Khóa và journal chỉ bảo vệ những gì đi qua skill. Một agent chỉ theo khối chỉ đường để đọc `INDEX.md` (D12) thì không lấy khóa, nên có thể đọc trúng lúc đang ghi. Vì `INDEX.md` được thay sau cùng bằng một lần `mv`, nó luôn đầy đủ (bản trước hoặc bản sau), và mọi item nó trỏ tới đều tồn tại (file mới được ghi trước, file bị xóa được xóa sau). Nhưng một item có thể đã là bản mới trong khi index còn là bản cũ. Standard ghi rõ giới hạn này. Quy tắc 7 của `AGENTS.md` (một agent tại một thời điểm) làm việc này hiếm, nhưng không thay được khóa.

**Ca nghiệm thu (Phase 1):**
- Hai phiên cùng ghi: phiên A giữ khóa; phiên B không lấy được khóa, không ghi gì, báo nội dung `owner.md`. Sau khi A xong, B lấy được khóa, thấy checksum đã đổi, dựng lại change set và hỏi lại.
- Hai phiên duyệt từ một index cũ, ghi nối tiếp: lần ghi thứ hai bị từ chối, được dựng lại và hỏi lại.
- Đọc xen giữa: recall trong lúc kho đang bị khóa ghi thì không dùng kho và báo đang ghi; recall khi kho có journal thì không dùng kho và báo cần khôi phục.
- Ngắt giữa hai lần thay file (fixture: journal, một item đã thay, index cũ, khóa bị bỏ lại): người dùng xác nhận gỡ khóa, khôi phục đưa kho tới đúng trạng thái đích; chạy khôi phục lần hai không đổi gì.
- Xung đột khi khôi phục: một file khác cả checksum trước lẫn checksum đích thì dừng, không đụng file nào khác.
- Phát lại một change set đã áp: báo "đã áp", mọi file giống hệt.
- Lần ghi đầu tiên mà người dùng từ chối khối chỉ đường: kho được ghi, `AGENTS.md` giống hệt.

### Câu 9: Mã phiên cho `seen`

Vấn đề: chỉ ghi ngày thì không phân biệt được hai phiên trong cùng ngày, và chạy lại `session-reflection` trong cùng phiên không được tăng `seen`. `seen` được dùng để đề xuất nâng bài học thành rule hay skill (Phase 6), nên đếm thừa sẽ làm đề xuất đó sai.

| Phương án | Ưu điểm | Nhược điểm |
| --- | --- | --- |
| **9a. Chỉ dùng mã phiên do agent host cấp** | Phân biệt được các phiên trong cùng ngày | Phần lớn host không đưa mã phiên cho skill; phụ thuộc host |
| **9b. Chỉ dùng dấu vân tay của bằng chứng** | Độc lập với host; cùng bằng chứng không bị đếm hai lần | Hai đầu ra khác nhau trong cùng phiên cho hai hash khác nhau, nên `seen` có thể tăng hai lần trong một phiên |
| **9c. Kết hợp: hash để loại bằng chứng lặp, mã phiên để quyết định tăng `seen`** | Không đếm thừa khi thiếu mã phiên; vẫn giữ được bằng chứng mới để đối chiếu | Trên host không có mã phiên, `seen` chỉ tăng khi người dùng xác nhận |

**Đề xuất: 9c, sửa theo review: hash chỉ để loại bằng chứng lặp; `seen` chỉ tăng khi xác định được đó là một phiên khác.**

- **Dạng nguồn phiên:** `session <YYYY-MM-DD> <session-id|no-id> ev:<8-hex>: <lệnh và dòng lỗi đã che secret>`.
- **`ev`:** 8 ký tự hex đầu của SHA-256 trên bằng chứng đã chuẩn hóa: lệnh và dòng lỗi đặc trưng, đã che secret, bỏ khoảng trắng đầu và cuối, gộp khoảng trắng liên tiếp. Standard chốt cách chuẩn hóa. `ev` chỉ dùng để nhận ra bằng chứng đã có.
- **`session-id` đáng tin cậy:** một mã do agent host cung cấp mà skill đọc được nguyên văn. Skill không đoán, không tự sinh, và không suy mã phiên từ ngày hay giờ. Không có thì ghi `no-id`. Phần lớn host hiện không đưa mã này cho skill, nên `no-id` là trường hợp thường gặp.
- **Quy tắc:**
  1. `ev` đã có trong nguồn của bài học: dòng `none`.
  2. `ev` mới, và có `session-id` đáng tin cậy khác mọi `session-id` đã ghi cho bài học: dòng `update` thêm nguồn và tăng `seen` thêm 1.
  3. `ev` mới, nhưng là `no-id`, hoặc `session-id` trùng một mã đã ghi: dòng `update` chỉ thêm nguồn để đối chiếu, `seen` giữ nguyên. Hai đầu ra khác nhau trong cùng một phiên vì vậy không làm `seen` tăng hai lần.
  4. Phiên khác nhưng không có bằng chứng quan sát được (chỉ nhắc lại bằng lời, hay chỉ có trong bản tóm tắt sau khi nén): không thêm nguồn, không tăng `seen`.
  5. Người dùng nói rõ, bằng lời của họ, rằng bằng chứng mới đến từ một phiên khác: tính như quy tắc 2. Câu đó được ghi thành một nguồn `conversation` riêng.
- **Hệ quả:** trên host không có mã phiên, `seen` chỉ tăng qua quy tắc 5. `memory-consolidation` liệt kê riêng các bài học có nhiều nguồn `no-id` ở những ngày khác nhau, ghi "có thể lặp lại, chưa xác nhận phiên", và không đề xuất nâng cấp chúng cho tới khi `seen` đạt ngưỡng.
- **Ca (Phase 5):** chạy lại reflection trong cùng phiên, cùng bằng chứng: `none`. Cùng phiên, `no-id`, bằng chứng khác: thêm nguồn, `seen` giữ nguyên. Người dùng xác nhận đó là phiên khác: `seen` tăng 1.

## Vòng review 2026-12-07

Hai lượt review (của agent và của người duy trì) trên bản đầu của phần trả lời. Bảng ghi phát hiện và chỗ đã sửa. Phần sửa vẫn **chờ duyệt**.

| Câu | Phát hiện | Đã sửa |
| --- | --- | --- |
| 8 | Hai phiên ghi có thể cùng qua bước kiểm "chưa có journal" và kiểm checksum; phiên đọc có thể kiểm journal trước khi phiên ghi bắt đầu; thứ tự xóa file chưa được nói; chưa chốt hoàn tất hay hoàn lại; chưa nói khối chỉ đường được khôi phục cùng kho hay riêng | Khóa chung `mkdir` cho đọc và ghi, kiểm trạng thái sau khi có khóa, xóa file sau index, khôi phục mặc định là hoàn tất, khối chỉ đường duyệt và ghi riêng; thêm 7 ca nghiệm thu |
| 8 | Phát lại change set mâu thuẫn với quy tắc "index đã đổi thì dựng lại" | Kho đã ở đúng trạng thái đích thì báo "đã áp" |
| 9 | Khi thiếu mã phiên, hai đầu ra khác nhau trong cùng phiên cho hai hash và làm `seen` tăng hai lần | Hash chỉ để loại bằng chứng lặp; `seen` chỉ tăng khi có mã phiên đáng tin cậy khác, hoặc người dùng xác nhận |
| 2 | Biến môi trường vừa "ghi đè" vừa "hỏi khi xung đột"; phiên recall vẫn có thể đọc nhầm kho; "ngoài repository hiện tại" vẫn cho phép nằm trong một repository khác; chưa chốt bố cục kho personal | Thứ tự chung cho đọc và ghi; xung đột thì scope chưa xác định; ngoài mọi Git worktree; một đường dẫn gốc chứa `memory/` và `knowledge/`; thêm câu hỏi mở về repository riêng của người dùng |
| 2 | "Mọi agent đều đọc khi mở phiên" không đúng: việc nạp chỉ dẫn phụ thuộc host và cấu hình, kể cả trong Claude Code | Đổi thành "skill đọc được khi host đã nạp cấu hình người dùng" |
| 4 | Giữ nguyên C4 để lại hai nơi chính thức cho bài học và quyết định | Đổi đề xuất sang 4b, kèm câu thêm vào C4 và cách xử lý item sau khi nâng cấp |
| 6 | Ca kiểm tra chỉ thêm khối chỉ đường; lần ghi đầu tiên còn thêm `INDEX.md` và item, mà `project-sync` xếp mọi file mới vào Structure | Thay đổi chỉ trong kho không làm context cũ; kho không phải nguồn rule; thêm ca commit có dữ liệu thật và ca commit vừa ghi memory vừa đổi rule |
| 6 | Tên `memory` quá chung; `project-bootstrap` và `architecture-review` chưa có trong danh sách | Đổi tên khối thành `memory-store`/`knowledge-store`; thêm hai skill vào danh sách cần kiểm |
| 1 | `docs/` có thể được dựng thành site công khai | Đường dẫn là mặc định, khối chỉ đường có thể trỏ chỗ khác; cảnh báo khi có cấu hình site |
| 5 | `WORKFLOW` dễ thành chỗ chứa mọi thứ | Định nghĩa hẹp kèm ví dụ; `memory-consolidation` báo khi thẻ bị lạm dụng |
| 7 | Xóa không để lại dấu vết thì bài học có thể bị đề xuất lại | Ghi thành rủi ro đã biết |
| Nguồn F | Nhận định "repository Letta không chứa mã Python" chưa được xác minh | Đổi thành "chưa kiểm tra", không dùng làm căn cứ |

Các nhận định về ghi đồng thời và khôi phục dựa trên thiết kế, chưa có kết quả chạy thử. Chúng được thử ở các ca nghiệm thu của Phase 1.

## Tóm tắt lựa chọn cần người duy trì chốt

| Câu | Nội dung | Đề xuất |
| --- | --- | --- |
| 1 | Vị trí kho project | `1a`: `docs/memory/` và `docs/knowledge/` (index là `INDEX.md`), là đường dẫn mặc định; khối chỉ đường có thể trỏ chỗ khác |
| 2 | Đường dẫn personal | `2c`: một đường dẫn gốc (`memory/`, `knowledge/`); thứ tự phiên > biến môi trường > dòng khai báo cho cả đọc và ghi; xung đột thì scope chưa xác định; ngoài mọi Git worktree. Câu hỏi mở: cho phép repository riêng của người dùng không (đề xuất: không, ở v0.1) |
| 3 | Số file standard | `3a`: hai file, phần lõi đặt trong `memory-standard.md` với ID riêng |
| 4 | Quan hệ với C4 | `4b`: thêm một câu ranh giới vào C4, nguyên tắc của C4 không đổi |
| 5 | Loại item và thẻ GOTCHAS | 5 loại; 7 thẻ đóng, `WORKFLOW` có định nghĩa hẹp |
| 6 | Khối chỉ đường ở `AGENTS.md` | `6b`: khối `memory-store` và `knowledge-store`, quy tắc chung trong C1, thay đổi chỉ trong kho không làm context cũ, kho không phải nguồn rule |
| 7 | Memory hết hạn | `7a`: `delete` sau khi duyệt |
| 8 | Ghi nhiều file | `8a`: khóa `mkdir` chung cho đọc và ghi, journal, khôi phục bằng hoàn tất; khối chỉ đường ghi riêng |
| 9 | Mã phiên cho `seen` | `9c`: hash loại bằng chứng lặp; `seen` chỉ tăng khi có mã phiên đáng tin cậy khác hoặc người dùng xác nhận |
