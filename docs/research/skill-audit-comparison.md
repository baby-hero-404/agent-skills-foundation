# So sánh nguồn cho `skill-audit`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.1: `skill-audit`, "Phát hiện skill trùng lặp, lỗi thời" (P1). Bước 8, phần 2a và 2b của [OpenSpec](../openspecs/skill-engineering-p1/tasks.md). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04) |

## Các nguồn đã đọc

| | Nguồn | Commit | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | `scripts/trigger_test.py` của `prompt_base` | `e00a031` (bản clone trên máy) | Của người duy trì | Dòng 8–50: tách từ khóa sau "Triggers on:", báo từ khóa dùng chung giữa các skill | Phần precision/recall đã đọc ở P0 |
| B | [`vercel-labs/skills`](https://github.com/vercel-labs/skills): `skills check`, `--rename`, lock file | `48b26c6` | MIT | `docs/commands.md` dòng 118–147, 196–210; `README.md` mục Lock File Content Hash | `src/commands/update/*.ts` |
| C | Ghi chú `skill_engineering.md` *(đã xóa vì trùng `project_intelligence.md`; bản gốc không còn trong lịch sử git)*, mục 3.4 | | Tài liệu tham khảo | Toàn bộ mục 3.4 | Các nguồn mà ghi chú dẫn: **chưa kiểm tra** |

## Lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Báo từ khóa kích hoạt dùng chung giữa các skill | A | **Lấy, sửa** | Đối chiếu bằng câu lệnh trong ca kiểm tra (D5) thay cho từ khóa. Agent chọn skill theo nghĩa của description, và nhiều description không có dòng "Triggers on:". Từ khóa dùng chung chỉ là gợi ý ban đầu. |
| Hai nguồn có thể có skill cùng tên; cài skill thứ hai sẽ ghi đè skill thứ nhất | B (`--rename`) | **Lấy** | Kiểm được ngay: hai thư mục có cùng `name`. |
| So commit đã cài với upstream, và in link so sánh hai commit | B (`skills check`) | **Lấy** | Đây là dấu hiệu "chậm hơn upstream" trong D6, kèm bằng chứng người dùng mở xem được. |
| Phát hiện file đã cài khác với bản gốc bằng hash | B (`computedHash`) | **Để sau** | Cần lock file, thuộc adapters. v0.1 chỉ so commit. |
| Ngưỡng giống nhau trên 85% theo khoảng cách ngữ nghĩa | C | **Bỏ** | Không có nguồn, và cần embedding (Non-goal). |
| Kiểm tra quyền bằng chứng chỉ AIC; ma trận xung đột dependency | C | **Bỏ** | Over-engineering với một thư viện skill dạng Markdown. Nội dung đáng ngờ đã được `skill-discovery` kiểm tra lúc tìm. |
| Đưa skill ít được gọi vào danh sách xem xét loại bỏ | C | **Bỏ ở v0.1** | Cần log của từng agent (D6). |
| Tự gắn nhãn DEPRECATED hoặc cô lập skill | C | **Bỏ** | Trái D4: audit chỉ đọc. |

## Phần 2b: công cụ

**Kiểm tra upstream:** dùng `git ls-remote <repo-url> HEAD` để lấy commit mới nhất mà không cần clone, rồi so với commit trong `metadata.origin`. Nếu khác nhau, in link `https://github.com/<owner>/<repo>/compare/<cũ>...<mới>`.

Giới hạn: cách này không biết thư mục skill có thực sự thay đổi không, chỉ biết repo đã có commit mới. Muốn chắc thì phải clone, việc này để người dùng quyết định.

**Kiểm tra cục bộ:**

| Kiểm tra | Cách làm |
| --- | --- |
| Frontmatter | `skills-ref validate`, nếu có |
| Link trong skill | Mở từng link tương đối |
| Ngày sửa skill gần nhất | `git log -1 --format=%cs -- <skill-path>` |
| Ngày báo cáo đánh giá gần nhất | Tên file trong `evals/<skill-name>/` |

> **Cập nhật 2026-12-08:** Step 4 của [SKILL.md](../../skills/skill-audit/SKILL.md) khác bảng trên ở các điểm sau:
>
> - **Đánh giá cũ:** so **phiên bản** mà báo cáo đã đánh giá với `metadata.version` hiện tại. Khác phiên bản là cũ, kể cả khi cùng ngày. Chỉ dùng ngày khi báo cáo không ghi phiên bản. Hai dòng "ngày sửa" và "ngày báo cáo" ở trên không còn là cách chính. So theo ngày bỏ sót trường hợp skill được sửa ngay trong ngày đã đánh giá (ca 4 trong [cases.md](../../evals/cases/meta/skill-audit/cases.md)).
> - **Kích thước:** thêm dấu hiệu "description hoặc body vượt ngân sách" (skill-standard A3), kiểm bằng `size.sh` (xem ghi chú về script bên dưới).
> - **Ca kiểm tra:** thêm dấu hiệu "không có ca kiểm tra", kiểm bằng việc `evals/cases.md` có tồn tại không.

**Script:** không cần ở v0.1. Số skill trong một thư viện thường đủ nhỏ để agent tự làm. Xem lại khi thư viện lên tới hàng trăm skill.

> **Cập nhật 2026-12-08:** skill hiện có [`scripts/size.sh`](../../skills/skill-audit/scripts/size.sh), kèm test [`evals/size.test.sh`](../../tests/skills/skill-audit/size.test.sh). Script đo kích thước của từng skill theo ngân sách progressive disclosure (skill-standard A3). [SKILL.md](../../skills/skill-audit/SKILL.md) dùng nó ở bước kiểm kích thước, và [docs/guides/skill-evaluation.md](../guides/skill-evaluation.md) dùng nó khi chỉ đổi `description`. Script được thêm ở commit `55e59b0`. Chưa thấy ghi nhận duyệt trong OpenSpec: **chờ duyệt**.

**Báo cáo:** chỉ hiển thị cho người dùng. Chỉ lưu thành file khi người dùng yêu cầu, để audit vẫn là việc chỉ đọc.

## Tệp hiện có (2026-12-08)

```text
skills/skill-audit/
├── SKILL.md
├── scripts/size.sh        # đo kích thước theo ngân sách A3 (chờ duyệt)
└── evals/
    ├── cases.md           # 4 ca kiểm tra
    └── size.test.sh       # test cho size.sh
```
