# Bằng chứng thử nghiệm: Ghim, cập nhật và rollback published skill

| | |
| --- | --- |
| Phục vụ | [published-skills/proposal.md](../openspecs/published-skills/proposal.md) (D2, D3, Success Criteria); [ROADMAP](../ROADMAP.md) chặng F; [VISION](../VISION.md) mục 5 (Success Criteria 3). |
| Ngày thử | 2026-12-09 |
| Trạng thái | **Chờ duyệt** |

## 1. Thiết kế bảng `pins` và kiểm tra tự động

- Mỗi pack có tệp `packs/<pack>/pins.md` chứa bảng Markdown 5 cột: `skill`, `repo`, `commit` (40 ký tự SHA), `license`, và `sha256` (hash của toàn bộ thư mục skill đã Adopt).
- Kiểm tra tự động bằng [scripts/check-pins.sh](../../scripts/check-pins.sh) (theo chuẩn B7, có bộ test [scripts/check-pins.test.sh](../../tests/scripts/check-pins.test.sh)), được gọi trong `make verify` và `make verify-fast` qua target `pins`. Script từ chối symlink/tệp bất thường, hỗ trợ tên tệp có khoảng trắng và báo lỗi ngay nếu lệnh băm thất bại.
- Mục đích: ngăn việc sửa tay lên thư mục skill Adopt gốc và đảm bảo mọi skill ghi trong `pins.md` đều có commit, giấy phép và checksum khớp trên đĩa.
- Cài đặt sang project đích qua adapter: `bash adapters/adapter.sh install --agent <id> --source packs/<pack> --root <repo> --yes`. Đã thử cài `packs/starter` (nay là `packs/engineering`) vào project git tạm trên `codex`: `check` báo `OK`, `uninstall` gỡ sạch.

## 2. Nhật ký thử thật: `verification-before-completion` (`obra/superpowers`)

| Bước | Commit upstream | `sha256` thư mục skill | Rà soát diff / an toàn (D3) | Kết quả `make verify` | Kiểm tra hành vi (`cases.md`) |
| --- | --- | --- | --- | --- | --- |
| 1. Adopt mốc cũ | `9d8630d5d933d93b2958d6a0cd9e759d4df1539b` | `51820474f488c30cd9996cc5ee67d9c686f2e57c332f886cbf8470f7350ff516` | Chỉ có `SKILL.md` (139 dòng), không có `scripts/`, giấy phép MIT | **PASS** (`24 skills valid`, `10 groups`, `1 pinned skills ok`, toàn bộ test đạt) | Chưa chạy trên mốc lịch sử `9d8630d` (chỉ kiểm tĩnh trong đợt thử quay lui) |
| 2. Cập nhật lên mốc mới | `22f0b463e7a5e579904dd6211a520321035526f7` | `2e5c5f8225aa6e3e8ab5ce8ebff5d6f3e365c14e94dda01d6394a5b53979f960` | Đọc `git diff`: xóa 19 dòng phần thuyết phục ("Why This Matters", "The Bottom Line"), không thêm script hay chỉ dẫn đáng ngờ | **PASS** (`24 skills valid`, `10 groups`, `1 pinned skills ok`, toàn bộ test đạt) | **PASS** *(confidence `limited`)* tại [2026-12-09.md](../../evals/reports/engineering/verification-before-completion/2026-12-09.md): 4/4 ca đạt (8/8 tiêu chí đối chứng, 2/2 near-miss) |
| 3. Rollback về mốc cũ | `9d8630d5d933d93b2958d6a0cd9e759d4df1539b` | `51820474f488c30cd9996cc5ee67d9c686f2e57c332f886cbf8470f7350ff516` | Khôi phục nguyên thư mục và dòng `pins.md` của mốc cũ | **PASS** (`24 skills valid`, `10 groups`, `1 pinned skills ok`, toàn bộ test đạt) | Chưa chạy trên mốc lịch sử `9d8630d` |

Sau khi xác nhận rollback xanh, `packs/engineering/verification-before-completion/` được đặt lại về commit `22f0b463e7a5e579904dd6211a520321035526f7` (bản mới nhất đã duyệt từ [replacement-matrix.md](replacement-matrix.md)), xóa bản clone tạm, chạy kiểm chứng hành vi 4 ca tại [2026-12-09.md](../../evals/reports/engineering/verification-before-completion/2026-12-09.md) và chạy lại `make verify`. Với các lần cập nhật upstream thật sau này (D3), bắt buộc phải chạy lại `cases.md` trên bản mới trước khi chốt, và rollback về commit cũ nếu có ca trượt.