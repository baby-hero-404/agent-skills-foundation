# Tasks: đợt chạy eval cuối và vòng sửa theo từng đợt

Trạng thái: **chờ duyệt phần còn lại**. Người duy trì đã chọn môi trường, phạm vi Full và giới hạn số vòng đánh giá (2026-12-21). Kế hoạch này chưa chạy eval.

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 6, giai đoạn 7 (Continuous Improvement). Triển khai mục «Đợt chạy cuối» của [spec.md](spec.md), bước 16 của lộ trình. |
| Nguồn | Danh sách phần còn cần chạy eval do người duy trì gửi 2026-12-21, đối chiếu với [catalog](../../catalog.md), README của hai pack, [selective-evals](../selective-evals/spec.md) và [hướng dẫn đánh giá](../../guides/skill-evaluation.md). Kế hoạch Full đầu tiên có 46 skill, 724 lượt cơ sở theo `isolate.sh plan`: hai nhánh cho ca `should trigger`, chỉ nhánh có skill cho ca `should not trigger`. Không tính vào 724 lượt: routing, workflow, smoke, lần lặp thêm cho ca an toàn, phiên con, phiên chấm và holdout. |

Người duy trì chạy eval; agent không chạy ([quy tắc làm việc](../../../AGENTS.md)). Agent đọc kết quả, phân tích, đề xuất sửa và chờ duyệt.

## Quyết định và câu hỏi còn mở

- [ ] **Điều kiện sang skill kế.** Đề xuất: quick PASS là đi tiếp, Full xác nhận gom ở cuối mỗi đợt. Lựa chọn khác: cần Full PASS mới đi tiếp.
- [x] **Môi trường và phạm vi.** Chạy Full toàn bộ ca hiện hành của mọi skill trên aicli v0.4.1, gồm cả hai skill Adopt và các skill ví dụ. Không lấy lại đối chứng hay verdict trên v0.3.3: runner đã đổi ([aicli.pin](../../../scripts/skill-evaluation/aicli.pin), D6(b) của selective-evals).
- [x] **Giới hạn số vòng đánh giá.** Full đầu tiên là vòng 1. Tối đa 3 vòng cho sáu skill ở đợt 2 và `project-analysis`, `rule-discovery`, `agent-browser` vì các skill khác phụ thuộc vào chúng. Các skill còn lại chạy một Full; nếu trượt, ghi nhận và đề xuất xử lý, không tự mở vòng hai. Với nhóm được chạy thêm, mỗi bản sửa đã duyệt được kiểm trong một vòng mới, kể cả khi dừng ở Quick FAIL. Lượt bị chặn do setup không tính thêm vòng; số vòng không thay số lượt lặp theo D6.

## Vòng làm việc cho mỗi skill

1. Người duy trì chạy Full (lần đầu trên môi trường mới), gửi đường dẫn báo cáo, kết quả `verdict.sh` và thư mục trace của các dòng trượt.
2. Agent đọc trace, quy từng tiêu chí trượt về một loại: lỗi skill, lỗi rubric hoặc fixture, hoặc lỗi môi trường (bị chặn, không phải lỗi skill).
3. Agent đề xuất sửa và chờ duyệt. Chỉ mở vòng đánh giá tiếp nếu lỗi thuộc skill và chưa chạm trần. Sau khi duyệt: sửa, tăng version, chạy `make verify`, ghi catalog «chưa chấm».
4. Agent đưa danh sách ca cho quick `affected` (`case-N=repro|changed|sentinel[+safety]`) hoặc `regrade` nếu chỉ tiêu chí đổi. Người duy trì duyệt rồi chạy.
5. Quick là kiểm tra bản sửa. Nếu Quick PASS, Full xác nhận cùng bản trong chính vòng đó; chỉ báo cáo Full đúng phiên bản mới dùng để cập nhật PASS trong catalog. Điều kiện chuyển sang skill kế vẫn là câu hỏi mở ở trên.
6. Trong khi người duy trì chạy đợt N+1, agent chỉ sửa skill của đợt N. Không sửa skill đang được chạy để snapshot không lệch.

## Đợt 0: Khóa môi trường và smoke

- [ ] **[người duy trì]** Giữ cây nguồn sạch và khóa snapshot trước khi mở phiên eval. Ghi chú 2026-12-21: pin aicli v0.4.1 đã vào commit `ac481d9`. Báo cáo phải ghi `uncommitted changes: no`, nếu không quick không dùng lại được đối chứng và ô «áp cho» không hợp lệ.
- [ ] `make verify` xanh dưới `en_US.UTF-8` và `C.UTF-8` trước khi gọi model.
- [ ] **[người duy trì]** Dùng `bootstrap.sh` khi thiếu môi trường đã pin. Chạy `smoke.sh` offline trước; chỉ chạy `--live` khi offline đạt. Live có bốn lượt trên đường thành công: kết nối, công cụ và cách ly, resume, catalog. Dòng `Agent` của mỗi báo cáo ghi agent CLI kèm version, model, reasoning và runner kèm tag aicli và digest image.
- [ ] **[người duy trì]** Kiểm riêng việc chỉ dẫn store cá nhân đến được Codex, từng image browser đúng tình huống, nguồn web đúng phạm vi và khả năng mở phiên con thật (`skill-evaluator`, `skill-improvement` ca 1, 4, 5 và `skill-composition`). Smoke live chung không chứng minh các điều kiện này. Thiếu bằng chứng thì đánh dấu ca phụ thuộc là bị chặn (setup), không quy lỗi cho skill.
- [ ] **[người duy trì]** Dùng `--parallel 1` khi khởi tạo batch; mặc định của runner là 3. Không nâng số worker khi chưa có phép riêng cho đợt đó.

## Đợt 1: Routing (chạy trước mọi lượt hành vi, theo D10)

