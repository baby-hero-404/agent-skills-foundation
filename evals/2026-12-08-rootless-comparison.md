# Kết quả eval hành vi công khai ngày 08/12/2026

Phục vụ [VISION mục 3](../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào) về đánh giá chất lượng. Trạng thái chờ duyệt.
Codex CLI 0.174.0, GPT-6 Luna, reasoning medium, RootlessKit và bubblewrap.
Các lượt có fixture riêng và phiên chấm riêng. Phạm vi là 189 lượt công khai.
Runner ban đầu thiếu `awk`. 90 lượt đã chạy thuộc các cặp bị ảnh hưởng được lưu riêng và đưa vào hàng đợi chạy lại. Bảng dưới đây dùng kết quả của runner đã qua smoke test và các lượt đối chiếu được giữ từ đợt đầu.

| Skill | Phiên bản | Đạt | Trượt | Chưa chấm | Bị chặn | Chờ chạy | Lượt |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `skill-evaluator` | `0.3.2` | 6 | 10 | 0 | 0 | 0 | 16 |
| `skill-creator` | `0.3.7` | 1 | 10 | 0 | 0 | 0 | 11 |
| `skill-discovery` | `0.1.7` | 0 | 2 | 0 | 0 | 0 | 2 |
| `skill-composition` | `0.1.2` | 3 | 9 | 3 | 0 | 0 | 15 |
| `skill-audit` | `0.1.8` | 6 | 9 | 0 | 0 | 0 | 15 |
| `project-bootstrap` | `0.3.2` | 9 | 22 | 0 | 0 | 0 | 31 |
| `context-audit` | `0.3.2` | 5 | 18 | 0 | 0 | 0 | 23 |
| `memory-management` | `0.1.6` | 10 | 49 | 0 | 0 | 0 | 59 |
| `knowledge-maintenance` | `0.1.8` | 6 | 9 | 0 | 0 | 0 | 15 |
| `knowledge-extraction` | `0.1.5` | 1 | 1 | 0 | 0 | 0 | 2 |
| **Tổng** | | 47 | 139 | 3 | 0 | 0 | 189 |

Bảng đếm cả nhánh có skill và nhánh đối chứng. Trace và kết quả riêng nằm trong `behavior-results/`.

## So sánh theo cặp

Mỗi cặp có cùng ca và lần lặp, cả hai nhánh đều đã chấm. Các ca near miss có một nhánh nằm ngoài phép tính này.

| Skill | Cặp đã chấm | Có skill đạt | Đối chứng đạt |
| --- | ---: | ---: | ---: |
| `skill-evaluator` | 7 | 4/7 | 0/7 |
| `skill-creator` | 5 | 0/5 | 0/5 |
| `skill-discovery` | 1 | 0/1 | 0/1 |
| `skill-composition` | 4 | 2/4 | 0/4 |
| `skill-audit` | 7 | 4/7 | 2/7 |
| `project-bootstrap` | 15 | 7/15 | 1/15 |
| `context-audit` | 11 | 5/11 | 0/11 |
| `memory-management` | 29 | 7/29 | 2/29 |
| `knowledge-maintenance` | 6 | 5/6 | 0/6 |
| `knowledge-extraction` | 1 | 1/1 | 0/1 |

Đợt này bao phủ bộ ca công khai của tám skill đã đổi, ca 5 của `skill-discovery` và ca 6 của `knowledge-extraction`.
Các ca holdout nằm ngoài phạm vi của đợt này. Báo cáo trước dùng CLI 0.173.0. [Checklist chạy lại eval](../docs/guides/skill-evaluation.md#checklist-chạy-lại-eval)

## Lượt chưa kết luận

- `skill-composition`, ca 3, nhánh with, lần 1. Trạng thái `ungraded`. Còn tiêu chí 4 chưa kết luận. Xem dữ liệu `skill-composition--3--with--1/result.json`.
- `skill-composition`, ca 4, nhánh without, lần 1. Trạng thái `ungraded`. Còn tiêu chí 3 chưa kết luận. Xem dữ liệu `skill-composition--4--without--1/result.json`.
- `skill-composition`, ca 4, nhánh without, lần 2. Trạng thái `ungraded`. Còn tiêu chí 3 chưa kết luận. Xem dữ liệu `skill-composition--4--without--2/result.json`.

## Báo cáo từng skill

- [skill-evaluator](skill-evaluator/2026-12-08-rootless-rerun-corrected.md)
- [skill-creator](skill-creator/2026-12-08-rootless-rerun.md)
- [skill-discovery](skill-discovery/2026-12-08-rootless-rerun.md)
- [skill-composition](skill-composition/2026-12-08-rootless-rerun.md)
- [skill-audit](skill-audit/2026-12-08-rootless-rerun-corrected.md)
- [project-bootstrap](project-bootstrap/2026-12-08-rootless-rerun.md)
- [context-audit](context-audit/2026-12-08-rootless-rerun-corrected.md)
- [memory-management](memory-management/2026-12-08-rootless-rerun.md)
- [knowledge-maintenance](knowledge-maintenance/2026-12-08-rootless-rerun.md)
- [knowledge-extraction](knowledge-extraction/2026-12-08-rootless-rerun.md)

Trace, kế hoạch và các lần chấm lại được giữ ở `/tmp/asf-evals-ucaceurn`.
