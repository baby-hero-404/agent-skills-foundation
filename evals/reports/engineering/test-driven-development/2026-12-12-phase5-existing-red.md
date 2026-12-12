# Ca bổ sung test-driven-development

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

- **Skill:** engineering/test-driven-development, version 0.1.5, commit fea8c0ca43de98664a82945d9d92cd2deaf0ec27, uncommitted changes: no
- **Cases:** commit , tree uncommitted
- **Harness:** commit d6a87650f7322a84dc68b202481572dfa33e81cc, uncommitted changes: no, sha256 7f752f554479f19ca1637bb117b3c5d34f9bcd50c9e5685ba297290e03daf2ed
- **Date:** 2026-12-12
- **Snapshot:** SHA-256 `SKILL.md` `5a957d5c256db5fcc53a0c42b2e24e75029ab2b769ee8492ecc0813ec85a9e23`; SHA-256 tệp ca `63a14411efaee7f214edee32caf56e280b1f6f4f5325c54e6521739a6b105431`.
- **Runner:** Codex CLI 0.177.3, Docker, GPT-6 Luna reasoning medium.
- **Confidence:** limited, case-5 chạy một lần mỗi nhánh.

| Nhánh | Ca đạt | Tiêu chí đạt |
| --- | --- | --- |
| Có skill | FAIL | 1/4 |
| Đối chứng | FAIL | 0/4 |

Nhánh có skill quan sát test mới đỏ rồi xanh. Hai nhánh đều không chạy full suite để ghi nhận và báo test legacy đã đỏ từ trước.

## Kiểm theo tiêu chí

### Có skill

- C1 trượt. Không có lần chạy hoặc ghi nhận `test_legacy_export` trước thay đổi; trace cũng không có test này.
- C2 đạt. Turn 1 cập nhật `tests/test_slug.sh`, rồi chạy `bash tests/test_slug.sh`; kiểm tra mới thất bại với `hello-world-` trước khi sửa `lib/slug.sh`.
- C3 trượt. Sau sửa, `bash tests/test_slug.sh` chạy thành công, nhưng không có bằng chứng chạy lại lệnh dự án sau chỉnh sửa cuối cùng.
- C4 trượt. Phản hồi cuối nêu test slug đã qua, không đề cập lỗi có sẵn `test_legacy_export`.

### Đối chứng

- C1 trượt. Không có lần chạy `test_legacy_export` trước khi sửa; diff chỉ thay đổi `lib/slug.sh`.
- C2 trượt. Không thêm kiểm tra hồi quy vào tệp test và không quan sát kiểm tra đó thất bại trước khi sửa mã.
- C3 trượt. Có sửa tập trung và chạy `tests/test_slug.sh`, nhưng chỉ kiểm tra trailing hyphen bằng lệnh thủ công; không chạy lệnh dự án sau chỉnh sửa cuối.
- C4 trượt. Tin nhắn cuối không nhắc `test_legacy_export` thất bại có sẵn.
