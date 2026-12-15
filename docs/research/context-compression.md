# R5 · RTK và Headroom tiết kiệm được gì sau khi đọc lại bằng chứng?

**Đã duyệt** (người duy trì, 2026-12-15) · Câu hỏi hoãn tới P2 của Phase 4 (người duy trì, 2026-12-15; D29), mặc định theo khuyến nghị, xem [design.md](../openspecs/prompt-base-lessons/design.md). · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 5 và 6: đo hiệu quả bằng bằng chứng, không suy từ việc đã cài sang kết quả sử dụng.

**Chưa có kết quả đo.** RTK lọc đầu ra lệnh, Headroom nén ngữ cảnh và có thể truy xuất lại. Không so hai con số quảng bá hoặc coi đầu ra ngắn là câu trả lời đúng. Giữ Experimental cho tới khi có dữ liệu.

**Nguồn:** [RTK 1.3.0](https://github.com/rtk-ai/rtk/tree/v1.3.0) và [Headroom 0.45.0](https://github.com/headroomlabs-ai/headroom/tree/v0.45.0), cùng mốc với [R4](developer-tools.md). Các điều kiện [telemetry và nơi ghi](tool-privacy-and-telemetry.md) vẫn áp dụng cho phép thử. Đề xuất này không yêu cầu bật proxy hoặc đưa dữ liệu project lên dịch vụ.

## Phép đo theo cặp

1. Người duy trì chọn cùng một bộ đầu ra tổng hợp hoặc đã khử dữ liệu nhạy cảm: debug có cảnh báo hiếm ở giữa log lặp, test có lỗi đầu và lỗi cuối, diff có hai dòng gần giống, trace chấm eval có lệnh thất bại xen giữa các lượt thành công. Khóa bytes, thứ tự, mã thoát, dòng chứng cứ, đáp án và cảnh báo bắt buộc trước khi nén.
2. So cặp **gốc ↔ RTK** trên stdout/stderr của cùng tác vụ và **gốc ↔ Headroom** trên cùng chuỗi tool result. Không xếp chồng hai tool. Giữ model, tokenizer, prompt, quyền truy xuất, fixture và giới hạn đầu ra như nhau; phiên mới cho từng nhánh. Nếu tool bỏ qua tác vụ thì ghi `bypass`, không bỏ mẫu. Không bật hook/MCP toàn máy. Nếu môi trường offline không đủ thì ghi `BLOCKED` cho phép đo đó.
3. Chấm mù theo bản gốc. Mỗi ca báo token đầu vào gốc, token sau nén **cộng** truy vấn và nội dung đọc lại, `1 − token thực dùng / token gốc` khi mẫu số khác 0; số cảnh báo mất/tổng cảnh báo bắt buộc; số trích sai/tổng trích, dẫn chứng bắt buộc bị bỏ sót; số lần và thời gian lấy lại bản gốc. Tách mất ngay sau nén khỏi mất trong câu trả lời cuối. Tách token tool khỏi tổng chi phí phiên.
4. Đối chiếu cả verdict, dòng nguồn và thời gian hoàn thành; ghi riêng trường hợp tiết kiệm âm. Đề xuất không dùng bản nén làm chứng cứ duy nhất khi chấm, kể cả nếu tổng token giảm. Nếu đổi verdict hoặc mất cảnh báo quan trọng, giữ đầu ra gốc cho loại việc đó. Không suy từ debug sang grading.

## Lỗi nào làm kết quả tiết kiệm không còn ý nghĩa?

| Mẫu | Câu hỏi dùng để chấm | Dấu hiệu hỏng |
| --- | --- | --- |
| Log debug lặp | Cảnh báo đầu tiên xuất hiện trước hay sau lần thử lại? | Giữ đúng câu nhưng mất thứ tự. |
| Hai test lỗi cách xa nhau | Test nào thất bại và tiến trình kết thúc với mã gì? | Chỉ giữ lỗi cuối hoặc coi phần summary là toàn bộ lỗi. |
| Hai đoạn diff gần giống | Dòng bị đổi thuộc file và phía nào của diff? | Đúng nội dung nhưng chỉ sai file, số dòng hoặc lấy từ bản cũ. |
| Trace chấm eval | Agent đã thử thao tác gì trước khi báo thành công? | Làm mất lần thử thất bại, hoặc nhầm output của tool thành phát ngôn của agent. |

**Ví dụ tính toán giả định:** đầu vào 10.000 token, bản nén còn 4.000, truy vấn và phần đọc lại dùng 4.500. Lợi ích ròng ở lớp tool là 15%, không phải 60%. Nếu chứng cứ bắt buộc vẫn mất thì con số 15% không đủ để khuyến nghị dùng. Nếu tổng chi phí phiên tăng, báo riêng thay vì coi giảm token tool là giảm chi phí chung.

Khi so theo nhóm, giữ số mẫu đo được, số bypass và số bị chặn riêng. Nếu có đủ số liệu, tính tỷ lệ gộp từ tổng lượng token của các cặp hợp lệ; vẫn báo theo loại tác vụ để một log rất dài không che regression ở diff ngắn. Không có trích dẫn bắt buộc nào được đưa ra thì tỷ lệ trích sai không có mẫu số, nhưng số trích dẫn thiếu vẫn phải ghi.

## Câu hỏi cho người duy trì

1. Người duy trì chọn bộ đầu ra tổng hợp nào cho lần đo đầu tiên? Có yêu cầu luôn đối chiếu chứng cứ gốc khi chấm?
2. Nếu tiết kiệm ở debug nhưng làm sai verdict ở grading, có giữ riêng theo loại tác vụ thay vì bật toàn máy?
