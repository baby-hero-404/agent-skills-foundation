# Proposal: Cross-agent Adapters — đưa skill và quy tắc của Foundation vào từng agent

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 5, Architecture Requirements: "5. Adapters: lớp tương thích với từng AI agent". Core Objectives: "Đảm bảo tính tương thích giữa nhiều coding agent". Expected Deliverables: "Cross-agent Compatibility Strategy". Mục 3: thư mục `adapters/`. Success Criteria: "Published skills có thể được bổ sung, thay thế hoặc cập nhật mà không phá vỡ toàn bộ hệ thống". |
| Nguồn | [prompt-base-audit.md](../../research/prompt-base-audit.md): `render_rules.py`, `install*.py`, `legacy_hooks.py` xếp vào "Core (adapters)". Ghi chú chỉ để tham khảo, không phải quyết định: [architecture-survey.md](../../research/notes/architecture-survey.md) (phạm vi project và personal, `rulesync`). [Guide đánh giá skill](../../guides/skill-evaluation.md), phụ lục A–B. |
| Đi sau | Skill Engineering P0–P2, Project Intelligence, Memory & Knowledge. Các OpenSpec đó đều để "cài skill vào agent (adapters)" ngoài phạm vi. |
| Trạng thái | **Chờ duyệt.** Người duy trì đã chọn bốn hướng ngày 2026-12-08: hỗ trợ 4 agent (Claude Code, Codex, Antigravity, Gemini CLI); adapter lo skill và file quy tắc; so sánh các cách làm trước rồi mới chọn hình thức; kiểm chứng bằng validate cộng smoke test. |

## Problem

Foundation có 20 skill theo chuẩn Agent Skills và một file quy tắc `AGENTS.md`, nhưng chưa có cách đưa chúng vào agent:

1. **Mỗi agent tìm skill và quy tắc ở chỗ khác nhau.** Repo này phải tự thêm `CLAUDE.md` chứa `@AGENTS.md` để Claude Code đọc được quy tắc. Chưa có tài liệu nào ghi mỗi agent đọc file quy tắc nào và tìm skill ở thư mục nào.
2. **Người dùng tự chép skill bằng tay.** Bản chép không ai theo dõi sẽ lệch khỏi bản gốc, trái với B2 (mỗi chỉ dẫn chỉ có một bản) và với B7 (các bản sao phải giống nhau).
3. **Chưa biết skill có chạy được trên từng agent không.** Mọi báo cáo đánh giá đến nay chạy trên Codex (baseline 04/12) hoặc Claude Code (mức nhanh). Chưa có gì cho thấy một skill được Antigravity hay Gemini CLI tìm thấy và nạp đúng.
4. **Cài sai chỗ có thể đụng vào điều khiển của agent.** Một bộ cài ghi vào `settings.json`, hook hay thư mục home mà không hỏi sẽ vượt quyền mà người dùng chưa cho.

## Goal

Có một lớp adapter cho 4 agent: Claude Code, Codex, Antigravity và Gemini CLI. Với mỗi agent, người dùng làm theo một cách đã được ghi rõ để agent tìm thấy skill của Foundation (và của extension) và đọc được quy tắc trong `AGENTS.md`. Cách làm này không tạo bản thứ hai để sửa riêng, và không đụng vào cấu hình khác của agent. Có một tài liệu chiến lược tương thích và một bảng tương thích, mỗi dòng có nguồn và phiên bản agent đã kiểm.

## Success

- Trên mỗi agent trong 4 agent, một smoke test cho thấy agent liệt kê được skill đã cài và nạp được nó khi gặp prompt phù hợp. Agent cũng áp dụng được một quy tắc trong `AGENTS.md`.
- Hai skill đại diện chạy một ca ở mức nhanh trên cả 4 agent: một skill chỉ đọc, không dùng mạng, và một skill chạy script đi kèm. Kết quả được lưu thành báo cáo theo [guide](../../guides/skill-evaluation.md).
- Sửa một skill trong `skills/` thì agent thấy bản mới mà không phải chép lại bằng tay. Nếu hình thức được chọn buộc phải chép, có một lệnh kiểm tra cho biết bản nào đã lệch.
- Gỡ adapter trả lại đúng trạng thái trước khi cài: không còn file nào do adapter tạo.
- Không adapter nào ghi vào hook, settings, quyền, MCP hay memory của agent.

## Assumptions

