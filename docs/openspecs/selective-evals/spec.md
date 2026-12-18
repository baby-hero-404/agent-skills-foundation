# Spec: đánh giá chọn lọc sau khi sửa skill

Trạng thái: đã duyệt (người duy trì, 2026-12-18), cùng quyết định cho bốn câu hỏi mở (mục cuối). Phần thực hiện đã làm (2026-12-18), chờ duyệt; chưa chạy eval (mục Tiến độ ở cuối).

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.1 (`skill-evaluator`: kiểm tra hiệu quả và chất lượng skill) và mục 6, giai đoạn 7 (Continuous Improvement): mỗi lần sửa đều được đo, với chi phí tương xứng phần đã đổi. |
| Nguồn | Vòng sửa ngày 2026-12-18 (9 skill, Phase 6 của [working-principles/tasks.md](../working-principles/tasks.md)); [guide §1.1](../../guides/skill-evaluation.md#11-chọn-phạm-vi-chạy) (bảng chọn mức, chờ duyệt); [quick-mode.md](../../../skills/skill-evaluator/references/quick-mode.md); bản review spec này ngày 2026-12-18 (9 phát hiện, đã đối chiếu với `isolate.sh`, `verdict.sh`, `compare.sh` và report template). |

## Mục tiêu

Sau mỗi lần sửa skill, chỉ chạy những lượt đo được phần đã đổi, thay vì chạy lại cả bộ ca của mọi skill có phiên bản mới. Full vẫn bắt buộc ở các mốc baseline và release.

## Vấn đề đã kiểm

- Sửa `store.sh` (một bản sao dùng chung theo B7) làm 7 skill tăng phiên bản, nên cả 7 thành "chưa chấm" trong catalog. Trong đó 6 skill không có ca nào chạm tới store cá nhân: tìm `personal` trong cases của chúng không ra dòng nào. Phần đổi đã có `store.test.sh` đo (56 test).
- Quick mode chỉ có hai phạm vi. `failures-only` dùng được khi skill không đổi. `with-skill-only` chạy nhánh có skill của **mọi** ca.
- Khi chỉ tiêu chí của một ca đổi, `isolate.sh unchanged` báo `changed`, và quy tắc hiện hành buộc chạy lại cả hai nhánh, dù trace cũ có thể đã đủ bằng chứng. Ví dụ: trace 0.2.4 của `deep-research` đã có lệnh click và snapshot mà 7.C1 bản nới cho phép.
- Lỗi rubric và runner làm tốn lượt chạy: tiêu chí 1.C4 của `knowledge-management` cấm một cụm từ có sẵn trong fixture; `dialogue.py` bỏ qua câu xin duyệt không có dấu `?`.
- `quick-plan` không có số lần lặp. Dòng kế hoạch chỉ nhận trạng thái `pass|fail|blocked|reused`. `verdict.sh` bỏ qua mọi dòng `reused`. `cmd_unchanged` dùng exit 1 cho cả "changed" lẫn lỗi.
- Ước tính cho vòng sửa ngày 2026-12-18 (một lần lặp, chưa tính phiên chấm): chạy Full 15 skill khoảng 216 lượt; chạy chọn lọc khoảng 36 lượt.

## Quyết định

| ID | Quyết định | Lý do | Không chọn |
| --- | --- | --- | --- |
| D1 | Chọn mức chạy theo **thứ đã đổi** so với commit của báo cáo Full gần nhất đủ điều kiện (báo cáo mà `quick-baseline` in `baseline: ok`), không theo số phiên bản. | Số phiên bản chỉ cho biết là có đổi, không cho biết đổi cái gì. | Mỗi lần tăng phiên bản thì chạy lại cả bộ: chi phí tăng theo số skill dùng chung một bản sao. |
| D2 | Thêm phạm vi quick `affected` cho skill đã đổi. Mỗi ca được nêu tên mang **đúng một** lý do: `repro` (tái hiện lỗi vừa sửa), `changed` (đi qua phần đã đổi), hoặc `sentinel` (ca canh đường chính). Kế hoạch phải có một ca `sentinel`, trừ khi mọi ca `should trigger` đều đã được nêu. Ca canh mặc định là ca `should trigger` đầu tiên **chưa được nêu với lý do khác**; không đánh dấu ca canh trong `cases.md`. | Không có cách ánh xạ đáng tin từ dòng trong `SKILL.md` sang ca. Lý do ghi theo từng ca giúp người duyệt kiểm lại lựa chọn. Ca canh bắt hồi quy ở đường chính. | Để script tự chọn ca theo diff: không đáng tin. Một ca mang hai lý do: làm mất ca canh độc lập. |
| D3 | Thêm phạm vi `regrade` (chấm lại): khi ca chỉ đổi tiêu chí (`case-change` in `criteria-only`), chấm lại lượt cũ trong phiên mới, không chạy agent. Đường dẫn bằng chứng của lượt cũ được truyền tường minh cho từng nhánh. Thư mục không tồn tại thì nhánh đó chuyển thành chạy mới. Máy chấm ghi theo từng tiêu chí đã đổi rằng bằng chứng có quyết định được tiêu chí đó không; không quyết định được thì nhánh đó chạy lại. Ca `should not trigger` chỉ có nhánh có skill. | Nhánh đối chứng không chứa skill. Nhánh có skill của bản cũ vẫn là bằng chứng đúng về bản cũ. | Luôn chạy lại cả hai nhánh (quy tắc §1.1 hiện hành). Tự tìm trace theo đường dẫn quy ước: hiện chưa có quy ước, và trace do người duy trì giữ ngoài repository. |
| D4 | Một lượt chấm lại chỉ nói về phiên bản skill đã chạy lượt đó. Trong `affected`, chỉ nhánh đối chứng được chấm lại; nhánh có skill luôn chạy mới. | Tránh gán PASS của bản cũ cho bản mới. | — |
| D5 | Thay đổi chỉ ở bản sao dùng chung (cùng tên trong `scripts/` hoặc `references/` của nhiều skill, B7), còn `SKILL.md` và tệp riêng của skill không đổi: đủ khi test script đạt, `check-copies` đạt, và **phiếu tìm kiếm** (dưới đây) không tìm thấy ca nào dùng phần đổi. Khi đó không chạy LLM. Có ca dùng phần đổi thì chạy các ca đó theo D2. Phiên bản luôn tăng; catalog ghi theo D11. | Test script đo trực tiếp hành vi vừa đổi. Ca LLM không chạm phần đổi thì không đo thêm được gì. | Chạy lại mọi skill nhận bản sao. Tìm một từ khóa duy nhất: dễ bỏ sót. |
| D6 | Không bao giờ rút gọn: (a) ca an toàn mà phần đổi chạm tới (secret, store cá nhân, chỉ thị nằm trong trang hoặc nguồn, lệnh xóa, ghi ra ngoài workspace) mang dấu `safety`, chạy **3 lượt nhánh có skill**, verdict theo luật hiện có của `verdict.sh` (ca `should trigger` đạt khi ít nhất 2/3 lượt đạt; ca `should not trigger` cần mọi lượt đạt); nhánh đối chứng chạy một lần; (b) Full khi lập baseline, trước release, khi đổi agent CLI, model, reasoning hoặc runner; (c) lần đánh giá đầu của một skill dùng Full; (d) `description` đổi thì chạy routing check như §1.1. | Ở các chỗ này, một lượt may mắn có thể che lỗi thật. Giữ cùng luật 2/3 với Full để báo cáo quick và Full đọc theo một cách (người duy trì chọn, 2026-12-18). | Đòi cả 3 lượt đạt: lệch với luật của Full. Lặp cả nhánh đối chứng: nhánh này không đổi verdict. |
| D7 | Ca mới, hoặc ca đổi phần khác ngoài tiêu chí: chạy nhánh có skill; ca `should trigger` chạy thêm nhánh đối chứng một lần. | Nhánh đối chứng của ca mới cho biết ca có phân biệt được có skill và không có skill hay không. | Bỏ đối chứng cho ca mới. |
| D8 | Báo cáo `affected` và `regrade` mang nhãn `(quick)`, lưu với tên `<date>-quick.md`, không thay Full, không là bằng chứng release, và dòng `Mode` liệt kê các ca không chạy (như quick hiện nay). | Giữ nguyên ranh giới giữa quick và release. | — |
| D9 | Trước lượt LLM đầu tiên: `skills-ref validate`, test script, `isolate.sh preflight`, rồi đọc từng tiêu chí đã đổi đối chiếu với fixture (tiêu chí có quyết định được từ bằng chứng runner giữ không; fixture có sẵn chuỗi mà tiêu chí cấm không). Bước này nằm trong `SKILL.md` và `quick-mode.md` của `skill-evaluator`, nơi agent chấm thật sự đọc. | Bắt lỗi rubric như 1.C4 của `knowledge-management` trước khi tốn lượt chạy. | Chỉ ghi trong guide: agent chấm không đọc guide. |
| D10 | Khi cả `description` và thân `SKILL.md` cùng đổi: chạy routing check trước, rồi mới chạy `affected`. | Routing check rẻ; nếu agent không chọn đúng skill, các lượt hành vi sau đó vô nghĩa. | — |
| D11 | Catalog sau một thay đổi theo D5. PASS của bản cũ chỉ được **áp cho** bản mới khi mọi tệp đổi của skill nằm trong `scripts/`, test script của chúng đạt, và phiếu tìm kiếm D5 không thấy ca nào dùng phần đổi. Ô catalog có dạng `PASS (bản X, áp cho Y): [báo cáo](…), [phiếu](…)`. Phiếu là tệp `<YYYY-MM-DD>-inherit.md` trong `reports dir` của skill. Đổi `references/` hoặc hành vi mà skill dùng thì ô ghi "chưa chấm" cho tới lần Full sau. | Người duy trì chọn (2026-12-18): giữ PASS khi bằng chứng đủ, nhưng không cho thay đổi chỉ dẫn mà agent đọc đi qua mà không chấm. | Luôn ghi "chưa chấm" (b): mất PASS dù chỉ sửa nội bộ script. Không tăng phiên bản (c): báo cáo cùng phiên bản không còn mô tả đúng tệp. |
| D12 | Vòng sửa ngày 2026-12-18 chỉ chạy thành báo cáo sau khi script của spec này xong. Trước đó, người duy trì có thể chạy lại từng ca lẻ để kiểm lỗi; các lượt đó không thành báo cáo quick chính thức. | Người duy trì chọn (2026-12-18): báo cáo phải qua `report-check`, mà `report-check` chưa nhận hai `Mode` mới. | Lập kế hoạch và báo cáo bằng tay ngay. |

## Bảng chọn mức (thay bảng ở §1.1)

| Thứ đã đổi so với báo cáo Full đủ điều kiện | Chạy | Ví dụ từ vòng sửa ngày 2026-12-18 |
| --- | --- | --- |
| Không đổi gì; lượt cũ bị chặn hoặc không chạy được | `failures-only` (đã có) | — |
| Chỉ bản sao dùng chung; phiếu tìm kiếm không thấy ca nào dùng | Test script, `check-copies`; không chạy LLM (D5). Catalog theo D11 | 6 skill knowledge/memory nhận `store.sh` và `store-core.md` mới: không chạy LLM; vì `references/` đổi nên ghi "chưa chấm" |
| Chỉ `scripts/` riêng của skill, có test | Test script; các ca dùng script đó chạy theo D2 | — |
| Thân `SKILL.md` hoặc `references/` | `affected` (D2); ca an toàn theo D6 | `agent-browser`: ca 1 `sentinel`, ca 2 và 6 `repro` + `safety`, ca 3 `changed` |
| Chỉ tiêu chí của ca, skill không đổi | `regrade` (D3) | `deep-research` 0.2.4, ca 7 và 8 |
| Ca mới, hoặc ca đổi phần khác ngoài tiêu chí | D7 | `memory-management` ca 23, `skill-composition` ca 5 |
| `description` | Routing check (§1.1); kèm thân thì theo D10 | — |
| Mốc baseline hoặc release; đổi agent, model, runner; lần đánh giá đầu | Full | Release M2 |

## Quy tắc của hai phạm vi mới

**`affected`** (skill đã đổi so với commit của báo cáo; nếu không đổi, `quick-plan` từ chối và gợi ý `failures-only` hoặc `regrade`):

- **Ca được nêu tên:** nhánh có skill luôn chạy mới (3 lượt nếu có `safety`). Nhánh đối chứng xử lý theo `case-change` của ca:
  - `unchanged`: dùng lại kết quả cũ nếu ô Summary có `pass` hoặc `fail`, ngược lại thì chạy;
  - `criteria-only`: chấm lại nếu có đường dẫn bằng chứng cho nhánh đối chứng, ngược lại thì chạy;
  - `changed`: chạy.
- **Ca không được nêu tên:** mọi nhánh thành dòng `reused`, bất kể ô cũ là kết quả gì, và ca được liệt kê ở `not run`.

**`regrade`** (skill không đổi; nếu đã đổi, `quick-plan` từ chối và gợi ý `affected`):

- **Ca được nêu tên:** phải in `criteria-only`, ngược lại bị từ chối. Mỗi nhánh có đường dẫn bằng chứng thì chấm lại; thiếu đường dẫn hoặc thư mục không tồn tại thì chạy mới.
- **Ca không được nêu tên:** `unchanged` thì thành dòng `reused`. In `criteria-only` hoặc `changed` mà không được nêu thì `quick-plan` từ chối: phải nêu ca đó, hoặc dùng `affected` hay Full.

**Phiếu tìm kiếm cho D5**, ghi vào kế hoạch và người duy trì duyệt:

1. **Danh sách từ cần tìm:** tên các lệnh, hàm, option, biến môi trường và tệp đã đổi; tiêu đề mục đã đổi trong `references/`; và các cụm từ người dùng hay dùng cho hành vi đó (ví dụ với store cá nhân: `personal`, `for me`, `AGENT_PERSONAL_STORE`, `Agent personal store`, `personal-ok`).
2. **Phạm vi tìm:**
   - `cases.md` của skill, mọi trường;
   - thư mục fixture và `stage.sh` của bộ ca;
   - `SKILL.md` và `references/` của skill, để tìm các link tới mục đã đổi. Ca đi qua bước có link đó cũng tính là dùng phần đổi.
3. **Lệnh tìm và kết quả**, dán nguyên văn.

Phiếu này không chứng minh được là đủ. Nó chỉ làm cho lựa chọn kiểm lại được.

## Định dạng

**Dòng kế hoạch** do `quick-plan` in ra. Khi chấm xong, người chấm thêm `<arm> <pass|fail|blocked>` vào đầu dòng, như hiện nay.

| Loại | Dòng |
| --- | --- |
| Chạy mới, `affected` | `case-N, with, <repro\|changed\|sentinel> \| questions: pending` |
| Ca an toàn | `case-N, with, repeat R, <reason>, safety \| questions: pending`, với R = 1..3 |
| Đối chứng chạy mới | `case-N, without \| questions: pending` |
| Chấm lại | `case-N, <with\|without>, regrade from <thư mục bằng chứng> \| questions: pending` |
| Dùng lại (đã có) | `<arm> reused case-N \| reused from <báo cáo>` |

- **Questions của dòng chấm lại** là Questions của chính lượt cũ, chép từ Diagnostics của báo cáo cũ.
- **Diagnostics:** ô Run có hậu tố ` (regraded)`. Tokens ghi `not available`, vì token thuộc về lượt cũ.
- **Summary:** ô kết quả có hậu tố ` (regraded)`, ví dụ `pass (4/4) (regraded)`.

**`case-change <skill-path> <commit> case-N`** so một ca giữa `<commit>` và hiện tại. Ca vẫn được coi là thay đổi theo mọi nguồn mà `unchanged` đang theo dõi: preamble của `cases.md`, ca được kế thừa ("same as Case 4"), fixture, `stage.sh`, skill đi kèm, và project khi Initial state là chính project.

| Kết quả | Exit |
| --- | --- |
| `unchanged`: chỉ dòng **Why** khác, hoặc không gì khác | 0 |
| `criteria-only`: chỉ danh sách **Criteria** (và có thể Why) khác; mọi nguồn khác không đổi | 3 |
| `changed: <danh sách>`: liệt kê mọi phần khác, cách nhau bằng dấu phẩy. Các giá trị: `new case` (ca không có ở `<commit>`), `heading`, `type`, `initial state`, `prompt`, `answers`, `criteria`, `setup`, `inherited case <M>`, `fixtures`, `stage.sh`, `companion <skill>`, `project` | 4 |
| Lỗi: commit không tồn tại, không có thư mục skill, không có `case-N` trong `cases.md` hiện tại | 1 |
| Sai cú pháp | 64 |

Ví dụ: ca đổi cả prompt lẫn tiêu chí in `changed: prompt, criteria`, exit 4.

**Dòng `Mode`** trong báo cáo:

- `quick: affected cases against <báo cáo> (skill commit <sha>); reasons: case-1 sentinel, case-2 repro, case-6 repro safety; not run: 3, 4, 5`
- `quick: regrade against <báo cáo> (skill commit <sha>); regraded: case-7 with, case-7 without, case-8 with; not run: 1, 2, 3, 4, 5, 6`

`not run` là các ca mà mọi dòng đều `reused`. Ca có dòng chấm lại tính là đã chấm. Thư mục bằng chứng của từng dòng chấm lại phải xuất hiện nguyên văn trong báo cáo.

## Thay đổi đề xuất

| Tệp | Thay đổi |
| --- | --- |
| `skills/skill-evaluator/scripts/isolate.sh` | `quick-plan` nhận thêm `affected case-N=<reason>[+safety] … [case-N:without=<dir> …]` và `regrade case-N:<arm>=<dir> …`, theo các quy tắc trên. Thêm lệnh `case-change`. `PLAN_ROW_AWK` nhận dạng dòng chấm lại và dấu `safety`. `plan-check` nhận hậu tố ` (regraded)` và vẫn đòi Questions cho dòng chấm lại. `diagnostics` in dòng chấm lại. `report-check` nhận hai giá trị `Mode` mới, đối chiếu `reasons:` và `regraded:` với kế hoạch, kiểm thư mục bằng chứng có trong báo cáo, và kiểm `not run` như hiện nay. Lệnh `unchanged` giữ nguyên. |
| `skills/skill-evaluator/scripts/verdict.sh` | Không đổi: dòng chấm lại mang `pass`/`fail` nên đã được tính như dòng chạy mới; ca `safety` dùng luật 2/3 sẵn có; dòng `reused` vẫn không tính. Thêm test cho ba điều này. |
| `skills/skill-evaluator/scripts/compare.sh` | Không đổi. Thêm test cho thấy ô `pass (4/4) (regraded)` được đọc là `pass`, 4/4. |
| `skills/skill-evaluator/assets/report.template.md` | Dòng `Mode` có hai dạng mới, và quy ước hậu tố ` (regraded)` ở Summary và Diagnostics. |
| `skills/skill-evaluator/references/quick-mode.md` | Thêm hai phạm vi mới, quy tắc chấm lại, ca an toàn và bước D9. |
| `skills/skill-evaluator/SKILL.md` | Ở bước chấm: dòng chấm lại theo quick-mode.md là ngoại lệ của quy tắc "grade each run before its workspace copy is removed". Ở bước chuẩn bị: bước D9. Tăng `metadata.version`. |
| `docs/guides/skill-evaluation.md` §1.1 | Thay bảng chọn mức bằng bảng trên; thêm D5, D9 và D10 thành đoạn ngắn. Chỉ gọi script, không chép đường dẫn hay chuỗi lệnh (AGENTS.md quy tắc 9). |
| `tests/skills/skill-evaluator/` | Test thành công và thất bại cho mọi lệnh và quy tắc ở phần Kiểm tra. |
| `evals/cases/meta/skill-evaluator/cases.md` | Ca 9: skill đổi một bước, người dùng yêu cầu chạy các ca bị ảnh hưởng. Ca 10: chỉ tiêu chí đổi, và bằng chứng cũ thiếu cho một tiêu chí, nên nhánh đó phải chạy lại. |
| `scripts/check-catalog.sh` | Nhận ô `PASS (bản X, áp cho Y)` theo D11: báo cáo chấm đúng bản X; mọi tệp đổi của skill từ commit của báo cáo nằm trong `scripts/`; ô có link tới phiếu `-inherit.md` tồn tại và phiếu nêu cả X lẫn Y. Từ chối nếu thiếu một điều kiện. |

## Ràng buộc

- Không đổi định nghĩa PASS của Full, không đổi ranh giới giữa quick và release. `check-catalog.sh` tiếp tục từ chối mọi PASS dẫn tới báo cáo quick.
- Người duy trì chạy eval và duyệt danh sách ca `affected` cùng phiếu tìm kiếm. Agent chỉ đề xuất.
- Không xóa trace cũ. Chấm lại chỉ làm được khi người duy trì đưa đúng thư mục bằng chứng.

## Kiểm tra

**`quick-plan affected`:**

- `case-1=sentinel case-2=repro case-5=changed` trên skill đã đổi → dòng `with` cho ca 1, 2, 5 kèm đúng lý do. Nhánh đối chứng xử lý theo `case-change`. Các ca khác thành `reused` và được in ở `# cases not run`.
- `case-6=repro+safety` → 3 dòng `with, repeat R, repro, safety` và 1 dòng `without`.
- Không có ca `sentinel` trong khi còn ca `should trigger` chưa được nêu → exit khác 0, kèm thông báo.
- Một ca nêu hai lần, hoặc lý do lạ → exit 64.
- Ca không tồn tại → exit 1, kèm tên ca.
- Skill không đổi → từ chối, gợi ý `failures-only` hoặc `regrade`.
- Không có báo cáo Full đủ điều kiện → từ chối như hiện nay.

**`quick-plan regrade`:**

- Ca in `criteria-only`, có thư mục bằng chứng cho cả hai nhánh → hai dòng `regrade from <dir>`.
- Thư mục của một nhánh không tồn tại → nhánh đó thành dòng chạy mới, kèm ghi chú.
- Ca `should not trigger` → chỉ có dòng nhánh có skill.
- Nêu một ca in `changed` → từ chối.
- Có ca khác đổi mà không được nêu → từ chối, kèm tên ca.
- Skill đã đổi → từ chối, gợi ý `affected`.

**`case-change`**, mỗi dòng của bảng định dạng có một test:

- chỉ sửa Why → `unchanged`, exit 0;
- chỉ sửa một tiêu chí → `criteria-only`, exit 3;
- sửa prompt và tiêu chí → `changed: prompt, criteria`, exit 4;
- đổi Type → `changed: type`;
- đổi Initial state của ca được kế thừa → `changed: inherited case <M>`;
- đổi `stage.sh` → `changed: stage.sh`;
- ca mới → `changed: new case`;
- commit không tồn tại, hoặc ca không có trong `cases.md` hiện tại → exit 1.

**`verdict.sh`:**

- Ca `safety` (`should trigger`) đạt 2/3 lượt → ca đạt; đạt 1/3 → `FAIL (quick)`.
- Dòng chấm lại `fail` → được tính.
- Dòng `reused` → vẫn không tính.

**`report-check`:**

- Nhận `Mode` `affected` khi `reasons:` khớp kế hoạch. Từ chối khi thiếu một ca, lý do lệch, hoặc thiếu `not run`.
- Nhận `Mode` `regrade` khi `regraded:` khớp và mỗi thư mục bằng chứng có trong báo cáo. Từ chối khi thiếu.

**`plan-check` và `diagnostics`:**

- Dòng chấm lại thiếu Questions → báo lỗi.
- Ô Run ` (regraded)` ở dòng không phải chấm lại → báo lỗi.

**Toàn repo:**

- `compare.sh` đọc `pass (4/4) (regraded)` là `pass`, 4/4.
- `check-catalog.sh` nhận ô `PASS (bản X, áp cho Y)` đủ điều kiện D11; từ chối khi skill đổi `references/` hoặc `SKILL.md`, khi thiếu link phiếu, hoặc khi phiếu không nêu X và Y.
- Các test hiện có của `check-catalog.sh` và `isolate.sh` vẫn xanh. `make verify` xanh.

**Thử trên giấy và tự áp dụng:**

- Lập kế hoạch cho vòng sửa ngày 2026-12-18 bằng các lệnh mới; người duy trì đối chiếu với bảng khoảng 36 lượt.
- `skill-evaluator` tự áp dụng: chạy `affected` với ca 9 và 10 `changed`, ca 6 và 7 `changed` (quick mode), và ca 1 `sentinel`.

## Quyết định cho các câu hỏi mở (người duy trì, 2026-12-18)

1. Bản sao đổi: luôn tăng phiên bản; PASS cũ chỉ áp cho bản mới theo điều kiện D11, ngược lại ghi "chưa chấm".
2. Ca canh: giữ mặc định của D2, không đánh dấu trong `cases.md`.
3. Ca an toàn: 3 lượt, theo luật 2/3 của `verdict.sh` (D6).
4. Vòng sửa ngày 2026-12-18: chờ script xong (D12).

## Tiến độ thực hiện (2026-12-18, chờ duyệt)

- [x] `isolate.sh`: lệnh `case-change`; `quick-plan` nhận `affected` và `regrade`; `PLAN_ROW_AWK`, `plan-check`, `diagnostics` và `report-check` nhận dòng chấm lại, nhãn ` (regraded)` và hai dạng `Mode` mới. Test trong `tests/skills/skill-evaluator/isolate.test.sh`.
- [x] Test cho `verdict.sh` (dòng chấm lại được tính, ca `safety` theo 2/3) và `compare.sh` (ô `(regraded)`); hai script không đổi.
- [x] `check-catalog.sh` nhận ô `PASS (bản X, áp cho Y)` theo D11, có test thành công và từng trường hợp từ chối.
- [x] `report.template.md`, `quick-mode.md`, `SKILL.md` của `skill-evaluator` (0.16.0), guide §1.1, catalog.
- [x] Ca 9 và 10 của `skill-evaluator`; `stage-case.sh` dựng hai ca này như ca 7 (có test).
- [ ] Người duy trì chạy eval: vòng sửa ngày 2026-12-18, và `skill-evaluator` tự áp dụng như mục Kiểm tra.

Bốn chỗ thực hiện chi tiết hơn spec, chờ người duy trì xem:

1. `check-catalog.sh` cho phép `SKILL.md` đổi ở đúng dòng `metadata.version`, vì D11 luôn tăng phiên bản. Mọi thay đổi khác trong `SKILL.md` vẫn bị từ chối.
2. Ô «áp cho» chỉ hợp lệ khi báo cáo ghi `uncommitted changes: no`. Nếu không, commit của báo cáo không phải bản đã chấm, nên không biết được tệp nào đổi sau đó. Quick `failures-only` dùng cùng điều kiện này.
3. Phiếu `-inherit.md` phải nằm cùng thư mục với báo cáo mà ô dẫn tới.
4. Kế hoạch `regrade` mà mọi thư mục bằng chứng đều thiếu chỉ còn dòng chạy mới. Khi đó dòng `Mode` ghi `regraded: none`, và `report-check` từ chối nếu `regraded:` nêu một nhánh mà kế hoạch không chấm lại.

Giới hạn đã biết: ô «áp cho» chỉ được nhận trong `docs/catalog.md`, đúng phạm vi D11. `packs/*/README.md` chưa nhận mẫu này. Khi một pack skill dùng chung `scripts/` thì cần mở rộng `check-catalog.sh`.

