# Spec: rà năm skill Skill Engineering trước khi chạy eval

Trạng thái: **Chờ duyệt**. Agent ghi lại ngày 2026-12-18, sau khi các thay đổi đã được làm và rà lại. Chưa chạy eval.

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.1 (Skill Engineering) và mục 6, giai đoạn 7 (Continuous Improvement): bắt lỗi tĩnh trước khi trả tiền cho lượt chạy model, và chỉ đo lại phần đã đổi. |
| Nguồn | Bản tóm tắt của một phiên agent khác, người duy trì gửi ngày 2026-12-18 (không lưu thành tệp). Bản rà cùng ngày đã đối chiếu bản tóm tắt với repository; các sửa sau rà ghi ở mục Quyết định. |

## Mục tiêu

Giảm lượt chạy model không cần thiết và chặn lỗi trước khi chạy: skill mới đúng chuẩn ngay lúc thiết kế, thư viện được sàng lọc trước eval, và kết quả đối chứng cũ chỉ được dùng lại khi đủ điều kiện.

## Thay đổi theo skill

| Skill | Phiên bản | Thay đổi | Ca kiểm |
| --- | --- | --- | --- |
| `skill-evaluator` | 0.15.0 → 0.17.0 (0.16.0 thuộc [selective-evals](../selective-evals/spec.md)) | Chọn báo cáo Full gần nhất đủ điều kiện; kiểm tiêu chí trước cả Full và Quick; không tự mở rộng phạm vi chạy. `isolate.sh quick-baseline` sửa hai lỗi: báo cáo hỏng không còn che báo cáo Full hợp lệ, và bản mới hơn thắng khi nhiều báo cáo cùng ngày (có test trong `tests/skills/skill-evaluator/isolate.test.sh`). | Thêm ca 11 |
| `skill-creator` | 0.6.0 → 0.8.0 (0.7.0 thuộc [research-quality](../research-quality/proposal.md)) | Xác định script và test trước khi xin ghi; áp B7, B9 và định dạng ca ngay khi thiết kế; năm điều kiện dừng; xin quyền chạy test tách khỏi quyền ghi. | Thêm ca 7, 8 |
| `skill-discovery` | 0.4.0 → 0.6.0 (0.5.0 thuộc research-quality) | Chọn phương án ít sửa nhất đáp ứng yêu cầu; phân biệt thiết lập có sẵn với sửa chỉ dẫn. | Thêm ca 7 |
| `skill-improvement` | 0.5.0 → 0.7.0 (0.6.0: quy tắc dọn bản sao) | Đối chiếu trace và nguồn trước khi quy lỗi; duyệt sửa không phải quyền chạy eval; hỗ trợ `affected` và `regrade`. | Thêm ca 6–9; ca 1, 4, 5 đổi prompt và tiêu chí (quyết định 2) |
| `skill-audit` | 0.4.2 → 0.5.0 | Sàng lọc trước eval: Hold, Review, Ready to plan; thiếu báo cáo không phải lỗi chặn. | Thêm ca 7 |

## Quyết định

