# Implementation Map: Extensions

**Goal:** người dùng tạo và cài được extension đầu tiên mà không sửa core.
Trạng thái: **đã duyệt** (người duy trì, 2026-12-08), design.md cũng đã duyệt. Phase 1–3 đã làm và duyệt. **Chặng D đã đóng** (người duy trì duyệt, 2026-12-08) với hai mục không làm, ghi bên dưới.

**Depends on:** chặng A (`make verify`) xong (đã xong). Câu hỏi 1 và 2 trong [proposal.md](proposal.md) có đề xuất trả lời trong [design.md](design.md); Phase 2 chỉ bắt đầu khi người duy trì xác nhận. Chặng B bị bỏ qua, không chặn phần này.

## Phase 1: Thiết kế

- [x] [design.md](design.md): định dạng extension (D1), cách nạp rule và knowledge (câu hỏi 2), profile (câu hỏi 1), cách adapter xử lý trùng tên (D4). Chờ duyệt.
- [x] Đọc lại audit để liệt kê đúng các quy tắc thuộc `core/policies/` (D6): kết quả ở mục 6 của design.md.

## Phase 2: Lát cắt

- [x] Extension mẫu nhỏ trong `extensions/example/` (1 skill, 1 file rules, 1 file knowledge).
- [x] Cài qua adapter trên một agent ở phạm vi `project`; ghi bằng chứng. (Codex, project scope, project git tạm: `check` OK, `uninstall` sạch; `core/` và `skills/` không đổi.)
- [x] Thử trùng tên với một skill của base (D4). (Bị từ chối: `skill name conflict for 'skill-audit'`, exit 1.)
- [x] Mở rộng `Makefile` để `validate` và `test` quét cả `extensions/example/` (hiện chỉ quét `skills/`); `make verify` vẫn xanh. (21 skill hợp lệ, 10 nhóm bản sao giống nhau, 69 test đạt; tên skill sai trong bản sao tạm bị `make validate` bắt.)
- [x] Cài base rồi cài extension bằng hai lệnh `install` liên tiếp (D8); ghi bằng chứng.
- [ ] Kiểm việc nạp rule và knowledge của extension mẫu theo cách đã chọn (câu hỏi 2); ghi giới hạn của Claude Code. **Không làm (người duy trì đóng chặng D, 2026-12-08):** chưa thử trên agent nào việc project tham chiếu `rules/` và `knowledge/` bằng pointer block; mới có tài liệu. Claude Code vẫn chưa xác minh nạp quy tắc.

## Phase 3: Tài liệu và policies

- [x] `extensions/README.md`.
- [x] `docs/architecture/core-vs-extension-boundary.md`.
- [x] `core/policies/safety-policies.md` (D6): P1–P4.
- [x] Cập nhật `adapters/README.md` (adapter không đổi; chỉ thêm con trỏ tới `extensions/README.md` và nhắc một `--source` mỗi lần).

## Phase 4: Đóng

- [ ] (Không làm khi đóng chặng D; có thể kiểm ở chặng E) Một người chưa thấy repo làm theo `extensions/README.md` tạo được extension (người duy trì kiểm, có thể bằng project thử nghiệm của chặng E).

**Thử nội bộ (2026-12-08, chưa tính là đóng):** agent làm theo `extensions/README.md` mục 3 và 4 trong thư mục tạm: tạo extension 1 skill, `skills-ref validate` đạt, `--dry-run`, cài base rồi extension, `check` OK, `core/` và `skills/` không đổi. Thử này bắt được một chỗ sai trong README: `check` không in nguồn của skill (nguồn nằm trong tệp manifest, trường `source_dir`); README đã sửa. Agent đã đọc repo nên không thay được người chưa thấy repo. Ghi chú: scenario "Cài extension vào project" trong [specs.md](specs.md) nói `check` liệt kê nguồn; điều đó không đúng với adapter hiện tại, người duy trì quyết định sửa specs cho khớp adapter; đã sửa (2026-12-08).
