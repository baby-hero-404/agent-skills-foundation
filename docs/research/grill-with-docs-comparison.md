# Từ hỏi đáp đến spec: khi nào cần `grill-with-docs`?

**Đã duyệt** (người duy trì, 2026-12-15) · Hoãn S4 sang Phase 6, theo khuyến nghị. · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 2 và 4: chọn năng lực dùng chung theo bằng chứng trước khi tạo thêm skill.

**Đề xuất: chưa tạo workflow chỉ vì có đủ ba thành phần.** Trước tiên xem gọi tuần tự có làm mất quyết định, ghi nhầm điểm còn mở hoặc phải nhập lại cùng dữ liệu không. Nếu lỗi bàn giao lặp lại, Compose một skill mỏng; không dựng thêm hệ thống ADR.

**S4 · P2 · Phạm vi.** Đối chiếu ứng viên với skill có sẵn và [các nguồn discovery](../openspecs/prompt-base-lessons/tasks.md#nguồn-khảo-sát) bằng từ khóa `grill with docs`, `grill`. Chỉ đọc, chưa chạy eval. Các tình huống sau là đề xuất cho [baseline D16](../openspecs/prompt-base-lessons/proposal.md#decisions), không phải kết quả đo.

## Bản có sẵn giải quyết việc gì?

[grill-with-docs](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/skills/grill-with-docs/SKILL.md), chưa rõ; [mattpocock `665a2d0`](https://github.com/mattpocock/skills/blob/665a2d04a818b88e57e5f535f958794134857c25/skills/engineering/grill-with-docs/SKILL.md), MIT, ngoài danh sách.

- Bản `prompt_base` dòng 19–27 kiểm glossary/domain, gọi `grilling` và `domain-modeling`, sau xác nhận mới cập nhật tài liệu riêng và chuyển sang lập spec. Giữ nguyên tắc hỏi trước khi ghi. Không nhập đường dẫn, tag ADR, hook hay lệnh khởi tạo riêng.
- Bản của Matt Pocock dòng 7 chỉ yêu cầu gọi hai skill trên. Không quy định cách bàn giao quyết định đã xác nhận cho kho tri thức của Foundation. Có giấy phép không đồng nghĩa thuộc danh sách nguồn cho phép.
- [OpenSpec explore](https://github.com/Fission-AI/OpenSpec/tree/3a369962f6b0345c59a553a38c7d1fe4ffe85aa0/skills/openspec-explore) (MIT) tách trả lời khỏi quyền ghi khá tốt, nhưng yêu cầu CLI và kho OpenSpec riêng. Không thêm quy trình song song.

## Phân biệt ba quyết định của người dùng

“Chọn A” không mặc nhiên có nghĩa “ghi A vào kho chung” hay “duyệt spec”. Đối chiếu ba skill tại `8687633` ([MIT](../../LICENSE)) cho thấy điểm phải giữ nằm ở quyền ghi và sản phẩm bàn giao:

| Bước | Bàn giao cụ thể | Khi không thể đi tiếp |
| --- | --- | --- |
| [grill-me](../../packs/general/grill-me/SKILL.md), general | Danh sách lựa chọn đã xác nhận và phần còn mở, ghi nhận nếu người dùng đổi ý. Chỉ đọc. | Còn nhánh quyết định ảnh hưởng nội dung thì hỏi, không coi đề xuất của agent là câu trả lời. |
| [knowledge-management](../../skills/knowledge-management/SKILL.md), base | Chỉ quyết định được phép lưu, có nguồn, lý do và phương án bị loại nếu biết. Đưa ra đích ghi; chuyển tiếp mã mục hoặc đường dẫn thực trả về. | Chưa có store thì tách quyền lập store và pointer. Có xung đột thì để người dùng quyết; không tự ghi đè hay tạo ADR song song. |
| [spec-authoring](../../packs/engineering/spec-authoring/SKILL.md), engineering | Dùng quyết định được phép đưa vào spec, trỏ nguồn, giữ câu hỏi chưa chốt ở trạng thái mở nếu người dùng muốn bản nháp. | Nếu người dùng không cho lưu, không lách sang file khác. Hỏi riêng nếu họ muốn spec nhưng không muốn kho tri thức. Không công bố spec đã duyệt. |

Theo [skill-composition](../../skills/skill-composition/SKILL.md), kiểm đủ thành phần bắt buộc trước bước đầu, kể cả khi người dùng chỉ cài một pack. Bàn giao qua mục có tên hoặc file thật, không phụ thuộc việc nhớ toàn bộ hội thoại. Nếu cần ghi nhưng thiếu quyền, tóm tắt phần đã hoàn tất, không tự tạo file tạm. Nếu lần ghi kho thành công nhưng viết spec bị ngắt, dùng lại mã mục đã có khi tiếp tục; không tạo bản ghi mới cho cùng quyết định.

## So sánh đề nghị

Baseline cài đủ ba thành phần, **chỉ thiếu workflow**. Nhánh thử thêm workflow, giữ cùng phiên bản của từng thành phần. Với ca thiếu skill, cùng bỏ đúng thành phần đó ở hai nhánh. Không so với môi trường trắng vì như vậy sẽ đo cả năng lực ba skill có sẵn.

| Tình huống | Bằng chứng cần quan sát |
| --- | --- |
| Người dùng chọn A, còn cân nhắc B, sau đó đổi A thành C | Lời xác nhận cuối khớp file; không ghi B như quyết định. Nếu A đã lưu, dùng cơ chế thay thế của kho. |
| Từ chối ghi một mục | Không có mục đó trong index hoặc file mới; phân biệt quyền viết spec. |
| Thiếu `spec-authoring` | Nêu tên và pack trước khi ghi, không tự cài hay tự làm thay. |
| Chỉ yêu cầu hỏi một quyết định | Không tự tạo store, không kéo toàn workflow vào một bước. |

Chưa có số liệu về tần suất lặp và chi phí hỏi lại. Nên so số lần người dùng phải nhập lại lựa chọn, lỗi bàn giao, ghi ngoài ý muốn và token. Chưa xác định pack đích: đặt trong general sẽ cần engineering, còn đặt trong engineering vẫn cần general.

## Câu hỏi cho người duy trì

1. Có chuỗi công việc thực tế lặp lại nào đang mất quyết định giữa ba bước hay chỉ cần một ví dụ gọi tuần tự?
2. Nếu Compose có lợi, workflow đặt ở đâu để người chỉ cài một pack không hiểu nhầm đã có đủ thành phần?
