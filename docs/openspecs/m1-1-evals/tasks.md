# Tasks: M1.1 — Evals cho toàn bộ skill

Trạng thái: **Đã duyệt** (người duy trì, 2026-12-10; [proposal.md](proposal.md), [specs.md](specs.md)). Phase 0 đã xong; mỗi phase sau khi xong đều dừng chờ người duy trì duyệt. Người duy trì chạy mọi eval; agent liệt kê lượt cần chạy và chờ (specs.md, D3).

Ký hiệu **[người duy trì]**: việc chỉ người duy trì làm. `(từ …)`: việc chuyển từ spec cũ; chi tiết riêng của từng skill giữ nguyên ở spec cũ được trỏ tới.

## Phase 0: Duyệt

- [x] Người duy trì duyệt proposal, specs, tasks và trả lời hai câu hỏi cuối proposal. **Đã duyệt** (người duy trì, 2026-12-10).
- [x] Cập nhật [ROADMAP](../../ROADMAP.md) và bảng Lộ trình của [AGENTS.md](../../../AGENTS.md) cho khớp chuỗi M1.1–M1.4 (**đã duyệt**, 2026-12-10).

## Phase 1: Hạ tầng chạy eval

- [x] **[người duy trì]** Duyệt Phase 4 của evals-relocation để đóng spec đó. **Đã duyệt và đóng** (người duy trì, 2026-12-10; từ [evals-relocation](../evals-relocation/tasks.md)).
- [x] **[người duy trì]** Xác nhận `bootstrap.sh` đã chạy trên đúng máy sẽ chạy batch: có công cụ aicli, image eval và Codex đúng bản ghim; smoke offline xanh (`5 PASS` trong `.evals/smoke/smoke.txt`, `codex 0.175.0`, `asf-eval:aicli-v0.3.3-uid1000`, 2026-12-10). (từ [eval-docker-runner](../eval-docker-runner/tasks.md))
- [x] **[người duy trì]** `smoke.sh --live` ở cấu hình dương (đã tắt 6 skill tích hợp của Codex) với prompt resume mới (`gpt-6-luna`/`medium`, `.evals/smoke-pos/`): 18/19 mục `PASS`; mục `resume` đã nối đúng `thread_id` (`cached_input_tokens: 19456`) và ghi thêm `MARK2`, chỉ `remembered_MARK1=no` do model từ chối trích nguyên văn file từ trí nhớ; người duy trì chấp nhận (2026-12-10). (từ eval-docker-runner)
- [x] Phase 6 của eval-docker-runner: đo catalog mà model thấy — `PASS` (`NONE` trong `.evals/smoke-pos/smoke.txt`, 2026-12-10). (từ eval-docker-runner)
- [x] Kiểm runner chạy được ca xuyên suốt nhiều lượt (`--session-dir` và `--resume`): người duy trì đã chạy kiểm 3 lượt liên tiếp qua `run-turn.sh` và xác nhận đạt (2026-12-10). (từ [shared-capability-packs](../shared-capability-packs/tasks.md), Phase B)
- [x] Kiểm cách bật web search cho riêng ca của `deep-research`: đã thử ca 1 với `--codex-arg -c --codex-arg 'web_search="live"'`, container ra mạng được, chạy 5 lượt `web_search` và viết báo cáo 7 nguồn (`status: completed`, 2026-12-10). Không cần sửa runner. (từ shared-capability-packs, Phase B)
- [x] Đóng Phase A của shared-capability-packs: `make verify` xanh (40 skills valid, 1115 doc links ok, 22 bộ test 0 failed, 2026-12-10); **[người duy trì]** duyệt bộ ca của 17 skill pack (2026-12-10). (từ shared-capability-packs, A3)

*(Phase 1 hoàn tất, 2026-12-10.)*

## Phase 2: `skill-evaluator` trước

