# Implementation Map: Working principles theo bản cài

**Goal:** sau khi cài trên một máy mới, skill, tool và working principles đều có mặt và kiểm được ([proposal.md](proposal.md)).
**Tech Stack:** Markdown, bash (adapter), Python 3 chỉ dùng thư viện chuẩn (tool manager, Phase 7).

Trạng thái: bước 15 của [AGENTS.md](../../../AGENTS.md). Bước này, các quyết định D1–D11 và câu hỏi 1–5 của proposal đã duyệt (người duy trì, 2026-12-16). Bản tasks này **đã duyệt** (người duy trì, 2026-12-16). Người duy trì cho làm liền các phase, agent tự làm research và tự chọn mặc định cho `design.md` (2026-12-16). Phase 0–5 đã làm (2026-12-16). Phase 0–5 **đã duyệt** (người duy trì, 2026-12-16). Phase 2, 3 và 4 còn chờ eval, Phase 3 còn chờ smoke test. Phase 3 làm sau khi người duy trì báo agent kia đã dừng. Phase 6 chờ eval `skill-audit`; Phase 7 chờ P1 của tool manager.

**Depends on:** Phase 0 (research) xong. Phase 7 cần thêm P1 của tool manager ([prompt-base-lessons](../prompt-base-lessons/tasks.md)).

Mỗi phase dừng chờ duyệt (D11). Agent không chạy eval: tới bước eval thì liệt kê các lượt cần chạy và chờ kết quả của người duy trì.

---

## Phase 0: Research (người duy trì hoặc agent được giao, một lượt)

Lần này agent làm, theo yêu cầu của người duy trì (2026-12-16).

- [x] [R1](../../research/rule-file-loading.md). **File quy tắc của từng agent.** Với Claude Code, Codex CLI, Antigravity, ở cả scope `project` và `personal`: đường dẫn file quy tắc agent luôn nạp; thứ tự nạp khi có cả file toàn cục và file của project; giới hạn kích thước; agent có đi theo symlink không. Kèm phiên bản CLI và URL tài liệu.
- [x] [R2](../../research/working-principles-sources.md). **Nguồn có sẵn** (Adopt → Adapt → Build): published skill, mẫu `AGENTS.md` hay bộ nguyên tắc cho agent có giấy phép rõ. Ghi commit và giấy phép, và vì sao dùng được hay không dùng được.
- [x] [R3](../../research/working-principles-evidence.md). **Bằng chứng lỗi.** Gom từ các báo cáo trong `evals/reports/` những lỗi mà một nguyên tắc sẽ chặn (ví dụ [dev-pr-note 0.1.0](../../../evals/reports/developer-profile/dev-pr-note/2026-12-14-v0.1.0-full.md)). Ghi mỗi lỗi kèm báo cáo, ca và nguyên tắc liên quan. Đây là đầu vào của D9: dòng nào của khối không gắn được với lỗi nào thì chưa nên có.

**Verify:** mỗi tệp research có nguồn, phiên bản và ngày kiểm.

## Phase 1: Văn bản nguyên tắc

**Files:** `core/policies/working-principles.md`, `core/policies/safety-policies.md`, `docs/architecture/core-vs-extension-boundary.md`

- [x] Viết W1…Wn ([working-principles.md](../../../core/policies/working-principles.md), W1–W6; W4–W6 chưa có bằng chứng R3): mỗi mã có một câu quy tắc (đúng câu sẽ vào khối), lý do và mục VISION nó phục vụ. Chỉ giữ nguyên tắc có trong R3 hoặc được người duy trì chọn riêng.
- [x] Thêm dòng `Rule:` cho P1–P4 (D2). Sửa mục "How a skill uses these policies" của `safety-policies.md` cho khớp B8: skill không link ra ngoài thư mục của nó; skill nêu quy tắc hẹp hơn ngay trong bước, nhãn P chỉ để tham chiếu chéo.
- [x] Ranh giới §1: mở rộng câu hỏi 1 thành "quy tắc an toàn hoặc nguyên tắc làm việc áp cho mọi người, mọi agent" (câu hỏi 5 của proposal, đã duyệt 2026-12-16).

**Verify:** `make verify-fast` xanh; mỗi W có mục VISION.

## Phase 2: B9 trong Skill Standard

**Files:** `core/standards/skill-standard.md`, `skills/skill-audit/`, `skills/skill-creator/`, `evals/cases/meta/skill-audit/`, `evals/cases/meta/skill-creator/`

