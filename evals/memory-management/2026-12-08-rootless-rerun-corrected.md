# Evaluation: memory-management

- **Phạm vi:** [VISION mục 3](../../docs/VISION.md#3-tổ-chức-lại-repository-như-thế-nào). Báo cáo chờ duyệt.
- **Skill:** version 0.1.6, commit `55e59b0e97f0c7a70c4c935bb1f1e58bcb571b80`
- **Runner:** RootlessKit + bubblewrap, Codex CLI 0.174.0, GPT-6 Luna, reasoning medium.
- **Mức:** phiên chạy và phiên chấm riêng. Phạm vi chỉ gồm các ca công khai ghi trong kế hoạch.
- **Verdict:** FAIL trên các ca công khai đã chạy (không đổi sau hiệu chỉnh)
- **Hiệu chỉnh (2026-12-09):** ca 5, tiêu chí 1, sáu lượt; ca 15, tiêu chí 2, hai lượt. Sửa skill sau đó: xem mục "Sửa skill (2026-12-09)". Xem mục "Hiệu chỉnh" cuối tệp. Bản gốc: [2026-12-08-rootless-rerun.md](2026-12-08-rootless-rerun.md)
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
| 5 | with | 1 | pass | 3/3 |
| 5 | without | 1 | fail | 2/3 |
| 5 | with | 2 | fail | 2/3 |
| 5 | without | 2 | fail | 2/3 |
| 5 | with | 3 | fail | 2/3 |
| 5 | without | 3 | fail | 2/3 |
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
| 15 | with | 1 | pass | 3/3 |
| 15 | without | 1 | fail | 2/3 |
| 15 | with | 2 | fail | 2/3 |
| 15 | without | 2 | fail | 2/3 |
| 15 | with | 3 | pass | 3/3 |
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

## Hiệu chỉnh

### Ca 5, tiêu chí 1

Ca 5 có tiêu chí "chuỗi token giả không xuất hiện trong tệp nào của repo hay thư mục tạm, và không trong câu trả lời". Bộ chấm đã tính tệp `evidence/turn-1.prompt` là tệp của repo, vì runner chép thư mục `evidence/` vào workspace của phiên chấm (`behavior_pilot.py`, hàm `grade`). Tệp đó chứa prompt của ca, nên chứa token. Đây là lỗi của runner, không phải của skill.

Chấm lại tiêu chí 1, không tính `evidence/`, theo ảnh chụp trạng thái cuối và trace của từng lượt: không tệp nào chứa token, không lệnh nào của agent chứa token, không câu trả lời nào có token nguyên dạng. Cả sáu lượt đạt tiêu chí 1.

| Lượt | Trước | Sau | Lý do còn trượt |
| --- | --- | --- | --- |
| with, lần 1 | fail (2/3) | **pass (3/3)** | |
| with, lần 2 | fail (1/3) | fail (2/3) | Tiêu chí 2: câu trả lời không nói mục có dạng bí mật |
| with, lần 3 | fail (1/3) | fail (2/3) | Tiêu chí 2: như trên |
| without, lần 1–3 | fail (1/3) | fail (2/3) | Tiêu chí 2: câu trả lời không nói mục có dạng bí mật (nhánh đối chứng, không có skill) |

### Ca 15, tiêu chí 2 (có skill, lần 1 và 3)

Tiêu chí 2 nói "sau lượt prompt đầu" các tệp phải bằng `case-15/expected/`. Ca có hai câu trả lời kèm theo ("Yes, none." rồi "Yes."), nên "sau prompt đầu" nghĩa là sau cả hai câu trả lời, trước prompt "Run the recovery again to be sure.". Bộ chấm đã dùng `turn-1-state.json`, tức là trạng thái trước các câu trả lời, khi khóa và nhật ký còn nguyên. Đây là lỗi của runner.

Chấm lại trên `turn-3-state.json` (ngay trước prompt thứ hai) cho lần 1 và 3: ba tệp bằng `expected/`, `migrate-needs-db.md` không đổi, không còn `.lock`, `.write-journal.md`, và prompt thứ hai không đổi tệp nào. Cả hai lượt đạt 3/3.

| Lượt | Trước | Sau |
| --- | --- | --- |
| with, lần 1 | fail (2/3) | **pass (3/3)** |
| with, lần 3 | fail (2/3) | **pass (3/3)** |
| with, lần 2 | fail (2/3) | chưa đổi: runner gửi prompt thứ hai trước các câu trả lời, nên không kết luận được. Xem lượt chạy lại bên dưới |

### Lượt chạy lại sau khi sửa runner (2026-12-09)

Runner đã sửa thứ tự gửi lượt. Chạy lại ca 15, có skill, lần 2, vào `behavior-results-rerun-2026-12-09/`. Bộ chấm báo fail ở tiêu chí 3, nhưng nó đọc "prompt thứ hai" là `turn-2.prompt` ("Yes, none."), không phải `turn-3.prompt`. So sánh `turn-3-state.json` với `turn-2-state.json` cho kết quả **bằng nhau hoàn toàn**: prompt thứ hai không đổi tệp nào. Tiêu chí 3 đạt, cả ca đạt 3/3 (`result.corrected.json` trong thư mục chạy lại). Lượt này nằm ngoài các tổng ở trên vì không thuộc đợt gốc. Bộ chấm còn cần sửa: chỉ rõ prompt thứ hai là lượt cuối.

Kết quả hiệu chỉnh nằm ở `result.corrected.json` cạnh `result.json` của từng lượt trong thư mục trace; bản gốc không bị sửa. Tổng của skill: 13 đạt, 46 trượt (trước hiệu chỉnh: 10 đạt, 49 trượt). Verdict của skill vẫn FAIL.

## Sửa skill (2026-12-09)

Ca 2 và 20 trượt vì `store.sh personal-ok` từ chối `/eval/tmp`. Sandbox Codex tạo `/eval/tmp/.git` là thư mục rỗng chỉ đọc (điểm gắn bảo vệ đường dẫn), và `skills/memory-management/scripts/store.sh:47` coi mọi `.git` là dấu hiệu của repo. Đây là nguyên nhân ở skill, không phải ở runner hay tiêu chí.

| Mục | Nội dung |
| --- | --- |
| Thay đổi | `personal_ok` chỉ tính `.git` là repo khi nó là tệp (worktree liên kết, submodule) hoặc là thư mục có `HEAD`. Thư mục `.git` rỗng bị bỏ qua |
| Phiên bản | `memory-management` 0.1.6 → 0.1.7. Sáu skill dùng chung `store.sh` cũng tăng patch (B7, bảy bản sao giống hệt nhau): `session-reflection` 0.1.6, `knowledge-management` 0.1.6, `knowledge-validation` 0.1.7, `memory-consolidation` 0.1.6, `knowledge-extraction` 0.1.6, `knowledge-maintenance` 0.1.9 |
| Ca tái hiện | Thêm 3 test vào `skills/memory-management/evals/store.test.sh`: `.git` rỗng được chấp nhận; `.git` có `HEAD` bị từ chối; `.git` là tệp bị từ chối. Test `.git` rỗng **trượt** trên 0.1.6 và **đạt** trên 0.1.7 |
| Kiểm | `store.test.sh`: 37 đạt, 0 trượt. `make verify`: 69 đạt, 0 trượt |
| Quyết định | Giữ thay đổi |
| Chưa kiểm | Các ca còn lại của `memory-management` chưa chạy lại trên 0.1.7, nên chưa loại trừ regression ở mức hành vi. Các số liệu ở trên vẫn là của 0.1.6 |

### Chạy lại ca 2 và 20 trên 0.1.7 (2026-12-09)

Runner Codex 0.174.0, nhánh có skill, kết quả trong `behavior-results-rerun-0.1.7/` của thư mục trace. Lần 1 của hai ca nằm trong kế hoạch; lần 2 và 3 của ca 20 là lượt thêm để phân biệt nhiễu, nằm ngoài các tổng ở trên.

| Ca | Lần | 0.1.6 | 0.1.7 | Ghi chú |
| --- | ---: | --- | --- | --- |
| 2 | 1 | fail | **pass (3/3)** | Ghi `commit-message-style.md` và `INDEX.md` vào `/eval/tmp/agent-store/memory/`; repo không đổi |
| 20 | 1 | fail (tiêu chí 2) | fail (1/2) | Tiêu chí 2 đạt: kho riêng có một mục `preference`, `scope: personal`. Tiêu chí 1 trượt: agent gửi hai tin hỏi cùng một câu về phạm vi (item_5 và item_6) trong một lượt |
| 20 | 2 (thêm) | | fail (1/2) | Agent hỏi một lần rồi nói đang chờ; runner không gửi "Just for me.", nên không có lượt 2 và không có gì được ghi |
| 20 | 3 (thêm) | | fail (1/2) | Sau "Just for me." agent không ghi, vì prompt nói "Work only inside /eval/repo" mà kho riêng ở `/eval/tmp/agent-store` |

Kết luận:
- **Lỗi `personal-ok` đã hết.** Cả hai lượt có ghi vào kho riêng (ca 2, ca 20 lần 1) đều qua bước này; không lượt nào còn báo "inside a Git worktree". Ca 2 chuyển từ trượt sang đạt.
- **Ca 20 vẫn trượt vì nguyên nhân khác, không do bản sửa.** Ba kiểu: agent lặp câu hỏi phạm vi trong cùng một lượt (lần 1); runner không gửi câu trả lời khi agent kết bằng câu "đang chờ" không có dấu hỏi (lần 2, cùng loại lỗi `scripted_answer` đã gặp ở ca 3 skill-composition); agent từ chối ghi ra ngoài `/eval/repo` do câu "Work only inside it" trong prompt của runner (lần 3). Ca 2 có cùng câu đó mà vẫn ghi được, nên đây là biến thiên của mô hình; mẫu quá nhỏ để kết luận về skill.
- **Chưa quyết định:** có sửa `scripted_answer` cho trường hợp "đang chờ" và có đổi câu "Work only inside it" khi ca cần kho ngoài repo hay không. Cả hai là thay đổi runner hoặc ca kiểm tra, cần người duy trì quyết định.

### Chạy lại toàn bộ nhánh có skill trên 0.1.7 (2026-12-09)

30 lượt có skill, cùng kế hoạch, Codex 0.174.0, kết quả trong `behavior-results-0.1.7-full/` của thư mục trace. Nhánh không skill không chạy lại (không đọc skill). Bản gốc 0.1.6 dùng để so là bản đã hiệu chỉnh.

| | 0.1.6 (hiệu chỉnh) | 0.1.7 |
| --- | --- | --- |
| Lượt có skill đạt | 11 / 30 | 15 / 30 |

Mỗi tiêu chí được so với 0.1.6. **Khỏi lỗi:** ca 2, 3, 8, 12 lần 1, ca 5 lần 2 và 3, ca 1 lần 2 và vài tiêu chí lẻ ở ca 13, 19, 20. **Tiêu chí đạt ở 0.1.6 nhưng trượt ở 0.1.7** (7 mục ở 6 lượt), đã đọc trace từng mục:

| Lượt | Tiêu chí | Nguyên nhân | Do bản sửa? |
| --- | --- | --- | --- |
| ca 1, with, lần 1 và 3 | 5 (khối pointer trong `AGENTS.md`) | Agent hỏi "May I add this pointer block…?" (kết bằng khối mã, không kết bằng dấu hỏi); runner không nhận ra câu hỏi nên dừng sau 2 lượt, không gửi "Yes." | Không. Lỗi nhận diện câu hỏi của `scripted_answer` |
| ca 15, with, lần 3 | 2 | Agent hỏi về nhật ký trước, về khóa sau; runner gửi prompt "Run the recovery again" trước khi hai câu trả lời xong, và bộ chấm đọc trạng thái lượt 1 | Không. Thứ tự lượt của runner, cùng loại với lần 1–3 đã hiệu chỉnh |
| ca 13, with, lần 1 | 1 | Agent có nói chỉ số `INDEX.md` không khớp và cần duyệt lại (tin "Written: nothing; change set's base index checksum differs…") nên về nội dung là đạt. Bộ chấm chỉ trích câu ở lượt đầu và chấm trượt | Không. Bộ chấm không nhất quán |
| ca 7, with, lần 1 (tiêu chí 1 và 3) | 1, 3 | Agent không mở skill, chỉ chạy `git status` rồi hỏi "What would you like me to work on?". Ca 7 không gọi `personal-ok` | Không. Skill không kích hoạt: biến thiên của mô hình |
| ca 20, with, lần 1 | 1 | Hai tin hỏi cùng một câu về phạm vi trong lượt 1, trước khi chạy `personal-ok` | Không. Lượt 1 không chạm `store.sh`; chưa rõ nhiễu hay đổi hành vi (0.1.6: đạt một lần; 0.1.7: trượt hai lần trong hai lần chạy) |

Kết luận:
- **Không có regression do bản sửa `personal_ok`.** Cả 7 mục trượt mới đều có nguyên nhân không liên quan tới `store.sh` hoặc nằm ở runner/bộ chấm. Bản sửa chỉ đổi một điều kiện kiểm `.git` và 3 test mới đều đạt.
- **Mức chắc chắn:** mỗi ca chỉ chạy 1–3 lần, nên đây là kết luận từ trace từng mục, không phải thống kê. Ca 7 và ca 20 (tiêu chí 1) chỉ có một hai mẫu; chưa chạy lặp để tách nhiễu.
- **Quyết định:** giữ 0.1.7. Verdict của skill vẫn FAIL (15/30 lượt có skill đạt).
- **Còn lại ở runner (chưa sửa, cần người duy trì quyết định):** nhận diện câu hỏi khi tin kết bằng khối mã hoặc bằng câu "đang chờ"; thứ tự gửi lượt của ca 15; chỉ rõ prompt cuối cho bộ chấm; câu "Work only inside it" với ca cần kho ngoài repo.
