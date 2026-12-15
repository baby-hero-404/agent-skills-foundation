# Máy mới: agent thấy bao nhiêu skill và tốn bao nhiêu context?

**Đã duyệt** (người duy trì, 2026-12-15) · Câu hỏi đã trả lời trong buổi grill Phase 4 (người duy trì, 2026-12-15; D29): câu 1 và 3 đặt ở `adapter.sh check`, chỉ cảnh báo khi có ngân sách công bố; câu 2 hoãn tới P2, mặc định ba mẫu, xem [design.md](../openspecs/prompt-base-lessons/design.md). · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 5 và 6: đo hiệu quả bằng bằng chứng, không suy từ việc đã cài sang kết quả sử dụng.

**Cài đủ không chứng minh agent thấy đủ, và thấy tên không có nghĩa đã đọc cả file.** Cần kiểm đúng agent và scope. Không có một file đăng ký chung hay một con số token áp dụng cho cả ba agent. Phân biệt danh sách metadata đầu phiên với nội dung được mở khi dùng.

## Ước tính trên file nguồn

**Ước tính offline tại `8687633`**: đọc YAML của từng skill, ghép `name`, một dấu cách và `description`; cộng số ký tự Unicode rồi chia 4 và làm tròn gần nhất, nửa làm tròn lên. Đây là quy ước thô cho metadata chủ yếu bằng tiếng Anh, không phải tokenizer của model. Không tính đường dẫn, ký hiệu phân cách của CLI, instruction, MCP, nội dung thân hay tài nguyên.

| Nguồn | Skill | Ký tự | Token ước tính |
| --- | ---: | ---: | ---: |
| Base | 22 | 13.917 | 3.479 |
| General | 8 | 3.352 | 838 |
| Engineering | 9 | 3.235 | 809 |
| Extension Developer | 1 | 338 | 85 |
| Extension Research | 1 | 357 | 89 |
| Extension mẫu | 1 | 273 | 68 |

42 tên khác nhau trong nguồn, **chưa đo** trùng scope trên máy người dùng. [Starter](../../examples/starter-profile/README.md) nếu cài cả hai pack có 39 skill, không phải 38. Cấu hình tương tự bộ routing **tại snapshot này** cộng extension Research sẽ có 40, không phải 39 như ở lần đo cũ. Không lấy hai snapshot trừ nhau để kết luận agent làm rơi skill.

## Bốn phép đo độc lập

| Câu hỏi | Ai đo và bằng gì? | Cách báo để tránh kết luận sai |
| --- | --- | --- |
| Cài bao nhiêu, có trùng không? | `adapter.sh check` có thể kiểm phần nó quản lý (D22); doctor đọc hai manifest được phép, không gọi agent. [Manifest](../../adapters/lib/manifest.py) hiện khóa theo một root, dùng đường đích, nguồn và chủ sở hữu. | Theo agent, ghép `scope + tên + đích + nguồn + hash/version`; tách hai scope cùng nguồn, trùng tên khác nguồn và một đích nhiều chủ. Báo riêng thiếu file, link hỏng, không rõ chủ. Không đọc được một scope thì chưa kết luận không trùng. |
| Agent thực thấy gì? | Người duy trì dùng probe không tool của [skill-routing](../../evals/workflows/skill-routing/cases.md) trong phiên mới cho Codex CLI và Antigravity, từng cấu hình project, personal, cả hai. | So tên thấy/tên cài, thiếu, thừa, có mô tả, khớp nguyên văn, khác văn bản. Dùng mô tả khác nhau cho fixture trùng tên để biết bản nào hiện. Không đồng nhất trả lời của model với bản sao system prompt. |
| Mất bao nhiêu context? | Doctor ước tính theo nguồn như bảng trên. Khi runtime có bộ đếm, so input token lượt đầu giữa phiên không có bộ skill và có bộ skill, cùng agent/model, prompt ngắn, vị trí, MCP, rules, built-ins và cache. | Báo cả hai số, chênh lệch và độ dao động giữa phiên mới; tách cached input. Nếu nền thay đổi hoặc runtime không có bộ đếm thì ghi chưa đo, không thay bằng token câu trả lời probe. |
| Có chọn đúng không? | Dùng [12 dòng routing có sẵn](../../evals/workflows/skill-routing/cases.md), không thêm tên skill vào prompt. | Tách chọn đúng, sai skill, bỏ sót, kích hoạt không cần thiết; tôn trọng dòng cho phép nhiều cách. Chấm riêng Selection, Handoff, Output và Side effects. Theo protocol, thiếu description thì Selection `inconclusive`; dòng trượt chạy lại ba phiên mới trước khi quy lỗi. |