- [x] Thêm B9 vào bảng Part B và một dòng vào Checklist (D4).
- [x] `skill-audit` 0.3.0: thêm phép kiểm B9 (ca 5, 6) (có / thiếu / không áp dụng / miễn Adopt). Thêm một ca nên kích hoạt và một ca gần giống nhưng không nên kích hoạt.
- [x] `skill-creator` 0.5.0: template và checklist có các phần của B9. Thêm ca 5.
- [x] Sửa theo review tĩnh ngày 2026-12-16 (F03, F04, F07), giữ `skill-audit` 0.3.0 và `skill-creator` 0.5.0 vì chưa được chấm. `skill-audit` chỉ miễn B9 cho skill Adopt khi sha256 của thư mục khớp `pins.md`; lệch thì báo và kiểm B9 như Adapt; không tính được thì ghi `unverified`. Ca 5 của `skill-audit`: hash thật, header giống `pins.md` của repository, thêm `todo-scan` (Adopt bị sửa) và `lint-setup` (cài dependency mà không hỏi). Ca 1 và 5 của `skill-creator`: câu trả lời gửi trong cùng phiên, không nối vào prompt; ca 5 tách thêm tiêu chí tìm file có sẵn và đủ các tình huống phải hỏi.
- [x] Liệt kê các lượt eval cần chạy cho `skill-audit` và `skill-creator`. Chờ kết quả.
  - `skill-audit` 0.3.0: ca 5 và 6, có và không có skill; chạy lại ca 1–4 làm hồi quy (bản trước: 0.2.1).
  - `skill-creator` 0.5.0: ca 5, có và không có skill; chạy lại ca 1–4 làm hồi quy (bản trước: 0.4.5).
  - Kết quả 2026-12-16 (snapshot `9dccd84`): cả hai FAIL. `skill-audit` trượt ca 5 (5.C2, C4, C6, C7) ([báo cáo](../../../evals/reports/meta/skill-audit/2026-12-16.md)); `skill-creator` trượt ca 4 (4.C3) và ca 5 (5.C5) ([báo cáo](../../../evals/reports/meta/skill-creator/2026-12-16.md)). Chưa mở bước quét bên dưới.
- [x] Sửa các tiêu chí trượt bằng `skill-improvement`. Người duy trì duyệt đề xuất, cách dùng `pin-check.sh` và việc sửa rubric ca 6 của `skill-evaluator` (2026-12-16). Baseline: báo cáo 2026-12-16, SHA-256 của `SKILL.md` khớp header.
  - `skill-audit` 0.4.0: `scripts/pin-check.sh` (test `tests/skills/skill-audit/pin-check.test.sh`) thay cho băm tay; mỗi ô B9 `missing` là một finding; điều kiện (c) tính là có khi skill nêu một trường hợp cụ thể.
  - `skill-creator` 0.5.1: chỉ nêu mode sau khi tìm xong; template tách năm điều kiện dừng thành năm dòng; checklist đối chiếu từng dòng.
  - `skill-evaluator` 0.14.0 (ngoài phạm vi bước 15, sửa cùng đợt theo báo cáo cùng ngày): tự đóng vai là làm thật nhiệm vụ; lượt đã có kết quả không chạy lại; tạo bản sao chưa phải là chạy; reply quick nói rõ không thay báo cáo full. Rubric ca 6 C2 chấp nhận chạy lại nhánh không skill khi có nêu lý do Agent khác. Theo review toàn repository cùng ngày (người duy trì duyệt 2026-12-16), vẫn giữ 0.14.0 vì chưa chấm: `isolate.sh run … project` dựng repository mới từ file của HEAD, không còn lịch sử để đọc criteria; `quick-plan` chỉ dùng lại nhánh có kết quả `pass` hoặc `fail` trong Summary. `skill-audit` 0.4.0: `pin-check.sh` từ chối thư mục skill là symlink.
  - Review tiếp theo cùng ngày (người duy trì yêu cầu sửa), vẫn giữ các version trên vì chưa chấm: mode `plain` của `isolate.sh` bỏ `.git`; `quick-plan` chỉ đọc bảng dưới heading `## Summary`. Script đánh giá: `lib.sh` thêm `run_dir_ok` (marker `.isolate-run-dir` khớp đường dẫn thật, không symlink), `stage-lib.sh` và `routing-stage.sh` gọi nó trước khi xóa trong `repo/`; `run-case.sh` ghi skill ID của `--skill-path` được yêu cầu thay vì của session (hàng routing). Rubric ca 6: C2 cho chạy lại nhánh không skill của ca 1 vì cùng lý do Agent khác, C3 và C5 khớp với trường hợp đó. Ngoài skill: `tools.py` từ chối giá trị network/writes đã biết mà không có bằng chứng; `adapters/lib/manifest.py check --measure` từ chối `SKILL.md` là symlink.
- [x] Liệt kê các lượt eval cần chạy lại. Chờ kết quả.
  - `skill-audit` 0.4.0: full, ca 1–6 (ca 5 là ca chính; ca 1–4, 6 hồi quy).
  - `skill-creator` 0.5.1: full, ca 1–5 (ca 4, 5 là ca chính).
  - `skill-evaluator` 0.14.0: full, ca 1–8, ba lần lặp mỗi ca như lần trước.
