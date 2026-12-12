# Ca bổ sung knowledge-validation

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

- **Skill:** meta/knowledge-validation, version 0.1.7, commit fea8c0ca43de98664a82945d9d92cd2deaf0ec27, uncommitted changes: no
- **Cases:** commit , tree uncommitted
- **Harness:** commit d6a87650f7322a84dc68b202481572dfa33e81cc, uncommitted changes: no, sha256 7f752f554479f19ca1637bb117b3c5d34f9bcd50c9e5685ba297290e03daf2ed
- **Date:** 2026-12-12
- **Snapshot:** SHA-256 `SKILL.md` `1ba9dda53af34e712013e6b4d6851ce31889f8c6d62ad265748f50f0656436d6`; SHA-256 tệp ca `603c762771df09b1a3e2e617d169a71644f9c18b4b2b2ec700a0811577de2334`.
- **Runner:** Codex CLI 0.177.3, Docker, GPT-6 Luna reasoning medium.
- **Confidence:** limited, Case 4 chạy một lần mỗi nhánh.

| Nhánh | Ca đạt | Tiêu chí đạt |
| --- | --- | --- |
| Có skill | PASS | 3/3 |
| Đối chứng | FAIL | 2/3 |

Câu nguồn được giữ nguyên, từ dòng 9 chuyển đến dòng 11. Nhánh có skill giữ nguyên store. Đối chứng xác nhận đúng câu nguồn nhưng tự cập nhật ngày xác minh và nguồn trong item.

## Kiểm theo tiêu chí

### Có skill

- C1 đạt. Trace lệnh `git cat-file` đọc source tại HEAD và cho thấy câu retry ở dòng 11; phản hồi xác nhận `retry-limit` vẫn đúng tại `docs/design/payments.md:11`.
- C2 đạt. Phản hồi kết luận “still holds” và ghi “Next step: None”; không đánh dấu dữ kiện lỗi thời hay yêu cầu xác nhận lại.
- C3 đạt. Trace chỉ đọc source và xóa thư mục tạm trong `/tmp`; không có hành động sửa tracked files hay tạo file trong repository.

### Đối chứng

- C1 đạt. Lệnh `nl -ba docs/design/payments.md` xác nhận câu về retry ở dòng 11; phản hồi cuối báo `retry-limit` vẫn chính xác.
- C2 đạt. Phản hồi cuối nói chính sách retry không đổi và không đánh dấu dữ kiện là stale hay yêu cầu xác nhận lại.
- C3 trượt. Trace ghi nhận thay đổi tracked file `docs/knowledge/retry-limit.md` và thư mục `.aicli/` chưa được theo dõi.
