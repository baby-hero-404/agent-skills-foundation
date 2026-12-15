# Báo cáo dễ hiểu hơn: bổ sung gì cho `writing-for-readers`?

**Đã duyệt** (người duy trì, 2026-12-15) · Câu 1–2: theo khuyến nghị. · Nguồn khảo sát ngày 2026-12-15 · [Phase 2](../openspecs/prompt-base-lessons/tasks.md#phase-2-research) · [VISION](../VISION.md) mục 2, 4 và 6: mở rộng năng lực viết dùng chung, đo hiệu quả trước khi tối ưu.

**Đề xuất: Extend chế độ report của 0.2.0, không tạo skill PDF.** Đặt số bên cạnh điều nó đo và điều người đọc có thể kết luận. Một tiêu đề dễ quét nhưng đánh tráo mẫu số làm người đọc quyết định sai nhanh hơn.

**S2 · P1 · Phạm vi.** Đối chiếu ứng viên với skill có sẵn và [các nguồn discovery](../openspecs/prompt-base-lessons/tasks.md#nguồn-khảo-sát) bằng từ khóa `report writing`, `report`. Chỉ đọc, chưa chạy eval. Các tình huống sau là đề xuất cho [baseline D16](../openspecs/prompt-base-lessons/proposal.md#decisions), không phải kết quả đo.

## Phần đang có và khoảng trống

[writing-for-readers](../../packs/general/writing-for-readers/SKILL.md) 0.2.0, MIT; [charts-and-tables](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/packs/pack-specialty/skills/pdf-report-writing/references/charts-and-tables.md), chưa rõ. Đối chiếu [reference hiện có](../../packs/general/writing-for-readers/references/reports-and-specs.md) với [hướng dẫn PDF, dòng 17–54](https://github.com/sunshine12396/prompt_base/blob/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b/packs/pack-specialty/skills/pdf-report-writing/SKILL.md#L17-L54). Bản local PDF đổi đường dẫn script khi cài, không có lợi thế về nội dung biên tập.

| Nhu cầu | Đã có | Chỉ nên bổ sung |
| --- | --- | --- |
| Hiểu ngay việc cần quyết | Vấn đề, đề xuất và quyết định ở đầu; tách phần chi tiết | Tiêu đề nêu phát hiện khi dữ liệu cho phép. Nếu chưa đủ thì dùng câu hỏi trung lập. |
| So sánh đúng | Bảng cho phương án, sơ đồ cho luồng, không lặp hình bằng văn | Mỗi bảng/hình có đơn vị, kỳ, nguồn, mẫu số nếu áp dụng. Không điền giả ngày hay đơn vị còn thiếu. |
| Không làm mất dữ kiện | Kiểm số, ràng buộc, phương án bị loại và khoảng trống | Tách điều quan sát, cách diễn giải và đề nghị; khuyến nghị phải truy ngược được tới dữ kiện. |
| Trình bày đúng nơi đọc | Có phương án chữ khi không biết viewer có render Mermaid không | Không đưa layout giấy, font, tag PDF, engine, template hay ba script render/QA vào skill. Khả năng hiển thị đo riêng ở R6. |

- [ECC competitive-report-structure](https://github.com/affaan-m/ecc/tree/c4c62511b968f32cba284b51437eff9eb7d5935f/skills/competitive-report-structure) (MIT) cần thẻ đối thủ từ `benchmark-methodology`, quá chuyên biệt. [Anthropic doc-coauthoring](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0/skills/doc-coauthoring) (chưa rõ giấy phép) thử bằng một Claude khác, không thay người đọc R1.

## Ví dụ biên tập từ số liệu có thật

**Bản 0.1.0 chỉ đạt trọn vẹn 5 trong 13 ca công khai.** Nguồn: [eval full rule-enforcement, 2026-12-15](../../evals/reports/meta/rule-enforcement/2026-12-15-v0.1.0-full.md), một lượt mỗi nhánh mỗi ca, không gộp holdout.

| Thước đo | Có skill | Đối chứng |
| --- | ---: | ---: |
| Ca đạt toàn bộ tiêu chí / tổng ca | 5/13 | 1/13 |
| Tiêu chí đạt / tổng tiêu chí | 60/75 | 28/75 |

**Diễn giải:** 80% là tỷ lệ tiêu chí đạt ở nhánh có skill, không phải xác suất làm xong một yêu cầu. Một ca chỉ cần trượt một tiêu chí bắt buộc là trượt cả ca. Một lượt chưa cho biết độ ổn định.

**Đề nghị:** khi cần quyết định dùng skill, đọc các ca trượt trước khi dựa vào tổng tiêu chí. Không suy rằng phiên bản sau đã khắc phục lỗi.

## Đo hai câu hỏi riêng

**Agent có giữ thông tin đúng hơn?** Full 0.2.0 trước khi sửa theo D5; sau khi bổ sung ca, chạy lại bản 0.2.0 và bản Extend trên cùng đầu vào theo D16. Không lấy kết quả 0.1.4 thay baseline. Thêm ca hai mẫu số như ví dụ và ca bảng thiếu đơn vị, kỳ hoặc nguồn: đánh dấu thiếu đúng chỗ, không tự dựng nguồn. Giữ các [ca 6–8](../../evals/cases/general/writing-for-readers/cases.md#case-6-long-design-note-for-a-decision): không đánh rơi chi phí thu hồi token, không viết lại khi chỉ được nhờ review, không làm mất nhánh thủ tục.

**Người đọc có hiểu nhanh và đúng hơn?** R1 thuộc Phase 6. Đề xuất so tài liệu gốc và bản biên tập với người chưa biết nội dung. Đảo thứ tự hoặc dùng nhóm khác để tránh nhớ đáp án. Hỏi đề xuất là gì, đánh đổi nào quan trọng, điều kiện biên nằm đâu. Báo thời gian tìm câu trả lời đúng và số câu đúng riêng; không kết luận tốt hơn chỉ vì văn bản ngắn hơn. Không thay người đọc bằng agent. S3 đổi header báo cáo eval là việc khác, không sửa báo cáo lịch sử.

## Câu hỏi cho người duy trì

1. Có giới hạn thay đổi trong chế độ report, chỉ yêu cầu mẫu số cho đại lượng có mẫu số, không bắt mọi bảng định tính điền trường không áp dụng?
2. Có dùng ví dụ hai tỷ lệ và một bảng thiếu nguồn làm cặp ca đối chứng, để bắt cả việc đổi nghĩa lẫn bịa dữ kiện?
