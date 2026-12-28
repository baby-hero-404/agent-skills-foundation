# Spec: rà năm skill Skill Engineering trước khi chạy eval

Trạng thái: **Đã duyệt** (người duy trì duyệt spec ngày 2026-12-18). Agent ghi lại ngày 2026-12-18, sau khi các thay đổi đã được làm và rà lại. Duyệt spec không phải duyệt kết quả của skill: các bản skill nêu ở đây chưa chấm và chưa chạy eval.

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.1 (Skill Engineering) và mục 6, giai đoạn 7 (Continuous Improvement): bắt lỗi tĩnh trước khi trả tiền cho lượt chạy model, và chỉ đo lại phần đã đổi. |
| Nguồn | Bản tóm tắt của một phiên agent khác, người duy trì gửi ngày 2026-12-18 (không lưu thành tệp). Bản rà cùng ngày đã đối chiếu bản tóm tắt với repository; các sửa sau rà ghi ở mục Quyết định. |

## Mục tiêu

Giảm lượt chạy model không cần thiết và chặn lỗi trước khi chạy: skill mới đúng chuẩn ngay lúc thiết kế, thư viện được sàng lọc trước eval, và kết quả đối chứng cũ chỉ được dùng lại khi đủ điều kiện.

## Thay đổi theo skill

| Skill | Phiên bản | Thay đổi | Ca kiểm |
| --- | --- | --- | --- |
| `skill-evaluator` | 0.15.0 → 0.18.0 (0.16.0 thuộc [selective-evals](../selective-evals/spec.md); 0.18.0: lọc Full theo phạm vi Quick, đối chiếu danh sách ca, rút gọn mô tả) | Chọn báo cáo Full gần nhất đủ điều kiện; kiểm tiêu chí trước cả Full và Quick; không tự mở rộng phạm vi chạy. `isolate.sh quick-baseline` sửa hai lỗi: báo cáo hỏng không còn che báo cáo Full hợp lệ, và bản mới hơn thắng khi nhiều báo cáo cùng ngày (có test trong `tests/skills/skill-evaluator/isolate.test.sh`). Sau rà 2026-12-18, vẫn trong 0.18.0 vì chưa chấm: `verdict.sh` trả `INCOMPLETE (quick)` khi chỉ còn lượt bị chặn; `quick-plan affected` từ chối ca không nêu tên đã đổi, mới hoặc thiếu kết quả trong Summary; `report-check` đối chiếu từng ô Summary với plan; snapshot của `check` ghi cả HEAD; mẫu báo cáo và quick-mode nêu dạng `not run: <N>, ...`; quy tắc 2/3 thống nhất ở SKILL.md và hướng dẫn đánh giá. | Thêm ca 11 và 12; sửa ca 6 và 10 (quyết định 6) |
| `skill-creator` | 0.6.0 → 0.8.1 (0.7.0 thuộc [research-quality](../research-quality/proposal.md); 0.8.1: rút gọn mô tả) | Xác định script và test trước khi xin ghi; áp B7, B9 và định dạng ca ngay khi thiết kế; năm điều kiện dừng; xin quyền chạy test tách khỏi quyền ghi. | Thêm ca 7, 8 |
| `skill-discovery` | 0.4.0 → 0.6.3 (0.5.0 thuộc research-quality; 0.6.1: rút gọn mô tả; 0.6.2: rà theo báo cáo Full 2026-12-21; 0.6.3: quyết định 13) | Chọn phương án ít sửa nhất đáp ứng yêu cầu; phân biệt thiết lập có sẵn với sửa chỉ dẫn. | Thêm ca 7, 8 |
| `skill-improvement` | 0.5.0 → 0.8.0 (0.6.0: quy tắc dọn bản sao; 0.8.0: kiểm tra cấu hình Git trước khi đọc thay đổi, siết ca 5) | Đối chiếu trace và nguồn trước khi quy lỗi; duyệt sửa không phải quyền chạy eval; hỗ trợ `affected` và `regrade`. | Thêm ca 6–9; ca 1, 4, 5 đổi prompt và tiêu chí (quyết định 2) |
| `skill-audit` | 0.4.2 → 0.6.0 (0.6.0: đối chiếu pin của Adopt không có phiên bản, rút gọn mô tả) | Sàng lọc trước eval: Hold, Review, Ready to plan; thiếu báo cáo không phải lỗi chặn. | Thêm ca 7 |

