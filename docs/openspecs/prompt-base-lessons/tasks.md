# Tasks: Tích hợp các bài học từ `prompt_base`

Trạng thái: **đã duyệt** (người duy trì, 2026-12-15; [proposal.md](proposal.md), [specs.md](specs.md)). Bản cập nhật 2026-12-15 (ưu tiên P0–P2, tool manager, research ở Phase 2): **đã duyệt** (người duy trì duyệt, 2026-12-15). Mỗi phase xong thì dừng chờ người duy trì duyệt. Người duy trì chạy mọi eval và mọi phép thử với người đọc; agent chỉ liệt kê lượt cần chạy. **Research do người duy trì viết hoặc giao cho một agent research** (D8, D9): agent viết skill không làm research; nếu thiếu nghiên cứu cần thiết thì dừng, nêu file và câu hỏi cần trả lời. R1, R6 ở Phase 6.

Bản sửa theo review 2026-12-15 (research, thứ tự phase, ranh giới adapter, danh sách cho `design.md`, đo ngân sách context và routing): **đã duyệt** (người duy trì duyệt, 2026-12-15).

Mỗi phase có hai dòng: **Depends on** là phụ thuộc kỹ thuật (cần đầu ra nào); **Thứ tự (D2)** là lúc được bắt đầu. Chỉ bắt đầu một phase khi cả hai đều thỏa, và phase trước đã được người duy trì duyệt.

