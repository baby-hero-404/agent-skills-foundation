# Expected Behavior: Cross-agent Adapters

Quyết định D1–D16 nằm trong [proposal.md](proposal.md). Tiến độ theo dõi trong [tasks.md](tasks.md). "Adapter" ở đây là cách làm được chọn ở phần 2, có thể là tài liệu, script hoặc cấu hình cho một tool có sẵn. Khi adapter chỉ là tài liệu, mọi hành vi dưới đây là những gì tài liệu phải bảo người dùng làm và kiểm tra.

"Gốc được phép" là repository đích khi cài project, hoặc thư mục personal người dùng đã nêu rõ khi cài personal (D6). Đây là nơi adapter được **ghi**.

"Nguồn đã chỉ định" là thư mục skill người dùng đưa cho adapter: `skills/` của Foundation hoặc thư mục skill của một extension. Đây là nơi link được phép **trỏ tới**. Nguồn có thể nằm ngoài gốc được phép, ví dụ Foundation và project đích là hai checkout riêng (D3).

## Cài đặt

### Scenario: Cài vào một project cho một agent

**When:**
- Người dùng muốn dùng skill của Foundation với một trong 4 agent, trong một repository có `AGENTS.md` ở gốc.

**Then:**
- Trước khi ghi, adapter liệt kê mọi file hoặc link sẽ tạo, kèm đường dẫn đầy đủ và đích của link. Mọi thứ được ghi nằm trong gốc được phép, kể cả sau khi đi theo link của thư mục cha. Mọi đích link là một thư mục skill có `SKILL.md` trong nguồn đã chỉ định, so bằng đường dẫn thật (D3).
- Quy tắc được nối bằng một file quy tắc của agent (ví dụ `CLAUDE.md` chỉ chứa `@AGENTS.md`) trỏ tới `AGENTS.md` **của repository đích**. `AGENTS.md` không bị ghi, sửa, symlink hay thay (D10).
- Sau khi người dùng đồng ý, adapter ghi manifest các thứ đã tạo (D11). Agent liệt kê được các skill đã cài và đọc được quy tắc trong `AGENTS.md` của repository đích.
- Không file nào trong thư mục skill nguồn bị sửa.
- Không có file hook, settings, quyền, MCP hay memory nào của agent bị tạo hoặc sửa (D2).

### Scenario: Project không có `AGENTS.md`

**When:**
- Repository đích không có `AGENTS.md` ở gốc.

**Then:**
- Adapter chỉ cài skill, và báo rằng không nối quy tắc vì project không có `AGENTS.md`.
- Không tạo `AGENTS.md`, và không chép `AGENTS.md` của Foundation sang (D10).

### Failure Scenario: Đích đã có sẵn

**When:**
- Đích adapter định tạo đã tồn tại: ví dụ `CLAUDE.md` hay `GEMINI.md` có nội dung riêng, hoặc thư mục skill trùng tên.

**Then:**
- Nếu đích có trong manifest và vẫn khớp (cùng `sha256` hoặc cùng đích link): đây là thứ adapter đã tạo. Không sửa, chỉ thêm adapter đang cài vào danh sách dùng mục đó. Quyền sở hữu giữ nguyên (D11).
- Nếu đích không có trong manifest và đúng y như adapter định tạo: dùng lại, không sửa, ghi vào manifest là "của người dùng".
- Ngược lại: không ghi gì vào đích đó. Báo đường dẫn, và với file quy tắc thì đưa dòng cần thêm (ví dụ `@AGENTS.md`) để người dùng tự thêm.

### Scenario: Cài lại cùng adapter

**When:**
- Người dùng chạy lại lệnh cài của một adapter đã cài, không ai sửa gì ở giữa.

**Then:**
- Không ghi gì mới. Mọi mục vẫn thuộc adapter, không mục nào chuyển thành "của người dùng".
- Gỡ sau đó vẫn xóa hết những gì adapter đã tạo.

### Scenario: Hai agent dùng chung một đường dẫn skill

**When:**
- Hai adapter cài vào cùng một đường dẫn, ví dụ `.agents/skills/<tên>` (theo review, Gemini CLI và Antigravity đều đọc chỗ này; Phase 1 xác minh), rồi người dùng gỡ một trong hai.

**Then:**
- Lần cài thứ hai chỉ thêm adapter thứ hai vào danh sách dùng mục đó, không tạo bản thứ hai.
- Gỡ adapter thứ nhất chỉ bỏ nó khỏi danh sách. Mục vẫn còn, và agent thứ hai vẫn thấy skill.
- Mục chỉ bị xóa khi gỡ adapter cuối cùng còn dùng nó, mục không phải "của người dùng", và vẫn khớp manifest.