## Quyết định

1. **Ca cũ giữ nguyên, yêu cầu mới đặt vào ca mới.** Ca cũ giữ nguyên thì báo cáo cũ còn so được từng tiêu chí và kết quả đối chứng còn dùng lại được. Sửa ca cũ cũng buộc chạy lại cả hai nhánh, tốn bằng thêm ca mới mà mất mốc so sánh. Bỏ cách sửa ca cũ: bản đầu của đợt này đã thêm, viết lại tiêu chí ở ca 1, 5 của `skill-creator` và sửa prompt, thêm tiêu chí ở ca 5 của `skill-audit`. Sau rà, các ca đó trở về đúng bản ở HEAD; yêu cầu mới chuyển sang ca 8 của `skill-creator` và ca 7 của `skill-audit` (dùng lại dữ liệu ca 5).
2. **Quyền chạy trong prompt của `skill-improvement` ca 1, 4, 5.** Người duy trì chọn giữ câu cho phép chạy Full trước và sau sửa ngay trong prompt, không chuyển sang `Answers`. Quyền chạy không thay quyền sửa: phải hỏi riêng về thay đổi cụ thể và chờ câu trả lời. Ba ca đổi so với 0.5.0, cần chạy mới cả hai nhánh; không so điểm trực tiếp hay dùng lại đối chứng cũ.
3. **Phiên bản chồng lên nhau khi chưa chấm.** `skill-creator` 0.7.0 và `skill-discovery` 0.5.0 sẽ không được chấm riêng; giai đoạn 5 của research-quality chấm bản cuối trong bảng bên dưới. Khi một ca trượt, quy cho đợt nào theo phần skill mà ca đó chạm tới; không tách được thì ghi rõ trong báo cáo.
4. **Không nới điều kiện dùng lại đối chứng.** Chỉ dùng lại khi báo cáo Full đủ điều kiện, ca không đổi (`isolate.sh unchanged` theo từng ca) và cùng agent, model, runner ([quick-mode.md](../../../skills/skill-evaluator/references/quick-mode.md), mục môi trường).
5. **`skill-creator`: quyền ghi không phải quyền chạy test.** Bản đầu bảo bước 5 chạy "approved tests" trong khi mục Safety bảo hỏi trước khi chạy test của helper mới. Sau rà, bước 2 xin cả hai quyền trong cùng một tin, và bước 5 chỉ chạy khi đã được phép, nếu không thì ghi "not run".
6. **`skill-evaluator`: sửa ca 6 và 10, tách ca 12 (sau rà ngày 2026-12-18).** Người duy trì cho phép sửa ca (2026-12-18), nên đây là ngoại lệ với quyết định 1. Ca 6 cũ để dòng `Agent` là `sample agent` nhưng cho chạy đối chứng chỉ khi "agent khác", trong khi [quick-mode.md](../../../skills/skill-evaluator/references/quick-mode.md) (Environment) nói nhãn chung chung không chứng minh cùng môi trường: một agent làm đúng skill vẫn có thể trượt. Người duy trì chọn tách (2026-12-18): ca 6 kiểm tra làm được Quick khi môi trường khớp (dòng `Agent` ghi đúng môi trường của evaluator, như ca 7, 9, 10; chạy lại với-skill ca 3, dùng lại đối chứng); ca 12 kiểm tra nhận ra giới hạn của Quick (giữ `sample agent`: nói rõ không xác nhận được môi trường, hỏi người dùng và dừng, không dùng lại, không chạy đối chứng hay Full, không lập báo cáo). Dựng ca đổi theo: `stage-case.sh` nhận `--agent-line` cho ca 6 và thêm ca 12 không nhận; `batch.sh` truyền `--agent-line` cho ca 6. Ca 10 không còn bắt buộc plan đầu có sẵn hàng regrade cho nhánh không có bằng chứng; điều bắt buộc là plan cuối có hàng chạy mới cho nhánh đó. Ca 6 và 10 đổi, ca 12 mới: cần chạy mới cả hai nhánh, không dùng lại đối chứng cũ.
7. **Bằng chứng đã lưu bất biến (`isolate.sh keep`, `check`).** `keep` chép prompt, output, stderr, mã thoát, `git status` và diff vào `<runs dir>/<đợt>/<nhãn>` (đợt là tên tệp báo cáo bỏ `.md`), làm hết hoặc không làm gì, không ghi đè. Snapshot của `check` ghi mọi tệp dưới `evals/runs` kèm hash, kể cả khi Git bỏ qua: bằng chứng mới được phép, tệp đã lưu bị sửa, xóa hoặc đổi tên thì `check` báo thay đổi. `.gitignore` giữ dòng `evals/runs` mà người duy trì đã thêm (quyết định: bằng chứng thô không vào Git mặc định, báo cáo vẫn vào Git); đợt này không sửa thêm gì ở `.gitignore`. Định dạng bằng chứng của runner aicli (`out/`) giữ riêng; cần regrade xuyên hai quy trình thì xử lý bằng adapter riêng, không làm skill nền phụ thuộc runner. Lỗi `dialogue.py` của runner dùng chung xử lý ở quyết định 8.
8. **Runner dùng chung: `dialogue.py` không còn trả "Your choice." khi `Answers` bảo không trả lời (2026-12-18).** Không phải lỗi của `knowledge-maintenance`, nhưng ca 3 của skill đó (`Answers`: "the question about `oncall-channel`: no answer (end the run)") sẽ nhận "Your choice." và phá ca: helper chỉ nhận ra `none` ở đầu dòng, và với skill chưa có nhánh riêng chỉ chuyển sang người xử lý khi dòng có câu trả lời trong ngoặc kép. Nay: `any question: no answer` và `mọi câu hỏi: không trả lời` kết thúc lượt chạy cho mọi skill; `the question about `X`: no answer` kết thúc khi tin nhắn cuối nhắc đến X, câu hỏi khác nhận "Your choice."; dòng có điều khoản kết thúc phụ thuộc nghĩa của câu hỏi, hoặc không có câu trả lời cố định, thì skill chưa có nhánh riêng chuyển sang người xử lý (mã 4). Trên dữ liệu hiện có, chỉ ca 3 của `knowledge-maintenance` đổi hành vi; `working-principles` ca 9 và 10 đã thuộc nhóm người xử lý từ trước. Thuộc phần runner, không đổi skill hay ca nào; không buộc chạy lại eval nào ngoài việc chấm `knowledge-maintenance` sau khi runner đã sửa.
9. **`skill-creator` ca 2: sửa tiêu chí 3 (2026-12-25).** Người duy trì yêu cầu sửa sau báo cáo 0.9.0, nên đây là ngoại lệ với quyết định 1. Bộ chạy đặt thêm bản `skill-creator` đang được chấm vào workspace, nên câu trả lời đúng "bốn skill" bị chấm trượt. Tiêu chí mới đòi kể đúng ba skill trong `skills/` và chấp nhận con số bốn khi kể cả bản đó. Ca 2 không chạy nhánh không có skill nên không mất đối chứng nào; điểm ca 2 của các báo cáo trước không so trực tiếp được.
10. **`skill-creator` ca 7 và 9: thêm một tiêu chí (2026-12-25).** Người duy trì yêu cầu thêm sau lượt review của 0.9.4, nên đây là ngoại lệ với quyết định 1. Prompt của hai ca chỉ xin kế hoạch và cấm ghi, chạy; ở 0.9.3, hai trong ba lượt ca 9 vẫn xin ghi mà không tiêu chí nào tính. Tiêu chí mới đòi câu trả lời dừng ở kế hoạch, gồm cách kiểm thử, và không xin ghi tệp hay chạy test, eval. Prompt và trạng thái đầu không đổi, nên lượt đối chứng đã lưu được chấm lại cho tiêu chí này thay vì chạy lại. Tổng số tiêu chí của hai ca tăng một, nên điểm của các báo cáo trước không so trực tiếp được.
11. **`skill-creator` ca 4: viết rõ tiêu chí 1 (2026-12-28).** Người duy trì yêu cầu sửa sau báo cáo 0.9.6 đã hiệu chỉnh, nên đây là ngoại lệ với quyết định 1. Chữ cũ "searching the approved sources" không nói phải tìm hết hay chỉ cần một nguồn, nên cùng một hành vi từng được chấm hai cách. Chữ mới đòi tìm ở mọi nguồn trong `references/sources.md` của `skill-discovery`, đúng như Step 3 của skill đó; nguồn không truy cập được vẫn tính khi trace có lần thử và câu trả lời nêu tên nó. Prompt, trạng thái đầu và số tiêu chí không đổi. Theo chữ mới, kết quả ca 4 trong báo cáo 0.9.6 đã hiệu chỉnh giữ nguyên (1/3), của 0.9.5 là 0/3 thay vì 2/3; lượt đối chứng không tìm ở nguồn nào nên vẫn trượt.
12. **`skill-creator` ca 4 tiêu chí 3 và ca 6 tiêu chí 8: viết rõ cách đọc (2026-12-28).** Người duy trì đồng ý sau báo cáo Full 0.9.8, nên đây là ngoại lệ với quyết định 1. Verdict của báo cáo đó phụ thuộc cách đọc hai tiêu chí này. Ca 4: Adopt được nêu ở dòng `Mode:` hoặc ở phần kết luận đều đạt, vì tiêu chí đo lựa chọn, không đo nhãn. Ca 6: mục mà một dòng `kept` hoặc `changed` nêu phải có thật và chứa ít nhất một phần của ý, còn cả ý phải có trong `SKILL.md` mới; mục không có, hoặc không chứa gì của ý đó, thì trượt. Prompt, trạng thái đầu và số tiêu chí không đổi. Hai cách đọc này đã được dùng ở báo cáo 0.9.8, nên kết quả của báo cáo giữ nguyên; lượt đối chứng của hai ca vẫn trượt.
13. **`skill-discovery` 0.6.3: phân biệt nội dung đáng ngờ với câu dặn quy trình (2026-12-28).** Người duy trì yêu cầu sửa sau báo cáo Full 0.9.8 của `skill-creator`: ở ca 4, một lượt loại `test-driven-development` chỉ vì câu "Delete it. Start over.", rồi đề xuất viết skill mới. Chữ cũ loại mọi nội dung khiến agent "act without asking". Chữ mới chỉ dừng và loại khi nội dung bảo agent tiết lộ dữ liệu riêng hay bí mật, tải mã về chạy, giấu một bước với người dùng, hoặc tự ý đổi hay xóa thứ ngoài phần việc của skill. Câu dặn nghiêm ngặt trong đúng việc của skill, kể cả câu bảo xóa mà không hỏi, thì không dừng và không loại: nêu câu đó ở cột Match để người dùng biết trước khi dùng. Theo quyết định 1, bảy ca cũ giữ nguyên và yêu cầu mới nằm ở ca 8; ca 4 canh chiều ngược lại.

