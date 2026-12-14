# Roadmap — Agent Skills Foundation

| | |
| --- | --- |
| Phục vụ | [VISION](VISION.md) mục 5, Expected Deliverables: "Prioritized Migration Roadmap". Thứ tự các chặng bám theo Success Criteria của VISION mục 5 và cấu trúc đích ở mục 3. |
| Ngày lập | 2026-12-08; viết lại theo mốc cùng ngày |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08), bản viết lại theo mốc, kể cả thứ tự extension (chặng D) trước pack (chặng F). Cập nhật ngày 2026-12-10 theo yêu cầu của người duy trì: làm rõ chặng B trước đó chỉ là tạm chưa làm (không phải bỏ luôn, không coi là xong; nay mở lại ở M1.1) và sắp xếp phần còn lại của M1 theo chuỗi tuần tự có cổng M1.1–M1.4 (OpenSpec của [M1.1](openspecs/m1-1-evals/proposal.md) **đã duyệt** ngày 2026-12-10; M1.2–M1.4 đang **chờ duyệt**). Các câu hỏi còn mở ở [mục 6](#6-câu-hỏi-cho-người-duy-trì) chờ trả lời trước khi bắt đầu chặng liên quan. OpenSpec của từng chặng: xem [mục 3](#3-m1-các-chặng-theo-thứ-tự) (đã duyệt 2026-12-08). |
| Quan hệ với `AGENTS.md` | Bảng Lộ trình trong [`AGENTS.md`](../AGENTS.md) ghi các bước đã và đang làm, và người duy trì là người cập nhật nó. Tài liệu này chỉ đề xuất các bước **tiếp theo**. Khi người duy trì duyệt một chặng, chặng đó mới thành một bước trong bảng của `AGENTS.md`. |
| Thay đổi so với bản trước | Bản trước sắp theo việc còn dở (G0–G6), không có điểm "dùng được" hay "release". Bản này đi từ con số 0 đến release bằng 3 mốc. Nội dung các giai đoạn G0–G6 được giữ, chuyển vào các chặng A–G (bảng ở [Đối chiếu với bản trước](#đối-chiếu-với-bản-trước)). |

## 1. Các mốc

| Mốc | Tên | Xong khi | Trạng thái |
| --- | --- | --- | --- |
| **M0** | Nền móng | VISION, 4 standard, 20 skill (qua `skills-ref validate`, có ca kiểm tra), adapter cho agent đầu tiên | **Xong** (theo hiện trạng bên dưới) |
| **M1** | Dùng được cho một lập trình viên | Người duy trì cài được Foundation vào một project thật bằng `README.md`, trên cả 3 agent (Claude Code, Codex CLI, Antigravity; Claude Code được chấp nhận không cần validate thêm, xem chặng C), dùng được skill, và tự thêm skill riêng mà không sửa `core/` và `skills/`. Cấu trúc đích ở VISION mục 3 có đủ phần cần thiết | Chưa xong: chặng A, C, D đã đóng; phần còn lại (B, E, F, G) theo chuỗi M1.1–M1.4 (M1.1 đã duyệt; M1.2–M1.4 chờ duyệt) |
| **M2** | Release `v0.1.0` | Mọi thứ của M1, cộng quy trình phát hành: `CHANGELOG.md`, `SECURITY.md`, `CONTRIBUTING.md`, chính sách phiên bản, và một tag | Chưa bắt đầu |
| (sau M2) | Bảo trì định kỳ | `skill-audit` định kỳ, theo dõi thay đổi của đặc tả Agent Skills và `skills-ref` | Không có điểm kết thúc |

Người duy trì chọn M1 gồm toàn bộ cấu trúc ở VISION mục 3 (`packs/`, `examples/`, catalog), không chỉ phần tối thiểu (2026-12-08).

**Mục tiêu của M1 (người duy trì, 2026-12-08):** dùng Foundation để xây một project mới từ ban đầu, làm thử nghiệm thật đầu tiên. Project thử nghiệm nằm ngoài repository này; thông tin về nó không thuộc tài liệu của Foundation.

## 2. Hiện trạng (M0, 2026-12-08)

**Đã có**

- 4/4 standard trong `core/standards/` (skill, rule, knowledge, memory).
- 20/20 skill của capability catalog ở VISION mục 4: Skill Engineering 6, Project Intelligence 7, Memory & Knowledge 7. Cả 20 skill qua `skills-ref validate` và có ca kiểm tra.
- Audit `prompt_base` ([prompt-base-audit.md](research/prompt-base-audit.md)): chỉ giữ 8 skill, còn lại tự xây lại.
- Adapter `adapters/adapter.sh` cài skill vào project đích. `Codex CLI` và `Antigravity` là `supported`; `Claude Code` là `blocked/unverified` (thiếu xác thực cô lập); đã bỏ `Gemini CLI`.
- Đánh giá vòng đời thủ công: [repository-lifecycle-assessment.md](research/repository-lifecycle-assessment.md) (đã duyệt 2026-12-08).

**Chưa có** (so với VISION mục 3 và mục 5)

- Giai đoạn "nền repository": `README.md`, `LICENSE`, `Makefile` với `verify`, CI.
- Báo cáo PASS cho phiên bản hiện tại của bất kỳ skill nào; 5 OpenSpec chưa đóng.
- `extensions/`, `examples/`, `packs/`, `core/policies/`, `core/schemas/`, `core/templates/`.
- Cơ chế profile; cách ghim, cập nhật và rollback published skill.

### Expected Deliverables của VISION mục 5

| Deliverable | Hiện trạng | Chặng |
| --- | --- | --- |
| Current Architecture Assessment | Có: [prompt-base-audit.md](research/prompt-base-audit.md) | — |
| Research & Evidence Report | Rải rác trong 23 file `docs/research/*-comparison.md` | G (M1.4) |
| Core vs Extension Boundary | Mới có bảng phân loại trong audit và quy tắc 5 của `AGENTS.md` | D |
| Foundational Skills Catalog | Có skill, chưa có trang catalog | G (M1.4) |
| Published Skills Replacement Matrix | Bản đầu: 9 skill nhóm Replace trong audit, chưa đối chiếu xong | F (M1.1) |
| Skill Development & Maintenance Lifecycle | Có standard và 6 skill, chưa có tài liệu mô tả toàn vòng đời | G (M1.4) |
| Extension Architecture | Chưa có | D |
| Project Intelligence Specification | Có: [OpenSpec](openspecs/project-intelligence/proposal.md) | B (đóng ở M1.1) |
| Rule Management Specification | Có: [rule-standard.md](../core/standards/rule-standard.md) | — |
| Memory & Knowledge Architecture | Có: 2 standard và [OpenSpec](openspecs/memory-knowledge/proposal.md) | B (đóng ở M1.1) |
| Cross-agent Compatibility Strategy | Có (đã duyệt): [cross-agent-compatibility.md](architecture/cross-agent-compatibility.md) | C |
| Evaluation Framework | Có: [skill-evaluation.md](guides/skill-evaluation.md) và `skill-evaluator` | B (đóng ở M1.1) |
| Target Repository Structure | Mới có đề xuất trong VISION mục 3 | G (M1.4) |
| Prioritized Migration Roadmap | Tài liệu này | — |

## 3. M1: các chặng, theo thứ tự

Mỗi lúc chỉ làm một chặng (`AGENTS.md`, quy tắc 4). Thứ tự theo phụ thuộc: chặng trước bảo vệ các chặng sau.

**Thứ tự làm (người duy trì, 2026-12-08):** A → C → **bắt đầu thử nghiệm trên project mới** → xen với B, D, E, F, G. "Xen" nghĩa là mỗi lượt vẫn chỉ một việc; thử nghiệm không đợi B, D hay F xong. Mỗi vướng mắc ghi từ thử nghiệm đi vào chặng phù hợp (sửa skill thì qua `skill-improvement`, thiếu cơ chế extension thì vào D).

**Cập nhật thứ tự phần còn lại (người duy trì, 2026-12-10):** sau khi A, C, D đã đóng, phần còn lại của M1 đi **tuần tự có cổng** qua 4 bước: **[M1.1](openspecs/m1-1-evals/proposal.md)** (mở lại chặng B trong phạm vi 37 skill, kiểm hạ tầng eval và phần kiểm chứng của chặng F) → **[M1.2](openspecs/m1-2-example-trial/spec.md)** (thử `examples/` trên agent thật) → **[M1.3](openspecs/m1-3-real-project-trial/spec.md)** (thử trên project thật qua giai đoạn 1–4) → **[M1.4](openspecs/m1-4-newcomer-guide/spec.md)** (chặng G, tài liệu và thử onboarding từ môi trường sạch), rồi mới sang M2. OpenSpec của M1.1 **đã duyệt** (2026-12-10); M1.2–M1.4 đang **chờ duyệt**.

### A. Cổng kỹ thuật (nền repository)

- **OpenSpec:** [repository-foundation](openspecs/repository-foundation/spec.md) (đã duyệt 2026-12-08).
- **Phục vụ:** VISION mục 6 (cổng Engineering), mục 5 Core Objective "Hạn chế … over-engineering".
- **Việc:**
  1. `Makefile` với target `verify`: chạy `skills-ref validate` cho mọi skill, mọi `evals/*.test.sh`, `adapters/tests/adapter.test.sh`, và kiểm các bản sao script dùng chung bằng `sha256sum` (B7).
  2. `LICENSE` (người duy trì chọn loại giấy phép).
  3. Nếu repo có remote: một bước CI chạy `make verify`. Nếu không, bỏ.
- **Lý do đứng đầu:** nhỏ, và mọi chặng sau (sửa skill, thêm extension, thêm pack) cần biết mình có làm hỏng gì không.
- **Xong khi:** `make verify` chạy xanh trên repo sạch; một lỗi cố ý (ví dụ làm lệch một bản sao script) bị bắt.

### B. Đóng nợ chất lượng (trước đây G1)

- **Trạng thái:** ngày 2026-12-08, người duy trì quyết định **tạm chưa làm chặng B** (không chặn D và E, không coi là xong, chứ không phải bỏ hẳn). Ngày 2026-12-10, chặng B được mở lại trong **[M1.1](openspecs/m1-1-evals/proposal.md)** (đã duyệt, 2026-12-10) với phạm vi mở rộng thành 37 skill (20 skill base + 17 skill của hai pack `general` và `engineering`).

- **OpenSpec:** 5 OpenSpec hiện có (`docs/openspecs/*/tasks.md`), được theo dõi và đóng tập trung qua [m1-1-evals](openspecs/m1-1-evals/proposal.md).
- **Phục vụ:** VISION mục 5, Architecture Requirements 6 (Evaluation), Core Objective "Chuẩn hóa quá trình … evaluate, improve".
- **Việc (theo thứ tự):**
  1. `skill-evaluator` đạt trước, vì nó là công cụ chấm cho mọi skill khác.
  2. `skill-creator` và `skill-discovery`, rồi đóng Skill Engineering P0.
  3. `skill-improvement`, `skill-audit`, `skill-composition`, rồi đóng P1 và P2.
  4. 7 skill Project Intelligence và 7 skill Memory & Knowledge, rồi đóng hai OpenSpec này.
  5. Xử lý các phát hiện mức "Vừa" còn mở trong [skill-library-review-2026-12-08.md](research/skill-library-review-2026-12-08.md).
- **Ai làm:** người duy trì chạy đánh giá trong phiên sạch. Agent sửa skill theo báo cáo, qua `skill-improvement`.
- **Xong khi:** đạt cổng của [M1.1](openspecs/m1-1-evals/specs.md) (mỗi skill có báo cáo cho phiên bản cuối với verdict PASS, hoặc quyết định riêng của người duy trì với skill FAIL/INCOMPLETE sau vòng sửa) và 5 OpenSpec đã đóng.

### C. Cả 3 agent chạy được (trước đây G0)

- **OpenSpec:** [cross-agent-adapters](openspecs/cross-agent-adapters/proposal.md) (đã có).
- **Phục vụ:** VISION mục 5, Architecture Requirements 5 (Adapters), Core Objective "Đảm bảo tính tương thích giữa nhiều coding agent".
- **Việc:** nốt Phase 3–7 của [tasks.md](openspecs/cross-agent-adapters/tasks.md) cho `Codex CLI` và `Antigravity` (đã `supported`).
- **Claude Code (người duy trì quyết định 2026-12-08):** **bỏ qua test thực tế trên Claude Code và bỏ qua việc kiểm báo cáo PASS**; coi phần Claude Code của chặng C là đạt. Không dựng xác thực cô lập, không chạy lại smoke test D13, không đòi báo cáo cho cặp (Claude Code, phạm vi). Đây là quyết định chấp nhận rủi ro, không phải bằng chứng: bảng [tương thích](architecture/cross-agent-compatibility.md) vẫn ghi `blocked/unverified`, vì lần smoke test 2026-12-08 mới xác minh được việc tìm, nạp skill, đọc `references/` và chạy `scripts/store.sh`; **việc nạp quy tắc của project chưa được xác minh**. `README.md` (chặng G) phải ghi rõ giới hạn này cho Claude Code.
- **Trạng thái (2026-12-08):** việc còn mở của tasks.md chỉ liên quan Claude Code và đã được bỏ qua theo quyết định trên. `Codex CLI` và `Antigravity` đã `supported`. **Chặng C đã đóng** (người duy trì xác nhận, 2026-12-08), với Claude Code được chấp nhận ở trạng thái `blocked/unverified` mà không validate thêm.
- **Xong khi:** `Codex CLI` và `Antigravity` `supported` ở phạm vi `project` (đã đạt), và quyết định về Claude Code ở trên đã được ghi vào tasks.md của Cross-agent Adapters. Hai mục chưa tích của tasks.md liên quan tới Claude Code (báo cáo cho mỗi cặp, cổng đóng D14) được ghi chú là bỏ qua theo quyết định này.

### D. Extension (trước đây G2)

- **OpenSpec:** [extensions](openspecs/extensions/proposal.md) (đã duyệt 2026-12-08).
- **Phục vụ:** VISION mục 2 (Layer 3), mục 4 (Bốn phương thức mở rộng), mục 5 (deliverable "Extension Architecture", "Core vs Extension Boundary"); Success Criteria 1.
- **Việc:**
  1. OpenSpec mới: định dạng một extension (skills, knowledge, rules, preferences, memory, evals, như ví dụ `investment-extension` ở VISION mục 4), cách áp bốn phương thức Adopt / Configure / Extend / Create, và cách xử lý trùng tên với skill của base.
  2. Tài liệu Core vs Extension Boundary.
  3. `core/policies/`: đưa các quy tắc an toàn R1–R4 vào base (audit đã xếp chúng vào nhóm Core).
  4. Quyết định về profile: cơ chế riêng, hay một tập extension được chọn.
  5. Nối với adapter (design đã có phần nhận thư mục skill của extension, cờ `--source`).
  6. `extensions/README.md`.
- **Lát cắt:** một extension mẫu nhỏ (1 skill, 1 file rules, 1 file knowledge), cài qua adapter, không sửa `core/` và `skills/`.
- **Trạng thái (2026-12-08):** Phase 1–3 đã làm (`extensions/example/`, `extensions/README.md`, `docs/architecture/core-vs-extension-boundary.md`, `core/policies/safety-policies.md`; `make verify` quét cả `extensions/*/skills`). **Chặng D đã đóng** (người duy trì duyệt, 2026-12-08). Hai việc không làm, ghi trong [tasks.md](openspecs/extensions/tasks.md): chưa thử trên agent nào việc project tham chiếu `rules/` và `knowledge/` của extension; chưa có người chưa thấy repo làm theo `extensions/README.md` (kiểm được ở chặng E).
- **Xong khi:** `extensions/README.md` hướng dẫn được người khác tạo extension đầu tiên, và lát cắt chạy được trên ít nhất một agent. Lát cắt đã chạy trên Codex CLI; phần "người khác" chưa được kiểm (xem trạng thái).

### E. Dùng thử thật (trước đây một phần G3)

- **OpenSpec:** [examples-and-trial](openspecs/examples-and-trial/proposal.md) (đã duyệt 2026-12-08).
- **Phục vụ:** VISION mục 3 (`examples/`), Success Criteria 1 và 2.
- **Việc:**
  1. `examples/developer-profile/`, `examples/research-profile/`: hai profile dựng hoàn toàn bằng extension.
  2. `examples/project-context/`: chạy chuỗi `project-bootstrap` → `project-analysis` → `rule-discovery` → `knowledge-management` trên một repo mẫu.
  3. Dùng Foundation để **xây một project mới từ ban đầu** (người duy trì, 2026-12-08; **bắt đầu sau chặng A và C**, không đợi cả chặng E; chặng E chỉ đóng khi thử nghiệm đạt điều kiện bên dưới): đi từng giai đoạn của vòng đời, ghi lại những chỗ skill hoặc standard không đủ dùng, rồi đưa phản hồi vào `skill-improvement`. Việc đầu tiên với một project chưa có mã là Vision, Problem và nền repository; chuỗi `project-bootstrap` → `project-analysis` chỉ áp dụng khi đã có mã.
  4. Nếu được duyệt: skill `repository-lifecycle` ([OpenSpec](openspecs/repository-lifecycle/proposal.md)), dùng chính project này làm ca thử.
- **Trạng thái (2026-12-08; cập nhật 2026-12-10):** chặng E đã bắt đầu. Đợt 1 dùng Antigravity; Foundation đã cài vào project thử nghiệm; nhật ký ở [docs/research/trials/](research/trials/2026-12-08-trial.md). Chờ người duy trì chạy giai đoạn 1–2. `examples/project-context/` đã viết và duyệt (repo mẫu, `setup.sh`, README); `examples/developer-profile/` và `examples/research-profile/` đã viết và duyệt (chưa chạy trên agent). Theo chuỗi mới, phần thử `examples/` trên agent chuyển vào [M1.2](openspecs/m1-2-example-trial/spec.md), phần chạy tiếp project thật chuyển vào [M1.3](openspecs/m1-3-real-project-trial/spec.md), đều chờ duyệt sau M1.1.
- **Xong khi:** chuỗi project-context chạy hết trên repo mẫu (Success Criteria 2); project thử nghiệm đã đi qua ít nhất các giai đoạn 1–4 của vòng đời bằng Foundation, kèm danh sách vướng mắc đã ghi; một profile dựng được chỉ bằng extension (Success Criteria 1).

### F. Shared Capabilities và Published Skills (trước đây G4)

- **OpenSpec:** [published-skills](openspecs/published-skills/proposal.md) (đã duyệt 2026-12-08).
- **Phục vụ:** VISION mục 2 (Layer 2), mục 3 (`packs/`), Core Objective "Ưu tiên tái sử dụng các published skills", Success Criteria 3.
- **Việc:**
  1. Chốt Replacement Matrix: đối chiếu 9 skill nhóm Replace trong audit với published skill thực tế, bằng `skill-discovery`.
  2. Cách ghim phiên bản (commit), cập nhật và rollback published skill; dùng lại manifest D11 của adapter nếu phù hợp.
  3. `packs/`: chỉ tạo pack khi đã có skill thật để đặt vào. Ứng viên từ audit: `python-best-practices`, `golang-best-practices`, `brainstorm`, `openspec-authoring`. Mỗi skill phải qua standard và có báo cáo PASS.
- **Trạng thái (2026-12-10):** phần kiểm chứng published skills (Replacement Matrix, ghim/cập nhật/rollback thật) và đánh giá 17 skill của hai pack chuyển vào [M1.1](openspecs/m1-1-evals/proposal.md) (đã duyệt, 2026-12-10).
- **Xong khi:** thêm, thay hoặc cập nhật một published skill mà không phá hệ thống, có bằng chứng từ một lần thay thật (Success Criteria 3).

### G. Tài liệu giới thiệu và deliverable còn lại (trước đây G3 và G5)

- **OpenSpec:** [onboarding-docs](openspecs/onboarding-docs/spec.md) (đã duyệt 2026-12-08).
- **Phục vụ:** VISION mục 3 (`README.md`), mục 5 Expected Deliverables, Success Criteria 1.
- **Việc:**
  1. `README.md`: Foundation là gì, cài thế nào cho từng agent, dùng 5 skill đầu tiên ra sao, thêm skill riêng ra sao, gỡ thế nào.
  2. Trang catalog 20 skill: nhóm, priority, phiên bản, trạng thái đánh giá.
  3. Research & Evidence Report: một trang tổng hợp, trỏ tới các file comparison, không chép lại.
  4. Skill Development & Maintenance Lifecycle: vòng discover → create → evaluate → improve → audit → compose, trỏ tới skill và standard.
  5. Target Repository Structure: cấu trúc thật sau A–F, đối chiếu với VISION mục 3.
- **Trạng thái (2026-12-10):** thực hiện ở [M1.4](openspecs/m1-4-newcomer-guide/spec.md) (chờ duyệt), sau khi M1.3 xong.
- **Xong khi:** một người chưa từng thấy repo cài được và dựng được profile của mình chỉ bằng `README.md` và `examples/`, không sửa core. Mỗi deliverable ở mục 2 có một tài liệu đã được duyệt.

### Cổng của M1

M1 xong khi cả 7 chặng A–G xong (tức A, C, D đã đóng và chuỗi M1.1–M1.4 hoàn thành) **và** người duy trì làm được cả 3 việc sau, bằng tài liệu trong repo mà không cần ai chỉ:

1. Cài Foundation vào một project thật, trên từng agent trong ba agent (Claude Code chỉ cần cài chạy được, không cần smoke test cô lập).
2. Dùng Foundation để xây một project mới từ ban đầu, ít nhất qua các giai đoạn 1–4 của vòng đời.
3. Thêm một skill riêng qua extension mà không sửa `core/` và `skills/`; `make verify` vẫn xanh.

## 4. M2: Release `v0.1.0`

- **OpenSpec:** [release-v0.1.0](openspecs/release-v0.1.0/spec.md) (đã duyệt 2026-12-08).
- **Phục vụ:** VISION mục 5, Success Criteria 4 ("duy trì tính đơn giản … tiến hóa theo các tiêu chuẩn Agent Skills mới").
- **Điều kiện trước (người duy trì, 2026-12-14):** [pre-release-hardening](openspecs/pre-release-hardening/proposal.md) (đã duyệt 2026-12-14, bản 2) phải đóng trước khi bắt đầu M2. Spec này chạy song song với M1.4. Nó sửa hợp đồng an toàn mà `SECURITY.md` sẽ hứa, sửa các skill đang trái hợp đồng đó, đo việc chọn skill khi nhiều skill cùng được cài, và ghi các giới hạn đã biết.
- **Việc:** `CHANGELOG.md`, `SECURITY.md` (cách báo lỗi, phạm vi an toàn của skill và script), `CONTRIBUTING.md`, chính sách phiên bản của Foundation (khác với `metadata.version` của từng skill), tag `v0.1.0`.
- **Xong khi:** `make verify` xanh trên commit được gắn tag, và người duy trì duyệt bản phát hành.

### Đối chiếu với bản trước

| Bản trước | Bản này |
| --- | --- |
| G0 Cross-agent Adapters | Chặng C |
| G1 Đóng nợ chất lượng | Chặng B |
| G2 Extension Architecture | Chặng D |
| G3 Onboarding và ví dụ | Chặng E (ví dụ) và G (`README.md`, catalog) |
| G4 Shared Capabilities | Chặng F |
| G5 Hoàn thiện deliverable | Chặng G |
| G6 Bảo trì định kỳ | Sau M2 |
| (chưa có) | Chặng A (cổng kỹ thuật) và M2 (release) |

## 5. Nguyên tắc sắp thứ tự

1. **Đóng việc dở trước khi mở việc mới.** Mỗi lúc chỉ làm một chặng (`AGENTS.md`, quy tắc 4).
2. **Chất lượng trước, mở rộng sau.** Một skill chưa có báo cáo PASS thì chưa thể dùng làm nền cho extension hay pack.
3. **Cổng kỹ thuật trước.** Chặng A đứng đầu vì nó rẻ và bảo vệ các chặng sau.
4. **Ưu tiên Success Criteria.** Tiêu chí đầu tiên ("người dùng mới xây bộ skill riêng mà không sửa core") cần cơ chế extension, nên extension (D) trước pack (F). Người duy trì đã chốt thứ tự này ngày 2026-12-08.
5. **Kiểm chứng bằng cái nhỏ trước khi nhân rộng** ([Do Smart Things](guides/do-smart-things.md)). Mỗi chặng bắt đầu bằng một lát cắt.
6. **Chỉ tạo khi cần** (VISION mục 3). Thư mục chỉ xuất hiện khi chặng tương ứng có nội dung thật.
7. **Vòng đời repository chỉ là tham chiếu.** [Ghi chú vòng đời](research/notes/repository-development-lifecycle.md) và [VISION mục 6](VISION.md) được điều chỉnh cho phù hợp với một repository chứa skill và standard, không phải một ứng dụng. Hạng mục không áp dụng (ví dụ ERD, API contract, nguyên mẫu giao diện) không được tính là thiếu.

## 6. Câu hỏi cho người duy trì

Đã trả lời:

- Thứ tự extension (D) trước pack (F): **đồng ý** (người duy trì, 2026-12-08).
- M1 gồm toàn bộ cấu trúc ở VISION mục 3: **đồng ý** (người duy trì, 2026-12-08).
- M1 phải chạy được trên cả Claude Code, Codex CLI và Antigravity: **đồng ý** (người duy trì, 2026-12-08).
- Claude Code coi là đạt, không cần validate thêm: **đồng ý** (người duy trì, 2026-12-08).
- Bắt đầu thử nghiệm trên project mới ngay sau chặng A và C, xen với các chặng còn lại: **đồng ý** (người duy trì, 2026-12-08).
- Chặng B tạm chưa làm (2026-12-08) không phải bỏ luôn, nay mở lại trong M1.1 (37 skill); phần còn lại của M1 đi tuần tự có cổng theo chuỗi M1.1 → M1.2 → M1.3 → M1.4 và sửa `ROADMAP.md` + `AGENTS.md` cho khớp: **đồng ý** (người duy trì, 2026-12-10).
- Với skill FAIL hoặc INCOMPLETE sau vòng sửa ở M1.1, người duy trì quyết riêng từng skill (bỏ khỏi pack, hoặc giữ kèm ghi "chưa kiểm chứng" và điều kiện): **đồng ý** (người duy trì, 2026-12-10).

Còn mở:

1. Profile nên là cơ chế riêng, hay chỉ là một tập extension được chọn? Câu trả lời quyết định phạm vi của chặng D.
2. ~~Chặng B có chặn chặng D không?~~ Không: chặng B tạm chưa làm để D bắt đầu ngay (người duy trì, 2026-12-08); nay mở lại ở M1.1 (2026-12-10).
3. Giấy phép (chặng A) là gì? Repo có remote để chạy CI không?
4. ~~Có thêm một dòng trỏ tới tài liệu này, và bước mới cho `repository-lifecycle`, vào bảng Lộ trình của `AGENTS.md` không?~~ Đã thêm bước 12 và 13 (người duy trì, 2026-12-08).
