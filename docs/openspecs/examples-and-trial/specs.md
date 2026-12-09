# Expected Behavior: Examples và thử nghiệm thật

Quyết định D1–D7 nằm trong [proposal.md](proposal.md). Trạng thái: **đã duyệt** (người duy trì, 2026-12-08); chưa implement.

## Scenario: Ghi một lần dùng skill trong thử nghiệm

**When:** người duy trì dùng một skill của Foundation trên project thử nghiệm.

**Then:** nhật ký có một dòng: ngày, giai đoạn vòng đời, skill, đạt hay vướng, đích của vướng mắc. Không có tên, đường dẫn hay nội dung chuyên ngành của project (D1).

## Scenario: Skill làm sai

**When:** skill cho kết quả sai hoặc phải sửa tay.

**Then:** một ca kiểm tra tái hiện được thêm vào `evals/cases.md` của skill (đầu vào thu gọn, trung lập), rồi việc sửa đi qua `skill-improvement` (D4).

## Scenario: Thiếu năng lực

**When:** cần một thứ Foundation không có (skill, cơ chế, tài liệu).

**Then:** ghi đích là chặng phù hợp (D nếu là cá nhân hóa, F nếu nên dùng published skill, G nếu là tài liệu), hoặc `skill-discovery` trước khi tạo skill mới.

## Scenario: Ví dụ project-context

**When:** ai đó làm theo `examples/project-context/README.md`.

**Then:** chuỗi bốn skill chạy hết trên repo mẫu và cho ra project context, rules và knowledge đúng định dạng của các standard.

## Scenario: Ví dụ profile

**When:** ai đó làm theo `examples/developer-profile/`.

**Then:** profile dựng chỉ bằng extension, cài qua adapter, không sửa `core/` hay `skills/`.
