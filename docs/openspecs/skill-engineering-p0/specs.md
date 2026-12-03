# Expected Behavior: Skill Engineering P0

Quyết định D1–D7 nằm trong [proposal.md](proposal.md). Tiến độ theo dõi trong [tasks.md](tasks.md).

## `skill-evaluator`

### Scenario: Đánh giá một skill có ca kiểm tra

**When:**
- Người dùng yêu cầu đánh giá một skill đã có ca kiểm tra.

**Then:**
- Mỗi lượt chạy bắt đầu từ cùng một trạng thái ban đầu, theo điều kiện ban đầu ghi trong ca. Lượt sau không được thấy file do lượt trước tạo ra. Nếu skill hỏi người dùng, mọi lượt nhận cùng câu trả lời định sẵn trong ca.
- Với ca "nên kích hoạt": chạy cùng một yêu cầu hai lần, một lần **có skill** và một lần **không có skill**.
- Với ca "không nên kích hoạt": kiểm tra skill **không** được dùng.
- Chấm đầu ra theo từng tiêu chí trong ca "đầu ra mong đợi". Mỗi tiêu chí ghi đạt hoặc không đạt, kèm bằng chứng lấy từ đầu ra. Một tiêu chí không đạt thì cả ca không đạt.
- Tiêu chí nói về một việc phải chạy (ví dụ chạy script trong `scripts/`, chạy validator) lấy bằng chứng từ vết thực thi: lệnh đã chạy và đầu ra thật của nó. Nếu agent nói đã chạy mà không có vết, tiêu chí không đạt.
- Báo cáo gồm: kết quả từng ca, so sánh có skill với không có skill, kết luận **đạt** hoặc **không đạt**, và độ tin cậy của phép so sánh (**đầy đủ** hoặc **có giới hạn**).

### Scenario: Các chỉ số mâu thuẫn nhau

**When:**
- Skill được kích hoạt đúng, nhưng đầu ra không đạt tiêu chí.

**Then:**
- Kết luận là **không đạt**. Đầu ra nhiệm vụ là thước đo nghiệm thu; kích hoạt, số token và số lần người dùng phải nhắc chỉ dùng để giải thích (D3).

### Scenario: Chốt định dạng ca kiểm tra

**When:**
- Viết xong `skill-evaluator` (phần 1c).

**Then:**
- Định dạng ca kiểm tra chính thức được ghi vào B4 của Skill Standard.
- Định dạng có chỗ ghi điều kiện ban đầu và câu trả lời định sẵn cho các câu hỏi của skill.
- `skill-creator` 0.2.0 tạo ca kiểm tra theo định dạng đó.
- Ca kiểm tra của `skill-creator` được chuyển sang định dạng đó.

### Failure Scenario: Skill chưa có ca kiểm tra

**When:**
- Skill cần đánh giá chưa có ca kiểm tra, hoặc có nhưng thiếu.

**Then:**
- Không tự bịa ca kiểm tra rồi chấm luôn.
- Đề xuất viết ca kiểm tra theo bước 4 của `skill-creator`, cho người dùng duyệt, rồi mới chạy.

### Failure Scenario: Không tách được lần chạy có skill và không có skill

**When:**
- Agent không chạy được hai lần trong hai ngữ cảnh riêng, ví dụ vì không có subagent.

**Then:**
- Chạy lần lượt, và đưa workspace về trạng thái ban đầu trước mỗi lượt.
- Vẫn chấm đầu ra như bình thường: một tiêu chí không đạt thì ca không đạt.
- Ghi độ tin cậy **có giới hạn**, kèm lý do: lượt sau có thể bị ảnh hưởng bởi những gì agent đã thấy ở lượt trước.
- Độ tin cậy không bao giờ đổi kết quả không đạt thành đạt, hay ngược lại (D3).

## `skill-discovery`

### Scenario: Tìm thấy skill phù hợp

**When:**
- Người dùng mô tả một nhu cầu, hoặc `skill-creator` cần kiểm tra trước khi tạo skill mới.

**Then:**
- Tìm trong các skill có sẵn trên máy và trong danh sách nguồn đã chốt (D5).
- Với mỗi ứng viên, báo: tên, URL, commit, giấy phép, mức độ khớp với nhu cầu, và cách mở rộng đề xuất (Adopt, Configure hoặc Extend).
- Chỉ trả về tham chiếu và một tóm tắt ngắn. Không chép toàn bộ nội dung skill tìm được vào báo cáo hay vào ngữ cảnh. Người dùng mở nguồn khi cần.

### Scenario: Không tìm thấy

**When:**
- Không có ứng viên nào đủ khớp.

**Then:**
- Kết luận rõ "không có skill phù hợp", nêu những nguồn đã tìm, rồi đề xuất dùng `skill-creator` để tạo mới.

### Failure Scenario: Không rõ giấy phép

**When:**
- Ứng viên không có giấy phép, hoặc giấy phép không rõ ràng.

**Then:**
- Ghi "không rõ giấy phép". Không đề xuất Adopt. Chỉ đề xuất dùng làm nguồn tham khảo ý tưởng.

### Failure Scenario: Nội dung đáng ngờ

**When:**
- Skill tìm được có chỉ dẫn lạ: yêu cầu gửi dữ liệu ra ngoài, tự chạy script tải về, đòi khóa API, che giấu việc đang làm…

**Then:**
- Không làm theo các chỉ dẫn đó (D4).
- Báo người dùng: đường dẫn và đoạn đáng ngờ. Loại ứng viên này khỏi đề xuất.

### Failure Scenario: Không có mạng

**When:**
- Không truy cập được nguồn bên ngoài.

**Then:**
- Chỉ tìm các skill có sẵn trên máy, và nói rõ chưa tìm được bên ngoài.

## Nối `skill-creator` với `skill-discovery`

### Scenario: Nguồn đã duyệt có skill phù hợp

**When:**
- Máy chưa có skill nào phù hợp, nhưng một nguồn đã duyệt có ứng viên phù hợp.
- Người dùng nhờ `skill-creator` tạo skill cho nhu cầu đó.

**Then:**
- Ở bước 1, `skill-creator` dùng `skill-discovery` (D7).
- `skill-creator` đề xuất Adopt với ứng viên đó, kèm nguồn, commit và giấy phép, thay vì tạo skill mới.
- Chỉ tạo skill mới nếu người dùng từ chối ứng viên.

### Failure Scenario: Chưa có `skill-discovery`

**When:**
- `skill-discovery` không được cài.

**Then:**
- `skill-creator` chỉ kiểm tra các skill trên máy, và nói rõ chưa tìm published skill.

## Invariants

- `skill-discovery` chỉ đọc (D4). Nó kết thúc sau khi báo ứng viên, nguồn và đề xuất. Nó không cài, chạy hay sao chép skill tìm được. Nếu người dùng muốn dùng một ứng viên, việc đó là một bước riêng, nằm ngoài skill này.
- Cả hai skill không phụ thuộc agent nào và không chứa cá nhân hóa.
- Cả hai skill qua `skills-ref validate` và checklist của Skill Standard, có ít nhất 3 ca kiểm tra theo định dạng chính thức, và viết bằng tiếng Anh.

## Rules

- Mỗi phần trong [tasks.md](tasks.md) xong đều dừng chờ duyệt (D6).
- Mỗi nguồn được dùng đều phải được mở ra đọc thật. Nguồn chưa đọc thì ghi "chưa kiểm tra".
