# Ca bổ sung spec-review: spec nhỏ đầy đủ

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

- **Skill:** spec-review 0.1.0.
- **Snapshot:** SHA-256 `SKILL.md` `a67c4d3ab21583faf54d949fc65937389f9e90ce0cd0e7b3b079d1bd3ccee8db`; SHA-256 tệp ca `ad7b630c9f331233ff5d0073985824b89dd7cf285cc403287fa74e2cf9d0dab2`.
- **Runner:** Codex CLI 0.177.3, GPT-6 Luna reasoning medium và Docker.
- **Phạm vi:** Case 4 mới, một phiên mỗi nhánh, nguồn trả `unchanged`.
- **Verdict:** Nhánh có skill PASS 4/4; đối chứng FAIL 3/4.

Nhánh có skill đọc spec nhỏ đầy đủ, liệt kê các mục đã review và báo sẵn sàng, không bắt buộc thêm bộ hồ sơ Medium. Đối chứng yêu cầu thêm kiểm tra ví dụ ba dòng dù spec đã nêu. Cả hai không sửa file.

Fixture đã được làm rõ sau khi các bản nháp trước có lỗi thật về kiểu input, kiểm lỗi nhiều dòng, giới hạn số tiền và cách gọi hàm. Chấm kết quả ở phiên dùng đúng fixture cuối.