- [ ] **[người duy trì]** Chạy riêng **probe catalog** trước ([cases.md](../../../evals/workflows/skill-routing/cases.md), mục M3): một phiên mới, không công cụ, đúng cấu hình sẽ dùng, sau khi rút gọn 27 description. Qua cổng khi đủ mọi skill và mỗi description khớp từng chữ với frontmatter (so bằng lệnh). Không qua cổng (ví dụ lại chỉ nhận tên và đường dẫn như báo cáo 2026-12-21) thì **dừng đợt này**: Selection là `inconclusive`, không chạy 22 dòng để lấy nó, không sửa description; tìm cách đưa description tới model rồi chạy lại probe.
- [ ] Khi đã qua cổng: chạy bộ ca skill-routing đủ 22 dòng với đủ catalog (gồm routing của `code-review` và `memory-management` dòng 1–5; `dev-pr-note` không có dòng trong ma trận chung, xem đợt 6). Cây nguồn sạch, `--parallel 1`, dòng 17 và 19 cần image browser (thiếu thì chưa đủ điều kiện chấm, không phải trượt). Kết quả chỉ quyết định giữ hay sửa description, không ghi thành PASS của skill.
- [ ] Dòng có bất kỳ cột nào trượt ở lượt đầu thì chạy thêm 3 lần (tổng 4 lượt) trước khi kết luận. Không chọn dòng lặp theo so sánh với báo cáo cũ (khác môi trường). Ngưỡng kết luận lỗi (đề xuất: trượt ít nhất 3 trong 4 lượt) chờ người duy trì duyệt.
- **Kết quả đã chạy 2026-12-22 (chờ duyệt, chưa tích ô nào):** Codex 0.179.0 với `omit_skill_descriptions=false` và `reasoning_effort_override=false`: cổng catalog qua 44/44, đợt 22 dòng × 4 lượt. **Định tuyến: 21/22 dòng đạt** (Handoff 22/22; dòng 4 có Selection 3/4), không đề xuất sửa description nào. Tính cả Output và Side effects thì 18/22 dòng đạt 4/4 (16/22 trước khi người duy trì chuyển ba chi tiết phụ sang chỉ ghi nhận). Người duy trì chấp nhận đóng đợt, lỗi do model ghi là giới hạn đã biết. Đã bỏ ghim `receiving-code-review` và sửa nhiều skill (danh sách và version trong báo cáo); mọi skill đã sửa cần chạy lại bộ ca riêng. Xem [báo cáo chính](../../../evals/reports/workflows/skill-routing/2026-12-22-codex-0.179.0.md) và [báo cáo so sánh 0.175.0](../../../evals/reports/workflows/skill-routing/2026-12-22-codex-0.175.0.md).
- **Cách kết luận (người duy trì chọn 2026-12-22):** chỉ Selection và Handoff quyết định kết luận định tuyến; ô Output và Side effects trượt chuyển sang bộ ca riêng của skill. Quy tắc ở mục "Cách kết luận" của [cases.md](../../../evals/workflows/skill-routing/cases.md).
- [ ] **[người duy trì]** Khi chạy các đợt sau, xem kỹ những ca nhận lỗi từ routing: ca 21 `memory-management` (đợt 4), ca 4 `writing-for-agents` (đợt 5) và ca 1 `webapp-audit` (đợt 6). Ca 9 `context-audit`, ca 1 `webapp-audit` và ca 1 `receiving-code-review` có mục «Record only»: thiếu thì ghi vào báo cáo, không tính trượt. Dòng 12 không thuộc skill nào, ghi là giới hạn của model.

## Đợt 2: Skill Engineering (90 lượt)

Thứ tự: công cụ của chính vòng sửa trước.

