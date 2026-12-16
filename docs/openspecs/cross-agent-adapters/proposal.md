# Proposal: Cross-agent Adapters — đưa skill và quy tắc của Foundation vào từng agent

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 5, Architecture Requirements: "5. Adapters: lớp tương thích với từng AI agent". Core Objectives: "Đảm bảo tính tương thích giữa nhiều coding agent". Expected Deliverables: "Cross-agent Compatibility Strategy". Mục 3: thư mục `adapters/`. Success Criteria: "Published skills có thể được bổ sung, thay thế hoặc cập nhật mà không phá vỡ toàn bộ hệ thống". |
| Nguồn | [prompt-base-audit.md](../../research/prompt-base-audit.md): `render_rules.py`, `install*.py`, `legacy_hooks.py` xếp vào "Core (adapters)". Ghi chú chỉ để tham khảo, không phải quyết định: [architecture-survey.md](../../research/notes/architecture-survey.md) (phạm vi project và personal, `rulesync`). [Guide đánh giá skill](../../guides/skill-evaluation.md), phụ lục A–B. |
| Đi sau | Skill Engineering P0–P2, Project Intelligence, Memory & Knowledge. Các OpenSpec đó đều để "cài skill vào agent (adapters)" ngoài phạm vi. |
| Trạng thái | **D1–D16 đã duyệt** (người duy trì, 2026-12-08). Không thêm bước vào lộ trình trong `AGENTS.md`. Các phần trong [tasks.md](tasks.md) vẫn dừng chờ duyệt từng phần (D15). Cập nhật 2026-12-08 (Phase 6–7): người duy trì loại bỏ `Gemini CLI` khỏi phạm vi hỗ trợ (còn 3 agent: `Claude Code`, `Codex`, `Antigravity`). Lịch sử: sửa ngày 2026-12-08 theo review (D3, D8, D10–D14; D10 cũ thành D15), và theo review lần 2 cùng ngày (D3, D7, D11, D14, D16). |

## Problem

Foundation có 20 skill theo chuẩn Agent Skills và một file quy tắc `AGENTS.md`, nhưng chưa có cách đưa chúng vào agent:

1. **Mỗi agent tìm skill và quy tắc ở chỗ khác nhau.** Repo này phải tự thêm `CLAUDE.md` chứa `@AGENTS.md` để Claude Code đọc được quy tắc. Chưa có tài liệu nào ghi mỗi agent đọc file quy tắc nào và tìm skill ở thư mục nào.
2. **Người dùng tự chép skill bằng tay.** Bản chép không ai theo dõi sẽ lệch khỏi bản gốc, trái với tinh thần của B7 (một bản nguồn, mọi bản sao giống hệt, kiểm bằng `sha256`), vốn đang áp cho script dùng chung.
3. **Chưa biết skill có chạy được trên từng agent không.** Mọi báo cáo đánh giá đến nay chạy trên Codex (baseline 04/12) hoặc Claude Code (mức nhanh). Chưa có gì cho thấy một skill được Antigravity hay Gemini CLI tìm thấy và nạp đúng.
4. **Cài sai chỗ có thể đụng vào điều khiển của agent.** Một bộ cài ghi vào `settings.json`, hook hay thư mục home mà không hỏi sẽ vượt quyền mà người dùng chưa cho.

## Goal

Có một lớp adapter cho 4 agent: Claude Code, Codex, Antigravity và Gemini CLI. Với mỗi agent, người dùng làm theo một cách đã được ghi rõ để agent tìm thấy skill của Foundation (và của extension), và đọc được quy tắc trong `AGENTS.md` **của chính project đó**. Cách làm này không tạo bản thứ hai để sửa riêng, và không đụng vào cấu hình khác của agent. Có một tài liệu chiến lược tương thích và một bảng tương thích, mỗi dòng có nguồn và phiên bản agent đã kiểm.

## Success

