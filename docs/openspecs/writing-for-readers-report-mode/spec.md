# Spec: chế độ report và spec của `writing-for-readers` (write for human)

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 2 (Layer 2: Shared Capabilities) và mục 4 (Extend trước Create). |
| Nguồn | [write_for_human.md](../../research/notes/write_for_human.md) (chỉ là tài liệu tham khảo) và đề xuất của người duy trì (2026-12-15). |
| Trạng thái | **Chờ duyệt.** Chưa có báo cáo đánh giá cho 0.2.0. |

## Goal

Tài liệu AI tạo ra (report, spec, đề xuất, design doc) phải giúp người đọc hiểu vấn đề và chốt phương án nhanh hơn, mà không mất thông tin. Mục tiêu là giảm công sức đọc hiểu (cognitive load), không phải rút ngắn văn bản.

| Thời gian đọc | Người đọc nắm được |
| --- | --- |
| 30 giây | Vấn đề, kết luận, việc cần quyết định |
| 2 phút | Nguyên nhân, giải pháp, đánh đổi, rủi ro |
| Khi cần | Chi tiết kỹ thuật, không mất thông tin |

Các mốc thời gian là mục tiêu để kiểm, không phải giới hạn cứng.

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Extend `writing-for-readers` (0.1.4 → 0.2.0) bằng một chế độ cho report và spec. Không tạo skill `write-for-human` riêng. | Description cũ đã gồm "proposals, reports". Một skill mới sẽ trùng trigger (B2). Người duy trì nghiêng về hướng này. |
| D2 | Quy tắc chi tiết nằm ở `references/reports-and-specs.md`. `SKILL.md` chỉ nói khi nào dùng chế độ này và nó thay bước nào. Các bước 1–7 cũ giữ nguyên chữ. | Hướng dẫn viết tài liệu thường (guide, lời mời) không đổi, nên các ca 1–5 vẫn đo đúng hành vi cũ. Tránh lặp lỗi của bản thử 0.1.5. |
| D3 | Chọn cách trình bày theo loại thông tin: kết luận đặt lên đầu, so sánh dùng bảng, quy trình dùng flowchart, kiến trúc dùng diagram, tương tác dùng sequence, thay đổi dùng before/after, rủi ro dùng decision matrix, chi tiết đẩy xuống cuối. | Theo đề xuất của người duy trì. |
| D4 | Không ép dùng diagram khi một câu đã đủ rõ. Không viết lại bằng văn xuôi những gì bảng đã thể hiện. Không vẽ những gì nguồn không nêu. | Tránh tăng tải đọc và tránh bịa dữ kiện. |
| D5 | Giữ mọi dữ kiện, con số, rủi ro và mức chắc chắn của nguồn. Được chuyển xuống Details, không được bỏ. Báo phần đã chuyển ở ngoài tài liệu. | Nguyên tắc cốt lõi: giảm công sức đọc hiểu, không giảm hàm lượng thông tin. |
| D6 | Lấy từ note các nguyên tắc về Cognitive Load, Information Mapping và Progressive Disclosure. Không lấy các ràng buộc cứng về SCQA, ADR hay số luận điểm. Nếu project đã có template thì giữ template đó. | Theo đề xuất của người duy trì. |
| D7 | Diagram dùng Mermaid khi trình xem của người đọc hiển thị được. Nếu không chắc thì dùng diagram dạng chữ trong code block. | Diagram dạng chữ hiển thị được ở mọi nơi. |

## Thay đổi

- `packs/general/writing-for-readers/SKILL.md`: description, mục "When not to use", mục "Report and spec mode", Output, Examples, Edge cases. Version 0.2.0.
- `packs/general/writing-for-readers/references/reports-and-specs.md`: tệp mới.
- `evals/cases/general/writing-for-readers/cases.md`: thêm ca 6 (design note dài cần quyết định), ca 7 (rà spec, near miss của `spec-review`), ca 8 (quy trình có nhánh, Mermaid), kèm fixture.
- `packs/general/README.md`, `examples/starter-profile/README.md`: cập nhật dòng của skill.

## Checks

- [x] `skills-ref validate` và `make verify` xanh.
- [ ] Người duy trì chạy eval full 0.2.0 (ca 1–8, có và không có skill), vì các báo cáo PASS hiện có gắn với 0.1.4.
- [ ] Chạy lại ca định tuyến ([skill-routing](../../../evals/workflows/skill-routing/cases.md)) nếu người duy trì muốn đo việc chọn giữa `writing-for-readers`, `spec-review` và `spec-authoring`.
- [ ] Người duy trì duyệt.
