# Proposal: `repository-lifecycle`

> **Gộp vào `project-foundation` (người duy trì, 2026-12-13).** Xem ghi chú ở [tasks.md](tasks.md). Các quyết định D1–D9 bên dưới là lịch sử; D1 (chỉ đọc) được thay: skill mới được tạo tệp mới khi người dùng duyệt từng tệp.

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 6 (Vòng đời phát triển repository: 7 giai đoạn, mô hình trưởng thành, cổng kiểm định, anti-patterns). Mục 5, Success Criteria 2: "Một project mới có thể sử dụng foundation để … quản lý knowledge một cách nhất quán." |
| Đầu vào | [repository-lifecycle-assessment.md](../../research/repository-lifecycle-assessment.md): đánh giá thủ công project này, sẽ là ca thử đầu tiên. Nguồn tham khảo: [repository-development-lifecycle.md](../../research/notes/repository-development-lifecycle.md) (chỉ là tài liệu tham khảo, không phải quyết định). |
| Quy mô | Medium (`proposal.md`, `specs.md`, `tasks.md`) |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08). Chưa viết skill; các câu hỏi cuối tài liệu vẫn mở. Đã là bước 12 trong bảng Lộ trình của [AGENTS.md](../../../AGENTS.md). |

## Problem

VISION mục 6 mô tả vòng đời repository, nhưng chưa có gì giúp một project (mới hoặc có sẵn) biết **nó đang ở đâu** và **nên làm gì tiếp**. Chính project này là ví dụ: [đánh giá](../../research/repository-lifecycle-assessment.md) cho thấy giai đoạn 4 và 6 xong trước giai đoạn 3, và không ai phát hiện cho tới khi đọc thủ công. `project-analysis` hiểu kiến trúc và stack; `context-audit` đánh giá file context; `skill-audit` đánh giá thư viện skill. Không skill nào đối chiếu cả repository với vòng đời.

## Goal

Một skill `repository-lifecycle` 0.1.0 theo [Skill Standard](../../../core/standards/skill-standard.md). Nó **chỉ đọc**: đối chiếu một repository với 7 giai đoạn, mô hình trưởng thành và 5 cổng kiểm định của VISION mục 6, rồi báo giai đoạn nào thiếu và việc nên làm tiếp.

## Success

- Chạy trên một repository gần trống, skill báo cấp trưởng thành 0 và đề xuất việc đầu tiên của giai đoạn 1, không đòi đủ mọi hạng mục.
- Chạy trên repository có mã nhưng thiếu nền (như project này), skill báo cấp thực tế thấp hơn cấp mà nội dung gợi ý, nêu cổng nào không đạt kèm bằng chứng (đường dẫn hoặc lệnh đã chạy), và nêu thứ tự thực tế lệch ở đâu.
- Kết quả trên project này khớp với [bản đánh giá thủ công](../../research/repository-lifecycle-assessment.md) ở các kết luận chính (cấp, cổng, giai đoạn thiếu).
- Qua `skills-ref validate`, checklist của Skill Standard, và có báo cáo đánh giá kết luận đạt.

## Non-goals

- Không tạo hay sửa file trong repository đích (xem D1).
- Không dựng PRD, thiết kế UI, CI/CD hay cấu hình công cụ. Đó là việc của skill khác hoặc của người dùng.
- Không đặt tên công cụ, agent hay ngôn ngữ cụ thể làm tiêu chuẩn (VISION mục 6).
- Không thay `project-analysis`, `context-audit`, `rule-audit`, `skill-audit`.

## Assumptions

- VISION mục 6 là tiêu chuẩn đối chiếu và không đổi trong lúc làm.
- Skill chạy được trên repository không có git, với kết quả hạn chế (D5).

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | **Chỉ đọc.** Skill đánh giá và đề xuất bước kế tiếp; không ghi file. Việc tạo tài liệu hay cấu hình do người dùng hoặc skill khác làm. (Người duy trì chọn ngày 2026-12-08.) | Giống D4 của P1 và `skill-audit`. Tránh chồng lấn với `project-bootstrap` và `skill-creator`. |
| D2 | Trung lập: không nhắc tên công cụ, agent hay ngôn ngữ. Hạng mục kiểm theo vai trò ("có công cụ chạy kiểm tra tự động trước khi merge"), không theo tên (`.github/workflows`). | VISION mục 6 và mục 5 ("tương thích nhiều agent"). |
| D3 | Mọi nhận định kèm bằng chứng: đường dẫn đã mở hoặc lệnh đã chạy với đầu ra. Không kiểm được thì ghi "không rõ", không đoán. Không suy ra giai đoạn từ tên thư mục. | Cùng nguyên tắc với `rule-discovery` (rule dựa trên evidence). |
| D4 | Tương xứng quy mô: chỉ kiểm các hạng mục thuộc cấp hiện tại và cấp kế tiếp. Không đòi project nhỏ có đủ 63 hạng mục. | VISION mục 6: "áp dụng tương xứng với quy mô và độ phức tạp, không phải quy trình thác nước". |
| D5 | Thứ tự thực tế lấy từ `git log` (ngày commit đầu tiên của từng phần). Không có git thì bỏ phần này và nói rõ. | Đó là bằng chứng kiểm được duy nhất về thứ tự. |
| D6 | Không lặp việc của skill khác. Muốn hiểu kiến trúc thì đề xuất `project-analysis`; context tệ thì `context-audit`; rule thì `rule-audit`; thư viện skill thì `skill-audit`. Gọi bằng tham chiếu mềm (skill-composition). | VISION mục 5: "Hạn chế duplication". |
| D7 | Đặt trong `skills/` (base), vì skill không chứa kiến thức chuyên ngành hay sở thích. | AGENTS.md quy tắc 5. |
| D8 | Dùng project này làm ca thử đầu tiên; bản đánh giá thủ công là kết quả tham chiếu. | Đã có sẵn, và là ca thật. |
| D9 | Làm theo 3 phần như P1 (so sánh nguồn, công cụ, viết skill), mỗi phần dừng chờ duyệt. | AGENTS.md quy tắc 4. |

## Câu hỏi cho người duy trì

1. ~~Thêm bước 12 vào bảng Lộ trình của AGENTS.md và duyệt OpenSpec này?~~ Đã làm (người duy trì, 2026-12-08). Theo [ROADMAP](../../ROADMAP.md) nguyên tắc 1, việc dở (G0, G1) chưa đóng; bước mới này không phụ thuộc chúng nhưng làm xen.
2. **VISION mục 4.2 (Project Intelligence) có thêm một dòng `repository-lifecycle` không?** VISION chỉ liệt kê 20 skill; tôi không tự sửa bảng đó (AGENTS.md quy tắc 1). Nếu không thêm, skill vẫn phục vụ mục 6.
3. **Phối hợp với `project-bootstrap`:** bootstrap khởi tạo context cho repo có sẵn. Đề xuất: chỉ gợi ý `project-bootstrap` khi repository **đã có mã** nhưng thiếu context (`AGENTS.md`); repository còn trống hoặc ở cấp 0 thì gợi ý việc của giai đoạn 1 (Vision, Problem), không gợi ý bootstrap. Đề xuất này khớp D5 của [examples-and-trial](../examples-and-trial/proposal.md). Chờ người duy trì xác nhận.
