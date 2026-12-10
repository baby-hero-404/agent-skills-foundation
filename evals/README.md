# evals/

| | |
| --- | --- |
| Phục vụ | [VISION](../docs/VISION.md) mục 3 (`evals/`: kiểm chứng chất lượng). |
| Trạng thái | **Chờ duyệt** |

Nơi lưu **ca đánh giá**, **ca xuyên suốt** và **báo cáo đánh giá** của skill. Thư mục skill chỉ chứa phần người dùng cài; toàn bộ phần kiểm chứng chất lượng nằm ở đây:

```text
evals/
├── README.md
├── cases/<namespace>/<tên-skill>/cases.md        # kèm files/case-<N>/
├── workflows/<tên-workflow>/cases.md             # kèm files/
└── reports/
    ├── <namespace>/<tên-skill>/<YYYY-MM-DD>[-nhãn].md
    ├── workflows/<tên-workflow>/<YYYY-MM-DD>[-nhãn].md
    └── comparisons/                              # tổng hợp nhiều skill (chỉ tạo khi có báo cáo)
```

- Thư mục ca và thư mục báo cáo của mỗi skill do `bash skills/skill-evaluator/scripts/isolate.sh paths <thư mục skill>` in ra (`paths --workflow <tên>` cho ca xuyên suốt). Script đó là nơi duy nhất định nghĩa chúng ([AGENTS.md](../AGENTS.md) quy tắc 9); tài liệu này không chép lại đường dẫn.
- **Lưu ý lịch sử (E18):** các báo cáo PASS giữ lại tại thư mục báo cáo ghi version cũ của skill và chỉ mang tính tham chiếu lịch sử, không phải mốc cho `quick` hay nội dung skill hiện tại. Báo cáo mới dùng đầu báo cáo snapshot (ID skill, commit và mã cây của thư mục ca, commit harness, agent/model, ngày) theo [Skill Standard B4](../core/standards/skill-standard.md#b4-test-case-format).

## Chạy xong thì ghi báo cáo vào đây

Mỗi lần chạy xong, lưu báo cáo tại đường dẫn do `bash scripts/skill-evaluation/report-header.sh --skill-path <thư mục skill>` in ra (`report path:`), cùng đầu báo cáo của nó. Script đọc trạng thái đã khóa lúc `session-start.sh`; ngoài một đợt thì thêm `--now` (đầu báo cáo sẽ không gắn với đợt nào). Không gõ tay đường dẫn.

- Không ghi đè báo cáo cũ. Ngày đó đã có báo cáo thì thêm nhãn ngắn sau ngày.
- Nhãn dùng trong repo: `-full` (cả bộ), `-quick` (chạy lại một phần), `-rerun` (chạy lại), `-corrected` (hiệu chỉnh sau khi phát hiện lỗi runner hay tiêu chí; kèm mục "Hiệu chỉnh" nói rõ đổi gì, bản gốc giữ nguyên), `-evidence` (bằng chứng các lượt trượt), `-codex` hoặc `-antigravity` (theo agent).
- Tổng hợp nhiều skill (so có skill và không skill) nằm riêng trong thư mục `comparisons` cạnh các thư mục báo cáo của từng skill (tên dành riêng), không trong thư mục của một skill.
- Báo cáo ghi trạng thái **chờ duyệt** cho tới khi người duy trì duyệt.
- Chạy đủ rồi mới tính baseline: báo cáo quick (`PASS (quick)` hoặc `FAIL (quick)`) không dùng làm mốc hồi quy hay quyết định phát hành.

## Cách chạy

| Việc | Cách |
| --- | --- |
| Đánh giá đầy đủ một skill | Nhờ agent: "Evaluate `skills/<tên>`" (skill `skill-evaluator`). Báo cáo lưu tự động theo đường dẫn trên |
| Chạy lại sau khi sửa, hoặc sau lỗi môi trường | Nhờ agent: "Quick re-run of `skills/<tên>`". Cần một báo cáo đầy đủ trước đó có đủ đầu báo cáo snapshot. Cách chọn phạm vi: [quick-mode.md](../skills/skill-evaluator/references/quick-mode.md) |
| Chạy cả bộ nhiều skill, mức chuẩn, song song | [Hướng dẫn chạy evals](../docs/guides/skill-evaluation.md) |

Trước khi xếp hàng nhiều lượt, kiểm công cụ: `bash skills/skill-evaluator/scripts/isolate.sh preflight` (báo thiếu `awk`, `git` và các công cụ khác). Một lần thử lại hàng loạt vì thiếu công cụ tốn hơn nhiều so với một lệnh kiểm.
