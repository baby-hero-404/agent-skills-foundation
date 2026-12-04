# So sánh nguồn cho `rule-audit`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.2: `rule-audit` (P1). Bước 10, phần 5a và 5b của [OpenSpec](../openspecs/project-intelligence/tasks.md#phase-5-rule-audit). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | Phần 5a và 5b: chờ duyệt |

**Nhu cầu** (bước 1 của `skill-discovery`): kiểm tra tập quy tắc của một project (trong file quy tắc của agent, tài liệu đóng góp, và mục Rules của project context), rồi báo các cặp mâu thuẫn, quy tắc trùng, glob mồ côi và quy tắc nhắc tới đường dẫn hoặc symbol không còn tồn tại, mỗi vấn đề kèm bằng chứng và một đề xuất. Không sửa file nào. Từ khóa tìm: "rules audit", "context audit", "project rules".

## Kết quả `skill-discovery`

**Searched:**

- Repository này: `skill-audit` (cách làm dùng lại, D11), `rule-discovery` (nguồn của rule record).
- skills.sh với 3 từ khóa trên. Các kết quả audit `CLAUDE.md` (`context-audit` của vài tác giả) chỉ xem tên, **chưa mở**; chúng gần `context-audit` hơn và được xét ở [phần 7a](context-audit-comparison.md). Không kết quả nào kiểm glob mồ côi hay symbol đã xóa.

**Ứng viên:** không có.

**Conclusion:** tự viết `rule-audit` ở phần 5c, dùng lại khung của `skill-audit`.

## Các nguồn đã đọc

| | Nguồn | Đã đọc |
| --- | --- | --- |
| A | [`skills/skill-audit/SKILL.md`](../../skills/skill-audit/SKILL.md) bản 0.1.3, và [so sánh của nó](skill-audit-comparison.md) | Toàn bộ |
| B | [Ghi chú project_intelligence.md](notes/project_intelligence.md), mục `rule-audit` | Dòng 68–70: Pairwise Comparison Engine, Orphaned Rule, Stale Rule |
| C | [`rule-record.md`](../../skills/rule-discovery/references/rule-record.md) (R1–R6) | Toàn bộ |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Mâu thuẫn: trích hai dòng nguyên văn kèm đường dẫn và số dòng; cùng ý khác chữ không phải mâu thuẫn | A, Step 3 | **Lấy** | D11 |
| Chỉ so các cặp thật sự gặp nhau | A, Step 2–3 | **Lấy**, đổi điều kiện | Với skill, "gặp nhau" là cùng một câu lệnh. Với quy tắc, là **phạm vi chồng nhau**: có ít nhất một file khớp cả hai phạm vi, hoặc một bên là toàn project |
| Mỗi vấn đề một đề xuất, và skill thực hiện nó | A, Step 5 | **Lấy** | Giữ, gộp, sửa, loại bỏ; thêm `project-sync` khi lỗi nằm trong context |
| Chỉ đọc; báo cáo chỉ lưu thành file khi người dùng yêu cầu | A | **Lấy** | Invariant: skill soi không ghi file |
| Tập sạch vẫn liệt kê những gì đã kiểm tra | A, Edge cases | **Lấy** | specs.md, "Tập quy tắc sạch" |
| So từng cặp quy tắc bằng phân tích ngữ nghĩa | B | **Lấy ý**, không engine | Agent đọc từng cặp có phạm vi chồng nhau; không embedding, không ngưỡng phần trăm (D11) |
| Quy tắc mồ côi: glob không khớp file nào | B | **Lấy** | Kiểm được bằng git tại commit (5b) |
| Quy tắc lỗi thời: nhắc tới hàm hay giao diện đã bị xóa | B | **Lấy** | Kiểm được bằng tìm kiếm văn bản (5b) |
| Tự động gộp và loại quy tắc | B | **Bỏ** | Skill chỉ đề xuất |

## Phần 5b: cách kiểm

### Đọc ở đâu

Giống `rule-discovery`: có commit được truyền thì đọc tại commit đó; không có thì đọc working tree và nói rõ. Lệnh nằm trong `git-reading.md` (một bản sao).

### Nguồn quy tắc

- Mục Rules của project context nếu có (các record đã có ID, mức, phạm vi).
- Các file quy tắc và tài liệu đóng góp, nhận ra theo cùng các dạng tên như `rule-discovery`. Mỗi dòng nêu một quy tắc là một quy tắc, kèm phạm vi của file đó.
- Không gọi `rule-discovery` để dựng lại record: audit kiểm những gì đang được viết ra, kể cả khi chúng chưa có trong context.

### Glob mồ côi

Thử trên một repository nhỏ (git 2.43.0): `git ls-tree` từ chối pathspec `:(glob)` ("pathspec magic not supported by this command"). `git grep` tại commit thì nhận:

```bash
git -c core.quotePath=false grep -l --no-textconv -e '' "$sha" -- ':(glob)<glob>'
```

Lệnh in mọi file có ít nhất một dòng, kể cả file nhị phân, nhưng **bỏ sót file rỗng**. Vì vậy khi nó không in gì, liệt kê thư mục đứng trước ký tự đại diện đầu tiên bằng `ls-tree -r --name-only`. Thư mục đó cũng rỗng thì glob chắc chắn mồ côi; còn file thì xem chúng, vì có thể chỉ có file rỗng khớp. Trong working tree, `ls-files` (kèm cờ tắt fsmonitor và hook) nhận `:(glob)` và liệt kê cả file rỗng. Cả hai dòng đã được thêm vào bảng lệnh của `git-reading.md`. Đã thử cả hai trên một repository có `core.fsmonitor`, filter, `textconv` và hook (git 2.43.0): không lệnh nào kích hoạt chúng.

Glob được kiểm: Scope và Effective scope của record, và khóa glob trong frontmatter của file quy tắc.

### Đường dẫn và symbol không còn tồn tại

- **Đường dẫn:** mỗi token trong backtick có `/` hoặc đuôi file, trong câu quy tắc hay trong Evidence. Kiểm bằng `git cat-file -e "$sha:<path>"` (file) hoặc `ls-tree` (thư mục).
- **Symbol:** mỗi token trong backtick có dạng tên trong code (ví dụ `fetchJson()`, `OrderService`). Tìm bằng `git grep -n -w -F -e '<name>' "$sha"`. Không thấy ở đâu, hoặc chỉ thấy trong file quy tắc và tài liệu, thì symbol không còn trong code. Báo kèm lệnh đã chạy và kết quả rỗng.
- **Giới hạn phải ghi trong báo cáo:** tìm kiếm văn bản không thấy tên được tạo lúc chạy, code sinh ra không được commit, và tên đến từ dependency. Một symbol chỉ có trong dependency là kết quả "possible", không phải chắc chắn.
- **Evidence trỏ sai dòng** (record trong context có `file:line` mà dòng đó không còn nói quy tắc): báo là record cũ, đề xuất `project-sync`.

### Trùng

Hai quy tắc nói cùng một điều với phạm vi chồng nhau. Đề xuất gộp: giữ ID của record có mức cao hơn (`enforced` trước `written`), hoặc record cũ hơn khi cùng mức.