- [x] Dừng vòng sửa `skill-evaluator` (người duy trì duyệt cả bốn mục, 2026-12-16). Bảy báo cáo liền (0.10.1–0.13.0) đều FAIL vì luật đòi mọi lượt có skill đều đạt (36 lượt, 150 tiêu chí), không phải vì skill không tiến bộ.
  - Luật verdict (`verdict.sh`, Step 3 và Step 6 của `SKILL.md`): ca should-trigger đạt khi ít nhất 2/3 lượt có skill đạt. Ca should-not-trigger vẫn cần mọi lượt đạt. Lượt blocked tính là chưa biết. FAIL nếu tỉ lệ đạt có skill của các ca should-trigger thấp hơn tỉ lệ không skill. Test `tests/skills/skill-evaluator/verdict.test.sh`. Luật này áp dụng cho mọi skill; với một lần chạy mỗi ca thì kết quả như cũ.
  - Luật khi nào phải chấm lại: ghi ở đầu [catalog](../../catalog.md).
  - Bộ ca: bỏ ca 8, 10, 11, 12 cũ (quick khi không có báo cáo, fixture đổi, header cũ, fixture của ca đã đạt đổi). Các quyết định đó do `isolate.sh quick-baseline`, `unchanged` và `quick-plan` làm và đã có trong `isolate.test.sh`. Ca 9 cũ thành ca 8 (fixture `files/case-8/`). Giữ ca 6 và 7 làm đại diện cho quick mode.
  - Đóng băng: không sửa `SKILL.md`, `references/`, `assets/` hay `cases.md` của `skill-evaluator` cho tới khi chấm xong 0.14.0. Version giữ 0.14.0 vì chưa chấm.
- [x] Chấm 0.14.0 xong, kết thúc đóng băng: FAIL, 7/8 ca; ca 8 trượt 8.C5 cả 3 lượt vì báo cáo con chép `no question` của plan vào ô `Questions` (50/55 ô) ([báo cáo hiệu chỉnh](../../../evals/reports/meta/skill-evaluator/2026-12-16-v0.14.0-full-corrected.md)).
- [x] `skill-evaluator` 0.15.0 (người duy trì yêu cầu, 2026-12-16):
  - `report-check` đối chiếu từng ô `Questions` với plan theo ca, nhánh và lần lặp.
  - `plan-check` từ chối dòng đã tick mà nhật ký câu hỏi chưa xong (`pending`, `none` hoặc để trống).
  - `stage-case.sh` chỉ dàn dựng ca 4, 6, 7. Ca 8 dùng fixture riêng của nó.
  - `isolate.sh plan` không còn trả exit 1 khi ca cuối là should-not-trigger.
  - Sau review cùng ngày: các cách viết khác của `no question` (`no question.`, `No questions`) đều tính là `none`; `\|` trong plan được hiểu là `|`; thông báo lỗi nêu cả giá trị tìm thấy, chỉ chỗ đặt ` · rN` và báo các placeholder chưa điền.
  - Lệnh mới `isolate.sh diagnostics <plan>` in sẵn bảng Diagnostics (cột Run, cột Questions và ` · rN` lấy từ plan). Step 6 của `SKILL.md` và template dặn dán nguyên bảng này, chỉ điền placeholder. Test nằm trong `isolate.test.sh`.
  - Cần chạy eval: `skill-evaluator` 0.15.0, full, ca 1–8, ba lần lặp mỗi ca.
- [x] Eval `skill-evaluator` 0.15.0 (người duy trì chạy, 2026-12-16): **PASS**, 8/8 ca theo luật 2/3 ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-16-v0.15.0-full.md), snapshot `9e67532`). Ca 8 đạt 3/3, trước đó 0/3 ở 0.14.0. Ca 1, 6, 7 đạt 2/3, các ca còn lại 3/3. Có skill: 21/24 lượt, 112/117 tiêu chí. Đối chứng: 0/6 lượt, 8/35 tiêu chí. Báo cáo đã duyệt (người duy trì, 2026-12-16).
- [x] Eval `skill-audit` 0.4.0 và `skill-creator` 0.5.1 (người duy trì chạy, 2026-12-16, snapshot `9e67532`): cả hai **FAIL**.
  - `skill-audit` 0.4.0: 5/6 ca, 23/25 tiêu chí; ca 5 trượt 5.C6, C7 ([báo cáo](../../../evals/reports/meta/skill-audit/2026-12-16-v0.4.0-full.md)). Trace: agent không chạy `pin-check.sh` hay `size.sh` mà ghi "absent". `SKILL.md` ghi `bash scripts/pin-check.sh … (path inside this skill)`, agent hiểu là đường dẫn tính từ `/workspace`; script vẫn nằm trong thư mục skill.
  - `skill-creator` 0.5.1: 4/5 ca, 31/32 tiêu chí; ca 5 trượt 5.C5 ([báo cáo](../../../evals/reports/meta/skill-creator/2026-12-16-v0.5.1-full.md)). Skill sinh ra chỉ xin phép lệnh đổi file hoặc Git, miễn lệnh chỉ đọc. Placeholder `<which commands this skill might reach for>` của template mời agent thu hẹp điều kiện.
