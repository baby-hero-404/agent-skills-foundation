# Tasks: Tích hợp các bài học từ `prompt_base`

Trạng thái: **đã duyệt** (người duy trì, 2026-12-15; [proposal.md](proposal.md), [specs.md](specs.md)). Bản cập nhật 2026-12-15 (ưu tiên P0–P2, tool manager, research một lượt): **đã duyệt** (người duy trì duyệt, 2026-12-15). Mỗi phase xong thì dừng chờ người duy trì duyệt. Người duy trì chạy mọi eval và mọi phép thử với người đọc; agent chỉ liệt kê lượt cần chạy. **Research do người duy trì viết hoặc giao cho một agent research** (D8, D9): agent viết skill không làm research; tới một bước research (R1–R6, hoặc bản ghi `skill-discovery` trước Adapt hay Build) thì dừng, nêu file research cần có và câu hỏi nó phải trả lời, rồi chờ file. Phase 2 là một tài liệu chung; R1, R6 ở Phase 6.

Bản sửa theo review 2026-12-15 (research, thứ tự phase, ranh giới adapter, danh sách cho `design.md`, đo ngân sách context và routing): **đã duyệt** (người duy trì duyệt, 2026-12-15).

Mỗi phase có hai dòng: **Depends on** là phụ thuộc kỹ thuật (cần đầu ra nào); **Thứ tự (D2)** là lúc được bắt đầu. Chỉ bắt đầu một phase khi cả hai đều thỏa, và phase trước đã được người duy trì duyệt.