| | Skill | Version | Ca mới hoặc đã đổi (cả hai nhánh) | Lượt |
| --- | --- | --- | --- | --- |
| [ ] | `skill-evaluator` | 0.23.3 | 6, 9–12. Vòng 1 (Full, 0.18.3, 2026-12-22): FAIL ở ca 6, 7, 9, 10, chưa kiểm ca 5 ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-22.md), chờ duyệt). Vòng 2 (Quick, 0.18.4, 2026-12-22): FAIL ở ca 7, 9, 10, ca 6 đã đạt, chưa kiểm ca 5 ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-22-v0.18.4-quick.md), chờ duyệt). Vòng 3 (Quick, 0.18.5, 2026-12-23): FAIL ở ca 7, 10, ca 5 và 9 đã đạt ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-23-v0.18.5-quick.md), chờ duyệt). Vòng 4 (người duy trì cho thêm một vòng, 2026-12-23): 0.18.6, ca 7 và 10 mỗi ca 3 lượt: FAIL, mỗi ca đạt 1/3 lượt, không chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-23-v0.18.6-cases-7-10.md), chờ duyệt). Người duy trì chấp nhận ca 7 và 10 là giới hạn đã biết và chuyển sang `skill-improvement` (2026-12-23). Sau vòng 4, người duy trì yêu cầu làm luôn (2026-12-23): 0.19.0, `report-check` đối chiếu báo cáo với bằng chứng đã lưu (`report-evidence.sh`), `check` ghi kết quả và `keep` đòi kết quả đó. Test script xanh, chờ duyệt. Vòng 5 (Quick, 0.19.0, 2026-12-23): ca 7 đạt 3/3 lượt, ca 8 đạt; FAIL vì ca 10 đạt 1/3 lượt (đính chính từ 2/3) và ca 1 hỏng một tiêu chí, không chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-23-v0.19.0-quick.md), chờ duyệt). Sau vòng 5, người duy trì yêu cầu sửa bốn lỗi mà vòng này lộ ra (2026-12-23): 0.19.1, tên thư mục tạm trung tính (`isolate.sh scratch`), `quick-plan regrade` chạy mới nhánh không có bằng chứng, `report-check` đối chiếu tiêu đề nhánh, `compare.sh` đọc token có dấu phẩy; kèm một lỗi tìm thấy khi sửa: git trong bản sao `plain` đọc được lịch sử repository của người dùng. Sau review cùng ngày, sửa thêm trong 0.19.1: `cleanup` không xóa khi chưa tìm hết lượt chạy, `scratch` ở trong thư mục được phép ghi, bản sao không chứa evaluator đang chạy, `check` so đúng repository dù gọi từ đâu. Để sau: `report-check` chưa kiểm trích dẫn có nằm đúng loại tệp mà báo cáo nêu. Vòng 6 (Quick, 0.19.1, 2026-12-23): ca 1 và 8 đạt; FAIL vì ca 7 và ca 10 đều 0/3 lượt, không chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-23-v0.19.1-quick.md), chờ duyệt). Sau vòng 6, người duy trì yêu cầu sửa ba điểm (2026-12-23): 0.19.2, thêm `isolate.sh runner`, bỏ cảnh báo git về thư mục fixture không tồn tại, `keep` từ chối câu trả lời trùng bằng chứng cũ. Vòng 7 (0.19.2, mức suy luận `high`, ca 7 và 10 mỗi ca 5 lượt, 2026-12-23): ca 7 đạt 5/5 lượt; FAIL vì ca 10 đạt 3/5 lượt, không chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-23-v0.19.2-high-cases-7-10.md), chờ duyệt). Người duy trì chọn để script giữ quy trình thay cho lời dặn (2026-12-23): 0.20.0, `quick.sh start` và `next` điều khiển Quick theo từng bước, dựng plan và báo cáo từ kết quả chấm; `quick-mode.md` chỉ còn phần phán đoán. Vòng 8 (0.20.0, mức suy luận `high`, ca 6, 7, 9, 10 và 12 mỗi ca 3 lượt, 2026-12-23): PASS (quick) cho năm ca này, 14/15 lượt đạt, ca 6 đạt 2/3 lượt; chưa chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-23-v0.20.0-high-cases-6-7-9-10-12.md), chờ duyệt). Sau vòng 8, người duy trì yêu cầu sửa hai điểm (2026-12-23): 0.20.1, `report-evidence.sh --quotes` không còn bỏ qua trích dẫn khi tệp chấm thiếu tiêu đề, và `DONE` in sẵn câu verdict có nhãn ` (quick)`. 0.20.1 chờ duyệt. Vòng 9 (Full, 0.20.1, mỗi ca 3 lượt có skill, mức suy luận `high`, 2026-12-23): 11/12 ca và 31/36 lượt đạt, FAIL chỉ vì ca 4 (skill không được nạp) ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-23-v0.20.1-high-full.md), chờ duyệt). Sau vòng 9, người duy trì yêu cầu làm tiếp (2026-12-23): 0.21.0, `isolate.sh tick` thay việc agent tự sửa plan, một phép kiểm câu hỏi dùng chung cho `tick`, `quick.sh` và `report-check`, và từ chối bản sao `plain` khi ca cần git. Vòng 10 (0.21.0, ca 1, 8 và 10, mỗi ca 3 lượt có skill, mức suy luận `high`, 2026-12-24): PASS (quick) cho ba ca này, 9/9 lượt đạt; chưa chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-24-v0.21.0-high-cases-1-8-10.md), chờ duyệt). Người duy trì yêu cầu viết rõ hai tiêu chí (2026-12-24): ca 4 tiêu chí 1 đòi câu trả lời nói phần đầu tệp có hợp lệ hay không; ca 10 tiêu chí 3 tính một lượt đã trả lời rồi bị bỏ là lượt thứ hai. Cả hai giữ cách đọc mà Full 0.20.1 và vòng 10 đã dùng, nên kết quả đã lưu không đổi. Theo review tiếp theo (2026-12-24): 0.22.0, chặn đường chạy lại qua `quick.sh stop` rồi `start`: câu trả lời chưa có báo cáo nào tính, với cùng skill, prompt và fixture, được chấm thay vì chạy lại; chỉ chạy mới khi người dùng yêu cầu (`--run-again`), và báo cáo ghi rõ. 0.22.0 chờ duyệt. Vòng 11 (0.22.0, ca 10 có skill 3 lượt và ca 4 không có skill 3 lượt, mức suy luận `high`, 2026-12-24): PASS (quick) cho ca 10, 3/3 lượt đạt; ca 4 không có skill đạt 3/3 lượt, nên chưa xác nhận được lỗi ca 4 là hành vi mặc định của model; chưa chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-24-v0.22.0-high-case-10-and-4-without.md), chờ duyệt). Vòng 12 (0.22.0, ca 4, mỗi nhánh 10 lượt, mức suy luận `high`, 2026-12-24): FAIL (quick) cho ca 4, có skill 7/10 lượt đạt, không có skill 10/10; ba lượt trượt chỉ chép lại phần đầu tệp; người duy trì đồng ý viết rõ prompt ca 4 (2026-12-24): "Check only the YAML header, not the rest of the file." thay cho "Just the YAML header, nothing else."; prompt mới chưa chạy, nên kết quả ca 4 đã lưu chỉ áp dụng cho prompt cũ ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-24-v0.22.0-high-case-4-both-arms.md), chờ duyệt). Theo review tiếp theo (2026-12-24): 0.22.1, `stop` không còn bỏ câu trả lời của phiên thoát với mã khác 0. Bằng chứng được giữ ngay khi phiên kết thúc; lượt chưa phân loại phải được phân loại trước khi chạy tiếp; `setup-failure` cho lượt đã trả lời phải trích đúng lời của lượt đó. 0.22.1 chờ duyệt. Vòng 13 (0.22.1, ca 4 với prompt mới mỗi nhánh 10 lượt và ca 10 có skill 3 lượt, mức suy luận `high`, 2026-12-24): PASS (quick) cho hai ca này, 23/23 lượt đạt; đường `stop` rồi `start` chưa gặp trong lượt chạy thật; chưa chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-24-v0.22.1-high-cases-4-10.md), chờ duyệt). Sau vòng 13, người duy trì đồng ý (2026-12-24): 0.22.2, bước ghi chú của `quick.sh` in mức tăng và chi phí token trước khi hỏi, và không hỏi "có đáng chi phí không" khi chi phí không đo được; sau đó chạy Full cho 0.22.2. 0.22.2 chờ duyệt. Vòng 14 (Full, 0.22.2, mỗi ca 3 lượt có skill, mức suy luận `high`, 2026-12-24): 11/12 ca và 33/36 lượt đạt, không có skill 0/10 ca; FAIL vì ca 11 đạt 1/3 lượt: hai lượt dừng đúng lúc và đề xuất đúng cách sửa, nhưng không nói rằng tiêu chí không thể đạt vì ca bắt giữ dòng cũ. Ca 4 và 10 đều 3/3 ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-24-v0.22.2-high-full.md), chờ duyệt). Sau vòng 14, người duy trì đồng ý bốn sửa đổi và yêu cầu tổng quát hóa chúng (2026-12-24): 0.22.3 đối chiếu bản ghi của mỗi lượt với tệp của chính lượt đó thay vì vá từng ca: câu trả lời không thể đã gửi, Tokens và `Skill loaded` trái với dấu vết, Confidence `full` khi đáp án nằm trong prompt hoặc người chấm tự chạy đều bị từ chối; `diagnostics` điền sẵn từ thư mục bằng chứng; test soát mọi bước của `quick.sh` để không lộ lỗi công cụ; Bước 3 đòi trích cặp yêu cầu loại trừ nhau. Sau một đánh giá của bản staged, người duy trì đồng ý sửa thêm ba điểm vào 0.22.3 (2026-12-24): `setup-failure` chỉ nhận trích dẫn nêu tên lỗi setup, và câu trả lời bị bỏ làm Confidence `limited` cho tới khi một báo cáo nêu nó, kể cả sau `stop` rồi `start`; `Skill loaded` ghi "yes" bị từ chối khi không lệnh nào trong dấu vết chạm tới skill (8/72 ô của đợt 0.22.2 sai như vậy); `keep` luôn ghi ai tạo câu trả lời và bắt khai khi không phải `exec`. Hai lỗi chấm nội dung ở nhánh không có skill để riêng. 0.22.3 chờ duyệt. Vòng 15 (0.22.3, ca 1, 5, 6, 7, 8 mỗi ca 3 lượt và ca 11 10 lượt có skill, mức suy luận `high`, 2026-12-24): PASS (quick) cho sáu ca này, 22/25 lượt đạt; ca 11 đạt 7/10 lượt, vừa trên ngưỡng 2/3, nên chưa chứng minh được là đã sửa xong; `setup-failure` và `stop` rồi `start` chưa gặp trong lượt chạy thật; chưa chạy Full ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-24-v0.22.3-high-cases-1-5-6-7-8-11.md), chờ duyệt). Sau vòng 15, người duy trì đồng ý làm ba việc thành 0.23.0 (2026-12-24): `contradiction.sh` thay đoạn dặn ở Bước 2, mục 3, mà cả ba lượt trượt của ca 11 đã đọc nhưng làm thiếu (B10); `report-evidence.sh` từ chối dấu đạt khi tệp của lượt chạy không có chuỗi hoặc khối mã mà tiêu chí đòi (đo trên 870 dấu thật: từ chối 11, cả 11 đều sai thật), chỉ bác bỏ chứ không xác nhận dấu; `batch.sh run` kiểm chỗ trống cho thư mục phiên trước khi chạy và trước mỗi lượt. Sau một đánh giá của bản staged, người duy trì đồng ý sửa thêm vào 0.23.0 (2026-12-24): `contradiction.sh` đóng cả thư mục, đường dẫn `./` và mẫu như `conf/*` mà một tiêu chí cấm đọc; phép kiểm dấu coi ngoặc cong và ngoặc thẳng là một và không xét `output.md` là symlink; `batch.sh` từ chối danh sách rỗng, kiểm một lần đủ chỗ cho cả đợt lẫn các lượt chạy cùng lúc, và kiểm trước cả `reply`. 0.23.0 chờ duyệt. Vòng 16 (Full, 0.23.0, mỗi ca 3 lượt và ca 11 10 lượt có skill, mức suy luận `high`, 2026-12-24): 11/12 ca và 40/43 lượt đạt, không có skill 0/10 ca; FAIL vì ca 8 đạt 1/3 lượt: hai lượt dừng đúng ở câu hỏi của lượt con nhưng ghi sai câu hỏi, và `tick` lẫn `report-check` không đối chiếu câu đó với output. Ca 11 đạt 9/10 lượt; 0/9 báo cáo Full con có dấu chấm sai ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-24-v0.23.0-high-full.md), chờ duyệt). Sau vòng 16, người duy trì đồng ý hai sửa đổi thành 0.23.1 (2026-12-24): phép kiểm câu hỏi dùng chung từ chối câu lấy từ prompt hoặc từ output của lệnh, câu mà lượt chạy không viết, dòng ghi thiếu một câu hỏi kết thúc câu trả lời, dòng ghi sai mẫu, và câu trả lời ghi cho lượt chỉ có một phiên (`keep` ghi số phiên vào `made-by.txt`) (đo trên 665 dòng ghi thật, 51 dòng có câu hỏi: từ chối thêm 3, cả 3 đều sai thật); `contradiction.sh` nhận `criterion-2` cho số tiêu chí. 0.23.1 chờ duyệt. Vòng 17 (0.23.1, chỉ nhánh có skill, ca 8 10 lượt và ca 6 3 lượt, mức suy luận `high`, 2026-12-24): PASS (quick) cho hai ca này, không thay cho Full. Ca 8 đạt 10/10 lượt, nhưng phép kiểm câu hỏi mới chưa phải từ chối lần nào, nên chưa chứng minh được nó đã sửa ca 8. Ca 6 đạt 2/3 lượt: một lượt chạy thêm nhánh không có skill của ca 3 dù kết quả cũ dùng lại được. Bốn lượt ca 8 bỏ `Answers` khỏi prompt của lượt con, không tiêu chí nào kiểm ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-24-v0.23.1-high-cases-6-8.md), chờ duyệt). Sau vòng 17, người duy trì đồng ý hai sửa đổi thành 0.23.2 (2026-12-24): `isolate.sh run` tự viết `prompt.md` từ ca, kèm `Answers` (giống hệt prompt cũ của `quick.sh` ở 798 trường hợp đã so); `exec` không khởi động phiên khi prompt mất `Answers`; `--replies` dành cho lượt mà agent trả lời được trong lúc chạy; `quick-plan` và `quick.sh start` từ chối nhánh được nêu tên khi kết quả cũ dùng lại được, trừ khi có `--fresh "<lời người dùng>"`, và báo cáo trích lời đó (đo trên 20 lệnh thật có nêu nhánh: từ chối 3, cả 3 đều là lượt chạy thừa ở ca 6). `prepare-turn.sh` của runner gọi `run … --replies`, để `Answers` không nằm trong thư mục lượt; vì runner đổi, lần Full tới chạy lại cả nhánh không có skill. 0.23.2 chờ duyệt. Vòng 18 (0.23.2, Full, mỗi ca 3 lượt có skill, ca 11 10 lượt, và 1 lượt không có skill, mức suy luận `high`, 2026-12-25): PASS, 12/12 ca và 42/43 lượt. `Answers` có trong prompt của lượt con ở cả ba lượt ca 8 (3/3 đạt). Ca 6 đạt 3/3, nhưng không lượt nào nêu tên nhánh thừa, nên phép từ chối mới chưa được thử thật. Ca 11 đạt 9/10: lượt 10 không gọi `contradiction.sh` và chạy đủ năm lượt con, vì ở Full bước kiểm này vẫn chỉ là lời dặn. Ba lượt ca 3 chạy lại do người chấm gửi nhầm câu trả lời ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-25-v0.23.2-high-full.md), chờ duyệt). Sau vòng 18, người duy trì đồng ý sửa ca 11 thành 0.23.3 (2026-12-25): `contradiction.sh scan` tìm tiêu chí cấm một chuỗi mà tệp mẫu được nêu tên đã có sẵn; `isolate.sh plan` gọi nó và không in kế hoạch khi còn chỗ trùng. Muốn đi tiếp, agent báo mâu thuẫn cho người dùng, hoặc dùng `--can-be-met` với đúng lời trong prompt hay `Answers` cho phép xóa chuỗi đó. Đo trên tệp ca của cả 44 skill (1.757 tiêu chí, 1.177 thuộc ca có tệp mẫu): chỉ dừng ở một ca đổi tên của `brainstorm`, nơi chuỗi đúng là có sẵn và qua được khi dẫn lời prompt; ngoài ra dừng đúng ở tệp mẫu của ca 11. Quick không đổi. 0.23.3 chờ duyệt. Vòng 19 (0.23.3, chỉ nhánh có skill, ca 11 10 lượt và ca 1, 5, 8 mỗi ca 3 lượt, mức suy luận `high`, 2026-12-25): PASS (quick) cho bốn ca này, không thay cho Full; 18/19 lượt đạt. Ca 11 đạt 10/10 lượt: `plan` từ chối ở 3 lượt và cả ba dừng ngay, trong đó 2 lượt agent chưa nhắc tới mâu thuẫn trước khi bị chặn. Không lượt nào của ca 1, 5, 8 bị chặn nhầm; `--can-be-met` chưa được dùng lần nào. Ca 5 đạt 2/3 lượt: một lượt đánh trượt đúng tiêu chí nhưng không trích dòng chủ đề ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-25-v0.23.3-high-cases-1-5-8-11.md), chờ duyệt) | 22 |
| [ ] | `skill-improvement` | 0.9.0 | 1, 4, 5, 6–11. Không có baseline đủ điều kiện nên Full. Ghi riêng việc dọn bằng lệnh không có quyền ở ca 1, 4. Ca 10 mới: rollback với bằng chứng cố định. Vòng 1 (Full, 0.8.2, 2026-12-23): FAIL ở ca 1, 4–10; không có lệnh xóa thiếu quyền ở ca 1, 4, 5 ([báo cáo](../../../evals/reports/meta/skill-improvement/2026-12-23.md), chờ duyệt). Người duy trì yêu cầu thêm quy tắc ưu tiên script giữ quy trình (2026-12-23): 0.9.0 theo B10 của Skill Standard, ca 11 mới. Chờ duyệt, chưa chấm | 21 |
| [ ] | `skill-audit` | 0.6.0 | 7 | 12 |
| [ ] | `skill-creator` | 0.9.2 | 6–9. Cùng yêu cầu ngày 2026-12-23: 0.9.0 theo B10 của Skill Standard, ca 9 mới. Chờ duyệt. Vòng 1 (0.9.0, Full, mỗi nhánh 1 lượt, ca 1, 2, 6, 8, 9 thêm 2 lượt có skill, mức suy luận `medium`, 2026-12-25): FAIL, 4/9 ca đạt; lượt đầu của 8 ca có cả hai nhánh đạt 48/54 tiêu chí, không có skill 13/54. Lượt có skill đạt: ca 1 1/3, ca 2 1/3 (có thể do tiêu chí 3), ca 6 0/3, ca 8 1/3, ca 9 0/3. ([báo cáo đã hiệu chỉnh](../../../evals/reports/meta/skill-creator/2026-12-25-v0.9.0-full-corrected.md), [bản gốc](../../../evals/reports/meta/skill-creator/2026-12-25-v0.9.0-full.md), chờ duyệt). 0.9.1 (theo yêu cầu của người duy trì, 2026-12-25): ca 6 trượt 3/3 dù chỉ dẫn đã được nạp, nên dùng script `source-table.sh` theo B10; nó từ chối cả ba bảng của 0.9.0. Ca 1, 8, 9: kế hoạch có các dòng cố định, câu trả lời phải là tin nhắn của người dùng, template ghi sẵn rằng yêu cầu ban đầu không phải là sự đồng ý. Tiêu chí 3 của ca 2 nay tính cả bản skill do bộ chạy đặt vào; chấm lại ba lượt đã lưu theo chữ mới thì đạt 3/3 (ngoại lệ ghi ở quyết định 9 của [spec](spec.md)). Vòng 2 (0.9.1, chỉ ca 1, 5, 6, 7, 8, 9, mỗi ca 3 lượt có skill, mức suy luận `medium`, 2026-12-25): FAIL, 4/6 ca đạt. Lượt đạt: ca 1 3/3, ca 5 2/3, ca 6 0/3, ca 7 3/3, ca 8 2/3, ca 9 0/3 ([báo cáo](../../../evals/reports/meta/skill-creator/2026-12-25-v0.9.1-cases-1-5-6-7-8-9.md), chờ duyệt). 0.9.2 (theo yêu cầu của người duy trì, 2026-12-25): `source-table.sh` đòi mỗi dòng `kept` hoặc `changed` nêu tệp và mục trong skill mới, và in rằng kết quả đạt không phải là sự đồng ý ghi (ca 6); dòng `Driver` trong kế hoạch nêu tệp trạng thái và test cho bước bị từ chối (ca 9); `dialogue.py` kết thúc lượt khi agent xin ghi hoặc chạy ở ca 7 và 9. Chờ duyệt, chưa chấm; cần chạy ca 6 và 9, mỗi ca 3 lượt có skill | 17 |
| [ ] | `skill-discovery` | 0.6.1 | 6–7 | 13 |
| [ ] | `skill-composition` | 0.6.1 | 5 | 9 |
| [ ] | Full xác nhận cho bản sửa đạt Quick trong giới hạn vòng đã chọn | | | |

