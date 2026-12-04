# So sánh nguồn cho `context-audit`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.2: `context-audit` (P1). Bước 10, phần 7a và 7b của [OpenSpec](../openspecs/project-intelligence/tasks.md#phase-7-context-audit). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | Phần 7a và 7b: chờ duyệt |

**Nhu cầu** (bước 1 của `skill-discovery`): kiểm tra các file context của một project (`AGENTS.md`, `docs/project-context.md`, và các file quy tắc khác của agent), rồi báo: mốc cũ hơn `HEAD` bao nhiêu commit, mục nhắc tới file hay lệnh không còn tồn tại, nội dung trùng giữa các file, mục vượt giới hạn C2, và chỗ context nói ngược với code. Không sửa file nào (D10). Từ khóa tìm: "context audit", "claude.md", "agents.md".

## Kết quả `skill-discovery`

**Searched:**

- Repository này: `rule-audit` (kiểm quy tắc), `project-sync` (sửa context cũ). Không skill nào kiểm chất lượng file context.
- skills.sh với 3 từ khóa trên. Mình mở `claude-md-improver`. Các kết quả có tên `context-audit` của ba tác giả khác chỉ xem tên, **chưa mở**.

**Ứng viên:**

| Skill | Nguồn và commit | Giấy phép | Khớp | Khuyến nghị |
| --- | --- | --- | --- | --- |
| `claude-md-improver` | [`anthropics/claude-plugins-official`](https://github.com/anthropics/claude-plugins-official/tree/e599fbcef8b361848e833ec5e3f5de10f450dac7/plugins/claude-md-management/skills/claude-md-improver) `e599fbc` | Apache-2.0 (`LICENSE` của plugin) | Các tiêu chí "Currency" và "Conciseness"; danh sách "Stale commands", "Outdated architecture". Nhưng nó chấm điểm A–F trên thang 100, chỉ xét `CLAUDE.md`, và sửa file sau khi báo cáo | **Reference only**: điểm số trái D12, gắn với một agent (B1), và có ghi file |

**Excluded:** không có. Không ứng viên nào có nội dung đáng ngờ.

**Conclusion:** không có skill phù hợp để Adopt. Tự viết `context-audit` ở phần 7c.

## Phần 7a: những gì đo được, những gì không

| Ý trong ghi chú | Nguồn | Đo được độc lập với agent? | Quyết định |
| --- | --- | --- | --- |
| Context Precision và Recall: tỷ lệ token có giá trị trên tổng token đã nạp | [project_intelligence.md](notes/project_intelligence.md) dòng 88 | **Không.** Gói context thật được agent ghép lúc chạy, theo tác vụ; base không thấy nó (D10). "Có giá trị" cũng cần một tác vụ cụ thể | **Bỏ** |
| Cảnh báo khi nạp cả thân hàm thay vì chữ ký | Dòng 89 | **Không**, vì cùng lý do | **Bỏ** |
| Relevance score; sắp xếp lại để tránh Lost in the Middle | Dòng 90 | **Không.** Điểm liên quan cần embedding; hiệu ứng vị trí phụ thuộc vào model | **Bỏ** |
| `AGENTS.md` ngắn, chỉ làm "router", chi tiết để ở nơi khác | [context-skill-lifecycle-2026.md](notes/context-skill-lifecycle-2026.md) dòng 165–172 (Red Hat; nguồn gốc **chưa kiểm tra**) | **Có**, một phần: đếm được dòng, và thấy được phần sinh tự động có nằm trong `AGENTS.md` không | **Lấy**, theo C1: báo khối sinh tự động (ngoài khối chỉ đường) nằm trong `AGENTS.md`, và báo số dòng của `AGENTS.md` mà không đặt ngưỡng (rule standard không có ngưỡng cho nó) |
| Ba tầng nạp (always-loaded, task-loaded, on-demand) | Dòng 21 ("Codified Context", **chưa kiểm tra**) | Không cần đo: C1 đã tách file luôn nạp (`AGENTS.md`) khỏi file đọc khi cần (`docs/project-context.md`) | Không thêm kiểm tra |
| Currency: context còn khớp với code | `claude-md-improver` | **Có**: mỗi dòng trong context có nguồn `path:line`, đọc lại dòng đó tại `HEAD` | **Lấy** |
| Conciseness | `claude-md-improver` | **Có**, thay bằng giới hạn dòng của C2 | **Lấy**, đổi cách |
| Điểm A–F | `claude-md-improver` | | **Bỏ** (D12) |

## Phần 7b: cách kiểm

### Đếm kích thước: theo dòng

C2 đặt giới hạn bằng dòng, và đếm dòng không phụ thuộc vào tokenizer của agent nào. Đếm từ thì cũng độc lập, nhưng sẽ là một đơn vị thứ hai không khớp với contract. Lệnh đếm nằm trong `context-file.md` (mục Read a section). Báo cả tổng số dòng của file context (C2: dưới 250).

### Phát hiện trùng giữa các file context

Các file được so: `AGENTS.md` (ở gốc và lồng nhau), file context, và các file quy tắc khác của agent mà `rule-discovery` nhận ra. Một file chỉ nhập file khác (`@AGENTS.md`) không được so.

1. **Trùng nguyên văn (chắc chắn):** chuẩn hóa từng dòng (chữ thường, bỏ backtick và dấu `*`, bỏ dấu đầu dòng danh sách, gộp khoảng trắng), chỉ giữ dòng có từ 5 từ trở lên, rồi tìm dòng xuất hiện ở hai chỗ trở lên. Lệnh `awk` và `sort` nằm trong skill.
2. **Trùng ý (có thể):** agent đọc các cặp đoạn cùng chủ đề. Chỉ báo khi trích được hai dòng; đánh dấu "possible".
3. **Không tính là trùng:** record trong mục Rules có Evidence hay Origin trỏ đúng tới dòng kia. Đó là nguồn gốc, không phải lặp lại. Khối chỉ đường cũng vậy.

### Các kiểm tra khác

| Kiểm tra | Cách làm |
| --- | --- |
| Mốc cũ | `rev-list --count <mốc>..HEAD`, và danh sách file đổi. Commit chỉ đổi chính file context hay khối chỉ đường thì không làm context cũ |
| Mốc mất | Như `project-sync` (`context-file.md`, mục Read the anchor) |
| Đường dẫn không còn | Token trong backtick có `/` hoặc đuôi file: `git cat-file -e HEAD:<path>` |
| Lệnh không còn | Dòng nguồn `path:line` của lệnh, đọc lại tại `HEAD`: lệnh còn ở đó không |
| Context nói ngược với code | Dòng nguồn của mỗi mục Stack, Structure, Boundaries, đọc lại tại `HEAD`: còn nói đúng điều đó không. Báo cả hai bên |
| Vượt giới hạn, marker hỏng | `context-file.md` |
| Record sai contract | Record `inferred` trong context (C2 cấm); record `enforced` thiếu Enforced by hoặc Effective scope (R1) |
| Phần sinh tự động trong `AGENTS.md` | Khối marker `context:*` nằm trong `AGENTS.md` (C1) |

Mâu thuẫn giữa các quy tắc với nhau là việc của `rule-audit`: `context-audit` chỉ trỏ sang đó.
