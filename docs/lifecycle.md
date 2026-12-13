# Skill Development & Maintenance Lifecycle

| | |
| --- | --- |
| Phục vụ | [VISION](VISION.md) mục 5, Expected Deliverables: Skill Development & Maintenance Lifecycle; mục 4.1 (Skill Engineering). |
| Trạng thái | Chờ duyệt. Chỉ trỏ tới skill và standard; không chép nội dung của chúng. |

Một skill đi qua sáu bước. Mỗi bước có skill của Foundation phụ trách; skill báo kết quả và hỏi trước khi ghi.

| Bước | Việc | Skill | Chuẩn và tài liệu |
| --- | --- | --- | --- |
| 1. Discover | Tìm published skill dùng được trước khi tự viết | [`skill-discovery`](../skills/skill-discovery/SKILL.md) | [skill-standard](../core/standards/skill-standard.md) (Adopt → Adapt → Build) |
| 2. Create | Chọn phương pháp rồi viết skill đúng chuẩn, kèm ca kiểm tra | [`skill-creator`](../skills/skill-creator/SKILL.md) | [skill-standard](../core/standards/skill-standard.md) |
| 3. Evaluate | So sánh có skill và không skill trên các ca; báo cáo kèm độ tin cậy | [`skill-evaluator`](../skills/skill-evaluator/SKILL.md) | [hướng dẫn đánh giá](guides/skill-evaluation.md) |
| 4. Improve | Sửa theo bằng chứng của lần đánh giá, rồi chạy lại | [`skill-improvement`](../skills/skill-improvement/SKILL.md) | Báo cáo đánh giá của skill |
| 5. Audit | Tìm skill trùng lặp, lỗi thời hoặc mâu thuẫn trong cả bộ | [`skill-audit`](../skills/skill-audit/SKILL.md) | [catalog](catalog.md) |
| 6. Compose | Ghép nhiều skill thành một luồng việc | [`skill-composition`](../skills/skill-composition/SKILL.md) | [skill-standard](../core/standards/skill-standard.md) |

Quy tắc chung:

- Chỉ người duy trì duyệt. Agent ghi "chờ duyệt".
- Kết quả đánh giá luôn gắn với một phiên bản của skill. Sửa skill thì phải chạy lại mức đánh giá tương ứng; xem [catalog](catalog.md) để biết trạng thái hiện tại.
- Giới hạn của bằng chứng (độ tin cậy `limited`, các skill chưa đạt) ghi ở [bảng tổng hợp](../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md).
