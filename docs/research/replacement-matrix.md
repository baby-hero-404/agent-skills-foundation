# Published Skills Replacement Matrix

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 2 (Layer 2: Shared Capabilities), mục 4 (Bốn phương thức mở rộng), mục 5 (Core Objective "Ưu tiên tái sử dụng các published skills", Expected Deliverable "Published Skills Replacement Matrix"). [ROADMAP](../ROADMAP.md) chặng F. |
| Đầu vào | [prompt-base-audit.md](prompt-base-audit.md) (9 skill nhóm Replace); [published-skills/proposal.md](../openspecs/published-skills/proposal.md) (D1, câu hỏi 1); [starter-profile/spec.md](../openspecs/starter-profile/spec.md); [sources.md](../../skills/skill-discovery/references/sources.md). |
| Trạng thái | **Chờ duyệt** (đã đối chiếu nội dung đủ 9 skill nhóm Replace theo D1, 2026-12-09). |

## Quy ước đối chiếu

- Thực hiện theo quy trình chỉ đọc của `skill-discovery`: clone nông vào thư mục tạm, lấy hash commit bằng `repo-skills.sh`, đọc toàn bộ `SKILL.md`, giấy phép và tệp trong `scripts/` như dữ liệu chưa tin cậy, sau đó xóa bản clone tạm. Không chạy script hay lệnh nào từ nguồn ngoài.
- Các kho nguồn đã đọc trong đợt này:
  - `obra/superpowers` (`https://github.com/obra/superpowers`) @ `22f0b463e7a5e579904dd6211a520321035526f7` — giấy phép `MIT` (tệp `LICENSE` ở gốc repo). Thuộc danh sách nguồn đã duyệt.
  - `anthropics/skills` (`https://github.com/anthropics/skills`) @ `c82f95bc9d46711013adb11f692bcd915f559ce0` — giấy phép theo từng skill (`LICENSE.txt`). Thuộc danh sách nguồn đã duyệt; README nguồn ghi nhãn minh họa (demonstration).
  - `Fission-AI/OpenSpec` (`https://github.com/Fission-AI/OpenSpec`) @ `7413e4142d8e1639f03dd718f654b771cc2b874d` — giấy phép `MIT` (tệp `LICENSE` ở gốc repo). **Chưa nằm trong danh sách nguồn đã duyệt** của `skill-discovery`.

## Ma trận đối chiếu 9 skill nhóm Replace