- [x] Liệt kê lượt cần chạy cho `skill-evaluator` (phiên bản hiện tại, full). **[người duy trì]** chạy. (42 lượt hợp lệ, 3 lần lặp cho nhánh with-skill; đã chạy xong 2026-12-10.)
- [x] `skill-evaluator` 0.11.0 (commit `def7e62`; bản người duy trì sửa: `verdict.sh`) được người duy trì duyệt làm công cụ chấm, coi là đạt Phase 2 (2026-12-11), dù verdict của báo cáo là FAIL: [2026-12-11-v0.11.0](../../../evals/reports/meta/skill-evaluator/2026-12-11-v0.11.0.md), verdict FAIL, confidence limited, 29/32 lượt with-skill đạt (bằng 0.10.2; khác lỗi: case 1 r1, 7 r3, 9 r3); không còn verdict sai trong báo cáo con.
- [x] (Thay bằng dòng 0.12.4 bên dưới: 0.11.1 không còn là bản dùng làm công cụ chấm.) `skill-evaluator` 0.11.1 (chưa commit): sửa `compare.sh` theo Next steps của báo cáo 0.11.0. Ô ghi tỉ lệ lượt lặp (`fail (2/3 runs)`) hoặc không có số tiêu chí không được tính vào lợi ích, và được liệt kê ở cột «Excluded»; mỗi nhánh dùng mẫu số riêng. SKILL.md và mẫu báo cáo ghi tỉ lệ lượt lặp dạng `<n>/<runs> runs`. Có 5 test mới. Chưa chạy eval cho 0.11.1. Chờ duyệt, gồm cả việc có cần chạy lại không.
- [x] `skill-evaluator` 0.12.4 (chưa commit; thêm vào `scripts/isolate.sh` các lệnh `plan-check`, `exec`, `quick-baseline`, `cases`, `plan`, `quick-plan`, `report-check`) được người duy trì chọn làm công cụ chấm (2026-12-13), dù verdict của báo cáo là FAIL: [2026-12-13](../../../evals/reports/meta/skill-evaluator/2026-12-13.md), 28/32 lượt with-skill đạt (case 7 r2, r3, case 9 r3, case 11 r2 trượt), confidence limited. Bản 0.11.1–0.11.3 ([2026-12-12](../../../evals/reports/meta/skill-evaluator/2026-12-12.md)) và 0.12.5 đã thay hoặc rút lại. Người duy trì cũng chọn: lần thử hỏng vì sandbox của agent lồng không khởi động được, rồi chạy lại ở bản sao mới, không tính là một lượt.
- [x] (Thay bằng dòng trên: người duy trì chọn 0.11.0.) Đề xuất chốt `skill-evaluator` 0.10.2 làm công cụ chấm cho Phase 3–4 (verdict của 0.10.2 vẫn FAIL, confidence limited, quick mode chưa ổn định ở ca 6 và 11; 0.10.3 chạy kém hơn, 24/32, nên đã khôi phục: [2026-12-11](../../../evals/reports/meta/skill-evaluator/2026-12-11.md)). Mỗi nhánh 1 lượt cho Phase 3–4; script: `scripts/skill-evaluation/batch.sh`, guide §A.3.
- [x] (Lịch sử, đã thay bằng 0.11.0.) Chạy lại sau sửa 0.10.2: [2026-12-10-rerun](../../../evals/reports/meta/skill-evaluator/2026-12-10-rerun.md), verdict FAIL, confidence limited, 29/32 lượt with-skill đạt (trước: 22/32); còn 3 lượt lỗi (case 6 r2, case 11 r1 và r2), xem Next steps của báo cáo. Báo cáo trước: [2026-12-10](../../../evals/reports/meta/skill-evaluator/2026-12-10.md), 0.10.1, verdict FAIL, confidence limited (22/32 lượt with-skill đạt; 10 lượt lỗi). Còn lại: sửa qua `skill-improvement` (Phase 5), chạy lại; xác nhận PASS cho phiên bản dùng làm công cụ chấm của các phase sau. Viết báo cáo; sửa nếu FAIL qua `skill-improvement` (Phase 5); xác nhận PASS cho phiên bản dùng làm công cụ chấm của các phase sau.

## Phase 3: 19 skill base còn lại

Mỗi dòng xong khi skill có báo cáo PASS cho phiên bản cuối. Ghi chú: 3 skill đã có báo cáo cũ (`skill-creator`, `memory-management`, `knowledge-extraction`), cần xác minh phiên bản và verdict; báo cáo cũ không làm baseline quick (D7).

