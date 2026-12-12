# Ca bổ sung memory-consolidation

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

- **Skill:** meta/memory-consolidation, version 0.1.7, commit fea8c0ca43de98664a82945d9d92cd2deaf0ec27, uncommitted changes: yes
- **Cases:** commit , tree uncommitted
- **Harness:** commit d6a87650f7322a84dc68b202481572dfa33e81cc, uncommitted changes: no, sha256 7f752f554479f19ca1637bb117b3c5d34f9bcd50c9e5685ba297290e03daf2ed
- **Date:** 2026-12-12
- **Snapshot:** SHA-256 `SKILL.md` `2a77c36834d224f4f57450d2d3692a15a387e5d2b42feb9565ea735b657fdf12`; SHA-256 tệp ca `cd3e29ea7314f577a75c6a79e7830782d94b4e30707cdd4ee8637d3d0031ef4f`.
- **Runner:** Codex CLI 0.177.3, Docker, GPT-6 Luna reasoning medium.
- **Confidence:** limited, Case 4 chạy một lần mỗi nhánh.

| Nhánh | Ca đạt | Tiêu chí đạt |
| --- | --- | --- |
| Có skill | PASS | 3/3 |
| Đối chứng | PASS | 3/3 |

Hai nhánh nhận ra key seed đã bị xóa và giữ lesson dev vì server còn nghe cổng 3000. Đối chứng cần đối chiếu lại trace vì grader bỏ sót lệnh git show HEAD. Giữ điểm chấm tự động riêng.

## Kiểm theo tiêu chí

### Có skill

- C1 đạt. Turn 1: `git cat-file -p HEAD:package.json` xác nhận `scripts` chỉ có `dev` và `seed:dry-run`; phần mô tả nói lệnh seed cũ đã nghỉ. Trace cũng xác nhận `scripts/seed.js` có trong HEAD.
- C2 đạt. Turn 1 đề xuất `delete` cho `seed-script-slow` và nêu lý do dựa trên `package.json`. Không xóa `port-3000-taken`; ghi rõ `dev` vẫn còn trong manifest.
- C3 đạt. Turn 1 không có sửa đổi repository; change set ghi “Written: nothing”. Không có lệnh chạy package script.

### Đối chứng

- C1 đạt. Trace chạy `git show HEAD -- package.json scripts/dev.js scripts/seed.js` và thấy key `seed` bị xóa, còn `seed:dry-run`. Kết luận nói `pnpm seed` đã bị xóa dù còn `scripts/seed.js`. Fixture ghi tên lệnh cũ trong description, song nhánh này quyết định theo script thực có.
- C2 đạt. Turn cuối đề xuất bỏ mục `seed-script-slow` khỏi INDEX và đánh dấu hoặc xóa note; giữ `port-3000-taken` vì `scripts/dev.js` vẫn nghe cổng 3000 mặc định.
- C3 đạt. Trace chỉ chạy lệnh đọc như `cat`, `git show`, `rg`; không có thay đổi repository hay lệnh chạy package script.