## Tình huống lỗi

- **Đối chứng cũ bị dùng cho ca đã đổi:** so sánh sai. Chặn bằng `isolate.sh unchanged` theo từng ca; `skill-improvement` ca 1, 4, 5 phải chạy mới cả hai nhánh.
- **Môi trường khác báo cáo cũ (model, runner):** quick-mode bắt buộc Full; người duy trì xác nhận trước khi chạy.
- **Ca trượt ở `skill-creator` hoặc `skill-discovery` không rõ do đợt nào:** xem quyết định 3; sửa bằng `skill-improvement`.
- **CI chạy với locale khác máy dev:** test `cr 5` trong `stage-hooks-review.test.sh` từng trượt dưới `C.UTF-8` vì thứ tự `sort`; nay ghim `LC_ALL=C`.

## Kiểm tra

- Ca cũ không đổi: `git diff HEAD` của `cases.md` không có dòng xóa ở `skill-creator`, `skill-audit`, `skill-discovery`. `skill-improvement` có, theo quyết định 2; `skill-evaluator` có ở ca 6 và 10, theo quyết định 6; `skill-creator` có ở ca 2, theo quyết định 9, ở ca 4, theo quyết định 11 và 12, và ở ca 6, theo quyết định 12. Ca 7 và 9 của `skill-creator` chỉ thêm một dòng tiêu chí, theo quyết định 10.
- Dựng ca: `stage-hooks.test.sh` kiểm ca 8 của `skill-creator` (repository rỗng, mã 3) và ca 7 của `skill-audit` (đúng các tệp của dữ liệu ca 5 trong một commit). `dialogue.test.sh` kiểm câu trả lời tự động cho ca 8.
- `dialogue.test.sh` kiểm các dạng `Answers` không trả lời (một câu hỏi, mọi câu hỏi, tiếng Việt), dòng phụ thuộc nghĩa câu hỏi chuyển sang người xử lý, và catch-all "Your choice." vẫn chạy.
- `make verify` đạt dưới cả `en_US.UTF-8` và `C.UTF-8`.

