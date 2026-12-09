# Proposal: Examples và thử nghiệm thật (chặng E)

| | |
| --- | --- |
| Phục vụ | [ROADMAP](../../ROADMAP.md) chặng E và cổng của M1. [VISION](../../VISION.md) mục 3 (`examples/`), mục 5 (Success Criteria 1 và 2). |
| Liên quan | [repository-lifecycle](../repository-lifecycle/proposal.md) (skill đánh giá vòng đời, OpenSpec riêng); [extensions](../extensions/proposal.md) (profile dựng bằng extension). |
| Quy mô | Medium |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-08). Chưa implement; các câu hỏi trong tài liệu vẫn mở và cần trả lời trước khi bắt đầu chặng tương ứng. |

## Problem

20 skill đều đã có ca kiểm tra, nhưng ca kiểm tra dùng fixture nhỏ. Chưa ai dùng Foundation từ đầu đến cuối trên một project thật, nên chưa biết skill nào thiếu, chồng lấn hay khó dùng khi đi qua các giai đoạn của vòng đời. VISION mục 3 cũng có `examples/` nhưng chưa có ví dụ nào.

## Goal

1. **Thử nghiệm thật:** dùng Foundation để xây một project mới từ ban đầu, ít nhất qua các giai đoạn 1–4 của vòng đời (VISION mục 6), và biến mỗi vướng mắc thành một việc cụ thể trong Foundation.
2. **Examples:** ba ví dụ ở `examples/` theo VISION mục 3.

## Success

- Có nhật ký thử nghiệm: mỗi lần dùng skill ghi skill nào, giai đoạn nào, đạt hay vướng, và vướng thì đi về đâu.
- Mỗi vướng mắc có một đích: một ca kiểm tra mới và `skill-improvement`, một mục trong chặng D hay F, hoặc ghi "không xử lý" kèm lý do.
- `examples/project-context/` chạy hết chuỗi `project-bootstrap` → `project-analysis` → `rule-discovery` → `knowledge-management` trên một repo mẫu (Success Criteria 2).
- `examples/developer-profile/` và `examples/research-profile/` dựng hoàn toàn bằng extension (Success Criteria 1).

## Non-goals

- Không đưa nội dung, tên hay quyết định của project thử nghiệm vào repository này (D1).
- Không sửa skill ngay trong lúc thử nghiệm; sửa đi qua `skill-improvement` ở bước riêng.

## Assumptions

- Đợt thử nghiệm đầu bắt đầu **trước khi chặng B (báo cáo PASS) xong**, nên dùng skill chưa có báo cáo PASS cho phiên bản hiện tại. Vì vậy một vướng mắc có thể là lỗi nền của skill, lỗi của luồng, hay giới hạn của agent; nhật ký ghi cả ba khả năng và không kết luận sớm (D3).

## Decisions

| ID | Đề xuất | Lý do |
| --- | --- | --- |
| D1 | **Project thử nghiệm ở ngoài và ẩn danh.** Repository này chỉ ghi điều về Foundation: skill nào, giai đoạn nào, vướng gì, đầu vào thu gọn đủ để tái hiện. Không ghi tên, đường dẫn hay nội dung chuyên ngành của project. (Người duy trì, 2026-12-08.) | Base không chứa cá nhân hóa (`AGENTS.md`, quy tắc 5). |
| D2 | Thử nghiệm bắt đầu ngay sau chặng A và C, xen với các chặng còn lại (ROADMAP, đã duyệt). Chặng E đóng khi đạt Success. | Thử nghiệm thật cho phản hồi nhanh nhất. |
| D3 | Nhật ký ở `docs/research/trials/<YYYY-MM-DD>-trial.md`, một tệp cho mỗi đợt; mỗi dòng: ngày, giai đoạn, skill, kết quả, đích. | Theo dõi được, không lẫn với tài liệu quyết định. |
| D4 | Vướng mắc do skill làm sai thì đi theo đường của `skill-improvement`: tạo ca kiểm tra tái hiện trước, rồi mới sửa. | D2 của Skill Engineering P1: chỉ sửa dựa trên bằng chứng. |
| D5 | Project chưa có mã thì đi từ giai đoạn 1 (Vision, Problem), không chạy `project-bootstrap` hay `project-analysis` cho tới khi có mã. | Hai skill đó đọc repository đã có nội dung. |
| D6 | `examples/project-context/` dùng một repo mẫu nhỏ, trung lập, tạo riêng cho ví dụ (không phải project thử nghiệm). | D1. |
| D7 | Profile ví dụ làm sau khi chặng D trả lời câu hỏi profile. | Phụ thuộc định dạng extension. |

## Câu hỏi cho người duy trì

1. ~~Agent nào dùng cho thử nghiệm trước?~~ **Antigravity** (người duy trì, 2026-12-08). Câu hỏi gốc: agent nào dùng cho thử nghiệm trước? Đề xuất: một agent đã `supported` (Codex CLI hoặc Antigravity) cho đợt đầu, để tách lỗi của skill khỏi giới hạn chưa xác minh của Claude Code (việc nạp quy tắc của project).
2. ~~Nhật ký thử nghiệm có nên~~ Giữ `docs/research/trials/` (D3) (người duy trì, 2026-12-08). Câu hỏi gốc: nhật ký thử nghiệm có nên nằm ở `evals/trials/` thay vì `docs/research/trials/` không? (VISION mục 3: `evals/` là "kiểm chứng chất lượng".)
