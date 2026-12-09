# Expected Behavior: Published Skills và Packs

Quyết định D1–D6 nằm trong [proposal.md](proposal.md). Trạng thái: **đã duyệt** (người duy trì, 2026-12-08); chưa implement.

## Scenario: Đối chiếu một ứng viên

**When:** một dòng của Replacement Matrix được xét.

**Then:** có repo, commit, giấy phép theo từng skill, kết quả đọc nội dung, và một quyết định. Ứng viên chưa đọc được nội dung thì ghi "chưa kiểm tra", không quyết định (D1).

## Scenario: Adopt và ghim

**When:** một published skill được Adopt.

**Then:** adapter cài nó và manifest ghi nguồn và commit (D2). Không có bản sao để sửa riêng.

## Scenario: Cập nhật

**When:** upstream có commit mới và người dùng muốn cập nhật.

**Then:** đọc diff giữa hai commit, gồm mọi script và test, như dữ liệu chưa tin cậy; chưa chạy gì của upstream trước khi đọc (D3). Sau đó đổi commit, chạy ca kiểm tra và `make verify`. Đạt thì giữ; trượt thì rollback về commit cũ và báo tiêu chí nào trượt.

## Scenario: Published skill không có ca kiểm tra

**When:** skill Adopt không có `evals/cases.md`.

**Then:** ca kiểm tra được viết ở pack hoặc extension, không sửa skill gốc (D4).

## Scenario: Thêm pack

**When:** có skill đầu tiên cho một nhóm năng lực.

**Then:** tạo `packs/<tên>/` với skill đó; skill qua Skill Standard và có báo cáo PASS (D5).