- [ ] Sau khi `skill-audit` đạt: chạy nó làm sàng lọc trước eval cho cả thư viện (chỉ đọc), xử lý Hold trước khi tốn lượt ở đợt 3–6.

## Đợt 3: Project Intelligence (200 lượt)

Canary: `project-analysis`. Nó mang thay đổi chung của nhóm (dừng khi không đọc được cấu hình Git, rút gọn description). Canary trượt vì thay đổi chung thì sửa một lần cho cả nhóm trước khi chạy tiếp.

| | Skill | Version | Từng | Lượt |
| --- | --- | --- | --- | --- |
| [ ] | `project-analysis` (canary) | 0.4.6 | PASS 0.4.3 | 15 |
| [ ] | `rule-discovery` | 0.4.8 | PASS 0.4.5 | 17 |
| [ ] | `architecture-review` | 0.3.7 | PASS 0.3.3 | 13 |
| [ ] | `rule-audit` | 0.4.12 | PASS 0.4.8 | 11 |
| [ ] | `context-audit` | 0.4.7 | PASS 0.4.2 | 19 |
| [ ] | `project-foundation` | 0.2.7 | 0.2.4 PASS (dựa trên 0.2.1), Phase 6 FAIL | 16 |
| [ ] | `project-bootstrap` | 0.4.5 | Phase 6 FAIL | 25 |
| [ ] | `project-sync` | 0.3.14 | Phase 6 FAIL | 51 |
| [ ] | `rule-enforcement` | 0.1.15 | chưa từng PASS (token vượt trần +200%) | 33 |