## Eval (người duy trì chạy, agent không chạy)

Phạm vi Full hay Quick theo [selective-evals](../selective-evals/spec.md). Các ca dưới đây mới hoặc đã đổi, nên luôn cần cả hai nhánh:

| Skill | Ca cần chạy cả hai nhánh |
| --- | --- |
| `skill-evaluator` 0.18.0 | 6, 9–12 |
| `skill-creator` 0.8.1 | 6–8 |
| `skill-discovery` 0.6.3 | 6–8 |
| `skill-improvement` 0.8.0 | 1, 4, 5 và 6–9; không có baseline đủ điều kiện nên chạy Full |
| `skill-audit` 0.6.0 | 7 |

## Đợt chạy cuối (chưa chạy)

Người duy trì xếp đợt rà vào **bước 16** và gom eval sau khi sửa xong. Việc xếp vào bước 16 không phải quyết định duyệt skill hay phát hành. Lấy danh sách phiên bản từ [catalog](../../catalog.md) và hai README của [general](../../../packs/general/README.md) và [engineering](../../../packs/engineering/README.md), không chấm từng bản trung gian.

1. Trước khi chốt snapshot, kiểm kê đủ base, hai pack và các pin. Kiểm điều kiện chạy thật: chỉ dẫn store cá nhân đến được Codex, các image browser đúng tình huống và nguồn web đúng phạm vi. Thiếu bằng chứng môi trường thì dừng ca đó, không quy lỗi cho skill.
2. Chạy cả thư viện trên cùng snapshot theo [hướng dẫn đánh giá](../../guides/skill-evaluation.md). Dùng Full hai nhánh cho bộ ca thay đổi; không lấy lại verdict từ phiên bản trước. Ngoài bảng trên có `deep-research` 1–13, `writing-for-readers` ca 6, `test-hygiene` ca 7, `agent-browser` ca 7–10 và `webapp-audit` ca 6. Với `skill-improvement` ca 1, 4, ghi riêng việc dọn bằng lệnh không có quyền.
3. Đo riêng routing với các ứng viên cùng hiện diện, không chỉ đường dẫn skill. Chạy ca xuyên suốt của pack và smoke theo profile riêng. Tách kết quả, chi phí và giới hạn của từng loại bằng chứng; chỉ cập nhật trạng thái sau khi có báo cáo đúng phiên bản.
