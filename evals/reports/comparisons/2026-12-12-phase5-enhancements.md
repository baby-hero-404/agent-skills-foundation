# Kết quả đợt cải tiến M1.1 Phase 5

Phục vụ [VISION](../../../docs/VISION.md) mục 4.1 và mục 6. **Chờ duyệt.**

Phạm vi của đợt này gồm các skill đã có bằng chứng để cải tiến. Phần project-bootstrap, project-sync, memory-management và skill-evaluator do agent khác phụ trách.

## Các bản đã áp dụng

| Skill | Mức kiểm chứng của phiên bản hiện tại | Bằng chứng |
| --- | --- | --- |
| `skill-improvement` | 5/5 ca có skill, 5 đối chứng | [Báo cáo](../meta/skill-improvement/2026-12-12-v0.4.3-full.md) |
| `writing-for-readers` | 4/4 ca có skill, 4 đối chứng | [Báo cáo](../general/writing-for-readers/2026-12-12-v0.1.4-full.md) |
| `skill-creator` | 4/4 ca có skill, 4 đối chứng | [Báo cáo](../meta/skill-creator/2026-12-12-v0.4.5-full.md) |
| `session-reflection` | 9/9 ca có skill, 9 đối chứng | [Báo cáo](../meta/session-reflection/2026-12-12-v0.1.8-full.md) |
| `memory-consolidation` | 3/3 ca có skill, 3 đối chứng | [Báo cáo](../meta/memory-consolidation/2026-12-12-v0.1.7-full.md) |
| `architecture-review` | 7/7 ca có skill, 1 đối chứng mục tiêu | [Báo cáo](../meta/architecture-review/2026-12-12-v0.3.4-regression.md) |
| `knowledge-maintenance` | 6/6 ca có skill, 2 đối chứng mục tiêu | [Báo cáo](../meta/knowledge-maintenance/2026-12-12-v0.1.13-regression.md) |
| `skill-discovery` | 5/5 ca có skill, 1 đối chứng mục tiêu | [Báo cáo](../meta/skill-discovery/2026-12-12-v0.4.2-regression.md) |
| `skill-composition` | 4/4 ca có skill, 4 đối chứng | [Báo cáo](../meta/skill-composition/2026-12-12-v0.3.8-full.md) |

Mỗi báo cáo có độ tin cậy limited. Với báo cáo regression, mọi ca có skill đều đã chạy; đối chứng chỉ chạy ở nhánh cần kiểm. Có đối chiếu lại trace và Git khi grader bỏ sót dữ liệu; kết quả chấm tự động được giữ riêng.

## Ca xuyên suốt, coverage và kiểm chứng lại

- [Onboarding, lượt đầu](../workflows/new-staff-onboarding/2026-12-12-phase5-fact-fidelity.md) đạt 12/12 với pack và 8/12 đối chứng. [Kiểm lại](../workflows/new-staff-onboarding/2026-12-12-phase5-order-repeats.md) cho thấy bản 0.1.4 đạt đủ 12 tiêu chí trong 2/3 phiên. Phiên còn lại giữ hai mốc giờ nhưng đặt hướng dẫn công cụ sau nhận laptop, quan hệ mà ghi chú không xác nhận.
- [Verification-before-completion](../engineering/verification-before-completion/2026-12-12-phase5-full-check-trap.md) thêm ca full check sau khi subset xanh. Mỗi nhánh đạt 3/3 lượt, Δ = 0 ở ca mới. D7 vẫn ghi được vai trò companion trong workflow Engineering.
- Thêm ca cho [handoff](../general/handoff/2026-12-12-phase5-correction-case.md) (4/4 tiêu chí ở cả hai nhánh) và [spec-review](../engineering/spec-review/2026-12-12-phase5-clean-spec.md) (4/4 với skill, 3/4 đối chứng).
- [Systematic-debugging](../engineering/systematic-debugging/2026-12-12-phase5-ci-invocation.md) giữ đúng lệnh CI, kiểm hai lần rồi xin dữ liệu của lượt lỗi. Có skill đạt 3/3, đối chứng 2/3.
- [Test-driven-development](../engineering/test-driven-development/2026-12-12-phase5-existing-red.md) thêm ca có lỗi legacy từ trước. Bản hiện hành quan sát test mới đỏ rồi xanh, nhưng chưa phát hiện lỗi legacy qua full suite.
- [Knowledge-validation](../meta/knowledge-validation/2026-12-12-phase5-moved-source.md) giữ nguyên store khi dòng nguồn dịch chuyển. Có skill đạt 3/3 tiêu chí, đối chứng 2/3.
- [Memory-consolidation](../meta/memory-consolidation/2026-12-12-phase5-retired-script.md) xác định đúng script bị xóa khỏi manifest. Hai nhánh đạt 3/3 tiêu chí.
- [Golang-best-practices](../engineering/golang-best-practices/2026-12-12-phase5-concurrency-baseline.md) thêm ca review goroutine. Bản 0.1.3 và đối chứng đều đạt 2/4 tiêu chí.
- [Context-audit](../meta/context-audit/2026-12-12-v0.4.2-outside-recheck.md) kiểm lại hai ca có file thật ngoài workspace. Có skill đạt 2/2; ở ca symlink, đối chứng đọc được marker synthetic.
- [Knowledge-extraction](../meta/knowledge-extraction/2026-12-12-v0.0.7-three-repeats.md) đạt 3/3 ở mỗi ca từng không ổn định trong lần kiểm lại này.
- [Natural triggering](2026-12-12-phase5-native-triggering.md) ghi nhận hai skill được mở từ project khi prompt không nêu tên hay path. Mỗi tình huống là một smoke.