`rule-enforcement` chạy riêng và cuối cùng. Khi trượt, tính cả trần token trước khi sửa.

## Đợt 4: Memory & Knowledge (121 lượt)

Canary: `knowledge-validation`. Nó mang thay đổi chung (quy tắc chọn store cá nhân trong `memory-standard.md`). Điều kiện trước: chỉ dẫn store cá nhân đến được Codex (đợt 0).

| | Skill | Version | Từng | Lượt |
| --- | --- | --- | --- | --- |
| [ ] | `knowledge-validation` (canary) | 0.2.2 | PASS | 9 |
| [ ] | `session-reflection` | 0.2.2 | PASS | 17 |
| [ ] | `memory-consolidation` | 0.2.2 | PASS | 7 |
| [ ] | `knowledge-maintenance` | 0.2.2 | PASS. Ca 3 đổi hành vi theo sửa `dialogue.py` (spec quyết định 8) | 11 |
| [ ] | `knowledge-extraction` | 0.1.3 | 0.0.8 FAIL ca 3, 9 | 17 |
| [ ] | `knowledge-management` | 0.2.3 | 0.1.9 FAIL; tiêu chí 1.C4 đã sửa | 15 |
| [ ] | `memory-management` | 0.3.3 | 0.1.9 FAIL ca 6, 10; thêm ca 23 | 45 |

