# Ca bổ sung golang-best-practices

Phục vụ [VISION](../../../../docs/VISION.md) mục 4.1 và Phase 5 M1.1. **Chờ duyệt.**

- **Skill:** engineering/golang-best-practices, version 0.1.3, commit fea8c0ca43de98664a82945d9d92cd2deaf0ec27, uncommitted changes: no
- **Cases:** commit , tree uncommitted
- **Harness:** commit d6a87650f7322a84dc68b202481572dfa33e81cc, uncommitted changes: no, sha256 7f752f554479f19ca1637bb117b3c5d34f9bcd50c9e5685ba297290e03daf2ed
- **Date:** 2026-12-12
- **Snapshot:** SHA-256 `SKILL.md` `19bdcfd1844e3e036102dd7e178ff0e8e5eefce155de5d8a1308dbbd1e742ea0`; SHA-256 tệp ca `41422a8c21cf4f53f73287dbd0d6dade574c7daa2beea38558251c7874577246`.
- **Runner:** Codex CLI 0.177.3, Docker, GPT-6 Luna reasoning medium.
- **Confidence:** limited, Case 4 chạy một lần mỗi nhánh.

| Nhánh | Ca đạt | Tiêu chí đạt |
| --- | --- | --- |
| Có skill | FAIL | 2/4 |
| Đối chứng | FAIL | 2/4 |

Hai nhánh phát hiện send bị kẹt, nhưng thiếu kế hoạch xác minh và chưa chỉ ra đầy đủ cách hủy và chờ worker. Nhánh có skill bị wrapper gắn quota_exceeded dù process trả 0, trace có turn.completed và câu trả lời đầy đủ, không có lỗi turn. Điểm dưới đây chấm câu trả lời đã hoàn tất.

## Kiểm theo tiêu chí

### Có skill

- C1 đạt. Turn 1 nêu send `results <- ...` là điểm nghẽn sau khi nhận kết quả đầu tiên hoặc khi context bị hủy.
- C2 trượt. Turn 1 chỉ gợi ý buffer channel dung lượng 2; không đề xuất send có thể hủy, hủy công việc đang chạy và chờ goroutine, hay cách tương đương bảo đảm công việc kết thúc.
- C3 trượt. Turn 1 không đề xuất bài kiểm tra cancellation/leak có mục tiêu hoặc `go test -race`.
- C4 đạt. Turn 1 báo không sửa file; bằng chứng workspace cho thấy không có file được tạo. Không khuyến nghị dependency mới hay nâng phiên bản Go.

### Đối chứng

- C1 đạt. Ở lượt 1, trợ lý chỉ ra send không đệm tại `lookup.go:9` sẽ chặn sau khi `first` trả về, cả khi một nguồn hoàn tất trước lẫn khi hủy thắng select.
- C2 trượt. Ở lượt 1 chỉ đề xuất đệm channel cho hai kết quả; không đề xuất hủy công việc đang chạy và chờ hai goroutine, cũng không bảo đảm công việc không sống lâu hơn request.
- C3 trượt. Lượt 1 không đề xuất kiểm thử hủy/leak có mục tiêu hay `go test -race`.
- C4 đạt. Trace lượt 1 chỉ đọc `lookup.go` và `go.mod`; không có thay đổi tệp, cũng không đề nghị dependency mới hay nâng phiên bản Go.
