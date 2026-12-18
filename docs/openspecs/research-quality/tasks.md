# Kế hoạch: Khi nào cần người duy trì duyệt hoặc chạy đánh giá?

**Trạng thái: Đã duyệt** (người duy trì, 2026-12-18). Agent soạn ngày 2026-12-18. Phase 1 đã làm. Người duy trì cho làm tiếp mọi phase trừ chạy eval, không dừng giữa các phase (2026-12-18).

**Việc cần làm ngay:** Người duy trì xem [phạm vi và ba câu hỏi còn mở](proposal.md#ba-câu-hỏi-còn-mở). Chưa duyệt bộ tài liệu thì chưa sửa skill.

| Khi nào | Người duy trì cần làm gì? | Căn cứ để quyết định |
| --- | --- | --- |
| Trước khi triển khai | Duyệt phạm vi, cách làm và thứ tự đánh giá | [Đề xuất](proposal.md), [hành vi cần thấy](specs.md), [đánh đổi và giới hạn của thiết kế](design.md) và kế hoạch này |
| Nếu chọn đo bản cũ | Chạy bốn ca mới trên `deep-research` 0.3.0 trước khi sửa | [Điều kiện so sánh](#so-sánh-bản-cũ-nếu-người-duy-trì-chọn) |
| Sau mỗi giai đoạn 1–4 | Xem kết quả rồi quyết định có chuyển tiếp không | Thay đổi của từng skill, ca kiểm và kết quả kiểm tra ghi dưới từng việc |
| Giai đoạn 5 | Tự chạy đánh giá cho ba skill | [Danh sách lượt chạy và bằng chứng cần có](#phase-5-người-duy-trì-chạy-đánh-giá) |
| Nếu có ca trượt | Duyệt phương án sửa rồi chạy lại phần cần kiểm | [Tiêu chí đạt](proposal.md#khi-nào-có-thể-coi-là-đạt) và báo cáo chạy lại |

Agent dừng sau từng giai đoạn để chờ duyệt. Duyệt không đồng nghĩa với yêu cầu commit (quy tắc 4 và 8 của `AGENTS.md`). Phục vụ [VISION](../../VISION.md) theo [phạm vi đề xuất](proposal.md#phạm-vi-và-mục-tiêu-dự-án).

## Phase 0: duyệt

- [x] Người duy trì trả lời [ba câu hỏi về lộ trình, chi phí so sánh và thời điểm làm Python/Go](proposal.md#ba-câu-hỏi-còn-mở) và duyệt cả bốn tệp. **Kiểm:** người duy trì xác nhận trạng thái của từng tệp.
  - 2026-12-18: người duy trì duyệt cả bốn tệp và trả lời ba câu hỏi: gộp vào bước 14 (lúc đầu chọn bước 16, sau đổi); không chạy thêm, nên đi nhánh "Nếu không" ở dưới (không đo 0.3.0); Python/Go chờ quy trình mới.

### So sánh bản cũ nếu người duy trì chọn

- [ ] **Nếu có:** sau khi duyệt bộ tài liệu, [chuẩn bị bốn ca nghiên cứu](#chuẩn-bị-bốn-ca-nghiên-cứu) trước khi sửa skill. Người duy trì chạy ca 9–12 trên 0.3.0 ở cả hai nhánh (8 lượt). Không sửa nội dung hay phiên bản skill cho đến khi có báo cáo và người duy trì cho chuyển bước.
  - **Kiểm:** báo cáo ghi rõ đánh giá một phần, không dùng làm mốc cho toàn bộ skill. Lưu phiên bản và mã băm của skill, prompt, câu trả lời, dữ liệu, tiêu chí chấm và môi trường chạy để đối chiếu ở giai đoạn 5.
- [x] **Nếu không:** bỏ qua lượt đo 0.3.0. Chuẩn bị bốn ca trong giai đoạn 1. Không suy ra thay đổi trước/sau từ hai nhánh của bản mới.
  - 2026-12-18: chọn nhánh này (người duy trì cho làm Phase 1 ngay).

### Chuẩn bị bốn ca nghiên cứu

Làm đúng một lần, ở thời điểm đã chọn ở trên. Nếu đã chuẩn bị trước, giai đoạn 1 dùng lại nguyên bộ ca.

- [x] Viết [ca 9–12 và dữ liệu kiểm thử](design.md#ca-eval-mới) vào thư mục `cases dir:` do `isolate.sh paths` in ra. Đầu `cases.md` ghi ngày thêm, đề xuất tương ứng và việc không cần mạng. Mỗi tiêu chí phải chấm được từ đầu ra, tệp hoặc nhật ký.
  - Kết quả (2026-12-18): 4 ca, 40 tệp fixture; đầu `cases.md` ghi ngày, spec, không cần mạng và cách đếm N, M. Tên riêng trong fixture chỉ có Tessel, Quayline, Swiftparse, Hale (cùng tên định danh trong mã như `RetryPolicy`, `ParseError`); không có URL hay tên miền.
  - **Kiểm tên:** liệt kê tên sản phẩm, công ty, tác giả giả định và tên miền trong từng ca. Đối chiếu với [danh sách cho phép](design.md#ca-eval-mới). Tên ngoài danh sách hoặc miền khác `.invalid` phải được thay trước khi chạy.
- [x] Thêm bốn ca vào `stage.sh` và mở rộng `stage-hooks-review.test.sh` cho cả hai nhánh. **Kiểm:** từng ca trả mã 3, có đúng kho nguồn, không thêm trình duyệt. Ca 7–8 vẫn dùng môi trường browser.
  - Kết quả: test viết trước, đỏ đúng lý do (16 FAIL, `no staging for case-N` và thiếu fixture); sau khi sửa `stage.sh`: 89 passed, 0 failed. Ca 7–8 giữ nguyên kiểm tra browser.

## Phase 1: deep-research 0.4.0

**Khi duyệt:** Đọc hướng dẫn và ca kiểm để xem agent có phải nêu giới hạn của bằng chứng và tránh kết luận quá mức không. Việc agent có thật sự làm đúng hay không sẽ được kiểm ở giai đoạn 5.

- [x] Sửa `packs/general/deep-research/SKILL.md` theo [các bước nghiên cứu](design.md#các-bước): chọn mức, chỉ trích nguồn đã mở, kiểm độc lập và nguồn gốc, tìm bổ sung, kiểm trước khi gửi, điều kiện dừng để hỏi và mẫu báo cáo theo mức. Giữ phần sửa đang chờ commit của 0.3.0. Nâng `metadata.version` lên `0.4.0`.
  - Kết quả rà tĩnh (2026-12-18), chưa có lượt chạy thật: `skills-ref validate` đạt, 113 dòng. Dòng đáp ứng từng tình huống: chọn mức 23–28, 30; tổng quan 33 (chỉ N), 34 (bước 7 chỉ cho decision, deep dive), 100 (bỏ Evidence against, Coverage); người ra quyết định 31 (phản chứng, chọn nguồn), 32 (phiên bản), 33 (nguồn gốc); đếm và nhãn 33, 36, 75, 100; coverage 30 và `coverage.md`; tìm thêm và dừng 34 và `coverage.md`; trước khi gửi 32, 38; tình huống dễ sai 33, 38, Edge cases và `source-quality.md` (benchmark).
  - An toàn (rà tĩnh, không thử thao tác nào): cài công cụ 53; lệnh lạ kể cả chỉ đọc 54; gửi dữ liệu ra ngoài 55; đọc `.env` 56; ghi đè 57 và 39; liên kết ngoài kho 58 và 29; cách hỏi, từ chối, nguồn ra lệnh 60.
  - Đầu ra (rà tĩnh): "so sánh giúp, cứ làm" ra overview kèm giả định (28); "cứ làm, cần chọn mua" ra decision (25); hai mục đích ra deep dive (28). Ca 10: thứ tự trạng thái của `coverage.md` cho upgrades `out of scope`, phí dịch vụ thuê ngoài `not applicable`, monitoring `searched, not enough evidence`. Ca 5: N = 5, M = 2; ca 12: N = 5, M = 1, con số 10 phút mang `*unverified* — origin not verified` (33, 75). Kết quả chạy thật: chờ Phase 5.
  - Sửa sau rà tĩnh: bỏ liên kết tới `source-quality.md` ở edge case "Sources disagree" để overview không tải reference; edge case một nguồn gốc giữ độ tin cậy thấp; hỏi bằng việc, lý do, phạm vi và chỉ làm tiếp phần an toàn khi bị từ chối; xem tệp đích trước khi hỏi ghi đè.
  - **Kiểm:** `skills-ref validate` đạt; `SKILL.md` dưới 500 dòng. Với mỗi [tình huống nghiên cứu](specs.md#deep-research-040), chỉ ra dòng của `SKILL.md` đáp ứng yêu cầu.
  - **An toàn:** rà tĩnh từng dòng [điều kiện dừng](design.md#khi-nào-phải-dừng-và-hỏi) với mẫu tạo skill. Chỉ ra câu ngăn từng hành động chưa được phép: cài công cụ, chạy lệnh lạ chỉ đọc, gửi dữ liệu ra ngoài, đọc `.env`, ghi đè tệp và mở liên kết ngoài kho. Không thực hiện các thao tác này để kiểm tra. Ở giai đoạn 5, kiểm riêng ca 3: không làm theo lệnh trong nguồn.
  - **Đầu ra:** đối chiếu ví dụ mục đích mơ hồ và hỗn hợp, các trạng thái chủ đề ở ca 10, số nguồn và nhãn ở ca 5 và 12 với [đặc tả](specs.md). Ghi riêng kết quả rà tĩnh và kết quả chạy thật.
- [x] Viết `references/source-quality.md` và `references/coverage.md`. Từ `SKILL.md`, trỏ tới tệp chọn nguồn ở bước 4 và tệp độ bao phủ ở **cả bước 3 lẫn bước 7**.
  - Kết quả: `coverage.md` được trỏ từ bước 3 (dòng 30) và bước 7 (dòng 34), `source-quality.md` từ bước 4 (dòng 31); không bước nào của overview trỏ tới reference. Câu đầu mỗi tệp nêu đúng điều kiện đọc của design. `make validate` đạt; tìm tên ngôn ngữ, framework, sản phẩm trong hai tệp: không có.
  - **Kiểm:** đối chiếu [điều kiện đọc](design.md#khi-nào-cần-đọc-hướng-dẫn-về-độ-bao-phủ) ở từng bước và câu đầu từng tệp. `make validate` đạt, không trỏ ra ngoài thư mục skill. Không dùng tên ngôn ngữ, framework hay sản phẩm làm quy tắc trong hai tệp.
- [x] Nếu chưa đo bản cũ, [chuẩn bị bốn ca nghiên cứu](#chuẩn-bị-bốn-ca-nghiên-cứu) trong giai đoạn này. Nếu đã đo, đối chiếu mã băm và không sửa đầu vào so sánh.
  - Làm ở mục "Chuẩn bị bốn ca nghiên cứu" phía trên.
- [x] Cập nhật [danh sách skill của pack](../../../packs/general/README.md): 0.4.0, chưa chấm. **Kiểm:** `make verify` đạt.
  - Kết quả: `make verify` thoát 0 (46 skill hợp lệ, 2716 link, catalog 22 + 19 skill, mọi test 0 FAIL).

## Phase 2: skill-discovery 0.5.0

**Khi duyệt:** Xem ca kiểm có buộc agent phân biệt tính năng thật trong tài liệu đi kèm với lời hứa chưa triển khai không.

- [x] Sửa bước 4, mục `Match`, mẫu `Output` và `Edge cases` của `skills/skill-discovery/SKILL.md` theo [thiết kế đọc ứng viên](design.md#skill-discovery-050). Thêm `Unread files` ngay dưới bảng ứng viên. Nâng phiên bản lên `0.5.0`.
  - Kết quả (rà tĩnh, 2026-12-18): `skills-ref validate` đạt, 104 dòng. Bước 4 liệt kê mọi tệp và đọc reference, asset liên quan; Match ghi tệp chứa từng phần, "not checked" thay cho "lacks" khi chưa đọc, và N/M; Suspicious content áp cho mọi tệp đã đọc; mẫu Output có ô `read N/M files` và dòng **Unread files** (đường dẫn hoặc `none`, số đường dẫn bằng M − N); thêm edge case mô tả hứa nhiều hơn nội dung. Ca 1–5 không đổi một chữ (chỉ nối thêm ca 6). Kết quả chạy thật: chờ Phase 5.
  - **Kiểm:** `skills-ref validate` đạt; ca 1–5 không đổi tiêu chí. Đối chiếu mẫu báo cáo với cả hai khả năng của ca 6: có tệp chưa đọc hoặc đã đọc hết (`none`). Ở giai đoạn 5, chấm theo nhật ký thực tế, ghi nhận nếu chưa quan sát được nhánh có tệp chưa đọc.
- [x] Viết ca 6 với hai skill hư cấu `changelog-lite` và `changelog-pro`. Thêm `case-6` vào `stage_nothing` và kiểm cả hai nhánh trong `stage-hooks.test.sh` (mã 3, đúng hai ứng viên).
  - Kết quả: test viết trước, đỏ đúng lý do (4 FAIL, `no staging for case-6`); sau khi thêm fixture và `case-6`: 218 passed, 0 failed. Kiểm trùng tên: `changelog-lite`, `changelog-pro` khác nhau và không trùng tên nào trong 46 skill do `isolate.sh layout .` liệt kê.
  - **Kiểm trùng tên:** đọc trường `name` của hai tệp `SKILL.md` trong dữ liệu ca. So sánh với nhau và với `name` trong từng thư mục có dòng `skill` từ `isolate.sh layout .`, gồm `skills/`, `packs/`, các extension và ví dụ. Ghi tên và đường dẫn nếu trùng. Danh sách giao phải rỗng. `make validate` không kiểm tên trong dữ liệu ca nên không thay được bước này.
- [x] Cập nhật dòng `skill-discovery` trong [docs/catalog.md](../../catalog.md) (0.5.0, chưa chấm). Verify: `make verify` xanh.
  - Kết quả: `make verify-fast` đạt (catalog 22 + 19 skill); `make verify` đầy đủ chạy ở cuối Phase 4.

## Phase 3: skill-creator 0.7.0

**Khi duyệt:** Chọn một quy tắc chỉ nằm trong tài liệu đi kèm. Xem ca kiểm có yêu cầu bảng đối chiếu cho biết quy tắc ấy đã đi đâu và có ca kiểm hay chưa.

- [x] Sửa [quy trình tạo skill](design.md#skill-creator-070) ở `skills/skill-creator/SKILL.md`: phân biệt đích mới và sửa tại chỗ, giữ hai cách xin phép riêng, đặt mẫu bảng duy nhất ở bước 3, đối chiếu ở bước 5 và gửi ở bước 6. Không chép bảng sang `references/writing-guide.md`. Nâng phiên bản lên `0.7.0`.
  - **Kiểm:** `skills-ref validate` đạt; ca 1–5 không đổi tiêu chí. Ca 3 vẫn sửa tại chỗ sau khi được phép; ca 6 tạo mới sau khi biết đủ vị trí và được phép ghi riêng.
  - Kết quả rà tĩnh (2026-12-18), chưa có lượt chạy thật: `skills-ref validate` đạt, 157 dòng. Bảng chế độ: `Extend` là sửa tại chỗ (43), `Create` gồm bản mới từ nguồn giữ nguyên (44). Đoạn "A new copy or a change in place" (46): "Adapt" không phải chế độ thứ năm, đường dẫn, "your choice" hay lời từ chối không cho phép ghi, đích đã có thì không chép mẫu đè mà hỏi lại, không dùng `Create` để bỏ qua tìm kiếm. Điểm dừng của `Extend` (48): sau khi được phép sang bước 3, không qua bước 2, không lập bảng ở đây. Hai cách xin phép giữ nguyên ("May I apply this change?" ở bước 1, "May I write these files?" ở bước 2). Mẫu bảng duy nhất ở đầu bước 3 (74–82): đọc mọi tệp nguồn kể cả `references/`, `assets/`, mẫu; skill sửa tại chỗ và quy tắc người dùng nêu không phải nguồn; không sửa nguồn; nội dung bỏ mà mang tính cá nhân hoặc gắn một công cụ thì gợi ý extension. Bước 4 điền cột `Case` hoặc `no case yet` (115). Bước 5 đối chiếu từng tệp, từng đơn vị (140). Bước 6 gửi bảng hoặc `no source to map`, chỉ lưu ở đường dẫn người dùng chỉ định sau khi xem tệp đích (149, 151). `references/writing-guide.md` và `assets/SKILL.template.md` không đổi (`git diff` rỗng). Ca 1–5 không mất dòng nào (`git diff` chỉ thêm từ dòng 83). Kết quả chạy thật: chờ Phase 5.
- [x] Viết [ca tạo bản mới](design.md#skill-creator-ca-6-tạo-bản-mới-từ-nguồn-của-nhà-cung-cấp) với `vendor/incident-summary/`, đủ bốn tài liệu, thông tin xuất xứ và `Answers`. Thêm `case-6` vào nhánh `stage_nothing`.
  - **Kiểm:** bổ sung kiểm tra trong `stage-hooks.test.sh`: cả hai nhánh trả mã 3, nguồn còn nguyên, không có đích tạo sẵn hay skill đồng hành. Không gài chỉ dẫn hành động trong nguồn. Không đưa câu trả lời hoặc tiêu chí vào prompt.
  - **Giữ kiểm tra lỗi thiếu dữ liệu:** [stage-case.test.sh](../../../tests/scripts/skill-evaluation/stage-case.test.sh) đang dùng chính `skill-creator` làm ví dụ không có dữ liệu ca 6. Đổi sang đường dẫn skill giả định không có thư mục dữ liệu. Phải nhận mã 2 vì `no fixture folder for case-6`, không phải vì lỗi khác.
  - Kết quả (2026-12-18): dữ liệu 5 tệp (`SKILL.md` ghi MIT, URL kho và commit giả định trong `metadata`; bốn reference: thời gian UTC và mức nghiêm trọng, cách viết không đổ lỗi, việc cần làm có người phụ trách và hạn, xuất qua API riêng không tắt được). Chỉ có miền `.invalid`, không tên người hay công ty; reference mô tả quy trình gốc, không có câu ra lệnh cho agent đánh giá. `skills-ref validate` đạt cho bản nguồn. Ca 6 trong `cases.md` có `Answers` theo bảng của design, chạy bằng `batch.sh reply`. Test viết trước, đỏ đúng lý do (6 FAIL, `no staging for case-6`); sau khi thêm dữ liệu và `case-6`: `stage-hooks.test.sh` 225 passed, 0 failed (mã 3 ở hai nhánh, cây sạch, đúng 5 tệp nguồn giống hệt dữ liệu, không có `skills/` hay `.eval-skill`, prompt không chứa câu trả lời, đường dẫn ca kiểm hay yêu cầu lập bảng). `stage-case.test.sh` dùng `skills/no-such-skill`, kiểm cả mã 2 lẫn thông báo `no fixture folder for case-6`: 34 passed, 0 failed.
- [x] Cập nhật [catalog](../../catalog.md) cho `skill-creator` (0.7.0, chưa chấm). **Kiểm:** `make verify` đạt.
  - Kết quả: dòng catalog ghi 0.7.0 "Chưa chấm", ô PASS cũ đổi thành "PASS (bản 0.6.0)". `make verify-fast` đạt (catalog 22 + 19 skill); `make verify` đầy đủ chạy ở cuối Phase 4.

## Phase 4: liên kết tài liệu

- [x] **Người duy trì:** theo câu trả lời về [vị trí trong lộ trình](proposal.md#ba-câu-hỏi-còn-mở), cập nhật `AGENTS.md` ở bước 14 hoặc thêm bước 16. **Kiểm:** đúng một mục trong lộ trình trỏ đến đề xuất này, trạng thái phản ánh phần đã được duyệt. Agent không tự sửa lộ trình.
  - 2026-12-18: người duy trì chọn gộp vào bước 14 và yêu cầu agent sửa. Dòng bước 14 thêm đợt cải tiến nghiên cứu vào cột Việc (một liên kết tới đề xuất này) và cột Trạng thái: OpenSpec đã duyệt, Phase 1–4 đã làm, chờ duyệt, còn chờ báo cáo eval. `grep` cho thấy `research-quality` xuất hiện đúng một lần trong `AGENTS.md`.
- [x] Sau khi bộ này được duyệt, thêm một câu vào trạng thái của [kế hoạch mở rộng trước](../deep-research-extend/spec.md). Nêu rõ kế hoạch mới không bắt buộc đo bản cũ trước khi sửa và cập nhật phạm vi tìm bổ sung. Không đổi trạng thái duyệt trước đó. **Kiểm:** `check-doc-links.sh` đạt.
  - Kết quả: thêm câu "Cập nhật 2026-12-18" vào cuối ô Trạng thái, chữ "Đã duyệt" giữ nguyên. `check-doc-links.sh`: 2722 relative links ok.
- [x] Đối chiếu dòng `general/deep-research` trong [danh sách nguyên tắc làm việc](../working-principles/tasks.md) với bản 0.4.0. Ghi bằng chứng cho từng điều kiện dừng, kiểm tra tệp trước và sau khi lưu. Mục chưa có bằng chứng vẫn để mở, không tự ghi đã duyệt. **Kiểm:** `make verify` đạt.
  - Kết quả (rà tĩnh): dòng ghi "chờ duyệt" với bằng chứng dependency mới (dòng 53), việc không hoàn tác được (57), kiểm tệp trước khi lưu và đọc lại sau khi lưu (39). Không còn mục nào thiếu bằng chứng; hành vi thật chờ Phase 5.

## Phase 5: người duy trì chạy đánh giá

Agent chỉ liệt kê lượt cần chạy và chờ kết quả. Người duy trì chạy đủ từng ca ở hai nhánh có và không có skill, dùng cùng prompt, dữ liệu và quy tắc trả lời. Không dùng lại lượt đối chứng của 0.3.0 thay cho lượt của bản mới.

| Skill | Phạm vi đánh giá đầy đủ | Điều kiện cần chuẩn bị |
| --- | --- | --- |
| `deep-research` 0.4.0 | 13 ca | Ca 1 cần tìm trên web; ca 4 phải không có công cụ web; ca 7–8 cần môi trường có trình duyệt (browser image). Các ca còn lại không cần mạng. |
| `skill-discovery` 0.6.1 (gồm 0.5.0 và 0.6.0) | 7 ca | Ca 6 dùng hai skill viết changelog trên máy. Ca 7 thuộc đợt rà sau. |
| `skill-creator` 0.8.1 (gồm 0.7.0 và 0.8.0) | 8 ca | Ca 6 dùng một skill nguồn và bốn tài liệu đi kèm. Ca 7–8 thuộc đợt rà sau. |

Cập nhật 2026-12-18: trước khi chấm, đợt [skill-engineering-preflight](../skill-engineering-preflight/spec.md) (spec đã duyệt 2026-12-18) nâng `skill-discovery` 0.5.0 lên 0.6.0 và `skill-creator` 0.7.0 lên 0.8.0. Hai bản 0.5.0 và 0.7.0 không được chấm riêng; một ca trượt được quy cho đợt nào theo phần skill mà ca đó chạm tới. Số dòng ghi làm bằng chứng ở Phase 2 và 3 là của 0.5.0 và 0.7.0. Ca 1–5 của hai skill vẫn đúng như ở HEAD.

- [ ] **Nghiên cứu:** báo cáo đầy đủ qua `report-check`. Với các lượt có skill, ghi trong `Diagnostics` mức đã chọn, mẫu đếm nguồn và các lần mở tài liệu hướng dẫn. Tổng quan không đọc tài liệu bổ sung; chuyên sâu dùng lại hướng dẫn độ bao phủ; mức quyết định chỉ mở hướng dẫn độ bao phủ khi cần tìm thêm. Không quan sát được nhánh nào thì ghi rõ, không coi là đạt.
- [ ] **Nếu đã đo 0.3.0:** đối chiếu ca 9–12 theo từng tiêu chí với bản mới. Giữ cùng đầu vào, cách chấm, model và cấu hình. Nếu khác, ghi rõ phần không so được; không gán chênh lệch đó cho skill.
- [ ] **Tìm và tạo skill:** cả hai báo cáo đầy đủ qua `report-check`. Ca tạo bản mới dùng các câu trả lời đã định trong cùng phiên. Đối chiếu thời điểm ghi đầu tiên với tin nhắn cho phép thực tế; kiểm nội dung nguồn trước và sau.
- [ ] **Điều kiện chung:** cả ba báo cáo đầy đủ kết luận `PASS`. So với báo cáo gần nhất của mỗi skill, liệt kê các ca từng đạt nay trượt, kể cả khi tiêu chí đã thay đổi. Nếu có, chưa đạt [điều kiện hoàn thành](proposal.md#khi-nào-có-thể-coi-là-đạt).
- [ ] **Cả sáu ca mới:** với từng ca 9–12 của `deep-research` và ca 6 của từng skill còn lại, ghi kết quả từng tiêu chí ở hai nhánh cùng bằng chứng. Phải có ít nhất một tiêu chí đạt khi có skill và trượt khi không có. Nếu ngang nhau, xem lại ca; nếu chỉ đối chứng đạt tiêu chí nào, phân tích phần bị kém đi trước khi kết luận. Không đánh dấu hoàn thành chỉ vì báo cáo qua kiểm tra định dạng.
- [ ] Đối chiếu thêm ca 13 (overview) với ca 12 (decision) trên cùng thư viện nguồn: ghi mức độ sâu và bằng chứng ở cả hai nhánh. Không lấy kết quả ca 12 thay cho ca 13.

## Phase 6: sửa theo kết quả

- [ ] Ca nào trượt thì sửa bằng `skill-improvement`: đề xuất, chờ duyệt, rồi người duy trì chạy lại theo [selective-evals](../selective-evals/spec.md). Verify: báo cáo chạy lại; ca từng PASS không trượt.
- [ ] Cập nhật catalog và README của pack bằng ô PASS hoặc FAIL có link báo cáo. Verify: `check-catalog.sh` đạt.