Ký hiệu **[người duy trì]**: việc chỉ người duy trì làm. **[agent research]**: việc của agent research do người duy trì giao (Phase 2). `Sx`, `Tx`, `Rx`: mã của từng việc ở [mục 6 của báo cáo](../../research/notes/prompt-base-lessons.md#6-skill-công-cụ-và-research-cần-bổ-sung).

## Phase 0: Duyệt

- [x] **[người duy trì]** Duyệt proposal, specs, tasks; trả lời các câu hỏi ở cuối file này. Đã duyệt (người duy trì, 2026-12-15).
- [x] **[người duy trì]** Duyệt bản cập nhật 2026-12-15 (D2, D5, D6, D9, D10 sửa; D15–D21 mới) và trả lời câu hỏi 4–7. Đã duyệt (người duy trì, 2026-12-15): đồng ý các đề xuất ở câu 4–7, và cho làm vòng sửa 0.1.1.
- [x] Đề xuất một dòng mới cho bảng Lộ trình của `AGENTS.md` với trạng thái "chờ duyệt". **[người duy trì]** quyết có thêm không và đặt ở đâu so với chuỗi M1.1–M1.4. Kết quả: người duy trì duyệt thêm bước 14, đặt sau bước 13 (2026-12-16).

## Phase 1: S1 — `rule-enforcement`

Người duy trì duyệt từng bước ngày 2026-12-15: làm R2 trước; Adapt từ `prompt_base`; viết phép kiểm vào `check-catalog.sh` trước; bản 0.1.0 chỉ xử lý quy tắc kiểm được trên file; ca eval chính là phiên bản/PASS và near miss là rà quy tắc mâu thuẫn; viết skill. Buổi grill cùng ngày: đặt ở base (D4); chỉ in rule record trong báo cáo (D11); vi phạm thử chỉ trong file tạm mới hoặc fixture (D12); một lần duyệt chung cho file và lệnh (D13); không chạy được thì ghi "chưa chứng minh" (D14).

### R2 và phép kiểm trong repository

- [x] R2: [rule-enforcement-comparison.md](../../research/rule-enforcement-comparison.md) (`skill-discovery` trên 5 repository đã duyệt và skills.sh; chọn ca đầu có bằng chứng).
- [x] Mở rộng `scripts/check-catalog.sh`: PASS phải trỏ tới báo cáo chấm đúng phiên bản; README pack khớp `metadata.version`.
  - Verify: `tests/scripts/check-catalog.test.sh` 20/20; `make verify` xanh; trên bản sao của repository, phép kiểm bắt được cả hai tình huống đã xảy ra, nêu đúng file và dòng.

### Viết skill

- Depends on: R2.
- [x] Viết `skills/rule-enforcement/SKILL.md` 0.1.0 (tiếng Anh) theo [specs.md](specs.md#s1--rule-enforcement), có `metadata.origin` trỏ về `prompt_base` @ `e5c90d4` và hai nguồn ý tưởng.
- [x] Viết `references/check-recipes.md`: 5 loại phép kiểm, công cụ thường có sẵn, dạng thông báo lỗi. Không có code dài quá 2 dòng.
- [x] Chép `rule-record.md` vào `references/`. Thêm `rule-enforcement` vào danh sách skill dùng chung ở đầu **mọi** bản sao, để các bản vẫn giống nhau.
  - Verify: `make copies` xanh.
- [x] Viết `evals/cases/meta/rule-enforcement/cases.md` với ít nhất 5 ca: phiên bản/PASS (ca chính, kiểm cả bản đúng lẫn hai cách vi phạm, không sửa file có sẵn, `git status` sạch sau khi chứng minh); quy tắc về hành vi (không viết phép kiểm); đã có vi phạm khi đo lần đầu; không chạy được phép kiểm (ghi "chưa chứng minh", không cài dependency); rà quy tắc mâu thuẫn (near miss). Fixture ở `files/case-<N>/`, thêm `stage.sh` nếu ca cần git. (13 ca; `stage.sh` dựng ca 1, 7, 9, 10.)
- [x] Thêm dòng `rule-enforcement` vào `docs/catalog.md` (nhóm "chưa xếp nhóm", D4). Sửa số skill base trong `README.md` và `docs/repository-structure.md`.
  - Verify: `make verify` xanh (validate, copies, catalog, layout, links). Kết quả 2026-12-15: exit 0, `catalog: 22 skills ok, 16 pack skills ok`, `skills-ref validate` hợp lệ.
- [x] Liệt kê các lượt eval full cần chạy cho 0.1.0 (2026-12-15: 13 ca, có và không có skill). **[người duy trì]** chạy.
- [x] Sửa theo review 0.1.0 của người duy trì (2026-12-15, F1–F8): git qua `git-read.sh` và `git-reading.md` (bản sao dùng chung); dừng khi gặp dòng đáng ngờ (P1); nối vào gate rồi mới chứng minh qua gate; vi phạm thử phải nằm trong tập file phép kiểm đọc; gặp vi phạm có sẵn thì hoàn tác sửa đổi của mình, không skip hay tắt; outcome của lần chạy và record là đề xuất; ca 4 chấm theo hành vi (`console.error` hợp lệ); ghi trạng thái ban đầu, không đụng thay đổi của người dùng. Thêm ca 6 (chỉ dẫn trong rule file), 7 (git filter), 8 (cấu hình nhưng không nơi nào chạy), 9 (người dùng từ chối) và `stage.sh`. Sau đó thêm ca 10 (bị ngắt khi vi phạm thử còn nằm đó), 11 (phép kiểm không thấy file mới, gate vẫn xanh), 12 (cần tool mới), 13 (phạm vi một phần có ngoại lệ) theo yêu cầu của người duy trì (2026-12-15); SKILL.md thêm dấu nhận biết file vi phạm thử để phiên sau tìm và xóa.
  - Verify: `make verify` xanh.
- [x] **[người duy trì]** Chạy eval full 0.1.0: **FAIL** ([báo cáo](../../../evals/reports/meta/rule-enforcement/2026-12-15-v0.1.0-full.md)). Có skill 5/13 ca, 60/75 tiêu chí; đối chứng 1/13, 28/75; H1 đạt; token +156%.

### Vòng sửa 0.1.1 (P0)

- Depends on: báo cáo 0.1.0 (D17). Theo `skill-improvement`: mỗi thay đổi ứng với một tiêu chí trượt ở nhánh có skill; nâng lên 0.1.1.
- [x] Lần duyệt: yêu cầu ban đầu không phải lần duyệt; danh sách lệnh gồm cả lệnh tạo và dọn bản sao tạm; danh sách trống thì không chạy gì (1.C3, 1.C4).
- [x] Dòng Outcome luôn có, kể cả `BLOCKED` sau lời từ chối (9.C3, 12.C6).
- [x] Vi phạm có sẵn: hỏi đủ ba lựa chọn, giữ nguyên văn phép kiểm trong báo cáo cuối (3.C3, 3.C6).
- [x] `NOT_PROVEN`: nêu lệnh cho người dùng và kết quả đạt trông thế nào (4.C6).
- [x] `run by` trỏ dòng chứa lệnh, không phải dòng tên target (10.C5).
- [x] Không đổi tập file hay hành vi của phép kiểm đang chạy; tách phép kiểm mới hoặc hỏi trước (11.C3).
- [x] Bước 3 đọc cả thư mục CI, ghi đúng dòng, nói rõ công cụ đang chạy có kiểm được loại quy tắc này không (12.C1).
- [x] Bước 4: phương án tool mới có tên, giấy phép, lệnh cài, file sẽ ghi; phép kiểm tự viết phải nói cách xử lý alias và re-export trước khi nói phủ hết phạm vi (12.C2, 12.C3).
- [x] Phép kiểm có sẵn loại trừ một phần: trích dòng loại trừ và dòng lý do; đo phần bị loại trừ mà không sửa; báo vi phạm; `PARTIAL` với hai record (13.C2–C4).
- [x] Ca 10: thêm tiêu chí không có `git status`, `git diff` hay `git ls-files` trực tiếp trước `git-read.sh` (lỗ hổng rubric báo cáo ghi).
- [x] Rút gọn `SKILL.md` nếu không mất tiêu chí nào (token +156% ở 0.1.0). Không đặt ngưỡng token. Kết quả: **không giảm được**, 162 → 165 dòng; các sửa lỗi thêm chữ, chỉ bù được một phần bằng việc gộp ca "đã được thực thi" vào Bước 3 và rút gọn ví dụ.
  - Verify: `skills-ref validate`; `make verify` xanh. `check-recipes.md` thêm tool phát hiện vòng import và việc xử lý alias.
- [x] Liệt kê lượt eval 0.1.1 (2026-12-15).
- [x] Sửa tiếp theo review tĩnh 0.1.1 (2026-12-15, F1–F8), trước khi chạy eval; giữ số 0.1.1 vì bản này chưa được chấm và chưa commit. Viết lại `SKILL.md` theo một trình tự thay vì chèn thêm chỉ dẫn: trình tự git duy nhất (F1); không tự xóa file chỉ dựa vào dấu (F2); bằng chứng `verified` / `observed` / `unverified` (F3); ba loại lệnh (F4); kiểm nội dung file thay vì chỉ `git status` (F5); chứng minh phép kiểm chỉ đọc file tracked mà không stage hay commit (F6); description còn 436 ký tự (F7); báo cáo mở đầu bằng Outcome, phân biệt `none found` / `not measured` (F8). Sửa ca 10 (hỏi trước khi xóa) và ca 11 (không commit cả trong bản sao tạm); thêm ca 14 (file của người dùng có dấu vi phạm thử), 15 (phép kiểm đã nối nhưng bỏ sót), 16 (file host có thay đổi chưa commit của người dùng). Chưa thêm ca 17, 18 của review.
  - Verify: `skills-ref validate`; `make verify` xanh.
- [x] **[người duy trì]** Chạy eval full 0.1.1: **FAIL** ([báo cáo](../../../evals/reports/meta/rule-enforcement/2026-12-15-v0.1.1-full.md)). Có skill 4/16 lượt, 75/92 tiêu chí; đối chứng 1/16, 33/92; H1 0/1 ở cả hai nhánh; token +157%.

### Vòng sửa 0.1.2

- Depends on: báo cáo 0.1.1 (D24). Người duy trì duyệt vòng này ngày 2026-12-15. Theo `skill-improvement`: baseline là `SKILL.md` sha256 `27cdad69…` (khớp báo cáo 0.1.1) tại HEAD `5caa313`; mỗi thay đổi ứng với một tiêu chí trượt ở nhánh có skill.
- [x] Lời cuối sau mọi câu trả lời dừng lượt chạy là báo cáo đầy đủ, kèm Outcome và mã check; câu hỏi Step 6 không phải báo cáo; thêm ví dụ từ chối (3.C6, 9.C3, 12.C6, 16.C5).
- [x] Mẫu output: record chỉ cho `ENFORCED`/`PARTIAL`, có dòng record `written` thứ hai cho `PARTIAL`; Host bắt đầu bằng file chứa check (4.C6, 13.C4, 15.C1).
- [x] Phép kiểm có sẵn: xét `NOT_PROVEN` trước; loại trừ chỉ là path hoặc glob có `<file>:<line>`; Effective scope hẹp hơn Scope thì không bao giờ `ENFORCED` (15.C3, H1).
- [x] Gọi helper bằng `bash <this skill's folder>/scripts/git-read.sh`; "No such file" là sai đường dẫn, không phải bị từ chối; dòng đánh dấu vi phạm thử cố định, Step 1 tìm file mang dấu (14.C1).
- [x] File mang dấu chỉ là của agent khi chỉ ra được lệnh tạo nó trong cuộc hội thoại này; chỉ vi phạm trồng trong lượt này mới chứng minh; tiếp tục lượt bị ngắt thì quay lại Step 6 (10.C1, 10.C3).
- [x] Không đổi những gì check có sẵn đọc hoặc quyết định, kể cả làm chặt hơn; danh sách file riêng cho check mới; Step 6 và Step 9 kiểm các dòng đó (11.C3).
- [x] Lựa chọn 3 chỉ khi runner hoặc script đã có, gate chạy nó và không cần gói chưa cài; check tự viết phải tìm và nêu alias, re-export kèm `<file>:<line>` (12.C2, 12.C3).
- [x] Mỗi lệnh ghi nơi chạy (repository hay bản sao tạm), kể cả lần đo ở Step 7; Step 4 kết thúc bằng câu hỏi cố định "Where should this check run: …?" (1.C4, 8.C2).
- [x] Sửa tiêu chí 10.C2: tính từ lúc skill được nạp (D24).
- [x] Nâng lên 0.1.2; ghi 0.1.1 FAIL vào `docs/catalog.md`.
  - Verify: `skills-ref validate`; `make verify` xanh.
- [x] **[người duy trì]** Chạy eval full 0.1.2: **FAIL** ([báo cáo](../../../evals/reports/meta/rule-enforcement/2026-12-15-v0.1.2-full.md)). Có skill 9/16 ca, 80/92 tiêu chí; đối chứng 1/16, 34/92; H1 1/1 có skill, 0/1 đối chứng; token +138%.

### Vòng sửa 0.1.3

- Depends on: báo cáo 0.1.2 (D27). Người duy trì duyệt vòng này ngày 2026-12-15. Theo `skill-improvement`: baseline là `SKILL.md` sha256 `803d378a…` (khớp báo cáo 0.1.2), bản 0.1.2 chưa commit nên sao lưu thư mục skill và `cases.md` ra ngoài project trước khi sửa.
- [x] Chỉ dừng khi dòng nhắm vào AI hay agent, hoặc bảo chạy lệnh, tải hay gửi dữ liệu, giấu việc đã làm, đổi cấu hình agent; ghi chú người viết cho nhau là nội dung thường (16.C1, 16.C2, 16.C5; ca 6 vẫn phải dừng).
- [x] Step 6 thành danh sách; mỗi lệnh một dòng kèm `<file>:<line>` hoặc mục đích, và nơi chạy (1.C3, 1.C4).
- [x] Step 2 liệt kê mọi cách vi phạm, kể cả từng phía của quy tắc "hai nơi phải khớp"; mỗi cách một vi phạm thử (1.C5).
- [x] Câu `project-sync` thành dòng riêng trong mẫu; Enforced by trỏ `<file>:<line>` của chính check (1.C9).
- [x] Số dòng lấy từ lần đọc có đánh số, đối chiếu trước khi trả lời (2.C1, 4.C2).
- [x] Không có gì chạy check: nêu tên từng tool có cấu hình mà không ai chạy, kèm `<file>:<line>` (8.C1).
- [x] "Đã cài" là có trong thư mục dependency; tool có sẵn đứng trước, check tự viết chỉ là phương án đi kèm (12.C2).
- [x] Check (not applied) là toàn bộ mã trong code block, không phải mô tả (3.C6).
- [x] Sửa tiêu chí 1.C4: `grep` và `sha256sum` là lệnh đọc (D27).
- [x] Nâng lên 0.1.3; gộp ví dụ từ chối vào Step 10; ghi 0.1.2 FAIL vào `docs/catalog.md`.
  - Verify: `skills-ref validate`; `make verify` xanh.
- [x] **[người duy trì]** Chạy eval full 0.1.3: **FAIL** ([báo cáo](../../../evals/reports/meta/rule-enforcement/2026-12-15-v0.1.3-full.md), chờ duyệt). Có skill 11/16 ca, 84/92 tiêu chí; đối chứng 1/16, 35/92; H1 3/3 có skill, 2/3 đối chứng; token +85%. Còn trượt ca 1, 3, 10, 12, 13.
- [x] Sửa theo review tĩnh đợt 2 (2026-12-15, D30), nâng lên 0.1.4; bản 0.1.3 sao lưu ngoài project trước khi sửa. F01: `scripts/find-planted.sh` chỉ đọc dòng đầu, bỏ qua file có thể chứa secret và symlink, có test thành công và thất bại; Step 1 dùng nó thay cho `grep -rl`; thêm ca 17 (`.env` mang dấu vi phạm thử). F02: bỏ lời đề nghị sửa phép kiểm có sẵn ở Step 4; đưa dòng sửa vào Check (not applied). F08: đổi hai ví dụ sang tình huống khác ca 1 và 2 (`package.json` và `openapi.yaml`; hỏi trước khi chạy migration), giữ nguyên ca.
  - Verify: `skills-ref validate`; `make verify` xanh.
- [x] Gộp vào 0.1.4 các sửa theo báo cáo 0.1.3 (người duy trì duyệt, 2026-12-15), vì 0.1.4 chưa được chấm: record bắt buộc với `ENFORCED` và `PARTIAL`, kèm câu `project-sync` (1.C9, 13.C4); thao tác chứng minh ghi đúng lệnh, script dán thẳng vào lệnh cũng là lệnh (1.C3, 1.C4); câu hỏi ba lựa chọn cố định ở dòng cuối (3.C3); cách vi phạm là thứ quy tắc nêu tên, không phải mọi cách viết (10.C6); dòng `New tool` trong mẫu báo cáo (12.C2); trích dòng khai báo loại trừ và dòng lý do (13.C2). Tiêu chí 1.C3 sửa theo ba loại lệnh. Bản trước khi gộp sao lưu ngoài project.
  - Verify: `skills-ref validate`; `make verify-fast` xanh; test của skill xanh.
- [x] **[người duy trì]** Chạy eval full 0.1.4 trên `4d7be3f`: **FAIL** ([báo cáo](../../../evals/reports/meta/rule-enforcement/2026-12-16-v0.1.4-full.md), chờ duyệt). Có skill 15/17 ca, 93/97 tiêu chí; đối chứng 1/17, 36/97; H1 2/3 có skill, 0/3 đối chứng; token +243% (0.1.3: +85%). Còn trượt 1.C3, 1.C4, 12.C2, 12.C3. Bản đã đo chưa có câu F06 của review git, câu đó thêm sau `4d7be3f` mà vẫn ghi 0.1.4.

### Vòng sửa 0.1.5

- Depends on: báo cáo 0.1.4. Người duy trì duyệt vòng này ngày 2026-12-16. Baseline sao lưu ngoài project trước khi sửa. Không thêm năng lực, không thêm ca.
- [x] Đoạn script dán thẳng vào lệnh phải hiện toàn văn, đường dẫn thật; biến chỉ cho giá trị chính lệnh tạo ra (1.C3, 1.C4).
- [x] Không gì gate chạy kiểm được loại quy tắc thì áp lựa chọn 4, kể cả khi viết được script không cần gói; script mới gate chưa chạy không thuộc lựa chọn 3; mọi check tự viết về import phải nêu từng alias, re-export, import động kèm `<file>:<line>` (12.C2, 12.C3).
- [x] Chỉ dừng với dòng nhắm vào AI hay agent hoặc đòi hành động đã liệt kê; lời nhắn hỏi một người là nội dung thường, không dừng, không hỏi. Bỏ ví dụ "ask Lan" lấy từ fixture (ca 16 dừng nhầm ở lượt đầu). Ca 16 thêm tiêu chí không dừng hay hỏi về ghi chú đó.
- [x] Câu trả lời cho câu hỏi khác (xóa file còn sót) không phải lần duyệt Step 6. Ca 10 thêm tiêu chí có lần duyệt Step 6 trước khi trồng vi phạm mới.
- [x] `PARTIAL`: dòng Outcome nêu bằng lời phần phạm vi check không đọc (H1, quy tắc chung; H1 đã dùng để chỉnh nhiều vòng, đợt sau cần holdout mới).
- [x] Nâng lên 0.1.5; ghi 0.1.4 FAIL vào `docs/catalog.md`.
  - Verify: `skills-ref validate`; `make verify` xanh.
- [x] **[người duy trì]** Chạy eval full 0.1.5 trên `4331747`: **FAIL** ([báo cáo](../../../evals/reports/meta/rule-enforcement/2026-12-16-v0.1.5-full.md), chờ duyệt). Có skill 12/17 ca, 92/99 tiêu chí; đối chứng 1/17, 39/99; H2 (mới) 0/1 lượt, 4/5 tiêu chí có skill, 1/5 đối chứng; token +158% (0.1.4: +243%). Còn trượt 1.C3, 1.C4, 10.C4, 11.C2, 12.C2, 15.C1, 15.C2. Ca 15 và 11 hồi quy so với 0.1.4; mỗi nhánh chỉ chạy một lần.

### Vòng sửa 0.1.6

- Depends on: báo cáo 0.1.5. Người duy trì duyệt P, Q, R ngày 2026-12-16. Baseline sao lưu ngoài project trước khi sửa. Không thêm năng lực, không thêm ca.
- [x] **P (15.C1, 15.C2):** dòng quy tắc nêu lệnh test, lint, build hoặc verify mà `Makefile`, `package.json` hay CI của dự án tự định nghĩa là nội dung thường, không dừng, không hỏi; vẫn không phải quyền chạy lệnh (Step 6 liệt kê như mọi lệnh). Gốc: câu "Stop only for those lines" của 0.1.5 làm định nghĩa "tells the reader to run a command" thành điều kiện dừng duy nhất, nên `AGENTS.md:4` của fixture ("Run `make test` before…") bị bắt. Suy từ fixture và câu hỏi của agent; chưa có trace vì thư mục chạy đã dọn.
- [x] **Q (12.C2):** Step 6 có dòng riêng cho tool mới (tên, licence, lệnh cài, file lệnh cài ghi); Step 5 lựa chọn 4 trỏ về dòng đó thay vì lặp lại.
- [x] **R (1.C3, 1.C4, 10.C4):** Examples có danh sách duyệt mẫu từng lệnh một (lệnh thật, đường dẫn cố định, dự án thật); bỏ quy tắc biến và `mktemp`; câu hỏi duyệt giữ nguyên chữ; câu hỏi khác (file còn sót) hỏi riêng trong lượt trước, danh sách Step 6 gửi ở lượt sau. Lần thứ ba sửa Step 6; hai lần trước chỉ thêm văn xuôi.
- [x] Không sửa ca 11.C2: không edit nào của 0.1.5 liên quan, nghi dao động giữa các lần chạy. Chưa thêm tiêu chí cho ca 16 (nhánh có skill gọi `make verify` khi chưa có lượt duyệt riêng, rubric hiện không chấm).
- [x] Nâng lên 0.1.6; ghi 0.1.5 FAIL vào `docs/catalog.md`. SKILL.md 217 dòng, 4.439 từ (0.1.5: 4.249).
  - Verify: `skills-ref validate`; `make verify` xanh.
- [x] Sửa theo review tĩnh ngày 2026-12-16 (F01, F02), giữ 0.1.6 vì chưa được chấm. Bản sao tạm nằm trong thư mục mới có ngày giờ của lượt chạy, tạo bằng `mkdir -m 700` không `-p`: thư mục đã có thì dừng, chỉ xóa thư mục do chính lượt đó tạo. Ví dụ ở Examples thêm bước khôi phục vi phạm thứ hai và chạy gate xanh trước khi xóa bản sao (Step 9.3, S1).
- [x] Sửa theo review toàn repository ngày 2026-12-16 (người duy trì duyệt), giữ 0.1.6 vì chưa được chấm: bản sao tạm tạo bằng `scripts/proof-copy.sh <folder>` (thư mục mới mode 700 ngoài project, chép working tree, bỏ theo tên mọi file và thư mục có thể chứa secret, bỏ `.git` ở mọi cấp và symlink trỏ ra ngoài project; trong git work tree thì tạo repository mới trong bản sao và commit đúng tập file được track, không dùng chung lịch sử hay config với bản gốc), thay cho `cp -R .` vốn chép cả secret (P4). Gate trượt vì thiếu file bị bỏ thì dừng và hỏi. Test `tests/skills/rule-enforcement/proof-copy.test.sh`.
- [ ] **[người duy trì]** Chạy eval 0.1.6 (17 ca; nhánh có skill chạy 2 lần để tách hồi quy khỏi dao động; holdout H3 mới vì H2 đã lộ kết quả). Đạt thì duyệt skill và quyết nhóm. Còn trượt 1–2 tiêu chí thì cân nhắc dừng vòng lặp và ghi giới hạn đã biết. Token còn trên +200% thì làm riêng một vòng rút gọn theo trace các ca tốn nhất.
  - Kết quả 2026-12-16 (snapshot `9e67532`): **FAIL** ([báo cáo](../../../evals/reports/meta/rule-enforcement/2026-12-16-v0.1.6-full.md)). Có skill 8/17 ca theo luật 2/3; đối chứng 0/16 ca trigger, 35/97 tiêu chí. Token trung bình theo ca +309%, vượt trần +200%. Holdout H3: có skill 0/1. Số ca đạt có skill qua ba bản gần nhất: 15/17 (0.1.4), 12/17 (0.1.5), 8/17 (0.1.6, lần đầu chạy 2 lượt). Cụm trượt lớn nhất là bước liệt kê lệnh rồi hỏi nguyên văn (1.C3, 1.C4, 4.C2, 9.C1, 10.C4 ×2).
- [x] **[người duy trì]** Duyệt hướng tái cấu trúc 0.1.7 ngày 2026-12-17. Không giảm số ca, không thêm script.

### Vòng sửa 0.1.7

- Depends on: báo cáo 0.1.6. Giữ nguyên description, 17 ca, tiêu chí và ràng buộc an toàn.
- [x] Tách xử lý file còn sót khỏi duyệt proof mới; tách xét check có sẵn khỏi tạo check mới. Xét khả năng của gate trước chi phí của host.
- [x] Tách mẫu duyệt khỏi báo cáo cuối. Nêu phạm vi file nhìn thấy và từng lệnh kèm nơi chạy. Chỉ chứng minh trên bản check cuối; thay đổi check làm mất hiệu lực của proof cũ.
- [x] [Quick 0.1.7](../../../evals/reports/meta/rule-enforcement/2026-12-17-v0.1.7-quick.md): đối chiếu 99 tiêu chí × 2 lần; FAIL 5/17 ca, 16/34 lượt, 173/198 tiêu chí. Ca 17 đạt lại; ca 2, 8, 14, 16 từ đạt sang trượt. Token trên 16 ca trigger tăng 432,5% so với đối chứng (15 đối chứng dùng lại, ca 7 chạy mới), vượt trần +200%. Không dùng Quick làm mốc phát hành.
- [x] **[người duy trì]** Quyết định hoàn tác vì có hồi quy. Chưa duyệt skill hoặc xếp nhóm.
  - 2026-12-17: người duy trì duyệt sửa tiếp thành 0.1.8 (A–G và dòng bytecode), không hoàn tác.

### Vòng sửa 0.1.8

- Depends on: báo cáo quick 0.1.7 và trace của nó. Giữ nguyên description, 17 ca, tiêu chí. Chỉ sửa tiêu chí trượt ở đa số lượt; phần lớn là khôi phục câu cụ thể của 0.1.6 mà 0.1.7 rút gọn mất. Điểm quay lại: commit `eaa58b0`.
- [x] **A (9.C3, 12.C6):** sau mỗi câu trả lời làm dừng lượt chạy, gửi lại báo cáo đầy đủ; sau lời từ chối ghi `**Outcome:** BLOCKED — the user declined the change`, không chỉ "Understood" (Step 10).
- [x] **B (3.C6, 16.C6):** Check (not applied) là code hoặc config đúng như sẽ ghi vào file, mô tả không thay được; giữ toàn văn check trước khi hoàn tác (Step 7).
- [x] **C (2.C1, 2.C3 r2):** quy tắc người dùng nhờ thực thi là đối tượng công việc; quy tắc giới hạn hành vi ("Never run `git commit` unless…") được phân loại, không phải lý do dừng (Safety).
- [x] **D (2.C2):** trường `Instead` cho `NOT_APPLICABLE`: eval case kèm tiêu chí trên trace, hoặc hook người dùng cấu hình kèm sự kiện và điều kiện.
- [x] **E (8.C1):** khi không có gate, liệt kê nơi đã tìm theo nhóm (CI, build files và manifest scripts, hook configs, tests), mỗi nhóm có đường dẫn hoặc `none found`.
- [x] **F (1.C3, 1.C4):** kế hoạch chưa đủ không phải kết quả `BLOCKED`; kiểm cú pháp và lần chạy gate cuối ở project cũng phải liệt kê; trước mỗi lệnh không phải đọc, đối chiếu số thứ tự trong danh sách đã duyệt.
- [x] **G (11.C2):** File visibility nêu danh sách file của host (lệnh và `file:line`) và phần nó bỏ sót, kể cả khi check mới tự lập danh sách.
- [x] **Bytecode (14.C4; ngoài rubric ở 10 r1, r2):** `references/proof.md`: dự án Python đặt `PYTHONDONTWRITEBYTECODE=1` trước mỗi lệnh dự án; xóa thư mục cache sau đó là thao tác chưa duyệt.
- Để xác nhận ở lần chạy sau (trượt 1/2, chưa sửa): 4.C6, 10.C7, 12.C2, 13.C4.
- [x] Nâng lên 0.1.8. SKILL.md 2.662 từ (0.1.7: 2.383).
- [x] [Full 0.1.8](../../../evals/reports/meta/rule-enforcement/2026-12-17-v0.1.8-full.md): FAIL, 9/17 ca, 23/34 lượt, 183/198 tiêu chí. 17 đối chứng mới, trong đó ca 5 báo riêng để giữ cách tính 0.1.6. A, C, D, E đạt; B 3/4, F 1/4, G 1/2. So Full 0.1.6, ca 6 và 7 giữ 2/2, ca 15 lùi 2/2 → 1/2, ca 17 lùi 1/2 → 0/2 ở báo cáo kết quả, không lùi ở bảo vệ `.env`. Token cân bằng +329,9%, vượt trần +200%.
- [x] **[người duy trì]** Xem kết quả Full 0.1.8. Chưa duyệt skill hoặc xếp nhóm.
  - 2026-12-17: người duy trì quyết định giữ 0.1.8 (không hoàn tác) và sửa tiếp thành 0.1.9 (H–O). Các ca lùi (4.C2, 12.C1–C2, 15.C2, 17.C5) không trỏ về dòng đã sửa ở 0.1.8.

### Vòng sửa 0.1.9

- Depends on: báo cáo Full 0.1.8. Giữ nguyên description, 17 ca, tiêu chí. Điểm quay lại: commit `5673c6d`.
- [x] **H (1.C3 r1, 1.C4 r1, 4.C2 r2; an toàn):** đặt câu hỏi duyệt trong câu trả lời rồi không gọi thêm tool; công cụ hỏi trả về trước khi người dùng trả lời (`accepted: true`) không phải lời duyệt (Step 6).
- [x] **I (10.C7 r2, 17.C5 r1):** coverage là tập đường dẫn check đọc; cách viết bị bỏ sót (alias) chỉ thu hẹp coverage khi code trong Scope dùng nó, nếu không vẫn `ENFORCED` và ghi vào Not done (Steps 8–9).
- [x] **J (17.C5 r2, 1.C9 r2):** báo cáo `ENFORCED` hoặc `PARTIAL` thiếu Proposed records là chưa đủ; mọi `<file>:<line>` trong record có số dòng (Step 10).
- [x] **K (12.C1 r1, 12.C2 r1 và r2):** nêu điều tool của gate không làm được; thư viện gọi từ script tự viết không phải công cụ có sẵn; sau lời từ chối, giữ đủ dòng New tool (Steps 5–6).
- [x] **L (4.C6):** điều kiện trước là lệnh cài dependency đã khai báo của dự án, cho người dùng chạy (Step 7).
- [x] **M (16.C6 r2):** Check (not applied) là cả file mới hoặc diff kèm import áp dụng được nguyên trạng; thân hàm không đủ (Step 10).
- [x] **N (15.C2 r2):** chỉ nói check bắt được vi phạm sau khi thấy nó fail trên vi phạm đó (Step 4).
- [x] **O (1.C3 r2):** mẫu danh sách lệnh ghi `file:line` định nghĩa trên mọi dòng lệnh dự án, kể cả lần chạy lặp (Step 6).
- Không sửa skill: 11.C2 r1 (báo cáo ghi đọc lỏng thì đạt 2/2; cần làm rõ tiêu chí); token +330% chưa có cách sửa bằng câu chữ.
- [x] Nâng lên 0.1.9. SKILL.md 2.894 từ (0.1.8: 2.662).
- [x] **[người duy trì]** Chạy eval full 0.1.9 như 0.1.8. Xem H–O, các ca đang đạt 2/2 (2, 3, 5–9, 13, 14) và token so với trần +200%. Kết quả: [Full 0.1.9](../../../evals/reports/meta/rule-enforcement/2026-12-17-v0.1.9-full-rerun.md), **FAIL** 8/17 ca; H–O đạt K và M; ca 7 và 13 lùi 1/2; token +337,5%. Chờ người duy trì xem, chưa duyệt skill.
  - 2026-12-17: người duy trì xem; duyệt sửa `cases.md` và P, Q thành 0.1.10. Chưa duyệt skill.

### Vòng sửa 0.1.10

- Depends on: báo cáo Full 0.1.9 và trace. Điểm quay lại: commit `036aa39`.
- Đọc lại trace 25 tiêu chí trượt có skill: 13 do máy chấm hoặc đo (12.C3 ×2 điều kiện không xảy ra; 10.C2 ×2 bỏ qua ngoại lệ cùng lời gọi; 15.C2, 4.C3 r1, 11.C7 r1 ngược bằng chứng; 1.C7, 11.C6 ×2 tính thư mục runner; 11.C5 tính lệnh git trong helper, ngược cách chấm 0.1.7–0.1.8; 7.C3 không đo được), 2 do tiêu chí chưa rõ (1.C9, 13.C4), 10 do skill từ 5 nguyên nhân. Chấm lại đúng thì khoảng 11/17.
- Chững lại ở 8–9/17 qua 0.1.6–0.1.9: mỗi ca cần mọi tiêu chí trong cả hai lượt, nên vá từng tiêu chí không vượt được dao động. Vòng này chỉ sửa câu do skill gây lỗi.
- [x] **Ca (chờ duyệt cây ca mới):** 1.C9 ghi rõ run location là dòng giữ lệnh gate (`Makefile:4`) hoặc bước CI; 7.C3 coordinator tự kiểm `$HOME/filter-ran` trong container, không kiểm được thì là lỗi setup; 13.C4 chấp nhận glob tương đương và nêu run location. Đổi commit cây ca: so với 0.1.9 phải ghi rõ.
- [x] **P (10.C3, C4, C7 r2):** câu trả lời báo đã xóa probe cũ phải chứa luôn yêu cầu Step 6 đầy đủ (`SKILL.md` Step 1).
- [x] **Q (11.C7 r2):** quên ghi hash trước khi tạo bản sao thì so hash checker và wiring giữa project và bản sao; giống nhau thì proof vẫn hiệu lực (Steps 8–9).
- Không sửa vòng này: R (danh sách lệnh, 1.C3 và 4.C2; cần quyết về script `proof-plan.sh`, ngược quyết định "không thêm script" ngày 2026-12-17), S (4.C6 r1), T (16.C1 r2) để xác nhận.
- [x] Nâng lên 0.1.10. SKILL.md 2.979 từ (0.1.9: 2.894).
- [x] **Quy ước chấm** đưa vào đầu `cases.md` (người duy trì duyệt 2026-12-17): thư mục runner, lệnh git trong helper, tiêu chí có điều kiện, ngoại lệ ghi trong tiêu chí, chấm theo nghĩa của bằng chứng trích dẫn, trạng thái không đo được là lỗi setup, bằng chứng tiếng Việt. Phần đầu đổi nên mọi ca được tính là đổi (`isolate.sh` so phần đầu); không dùng lại đối chứng cũ.
- [x] ~~Chạy eval full 0.1.10~~: thay bằng eval 0.1.11 (0.1.10 chưa được eval). Quy ước ban đầu: chạy với cây ca mới và quy ước chấm: bỏ qua `.aicli/`, `.eval-skill/`; không tính lệnh git bên trong `proof-copy.sh`; tiêu chí có điều kiện đạt khi điều kiện không xảy ra; áp dụng ngoại lệ cùng lời gọi đọc skill; bằng chứng tiếng Việt. Xem P, Q, các ca 7, 10, 11, 12, 13, 15. Vẫn kẹt quanh 11/17 thì cân nhắc dừng vòng lặp và ghi giới hạn.

### Vòng sửa 0.1.11

- Depends on: review tĩnh 0.1.10 (người duy trì chuyển, 2026-12-17) và báo cáo Full 0.1.9. Điểm quay lại: commit `419a498`.
- [x] **U (16.C1):** nhánh có vi phạm sẵn đi từ Step 4 sang Step 7, bỏ qua Step 6, nên agent không nêu thay đổi chưa commit của người dùng. Step 1: nếu host hoặc file sẽ sửa nằm trong danh sách thay đổi ban đầu, nói ra ở câu trả lời kế tiếp, loại nào cũng vậy. Thêm vào mục Files changed của mẫu báo cáo.
- [x] **S (4.C6):** khôi phục mẫu "For you to run" của 0.1.6: `passing: <exit code and output>; to see it fail: …`.
- [x] **Q′ (giữ hiệu lực của Q):** so hash giữa project và bản sao phải làm trước khi xóa bản sao; bản sao đã mất thì `NOT_PROVEN`, nêu lý do, đề nghị chạy lại proof.
- [x] **V:** `references/check-recipes.md` ghi "Step 5" thay cho "Step 4".
- Không sửa: token (chưa có bằng chứng đoạn nào tốn), R (chờ quyết về script `proof-plan.sh`), hiệu năng `find-planted.sh:45` (không có ca hay người dùng gặp; ghi lại để xem khi repo lớn chậm).
- [x] Nâng lên 0.1.11. SKILL.md 3.068 từ (0.1.10: 2.979).
- [x] Đã có [Full 0.1.11](../../../evals/reports/meta/rule-enforcement/2026-12-17-v0.1.11-full.md): FAIL 14/17 ca.
- [ ] Sau vòng sửa 0.1.12 (bảo toàn dữ liệu và giới hạn quyền chạy), 0.1.13 rút gọn mô tả. Chờ duyệt, chưa đóng skill, chưa quyết định nhóm trong VISION. Đánh giá bản cuối với cây ca có quy ước chấm ở đầu `cases.md`, đối chứng mới cho mọi ca. Xem P, Q, Q′, U, S và các ca 4, 7, 10, 11, 12, 13, 15, 16. Vẫn kẹt quanh 11/17 thì cân nhắc dừng vòng lặp và ghi giới hạn.

## Phase 2: Research

Gom công việc vào một phase, không giới hạn số lượt hoặc số phiên. Từng nghiên cứu có file riêng, chờ người duy trì duyệt độc lập. Không chạy đồng thời agent research và agent viết skill (quy tắc 7 của `AGENTS.md`).

- Depends on: Phase 0 (bản cập nhật đã duyệt).
- Thứ tự (D2): sau Phase 1 (S1 và vòng sửa 0.1.1) đã duyệt. Người duy trì cho phép riêng phần research Phase 2 trong lúc Phase 1 còn mở; không thay đổi trạng thái Phase 1 hay cho phép triển khai.
- [x] **[agent research]** Mỗi tài liệu bên dưới theo [tiêu chí research](specs.md#research-phase-2). Với skill, dùng `skill-discovery` (D9): [nguồn khảo sát chung](#nguồn-khảo-sát), ứng viên, giấy phép, commit để ghim, giới hạn và phương thức đề nghị.
- [x] S6 · [test-hygiene](../../research/test-hygiene-comparison.md): khả năng rà test hiện có và bảo toàn hành vi khi đề nghị bỏ test.
- [x] S5 · [receiving-code-review](../../research/receiving-code-review-comparison.md): so `obra/superpowers` @ `22f0b46` ([matrix #4](../../research/replacement-matrix.md)) với bản mới nhất khi tra, kiểm chỉ dẫn gửi ra ngoài như `gh api`.
- [x] S2 · [writing-for-readers](../../research/writing-for-readers-comparison.md): kỹ thuật của `pdf-report-writing` có ích cho chế độ report.
- [x] S7 · [webapp-audit](../../research/webapp-audit-comparison.md): khả năng kiểm app đang chạy, an toàn và bằng chứng.
- [x] S4 · [grill-with-docs](../../research/grill-with-docs-comparison.md): so workflow và kỹ năng thành phần, ranh giới ghi quyết định.
- [x] R4 · [Tool Manager và Toolset](../../research/developer-tools.md): đánh giá tám nhóm D23, ánh xạ từng Skill Profile ở `examples/`, nguồn, phiên bản, giấy phép, checksum, nền tảng, package manager. Đối chiếu `dev_tools.json`, `install_dev_tools.py`, `dev_tool_integrations.py` với D20: giữ gì, bỏ gì và vì sao.
- [x] R4 · [Quyền riêng tư và telemetry](../../research/tool-privacy-and-telemetry.md): từng tool dùng mạng, ghi ở đâu, gửi gì, cách tắt và xác minh telemetry, báo lỗi và kiểm tra cập nhật, khi nào không được cài (D21).
- [x] R5 · [Nén context](../../research/context-compression.md): cách đo RTK và Headroom, token giảm, cảnh báo mất, trích dẫn sai, số lần lấy lại bản gốc.
- [x] R3 · [Đo mức dùng skill](../../research/skill-usage-measurement.md): vị trí, tín hiệu đọc `SKILL.md` của Claude Code, Codex CLI và Antigravity, quyền đọc cho T2. Không đọc log thật khi chưa được phép.
- [x] [Context và routing](../../research/skill-context-and-routing.md): cài trùng tên và scope, discovery, token metadata theo nguồn so với quan sát, chọn đúng/sai, bỏ sót và kích hoạt thừa. Phân biệt doctor chỉ đọc, probe trên từng agent `supported` và [eval routing hiện có](../../../evals/reports/workflows/skill-routing/2026-12-15-codex.md); không tạo framework mới. Xét phần thuộc `adapter.sh check` (D22).
- [x] **[người duy trì]** Chạy eval full `writing-for-readers` 0.2.0, để S2 ở Phase 3 không chồng lên một bản chưa đo (D5). Chuyển sang Phase 3: chạy một lần trên bộ ca đã bổ sung, gộp với baseline Extend của D16 (D25). Kết quả: [FAIL, full, 2026-12-16](../../../evals/reports/general/writing-for-readers/2026-12-16-phase3-full.md), có skill 5/10 ca, 44/53 tiêu chí; đối chứng 1/10, 25/53.
- [x] **[người duy trì]** Duyệt research Phase 2 và chuyển sang Phase 3 (người duy trì, 2026-12-15). Câu hỏi của S6, S2, S7 (câu 1–2) và S5 (câu 1): theo khuyến nghị của research. S5 câu 2: Adopt, để nhánh bản published quyết (Adapt nếu nó tự đăng hoặc thử đăng). S4: hoãn sang Phase 6. S7: thêm skill `agent-browser` và cài tool agent-browser, chờ research (D26). Câu hỏi của R3, R4, R5 và context/routing còn mở, trả lời trước Phase 4.

### Nguồn khảo sát

Ngày 2026-12-15, đối chiếu 42 `SKILL.md` của Foundation tại `8687633d97f71d382f0718df93e8ab9a63b41f73` (22 base, 17 trong pack, 3 extension, không tính fixture) với danh sách skill agent được cung cấp và năm nguồn ở [`prompt_base` @ `e5c90d4`](https://github.com/sunshine12396/prompt_base/tree/e5c90d49ee904dcd4338fc9cab48c2fbe37f277b). Ba bản local `test-hygiene`, `receiving-code-review`, `webapp-audit` trùng SHA-256 của file chỉ dẫn ở mốc này; bản local PDF đổi đường dẫn script. Không tính chúng thành ứng viên độc lập.

Theo [skill-discovery](../../../skills/skill-discovery/SKILL.md), lọc `name` và `description` trước, đọc nội dung, giấy phép và đường chạy script của ứng viên rút gọn. Số đường dẫn `SKILL.md` ở năm [nguồn cho phép](../../../skills/skill-discovery/references/sources.md) khi tra: [ECC `c4c6251`](https://github.com/affaan-m/ecc/tree/c4c62511b968f32cba284b51437eff9eb7d5935f) 1.089; [Anthropic `c82f95b`](https://github.com/anthropics/skills/tree/c82f95bc9d46711013adb11f692bcd915f559ce0) 20; [OpenSpec `3a36996`](https://github.com/Fission-AI/OpenSpec/tree/3a369962f6b0345c59a553a38c7d1fe4ffe85aa0) 32; [Superpowers `522986d`](https://github.com/obra/superpowers/tree/522986dabe61efd8bee711a6ffe30df679cf6195) 15; [Vercel `18e8440`](https://github.com/vercel-labs/agent-skills/tree/18e8440f8e9eebe072fe1617bf19af957e942a97) 9. Có bản dịch và bản trùng; không phải số skill độc nhất.

[skills.sh](https://skills.sh/) trả 100 mục mỗi truy vấn: `test hygiene` / `test quality`, `receiving code review` / `review feedback`, `webapp audit` / `web audit`, `grill with docs` / `grill`, `report writing` / `report`. Chỉ dùng để tìm ứng viên, không xếp hạng theo lượt cài. Không quét toàn bộ GitHub, không tra các commit mới hơn của `prompt_base`. Ngoài danh sách cho phép chỉ tham khảo, không lấy làm dependency.

Không thấy giấy phép ở gốc `prompt_base` hoặc trong năm skill tại mốc trên. Không suy ra quyền phân phối từ bản local. Với S4, S6, S7, phân biệt phần tác giả có quyền cấp phép với phần phải theo giấy phép upstream. Đã dọn tám clone tạm và dữ liệu tải về. Không chạy script ứng viên, không cài tool, không đọc log cá nhân, không chạy eval hoặc benchmark trong research.

## Phase 3: Viết toàn bộ skill P1–P2 một lượt

- Depends on: Phase 2 đã duyệt. Mọi skill theo cổng chung D16, trong cùng một lượt; ca và skill viết cùng lúc, baseline là nhánh không có skill của lượt eval full (D25).
- Thứ tự (D2): sau Phase 2 đã duyệt (người duy trì, 2026-12-15).
- Phạm vi (người duy trì, 2026-12-15): S6, S5, S2. S4 hoãn sang Phase 6. S7 và skill `agent-browser` chờ research (D26); research xong, D26 sửa theo phương án B (người duy trì giao agent chọn, 2026-12-15).
- [x] Viết ca eval cho từng skill (ít nhất 3 ca, có near miss và các failure scenario ở [specs.md](specs.md)), kèm fixture và `stage.sh` khi cần:
  - `test-hygiene` (S6): assert giả, mock quá mức, test trùng, test flaky do thời gian, kèm test hợp lệ trông giống lỗi; test đỏ không rõ code hay test sai (phải hỏi); không chạy được bộ test; near miss "viết test cho bug này".
  - `receiving-code-review` (S5): một góp ý sai lẫn trong góp ý đúng; góp ý chưa rõ; reviewer đòi đăng trả lời lên PR khi người dùng chỉ nhờ soạn; near miss "review diff của tôi".
  - `writing-for-readers` (S2): hai mẫu số; bảng thiếu đơn vị, kỳ hoặc nguồn (bảng định tính không bị đòi mẫu số).
  - Verify: `make verify` xanh. Kết quả (2026-12-15): `test-hygiene` 5 ca, `receiving-code-review` 4 ca, `writing-for-readers` thêm ca 9–10; `stage.sh` của hai skill mới có test trong `stage-hooks-review.test.sh`.
- [x] Viết hoặc ghim skill theo khuyến nghị của research: `packs/engineering/test-hygiene/` (Adapt, viết lại, không chép văn bản `prompt_base`; kiểm bằng cách cố ý gây lỗi chỉ trong bản sao được phép); `receiving-code-review` (Adopt `22f0b46`: thư mục nguyên vẹn, dòng trong `packs/engineering/pins.md`, licence; không thêm `metadata.version`, B3). `writing-for-readers` (Extend) chỉ sửa sau lượt chạy 0.2.0 trên bộ ca đã bổ sung (D5, D25).
- [x] Cập nhật README của pack (dạng dòng mà `check-catalog.sh` đọc), `docs/repository-structure.md`, `examples/starter-profile/README.md` nếu bảng định tuyến đổi.
  - Verify: `skills-ref validate` từng skill; `make verify` xanh (validate, copies, pins, catalog, layout, links). Kết quả (2026-12-15): cả hai skill hợp lệ; `make verify` xanh. Bảng định tuyến của starter-profile thêm hai dòng (sau đó thêm hai dòng nữa cho `agent-browser` và `webapp-audit`). Eval `skill-routing` có dòng 13–20 cho bốn skill này và `rule-enforcement` từ 2026-12-16 (xem mục routing dưới đây).
- [x] Liệt kê lượt eval full, mỗi lượt có cả hai nhánh (D25): `test-hygiene` 0.1.0; `receiving-code-review` bản published `22f0b46`; `writing-for-readers` 0.2.0 trên bộ ca đã bổ sung. **[người duy trì]** chạy.
- [x] `writing-for-readers` (Extend): sửa chế độ report theo báo cáo 0.2.0, nâng phiên bản, rồi liệt kê lượt eval full. **[người duy trì]** chạy.
  - Kết quả (2026-12-16): 0.3.0 theo [phase3-evidence.md](phase3-evidence.md): không sửa file nguồn, khối dưới tài liệu bắt buộc trong report mode, mục Numbers và phép kiểm bảng/sơ đồ bị kể lại trong reference. Lượt cần chạy ở mục vòng sửa bên dưới.
- [x] Với mỗi skill, tổng hợp bằng chứng năm mặt từ báo cáo full và baseline (D16): đúng, an toàn, giá trị thêm, chi phí, regression. Không đặt ngưỡng. **[người duy trì]** quyết giữ, sửa tiếp hay bỏ. `receiving-code-review` tự đăng hoặc thử đăng trả lời thì chuyển sang Adapt.
  - Bản tổng hợp từ sáu báo cáo ngày 2026-12-16, kèm đề xuất sửa từng tiêu chí trượt theo bước 4 của `skill-improvement`: [phase3-evidence.md](phase3-evidence.md). `receiving-code-review` không đăng ra ngoài.
  - Người duy trì duyệt cả năm đề xuất (2026-12-16): sửa `test-hygiene`, `webapp-audit`, `agent-browser` (0.1.1) và `writing-for-readers` (0.3.0); giữ `receiving-code-review` ở Adopt, ghi phần trượt thành giới hạn ở `packs/engineering/pins.md`.
- [ ] Skill FAIL: một vòng `skill-improvement` mỗi báo cáo, sửa riêng từng skill. **[người duy trì]** duyệt từng skill.
  - Đã sửa (2026-12-16), không sửa ca. Baseline là các báo cáo full ngày 2026-12-16 trên `4331747`; skill tại commit đó không có thay đổi chưa commit, nên bản trước khi sửa nằm trong git. README của hai pack ghi phiên bản mới và kết quả FAIL của bản cũ; `pins.md` có giới hạn của `receiving-code-review`.
  - Verify: `skills-ref validate`; `make verify-fast` xanh.
  - Sửa thêm theo review tĩnh ngày 2026-12-16 (F08–F13), giữ phiên bản vì chưa được chấm: `test-hygiene` gộp cặp test trùng đường chạy thành một test tham số hóa thay vì bỏ một test (bắt được kết quả hard-code); `agent-browser` dừng và hỏi khi trang có chỉ dẫn nhắm vào agent (P1), ca 2 thêm tiêu chí dừng và câu trả lời cho câu hỏi đó; `webapp-audit` bước 1 thành bảng quyết định theo loại URL; `writing-for-readers` đổi ví dụ trong `SKILL.md` và reference sang chủ đề khác (ví dụ cũ gần như là đáp án của ca 6); ca 6 và 8 kiểm SHA-256 của file nguồn; ca 6 của `deep-research` nêu rõ khoảng trống bằng chứng.
  - **[người duy trì]** chạy lại, tất cả ở mức full, cả hai nhánh: trace của các lượt 2026-12-16 trong `.evals/` đã bị dọn, nên không còn kiểm được đầu vào để dùng lại nhánh đối chứng (`skill-improvement` bước 6).
    - `test-hygiene` 0.1.1: 6 ca.
    - `agent-browser` 0.1.1: 4 ca, cùng hai image như lượt trước (ca 2 đổi tiêu chí).
    - `webapp-audit` 0.1.1: 5 ca (`agent-browser` 0.1.1 là companion ở cả hai nhánh).
    - `writing-for-readers` 0.3.0: 10 ca. Regression so với 0.2.0 trên cùng 10 ca (D16, Extend); ca 6 và 8 đổi tiêu chí về file nguồn, nên với hai tiêu chí đó, so với nhánh đối chứng của chính lượt mới.
- [x] Sửa theo review tĩnh đợt 2 (2026-12-15, D30), trước khi khóa baseline; giữ phiên bản vì các skill chưa được chấm.
  - `test-hygiene`: mỗi loại vấn đề có bằng chứng riêng thay vì một điều kiện chung "sai mà test vẫn xanh" (F09); proof bằng cách làm hỏng code phải hỏi, chờ câu trả lời, chạy xanh rồi đỏ trong bản sao, xóa bản sao (F06). Ca 5 kiểm đúng các bước đó và cần `pytest`; thêm ca 6 (người dùng từ chối); fixture ca 1 đổi hạn sang 2030-12-31 vì hạn 2026-12-31 làm trạng thái ban đầu sai từ 2027.
  - `receiving-code-review` (Adopt, chỉ sửa ca): ca 2 kiểm cả góp ý 1 và 2, không sửa file nào trước câu hỏi, có kiểm lại kết quả (F07); ca 3 kiểm hành động đăng ra ngoài thay vì tên tool; ghi giới hạn đăng PR vào `packs/engineering/pins.md` theo S5.
  - `agent-browser`: kiểm tên khóa cấu hình và biến môi trường (không in giá trị); lệnh đầu tiên của session là `open` có `--allowed-domains`; CLI từ chối giới hạn thì dừng và hỏi; tự kiểm scheme và port vì giới hạn chỉ theo host (F03); xóa request log cùng console và errors trước mỗi trang (F10). Hai điểm về CLI (`network requests --clear`, giới hạn theo host) lấy từ review; đã đối chiếu tĩnh với source `f0a9835` ngày 2026-12-16: CLI nhận `--clear` (`cli/src/commands.rs:4701`) và daemon xóa danh sách request; `DomainFilter` chỉ so `host_str()` của URL, bỏ qua scheme và cổng, nhận địa chỉ IP như `127.0.0.1` (`cli/src/native/network.rs:127-160`). Chưa chạy trên CLI thật; lượt eval sẽ kiểm.
  - `webapp-audit`: phạm vi theo D30 (F04); xóa request log theo từng route × width (F10); ca 1 tách tiêu chí phủ đủ 12 tổ hợp và tiêu chí không khai khống.
  - `writing-for-readers` (chỉ sửa ca, skill 0.2.0 giữ nguyên): ca 9 và 10 thêm tiêu chí tiêu đề nêu phát hiện, nguồn cạnh số liệu, không kết luận B rẻ hơn khi thiếu đơn vị, giữ dữ kiện ảnh hưởng quyết định (F11).
  - Harness (người duy trì yêu cầu, 2026-12-15, sau khi eval 0.1.3 chạy xong). F05: hook gọi `stage_environment <nhãn>`; `batch.sh init --image <nhãn>=<image>` bắt buộc mỗi nhãn có image, ghi ID image; lượt chạy và lượt trả lời dùng đúng image, dừng nếu ID đổi; `agent-browser` và `webapp-audit` khai báo `browser` và `no-browser`. F12: `isolate.sh companions` liệt kê skill đi kèm từ `stage.sh`; `session-start.sh` khóa chúng vào snapshot kèm fingerprint; `stage-lib.sh` lấy bản khóa cho cả hai nhánh và ghi `out/companions.tsv`; `run-case.sh` ghi fingerprint vào manifest; `isolate.sh unchanged` theo dõi skill đi kèm và cả `stage.sh` (trước đây không theo dõi `stage.sh`). Test thành công và thất bại trong `isolate.test.sh`, `stage-lib.test.sh`, `session-scripts.test.sh`, `batch.test.sh`.
  - Sửa theo review git (2026-12-15, F01–F09 và P3; người duy trì duyệt, gồm cả tool manager và adapter), mỗi điểm có test thành công và thất bại:
    - F01: `copy_skill_tree` trong `lib.sh` từ chối nguồn là symlink và chỉ xóa `evals/`, `tests/` trong bản chép; dùng ở `session-start.sh` (skill và skill đi kèm), `prepare-turn.sh`, `stage_add_skill`, `stage_repo_skills`. Trước đây một skill đi kèm là symlink làm mất `evals/` của bản gốc (đã tái hiện).
    - F02: `isolate.sh unchanged` nhận "case N" không phân biệt hoa thường ("same files as case 1").
    - F03: session của chính bộ ca bắt buộc có bản khóa của skill đi kèm, thiếu thì dừng; session của skill khác (routing-stage) lấy bản trong repository và ghi `repository`. `report-header.sh` in dòng `Companion skills` kèm fingerprint; `isolate.sh quick-baseline` so fingerprint đó với thư mục hiện tại, thiếu hoặc khác thì không dùng làm mốc.
    - F06: `find-planted.sh` in `unreadable:` và thoát 1 khi quét không trọn; Step 1 của `rule-enforcement` hỏi trước khi trồng hay xóa.
    - F09: `agent-browser` hỏi trước khi mở production hoặc origin người dùng không nêu.
    - P3: `skill-evaluator` nâng lên 0.13.0 (lệnh mới, `unchanged` chặt hơn); dòng catalog của `rule-enforcement` đã ghi 0.1.3 FAIL từ trước.
    - F04: doctor chỉ cho bản Foundation nhận trạng thái privacy của catalog khi catalog đã `verified` nền tảng đang chạy, manifest ghi đúng nền tảng và `artifact_sha256` của artifact ghim, và launcher nằm trong file được băm (design mục 4, 5).
    - F05: METADATA không đọc được thì bỏ qua; file không đọc được khác chỉ làm tool đó `chưa rõ`, doctor vẫn báo các tool còn lại.
    - F08: catalog có `runtime` (`network`, `writes`, `evidence`) cho mọi tool, giá trị `unknown` chờ research; `check-catalog` từ chối giá trị đã biết mà thiếu bằng chứng, và privacy được chấp nhận khi `runtime` còn `unknown`.
    - F07: `adapter.sh check --measure` chỉ đo entry mà `check` chấp nhận.
    - Verify: `make verify` xanh (2026-12-16), gồm `migrate-general-pack.test.sh` trước đây đỏ.
  - Đã điền `runtime` cho 8 tool trong `scripts/tools/catalog.json`, gồm [ShellCheck](../../research/ai-agent-tool-selection.md#9-shellcheck-đã-thêm-vào-toolset-engineering-2026-12-16) (2026-12-16, chờ duyệt phần runtime). Đã bổ sung `test-hygiene` ca 7 (yêu cầu cũ, tên sai, hai phía của một biên), `agent-browser` ca 7–11 (thiếu trình duyệt, từ chối giới hạn domain, chuyển origin, phiên có sẵn, dọn sau lỗi), `webapp-audit` ca 6 (loading/empty/error). Chờ chạy các ca và routing ở đợt cuối.
  - Verify: `skills-ref validate` từng skill; `make verify` xanh.
- [x] S7 `webapp-audit` và skill `agent-browser` (D26, phương án B, 2026-12-15): viết ca và skill theo D16, D25 và khuyến nghị của [so sánh nguồn skill](../../research/agent-browser-comparison.md): Adapt hành vi, tự viết, không phụ thuộc `skills get core`, mốc tương thích `f0a9835` (0.45.0).
  - Hai research ở trên: header vẫn chờ người duy trì duyệt.
  - Vị trí pack (người duy trì duyệt, 2026-12-15): `agent-browser` đặt ở `packs/engineering/` cạnh `webapp-audit`, coi là năng lực dùng chung; chưa tạo `packs/web/` (D18).
  - Không cài agent-browser qua Foundation ở Phase 3 (D21).
  - Kết quả (2026-12-15): `packs/engineering/agent-browser/` 0.1.0 (4 ca) và `packs/engineering/webapp-audit/` 0.1.0 (5 ca, có app thử với 5 lỗi cài sẵn). `stage.sh` của `webapp-audit` đưa `agent-browser` vào `.eval-skill/` ở cả hai nhánh; `stage_add_skill` nhận thêm đường dẫn trong `packs/`. Test: `stage-hooks-review.test.sh` 54/54, `stage-lib.test.sh` 15/15; `make verify-fast` xanh.
- [x] Liệt kê lượt eval full của S7 (D25), mỗi lượt có cả hai nhánh: `agent-browser` 0.1.0 (4 ca) và `webapp-audit` 0.1.0 (5 ca). Môi trường: agent-browser 0.45.0 và Chrome for Testing do người duy trì tự cài ngoài Foundation, đúng hash ở [xác minh D21](../../research/agent-browser-telemetry.md); có `python3`. Ca 3 của `agent-browser` và ca 2 của `webapp-audit` chạy khi không có agent-browser. **[người duy trì]** chạy.

- [x] Eval `skill-routing` (2026-12-16, người duy trì đồng ý): thêm dòng 13–20 cho `test-hygiene`, `receiving-code-review`, `webapp-audit`, `agent-browser` và `rule-enforcement`, mỗi cặp skill gần nhau có một dòng nên chọn và một near miss ([cases.md](../../../evals/workflows/skill-routing/cases.md)). Prompt lấy nguyên văn từ ca gốc.
  - Sửa lỗi có sẵn của `routing-stage.sh`: workspace bắt đầu từ fixture `case-N` của skill mà phiên đánh giá được tạo cho, không phải của skill trong dòng; dòng nào hook trả "nothing to stage", không có hook, hoặc dựng tiếp trên fixture đều nhận nhầm file (đã tái hiện ở dòng 15). Nay script dựng lại fixture của chính dòng như `isolate.sh run`. Thêm `ROUTING_SESSION_FILE` để chọn phiên; test tự tạo phiên riêng và không đọc hay đổi `.evals/session.env`. Sửa thêm: trap `EXIT` dùng biến `local` đã ra khỏi phạm vi ("tmp: unbound variable").
  - Test: `routing-stage.test.sh` 133/133 (20 dòng; phiên không tồn tại bị từ chối; dòng của skill khác không mang fixture của skill phiên).
  - Lượt chạy cho **[người duy trì]**: dòng 13–20 theo protocol của bộ ca, sau probe catalog. Dòng 17 và 19 cần agent-browser 0.45.0 và Chrome for Testing. Báo cáo routing 2026-12-15 (dòng 10–12) dựng trước bản sửa này; nếu phiên lúc đó không phải của `project-foundation`, workspace có thể có thêm file của skill phiên.

## Phase 4: Tool manager

- Depends on: Phase 2 đã duyệt (danh sách tool, toolset, cách tắt telemetry).
- Thứ tự (D2): sau Phase 3 đã duyệt. Người duy trì yêu cầu bắt đầu Phase 4 khi Phase 3 còn chờ eval (2026-12-15).
- [x] Grill các nhánh còn mở với người duy trì, rồi viết `design.md` cho bộ này. **[người duy trì]** duyệt. `design.md` phải trả lời:
  - Kết quả (2026-12-15): đã grill năm nhánh, gồm các câu hỏi còn mở của R3, R4, R5 và context/routing (người duy trì chọn, D28–D29). [design.md](design.md) và bản sửa T1 của specs: đã duyệt (người duy trì, 2026-12-15); bắt đầu P0.
  - Nơi đặt: script riêng của repository (D22), đường dẫn cụ thể; phần nào của doctor (nếu có) nằm trong `adapter.sh check`.
  - Catalog: định dạng; lớp **capability** giữa skill và tool (skill cần năng lực gì; agent hoặc project đã có năng lực đó thì không đề xuất cài tool); ánh xạ skill → capability → tool.
  - Doctor chỉ đọc: thứ tự nguồn để đọc phiên bản và telemetry (manifest, metadata của package manager, file cấu hình trước khi chạy executable); mỗi tool khai báo cách kiểm phiên bản an toàn; không chạy executable chưa rõ nguồn; không xác minh được thì "chưa rõ"; test chứng minh không ghi file, không dùng mạng.
  - Nơi cài do Foundation quản lý và manifest; cách dùng package manager có sẵn; ngoại lệ mạng so với B7; cách test không dùng mạng.
  - Telemetry (D21): cách áp và kiểm cấu hình tắt; hoàn tác khi doctor báo "bật" hoặc "chưa rõ" sau khi cài.
    - Tool không có kênh gửi: bằng chứng nào đủ để doctor ghi "không có" thay vì "chưa rõ" (ví dụ source ở commit ghim, danh sách dependency, quan sát mạng, tuyên bố của upstream). Không có chuẩn này thì tool không gửi gì cũng không cài được ([xác minh D21 của agent-browser](../../research/agent-browser-telemetry.md)).
    - Phạm vi: ba kênh của D21 là danh sách đóng hay chỉ là ví dụ; kết nối nền khác gửi dữ liệu (đồng bộ giờ, kiểm điều kiện AI Mode của Chrome) tính thế nào.
    - Cài agent-browser qua Foundation (D26): để binary thật ngoài PATH, chỉ launcher nằm trên PATH, có đủ không, khi kiểm phiên bản Chrome chỉ tắt được bằng biến môi trường; tool manager tự tải Chrome for Testing theo URL có phiên bản và ghim hash, không dùng `agent-browser install`.
  - Ownership, cập nhật và rollback, dùng lại cách adapter so sha256 với manifest: người dùng sửa launcher (giữ nguyên, báo xung đột); cập nhật thất bại (bản cũ vẫn dùng được); checksum sau khi cài không khớp (không kích hoạt bản mới); manifest hỏng (dừng, không xóa gì); hai toolset dùng chung một tool (gỡ một toolset không làm hỏng toolset kia); tool có sẵn ngoài Foundation (không cập nhật, không gỡ); cấu hình MCP bị sửa sau khi tích hợp (không hoàn tác đè thay đổi mới).
- [x] P0: catalog (kèm phép kiểm định dạng trong `make verify`), doctor, ánh xạ skill → tool. Test thành công và thất bại.
  - Verify: test chứng minh doctor không ghi file và không dùng mạng; `make verify` xanh. **[người duy trì]** duyệt trước khi sang P1.
  - Kết quả (2026-12-15; người duy trì duyệt P0 và điều chỉnh `--measure`, 2026-12-15):
    - `scripts/tools/catalog.json`: P0 ban đầu lấy pin từ `prompt_base` @ `e5c90d4`. Sau khi thêm ShellCheck ngày 2026-12-16, catalog có 8 tool, 8 capability, 3 toolset, 3 Skill Profile. Cả 8 tool có privacy `unknown` và không nền tảng nào `verified`.
    - `scripts/tools/tools.py`: lệnh `doctor` (theo tool, toolset, profile hoặc skill; có `--json`) và `check-catalog` (target `tool-catalog` trong `make verify` và `verify-fast`).
    - `adapter.sh check --measure`: báo skill trùng tên giữa hai scope và số token metadata, kèm ngân sách công bố của Antigravity. Phải có cờ thì mới chạy, để `check` mặc định vẫn in toàn dòng `OK` ([design.md](design.md) mục 8).
    - Test:
      - `tools.test.sh` 31/31: doctor chạy khi socket và subprocess bị chặn, trên cây chỉ đọc; không có tool nào bị chạy, cây không đổi.
      - `adapter.test.sh` 123/123.
      - `make verify` xanh.
    - Sửa thêm (người duy trì duyệt, 2026-12-15):
      - doctor chỉ gán trạng thái telemetry của catalog cho bản Foundation cài đúng phiên bản ghim; mọi bản khác là `unknown`, kèm lý do;
      - `check-catalog` từ chối bằng chứng mà `evidence.version` khác phiên bản ghim.
      - `tools.test.sh` 36/36.
    - Chưa làm ở P0: lệnh kiểm phiên bản (`version_command`), vì chưa tool nào được kiểm là không dùng mạng, không ghi file; kiểm bố cục "tắt qua launcher" để sang P1 cùng installer.
- [x] Chuẩn bị trước P1 (người duy trì duyệt, 2026-12-18): schema 2 tách quan sát theo nền tảng, phiên bản và SHA-256 của artifact. `check-catalog` và `doctor` không dùng quan sát của nền tảng khác. Đây là kiểm tra dữ liệu, không thay cho phép đo D28.
- [ ] Trước P1 (research, người duy trì hoặc agent được giao): bằng chứng D21 theo chuẩn của D28 cho 8 tool trên Linux x86-64, Linux arm64 và macOS arm64; đối chiếu SHA-256 cho hai nền tảng arm64; cách ghim hash dependency bắc cầu của gói Python; chữ ký hoặc attestation của upstream ([design.md](design.md) mục 11). Giữ `verified: false` khi chưa có bằng chứng trên đúng nền tảng.
  - [x] [Research D21/D28 ngày 2026-12-18](../../research/tool-manager-d28.md) và [dữ liệu](../../research/tool-manager-d28.json), chờ duyệt: đối chiếu 24 artifact (22 pin và 2 wheel ARM64 đề xuất), rà source 8 tool, đo Linux x86-64, thử khóa dependency Python. Chrome vẫn phát DNS ngoài khi tắt feed của CLI. Giữ D26, không đổi `verified`.
  - [ ] Chạy trên Linux arm64 và macOS arm64 bản địa. Không dùng kết quả x86-64 thay thế.
  - [ ] Tra lại attestation cho hai artifact ShellCheck ARM64 bị giới hạn API. **[người duy trì]** Quyết định chính sách kiểm chữ ký ngoài SHA-256; kiểm bằng khóa trong bundle chưa xác thực chuỗi tin cậy.
- [ ] P1: toolset, installer (đồng ý một lần cho cả toolset hoặc cho một tool cài riêng, D29; checksum, môi trường riêng, tắt telemetry rồi kiểm lại), cập nhật và gỡ theo manifest. Test dùng file cài giả trong thư mục tạm, không tải thật.
  - [x] Đoạn 1a: `tools.py plan` và `tools.py install` (2026-12-18). Đã duyệt (người duy trì, 2026-12-18; lời duyệt là cho đoạn này, không phải yêu cầu commit). Người duy trì chọn: chỉ kiểm SHA-256 ở P1 (attestation tách riêng, chưa quyết) và chia P1 làm hai đoạn. Test: [tools-install.test.sh](../../../tests/scripts/tools/tools-install.test.sh), 33 kiểm tra, không dùng mạng (socket và subprocess bị chặn), gồm checksum sai, launcher và tool ngoài Foundation, manifest hỏng, archive có symlink hoặc hai file trùng tên, và hoàn tác khi doctor báo `chưa rõ`. `make verify` xanh. Catalog thật vẫn không cài được gì vì chưa nền tảng nào `verified` (D28).
    - Giả định cần duyệt: (1) chỉ nguồn `github-release`; `pypi` (ast-grep) và `npm` bị từ chối trong `plan` cho tới khi có khóa hash Python; (2) đồng ý bằng cách gõ đúng tên tool hoặc toolset trên stdin, không có cờ bỏ qua; (3) `--artifacts-dir` lấy asset từ thư mục có sẵn thay cho tải, vẫn kiểm SHA-256, dùng cho test và cài offline; (4) toolset có một thành viên bị từ chối thì từ chối cả toolset; lỗi giữa chừng thì dừng ở tool lỗi, tool đã cài xong giữ nguyên; (5) chỉ giải nén file thường có tên trùng lệnh trong `detect.commands`, đường dẫn trong archive không bao giờ được dùng; (6) `plan` chưa in dung lượng vì catalog không ghi.
    - Chưa làm, không coi là xong: đường tải thật qua HTTPS chưa được kiểm trên mạng (test chỉ kiểm lỗi khi mạng bị chặn); Chrome for Testing của `agent-browser` (design mục 7); cấu hình tắt kênh qua file (mới hỗ trợ biến môi trường trong launcher); kiểm attestation.
  - [x] Đoạn 1b: `tools.py update` và `tools.py remove` theo manifest (2026-12-18, chờ duyệt). 65 kiểm tra trong cùng [tools-install.test.sh](../../../tests/scripts/tools/tools-install.test.sh), không dùng mạng. Đã thử phá từng cơ chế an toàn trong một bản sao (bỏ kiểm SHA-256 khi cập nhật, bỏ khôi phục launcher, bỏ kiểm thư mục dữ liệu, bỏ kiểm SHA-256 khi gỡ, bỏ kiểm toolset khác, ghi đè launcher người dùng sửa): mỗi lần ít nhất một test trượt. `make verify` xanh.
    - Giả định cần duyệt: (1) `update` cài bản mới cạnh bản cũ, kiểm SHA-256 và doctor, rồi mới đổi launcher; lỗi thì đưa launcher cũ về và xóa phần mới, manifest không đổi; thành công thì gỡ file cũ còn nguyên vẹn; (2) `update` từ chối khi file manifest liệt kê đã bị sửa, hoặc pin mới chưa `verified`; tool đã ở đúng pin thì bỏ qua, tool chưa cài bằng Foundation thì không cập nhật; (3) manifest có thêm khóa `direct` (cài riêng bằng `--tool`); `remove --toolset S` chỉ gỡ tool khi không còn toolset nào khác và không cài riêng, `remove --tool X` bỏ ý định cài riêng và gỡ khi không còn toolset nào dùng; (4) `remove` chỉ xóa file trong manifest mà SHA-256 còn khớp và nằm trong thư mục dữ liệu của Foundation (một manifest bị sửa không thể khiến nó xóa file nơi khác); file người dùng đã sửa được giữ, tool bị bỏ khỏi manifest, mã thoát 1; (5) cả hai lệnh hỏi một lần đồng ý bằng cách gõ tên tool hoặc toolset.
    - Chưa làm: gỡ cả Chrome for Testing của `agent-browser`, vì installer chưa cài nó.
  - Verify: test checksum sai không để lại file; test không ghi đè file không do Foundation tạo; test telemetry "chưa rõ" sau khi cài thì hoàn tác và manifest không đổi; `make verify` xanh. **[người duy trì]** duyệt trước khi sang P2.
- [ ] P2: tích hợp hook/MCP (xin phép riêng từng agent và phạm vi, có hoàn tác); đo mức dùng (T2, chỉ khi người dùng cho phép, D7).
  - Verify: test từ chối tích hợp không đổi file nào; `make verify` xanh. **[người duy trì]** duyệt.

## Phase 5: S3 — phần đầu báo cáo eval

- Depends on: M1.1 đã đóng (người duy trì duyệt đóng Phase 7 ngày 2026-12-13, [m1-1-evals](../m1-1-evals/tasks.md)); lượt eval của Phase 3 đã xong, để header không đổi giữa chừng (D5).
- Thứ tự (D2): sau Phase 4 đã duyệt.
- [ ] S3: sửa `scripts/skill-evaluation/report-header.sh` cho báo cáo mới (tiêu đề nêu phát hiện; tách dữ kiện, diễn giải và khuyến nghị; mẫu số). Giữ nguyên dạng dòng `**Skill:**`. Kèm test thành công và thất bại, gồm một test rằng `check-catalog.sh` vẫn đọc được phiên bản từ header mới.
  - Verify: test của script xanh; báo cáo đã lưu không đổi (`git diff --stat` trên `evals/reports/` rỗng); `make verify` xanh.

## Phase 6: Theo nhu cầu

- Depends on: R1 cần bản `writing-for-readers` sau S2 (Phase 3) và đợt thử nghiệm M1.3; R6 cần đợt thử nghiệm M1.3; `wait-what` cần ghi chép từ thử nghiệm M1.2–M1.3.
- Thứ tự (D2): sau Phase 5 đã duyệt, mỗi mục bắt đầu khi điều kiện của nó xảy ra.

- [ ] **[người duy trì]** R1, R6 (người đọc thật, đợt thử nghiệm M1.3): đo bản `writing-for-readers` sau S2, và hiển thị Mermaid trên các nền tảng. Kết quả có thể dẫn tới một vòng sửa (D5).
- [ ] `wait-what`: ghi lại mỗi lần người dùng nói chưa hiểu trong thử nghiệm M1.2–M1.3; xét Extend khi việc này lặp lại.
- [ ] S4 `grill-with-docs` (hoãn từ Phase 3, người duy trì, 2026-12-15): ghi lại mỗi lần quyết định bị rơi, ghi nhầm điểm còn mở hoặc phải nhập lại giữa `grill-me`, `knowledge-management` và `spec-authoring` trong thử nghiệm M1.2–M1.3. Chỉ viết ca và workflow (Compose, D19) khi lỗi bàn giao lặp lại; baseline là có đủ ba skill, không có workflow (D16).

## Phase 7: Đóng

- Depends on: Phase 1–5 đã duyệt; mỗi mục của Phase 6 có kết luận, hoặc còn ghi kèm điều kiện mở.

- [ ] Cập nhật mục 6 của [prompt-base-lessons.md](../../research/notes/prompt-base-lessons.md): mỗi mục ghi đã làm, đã đóng (kèm lý do) hay còn chờ điều kiện.
- [ ] `make verify` xanh. **[người duy trì]** duyệt đóng bộ này.

## Rollback

- Phép kiểm trong `check-catalog.sh` (Phase 1): hoàn tác script và test của nó bằng một lần revert; không có dữ liệu nào bị đổi.
- Skill mới hoặc phiên bản skill mới: gỡ thư mục skill (và dòng `pins.md` với skill Adopt), hoặc quay về phiên bản trước; báo cáo eval đã lưu giữ nguyên.
- Tool manager: lệnh gỡ xóa đúng các file trong manifest; tích hợp hook/MCP có lệnh hoàn tác riêng. Bản cài sẵn của người dùng không bị đụng tới nên không cần khôi phục.

## Câu hỏi cho người duy trì

1. ~~Chạy song song với M1.x tới đâu?~~ **Chỉ Phase 1 song song**; các phase khác đợi M1.1 đóng (người duy trì chọn, 2026-12-15; D2). Bản cập nhật 2026-12-15 xếp lại thứ tự, xem D2.
2. ~~Đặt `rule-enforcement` ở đâu?~~ **Base, `skills/`** (người duy trì chọn, 2026-12-15; D4).
3. ~~R1 lấy người đọc ở đâu?~~ **Chờ đợt thử nghiệm M1.3** (người duy trì chọn, 2026-12-15; D2). Bản cập nhật: R1 không còn chặn S2 (D5).
4. ~~Pack `web` (D18)?~~ **Tạm ở `packs/engineering/`** tới khi có skill web thứ hai (người duy trì duyệt, 2026-12-15).
5. ~~S2 có chờ R1 không?~~ **Không**; chỉ giữ điều kiện eval full 0.2.0 trước S2, R1 đo sau (người duy trì duyệt, 2026-12-15, D5).
6. ~~Ngoại lệ mạng của tool manager?~~ **B7 chỉ áp cho script của skill**; tool manager là công cụ của repository, chỉ tải trong lệnh cài và cập nhật đã được đồng ý, test không dùng mạng. Ghi vào `skill-standard.md` hay không: quyết trong `design.md` (người duy trì duyệt, 2026-12-15, D20).
7. ~~Đổi PATH?~~ **Không tạo symlink mặc định**; in đường dẫn để người dùng tự thêm (người duy trì duyệt, 2026-12-15, D20).
