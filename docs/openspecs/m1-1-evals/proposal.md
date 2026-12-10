# Proposal: M1.1 — Evals cho toàn bộ skill

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 5 (Architecture Requirements 6, Evaluation; Success Criteria 3 về published skills) và mục 6 (cổng Delivery). [ROADMAP](../../ROADMAP.md) chặng B (trước đây tạm chưa làm, nay mở lại ở đây), một phần chặng F. |
| Quy mô | Medium (`proposal.md`, `specs.md`, `tasks.md`) |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-10) |
| Ngày lập | 2026-12-10, theo yêu cầu của người duy trì |
| Vị trí trong chuỗi | M1.1 trong 4 bước tới M1 (xem [mục 2](#2-chuỗi-m11--m14)) |

## 1. Mục tiêu

Mọi skill trong phạm vi có một báo cáo đánh giá cho **đúng phiên bản cuối** của nó, và hạ tầng chạy eval đã được kiểm trên môi trường thật. Chỉ khi đó các bước sau (thử example, thử project thật, hướng dẫn người mới) mới dựa trên skill đã được chứng minh, không phải skill chưa ai chấm.

Ngày 2026-12-10, trong 37 skill của phạm vi, mới có thư mục báo cáo cho 5 skill (`skill-creator`, `memory-management`, `knowledge-extraction`, `brainstorm`, `verification-before-completion`). Chưa xác minh verdict và phiên bản của chúng; báo cáo trước đợt chuyển `evals/` không dùng làm baseline quick (evals-relocation).

## 2. Chuỗi M1.1 → M1.4

Người duy trì chọn đi **tuần tự có cổng** (2026-12-10): mỗi bước xong và được duyệt mới sang bước sau (`AGENTS.md`, quy tắc 4). Một lỗi tìm thấy ở bước sau không mở lại cả bước trước; nó quay về M1.1 cho riêng skill đó (xem [specs.md, D6](specs.md)).

| Bước | Việc | OpenSpec | Phục vụ Success Criteria |
| --- | --- | --- | --- |
| **M1.1** | Evals cho 37 skill, kiểm hạ tầng, kiểm published skills | tài liệu này | 3, và nền cho 1–2 |
| **M1.2** | Thử `examples/` trên agent thật | [m1-2-example-trial](../m1-2-example-trial/spec.md) | 1, 2 |
| **M1.3** | Thử trên một project thật, tới giai đoạn 4 của vòng đời | [m1-3-real-project-trial](../m1-3-real-project-trial/spec.md) | 2 |
| **M1.4** | Hướng dẫn cho người mới, thử từ môi trường sạch | [m1-4-newcomer-guide](../m1-4-newcomer-guide/spec.md) | 1 |
| M2 | Release `v0.1.0` | [release-v0.1.0](../release-v0.1.0/spec.md) (giữ nguyên) | 4 |

Đối chiếu với chặng cũ: M1.1 ≈ chặng B cộng phần kiểm chứng của F; M1.2 và M1.3 ≈ chặng E; M1.4 ≈ chặng G. Chặng A, C, D đã đóng và không đổi.

## 3. Phạm vi: 37 skill

Người duy trì chọn phạm vi đầy đủ (2026-12-10).

- **20 skill của base**, theo thứ tự ROADMAP chặng B: `skill-evaluator`; `skill-creator`, `skill-discovery`; `skill-improvement`, `skill-audit`, `skill-composition`; 7 skill Project Intelligence (`project-bootstrap`, `project-analysis`, `rule-discovery`, `rule-audit`, `architecture-review`, `context-audit`, `project-sync`); 7 skill Memory & Knowledge (`memory-management`, `knowledge-extraction`, `knowledge-management`, `knowledge-validation`, `session-reflection`, `memory-consolidation`, `knowledge-maintenance`).
- **17 skill của hai pack.** `packs/general/` (8): `brainstorm`, `deep-research`, `evidence-evaluation`, `grill-me`, `handoff`, `work-planning`, `writing-for-agents`, `writing-for-readers`. `packs/engineering/` (9): `code-review`, `golang-best-practices`, `python-best-practices`, `spec-authoring`, `spec-review`, `systematic-debugging`, `test-driven-development`, `ux-ui-pro-max`, `verification-before-completion`.

## 4. Ai làm gì

- **Người duy trì chạy mọi eval** trong môi trường sạch của mình (độ tin cậy `full`). Agent không chạy eval, kể cả lượt RED và lượt chạy lại của `skill-improvement`.
- **Agent** sửa skill, ca và fixture; chạy `make verify`; liệt kê chính xác các lượt cần chạy (skill, ca, có/không skill, số lần lặp, phiên bản trước làm baseline, yêu cầu riêng của runner); viết hoặc kiểm báo cáo khi có kết quả; không ghi verdict khi chưa có kết quả.
- Đường dẫn ca, báo cáo và lệnh chạy lấy từ script (`isolate.sh paths`, `report-header.sh`), không chép vào tài liệu (`AGENTS.md`, quy tắc 9).

## 5. Việc được chuyển vào đây từ spec cũ

Spec cũ giữ nguyên nội dung làm nguồn và bằng chứng; phần **chưa xong** của chúng được theo dõi ở [tasks.md](tasks.md) của spec này.

| Spec cũ | Phần chuyển sang M1.1 |
| --- | --- |
| [evals-relocation](../evals-relocation/tasks.md) | Duyệt Phase 4 để đóng spec *(đã duyệt và đóng, 2026-12-10)* |
| [eval-docker-runner](../eval-docker-runner/tasks.md) | Kiểm runner trên môi trường chạy batch, smoke dương với prompt resume mới, Phase 6 (đo catalog model thấy) |
| [shared-capability-packs](../shared-capability-packs/tasks.md) | Đóng Phase A, Phase B (đánh giá 17 skill), Phase C (cải tiến, cập nhật README hai pack và profile) |
| [published-skills](../published-skills/tasks.md) | Duyệt Phase 2–4: ghim, cập nhật, rollback thật; Replacement Matrix |
| [skill-engineering-p0](../skill-engineering-p0/tasks.md), [skill-engineering-p1](../skill-engineering-p1/tasks.md), [skill-composition](../skill-composition/spec.md), [project-intelligence](../project-intelligence/tasks.md), [memory-knowledge](../memory-knowledge/tasks.md) | Báo cáo đánh giá còn chờ của 20 skill base; đóng các OpenSpec này |

## 6. Ngoài phạm vi

- Skill `repository-lifecycle` (spec đã duyệt, chưa viết): không chặn M1.1; nếu viết thì đánh giá riêng.
- Xác thực Claude Code: giữ quyết định của chặng C (`blocked/unverified`, không validate thêm).
- Release `v0.1.0`: M2.
- Skill mới ngoài 37 skill trên.

## 7. Câu hỏi cho người duy trì

1. **Ngoại lệ chặng B.** ROADMAP trước đây ghi chặng B "bỏ qua, không coi là xong" (ý của người duy trì là **tạm chưa làm**, không phải bỏ luôn). Spec này mở lại B trong phạm vi 37 skill. **Đã trả lời (người duy trì, 2026-12-10):** đồng ý sửa [ROADMAP](../../ROADMAP.md) và bảng Lộ trình của [AGENTS.md](../../../AGENTS.md) cho đúng nghĩa "tạm chưa làm" và khớp chuỗi M1.1–M1.4 (đã sửa và duyệt, 2026-12-10).
2. **Skill không đạt PASS.** Với skill FAIL hoặc INCOMPLETE sau vòng sửa, mặc định là: người duy trì quyết riêng từng skill (bỏ khỏi pack, hoặc ghi "chưa kiểm chứng" kèm điều kiện trong README). **Đã trả lời (người duy trì, 2026-12-10):** đồng ý mặc định này (tương ứng [specs.md, D4](specs.md)).