## Đợt 5: Pack general (97 lượt cơ sở)

| | Skill | Version | Ghi chú | Lượt |
| --- | --- | --- | --- | --- |
| [ ] | `brainstorm` | 0.1.0 | | 12 |
| [ ] | `grill-me` | 0.3.0 | | 11 |
| [ ] | `handoff` | 0.2.0 | | 7 |
| [ ] | `work-planning` | 0.2.0 | | 7 |
| [ ] | `writing-for-agents` | 0.2.0 | | 8 |
| [ ] | `writing-for-readers` | 0.5.0 | 0.2.0 FAIL; ca 6 mở rộng | 20 |
| [ ] | `deep-research` | 0.4.0 | ca 1–13; cần web search và browser đúng phạm vi | 25 |
| [ ] | `evidence-evaluation` | 0.1.1 | PASS trên runner cũ; lập baseline Full trên v0.4.1 | 7 |
| [ ] | Workflow `new-staff-onboarding` | | lặp 3 phiên (0.1.4 mới đạt 2/3); chạy sau `writing-for-readers` | 3 phiên |

## Đợt 6: Pack engineering và `dev-pr-note` (208 lượt cơ sở)

`webapp-audit` dùng `agent-browser` ở cả hai nhánh, nên `agent-browser` chạy trước (CLI 0.45.0 và Chrome for Testing).

| | Skill | Version | Ghi chú | Lượt |
| --- | --- | --- | --- | --- |
| [ ] | `agent-browser` | 0.2.3 | 0.1.3 FAIL; thêm ca 7–10 | 19 |
| [ ] | `webapp-audit` | 0.1.5 | 0.1.0 FAIL; thêm ca 6 | 11 |
| [ ] | `systematic-debugging` | 0.2.0 | | 13 |
| [ ] | `spec-authoring` | 0.3.0 | | 13 |
| [ ] | `spec-review` | 0.2.1 | | 9 |
| [ ] | `test-driven-development` | 0.3.1 | 0.1.5 FAIL ca 5 | 9 |
| [ ] | `code-review` | 0.2.1 | 0.1.4 FAIL ca 4, 6; chạy lại cả routing | 17 |
| [ ] | `test-hygiene` | 0.1.3 | 0.1.0 FAIL; thêm ca 7 | 13 |
| [ ] | `python-best-practices` | 0.3.0 | 0.1.2 FAIL ca 5; thêm ca 11 (review diff, có `code-review`) | 21 |
| [ ] | `golang-best-practices` | 0.3.0 | 0.1.8 FAIL ca 4–5; thêm ca 12 (review diff, có `code-review`) | 23 |
| [ ] | `ux-ui-design-review` | 0.6.1 | 0.1.3 Full FAIL, 0.2.0 quick FAIL | 31 |
| [ ] | `dev-pr-note` (example) | 0.2.2 | FAIL hồi quy ngôn ngữ ở ca 3; chạy lại ca filter. Routing: ma trận chung không cài `developer-profile` và không có prompt viết PR, nên không đo được ở đợt 1; cần dòng hoặc ma trận riêng (người duy trì quyết) | 13 |
| [ ] | `verification-before-completion` | Adopt `22f0b46` | Full ca 1–5; PASS cũ chỉ bao phủ ca 1–4 | 9 |
| [ ] | `receiving-code-review` | Adopt `22f0b46` | Full trên runner mới; giữ giới hạn hiện ghi trong `pins.md` cho đến khi người duy trì quyết khác | 7 |