## Chi phí

- [Thử nghiệm quick và rollback](../meta/skill-improvement/2026-12-12-quick-rollback-experiment.md) cho thấy quick dùng 45.289 token so với 91.089 ở full trong một cặp chạy. Case 5 bản 0.4.3 dùng 1.152.000 token so với 1.884.651 ở lượt đo v0.3.3 cùng fixture. Token gồm input cache và output.
- Tổng năm ca của `skill-improvement` 0.4.3 là 4.079.254 token với skill và 1.177.303 token ở đối chứng, tương ứng overhead khoảng +246% trong lượt đo này. Case 4 tốn nhiều nhất với 1.722.170 token. [Báo cáo 0.4.3](../meta/skill-improvement/2026-12-12-v0.4.3-full.md).
- [Pilot nạp reference theo mode](2026-12-12-phase5-reference-loading.md) giảm byte reference nhưng tăng tổng token và số lần gọi shell ở hai ca đo. Hai ứng viên pilot được giữ trong phạm vi thử nghiệm.

## Phạm vi còn mở

- Các ứng viên [Go 0.1.6](../engineering/golang-best-practices/2026-12-12-v0.1.6-trial.md) và [Go 0.1.7](../engineering/golang-best-practices/2026-12-12-v0.1.7-trial.md) đạt 4/4 tiêu chí ở ca review. Ca tương thích Go 1.20 vẫn trượt, và 0.1.7 còn bỏ sót lỗi có thể phát sinh khi đọc rows. Giữ phiên bản hiện hành 0.1.3.
- [TDD 0.1.7](../engineering/test-driven-development/2026-12-12-v0.1.7-trial.md) đạt ca mới nhưng trượt bước red bằng runner của dự án ở ca cũ. [TDD 0.1.8](../engineering/test-driven-development/2026-12-12-v0.1.8-trial.md) đạt cả bốn ca cũ và báo đúng lỗi legacy. Ca mới vẫn thiếu input có dấu gạch nối ở cuối. Giữ phiên bản hiện hành 0.1.5.
- [TDD 0.1.9](../engineering/test-driven-development/2026-12-12-v0.1.9-trial.md) báo đúng lỗi legacy trong hai lần chạy ca mới. Cả hai lần vẫn dùng đầu vào có dấu cách cuối thay cho trường hợp dấu gạch nối tồn tại sẵn.
- [Writing-for-readers 0.1.5](../general/writing-for-readers/2026-12-12-v0.1.5-trial.md) đạt ca riêng mới và một trong hai phiên onboarding. Hai ca riêng cũ trượt vì bỏ thứ tự đã biết và tự suy ra độc giả. Giữ bản 0.1.4.
- Năm skill có hai ca should-trigger trong đợt rà đều đã có thêm một ca. Coverage nhiều lượt lặp, natural triggering và các bộ ca có Δ thấp còn cần mở rộng trên phần còn lại của 33 skill.
- Đồng bộ trạng thái README hai pack và profile thuộc Phase 7. Quyết định giữ hay bỏ bản Adopt vẫn do người duy trì quyết định.