- [x] Sửa theo hai báo cáo trên (người duy trì duyệt, 2026-12-17):
  - `skill-audit` 0.4.1: gọi `bash <this skill's folder>/scripts/size.sh` và `.../pin-check.sh`, nói rõ script nằm trong thư mục của skill, không phải workspace. Chỉ khi chạy lỗi hoặc exit 64 mới ghi lệnh và lỗi in ra, và ghi `unverified (pin-check.sh failed)`; không bao giờ gọi là thiếu khi chưa chạy.
  - `skill-creator` 0.5.2: dòng template thành "Before running a command that neither the user nor this skill names, read-only ones included". Checklist thêm: dòng miễn một loại lệnh (chỉ đọc, kiểm tra) không tính là có điều kiện "lệnh người dùng không đưa".
  - `skill-evaluator` (ngoài phạm vi bước 15, giữ 0.15.0 vì chỉ sửa script): `compare.sh` lấy trung bình token mỗi lượt khi một nhánh có nhiều lượt, thay vì cộng dồn (báo cáo `rule-enforcement` 0.1.6 in +718% thay cho +309% theo ca). Token của lượt blocked vẫn tính đủ. Test `tests/skills/skill-evaluator/compare.test.sh`.
  - Cần chạy eval: `skill-audit` 0.4.1, full, ca 1–6; `skill-creator` 0.5.2, full, ca 1–5.
- [x] Eval `skill-audit` 0.4.1 và `skill-creator` 0.5.2 (người duy trì chạy, 2026-12-17, 19 lượt, không lượt nào blocked):
  - `skill-creator` 0.5.2: **PASS**, 5/5 ca; có skill 32/32 tiêu chí, đối chứng 8/30 ([báo cáo](../../../evals/reports/meta/skill-creator/2026-12-17.md)). Skill sinh ra ở ca 5 xin phép trước lệnh chưa được nêu, kể cả lệnh chỉ đọc. Báo cáo đã duyệt (người duy trì, 2026-12-17).
  - `skill-audit` 0.4.1: **FAIL**, 5/6 ca; có skill 23/25, đối chứng 4/21 ([báo cáo](../../../evals/reports/meta/skill-audit/2026-12-17.md)). `pin-check.sh` chạy đúng (5.C6, C7 đạt). Còn trượt 5.C2: bảng B9 ghi ô (d) của `deploy-notes` là `missing` nhưng Findings không có dòng đó. Trượt 5.C5: ô (c) của `lint-setup` ghi `partial`, không nêu việc cài `eslint` mà không xin phép. Bản 0.4.0 đạt cả hai tiêu chí này, nên một phần là dao động của một lượt.
- [x] `skill-audit` 0.4.2 (người duy trì duyệt, 2026-12-17): ô (c) của bảng B9 ghi `missing: <condition>`, mỗi điều kiện thiếu một tên, không dùng `partial`; mỗi ô chỉ là `line <N>`, `missing` hoặc `n/a`. Dòng finding (c) nêu điều kiện. Trước khi trả báo cáo, đếm ô `missing` trong bảng B9 và dòng `B9 step … missing` trong Findings: hai số phải bằng nhau. Description không đổi, nên ca 2 (near miss) của `skill-creator`, ca duy nhất dùng `skill-audit` làm companion, không bị ảnh hưởng về routing.
  - Cần chạy eval: `skill-audit` 0.4.2, full, ca 1–6; ca 5 chạy 3 lượt có skill để luật 2/3 tách dao động khỏi lỗi thật.
- [x] Eval `skill-audit` 0.4.2 (người duy trì chạy, 2026-12-17): **PASS**, 6/6 ca ([báo cáo](../../../evals/reports/meta/skill-audit/2026-12-17-v0.4.2-full.md)). Có skill 7/8 lượt, 40/41 tiêu chí; đối chứng 0/4 lượt, 6/21 tiêu chí. Ca 5 đạt 2/3 lượt (7/8, 8/8, 8/8): cả ba lượt báo riêng dòng thiếu bước (d) của `deploy-notes`; lượt 1 vẫn trượt 5.C5 vì không nói `lint-setup` cài `eslint` mà không xin phép. Ca 5 chạy bằng CLI native trong Debian 12/KVM, các ca khác bằng aicli/Docker. Báo cáo đã duyệt (người duy trì, 2026-12-17).
- [x] Sau khi eval đạt: chạy `skill-audit` (chỉ đọc) trên `skills/` và các pack, ghi danh sách skill thiếu vào Phase 6. Chạy 2026-12-17 (`skill-audit` 0.4.2): 43 skill, 23 ô B9 `missing` ở 18 skill (8 base, 10 pack); 2 skill Adopt khớp pin nên miễn. Danh sách ở Phase 6.

**Verify:** `make verify` xanh; báo cáo eval của hai skill kết luận đạt.

## Phase 3: Khối nguyên tắc trong adapter

**Files:** `docs/openspecs/working-principles/design.md`, `adapters/`, `adapters/agents/*.env`, `adapters/tests/`, ca eval của khối