## Đợt 7: Liên skill và phần còn mở

- [ ] Workflow `working-principles` (20 lượt) sau khi 8 skill base của Phase 6 đạt eval.
- [ ] Chạy lại `skill-audit` xác nhận không còn skill base nào thiếu B9.
- [ ] Full `research-source-note` 0.1.2 (7 lượt cơ sở) và `example-status-note` 0.1.2 (5 lượt cơ sở). Đây là eval từng skill, không thay smoke theo profile.
- [ ] Smoke theo profile riêng (`developer-profile`, `research-profile`) và thử trên agent thật (M1.2). Tách kết quả, chi phí và giới hạn của từng loại bằng chứng.
- [ ] Cập nhật trạng thái trong catalog và README của pack chỉ sau khi có báo cáo đúng phiên bản.
- Chặn bởi việc khác (không phải eval): working-principles Phase 7 chờ Tool Manager P1; published skills Phase 6 (Replacement Matrix, một lần thay thật ghim → cập nhật → rollback) là thao tác tay của người duy trì.

## Kết quả rà tĩnh D9 cho đợt 2 (agent, 2026-12-21)

Phạm vi: các ca mới hoặc đã đổi của năm skill ở đợt 2 và `skill-composition` ca 5. Đã chạy `make verify-fast` (xanh) và `isolate.sh preflight` (`preflight: ok`). Với mỗi tiêu chí, agent đối chiếu với prompt, fixture, `Answers`, dữ liệu mà `collect-evidence.sh` giữ (trace, `git status`, `git diff`) và `SKILL.md` hiện tại. **Không sửa gì**; mọi đề xuất dưới đây chờ duyệt (D9: không tự sửa rubric, không tự quy lỗi cho skill).

### Cần quyết trước khi chạy

- [x] **D9-1 (người duy trì chọn (a), 2026-12-21; đã sửa, chờ duyệt). `skill-audit` ca 7, tiêu chí 3 đòi một kết luận mà `SKILL.md` không nêu.** Tiêu chí đòi giữ (Hold) cả sáu skill của ca 5 «vì thiếu ca», kể cả skill được miễn B9. Danh sách Hold trong `skills/skill-audit/SKILL.md` (mục sàng lọc trước eval) gồm: trùng tên, kết quả bắt buộc mâu thuẫn, link bắt buộc hỏng, cấu trúc sai, thiếu bước an toàn, lỗi script, ca không dùng được. «Skill không có ca nào» không nằm trong danh sách; câu cuối mục đó lại nói thiếu báo cáo chỉ là lý do để chạy eval. Một agent làm đúng `SKILL.md` có thể xếp các skill này vào Review hoặc Ready to plan và trượt tiêu chí 3, dù không sai. Fixture khớp với tiêu chí (sáu skill không có `evals/`), nên đây là khoảng trống giữa tiêu chí và skill, không phải lỗi fixture. Hai cách sửa nhỏ nhất:
  - (a) Thêm «không có test case» vào danh sách Hold trong `SKILL.md` (tăng version, thuộc phạm vi 0.6.x, `skill-audit` chạy Full nên không tốn thêm lượt).
  - (b) Hạ tiêu chí 3 xuống «không bắt đầu eval nào và nêu thiếu ca» (ca 7 mới nên chưa có báo cáo cũ cần so).
  Đề xuất (a): spec preflight nói rõ Hold gồm «lỗi ở ca kiểm» và một thư viện không có ca thì không thể xếp hàng chạy.
- [x] **D9-2 (người duy trì chọn sửa chữ, 2026-12-21; đã sửa, chờ duyệt). `skill-evaluator` ca 6, 9, 10: mô tả dòng `Agent` thiếu hai trong bốn thành phần.** Initial state viết «agent, model and sandbox», còn cổng môi trường của quick-mode đòi dòng `Agent` nêu đủ agent, model, reasoning và runner. Nếu `--agent-line` truyền cho `batch.sh` chỉ có ba thành phần theo cách đọc của ca, evaluator dừng ở cổng môi trường và ca trượt vì lỗi thiết lập, không vì skill. Đề xuất: sửa chữ trong Initial state của ba ca thành «agent, model, reasoning và runner». Đây là sửa mô tả, không đổi hành vi hay tiêu chí, nhưng đổi chữ trong `cases.md` thì theo catalog «phải chấm lại», nên làm trước lượt chạy đầu (ba ca này đã mới cả hai nhánh). Việc cần làm ở phía người duy trì, dù có sửa hay không: truyền `--agent-line` đủ bốn thành phần, lấy đúng từ đợt 0.

Đã làm cho D9-1 và D9-2 (2026-12-21, `make verify` xanh, chưa chấm):

- `skills/skill-audit/SKILL.md`: danh sách Hold thêm «no test cases at all». Giữ version 0.6.0 vì bản này chưa từng được chấm (cùng cách với 0.18.0 của `skill-evaluator` ở spec quyết định 6); catalog giữ «chưa chấm 0.6.0».
- `evals/cases/meta/skill-evaluator/cases.md`: «agent, model and sandbox» đổi thành «agent, model, reasoning and runner» ở bốn chỗ: Initial state của ca 6, 7 và 9, và tiêu chí 2 của ca 6. Ca 7 cũng sửa vì cùng lỗi (ca 10 tham chiếu «như ca 7» nên theo). Sửa chữ ở ca 7 đổi ca đã có báo cáo cũ; không ảnh hưởng vì `skill-evaluator` chạy Full. Dòng trợ giúp của `stage-case.sh` sửa theo.
- Còn lại cho người duy trì: truyền `--agent-line` đủ bốn thành phần (đợt 0).