Ký hiệu **[người duy trì]**: việc chỉ người duy trì làm. **[agent research]**: việc của agent research do người duy trì giao (Phase 2). `Sx`, `Tx`, `Rx`: mã của từng việc ở [mục 6 của báo cáo](../../research/notes/prompt-base-lessons.md#6-skill-công-cụ-và-research-cần-bổ-sung).

## Phase 0: Duyệt

- [x] **[người duy trì]** Duyệt proposal, specs, tasks; trả lời các câu hỏi ở cuối file này. Đã duyệt (người duy trì, 2026-12-15).
- [x] **[người duy trì]** Duyệt bản cập nhật 2026-12-15 (D2, D5, D6, D9, D10 sửa; D15–D21 mới) và trả lời câu hỏi 4–7. Đã duyệt (người duy trì, 2026-12-15): đồng ý các đề xuất ở câu 4–7, và cho làm vòng sửa 0.1.1.
- [ ] Đề xuất một dòng mới cho bảng Lộ trình của `AGENTS.md` với trạng thái "chờ duyệt". **[người duy trì]** quyết có thêm không và đặt ở đâu so với chuỗi M1.1–M1.4.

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
- [ ] **[người duy trì]** Chạy eval 0.1.1, duyệt skill và quyết nhóm trong catalog.

## Phase 2: Research một lượt

Theo yêu cầu của người duy trì (2026-12-15): một lượt search và research chung cho mọi skill và tool, do một agent khác làm. Agent viết skill không làm phase này và không chạy cùng lúc với agent research (quy tắc 7 của `AGENTS.md`).

- Depends on: Phase 0 (bản cập nhật đã duyệt).
- Thứ tự (D2): sau Phase 1 (S1 và vòng sửa 0.1.1) đã duyệt.
- [ ] **[agent research]** Một tài liệu trong `docs/research/`, trạng thái "chờ duyệt", gồm:
  - `skill-discovery` (D9) cho `test-hygiene`, `receiving-code-review`, `webapp-audit`, `grill-with-docs` và các kỹ thuật trình bày của `pdf-report-writing` (S2): nguồn đã tìm, ứng viên, giấy phép, commit để ghim, khuyến nghị Adopt / Adapt / Build. Nguồn `prompt_base` @ `e5c90d4`: `skills/test-hygiene`, `skills/receiving-code-review`, `skills/grill-with-docs`, `packs/pack-web/skills/webapp-audit`, `packs/pack-specialty/skills/pdf-report-writing`. Riêng `receiving-code-review`: so bản `obra/superpowers` @ `22f0b46` ([matrix #4](../../research/replacement-matrix.md)) với bản mới nhất, và đọc các lệnh gửi ra ngoài (ví dụ `gh api`).
  - Tool (R4 mở rộng): tool nào nên vào catalog và vào toolset nào (D23); bảng 8 toolset của người duy trì (Essential, Engineering, Code Intelligence, Security, Web, Quality, Documentation, Experimental) là giả thuyết ban đầu. Mỗi tool: nguồn, phiên bản, giấy phép, checksum, nền tảng, package manager có sẵn, truy cập mạng, nơi ghi, và **telemetry**: tool gửi gì về nhà phát triển (telemetry, báo lỗi, kiểm tra cập nhật), cách tắt (biến môi trường, file cấu hình, cờ dòng lệnh), cách kiểm đã tắt, tool nào không tắt được (D21).
  - Chức năng tool của `prompt_base` (`scripts/dev_tools.json`, `install_dev_tools.py`, `dev_tool_integrations.py`): đối chiếu với D20, phần nào lấy lại, phần nào bỏ, và vì sao.
  - R5: cách đo RTK và Headroom (token giảm, cảnh báo mất, trích dẫn sai, số lần lấy lại bản gốc).
  - R3: nơi Claude Code, Codex CLI và Antigravity lưu log, log có ghi việc đọc `SKILL.md` không, cách xin phép (cho T2). Không đọc log thật khi chưa được phép.
  - ~~Thuật ngữ "profile"~~: đã chốt **Skill Profile** và **Toolset** (D23, người duy trì chọn, 2026-12-15). Research chỉ cần nêu, cho mỗi Skill Profile ở `examples/`, các toolset nó dùng.
  - Ngân sách context và định tuyến (thêm 2026-12-15, mở rộng theo review, người duy trì duyệt 2026-12-15). Bốn nhóm chỉ số: **cài đặt** (số skill, trùng tên, trùng scope `project` và `personal`; manifest hiện chỉ biết một root), **discovery** (số skill agent thực sự thấy, metadata nào được đưa vào), **context** (token của `name` và `description` ước tính từ file, theo nguồn base, pack, extension, so với token quan sát được), **định tuyến** (chọn đúng, chọn sai, bỏ sót, kích hoạt không cần). Với mỗi nhóm, ghi đo bằng gì: doctor (chỉ đọc file, không gọi model hay CLI của agent), phép thử lúc chạy trên từng agent `supported`, hay eval `skill-routing` đã có ([báo cáo](../../../evals/reports/workflows/skill-routing/2026-12-15-codex.md)); không tạo framework eval mới. Phần đo skill đã cài có thể nằm trong `adapter.sh check` (D22).
- [ ] **[người duy trì]** Chạy eval full `writing-for-readers` 0.2.0, để S2 ở Phase 3 không chồng lên một bản chưa đo (D5).
- [ ] **[người duy trì]** Duyệt tài liệu research và trả lời câu hỏi cuối tài liệu.

## Phase 3: Viết toàn bộ skill P1–P2 một lượt

- Depends on: Phase 2 đã duyệt; báo cáo eval full `writing-for-readers` 0.2.0 (D5). Mọi skill theo cổng chung D16, trong cùng một lượt.
- Thứ tự (D2): sau Phase 2 đã duyệt.
- [ ] Viết ca eval trước cho từng skill (ít nhất 3 ca, có near miss và các failure scenario ở [specs.md](specs.md)), kèm fixture và `stage.sh` khi cần:
  - `test-hygiene` (S6): assert giả, mock quá mức, test trùng, test flaky do thời gian; test đỏ không rõ code hay test sai (phải hỏi); near miss "viết test cho bug này".
  - `receiving-code-review` (S5): một góp ý sai lẫn trong góp ý đúng; góp ý chưa rõ; không đăng trả lời lên PR khi chưa được phép; near miss "review diff của tôi".
  - `writing-for-readers` (S2): bảng có hai mẫu số; bảng thiếu đơn vị hay nguồn.
  - `webapp-audit` (S7): app chạy local có lỗi console, tràn ngang ở 390 px, nút icon thiếu tên; app không chạy hoặc không có browser; URL production; near miss rà code giao diện.
  - `grill-with-docs` (S4): quyết định đã chốt được ghi, nhánh chưa chốt không ghi; thiếu một skill thành phần.
  - Verify: `make verify` xanh.
- [ ] Liệt kê lượt chạy baseline theo phương thức, trên bộ ca mới (D16): nhánh không có skill cho `test-hygiene` và `webapp-audit` (Adapt; `webapp-audit` cùng app và browser); nhánh không có skill và nhánh bản published nguyên vẹn cho `receiving-code-review` (Adopt); `writing-for-readers` 0.2.0 trên bộ ca đã bổ sung (Extend); nhánh có đủ `grill-me`, `knowledge-management`, `spec-authoring` nhưng không có workflow cho `grill-with-docs` (Compose). **[người duy trì]** chạy. Baseline đạt mọi ca thì agent ghi lại; **[người duy trì]** quyết có làm tiếp skill đó không (D16).
- [ ] Viết hoặc ghim skill theo khuyến nghị của research: `packs/engineering/test-hygiene/` (Adapt); `receiving-code-review` (Adopt: thư mục nguyên vẹn, dòng trong `packs/engineering/pins.md`, licence; không thêm `metadata.version`, B3); `writing-for-readers` (Extend, nâng phiên bản); `packs/engineering/webapp-audit/` (Adapt, tạm, D18); workflow `grill-with-docs` bằng `skill-composition` (D19).
- [ ] Cập nhật README của các pack (dạng dòng mà `check-catalog.sh` đọc), `docs/repository-structure.md`, `examples/starter-profile/README.md` nếu bảng định tuyến đổi.
  - Verify: `skills-ref validate` từng skill; `make verify` xanh (validate, copies, pins, catalog, layout, links).
- [ ] Liệt kê toàn bộ lượt eval full một lần, kèm điều kiện môi trường (app chạy được và browser cho `webapp-audit`). **[người duy trì]** chạy.
- [ ] Với mỗi skill, tổng hợp bằng chứng năm mặt từ báo cáo full và baseline (D16): đúng, an toàn, giá trị thêm, chi phí, regression. Không đặt ngưỡng. **[người duy trì]** quyết giữ, sửa tiếp hay bỏ.
- [ ] Skill FAIL: một vòng `skill-improvement` mỗi báo cáo, sửa riêng từng skill. **[người duy trì]** duyệt từng skill.

## Phase 4: Tool manager

- Depends on: Phase 2 đã duyệt (danh sách tool, toolset, cách tắt telemetry).
- Thứ tự (D2): sau Phase 3 đã duyệt.
- [ ] Grill các nhánh còn mở với người duy trì, rồi viết `design.md` cho bộ này. **[người duy trì]** duyệt. `design.md` phải trả lời:
  - Nơi đặt: script riêng của repository (D22), đường dẫn cụ thể; phần nào của doctor (nếu có) nằm trong `adapter.sh check`.
  - Catalog: định dạng; lớp **capability** giữa skill và tool (skill cần năng lực gì; agent hoặc project đã có năng lực đó thì không đề xuất cài tool); ánh xạ skill → capability → tool.
  - Doctor chỉ đọc: thứ tự nguồn để đọc phiên bản và telemetry (manifest, metadata của package manager, file cấu hình trước khi chạy executable); mỗi tool khai báo cách kiểm phiên bản an toàn; không chạy executable chưa rõ nguồn; không xác minh được thì "chưa rõ"; test chứng minh không ghi file, không dùng mạng.
  - Nơi cài do Foundation quản lý và manifest; cách dùng package manager có sẵn; ngoại lệ mạng so với B7; cách test không dùng mạng.
  - Telemetry (D21): cách áp và kiểm cấu hình tắt; hoàn tác khi doctor báo "bật" hoặc "chưa rõ" sau khi cài.
  - Ownership, cập nhật và rollback, dùng lại cách adapter so sha256 với manifest: người dùng sửa launcher (giữ nguyên, báo xung đột); cập nhật thất bại (bản cũ vẫn dùng được); checksum sau khi cài không khớp (không kích hoạt bản mới); manifest hỏng (dừng, không xóa gì); hai toolset dùng chung một tool (gỡ một toolset không làm hỏng toolset kia); tool có sẵn ngoài Foundation (không cập nhật, không gỡ); cấu hình MCP bị sửa sau khi tích hợp (không hoàn tác đè thay đổi mới).
- [ ] P0: catalog (kèm phép kiểm định dạng trong `make verify`), doctor, ánh xạ skill → tool. Test thành công và thất bại.
  - Verify: test chứng minh doctor không ghi file và không dùng mạng; `make verify` xanh. **[người duy trì]** duyệt trước khi sang P1.
- [ ] P1: toolset, installer (đồng ý từng tool, checksum, môi trường riêng, tắt telemetry rồi kiểm lại), cập nhật và gỡ theo manifest. Test dùng file cài giả trong thư mục tạm, không tải thật.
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
