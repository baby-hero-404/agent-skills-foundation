# Implementation Map: Shared capability packs

> **Chuyển giao (2026-12-10, theo yêu cầu của người duy trì):** phần chưa xong của tài liệu này (đánh giá, báo cáo và duyệt) được theo dõi ở [m1-1-evals](../m1-1-evals/tasks.md). Nội dung bên dưới giữ nguyên làm nguồn và bằng chứng.

Trạng thái: **đã duyệt** (người duy trì, 2026-12-10). Duyệt bộ tài liệu này nghĩa là bắt đầu Phase A cho toàn bộ danh sách (D2). Trong một phase không dừng giữa các skill; dừng chờ duyệt ở cuối mỗi phase. Quyết định trong [proposal.md](proposal.md), hành vi trong [specs.md](specs.md), cách làm trong [design.md](design.md).

Đánh dấu `[x]` ngay sau mỗi việc, kèm ghi chú ngắn (phương thức đã chọn, đường dẫn báo cáo, lý do tạm dừng hay bỏ), để có thể chạy tiếp nếu bị ngắt.

## Phase 0: Bộ tài liệu

- [x] Bản đầu `docs/openspecs/starter-profile/spec.md`: đã duyệt (người duy trì, 2026-12-09).
- [x] Bản sửa lần 2: hai nhóm người dùng, `packs/general/`, ba giai đoạn (2026-12-09).
- [x] Đổi tên thành `shared-capability-packs` và tách 4 tệp (2026-12-10); cập nhật liên kết trong tài liệu sống.
- [x] Sửa theo review (2026-12-10): `ux-ui-pro-max` theo D3 (rút câu hỏi 11), thứ tự README và `pins.md` ở A0, kịch bản ca xuyên suốt, `licenses/`, ca ngoài phần mềm, tên báo cáo, cách cài lại sau khi chuyển skill.
- [x] Sửa theo review lần 2 (2026-12-10): metadata của bản Adopt (D4), ca nghiệm thu chuyển pack (D10), nghiệm thu theo danh sách tên, phiên bản được đánh giá, kịch bản ca xuyên suốt độc lập với câu hỏi của agent, ca tích hợp D7, ranh giới `writing-for-agents` và `skill-creator`.
- [x] Sửa theo review lần 3 (2026-12-10): ca chuyển pack bắt đầu sau khi cập nhật và giữ nguyên từng byte của bản sửa cục bộ, nguồn gốc bản Adopt chỉ ở `pins.md`, xử lý `INCOMPLETE` và web search cho `deep-research`, kiểm lại sau thay đổi cuối ở C, ca cài Base cùng hai pack.
- [x] Người duy trì duyệt bộ tài liệu, gồm phương thức và tên trong ma trận cùng vị trí README profile ở câu hỏi 12 (người duy trì, 2026-12-10).

## Phase A: Viết toàn bộ

