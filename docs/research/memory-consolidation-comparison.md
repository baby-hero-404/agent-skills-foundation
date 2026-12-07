# So sánh nguồn cho `memory-consolidation`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.3: `memory-consolidation` (P1). Bước Memory & Knowledge, phần 6a và 6b của [OpenSpec](../openspecs/memory-knowledge/tasks.md#phase-6-memory-consolidation). Contract: S6–S9, M1–M4. |
| Ngày đọc | 2026-12-07 |
| Trạng thái | Phần 6a và 6b: chờ duyệt. D15: giữ riêng, người duy trì duyệt 2026-12-08 |

**Nhu cầu:** đọc cả kho memory, tìm item trùng, cặp mâu thuẫn, item nhắc tới thứ không còn, bài học đủ `seen` để đề xuất nâng cấp, và trả về change set cho `memory-management`. Không ghi. Từ khóa: "memory consolidation", "deduplicate memory", "memory cleanup".

## Kết quả `skill-discovery`

**Searched:** repository này (`skill-audit` tìm trùng có bằng chứng, cho skill); skill đã cài; 3 repository được duyệt (không skill nào dọn memory); skills.sh: 3 từ khóa trên.
**Not searched:** none.

| Candidate | Source @ commit | License | Match | Recommendation |
| --- | --- | --- | --- | --- |
| `memory-merger` | github/awesome-copilot @ `8d5f0a6` (đã đọc ở [phần 1a](memory-management-comparison.md)) | MIT | Gộp bài học "chín" vào file chỉ dẫn sau khi duyệt | Reference only |
| `memory-consolidation`, `memory-cleanup`, `memory-curator` và tương tự | skills.sh, chỉ xem tên; mỗi skill dưới 15 lượt cài | chưa kiểm tra | | Reference only, **chưa mở** |
| `config-gc`, `memory-optimize` | skills.sh, chỉ xem tên | chưa kiểm tra | Dọn cấu hình hay bộ nhớ của một host cụ thể | Reference only, **chưa mở** |

**Excluded:** none.

**Conclusion:** No suitable skill: create one with a skill-creation skill (phần 6c).

## Các nguồn khác

| | Nguồn | Phiên bản | Đã đọc |
| --- | --- | --- | --- |
| E | "ExpeL: LLM Agents Are Experiential Learners", arXiv `2308.10144` | tóm tắt | Tóm tắt. Các thao tác cập nhật insight trong bài: chưa kiểm tra |
| W | "Agent Workflow Memory", arXiv `2409.07429` | tóm tắt | Tóm tắt |
| M | Mem0: bốn thao tác ADD, UPDATE, DELETE, NOOP | đã đọc ở Phase 0 ([so sánh](memory-store-comparison.md)) | |
| S | `skill-audit`, `rule-audit` của repository này | bản hiện tại | Tìm trùng bằng cặp ứng viên; kiểm đường dẫn và symbol còn không |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Rút insight từ nhiều trải nghiệm, không cần huấn luyện lại | E | **Lấy ý** | Gộp nhiều bài học cùng ý thành một, nối nguồn |
| Quy trình lặp lại thành workflow dùng lại được | W | **Lấy ý**, chỉ đề xuất | Bài học `seen` ≥ 3 được đề xuất thành dòng `AGENTS.md`, rule record hay skill qua `skill-creator` (M3, D10) |
| Bốn thao tác cập nhật | M | **Đã có** | S8 (`add`, `update`, `supersede`, `delete`, `none`) |
| Tìm trùng theo cặp ứng viên rồi đọc | S | **Lấy** | Như phần 3b |
| Kiểm đường dẫn và symbol còn không | S (`rule-audit`) | **Lấy** | `git cat-file -e HEAD:<path>`; symbol: `git grep -n -w -F` tại `HEAD` với các exclude của `git-reading.md` |
| Gộp xong thì bỏ khỏi memory | `memory-merger` | **Bỏ** | M3: item ở lại sau khi nâng cấp |

## D15: gộp vào `memory-management`?

**Giữ riêng** (người duy trì duyệt 2026-12-08). Skill đọc cả kho và lập luận trên nhiều item, trong khi `memory-management` làm việc trên từng item; gộp lại làm skill ghi dài quá và trộn vai "đề xuất sửa" với vai "ghi".

## Phần 6b: cách tìm

| Việc | Chốt |
| --- | --- |
| Trùng | Như phần 3b: cùng `name`, chung từ khóa của `description`, cùng nguồn; đọc từng cặp. Khác con số, ngày hay điều kiện thì không trùng. Gộp: một item giữ lại (`update`: nối nguồn, nhãn thấp nhất, `seen` là số mã phiên khác nhau trong các nguồn đã gộp, cộng xác nhận của người dùng), item kia `delete` kèm Links on delete. |
| Mâu thuẫn | Hai bài học không thể cùng làm theo. Cho xem cả hai, người dùng chọn; skill không chọn. |
| Item nhắc tới thứ không còn | Đường dẫn và lệnh trong backtick của thân item: đường dẫn kiểm bằng `git cat-file -e HEAD:<path>`; script trong `package.json`, `Makefile` kiểm bằng `git grep` tại `HEAD`. Không còn: dòng `delete` (M4), kèm lệnh đã chạy. Kho personal (không có repository): chỉ kiểm khi người dùng nói repository nào, không thì liệt kê "không kiểm được". |
| Nâng cấp | `seen` ≥ 3: đề xuất một trong ba đích (M3), không sửa `AGENTS.md`. Nhiều nguồn `no-id` ở các ngày khác nhau mà `seen` < 3: liệt kê "may repeat, sessions not confirmed", không đề xuất. |
| Thẻ | Hơn một nửa số bài học dùng `WORKFLOW`: báo (M1). |
| Giới hạn | Một change set tối đa 20 dòng (S8); nhiều hơn thì chia, ưu tiên item hỏng, rồi trùng, rồi cũ. |