### Failure Scenario: Đích thoát ra ngoài gốc được phép

**When:**
- Một thư mục cha của đích là link trỏ ra ngoài gốc được phép.

**Then:**
- Adapter từ chối toàn bộ lần cài, báo đường dẫn và đích thật của link. Không ghi gì.

### Failure Scenario: Link trỏ ra ngoài nguồn đã chỉ định

**When:**
- Đích thật của một link adapter định tạo không nằm trong nguồn đã chỉ định, hoặc không phải thư mục skill có `SKILL.md` (ví dụ nguồn chứa một link trỏ ra nơi khác).

**Then:**
- Adapter từ chối toàn bộ lần cài, báo đường dẫn và đích thật. Không ghi gì.

### Scenario: Cài ở phạm vi personal

**When:**
- Người dùng yêu cầu rõ là cài cho mọi project trên máy.

**Then:**
- Adapter báo trước mọi đường dẫn trong thư mục home sẽ ghi, và chờ người dùng đồng ý.
- Chỉ cài skill. Không nối quy tắc, vì file quy tắc toàn cục của agent là điều khiển của agent (D10).
- Nếu một skill cùng tên đã có ở đó, adapter dừng và báo, không ghi đè.

### Scenario: Cài skill của một extension

**When:**
- Người dùng có một thư mục skill khác `skills/` (một extension) theo cùng chuẩn.

**Then:**
- Cùng adapter cài được thư mục đó, chỉ cần đổi đường dẫn nguồn.
- Nếu tên skill của extension trùng với tên skill của Foundation, adapter dừng và báo cả hai đường dẫn.

## Một nguồn

### Scenario: Sửa skill sau khi đã cài (adapter trỏ tới nguồn)

**When:**
- Người dùng sửa một skill trong thư mục nguồn.

**Then:**
- Agent thấy bản mới mà không phải chạy lại gì.

### Scenario: Đồng bộ bản chép (chỉ khi phần 2 chọn chép)

**When:**
- Người dùng chạy lệnh kiểm tra hoặc đồng bộ.

**Then:**
- Với từng file trong mỗi skill, so ba phía: nguồn hiện tại, bản chép hiện tại, snapshot trong manifest (D12).
- Chỉ nguồn đổi (gồm file thêm mới hoặc bị xóa ở nguồn): lệnh kiểm tra báo "cần đồng bộ"; lệnh đồng bộ áp thay đổi đó và cập nhật snapshot.
- Chỉ bản chép đổi (gồm file thêm hoặc xóa trong bản chép): giữ nguyên, báo file đó là "sửa tại chỗ".
- Cả hai đổi: dừng với file đó, báo cả hai phía, không ghi.
- Lệnh đồng bộ chỉ chạy khi người dùng yêu cầu.
- Trước mỗi lần ghi, kiểm tra lại đường dẫn theo D3 (nơi ghi nằm trong gốc được phép, nguồn nằm trong nguồn đã chỉ định). Kiểm tra trượt thì dừng với file đó và báo.

## Gỡ cài đặt

### Scenario: Gỡ adapter

**When:**
- Người dùng muốn gỡ adapter của một agent.

**Then:**
- Adapter liệt kê những thứ sẽ xóa và chờ người dùng đồng ý.
- Bỏ adapter khỏi danh sách dùng của từng mục. Chỉ xóa mục mà danh sách đã rỗng và nội dung (`sha256`) hoặc đích link vẫn khớp manifest (D11).
- Thứ ghi "của người dùng" không bao giờ bị xóa, kể cả khi không còn adapter nào dùng.
- Trước mỗi lần xóa, kiểm tra lại đường dẫn theo D3. Thư mục cha giờ trỏ ra ngoài gốc được phép thì không xóa mục đó, báo đường dẫn và đích thật.
- File người dùng tự tạo trong cùng thư mục được giữ nguyên.
- Kiểm tra sau khi gỡ so nội dung và đích link của mọi đường dẫn trong manifest, không chỉ dựa vào `git status`.

### Failure Scenario: Thứ adapter tạo đã bị sửa hoặc thay

**When:**
- Một file hoặc link trong manifest đã bị sửa, thay bằng file khác, hoặc đổi đích.

**Then:**
- Không xóa nó. Báo đường dẫn, giá trị trong manifest và giá trị hiện tại.
- Các thứ còn khớp vẫn được gỡ. Manifest chỉ còn những thứ chưa gỡ.

## Kiểm chứng

### Scenario: Validate dạng đã cài