## Quan sát hiện có và giới hạn

**Bằng chứng quan sát được:** [M1.2, Codex 0.175.0](../architecture/cross-agent-compatibility.md#21-giới-hạn-quan-sát-khi-dùng-skill) chỉ thấy tên và đường dẫn. [Probe 2026-12-15](../../evals/reports/workflows/skill-routing/2026-12-15-codex.md) cùng phiên bản, cấu hình khác, `09978d4`: 39/39 tên, 33 mô tả khớp nguyên văn, 6 không khớp theo phép so đó, không đồng nghĩa 6 bị loại. Chỉ dòng 10–12 được chạy, cả ba đạt; không suy rộng ra cả bộ. Không có số token metadata runtime tách riêng để đối chiếu trực tiếp.

[Tài liệu Antigravity](https://antigravity.google/docs/skills#size-limits-and-token-budgets) mô tả ngân sách **20.000 token dùng chung** cho tên, đường dẫn, mô tả, custom subagent, workflow và MCP; khi quá mức có thể chỉ giữ tên của skill lớn. Không áp con số này cho Codex hoặc coi đó là 20.000 token riêng cho skill. [Claude Code](https://code.claude.com/docs/en/how-claude-code-works) mô tả nạp description trước, thân khi cần; trạng thái hỗ trợ theo [bảng tương thích](../architecture/cross-agent-compatibility.md), không đổi từ research này.

## Đọc kết quả trên máy mới

| Quan sát | Câu hỏi cần giải quyết tiếp |
| --- | --- |
| Manifest báo đủ, probe thiếu một tên | Đúng scope, đúng phiên khởi động mới và đúng agent chưa? Kiểm trùng tên, giới hạn catalog; chưa quy lỗi cho description. |
| Có tên nhưng mô tả khác | Kiểm bản nào đang thắng khi cài trùng. So nội dung probe với hai nguồn; không giả định thứ tự ưu tiên giữa project và personal. |
| Thấy metadata đúng nhưng agent không chọn | Chấm Selection bằng yêu cầu không nêu tên skill. Một ca gọi đích danh chỉ chứng minh đường gọi trực tiếp. |
| Chọn đúng nhưng output sai | Tách lỗi bàn giao và thực hiện khỏi discovery. Đối chiếu trace, không đổi mô tả chỉ để sửa chất lượng output. |

Không dùng [số lượt đọc log](skill-usage-measurement.md) làm mẫu số cho số cơ hội chọn đúng. Không dùng [RTK hoặc Headroom](context-compression.md) để giải quyết vấn đề trùng scope trước khi xác định phần nào thực sự chiếm context. Chưa đo runtime của cấu hình máy người dùng trong nghiên cứu này.

## Câu hỏi cho người duy trì

1. Có đặt kiểm trùng scope và thống kê metadata do adapter quản lý ở `adapter.sh check`, còn doctor chỉ đọc cùng dữ liệu manifest?
2. Khi đo runtime, có lấy cấu hình project, personal và cả hai trên từng agent được hỗ trợ làm ba mẫu riêng trước khi cân nhắc rút ngắn description?

## Bổ sung sau review (2026-12-15)

**Ngân sách của Antigravity cho con số 5.126 token một ý nghĩa cụ thể.** Nếu mô tả 20.000 token dùng chung ở trên đúng với bản đang dùng (chưa xác minh lại), cài cả base và hai pack đã chiếm khoảng 26% ngân sách, trước khi tính MCP, workflow và subagent. Đây là căn cứ cụ thể nhất để doctor cảnh báo. Đề xuất: doctor in tổng ước tính bên cạnh ngân sách đã công bố của từng agent (kèm nguồn), không tự đặt ngưỡng riêng.

**Ước tính trong skill-standard thấp hơn thực tế.** [skill-standard](../../core/standards/skill-standard.md) ghi khoảng 100 token mỗi skill. Bảng trên cho 39 skill của base và hai pack trung bình khoảng 131 token (5.126 / 39). Nên sửa con số trong standard, hoặc ghi rõ đó là mức tối thiểu.

**Claude Code nằm ngoài phép đo.** Theo [bảng tương thích](../architecture/cross-agent-compatibility.md), Claude Code là `blocked/unverified`. Probe ở trên chỉ áp cho Codex CLI và Antigravity; ghi kết quả của Claude Code là "chưa đo", không suy từ hai agent kia.

### Câu hỏi bổ sung

3. Doctor có so tổng metadata ước tính với ngân sách đã công bố của agent, và chỉ cảnh báo khi có nguồn công bố?
