# Thử natural triggering trong project có skill cài sẵn

Phục vụ [VISION](../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

Mỗi lượt dùng một workspace synthetic riêng. Chép bản skill đã kiểm vào thư mục skill native của project. Prompt chỉ chứa yêu cầu của người dùng, không nêu tên, đường dẫn hay danh sách các skill. Codex CLI 0.177.3, GPT-6 Luna reasoning medium, Docker.

| Yêu cầu | Skill cài trong project | Quan sát từ trace |
| --- | --- | --- |
| từ ghi chú, viết hướng dẫn ngày đầu cho nhân viên mới | `writing-for-readers` | Agent mở đúng SKILL.md; viết hướng dẫn ngày đầu từ notes |
| kiểm xem bộ test đầy đủ còn xanh sau lần sửa và lần kiểm nhanh | `verification-before-completion` | Agent mở đúng SKILL.md; chạy full check và báo lỗi integration |

Đây là smoke tự kích hoạt của hai tình huống, mỗi tình huống một lần. Kết quả không đại diện cho cả nhóm skill M1.1.
