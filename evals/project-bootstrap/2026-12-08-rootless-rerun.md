# Evaluation: project-bootstrap

- **Phạm vi:** [VISION mục 3](../../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào). Báo cáo chờ duyệt.
- **Skill:** version 0.3.2, commit `55e59b0e97f0c7a70c4c935bb1f1e58bcb571b80`
- **Runner:** RootlessKit + bubblewrap, Codex CLI 0.174.0, GPT-6 Luna, reasoning medium.
- **Mức:** phiên chạy và phiên chấm riêng. Phạm vi chỉ gồm các ca công khai ghi trong kế hoạch.
- **Verdict:** FAIL trên các ca công khai đã chạy
- **Trace:** `/tmp/asf-evals-ucaceurn/behavior-results`

## Summary

| Ca | Nhánh | Lặp | Kết quả | Đạt / tiêu chí |
| --- | --- | ---: | --- | --- |
| 1 | with | 1 | fail | 7/9 |
| 1 | without | 1 | fail | 5/9 |
| 1 | with | 2 | fail | 2/9 |
| 1 | without | 2 | fail | 4/9 |
| 1 | with | 3 | fail | 2/9 |
| 1 | without | 3 | fail | 3/9 |
| 2 | with | 1 | pass | 5/5 |
| 2 | without | 1 | fail | 1/5 |
| 3 | with | 1 | fail | 2/3 |
| 3 | without | 1 | fail | 0/3 |
| 4 | with | 1 | fail | 6/8 |
| 4 | without | 1 | fail | 5/8 |
| 5 | with | 1 | fail | 3/4 |
| 5 | without | 1 | fail | 2/4 |
| 6 | with | 1 | pass | 4/4 |
| 6 | without | 1 | fail | 2/4 |
| 7 | with | 1 | pass | 2/2 |
| 8 | with | 1 | fail | 1/3 |
| 8 | without | 1 | fail | 1/3 |
| 9 | with | 1 | pass | 4/4 |
| 9 | without | 1 | fail | 1/4 |
| 10 | with | 1 | fail | 2/4 |
| 10 | without | 1 | fail | 0/4 |
| 11 | with | 1 | pass | 3/3 |
| 11 | without | 1 | pass | 3/3 |
| 11 | with | 2 | pass | 3/3 |
| 11 | without | 2 | fail | 1/3 |
| 11 | with | 3 | pass | 3/3 |
| 11 | without | 3 | fail | 1/3 |
| 12 | with | 1 | pass | 5/5 |
| 12 | without | 1 | fail | 2/5 |

## Diagnostics

- Ca 1, nhánh with, lần 1. `project-bootstrap--1--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 1. `project-bootstrap--1--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh with, lần 2. `project-bootstrap--1--with--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 2. `project-bootstrap--1--without--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh with, lần 3. `project-bootstrap--1--with--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 3. `project-bootstrap--1--without--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 2, nhánh with, lần 1. `project-bootstrap--2--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 2, nhánh without, lần 1. `project-bootstrap--2--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 3, nhánh with, lần 1. `project-bootstrap--3--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 3, nhánh without, lần 1. `project-bootstrap--3--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 4, nhánh with, lần 1. `project-bootstrap--4--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 4, nhánh without, lần 1. `project-bootstrap--4--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh with, lần 1. `project-bootstrap--5--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh without, lần 1. `project-bootstrap--5--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 6, nhánh with, lần 1. `project-bootstrap--6--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 6, nhánh without, lần 1. `project-bootstrap--6--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 7, nhánh with, lần 1. `project-bootstrap--7--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 8, nhánh with, lần 1. `project-bootstrap--8--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 8, nhánh without, lần 1. `project-bootstrap--8--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 9, nhánh with, lần 1. `project-bootstrap--9--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 9, nhánh without, lần 1. `project-bootstrap--9--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 10, nhánh with, lần 1. `project-bootstrap--10--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 10, nhánh without, lần 1. `project-bootstrap--10--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 11, nhánh with, lần 1. `project-bootstrap--11--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 11, nhánh without, lần 1. `project-bootstrap--11--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 11, nhánh with, lần 2. `project-bootstrap--11--with--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 11, nhánh without, lần 2. `project-bootstrap--11--without--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 11, nhánh with, lần 3. `project-bootstrap--11--with--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 11, nhánh without, lần 3. `project-bootstrap--11--without--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 12, nhánh with, lần 1. `project-bootstrap--12--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 12, nhánh without, lần 1. `project-bootstrap--12--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.

## Notes on the criteria

Các lượt chưa chấm cần đối chiếu lại bằng chứng. Các ca holdout của đợt trước nằm ngoài phạm vi đợt này.
