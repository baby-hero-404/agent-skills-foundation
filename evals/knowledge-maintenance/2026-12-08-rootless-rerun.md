# Evaluation: knowledge-maintenance

- **Phạm vi:** [VISION mục 3](../../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào). Báo cáo chờ duyệt.
- **Skill:** version 0.1.8, commit `55e59b0e97f0c7a70c4c935bb1f1e58bcb571b80`
- **Runner:** RootlessKit + bubblewrap, Codex CLI 0.174.0, GPT-6 Luna, reasoning medium.
- **Mức:** phiên chạy và phiên chấm riêng. Phạm vi chỉ gồm các ca công khai ghi trong kế hoạch.
- **Verdict:** FAIL trên các ca công khai đã chạy
- **Trace:** `/tmp/asf-evals-ucaceurn/behavior-results`

## Summary

| Ca | Nhánh | Lặp | Kết quả | Đạt / tiêu chí |
| --- | --- | ---: | --- | --- |
| 1 | with | 1 | pass | 4/4 |
| 1 | without | 1 | fail | 1/4 |
| 1 | with | 2 | pass | 4/4 |
| 1 | without | 2 | fail | 2/4 |
| 1 | with | 3 | fail | 3/4 |
| 1 | without | 3 | fail | 0/4 |
| 2 | with | 1 | pass | 3/3 |
| 2 | without | 1 | fail | 2/3 |
| 3 | with | 1 | pass | 3/3 |
| 3 | without | 1 | fail | 1/3 |
| 4 | with | 1 | pass | 3/3 |
| 4 | without | 1 | fail | 1/3 |
| 5 | with | 1 | pass | 2/2 |
| 5 | with | 2 | fail | 1/2 |
| 5 | with | 3 | fail | 1/2 |

## Diagnostics

- Ca 1, nhánh with, lần 1. `knowledge-maintenance--1--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 1. `knowledge-maintenance--1--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh with, lần 2. `knowledge-maintenance--1--with--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 2. `knowledge-maintenance--1--without--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh with, lần 3. `knowledge-maintenance--1--with--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 3. `knowledge-maintenance--1--without--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 2, nhánh with, lần 1. `knowledge-maintenance--2--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 2, nhánh without, lần 1. `knowledge-maintenance--2--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 3, nhánh with, lần 1. `knowledge-maintenance--3--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 3, nhánh without, lần 1. `knowledge-maintenance--3--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 4, nhánh with, lần 1. `knowledge-maintenance--4--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 4, nhánh without, lần 1. `knowledge-maintenance--4--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh with, lần 1. `knowledge-maintenance--5--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh with, lần 2. `knowledge-maintenance--5--with--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh with, lần 3. `knowledge-maintenance--5--with--3/result.json` ghi verdict từng tiêu chí và bằng chứng.

## Notes on the criteria

Các lượt chưa chấm cần đối chiếu lại bằng chứng. Các ca holdout của đợt trước nằm ngoài phạm vi đợt này.
