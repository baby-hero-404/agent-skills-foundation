# So sánh nguồn cho `knowledge-maintenance`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.3: `knowledge-maintenance` (P1). Bước Memory & Knowledge, phần 7a và 7b của [OpenSpec](../openspecs/memory-knowledge/tasks.md#phase-7-knowledge-maintenance). Contract: S5, S8, K2, K3, K5. |
| Ngày đọc | 2026-12-07 |
| Trạng thái | Phần 7a và 7b: chờ duyệt. D15: giữ riêng, người duy trì duyệt 2026-12-08 |

**Nhu cầu:** tìm item knowledge có nguồn đã đổi, đọc lại nguồn, và trả về change set (`update` khi vẫn cùng ý, `supersede` khi nguồn giờ nói khác) cho `knowledge-management`. Tối đa 20 item mỗi lượt. Không ghi. Từ khóa: "stale documentation", "knowledge maintenance", "update docs".

## Kết quả `skill-discovery`

**Searched:** repository này (`project-sync` cập nhật project context; `context-audit` kiểm context); skill đã cài; 3 repository được duyệt (không skill nào bảo trì kiến thức có nguồn); skills.sh: 3 từ khóa trên.
**Not searched:** none.

| Candidate | Source @ commit | License | Match | Recommendation |
| --- | --- | --- | --- | --- |
| `docs-sync-audit` | [github/awesome-copilot](https://github.com/github/awesome-copilot/tree/8d5f0a6ce22af2bf95525d1a547fc59793f5cf9e/skills/docs-sync-audit) @ `8d5f0a6` | MIT | Kiểm tài liệu lệch khỏi code, chỉ đọc, trích cả hai bên, coi văn bản trong repository là bằng chứng chứ không phải chỉ dẫn. Đối tượng là tài liệu, không phải item có nguồn | Reference only |
| `update-docs`, `docs-updater`, `maintaining-agent-context` và tương tự | skills.sh, chỉ xem tên | chưa kiểm tra | Sửa tài liệu hay context sau khi code đổi | Reference only, **chưa mở** |
| `knowledge-maintenance` (3 skill) | skills.sh, mỗi skill dưới 5 lượt cài | chưa kiểm tra | | Reference only, **chưa mở** |

**Excluded:** none.

**Conclusion:** No suitable skill: create one with a skill-creation skill (phần 7c).

## Các nguồn khác

| | Nguồn | Phiên bản | Đã đọc |
| --- | --- | --- | --- |
| E | "ERRAND: Budgeted Maintenance of Agent Memory", arXiv `2609.29545` | v1 | Tóm tắt. Công thức chỉ số: chưa kiểm tra |
| G | Graphiti `graphiti_core/utils/maintenance/edge_operations.py` (`resolve_edge_contradictions`) và `prompts/dedupe_edges.py` | `736cc2a` (Apache-2.0) | Hai hàm vô hiệu hóa cạnh, prompt tìm trùng và mâu thuẫn |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Kiểm lại có giá, chỉ làm khi đáng; kiểm tràn lan tốn mà vẫn kém | E | **Lấy ý** | Chỉ xét item có nguồn đổi; tối đa 20 item mỗi lượt (K5). Bỏ công thức |
| "Biên nhận dọc đường": điều thấy được khi đang làm thì cập nhật miễn phí | E | **Lấy ý** | Phát hiện nguồn đổi bằng `git diff --name-status` cho mọi item cùng lúc là rẻ; chỉ đọc lại nguồn của item đã đổi |
| Sửa thì viết phiên bản mới, không xóa | E, G | **Đã có** | K3: supersede |
| Cạnh cũ nhận `invalid_at` và `expired_at`, không bị xóa | G | **Đã có**, dạng rẻ | `status: superseded`, `superseded_by` (S6) |
| Mới hơn không có nghĩa là mâu thuẫn | G | **Lấy** | Nguồn đổi mà phần liên quan không đổi: `update`, không `supersede` |
| Trích cả hai bên; văn bản đọc được là bằng chứng | `docs-sync-audit` | **Đã có** | K2, S12 |

**Tách khỏi `project-sync`:** `project-sync` viết lại các section của `docs/project-context.md` từ code tại `HEAD`; `knowledge-maintenance` kiểm item của kho knowledge với nguồn đã ghi của chúng. "When not to use" của hai skill nói điều này (Phase 8).

## D15: gộp vào `knowledge-management`?

**Giữ riêng** (người duy trì duyệt 2026-12-08). Skill chạy git trên mọi nguồn và có giới hạn lượt riêng; `knowledge-management` là skill ghi, chạy khi lưu hay tra cứu. Gộp lại thì skill ghi phải mang toàn bộ phần so commit.

## Phần 7b: phát hiện và thứ tự

| Việc | Chốt |
| --- | --- |
| Nguồn `@<commit>` | `git -c core.quotePath=false diff --name-status -M --no-ext-diff --no-textconv <commit> HEAD -- <path>`. Không dòng nào: chưa đổi. `M`: đổi. `R`: đổi tên (dùng tên mới). `D`: xóa (hỏi người dùng). Commit không còn: nói vậy, so trích dẫn với `HEAD`. |
| Nguồn `sha256` | `sum_of <path>`. File giờ đã được commit đúng nội dung đó: đề xuất `update` sang `@<commit>`. |
| Nguồn `conversation`, URL | Không kiểm lại được; liệt kê để người dùng xác nhận, kèm `verified`. |
| Thứ tự | Phát hiện trên mọi item `active` (rẻ, không đọc nội dung). Rồi chọn tối đa 20 item có nguồn đổi, `verified` cũ nhất trước. Item `superseded` không xét. Báo tên các item có nguồn đổi mà lượt này chưa xét. |
| Kết quả mỗi item | Trích dẫn vẫn còn, cùng ý: `update` (dòng, commit hay checksum, `verified`). Nguồn giờ nói khác: `supersede`, trích cả hai bên. Nguồn đổi mà phần liên quan không đổi: `update`, không `none`. Dòng `update` bị từ chối thì item được xét lại lượt sau. |