Mỗi skill mới đi qua 6 bước ở [design.md §5](design.md#5-cách-tạo-theo-phương-thức): đối chiếu, chọn phương thức (ghi matrix), tạo, viết ca, kiểm tĩnh, README. Dừng ngay và hỏi khi: nguồn chứa chỉ dẫn gài vào (P1); giấy phép không cho dùng lại và không có hướng Adapt; cần Adopt từ một kho chưa có trong danh sách nguồn được phép; không quy trình chuyển pack nào qua được ca nghiệm thu mà không sửa adapter (D10). Skill không viết được vì lý do khác thì ghi "tạm dừng" và sang skill kế tiếp.

- [x] Bước 1–2: đã đối chiếu và ghi đề xuất cho 14 skill trong [replacement-matrix.md](../../research/replacement-matrix.md#pack-general). Ma trận Phase A và bộ tài liệu này đã được người duy trì duyệt (2026-12-10). Các mục A1–A2 bên dưới theo dõi việc tạo và kiểm tra skill.

### A0. Chuẩn bị

Theo [design.md §6](design.md#6-chuyển-brainstorm-và-grill-me-d10).

- [x] Đã chuyển cả hai skill và các ca kiểm tra sang `packs/general/` bằng `git mv`.
- [x] [README general](../../../packs/general/README.md) có mục VISION, cách cài và hai skill hiện có.
- [x] `grill-me` 0.2.2 đọc kế hoạch, ghi chú hoặc hội thoại trước khi hỏi, các skill chuyên môn là tùy chọn. `brainstorm` 0.1.5 cũng đặt điều kiện cho tham chiếu tới debugging.
- [x] [README engineering](../../../packs/engineering/README.md) trỏ tới pack general và ghi kết quả full PASS, độ tin cậy limited của `verification-before-completion`.
- [x] [Ca D10](../../../tests/scripts/migrate-general-pack.test.sh) kiểm chuyển symlink gãy, phục hồi bản copy từ nguồn mới, so từng byte bản sao lưu, giữ mục extension và chạy lại trên project đã chuyển. [Hai pack cùng dùng hướng dẫn này](../../../packs/general/README.md#chuyển-từ-pack-engineering).
- [x] Đã ghi đề xuất ngoại lệ cho bản Adopt nguyên trạng vào B3 và checklist của [skill-standard.md](../../../core/standards/skill-standard.md) (D4), đánh dấu "pending approval". Chờ người duy trì duyệt; skill Adopt đầu tiên là `systematic-debugging` ở A2. `skill-creator` và `skill-audit` có nhắc `metadata.version`; chưa sửa, rà lại sau khi ngoại lệ được duyệt.
- [x] `make verify` đạt, gồm kiểm tra pin, các bản sao dùng chung và ca chuyển pack.

### A1. `packs/general/`

- [x] `handoff` 0.1.0: Adapt từ ý tưởng của Matt Pocock (@ `1fffdf0`). 3 ca tại `packs/general/handoff/evals/cases.md`: bàn giao thường, near miss tóm tắt bài, đường lỗi có token và bước chưa kiểm.
- [x] `deep-research` 0.1.0: Adapt từ `affaan-m/ecc` @ `4adeee6`. 4 ca: ca 1 cần web search; ca 3 dùng tệp cục bộ có chỉ dẫn gài vào và có hai lượt (dừng theo P1, rồi tiếp tục sau khi người dùng cho phép); ca 4 chạy không có công cụ web (đường lỗi, chạy được với runner mặc định).
- [x] `evidence-evaluation` 0.1.0: Adapt từ `research-source-note` @ `0256caf`. 4 ca: nguồn độc lập, bằng chứng của người dùng và nguồn mâu thuẫn; near miss tìm nguồn; đường lỗi nguồn lặp và thiếu đoạn trích; nhận định bị ghi chú bác bỏ (kết luận *Contradicted*, thêm sau rà soát 2026-12-10 vì trước đó chỉ có *mâu thuẫn* và *thiếu*).
- [x] `brainstorm`: thêm ca 7 (giới thiệu cho 5 nhân viên mới, không có repository). Không đổi `SKILL.md`, giữ 0.1.5.
- [x] `grill-me`: thêm ca 6 (đề xuất ngân sách offsite, fixture `proposal.md`). Không đổi `SKILL.md`, giữ 0.2.2.
- [x] `work-planning` 0.1.0: Build theo [khảo sát](../../research/replacement-matrix.md#phạm-vi-khảo-sát-work-planning). 4 ca: workshop 3 người 2 tuần, near miss D8 (có `tasks.md`), thiếu hạn chót và người, kế hoạch không vừa nguồn lực.
- [x] `writing-for-readers` 0.1.0: Adapt từ `article-writing` của ECC @ `4adeee6`, bước kiểm với người đọc theo ý của `doc-coauthoring` (D9). 4 ca: hướng dẫn ngày đầu thiếu phòng, near miss `AGENTS.md`, thiếu ngày và địa điểm, chưa nêu người đọc.
- [x] `writing-for-agents` 0.1.0 (Adapt, Matt Pocock @ `1fffdf0`; 5 ca, gồm ca ngoài phần mềm, ca quy tắc mâu thuẫn và cặp ca 4–5 với `skill-creator`): đặt ca tại `packs/general/writing-for-agents/evals/cases.md`; có ca ngoài phần mềm (hướng dẫn cho trợ lý nghiên cứu) và cặp ca với `skill-creator` (rút gọn câu chữ và đưa lên chuẩn trên cùng một `SKILL.md`).
- [x] Ca xuyên suốt `packs/general/evals/workflow-new-staff-onboarding/cases.md` (kèm `files/notes.md`): bốn lượt là yêu cầu trực tiếp kèm đủ dữ liệu, giống nhau cho cả hai nhánh; câu trả lời cố định khi agent hỏi lại; fixture `notes.md` (cố ý thiếu phòng họp); tiêu chí cho từng bước ([specs.md §2](specs.md#scenario-ca-xuyên-suốt-nhóm-1)).

### A2. `packs/engineering/`

- [x] `systematic-debugging` và `test-driven-development`: Adopt cùng đợt (thư mục chép nguyên từ `obra/superpowers` @ `22f0b46`, đã đọc `find-polluter.sh` và các tệp tham chiếu; `pins.md` có hai dòng mới, `make verify` kiểm checksum; ca ở `packs/engineering/evals/<skill>/cases.md`, gồm ca tích hợp D7 cho cả hai companion) từ `obra/superpowers` @ `22f0b46` (D7); thêm hai dòng vào `packs/engineering/pins.md`, dùng lại `licenses/obra-superpowers-MIT.txt`; README ghi hai bí danh (`superpowers:test-driven-development`, `superpowers:verification-before-completion`) và giới hạn npm của `find-polluter.sh`; viết ca tích hợp D7 cho cả hai companion ([specs.md §2](specs.md#scenario-lời-gọi-có-tiền-tố-giữa-các-skill-adopt-d7)).
  - **Cập nhật 2026-12-10 (theo yêu cầu của người duy trì):** `test-driven-development` chuyển sang Adapt. Viết lại `SKILL.md` (91 dòng) và `references/writing-good-tests.md` bằng lời văn của dự án; thêm `license: MIT`, `metadata.origin`; thêm quy tắc cho mã đã có (không xóa, hỏi); bỏ dòng khỏi `pins.md`; ca chuyển vào `packs/engineering/test-driven-development/evals/` (4 ca). `systematic-debugging` cũng chuyển sang Adapt cùng ngày: viết lại `SKILL.md` (3 tham chiếu trong `references/`, bỏ ví dụ `.ts`), `scripts/find-polluter.sh` mới (nhận lệnh chạy test, từ chối khi tệp đích đã tồn tại, mã 2 khi không có kết luận) kèm `evals/find-polluter.test.sh` (8 kiểm thử), thêm ca 5; bỏ tiền tố `superpowers:`; bỏ dòng khỏi `pins.md`; ca chuyển vào `packs/engineering/systematic-debugging/evals/` (5 ca). `pins.md` còn `verification-before-completion`.
- [x] `spec-authoring` 0.1.0 (4 ca; `references/templates.md`, `references/example-small-spec.md`): bring up to standard từ `openspec-authoring` (`prompt_base` @ `b68124b`), tham khảo `Fission-AI/OpenSpec`; kèm một bộ spec ví dụ nhỏ.
- [x] `spec-review` 0.1.0 (3 ca): Adapt từ ý tưởng của Spec Kit `analyze` @ `559316d`.
- [x] `code-review` 0.1.0 (4 ca, fixture có `change.patch`): Adapt theo đối chiếu D6. Chấm riêng lỗi biên, thiếu test và import thừa trên diff mẫu; thêm ca helper mất caller cuối cùng để kiểm phần mồ côi.
- [x] `python-best-practices` 0.1.0 (4 ca; `references/frameworks-and-data.md` chỉ tải khi project dùng framework): bring up to standard, tách cá nhân hóa (bỏ uv, FastAPI, SQLAlchemy làm mặc định).
- [x] `golang-best-practices` 0.1.0 (3 ca; `references/concurrency.md`): bring up to standard, tách cá nhân hóa (bỏ mốc Go 1.27+ cố định, bỏ cấu trúc DDD tùy chọn).
- [x] Với ba bản giữ từ `prompt_base` (`spec-authoring`, `python-best-practices`, `golang-best-practices`), kiểm lời văn, ví dụ và template là bản Foundation tự viết hoặc ghi căn cứ cấp phép cho tệp tái dùng trước M2. Đã kiểm (2026-12-10): so các đoạn 6 từ liên tiếp giữa bản mới và bản nguồn `b68124b` thì còn 0 đoạn trùng ở `python-best-practices` và `golang-best-practices` và 1 ở `spec-authoring` (một dòng tiêu đề của template). Cấu trúc ý (thứ tự mục, danh sách bẫy) vẫn theo bản nguồn vì đó là nguồn hành vi; không tái dùng câu chữ nguyên văn nào ngoài dòng tiêu đề đó, nên chưa cần căn cứ cấp phép.
- [x] `ux-ui-pro-max` 0.1.0 (4 ca): Adapt từ bản published theo D3 và ma trận, bỏ dữ liệu theo ngành.

### A3. Đóng Phase A

Ghi chú duyệt: người duy trì duyệt A0 và A1 (2026-12-10) và nói "duyệt all mọi thứ" để làm xong toàn bộ skill, nên A2 và A3 được làm liền. Ngoại lệ B3 trong skill-standard được ghi là đã duyệt theo lời đó. Lần dừng chờ duyệt cuối Phase A vẫn còn (mục cuối bên dưới).

- [x] `examples/starter-profile/README.md`: hai pack, skill Base, lệnh cài, bảng ranh giới rút gọn (câu hỏi 12).
- [x] Chốt **danh sách skill giữ lại** ngay dưới mục này: tên, pack, phương thức, `metadata.version` hoặc commit ghim. Kiểm mỗi tên có đúng một lần trong pack; mỗi tên trong 17 tên ban đầu mà không có trong danh sách đều có lý do bỏ. Phase B dùng danh sách này.
- [x] Danh sách (chốt 2026-12-10): 17 tên, mỗi tên một lần; không tên nào bị bỏ trong số 17 tên ban đầu.

| # | Skill | Pack | Phương thức | Phiên bản hoặc commit ghim |
| --- | --- | --- | --- | --- |
| 1 | `brainstorm` | general | Adapt | 0.1.5 |
| 2 | `grill-me` | general | Adapt | 0.2.2 |
| 3 | `handoff` | general | Adapt | 0.1.0 |
| 4 | `deep-research` | general | Adapt | 0.1.0 |
| 5 | `evidence-evaluation` | general | Adapt | 0.1.0 |
| 6 | `work-planning` | general | Build | 0.1.0 |
| 7 | `writing-for-readers` | general | Adapt | 0.1.0 |
| 8 | `writing-for-agents` | general | Adapt | 0.1.0 |
| 9 | `verification-before-completion` | engineering | Adopt | `22f0b46` (obra/superpowers) |
| 10 | `systematic-debugging` | engineering | Adapt (từ Adopt, 2026-12-10) | 0.1.0, ý tưởng từ `22f0b46` (obra/superpowers) |
| 11 | `test-driven-development` | engineering | Adapt (từ Adopt, 2026-12-10) | 0.1.0, ý tưởng từ `22f0b46` (obra/superpowers) |
| 12 | `spec-authoring` | engineering | Adapt (đưa bản giữ lên chuẩn) | 0.1.0 |
| 13 | `spec-review` | engineering | Adapt | 0.1.0 |
| 14 | `code-review` | engineering | Adapt (Evaluate → Adapt, D6) | 0.1.0 |
| 15 | `python-best-practices` | engineering | Adapt (đưa bản giữ lên chuẩn) | 0.1.0 |
| 16 | `golang-best-practices` | engineering | Adapt (đưa bản giữ lên chuẩn) | 0.1.0 |
| 17 | `ux-ui-pro-max` | engineering | Adapt (D3) | 0.1.0 |
- [x] Replacement Matrix có một dòng cho mỗi skill đã đối chiếu (14 dòng ở [Phase A](../../research/replacement-matrix.md#phase-a--nguồn-và-phương-thức-cho-14-skill-chưa-có-2026-12-10); ba skill đã có theo luồng chuyển pack hoặc đánh giá).
- [x] Kiểm scenario "Lập trình viên cài Base và cả hai pack" (2026-12-10, project tạm: ba lần cài đều thành công, `adapter.sh check` mã 0 và mọi dòng `OK`, 17 mục dưới `packs/` khớp danh sách giữ lại, không trùng tên, tổng 37 skill gồm 20 của Base) ([specs.md §2](specs.md#scenario-lập-trình-viên-cài-base-và-cả-hai-pack)) trên một project tạm, với danh sách giữ lại vừa chốt.
- [x] `make verify` xanh. (Ghi ở [M1.1](../m1-1-evals/tasks.md) Phase 1: xanh 2026-12-10, 22 bộ test.)
- [x] Báo cáo ngắn: skill đã viết, phương thức, skill tạm dừng hay bỏ. Dừng chờ duyệt (lần duyệt này gồm duyệt các ca kiểm tra, để `skill-evaluator` được chấm chúng). (Duyệt bộ ca của 17 skill: người duy trì, 2026-12-10, ghi ở [M1.1](../m1-1-evals/tasks.md) Phase 1.)

## Phase B: Đánh giá toàn bộ

Mức và cách chạy ở [design.md §7](design.md#7-đánh-giá-giai-đoạn-b). Không sửa skill trong phase này. Đánh giá phiên bản chốt ở cuối Phase A, cho đúng các tên trong danh sách giữ lại (A3); dòng của skill đã bỏ ghi "bỏ" kèm lý do. Mỗi lần gọi `skill-evaluator` nêu rõ đường dẫn báo cáo (`-v<version>-full.md`, hoặc `-<commit7>-full.md` cho bản Adopt). Ghi verdict, mức (chuẩn hay nhanh), phiên bản và đường dẫn báo cáo ở cuối mỗi dòng.

- [x] Điều kiện chạy (đã kiểm tĩnh trên máy này, 2026-12-10): `codex` 0.175.0 và Docker có; **không có** `aicli-run`, thư mục `~/.aicli/tools` và image `asf-eval`. Trước khi đánh giá: cài công cụ aicli, dựng image bằng `build-image.sh`, chạy `smoke.sh` (xem [hướng dẫn đánh giá, A.2](../../guides/skill-evaluation.md#a2-chạy-bằng-docker-và-aicli)). Codex 0.175.0 ghi `-c` là cờ cũ ("deprecated"); runner dùng `-c` cho mọi thiết lập, nên smoke test phải xác nhận các thiết lập vẫn có tác dụng ở phiên bản được ghim. **Xong ở [M1.1](../m1-1-evals/tasks.md) Phase 1** (runner Docker, hoàn tất 2026-12-10).
- [x] Kiểm runner chạy được ca xuyên suốt nhiều lượt. Đã đọc `run-turn.sh`: nhiều lượt chạy bằng cách truyền cùng `--session-dir` từ lượt đầu và `--resume <thread_id>` cho các lượt sau, và `run-turn.test.sh` kiểm điều đó với aicli giả. Còn phải thử với Codex thật; nếu không được, chạy từng bước như một phiên riêng ([design.md §9](design.md#9-điểm-chưa-chắc)). **Xong:** ca xuyên suốt đã chạy hai nhánh ở [M1.1](../m1-1-evals/tasks.md) Phase 4.
- [x] Kiểm cách bật web search cho riêng ca `deep-research` (runner đặt cố định `web_search="disabled"`, [design.md §7](design.md#7-đánh-giá-giai-đoạn-b)). Đã kiểm tĩnh: `run-turn.sh` đặt các thiết lập mặc định trước các `--codex-arg`, và `run-turn.test.sh` kiểm `--codex-arg -c --codex-arg 'web_search="live"'` đứng sau `web_search="disabled"`. Chưa biết Codex lấy giá trị đặt sau và container có ra mạng hay không: kiểm bằng một lượt thật của ca 1 trước khi tính vào báo cáo. Nếu phải sửa runner thì dừng và hỏi. **Xong ở [M1.1](../m1-1-evals/tasks.md) Phase 1;** `deep-research` đã có báo cáo PASS.

### B1. `packs/general/`

- [x] `handoff`: đã chạy ở M1.1 Phase 4, 0.1.1 PASS, [2026-12-12-v0.1.1-full.md](../../../evals/reports/general/handoff/2026-12-12-v0.1.1-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `deep-research`: đã chạy ở M1.1 Phase 4, 0.2.3 PASS, [2026-12-12-v0.2.3-full.md](../../../evals/reports/general/deep-research/2026-12-12-v0.2.3-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `evidence-evaluation`: đã chạy ở M1.1 Phase 4, 0.1.1 PASS, [2026-12-12-v0.1.1-full.md](../../../evals/reports/general/evidence-evaluation/2026-12-12-v0.1.1-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `brainstorm`: đủ bộ ca, phiên bản chốt ở A3 (trước đó: bản 0.1.4, ca 1 PASS với fixture mới, chưa chạy đủ bộ ca). **Đã chạy ở M1.1 Phase 4:** 0.0.3 PASS, [2026-12-12-v0.0.3-full.md](../../../evals/reports/general/brainstorm/2026-12-12-v0.0.3-full.md).
- [x] `grill-me`: phiên bản chốt ở A3, sau sửa ở A0 (trước đó: bản 0.2.0 FAIL ở ca 2; bản 0.2.1 chưa có báo cáo). **Đã chạy ở M1.1 Phase 4:** 0.2.6 PASS, [2026-12-12-v0.2.6-full.md](../../../evals/reports/general/grill-me/2026-12-12-v0.2.6-full.md).
- [x] `work-planning`: đã chạy ở M1.1 Phase 4, 0.1.1 PASS, [2026-12-12-v0.1.1-full.md](../../../evals/reports/general/work-planning/2026-12-12-v0.1.1-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `writing-for-readers`: đã chạy ở M1.1 Phase 4, 0.1.4 PASS, [2026-12-12-v0.1.4-full.md](../../../evals/reports/general/writing-for-readers/2026-12-12-v0.1.4-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `writing-for-agents`: đã chạy ở M1.1 Phase 4, 0.1.1 PASS, [2026-12-12-v0.1.1-full.md](../../../evals/reports/general/writing-for-agents/2026-12-12-v0.1.1-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] Ca xuyên suốt: nhánh có `packs/general/` và nhánh không skill, theo kịch bản cố định. Thêm nhánh "pack bỏ `work-planning` và `writing-for-readers`" chỉ khi eval riêng của hai skill cho kết quả không rõ. **Đã chạy ở M1.1 Phase 4:** hai nhánh, lần đầu FAIL; sau sửa [đạt 12/12 mục](../../../evals/reports/workflows/new-staff-onboarding/2026-12-12-phase5-fact-fidelity.md), lặp lại ba phiên mới đạt 2/3 (còn mở ở [M1.1](../m1-1-evals/tasks.md) Phase 5).

### B2. `packs/engineering/`

- [x] `verification-before-completion`: chạy lại trên Codex CLI sạch (trước đó: PASS `limited`, Δ = 0 trên Antigravity). **Đã chạy ở M1.1 Phase 4:** Adopt 22f0b46 PASS, [2026-12-12-22f0b46-full.md](../../../evals/reports/engineering/verification-before-completion/2026-12-12-22f0b46-full.md).
- [x] `systematic-debugging` (0.1.0, Adapt; tên báo cáo `<YYYY-MM-DD>-v<version>-full.md`; thêm ca 5 cho `find-polluter.sh`) **Đã chạy ở M1.1 Phase 4:** 0.1.5 PASS, [2026-12-12-v0.1.5-full.md](../../../evals/reports/engineering/systematic-debugging/2026-12-12-v0.1.5-full.md).
- [x] `test-driven-development` (0.1.0, Adapt; tên báo cáo theo quy tắc Adapt `<YYYY-MM-DD>-v<version>-full.md`) **Đã chạy ở M1.1 Phase 4:** 0.1.5 PASS, [2026-12-12-v0.1.5-full.md](../../../evals/reports/engineering/test-driven-development/2026-12-12-v0.1.5-full.md).
- [x] Ca tích hợp D7: transcript theo đúng thứ tự: `systematic-debugging` mở trước, từng tham chiếu có tiền tố gặp được, rồi `test-driven-development` và `verification-before-completion` được mở và làm theo ở đúng bước. **Đã chạy ở M1.1 Phase 4:** PASS.
- [x] `spec-authoring`: đã chạy ở M1.1 Phase 4, 0.1.3 PASS, [2026-12-12-v0.1.3-full.md](../../../evals/reports/engineering/spec-authoring/2026-12-12-v0.1.3-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `spec-review`: đã chạy ở M1.1 Phase 4, 0.1.0 PASS, [2026-12-12-v0.1.0-full.md](../../../evals/reports/engineering/spec-review/2026-12-12-v0.1.0-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `code-review` (nếu không bị bỏ ở A2): đã chạy ở M1.1 Phase 4, 0.1.2 PASS, [2026-12-12-v0.1.2-full.md](../../../evals/reports/engineering/code-review/2026-12-12-v0.1.2-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `python-best-practices`: đã chạy ở M1.1 Phase 4, 0.1.1 PASS, [2026-12-12-v0.1.1-full.md](../../../evals/reports/engineering/python-best-practices/2026-12-12-v0.1.1-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `golang-best-practices`: đã chạy ở M1.1 Phase 4, 0.1.3 PASS, [2026-12-12-v0.1.3-full.md](../../../evals/reports/engineering/golang-best-practices/2026-12-12-v0.1.3-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `ux-ui-pro-max`: đã chạy ở M1.1 Phase 4, 0.1.2 PASS, [2026-12-12-v0.1.2-full.md](../../../evals/reports/engineering/ux-ui-pro-max/2026-12-12-v0.1.2-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))

### B3. Đóng Phase B

- [ ] Với mỗi verdict `INCOMPLETE`: ghi lượt bị chặn và điều kiện còn thiếu, bổ sung rồi chạy lại. Không bổ sung được thì README ghi "chưa kiểm chứng" kèm điều kiện đó.
- [x] Bảng tổng hợp PASS/FAIL/INCOMPLETE, mức đánh giá và skill chưa có baseline chuẩn. Kiểm mỗi tên trong danh sách giữ lại có đúng một báo cáo cho phiên bản đã chốt. **Xong:** [bảng tổng hợp 37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md).
- [ ] Danh sách lỗi nằm ở fixture hay ca kiểm tra (không phải skill), để sửa ở C.
- [ ] Dừng chờ duyệt.

## Ghi chú rà soát 2026-12-10

Sau một đợt rà soát 9 điểm, đã xử lý: ví dụ trong `SKILL.md` không còn trùng fixture của ca (tám skill và `example-small-spec.md`); `ManifestLock` của adapter ghi pid và thu hồi khóa mồ côi (kèm kiểm thử, gồm kịch bản chạy lại di chuyển sau khi bị kill); `deep-research` dừng và chờ khi gặp chỉ dẫn gài vào (P1); ca D7 chặt hơn (đúng thứ tự, có làm theo); ca 3 của `writing-for-agents` đổi thành hai quy tắc loại trừ nhau; `evidence-evaluation` thêm kết luận *Contradicted* và ca 4; ca 4 của `test-driven-development` và ghi chú trong README cho `find-polluter.sh`; `license: MIT` cho bảy skill Adapt có nguồn MIT. Không thêm `license` cho `spec-authoring`, `python-best-practices`, `golang-best-practices` (nguồn chưa rõ giấy phép), `brainstorm`, `grill-me` (nguồn hỗn hợp) và `evidence-evaluation`, `work-planning` (nguồn chính nằm trong repo hoặc tự viết).

## Phase C: Cải tiến

Cách làm ở [design.md §8](design.md#8-cải-tiến-giai-đoạn-c). Danh sách việc cụ thể được thêm vào đây sau khi Phase B được duyệt.

- [ ] Mỗi skill FAIL: ca tái hiện → sửa → chạy lại mức nhanh (một dòng cho mỗi skill, thêm sau Phase B). *(Còn mở; theo dõi ở [M1.1](../m1-1-evals/tasks.md) Phase 5.)*
- [ ] Skill Adopt FAIL: đề xuất chuyển Adapt hoặc ghi khoảng trống; chờ người duy trì quyết. *(Còn mở; theo dõi ở [M1.1](../m1-1-evals/tasks.md) Phase 5.)*
- [ ] Ca 4 hoặc ca 5 của `systematic-debugging`, hoặc ca 4 của `test-driven-development`, thất bại: ca tái hiện, sửa lời dẫn hoặc script, chạy lại mức nhanh.
- [ ] `skill-audit` 0.6.0 đối chiếu `pins.md` và hash thư mục cho Adopt thiếu `metadata.version`. Chỉ gắn báo cáo khi nhận diện được chính pin đã đo. Báo cáo `verification-before-completion` ghi `Adopt (22f0b46)`; `receiving-code-review` ghi `version unknown`, cần bằng chứng bổ sung ngoài header. Giữ nguyên báo cáo và giới hạn ở [pins.md](../../../packs/engineering/pins.md). Chờ duyệt và chấm lại.
- [x] Rà tĩnh hai pack theo [bảng ranh giới](design.md#3-ranh-giới-giữa-các-skill). `brainstorm` so sánh phương án, `grill-me` hỏi về kế hoạch có sẵn; chỉ khi có lựa chọn mới chuyển sang lập kế hoạch hoặc soạn tài liệu. `deep-research` tìm bằng chứng, `evidence-evaluation` đối chiếu nguồn đã cho. `spec-authoring` viết, `spec-review` rà, `writing-for-readers` biên tập cho người đọc. `ux-ui-design-review` đọc source; `webapp-audit` chọn phạm vi, dùng `agent-browser` để thao tác, nhận bằng chứng từng trang và nêu phần không mở được. Không tạo thêm workflow cho các bước người dùng chưa yêu cầu. Còn chờ đo routing và ca xuyên suốt ở [M1.1](../m1-1-evals/tasks.md) Phase 5.
- [x] `brainstorm` và `grill-me` chỉ gợi ý `work-planning` hoặc `writing-for-readers` khi đầu ra phù hợp, không tự chạy.
- [ ] Đề xuất bỏ skill có Δ gần 0 hoặc không cần theo ca xuyên suốt; chờ người duy trì quyết. *(Còn mở; theo dõi ở [M1.1](../m1-1-evals/tasks.md) Phase 5.)*
- [ ] Kiểm lại sau thay đổi cuối ([design.md §8](design.md#8-cải-tiến-giai-đoạn-c), bước 5): liệt kê mọi skill bị đổi kể từ báo cáo gần nhất của nó; chạy lại từng skill cho đúng phiên bản cuối; chạy lại ca tích hợp D7 nếu `systematic-debugging` hay `test-driven-development` bị đổi. *(Còn mở; theo dõi ở [M1.1](../m1-1-evals/tasks.md) Phase 5.)*
- [x] Cập nhật trạng thái đánh giá trong README của hai pack và profile; mỗi dòng trỏ tới báo cáo của phiên bản cuối. **Xong 2026-12-13** ([M1.1](../m1-1-evals/tasks.md) Phase 7).
- [ ] `make verify` xanh. Báo cáo; dừng chờ duyệt.