- Mỗi agent trong 4 agent có trạng thái theo D14: **supported** khi smoke test khởi động lạnh (D13) cho thấy agent tự tìm thấy skill đã cài, nạp nó khi gặp prompt phù hợp, và áp dụng được một quy tắc trong `AGENTS.md` của fixture.
- Hai skill đại diện chạy một ca ở mức nhanh trên cả 4 agent: một skill chỉ đọc, không dùng mạng, và một skill chạy script đi kèm. Kết quả được lưu thành báo cáo theo [guide](../../guides/skill-evaluation.md).
- Sửa một skill trong `skills/` thì agent thấy bản mới mà không phải chép lại bằng tay. Nếu hình thức được chọn buộc phải chép, lệnh đồng bộ phân biệt được nguồn đổi với bản chép bị sửa tại chỗ (D12).
- Gỡ adapter chỉ xóa những gì adapter tạo ra mà chưa ai sửa; thứ đã bị sửa thì giữ lại và báo (D11). Kiểm tra bằng nội dung và đích của link, không chỉ bằng tên file hay `git status`.
- Không adapter nào ghi vào hook, settings, quyền, MCP hay memory của agent.

## Assumptions

- Cả 4 agent đều hỗ trợ chuẩn Agent Skills ở một mức nào đó. Phần 1 sẽ kiểm tra lại điều này. Agent nào không hỗ trợ thì ghi vào bảng tương thích và đề xuất cách thay thế, không tự viết runtime.
- `skills/` là nguồn duy nhất của skill. Extension theo cùng chuẩn thì dùng chung adapter.
- `AGENTS.md` ở gốc repo này là quy trình làm việc của chính Foundation, **không bao giờ được cài** sang project khác. Quy tắc mà adapter nối vào agent là `AGENTS.md` của project đích (D10).
- Bốn CLI đều chạy được trên máy của người duy trì để chạy smoke test.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | Phiên bản đầu hỗ trợ 4 agent: Claude Code, Codex, Antigravity, Gemini CLI. Thêm agent khác bằng một OpenSpec riêng. | Người duy trì chọn ngày 2026-12-08. Ba agent nằm trong `adapters/` của VISION §3. Gemini CLI được thêm vì dùng chung `GEMINI.md` với Antigravity, và `rule-discovery` đã nhận `GEMINI.md`. |
| D2 | Adapter chỉ lo **skill** và **file quy tắc**. Không đụng hook, `settings.json`, quyền, MCP, hay memory riêng của agent. | Người duy trì chọn ngày 2026-12-08. Những thứ kia là điều khiển của agent. Thay đổi chúng cần người dùng yêu cầu rõ, nên không nằm trong một bộ cài mặc định. |
| D3 | **Một nguồn.** Adapter trỏ tới thư mục skill nguồn bằng cơ chế agent hỗ trợ (symlink, đường dẫn cấu hình). Chỉ chép khi agent không có cách trỏ; khi đó đồng bộ theo D12. **Nơi ghi và đích của link là hai kiểm tra khác nhau.** Thứ adapter ghi (file hoặc link) phải nằm trong gốc được phép: thư mục cha của nó, sau khi đi theo link, nằm trong gốc. Đích của link phải là một thư mục skill (có `SKILL.md`) nằm trong nguồn người dùng đã chỉ định (`skills/` của Foundation hoặc thư mục skill của extension), so bằng đường dẫn thật sau khi đi theo link. Vì vậy Foundation và project đích có thể là hai checkout riêng. Hai kiểm tra này chạy lại khi đồng bộ và khi gỡ, không chỉ khi cài. | Theo tinh thần B7: một bản nguồn, mọi bản sao phải giống hệt (B7 đang áp cho script dùng chung). Bản sao không ai theo dõi sẽ lệch. Tách hai kiểm tra để link sang một checkout khác không bị từ chối, trong khi adapter vẫn không ghi được ra ngoài gốc. |
| D4 | Hình thức adapter (tài liệu cài tay, script theo B7, hay adopt tool có sẵn) **chỉ được chốt sau phần so sánh**. Các ứng viên tối thiểu gồm `rulesync`, CLI `skills` của `vercel-labs`, `render_rules.py` và `install*.py` của `prompt_base`, và cách tự viết. | Người duy trì chọn ngày 2026-12-08. Giống cách các bước trước so sánh nguồn rồi mới chọn. |
| D5 | Tiêu chí chọn ở D4: không gọi mạng lúc cài (B7); chỉ ghi vào thư mục người dùng chỉ định; có chạy thử (dry-run) liệt kê mọi file sẽ tạo; gỡ được; một dependency mới phải qua review của B6 và R2. | Rút từ B6, B7 và quy tắc an toàn R2–R4 mà audit xếp vào Core. |
| D6 | Mặc định cài ở **phạm vi project** (trong repository). Cài ở phạm vi personal (thư mục home) chỉ khi người dùng yêu cầu rõ, và báo trước mọi đường dẫn sẽ ghi. | Ghi vào home ảnh hưởng mọi project trên máy. Người duy trì chọn giữ phạm vi personal trong phiên bản này ngày 2026-12-08, nên mỗi agent có smoke test và trạng thái D14 riêng cho phạm vi personal. |
| D7 | **Skill trung lập với agent.** `skills/` không chứa câu chữ, cờ hay đường dẫn riêng của một agent **trong chỉ dẫn**. Ngoại lệ: tên file riêng của agent mà skill phải nhận ra như dữ liệu đầu vào, ví dụ `rule-discovery` đọc `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`. Khác biệt giữa các agent nằm trong `adapters/` và bảng tương thích. Một phần riêng rà 20 skill để tìm chỗ đang gắn với một agent. | VISION §5: tách Adapters khỏi Foundation. |
| D8 | Kiểm chứng gồm ba phần tách riêng: `skills-ref validate` trên **dạng đã cài** của 2 skill đại diện và trên mọi skill sửa ở phần 5; smoke test khởi động lạnh của adapter (D13); và một ca mức nhanh của 2 skill đại diện theo guide. Eval mức chuẩn trên từng agent để ngoài phạm vi. | Người duy trì chọn ngày 2026-12-08. Validate dạng đã cài vì đó là thứ agent thật sự đọc. |
| D9 | Bảng tương thích ghi, cho mỗi agent: thư mục skill (project và personal), file quy tắc đọc được, cách nạp skill, hỗ trợ `scripts/` và các trường frontmatter tùy chọn. Mỗi ô có nguồn (tài liệu chính thức hoặc smoke test) và phiên bản agent. Điều chưa kiểm ghi "chưa xác minh". | Hành vi của agent đổi theo phiên bản. Một ô không có nguồn thì không kiểm lại được. |
| D10 | **Quy tắc là của project đích.** Adapter chỉ *nối* `AGENTS.md` sẵn có của project đích vào file quy tắc mà agent đọc (ví dụ một `CLAUDE.md` chỉ chứa `@AGENTS.md`). Không bao giờ ghi, sửa, symlink hay thay `AGENTS.md` của project đích. Project không có `AGENTS.md`: chỉ cài skill, báo rằng không nối quy tắc, không tự tạo `AGENTS.md`. Cài personal: chỉ cài skill, không nối quy tắc, vì file quy tắc toàn cục của agent là điều khiển của agent (D2). **Ngoại lệ (người duy trì duyệt 2026-12-16; đã implement, có test, chưa smoke test):** khi người dùng chọn rõ, adapter ghi khối `working-principles` giữa marker vào `AGENTS.md` (scope project, tạo tệp nếu chưa có) hoặc file quy tắc toàn cục của agent (scope personal), theo D3 của [working-principles](../working-principles/proposal.md). Cài mặc định vẫn như trên. | [Rule Standard C1](../../../core/standards/rule-standard.md#c1-where-the-project-context-lives): `AGENTS.md` ở gốc repo thuộc người dùng, skill không đọc hay ghi qua link. Cài quy trình của Foundation sang project khác là áp quy tắc của người khác lên họ. |
| D11 | **Quyền sở hữu file.** Mỗi gốc được phép có **một manifest dùng chung cho mọi adapter**. Mỗi mục ghi: đường dẫn, loại (file hoặc link), đích của link, `sha256` lúc tạo, và **danh sách adapter đang dùng mục đó**. Thứ đã có trước lần cài đầu tiên được ghi là "của người dùng". Quy tắc:<br>• **Cài:** đích chưa có gì thì tạo, rồi ghi adapter vào danh sách. Đích đã có và khớp một mục của manifest (cùng nội dung hoặc cùng đích link) thì chỉ thêm adapter vào danh sách; quyền sở hữu giữ nguyên qua các lần cài lại. Đích đã có, không có trong manifest, và đúng y như adapter định tạo thì dùng lại, ghi là "của người dùng". Mọi trường hợp khác thì từ chối và không ghi.<br>• **Gỡ:** bỏ adapter khỏi danh sách của từng mục. Chỉ xóa một mục khi danh sách rỗng, mục đó không phải "của người dùng", và nội dung hoặc đích link vẫn khớp. Thứ đã bị sửa hay bị thay thì giữ và báo.<br>Kiểm tra đường dẫn của D3 chạy lại trước mỗi lần ghi hoặc xóa. | `git status` không thấy thay đổi trong file đã bẩn sẵn hay bị ignore. Xóa một file người dùng đã sửa là mất dữ liệu. Cài lại không được biến file adapter tạo thành file "của người dùng", nếu không lần gỡ sau sẽ để rác lại. Một đường dẫn có thể được nhiều agent dùng chung: theo review, tài liệu Gemini CLI và Antigravity đều nêu `.agents/skills/` (Phase 1 xác minh). Gỡ adapter của một agent không được làm agent khác mất skill. |
| D12 | **Đồng bộ bản chép bằng so sánh ba phía** (chỉ khi phần 2 chọn chép): nguồn hiện tại, bản chép hiện tại, và snapshot lúc cài hoặc đồng bộ lần cuối (trong manifest). Chỉ nguồn đổi: đồng bộ. Chỉ bản chép đổi: giữ và báo. Cả hai đổi: dừng, báo cả hai. Áp cho từng file trong skill, kể cả file thêm mới và file bị xóa ở một phía. | So hai phía chỉ biết là lệch, không biết phía nào đổi, nên một lần cập nhật nguồn bình thường cũng phải can thiệp tay. |
| D13 | **Smoke test khởi động lạnh, tách khỏi eval.** Prompt không chứa tên, description hay đường dẫn của skill. Tắt các nguồn tìm skill khác (catalog của host, thư mục skill personal) bằng `HOME` riêng hoặc cờ của agent. Bằng chứng phải cho thấy agent tự tìm thấy skill ở đúng chỗ adapter cài và đã đọc file quy tắc của fixture. Có lượt đối chứng: cùng prompt, chưa cài adapter, skill không được nạp. | Guide đánh giá đưa sẵn tên, description và đường dẫn skill cho agent, nên một eval có thể đạt dù adapter cài sai chỗ. |
| D14 | **Trạng thái của từng agent:** *supported* (smoke test D13 đạt, có phiên bản agent và ngày); *unsupported* (tài liệu chính thức hoặc smoke test cho thấy agent không có tính năng đó, **và** một kiểm tra đối chứng cho thấy harness, xác thực và quyền vẫn hoạt động); *blocked/unverified* (lỗi xác thực, quyền, harness, hoặc chưa chạy). Trạng thái tính riêng cho từng cặp (agent, phạm vi), với phạm vi là project và personal (D6). Bước này chỉ đóng khi mọi cặp *supported*, hoặc người duy trì duyệt riêng từng cặp *unsupported*. Cặp *blocked/unverified* không bao giờ cho phép đóng. Nếu người duy trì bỏ phạm vi personal khỏi phiên bản này thì D6 đổi theo, và tài liệu adapter ghi rõ là personal chưa được hỗ trợ.<br>**Nghiệm thu bằng kết quả, không bằng số báo cáo:**<br>• Lỗi ở tầng adapter (agent không tìm hoặc không nạp được skill đã cài, không đọc được file quy tắc, không chạy được script từ thư mục đã cài) chặn nghiệm thu cặp đó, kể cả khi lỗi xuất hiện trong ca mức nhanh của D8.<br>• Ca trượt vì hành vi của skill, khi trace cho thấy skill đã được nạp, quy tắc đã được đọc và script đã chạy, không chặn adapter. Lỗi đó được ghi trong báo cáo đóng bước và chuyển sang `skill-improvement` ở bước riêng.<br>• Ca chỉ trượt trên một agent trong khi đạt trên các agent khác thì ghi là "khác biệt giữa agent". Người duy trì quyết định nó chặn hay không trước khi đóng. | Lỗi xác thực, quyền và harness cho ra cùng triệu chứng với "không hỗ trợ". Không tách ra thì một lỗi môi trường có thể được ghi thành giới hạn của agent. Đếm số báo cáo thì tám báo cáo FAIL vẫn đủ. |
| D15 | Mỗi phần trong [tasks.md](tasks.md) xong đều dừng chờ duyệt. | `AGENTS.md`, quy tắc 4. |
| D16 | **Lát cắt trước, nhân rộng sau.** Phần 4 làm adapter cho một agent (Claude Code), một skill có `references/` và `scripts/`, và một `AGENTS.md` của fixture. Chỉ khi phiên sạch tự tìm skill, áp dụng quy tắc, chạy được script, và gỡ giữ nguyên file của người dùng thì mới làm 3 agent còn lại. Chỉ viết installer nếu cách native hoặc tài liệu cài tay không đáp ứng D2, D3, D10–D12. Lát cắt phải đạt *supported*. Nếu Claude Code bị *blocked/unverified*: sửa harness rồi chạy lại, không sang 4b. Nếu Claude Code được duyệt *unsupported*: dừng, người duy trì chọn một agent khác làm lát cắt (đề xuất Codex), rồi lặp lại 4a với agent đó. Kết quả lát cắt xác nhận hai thứ: cách làm cho chính agent của lát cắt, và phần dùng chung (manifest, quyền sở hữu, kiểm tra đường dẫn, quyết định có viết installer hay không). Hình thức cho từng agent còn lại (link, đường dẫn cấu hình hay chép) chọn theo dữ kiện Phase 1 của agent đó, không suy ra từ lát cắt. | Nguyên lý [Do Smart Things](../../guides/do-smart-things.md): kiểm chứng bằng cái nhỏ trước khi nhân rộng; tránh viết bộ cài khi chưa cần. |

## Trade-offs

- **Chỉ skill và quy tắc (D2):** an toàn và gọn. Đổi lại, người dùng muốn có hook hay memory riêng của agent phải tự cấu hình.
- **Chọn hình thức sau (D4):** chậm hơn một phần. Đổi lại, tránh tự viết một bộ cài khi đã có tool tốt, hoặc tránh nhận một dependency nặng khi vài dòng tài liệu là đủ.
- **Manifest (D11, D12):** thêm một file mà adapter phải giữ đúng. Đổi lại, gỡ và đồng bộ không phải đoán.
- **Smoke test thay cho eval chuẩn (D8, D13):** chứng minh skill được tìm thấy và nạp trên mỗi agent, nhưng không chứng minh chất lượng hành vi trên từng agent.
- **Một nguồn (D3):** nếu agent chỉ đọc được bản chép, người dùng phải chạy lại lệnh đồng bộ sau mỗi lần sửa.
- **Không nối quy tắc khi cài personal (D10):** người dùng muốn quy tắc toàn cục phải tự thêm vào file của agent; adapter chỉ đưa dòng cần thêm.

## Non-goals

- Tự viết runtime hay loader skill cho một agent không hỗ trợ chuẩn.
- Đồng bộ hook, quyền, MCP server hay memory giữa các agent.
- Phát hành skill lên registry hay marketplace.
- Eval mức chuẩn cho mọi skill trên mọi agent.

## Out of Scope

- Agent khác ngoài 4 agent ở D1 (ví dụ Cursor, GitHub Copilot, OpenCode).
- Extension Architecture (`extensions/`, `examples/`): một OpenSpec riêng. Adapter chỉ cần nhận thêm một thư mục skill khác `skills/`.
- Sửa nội dung skill để chạy tốt hơn trên một agent: làm qua `skill-improvement`, ở bước riêng.

## Impact

### Files

- Tạo:
  - `docs/research/adapters-comparison.md` (phần 1)
  - `docs/openspecs/cross-agent-adapters/design.md` (phần 2)
  - `docs/architecture/cross-agent-compatibility.md`: chiến lược và bảng tương thích (phần 3). Thư mục `docs/architecture/` chỉ tạo lúc này.
  - `adapters/<agent>/` cho từng agent, theo hình thức chọn ở phần 2. Chỉ tạo thư mục của agent nào thật sự cần file.
  - `evals/` của 2 skill đại diện: báo cáo smoke test và báo cáo mức nhanh.
- Sửa:
  - `skills/*`: chỉ ở phần 5, và chỉ những chỗ gắn với một agent, sau khi được duyệt (nâng `metadata.version`).
  - `AGENTS.md`: không sửa. Người duy trì chọn không thêm bước vào lộ trình (2026-12-08).

### Backward Compatibility

- `CLAUDE.md` của repo này (`@AGENTS.md`) giữ nguyên cho tới khi adapter Claude Code thay thế nó bằng cách tương đương.
- Không skill nào đổi hành vi chỉ vì có adapter.