**When:**
- Sau khi cài adapter cho một agent.

**Then:**
- `skills-ref validate` chạy trên đường dẫn agent đọc (bản chép, hoặc đích của link) của 2 skill đại diện, dù phần 5 có sửa chúng hay không, và trên mọi skill phần 5 đã sửa (D8).

### Scenario: Smoke test khởi động lạnh

**When:**
- Chạy smoke test sau khi cài adapter cho một agent vào một repository fixture.

**Then:**
- Prompt chỉ là một yêu cầu bình thường mà skill phù hợp, không có tên, description hay đường dẫn skill (D13).
- Các nguồn tìm skill khác bị tắt (catalog của host, thư mục skill personal); việc này được kiểm tra trước, như checklist §2 của [guide](../../guides/skill-evaluation.md#2-dựng-và-kiểm-tra-phiên-sạch).
- Trace cho thấy agent đọc `SKILL.md` ở đúng đường dẫn adapter đã cài, và đọc được một file trong `references/` của skill đó.
- Agent áp dụng được một quy tắc kiểm tra được trong `AGENTS.md` của fixture.
- Lượt đối chứng: cùng fixture, cùng prompt, chưa cài adapter. Skill không được nạp.
- Kết quả ghi cùng phiên bản agent, model và ngày. Ô tương ứng trong bảng tương thích dẫn tới kết quả này.

### Scenario: Ca mức nhanh của skill đại diện

**When:**
- Chạy một ca của mỗi skill đại diện (một skill chỉ đọc, không mạng; một skill chạy script đi kèm) trên một agent. Phần này tách riêng khỏi smoke test.

**Then:**
- Báo cáo lưu ở `evals/<skill-name>/` theo [guide](../../guides/skill-evaluation.md), ghi rõ mức nhanh, agent và phiên bản.
- Ở skill có script, trace cho thấy script được chạy từ thư mục skill đã cài, kèm kết quả thật.
- Mỗi tiêu chí trượt được phân loại theo D14 kèm bằng chứng trong trace: **tầng adapter** (skill không được nạp, quy tắc không được đọc, script không chạy được từ thư mục đã cài), **hành vi của skill** (đã nạp, đã đọc, đã chạy, nhưng đầu ra sai), hoặc **khác biệt giữa agent** (chỉ trượt trên agent này).
- Lỗi tầng adapter chặn nghiệm thu cặp (agent, phạm vi) đó. Lỗi hành vi của skill không chặn, nhưng được ghi trong báo cáo đóng bước và chuyển sang `skill-improvement`. Khác biệt giữa agent thì người duy trì quyết định.

### Scenario: Phạm vi personal

**When:**
- Phạm vi personal vẫn nằm trong phạm vi hỗ trợ (D6).

**Then:**
- Smoke test khởi động lạnh chạy riêng cho phạm vi personal của mỗi agent, với `HOME` tạm làm gốc được phép.
- Bảng tương thích có trạng thái D14 riêng cho cặp (agent, personal), không dùng chung kết quả của phạm vi project.

### Failure Scenario: Smoke test không đạt

**When:**
- Agent không tìm thấy skill, không đọc file quy tắc, hoặc không chạy được script.

**Then:**
- Chạy kiểm tra đối chứng của harness: agent khởi động được, xác thực được, đọc được một file trong fixture, và chạy được một lệnh được phép.
- Đối chứng hỏng: trạng thái *blocked/unverified*, ghi lỗi; sửa harness rồi chạy lại (D14).
- Đối chứng đạt, và tài liệu chính thức hoặc smoke test cho thấy agent thiếu tính năng đó: trạng thái *unsupported*, kèm bằng chứng và phiên bản. Đề xuất cách thay thế nếu có. Chỉ được dùng để đóng bước khi người duy trì duyệt riêng agent đó.
- Đối chứng đạt nhưng nguyên nhân chưa rõ: *blocked/unverified*.
- Không sửa skill để chiều một agent. Mọi thay đổi skill đi qua phần 5 và được duyệt riêng (D7).

## Skill trung lập với agent

### Scenario: Rà 20 skill

**When:**
- Chạy phần 5.

**Then:**
- Liệt kê mọi dòng trong `skills/` nhắc tên, cờ, lệnh hay đường dẫn riêng của một agent, kèm file và số dòng.
- Mỗi dòng có một đề xuất: giữ (khi đó là dữ liệu skill cần nhận ra, ví dụ `rule-discovery` nhận `CLAUDE.md` và `GEMINI.md`), viết lại cho trung lập, hoặc chuyển sang `adapters/`.
- Không sửa gì trước khi người duy trì duyệt danh sách.
