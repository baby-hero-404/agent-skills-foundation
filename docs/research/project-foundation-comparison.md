# So sánh nguồn cho `project-foundation`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 6 (vòng đời, mô hình trưởng thành, cổng kiểm định) và mục 5 (Success Criteria 2). Ghi chú nghiên cứu [project-foundation.md](notes/project-foundation.md); phần 1a và 1b của [OpenSpec repository-lifecycle](../openspecs/repository-lifecycle/tasks.md), nay gộp vào skill này. |
| Ngày đọc | 2026-12-13 |
| Trạng thái | Chờ duyệt. Người duy trì yêu cầu viết skill (2026-12-13), chọn gộp `repository-lifecycle` vào đây và cho skill soạn tài liệu còn thiếu, mỗi tệp một lần duyệt. |

## Kết quả `skill-discovery`

- **Skill trong repository này:** không skill nào chuẩn bị một project trước khi triển khai. Gần nhất là `project-analysis` (đọc mã có sẵn), `project-bootstrap` (tạo context cho repo đã có mã), `context-audit`, `rule-audit`, `skill-audit` (đánh giá một phần). Pack `general` có `brainstorm`, `grill-me`, `deep-research`, `evidence-evaluation` cho từng câu hỏi riêng; pack `engineering` có `spec-authoring`.
- **Skill cài trên máy (`~/.claude/skills`, `~/.agents/skills`):** không có skill nào về vòng đời, mức trưởng thành hay readiness.
- **Published skill:** **chưa kiểm tra** (bước này không dùng mạng). Ghi chú nghiên cứu liệt kê AWS AI-DLC, BMAD-METHOD, Spec Kit, Matt Pocock Skills, Superpowers, OpenSpec nhưng chưa đọc kỹ và chưa ghim commit. Chạy `skill-discovery` có mạng trước khi coi skill này là Build thay vì Adopt hay Adapt.

## Các nguồn đã đọc

| Nguồn | Phiên bản | Dùng cho |
| --- | --- | --- |
| [project-foundation.md](notes/project-foundation.md) | 2026-12-10 | Bảy câu hỏi, quy trình bảy bước, danh mục nền tảng, nguyên tắc, kiểm agent hiểu dự án |
| [project-foundation-report.md](../guides/project-foundation-report.md) | chờ duyệt | Cách lập; các mức, cổng, kết luận và mẫu (nay chuyển vào `references/foundation-report.md` của skill) |
| [VISION](../VISION.md) mục 6 | bản hiện tại | 7 giai đoạn, 6 cấp trưởng thành, 5 cổng |
| [repository-lifecycle-assessment.md](repository-lifecycle-assessment.md) | 2026-12-08 | Cách đọc thứ tự làm việc qua ngày commit đầu tiên |
| [Nhật ký M1.3](trials/2026-12-13-m1-3-real-project-trial.md) | 2026-12-13 | Lần lập tay đầu tiên trên một project chưa có mã: soạn requirements, kiến trúc, ADR dạng đề xuất, mỗi dòng có nguồn, tách điểm chưa quyết |
| `skills/project-analysis/references/git-reading.md`, `scripts/git-read.sh` | bản trong repository | Đọc git an toàn |

## Lấy gì, bỏ gì

| Lấy | Bỏ | Lý do |
| --- | --- | --- |
| Bảy câu hỏi, các mức xếp loại, bốn cổng trước implementation, ba kết luận | 63 bước của [repository-development-lifecycle.md](notes/repository-development-lifecycle.md) | Phần lớn 63 bước là quy trình, không có bằng chứng trong tệp; đòi đủ trái nguyên tắc "minimum sufficient foundation" |
| Cấp trưởng thành và thứ tự làm việc (từ `repository-lifecycle`), chỉ khi có repository | Một skill riêng cho phần này | Hai skill sẽ tranh cùng câu hỏi "đã sẵn sàng chưa" (người duy trì chọn gộp) |
| Soạn tài liệu còn thiếu dạng đề xuất: tệp mới, mỗi tệp một lần duyệt, mỗi dòng có nguồn, mục "Open points" | Tự ra quyết định thay chủ project; sửa tệp có sẵn | Cách đã chạy được ở M1.3 và được người duy trì duyệt |
| Kịch bản kiểm agent hiểu dự án, kèm câu trả lời và nguồn; người dùng chạy trong phiên mới | Agent tự chấm mình | Agent tự đánh giá không phải bằng chứng (ghi chú, mục 9) |
| Gợi ý skill khác cho từng câu hỏi | Làm lại nghiên cứu, phân tích mã, viết context | Báo cáo gom kết quả, không làm lại việc của skill khác |
| Không chạy build, test, script của repository đích | — | An toàn; "build/test chạy được" là `unclear` nếu không có đầu ra |

## Công cụ

- Không viết script mới. Chép nguyên vẹn `git-read.sh` và `git-reading.md` (bản sao dùng chung, kiểm bởi `make verify` phần `copies`).
- Các mức, cổng, kết luận, danh mục và mẫu ở `skills/project-foundation/references/foundation-report.md`, để skill dùng được khi cài ở nơi khác; hướng dẫn trong `docs/guides/` trỏ tới đó thay vì giữ bản thứ hai.