- Cả 4 agent đều hỗ trợ chuẩn Agent Skills ở một mức nào đó. Phần 1 sẽ kiểm tra lại điều này. Agent nào không hỗ trợ thì ghi vào bảng tương thích và đề xuất cách thay thế, không tự viết runtime.
- `skills/` và `AGENTS.md` là nguồn duy nhất. Extension theo cùng chuẩn thì dùng chung adapter.
- Bốn CLI đều chạy được trên máy của người duy trì để chạy smoke test.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | Phiên bản đầu hỗ trợ 4 agent: Claude Code, Codex, Antigravity, Gemini CLI. Thêm agent khác bằng một OpenSpec riêng. | Người duy trì chọn ngày 2026-12-08. Ba agent nằm trong `adapters/` của VISION §3. Gemini CLI được thêm vì dùng chung `GEMINI.md` với Antigravity, và `rule-discovery` đã nhận `GEMINI.md`. |
| D2 | Adapter chỉ lo **skill** và **file quy tắc**. Không đụng hook, `settings.json`, quyền, MCP, hay memory riêng của agent. | Người duy trì chọn ngày 2026-12-08. Những thứ kia là điều khiển của agent. Thay đổi chúng cần người dùng yêu cầu rõ, nên không nằm trong một bộ cài mặc định. |
| D3 | **Một nguồn.** Adapter trỏ tới `skills/` và `AGENTS.md` bằng cơ chế agent hỗ trợ (import, symlink, đường dẫn cấu hình). Chỉ chép khi agent không có cách trỏ. Khi đó bản chép không được sửa tay, và có lệnh kiểm tra bằng `sha256sum` như B7. | B2 và B7. Bản sao không ai theo dõi sẽ lệch. |
| D4 | Hình thức adapter (tài liệu cài tay, script theo B7, hay adopt tool có sẵn) **chỉ được chốt sau phần so sánh**. Các ứng viên tối thiểu gồm `rulesync`, CLI `skills` của `vercel-labs`, `render_rules.py` và `install*.py` của `prompt_base`, và cách tự viết. | Người duy trì chọn ngày 2026-12-08. Giống cách các bước trước so sánh nguồn rồi mới chọn. |
| D5 | Tiêu chí chọn ở D4: không gọi mạng lúc cài (B7); chỉ ghi vào thư mục người dùng chỉ định; có chạy thử (dry-run) liệt kê mọi file sẽ tạo; gỡ được; một dependency mới phải qua review của B6 và R2. | Rút từ B6, B7 và quy tắc an toàn R2–R4 mà audit xếp vào Core. |
| D6 | Mặc định cài ở **phạm vi project** (trong repository). Cài ở phạm vi personal (thư mục home) chỉ khi người dùng yêu cầu rõ, và báo trước mọi đường dẫn sẽ ghi. | Ghi vào home ảnh hưởng mọi project trên máy. |
| D7 | **Skill trung lập với agent.** `skills/` không chứa câu chữ, cờ hay đường dẫn riêng của một agent. Khác biệt giữa các agent nằm trong `adapters/` và bảng tương thích. Một phần riêng rà 20 skill để tìm chỗ đang gắn với một agent. | VISION §5: tách Adapters khỏi Foundation. |
| D8 | Kiểm chứng gồm `skills-ref validate` (không phụ thuộc agent), smoke test trên mỗi agent theo §2 của guide, và một ca mức nhanh của 2 skill đại diện. Eval mức chuẩn trên từng agent để ngoài phạm vi. | Người duy trì chọn ngày 2026-12-08. |
| D9 | Bảng tương thích ghi, cho mỗi agent: thư mục skill (project và personal), file quy tắc đọc được, cách nạp skill, hỗ trợ `scripts/` và các trường frontmatter tùy chọn. Mỗi ô có nguồn (tài liệu chính thức hoặc smoke test) và phiên bản agent. Điều chưa kiểm ghi "chưa xác minh". | Hành vi của agent đổi theo phiên bản. Một ô không có nguồn thì không kiểm lại được. |
| D10 | Mỗi phần trong [tasks.md](tasks.md) xong đều dừng chờ duyệt. | `AGENTS.md`, quy tắc 4. |

## Trade-offs

- **Chỉ skill và quy tắc (D2):** an toàn và gọn. Đổi lại, người dùng muốn có hook hay memory riêng của agent phải tự cấu hình.
- **Chọn hình thức sau (D4):** chậm hơn một phần. Đổi lại, tránh tự viết một bộ cài khi đã có tool tốt, hoặc tránh nhận một dependency nặng khi vài dòng tài liệu là đủ.
- **Smoke test thay cho eval chuẩn (D8):** chứng minh skill được tìm thấy và nạp trên mỗi agent, nhưng không chứng minh chất lượng hành vi trên từng agent.
- **Một nguồn (D3):** nếu agent chỉ đọc được bản chép, người dùng phải chạy lại lệnh đồng bộ sau mỗi lần sửa.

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
  - `AGENTS.md` (lộ trình): người duy trì cập nhật trạng thái.

### Backward Compatibility

- `CLAUDE.md` của repo này (`@AGENTS.md`) giữ nguyên cho tới khi adapter Claude Code thay thế nó bằng cách tương đương.
- Không skill nào đổi hành vi chỉ vì có adapter.
