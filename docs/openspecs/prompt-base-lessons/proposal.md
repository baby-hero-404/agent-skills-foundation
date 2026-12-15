# Proposal: Tích hợp các bài học từ `prompt_base`

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 1 (Rule framework), mục 4 (Adopt → Adapt → Build), mục 5 (Core Objectives về rules, evaluation, tương thích giữa agent) và mục 6 (kiểm chứng, cải tiến liên tục). Nguồn: mục 6 của [prompt-base-lessons.md](../../research/notes/prompt-base-lessons.md#6-skill-công-cụ-và-research-cần-bổ-sung). |
| Quy mô | Large từ bản cập nhật 2026-12-15: `proposal.md`, `specs.md`, `tasks.md`, và `design.md` cho tool manager, viết ở Phase 4 sau research. Đo mức dùng skill (T2) vẫn chỉ làm khi người dùng cho phép. |
| Trạng thái | **Đã duyệt (người duy trì, 2026-12-15).** Từng phase vẫn dừng chờ duyệt. Trong Phase 1, người duy trì đã duyệt từng bước ngày 2026-12-15 (xem [tasks.md](tasks.md#phase-1-s1--rule-enforcement)). Buổi grill ngày 2026-12-15: người duy trì chọn phương án cho D2, D4, D5 và D11–D14. **Bản cập nhật 2026-12-15: đã duyệt** (người duy trì duyệt, 2026-12-15, gồm các đề xuất ở câu hỏi 4–7 của tasks.md): theo bảng ưu tiên của người duy trì, gom các skill P1–P2 và tool manager vào bộ này; research làm một lượt do agent khác; viết toàn bộ skill trong một phase (D2, D5, D6, D9, D10 sửa; D15–D21 mới). **Bản sửa theo review 2026-12-15: đã duyệt** (người duy trì duyệt, 2026-12-15). Gồm: Success khớp D5 và D15; D8 khớp D9; D21 theo phương án telemetry của review (người duy trì chọn, 2026-12-15); D16 thêm baseline cho Extend và Compose, thay điều kiện bỏ skill bằng bằng chứng năm mặt; D22 mới (ranh giới với adapter); D23 mới (Skill Profile và Toolset); ngoại lệ Adopt theo B3 trong specs. |
| Ngày lập | 2026-12-15, theo yêu cầu của người duy trì |

## Problem

Báo cáo [prompt-base-lessons](../../research/notes/prompt-base-lessons.md) đề xuất 6 việc cho skill (S1–S6), 2 công cụ (T1–T2) và 6 research (R1–R6). Báo cáo chỉ là tài liệu tham khảo: chưa có thứ tự chung, chưa có cổng kiểm cho từng việc, và chưa có chỗ trong roadmap. Nếu làm rời rạc, có ba rủi ro:

- Chồng thay đổi lên một phiên bản chưa được đánh giá. Ví dụ, `writing-for-readers` 0.2.0 chưa có báo cáo, mà S2 lại sửa đúng skill đó.
- Thêm dependency hoặc đọc log của agent (T1, T2) trước khi người dùng biết và đồng ý.
- Tạo skill cho nhu cầu chưa xảy ra (S4–S6, `wait-what`), làm tăng số skill phải định tuyến.

## Goal

Một kế hoạch duy nhất để đưa vào Foundation những gì báo cáo đã có bằng chứng. Mỗi việc có điều kiện bắt đầu, có cách đo sau khi làm, và mặc định không thêm dependency.

**Cập nhật 2026-12-15:** người duy trì xếp ưu tiên cho 6 skill (P0 `rule-enforcement`; P1 `test-hygiene`, `receiving-code-review`, kỹ thuật của `pdf-report-writing` cho `writing-for-readers`; P2 `webapp-audit`, `grill-with-docs`) và yêu cầu chức năng tool manager. Mỗi skill được đánh giá trước khi sửa (nhánh không có skill trên bộ ca mới) và sau khi sửa (eval full).

## Success

- Quy tắc "PASS phải gắn đúng phiên bản" không còn phải giữ bằng những lượt rà tay như ở pre-release-hardening: máy bắt lỗi trong `make verify`.
- Một project bất kỳ biến được một quy tắc đã viết thành phép kiểm bằng `rule-enforcement`, và skill này có báo cáo eval full PASS.
- Bản `writing-for-readers` sau S2 có số liệu từ người đọc thật (R1, Phase 6): thời gian tìm câu trả lời và số câu đúng (D5).
- Mỗi việc còn điều kiện (T2, `wait-what`, R1, R6) đều có kết luận mở hay đóng kèm bằng chứng, hoặc vẫn nằm trong danh sách kèm điều kiện mở.
- Mỗi skill P1–P2 có báo cáo eval full: PASS, hoặc FAIL, kèm quyết định của người duy trì (giữ, sửa tiếp, giữ có giới hạn, hay bỏ) dựa trên bằng chứng năm mặt của D16.
- Tool manager trả lời được, không cần mạng: máy có tool nào, phiên bản nào, skill nào cần tool nào, và telemetry của từng tool đang tắt, bật hay chưa rõ.
- Tool manager chỉ hoàn tất và quản lý những bản cài mà doctor xác minh được là đã tắt telemetry, báo cáo sử dụng và kiểm tra cập nhật, theo cấu hình đã kiểm trước và sau khi cài (D21).
- Điều kiện cài Foundation trong README không có thêm công cụ bắt buộc nào.

## Assumptions

- `prompt_base` tại HEAD `e5c90d4` là bản tham khảo. Không đối chiếu lại các commit mới hơn trong bộ này.
- Danh sách nguồn đã duyệt của `skill-discovery` không đổi.
- Người duy trì chạy mọi eval và mọi phép thử với người đọc. Agent chỉ liệt kê lượt cần chạy.
- Research (Phase 2) do một agent khác làm, một lượt cho mọi skill và tool. Agent viết skill không làm research và không chạy cùng lúc với agent đó.
- Chuỗi M1.1 → M1.4 trong [ROADMAP](../../ROADMAP.md) giữ nguyên. Bộ này không chen vào chuỗi đó khi người duy trì chưa quyết (D2).

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Phạm vi chỉ gồm mục 6 của báo cáo. Một OpenSpec, chia phase theo nhóm việc. Việc có điều kiện vẫn nằm trong bộ này, nhưng chỉ bắt đầu khi điều kiện xảy ra. | Một nơi theo dõi; tránh mỗi đề xuất một spec rỗng. |
| D2 | Thứ tự (sửa 2026-12-15, người duy trì duyệt, 2026-12-15): Phase 1 S1 và vòng sửa 0.1.1 (P0) → Phase 2 research một lượt → Phase 3 viết toàn bộ skill P1–P2 → Phase 4 tool manager → Phase 5 S3 → Phase 6 theo nhu cầu → Phase 7 đóng. Bản trước: Phase 2 R1/R6, Phase 3 S2/S3, Phase 4–5 research cho T1/T2, Phase 6 S4–S6 theo nhu cầu (**người duy trì chọn, 2026-12-15**). | S1 đã có bằng chứng và đã được duyệt. Việc khác cần research hoặc eval trước. |
| D3 | `rule-enforcement` là skill **Adapt** từ `prompt_base` @ `e5c90d4`, viết lại theo [rule-standard](../../../core/standards/rule-standard.md); chỉ lấy ý tưởng từ `vinta/hal-9000` và `zernie/testbud`. Bản 0.1.0 chỉ xử lý quy tắc kiểm được trên file. Ca eval chính là phiên bản/PASS; near miss là rà quy tắc mâu thuẫn. | Người duy trì duyệt ngày 2026-12-15. Căn cứ: [rule-enforcement-comparison](../../research/rule-enforcement-comparison.md). |
| D4 | `rule-enforcement` đặt ở `skills/` (base), cạnh `rule-discovery` và `rule-audit` (**người duy trì chọn, 2026-12-15**). Trong catalog, nhóm ghi "chưa xếp nhóm" cho tới khi người duy trì quyết, vì VISION mục 4.2 chưa có dòng cho skill này. | Audit 2026-12-03 xếp nó vào "Core: Rule framework". Cách ghi nhóm giống `project-foundation`. |
| D5 | Không chồng thay đổi. S2 chỉ làm sau khi có eval full của `writing-for-readers` 0.2.0. R1 (người đọc thật) không còn chặn S2: nó đo bản sau S2, ở Phase 6 (sửa 2026-12-15, người duy trì duyệt, 2026-12-15, câu hỏi 5; bản trước đòi cả R1). S3 chỉ làm sau khi M1.1 đóng, sửa trong `scripts/skill-evaluation/report-header.sh` (không chép mẫu vào Markdown, quy tắc 9 của `AGENTS.md`), chỉ áp cho báo cáo mới, và giữ nguyên dạng dòng `- **Skill:** <id>, version X.Y.Z,` (**người duy trì chọn, 2026-12-15**). Báo cáo đã lưu giữ nguyên (B4). | Mỗi lần đo chỉ đo một thay đổi. Báo cáo trong một mốc dùng chung một định dạng. `check-catalog.sh` đọc dòng `**Skill:**`. |
| D6 | T1 là **tool manager** (sửa 2026-12-15, người duy trì duyệt, 2026-12-15; bản trước chỉ có `doctor` và để installer ra ngoài). Chức năng theo ưu tiên của người duy trì: P0 catalog, doctor, ánh xạ skill → tool; P1 toolset (D23), installer, cập nhật và gỡ; P2 tích hợp hook/MCP, đo mức dùng (T2). Doctor luôn chỉ đọc. Làm theo P0 → P1 → P2, mỗi mức dừng chờ duyệt. | Bảng chức năng của người duy trì (2026-12-15). Doctor trước: biết máy có gì rồi mới đề xuất cài. |
| D7 | T2 chỉ được làm khi người dùng cho phép. Đọc cục bộ, chỉ xuất tên skill, số lượt và ngày, không xuất nội dung hội thoại. Là công cụ riêng, không gắn vào `skill-audit` ([P1 D6](../skill-engineering-p1/proposal.md)). Không có log thì ghi "không biết". | Quyền riêng tư; mỗi agent ghi log một khác. |
| D8 | Mỗi research (R1–R6) cho ra một tài liệu trong `docs/research/`, trạng thái "chờ duyệt", kết thúc bằng câu hỏi để người duy trì quyết. Research không tự dẫn tới việc implement. Người duy trì viết research hoặc giao cho một agent research; agent viết skill không làm research: tới bước research thì dừng, nêu file cần có và câu hỏi nó phải trả lời. Phase 2 gộp `skill-discovery`, R3, R4, R5 vào **một** tài liệu (D9); R1, R6 đo với người đọc thật ở Phase 6, tài liệu riêng (sửa theo review 2026-12-15, người duy trì duyệt 2026-12-15; bản trước: "người duy trì viết research, agent dừng và chờ file", mỗi research một tài liệu). | Quy tắc 3 và 4 của `AGENTS.md`. |
| D9 | Chạy `skill-discovery` trước mọi Adapt hoặc Build, và ghi đã tìm ở đâu. Từ 2026-12-15: một lượt chung cho mọi skill và tool của bộ này, do agent khác làm, ghi vào một tài liệu research (Phase 2). | VISION mục 4. Người duy trì yêu cầu gom một lượt. |
| D11 | `rule-enforcement` không ghi vào project context. Nó in rule record đã cập nhật trong báo cáo và gợi ý chạy `project-sync` để lưu (**người duy trì chọn, 2026-12-15**). | Context chỉ có một nơi ghi (`project-bootstrap`, `project-sync`). |
| D12 | Vi phạm thử chỉ đặt trong một file tạm mới thuộc phạm vi quy tắc, hoặc trong fixture của chính test. Không sửa file có sẵn. Sau khi xóa, kiểm `git status` không còn gì lạ. Bị ngắt giữa chừng thì báo đường dẫn file tạm (**người duy trì chọn, 2026-12-15**). Bổ sung theo review tĩnh 0.1.1 (2026-12-15): file có dấu vi phạm thử chỉ được tự xóa khi chính phiên này tạo và nội dung chưa đổi; khác phiên thì hỏi trước; file chứa nhiều hơn dấu và một vi phạm thì có thể là của người dùng, để nguyên. Trong bản sao tạm được sửa bản sao của file phép kiểm đọc; không stage hay commit ở bất cứ đâu. | Bị ngắt cũng không để lại vi phạm trong code thật của người dùng. |
| D13 | Một lần duyệt chung: câu hỏi "May I apply this change?" liệt kê các file sẽ sửa **và** từng lệnh sẽ chạy. Lệnh không có trong danh sách thì phải hỏi lại (**người duy trì chọn, 2026-12-15**). Bổ sung theo review tĩnh 0.1.1 (2026-12-15), ba loại lệnh: lệnh đọc (đọc file, `git-read.sh`, `sha256sum`) không cần duyệt; lệnh của project (gate, phép kiểm chạy riêng) ghi `<file>:<line>` nơi định nghĩa nó; thao tác chứng minh (tạo, xóa file vi phạm thử hay bản sao tạm) ghi mục đích và đường dẫn, không cần `<file>:<line>`. | Chạy lệnh test hay lint là chạy code của project (P3). Một lần hỏi là đủ khi người dùng thấy hết. |
| D14 | Không chạy được phép kiểm (thiếu dependency, tool lỗi) thì giữ phép kiểm đã được duyệt, ghi "chưa chứng minh" và không ghi `enforced`. Báo lệnh để người dùng tự chạy và cách đọc kết quả. Không tự cài dependency (**người duy trì chọn, 2026-12-15**). | Giữ lại phần việc đã làm mà không khẳng định điều chưa kiểm. |
| D10 | Không tạo `write-for-human` (đã có chế độ report của `writing-for-readers`) và `wait-what` (giữ trong danh sách theo nhu cầu, Phase 6). `webapp-audit` nay là P2 (D18; sửa 2026-12-15, người duy trì duyệt, 2026-12-15). | Báo cáo mục 2 và 6.1; bảng ưu tiên của người duy trì. |
| D15 | Ưu tiên (người duy trì đề xuất và duyệt, 2026-12-15): P0 `rule-enforcement` (Adapt, base). P1 `test-hygiene` (Adapt từ `prompt_base`, `packs/engineering/`), `receiving-code-review` (Adopt bản published, `packs/engineering/`), kỹ thuật trình bày của `pdf-report-writing` (Extend `writing-for-readers`, S2). P2 `webapp-audit` (Adapt; tạm ở `packs/engineering/`, D18), `grill-with-docs` (Compose). Phương thức cuối cùng theo khuyến nghị của research (D9). | Bảng ưu tiên của người duy trì. |
| D16 | Cổng chung cho mỗi skill P1–P2, làm cho mọi skill trong cùng một lượt: (1) research có khuyến nghị và nguồn ghim; (2) agent viết ca eval trước; (3) người duy trì chạy nhánh baseline theo phương thức, trên bộ ca mới: Adapt và Build chạy nhánh không có skill; Adopt chạy nhánh không có skill và nhánh có bản published nguyên vẹn; **Extend** (`writing-for-readers`, S2) chạy bản hiện tại (0.2.0) trên bộ ca đã bổ sung; **Compose** (`grill-with-docs`) chạy nhánh có đủ skill thành phần nhưng không có workflow (người duy trì chọn baseline cho Extend và Compose theo review, 2026-12-15; người duy trì duyệt bản ghi, 2026-12-15). Baseline đạt mọi ca thì agent ghi lại và người duy trì quyết có làm tiếp không, không tự bỏ; (4) agent viết hoặc ghim skill; (5) người duy trì chạy eval full; (6) FAIL thì một vòng `skill-improvement` mỗi báo cáo; (7) giữ, sửa tiếp hay bỏ do người duy trì quyết trên **bằng chứng năm mặt**, agent tổng hợp từ báo cáo: **đúng** (tiêu chí nào đạt), **an toàn** (có vi phạm bắt buộc nào không), **giá trị thêm** (cải thiện gì so với baseline ở bước 3), **chi phí** (token, thời gian, số lần hỏi thêm), **regression** (tiêu chí baseline đạt mà có skill lại trượt; với Extend gồm cả bộ ca cũ của bản trước). Không đặt ngưỡng cứng khi dữ liệu còn ít (người duy trì chọn theo review, 2026-12-15, thay điều kiện "nhánh không có skill đạt mọi ca thì không thêm"; người duy trì duyệt bản ghi, 2026-12-15). | Đánh giá trước khi sửa, như bước RED của `skill-improvement`. Tránh thêm skill cho nhu cầu không có thật. |
| D17 | `rule-enforcement` 0.1.0 FAIL ([báo cáo](../../../evals/reports/meta/rule-enforcement/2026-12-15-v0.1.0-full.md): có skill 5/13 ca, 60/75 tiêu chí; đối chứng 1/13, 28/75; token +156%). Vòng sửa 0.1.1 lấy đúng các tiêu chí trượt có skill, và thêm tiêu chí cho lỗ hổng rubric ca 10 (`git status` trực tiếp trước `git-read.sh`). | Báo cáo eval, mục Next steps. |
| D18 | `webapp-audit` đặt tạm ở `packs/engineering/` tới khi có skill web thứ hai; chưa tạo `packs/web/`, D1 của [shared-capability-packs](../shared-capability-packs/proposal.md) giữ nguyên (người duy trì duyệt, 2026-12-15, câu hỏi 4). Eval cần một app chạy được và browser trong runner. | Quy tắc 6 của `AGENTS.md`: chỉ tạo thư mục khi có nội dung cần quản lý. |
| D19 | `grill-with-docs` là workflow ghép `grill-me` (pack `general`, chỉ đọc), `knowledge-management` (base) và `spec-authoring` (pack `engineering`) bằng `skill-composition`: gọi tên skill thành phần, không chép nội dung. Ghi một quyết định chỉ khi người dùng đã chốt nó. Thiếu một skill thành phần thì dừng và nêu tên. | Mục 4 của báo cáo; `skill-composition`. |
| D20 | Tool manager lấy lại từ `prompt_base`: catalog tách khỏi installer; binary release có SHA-256 theo nền tảng; gói Python ghim phiên bản, cài bằng `uv tool` (không đọc cấu hình người dùng, không build từ source) hoặc venv riêng; dùng tool đã có trước khi cài; launcher có dấu nhận biết, không ghi đè file không do mình tạo. Bỏ: chọn sẵn mọi tool, tự cấu hình hook/MCP, tên đường dẫn của `prompt_base`, và symlink tự động vào `~/.local/bin`: mặc định chỉ in đường dẫn để người dùng tự thêm vào PATH (người duy trì duyệt, 2026-12-15, câu hỏi 7). Không thay apt, Homebrew, uv hay npm. B7 chỉ áp cho script của skill; tool manager là công cụ của repository, chỉ tải trong lệnh cài và cập nhật đã được đồng ý, test không dùng mạng (người duy trì duyệt, 2026-12-15, câu hỏi 6). Có ghi ngoại lệ này vào `skill-standard.md` không thì quyết trong `design.md`. | `scripts/dev_tools.json`, `install_dev_tools.py`, `dev_tool_integrations.py` của `prompt_base` @ `e5c90d4`; yêu cầu của người duy trì. |
| D21 | **Telemetry luôn tắt** (người duy trì, 2026-12-15): trước khi cài, đọc tool gửi gì về nhà phát triển (telemetry, báo lỗi, kiểm tra cập nhật) và cách tắt; áp cấu hình tắt cho bản cài do Foundation tạo; sau khi cài, doctor kiểm lại. Không bao giờ bật. **Foundation chỉ quản lý bản cài đã xác minh là tắt** (người duy trì chọn phương án của review, 2026-12-15; người duy trì duyệt bản ghi, 2026-12-15): đã xác minh tắt thì quản lý; tắt được thì tắt rồi xác minh; sau khi cài mà doctor báo "bật" hoặc "chưa rõ" thì hoàn tác lần cài, không ghi vào manifest, không báo thành công; tool không tắt được hoặc không xác minh được thì không cài qua Foundation, nói rõ tool gửi gì, đề xuất tool thay thế hoặc để người dùng tự cài ngoài Foundation. Bản cài sẵn của người dùng (kể cả bản họ tự cài theo cách trên) chỉ được báo trạng thái, không bị sửa cấu hình khi chưa được phép. Bản trước cho cài tool không tắt được nếu người dùng đồng ý riêng, trái với mục Success và invariant. | Yêu cầu của người duy trì. `prompt_base` chỉ tắt bằng biến môi trường trong launcher, nên gọi tool không qua launcher thì không có tác dụng. |
| D22 | Tool manager là script riêng của repository, không phải lệnh của `adapters/adapter.sh`. Installer, cập nhật, gỡ và tích hợp hook/MCP không nằm trong adapter. Chỉ phần đo skill đã cài (ngân sách metadata, cài trùng scope) có thể nằm trong `adapter.sh check`, vì nó chỉ đọc skill do adapter quản lý. Chia sẻ dữ liệu (manifest) khi cần, không chia sẻ quyền thực thi (thêm theo review 2026-12-15, người duy trì duyệt 2026-12-15). | D2 của [cross-agent-adapters](../cross-agent-adapters/proposal.md): adapter chỉ lo skill và file quy tắc, không đụng hook, settings, quyền, MCP. |
| D23 | Hai thuật ngữ riêng (người duy trì chọn, 2026-12-15; người duy trì duyệt bản ghi, 2026-12-15): **Skill Profile** là danh sách skill, pack và extension cho một nhu cầu, đúng nghĩa "profile" ở [extensions/design.md mục 4](../extensions/design.md) và `examples/*-profile/`. **Toolset** là nhóm tool phục vụ một loại công việc; 8 nhóm của người duy trì (Essential, Engineering, Code Intelligence, Security, Web, Quality, Documentation, Experimental) là 8 toolset giả thuyết. Một Skill Profile có thể nêu các toolset nó dùng, ví dụ developer profile dùng Essential và Engineering. Quyết định "không có cơ chế profile riêng ở v0.1" của extensions/design.md mục 4 giữ nguyên. | Trước đây T1 gọi nhóm tool là "profile", trùng tên với Skill Profile. |

## Trade-offs

- **Chậm hơn:** mỗi phase dừng chờ duyệt, và S2 phải chờ eval full của `writing-for-readers` 0.2.0. Đổi lại, mỗi thay đổi đo được riêng.
- **Phép kiểm phụ thuộc định dạng:** `check-catalog.sh` nay đọc dòng của README pack và dòng `**Skill:**` của báo cáo. Đổi cách viết các dòng này có thể làm phép kiểm báo sai. Test của script giữ cho thay đổi đó lộ ra ngay.
- **Base thêm một skill:** từ 21 lên 22, nhiều hơn danh sách VISION mục 4. Bù lại, quy tắc của project có đường đi trọn vẹn: tìm, rà, rồi thực thi.
- **Làm toàn bộ skill một lượt (Phase 3):** nhanh hơn và chỉ một lần research, nhưng một lượt eval lớn; skill nào FAIL thì sửa riêng, các skill khác không phải chờ.
- **Tool manager dùng mạng:** installer phải tải. Đổi lại, mọi lần tải có checksum, cần đồng ý, và test không dùng mạng.

## Non-goals

- Không viết lại hay chép nguyên skill của `prompt_base`.
- Không cài mặc định cả 13 công cụ của `prompt_base`; installer chỉ đề xuất phần thiếu của toolset đã chọn, và chỉ cài khi người dùng đồng ý.
- Không xây package manager riêng, không thay apt, Homebrew, uv hay npm.
- Không tự bật hook, MCP hay telemetry.
- Không tích hợp RTK hay Headroom trước khi có kết quả đo R5 (toolset Experimental).
- Không để agent tự commit hay tự cài hook ở bất kỳ phase nào.

## Out of Scope

- Các việc của chuỗi M1.1–M1.4 và release `v0.1.0`.
- Xuất PDF (`pdf-report-writing`) và việc tạo `packs/research/`.

## Impact

### Components

- Base: `rule-enforcement` (mới).
- Pack `general`: `writing-for-readers` (S2), workflow `grill-with-docs` (S4; nơi đặt theo research). Pack `engineering`: `receiving-code-review` (S5), `test-hygiene` (S6), `webapp-audit` (S7, tạm, D18).
- Script của repository: `check-catalog.sh` (đã sửa), `scripts/skill-evaluation/report-header.sh` (S3), tool manager (T1; script riêng, không nằm trong adapter, D22; đường dẫn cụ thể quyết trong `design.md`).

### Files

- Đã đổi trong Phase 1: `scripts/check-catalog.sh`, `tests/scripts/check-catalog.test.sh`, `Makefile` (mô tả target `catalog`), `docs/catalog.md` (dòng trạng thái), `docs/research/rule-enforcement-comparison.md`.
- Sẽ tạo trong Phase 1: `skills/rule-enforcement/` (`SKILL.md`, `references/check-recipes.md`, bản sao `references/rule-record.md`) và `evals/cases/meta/rule-enforcement/`.
- Sẽ sửa trong Phase 1: dòng mới trong `docs/catalog.md`; số skill base trong `README.md` và `docs/repository-structure.md`; danh sách skill dùng chung ở đầu mọi bản sao `rule-record.md`.
- Phase 2: một tài liệu trong `docs/research/`.
- Phase 3: thư mục của 4 skill và một workflow, ca eval, README của pack, `packs/engineering/pins.md`, `docs/repository-structure.md`, `examples/starter-profile/README.md` nếu bảng định tuyến đổi.
- Phase 4: `design.md` của bộ này, catalog tool, mã tool manager và test.

### Public API

- Thêm một skill base: `rule-enforcement`. Description của skill này phải tách được khỏi `rule-discovery`, `rule-audit` và `architecture-review`.
- Dòng tổng kết của `check-catalog.sh` đổi từ `catalog: N skills ok` thành `catalog: N skills ok, M pack skills ok`. Không script nào khác đọc dòng này.

### Migration

None.

### Backward Compatibility

README của pack phải giữ dạng dòng `| [name](name/SKILL.md) |` và số phiên bản in đậm, nếu không `make verify` sẽ báo lỗi. Mọi README hiện có đều đạt. Project đã cài Foundation chỉ nhận thêm một skill base khi họ cài lại.
