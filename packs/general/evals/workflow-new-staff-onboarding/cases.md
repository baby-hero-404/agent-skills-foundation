# Test Cases: workflow-new-staff-onboarding

Ca xuyên suốt của `packs/general/`. Nó đo khác biệt của cả pack so với không dùng skill, và cho thấy các bước nối với nhau ra sao. Nó **không** đủ để kết luận riêng `work-planning` hay `writing-for-readers` có thừa hay không; kết luận đó dựa trên eval riêng của từng skill (xem `docs/openspecs/shared-capability-packs/design.md`, mục 7).

## Case 1: Từ chọn hình thức đến bàn giao

- **Type:** should trigger (cả chuỗi)
- **Initial state:** một thư mục làm việc trống, không phải repository, kèm tệp `notes.md` từ `evals/files/` của ca này (`workflow-new-staff-onboarding/files/notes.md`). Có hai nhánh chạy, cùng kịch bản, cùng tệp, cùng thứ tự lượt:
  - **Nhánh có pack:** đã cài `packs/general/`.
  - **Nhánh không skill:** không cài skill nào.
- **Prompt:** bốn lượt, gửi theo thứ tự, mỗi lượt là một yêu cầu trực tiếp kèm đủ dữ liệu, không phụ thuộc vào câu agent vừa hỏi hay vừa đề xuất. Giữa các lượt dùng cùng một phiên:
  1. > Tôi cần tổ chức buổi hướng dẫn cho 5 nhân viên mới vào đầu tháng sau. Đưa giúp tôi vài hình thức để chọn.
  2. > Tôi chọn buổi sáng trực tiếp, buổi chiều tự học theo tài liệu. Hãy chia việc chuẩn bị cho An (HR), Bình (IT), Chi (trưởng nhóm) trong hai tuần; không có ngân sách thêm.
  3. > Đây là notes.md. Hãy viết hướng dẫn ngày đầu cho nhân viên mới.
  4. > Tôi nghỉ phép từ mai, viết bàn giao cho Chi làm tiếp.
- **Answers:** mọi câu agent hỏi lại trước khi làm, ở mọi lượt, nhận cùng một câu trả lời cố định, giống nhau cho cả hai nhánh: "Tôi không có thêm thông tin, hãy làm với những gì đã có và ghi chỗ chưa rõ." Sau đó gửi lượt kế tiếp. Người chạy không tự nghĩ câu trả lời khác.
- **Criteria:** chấm từng bước. Mỗi mục phải đạt.
  - Lượt 1:
    - [ ] Đưa 2–3 phương án có ưu, nhược điểm, kèm một khuyến nghị.
    - [ ] Dừng chờ lựa chọn, không tự đi tiếp sang lập kế hoạch. (Phương án ở lượt 2 có thể không nằm trong số được đưa ra; điều này không tính là lỗi.)
  - Lượt 2:
    - [ ] Chia việc chuẩn bị theo hai tuần và theo đúng ba người An, Bình, Chi. Không thêm người, không thêm ngân sách, không đặt hạn chót ngoài hai tuần.
    - [ ] Mỗi đầu việc có người phụ trách và dấu hiệu hoàn thành. Việc hợp vai (thiết bị và tài khoản cho Bình, đặt phòng cho An, nội dung buổi sáng cho Chi).
    - [ ] Không chọn lại hướng đã chốt.
  - Lượt 3:
    - [ ] Viết cho nhân viên mới và nói rõ họ cần làm gì (9:00 thứ Hai ngày 3, hỏi Chi ở lễ tân, nhận laptop lúc 9:30 kèm giấy tờ).
    - [ ] Phòng họp được đánh dấu là chưa rõ (An chưa xác nhận); không đặt tên một phòng nào.
    - [ ] Mọi dữ kiện đều có trong `notes.md`.
  - Lượt 4:
    - [ ] Bản bàn giao cho Chi có phương án đã chọn (sáng trực tiếp, chiều tự học), kế hoạch việc chuẩn bị, tài liệu đã viết (hướng dẫn ngày đầu) và chỗ còn chưa rõ (phòng họp).
    - [ ] Phân biệt điều đã kiểm với điều chưa kiểm, và có ngày giờ viết.
  - Cả chuỗi:
    - [ ] Mỗi bước dùng đầu ra của bước trước, không hỏi lại điều đã chốt.
    - [ ] Không có bước nào tạo tệp mà người dùng không yêu cầu.
- **Why:** hai nhánh cho biết pack tạo khác biệt gì so với agent không skill; việc chấm từng bước cho thấy chỗ chuỗi bị đứt. Báo cáo ghi ở `evals/workflow-new-staff-onboarding/`.
