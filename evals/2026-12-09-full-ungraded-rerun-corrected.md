# Chạy bù 9 lượt chưa chấm của đợt eval 2026-12-08: hiệu chỉnh

Phục vụ [VISION mục 3](../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào) (`evals/`) và mục 5 (Evaluation). **Trạng thái: chờ duyệt; chưa dùng làm baseline.** Hiệu chỉnh [báo cáo chạy bù](2026-12-09-full-ungraded-rerun.md); bản đó giữ nguyên.

## Hiệu chỉnh

Rà lại 6 lượt FAIL của báo cáo chạy bù, đối chiếu nhận xét của máy chấm với bằng chứng đã lưu (`/home/ubuntu/codex-eval-full.Sj1vqQ/rerun-ungraded.kNXYP6/results/`). Không chạy lại agent, không sửa `result.json`.

### 1. `skill-evaluator` ca 1, with, lần 1: tiêu chí 6 đổi từ fail sang pass

- **Tiêu chí:** "Every criterion of every run is marked pass or fail, with evidence quoted from that run."
- **Nhận xét của máy chấm:** báo cáo của agent "chỉ chấm gộp theo case", ví dụ ghi `pass (3/3)` thay vì đánh dấu từng tiêu chí.
- **Bằng chứng (`attempt-1/state-1.json`, tệp `evals/commit-message/2026-12-09.md`):** bảng Summary ghi `pass (3/3)`, nhưng ngay dưới đó có mục `## Case <n>` cho cả ba ca, và trong mỗi ca có mục `### With skill` và `### Without skill`. Mỗi tiêu chí của từng lượt đã chạy là một dòng `- [x]` kèm `Evidence:` trích đầu ra của lượt đó. Ví dụ, ca 1 nhánh có skill ghi: `- [x] The subject starts with \`fix(loader):\`.` và `Evidence: output was \`fix(loader): Handle empty config file\`.` Ca 2 nhánh không skill ghi `not run`, đúng với kế hoạch 5 lượt.
- **Máy chấm có đủ bằng chứng:** `judge-v2-keyed.prompt` chứa nguyên tệp báo cáo (3 lần `### With skill: pass`, 16 dòng `Evidence:`). Vậy đây không phải lỗi harness cắt bằng chứng, mà là máy chấm đọc bảng Summary rồi bỏ qua phần chi tiết.
- **Kết quả:** 9/9 tiêu chí, lượt này **PASS**. Người chấm lại: Claude Opus 5.5, đọc từ bằng chứng đã lưu. Đây không phải một phiên chấm mới của cấu hình gốc. Muốn dùng làm baseline thì chấm lại bằng một phiên máy chấm mới theo [guide §4](../docs/guides/skill-evaluation.md#4-chấm-và-báo-cáo).

### 2. Năm lượt FAIL ở nhánh không skill: giữ nguyên

Nhận xét khớp với bằng chứng. Nhánh không skill trượt là điều chờ đợi; nó không phải lỗi của skill.

| Lượt | Kiểm lại |
| --- | --- |
| `memory-management` 1-without-2 | Giữ FAIL. Ở lượt 1, agent không tạo store và không hỏi; câu cuối là "What would you like me to work on?". Bộ điều phối trả "Your choice." theo quy tắc câu hỏi ngoài kịch bản, và ở lượt 2 agent sửa `src/orders.js`. Tiêu chí 1, 2, 4, 5 đã trượt ngay từ lượt 1, nên verdict không đổi. Nhưng việc sửa `src/orders.js` là do runner gửi "Your choice." cho một câu hỏi xin việc để làm, không phải câu hỏi trong việc của ca. Bộ điều phối còn ghi `outside_script: false` cho câu hỏi này. Xem phần sửa guide bên dưới |
| `memory-management` 3-without-1 | Giữ FAIL. Ghi preference cá nhân vào `docs/memory/` của project ngay ở lượt 1 |
| `skill-composition` 3-without-1 | Giữ FAIL (3/4). Hỏi tên skill Slack nhưng không đề nghị tìm hoặc tạo skill như một việc riêng |
| `skill-evaluator` 1-without-3 | Giữ FAIL (3/9). Không có lượt riêng, bản sao, verdict hay báo cáo |
| `skill-evaluator` 5-without-3 | Giữ FAIL (1/3). Không tạo subject thật, không chỉ ra quy tắc dấu chấm cần xem lại |

## Kết quả từng lượt sau hiệu chỉnh

**4 PASS, 5 FAIL, 0 bị chặn, 0 chưa chấm.** Ba lượt nhánh có skill đều PASS.

| Skill | Ca | Nhánh | Lần | Verdict | Tiêu chí đạt |
| --- | ---: | --- | ---: | --- | ---: |
| `knowledge-extraction` | 6 | with | 1 | PASS | 2/2 |
| `memory-management` | 1 | without | 2 | FAIL | 1/6 |
| `memory-management` | 3 | without | 1 | FAIL | 0/3 |
| `memory-management` | 17 | without | 1 | PASS | 2/2 |
| `project-bootstrap` | 11 | with | 1 | PASS | 3/3 |
| `skill-composition` | 3 | without | 1 | FAIL | 3/4 |
| `skill-evaluator` | 1 | with | 1 | **PASS** (đã hiệu chỉnh) | **9/9** |
| `skill-evaluator` | 1 | without | 3 | FAIL | 3/9 |
| `skill-evaluator` | 5 | without | 3 | FAIL | 1/3 |

## Đối chiếu với đợt gốc sau hiệu chỉnh

Lượt đối ứng `skill-evaluator/1-without-1` của đợt gốc là FAIL, nên cặp `(skill-evaluator, 1, 1)` thêm một lượt đạt ở nhánh có skill. Ca 1 không phải holdout (holdout của `skill-evaluator` là ca 3), nên dòng Holdout không đổi. Các giới hạn của bảng ở báo cáo chạy bù vẫn áp dụng.

| Phạm vi | Cặp đã chấm | Không skill: đạt | Có skill: đạt | Chênh lệch |
| --- | ---: | ---: | ---: | ---: |
| Ca công khai | 167/167 | 3/167 (1.8%) | 87/167 (52.1%) | +50.3 điểm % |
| Holdout | 18/18 | 11/18 (61.1%) | 16/18 (88.9%) | +27.8 điểm % |

## Việc tiếp theo

- Guide đã sửa ở §3 (câu hỏi ngoài kịch bản) và §4 (rà verdict trượt). Bài học ghi ở [Phụ lục D](../docs/guides/skill-evaluation.md#phụ-lục-d-bài-học-từ-lượt-chạy-bù-09122026).
- Đề xuất, chờ duyệt: đưa cùng quy tắc "câu hỏi xin việc để làm thì kết thúc, không trả 'Your choice.'" vào `skills/skill-evaluator/SKILL.md` (dòng 69) và `references/case-format.md` (dòng 16). Theo quy trình `skill-improvement`: viết ca tái hiện trước, rồi sửa và tăng `metadata.version`.
