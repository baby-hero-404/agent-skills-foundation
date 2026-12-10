# So sánh nguồn cho `skill-composition`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.1: `skill-composition`, "Kết hợp nhiều skill thành workflow" (P2). [OpenSpec](../openspecs/skill-composition/spec.md). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04) |

## Các nguồn đã đọc

| | Nguồn | Commit | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | Đặc tả Agent Skills ([`agentskills/agentskills`](https://github.com/agentskills/agentskills), `docs/`) | `83021e2` | Apache-2.0 | `specification.mdx` dòng 188–198; `skill-creation/best-practices.mdx` dòng 76–84 ("Design coherent units"); tìm "depend", "compose", "other skill" trong toàn bộ `docs/` | Phần còn lại của `best-practices.mdx` |
| B | [`obra/superpowers`](https://github.com/obra/superpowers): `executing-plans`, `subagent-driven-development` | `22f0b46` | MIT | `executing-plans/SKILL.md` dòng 106–128 và mọi dòng có `superpowers:`; các dòng có `superpowers:` trong `subagent-driven-development/SKILL.md` | Phần còn lại của hai skill; script `sdd-workspace` |
| C | Ghi chú `skill_engineering.md` *(đã xóa vì trùng `project_intelligence.md`; bản gốc không còn trong lịch sử git)*, mục 3.6 | | Tài liệu tham khảo | Toàn bộ mục 3.6 | Các nguồn mà ghi chú dẫn: **chưa kiểm tra** |
| D | Ba skill P0 và hai skill P1 của repo này | | | Cách chúng gọi nhau: `skill-creator` gọi `skill-discovery`; `skill-improvement` gọi `skill-evaluator` | |

**Phát hiện chính:** đặc tả (A) **không có cơ chế khai báo phụ thuộc giữa các skill**. Dòng "Be self-contained or clearly document dependencies" chỉ nói về script. Vì vậy, mọi cách ghép skill hiện nay đều viết bằng câu chữ trong `SKILL.md`.

## Lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Skill nên là một đơn vị trọn vẹn để ghép được; chia quá nhỏ thì một việc phải nạp nhiều skill, dễ có chỉ dẫn mâu thuẫn | A | **Lấy** | Workflow chỉ đáng tạo khi các bước là những skill trọn vẹn, và chỉ khi chuỗi đó lặp lại. |
| Gọi skill khác bằng tên trong câu chữ | B, D | **Lấy** | Cách duy nhất chạy được trên mọi agent, vì đặc tả không có cơ chế khác. |
| Tham chiếu mềm: "nếu có một skill làm việc X (ví dụ `tên`), dùng nó; nếu không, làm Y" | D | **Lấy làm mặc định** | Đây là cách các skill P0 và P1 đã gọi nhau (D7 của P0). Workflow vẫn chạy được khi thiếu một skill không bắt buộc. |
| Tham chiếu cứng "REQUIRED SUB-SKILL" | B | **Lấy, có điều kiện** | Chỉ dùng khi workflow không thể chạy nếu thiếu skill đó. Khi ấy workflow phải kiểm tra skill có sẵn trước khi bắt đầu, và dừng kèm thông báo rõ nếu thiếu. |
| Truyền trạng thái qua file dùng chung (ledger), không qua lịch sử hội thoại | B; C ("context isolation") | **Lấy** | B nêu lý do: trí nhớ hội thoại mất khi ngữ cảnh bị nén. Mỗi bước phải ghi rõ nó tạo ra gì (file hoặc mục) và bước sau đọc gì. |
| Truyền dữ liệu giữa các bước bằng JSON Schema | C | **Bỏ** | Workflow ở đây là câu chữ; một đường dẫn file và một định dạng ngắn là đủ. |
| Dựng đồ thị DAG động; phép giao quyền giữa các skill | C | **Bỏ** | Không có runtime nào chạy DAG, và đặc tả không có mô hình quyền. Over-engineering. |
| Khi một bước hỏng, tự gọi skill thay thế hoặc gọi `skill-creator` ngay lúc chạy | C | **Bỏ** | Tạo hay cài skill lúc chạy là thay đổi không được duyệt. Mỗi bước chỉ được: dùng phương án dự phòng đã ghi sẵn, hoặc dừng và báo. |
| Không chép nội dung của skill thành phần vào workflow | D (B2) | **Lấy** | Chép thì có hai bản của cùng một chỉ dẫn, và chúng sẽ lệch nhau. |
| Kiểm tra trùng và mâu thuẫn giữa các skill thành phần trước khi ghép | D (`skill-audit`) | **Lấy** | Ghép hai skill mâu thuẫn thì workflow mâu thuẫn ngay từ đầu. |

## Công cụ

Không cần script. Kiểm tra skill thành phần có tồn tại không, và chạy `skills-ref validate`, đều làm bằng lệnh có sẵn.

> **Cập nhật 2026-12-08:** nếu không có `skills-ref`, [SKILL.md](../../skills/skill-composition/SKILL.md) (Step 6) yêu cầu báo đúng câu "not yet validated: `skills-ref` is not available", không chỉ nói là không tìm thấy công cụ. Việc kiểm các skill được nêu tên có tồn tại không vẫn làm như bình thường.

## Tệp hiện có (2026-12-08)

```text
skills/skill-composition/
├── SKILL.md
├── assets/workflow.template.md   # mẫu SKILL.md cho workflow
└── evals/
    ├── cases.md                  # các ca kiểm tra
    └── files/                    # fixture cho case-3, case-4
```