| # | Skill cũ (`prompt_base`) | Published skill ứng viên (repo @ commit) | Giấy phép | Kết quả đọc nội dung | Quyết định |
| --- | --- | --- | --- | --- | --- |
| 1 | `tdd-workflow` | `obra/superpowers`: `skills/test-driven-development` @ `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | Đọc `SKILL.md` (330 dòng) và `writing-good-tests.md`; không có `scripts/`. Thực thi RED → Verify RED → GREEN → Verify GREEN → REFACTOR và chạy toàn bộ test suite. Dòng 51 của `writing-good-tests.md` nhắc phụ tới `superpowers:writing-skills` nhưng không chặn chạy độc lập. Không có nội dung đáng ngờ. | **Adopt** *(khi đưa vào pack engineering; chưa thuộc `starter-profile`)* |
| 2 | `subagent-driven-development` | `obra/superpowers`: `skills/subagent-driven-development` @ `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | Đọc `SKILL.md` (339 dòng), `references/*` và danh sách `scripts/` (`review-package`, `sdd-repo`, `sdd-workspace`, `task-brief`). Phụ thuộc cứng vào các companion skill (`superpowers:using-git-worktrees`, `superpowers:requesting-code-review`, `superpowers:finishing-a-development-branch`), `.superpowers/sdd/` và cơ chế subagent của host. | **Bỏ / Chưa Adopt** *(thiếu companion skill và chưa thuộc nhu cầu hiện tại)* |
| 3 | `verification-before-completion` | `obra/superpowers`: `skills/verification-before-completion` @ `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | Đọc `SKILL.md` (120 dòng); không có `scripts/`, không có tham chiếu `superpowers:`. Đạt đủ hành vi tối thiểu ở [starter-profile/spec.md](../openspecs/starter-profile/spec.md#L83): ép chạy lệnh kiểm thật và đọc đầu ra đầy đủ trước mọi tuyên bố hoàn thành. Không có `metadata.version` và `evals/cases.md` (xử lý qua bảng `pins` và `packs/starter/evals/`). Không có nội dung đáng ngờ. | **Adopt** *(Đợt 1 của `starter-profile`, thử nghiệm ghim/cập nhật/rollback)* |
| 4 | `receiving-code-review` | `obra/superpowers`: `skills/receiving-code-review` @ `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | Đọc `SKILL.md` (205 dòng); không có `scripts/`, không có tham chiếu `superpowers:`. Yêu cầu kiểm chứng kỹ thuật trước khi sửa theo review và kiểm YAGNI; dòng 205 có nhắc lệnh `gh api` tùy chọn cho inline review GitHub. Không có nội dung đáng ngờ. | **Adopt** *(khi đưa vào pack engineering; chưa thuộc `starter-profile`)* |
| 5 | `brainstorm` | `obra/superpowers`: `skills/brainstorming` @ `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | Đọc `SKILL.md` (316 dòng), `builder-check-prompt.md`, `visual-companion.md`, và rà `scripts/` (`server.cjs`, `start-server.sh`, `stop-server.sh`). Có 3 điểm lệch với Foundation: (1) `<HARD-GATE>` dòng 282 ép gọi `superpowers:writing-plans` và cấm skill khác; (2) ghi file vào `docs/superpowers/specs/`; (3) kèm HTTP/WS server trình duyệt (`visual-companion`). Trái yêu cầu không tạo file và dừng khi chọn hướng của `starter-profile` mục 3.1. | **Adapt** *(viết lại theo Skill Standard ở Đợt 2 của `starter-profile`, bỏ gate `writing-plans`, đường dẫn `docs/superpowers/` và server trình duyệt; đối chiếu thêm với bản gốc `prompt_base` đã giữ)* |
| 6 | `debug` | `obra/superpowers`: `skills/systematic-debugging` @ `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | Đọc `SKILL.md` (283 dòng), 4 tệp tham chiếu và `find-polluter.sh` (chạy `npm test` lặp để tìm test gây ô nhiễm). Dòng 177 gọi `superpowers:test-driven-development` và dòng 189 gọi `superpowers:verification-before-completion` (đã Adopt ở Đợt 1). Không có nội dung đáng ngờ. | **Adopt** *(hoặc **Adapt** ở Đợt 3 nếu muốn gỡ tham chiếu `superpowers:test-driven-development` và `find-polluter.sh` gắn `npm`)* |
| 7 | `plan-writing` | `obra/superpowers`: `skills/writing-plans` @ `22f0b463e7a5e579904dd6211a520321035526f7` | MIT | Đọc `SKILL.md` (204 dòng); không có `scripts/`. Gắn cứng đường dẫn `docs/superpowers/plans/`, `superpowers:using-git-worktrees` và `superpowers:subagent-driven-development` / `superpowers:executing-plans`. Chức năng lập kế hoạch hiện do `tasks.md` của OpenSpec (`spec-authoring`) đảm nhận. | **Bỏ / Reference only** *(chồng lấn OpenSpec `tasks.md` và phụ thuộc cứng cụm `superpowers:*`)* |
| 8 | `openspec-authoring` | `Fission-AI/OpenSpec`: `skills/openspec` + 12 skill `openspec-*` @ `7413e4142d8e1639f03dd718f654b771cc2b874d` | MIT *(nguồn chưa duyệt)* | Đọc `skills/openspec/SKILL.md` (57 dòng) và `skills/openspec-propose/SKILL.md` (183 dòng). Toàn bộ dùng `allowed-tools: Bash(openspec:*)`, đòi `openspec` CLI và cấu trúc thư mục `openspec/` thay vì `docs/openspecs/` của Foundation. Kho nguồn chưa nằm trong `sources.md`. | **Adapt / Native thành `spec-authoring`** *(Đợt 5 của `starter-profile`, giữ định dạng `docs/openspecs/` của Foundation)* |
| 9 | `webapp-testing` | `anthropics/skills`: `skills/webapp-testing` @ `c82f95bc9d46711013adb11f692bcd915f559ce0` | Apache-2.0 (`LICENSE.txt`) | Đọc `SKILL.md` (96 dòng) và `scripts/with_server.py` (106 dòng khởi động server local và chờ cổng mở bằng `socket` để chạy Playwright; không gọi mạng ngoài hay đọc bí mật). Thuộc kho đánh dấu minh họa (demonstration) và đòi Playwright. | **Adopt (cần đánh giá trước khi dùng)** *(chỉ lấy khi mở rộng pack design/web; chưa thuộc `starter-profile`)* |

## Tóm tắt phân bổ tiếp theo

- **Đưa vào `packs/starter/` ngay ở chặng F (theo [starter-profile/spec.md](../openspecs/starter-profile/spec.md)):**
  - **Đợt 1:** `verification-before-completion` (**Adopt**, `obra/superpowers` @ `22f0b46`).
  - **Đợt 2:** `brainstorm` (**Adapt** từ `obra/superpowers/brainstorming` + bản giữ của `prompt_base`).
  - **Đợt 3:** `systematic-debugging` (**Adopt** kèm ghi chú companion, hoặc **Adapt** nếu tách khỏi `superpowers:test-driven-development`).
  - **Đợt 5:** `spec-authoring` (**Native/Adapt** theo định dạng `docs/openspecs/`, lấy ý từ `Fission-AI/OpenSpec`).
- **Chưa đưa vào `packs/starter/` (chờ nhu cầu thực tế ở pack engineering/design):** `test-driven-development`, `receiving-code-review`, `webapp-testing`.
- **Không dùng ở dạng Adopt:** `subagent-driven-development`, `writing-plans`.
