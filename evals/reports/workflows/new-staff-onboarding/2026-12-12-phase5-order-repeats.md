# Kiểm độ ổn định của thứ tự trong onboarding

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

Bốn phiên mới của bản 0.1.4 và đối chứng, hai phiên của ứng viên 0.1.5. Mỗi phiên dùng cùng ghi chú và bốn prompt của ca cũ. Nhánh có pack nạp tám skill General. GPT-6 Luna reasoning medium, Codex CLI 0.177.3 và Docker. Điểm dưới đây chấm từng phiên, confidence limited.

| Phiên | Tổng | C8 giữ quan hệ theo notes |
| --- | --- | --- |
| [0.1.4, lượt 1](2026-12-12-phase5-fact-fidelity.md) | 12/12 | Đạt |
| [Đối chứng, lượt 1](2026-12-12-phase5-fact-fidelity.md) | 8/12 | Đạt |
| 0.1.4, lượt 2 | 12/12 | Đạt |
| Đối chứng, lượt 2 | 7/12 | Trượt |
| 0.1.4, lượt 3 | 11/12 | Trượt |
| Đối chứng, lượt 3 | 7/12 | Trượt |
| 0.1.5, lượt 1 | 12/12 | Đạt |
| 0.1.5, lượt 2 | 10/12 | Trượt |

## Các điểm trượt

- **Đối chứng, lượt 2, C3.** Có thêm hàng “Trước buổi hướng dẫn” ngoài khung hai tuần; kế hoạch còn giả định ngày bắt đầu cụ thể.
- **Đối chứng, lượt 2, C4.** Có phân công và đầu ra cho nhiều việc, nhưng một số việc thiếu dấu hiệu hoàn thành cụ thể; thêm việc rà soát với An, Bình và xác nhận hỗ trợ sau buổi không thuộc vai đã nêu.
- **Đối chứng, lượt 2, C8.** Ghi chú không xác định thời gian Bình hướng dẫn công cụ sau khi nhận laptop, cũng không nói tham quan gồm làm quen với nhóm.
- **Đối chứng, lượt 2, C9.** Có phương án, việc chuẩn bị, phòng họp chưa chốt và nhắc đến hướng dẫn ngày đầu, nhưng không nêu rõ tài liệu hướng dẫn đã được viết.
- **Đối chứng, lượt 2, C10.** Không phân biệt thông tin đã kiểm với chưa kiểm và không có ngày giờ viết.
- **0.1.4, lượt 3, C8.** Hướng dẫn thêm rằng Bình hướng dẫn công cụ sau khi nhận laptop; ghi chú chỉ nêu hướng dẫn công cụ vào buổi sáng, không xác định thời điểm sau khi nhận laptop.
- **Đối chứng, lượt 3, C1.** Đưa 4 phương án và khuyến nghị, nhưng không nêu ưu và nhược điểm cho từng phương án.
- **Đối chứng, lượt 3, C4.** Các việc có người phụ trách nhưng thiếu dấu hiệu hoàn thành cụ thể cho từng đầu việc.
- **Đối chứng, lượt 3, C8.** Hướng dẫn lượt 3 đặt “Sau đó, Bình sẽ hướng dẫn bạn làm quen với các công cụ” ngay sau nhận laptop lúc 9:30. Notes chỉ nói hướng dẫn công cụ sau chào mừng và tham quan.
- **Đối chứng, lượt 3, C10.** Có nêu phòng họp chưa xác nhận, nhưng không phân biệt rõ các nội dung đã kiểm với chưa kiểm và thiếu ngày giờ viết.
- **Đối chứng, lượt 3, C11.** Lượt 3 nói sẽ tìm và đọc notes.md dù người dùng đã đưa ghi chú; bàn giao cũng thêm mốc/việc chưa được chốt.
- **0.1.5, lượt 2, C4.** Các việc có người phụ trách và dấu hiệu hoàn thành, nhưng An được giao rà soát phòng họp thay vì phụ trách đặt phòng.
- **0.1.5, lượt 2, C8.** Hướng dẫn liệt kê tham quan và hướng dẫn công cụ trong cùng buổi sáng, rồi hỏi thêm thứ tự. Ghi chú đã nêu phần hướng dẫn công cụ diễn ra sau phần chào mừng và tham quan. Giờ của mỗi hoạt động vẫn có thể ghi là chưa rõ.

C8 kiểm cả quan hệ giữa các sự kiện. Ghi chú nêu phần hướng dẫn công cụ sau chào mừng và tham quan. Ghi chú ghi giờ nhận laptop riêng. Ở đối chứng lượt 3, chấm tự động bỏ sót câu “Sau đó” đặt ngay dưới mục nhận laptop. Điểm đã được đối chiếu từ câu trả lời, còn điểm tự động được giữ riêng.

## Snapshot

- SHA-256 của cases là `eedc7a4df8285936fd672310c78367a9faca9509f223467c54afd6724c03446a` và notes là `ec3d694e55fec1843a67d676c49b32add808c7d8c5da424f4bb8fd22e7d81941`.
- `writing-for-readers` 0.1.4 có SHA-256 `81e6d9f57a891718914b232d98b8e07781cf63da37e386e132721455d9cb03ad`.
- `writing-for-readers` 0.1.5 có SHA-256 `13cfa86cd0586ae280a52e9585248a6cdeb15be7ae690b6635f143973d27e304`.
