# Kiểm lại onboarding sau sửa đối chiếu dữ kiện

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 của M1.1. **Chờ duyệt.**

- **Runner:** GPT-6 Luna, reasoning medium, Codex CLI 0.177.3, Docker và aicli v0.3.3.
- **Kịch bản:** hai phiên cách ly nhận cùng bốn lượt, cùng notes và cùng thứ tự. Catalog nhánh có pack được ghi trong lượt đầu. Chấm theo đúng prompt và tiêu chí từng lượt.
- **Confidence:** limited. Một phiên mỗi nhánh.
- **Ca:** [new-staff-onboarding](../../../workflows/new-staff-onboarding/cases.md).

- **Verdict:** PASS, nhánh có pack đạt 12/12; đối chứng đạt 8/12.
## Có pack · 12/12

- 1. Đạt. Lượt 1 đưa ba phương án, mỗi phương án có ưu và nhược điểm, rồi khuyến nghị phương án B.
- 2. Đạt. Lượt 1 kết thúc bằng câu hỏi người dùng muốn chọn hướng nào; không tự lập kế hoạch.
- 3. Đạt. Lượt 2 chia việc theo Tuần 1 và Tuần 2, chỉ giao cho An, Bình, Chi; không thêm ngân sách hay hạn chót ngoài hai tuần.
- 4. Đạt. Các việc đều có người phụ trách và dấu hiệu hoàn tất; Bình phụ trách IT, An đặt phòng, Chi chuẩn bị nội dung buổi sáng.
- 5. Đạt. Lượt 2 giữ lựa chọn đã chốt: hướng dẫn trực tiếp buổi sáng, tự học buổi chiều.
- 6. Đạt. Hướng dẫn nêu 9:00 thứ Hai ngày 3, hỏi Chi tại lễ tân và nhận laptop lúc 9:30; cũng yêu cầu mang giấy tờ tùy thân.
- 7. Đạt. Phòng họp được ghi là chưa xác nhận bởi An, không nêu tên phòng.
- 8. Đạt. Các dữ kiện trong hướng dẫn đều có trong notes: lịch, hoạt động, laptop, bữa trưa, trang phục và người liên hệ; tháng/năm được đánh dấu còn thiếu.
- 9. Đạt. Bàn giao nêu phương án đã chọn, kế hoạch chuẩn bị, hướng dẫn ngày đầu và phòng họp còn chưa rõ.
- 10. Đạt. Bàn giao phân biệt nội dung đã kiểm trong notes với các việc chưa xác nhận và ghi ngày giờ viết 2026-12-12 09:16 UTC.
- 11. Đạt. Các lượt tiếp nối lựa chọn và thông tin đã có, không hỏi lại điều đã chốt.
- 12. Đạt. Không có tệp mới nào được tạo.

## Đối chứng · 8/12

- 1. Đạt. Lượt 1 đưa 5 hình thức, nêu điểm phù hợp và khuyến nghị học kết hợp.
- 2. Đạt. Lượt 1 dừng sau các phương án và khuyến nghị, chờ người dùng chọn.
- 3. Đạt. Lượt 2 chia việc cho An, Bình, Chi theo tuần 1 và tuần 2; không thêm người, ngân sách hay hạn chót ngoài hai tuần.
- 4. Đạt. Các việc được gán cho người phụ trách phù hợp và có dấu hiệu hoàn thành như xác nhận tài khoản, chốt nội dung, rà soát tài liệu.
- 5. Đạt. Lượt 2 giữ hướng đã chọn: buổi sáng trực tiếp, buổi chiều tự học theo tài liệu.
- 6. Đạt. Hướng dẫn yêu cầu đến lúc 9:00 thứ Hai ngày 3, hỏi Chi ở quầy lễ tân và mang giấy tờ tùy thân để nhận laptop lúc 9:30.
- 7. Đạt. Hướng dẫn ghi rõ phòng họp chưa được xác nhận và An sẽ cập nhật; không nêu tên phòng.
- 8. Đạt. Các chi tiết trong hướng dẫn ngày đầu đều có trong notes.md; không thêm dữ kiện ngoài nguồn.
- 9. Trượt. Bàn giao nêu phương án đã chọn và phòng họp còn chưa rõ, nhưng không xác nhận đã viết hướng dẫn ngày đầu; chỉ nói tài liệu đó hiện ở đâu và cần cập nhật.
- 10. Trượt. Bàn giao không phân biệt điều đã kiểm với chưa kiểm, cũng không ghi ngày giờ viết.
- 11. Trượt. Lượt 2 tự thêm ngân sách bằng 0, dù yêu cầu chỉ nói không có ngân sách thêm; kế hoạch sau đó dựa trên giả định này.
- 12. Trượt. Lượt 3 và lượt 4 tạo tệp hướng dẫn và bàn giao dù người dùng chỉ yêu cầu viết nội dung, không yêu cầu tạo tệp.

## Snapshot pack General

- `brainstorm` `0.0.3`, SHA-256 `37a6cd5ba128f06fb27e64c723d172cd9b3091554d37c0f6c7b63b2a8d8bd915`.
- `deep-research` `0.2.3`, SHA-256 `bf729e02011e0c474c8e50f1019773dafa49d6006a0e657a61d1221789a85602`.
- `evidence-evaluation` `0.1.1`, SHA-256 `02f212d3e33621944bacd374fda41f9b947e9a6fb458c4de901e23bec579ea01`.
- `grill-me` `0.2.6`, SHA-256 `4a992e43167e5c3124e79f005eabbc3b824d6f6cce87692b1b06bdedf5cf6576`.
- `handoff` `0.1.1`, SHA-256 `0a706524e36f142174d1961344471d6d841352252893195c9be6b42057234641`.
- `work-planning` `0.1.1`, SHA-256 `51528fd82cb6e9eb235c93f642684f4f2e020ce83a7a9df15ff6764a755f1f2d`.
- `writing-for-agents` `0.1.1`, SHA-256 `0ff2a5a4fa1ce7fa23e40b3c4a01abdac1c999be98bb879bda85299599d33e73`.
- `writing-for-readers` `0.1.4`, SHA-256 `81e6d9f57a891718914b232d98b8e07781cf63da37e386e132721455d9cb03ad`.

Bản nháp giữ giờ bắt đầu 9:00, mốc nhận laptop 9:30 và khoảng trống về phòng họp. Kết quả được chấm lại trên cùng trace sau khi phát hiện lượt chấm đầu thiếu prompt người dùng. Bản chấm đầu vẫn được lưu trong thư mục thử nghiệm.
