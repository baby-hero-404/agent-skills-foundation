# Expected Behavior: Skill Engineering P1

Quyết định D1–D8 nằm trong [proposal.md](proposal.md). Tiến độ theo dõi trong [tasks.md](tasks.md).

## `skill-improvement`

### Scenario: Sửa một skill bị FAIL

**When:**
- Người dùng đưa một báo cáo của `skill-evaluator` kết luận FAIL, hoặc nhờ cải thiện một skill vừa bị FAIL.

**Then:**
- Liệt kê từng tiêu chí trượt, kèm nguyên nhân đọc được trong skill (dòng hay bước nào gây ra).
- Đề xuất một nhóm thay đổi, mỗi thay đổi gắn với một tiêu chí trượt. Chờ người dùng duyệt.
- Sau khi được duyệt: sửa skill tại chỗ, nâng `metadata.version`, và chạy lại `skill-evaluator`.
- Báo cáo so sánh trước và sau theo từng tiêu chí.

### Scenario: Bản mới thụt lùi

**When:**
- Ở bản mới, một tiêu chí từng đạt nay trượt.

**Then:**
- Quay skill về bản trước bằng git, kèm version cũ (D3).
- Báo tiêu chí nào thụt lùi và vì sao. Không giữ bản mới, dù nó sửa được tiêu chí khác.

### Scenario: Người dùng phản hồi mà chưa có ca kiểm tra

**When:**
- Người dùng nói skill làm sai nhưng chưa có ca kiểm tra nào bắt được lỗi đó.

**Then:**
- Đề xuất một ca kiểm tra mới, theo B4, mô tả đúng lỗi đó. Chờ người dùng duyệt ca.
- Chỉ sửa skill sau khi ca mới đã được duyệt và đã chạy ra FAIL trên bản hiện tại.

### Failure Scenario: Không có báo cáo đánh giá

**When:**
- Người dùng nhờ cải thiện skill nhưng không có báo cáo đánh giá nào, và cũng không có phản hồi cụ thể.

**Then:**
- Không sửa theo cảm nhận (D2). Đề xuất chạy `skill-evaluator` trước.

## `skill-audit`

### Scenario: Thư viện có skill trùng nhau

**When:**
- Người dùng nhờ kiểm tra một thư mục skill.

**Then:**
- Với mỗi cặp trùng, báo: tên hai skill, câu lệnh (lấy từ ca kiểm tra) mà cả hai description cùng nhận, và đề xuất (gộp, tách rõ description, hoặc loại bỏ một skill).
- Báo các cặp mâu thuẫn: hai skill chỉ dẫn ngược nhau cho cùng một việc, kèm trích dẫn hai dòng đó.

### Scenario: Skill lỗi thời

**When:**
- Một skill có ít nhất một dấu hiệu lỗi thời trong D6.

**Then:**
- Báo từng dấu hiệu, kèm bằng chứng (ví dụ commit trong `origin` và commit hiện tại của upstream).
- Đề xuất: chạy lại `skill-evaluator`, cập nhật theo upstream qua `skill-creator` (Extend), hoặc loại bỏ.

### Scenario: Thư viện sạch

**When:**
- Không tìm thấy vấn đề nào.

**Then:**
- Kết luận rõ là không có vấn đề, và liệt kê những gì đã kiểm tra.

### Failure Scenario: Skill thiếu ca kiểm tra

**When:**
- Một skill không có `evals/cases.md`.

**Then:**
- Vẫn so description với các skill khác, nhưng ghi rõ độ bao phủ bị giới hạn. Đề xuất bổ sung ca qua `skill-creator`.

### Failure Scenario: Không có mạng

**When:**
- Không kiểm tra được upstream.

**Then:**
- Bỏ qua dấu hiệu "chậm hơn upstream", và nói rõ là chưa kiểm tra.

## Invariants

- `skill-audit` chỉ đọc (D4). `skill-improvement` chỉ sửa skill sau khi người dùng duyệt (D3).
- Cả hai skill không phụ thuộc agent nào và không chứa cá nhân hóa.
- Cả hai skill qua `skills-ref validate` và checklist của Skill Standard, có ca kiểm tra theo B4, và viết bằng tiếng Anh.

## Rules

- Mỗi phần trong [tasks.md](tasks.md) xong đều dừng chờ duyệt (D8).
- Mỗi nguồn được dùng đều phải được mở ra đọc thật. Nguồn chưa đọc thì ghi "chưa kiểm tra".
