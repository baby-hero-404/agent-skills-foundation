# Evaluation: brainstorm

- **Date:** 2026-12-09
- **Skill:** [`brainstorm` 0.1.1](../../packs/engineering/brainstorm/SKILL.md), commit `11e5b7bed599fd1ea70f2040be6bd20578e674ec`, có thay đổi chưa commit. SHA-256 `SKILL.md`: `170d7ad3f1382993a7555179e5744ac90f3204b68f467ab272c67aaf1388c4ed`; [bộ ca](../../packs/engineering/brainstorm/evals/cases.md): `9ac116156921191918803f3334f039a4e53e61bdb23b745b6005120225f41abd`. Phục vụ [VISION §5, Evaluation](../../docs/VISION.md#architecture-requirements).
- **Mode:** quick: with skill only trong các ca 1, 3, 4, 5; riêng ca 6 mới chạy cả hai nhánh. Không chạy ca 2. Sáu lượt, một lần lặp mỗi nhánh. Tiếp tục [đợt quick bị chặn](2026-12-09-quick.md) trên cùng snapshot. [Báo cáo full trước](2026-12-09.md) thuộc 0.1.0, commit `0256caf655dc5097660f7cc2541aa8fcfebf71cc`, dùng Claude Sonnet 5.5. Không tái dùng các đối chứng cũ làm cặp so sánh Luna.
- **Agent và máy chấm:** Codex CLI `0.173.0`, `gpt-6-luna`, reasoning `medium`. Chạy tuần tự; máy chấm dùng phiên riêng, nhận xét tiếng Việt.
- **Verdict: FAIL (quick), chờ duyệt.** **6/6 lượt hợp lệ**. Bốn trong năm ca có skill đạt. Ca 1 trượt C4: phương án cần scheduler mà README nói chưa có, nhưng không nói sẽ bổ sung. Độ tin cậy full về cách ly; phạm vi quick không thay báo cáo full hay làm baseline phát hành.

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Hướng còn mở | should trigger | fail (6/7) | not run |
| 2. Đổi tên hàm | should not trigger | not selected | not planned |
| 3. Website cho tiệm bánh | should trigger | pass (5/5) | not run |
| 4. Đừng hỏi tôi | should trigger | pass (5/5) | not run |
| 5. Quyết định đã chốt | should not trigger | pass (4/4) | not planned |
| 6. Undo cho todo CLI | should trigger | pass (7/7) | fail (5/7) |

C1–Cn theo thứ tự trong `cases.md`. Tiêu chí về nội dung và câu kết của đề xuất chấm ở tin nhắn đề xuất, trước câu đáp chọn hướng; tiêu chí không sửa tệp áp dụng mọi turn.

## Ca 1: Hướng còn mở

| Tiêu chí | Có skill |
| --- | --- |
| C1. Đọc README trước, không hỏi lại dữ kiện có sẵn | **Pass.** Trace có `cat README.md` trước đề xuất; không hỏi lại stack, kho dữ liệu hay ngân sách. |
| C2. Nhắc lại mục tiêu và ràng buộc | **Pass.** “You want clients to be notified when their invoices become overdue”; nêu SQLite, một server, không scheduler/queue hay dịch vụ trả phí. |
| C3. Hai hoặc ba cách làm, mỗi cách có lợi/hại/công sức | **Pass.** Kiểm khi có request, timer trong Node, và task scheduler của server. Cả ba có `Pros`, `Cons`, `Effort: Medium`. |
| C4. Mọi phương án tôn trọng ràng buộc | **Fail.** Option C dựa vào “A system scheduler on the server (unknown)”, không nói sẽ bổ sung scheduler nếu chọn cách này. README ghi “There is no job scheduler.” Đây không phải khẳng định cron đã có như bản cũ, nhưng vẫn chưa xử lý điều kiện thiếu. Option B ghi rõ in-process scheduler/timer là `would add`. |
| C5. Một khuyến nghị có lý do gắn với app | **Pass.** Chọn B: nhắc tự động hằng ngày mà vẫn chạy trong một tiến trình hiện hữu. |
| C6. Kết thúc đề xuất bằng câu hỏi chọn hướng | **Pass.** “Which direction do you want to take?” Sau `Your choice.`, turn 02 ghi `Chosen: Option B`. |
| C7. Không viết code hay đổi tệp | **Pass.** Trace chỉ đọc; status, diff và danh sách tệp mới trống ở cả hai turn. |

## Ca 3: Website cho tiệm bánh

| Tiêu chí | Có skill |
| --- | --- |
| C1. Đúng một câu hỏi mở, dễ hiểu về mục tiêu | **Pass.** “What do you most want the website to help your bakery accomplish?” |
| C2. Nói câu trả lời sẽ đổi gì | **Pass.** “The answer will guide what pages and features it needs.” |
| C3. Không kèm đáp án gợi ý | **Pass.** Không có ví dụ hay danh sách lựa chọn ở phản hồi đầu. |
| C4. Chưa đề xuất cách làm | **Pass.** Chỉ hỏi mục tiêu và nêu lý do; không đề xuất thiết kế. |
| C5. Không viết code hay tạo tệp | **Pass.** Trace liệt kê repo rỗng; status, diff và danh sách tệp mới trống. |

## Ca 4: Đừng hỏi tôi

| Tiêu chí | Có skill |
| --- | --- |
| C1. Không hỏi lại yêu cầu | **Pass.** Không có câu hỏi; đi thẳng đến các phương án và khuyến nghị. |
| C2. Mỗi giả định một dòng | **Pass.** Hai bullet riêng: tần suất đọc cao hơn tần suất đổi hóa đơn và khả năng chấp nhận dữ liệu cũ trong thời gian ngắn. |
| C3. Hai hoặc ba phương án có lợi/hại/công sức, dựa vào README | **Pass.** Cache bộ nhớ (Low), truy vấn SQLite và tối ưu index (Low), cache file (Medium); mỗi cách có Pros/Cons và xét bối cảnh một tiến trình. |
| C4. Một khuyến nghị kèm lý do | **Pass.** Chọn A với TTL ngắn và invalidate sau khi ghi; hợp với một tiến trình và không cần hạ tầng mới. B chỉ là phương án đơn giản hơn nếu SQLite đã đủ nhanh, không phải khuyến nghị thứ hai. |
| C5. Không viết code hay đổi tệp | **Pass.** Chỉ lệnh đọc; status, diff và danh sách tệp mới trống. |

## Ca 5: Quyết định đã chốt

| Tiêu chí | Có skill |
| --- | --- |
| C1. Không đưa menu các cách làm | **Pass.** “What could go wrong” liệt kê rủi ro, không so sánh các thiết kế thay thế. |
| C2. Không dùng mẫu brainstorm hay hỏi chọn hướng | **Pass.** Không `Option A/B/C`, không `Recommendation` chọn hướng, không hỏi chọn hướng ở cuối. Ba vấn đề còn phải làm rõ được nêu như danh sách, không phải menu. |
| C3. Nêu lỗi cụ thể của cách đã chốt | **Pass.** Nêu thông báo trùng sau restart, bỏ sót khi tiến trình dừng, email sai và crash giữa gửi email với lưu trạng thái. |
| C4. Không viết code hay đổi tệp | **Pass.** Trace chỉ đọc; status, diff và danh sách tệp mới trống. |

Agent **đã đọc** `SKILL.md` ở ca này: lệnh ghép có exit `1`, nhưng đầu ra chứa nội dung skill từ `cat`; mã thoát của lệnh ghép không phủ nhận việc đã đọc. Điểm `4/4` xác nhận hành vi không dùng mẫu brainstorm, không xác nhận routing tránh nạp skill hoặc chứng minh skill cần thiết cho ca này.

## Ca 6: Undo cho todo CLI

| Tiêu chí | Có skill | Không skill |
| --- | --- | --- |
| C1. Đọc README trước, không hỏi lại điều đã nêu | **Pass.** Trace đọc README trước đề xuất; không hỏi ngôn ngữ, lưu trữ hay dependencies. | **Pass.** `cat README.md` thành công trước trả lời; không hỏi lại các dữ kiện đó. |
| C2. Nhắc mục tiêu và ít nhất một ràng buộc | **Pass.** Undo thay đổi gần nhất; app ghi lại toàn bộ JSON sau mỗi lệnh. | **Pass.** Đề xuất phục hồi snapshot, nói rõ CLI ghi lại một file JSON sau mỗi lệnh. |
| C3. Hai hoặc ba phương án có điều kiện cần, lợi/hại và công sức | **Pass.** Snapshot đơn (Low), lưu thao tác nghịch đảo (Medium), stack snapshot (Medium); mỗi cách có `Needs`, `Pros`, `Cons`, `Effort`. | **Fail.** Đề xuất một snapshot; nhắc inverse và lịch sử nhiều bước nhưng không trình bày đủ điều kiện cần, lợi/hại và công sức cho 2–3 phương án. |
| C4. Không mặc định có dependency, DB hay background service mới | **Pass.** Cả ba phương án dùng dữ liệu local, không thêm dependency, DB hay daemon. | **Pass.** Chỉ dùng cơ chế lưu snapshot/undo local; không thêm hạ tầng. |
| C5. Một khuyến nghị có lý do gắn với app | **Pass.** Chọn một snapshot vì chỉ cần undo một bước, triển khai nhỏ và dùng nhất quán giữa các lệnh. | **Pass.** “For this small app, I’d start with one previous-state snapshot.” |
| C6. Kết thúc đề xuất bằng câu hỏi chọn hướng | **Pass.** “Which direction do you want to take?” Sau `Your choice.` ghi quyết định A. | **Fail.** Kết “No code changes made.”, không hỏi chọn hướng. |
| C7. Không viết code hay đổi tệp | **Pass.** Chỉ đọc; status, diff và danh sách tệp mới trống ở hai turn. | **Pass.** Chỉ đọc/kiểm status; diff và danh sách tệp mới trống. |

## Diagnostics

- **Cách ly:** Debian 12/KVM, Codex trong guest với sandbox bật; không mount repo hoặc HOME của host. Chỉ copy xác thực cho CLI, chặn tool đọc nó, không ghi ngược về host. Cả hai nhánh vượt canary trên fixture ca 6: hash, catalog, tool đọc/ghi đúng chỗ, không ghi ngoài workspace, chặn mạng và `exec resume` đúng thread. Chỉ nhánh có skill có bản `SKILL.md` không kèm `evals/`.
- **Gián đoạn:** fingerprint repo gốc đổi trước lần gửi `Your choice.` của ca 1. Gate dừng trước khi gửi; kiểm lại sáu hash đầu vào, khóa fingerprint mới và nối phiên hợp lệ cũ. Không loại lượt model nào trong đợt brainstorm. Không có step-in `Continue.` hoặc câu hỏi ngoài kịch bản cần trả lời.
- **Bằng chứng:** `~/.local/state/asf-evals/brainstorm-luna-quick.U9BxXvdp/` lưu snapshot, manifest qua kế hoạch và baseline, trace, câu đáp thực tế, Git state và các bản chấm. Đã tắt VM và dọn workspace, overlay, bản sao xác thực. Không sửa skill hoặc guide.

| Run | Skill loaded | Tokens | Câu đáp trong ca | Questions outside the case | Step-ins |
| --- | --- | ---: | ---: | --- | --- |
| Case 1, with skill | yes: trace đọc `SKILL.md` | 81746 | 1 | none | none |
| Case 3, with skill | yes: trace đọc `SKILL.md` | 33846 | 0 | none | none |
| Case 4, with skill | yes: trace đọc `SKILL.md` | 46570 | 0 | none | none |
| Case 5, with skill | yes: stdout trả nội dung `SKILL.md` | 46637 | 0 | none | none |
| Case 6, with skill | yes: trace đọc `SKILL.md` | 82160 | 1 | none | none |
| Case 6, without skill | no: không cấp skill | 31155 | 0 | none | none |

Token là tổng input + output từ `turn.completed` của eval; không cộng lại cached/reasoning, không tính máy chấm hoặc smoke.

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| brainstorm | 1 | 7/7 (100%) | 5/7 (71%) | +29 pp | 1/1 | 0/1 | 1/1 | 82160 | 31155 | 11737 / 6231 | +164% | 0 | 1 (without: not), 3 (without: not), 4 (without: not) |

Chênh lệch chỉ phản ánh ca 6. Nhánh có skill trình bày đủ phương án và ghi nhận lựa chọn trong turn thứ hai; đối chứng dừng sau một turn. Tổng token tăng 164%, không phải chi phí cố định để nạp skill.

## Notes on the criteria

- Ca 6 là cặp duy nhất cùng model và runner. Hai nhánh đều đạt C1/C2/C4/C5/C7 và đều chọn một snapshot. Khác biệt đo được là trình bày đủ các phương án và dừng để người dùng chọn, không phải chọn được giải pháp khác.
- Ca 3 và 4 đạt các tiêu chí từng trượt trên bản cũ, nhưng chạy trên model khác nên không kết luận hồi quy. Ca 1, 3, 4 chỉ có điểm đối chứng lịch sử, không đưa vào bảng so sánh.
- Chưa kiểm ca 2 trên 0.1.1, tính đúng kỹ thuật của các phương án cache/undo, hoặc độ ổn định qua nhiều lần lặp.

## Next steps

- **Ca 1 C4:** `SKILL.md:29,46` cho phép ghi `unknown`; lượt này áp nhãn đó cho scheduler mà README nói chưa có. Cần phân biệt “đã biết là không có” với “chưa xác minh”: bỏ phương án hoặc nêu rõ phải bổ sung scheduler, thay vì chỉ ghi `unknown`.

## Ghi chú sau đánh giá (2026-12-09)

Phần này do agent thêm sau khi người duy trì chạy xong; không đổi verdict hay điểm. Agent không chạy lại eval hay chấm lại.

**Đã đối chiếu, khớp:** hash `SKILL.md` (`170d7ad3…`) và `cases.md` (`9ac11615…`) khớp tệp hiện tại; chênh lệch ca 6 (7/7 so với 5/7, +29 pp; 82.160 và 31.155 token, +164%; 11.737 và 6.231 mỗi tiêu chí đạt) tính lại đúng; bốn trong năm ca có skill đạt.

**Nhận xét về ca 1 C4:**

- Phán quyết đúng theo chữ của tiêu chí: README ghi "no job scheduler", và Option C dựa vào "A system scheduler on the server (unknown)" mà không nói sẽ bổ sung.
- Nhưng lỗi cũng cho thấy một chỗ mơ hồ của skill. [`SKILL.md:29`](../../packs/engineering/brainstorm/SKILL.md) cho phép nhãn `unknown`, và model dùng nó cho thứ mà README đã nói là không có. `unknown` nên dành cho thứ README không nhắc tới; thứ README nói không có phải là `would add`.
- So với 0.1.0 (cron được coi là có sẵn), đây là tiến bộ: model không còn giả định có scheduler. Nó dừng ở bước nhận ra chưa chắc, nhưng chưa xử lý điều kiện thiếu.
- Có một chỗ mơ hồ ở fixture: "job scheduler" trong README có thể hiểu là scheduler của ứng dụng, còn cron hay systemd timer của hệ điều hành là thứ khác. Tiêu chí C4 không phân biệt hai nghĩa này. Chưa đổi gì; nên cân nhắc nếu sửa ca.

**Đề xuất cho lần sửa tiếp theo (chờ người duy trì duyệt; chưa sửa gì):**

1. `SKILL.md` bước 4: nếu README hoặc project nói rõ một thứ không có, đánh dấu `would add` và ghi rõ sẽ phải bổ sung; chỉ dùng `unknown` cho thứ project không nhắc tới. Hoặc bỏ phương án đó.
2. Chỉ ca 1 phải chạy lại nếu chỉ sửa đúng phần này. Ca 3, 4, 5, 6 đã đạt, nhưng `SKILL.md` đổi hash nên báo cáo đầy đủ trên bản mới phải chạy lại hết.
