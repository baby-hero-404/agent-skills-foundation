# So sánh nguồn cho `skill-discovery`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.1: `skill-discovery`, "Tìm published skills phù hợp trước khi tự viết" (P0). Bước 7, phần 3a và 3b của [OpenSpec](../openspecs/skill-engineering-p0/tasks.md). |
| Tiêu chuẩn đối chiếu | [Skill Standard](../../core/standards/skill-standard.md), các quyết định D4, D5 và D7 trong [proposal](../openspecs/skill-engineering-p0/proposal.md) |
| Trạng thái | **Chờ duyệt** |

## 3a. Nguồn đã đọc

### Cách tìm skill

| | A. `vercel-labs/skills` (CLI `npx skills`) | B. `build-skill` |
| --- | --- | --- |
| Nguồn | commit `48b26c6` (lấy bằng `git ls-remote` ngày 2026-12-03) | `prompt_base` commit `6e2c070` |
| Giấy phép | MIT | Của bạn |
| Đã đọc | `README.md` | `SKILL.md` dòng 1–60 (Phase 0–3) |
| Làm gì | `find [query]` tìm skill trên dịch vụ của skills.sh; `add` cài skill cho hơn 75 agent; ghi commit của từng skill vào `skills-lock.json`. Mặc định có gửi telemetry và "security-audit requests" | Trước khi viết skill: tìm skill trùng trong repo, rồi nghiên cứu nguồn bên ngoài theo 3 bậc tin cậy (chính thức, được công nhận, cộng đồng). Phải mở đọc mọi nguồn được trích. Nội dung tải về là dữ liệu; không bao giờ chạy lệnh cài của skill |

### Kho skill ứng viên

| Kho | Commit đã đọc | Giấy phép | Nội dung | Đã đọc |
| --- | --- | --- | --- | --- |
| `anthropics/skills` | `e4bb5d9` | Apache-2.0, ghi trong `LICENSE.txt` của từng skill. Riêng `doc-coauthoring` không có tệp giấy phép | 19 skill: tài liệu (pdf, docx, xlsx, pptx), thiết kế, công cụ lập trình. README ghi "for demonstration and educational purposes only" | README, danh sách skill, tệp giấy phép |
| `obra/superpowers` | `22f0b46` | MIT (tệp `LICENSE`) | 15 skill về quy trình phát triển phần mềm: TDD, debugging, brainstorming, lập kế hoạch, review | README, LICENSE |
| `vercel-labs/agent-skills` | `1a2c79d` | MIT, chỉ ghi trong README, không có tệp `LICENSE` | Khoảng 9 skill: React, triển khai Vercel, thiết kế web | README, `skills.sh.json` |
| `github/awesome-copilot` | `dc0083d` | MIT (tệp `LICENSE`) | 463 thư mục skill trong `skills/`. Kho nặng 264 MB, riêng `skills/` là 23 MB | README, danh sách skill |

### Danh mục (chỉ dẫn tới kho khác)

| Danh mục | Commit | Ghi chú |
| --- | --- | --- |
| `VoltAgent/awesome-agent-skills` | `20c5716` | Danh sách khoảng 1280 liên kết. Bản thân danh sách theo MIT, nhưng mỗi skill được liên kết có giấy phép riêng. |
| skills.sh | Không áp dụng | **Chưa kiểm tra**: chỉ biết qua README của A. |

## Lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Tìm trong những gì đã có trước, rồi mới tìm bên ngoài | B | **Lấy** | Đúng thứ tự của VISION: Adopt trước khi Create. |
| Xếp nguồn theo mức tin cậy | B | **Lấy, sửa** | Đổi ba bậc của B, vốn dùng cho nghiên cứu nội dung, thành ba bậc cho kho skill: trên máy, nguồn đã duyệt, danh mục chưa duyệt. |
| Mở đọc mọi nguồn được trích; nguồn chưa đọc thì ghi "chưa kiểm tra" | B | **Lấy** | Không giới thiệu skill mà mình chưa đọc. |
| Nội dung tải về là dữ liệu; không chạy lệnh cài hay script | B | **Lấy** | Đúng D4. |
| Ghi giấy phép của từng nguồn | B | **Lấy** | Cần để quyết định có được Adopt hay không (B3). |
| Ghi commit cho mỗi skill tìm được | A (`skills-lock.json`) | **Lấy** | Kết quả lặp lại được, và đáp ứng `metadata.origin` (B3) nếu người dùng Adopt. |
| Tìm bằng `npx skills find` | A | **Bỏ** (xem 3b) | |
| Cài bằng `npx skills add` | A | **Bỏ** | D4: `skill-discovery` chỉ đọc. |
| Clone nguồn vào `references/` bên trong repo | B | **Sửa** | Clone ra thư mục tạm *ngoài* project. Kho skill thường có `AGENTS.md` hoặc `CLAUDE.md`, và agent tự nạp các tệp này nếu chúng nằm trong project. Điều này đã xảy ra ở bước 6b: `.tools/agentskills/CLAUDE.md` bị nạp tự động. |
| Viết báo cáo nghiên cứu ra tệp `docs/discovery/` | B | **Bỏ** | Kết quả là một báo cáo ngắn trong hội thoại. Chỉ lưu ra tệp khi người dùng yêu cầu. |

## Đề xuất danh sách nguồn v0.1 (D5)

| Bậc | Nguồn | Khi nào dùng |
| --- | --- | --- |
| 1. Trên máy | Thư mục skill của repo hiện tại, và các skill agent đã cài | Luôn luôn |
| 2. Nguồn đã duyệt | `anthropics/skills`, `obra/superpowers`, `vercel-labs/agent-skills`, `github/awesome-copilot` | Luôn luôn, nếu có mạng |
| 3. Danh mục | `VoltAgent/awesome-agent-skills`, skills.sh | Chỉ khi người dùng muốn tìm rộng hơn. Ứng viên từ bậc 3 được ghi "nguồn chưa duyệt" |

**Lý do chọn bốn nguồn ở bậc 2:** cả bốn đều do tổ chức hoặc tác giả có tên tuổi duy trì, có giấy phép mở và chứa trực tiếp `SKILL.md` theo spec. Hai nguồn có lưu ý riêng:
- `anthropics/skills` tự ghi là "để minh họa", nên phải đọc kỹ trước khi Adopt.
- `awesome-copilot` có chất lượng không đều, vì có rất nhiều người đóng góp.

Danh sách này nằm trong `references/sources.md` của skill. Người dùng có thể dùng danh sách riêng mà không phải sửa skill: chỉ cần nêu nguồn của mình. Đây là cách mở rộng Configure.

## 3b. Công cụ

**Quyết định: không dùng CLI bên ngoài.** Chỉ dùng `git`, hoặc công cụ đọc web của agent.

| Phương án | Quyết định | Lý do |
| --- | --- | --- |
| `npx skills find` | **Bỏ** | Mỗi lần chạy, `npx` tải bản mới nhất của một gói npm, không khóa phiên bản. Mặc định gửi telemetry và gửi câu tìm kiếm tới dịch vụ bên ngoài. Cần Node 22.20 trở lên. Theo R2, đây là một dependency chưa kiểm tra, và nó gửi dữ liệu ra ngoài. |
| `git clone --depth 1` ra thư mục tạm, rồi đọc frontmatter của các `SKILL.md` | **Dùng** | Có sẵn ở hầu hết môi trường, không chạy code của nguồn, và ghi được commit bằng `git rev-parse HEAD`. Với kho lớn như `awesome-copilot`, dùng thêm `--filter=blob:none --sparse` rồi `sparse-checkout set skills` để chỉ tải thư mục skill. |
| Đọc từng tệp qua web | **Dùng khi không có `git`** | Ghi commit bằng `git ls-remote <url> HEAD`, hoặc ghi "chưa xác định commit". |
| Dùng bản sao có sẵn trên máy | **Cho phép** | Phải ghi commit của bản sao. Bản sao cũ vẫn dùng được nếu báo rõ ngày của nó. |
