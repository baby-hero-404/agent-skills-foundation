# R3 · Tín hiệu nào chứng minh một skill đã được gọi hoặc đọc?

**Đã duyệt** (người duy trì, 2026-12-15) · Câu hỏi hoãn tới P2 của Phase 4 (người duy trì, 2026-12-15; D29), mặc định theo khuyến nghị, xem [design.md](../openspecs/prompt-base-lessons/design.md). · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 5 và 6: đo hiệu quả bằng bằng chứng, không suy từ việc đã cài sang kết quả sử dụng.

**Đề xuất: thử trên fixture tổng hợp trước, không suy “ít dùng” từ log thiếu.** T2 có thể đếm một số lần gọi hoặc đọc có bằng chứng. Không thể dựa vào đó để kết luận skill làm kết quả tốt hơn, tự gỡ skill hoặc thay [eval routing](skill-context-and-routing.md).

## Nguồn theo agent

Không đọc log thật. So [bộ đọc tham khảo](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/scripts/skill_usage.py#L74-L155) và [fixture tổng hợp](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/tests/skills/test_skill_usage.py#L52-L85) với tài liệu hoặc source của từng agent. Các vị trí dưới đây là mô tả nguồn bên ngoài, không phải chỉ dẫn quét HOME.

| Agent | Nguồn và tín hiệu có thể có | Giới hạn khi đếm |
| --- | --- | --- |
| Claude Code | [Session JSONL trong `~/.claude/projects/`](https://code.claude.com/docs/en/how-claude-code-works#how-sessions-work): message, tool use, result. Parser mẫu nhận `tool_use` tên `Skill` và `input.skill`, hoặc `Read` nhắm tới file cài. | Một invocation không nhất thiết có lần đọc file riêng. Ghép kết quả theo ID; không cộng đôi invocation và lần đọc cùng lượt. Không đếm text slash command như thành công. |
| Codex CLI | [Rollout JSONL trong `sessions` của Codex home](https://github.com/openai/codex/blob/6b5312b8cd19a173a6f71934ff5086ce015c3f94/codex-rs/rollout/src/recorder.rs#L77-L88). Mẫu đọc `function_call.arguments` hoặc `custom_tool_call.input`. | Đó chỉ là yêu cầu. Cần kết quả đọc thành công ghép đúng call, không dùng chuỗi trong prompt, listing, `echo`, lỗi mở file hoặc [stdout của exec thay rollout](https://developers.openai.com/blog/eval-skills). |
| Antigravity | [Hooks: `transcriptPath`](https://antigravity.google/docs/hooks/) chỉ tới `brain/<conversationId>/.system_generated/logs/transcript.jsonl` dưới vùng dữ liệu riêng của App, CLI hoặc IDE (`.gemini/antigravity`, `antigravity-cli`, `antigravity-ide`). | Mẫu lại tìm `transcript_full.jsonl` và `tool_calls`. Chưa xác nhận schema của bản đang dùng. Không tự chuyển sang file khác, không tự cài hook để lấy đường dẫn. |

## Quyền đọc và đơn vị đếm

**Đề xuất cho T2:** hỏi riêng nguồn cụ thể, agent, phạm vi project, khoảng ngày và quyền đọc cục bộ cho lần này. Nêu trước rằng transcript có thể chứa hội thoại và secret. Không mở nếu chưa có phép; không dò nguồn thay thế. Chỉ xử lý trường cần thiết trong bộ nhớ, không gửi đi, không lưu nội dung, đường dẫn, ID hay bản sao. Mặc định không giữ dữ liệu sau lượt. Chỉ in tên skill, ngày và số lượt; tách bảng dùng bản cài và bảng đọc source để bảo trì.

Đơn vị đề xuất: tối đa một lượt cho một skill trong một turn có bằng chứng gọi thành công hoặc đọc thành công qua bản cài. Phân loại theo đường gọi và manifest trước khi resolve symlink; chỉ thấy cùng đích vật lý không phân biệt được bảo trì. Không đếm khi không phân giải được lệnh ghép. Thiếu schema, log, quyền, kết quả hay mẫu số đáng tin thì ghi **không biết**, không phải 0. Đây là số lần quan sát được, không phải mức độ tuân thủ. Không gắn vào `skill-audit`, không gỡ skill dựa vào số đó.

## Các tình huống phân biệt nên có trong fixture

| Dữ liệu giả lập | Kết luận đề nghị | Lý do |
| --- | --- | --- |
| Tên skill trong prompt, catalog hoặc ví dụ trả về bởi tool khác | Không tính là lần dùng | Văn bản có tên skill không chứng minh hành động của agent. |
| Gọi skill thành công rồi mở cùng file hai lần trong một turn | Một lượt cho skill đó | Không đếm số event như số nhiệm vụ. |
| Đọc hai skill khác nhau trong cùng turn | Mỗi skill một lượt nếu có đủ bằng chứng | Không suy ra số turn bằng cách cộng lượt theo skill. |
| Có yêu cầu đọc, không có kết quả tương ứng | Không biết | Không thay việc ghép yêu cầu và kết quả bằng tìm chuỗi. |
| Mở bản nguồn để bảo trì, có symlink bản cài cùng đích | Không tính là dùng qua bản cài | Phải phân biệt đường gọi ban đầu; nếu log chỉ giữ đích thì chưa phân loại được. |
| Schema mới hoặc thiếu quyền cho một agent | Chưa biết với agent đó | Không âm thầm dò thêm thư mục và không gộp phần thiếu thành số 0. |

Nếu không nhận ra ranh giới turn hay không ghép được kết quả, giữ phần đó ở trạng thái chưa biết thay vì đổi sang đếm event. Một skill có thể được agent vận dụng từ context trước đó mà không đọc lại file. Vì vậy ngay cả log hợp lệ cũng chỉ cho biết số lượt **quan sát được**, không phải toàn bộ giá trị skill.

## Câu hỏi cho người duy trì

Có giữ T2 ở mức thử trên fixture tổng hợp cho tới khi xác nhận schema theo phiên bản? Có chấp nhận đơn vị một skill mỗi turn và không lưu dữ liệu sau lượt? Đây không phải đề nghị cấp quyền đọc log thật.
