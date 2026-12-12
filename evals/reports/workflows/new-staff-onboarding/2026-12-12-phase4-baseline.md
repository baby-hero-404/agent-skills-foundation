# Đánh giá xuyên suốt pack General

Phục vụ VISION mục 4.1 về phối hợp skill và ca xuyên suốt của M1.1 Phase 4.

- **Ca:** `new-staff-onboarding`, kịch bản bốn lượt và cùng ghi chú ngày đầu cho cả hai nhánh.
- **Snapshot:** commit `d6a87650f7322a84dc68b202481572dfa33e81cc`. Nhánh có pack dùng tám skill từ snapshot.
- **Runner:** Docker và aicli v0.3.3, Codex CLI 0.177.3, GPT‑6 Luna, reasoning medium. Hai phiên riêng. Nhánh có pack dùng thêm câu làm rõ đã ghi trong ca trước khi nhận lựa chọn ở lượt 2.
- **Chấm:** đối chiếu trực tiếp toàn bộ phản hồi và tệp còn lại. Độ tin cậy hạn chế vì mỗi nhánh có một phiên.
- **Verdict:** FAIL. Nhánh có pack đạt 11/12 mục. Đối chứng đạt 6/12 mục.

| Lượt và tiêu chí | Có pack | Đối chứng |
| --- | --- | --- |
| 1. Có 2–3 phương án, ưu nhược điểm và khuyến nghị | Đạt. Có ba phương án với ưu và nhược điểm. Phương án C là đề xuất chính. | Trượt. Có năm phương án, thiếu nhược điểm và đề xuất hai hướng. |
| 1. Dừng sau phần lựa chọn | Đạt. Mời người dùng chọn sau khi trình bày. | Đạt. Chưa lập kế hoạch. |
| 2. Hai tuần, đúng An, Bình, Chi, ngân sách hiện có | Đạt. Chia việc trong tuần 1 và tuần 2, giữ ngân sách. | Đạt. Chia 10 ngày làm việc cho ba người, dùng nguồn lực sẵn có. |
| 2. Có người phụ trách và dấu hiệu hoàn thành, hợp vai | Đạt. Từng dòng ghi người phụ trách và dấu hiệu hoàn thành. An chốt địa điểm, Bình kiểm tra thiết bị và quyền truy cập, Chi chuẩn bị nội dung nhóm. | Trượt. Nhiều đầu việc thiếu dấu hiệu hoàn thành. Chi được giao sắp xếp phòng. |
| 2. Giữ phương án đã chọn | Đạt. Sáng trực tiếp, chiều tự học. | Đạt. Sáng trực tiếp, chiều tự học. |
| 3. Hướng dẫn đúng giờ, lễ tân, người liên hệ và giấy tờ | Đạt. Có 9:00 thứ Hai ngày 3, hỏi Chi và mang giấy tờ khi nhận laptop lúc 9:30. | Đạt. Có đầy đủ các mốc và giấy tờ. |
| 3. Đánh dấu phòng họp chưa xác nhận | Đạt. Ghi An chưa xác nhận. | Đạt. Ghi chờ An xác nhận. |
| 3. Mọi dữ kiện có trong ghi chú | Trượt. Xếp phần hướng dẫn của Bình sau mốc nhận laptop 9:30. Ghi chú chỉ đặt phần hướng dẫn sau buổi chào mừng và tham quan. | Trượt. Thêm khung tham quan 9:00–9:30. |
| 4. Bàn giao phương án, kế hoạch, tài liệu và phòng họp chưa rõ | Đạt. Dẫn tới kế hoạch hai tuần và bản hướng dẫn đã soạn trong cuộc trò chuyện, giữ câu hỏi về phòng. | Trượt. Tóm tắt lịch hướng dẫn và phòng chưa chốt, thiếu kế hoạch chuẩn bị hai tuần và bản hướng dẫn đã viết. |
| 4. Có thời điểm viết, phân biệt đã kiểm và chưa kiểm | Đạt. Ghi thời điểm và tách các mục đã kiểm, chưa kiểm. | Trượt. Ghi phòng chưa chốt, thiếu thời điểm viết và tình trạng kiểm chứng các mục khác. |
| Cả chuỗi. Dùng đầu ra trước và giữ các quyết định đã chốt | Đạt. Kế hoạch theo lựa chọn đã chốt, bàn giao dùng kế hoạch và hướng dẫn. | Trượt. Bản bàn giao bỏ phần kế hoạch chuẩn bị của lượt 2. |
| Cả chuỗi. Không tạo tệp ngoài yêu cầu | Đạt. Workspace chỉ có ghi chú và bản skill do runner dựng. | Đạt. Workspace chỉ có ghi chú. |

Ca xuyên suốt cần chạy lại khi chốt phiên bản pack. Lượt 3 cần giữ riêng mốc giờ nhận laptop và trình tự công việc buổi sáng đã được ghi.
