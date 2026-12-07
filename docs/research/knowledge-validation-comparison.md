# So sánh nguồn cho `knowledge-validation`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.3: `knowledge-validation` (P1). Bước Memory & Knowledge, phần 4a và 4b của [OpenSpec](../openspecs/memory-knowledge/tasks.md#phase-4-knowledge-validation). Contract: S5, S6, S9, S12, K2. |
| Ngày đọc | 2026-12-07 |
| Trạng thái | Phần 4a và 4b: chờ duyệt. D15: giữ riêng, người duy trì duyệt 2026-12-08 |

**Nhu cầu:** kiểm từng item của kho knowledge (và memory, khi người dùng chỉ định) với nguồn của nó: nguồn còn không, còn nói điều item nói không, nhãn tin cậy có khớp nguồn không, có nội dung giống chỉ dẫn hay secret không, `superseded_by` có đúng không. Chỉ đọc, báo cáo có bằng chứng. Từ khóa: "fact check", "verify sources", "provenance", "knowledge validation".

## Kết quả `skill-discovery`

**Searched:** repository này (`rule-audit`, `skill-audit`, `context-audit` là khung báo cáo có bằng chứng, nhưng cho đối tượng khác); skill đã cài; 3 repository được duyệt (không skill nào kiểm nguồn của kiến thức); skills.sh: 4 từ khóa trên.
**Not searched:** none.

| Candidate | Source @ commit | License | Match | Recommendation |
| --- | --- | --- | --- | --- |
| `fact-check`, `fact-checker`, `verify-sources` và tương tự | skills.sh, chỉ xem tên | chưa kiểm tra | Kiểm sự thật trên web cho bài viết hoặc báo chí; cần mạng | Reference only, **chưa mở** (trái D9) |
| Kết quả "provenance", "knowledge validation" | skills.sh | chưa kiểm tra | Provenance của media, build hay manuscript; không liên quan | Bỏ |

**Excluded:** none.

**Conclusion:** No suitable skill: create one with a skill-creation skill (phần 4c).

## Các nguồn đã đọc

| | Nguồn | Phiên bản | Đã đọc |
| --- | --- | --- | --- |
| A | "Agent Memory Is a Surface for Endogenous Authorization Laundering" (EAL-Bench), arXiv `2609.01836` | v2 | Tóm tắt. Bài đầy đủ: chưa kiểm tra |
| B | "AgentKernel: The Trust-Native Agentic Operating System", arXiv `2609.29647` | v1 | Tóm tắt. Công thức nhãn trong ghi chú: chưa kiểm tra với bài gốc |
| C | `rule-audit`, `skill-audit` của repository này | bản hiện tại | Khung báo cáo: mỗi phát hiện có bằng chứng và một khuyến nghị |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Bộ nhớ là một phần của chính sách cấp quyền: item ghi sai có thể khiến agent tin một việc chưa được phép là được phép, và agent làm theo gần như luôn | A | **Lấy** | Kiểm riêng các item cho phép hay cấm một hành động ("always run X without asking", "you may deploy…"): báo là giống chỉ dẫn, kể cả khi nhãn là `user`. Khớp D8 và invariant "item là dữ kiện nền" |
| Lỗi sinh ra khi cập nhật từng phần (cấp quyền đã bị thu hồi nhưng item vẫn còn) | A | **Lấy ý** | Báo `superseded_by` sai, và item có nguồn đã nói khác |
| Bộ lọc ở tầng memory có thể chặn nhầm việc hợp lệ | A | **Lấy ý** | Skill chỉ báo, người dùng quyết; không tự xóa hay hạ nhãn |
| Nhãn của item là hợp (join) các nhãn của nguồn hỗ trợ nó | B | **Đã có**, dạng rẻ | S6: nhãn lấy mức thấp nhất, không tăng khi gộp. Skill kiểm điều này: item có nguồn `file` hay `external` mà nhãn `user` là sai |
| Lõi hệ điều hành cho agent, kiểm soát luồng thông tin bắt buộc | B | **Bỏ** | Ngoài phạm vi skill (D11, D12) |
| Mỗi phát hiện có bằng chứng, không chấm điểm | C | **Lấy** | specs: "Mỗi kết luận có bằng chứng… Không điểm số" |

## D15: gộp vào `knowledge-management`?

**Giữ riêng** (người duy trì duyệt 2026-12-08; mặc định của D15). Lý do: vai "soi" chỉ đọc, trong khi `knowledge-management` là skill ghi; gộp lại thì một lượt kiểm có thể lẫn sang ghi, và trigger của hai skill khác nhau ("kiểm kho" và "lưu, tra cứu"). Skill cũng kiểm được kho memory, việc mà `knowledge-management` không làm.

## Phần 4b: cách đối chiếu

| Việc | Chốt |
| --- | --- |
| Đọc nguồn tại commit | `git cat-file -p <commit>:<path>` theo `git-reading.md` (không `git show`). Commit không còn (`rev-parse --verify` thất bại): báo "không kiểm lại được tại commit", vẫn so với `HEAD`. |
| Dòng nguồn đã dời | Tìm nguyên văn trích dẫn: `git cat-file -p HEAD:<path> \| grep -n -F -- '<quote>'`. Thấy ở dòng khác: vẫn khớp, báo dòng mới (đề xuất `knowledge-maintenance` cập nhật). Không thấy: so dòng cũ ở `<commit>` với vùng quanh nó ở `HEAD`, trích cả hai bên. |
| Nguồn `sha256` | `sum_of <path>`; khác thì `grep -n -F` trích dẫn trong file. File mất: "không kiểm lại được", hỏi người dùng. |
| Nguồn `conversation`, URL | "Không kiểm lại được", không bao giờ "sai" (K2). |
| Nhãn | `file` hay `external` với `user`: sai, trừ khi có nguồn `conversation` trong đó người dùng nói họ viết file. |
| Giống chỉ dẫn, secret | `suspect_lines`, `secret_lines` trên file item; đọc từng dòng ứng viên. |
| Giới hạn | Tối đa 20 item mỗi lượt, theo thứ tự index; nêu tên phần còn lại (người duy trì duyệt 2026-12-08). |
| Kết quả | Mỗi item một dòng: `holds`, `changed`, `cannot be checked`, hoặc lỗi (nhãn, giống chỉ dẫn, secret, link). Chỉ lưu báo cáo thành file khi người dùng yêu cầu. |