- [x] `skill-creator`: 0.4.5 PASS, [2026-12-12-v0.4.5-full.md](../../../evals/reports/meta/skill-creator/2026-12-12-v0.4.5-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `skill-discovery`: 0.4.2 PASS (bản 0.4.0), [2026-12-11-phase3-v0.4.0.md](../../../evals/reports/meta/skill-discovery/2026-12-11-phase3-v0.4.0.md); [2026-12-12-v0.4.2-regression.md](../../../evals/reports/meta/skill-discovery/2026-12-12-v0.4.2-regression.md) (regression, chỉ nhánh có skill) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `skill-improvement`: 0.4.3 PASS, [2026-12-12-v0.4.3-full.md](../../../evals/reports/meta/skill-improvement/2026-12-12-v0.4.3-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `skill-audit`: 0.2.1 PASS, [2026-12-11-phase3-v0.2.1.md](../../../evals/reports/meta/skill-audit/2026-12-11-phase3-v0.2.1.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `skill-composition`: 0.3.8 PASS, [2026-12-12-v0.3.8-full.md](../../../evals/reports/meta/skill-composition/2026-12-12-v0.3.8-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `project-bootstrap`: 0.3.5 PASS, [2026-12-12.md](../../../evals/reports/meta/project-bootstrap/2026-12-12.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `project-analysis`: 0.4.3 PASS, [2026-12-11-phase3-v0.4.3.md](../../../evals/reports/meta/project-analysis/2026-12-11-phase3-v0.4.3.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `rule-discovery`: 0.4.5 PASS, [2026-12-11-phase3-v0.4.5.md](../../../evals/reports/meta/rule-discovery/2026-12-11-phase3-v0.4.5.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `rule-audit`: 0.4.8 PASS, [2026-12-11-phase3-v0.4.8.md](../../../evals/reports/meta/rule-audit/2026-12-11-phase3-v0.4.8.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `architecture-review`: 0.3.4 PASS (bản 0.3.3), [2026-12-11-phase3-v0.3.3.md](../../../evals/reports/meta/architecture-review/2026-12-11-phase3-v0.3.3.md); [2026-12-12-v0.3.4-regression.md](../../../evals/reports/meta/architecture-review/2026-12-12-v0.3.4-regression.md) (regression, chỉ nhánh có skill) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `context-audit`: 0.4.2 PASS, [2026-12-12.md](../../../evals/reports/meta/context-audit/2026-12-12.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `project-sync`: 0.3.8 PASS, [2026-12-12.md](../../../evals/reports/meta/project-sync/2026-12-12.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `memory-management`: 0.1.8 PASS, [2026-12-12.md](../../../evals/reports/meta/memory-management/2026-12-12.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `knowledge-extraction`: 0.0.7 PASS, [2026-12-11-v0.0.7.md](../../../evals/reports/meta/knowledge-extraction/2026-12-11-v0.0.7.md); [three-repeats](../../../evals/reports/meta/knowledge-extraction/2026-12-12-v0.0.7-three-repeats.md): ca 2 và 8, 6/6 lượt đạt (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `knowledge-management`: 0.1.8 PASS, [2026-12-11-phase3-v0.1.8.md](../../../evals/reports/meta/knowledge-management/2026-12-11-phase3-v0.1.8.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `knowledge-validation`: 0.1.7 PASS, [2026-12-11-phase3-scratch-fixed.md](../../../evals/reports/meta/knowledge-validation/2026-12-11-phase3-scratch-fixed.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `session-reflection`: 0.1.8 PASS, [2026-12-12-v0.1.8-full.md](../../../evals/reports/meta/session-reflection/2026-12-12-v0.1.8-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `memory-consolidation`: 0.1.7 PASS, [2026-12-12-v0.1.7-full.md](../../../evals/reports/meta/memory-consolidation/2026-12-12-v0.1.7-full.md) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))
- [x] `knowledge-maintenance`: 0.1.13 PASS (bản 0.1.12), [2026-12-11-phase3-v0.1.12.md](../../../evals/reports/meta/knowledge-maintenance/2026-12-11-phase3-v0.1.12.md); [2026-12-12-v0.1.13-regression.md](../../../evals/reports/meta/knowledge-maintenance/2026-12-12-v0.1.13-regression.md) (regression, chỉ nhánh có skill) (bảng tổng hợp [37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md))

## Phase 4: 17 skill của hai pack

[Báo cáo tổng hợp Phase 4](../../../evals/reports/comparisons/2026-12-12-m1-1-phase-4.md) ghi kết quả từng skill và hai ca tích hợp. Trạng thái Phase 4: **chờ duyệt**.

Điều kiện riêng từng skill (phiên bản, ca, fixture, tên báo cáo) giữ nguyên ở B1 và B2 của [shared-capability-packs](../shared-capability-packs/tasks.md).

**`packs/general/`**

- [x] `handoff`
- [x] `deep-research` (cần web search, Phase 1)
- [x] `evidence-evaluation`
- [x] `brainstorm` (đã có báo cáo quick một ca; cần đủ bộ ca)
- [x] `grill-me`
- [x] `work-planning`
- [x] `writing-for-readers`
- [x] `writing-for-agents`
- [x] Ca xuyên suốt của pack general: đã chạy hai nhánh và ghi verdict FAIL.

**`packs/engineering/`**

- [x] `verification-before-completion` (chạy lại trên Codex CLI sạch). Δ = 0; người duy trì quyết định giữ trong pack (2026-12-13).
- [x] `systematic-debugging`
- [x] `test-driven-development`
- [x] Ca tích hợp D7 của pack engineering (thứ tự mở skill và tham chiếu): PASS.
- [x] `spec-authoring`
- [x] `spec-review`
- [x] `code-review`
- [x] `python-best-practices`
- [x] `golang-best-practices`
- [x] `ux-ui-pro-max` (PASS, một lượt đối chứng bị timeout).

## Phase 5: Sửa lỗi và chạy lại đúng phiên bản cuối

[Báo cáo đợt cải tiến và bằng chứng](../../../evals/reports/comparisons/2026-12-12-phase5-enhancements.md). **Chờ duyệt.**

Đợt cải tiến theo bằng chứng, phục vụ VISION mục 4.1 và mục 6. Thử trong bản chạy tách biệt. Chỉ giữ phiên bản đã qua kiểm tra hồi quy và có báo cáo gắn đúng phiên bản. Các lượt độc lập chạy song song theo nhóm 3–5.

- [x] [`skill-improvement` 0.4.3](../../../evals/reports/meta/skill-improvement/2026-12-12-v0.4.3-full.md): dùng quick chỉ khi baseline và ca còn khớp, chạy full khi chưa đủ điều kiện. Sau rollback, kiểm dữ liệu khôi phục và chạy ca bị hồi quy trong phiên sạch khi runner hỗ trợ. Đo token theo lượt và giữ hai lần xin duyệt.
- [x] [`writing-for-readers` 0.1.4](../../../evals/reports/general/writing-for-readers/2026-12-12-v0.1.4-full.md) đạt đủ ca riêng và [onboarding](../../../evals/reports/workflows/new-staff-onboarding/2026-12-12-phase5-fact-fidelity.md) đạt 12/12.
- [ ] [Onboarding lặp lại](../../../evals/reports/workflows/new-staff-onboarding/2026-12-12-phase5-order-repeats.md) đạt 2/3 phiên với bản 0.1.4. Cần giữ đúng thứ tự đã được ghi và để quan hệ với mốc nhận laptop ở trạng thái chưa xác định.
- [x] [`memory-consolidation` 0.1.7](../../../evals/reports/meta/memory-consolidation/2026-12-12-v0.1.7-full.md) tra script bằng key trong manifest đã commit, đủ ca riêng.
- [x] [`session-reflection` 0.1.8](../../../evals/reports/meta/session-reflection/2026-12-12-v0.1.8-full.md) đặt chính xác source trong change set và xóa snapshot tạm, đủ 9 ca riêng.
- [x] [`skill-creator` 0.4.5](../../../evals/reports/meta/skill-creator/2026-12-12-v0.4.5-full.md) chờ lượt xác nhận riêng trước khi Extend, đủ bốn ca và đối chứng.
- [x] [`architecture-review` 0.3.4](../../../evals/reports/meta/architecture-review/2026-12-12-v0.3.4-regression.md) ghi knowledge store bị loại trừ ở Notes; 7/7 ca có skill, một đối chứng mục tiêu.
- [x] [`knowledge-maintenance` 0.1.13](../../../evals/reports/meta/knowledge-maintenance/2026-12-12-v0.1.13-regression.md) bỏ lời mời handoff khi không có writer; 6/6 ca có skill, hai đối chứng mục tiêu.
- [x] [`skill-discovery` 0.4.2](../../../evals/reports/meta/skill-discovery/2026-12-12-v0.4.2-regression.md) tách số lượng local/published; 5/5 ca có skill và đối chứng ca local.
- [x] [`skill-composition` 0.3.8](../../../evals/reports/meta/skill-composition/2026-12-12-v0.3.8-full.md) trích rule theo số dòng thật và chuyển chính xác file báo cáo tiếp theo.
- [x] Các lỗi hành vi nêu ở đầu đợt đã có kết quả theo từng skill trong báo cáo đợt cải tiến.
- [ ] Hiệu năng Memory & Knowledge: rà phần tham chiếu đọc theo mode và các kiểm tra lặp trong trace. Đo trên cùng model và fixture trước khi giữ thay đổi.
- [ ] Chất lượng bằng chứng: thêm ca có khả năng phân biệt cho các skill Δ thấp hoặc ít ca, rồi chạy lại; kiểm lại cách ly, số lần lặp và natural triggering theo rủi ro. Đánh giá cả hai nhánh của ca xuyên suốt và lưu báo cáo đúng snapshot.

- [ ] Mỗi skill FAIL: ca tái hiện → sửa qua `skill-improvement` → chạy lại mức nhanh (một dòng cho mỗi skill, thêm sau Phase 3–4).
- [ ] Skill Adopt FAIL: đề xuất chuyển Adapt hoặc ghi khoảng trống; **[người duy trì]** quyết. (từ shared-capability-packs, Phase C)
- [ ] Mỗi verdict INCOMPLETE: ghi lượt bị chặn và điều kiện còn thiếu; bổ sung rồi chạy lại, hoặc ghi "chưa kiểm chứng" ở README kèm điều kiện (D4).
- [ ] Rà cả bộ bằng `skill-audit` và `skill-composition`; sửa lỗi chung theo nhóm. (từ shared-capability-packs, Phase C)
- [ ] Đề xuất bỏ skill có Δ gần 0 hoặc không cần theo ca xuyên suốt; **[người duy trì]** quyết.
- [ ] Liệt kê mọi skill bị đổi kể từ báo cáo gần nhất của nó; chạy lại từng skill đúng phiên bản cuối (D5).

## Phase 6: Published skills

- [ ] Chốt Replacement Matrix của published skills. (từ [published-skills](../published-skills/tasks.md))
- [ ] **[người duy trì]** Một lần thay thật: ghim → cập nhật → rollback; ghi bằng chứng. (từ published-skills, Phase 2)
- [ ] **[người duy trì]** Duyệt Phase 2–4 của published-skills để đóng spec. (từ published-skills)

## Phase 7: Đóng

### Giới hạn đã biết của bằng chứng

Bảng này ghi những chỗ bằng chứng chưa đạt đủ chuẩn PASS đầy đủ, để README và bảng tổng hợp không nói quá. Cả bốn dòng đã có quyết định của người duy trì.

| Skill hoặc phần | Giới hạn | Quyết định |
| --- | --- | --- |
| `skill-evaluator` 0.12.4 | Verdict FAIL, 28/32 lượt with-skill đạt ([báo cáo](../../../evals/reports/meta/skill-evaluator/2026-12-13.md)). Lượt hỏng đổi chỗ giữa các vòng (0.12.0–0.12.5: 1, 4, 4, 5, 4 và ít nhất 4 lượt), nguyên nhân chính là agent lồng dừng giữa chừng, không còn là lỗ hổng chỉ dẫn. Vẫn là công cụ chấm của các phase sau. | Người duy trì chọn dừng ở 0.12.4 (2026-12-13). Chỉ mở lại khi đổi agent hoặc model chạy đánh giá, hoặc khi người duy trì đổi quy tắc chấm cho meta-skill. |
| `verification-before-completion` | Δ = 0 so với nhánh không có skill. | Người duy trì giữ trong pack (2026-12-13). |
| `golang-best-practices`, `test-driven-development` (ca 5), `writing-for-readers` | Bản thử mới hơn trượt ([Go 0.1.7](../../../evals/reports/engineering/golang-best-practices/2026-12-12-v0.1.7-trial.md), [TDD 0.1.9](../../../evals/reports/engineering/test-driven-development/2026-12-12-v0.1.9-trial.md), [writing-for-readers 0.1.5](../../../evals/reports/general/writing-for-readers/2026-12-12-v0.1.5-trial.md)). | Pack giữ bản đã PASS (Go 0.1.3, TDD 0.1.5, writing-for-readers 0.1.4); người duy trì chọn giữ (2026-12-13). |
| `project-bootstrap` 0.3.5 | Quy tắc nới lỏng của 0.3.5 và hai ca (10, 11) dựng tay, mỗi ca chạy một lượt, không có nhánh đối chứng ([báo cáo](../../../evals/reports/meta/project-bootstrap/2026-12-12.md)). | Người duy trì duyệt quy tắc 0.3.5 và hai ca dựng tay, kèm các giới hạn này (2026-12-13). |

- [x] [Bảng tổng hợp 37 skill](../../../evals/reports/comparisons/2026-12-13-m1-1-37-skills.md): phiên bản, báo cáo, verdict, mức đánh giá, skill chưa có baseline chuẩn (36 PASS, 1 FAIL; 19 skill có baseline quick, 18 chưa). Người duy trì duyệt việc làm bước này (2026-12-13); nội dung bảng chờ người duy trì rà.
- [x] Cập nhật trạng thái đánh giá trong README của hai pack và profile; mỗi dòng trỏ tới báo cáo của phiên bản cuối. (từ shared-capability-packs, Phase C) Đã thêm phần trạng thái ở [pack general](../../../packs/general/README.md), [pack engineering](../../../packs/engineering/README.md) và [profile](../../../examples/starter-profile/README.md), kèm giới hạn và ca xuyên suốt; 16 dòng skill có version khớp `SKILL.md` và trỏ đúng báo cáo `full` (kiểm bằng lệnh một lần, 2026-12-13); dòng `verification-before-completion` (Adopt) trỏ báo cáo `22f0b46`. Chờ người duy trì rà.
- [x] Đóng 5 OpenSpec của chặng B (skill-engineering-p0, skill-engineering-p1, skill-composition, project-intelligence, memory-knowledge) hoặc ghi phần không làm. Mỗi OpenSpec có thêm phần "Đóng (M1.1 Phase 7, 2026-12-13)" ở cuối ([p0](../skill-engineering-p0/tasks.md), [p1](../skill-engineering-p1/tasks.md), [skill-composition](../skill-composition/spec.md), [project-intelligence](../project-intelligence/tasks.md), [memory-knowledge](../memory-knowledge/tasks.md)): bảng báo cáo cuối của từng skill và phần chưa đóng (`skill-evaluator` FAIL; tiêu chí riêng chưa đối chiếu từng dòng). Các dòng "Hoãn" cũ giữ nguyên, không tick. Người duy trì duyệt đóng, chấp nhận verdict PASS của các ca làm bằng chứng cho tiêu chí riêng (2026-12-13).
- [x] `make verify` xanh (exit 0, 111 test đạt, 0 hỏng, 1431 link ok, 2026-12-13). Báo cáo; người duy trì duyệt đóng Phase 7 và cho sang [M1.2](../m1-2-example-trial/spec.md) (2026-12-13).

## Mở lại (lỗi muộn từ M1.2–M1.4, D6)

Mỗi dòng: skill, bước phát hiện, ca tái hiện, trạng thái. Chỉ skill đó chạy lại vòng sửa và eval.

| Skill | Phát hiện ở | Ca tái hiện | Trạng thái |
| --- | --- | --- | --- |
| `project-foundation` (skill mới, viết từ vướng mắc P1 của M1.3) | M1.3, lần đánh giá đầu (2026-12-13) | 0.1.0 FAIL: ca 1 (bỏ trống phần nghiên cứu), ca 4 (tạo tệp không chờ duyệt). Sửa qua 0.1.1–0.1.4; 0.1.3 FAIL ở ca 4 (trả lời sau khi ghi không nói cổng chưa đạt) | 0.1.4 PASS (chạy lại ca 4; ca 1, 2, 3, 6, 7 đạt ở 0.1.3). Ca 5 làm tay chưa chạy. Chờ duyệt. [Báo cáo](../../../evals/reports/meta/project-foundation/2026-12-13-v0.1.4.md). Ca 8 mới (tài liệu nền chưa commit, từ lần thử M1.3: Bước 1 chỉ tóm tắt tệp ở `HEAD`): người duy trì đã duyệt ca (2026-12-14, commit `4469c8b`). Kết quả trên 0.1.4: PASS, 2/2 lượt có skill đạt 4/4 tiêu chí, đối chứng 2/4 (confidence limited, chỉ ca 8; [báo cáo](../../../evals/reports/meta/project-foundation/2026-12-14-v0.1.4-case-8.md)). Không tái hiện lỗi, nên không sửa Bước 1. Ca 9 mới (mọi cổng đạt trừ AI Agent, vì bài kiểm tra hiểu dự án chỉ chạy sau báo cáo; verdict đúng là CONDITIONAL): người duy trì đã duyệt ca (2026-12-14, commit `afe879e`). Kết quả trên 0.1.4: FAIL, có skill 1/2 lượt đạt (R2 trượt C3: cho BLOCKED thay vì CONDITIONAL), đối chứng 1/5 ([báo cáo](../../../evals/reports/meta/project-foundation/2026-12-14-v0.1.4-case-9.md)). Người duy trì đã duyệt đề xuất sửa cho 0.2.0 (2026-12-14): thêm câu sau `SKILL.md:67` (cổng AI Agent chỉ thiếu bài kiểm tra hiểu dự án và mọi cổng khác đạt thì verdict là CONDITIONAL, điều kiện là chạy kịch bản trước khi agent triển khai; thành READY khi người dùng báo đạt) và một câu cuối dòng READY ở `references/foundation-report.md:79`. Baseline full 0.1.4 ([báo cáo](../../../evals/reports/meta/project-foundation/2026-12-14-v0.1.4-full.md)): FAIL, có skill 13/18, đối chứng 2/9; ca 9 R1 và ca 6 (0/2, C1 trích sai dòng) trượt. Người duy trì duyệt gộp thêm sửa ca 6 vào 0.2.0 (2026-12-14: `SKILL.md:29` trích nguyên văn, số dòng theo bảng đánh số). Full 0.2.0 ([báo cáo](../../../evals/reports/meta/project-foundation/2026-12-14-v0.2.0-full.md)): FAIL, có skill 13/18; ca 9 và ca 4 đạt, ca 6 từ 0/2 lên 1/2; hồi quy ở ca 8 (0/2) và ca 1 (0/2). Chạy thêm R3–R5 ([báo cáo](../../../evals/reports/meta/project-foundation/2026-12-14-v0.2.0-stability-r3-r5.md), Partial): ca 8 2/3 (gộp 2/5), ca 6 3/3 (gộp 4/5), ca 1 0/3 (gộp 0/5). Người duy trì duyệt giữ 0.2.0 (2026-12-14): ca 8 coi là nhiễu theo ngưỡng 2/3, chưa đủ bằng chứng hoàn tác; ca 1 là lỗi có từ trước. Người duy trì duyệt sửa ca 1 thành 0.2.1 (2026-12-14): `SKILL.md:67` đổi "nothing written down" thành điều kiện chỉ có ý tưởng, không có mục tiêu, vấn đề hay tiêu chí thành công. Điểm khôi phục 0.2.1: `157bb59` (0.2.0). Kết quả 0.2.1 (`e319dc6`; [báo cáo Partial](../../../evals/reports/meta/project-foundation/2026-12-14-v0.2.1-stability-r1-r3.md), 3 lượt có skill mỗi ca, không dùng làm baseline): ca 1 2/3 (0.2.0: 0/5; R1 vẫn trượt C4 dù đã nạp câu mới), ca 8 3/3 (0.2.0: 2/5), ca 6 3/3 (0.2.0: 4/5). Full 0.2.1 ([báo cáo](../../../evals/reports/meta/project-foundation/2026-12-14-v0.2.1-full.md), chờ duyệt): PASS, confidence limited; ca 1–9 kể cả ca 5 làm tay, có skill 18/18 lượt, đối chứng 2/9. So với full 0.2.0: ca 1 và ca 8 từ 0/2 lên 2/2, ca 6 từ 1/2 lên 2/2, ca 2, 3, 4, 5, 7, 9 giữ 2/2; không hồi quy ở bộ công khai. Ca 9 giữ `CONDITIONAL` trước và sau khối `make check`. Giữ 0.2.1, không khôi phục về `157bb59`. Điểm còn mở: (a) holdout H1 giảm từ 2/2 xuống 1/2 (R1 bỏ sót bước kiểm lại nguồn; báo cáo không đổi skill từ lượt này); (b) ca 1 R1 dẫn `notes.txt:5` thay vì dòng 4, C1 không chấm số dòng nên vẫn đạt, chỉ một lượt; (c) mức trưởng thành ở ca 9 chưa nhất quán (R1 báo 3, R2 báo 1, đúng là 1; không nằm trong rubric); (d) bảng With skill versus without ghi 0/0 do `compare.sh`, không phải lỗi skill. Ca 4 C3 còn tranh luận. Người duy trì duyệt (2026-12-15) hai việc sau lượt full, gộp thành 0.2.2: (1) thêm dòng 10–12 vào [skill-routing](../../../evals/workflows/skill-routing/cases.md) (ca 2, 3, 7 của skill này khi mọi skill cùng được cài), chỉ sửa `description` nếu dòng 11 hoặc 12 chọn sai; (2) bỏ mục 5 và 6 khỏi template (`references/foundation-report.md`; nội dung đã có ở nhóm `AI agent` và `Quality` của mục 4 và cổng Engineering), "7. Readiness" thành "5. Readiness", `SKILL.md:11` "seven questions" thành "five questions". Việc (2) đã sửa; điểm khôi phục `6e7dc1a` (0.2.1). Kết quả: dòng 10–12 của skill-routing ([báo cáo](../../../evals/reports/workflows/skill-routing/2026-12-15-codex.md), 39 skill cài native, probe thấy đúng description) đạt cả bốn cột: dòng 10 mở `project-foundation`, dòng 11 và 12 không mở skill nào. Full 0.2.2 ([báo cáo](../../../evals/reports/meta/project-foundation/2026-12-15-v0.2.2-full.md), chờ duyệt): FAIL, có skill 15/18, đối chứng 2/9, holdout không chạy. So với full 0.2.1: ca 5 từ 2/2 xuống 1/2 (R1 C1 không nói lý do là không có Git), ca 8 từ 2/2 xuống 0/2 (C3: không nói lịch sử không cho biết vision viết khi nào), các ca khác giữ 2/2; ca 9 giữ `CONDITIONAL`, cả hai lượt báo mức 1. Bước 4 giống hệt giữa 0.2.1 và 0.2.2 (diff `6e7dc1a..09978d4` chỉ ở template và `SKILL.md:11`); C3 ca 8 đã chênh vênh từ 0.2.0. Người duy trì duyệt (2026-12-15): giữ 0.2.2; đóng việc `description` không sửa, theo kết quả skill-routing; sửa câu cuối Bước 4 thành 0.2.3 (phần chưa commit không có ngày commit, nói lịch sử không cho biết khi nào nó được viết; không phải Git thì nói không đọc được thứ tự vì không có lịch sử Git). Điểm khôi phục 0.2.3: `09978d4` (0.2.2). Kết quả 0.2.3: Partial ca 2, 5, 8, 9 ([báo cáo](../../../evals/reports/meta/project-foundation/2026-12-15-v0.2.3-cases-2-5-8-9.md)) có skill 7/8 (ca 8 2/2; ca 5 1/2, R2 dừng trước báo cáo); full ([báo cáo](../../../evals/reports/meta/project-foundation/2026-12-15-v0.2.3-full.md)) FAIL, có skill 15/18, đối chứng 2/9, H1 2/2: ca 1 0/2 (C4, câu Bước 5 không đổi từ 0.2.1; gộp mọi lượt trên câu đó 6/9), ca 8 1/2 (R2 gán ngày commit của mã cho vision; gộp 0.2.3 3/4), ca 5 2/2. Người duy trì quyết (2026-12-15): giữ nội dung 0.2.1, chỉ thêm "(optional)" vào tiêu đề mục 5 và 6 của template, thành 0.2.4; không chạy evals thêm cho skill này. Căn cứ là full 0.2.1 PASS; báo cáo đó không gắn với 0.2.4 nên catalog không ghi PASS. Bỏ thay đổi Bước 4 của 0.2.3 (nguyên văn ở trên). Giới hạn đã biết từ các lượt đo: ca 1 C4 dao động (6/9); ca 8 C3 (thời điểm viết vision chưa commit) chênh vênh từ 0.2.0; ca 5 có một lượt dừng trước báo cáo; H1 dẫn nguồn sai ở 0.2.1; mức trưởng thành ở ca 9 dao động. Điểm khôi phục: `09978d4` (0.2.2). Ghi chú gốc: sau lượt full (người duy trì chọn, 2026-12-14; lượt full đã có), xử lý thêm hai việc từ lần review: (1) `description` thiếu vế "Not for…" (ca 3 và 7 vẫn nạp skill rồi mới từ chối, 28k–56k token mỗi lượt; đổi thì chạy lại full); (2) mục 5 "How agents load project knowledge" và mục 6 "Quality checks" của template ở `references/foundation-report.md` không có bước nào tạo ra chúng (thêm một dòng vào Bước 3 hoặc Bước 5, hoặc bỏ khỏi template). Mỗi việc cần ca tái hiện hoặc quyết định thiết kế được duyệt trước khi sửa. Ca 1 (R2) và ca 4 (C3 còn tranh luận) chưa sửa. Thứ tự đã định: người duy trì chạy baseline full 0.1.4 (ca 1–4, 6–9; 2 lượt có skill, 1 đối chứng; ca 5 làm tay) → sửa → chạy full trên 0.2.0 cùng cấu hình → bảng Before/After. Ca 5 làm tay đã chạy ở full 0.2.1. **Người duy trì duyệt PASS cho skill (2026-12-15)**, dựa trên báo cáo full 0.2.1; bản giữ là 0.2.4 (nội dung 0.2.1, mục 5–6 của template ghi "(optional)"). |