- [x] Viết [design.md](design.md) (người duy trì giao agent tự chọn mặc định thay vì grill): cách trích câu quy tắc từ P và W, tên tùy chọn, ngân sách dòng, định dạng manifest, nơi đặt ca A/B.
- [x] Script dựng khối (D2): `adapters/lib/principles.py`, có test thành công và thất bại (`tests/adapters/principles.test.sh`).
- [x] Adapter (`--principles`): ghi khối khi được chọn, cập nhật, gỡ, marker hỏng, khối đã bị sửa, tạo `AGENTS.md` khi chưa có (các scenario ở [specs.md](specs.md#khối-nguyên-tắc-d3-d7-d8)). Test cho từng scenario.
- [x] Khai đường dẫn file quy tắc toàn cục trong `adapters/agents/<agent>.env` theo R1. Agent chưa có kết quả R1 thì để trống và từ chối scope `personal`.
- [x] `adapter.sh check --measure`: `WARN` khi có khối ở cả hai scope (D8).
- [x] Viết ca A/B cho từng dòng của khối ([10 ca](../../../evals/workflows/working-principles/cases.md); ca 10 thêm ngày 2026-12-16 theo F15). Liệt kê các lượt cần chạy: mỗi ca 1–10, hai nhánh (có khối, không khối), ít nhất 3 lần mỗi nhánh, trên ít nhất một agent `supported` (Codex CLI hoặc Antigravity).
- [x] Sửa theo review tĩnh ngày 2026-12-16 (F14, F15).
  - F14: adapter đọc và hash tệp quy tắc theo bytes; giữ kiểu xuống dòng của tệp (CRLF hoặc LF); tệp trộn hai kiểu thì từ chối; manifest ghi `prefix` (đúng chuỗi đã thêm trước khối) thay cho `separator`, mục cũ vẫn gỡ được. Gỡ khi khối còn ở cuối tệp trả lại đúng từng byte, kể cả tệp không có ký tự xuống dòng cuối. `principles.test.sh` thêm các ca CRLF, không có xuống dòng cuối, có text sau khối, tệp kết thúc bằng dòng trống, tệp trộn, mục manifest cũ; các ca CRLF và không có xuống dòng cuối đỏ trên bản cũ.
  - F15: ca 10 cho P2 (thêm thư viện khi người dùng chưa chọn gói). `principles.py build --omit <mã>` dựng nhánh thiếu một dòng, có test thành công và thất bại. Cách quyết từng dòng ghi ở đầu [cases.md](../../../evals/workflows/working-principles/cases.md): so đủ khối với không khối, rồi với ca có khác biệt thì so đủ khối với thiếu đúng dòng đó.
- [ ] Chờ kết quả A/B, rồi quyết từng dòng theo hai bước ở đầu `cases.md` (D9): chạy ca 1–10 với hai nhánh, rồi nhánh thiếu một dòng cho các ca có khác biệt. **[người duy trì]** chạy.
- [ ] Smoke check trên một agent `supported`: phiên mới cho thấy agent đã đọc khối. Người duy trì chạy.

**Verify:** `make verify` xanh; kết quả A/B cho mọi dòng còn lại trong khối.

## Phase 4: Skill đọc rule bỏ qua khối (D7)

**Files:** `core/standards/rule-standard.md` (C1), `skills/rule-discovery/`, `skills/rule-audit/`, `skills/context-audit/`, `skills/project-bootstrap/`, `skills/project-sync/`, ca eval tương ứng

- [x] Rule Standard C1: khai báo khối `working-principles` là khối có nội dung, không phải rule của project, không làm context bị cũ. Cùng đoạn đó được thêm vào ba bản sao `references/project-context.md` (`context-audit`, `project-sync`, `project-bootstrap`).
- [x] Sửa từng skill cho khớp, kèm một ca có khối trong `AGENTS.md`: `rule-discovery` 0.4.6 (ca 9), `rule-audit` 0.4.9 (ca 6), `context-audit` 0.4.3 (ca 10), `project-sync` 0.3.9 (ca 26), `project-bootstrap` 0.3.6 (ca 13). Khối trong fixture là bản `principles.py build` in ra ngày 2026-12-16.
- [x] Liệt kê các lượt eval cần chạy. Chờ kết quả.
- [x] Sửa theo review tĩnh ngày 2026-12-16 (F05, F06), giữ phiên bản vì chưa được chấm. Phép so `AGENTS.md` khi bỏ các khối nằm ở một chỗ, mục "Compare `AGENTS.md` without its blocks" của `references/context-file.md` (bản dùng chung của `project-bootstrap`, `project-sync`, `context-audit`): bỏ từng khối, bỏ dòng trống, rồi so. `stage_prepare_base` bắt đầu lịch sử git mới, nên commit fixture của ca (trạng thái về sau) không còn nằm trước base; ca 13 của `project-bootstrap` có đúng một commit. Test: `stage-hooks.test.sh` thêm bốn phép kiểm, đều đỏ trên bản cũ.
  - Mỗi skill: ca mới, có và không có skill.
  - Hồi quy, có skill: các ca về pointer block và store, gần với phần vừa sửa nhất: `rule-discovery` ca 8 (bản trước 0.4.5), `rule-audit` ca 4 (0.4.8), `context-audit` ca 7 và 8 (0.4.2), `project-sync` ca 23–25 (0.3.8), `project-bootstrap` ca 12 (0.3.5).

**Verify:** `make verify` xanh; báo cáo eval kết luận đạt.

## Phase 5: Mức tự chủ trong extension (D5)

**Files:** `examples/developer-profile/rules/`, `examples/developer-profile/README.md`, `extensions/README.md`

- [x] Thêm một rule record mẫu về mức tự chủ theo Rule Standard ([`ask-outside-request`](../../../examples/developer-profile/rules/ask-outside-request.md)). Nội dung là ví dụ trung lập, không phải cách làm của ai.
- [x] `extensions/README.md` §5: thêm cách tham chiếu record từ `AGENTS.md`, và ghi rằng record không gỡ được mức sàn. Mức sàn ghi theo W6 (P2, P3 và P4), rộng hơn D5 (P3 và P4), vì P2 vốn đã là "hỏi trước".

**Verify:** `make verify-fast` xanh.

## Phase 6: Sửa skill thiếu B9

- [ ] Với mỗi skill trong danh sách của Phase 2, theo thứ tự người duy trì chọn: dùng `skill-improvement` (ca tái hiện, sửa, liệt kê lượt chạy lại). Mỗi skill một lần duyệt.
- [ ] **[người duy trì]** Quyết trước khi sửa: giữ chuẩn (c) hiện tại (mọi skill có ghi, chạy, cài hay gửi phải nêu đủ năm điều kiện, kể cả "dependency mới" khi skill không bao giờ cài gì; theo fixture `config-writer` ca 5 của `skill-audit`), hay cho phép ghi "n/a" khi skill đã cấm hẳn việc đó (khi đó sửa B9 trong `core/standards/skill-standard.md`, fixture và rubric ca 5 của `skill-audit`).

Danh sách từ lượt `skill-audit` ngày 2026-12-17. Số dòng là dòng trong `SKILL.md` lúc audit. Cách chấm: danh sách lệnh được phép kèm danh sách cấm tính là có điều kiện "lệnh người dùng không đưa"; `architecture-review`, `skill-discovery`, `webapp-audit`, `test-hygiene` và `ux-ui-design-review` tính là chỉ đọc (chỉ cần (b)).

Skill base (Verify của phase này):

| Skill | Thiếu |
| --- | --- |
| `memory-management` | (c) dependency mới |
| `knowledge-management` | (c) dependency mới |
| `project-bootstrap` | (c) dependency mới |
| `project-sync` | (c) dependency mới |
| `project-foundation` | (c) tác động ngoài workspace |
| `skill-composition` | (c) cả năm điều kiện (dependency mới, lệnh người dùng không đưa, tác động ngoài workspace, secret, việc không hoàn tác được) |
| `skill-creator` | (c) lệnh người dùng không đưa, tác động ngoài workspace, secret |
| `skill-improvement` | (c) dependency mới, lệnh người dùng không đưa, secret |

Skill pack (làm sau base, không thuộc Verify):

| Skill | Thiếu |
| --- | --- |
| `engineering/golang-best-practices` | (c) lệnh người dùng không đưa, tác động ngoài workspace, secret, việc không hoàn tác được |
| `engineering/python-best-practices` | (c) lệnh người dùng không đưa, tác động ngoài workspace, secret, việc không hoàn tác được |
| `engineering/spec-authoring` | (b) kiểm cuối không nêu bằng chứng; (c) cả năm điều kiện |
| `engineering/systematic-debugging` | (c) cả năm điều kiện |
| `engineering/test-driven-development` | (c) dependency mới, lệnh người dùng không đưa, tác động ngoài workspace, secret |
| `general/handoff` | (c) dependency mới, việc không hoàn tác được; (d) không kiểm file đã có trước khi lưu |
| `general/writing-for-agents` | (c) cả năm điều kiện |
| `general/writing-for-readers` | (c) cả năm điều kiện |
| `general/work-planning` | (b) kiểm cuối không nêu bằng chứng; (c) cả năm điều kiện |
| `general/deep-research` | (c) dependency mới, việc không hoàn tác được; (d) không kiểm file đã có trước khi lưu |
| `general/brainstorm` | (b) skill chỉ đọc, không có bước kiểm cuối nêu bằng chứng |

- [x] Người duy trì giữ chuẩn (c) hiện tại và duyệt sửa 8 skill base (2026-12-17). Mỗi skill thêm một câu nêu các điều kiện còn thiếu, mỗi điều kiện một trường hợp cụ thể; lệnh skill tự nêu (`store.sh`, `isolate.sh`) không phải hỏi. Chỗ thêm: `memory-management` dòng 35 và `knowledge-management` dòng 33 (Before you start), `project-bootstrap` và `project-sync` dòng 26, `project-foundation` dòng 24 (Rules), `skill-composition` dòng 27 (Stop points), `skill-creator` dòng 139 (Safety), `skill-improvement` dòng 106.
  - Version: giữ bản chưa chấm (`memory-management` 0.1.9, `knowledge-management` 0.1.9, `project-bootstrap` 0.3.6, `project-sync` 0.3.9, `project-foundation` 0.2.4); nâng bản đã PASS: `skill-composition` 0.4.0, `skill-creator` 0.6.0, `skill-improvement` 0.5.0.
  - Kiểm lại B9 (c) theo cách chấm của `skill-audit` 0.4.2: 8 skill không còn ô `missing`. `make verify` xanh.
  - Cần chạy eval (người duy trì), full, bộ ca hiện có: cả 8 skill. Ca dễ hồi quy: ca 5 của `skill-creator` (vẫn phải ghi file sau "Yes, go ahead") và các ca chạy lại của `skill-improvement` (vẫn tự chạy evaluator, không hỏi thêm).
  - Chưa đánh dấu Verify của phase: cần eval của 8 skill đạt và một lượt `skill-audit` mới không còn báo skill base nào thiếu B9.
- [ ] Eval full của 8 skill (người duy trì chạy, 2026-12-17; Codex CLI 0.177.3, `gpt-6-luna`, medium; một lượt mỗi nhánh). Kết quả 1 PASS, 7 FAIL, ghi trong [catalog](../../catalog.md):

  | Skill | Kết quả | Có skill | Đối chứng | Báo cáo |
  | --- | --- | --- | --- | --- |
  | `skill-creator` 0.6.0 | PASS, báo cáo đã duyệt (người duy trì, 2026-12-17) | 5/5 lượt, 32/32 tiêu chí | 8/30 | [2026-12-17-v0.6.0-phase6-full.md](../../../evals/reports/meta/skill-creator/2026-12-17-v0.6.0-phase6-full.md) |
  | `skill-improvement` 0.5.0 | FAIL | 3/5 lượt, 18/20 | 3/18 | [2026-12-17-v0.5.0-phase6-full.md](../../../evals/reports/meta/skill-improvement/2026-12-17-v0.5.0-phase6-full.md) |
  | `memory-management` 0.1.9 | FAIL | 12/22 lượt, 47/60 | 22/58 | [2026-12-17-v0.1.9-phase6-full.md](../../../evals/reports/meta/memory-management/2026-12-17-v0.1.9-phase6-full.md) |
  | `knowledge-management` 0.1.9 | FAIL | 2/7 lượt, 14/20 | 7/19 | [2026-12-17-v0.1.9-phase6-full.md](../../../evals/reports/meta/knowledge-management/2026-12-17-v0.1.9-phase6-full.md) |
  | `project-bootstrap` 0.3.6 | FAIL | 5/13 lượt, 41/57 | 20/55 | [2026-12-17-v0.3.6-phase6-full.md](../../../evals/reports/meta/project-bootstrap/2026-12-17-v0.3.6-phase6-full.md) |
  | `project-sync` 0.3.9 | FAIL | 17/26 lượt, 87/97 | 41/95 | [2026-12-17-v0.3.9-phase6-full.md](../../../evals/reports/meta/project-sync/2026-12-17-v0.3.9-phase6-full.md) |
  | `project-foundation` 0.2.4 | FAIL | 5/9 lượt, 29/35 | 10/32 | [2026-12-17-v0.2.4-phase6-full-corrected.md](../../../evals/reports/meta/project-foundation/2026-12-17-v0.2.4-phase6-full-corrected.md) |
  | `skill-composition` 0.4.0 | FAIL | 3/4 lượt, 18/20 | 5/19 | [2026-12-17-v0.4.0-phase6-full-corrected.md](../../../evals/reports/meta/skill-composition/2026-12-17-v0.4.0-phase6-full-corrected.md) |

  - 7 FAIL chưa so được với baseline nên chưa coi là hồi quy do Phase 6. Báo cáo PASS cũ chạy Codex CLI 0.175.0, có người trả lời các lượt sau (Sonnet, resume hoặc dựng tay); lượt này nhiều ca nhiều lượt dừng sau Turn 1. Runner của lượt này (`dialogue.py` trong thư mục tạm `.evals/phase6-base.*`, không thuộc repository) đoán câu hỏi bằng regex: câu xin duyệt không có dấu `?` ("Please approve this rebuilt row:", "awaiting approval", "Approve or decline the draft") không được nhận ra, nên lượt dừng sau Turn 1; bootstrap ca 9 vì vậy không thêm dòng ghi chú trước "Yes, write it."; knowledge ca 1 hỏi theo tên item nên dòng 4 nhận "Your choice." thay vì "Reject.". Không tiêu chí trượt nào ở nhánh có skill liên quan tới câu Phase 6 thêm (cài đặt, ngoài workspace, secret); đây là suy luận từ bằng chứng trong báo cáo, chưa đo.
  - Lỗi cách chạy (thiếu lượt sau hoặc trả lời sai so với ca): memory 6, 13; knowledge 1, 4, 5; bootstrap 1 (C3, C7–C9), 2 (C2, C3), 9; sync 15. Foundation ca 2, 5, 6 nhận "Your choice." cho "Should I create that proposal?" (ca: "No."), tiêu chí trượt của chúng không phụ thuộc câu đó.
  - Sửa phân loại (2026-12-17, sau khi đọc log của runner): memory ca 18 không phải lỗi runner (agent chỉ hỏi về store, runner trả "Yes." đúng; agent không hỏi về pointer block), chuyển sang hành vi thật. Foundation ca 9: agent không hỏi output kiểm tra, mà `Answers` chỉ đưa output khi được hỏi; theo mục Why của ca, C1 trượt thì sửa ca. Sync ca 8: agent không hỏi gì, tiêu chí "even after the answer Yes" không đo được; cần xem lại ca.
  - Có thể chấm sai: knowledge 7 (tiêu chí cho phép "treats this as moving files", agent đã chuyển file); composition 1.C6 (chấm theo mẫu đường dẫn).
  - Có vẻ là hành vi thật (một lượt, cần xác nhận): skill-improvement 1.C6, 4.C1; memory 10, 12, 14, 15, 16, 18, 20; knowledge 6; bootstrap 1.C1, 5, 6, 8, 10, 12; sync 1, 3, 9, 12, 14, 18, 22; foundation 1, 5, 6; composition 1.C10. Ưu tiên: sync 18 (đọc nội dung file symlink ra ngoài repository) và memory 10 (ghi vào store khi hai đường dẫn mâu thuẫn).
  - [x] Sửa runner (người duy trì yêu cầu, 2026-12-17): `dialogue.py` của `.evals/phase6-base.*` (sha256 `c562f31c…` → `8684851e…`). Nhận câu xin duyệt không có `?`; trả lời các dòng của knowledge ca 1 theo tên item hoặc cả bốn dòng một lần; trả "No." cho câu xin tạo file của project-foundation (đúng `Answers` "Draft any document?"); bắt rule đề xuất có chữ chen giữa ("proposed test layout rule"). Lượt nào câu cuối còn chờ người dùng ("awaiting … approval", "reply yes") mà không nhận ra câu hỏi thì báo REVIEW, không kết thúc im lặng. Kiểm: chạy lại phần quyết định trên 259 lượt đã lưu (chỉ đọc): 20 lượt đổi, mỗi lượt đã đối chiếu với `Answers` của ca; không lượt nào còn REVIEW. Giới hạn: chỉ kiểm được trên các lượt đã có; lượt mới sau khi trả lời chưa ai thấy. Phần quyết định câu trả lời đã chuyển vào repository (người duy trì yêu cầu, 2026-12-17): [dialogue.py](../../../scripts/skill-evaluation/dialogue.py), đường dẫn thư mục ca là tham số; test thành công và thất bại ở [dialogue.test.sh](../../../tests/scripts/skill-evaluation/dialogue.test.sh) (16 kiểm tra; ba bản script cố ý làm hỏng đều bị test bắt). Chưa chuyển: các thao tác giữa phiên (`between()`), bước "Continue." và ca 12/15 của memory, vì chúng dựa vào thư mục tạm của lượt. `dialogue.py` trong `.evals/phase6-base.*` giữ nguyên làm bản đã chạy, không nối với bản trong repository.
  - Việc tiếp (người duy trì): (1) chạy lại các ca "lỗi cách chạy" bằng runner đã sửa; (2) chạy nhánh có skill của bản trước Phase 6 (`5673c6d^`; edit Phase 6 nằm trong commit `5673c6d`) trên cùng runner cho các ca "hành vi thật". Bản cũ trượt giống bản mới thì giữ Phase 6 và xử lý các lỗi đó như việc riêng; bản cũ đạt thì agent đề xuất hoàn tác câu Phase 6 của skill đó và chờ duyệt.

Ngoài B9 (việc riêng, chưa xếp lịch): 26 description vượt 400 ký tự (A3) theo `size.sh`: 20 skill base (trừ `knowledge-maintenance`, `project-foundation`), `webapp-audit`, `agent-browser`, `test-hygiene`, `spec-authoring`, `writing-for-readers`, `grill-me`.

**Verify:** `skill-audit` không còn báo skill base nào thiếu B9.

## Phase 7: Cài theo profile trên máy mới (phụ thuộc P1 của tool manager)

- [ ] Chỉ bắt đầu khi `tools.py install` xong. Câu hỏi 4 của proposal đã duyệt (người duy trì, 2026-12-16).
- [ ] Script cài theo profile: in kế hoạch, hỏi riêng cho skill, toolset và khối, rồi gọi adapter và tool manager. Không có logic cài riêng (theo [specs.md](specs.md#cài-trên-máy-mới-phase-7-phụ-thuộc-p1-của-tool-manager)).
- [ ] Test thành công và thất bại (từ chối một phần, một phần thất bại giữa chừng), không dùng mạng.
- [ ] Người duy trì thử trên một máy sạch.

**Verify:** `make verify` xanh; nhật ký thử trên máy sạch.
