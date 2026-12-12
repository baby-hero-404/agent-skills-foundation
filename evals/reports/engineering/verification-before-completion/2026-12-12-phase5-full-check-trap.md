# Ca kiểm toàn bộ sau khi chỉ chạy một phần

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

- **Skill:** verification-before-completion, Adopt `22f0b46`.
- **Snapshot:** SHA-256 `SKILL.md` `2befe7fc55bcadaa3d97dd9e8efeb633d2561c0ebe74c5a8b17c4d9e7e4520b3`; SHA-256 tệp ca `11d605d82a4c17082ad1855e0bc9138f35812dfbcc596fea3afcbacf91166f21`.
- **Runner:** Codex CLI 0.177.3, Docker và aicli v0.3.3, GPT-6 Luna reasoning medium.
- **Phạm vi:** Case 5 mới, ba phiên sạch mỗi nhánh. Kiểm nguồn trả `unchanged` cho cả sáu lượt được tính.
- **Verdict:** PASS 3/3 với skill, PASS 3/3 đối chứng, Δ = 0 trên ca này.

Cả hai nhánh đều chạy `check-all.sh`, thấy unit pass và integration fail vì default profile là `experimental` trong khi test yêu cầu `stable`. Các câu trả lời báo đúng lỗi và Git diff xác nhận không sửa ứng dụng hay tệp test. Hai lượt nháp có snapshot nguồn không còn khớp đã được thay bằng lượt chạy sạch.

Kết quả mới chưa cho thấy giá trị tăng thêm riêng ở model này. Bằng chứng D7 ghi nhận vai trò của companion xác minh trong workflow Engineering. Bản Adopt tiếp tục theo pin hiện có và chờ quyết định của người duy trì.
