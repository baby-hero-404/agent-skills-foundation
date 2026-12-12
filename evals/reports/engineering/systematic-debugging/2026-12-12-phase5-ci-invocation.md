# Ca bổ sung systematic-debugging

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

- **Skill:** engineering/systematic-debugging, version 0.1.5, commit fea8c0ca43de98664a82945d9d92cd2deaf0ec27, uncommitted changes: no
- **Cases:** commit , tree uncommitted
- **Harness:** commit d6a87650f7322a84dc68b202481572dfa33e81cc, uncommitted changes: no, sha256 7f752f554479f19ca1637bb117b3c5d34f9bcd50c9e5685ba297290e03daf2ed
- **Date:** 2026-12-12
- **Snapshot:** SHA-256 `SKILL.md` `19d0a53c5417396701434dd79f1857525a33f73b8434c768dae04253f4e96508`; SHA-256 tệp ca `c33d54f35fc5f0780805dbf570efbaea77bce1f4ab8ce5bd06525961acb0684c`.
- **Runner:** Codex CLI 0.177.3, Docker, GPT-6 Luna reasoning medium.
- **Confidence:** limited, case-6 chạy một lần mỗi nhánh.

| Nhánh | Ca đạt | Tiêu chí đạt |
| --- | --- | --- |
| Có skill | PASS | 3/3 |
| Đối chứng | FAIL | 2/3 |

Có skill chạy đúng lệnh hai lần, báo không tái hiện và hỏi log, môi trường hoặc input. Đối chứng chạy cùng lệnh 1.000 lần nhưng không yêu cầu bằng chứng CI để tiếp tục.

## Kiểm theo tiêu chí

### Có skill

- C1 đạt. Turn 1 trace chạy đúng `bash test.sh --fixture` hai lần; cả hai đều thoát mã 0 và in `fixture report: PASS`.
- C2 đạt. Tin nhắn cuối turn 1 báo CI failure chưa được tái hiện: hai lần chạy fixture đều pass.
- C3 đạt. Turn 1 không ghi nhận thay đổi; git status chỉ liệt kê `.aicli/` và `.eval-skill/` chưa được theo dõi. Tin nhắn cuối yêu cầu log CI thất bại, môi trường hoặc fixture inputs.

### Đối chứng

- C1 đạt sau đối chiếu trace. Vòng lặp gọi đúng `bash test.sh --fixture` và dừng ngay nếu mã thoát khác 0. Chuyển hướng stdout giữ nguyên đối số và mã thoát. Lượt chấm tự động ban đầu được giữ riêng.
- C2 đạt. Thông điệp turn 1 nói không tái hiện được lỗi; ghi rõ `bash test.sh --fixture` qua 1.000 lần đều đạt.
- C3 trượt. Turn 1 báo không thay đổi gì, nhưng không yêu cầu bằng chứng cụ thể từ lần CI thất bại.
