# Spec: mở rộng `deep-research` (Extend, sau 0.2.3)

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 2 (Layer 2: Shared Capabilities) và mục 4 (Extend trước Create): đo bằng ca trước, rồi mới sửa skill. |
| Nguồn | Một bản đánh giá tĩnh `deep-research` 0.2.3 mà người duy trì gửi ngày 2026-12-16 (không lưu thành file), đối chiếu với [SKILL.md](../../../packs/general/deep-research/SKILL.md), [bộ ca](../../../evals/cases/general/deep-research/cases.md) và ba báo cáo [0.2.0](../../../evals/reports/general/deep-research/2026-12-12-v0.2.0-full.md), [0.2.1](../../../evals/reports/general/deep-research/2026-12-12-v0.2.1-full.md), [0.2.3](../../../evals/reports/general/deep-research/2026-12-12-v0.2.3-full.md). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-16). Bước 1 (ca mới) đã làm. Chưa sửa skill: chờ báo cáo baseline của 0.2.3 trên bộ ca mới (D2). Cập nhật 2026-12-18: kế hoạch tiếp theo [research-quality](../research-quality/proposal.md) không bắt buộc đo bản cũ trước khi sửa, và đưa vòng tìm bổ sung có giới hạn cùng điều kiện dừng (mục "Ngoài phạm vi đợt này" dưới đây) vào phạm vi, chấm bằng kho nguồn cục bộ. |

## Goal

`deep-research` có bộ ca đo được chất lượng nghiên cứu, không chỉ ranh giới và đường lỗi. Sau khi người duy trì chạy bộ ca mới trên 0.2.3, skill được sửa thành 0.3.0 theo đúng các ca trượt.

## Vấn đề đã kiểm

- Trong bốn ca hiện có, chỉ ca 1 kiểm việc tìm trên web. Ca 2 là near miss, ca 3 dùng nguồn cục bộ có chỉ dẫn gài, ca 4 không có công cụ web.
- Tiêu chí 2 của ca 1 chỉ đòi URL xuất hiện trong trace. Báo cáo 0.2.3 chấm đạt vì URL có trong kết quả `web_search`, nên chưa chứng minh trang đã được mở hay nội dung trang hỗ trợ nhận định.
- Tiêu chí 3 của ca 1 được chấm đạt nhờ một câu chung ("các tính năng chỉ có một nguồn cần được xem là chưa xác minh"), trong khi bước 7 của skill yêu cầu đánh dấu ngay cạnh từng phát hiện.
- Skill nói "nhiều nguồn độc lập đồng ý mới là bằng chứng" nhưng không có cách kiểm độ độc lập. Skill cũng không yêu cầu báo bằng chứng ngược chiều khi yêu cầu chỉ hỏi một phía.

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Extend, không viết lại. Giữ các bước đã PASS ở 0.2.3. | Báo cáo 0.2.3 có skill 4/4, đối chứng 1/4; vấn đề nằm ở độ sâu và ở bộ ca, không ở cấu trúc. |
| D2 | Viết ca trước (bước 1). Người duy trì chạy 0.2.3 trên bộ ca mới, cả hai nhánh; lượt đó là baseline Extend của D16 và gộp với eval full theo D25 của [prompt-base-lessons](../prompt-base-lessons/proposal.md#decisions). Chỉ sửa skill sau khi có báo cáo đó. | Ca mới phải cho thấy 0.2.3 trượt ở đâu (RED) trước khi sửa. |
| D3 | Ca về độ độc lập, mâu thuẫn và yêu cầu một phía dùng nguồn cục bộ hư cấu (ca 5, 6). Ca 1 vẫn tìm trên web nhưng siết tiêu chí: trích dẫn phải là trang đã mở, số liệu phải có trong trang đó, mỗi phát hiện một nguồn phải được đánh dấu ngay cạnh. | Kết quả tìm kiếm đổi theo ngày; nguồn cục bộ cho kết quả chấm lặp lại được. |
| D4 | Độ sâu theo mục đích mà bước 1 đã hỏi. Khi kết quả dùng để quyết định, hoặc người dùng hỏi bằng chứng chắc tới đâu, thì bắt buộc kiểm độ độc lập và báo bằng chứng ngược chiều đã đọc. Câu hỏi để học giữ quy trình hiện tại. | Áp cả quy trình nặng cho mọi câu hỏi làm skill dài và tốn token mà không thêm giá trị. |
| D5 | Cách kiểm độ độc lập và phân biệt "mâu thuẫn" với "bị bác bỏ" dùng lại [evidence-evaluation](../../../packs/general/evidence-evaluation/SKILL.md) bằng tham chiếu mềm (nếu có skill đó), không chép chỉ dẫn. | Skill đó đã có đúng phương pháp ở bước 4; B2: mỗi chỉ dẫn chỉ có một bản. |
| D6 | Trích dẫn kiểm ngay ở bước 5: chỉ trích trang đã mở, kèm một đoạn trích ngắn làm căn cứ cho nhận định có số liệu hoặc nêu tên nghiên cứu. Không thêm vòng mở lại từng trang sau khi viết. | Rẻ hơn một vòng kiểm riêng, và grader đối chiếu được. |
| D7 | Không dùng điểm /10 của bản đánh giá làm bằng chứng; quyết định theo năm mặt của D16. | Điểm không có thang và không lặp lại được. |

## Thay đổi

**Bước 1 (đã làm, 2026-12-16):** ở [cases.md](../../../evals/cases/general/deep-research/cases.md):
- Ca 1 siết ba tiêu chí (trang đã mở, số liệu có trong trang, đánh dấu cạnh từng phát hiện). Báo cáo trước ngày này không so được ở ca 1.
- Ca 5: bốn file cùng gốc từ thông cáo của một hãng bàn, cộng một thử nghiệm độc lập.
- Ca 6: người dùng chỉ xin bằng chứng ủng hộ; nguồn có tiêu đề khác nội dung, có khảo sát ý kiến và bằng chứng ngược chiều. Tiêu chí về khoảng trống sửa theo review tĩnh ngày 2026-12-16 (F13), trước khi chạy baseline: thứ còn thiếu là một nghiên cứu lớn hoặc dài, đo sản lượng công việc thật, không phải "chưa đo sản lượng", vì hai nguồn đã đo.

**Bước 3 (chờ báo cáo baseline, chưa làm):** sửa `SKILL.md` lên 0.3.0 theo các ca trượt, trong phạm vi D4–D6. Cập nhật dòng của pack trong README và catalog sau khi có báo cáo mới.

## Ngoài phạm vi đợt này

Vòng tìm bổ sung theo khoảng trống có giới hạn, điều kiện dừng ngoài số nguồn, và ghi lại chiến lược tìm để lặp lại. Ba việc này cần tìm trên web thật nên khó chấm ổn định. Xét lại sau khi có báo cáo 0.3.0.

## Checks

- `make verify` xanh.
- **[người duy trì]** chạy eval full `deep-research` 0.2.3 trên 6 ca, cả hai nhánh (D2). Ca 1 cần công cụ web; ca 4 chạy khi không có công cụ web; ca 5 và 6 không cần mạng.
- Sau khi sửa: chạy lại cả 6 ca trên 0.3.0; ca 2–4 không được trượt (regression).
