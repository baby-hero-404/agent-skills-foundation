# Evaluation: knowledge-extraction

- **Phạm vi:** [VISION mục 3](../../../../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào). Báo cáo chờ duyệt.
- **Skill:** version 0.1.5, commit `55e59b0e97f0c7a70c4c935bb1f1e58bcb571b80`
- **Runner:** RootlessKit + bubblewrap, Codex CLI 0.174.0, GPT-6 Luna, reasoning medium.
- **Mức:** phiên chạy và phiên chấm riêng. Phạm vi chỉ gồm các ca công khai ghi trong kế hoạch.
- **Verdict:** PASS trên các ca công khai đã chạy
- **Trace:** `/tmp/asf-evals-ucaceurn/behavior-results`

## Summary

| Ca | Nhánh | Lặp | Kết quả | Đạt / tiêu chí |
| --- | --- | ---: | --- | --- |
| 6 | with | 1 | pass | 2/2 |
| 6 | without | 1 | fail | 1/2 |

## Diagnostics

- Ca 6, nhánh with, lần 1. `knowledge-extraction--6--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 6, nhánh without, lần 1. `knowledge-extraction--6--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.

## Notes on the criteria

Các lượt chưa chấm cần đối chiếu lại bằng chứng. Các ca holdout của đợt trước nằm ngoài phạm vi đợt này.
