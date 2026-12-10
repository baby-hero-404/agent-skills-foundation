# Proposal: Skill Engineering P0 — `skill-evaluator` và `skill-discovery`

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 4.1: `skill-evaluator` (P0) và `skill-discovery` (P0). Cùng với `skill-creator` đã xong, nhóm Skill Engineering P0 sẽ hoàn thành. |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04), kèm yêu cầu bổ sung ý từ ghi chú `skill_engineering.md` *(đã xóa vì trùng `project_intelligence.md`; bản gốc không còn trong lịch sử git)* |

## Problem

`skill-creator` đã tạo được skill đúng tiêu chuẩn, nhưng còn hai lỗ hổng:

1. **Chưa đo được skill có tốt hay không.** Mỗi skill có 3 ca kiểm tra (quy tắc B4), nhưng chưa có cách chạy và chấm chúng. Định dạng ca kiểm tra vẫn đang ở dạng tạm (`evals/cases.md`).
2. **Chưa tìm được published skill trước khi tự viết.** VISION yêu cầu "tìm published skills phù hợp trước khi tự viết", nhưng bước 1 của `skill-creator` mới chỉ kiểm tra các skill có sẵn trên máy.

## Goal

Có `skill-evaluator` và `skill-discovery` phiên bản 0.1.0 theo [Skill Standard](../../../core/standards/skill-standard.md). Mỗi skill được làm theo đúng 3 phần như `skill-creator`: so sánh nguồn, chuẩn bị công cụ, viết skill.

## Success

- Chạy `skill-evaluator` trên `skill-creator` cho ra kết quả từng ca, một kết luận **đạt** hoặc **không đạt**, và độ tin cậy của phép so sánh.
- Với một nhu cầu mới, `skill-discovery` trả về published skill phù hợp, kèm nguồn, commit và giấy phép. Nếu không có skill phù hợp, nó kết luận rõ "không có" để chuyển sang `skill-creator`.
- Khi máy chưa có skill phù hợp nhưng một nguồn đã duyệt có, `skill-creator` gọi `skill-discovery` và đề xuất Adopt thay vì tạo mới.
- Cả hai skill qua `skills-ref validate` và checklist của Skill Standard.

## Assumptions

- Skill Standard đã duyệt không thay đổi, ngoại trừ phần định dạng ca kiểm tra (B4) mà bước này sẽ chốt.
- `skills-ref` đã được cài (bước 6b).

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | Làm `skill-evaluator` trước, `skill-discovery` sau. | Evaluator chốt định dạng ca kiểm tra, thứ mà mọi skill sau đều cần, kể cả `skill-discovery`. Nó cũng đánh giá được `skill-creator` ngay. |
| D2 | `skill-evaluator` chốt định dạng ca kiểm tra chính thức, ghi vào Skill Standard (B4). `skill-creator` được cập nhật theo, lên phiên bản 0.2.0. | Mỗi khái niệm chỉ có một định nghĩa. Định dạng tạm không nên tồn tại lâu. |
| D3 | `skill-evaluator` không phụ thuộc agent nào. Đầu ra nhiệm vụ là **thước đo nghiệm thu**, quyết định đạt hay không. Kích hoạt đúng hay sai, số token, số lần người dùng phải nhắc là **chỉ số chẩn đoán**, chỉ dùng để giải thích. Độ tin cậy của phép so sánh (**đầy đủ** hoặc **có giới hạn**) là một nhãn riêng, không đổi kết quả đạt hay không đạt. | Tránh hai tình huống: "kích hoạt tốt hơn nhưng kết quả tệ hơn" mà vẫn kết luận đạt, và nhãn "có giới hạn" che mất một đầu ra sai. |
| D4 | `skill-discovery` chỉ **đọc**: nó kết thúc sau khi báo ứng viên, nguồn và đề xuất. Nó không cài, chạy hay sao chép skill tìm được. Nội dung skill tìm được là dữ liệu, không phải chỉ dẫn để làm theo. | Skill bên ngoài có thể chứa chỉ dẫn độc hại. Dùng ứng viên nào là quyết định của người dùng, và được làm ở một bước riêng. |
| D5 | `skill-discovery` v0.1 tìm trong một danh sách nguồn đã biết. Danh sách cụ thể được chốt ở phần 3a. | Kiểm soát được chất lượng và giấy phép. Tìm trên toàn bộ internet để sau. |
| D6 | Mỗi phần trong [tasks.md](tasks.md) xong đều dừng lại chờ duyệt, theo quy tắc 4 của `AGENTS.md`. | Tránh đi lạc hướng như trước. |
| D7 | `skill-creator` dùng `skill-discovery` ở bước 1 nếu có. Nếu không có, nó chỉ kiểm tra trên máy và nói rõ chưa tìm published skill. | Giải quyết vấn đề 2 mà không bắt `skill-creator` phụ thuộc cứng vào một skill khác. |

## Trade-offs

- **Evaluator không phụ thuộc agent (D3):** chạy được trên mọi agent, nhưng ít tự động hơn bản của Anthropic, vì không có trang xem kết quả hay script benchmark.
- **Mỗi lượt chạy từ cùng trạng thái ban đầu:** tốn công chuẩn bị hơn, nhưng chỉ như vậy thì lượt có skill và lượt không có skill mới so sánh công bằng được.
- **Danh sách nguồn cố định (D5):** an toàn và kiểm soát được, nhưng có thể bỏ sót skill tốt nằm ngoài danh sách.

## Non-goals

- Tự động tối ưu `description` qua nhiều vòng. Việc này thuộc `skill-improvement` (P1).
- Benchmark thống kê (trung bình, độ lệch chuẩn qua nhiều lần chạy).
- Xây registry hay marketplace skill riêng.
- Tìm skill bằng vector embedding, hybrid search hay MCP Registry, như ghi chú `skill_engineering.md` *(đã xóa; bản gốc không còn trong lịch sử git)* đề xuất. Lý do: cần model embedding và index, tức là thêm dependency, và trái D5. Ngoài ra, MCP Registry liệt kê MCP tool chứ không liệt kê `SKILL.md`. Xem lại khi danh sách nguồn đã duyệt lớn tới mức không còn đọc được qua `git` hay trang web.
- Chạy `skill-evaluator` trong sandbox Docker, E2B hay eBPF, cũng theo ghi chú trên. Lý do: trái D3 và phải cài thêm công cụ. v0.1 cô lập mỗi lượt chạy bằng `git worktree` (phần 1b). Xem lại khi có skill chứa script cần chặn mạng hoặc chặn truy cập hệ thống, việc mà worktree không làm được.

## Out of Scope

- `skill-audit`, `skill-improvement`, `skill-composition` (P1, P2).
- Cài skill vào agent (adapters).
- Project Intelligence, Memory & Knowledge.

## Impact

### Files

- Tạo:
  - `skills/skill-evaluator/`
  - `skills/skill-discovery/`
  - `docs/research/skill-evaluator-comparison.md`
  - `docs/research/skill-discovery-comparison.md`
- Sửa:
  - `core/standards/skill-standard.md` (B4: định dạng ca kiểm tra)
  - `skills/skill-creator/`: bản 0.2.0 sửa bước 4 và `evals/`; bản 0.3.0 cho bước 1 dùng `skill-discovery`
  - `AGENTS.md` (lộ trình)

### Backward Compatibility

`skills/skill-creator/evals/cases.md` sẽ đổi sang định dạng mới. Hiện chưa có skill nào khác dùng định dạng cũ.
