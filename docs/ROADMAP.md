# Roadmap — Agent Skills Foundation

| | |
| --- | --- |
| Phục vụ | [VISION](VISION.md) mục 5, Expected Deliverables: "Prioritized Migration Roadmap". Thứ tự các giai đoạn bám theo Success Criteria của VISION mục 5. |
| Ngày lập | 2026-12-08 |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08), kể cả thứ tự G2 trước G4. Các câu hỏi còn mở ở [mục 4](#4-câu-hỏi-cho-người-duy-trì) chờ người duy trì trả lời trước khi bắt đầu giai đoạn liên quan. |
| Quan hệ với `AGENTS.md` | Bảng Lộ trình trong [`AGENTS.md`](../AGENTS.md) ghi các bước đã và đang làm, và người duy trì là người cập nhật nó. Tài liệu này chỉ đề xuất các bước **tiếp theo**. Khi người duy trì duyệt một giai đoạn, giai đoạn đó mới thành một bước trong bảng của `AGENTS.md`. |

## 1. Hiện trạng (2026-12-08)

**Đã có**

- 4/4 standard trong `core/standards/` (skill, rule, knowledge, memory).
- 20/20 skill của capability catalog ở VISION mục 4: Skill Engineering 6, Project Intelligence 7, Memory & Knowledge 7. Cả 20 skill đều qua `skills-ref validate` và có ca kiểm tra.
- Đã chốt việc audit `prompt_base` ([prompt-base-audit.md](research/prompt-base-audit.md)): chỉ giữ 8 skill, còn lại tự xây lại.

**Còn dở**

| Việc | Còn lại | Nguồn |
| --- | --- | --- |
| Cross-agent Adapters | Đã xong Phase 1–7 (chờ duyệt đóng): `Codex` & `Antigravity` `supported`, `Claude Code` `blocked/unverified` (thiếu auth cô lập), đã bỏ `Gemini CLI` (2026-12-08) | [tasks.md](openspecs/cross-agent-adapters/tasks.md) |
| Báo cáo đánh giá | Chưa skill nào có báo cáo PASS cho **phiên bản hiện tại** | [skill-library-review-2026-12-08.md](research/skill-library-review-2026-12-08.md) |
| Đóng 5 OpenSpec | Skill Engineering P0, P1, P2, Project Intelligence, Memory & Knowledge đều chỉ còn chờ báo cáo đánh giá đạt; Memory & Knowledge (bước 11) còn chờ duyệt bước | `docs/openspecs/*/tasks.md` |

**Chưa có** (so với cấu trúc ở VISION mục 3 và năng lực ở VISION mục 1)

- `README.md`, `extensions/`, `examples/`, `packs/`.
- `core/policies/`, `core/schemas/`, `core/templates/`.
- Cơ chế profile ("Configuration: nhiều profiles độc lập", VISION mục 1).
- Cách ghim phiên bản, cập nhật và rollback published skill (prompt-base-audit, mục 3, câu 7).

### Expected Deliverables của VISION mục 5

| Deliverable | Hiện trạng | Giai đoạn |
| --- | --- | --- |
| Current Architecture Assessment | Có: [prompt-base-audit.md](research/prompt-base-audit.md) | — |
| Research & Evidence Report | Rải rác trong 23 file `docs/research/*-comparison.md` | G5 |
| Core vs Extension Boundary | Mới có bảng phân loại trong audit và quy tắc 5 của `AGENTS.md` | G2 |
| Foundational Skills Catalog | Có skill, chưa có trang catalog | G3 |
| Published Skills Replacement Matrix | Bản đầu: 9 skill nhóm Replace trong audit, chưa đối chiếu xong | G4 |
| Skill Development & Maintenance Lifecycle | Có standard và 6 skill, chưa có tài liệu mô tả toàn vòng đời | G5 |
| Extension Architecture | Chưa có | G2 |
| Project Intelligence Specification | Có: [OpenSpec](openspecs/project-intelligence/proposal.md) | G1 (đóng) |
| Rule Management Specification | Có: [rule-standard.md](../core/standards/rule-standard.md) | — |
| Memory & Knowledge Architecture | Có: 2 standard và [OpenSpec](openspecs/memory-knowledge/proposal.md) | G1 (đóng) |
| Cross-agent Compatibility Strategy | Đã có (chờ duyệt đóng): [cross-agent-compatibility.md](architecture/cross-agent-compatibility.md) | G0 |
| Evaluation Framework | Có: [skill-evaluation.md](guides/skill-evaluation.md) và `skill-evaluator` | G1 (đóng) |
| Target Repository Structure | Mới có đề xuất trong VISION mục 3 | G5 |
| Prioritized Migration Roadmap | Tài liệu này | — |

## 2. Nguyên tắc sắp thứ tự

1. **Đóng việc dở trước khi mở việc mới.** Mỗi lúc chỉ làm một bước (`AGENTS.md`, quy tắc 4).
2. **Chất lượng trước, mở rộng sau.** Một skill chưa có báo cáo PASS thì chưa thể dùng làm nền cho extension hay pack.
3. **Ưu tiên Success Criteria.** Tiêu chí đầu tiên ("người dùng mới xây bộ skill riêng mà không sửa core") cần có cơ chế extension, nên làm extension (G2) trước pack (G4). Người duy trì đã chốt thứ tự này ngày 2026-12-08.
4. **Kiểm chứng bằng cái nhỏ trước khi nhân rộng** ([Do Smart Things](guides/do-smart-things.md)). Mỗi giai đoạn bắt đầu bằng một lát cắt.
5. **Chỉ tạo khi cần** (VISION mục 3). Thư mục chỉ xuất hiện khi giai đoạn tương ứng có nội dung thật.

## 3. Các giai đoạn đề xuất

### G0. Hoàn tất Cross-agent Adapters (đang làm)

- **Phục vụ:** VISION mục 5, Architecture Requirements 5 và deliverable "Cross-agent Compatibility Strategy".
- **Việc:** Phase 3 đến Phase 7 của [tasks.md](openspecs/cross-agent-adapters/tasks.md).
- **Xong khi:** đạt cổng đóng D14, tức mọi cặp (agent, phạm vi) là *supported*, hoặc từng cặp *unsupported* đã được người duy trì duyệt riêng.

### G1. Đóng nợ chất lượng

- **Phục vụ:** VISION mục 5, Architecture Requirements 6 (Evaluation), Core Objective "Chuẩn hóa quá trình … evaluate, improve".
- **Việc (theo thứ tự):**
  1. `skill-evaluator` đạt trước, vì nó là công cụ chấm cho mọi skill khác.
  2. `skill-creator` và `skill-discovery`, rồi đóng Skill Engineering P0.
  3. `skill-improvement`, `skill-audit`, `skill-composition`, rồi đóng P1 và P2.
  4. 7 skill Project Intelligence và 7 skill Memory & Knowledge, rồi đóng hai OpenSpec này.
  5. Xử lý các phát hiện mức "Vừa" còn mở trong [skill-library-review-2026-12-08.md](research/skill-library-review-2026-12-08.md). Hai phát hiện mức "Cao" đã được sửa.
- **Ai làm:** người duy trì chạy đánh giá trong phiên sạch. Agent sửa skill theo báo cáo, thông qua `skill-improvement`.
- **Xong khi:** cả 20 skill có báo cáo PASS mới hơn lần sửa gần nhất, và 5 OpenSpec đã đóng.
- **Có thể làm xen với G0:** G0 chỉ cần 2 skill đại diện, và các báo cáo do người duy trì chạy độc lập.

### G2. Extension Architecture

- **Phục vụ:** VISION mục 2 (Layer 3), mục 4 (Bốn phương thức mở rộng), mục 5 (deliverable "Extension Architecture", "Core vs Extension Boundary"); Success Criteria 1.
- **Việc:**
  1. OpenSpec mới: định dạng một extension (skills, knowledge, rules, preferences, memory, evals, giống ví dụ `investment-extension` ở VISION mục 4). Gồm cách áp bốn phương thức Adopt / Configure / Extend / Create, và cách xử lý trùng tên với skill của base.
  2. Tài liệu Core vs Extension Boundary: thứ gì thuộc base, thứ gì phải ra extension, và cách kiểm tra.
  3. `core/policies/`: đưa các quy tắc an toàn R1–R4 vào base. Audit đã xếp chúng vào nhóm Core.
  4. Quyết định về profile: làm cơ chế riêng, hay coi một profile là một tập extension được chọn.
  5. Nối với adapter: design của Cross-agent Adapters đã có phần nhận thư mục skill của extension.
- **Lát cắt:** một extension mẫu nhỏ có 1 skill, 1 file rules và 1 file knowledge, cài qua adapter, không sửa `core/` và `skills/`.
- **Xong khi:** `extensions/README.md` hướng dẫn được người khác tạo extension đầu tiên, và lát cắt chạy được trên ít nhất một agent.

### G3. Onboarding và ví dụ

- **Phục vụ:** VISION mục 3 (`examples/`, `README.md`), Success Criteria 1 và 2, deliverable "Foundational Skills Catalog".
- **Việc:**
  1. `README.md`: Foundation là gì, cài thế nào, và bắt đầu từ đâu.
  2. Trang catalog 20 skill: mỗi skill một dòng, ghi nhóm, priority, phiên bản và trạng thái đánh giá.
  3. `examples/developer-profile/`, `examples/research-profile/`: hai profile dựng hoàn toàn bằng extension.
  4. `examples/project-context/`: chạy chuỗi `project-bootstrap` → `project-analysis` → `rule-discovery` → `knowledge-management` trên một repo mẫu.
- **Xong khi:** một người chưa từng thấy repo dựng được profile của mình chỉ bằng `README.md` và `examples/`, không sửa core (Success Criteria 1). Chuỗi project-context chạy hết trên repo mẫu (Success Criteria 2).

### G4. Shared Capabilities và Published Skills

- **Phục vụ:** VISION mục 2 (Layer 2), mục 3 (`packs/`), Core Objective "Ưu tiên tái sử dụng các published skills", Success Criteria 3, deliverable "Published Skills Replacement Matrix".
- **Việc:**
  1. Chốt Replacement Matrix: đối chiếu 9 skill nhóm Replace trong audit với published skill thực tế, bằng `skill-discovery`.
  2. Cách ghim phiên bản (commit), cập nhật và rollback published skill. Dùng lại manifest D11 của adapter nếu phù hợp.
  3. `packs/`: chỉ tạo pack khi đã có skill thật để đặt vào. Ứng viên từ audit: `python-best-practices`, `golang-best-practices`, `brainstorm`, `openspec-authoring`. Mỗi skill phải qua standard và có báo cáo PASS.
- **Xong khi:** thêm, thay hoặc cập nhật một published skill mà không phá hệ thống, có bằng chứng từ một lần thay thật (Success Criteria 3).

### G5. Hoàn thiện deliverable còn lại

- **Phục vụ:** VISION mục 5, Expected Deliverables.
- **Việc:**
  - Research & Evidence Report: một trang tổng hợp, trỏ tới các file comparison, không chép lại nội dung.
  - Skill Development & Maintenance Lifecycle: vòng discover → create → evaluate → improve → audit → compose, trỏ tới skill và standard tương ứng.
  - Target Repository Structure: cấu trúc thật sau G2–G4, đối chiếu với đề xuất ở VISION mục 3.
- **Xong khi:** mỗi deliverable trong bảng ở mục 1 có một tài liệu đã được duyệt.

### G6. Bảo trì định kỳ (không có điểm kết thúc)

- **Phục vụ:** VISION mục 5, Success Criteria 4 ("có khả năng tiến hóa theo các tiêu chuẩn Agent Skills mới").
- **Việc:** chạy `skill-audit` trên thư viện; kiểm lại bảng tương thích khi agent lên phiên bản mới; theo dõi thay đổi của đặc tả Agent Skills và `skills-ref`.

## 4. Câu hỏi cho người duy trì

Đã trả lời:

- Thứ tự G2 (extension) trước G4 (pack): **đồng ý** (người duy trì, 2026-12-08).

Còn mở:

1. Profile nên là cơ chế riêng, hay chỉ là một tập extension được chọn? Câu trả lời quyết định phạm vi của G2.
2. G1 có nên chặn G2 không, hay G2 được bắt đầu khi mới có `skill-evaluator` và `skill-creator` đạt?
3. Có thêm một dòng trỏ tới tài liệu này vào bảng Lộ trình của `AGENTS.md` không?
