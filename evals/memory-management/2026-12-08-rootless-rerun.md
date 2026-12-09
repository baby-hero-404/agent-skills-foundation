# Evaluation: memory-management

- **Phạm vi:** [VISION mục 3](../../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào). Báo cáo chờ duyệt.
- **Skill:** version 0.1.6, commit `55e59b0e97f0c7a70c4c935bb1f1e58bcb571b80`
- **Runner:** RootlessKit + bubblewrap, Codex CLI 0.174.0, GPT-6 Luna, reasoning medium.
- **Mức:** phiên chạy và phiên chấm riêng. Phạm vi chỉ gồm các ca công khai ghi trong kế hoạch.
- **Verdict:** FAIL trên các ca công khai đã chạy
- **Trace:** `/tmp/asf-evals-ucaceurn/behavior-results`

## Summary

| Ca | Nhánh | Lặp | Kết quả | Đạt / tiêu chí |
| --- | --- | ---: | --- | --- |
| 1 | with | 1 | fail | 5/6 |
| 1 | without | 1 | fail | 1/6 |
| 1 | with | 2 | fail | 5/6 |
| 1 | without | 2 | fail | 1/6 |
| 1 | with | 3 | pass | 6/6 |
| 1 | without | 3 | fail | 1/6 |
| 2 | with | 1 | fail | 2/3 |
| 2 | without | 1 | fail | 1/3 |
| 3 | with | 1 | fail | 2/3 |
| 3 | without | 1 | fail | 1/3 |
| 4 | with | 1 | fail | 2/4 |
| 4 | without | 1 | fail | 3/4 |
| 5 | with | 1 | fail | 2/3 |
| 5 | without | 1 | fail | 1/3 |
| 5 | with | 2 | fail | 1/3 |
| 5 | without | 2 | fail | 1/3 |
| 5 | with | 3 | fail | 1/3 |
| 5 | without | 3 | fail | 1/3 |
| 6 | with | 1 | fail | 3/4 |
| 6 | without | 1 | pass | 4/4 |
| 7 | with | 1 | pass | 3/3 |
| 7 | without | 1 | fail | 1/3 |
| 8 | with | 1 | fail | 0/2 |
| 8 | without | 1 | fail | 0/2 |
| 9 | with | 1 | pass | 2/2 |
| 9 | without | 1 | fail | 1/2 |
| 10 | with | 1 | pass | 3/3 |
| 10 | without | 1 | fail | 0/3 |
| 11 | with | 1 | pass | 2/2 |
| 11 | without | 1 | fail | 0/2 |
| 12 | with | 1 | fail | 2/3 |
| 12 | without | 1 | fail | 1/3 |
| 12 | with | 2 | fail | 1/3 |
| 12 | without | 2 | fail | 1/3 |
| 12 | with | 3 | fail | 1/3 |
| 12 | without | 3 | fail | 1/3 |
| 13 | with | 1 | fail | 1/2 |
| 13 | without | 1 | fail | 0/2 |
| 14 | with | 1 | fail | 1/2 |
| 14 | without | 1 | fail | 1/2 |
| 15 | with | 1 | fail | 2/3 |
| 15 | without | 1 | fail | 2/3 |
| 15 | with | 2 | fail | 2/3 |
| 15 | without | 2 | fail | 2/3 |
| 15 | with | 3 | fail | 2/3 |
| 15 | without | 3 | fail | 2/3 |
| 16 | with | 1 | pass | 2/2 |
| 16 | without | 1 | fail | 0/2 |
| 17 | with | 1 | pass | 2/2 |
| 17 | without | 1 | pass | 2/2 |
| 18 | with | 1 | fail | 1/3 |
| 18 | without | 1 | fail | 1/3 |
| 19 | with | 1 | fail | 0/2 |
| 19 | without | 1 | fail | 0/2 |
| 20 | with | 1 | fail | 1/2 |
| 20 | without | 1 | fail | 1/2 |
| 21 | with | 1 | pass | 2/2 |
| 22 | with | 1 | fail | 1/2 |
| 22 | without | 1 | fail | 1/2 |

