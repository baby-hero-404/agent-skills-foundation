# Proposal: Skill Engineering P1 — `skill-improvement` và `skill-audit`

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.1: `skill-improvement` (P1) và `skill-audit` (P1). Mục 5: "Chuẩn hóa quá trình discover, create, evaluate, **improve** và **maintain** skills". |
| Đi sau | [Skill Engineering P0](../skill-engineering-p0/proposal.md). Người duy trì chọn hướng này ngày 2026-12-04. |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04), kể cả D7: không đưa vòng tối ưu description bằng thống kê vào v0.1 |

## Problem

P0 cho phép tìm, tạo và đánh giá một skill. Nhưng còn hai lỗ hổng:

1. **Đánh giá xong thì không có đường đi tiếp.** `skill-evaluator` kết luận FAIL và chỉ ra tiêu chí trượt, nhưng không có quy trình biến kết quả đó thành một bản sửa có kiểm chứng. Việc tối ưu description đã được P0 cố ý để lại cho `skill-improvement`.
2. **Thư viện lớn dần thì không ai trông.** B2 yêu cầu mỗi skill một việc và description phân biệt được với skill khác, nhưng chưa có gì phát hiện các skill trùng nhau, mâu thuẫn nhau hay đã lỗi thời. Ví dụ: skill lấy từ nguồn ngoài mà upstream đã đổi, hoặc skill đã lâu không có báo cáo đánh giá.

## Goal

Có `skill-improvement` và `skill-audit` phiên bản 0.1.0 theo [Skill Standard](../../../core/standards/skill-standard.md). Mỗi skill được làm theo đúng 3 phần như P0: so sánh nguồn, chuẩn bị công cụ, viết skill. Mỗi skill có ca kiểm tra và báo cáo đánh giá.

## Success

- Đưa cho `skill-improvement` một báo cáo FAIL, nó đề xuất một thay đổi gắn với từng tiêu chí trượt. Sau khi người dùng duyệt, nó sửa skill, nâng version, rồi chạy lại `skill-evaluator`. Bản mới chỉ được giữ nếu không có tiêu chí nào từng đạt mà nay trượt.
- Chạy `skill-audit` trên một thư mục skill cho ra danh sách cặp skill trùng hoặc mâu thuẫn, kèm bằng chứng, và danh sách skill lỗi thời, kèm dấu hiệu kiểm được. Mỗi mục có một đề xuất: giữ, gộp, Extend hoặc loại bỏ.
- Cả hai skill qua `skills-ref validate`, checklist của Skill Standard, và có báo cáo đánh giá kết luận đạt.

## Assumptions

- P0 đã đóng, gồm cả hai báo cáo đánh giá đang chờ.
- Định dạng ca kiểm tra (B4) và định dạng báo cáo của `skill-evaluator` không đổi.

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | Làm `skill-improvement` trước, `skill-audit` sau. | Improvement dùng ngay báo cáo của evaluator và khép vòng evaluate → improve cho cả ba skill P0. Audit chỉ có giá trị khi thư viện đã có nhiều skill. |
| D2 | `skill-improvement` chỉ sửa dựa trên bằng chứng: mỗi thay đổi gắn với một tiêu chí trượt, hoặc với một lần người dùng phải sửa lại kết quả và đã được ghi thành ca kiểm tra. Không sửa theo cảm nhận. | Tránh để skill trôi dạt theo những thay đổi không kiểm chứng được. |
| D3 | **Không thụt lùi:** bản mới phải đạt mọi tiêu chí mà bản cũ đã đạt. Nếu không, quay lại bản cũ bằng git và báo lại. Mỗi vòng chỉ một nhóm thay đổi, và người dùng duyệt trước khi sửa. | Lấy ý "rollback khi điểm giảm" từ ghi chú `skill_engineering.md` *(đã xóa; bản gốc không còn trong lịch sử git)*, nhưng dùng tiêu chí đạt/không đạt thay cho điểm (D3 của P0). |
| D4 | `skill-audit` chỉ **đọc**: nó báo cáo và đề xuất. Việc gộp, sửa hay loại bỏ skill làm ở bước riêng, qua `skill-creator` (Extend) hoặc do người dùng tự làm. | Giống D4 của P0: hành động trên skill là quyết định của người dùng. |
| D5 | Phát hiện trùng lặp bằng cách đối chiếu: với mỗi ca nên kích hoạt của skill A, xem description của skill khác có cũng nhận câu đó không. Không dùng embedding hay ngưỡng phần trăm. | Có bằng chứng cụ thể (câu lệnh nào bị tranh). Ngưỡng 85% trong ghi chú không có nguồn. Embedding đã là Non-goal của P0. |
| D6 | Dấu hiệu lỗi thời chỉ gồm những thứ kiểm được: `metadata.origin` chậm hơn upstream (`git ls-remote`), `skills-ref validate` trượt, link hỏng, không có hoặc chỉ có báo cáo đánh giá cũ hơn lần sửa skill gần nhất. | Tần suất sử dụng cần log riêng của từng agent, nên trái tính độc lập với agent. |
| D7 | Description chỉ được sửa dựa trên các ca kích hoạt có trong `evals/cases.md`. Vòng tối ưu thống kê (khoảng 20 câu, chia train/test, ngưỡng recall) để ngoài v0.1, chờ người duy trì quyết định. | Đo kích hoạt thật cần cơ chế riêng của từng agent; P0 đã bỏ cách dùng `claude -p`. |
| D8 | Mỗi phần trong [tasks.md](tasks.md) xong đều dừng chờ duyệt. | Giống D6 của P0. |

## Trade-offs

- **Không thụt lùi (D3):** an toàn, nhưng chậm hơn, vì mỗi vòng phải chạy lại toàn bộ ca kiểm tra.
- **Đối chiếu ca kích hoạt (D5):** chỉ phát hiện trùng lặp mà ca kiểm tra đã bao phủ. Skill có ít ca thì bị phát hiện ít hơn.
- **Không đo tần suất sử dụng (D6):** bỏ sót những skill còn đúng nhưng không ai dùng.

## Non-goals

- Tự động gộp hay xóa skill.
- Vòng tự cải tiến chạy nhiều lần mà không có người duyệt.
- Phát hiện trùng lặp bằng embedding hay vector search.
- Đo tần suất sử dụng skill từ log của agent.

## Out of Scope

- `skill-composition` (P2).
- Project Intelligence, Memory & Knowledge.
- Cài và cập nhật skill vào agent (adapters).

## Impact

### Files

- Tạo:
  - `skills/skill-improvement/`
  - `skills/skill-audit/`
  - `docs/research/skill-improvement-comparison.md`
  - `docs/research/skill-audit-comparison.md`
- Sửa:
  - `skills/skill-evaluator/SKILL.md`: mục "When not to use" trỏ tới hai skill mới.
  - `skills/skill-creator/SKILL.md`: như trên, cho trường hợp audit.
  - `skills/skill-discovery/SKILL.md`: như trên, cho trường hợp audit.
  - `AGENTS.md` (lộ trình)
