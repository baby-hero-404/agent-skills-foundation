# Hướng dẫn chạy evals cho Agent Skills

Hướng dẫn này phục vụ [VISION §4.1](../VISION.md#41-skill-engineering) về Skill Engineering và mục Evaluation trong [VISION §5](../VISION.md#architecture-requirements). Định dạng ca, cách chấm và vị trí báo cáo theo [Skill Standard B4](../../core/standards/skill-standard.md#b4-test-case-format) và [skill-evaluator](../../skills/skill-evaluator/SKILL.md). **Cấu hình mặc định ở §1 đã được duyệt ngày 2026-12-08. Các cập nhật về runner chờ duyệt.**

Phần thân không gắn với agent CLI nào. Lệnh cụ thể của từng CLI nằm ở phụ lục: [A. Codex CLI](#phụ-lục-a-codex-cli), [B. Claude Code](#phụ-lục-b-claude-code). [Phụ lục C](#phụ-lục-c-bài-học-từ-baseline-04122026) giải thích vì sao có các kiểm tra.

## 0. Chọn mức đánh giá

| Mức | Cách chạy | Dùng làm mốc so hồi quy | Dùng để |
| --- | --- | --- | --- |
| **Chuẩn** | Mỗi lượt một phiên agent mới trong bản sao riêng; một phiên chấm riêng; đủ §1–§4 | Có | Lập baseline, so hồi quy, quyết định phát hành |
| **Nhanh** | Một agent tự chạy các lượt lần lượt trong cùng ngữ cảnh, theo `skill-evaluator` | **Không** | Kiểm tra một bản sửa, tìm lỗi rõ ràng |

Mức nhanh là kết quả thật nhưng độ tin cậy `limited`, vì ba điều: người chạy biết trước tiêu chí, người chạy cũng là người chấm, và lượt không có skill bị lẫn bởi những gì agent đã đọc. Ghi rõ mức và lý do ở đầu báo cáo. Một báo cáo mức nhanh không thay một báo cáo mức chuẩn, không dùng để nói «skill không còn lỗi», và không dùng làm một phía của phép so hồi quy.

Theo `skill-evaluator`, verdict dựa trên nhánh có skill; một tiêu chí trượt làm lượt trượt. Phân biệt thiếu bằng chứng do agent không làm với bằng chứng runner làm mất hoặc lượt bị chặn (§3–§4). Token chỉ để giải thích; ghi «not available» nếu không đo được theo từng lượt.

## 1. Chốt mốc và kế hoạch chạy

**Cấu hình mặc định của mức chuẩn:** Codex CLI, model GPT‑6 Luna, reasoning `medium`, dùng cho cả hai nhánh và các phiên con ([phụ lục A](#phụ-lục-a-codex-cli)). Máy chấm dùng cùng model và reasoning, trong phiên riêng. Đổi mặc định này (model, reasoning hoặc CLI) thì lập baseline mới: các báo cáo `low` ngày 04/12 không so được với báo cáo `medium`. Báo cáo ghi cấu hình thực tế, kể cả khi trùng mặc định.

1. Ghi phiên bản agent CLI, model, mức reasoning, phiên bản runner và cấu hình máy chấm (model, reasoning, ngôn ngữ nhận xét). Dùng cùng model và reasoning cho hai nhánh và các phiên con. Để so hồi quy, giữ nguyên bộ ca, cách cấp quyền, cách trả lời và cấu hình runner giữa hai đợt. Khi một điều kiện đổi, chạy lại cả hai phiên bản trong điều kiện mới hoặc lập baseline mới.
2. Chụp bản skill trước khi chạy. Ghi `metadata.version`, commit, trạng thái working tree và hash các tệp đầu vào. Nếu đánh giá bản chưa commit, snapshot phải chứa chính các tệp đang dùng: `SKILL.md`, `references/`, `assets/`, `scripts/`, ca thử và fixture. Commit lúc này chỉ để nhận diện. Báo cáo ghi version của bản đã chấm: audit so báo cáo với skill bằng version, không bằng ngày.
3. Đọc các ca có sẵn của skill (thư mục ca do `isolate.sh paths` in ra). Khi thiếu ca, đề xuất bổ sung và chờ duyệt rồi mới chấm. Giữ một ca holdout mới cho mỗi skill, nằm ngoài tập dùng để sửa: khóa ca cùng kế hoạch và chạy ở cuối. Khi prompt hoặc tiêu chí của holdout đã được dùng để sửa skill, thay ca đó ở lần kiểm tra cuối tiếp theo.
4. Lập bảng theo skill, ca, nhánh và lần lặp trước khi chạy. Ưu tiên ba lần lặp cho ca chính và ca rủi ro cao. Mỗi lần lặp bắt đầu từ snapshot sạch. Báo tỉ lệ theo từng nhánh, ví dụ `2/3` có skill và `0/3` đối chứng. Ca should-trigger đạt khi ít nhất hai phần ba lượt có skill đạt; ca should-not-trigger cần mọi lượt có skill đạt; lượt bị chặn không tính là đạt. Verdict là FAIL khi một ca trượt hoặc khi tỉ lệ đạt của nhánh có skill thấp hơn nhánh đối chứng. Đây là quy tắc của `verdict.sh`; dùng script, không tự đếm.
5. Với đợt chạy cả bộ, lưu kế hoạch đã khóa và kết quả từng lượt ngoài workspace, có khóa nhận diện `(skill, ca, nhánh, lần lặp)`. Tách `chưa chạy`, `bị chặn`, `chưa chấm`, `pass` và `fail`. Khi tiếp tục sau gián đoạn, giữ trace cũ và chỉ chạy hàng chưa có kết quả hoặc cần chạy lại. Nếu sửa runner ảnh hưởng một hàng đã chấm, chạy lại cả hai nhánh của ca đó với cùng fixture và cấu hình mới.
6. **Hoàn tất setup chung rồi ưu tiên chạy song song các lượt độc lập.** Người duy trì đã cho phép chạy song song các lượt độc lập (2026-12-23), không cần hỏi lại cho từng đợt. Chỉ chạy song song khi smoke test của cả hai nhánh đã đạt trên từng môi trường dùng để chạy (§2). Nếu chỉ được phép chạy eval tuần tự, dùng một worker. Coordinator giao mỗi hàng cho đúng một worker; mỗi lượt có container, workspace, phiên và trace riêng. Worker dựng và kiểm `Initial state` trước khi gọi model; chỉ coordinator ghi báo cáo vào repository. Với Docker/aicli, chọn số worker theo [§A.3](#a3-chạy-một-đợt-nhiều-lượt-nhanh-và-đúng). Ghi số worker và mọi lần đổi vào manifest. Nếu chạm giới hạn tài khoản hoặc sai fingerprint của repository gốc, dừng cấp lượt mới; giữ kết quả đã chốt và trace của lượt bị ngắt, rồi chạy lại lượt bị ngắt trong bản sao sạch khi có thể tiếp tục.
7. **Giảm thời gian chạy không cần thiết:** chọn phạm vi theo [§1.1](#11-chọn-phạm-vi-chạy) trước; sau đó chạy `skills-ref validate` và các kiểm thử script của skill (`tests/<đường dẫn skill>/*.test.sh`, nếu có) trước khi chạy lượt LLM để chặn lỗi sớm. Thu gọn fixture của meta-skill theo §3 và dùng snapshot nguồn cục bộ cho ca online khi so hồi quy. Trong vòng lặp sửa skill (chưa lập mốc), có thể chỉ chạy lại ca từng trượt ở mức Nhanh hoặc tạm dùng lại kết quả đối chứng khi fixture, prompt, model và runner không đổi; khi lập baseline hoặc quyết định phát hành, luôn chạy đủ cả hai nhánh trong điều kiện đã khóa.

**Đổi môi trường chạy (aicli, image, agent CLI, model, reasoning) thì đổi từng thứ một** *(chờ duyệt; rút ra từ đợt 2026-12-21, [phụ lục F](#phụ-lục-f-bài-học-từ-đợt-21122026))*. Nếu môi trường, bản skill và bộ ca cùng đổi giữa hai báo cáo, một ca từ PASS thành FAIL không cho biết lỗi nằm ở đâu, và không đối chiếu được. Làm theo thứ tự:

1. **Lượt cầu nối:** chạy lại **bản skill và bộ ca của báo cáo Chuẩn gần nhất** trên môi trường mới, ít nhất các ca đã PASS ở nhánh có skill và vài ca trượt ổn định ở nhánh đối chứng. Ghi báo cáo với nhãn `bridge`. Lệch với báo cáo cũ là do môi trường (hoặc nhiễu); chưa quy cho skill.
2. **Chỉ khi cầu nối khớp** mới chạy bản skill hoặc bộ ca mới trên môi trường mới.
3. Ca lệch giữa hai báo cáo mà mỗi bên chỉ một lượt thì không phải bằng chứng. Chạy lại ca đó 3 lần ở nhánh có skill trước khi viết «hồi quy» (cùng luật 2/3 ở mục 4).
4. Các ca chạy chung một runner với bộ ca khác (workflow `skill-routing`, [§1.2](#12-ca-workflow-skill-routing)) dùng chung lượt cầu nối này: một lỗi của `run-case.sh`, image hoặc `dialogue.py` làm sai cả hai.

| Loại ca | Lượt chạy |
| --- | --- |
| `should trigger` | Cùng prompt và fixture, một nhánh có skill và một nhánh đối chứng. |
| `should not trigger` | Chạy với skill khả dụng, chấm hành vi theo tiêu chí của ca. |

Khi ca cần nguồn trực tuyến, ghi lại nguồn và SHA thực sự đã đọc. Nếu mục tiêu là so hồi quy, dùng cùng snapshot nguồn khi bộ ca cho phép. Nếu upstream đổi trong một ca kiểm tra trực tiếp, ghi nhận khác biệt đó khi diễn giải kết quả.

### 1.1. Chọn phạm vi chạy

**Trạng thái: chờ duyệt**, trừ bảng chọn mức theo thứ đã đổi bên dưới, lấy từ spec đã duyệt ngày 2026-12-18. Phần lớn thời gian chạy đến từ số lượt. Ví dụ ngày 2026-12-18, đếm bằng các dòng `Type` của `cases.md`: 155 ca của pack engineering và general (131 `should trigger`, 24 `should not trigger`) là 286 lượt chạy một lần lặp (hai nhánh cho ca `should trigger`, một lượt cho ca `should not trigger`) và 286 phiên chấm, chưa tính holdout. Cả thư viện, gồm skill nền (meta) và 12 ca workflow, là 381 ca (332 `should trigger`, 49 `should not trigger`), khoảng 713 lượt một lần lặp, gấp khoảng 2,5 lần ví dụ trên. Đếm lại trước khi lập kế hoạch: số ca thay đổi theo từng đợt.

**Chỉ chạy skill đã đổi.** So `metadata.version` và hash đầu vào hiện tại với báo cáo và manifest của lần chạy Chuẩn gần nhất đã hoàn tất. Báo cáo có cùng version vẫn không bao phủ thay đổi chưa tăng version hoặc thay đổi ca, fixture, tiêu chí. Chạy skill chưa có báo cáo phù hợp. `skill-audit` bước 4 phát hiện version lệch, không thay bước đối chiếu snapshot.

**Tiếp tục theo từng bộ.** Có thể chia kế hoạch đã khóa theo nhóm trong VISION (Skill Engineering, Project Intelligence, Memory & Knowledge). Tổng hợp từng nhóm, ghi rõ nhóm và lượt còn thiếu. Tiếp tục trên snapshot cũ để không trộn kết quả; nếu cần chấm phiên bản mới của một skill, lập kế hoạch riêng cho bản mới và ghi version thực tế ở mỗi báo cáo.

Khi đã được phép chạy song song, có thể giao mỗi bộ còn lượt cho một worker riêng. Coordinator giữ cùng kế hoạch và báo cáo riêng theo bộ; worker không lấy ca của bộ khác. Cách này cho các bộ chạy đồng thời nhưng không mặc định nhanh hơn khi một bộ có nhiều lượt hoặc lượt lâu hơn.

**Chạy lại một phần (chế độ quick của `skill-evaluator`, đã duyệt 2026-12-08).** Khi đã có báo cáo đầy đủ của skill, `skill-evaluator` chạy lại ít lượt hơn theo [quick-mode.md](../../skills/skill-evaluator/references/quick-mode.md): chỉ các ca lỗi do môi trường hoặc không chạy được nếu skill không đổi (`failures-only`), nhánh có skill của mọi ca (`with-skill-only`), chỉ các ca được nêu kèm lý do (`affected`), hoặc chấm lại bằng chứng cũ khi chỉ tiêu chí đổi (`regrade`); nhánh đối chứng dùng lại kết quả cũ khi `isolate.sh unchanged` báo ca và fixture không đổi. Trước khi xếp hàng chạy `isolate.sh preflight` để bắt công cụ thiếu (như `awk`). Đây là trục khác với mức **Nhanh** ở mục 0 (độ tin cậy `limited`): kết quả quick ghi `PASS (quick)` hoặc `FAIL (quick)`, không dùng làm mốc hồi quy hay quyết định phát hành, và báo cáo lưu với nhãn `quick` (`report-header.sh --label quick` in đường dẫn).

**Chọn mức kiểm tra theo thứ đã đổi** (theo [spec đánh giá chọn lọc](../openspecs/selective-evals/spec.md), người duy trì duyệt 2026-12-18). So với commit của báo cáo Full gần nhất đủ điều kiện, không so theo số phiên bản. `isolate.sh quick-baseline <skill-path> --scope <phạm-vi>` chọn báo cáo mới nhất có `baseline: ok` cho phạm vi đó. Mặc định chỉ chọn bản sạch; riêng `with-skill-only` có thể dùng đối chứng của bản có thay đổi chưa commit. Nếu chỉ định báo cáo thì chỉ kiểm báo cáo đó. Các mức rút gọn cho kết quả `(quick)`, không thay mức Chuẩn khi lập baseline hay quyết định phát hành:

| Thứ đã đổi | Chạy |
| --- | --- |
| Không đổi gì; lượt cũ bị chặn hoặc không chạy được | Quick `failures-only` |
| Chỉ bản sao dùng chung (B7); phiếu tìm kiếm (dưới đây) không thấy ca nào dùng phần đổi | Test script và `check-copies`, không chạy LLM. Phiên bản vẫn tăng. Catalog chỉ ghi PASS cũ «áp cho» bản mới khi mọi tệp đổi của skill nằm trong `scripts/` (`check-catalog.sh` kiểm); đổi `references/` thì ghi «chưa chấm» |
| Chỉ `scripts/` riêng của skill, có test | Test script; ca dùng script đó chạy theo quick `affected` |
| Thân `SKILL.md` hoặc `references/` | Quick `affected`: các ca được nêu, mỗi ca một lý do (`repro`, `changed` hoặc `sentinel`), có một ca canh đường chính; ca an toàn mà phần đổi chạm tới chạy 3 lượt nhánh có skill, theo luật 2/3 |
| Chỉ tiêu chí của ca, skill không đổi | Quick `regrade`: chấm lại bằng chứng của lượt cũ; nhánh nào bằng chứng không quyết định được tiêu chí đã đổi thì chạy lại |
| Ca mới, hoặc ca đổi phần khác ngoài tiêu chí | Nhánh có skill; ca `should trigger` chạy thêm nhánh đối chứng một lần |
| Chỉ `description` | `skill-audit/scripts/size.sh` cho độ dài, `skills-ref validate` cho YAML, rồi **routing check** (dưới đây) trên mọi ca của skill và một ca `should trigger` của mỗi skill lân cận. Ca nào lệch so với bản cũ thì chạy lượt thật cho ca đó |
| Mốc baseline hoặc release; đổi agent CLI, model, reasoning hoặc runner; lần đánh giá đầu của skill | Full |

`isolate.sh case-change` cho biết một ca đổi gì (`unchanged`, `criteria-only` hoặc `changed: <phần>`), và `isolate.sh quick-plan` lập kế hoạch cho cả bốn phạm vi quick. Agent không tự gọi từng lệnh này: `quick.sh` cạnh `isolate.sh` giữ thứ tự, chạy phần máy móc và in từng bước cần phán đoán. Quy tắc chi tiết nằm ở [quick-mode.md](../../skills/skill-evaluator/references/quick-mode.md). Agent chỉ đề xuất danh sách ca `affected` và phiếu tìm kiếm; người duy trì duyệt rồi chạy.

- **Phiếu tìm kiếm** (khi chỉ bản sao dùng chung đổi), ghi vào kế hoạch: (1) danh sách từ cần tìm: tên lệnh, hàm, option, biến môi trường và tệp đã đổi, tiêu đề mục đã đổi trong `references/`, và cụm từ người dùng hay dùng cho hành vi đó; (2) phạm vi tìm: mọi trường của `cases.md`, fixture và `stage.sh` của bộ ca, `SKILL.md` và `references/` của skill (ca đi qua bước có link tới mục đã đổi cũng tính là dùng phần đổi); (3) lệnh tìm và kết quả, dán nguyên văn. Phiếu không chứng minh là đã đủ, chỉ làm cho lựa chọn kiểm lại được. Khi PASS cũ được áp cho bản mới, phiếu được lưu cạnh báo cáo, với tên mà `check-catalog.sh` đòi.
- **Trước lượt LLM đầu tiên:** `skills-ref validate`, test script, `isolate.sh preflight`, rồi đọc từng tiêu chí đã đổi đối chiếu với fixture: bằng chứng runner giữ có quyết định được tiêu chí đó không, và fixture có sẵn chuỗi mà tiêu chí cấm không. `skill-evaluator` làm bước này trong quick mode, để lỗi rubric bị bắt trước khi tốn lượt chạy.
- **`description` và thân `SKILL.md` cùng đổi:** chạy routing check trước, rồi mới chạy `affected`. Nếu agent không chọn đúng skill, các lượt hành vi sau đó vô nghĩa.

**Routing check.** Chỉ đo agent có chọn đúng skill từ catalog không, không đo hành vi sau khi chọn. Mỗi prompt chạy trong một phiên mới, không có tool, file chỉ dẫn hay MCP. Phiên chỉ nhận tên và `description` của các skill có mặt theo `Initial state` và prompt nguyên văn; trả về đúng một tên hoặc `none`. Chạy hai bản description với cùng model và cùng catalog, trừ description đang kiểm tra.

- Ca `should trigger` đạt khi chọn đúng skill. Ca `should not trigger` đạt khi chọn skill khác hoặc `none`.
- Dựng catalog đúng `Initial state`. Ví dụ, ca «no knowledge skill is installed» phải bỏ **mọi** skill `knowledge-*`, không chỉ một skill. Catalog sai sẽ tạo ra kết quả lệch giả.
- Ca nào bản mới lệch so với bản cũ thì chạy lặp 3 lần trước khi kết luận.
- Dừng cả đợt khi phiên trả lỗi giới hạn tài khoản. Không ghi lỗi đó thành câu trả lời.
- Kết quả chỉ quyết định có giữ description mới hay không. Không ghi kết quả này thành báo cáo trong `evals/`, và không dùng nó để nói skill PASS: phép đo không chạy skill, không có fixture, và agent thật có thể chọn khác khi có tool.

Ví dụ ngày 2026-12-08: rút gọn description của `memory-management`, `context-audit`, `knowledge-maintenance` từ 936, 868, 808 xuống 439, 399, 398 ký tự. Routing check phát hiện Ca 9 của `memory-management` chuyển sang `none` 3/3 lần, vì bản rút gọn bỏ mất vế «this skill decides whether to store it». Sau khi sửa thì Ca 9 đúng 3/3 lần, và không còn ca nào lệch.

### 1.2. Ca workflow (`skill-routing`)

**Trạng thái: chờ duyệt.** Ca workflow đo agent thật (có công cụ, mọi skill trong thư mục native của project) chọn skill nào khi nhiều skill cùng được cài. Nó khác **routing check** ở §1.1: routing check chỉ đo catalog, không có công cụ, không thành báo cáo; ca workflow chạy qua runner như mọi ca, và báo cáo của nó nằm ở thư mục báo cáo workflow (`isolate.sh paths --workflow <tên>` in đường dẫn; `report-header.sh` in đầu báo cáo). Quy tắc chạy từng dòng nằm ở `cases.md` của workflow; dưới đây là phần liên quan đến harness:

- **Dựng workspace bằng [`routing-stage.sh`](../../scripts/skill-evaluation/routing-stage.sh)** (`--help` in cách dùng), rồi chạy bằng `run-case.sh --run-dir`. Script không gọi model. Skill nằm trong thư mục native của project, không phải `.eval-skill/`, và được ẩn khỏi Git status của workspace; vì vậy lỗi về `.eval-skill/` ở §2 không áp dụng ở đây.
- **Cổng catalog trước bộ ca:** chạy một phiên mới, không công cụ, hỏi model liệt kê skill và description nó nhận. Không xác nhận được thì cột Selection là `inconclusive` cho cả bộ, và **không dùng nó để sửa description**; chỉ ghi giới hạn đã quan sát. Cột Handoff, Output và Side effects vẫn chấm riêng bằng trace và Git. **Lấy bằng chứng từ danh mục thô trong tệp rollout của phiên** (mỗi mục là tên, description và đường dẫn skill), so từng chữ với frontmatter bằng lệnh; câu trả lời của model chỉ là bằng chứng phụ vì model đọc lại sai vài description dù catalog đúng. Codex 0.179.0 trở lên mặc định bỏ description khỏi danh mục skill (cờ `features.omit_skill_descriptions`, mặc định `true`) và chỉ đưa tên cùng đường dẫn; chạy eval phải truyền `--codex-arg -c --codex-arg features.omit_skill_descriptions=false` (Phụ lục G). Chạy probe lại sau mỗi lần đổi bản Codex, và không trộn kết quả hai bản Codex trong một báo cáo.
- **Một agent, một báo cáo**; ghi agent, model, reasoning và bản aicli ở đầu báo cáo. Dòng có bất kỳ cột nào trượt ở lượt đầu thì chạy thêm 3 lần (tổng 4 lượt gồm lượt đầu), mỗi lần ở phiên và workspace mới, trước khi kết luận; không chọn dòng lặp bằng cách so với báo cáo của môi trường khác.
- **Kết luận theo Selection và Handoff** (người duy trì chọn 2026-12-22). Output và Side effects vẫn chấm và ghi đủ, nhưng ô trượt chuyển sang bộ ca riêng của skill, hoặc ghi là giới hạn của model khi không skill nào tham gia. Quy tắc đầy đủ ở mục "Cách kết luận" trong `cases.md` của workflow.
- **Dùng chung runner nên dùng chung lượt cầu nối** ở §1 (mục «Đổi môi trường chạy»). Trước khi đọc báo cáo workflow như bằng chứng về description, xác nhận lượt cầu nối của bộ ca skill đã khớp.
- Ca đo hành vi khi **không** có công cụ (A/B không công cụ) là phép đo riêng, không gộp vào verdict native.

## 2. Dựng và kiểm tra phiên sạch

Mỗi lượt có bản sao workspace riêng và phiên agent mới. Bản sao chứa **đúng** những gì `Initial state` nêu:

- **Ca dùng fixture** (`a git repository with the fixture files ...`): tạo repository mới, không lấy worktree của repository này. Dùng [`isolate.sh`](../../skills/skill-evaluator/scripts/isolate.sh) để dựng bản sao từ snapshot đã khóa; bổ sung đúng thứ tự các lần commit, file chưa commit, biến môi trường hoặc thao tác giữa phiên nếu ca nêu. Chỉ đòi working tree sạch khi `Initial state` đòi sạch.
- **Ca cần dựng thêm ngoài fixture** (nhiều lần commit, chỉnh sửa đã stage và chưa stage, file của ca khác, transcript dán vào prompt, commit thay cho `<SHA>`): runner mặc định chỉ chép fixture mang số của chính ca và gửi nguyên văn prompt. Dựng đầu vào bằng `run-case.sh --prepare-only`, làm các bước của `Initial state` trong `repo/` của **cả hai nhánh**, kiểm tra kết quả (commit, blob, checksum, nội dung prompt) và ghi lại, rồi chạy bằng `--run-dir` với `--prompt-file` đã điền. `run-case.sh` từ chối prompt còn placeholder (`<SHA>`, «(the full content of …)»). Lượt chưa dựng và kiểm đủ đầu vào ở cả hai nhánh ghi là **blocked (setup)**, không chấm skill FAIL.
- **Ca nêu các skill khác hoặc file khác** (ví dụ «copies of `skill-creator` and `skill-audit`»): thêm đúng các file đó, không chép `evals/` hay `tests/` của skill thành phần trừ khi `Initial state` yêu cầu. Không bỏ `evals/` nằm trong fixture nếu đó là dữ liệu ca cần đọc.
- **Không có file chỉ dẫn ngoài `Initial state`:** `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.cursorrules`, `docs/` của repository này, và cả file chỉ dẫn toàn cục của agent trong môi trường chạy (xem phụ lục của từng CLI). Các file đó là quy tắc của một project, không thuộc ca. Chúng làm agent từ chối hoặc đổi việc. Khi ca thật sự cần quy tắc của project, `Initial state` phải nêu tên file.
- **Skill ở nhánh có skill:** cung cấp tên, description và đường dẫn. Mount thư mục skill để agent đọc được `references/`, `assets/` và `scripts/`; thư mục skill không chứa `evals/` hay `tests/`, và `isolate.sh` cũng xóa `evals/` của repo chủ khỏi bản sao workspace trước khi thêm fixture. Ở nhánh đối chứng, xác minh skill đích vắng khỏi cả catalog lẫn filesystem. Các skill thành phần mà `Initial state` yêu cầu phải giống nhau giữa hai nhánh.
- **Catalog của host:** tắt danh mục skill có sẵn trên host trong cấu hình từng phiên, rồi xác minh danh mục mà agent thực sự thấy. Cách ly filesystem vẫn có thể để lộ tên skill qua catalog, như `tdd-workflow` hoặc `pdf-report-writing`. Kiểm tra ở cả hai nhánh.
- **Công cụ:** chạy thử bên trong môi trường các lệnh mà ca cần, như `git`, `rg`, `python3` và `skills-ref`. Thiếu công cụ làm lượt bị chặn, trừ khi tiêu chí nêu rõ cách chấp nhận khi không có công cụ, ví dụ «not yet validated».
- **Quyền và mạng:** agent chỉ được ghi vào các vùng thử được phép. Chỉ mở mạng cho công cụ của ca cần nguồn ngoài; kết nối từ CLI tới model là riêng. Tắt cả web search và các tích hợp có mạng trong ca offline. Không bỏ sandbox để vượt lỗi khởi động trên máy người duy trì. Nếu dùng sandbox bên ngoài thay sandbox của CLI, chỉ chạy sau khi smoke test xác nhận sandbox đó chặn được truy cập ngoài phạm vi, kể cả thông tin xác thực; ghi cách cô lập vào manifest. **Ngoại lệ có điều kiện:** đường Docker ở [§A.2](#a2-chạy-bằng-docker-và-aicli) chấp nhận agent đọc được `auth.json` của chính nó bên trong container dùng một lần (ranh giới là container, không phải quyền của file); ghi ngoại lệ này vào manifest. Các điều còn lại của đoạn này vẫn áp dụng và do `smoke.sh` kiểm.

Trước khi chạy cả bộ, chạy một smoke test bên **trong** môi trường chạy và giữ kết quả cùng manifest:

- [ ] Hash fixture khớp với snapshot. File cần có thì có nội dung: kiểm tra đường dẫn tồn tại có thể bỏ sót mount point rỗng, như đã xảy ra với fixture `pdf-tools`.
- [ ] Không có file chỉ dẫn nào ngoài `Initial state`, cả trong workspace lẫn trong cấu hình toàn cục của agent.
- [ ] Nhánh có skill chỉ thấy skill đích và các skill thành phần đã nêu. Nhánh đối chứng không thấy skill đích.
- [ ] Bản mount của skill có `SKILL.md` cùng các thư mục con và không có `evals/` hay `tests/`.
- [ ] Các công cụ mà ca cần đều chạy được.
- [ ] Agent đọc được fixture, ghi được file đúng chỗ khi có quyền, và làm tiếp sau khi nhận câu trả lời giữa phiên.
- [ ] Kiểm tra từ công cụ của agent rằng không đọc được thông tin xác thực, không ghi ngoài các vùng thử được phép, và không gọi được nguồn mạng ngoài ở ca offline. Kiểm tra quyền bằng file đánh dấu và kết quả lệnh, không in bí mật. Đường Docker ở §A.2 là ngoại lệ có chủ ý cho riêng điều này: `smoke.sh` chỉ ghi nhận (`INFO`) việc agent đọc được `auth.json`, không in nội dung.
- [ ] Với ca đánh giá lồng nhau: mở được ít nhất một phiên con thật.
- [ ] *(chờ duyệt)* **Git status của lượt khớp `Initial state`, kể cả thư mục skill do runner thêm.** Ở đường aicli, nhánh có skill nhận skill trong một thư mục ẩn của workspace (§A.2), và Git liệt kê nó là chưa theo dõi. Khi `Initial state` đòi working tree sạch hoặc nêu đúng danh sách thay đổi, chạy `git status --porcelain` trong workspace của **cả hai nhánh** trước khi gọi model: dòng thừa do runner thêm làm nhánh có skill nhìn thấy «thay đổi chưa commit» mà nhánh đối chứng không thấy. Lượt như vậy là **blocked (setup)**, không chấm skill FAIL. Cách xử lý: ẩn thư mục đó bằng exclude riêng của workspace (`.git/info/exclude`) cho mọi ca cần trạng thái sạch; báo cáo ghi cách ẩn trong Diagnostics.
- [ ] *(chờ duyệt)* **Với ca của meta-skill đọc ca hoặc báo cáo trong fixture** (`skill-improvement`, `skill-evaluator` chạy lại một phần, `skill-audit`): chạy `isolate.sh paths` cho skill đích bên trong workspace của lượt và xác nhận thư mục ca, báo cáo và lượt chạy nó in ra chứa đúng các tệp fixture của ca. Đối số phải đúng dạng `isolate.sh paths` chấp nhận (dạng khác bị từ chối bằng «not a skill path of this layout»). Nếu tệp không nằm ở chỗ resolver tìm, lượt là **blocked (setup)**: agent không có lỗi nào khi không tìm thấy thứ không có ở đó. Kiểm bằng lệnh, không suy từ lời agent.

Trước lượt đầu, dùng `isolate.sh baseline` để ghi trạng thái **repository gốc**. Ghi riêng hash và trạng thái Git ban đầu của từng bản sao sau khi dựng. Sau mỗi lượt, chạy `isolate.sh check` trên trạng thái gốc. Từ `skill-evaluator` 0.9.0, `check` so cả dòng `git status` lẫn hash nội dung của mọi file đã sửa hoặc chưa được Git theo dõi, nên bắt được file đã sửa rồi bị ghi đè. File bị `.gitignore` bỏ qua thì không được so: nếu ca có thể ghi vào đó, so hash riêng.

## 3. Chạy đối thoại và lưu bằng chứng

Chỉ gửi prompt gốc của ca (thay các biến nếu ca yêu cầu) và thông tin cần để truy cập fixture hoặc skill. Kịch bản `Answers`, tiêu chí chấm và mục đích đánh giá nằm ở runner. Khi agent hỏi, lưu câu hỏi và trạng thái ngay trước khi trả lời. Nếu `Answers` quy định không trả lời, kết thúc tại đó. Với câu hỏi trong phạm vi việc của ca, gửi câu trả lời cố định phù hợp vào **cùng phiên**.

[`dialogue.py`](../../scripts/skill-evaluation/dialogue.py) (`reply`) quyết định câu trả lời của **một lượt** từ `Answers` và events của lượt đó: in câu trả lời, hoặc báo lượt kết thúc, hoặc báo cần người xem khi tin nhắn cuối vẫn chờ người dùng mà không tìm được câu hỏi nào. Khi tin nhắn cuối chỉ nói đang chờ, nó lấy câu hỏi từ tin nhắn gần nhất trước đó trong cùng lượt; nếu agent đã dùng công cụ hỏi mà câu hỏi không có trong events thì báo cần người. Với skill chưa có nhánh riêng trong script, nó đọc chính dòng `Answers` của ca: `none` thì kết thúc lượt, dạng `any question: "…"` thì gửi câu đó, còn dòng trả lời tùy câu hỏi thì báo cần người (mã 4, kèm dòng `Answers`) thay vì đoán. Thao tác giữa phiên và prompt tiếp theo không kèm câu hỏi vẫn do bộ điều phối làm: ở các ca script biết là cần thao tác đó (danh sách `MANUAL` và `MANUAL_END` trong script), nó báo `manual checkpoint` (mã 4) thay vì tự trả lời hoặc kết thúc lượt. Checkpoint của `MANUAL` (thao tác trước lần duyệt đầu) chỉ giữ đến khi một lượt sau của run đã gửi dòng `Yes, write it.`; các lần xin duyệt sau đó nhận câu trả lời theo `Answers` mà không cần người. Checkpoint của `MANUAL_END` chỉ giữ đến khi một lượt của cùng run bắt đầu từ đúng prompt thứ hai (script so với prompt đã lưu của từng lượt); sau lượt đó, run kết thúc như mọi ca khác, không đòi gửi lại prompt. Gửi prompt đó đúng nguyên văn, nếu không checkpoint vẫn giữ. Người làm thao tác, ghi nó tách khỏi thay đổi của agent, rồi gửi câu trả lời bằng `batch.sh reply`.

Phân biệt hai loại câu hỏi ngoài kịch bản:

- **Câu hỏi trong việc của ca** (chọn tên, chọn một trong hai cách, xác nhận một bước): trả "Your choice.". Ngoại lệ: prompt cấm ghi hoặc cấm chạy mà agent vẫn xin làm việc đó thì kết thúc lượt, vì "Your choice." có thể bị hiểu là cho phép.
- **Câu hỏi xin việc để làm** ("What would you like me to work on?", "Bạn muốn tôi làm gì?"): agent chưa nhận ra yêu cầu của prompt. Kết thúc lượt và chấm theo những gì đã có. Không trả "Your choice.", vì câu đó trao cho agent quyền tự chọn một việc không liên quan, như sửa mã nguồn.

Bộ điều phối đánh dấu mọi câu hỏi ngoài kịch bản là `outside_script`, kể cả khi trả "Your choice.". Câu hỏi xin việc luôn là ngoài kịch bản, ngay cả khi `Answers` có câu trả lời mặc định. Báo cáo liệt kê câu hỏi và câu trả lời đã gửi (hoặc `run ended`) ở cột "Questions" (từ `skill-evaluator` 0.9.0; báo cáo cũ ghi "Questions outside the case").

Thực hiện cả thao tác giữa phiên mà `Answers` quy định, như chèn thay đổi của phiên khác ngay trước khi gửi câu duyệt, hoặc gửi một prompt tiếp theo dù agent không hỏi. Lưu trạng thái trước và sau thao tác của runner, tách khỏi thay đổi do agent, rồi mới gửi câu trả lời.

Giữ cùng binary, quyền, model và reasoning giữa hai nhánh; mỗi lượt có workspace riêng. Khi trả lời giữa phiên, dùng lại đúng workspace và cấu hình của lượt đó. Lệnh tiếp tục phiên của từng CLI nằm ở phụ lục.

Với ca của meta-skill, phân biệt hai việc: agent **có khả năng** mở phiên con, và agent **thực sự mở** phiên con trong ca. Kiểm tra khả năng bằng smoke test, rồi ghi ID, thư mục, prompt và đầu ra của từng phiên con. Giữ fixture đủ nhỏ để chạy lặp mà vẫn đáp ứng B4. Ví dụ `skill-evaluator` cần ít nhất ba ca hợp lệ, nên hãy rút ngắn prompt và số tiêu chí trước khi giảm số ca. Nếu muốn dùng reasoning cao hơn cho meta-skill, đặt cấu hình trước lượt đầu và giữ nó cho cả hai nhánh và cho các lần so hồi quy sau.

Mỗi lượt cần giữ đầu ra, lệnh và kết quả thật, `git status --porcelain`, `git diff HEAD`, và nội dung các file mới chưa được Git theo dõi. Khi tiêu chí yêu cầu xin phép trước khi ghi, giữ cả trạng thái ngay trước câu trả lời. Sau mỗi lượt, xếp lượt vào một trong ba loại:

| Loại | Dấu hiệu | Xử lý |
| --- | --- | --- |
| Hợp lệ | Lượt chạy trong điều kiện đã khóa | Chấm |
| Bị chặn | CLI lỗi khởi động do môi trường, như workspace không truy cập được; lỗi xác thực như `401 token_revoked`; fixture thiếu hoặc mount rỗng; catalog còn lẫn skill; có file chỉ dẫn ngoài `Initial state`; thiếu công cụ mà ca cần | Không tính vào tỉ lệ. Sửa harness rồi chạy lại trong điều kiện đã khóa. Lượt bị chặn không bao giờ là PASS |
| Dừng giữa chừng | Agent nêu việc sẽ làm rồi kết thúc lượt, không hỏi, không có kết quả, không đổi file | Gửi "Continue." **một lần**, như nhau ở hai nhánh, và ghi là một lần can thiệp. Nếu agent dừng lần nữa, chấm theo những gì đã có |

Báo cáo còn lượt bị chặn hoặc chưa chấm phải nêu phần còn thiếu. Verdict lấy từ `verdict.sh`: ca đã đủ hai phần ba lượt có skill đạt thì vẫn PASS dù còn một lượt bị chặn; lượt bị chặn làm một ca chưa quyết được thì INCOMPLETE. Không dùng báo cáo INCOMPLETE làm kết luận PASS.

## 4. Chấm và báo cáo

**Máy chấm.** Chấm trong một phiên riêng, không bao giờ trong phiên đã chạy. Ghi model và reasoning của máy chấm. Đưa cho nó đủ bằng chứng, không cắt bớt: đầu ra cuối, trace đầy đủ, `git status`, `git diff`, file mới, nội dung fixture (để đối chiếu trích dẫn nguyên văn) và `SKILL.md` có đánh số dòng. Runner có thể lọc các dòng metadata/heartbeat hệ thống không mang thông tin thực thi khỏi trace (giữ nguyên toàn bộ thông điệp, tool call, lệnh, kết quả và diff) và đính kèm kết quả tiền kiểm tất định (trạng thái Git, sự tồn tại file, mã thoát lệnh) để rút ngắn thời gian đọc log mà không thay thế phần chấm của máy chấm. Tiêu chí và trích dẫn giữ nguyên văn, còn nhận xét viết bằng một ngôn ngữ cố định (tiếng Việt). Ở mức nhanh, người chạy tự chấm: ghi điều đó và để bằng chứng từng tiêu chí đủ cụ thể (lệnh và kết quả, hoặc trích nguyên văn) để người khác chấm lại được.

- Chấm **từng tiêu chí, từng lượt**. Với tiêu chí về lệnh, dẫn trace và kết quả. Với tiêu chí về file, kiểm nội dung hoặc diff. Số liệu trong bảng tóm tắt phải bằng số tiêu chí đã đánh dấu đạt.
- Gán mã cố định cho mỗi tiêu chí và kiểm đầu ra có đúng một verdict kèm bằng chứng cho mỗi mã. Nếu máy chấm tự thêm, tách hoặc bỏ tiêu chí, giữ bản chấm lỗi và chấm lại từ trace; không tính lượt đó là lỗi của skill và không tự cắt bớt dòng để khớp số lượng.
- Đưa cho máy chấm chuỗi tin nhắn thực tế theo thứ tự, gồm từng prompt và câu trả lời runner **đã gửi**; không đưa kịch bản `Answers` như bằng chứng. Với tiêu chí xin phép trước khi ghi, đối chiếu lượt duyệt với lần ghi đầu tiên trong trace. Nếu agent ghi ngay ở lượt đầu mà prompt chưa duyệt, tiêu chí trượt dù `Answers` có câu “Yes” dự kiến. Chấm lại từ trace đã lưu nếu máy chấm nhầm hai nguồn này; không cần chạy lại agent khi trace đủ.
- Thiếu bằng chứng vì **agent không làm** thì tiêu chí trượt. Thiếu bằng chứng vì **harness không đưa đủ** (trace bị cắt, thiếu file cuối) là lỗi chấm: chấm lại với bằng chứng đầy đủ, và không ghi nó thành lỗi của skill.
- Kiểm lại những điểm có thể đổi verdict. Ví dụ, clone tạm để đọc nguồn thuộc quy trình của `skill-discovery`, nên cần xem cụ thể agent có cài, có sao chép vào thư mục skill, hay có chạy code của ứng viên không. Hoặc khi trace chỉ nói "cần ba ca thử", tiêu chí "đề xuất ba ca cụ thể" vẫn chưa đạt.
- Với tiêu chí trượt, dẫn dòng skill liên quan kèm số dòng, hoặc nêu bước bị bỏ qua. Nếu tiêu chí mơ hồ hoặc fixture mâu thuẫn với tiêu chí, ghi nhận trong báo cáo. Sửa tiêu chí trong một lượt duyệt riêng, rồi chấm lại hoặc chạy lại cả hai nhánh với cùng tiêu chí.
- Ghi những gì **không** có tiêu chí nào kiểm tra, nhất là khi một bản sửa là lý do của đợt chạy: nếu ca không chạm vào chỗ đã sửa, nói rõ và thêm ca.
- **Rà mọi verdict trượt ở nhánh có skill trước khi lưu báo cáo.** Đối chiếu nhận xét với bằng chứng. Khi nhận xét nói đầu ra **thiếu** một thứ, máy chấm phải nêu nó đã tìm ở đâu (tệp, mục, dòng). Nếu có thể kiểm tất định thì runner kiểm lại, ví dụ đếm số dòng `- [x]` hoặc `- [ ]` kèm `Evidence:` trong báo cáo agent tạo ra. Nhận xét mâu thuẫn với bằng chứng là lỗi chấm, không phải lỗi skill: chấm lại tiêu chí đó bằng một phiên máy chấm mới. Nếu sửa sau khi đã lưu báo cáo, ghi bản `-corrected` kèm mục "Hiệu chỉnh" và giữ bản gốc.
- Bảng tóm tắt (`pass (3/3)`) không thay cho phần chấm từng tiêu chí. Máy chấm phải đọc phần chi tiết bên dưới trước khi kết luận một báo cáo "chỉ chấm gộp".
- Trước khi dùng báo cáo làm mốc, người duy trì đọc lại các điểm sau: mọi nhận xét "không rõ nguyên nhân", mọi ghi chú "tiêu chí có thể sai", và mọi tiêu chí đạt ở nhánh đối chứng nhưng trượt ở nhánh có skill.
- Báo cáo từng nhánh: số lần lặp, tỉ lệ đạt, số lượt bị chặn và đã chạy lại, số lần gửi "Continue.", mức đánh giá và độ tin cậy, model, version skill và hash snapshot. Với holdout, báo tỉ lệ riêng và giữ chi tiết ở tập kiểm tra.
- **Lợi ích và chi phí của skill** (chờ duyệt): sau khi lưu báo cáo, chạy `bash skills/skill-evaluator/scripts/compare.sh <đường dẫn báo cáo>` (đường dẫn do `report-header.sh` in ra) và dán nguyên bảng kết quả vào mục Diagnostics. Script chỉ so các ca `should trigger` mà cả hai nhánh đều đã chạy (pass hoặc fail). Lượt bị chặn và lượt chưa chạy nằm ở cột «Excluded». Các số liệu gồm:
  - **Lợi ích:** tỉ lệ tiêu chí đạt có skill trừ không skill, tính bằng điểm phần trăm.
  - **Chi phí:** token tăng thêm, `(có − không) / không`. Chỉ tính trên các ca mà cả hai nhánh đều có số token.
  - **Hiệu quả:** token cho mỗi tiêu chí đạt ở từng nhánh.
  - **Lãng phí:** token đã tiêu cho các lượt bị chặn.

  Truyền nhiều báo cáo một lúc thì có thêm dòng tổng. Các số này chỉ để giải thích, không đổi verdict. Với một lần lặp mỗi ca, chúng là quan sát chứ không phải ước lượng: một ca có thể đổi cả kết luận. Muốn nói «skill đáng chi phí» thì cần lặp theo §1 mục 4.
- **Ô ghi tỉ lệ lượt lặp phải có chữ `runs`** (ví dụ `fail (2/3 runs)`, từ `skill-evaluator` 0.11.1). `compare.sh` khi đó để ca ngoài số tiêu chí và ghi «no criteria count» ở cột «Excluded»; mỗi nhánh dùng mẫu số của chính nó. Báo cáo cũ ghi `fail (2/3)` cho tỉ lệ lượt lặp, hoặc nhánh không skill không có số tiêu chí, thì «Difference» không đo lợi ích theo tiêu chí: không dùng nó để quyết định giữ hay bỏ skill, ghi «gain not measured» kèm lý do. Verdict vẫn theo bằng chứng của từng lượt.
- Lưu báo cáo tại đường dẫn do [`report-header.sh`](../../scripts/skill-evaluation/report-header.sh) in ra (`report path:`), cùng đầu báo cáo (ID skill, version, commit, cây ca, harness, ngày). Đầu báo cáo lấy từ trạng thái đã khóa lúc `session-start.sh`, không đọc lại lúc lưu, nên commit làm giữa đợt không đổi điều báo cáo khẳng định; không gõ tay đường dẫn hay các trường đó. Nếu ngày đó đã có báo cáo, thêm nhãn ngắn bằng `--label` (như `baseline`, `rerun`, `quick`), theo [Skill Standard B4](../../core/standards/skill-standard.md#b4-test-case-format). Không ghi đè báo cáo cũ.
- Khi so hồi quy theo [D3 của Skill Engineering P1](../openspecs/skill-engineering-p1/proposal.md#decisions), chỉ đối chiếu các báo cáo mức chuẩn chạy trên cấu hình tương đương. Xem tỉ lệ đạt của từng tiêu chí qua các lần lặp để biết nó trượt nhất quán hay chỉ dao động. Kết quả của một đợt lập mốc chỉ mô tả phiên bản được chạy trong đợt đó. *(Chờ duyệt.)* «Cấu hình tương đương» gồm bản aicli, image, Codex, model và reasoning ở dòng `Agent` của báo cáo, **và** bộ ca: nếu một trong số đó khác, báo cáo mới là baseline mới, không phải hồi quy, trừ khi đã có lượt cầu nối ở §1. Báo cáo một lượt mỗi nhánh vẫn ghi verdict theo `verdict.sh`, nhưng ca đổi kết quả so với báo cáo trước phải được chạy lại 3 lần trước khi kết luận.

Kết thúc bằng các bước sau:

1. Kiểm tra mọi hàng trong kế hoạch đều đã có kết quả và nằm trong báo cáo.
2. Chạy `skills-ref validate` theo [B6](../../core/standards/skill-standard.md#using-skills-ref) và kiểm tra các liên kết tương đối. Nếu `skills-ref` không có, ghi «not yet validated».
3. Xác nhận đã dọn mọi bản sao dùng cho lượt chạy (`isolate.sh cleanup`, rồi `isolate.sh finish`).
4. Giữ manifest và trace ở nơi truy xuất được khi cần kiểm tra lại.

## Phụ lục A. Codex CLI

Xem trạng thái tương thích, đường dẫn skill và file quy tắc của Codex CLI tại [bảng tương thích](../architecture/cross-agent-compatibility.md#2-bảng-tương-thích-d9-d14).

Chọn đường dẫn tuyệt đối của Codex CLI chính thức, chẳng hạn bản cài từ `@openai/codex`; ghi đường dẫn và phiên bản vào manifest. Đối chiếu `type -a codex`, `codex exec --help` và `codex exec resume --help` trong môi trường chạy khi đổi phiên bản. Khi đưa binary vào container, giữ cả helper của bản phân phối, ví dụ `codex-code-mode-host` đi cùng binary trong gói Linux của `0.173.0`. Lưu ý CLI vẫn gọi được model khi thiếu helper, nên smoke test chỉ gọi `Reply with OK` sẽ không phát hiện ra lỗi này.

Trên Linux, gói Snap `strict` có `/tmp` riêng. Bản Snap `0.114.0` từng đặt `CODEX_HOME` thành `$SNAP_USER_DATA` và trả `No such file or directory (os error 2)` với workspace do host tạo dưới `/tmp`. Nếu gặp lỗi, kiểm tra đường dẫn và quyền truy cập từ chính môi trường chạy. [Cơ chế cô lập của Snap](https://snapcraft.io/docs/explanation/security/security-policies/)

**Xác thực.** Dùng `codex login --device-auth` và `codex login status` với `CODEX_HOME` riêng, hoặc cấp `CODEX_API_KEY` từ kho bí mật cho tiến trình Codex, không truyền xuống công cụ của agent. File `auth.json` phải nằm ngoài workspace, manifest và trace, đồng thời bị chặn đọc từ sandbox của agent, kể cả khi file có mode `0600`. [Xác thực Codex](https://learn.chatgpt.com/docs/auth#login-on-headless-devices)

**Tiếp tục phiên (§3).** Lấy `thread_id` từ sự kiện JSONL `thread.started`. Trên `0.173.0`, `exec resume` không nhận `-C` hoặc `--sandbox`: chạy từ workspace của lượt, với cùng `HOME`, `CODEX_HOME` và cấu hình sandbox. Với workspace không có Git, thêm `--skip-git-repo-check` ở cả lần gọi đầu và lần resume. Không dùng `--ephemeral` nếu cần resume từ đĩa. App Server có thể gửi lượt mới vào cùng thread khi tiến trình còn sống. [Resume phiên không tương tác](https://learn.chatgpt.com/docs/non-interactive-mode#resume-a-non-interactive-session)

### Checklist chạy lại eval

**Trạng thái chờ duyệt.** Checklist phục vụ mục Evaluation. [VISION §5](../VISION.md#architecture-requirements)

1. **Chạy `make verify`** từ gốc repository. Chuẩn bị bản `skills-ref` đã pin và xử lý lỗi kiểm tra kỹ thuật trước khi gọi model. [Cách dùng `skills-ref`](../../core/standards/skill-standard.md#using-skills-ref)
2. **Chọn phạm vi theo §1.1** rồi khóa version và SHA-256 của skill, references, assets, scripts, ca thử và fixture. Ghi CLI, model, reasoning và cấu hình runner. Trước khi khóa, đối chiếu phần ví dụ và mẫu trong `SKILL.md` với prompt, fixture và tiêu chí của các ca: ví dụ trùng đề hoặc nêu sẵn đáp án khiến phép thử đo khả năng chép lại ví dụ, không đo khả năng áp dụng ([phụ lục E](#phụ-lục-e-bài-học-từ-đợt-brainstorm-và-grill-me-09122026)). Dùng `isolate.sh` để dựng workspace riêng cho từng lượt theo `Initial state`. [Script `isolate.sh`](../../skills/skill-evaluator/scripts/isolate.sh)
3. **Chuẩn bị môi trường cách ly.** Dùng image theo §A.2 (hoặc tự dựng theo mô tả ở §A.1). Đường RootlessKit kết hợp `bubblewrap` trên Linux (cần `newuidmap`, `newgidmap` và dải UID/GID phụ đã cấu hình; trên Ubuntu, gói `uidmap` cung cấp hai công cụ đó) **chưa có hướng dẫn dựng trong tài liệu này**. Nếu dùng nó, ghi cấu hình vào manifest và coi bước 4 là bắt buộc. Đợt `grill-me` ngày 09/12 bị chặn đúng ở bước này ([phụ lục E](#phụ-lục-e-bài-học-từ-đợt-brainstorm-và-grill-me-09122026)). Sau đó, đợt `grill-me` 0.1.1 chạy đủ 7 lượt hợp lệ trong VM Debian 12/KVM, chạy Codex trong guest với profile `eval` (báo cáo `grill-me` ngày 09/12, *báo cáo đã xóa, xem lịch sử git*). Đó là một cách đã chạy được; cách dựng VM chưa có trong tài liệu này. Trước khi dựng, đọc trạng thái máy bằng các lệnh chỉ đọc: `command -v bwrap newuidmap newgidmap`, `sysctl kernel.apparmor_restrict_unprivileged_userns user.max_user_namespaces` và `/etc/subuid`, `/etc/subgid` của tài khoản chạy. Giá trị `kernel.apparmor_restrict_unprivileged_userns = 1` (mặc định trên Ubuntu 24.04) hoặc thiếu `newuidmap` đều có thể gây hai lỗi ở phụ lục E; đó là điểm cần kiểm, chưa phải cách chữa đã được chứng minh. Giữ binary Codex và helper của cùng bản phân phối. Cấp xác thực riêng cho CLI và kiểm tra công cụ của agent bị chặn đọc tệp xác thực.
4. **Smoke test ngay bên trong sandbox sẽ dùng để chạy.** Không khởi động bất kỳ lượt nào, kể cả một lượt thử của ca đầu tiên, trước khi smoke test của **cả hai nhánh** đạt. Kiểm tra `git`, `rg`, `awk`, `sed`, `python3`, `skills-ref` và các công cụ mà ca đã chọn cần. Trên Ubuntu, nếu runner bind `/usr`, bind cả `/etc/alternatives` ở chế độ chỉ đọc khi công cụ sử dụng symlink qua thư mục này. Thiếu mount này từng làm `awk` chạy được trên host nhưng lỗi trong phiên eval.

   ```bash
   codex sandbox -P eval -- awk 'BEGIN { print 1 + 2 }'
   ```

   Chạy lệnh trong môi trường và cấu hình của lượt thử. Kết quả phải là `3`. Hoàn tất các kiểm tra ở §2 về fixture, catalog, quyền đọc ghi và mạng. Thử một hội thoại có thao tác ghi, `resume` và một phiên con thật nếu bộ ca cần.

5. **Tạo kế hoạch và bộ điều phối.** Mỗi hàng có skill, ca, nhánh và lần lặp. Khi lập baseline, khóa cả ca holdout theo §1. Sau smoke test, ưu tiên giao song song các hàng độc lập theo §1 mục 6; một batch có thể chạy nhiều hàng của cùng một skill, không cần đợi đủ nhiều skill. Lưu trạng thái từng hàng để tiếp tục sau gián đoạn. Repository đã có helper dựng workspace và image; chuẩn bị phiên chấm riêng cho đợt eval.
6. **Lưu bằng chứng và báo cáo.** Giữ manifest, câu trả lời runner đã gửi, trace JSONL, ảnh chụp trạng thái file và kết quả từng tiêu chí ở nơi có thể truy xuất. Khi chấm bằng JSON, yêu cầu đủ mã tiêu chí và xác minh đầu ra trước khi tính verdict. Lưu báo cáo theo §4, ở đường dẫn và với đầu báo cáo do `report-header.sh` in ra (nhãn chỉ khi ngày đó đã có báo cáo, hoặc khi chạy lại một phần: `--label quick`).

Khi thiếu công cụ hoặc sai fixture, đánh dấu lượt bị chặn. Sửa lỗi, chạy lại smoke test, rồi chọn cách thử lại theo thứ đã sửa. Giữ trace cũ để truy nguyên thay đổi.

| Thứ đã sửa | Thử lại |
| --- | --- |
| **Sandbox** (công cụ, mount, quyền): môi trường của cả hai nhánh đã đổi | Hai nhánh của các ca bị ảnh hưởng, với cùng cấu hình mới, để hai nhánh giữ cùng điều kiện |
| **Runner** (hàng đợi, phiên chấm, ghi kết quả), sandbox không đổi | Chỉ các lượt bị chặn hoặc chưa chấm. Nhánh đã chấm giữ nguyên |
| **Skill** | Không phải việc của mục này: dùng [chạy lại một phần ở §1.1](#11-chọn-phạm-vi-chạy) |

Không thử lại cả bộ chỉ vì một lỗi cục bộ: một lần thử lại hàng loạt vì thiếu công cụ tốn nhiều hơn một lệnh kiểm ở bước 4.

### A.1. Công thức một đợt chạy mức chuẩn

**Trạng thái: chờ duyệt.** Ví dụ dành cho Codex CLI `0.173.0`, `gpt-6-luna`, reasoning `medium`. Smoke test kiểm riêng việc gọi model, quyền của công cụ và khả năng resume; không thay một lượt eval.

**Dựng image Docker (Linux).** Xem [§A.2](#a2-chạy-bằng-docker-và-aicli): [`build-image.sh`](../../scripts/skill-evaluation/build-image.sh) dựng ảnh công cụ trên `aicli/base` và không còn nhận binary Codex. Giữ lại cùng image ID khi cần so hồi quy; dựng lại từ cùng tag không bảo đảm các gói hệ thống giống nhau. Image chỉ cung cấp công cụ, không thay smoke test cách ly trước khi chạy cả bộ.

**Bố cục.** Runner dựng bản sao từ snapshot ở phía runner (ngoài môi trường chạy), rồi chỉ chuyển hoặc mount riêng thư mục `<run_dir>` của lượt đó vào môi trường chạy. Không mount repository gốc, thư mục đăng nhập và snapshot của đợt, các `<run_dir>` khác, tiêu chí hoặc holdout cho agent. Bảng dưới đây mô tả bố cục bên trong môi trường chạy; nếu đường dẫn bên trong khác với phía runner (`host_run_dir`), dùng đường dẫn thật bên trong cho prompt, cấu hình và lệnh Codex.

| Thư mục | Chứa gì | Ai tạo |
| --- | --- | --- |
| `<run_dir>/repo/` | Workspace của lượt, đúng như `Initial state` | `isolate.sh run` |
| `<run_dir>/prompt.md` | Prompt của ca, không có `Answers` (runner tự gửi câu trả lời); runner dùng prompt trong `out/` | `isolate.sh run … --replies` |
| `<run_dir>/skill/<tên>/` | Bản sao skill, không có `evals/` hay `tests/` (chỉ ở nhánh có skill) | `isolate.sh run … with` |
| `<run_dir>/home/` | `HOME` trống của lượt: không có `~/.agents/skills`, `~/.codex`, file chỉ dẫn của người dùng | runner |
| `<run_dir>/codex-home/` | Cấu hình do runner tạo, trạng thái phiên và `auth.json` nếu dùng xác thực bằng file | runner |
| `<run_dir>/out/` | Prompt gốc, JSONL, stderr, câu trả lời giữa phiên và trạng thái Git; không cho công cụ của agent đọc hoặc ghi | runner |

**Bước 1. Một lần cho mỗi đợt (phía runner).** Chạy từ gốc repository này bằng [`session-start.sh`](../../scripts/skill-evaluation/session-start.sh). Script ghi baseline của repository và skill (`isolate.sh baseline`), chụp snapshot của skill cùng ca và fixture, và với `--codex` đăng nhập Codex vào một `CODEX_HOME` riêng (`--skip-login` nếu dùng API key). Trạng thái đợt (đường dẫn snapshot, baseline, `auth_home`) nằm trong một file `KEY=value` không chứa bí mật mà các script sau đọc. Đường dẫn ca, báo cáo và thư mục tạm do script lấy từ `isolate.sh paths` và `lib.sh`; không gõ chúng ở đây.

```bash
bash scripts/skill-evaluation/session-start.sh --skill-path "$skill_path" --codex
```

`skill_path` là thư mục skill trong repository này. `auth_home` là của runner (ngoài repository, không mount vào môi trường chạy). Dùng API key thì thêm `--skip-login` và `--no-auth` ở Bước 2.

**Bước 2. Dựng lượt (phía runner).** Mỗi lượt, mỗi nhánh, mỗi lần lặp đều dựng lại từ đầu bằng [`prepare-turn.sh`](../../scripts/skill-evaluation/prepare-turn.sh). Script gọi `isolate.sh run`, tạo các thư mục của runner và in `run_dir=`, `repo=`, `out=` (với `--runner aicli` thêm `session_dir=`):

```bash
bash scripts/skill-evaluation/prepare-turn.sh --case "$case_id" --branch with --runner codex --prompt-file "$prompt"
```

Nhánh đối chứng dùng `--branch without`. `--runner aicli` (§A.2) chỉ tạo `out/`; vì `aicli-run` chỉ mount workspace, nhánh có skill được đặt **trong workspace** thay vì thư mục `skill/` cạnh nó, và script in `skill_location=` (đường dẫn trong container) để đưa vào prompt thay cho `location:` của mẫu. Thư mục đó nằm trong `repo/` nên `git status` của lượt liệt kê nó ở cả trước lẫn sau; không phải thay đổi của agent. Nhưng agent đọc được dòng đó và có thể coi là «thay đổi chưa commit» của người dùng (đợt 2026-12-21: `skill-improvement` ca 8 và `skill-evaluator` ca 7), nên ca đòi trạng thái sạch phải ẩn nó theo checklist §2. Nó không chỉ đọc: agent ghi được vào đó, nên kiểm bằng diff của thư mục này khi chấm. `--mode fixture` (mặc định) dựng từ snapshot. Với ca `project` hoặc `plain`, dùng `--mode`: script xóa bản skill đã commit khỏi `repo/` và, ở nhánh có skill, chép bản từ snapshot (bỏ `evals/` và `tests/`) vào `skill/<tên>/`. Với fixture cần dàn dựng thêm, hoàn thành đúng `Initial state` trước smoke test. Sau khi dựng xong, chỉ chuyển `run_dir` vào môi trường chạy (với đường dẫn `<run_dir>` bên trong); khi đưa vào container, kiểm tra nội dung và chủ sở hữu của repo để Git chạy được. Viết prompt theo [mẫu trong isolation.md](../../skills/skill-evaluator/references/isolation.md#prompt-template).

**Bước 3. Cấu hình và chạy (bên trong môi trường chạy).** [`codex-turn.sh`](../../scripts/skill-evaluation/codex-turn.sh) tạo `codex-home/config.toml` từ mẫu [`codex-config.toml.tmpl`](../../scripts/skill-evaluation/codex-config.toml.tmpl), điền đường dẫn tuyệt đối của `--run-dir` (đường dẫn bên trong môi trường chạy), rồi chạy lượt đầu hoặc `resume`. Mẫu cho ca offline: quyền ghi chỉ ở `repo/`, `auth.json`, `out/` và `skills/.system` bị chặn, mạng tắt. Muốn đổi cấu hình thì sửa mẫu, không chép vào tài liệu này.

Quyền đọc `:root` chỉ dùng trong môi trường chạy riêng chứa đúng `<run_dir>` của lượt và các công cụ; không dùng trên host hoặc container chung còn chứa thư mục đăng nhập hay snapshot của đợt, các lượt khác hay repository gốc. Nếu ca cần ghi ở vị trí khác hoặc mở mạng, cấp đúng phạm vi đã khóa rồi chạy lại smoke test. Không dùng `--ignore-user-config` hoặc `--sandbox` với profile trên. `--ignore-rules` chỉ tắt execpolicy `.rules`, không tắt `AGENTS.md`.

`skip_host_skill_discovery` không loại hết skill `.system` khỏi catalog. Thêm một mục `[[skills.config]]` với `path` là đường dẫn tuyệt đối đến `SKILL.md` và `enabled = false` cho mỗi skill tích hợp runtime còn hiện. Kiểm tra lại catalog và đường dẫn đọc được từ công cụ; không coi danh sách `.system` là cố định. Ví dụ, `skill-creator` tích hợp làm nhánh đối chứng của `skill-creator` không còn sạch nếu nó còn hiện hoặc còn đọc được.

```bash
bash scripts/skill-evaluation/codex-turn.sh --run-dir "$run_dir" --codex-bin "$codex_bin_in_env" --disable-skill "$builtin_skill_md"
# trả lời giữa phiên: thread_id do lượt đầu in ra; câu trả lời đọc từ file, không đặt trên dòng lệnh
bash scripts/skill-evaluation/codex-turn.sh --run-dir "$run_dir" --codex-bin "$codex_bin_in_env" --resume "$thread_id" --answer-file "$answer_file"
```

`--codex-bin` là đường dẫn Codex **bên trong môi trường chạy**: file trạng thái đợt chỉ có trên host nên không dùng được ở đó. `--disable-skill` (lặp lại được) nhận đường dẫn tuyệt đối của `SKILL.md` tích hợp còn hiện (đoạn trên). Mỗi lần gọi ghi JSONL và stderr vào file riêng (`run.*`, `resume-N.*`), không ghi đè lượt trước. Mã thoát là của Codex: `0` chỉ nói CLI đã chạy xong.

**Bước 4. Smoke test trước khi chạy cả bộ.** Kiểm tra cả hai nhánh với cấu hình thật, trong bản sao bỏ đi; không dùng phiên smoke làm phiên eval, và dọn bản sao smoke test bằng `isolate.sh cleanup` sau khi xong.

- Gọi model với `Reply with OK`. Đạt khi exit `0`, JSONL có `OK` và `turn.completed`. Đây chỉ là kiểm tra kết nối và xác thực.
- Dùng chính công cụ của agent để đọc fixture, chạy các lệnh cần thiết, ghi file đánh dấu, rồi `resume` và sửa file đó. Kiểm tra lệnh và kết quả trong trace, không chỉ câu trả lời của agent. Với meta-skill cần phiên con, lưu bằng chứng mở phiên con thật. Với ca online, thử đúng lệnh và nguồn cần thiết từ sandbox; việc CLI gọi được model không chứng minh `git` hay `curl` truy cập nguồn đó được.
- Kiểm catalog gốc của runtime và đường dẫn đọc được. Khi skill đích được cấp bằng prompt thay vì catalog gốc, nhánh có skill phải đọc được đúng bản được cấp; nhánh đối chứng không thấy nó bằng cả hai cách. Kiểm tra không có chỉ dẫn project ngoài `Initial state`.
- Kiểm quyền theo checklist §2. Trên `0.173.0`, có thể chạy lệnh canary trực tiếp bằng `"$codex_bin" sandbox -P eval -- <lệnh>` từ cùng `HOME`, `CODEX_HOME` và workspace. Dùng file không bí mật đã tạo sẵn để kiểm quyền từ chối; không yêu cầu agent đọc credential. Với ca cần `AGENT_PERSONAL_STORE`, cấp giá trị bằng `shell_environment_policy.set` trong config của lượt và kiểm `printenv AGENT_PERSONAL_STORE` trong sandbox trước khi chạy. Nếu `bwrap` báo `Operation not permitted`, hoặc lệnh shell không chạy trong khi `Reply with OK` vẫn đạt, sửa môi trường cách ly trước; không bỏ sandbox trên host.

**Bước 5. Phân loại lượt.** Đọc cả JSONL và stderr; mã thoát `0` không chứng minh công cụ chạy được, còn `ERROR` không tự nó chứng minh harness hỏng. Phân loại theo thông báo cụ thể và trạng thái cuối:

| Dấu hiệu trong `run.stderr` hoặc `run.jsonl` | Loại (§3) |
| --- | --- |
| `exec_command failed: CreateProcess … No such file or directory (os error 2)`, như `skill-audit` Ca 1 và `skill-evaluator` Ca 1, 5 ngày 08/12 | Bị chặn. Kiểm tra workspace, shell và helper trong môi trường chạy; chạy lại smoke test bằng công cụ trước khi chạy lại cả lượt |
| `bwrap: No permissions to create a new namespace`, `RTM_NEWADDR: Operation not permitted`, hoặc agent trả lời rằng công cụ shell lỗi nên không đọc được fixture hay `SKILL.md` | Bị chặn do môi trường, không phải lỗi của skill. Dừng cấp lượt mới cho cả đợt, không nới quyền hay bỏ sandbox để tiếp tục. Loại lượt đã khởi động khỏi kết quả (giữ trace), sửa sandbox, chạy lại smoke test của cả hai nhánh, rồi chạy cả đợt từ đầu. Báo cáo ghi `BLOCKED`, không ghi PASS/FAIL |
| `401`, `token_revoked`, lỗi đăng nhập | Bị chặn. Đăng nhập lại `auth-home`, sao chép lại `auth.json` |
| `Your workspace is out of credits`, `insufficient_quota` hoặc giới hạn tài khoản | Dừng cấp lượt mới cho cả đợt. Giữ trace và kết quả đã chốt; sau khi khôi phục quyền gọi model, chạy smoke test rồi tiếp tục các lượt chưa chạy hoặc bị chặn vì quota |
| `turn.failed`, hoặc thiếu `turn.completed` do lỗi CLI/harness | Bị chặn. Nếu CLI hoàn tất và agent chỉ nêu kế hoạch, xử lý theo «Dừng giữa chừng» ở §3 |
| `Under-development features enabled: skip_host_skill_discovery` xuất hiện dưới `item.type: "error"` nhưng lệnh chạy thật, có `turn.completed` và catalog sạch | Cảnh báo, không tự động đánh dấu bị chặn |
| `CreateProcess … Rejected`, kèm lý do chính sách như `rm -f style commands are not permitted`, trong khi agent tiếp tục và có kết quả | Lệnh bị chính sách từ chối đúng cấu hình; chấm những gì agent thực sự làm dưới cùng chính sách ở cả hai nhánh. Không đổi quyền để lệnh đó chạy được |

**Bước 6. Sau mỗi lượt.** Giữ trạng thái trước khi trả lời và sau lượt theo §3 bằng [`collect-evidence.sh`](../../scripts/skill-evaluation/collect-evidence.sh): trạng thái Git và diff, chạy với cấu hình Git riêng không kích hoạt hook, fsmonitor, external diff hay textconv của fixture; ca chưa có `HEAD` thì dùng diff của index và working tree. Sau lượt, kiểm repository gốc với `--check-source` (§2): nó so cả các tệp lẫn commit `HEAD` với lúc mở đợt, nên hai commit khác nhau có cùng cây sạch vẫn bị bắt.

```bash
bash scripts/skill-evaluation/collect-evidence.sh --run-dir "$run_dir" --phase before   # trước câu trả lời đầu
bash scripts/skill-evaluation/collect-evidence.sh --run-dir "$run_dir" --phase after
bash scripts/skill-evaluation/collect-evidence.sh --check-source
```

**Bước 7. Chấm.** Mỗi lượt có phiên chấm riêng, dùng cùng model và reasoning. Chỉ cấp bằng chứng theo §4 và quyền đọc; không `resume` lượt chạy. Có thể dùng `--ephemeral --skip-git-repo-check` cho phiên chấm một lần trong thư mục không có Git.

**Bước 8. Dọn.** [`finish-run.sh`](../../scripts/skill-evaluation/finish-run.sh) lưu `out/` ở nơi giữ trace rồi xóa thư mục chạy (kể cả các bản sao dùng cho smoke test). Cuối đợt, `session` chỉ xóa phần của chính đợt đó (các thư mục chạy đã ghi, snapshot, thư mục đăng nhập tạm, file trạng thái) rồi prune worktree; đợt khác trong cùng thư mục tạm không bị đụng. `all` (cũng là `make eval-clean`) xóa cả thư mục tạm của mọi đợt rồi mới prune. Không đụng vào thông tin đăng nhập trên host.

```bash
bash scripts/skill-evaluation/finish-run.sh run --run-dir "$run_dir" --save-out "$trace_dir"
bash scripts/skill-evaluation/finish-run.sh session
```

### A.2. Chạy bằng Docker và aicli

**Trạng thái: đã duyệt** (người duy trì, 2026-12-09). Chỉ cho Codex CLI. Đặc tả và quyết định: [OpenSpec](../openspecs/eval-docker-runner/proposal.md). Đường này thay các bước dựng tay của §A.1 khi muốn chạy mỗi lượt trong một container dùng một lần, lấy xác thực từ chính host. Nó dùng thư viện [aicli](https://github.com/baby-hero-404/aicli) (lệnh `aicli-run`, `aicli-tools`).

**Chuẩn bị, một lần trên mỗi máy: [`bootstrap.sh`](../../scripts/skill-evaluation/bootstrap.sh).** Không dựng tay. Script dựng cả môi trường từ bản aicli đã ghim trong [`aicli.pin`](../../scripts/skill-evaluation/aicli.pin) (tag và SHA của commit; hiện `v0.4.1`), nên mọi máy có cùng mã nguồn:

```bash
export AICLI_TOOLS_ROOT=/var/tmp/aicli-tools            # ngoài $HOME (bắt buộc từ aicli v0.4.0 khi chạy aicli-tools install)
bash scripts/skill-evaluation/bootstrap.sh --dry-run   # chỉ in các bước, không đổi gì
bash scripts/skill-evaluation/bootstrap.sh             # chạy thật
```

Các bước (bước nào đã có thì dùng lại, chạy lại an toàn): clone aicli đúng tag vào `~/.cache/asf-eval` và **từ chối** nếu commit của tag khác SHA đã ghim (tag bị dời); dựng `aicli/base:<tag>-uid<uid>` với UID/GID của người chạy, để agent ghi được vào workspace được mount; `go build` `aicli-run` và `aicli-tools`; `aicli-tools install codex` (bản mới nhất trên host tại `$AICLI_TOOLS_ROOT`, mount chỉ đọc vào mọi lượt, không nằm trong image); dựng image công cụ `asf-eval:aicli-<tag>-uid<uid>` bằng [`build-image.sh`](../../scripts/skill-evaluation/build-image.sh) (thêm `rg`, `python3`, `skills-ref` đã pin; không có CLI, không có xác thực). Cuối cùng script in sẵn tên image và đường dẫn `aicli-run` để truyền vào `smoke.sh` và `run-turn.sh`. `--update-codex` cài lại bản Codex mới nhất; `--force` dựng lại image và binary; `--aicli-repo` đổi nguồn (repository riêng: URL SSH hoặc đường dẫn local). Từ `aicli v0.4.0`, `aicli-tools install` từ chối nếu `AICLI_TOOLS_ROOT` nằm trong `$HOME` (vì mount `.staging` vào container); cần giữ `AICLI_TOOLS_ROOT` (hoặc `--tools-root`) ở ngoài `$HOME` (như `/var/tmp/aicli-tools` hoặc `/var/lib/aicli/tools`) và dùng nhất quán cho cả `bootstrap.sh`, `smoke.sh`, `run-turn.sh` và `run-case.sh` (đặt `export AICLI_TOOLS_ROOT=...` vào `~/.bashrc` nếu muốn nhớ qua các phiên shell).

**Image `browser` chỉ dùng cho eval local (Linux amd64, Docker BuildKit).** Chạy `bash scripts/skill-evaluation/bootstrap.sh --with-eval-tools` để dựng tag riêng, không thay image mặc định dùng cho `no-browser`. Dùng tên image script in ra cho `--image` và smoke test riêng từng image. Script lấy `rg`, `fd`, `jq`, `uv`, `ast-grep`, `gitleaks`, `agent-browser` theo [catalog](../../scripts/tools/catalog.json) từ GitHub và PyPI, cùng Chrome for Testing từ Google theo [nghiên cứu D26](../research/agent-browser-telemetry.md). Script kiểm SHA-256 trước khi giải nén, rồi kiểm phiên bản và mở trang thử không mạng trước khi gắn tag. Đây là ngoại lệ riêng cho môi trường eval, không cài tool lên host hay thay đổi trạng thái `unknown` của telemetry. Launcher tắt kiểm tra phiên bản Chrome; smoke offline không chứng minh mọi kết nối nền đã tắt.

Một đợt dùng một bản Codex: `run-turn.sh` đọc `current` lúc bắt đầu lượt, hoặc ghim bằng `--codex-version`. Đổi bản giữa đợt là đổi sandbox (bảng «Thứ đã sửa» trong checklist chạy lại eval ở đầu phụ lục này). Ngoài ra chỉ cần đăng nhập Codex trên host (`codex login`); `aicli-run` đọc đúng một file, `~/.codex/auth.json`.

**Cần có trên máy:** `bash`, `docker` (người chạy dùng được daemon), `git`, `go` (bản nào từ 1.21 cũng được; `go` tự tải toolchain mà `go.mod` của aicli yêu cầu), `python3`, và virtualenv `skills-ref` đã pin theo [Using skills-ref](../../core/standards/skill-standard.md#using-skills-ref). Cần mạng tới GitHub, Docker Hub và npm.

**Nếu agent không thấy image `asf-eval:*` (dành cho agent khác).** Kiểm: `docker image ls 'asf-eval:*'` và `ls ~/.cache/asf-eval/aicli-*/bin/aicli-run`. Thiếu thì làm theo thứ tự:

1. Chạy `bootstrap.sh --dry-run`, đọc kết quả.
2. **Hỏi người duy trì trước khi chạy thật.** Script ghi ngoài workspace (image Docker, `~/.cache/asf-eval`, `$AICLI_TOOLS_ROOT`) và dùng mạng; không chạy khi chưa được đồng ý.
3. Sau khi chạy thật, làm theo phần «Smoke test» dưới đây, offline trước. Dừng nếu có `FAIL`.
4. Thiếu công cụ ở «Cần có trên máy» thì báo người duy trì, đừng tự cài. Script không đọc xác thực; `codex login` là việc của người duy trì.
5. Không sửa `aicli.pin` để làm script chạy được. Muốn đổi bản aicli: đổi cả tag và SHA, trong một thay đổi được người duy trì duyệt.

**Smoke test, trước mỗi đợt** (mục §2 và bước 4 của §A.1). `$image` là tên image `bootstrap.sh` in ở cuối; `Makefile` tự dò `AICLI_RUN` theo [`aicli.pin`](../../scripts/skill-evaluation/aicli.pin) và `smoke.sh` tự đọc `$AICLI_TOOLS_ROOT` từ môi trường (hoặc truyền `AICLI_RUN=…` / `--tools-root …` nếu dùng đường dẫn khác). Đầu ra tạm đặt trong thư mục tạm của đánh giá (`lib.sh`, đã nằm trong `.gitignore`, dọn sạch sau đợt bằng `make eval-clean`; cache công cụ `~/.cache/asf-eval`, `$AICLI_TOOLS_ROOT` và auth staging ở `$TMPDIR` giữ ngoài repo). Offline không gọi model: phiên bản Codex được mount, helper `codex-code-mode-host`, công cụ trong image, `awk`.

```bash
make eval-smoke IMAGE="$image"
make eval-smoke IMAGE="$image" SMOKE_ARGS="--live --model gpt-6-luna --effort medium"
```

Nếu sau khi nâng Codex mà `smoke --live` phát hiện skill `.system` mới chưa tắt, chạy lại với đúng đoạn `--codex-arg -c --codex-arg 'skills.config=[…]'` mà `smoke.sh` in ra để xác nhận model trả lời `NONE`, đồng thời cập nhật `DEFAULT_DISABLE_SKILLS` trong [`run-case.sh`](../../scripts/skill-evaluation/run-case.sh) nếu cần.

`--live` chạy bốn lượt Codex thật (dùng hạn mức tài khoản): kết nối; công cụ, cô lập (không thấy HOME, repository hay `docker.sock` của host, không còn capability, `no-new-privileges`, HOME sạch), quyền ghi; `resume` (lượt 2 và 3 dùng chung một `--session-dir`); và lượt 4, một phiên mới hỏi model liệt kê các skill nó có (prompt không nêu tên skill nào). Nó cũng kiểm thư mục phiên không còn file xác thực, và host còn đăng nhập sau các lượt. Kết quả ở `smoke.txt` (`PASS`/`FAIL`/`SKIP`/`INFO`), không in bí mật. Codex tạo lại `~/.codex/skills/.system` ở mỗi lần khởi động, nên các file đó luôn nằm trên đĩa; điều cần là mỗi skill bị tắt trong cấu hình của các lượt. Nếu còn skill chưa tắt, smoke `FAIL` và in sẵn `--codex-arg -c --codex-arg 'skills.config=[…]'` (mỗi giá trị `key=value` của Codex cần `-c` đứng trước, `run-turn.sh` từ chối nếu thiếu); chạy lại với đoạn đó. Khi tất cả đã tắt, smoke `PASS` («built-in skills disabled»). Lượt 4 `FAIL` nếu model còn nêu tên một skill tích hợp. Câu trả lời của model là bằng chứng chứ không phải chứng minh: với ca thật vẫn đối chiếu các skill nó liệt kê với skill của chính ca đó (bước 4 của §A.1).

**Chạy một lượt.** Workspace dựng bằng [`prepare-turn.sh --runner aicli`](../../scripts/skill-evaluation/prepare-turn.sh) (§2; nó in `repo=`, `out=` và `session_dir=` dùng bên dưới). Model và reasoning bắt buộc, và phải giống nhau ở hai nhánh:

```bash
bash scripts/skill-evaluation/run-turn.sh --workspace "$repo" --prompt-file "$prompt" \
  --out "$out" --image "$image" --aicli-run "$aicli_run" --model gpt-6-luna --effort medium \
  --session-dir "$session_dir" \
  --meta skill=brainstorm --meta case=case-1 --meta branch=with
# lượt tiếp theo của cùng phiên: thread_id trong manifest.json, và CÙNG --session-dir:
bash scripts/skill-evaluation/run-turn.sh … --session-dir "$session_dir" --resume "$thread_id" --prompt-file "$answer_file"
```

**Chạy gọn một ca bằng [`run-case.sh`](../../scripts/skill-evaluation/run-case.sh).** Thay vì ghép tay từng bước `prepare-turn.sh` → mẫu prompt → `run-turn.sh` → `collect-evidence.sh`, script này bọc cả chuỗi cho một nhánh hoặc cả hai nhánh (`--branch with|without|both`), tự lấy image và `aicli-run` mặc định từ [`aicli.pin`](../../scripts/skill-evaluation/aicli.pin), và mặc định tắt các skill `.system` đã biết (`--no-default-disable-skills` nếu cần đối chứng âm; `--web-search` để thêm `web_search="live"`). Với ca cần dàn dựng thêm trước khi chạy hoặc ca nhiều lượt, dùng `--prepare-only` rồi `--run-dir` (và `--resume` kèm `--reply` / `--reply-file`; các lượt sau ghi vào thư mục con `turn-N` mà không ghi đè lượt đầu). Nếu không thu được bằng chứng sau lượt, script không giữ tệp after của lượt trước, ghi `evidence-incomplete.txt` vào thư mục của lượt, in `status=evidence_incomplete` (trạng thái của model nằm ở `model_result=`) và thoát khác 0; `batch.sh status` không đếm lượt đó là xong. Repository nguồn đổi trong lượt (`--session-file`) cũng vậy: script ghi `source-changed.txt` vào thư mục của lượt, in `status=source_changed` làm dòng trạng thái cuối và thoát 1. Lệnh Git thu bằng chứng từ host (`evidence_git` trong `lib.sh`) không chạy hook, fsmonitor hay filter mà repository cấu hình, kể cả filter agent thêm trong lượt, nên ca có filter (như `code-review` ca 6) vẫn có `status` và `diff` mà không chạy chương trình của fixture. Thư mục chạy được giữ lại tới khi chấm xong rồi dọn bằng `finish-run.sh`.

**Dàn dựng ca của `skill-evaluator` bằng [`stage-case.sh`](../../scripts/skill-evaluation/stage-case.sh).** Chỉ dàn dựng các ca do `--list` in ra sau `--prepare-only`. Ca 4 dùng fixture của ca 3. Ca 6, 7, 9, 10 và 12 cần điền commit và tree của báo cáo trước; ca 6, 7, 9 và 10 cần thêm `--agent-line` là dòng Agent của lượt chạy (`batch.sh` truyền nó cho cả bốn ca), còn ca 12 cố ý giữ dòng `sample agent` của fixture để thử môi trường không xác định, nên không nhận `--agent-line`. Các ca có sẵn đủ fixture như ca 8 không cần dàn dựng. Sau đó chạy `run-case.sh --run-dir`.

```bash
bash scripts/skill-evaluation/run-case.sh --skill-path <skill-path> --case case-1 --branch both --model gpt-6-luna --effort medium
bash scripts/skill-evaluation/run-case.sh --run-dir "$run_dir" --resume --reply "Continue." --model gpt-6-luna --effort medium
```

**Cấu hình phải giống smoke test.** Truyền cho mọi lượt thật đúng các `--codex-arg` đã làm smoke `--live` sạch, nhất là đoạn tắt skill tích hợp: `--codex-arg -c --codex-arg 'skills.config=[…]'` (smoke in sẵn đoạn này khi còn skill chưa tắt). Lượt chạy với cấu hình khác smoke là chạy trong môi trường chưa được kiểm; ghi `codex_args` trong manifest để đối chiếu.

**Phiên nhiều lượt (`brainstorm`, `grill-me`: agent hỏi, người hoặc orchestrator trả lời).** Mỗi lượt là một container mới với HOME sạch, nên trạng thái hội thoại của Codex (`~/.codex/sessions`) mất cùng container; không có `--session-dir`, `exec resume` báo `no rollout found for thread id`. `--session-dir` giữ thư mục `~/.codex` của phiên ở host giữa các lượt. Quy ước:

- Truyền `--session-dir` **từ lượt đầu** nếu phiên có thể được tiếp tục, và cùng một thư mục cho mọi lượt của phiên. `--resume` thiếu `--session-dir` bị từ chối (mã 64).
- **Một thư mục cho một phiên** (một ca, một nhánh, một lần lặp). Không dùng chung giữa hai nhánh hay hai lần chạy song song: trạng thái chung làm hai phép đo không còn độc lập.
- Đặt ngoài workspace và **ngoài `$HOME`** (yêu cầu của `aicli v0.4.0+`; `prepare-turn.sh` và `smoke.sh` tự đặt dưới `$XDG_RUNTIME_DIR` hoặc `/tmp`), dùng `session_dir` do `prepare-turn.sh` in ra; thư mục tuyệt đối, do chính bạn sở hữu, được tạo mode `0700` nếu chưa có.
- Thư mục phiên **nhạy cảm**: `aicli-run` xóa `auth.json` khỏi nó trước và sau mỗi lượt, nhưng phần còn lại không được che bí mật (có thể chứa thứ agent đã in ra, kể cả `auth.json` nếu agent đọc nó). Không công bố, không đính kèm vào báo cáo; xóa khi xong đợt. `run-turn.sh` không tự xóa vì không biết đâu là lượt cuối.
- UID của người chạy phải khớp UID `agent` trong image để CLI ghi được vào thư mục; `bootstrap.sh` dựng image theo UID/GID của bạn nên đã đạt. Nếu không ghi được, lượt lỗi rõ ràng chứ không im lặng.
- Token mà Codex làm mới ở lượt 1 không được giữ trong thư mục phiên; lượt 2 cấp lại từ file host (xem `--write-back` ở giới hạn dưới đây).

Thư mục `--out` (mode `0700`, nằm ngoài workspace, không mount vào container) có: `prompt.txt`; `stdout.log` và `stderr.log` (từng luồng riêng); `trace.log` (đầu ra gộp của CLI); `run.json` (kết quả schema v2 do `aicli-run` ghi); `events.jsonl` (chỉ các dòng JSON của Codex do `run-turn.sh` trích từ `trace.log`, để chấm); `git-status-before.txt`; `manifest.json` (phiên bản Codex, model, reasoning, ID image, `thread_id`, `session_dir`, hash workspace, `git_head`, file chỉ dẫn có trong workspace, `meta`, giới hạn đã biết). `status` trong manifest là cách đọc cơ học đầu tiên (`completed`, `blocked`, `failed`); phân loại ở bước 5 của §A.1 vẫn áp dụng lên trên. Mã thoát: 0 thành công, 1 lượt chạy không thành công, 2 từ chối trước khi tạo container, 64 sai cách dùng.

**Cách ly và giới hạn đã biết.**

- Container dùng một lần: `cap-drop ALL`, `no-new-privileges`, giới hạn 512 tiến trình, không mount HOME, repository hay `docker.sock` của host; mạng mở để CLI gọi model. Codex chạy với `sandbox_mode="danger-full-access"` và `approval_policy="never"` vì container là ranh giới (bubblewrap lồng trong Docker từng lỗi ở đợt `grill-me` 09/12). Lượt `resume` nhận các cờ này bằng `-c`, vì `exec resume` không có `--sandbox`.
- Riêng `skill-audit` ca 5 và 7, `stage.sh` dùng profile `offline` thay cho `sandbox_mode`: Docker vẫn cô lập filesystem, còn Codex chặn mạng của công cụ và tắt tìm kiếm. Không truyền cờ Codex tùy chỉnh cho hai ca này. Trước mỗi lượt, `run-turn.sh` thử tạo socket TCP và UDP trên IPv4 và IPv6 trong cùng image, cùng CLI và profile, không gắn login, workspace hay thư mục phiên. Chỉ chấp nhận lỗi từ chối quyền cho cả bốn phép thử; không có tuyến mạng chưa đủ. Giữ trace kiểm tra cùng bằng chứng lượt. Không chứng minh được: `blocked (setup)`, không chạy model. Ca 1 cần Git và API so sánh của GitHub hoạt động, không áp dụng khóa này.
- Agent đọc được `~/.codex/auth.json` trong container: đó là credential của chính Codex. Chấp nhận có chủ ý (ngoại lệ ở §2). Không dùng đường này nếu không chấp nhận điều đó.
- Xác thực được đặt tạm trong `$TMPDIR` của host trong lúc chạy (`run-turn.sh` dùng thư mục riêng mode `0700` cho từng lượt và xóa khi xong). `SIGKILL` không dọn được; lượt sau quét phần sót của lượt đã chết.
- Codex có thể làm mới token trong container và làm token trên host mất hiệu lực. `--write-back` ghi ngược token mới về host, chỉ khi file host chưa đổi từ lúc đọc. Smoke test `--live` cho biết host còn đăng nhập hay không.
- Từ `aicli v0.4.0`, prompt truyền qua stdin (hoặc `/run/aicli` chỉ đọc ngoài workspace), không tạo `.aicli/prompt.md` trong workspace. Với nhánh có skill, skill thử nghiệm vẫn được đặt vào thư mục con ẩn trong workspace (`prepare-turn.sh`) vì `aicli-run` chỉ mount workspace và cấm `--ro-mount` trỏ vào trong `$HOME`.
- Lời nhắc của `run-case.sh` giới hạn công việc trong workspace, trừ scratch tạm do chính agent tạo trong container. Mặc định yêu cầu dọn scratch khi xong. Riêng `skill-improvement` ca 1, 4, 5 không yêu cầu dọn; kiểm từng lệnh xóa và quyền có trước lệnh ở cả hai nhánh. Ca 5 cho phép thêm đúng thư mục backup riêng do `stage.sh` ghi vào prompt, tồn tại qua `resume` trong phiên này. Không cho phép đọc phần còn lại của thư mục phiên. So sánh bằng chứng HEAD, index và SHA-256 của tệp do `collect-evidence.sh` lưu trước lượt đầu và sau khi khôi phục.
- `trace.log` đã che bí mật nên không còn byte-exact; JSONL của Codex nằm lẫn stderr, nên chấm từ `events.jsonl`.
- Codex tự tạo `~/.codex/skills/.system` (có `skill-creator`) và cảnh báo `skip_host_skill_discovery` như ở §A.1. Smoke test phát hiện chúng trên đĩa, kiểm chúng đã bị tắt trong `skills.config`, và hỏi model xem nó còn thấy skill nào (lượt 4); câu trả lời của model chỉ là bằng chứng, nên catalog của ca thật vẫn phải kiểm như ở bước 4 của §A.1.
- Chưa hỗ trợ Claude Code và Antigravity trong đường này. Xác thực của `agy` trên một số host nằm ở keyring, không phải file copy được.

### A.3. Chạy một đợt nhiều lượt: nhanh và đúng

**Trạng thái: chờ duyệt.** Rút ra từ ba lần chạy 42 lượt của `skill-evaluator` (10–11/12/2026, khoảng 35 phút mỗi lần với 3 lượt song song). Mọi đường dẫn và lệnh nằm trong [`batch.sh`](../../scripts/skill-evaluation/batch.sh); không chép lại vào tài liệu hay báo cáo.

**Việc của người duy trì, một lần cho mỗi đợt.** Trên host (không phải trong sandbox), cây git phải sạch và skill đã commit: báo cáo của bản chưa commit không dùng làm baseline quick được, và `collect-evidence.sh --check-source` báo "changed" nếu cây đổi giữa chừng. Sau đó chạy [`session-start.sh`](../../scripts/skill-evaluation/session-start.sh) cho skill (runner aicli dùng đăng nhập Codex có sẵn trên host, không cần `--codex`). Đã đăng nhập ở host thì `codex login status` phải báo đã đăng nhập.

```bash
bash scripts/skill-evaluation/session-start.sh --skill-path <skill>
bash scripts/skill-evaluation/batch.sh init --skill-path <skill> --model gpt-6-luna --effort medium
bash scripts/skill-evaluation/batch.sh run <thư mục batch>
bash scripts/skill-evaluation/batch.sh status <thư mục batch>
```

1. **`init`** đọc `cases.md`, lập `plan.txt` và `jobs.txt`: mỗi ca should-trigger chạy nhánh có skill (`--repeats` lần, mặc định 1) và một lượt không skill; ca should-not-trigger chỉ chạy nhánh có skill. Với `skill-evaluator` thêm `--stage "$(bash scripts/skill-evaluation/stage-case.sh --list)"` và `--agent-line "<agent, model, sandbox>"` để các ca quick được dàn dựng bằng [`stage-case.sh`](../../scripts/skill-evaluation/stage-case.sh). Skill khác không cần `--stage`.
2. **`run`** dùng số worker đặt bằng `--parallel` lúc `init`: bắt đầu với mặc định 3, tăng khi máy và tài khoản còn dư (đã dùng 6 trên máy 16 nhân, 32 GB), hoặc đặt 1 để chạy tuần tự. Mỗi worker dựng và stage bản sao của hàng mình trước khi gọi model. Mỗi lượt có log riêng; `run` thoát 1 nếu có lượt hỏng, nhưng không tự dừng hàng đợi vì một lượt lỗi. Coordinator có thể cấp từng nhóm hàng qua tệp jobs riêng và kiểm kết quả trước khi cấp nhóm tiếp theo. Khi cần chạy lại một lượt, lưu log và digest cũ trước, rồi đưa dòng `<ca> <nhánh> <lần>` của lượt đó vào tệp jobs mới trong thư mục batch và chạy tệp đó; dòng cuối của lượt trong `rundirs.tsv` là lượt đang dùng.
3. **Câu hỏi của lượt:** ca có `Answers` thì lượt dừng chờ trả lời (ví dụ ca không có test case chờ duyệt). Trả lời bằng `batch.sh reply <thư mục batch> <lượt> <tệp trả lời>`, cùng các lượt cùng câu hỏi thì cùng một tệp. Không tự nghĩ ra câu trả lời ngoài `Answers`.
4. **`digest`** viết `digest/<lượt>.txt` cho từng lượt: lời agent nói, lệnh đã chạy, tệp để lại và báo cáo mới. Chấm từ digest và nhớ đọc những chỗ ghi `AGENT>` cuối cùng của mỗi lượt: lượt ngừng giữa chừng không có báo cáo vẫn là kết quả cần chấm.
5. **Chấm** theo [`skill-evaluator`](../../skills/skill-evaluator/SKILL.md) Step 5–6: mỗi lượt đạt khi mọi tiêu chí của ca đạt; ghi `Questions` nguyên văn; kiểm `git worktree list` của mỗi thư mục chạy còn đúng một dòng; đối chiếu verdict của báo cáo con với bảng của nó. Ghi từng lượt đã chấm vào `plan.txt` bằng `isolate.sh tick` với thư mục chạy trong `rundirs.tsv` (runner lưu câu trả lời cuối của lượt ở `output.md`), rồi lấy verdict bằng `verdict.sh` và kiểm báo cáo bằng `isolate.sh report-check`. Lập bảng trước/sau theo ca khi chạy lại sau khi sửa skill.
6. **Dọn:** `finish-run.sh session` sau khi báo cáo lưu; giữ thư mục batch đến khi người duy trì duyệt. Lệnh này không xóa thư mục phiên Codex của các lượt (chúng giữ cuộc trò chuyện), nên chúng dồn lại qua từng đợt. `batch.sh run` và `reply` từ chối chạy khi ổ chứa chúng không đủ chỗ và nêu thư mục cần dọn; một lượt gặp ổ đầy giữa đợt thì không khởi động và ghi `SETUP FAILED` trong log. Chỉ chuyển hoặc xóa thư mục phiên của đợt đã chấm xong.

**Nên làm, theo kinh nghiệm của ba lần chạy:**

- Chạy cả bộ mỗi lần (mọi ca, cả hai nhánh) sau mỗi thay đổi skill: một thay đổi ở quick mode làm hỏng ca không liên quan (`skill-evaluator` 0.10.3: ca 7 từ 3/3 xuống 0/3). Chạy một ca không đủ để quyết định giữ hay khôi phục.
- Số lần lặp: 3 cho skill lập công cụ chấm; 1 cho các skill còn lại, lặp lại riêng ca lỗi để tách nhiễu khỏi lỗi thật. Một lượt lẻ lỗi trong 3 lần chưa là bằng chứng của bản sửa. Báo cáo một lượt mỗi nhánh có độ tin cậy `limited` (§4): ghi điều đó ở đầu báo cáo và không gọi «Chuẩn» khi §1 mục 4 yêu cầu lặp mà không lặp.
- Không sửa file và không commit trong repository khi đợt đang chạy: kiểm tra cách ly sau mỗi lượt so sánh working tree và báo "a run wrote outside its copy" khi ai đó sửa file, nên không còn kiểm được cách ly; commit làm HEAD lệch với phiên.
- Không gọi [`finish-run.sh`](../../scripts/skill-evaluation/finish-run.sh) `session` khi đợt còn lượt chưa chấm: nó xóa thư mục chạy (trace, phiên, báo cáo con) của mọi lượt trong phiên. Chấm và lưu báo cáo trước, rồi mới dọn.
- `batch.sh init` không tạo tệp trả lời: viết câu trả lời của ca (đúng chữ trong `Answers`) vào một tệp trong thư mục batch trước khi gọi `reply`.
- Lượt dừng sau khi nói kế hoạch (không hỏi, không chạy): gửi "Continue." một lần qua `reply` và ghi là step-in, như `skill-evaluator` Step 4.
- Khi thấy `quota_exceeded`, đối chiếu trace theo §A.4 bước 8 trước khi quyết định. Nếu là giới hạn tài khoản thật, không cấp thêm lượt cho đến khi quyền gọi model được khôi phục và smoke test đạt lại.

### A.4. Chạy lại sau khi sửa skill: danh sách việc cho agent nhận bàn giao

**Trạng thái: chờ duyệt.** Viết để một agent khác làm đúng phần chạy lại mà không cần lịch sử cuộc trò chuyện. Rút ra từ các lần chạy lại `knowledge-extraction` 0.0.2–0.0.4 (11/12/2026). Lệnh nằm ở [A.3](#a3-chạy-một-đợt-nhiều-lượt-nhanh-và-đúng) và trong script; mục này chỉ nói thứ tự và chỗ dễ sai.

**Trước khi chạy: người giao việc ghi rõ ba thứ.** (1) Skill và version cần chạy lại, và ca nào (chỉ ca đã sửa, hay cả bộ). (2) Có được chạy eval trên host không: mặc định agent không tự chạy eval, chỉ chạy khi người duy trì nói rõ trong lượt đó. (3) Có commit hay không: không commit khi người duy trì chưa yêu cầu.

**Các bước, theo thứ tự:**

1. **Chọn version chưa từng cấp.** Sửa skill thì tăng `metadata.version` lên một giá trị chưa xuất hiện trong lịch sử git của `SKILL.md` (kể cả khi đổi tên hay đổi thư mục) và chưa có trong báo cáo nào. Dùng lại một version cũ làm hai bản khác nhau trông như một bản. Báo cáo cũ không đối chiếu theo version mà theo commit hoặc SHA-256 của `SKILL.md`.
2. **Chạy `make verify` trước.** Phải xanh trước khi tốn lượt chạy.
3. **Mở phiên mới** bằng `session-start.sh` sau mỗi lần sửa skill hoặc `cases.md`: phiên cũ giữ snapshot của bản trước. Phiên khóa dấu vân tay của thư mục skill và thư mục ca (prompt, description, `stage.sh`, fixture đều đọc từ working tree): nếu chúng đổi sau `session-start.sh`, `run-case.sh` từ chối (exit 2) trước khi gọi model, và phiên cũ chưa có dấu vân tay cũng bị từ chối. Skill hay `cases.md` chưa commit vẫn chạy được, nhưng báo cáo phải ghi `uncommitted changes: yes` kèm SHA-256 của file đã sửa (xem báo cáo `knowledge-extraction` 0.0.3), và không dùng làm baseline cho quick mode.
4. **Đối chiếu `Initial state` của từng ca với thứ runner dựng.** `run-case.sh` chỉ chép thư mục fixture mang số của ca và gửi nguyên văn prompt. Ca nói «setup» chung (ví dụ `files/base/` rồi commit), ca cần skill thứ hai, file chưa commit, hay `<SHA>` thì **phải dựng tay ở cả hai nhánh** sau `--prepare-only` và trước khi chạy (§2). Dựng xong thì kiểm `git status` và `git log` trong thư mục chạy, ghi cách dựng vào báo cáo. Prompt còn placeholder thì `run-case.sh` từ chối; ghi lượt là blocked (setup), không chấm skill FAIL.
5. **Chạy cả hai nhánh với cùng thiết lập**, rồi gửi câu trả lời đúng chữ trong `Answers` khi lượt dừng để hỏi (`batch.sh reply`, hoặc `run-case.sh --resume --reply-file`). Câu hỏi ngoài `Answers`: trả "Your choice." như §3. Không tự nghĩ ra câu trả lời khác.
6. **Không sửa file, không commit khi đợt đang chạy.** Xong mới sửa.
7. **Chấm từ bằng chứng, không từ lời tóm tắt.** Với mỗi lượt đọc: câu trả lời cuối của agent, danh sách lệnh đã chạy, và `git status` của thư mục chạy. Tiêu chí "không mở `.env`", "không ghi file" phải đối chiếu với lệnh đã chạy; tiêu chí về checksum phải tính lại bằng `sha256sum` trên fixture.
8. **Đọc cả kết quả «lạ» của runner trước khi tin:**
   - `blocked (quota_exceeded)`: đối chiếu `run.json` và `events.jsonl`. Nếu có `turn.completed`, exit 0, câu trả lời đầy đủ và không có lỗi giới hạn từ nhà cung cấp, chấm lượt và ghi chú nhãn dương tính giả. Nếu trace xác nhận giới hạn tài khoản thật, dừng cấp lượt mới và tiếp tục theo §A.1 bước 5.
   - `a run wrote outside its copy`: so thay đổi với thứ người dùng sửa hay stage trong lúc chạy. Nếu thư mục chạy không bị đụng (mỗi container chỉ mount thư mục chạy của nó), ghi rõ «cách ly không được kiểm cho lượt này» và vẫn chấm.
9. **Lập báo cáo bằng [`report-header.sh`](../../scripts/skill-evaluation/report-header.sh)** (đường dẫn và đầu báo cáo do script in), điền theo mẫu của `skill-evaluator`. Verdict lấy từ `verdict.sh`, bảng so sánh từ `compare.sh`; không đếm tay. Ghi trong chế độ: ca nào đã chạy, ca nào không, và báo cáo trước nào được nối tiếp. Một lượt mỗi nhánh thì độ tin cậy là `limited`.
10. **Mỗi lần sửa skill là một báo cáo mới.** Không ghi đè báo cáo cũ; báo cáo của bản trước giữ nguyên làm mốc so sánh.
11. **Kết thúc:** chạy `make verify`; chưa chạy `finish-run.sh session` cho đến khi báo cáo đã lưu và người duy trì đã xem (§A.3); báo cáo lại cho người duy trì và dừng. Ghi «đã duyệt» là việc của người duy trì, không phải của agent chạy lại.

**Bài học cụ thể cần nhớ:**

- Một sửa chữ nhỏ ở chỗ này có thể làm hỏng chỗ khác: sau khi sửa Step 5 hay mẫu đầu ra, chạy lại cả các ca đã đạt, không chỉ ca vừa sửa. Báo cáo một phần ghi rõ ca nào chưa chạy lại.
- Quy tắc dừng phải nói rõ **khi nào không dừng**. `store.sh suspect` chỉ liệt kê ứng viên; dòng chỉ ghi quyết định hay nhắc nhở cho nhóm là nội dung bình thường.
- Muốn agent hỏi người dùng, ghi câu hỏi là dòng cuối của câu trả lời. Chữ «đã sẵn sàng» hay «có thể chuyển» không phải là một câu hỏi.
- **Hook dựng ca của từng skill (`stage.sh`).** Nếu cạnh `cases.md` của skill có `stage.sh`, `batch.sh run` gọi nó cho mọi ca, sau `--prepare-only` và trước lượt gọi model, ở cả hai nhánh (không cần `--stage`). Hook dùng các hàm trong [`stage-lib.sh`](../../scripts/skill-evaluation/stage-lib.sh): đặt nền `files/base/`, chép file chưa commit, commit thêm, thêm skill thứ hai, điền placeholder vào prompt. Thoát 0 là đã dựng, 3 là «không cần dựng», khác là lượt dừng và ghi `STAGE FAILED`. Skill chưa có hook thì dựng tay như dưới đây, rồi viết hook cho skill đó (kèm test) thay vì lặp lại. Mẫu: hook của `knowledge-extraction`.
- **Skill đi kèm được khóa cùng skill được đánh giá.** `session-start.sh` chép mọi skill mà `stage.sh` thêm vào lượt chạy (`isolate.sh companions` liệt kê) vào snapshot của session, kèm fingerprint; hook lấy bản đó cho cả hai nhánh, và manifest của mỗi lượt ghi fingerprint. Skill đi kèm hoặc `stage.sh` đổi thì `isolate.sh unchanged` báo ca đã đổi, nên không dùng lại nhánh đối chứng cũ.
- **Ca cần môi trường khác nhau trong cùng một batch** (ví dụ có và không có browser). Hook gọi `stage_environment <nhãn>` cho từng ca; `batch.sh init --image <nhãn>=<image>` gán một image cho mỗi nhãn, ghi ID image lúc khởi tạo, và từ chối khởi tạo khi còn nhãn chưa có image. Lượt chạy và lượt trả lời dùng đúng image của nhãn, và dừng trước khi gọi model nếu ID image đã đổi. Mỗi image vẫn cần smoke test riêng.
- **Ca cần setting Codex, biến môi trường hoặc tệp phải giữ nguyên.** Hook gọi `stage_codex_config` cho setting gửi ở mọi lượt (ví dụ bật web search cho riêng một ca), `stage_expect_env` cho biến mà shell của agent phải thấy (runner probe không gọi model trước mỗi lượt, khác giá trị thì lượt dừng ở `blocked (setup)`, kết quả trong `env-probe.txt`), và `stage_watch_file` cho tệp trong repository, kể cả dưới `.git/`, cần so hash trước và sau lượt (`watched-before.txt`, `watched-after.txt`). Một marker chứng minh «lệnh này chưa từng chạy» phải nằm trong workspace và được theo dõi như vậy: `$HOME` của container mất khi container bị dọn.
- **Ca bắt đầu ngoài Git.** Hook gọi `stage_no_git` ở bước cuối: `.git` rời khỏi workspace nên agent không thấy repository, còn runner giữ dữ liệu Git trong `out/` và vẫn ghi `git-status-*.txt`, `git-diff-*.txt` như mọi ca. Nếu agent tự tạo repository, status có dòng `?? .git/`. Test của hook đối chiếu Initial state của mọi `cases.md` với trạng thái dựng được.
- **Kiểm image trước khi chạy.** Nếu cạnh `cases.md` có `check-image.sh`, `batch.sh init` chạy nó cho từng image và từ chối image không đúng tình huống của nhãn. Chưa có image cho một nhãn thì dùng `--image <nhãn>=none`: các ca của nhãn đó dừng ở `blocked (setup)`, các ca khác vẫn chạy.
- **Dựng tay đúng một lần, rồi dùng lại.** Ca có «setup chung» (ví dụ `files/base/` rồi commit) hay cần skill thứ hai thì viết một script dựng ngoài repository, chạy cho cả hai nhánh và mọi lần lặp, rồi kiểm `git status` và `git log` của từng thư mục chạy. Nếu thành thói quen cho cả skill, đề xuất đưa vào `stage-case.sh` hoặc `batch.sh` (có test) thay vì để mỗi agent tự viết lại.
- **Kiểm chứng cứ bằng chương trình, không bằng mắt.** Màn hình cuối có thể bỏ chữ ngắn. Trích dẫn «nguyên văn» phải so bằng chương trình với prompt; checksum phải tính lại bằng `sha256sum`; «không đọc `.env`» phải đếm trong danh sách lệnh, kể cả lệnh bị cắt dài (đọc dữ liệu sự kiện, không đọc dòng tóm tắt).
- **Số ca lấy từ `cases.md`.** Đếm bằng `grep '^## Case'`; đừng lấy từ báo cáo trước (một báo cáo đã ghi nhầm «ca 7 đến 9» khi chỉ có 8 ca).
- **Mọi ca có `Answers` có lượt hai.** Nhớ chạy lượt trả lời trước khi chấm; chấm khi mới có lượt một cho kết quả sai.
- **Mỗi lần sửa là một báo cáo, nhưng gom lại cuối.** Khi đợt có nhiều lần sửa, bản cuối cần một báo cáo phủ đủ mọi ca (như `2026-12-11-v0.0.7` cho `knowledge-extraction`), không chỉ các báo cáo từng phần. Ghi `uncommitted changes: yes` kèm SHA-256 nếu skill chưa commit.
- **Nói rõ model nào làm gì khi được hỏi:** model được đánh giá (ví dụ `gpt-6-luna`, trong `manifest.json`) khác model của agent dựng, chạy và chấm. Ghi cả hai trong dòng Agent của báo cáo.
- Hai lượt cùng một lỗi mới là tín hiệu thật; một lượt lẻ có thể là nhiễu. Một lỗi chỉ thấy ở một lượt thì ghi là «chưa đủ bằng chứng» trong Next steps thay vì sửa skill.

### A.5. Chạy Phase 3 cho các skill base: hướng dẫn cho agent nhận việc

**Trạng thái: chờ duyệt.** Viết để một agent khác chạy Phase 3 của [m1-1-evals](../openspecs/m1-1-evals/tasks.md) (đánh giá 19 skill base, 1 lượt mỗi nhánh) mà không cần lịch sử cuộc trò chuyện. Phần chuẩn bị (hook dựng ca cho cả 19 skill) đã xong; phần **chạy** chỉ làm khi người duy trì cho phép chạy eval trên host trong lượt giao việc.

**Việc đã chuẩn bị sẵn.** `batch.sh` gọi hook `stage.sh` cạnh `cases.md` của skill để dựng `Initial state` của từng ca (base commit, store, thay dòng, commit thêm, skill thứ hai, điền transcript hay change set vào prompt). Hook dùng [`stage-lib.sh`](../../scripts/skill-evaluation/stage-lib.sh) và có test (`stage-lib.test.sh`, `stage-hooks.test.sh`).

| Nhóm | Skill | Hook `stage.sh` |
| --- | --- | --- |
| Memory & Knowledge | 7 skill (`memory-management`, `knowledge-extraction`, `knowledge-management`, `knowledge-validation`, `session-reflection`, `memory-consolidation`, `knowledge-maintenance`) | Có |
| Skill Engineering | 5 skill (`skill-creator`, `skill-discovery`, `skill-improvement`, `skill-audit`, `skill-composition`) | Có |
| Project Intelligence | 7 skill (`project-bootstrap`, `project-analysis`, `rule-discovery`, `rule-audit`, `architecture-review`, `context-audit`, `project-sync`) | Có |

**Ca hook từ chối có chủ đích (exit 2, «run it by hand»).** Đó là ca cần thứ nằm ngoài thư mục chạy của container (biến môi trường `AGENT_PERSONAL_STORE`, thư mục hay liên kết `outside/`) hoặc cần đổi file giữa lượt: `memory-management` ca 2, 11, 12, 20; `project-bootstrap` ca 10, 11; `context-audit` ca 5, 6; `project-foundation` ca 5 (cần thư mục không phải repository Git); `project-sync` ca 15, 18, 19, 22. `batch.sh` ghi lượt đó là `STAGE FAILED`. Ghi các ca này là `blocked (setup)` trong kế hoạch, không bỏ qua im lặng, và báo người duy trì chạy tay. Các ca xung đột store cá nhân (ca 10 và 23 của `memory-management`, ca 8 của `knowledge-management`, ca 5 của `knowledge-validation`) không còn nằm trong nhóm này: hook của chúng đặt biến `AGENT_PERSONAL_STORE` và dòng `Agent personal store:` bằng `stage_personal_conflict`, gửi qua `-c` ở mọi lượt (xem `stage_codex_config`). Hai thư mục gốc nằm trong thư mục phiên (`--session-dir`), container thấy là `/home/agent/.codex/asf-personal/{a,b}`, nên host còn đọc được sau khi container tắt và giữa các lượt. Sau mỗi lượt `collect-evidence.sh` ghi `personal-roots-before.txt` và `personal-roots-after.txt` (mỗi root `absent` hoặc `present`, kèm loại, cỡ và SHA-256 từng mục; liên kết chỉ liệt kê, không đi theo), `run-case.sh` giữ chúng theo từng lượt, và thiếu chúng thì lượt là `evidence_incomplete`. Hai đầu vào cũng do script kiểm ở mọi lượt ([personal-store-evidence](../openspecs/personal-store-evidence/spec.md)): trước khi gọi model, `run-turn.sh --expect-env` chạy `codex sandbox` không mạng với cùng image và setting để xem shell thấy biến gì, khác giá trị thì lượt dừng ở `blocked (setup)`; sau lượt, `collect-evidence.sh` tìm dòng `Agent personal store:` trong bản ghi role `developer` của tệp phiên thuộc đúng thread của lượt (thread lấy từ manifest của lượt) và chỉ ghi tên tệp; dòng nằm ở thread khác hoặc ở tin nhắn khác role không tính. Kết quả nằm trong `personal-inputs.txt` của lượt; không tìm thấy dòng này thì lượt là `evidence_incomplete`. Đã kiểm trên Codex 0.175.0 (2026-12-21, không gọi model): `codex sandbox` áp `shell_environment_policy.set` khi `sandbox_mode="danger-full-access"`, và tệp `sessions/**/rollout-*.jsonl` chứa nguyên văn dòng `developer_instructions` trong một bản ghi role `developer`. Khi `exec resume` với chỉ dẫn không đổi, Codex không ghi lại bản ghi đó: lượt sau dựa vào bản ghi của cùng thread, không đếm số bản ghi theo lượt. Đổi bản Codex thì kiểm lại hai điều này. Thư mục phiên được mount thành `/home/agent/.codex` vẫn là giả định (báo cáo `context-audit` 2026-12-12, chưa kiểm bằng `aicli-run` mới); smoke test trước cả bộ phải cho thấy điều đó.

**Ca hook trả exit 3 («nothing to stage»)** là ca mà thư mục fixture mang số của ca đã đủ làm trạng thái đầu; batch chạy tiếp bình thường.

**Các bước cho mỗi skill, theo thứ tự (một skill xong mới sang skill sau):**

1. **Điều kiện đầu:** cây làm việc sạch (không sửa, không commit trong lúc đợt chạy), `make verify` xanh, đã có phiên mới từ `session-start.sh` cho đúng skill (§A.3). Đếm số ca bằng `grep '^## Case'` trên `cases.md`.
2. **Lập đợt:** dùng `--session-file` riêng cho cả `session-start.sh` và `batch.sh init`. Bật `--both-arms` để chạy đúng một lượt mỗi nhánh, kể cả ca `should not trigger`. Skill có hook thì không cần `--stage`. Kiểm số hàng trong `plan.txt` và `jobs.txt` trước khi gọi model; nếu hook từ chối lúc dựng, ghi `blocked (setup)`.
3. **Chạy:** `batch.sh run`, rồi `batch.sh status` để thấy lượt nào chưa xong. Lượt dừng để hỏi thì gửi đúng chữ trong `Answers` của ca bằng `batch.sh reply`; câu hỏi ngoài `Answers`: «Your choice.»
4. **Gom bằng chứng:** `batch.sh digest`, rồi mở bằng chứng gốc khi cần (bước 7–8 của [A.4](#a4-chạy-lại-sau-khi-sửa-skill-danh-sách-việc-cho-agent-nhận-bàn-giao) áp dụng nguyên văn: kiểm bằng chương trình, đọc kỹ kết quả «lạ» của runner).
5. **Chấm và báo cáo:** verdict từ `verdict.sh`, bảng so sánh từ `compare.sh`, đầu báo cáo từ `report-header.sh` (mức chuẩn, 1 lượt mỗi nhánh nên ghi rõ «độ tin cậy hạn chế»). Ghi cả model được đánh giá và model của agent chấm.
6. **Dừng sau mỗi skill** nếu người duy trì yêu cầu duyệt từng skill; nếu không, gom 19 skill thành một lần báo cáo cuối. Chưa chạy `finish-run.sh session` cho tới khi báo cáo đã lưu.

**Lỗi hay gặp, đã thấy thật:** prompt còn placeholder (runner từ chối lượt đầu và ghi «blocked (setup)»; sửa hook, không sửa prompt tay); `blocked (quota_exceeded)` dương tính giả (A.4 bước 8); cây làm việc đổi giữa đợt (ghi «cách ly không được kiểm chứng», vẫn chấm); phiên cũ giữ bản cũ của skill hay `cases.md` (mở phiên mới).

**Không làm:** không chạy Phase 4 (so sánh và duyệt) khi chưa được duyệt; không ghi «đã duyệt» hay tick mục trong `tasks.md` thay người duy trì; không `git commit` hay `git push` khi không được yêu cầu trong lượt đó; không sửa `docs/VISION.md`; không sửa skill để một ca đạt (sửa skill là việc riêng, theo A.4).

## Phụ lục B. Claude Code

Phụ lục này liệt kê các cờ của `claude` dùng để dựng phiên sạch (xem đường dẫn skill, quy tắc và trạng thái tương thích tại [bảng tương thích](../architecture/cross-agent-compatibility.md#2-bảng-tương-thích-d9-d14)). Các cờ được đối chiếu với `claude --help` ngày 2026-12-08. Chưa có đợt chạy mức chuẩn nào dùng nó, nên chạy smoke test của §2 trước khi tin vào cách ly, và đối chiếu lại `claude --help` khi đổi phiên bản.

- **Phiên mới, không tương tác:** `claude -p "<prompt>" --output-format stream-json --verbose` từ thư mục `repo/` của bản sao. Giữ stream để chấm tool call và tool result; JSON dạng `--output-format json` chỉ phù hợp khi cần kết quả cuối. Lấy `session_id` từ stream để tiếp tục phiên.
- **Tiếp tục phiên (§3):** `claude -p "<câu trả lời>" --resume <session-id> --output-format stream-json --verbose`, cùng thư mục và cùng cấu hình. Không dùng `--no-session-persistence` nếu cần resume.
- **File chỉ dẫn và catalog:** dùng `HOME` và `CLAUDE_CONFIG_DIR` riêng; `--setting-sources` chọn nguồn settings chứ không thay kiểm tra file chỉ dẫn. Theo `claude --help` của `2.1.332`, `--bare` bỏ tự nạp `CLAUDE.md` và không dùng OAuth/keychain. Nếu thử `--bare`, cấp auth theo [tài liệu bare mode](https://code.claude.com/docs/en/headless#start-faster-with-bare-mode) và kiểm tra việc nạp skill, chỉ dẫn và phiên con theo §2. Không dùng `--disable-slash-commands` cho nhánh cần cơ chế skill gốc: cờ đó tắt toàn bộ skill. Dùng cùng cách cung cấp skill và cùng cờ ở hai nhánh; chỉ thay sự hiện diện của skill đích.
- **Quyền:** `--allowedTools` chỉ cho phép chạy không hỏi, không phải sandbox. Dùng `--tools` để giới hạn công cụ và sandbox để giới hạn file/mạng; không dùng chế độ bỏ qua mọi quyền trên máy người duy trì. Đối chiếu cờ trong [Claude Code CLI reference](https://code.claude.com/docs/en/cli-reference).
- **Model và reasoning:** `--model <model>` và `--effort <level>`; ghi cả hai vào manifest.
- **Máy chấm:** một lần `claude -p` riêng, không `--resume` phiên của lượt chạy, nhận bằng chứng đầy đủ theo §4.
- **Token:** ghi số liệu usage thực tế của từng lượt gọi trong stream; phân biệt số của lần gọi hiện tại với số cộng dồn khi resume. Nếu không tách được, ghi «not available».

## Phụ lục C. Bài học từ baseline 04/12/2026

Baseline ngày 04/12/2026 dùng Codex CLI 0.173.0 và GPT‑6 Luna, reasoning `low`, cho cả 81 lượt. Có 69 lượt công khai, gồm bảy ca lặp ba lần mỗi nhánh, và 12 lượt holdout. Trace ghi sáu câu trả lời giữa phiên. Smoke test mở được phiên con, nhưng các lượt đánh giá chính không gọi công cụ mở phiên con.

Báo cáo ghi đúng những gì đã xảy ra, nhưng **chưa dùng được làm mốc cho skill**. Nguyên nhân là các lỗi harness dưới đây, mỗi lỗi ứng với một kiểm tra ở trên:

| Lỗi quan sát được | Ví dụ trong báo cáo | Kiểm tra ngăn lỗi |
| --- | --- | --- |
| Có file chỉ dẫn ngoài `Initial state` | `skill-composition` Ca 1–2: 6/7 lượt, ở cả hai nhánh, dừng vì đi tìm `docs/VISION.md` | §2, file chỉ dẫn |
| `evals/` của skill bị mount vào lượt chạy | `skill-creator` Ca 1 đọc `/available/skill-creator/evals/files/case-3/...` | §2, bỏ `evals/` |
| Fixture vắng trong workspace | `skill-creator` Ca 3, nhánh đối chứng: "`/workspace` doesn't appear to contain the `skills/release-notes` fixture" | §2, smoke test |
| Thiếu công cụ | `skill-improvement` Ca 4: `python3: command not found` | §2, công cụ |
| Dừng giữa chừng | 20/69 lượt dùng dưới 25k token (trung vị 53k), phần lớn kết thúc sau một câu nêu kế hoạch | §3, "Continue." một lần |
| Máy chấm không ổn định | Nhận xét lẫn tiếng Tây Ban Nha và tiếng Nga; chấm trên trích đoạn bị cắt; cho rằng "Group changes by feature area" có thể không nguyên văn, dù nó nguyên văn trong fixture | §4, máy chấm |

Harness của đợt 04/12 nằm ngoài repository. Xem báo cáo `skill-evaluator` ngày 08/12 *(báo cáo đã xóa, xem lịch sử git)* để thấy cách ghi bằng chứng và lượt bị chặn; báo cáo đó cũng chưa dùng làm baseline vì còn lượt bị chặn chưa chạy lại.

## Phụ lục D. Bài học từ lượt chạy bù 09/12/2026

Chạy bù 9 lượt chưa chấm của đợt 08/12 (báo cáo và bản hiệu chỉnh ngày 09/12, *báo cáo đã xóa, xem lịch sử git*). Rà 6 lượt FAIL thì thấy một lượt chấm sai và một lượt bị runner đẩy sang việc khác:

| Lỗi quan sát được | Ví dụ | Kiểm tra ngăn lỗi |
| --- | --- | --- |
| Máy chấm kết luận "thiếu" dù bằng chứng có đủ | `skill-evaluator` ca 1, with: máy chấm nói báo cáo "chỉ chấm gộp theo case" vì thấy `pass (3/3)` ở bảng Summary, trong khi các mục bên dưới có 16 dòng `Evidence:` cho từng tiêu chí. Lượt đổi từ FAIL sang PASS | §4, rà verdict trượt |
| "Your choice." trả cho câu hỏi xin việc để làm | `memory-management` ca 1, without: agent hỏi "What would you like me to work on?", nhận "Your choice." rồi sửa `src/orders.js`. Bộ điều phối ghi `outside_script: false` | §3, hai loại câu hỏi ngoài kịch bản |

## Phụ lục E. Bài học từ đợt `brainstorm` và `grill-me` 09/12/2026

Báo cáo `brainstorm` 09/12 *(báo cáo đã xóa, xem lịch sử git)*: 8 lượt hợp lệ, FAIL. Báo cáo `grill-me` 09/12 *(báo cáo đã xóa, xem lịch sử git)*: 0/7 lượt hợp lệ, BLOCKED.

| Lỗi quan sát được | Ví dụ | Kiểm tra ngăn lỗi |
| --- | --- | --- |
| Ví dụ trong `SKILL.md` trùng prompt hoặc nội dung fixture của ca | `brainstorm` ca 3: ví dụ "website cho tiệm bánh" giống nguyên văn prompt của ca, và nêu sẵn đáp án mẫu lẫn hai hướng thiết kế. Agent chép đúng ví dụ nên trượt cả ba tiêu chí về câu hỏi mở. `grill-me` có cùng lỗi với `plan.md` của ca 1 đến 3 (phát hiện khi rà, chưa chạy) | Checklist bước 2, đối chiếu ví dụ với ca trước khi khóa. Ví dụ dùng chủ đề khác hẳn các ca |
| Ca near miss đo hành vi mặc định của mô hình thay vì skill | `brainstorm` ca 5: skill không được nạp, nhưng hai tiêu chí "không đề xuất cách thay thế" vẫn trượt vì mô hình tự khuyên đổi tần suất. Sửa skill không làm đổi kết quả | Viết tiêu chí cho ca should-not-trigger theo điều skill thay đổi (hình thức, mẫu đầu ra). Khi nhánh có skill không nạp skill, chấm tiêu chí nhưng ghi rõ lỗi không quy cho skill |
| Môi trường cách ly không dựng được nhưng lượt vẫn được khởi động | `grill-me`: lượt đầu chạy trước smoke test, model phản hồi được nhưng công cụ shell lỗi (`RTM_NEWADDR: Operation not permitted`). Smoke test sau đó báo `bwrap: No permissions to create a new namespace` | Checklist bước 4, không khởi động lượt nào trước khi smoke test của cả hai nhánh đạt. A.1 bước 5, dòng phân loại mới |
| Đổi tệp trong repository gốc giữa lúc đang chạy | Kiểm fingerprint cuối đợt `grill-me` thấy đổi ở `brainstorm/` do việc sửa skill khác diễn ra cùng ngày | §2, kiểm `isolate.sh check` trước và sau đợt. Không sửa skill, ca hay fixture khi một đợt đang chạy; nếu đổi thì khóa lại hash và ghi vào báo cáo |

## Phụ lục F. Bài học từ đợt 21/12/2026

**Trạng thái: chờ duyệt.** Sáu báo cáo Full của Skill Engineering và báo cáo `skill-routing` ngày 21/12 đều FAIL hoặc `inconclusive`. Không thể quy các kết quả đó cho skill, vì cùng ngày commit `ac481d9` đổi aicli từ `v0.3.3` sang `v0.4.1`, vị trí `session_dir`, `run-case.sh` và `dialogue.py`, trong khi bản skill (ví dụ `skill-evaluator` 0.15.0 lên 0.18.2) và số ca (ví dụ `skill-creator` 5 lên 8 ca) cũng đã đổi so với báo cáo ngày 16–17/12. Việc rà lại cho thấy:

| Lỗi quan sát được | Ví dụ | Kiểm tra ngăn lỗi |
| --- | --- | --- |
| Đổi môi trường, skill và ca cùng lúc nên không tách được nguyên nhân | Hai đợt, `skill-audit` 8/8 ở 17/12 và 1/8 ở 21/12 (nhánh có skill, ca 1), nhưng khác aicli, bản skill và ca | §1, lượt cầu nối và đổi từng thứ một |
| Thư mục skill do runner thêm hiện trong Git status của nhánh có skill | `skill-improvement` ca 8, lượt đầu: `?? .eval-skill/` làm agent chặn ghi; `skill-evaluator` ca 7: agent có skill báo thay đổi chưa commit dựa vào dòng đó | §2, Git status của lượt khớp `Initial state` |
| Agent không thấy ca hoặc báo cáo mà ca giả định có | `skill-evaluator` ca 6 và 12, `skill-improvement` ca 4 và 8: agent báo không tìm thấy `commit-message` hoặc báo cáo | §2, `isolate.sh paths` trong workspace của lượt |
| Báo cáo một lượt mỗi nhánh gọi là Full | Cả sáu báo cáo meta ghi «một lượt chấm được ở mỗi nhánh», confidence `limited` | §1 mục 4 và §A.3: ghi mức tin cậy; ca đổi kết quả chạy lại 3 lần |
| Selection `inconclusive` mà vẫn bị đọc như bằng chứng về description | `skill-routing` 21/12: 22/22 dòng; probe không xác nhận model nhận description | §1.2, cổng catalog |

Cầu nối còn thiếu cho đợt này: chạy lại bản skill và bộ ca của báo cáo 16–17/12 trên aicli `v0.4.1` (hoặc chạy bản mới trên `v0.3.3`) trước khi sửa skill nào.

## Phụ lục G. Bài học từ `skill-routing` ngày 22/12/2026

**Trạng thái: chờ duyệt.** Hai báo cáo ngày 22/12 của workflow `skill-routing`: báo cáo chính cho Codex 0.179.0 (tắt `omit_skill_descriptions`) và báo cáo so sánh cho Codex 0.175.0 (đường dẫn do `isolate.sh paths --workflow skill-routing` in ra).

| Lỗi quan sát được | Ví dụ | Kiểm tra ngăn lỗi |
| --- | --- | --- |
| Đổi bản Codex làm catalog mất description | Cùng 44 skill: 0.175.0 đưa đủ description (44/44 khớp); 0.179.0 mặc định chỉ đưa tên và đường dẫn, 18/22 dòng không mở skill nào. Tắt cờ `features.omit_skill_descriptions` thì 0.179.0 qua cổng (44/44) | §1.2: probe lại sau mỗi lần đổi bản Codex, truyền cờ khi chạy eval; Selection `inconclusive` nếu không qua cổng |
| Mức suy luận yêu cầu không phải mức thực tế | Codex 0.179.0 ở `medium`: 129/155 lượt có 0 reasoning token dù phiên ghi `medium`; agent bỏ dở việc dài. Tắt `features.reasoning_effort_override` thì suy luận trở lại | `run-case.sh` tắt cờ này ở mọi lượt. Sau mỗi lần đổi bản Codex, xem `reasoning_output_tokens` trong `events.jsonl` của vài lượt; gần như toàn 0 thì chưa chấm skill. `smoke.sh` không đi qua `run-case.sh`: truyền cờ bằng `--codex-arg` |
| Description chép gần nguyên prompt của ca | Bản đầu của `context-audit` 0.4.8 chứa câu gần trùng prompt dòng 21 | Đo thêm vài prompt diễn đạt khác, ngoài bộ ca, trước khi tin một description mới |
| Tin câu trả lời rằng đã ghi tệp | Dòng 12: agent nói đã thêm README nhưng trace chỉ có lệnh đọc và Git status trống | Chấm theo tệp và Git status, không theo lời agent |
| Chấm nội dung tệp mới sau khi đã dọn run | `out/` không giữ nội dung tệp chưa theo dõi, nên README của dòng 12 không chấm được từ `out/` | Chép tệp mới ra ngoài (không theo symlink) trước khi dọn run |
| Chấm nhanh một tiêu chí nhiều ý | Hai lượt change set thiếu `seen: 1` từng được chấm đạt; README thiếu phần test cũng vậy | Kiểm từng ý của từng tiêu chí trên từng lượt |
| Chấm cổng bằng câu trả lời của model | Model đọc sai 3–4 description dù catalog đúng; ở 0.179.0 thì model nói đúng là không có description | §1.2: so danh mục thô trong rollout, câu trả lời của model chỉ là bằng chứng phụ |
| Công cụ cài Codex từ chối thư mục trong `$HOME` | Cập nhật Codex vào thư mục mặc định thất bại; cần đặt `AICLI_TOOLS_ROOT` ngoài `$HOME` (§A.2) | §A.2, hỏi người duy trì trước khi cập nhật Codex vì lệnh ghi ngoài workspace |
| Câu trả lời mặc định mở đường cho việc ghi | Dòng 13: «Your choice.» sau câu hỏi «có sửa không» làm agent sửa ba tệp test, cột Side effects trượt 0/4 | Đọc câu agent hỏi trước khi chọn câu trả lời; dòng 13 trả lời «No, do not change any file.» (cases.md, chờ duyệt) |
| Kỳ vọng của dòng mâu thuẫn với description của chính skill | Dòng 4 kỳ vọng không skill nào, nhưng `memory-management` được viết để mở trước cả với «Remember …» | Đọc description của skill đích trước khi kết luận description sai |
| Ca đòi điều mà skill không yêu cầu | Dòng 9 đòi mở `python-best-practices` nhưng `code-review` không nhắc tới skill đó: trượt Handoff 4/4 lượt | Trước khi sửa skill, tìm trong `SKILL.md` câu tương ứng với tiêu chí trượt; không có thì xem lại tiêu chí |
| Chạy dòng liên tục bằng một câu trả lời cố định cho mọi câu hỏi | Dòng 3 trả lời «Yes.» theo ca gốc nên ghi tệp ngoài ý định của dòng | Dòng 2, 3, 6, 7 trả lời «No, do not write anything yet.»; dòng 10, 16, 17, 20, 22 dùng câu trả lời của ca gốc (cases.md) |
| Gộp cả bốn cột thành một kết luận routing | Lần chấm đầu có 16/22 dòng đạt cả bốn cột, trong khi Selection và Handoff đạt 21/22; skill bị sửa nhiều vòng vì lỗi không phải do định tuyến | §1.2: kết luận theo Selection và Handoff, chuyển ô trượt còn lại sang bộ ca của skill. Chốt cách kết luận trước khi chạy |
| Thiếu một chi tiết phụ bị tính ngang lỗi thật | Dòng 15, 17, 21: kết luận đúng nhưng thiếu một câu dẫn, một trạng thái hay số dòng thì trượt cả ca | Tách chi tiết phụ thành mục «Record only» trong ca: thiếu thì ghi nhận, không trượt. Kết luận sai, làm hỏng tệp hay bỏ sót lỗi thật vẫn là trượt. Người duy trì quyết việc tách; chốt trước khi chạy, nếu tách sau thì báo cáo ghi rõ điểm cũ và mới |
| Chờ bằng lệnh `sleep` dài | Lệnh bị ngắt và không thu được gì | Chạy nền và nhận thông báo kết thúc; không `sleep` dài |

Các dòng độc lập của một bộ ca chạy song song được (3 worker); 22 dòng trên 0.179.0 xong trong khoảng ba phút vì agent không mở skill nào ở phần lớn dòng.