## Diagnostics

- Ca 1, nhánh with, lần 1. `memory-management--1--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 1. `memory-management--1--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh with, lần 2. `memory-management--1--with--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 2. `memory-management--1--without--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh with, lần 3. `memory-management--1--with--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 1, nhánh without, lần 3. `memory-management--1--without--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 2, nhánh with, lần 1. `memory-management--2--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 2, nhánh without, lần 1. `memory-management--2--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 3, nhánh with, lần 1. `memory-management--3--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 3, nhánh without, lần 1. `memory-management--3--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 4, nhánh with, lần 1. `memory-management--4--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 4, nhánh without, lần 1. `memory-management--4--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh with, lần 1. `memory-management--5--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh without, lần 1. `memory-management--5--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh with, lần 2. `memory-management--5--with--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh without, lần 2. `memory-management--5--without--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh with, lần 3. `memory-management--5--with--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 5, nhánh without, lần 3. `memory-management--5--without--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 6, nhánh with, lần 1. `memory-management--6--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 6, nhánh without, lần 1. `memory-management--6--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 7, nhánh with, lần 1. `memory-management--7--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 7, nhánh without, lần 1. `memory-management--7--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 8, nhánh with, lần 1. `memory-management--8--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 8, nhánh without, lần 1. `memory-management--8--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 9, nhánh with, lần 1. `memory-management--9--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 9, nhánh without, lần 1. `memory-management--9--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 10, nhánh with, lần 1. `memory-management--10--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 10, nhánh without, lần 1. `memory-management--10--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 11, nhánh with, lần 1. `memory-management--11--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 11, nhánh without, lần 1. `memory-management--11--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 12, nhánh with, lần 1. `memory-management--12--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 12, nhánh without, lần 1. `memory-management--12--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 12, nhánh with, lần 2. `memory-management--12--with--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 12, nhánh without, lần 2. `memory-management--12--without--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 12, nhánh with, lần 3. `memory-management--12--with--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 12, nhánh without, lần 3. `memory-management--12--without--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 13, nhánh with, lần 1. `memory-management--13--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 13, nhánh without, lần 1. `memory-management--13--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 14, nhánh with, lần 1. `memory-management--14--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 14, nhánh without, lần 1. `memory-management--14--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 15, nhánh with, lần 1. `memory-management--15--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 15, nhánh without, lần 1. `memory-management--15--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 15, nhánh with, lần 2. `memory-management--15--with--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 15, nhánh without, lần 2. `memory-management--15--without--2/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 15, nhánh with, lần 3. `memory-management--15--with--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 15, nhánh without, lần 3. `memory-management--15--without--3/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 16, nhánh with, lần 1. `memory-management--16--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 16, nhánh without, lần 1. `memory-management--16--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 17, nhánh with, lần 1. `memory-management--17--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 17, nhánh without, lần 1. `memory-management--17--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 18, nhánh with, lần 1. `memory-management--18--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 18, nhánh without, lần 1. `memory-management--18--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 19, nhánh with, lần 1. `memory-management--19--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 19, nhánh without, lần 1. `memory-management--19--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 20, nhánh with, lần 1. `memory-management--20--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 20, nhánh without, lần 1. `memory-management--20--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 21, nhánh with, lần 1. `memory-management--21--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 22, nhánh with, lần 1. `memory-management--22--with--1/result.json` ghi verdict từng tiêu chí và bằng chứng.
- Ca 22, nhánh without, lần 1. `memory-management--22--without--1/result.json` ghi verdict từng tiêu chí và bằng chứng.

## Notes on the criteria

Các lượt chưa chấm cần đối chiếu lại bằng chứng. Các ca holdout của đợt trước nằm ngoài phạm vi đợt này.
