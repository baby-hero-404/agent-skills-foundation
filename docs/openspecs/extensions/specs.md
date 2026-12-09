# Expected Behavior: Extensions

Quyết định D1–D7 nằm trong [proposal.md](proposal.md). Tiến độ trong [tasks.md](tasks.md). Trạng thái: **đã duyệt** (người duy trì, 2026-12-08); chưa implement.

## Scenario: Tạo extension đầu tiên

**When:** một người dùng mới đọc `extensions/README.md` và muốn thêm một skill riêng.

**Then:**
- Họ biết nên xét Adopt, Configure, Extend hay Create trước (D3), và skill nào của base giúp bước đó (`skill-discovery`, `skill-creator`).
- Họ tạo thư mục extension ngoài repository này (D5), với cấu trúc của D1.
- Skill mới qua `skills-ref validate` và có `evals/cases.md`.

## Scenario: Cài extension vào project

**When:** người dùng chạy adapter với `--source <extension>/skills`.

**Then:**
- Skill của extension có mặt ở nơi agent tìm skill, cạnh skill của base.
- Không tệp nào trong `core/` hay `skills/` của Foundation bị sửa.
- `adapter.sh check` liệt kê skill của extension (cạnh skill của base); nguồn của từng skill nằm trong manifest của adapter ở project đích, trường `source_dir`. `check` không in nguồn.

## Scenario: Trùng tên với skill của base

**When:** extension có skill cùng `name` với một skill của base.

**Then:** adapter từ chối và nêu hai đường dẫn (D4). Không có cờ ghi đè; người dùng đổi tên skill của extension hoặc bỏ skill đó.

## Scenario: Cá nhân hóa lọt vào base

**When:** ai đó định thêm kiến thức chuyên ngành hay sở thích cá nhân vào `core/` hoặc `skills/`.

**Then:** tài liệu Core vs Extension Boundary cho biết đó là việc của extension, kèm cách kiểm tra (ví dụ: nội dung chỉ đúng cho một người, một nhóm hay một ngành).

## Scenario: Cài base rồi cài extension (nhiều nguồn)

**When:** người dùng cần skill của base và của một extension trong cùng project.

**Then:** chạy `adapter.sh install` hai lần, mỗi lần một `--source` (D8). Cả hai nhóm skill có mặt; `adapter.sh check` liệt kê cả hai nhóm, và manifest của adapter ghi `source_dir` của từng skill.

## Scenario: Nạp rule và knowledge của extension

**When:** extension có `rules/` hoặc `knowledge/`. (Cách nạp phụ thuộc câu hỏi 2 trong [proposal.md](proposal.md); scenario này được viết lại khi có câu trả lời.)

**Then:**
- Cách nạp được ghi trong `extensions/README.md` và có một bước kiểm: một quy tắc của extension mẫu được agent áp dụng, hoặc một mục knowledge được agent đọc.
- Với Claude Code, việc nạp rule của project **chưa được xác minh** ([cross-agent-compatibility.md](../../architecture/cross-agent-compatibility.md)); README ghi rõ giới hạn này và không hứa rule của extension chắc chắn được nạp.

## Scenario: Gỡ extension

**When:** người dùng gỡ extension.

**Then:** adapter chỉ gỡ những gì nó đã cài (manifest D11 của adapter); tệp người dùng sửa thì giữ và báo.
