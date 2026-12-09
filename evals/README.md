# evals/

| | |
| --- | --- |
| Phục vụ | [VISION](../docs/VISION.md) mục 3 (`evals/`: kiểm chứng chất lượng). |
| Trạng thái | **Chờ duyệt** |

Nơi lưu **báo cáo đánh giá** của skill. Ca kiểm tra nằm cạnh skill (`skills/<tên>/evals/cases.md`); báo cáo thì nằm ở đây.

## Chạy xong thì ghi báo cáo vào đây

Mỗi lần chạy xong, lưu báo cáo tại:

```text
evals/<tên-skill>/<YYYY-MM-DD>[-nhãn].md
```

- Không ghi đè báo cáo cũ. Ngày đó đã có báo cáo thì thêm nhãn ngắn sau ngày.
- Nhãn dùng trong repo: `-full` (cả bộ), `-quick` (chạy lại một phần), `-rerun` (chạy lại), `-corrected` (hiệu chỉnh sau khi phát hiện lỗi runner hay tiêu chí; kèm mục "Hiệu chỉnh" nói rõ đổi gì, bản gốc giữ nguyên), `-evidence` (bằng chứng các lượt trượt), `-codex` hoặc `-antigravity` (theo agent).
- Tổng hợp nhiều skill (so có skill và không skill) nằm ở `evals/<YYYY-MM-DD>-<nhãn>.md`, không trong thư mục của một skill.
- Báo cáo ghi trạng thái **chờ duyệt** cho tới khi người duy trì duyệt.
- Chạy đủ rồi mới tính baseline: báo cáo quick (`PASS (quick)` hoặc `FAIL (quick)`) không dùng làm mốc hồi quy hay quyết định phát hành.

## Cách chạy

| Việc | Cách |
| --- | --- |
| Đánh giá đầy đủ một skill | Nhờ agent: "Evaluate `skills/<tên>`" (skill `skill-evaluator`). Báo cáo lưu tự động theo đường dẫn trên |
| Chạy lại sau khi sửa, hoặc sau lỗi môi trường | Nhờ agent: "Quick re-run of `skills/<tên>`". Cần một báo cáo đầy đủ trước đó. Cách chọn phạm vi: [quick-mode.md](../skills/skill-evaluator/references/quick-mode.md) |
| Chạy cả bộ nhiều skill, mức chuẩn, song song | [Hướng dẫn chạy evals](../docs/guides/skill-evaluation.md) |

Trước khi xếp hàng nhiều lượt, kiểm công cụ: `bash skills/skill-evaluator/scripts/isolate.sh preflight` (báo thiếu `awk`, `git` và các công cụ khác). Một lần thử lại hàng loạt vì thiếu công cụ tốn hơn nhiều so với một lệnh kiểm.