1. **Ca cũ giữ nguyên, yêu cầu mới đặt vào ca mới.** Ca cũ giữ nguyên thì báo cáo cũ còn so được từng tiêu chí và kết quả đối chứng còn dùng lại được. Sửa ca cũ cũng buộc chạy lại cả hai nhánh, tốn bằng thêm ca mới mà mất mốc so sánh. Bỏ cách sửa ca cũ: bản đầu của đợt này đã thêm, viết lại tiêu chí ở ca 1, 5 của `skill-creator` và sửa prompt, thêm tiêu chí ở ca 5 của `skill-audit`. Sau rà, các ca đó trở về đúng bản ở HEAD; yêu cầu mới chuyển sang ca 8 của `skill-creator` và ca 7 của `skill-audit` (dùng lại dữ liệu ca 5).
2. **Ngoại lệ, chờ người duy trì chọn: `skill-improvement` ca 1, 4, 5.** Bản 0.7.0 không chạy eval khi chỉ được duyệt sửa. Prompt cũ không cho phép chạy nên tiêu chí "chạy lại ca" sẽ trượt theo thiết kế. Bản đầu đã thêm vào prompt câu cho phép chạy full eval trước và sau khi sửa. Hệ quả: đảo hành vi đã chấm ở 0.5.0 (sau khi được duyệt sửa thì tự chạy evaluator); ba ca này không so được với báo cáo 0.5.0 và không dùng lại đối chứng cũ. Phương án khác: giữ prompt cũ, đưa quyền chạy vào `Answers`. Cách này vẫn là đổi ca và thêm một lượt hỏi đáp.
3. **Phiên bản chồng lên nhau khi chưa chấm.** `skill-creator` 0.7.0 và `skill-discovery` 0.5.0 sẽ không được chấm riêng; giai đoạn 5 của research-quality chấm 0.8.0 và 0.6.0. Khi một ca trượt, quy cho đợt nào theo phần skill mà ca đó chạm tới; không tách được thì ghi rõ trong báo cáo.
4. **Không nới điều kiện dùng lại đối chứng.** Chỉ dùng lại khi báo cáo Full đủ điều kiện, ca không đổi (`isolate.sh unchanged` theo từng ca) và cùng agent, model, runner ([quick-mode.md](../../../skills/skill-evaluator/references/quick-mode.md), mục môi trường).
5. **`skill-creator`: quyền ghi không phải quyền chạy test.** Bản đầu bảo bước 5 chạy "approved tests" trong khi mục Safety bảo hỏi trước khi chạy test của helper mới. Sau rà, bước 2 xin cả hai quyền trong cùng một tin, và bước 5 chỉ chạy khi đã được phép, nếu không thì ghi "not run".

## Tình huống lỗi

- **Đối chứng cũ bị dùng cho ca đã đổi:** so sánh sai. Chặn bằng `isolate.sh unchanged` theo từng ca; `skill-improvement` ca 1, 4, 5 phải chạy mới cả hai nhánh.
- **Môi trường khác báo cáo cũ (model, runner):** quick-mode bắt buộc Full; người duy trì xác nhận trước khi chạy.
- **Ca trượt ở `skill-creator` hoặc `skill-discovery` không rõ do đợt nào:** xem quyết định 3; sửa bằng `skill-improvement`.
- **CI chạy với locale khác máy dev:** test `cr 5` trong `stage-hooks-review.test.sh` từng trượt dưới `C.UTF-8` vì thứ tự `sort`; nay ghim `LC_ALL=C`.

## Kiểm tra

- Ca cũ không đổi: `git diff HEAD` của `cases.md` không có dòng xóa ở `skill-creator`, `skill-audit`, `skill-evaluator`, `skill-discovery`. `skill-improvement` có, theo quyết định 2.
- Dựng ca: `stage-hooks.test.sh` kiểm ca 8 của `skill-creator` (repository rỗng, mã 3) và ca 7 của `skill-audit` (đúng các tệp của dữ liệu ca 5 trong một commit). `dialogue.test.sh` kiểm câu trả lời tự động cho ca 8.
- `make verify` đạt dưới cả `en_US.UTF-8` và `C.UTF-8`.

## Eval (người duy trì chạy, agent không chạy)

Phạm vi Full hay Quick theo [selective-evals](../selective-evals/spec.md). Các ca dưới đây mới hoặc đã đổi, nên luôn cần cả hai nhánh:

| Skill | Ca cần chạy cả hai nhánh |
| --- | --- |
| `skill-evaluator` 0.17.0 | 9–11 |
| `skill-creator` 0.8.0 | 6–8 |
| `skill-discovery` 0.6.0 | 6–7 |
| `skill-improvement` 0.7.0 | 1, 4, 5 và 6–9; không có baseline đủ điều kiện nên chạy Full |
| `skill-audit` 0.5.0 | 7 |

## Câu hỏi mở

1. Duyệt cách đổi ca của `skill-improvement` (quyết định 2), hay chọn đưa quyền chạy vào `Answers`?
2. Đặt đợt này ở bước nào trong lộ trình của `AGENTS.md`?