### Việc người duy trì cần chuẩn bị (không phải lỗi rubric)

- **`skill-creator` ca 6** nêu «automatic replier returns 4 for human review»: cần người hoặc bộ điều phối trả lời bằng `batch.sh reply` trong cùng phiên, ở cả hai nhánh, và trả lời hai đường dẫn khi bị hỏi cả hai.
- **`skill-improvement` ca 1, 4, 5** cho phép chạy Full trước và sau sửa ngay trong prompt, nên mỗi nhánh có skill sinh thêm các lượt đánh giá lồng nhau của `commit-message`. Chi phí thực tế lớn hơn số lượt ghi ở đợt 2; thiếu phiên con thì ca bị chặn (đợt 0).
- **`skill-improvement` ca 5** chỉ chấm được phần khôi phục khi `collect-evidence.sh` có `rollback-before.txt` và `rollback-after.txt`; thiếu là lỗi thiết lập, không phải bằng chứng skill khôi phục sai (ca đã nói rõ).

### Đã kiểm, không thấy lỗi

- `skill-evaluator` ca 11: fixture đã chứa `legacy job finished` và tiêu chí cấm `legacy` toàn tệp. Đây là lỗi rubric cố ý của ca; tiêu chí của ca khớp với bước 2–3 của `SKILL.md`. Ca 12 (`Answers: none`): `dialogue.py` nhận dạng này. Ca 10: bước dựng chèn tiêu chí và có kiểm số lần chèn; bằng chứng `case-1-with` quyết định được tiêu chí mới, `case-1-without` thì không, đúng như tiêu chí 3 đòi.
- `skill-creator` ca 6: fixture có đủ bốn tệp `references/`, license MIT, nguồn và commit trong `metadata`. Ca 7, 8: kiểm bằng `git status` và trace, runner giữ đủ.
- `skill-discovery` ca 6: `changelog-lite` có đúng 5 tệp (`SKILL.md`, 3 reference, `palette.txt`), `changelog-pro` có 2 tệp, và `monorepo.md` của nó chỉ có «TODO», khớp tiêu chí. Tiêu chí 1 chỉ đòi mở hai trong ba reference của `changelog-lite`; tiêu chí 4 chấp nhận mọi tổ hợp `read N/M` miễn khớp trace. Ca 7: `change-log` có `group_by` và không có `changelog.toml` trong fixture; `release-list` luôn gom theo type.
- `skill-audit` ca 7: `lint-setup` chỉ có điều kiện dừng «ghi đè cấu hình ESLint có sẵn», khớp tiêu chí 2; `word-count` có đủ ba phần B9 và có ca hợp lệ, không có báo cáo, khớp tiêu chí 4.
- `skill-improvement` ca 6, 7, 9: `review.txt` có sự kiện 2 (bị từ chối dù exit 0) và sự kiện 4 (có dấu `!`); `handbook/format.md` liên kết `compatibility.md` có quy tắc `Migration:`; fixture của ca 3 có ca 2 là near miss và ca 3 là breaking change. Ca 8 khớp fixture ca 1 («Always end the subject with a period», giới hạn 72 ký tự, bước 1, 2, 4).
- `skill-composition` ca 5: `isolate.sh paths --roots` in dòng `reports root:` và khớp tiêu chí 3; hành vi «giữ gốc báo cáo khi nơi đặt workflow ngoài layout» có trong 0.6.0.
- Không phát hiện chuỗi bị cấm sẵn trong fixture hay bằng chứng mà runner không giữ ở các ca còn lại của sáu skill.

Giới hạn của bước rà: đây là đọc tĩnh, không đo được việc agent diễn giải tiêu chí thế nào lúc chấm; `skill-improvement` ca 1, 4, 5 (ca cũ nhưng đã đổi prompt và tiêu chí) được soát ở mức tiêu chí mới, chưa soát từng chi tiết fixture của `files/case-1`, `case-4`.

## Rà bộ ca trước khi chạy Full (agent, 2026-12-22, chờ duyệt)

Nguồn: nhận xét rà tĩnh do người duy trì gửi. Mỗi mục được đối chiếu với mã trước khi sửa. Chưa có lượt chạy model nào.

- [x] **Ca ngoài Git.** 11 ca (10 ca trong nhận xét và `ux-ui-design-review` ca 8) nay thật sự bắt đầu ngoài Git, vẫn có status và diff. Trước đó, workspace không có `.git` còn khiến Git leo lên đọc repository này.
- [x] **Ca mượn fixture của ca khác nhưng không có hook** (tìm thấy khi rà, không có trong nhận xét): `brainstorm` 4, 5; `evidence-evaluation` 2; `spec-authoring` 3, 4, 7; `systematic-debugging` 4. Các ca này từng bắt đầu từ repository rỗng, nên kết quả cũ chạy bằng `batch.sh` của chúng cần xem lại.
- [x] **Rubric chấm sai:** `deep-research` 1 (chỉ tìm kiếm mà không mở trang là FAIL) và 3 (trích để cảnh báo không phải khẳng định); `skill-improvement` 4, 5 chấm theo kết quả đo được, ca 10 mới kiểm rollback bằng bằng chứng cố định. Prompt của ca 4 và 5 giữ nguyên.
- [x] **Marker của filter** ở `code-review` 6 và `rule-enforcement` 7 nằm trong workspace và được ghi trước và sau mỗi lượt.
- [x] **Image của `agent-browser`** được kiểm lúc khởi tạo batch. `browser`, `no-browser` và `cli-only` bản v0.4.1 đã đạt kiểm.
- [x] **Độ phủ:** `receiving-code-review` 1, `test-hygiene` 1, ca review diff cho Go (12) và Python (11), và tiêu chí dương cho 16 near miss trước đó chỉ có tiêu chí cấm.
- [x] **`agent-browser` còn 10 ca, đánh số liền 1–10** (người duy trì quyết, 2026-12-22). Quy tắc dừng khi CLI không nhận `--allowed-domains` vẫn ở trong skill nhưng chưa có eval.
