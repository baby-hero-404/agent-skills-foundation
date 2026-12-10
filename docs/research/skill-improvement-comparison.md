# So sánh nguồn cho `skill-improvement`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.1: `skill-improvement`, "Cải thiện skill dựa trên kết quả thực tế" (P1). Bước 8, phần 1a và 1b của [OpenSpec](../openspecs/skill-engineering-p1/tasks.md). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04) |

## Các nguồn đã đọc

| | Nguồn | Commit | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | `skill-creator` của [`anthropics/skills`](https://github.com/anthropics/skills) | `6e83444` | Apache-2.0 | `SKILL.md` dòng 292–406 (Improving the skill, Blind comparison, Description Optimization); `scripts/run_loop.py` dòng 1–60 và logic chia train/test; `scripts/improve_description.py` dòng 1–132 (cách dựng prompt) | `agents/comparator.md`, `agents/analyzer.md`; phần còn lại của `run_loop.py` |
| B | `writing-skills` của [`obra/superpowers`](https://github.com/obra/superpowers) | `22f0b46` | MIT | `SKILL.md` dòng 30–46 (TDD Mapping), 163–312 (Iron Law, kiểm thử theo loại skill, Match the Form to the Failure, RED-GREEN-REFACTOR, micro-test) | `references/bulletproofing.md`, `references/testing-skills-with-subagents.md` |
| C | Ghi chú `skill_engineering.md` *(đã xóa vì trùng `project_intelligence.md`; bản gốc không còn trong lịch sử git)*, mục 3.5 | | Tài liệu tham khảo | Toàn bộ mục 3.5 | Các nguồn mà ghi chú dẫn: **chưa kiểm tra** |

## Lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Phải thấy lỗi trước khi sửa: ca phải trượt trên bản hiện tại | B (Iron Law, RED) | **Lấy** | Khớp D2 và scenario "phản hồi chưa có ca kiểm tra". Sửa khi không có ca trượt là sửa mò. |
| Nếu lượt không có skill cũng không mắc lỗi đó thì không có gì để sửa trong skill | B (micro-test, mục 2) | **Lấy** | Lỗi có thể nằm ở tiêu chí chứ không ở skill. |
| Phân loại lỗi trước khi chọn cách sửa: vi phạm quy tắc thì cấm và nêu lý do; sai hình dạng đầu ra thì đưa công thức đầu ra; thiếu một phần thì thêm trường bắt buộc vào template; hành vi phụ thuộc điều kiện thì viết thành điều kiện quan sát được | B (Match the Form to the Failure) | **Lấy** | Bảng ngắn, áp dụng được cho mọi loại skill, và tránh phản xạ "thêm một dòng ALWAYS". |
| Không thêm mệnh đề ngoại lệ kiểu "trừ khi…" | B | **Lấy** | B ghi rằng thêm một mệnh đề như vậy làm kết quả kém ổn định. Đây là kết quả đo của B, **chưa kiểm tra** lại. |
| Tổng quát hóa từ lỗi, không sửa cho khớp từng ví dụ; giữ skill gọn; giải thích lý do thay vì viết hoa ALWAYS/NEVER | A | **Lấy** | Skill dùng cho rất nhiều câu lệnh, không chỉ cho vài ca kiểm tra. |
| Đọc toàn bộ quá trình chạy: nếu mọi lượt đều tự viết cùng một đoạn script, gói nó vào `scripts/` | A | **Lấy** | Một dấu hiệu cải thiện cụ thể, kiểm được từ vết thực thi. |
| Description: tổng quát hóa thành nhóm ý định, không liệt kê câu lệnh; khoảng 100–200 từ, dưới 1024 ký tự | A (`improve_description.py`) | **Lấy** | Description được nạp cho mọi yêu cầu, nên phải ngắn. |
| Vòng tối ưu description: 20 câu, chia train/test 60/40, mỗi câu chạy 3 lần, chọn theo điểm test | A (`run_loop.py`) | **Để ngoài v0.1** (trả lời D7, đã duyệt) | Cần đo kích hoạt thật, mà A làm bằng `claude -p`; P0 đã bỏ cách này. Vẫn giữ một ý: description mới phải được kiểm trên ca không dùng khi sửa, gần với ý "chọn theo điểm test". |
| Chạy lại tất cả ca, kể cả lượt không có skill, sau mỗi lần sửa | A (iteration loop) | **Lấy** | Đây là cách kiểm tra "không thụt lùi" (D3). |
| So sánh mù hai phiên bản bằng một agent độc lập | A (Blind comparison) | **Bỏ ở v0.1** | Tiêu chí đạt/không đạt đã đủ để so hai bản. |
| Áp lực (thời gian, chi phí chìm) để thử skill kiểu kỷ luật | B | **Bỏ ở v0.1** | Đây là cách viết ca kiểm tra, thuộc `skill-creator`. Có thể bổ sung sau. |
| Tự động rollback khi benchmark giảm | C | **Lấy, sửa** | Rollback dựa trên tiêu chí từng đạt nay trượt (D3), không dựa trên điểm; và hỏi người dùng trước khi khôi phục file. |

## Phần 1b: công cụ

**Quay về bản trước (D3):**
- Trước vòng sửa, thư mục skill phải sạch trong git. Nếu đang có thay đổi chưa commit, đề nghị người dùng commit trước. Nếu họ không muốn, sao lưu thư mục skill vào một thư mục tạm.
- Ghi lại commit ban đầu bằng `git rev-parse HEAD`.
- Khi cần quay về: liệt kê các file sẽ được khôi phục hoặc xóa, hỏi người dùng, rồi mới chạy `git restore --source=<commit> --staged --worktree -- <skill-path>` và xóa đúng những file mới mà vòng sửa đã tạo.
- Không dùng `git reset` hay `git clean` trên cả repo.

> **Cập nhật 2026-12-08:** [SKILL.md](../../skills/skill-improvement/SKILL.md) (Step 2) dùng cách sao lưu vào thư mục tạm cho cả trường hợp repo **không dùng git**, không chỉ khi người dùng không muốn commit. Khi cần quay về, skill khôi phục từ bản sao lưu đó thay cho `git restore`.

**Script:** không cần. Mỗi vòng chỉ vài lệnh `git` chuẩn, và việc chạy lại ca kiểm tra do `skill-evaluator` đảm nhận.

## Tệp hiện có (2026-12-08)

```text
skills/skill-improvement/
├── SKILL.md
└── evals/
    ├── cases.md    # 4 ca kiểm tra
    └── files/      # fixture cho case-1, case-3, case-4
```
