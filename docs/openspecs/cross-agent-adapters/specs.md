# Expected Behavior: Cross-agent Adapters

Quyết định D1–D10 nằm trong [proposal.md](proposal.md). Tiến độ theo dõi trong [tasks.md](tasks.md). "Adapter" ở đây là cách làm được chọn ở phần 2, có thể là tài liệu, script hoặc cấu hình cho một tool có sẵn.

## Cài đặt

### Scenario: Cài vào một project cho một agent

**When:**
- Người dùng muốn dùng skill của Foundation với một trong 4 agent, trong một repository cụ thể.

**Then:**
- Trước khi ghi, adapter liệt kê mọi file hoặc liên kết sẽ tạo, kèm đường dẫn đầy đủ. Tất cả nằm trong repository đó (D6).
- Sau khi người dùng đồng ý, agent liệt kê được các skill đã cài và đọc được quy tắc trong `AGENTS.md`.
- Không file nào trong `skills/` hay `AGENTS.md` bị sửa.
- Không có file hook, settings, quyền, MCP hay memory nào của agent bị tạo hoặc sửa (D2).

### Scenario: Cài ở phạm vi personal

**When:**
- Người dùng yêu cầu rõ là cài cho mọi project trên máy.

**Then:**
- Adapter báo trước mọi đường dẫn trong thư mục home sẽ ghi, và chờ người dùng đồng ý.
- Nếu một skill cùng tên đã có ở đó, adapter dừng và báo, không ghi đè.

### Scenario: Cài skill của một extension

**When:**
- Người dùng có một thư mục skill khác `skills/` (một extension) theo cùng chuẩn.

**Then:**
- Cùng adapter cài được thư mục đó, chỉ cần đổi đường dẫn nguồn.
- Nếu tên skill của extension trùng với tên skill của Foundation, adapter dừng và báo cả hai đường dẫn.

## Một nguồn

### Scenario: Sửa skill sau khi đã cài

**When:**
- Người dùng sửa một skill trong `skills/`.

**Then:**
- Nếu adapter trỏ tới nguồn, agent thấy bản mới mà không phải chạy lại gì.
- Nếu agent buộc phải dùng bản chép (D3), lệnh kiểm tra báo đúng những skill có bản chép khác nguồn, theo `sha256sum`. Lệnh đồng bộ chỉ chạy khi người dùng yêu cầu.

### Failure Scenario: Bản chép bị sửa tay

**When:**
- Ai đó sửa bản chép trong thư mục của agent thay vì sửa nguồn.

**Then:**
- Lệnh kiểm tra báo bản chép đó lệch. Lệnh đồng bộ không ghi đè mà dừng và hỏi, vì bản sửa tay có thể là thứ người dùng muốn giữ.

## Gỡ cài đặt

### Scenario: Gỡ adapter

**When:**
- Người dùng muốn gỡ adapter của một agent khỏi project.

**Then:**
- Chỉ những file hoặc liên kết do adapter tạo bị xóa. Adapter liệt kê chúng trước và chờ người dùng đồng ý.
- File người dùng tự tạo trong cùng thư mục được giữ nguyên.
- `git status` sau khi gỡ giống như trước khi cài.

## Kiểm chứng

### Scenario: Smoke test trên một agent

**When:**
- Chạy smoke test sau khi cài adapter cho một agent.

**Then:**
- Agent liệt kê được skill đã cài, với đúng `name` và `description`.
- Gặp một prompt nên kích hoạt, agent nạp `SKILL.md` của skill đó. Trace hoặc đầu ra cho thấy điều này.
- Agent đọc được một file trong `references/` của skill.
- Agent áp dụng được một quy tắc kiểm tra được trong `AGENTS.md` của fixture.
- Kết quả được ghi cùng phiên bản agent, model và ngày. Ô tương ứng trong bảng tương thích dẫn tới kết quả này.

### Scenario: Ca mức nhanh của skill đại diện

**When:**
- Chạy một ca của mỗi skill đại diện (một skill chỉ đọc, không mạng; một skill chạy script đi kèm) trên một agent.

**Then:**
- Báo cáo lưu ở `evals/<skill-name>/` theo [guide](../../guides/skill-evaluation.md), ghi rõ mức nhanh, agent và phiên bản.
- Ở skill có script, trace cho thấy script được chạy từ thư mục skill đã cài, kèm kết quả thật.

### Failure Scenario: Agent không hỗ trợ một tính năng

**When:**
- Smoke test cho thấy agent không tìm thấy skill, không đọc `AGENTS.md`, hoặc không chạy được script.

**Then:**
- Ghi "không hỗ trợ" kèm bằng chứng vào bảng tương thích. Đề xuất cách thay thế nếu có (ví dụ file quy tắc riêng trỏ tới `AGENTS.md`).
- Không sửa skill để chiều một agent. Mọi thay đổi skill đi qua phần 5 và được duyệt riêng (D7).

## Skill trung lập với agent

### Scenario: Rà 20 skill

**When:**
- Chạy phần 5.

**Then:**
- Liệt kê mọi dòng trong `skills/` nhắc tên, cờ, lệnh hay đường dẫn riêng của một agent, kèm file và số dòng.
- Mỗi dòng có một đề xuất: giữ (khi đó là dữ liệu skill cần nhận ra, ví dụ `rule-discovery` nhận `CLAUDE.md` và `GEMINI.md`), viết lại cho trung lập, hoặc chuyển sang `adapters/`.
- Không sửa gì trước khi người duy trì duyệt danh sách.
