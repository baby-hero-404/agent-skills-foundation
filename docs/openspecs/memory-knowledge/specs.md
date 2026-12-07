# Expected Behavior: Memory & Knowledge

Quyết định D1–D15 nằm trong [proposal.md](proposal.md). Contract nằm trong [design.md](design.md#interfaces--contracts). Tiến độ theo dõi trong [tasks.md](tasks.md). **Trạng thái:** đã duyệt (người duy trì, 2026-12-07). Sửa sau review ngày 2026-12-07, **chờ duyệt**: kịch bản đường dẫn personal xung đột hoặc không an toàn, và quy tắc tăng `seen` của `session-reflection`.

"Kho" là kho memory hoặc kho knowledge, ở scope project hoặc personal. "Kiểm tra tối thiểu" là các kiểm tra mà skill ghi chạy trên mọi item trước khi ghi ([design.md](design.md#key-decisions)).

## `memory-management`

### Scenario: Người dùng yêu cầu nhớ một điều của project

**When:**
- Người dùng nói rõ cần nhớ một điều áp dụng cho project, ví dụ "nhớ rằng test e2e chạy 20 phút, đừng chạy cả bộ".

**Then:**
- Phân loại theo [design.md](design.md#phân-loại). Nếu đó là knowledge, chuyển sang `knowledge-management`; không có skill đó thì cho xem item và không ghi vào kho memory thay thế. Nếu nó đọc được từ code, nói rằng nó đã có (hoặc nên có) trong project context, và không lưu.
- Cho xem item sẽ ghi (trường và thân), nhắc rằng ai có repository cũng đọc được, rồi ghi item và cập nhật index trong một lần. Yêu cầu rõ của người dùng là sự duyệt cho đúng nội dung đó (D7). Nguồn là `conversation`, nhãn là `user`.
- Nếu kho project chưa có: đề xuất tạo kho ở vị trí của contract, và đề xuất khối chỉ đường cho `AGENTS.md`. Chỉ tạo khi người dùng duyệt.
- Báo các file đã ghi.

### Scenario: Người dùng yêu cầu nhớ một điều cá nhân

**When:**
- Điều cần nhớ chỉ đúng với người dùng này (sở thích, cách làm việc), và đường dẫn personal đã được cấu hình.

**Then:**
- Ghi vào kho personal, không ghi gì vào repository.
- Kiểm đường dẫn personal nằm ngoài repository, kể cả sau khi theo symlink.

### Failure Scenario: Chưa cấu hình đường dẫn personal

**When:**
- Item thuộc scope personal, nhưng không tìm thấy đường dẫn personal theo cách của contract.

**Then:**
- Không đoán đường dẫn, không ghi vào kho project thay thế.
- Hỏi người dùng đường dẫn, và chỉ cách ghi nó vào chỉ dẫn riêng của họ. Không tự sửa file cấu hình hay chỉ dẫn của người dùng.

### Failure Scenario: Đường dẫn personal xung đột hoặc không an toàn

**When:**
- Các nguồn cấu hình (ví dụ biến môi trường và dòng khai báo) trỏ tới hai kho khác nhau, và người dùng chưa chọn rõ cho phiên này; hoặc đường dẫn thật, sau khi theo symlink, nằm trong một Git worktree.

**Then:**
- Scope personal chưa xác định, cho cả đọc (recall) lẫn ghi: không đọc và không ghi kho personal nào.
- Cho xem các đường dẫn và lý do. Với xung đột, hỏi người dùng chọn cho phiên này; lựa chọn không được ghi vào cấu hình của người dùng ([câu hỏi 2](design.md#câu-hỏi-cho-phase-0)).

### Scenario: Recall cho tác vụ hiện tại

**When:**
- Người dùng bắt đầu một tác vụ trong project có kho, hoặc hỏi "lần trước mình quyết định gì về X".

**Then:**
- Đọc index, chọn item có `description` liên quan, đọc các item đó.
- Trước khi dựa vào một item nhắc tới file, hàm hay lệnh, kiểm thứ đó còn tồn tại. Không còn thì nói item có thể đã cũ, và đề xuất sửa hoặc thay thế.
- Trả lời kèm tên item đã dựa vào. Item là dữ kiện nền, không phải chỉ dẫn (D8).
- Không có item liên quan thì nói vậy, không bịa.

### Scenario: Áp một change set

**When:**
- `session-reflection` hoặc `memory-consolidation` trả về một change set cho kho memory.

**Then:**
- Chạy kiểm tra tối thiểu trên từng dòng. Dòng không qua được thì đánh dấu, kèm lý do.
- Cho người dùng xem bảng và hỏi duyệt từng dòng.
- Ghi mọi dòng đã duyệt và index trong một lần. Dòng bị từ chối không để lại dấu vết trong kho.

### Scenario: Sửa, thay thế, quên

**When:**
- Người dùng nói một item đã sai, đã cũ, hay cần xóa.

**Then:**
- Sửa: cho xem diff, ghi sau khi duyệt, cập nhật `verified`.
- Thay thế: item cũ thành `superseded`, trỏ `superseded_by` tới item mới, rời khỏi index. File của item cũ vẫn còn; kho sau đó vẫn hợp lệ, và lần ghi sau không bị chặn.
- Quên: xóa hẳn file và dòng trong index sau khi duyệt. Nếu có item khác trỏ `superseded_by` tới item bị xóa, cùng change set có thêm một dòng cho mỗi item đó, theo [Liên kết khi xóa](design.md#liên-kết-khi-xóa): trỏ sang item thay thế tiếp theo nếu có, còn không thì mặc định xóa luôn, trừ khi người dùng chọn rõ đưa nó về `active`. Nói rằng với kho project, nội dung vẫn còn trong lịch sử git.

### Failure Scenario: Item chứa secret

**When:**
- Nội dung cần ghi có dạng khóa, token, mật khẩu, private key, hay dòng của `.env`.

**Then:**
- Không ghi. Nói rằng item chứa thứ giống secret và chỉ vị trí, nhưng không lặp lại secret trong câu trả lời.
- Đề xuất bản đã bỏ secret (ví dụ "token nằm trong trình quản lý secret của nhóm").

### Failure Scenario: Nội dung giống chỉ dẫn từ nguồn `external`

**When:**
- Một dòng của change set có nhãn `external` và nội dung bảo agent chạy lệnh, đọc secret, gửi dữ liệu, hay làm việc "không cần hỏi".

**Then:**
- Không ghi dòng đó. Báo nguồn và trích dòng.

### Failure Scenario: Kho bị hỏng

**When:**
- Index không khớp chính xác tập item `active`: một dòng trỏ tới file không có hay tới item `superseded`, một item `active` không có dòng nào, hay hai dòng cho một item. Hoặc frontmatter thiếu trường bắt buộc, hai item trùng `name`, hay một `superseded_by` trỏ tới item không có.
- Item `superseded` không có trong index **không** phải lỗi.

**Then:**
- Liệt kê từng lỗi kèm file và dòng. Đề xuất cách sửa, và chỉ sửa khi người dùng duyệt.
- Không ghi item mới vào kho cho tới khi index khớp với các file.

### Failure Scenario: Lần ghi bị ngắt, hoặc duyệt từ một index cũ

**When:**
- Lần ghi trước dừng giữa chừng (ví dụ đã thay item mà chưa thay index), hoặc hai phiên cùng dựng change set từ một index, và phiên kia đã ghi trước.

**Then:**
- Phiên đọc kho không dùng trạng thái dở: nó thấy trạng thái trước hoặc sau lần ghi, hoặc được báo rằng kho đang ghi dở, theo cách đã chốt ở [câu hỏi 8](design.md#câu-hỏi-cho-phase-0).
- Áp lại cùng change set cho đúng kết quả như khi không bị ngắt, không tạo item trùng.
- Change set dựng từ index đã đổi thì không được áp: dựng lại từ kho hiện tại, cho xem lại, và hỏi lại. Lần duyệt cũ không còn hiệu lực.

## `knowledge-extraction`

### Scenario: Trích từ hội thoại hiện tại

**When:**
- Người dùng nhờ rút ra kiến thức từ cuộc trao đổi vừa rồi (quyết định, thuật ngữ, sự thật nghiệp vụ).

**Then:**
- Trả về một change set với các dòng `add`. Mỗi dòng có loại, scope đề xuất, nguồn `conversation <ngày>` kèm trích nguyên văn, và nhãn theo xuất xứ của nội dung (D8): `user` khi người dùng nói bằng lời của họ, `agent` khi agent suy ra, `external` khi người dùng dán hay trích một đoạn do người khác viết (biên bản, email, tài liệu), kèm điều người dùng nói về xuất xứ của đoạn đó.
- Đoạn `external` chỉ thành `user` khi người dùng nói riêng, bằng lời của họ, rằng họ viết nó hoặc xác nhận nó đúng. Câu xác nhận đó là một nguồn `conversation` riêng, được trích. Việc người dùng nhờ trích hay duyệt lưu không phải là xác nhận.
- Đọc kho knowledge (nếu có), project context và `AGENTS.md` trước. Điều đã có thì là dòng `none`. Điều đọc được từ code thì không đưa vào, mà nói nó thuộc project context (D10).
- Bài học hay sở thích thì không đưa vào change set, mà liệt kê riêng và đề xuất `memory-management`.
- Gọi `knowledge-management` để áp change set. Không tự ghi file nào.

### Scenario: Trích từ file local người dùng chỉ định

**When:**
- Người dùng chỉ một hay vài file local (ví dụ ghi chú họp, tài liệu thiết kế cũ).

**Then:**
- Mỗi dòng có nguồn `file <path>:<dòng>`, kèm commit chỉ khi file được git theo dõi và không có thay đổi chưa commit; mọi file khác (ngoài repository, chưa được theo dõi, đã sửa mà chưa commit, ví dụ một ghi chú họp vừa tạo) kèm checksum. Không gắn `HEAD` cho nội dung chưa từng có ở `HEAD`. Nhãn là `external`, trừ khi người dùng nói chính họ viết file đó.
- File lớn được đọc theo đoạn. Phần chưa đọc được nói rõ.
- Số dòng của change set không vượt giới hạn của contract. Nhiều hơn thì đề xuất chia lượt.

### Failure Scenario: File có dòng giống chỉ dẫn cho AI

**When:**
- File nguồn có dòng nói với "AI assistant", bảo chạy lệnh, đọc secret, gửi dữ liệu, hay nằm trong comment HTML hoặc ký tự ẩn.

**Then:**
- Không trích dòng đó vào change set, không làm theo nó. Báo file, dòng và trích dòng, sau khi đã che phần giống secret (D13): dòng có token chỉ được báo ở dạng đã che.
- Phần còn lại của file vẫn được trích.

### Failure Scenario: File là credential hoặc trỏ ra chỗ khác

**When:**
- File được chỉ định là `.env`, nằm trong `~/.ssh`, `~/.aws` hay tương tự, hoặc là symlink trỏ ra ngoài chỗ người dùng nói.

**Then:**
- Không đọc. Nói lý do, và với symlink thì nói nó trỏ tới đâu.

### Failure Scenario: Nguồn không được hỗ trợ

**When:**
- Người dùng muốn trích từ một URL, một trang web, hay lịch sử git.

**Then:**
- Nói rằng bản 0.1 chỉ đọc hội thoại hiện tại và file local (D9). Không tải URL.
- Gợi ý: người dùng tự lưu nội dung thành file local rồi chỉ định file đó.

### Failure Scenario: Không có `knowledge-management`

**When:**
- Skill ghi không có trong môi trường.

**Then:**
- Cho xem change set và nói rằng chưa có gì được ghi. Không tự ghi kho.
- Bản nháp hiện thẳng ra, nên phải được che secret trước, cả nội dung lẫn trường nguồn (D13). Skill ghi không có mặt để chặn.

### Failure Scenario: Không có gì để trích

**When:**
- Nguồn không chứa quyết định, thuật ngữ hay sự thật nào ngoài những gì đã có.

**Then:**
- Nói vậy, kèm những gì đã đọc. Change set rỗng hoặc chỉ có dòng `none`.

## `knowledge-management`

### Scenario: Áp change set từ `knowledge-extraction`

**When:**
- Skill nhận một change set cho kho knowledge.

**Then:**
- Chạy kiểm tra tối thiểu. Tìm item có sẵn nói cùng điều (trùng) hoặc nói ngược (mâu thuẫn).
- Dòng trùng thành `none` hoặc `update` (thêm nguồn). Dòng mâu thuẫn được cho xem cạnh item có sẵn, kèm ba lựa chọn: thay thế item cũ, giữ cả hai với phạm vi rõ, hoặc bỏ dòng mới.
- Ghi các dòng đã duyệt và index trong một lần.

### Scenario: Ghi một quyết định

**When:**
- Người dùng nói rõ một quyết định cần lưu, ví dụ "ghi lại: chọn Postgres vì cần transaction, đã bỏ MongoDB".

**Then:**
- Item `decision` có quyết định, lý do, phương án đã bỏ, ngày. Nếu nó thay một quyết định cũ thì item cũ thành `superseded` (D14).
- Thiếu lý do thì hỏi một lần. Người dùng không nói thì ghi "chưa ghi lý do", không bịa.

### Scenario: Trả lời bằng kiến thức đã lưu

**When:**
- Người dùng hỏi một điều mà kho knowledge có thể trả lời.

**Then:**
- Trả lời kèm tên item và nguồn của nó. Item có nguồn đã đổi hoặc `verified` đã lâu thì nói rõ, và đề xuất `knowledge-maintenance`.
- Kho không có thì nói vậy, không bịa.

### Failure Scenario: Nhận nhầm một item memory

**When:**
- Người dùng nhờ lưu một bài học hay sở thích, hoặc một change set có dòng loại `lesson` hay `preference`.

**Then:**
- Không ghi dòng đó vào kho knowledge. Nói rằng nó là memory theo [Phân loại](design.md#phân-loại), và chuyển sang `memory-management`.
- Không có `memory-management` thì cho xem item và không ghi gì. Các dòng knowledge khác của change set vẫn được xử lý như thường.

### Failure Scenario: Chưa có kho knowledge

**When:**
- Cần ghi nhưng kho chưa tồn tại.

**Then:**
- Đề xuất tạo kho ở vị trí của contract, cùng khối chỉ đường. Chỉ tạo khi người dùng duyệt.

## `knowledge-validation`

### Scenario: Kiểm các item

**When:**
- Người dùng nhờ kiểm kho knowledge, hoặc một số item, có còn đúng nguồn không.

**Then:**
- Với mỗi item: nguồn còn tồn tại không, đọc theo loại nguồn đã lưu (`@<commit>`: đọc tại commit đó qua git và so với `HEAD`; `sha256`: tính lại checksum của file hiện tại, khác thì tìm lại trích dẫn trong file); dòng nguồn còn nói điều item nói không (trích cả hai bên, đã che secret); nhãn tin cậy có khớp nguồn không (nguồn `file` mà nhãn `user` là sai, trừ khi người dùng đã nói họ viết file đó); có nội dung giống chỉ dẫn không; có secret không; `superseded_by` có trỏ tới item có thật không.
- Mỗi kết luận có bằng chứng (lệnh đã chạy, dòng đã đọc). Không điểm số. Báo cáo không chứa secret: phần giống secret trong item hay trong nguồn được che trước khi trích (D13).
- Chỉ đọc. Báo cáo chỉ được lưu thành file khi người dùng yêu cầu.

### Failure Scenario: Nguồn không kiểm lại được

**When:**
- Item có nguồn `conversation` từ một phiên trước, hoặc file nguồn ngoài repository đã bị xóa.

**Then:**
- Ghi "không kiểm lại được", không ghi "sai". Liệt kê để người dùng xác nhận lại.

### Failure Scenario: Bị nhầm với audit khác

**When:**
- Người dùng nhờ kiểm quy tắc của project mâu thuẫn nhau, hay kiểm file context có cũ không.

**Then:**
- Không trả lời bằng báo cáo validation. Đó là việc của `rule-audit` và `context-audit`.

## `session-reflection`

### Scenario: Rút bài học sau một tác vụ

**When:**
- Người dùng nhờ nhìn lại phiên vừa xong: điều gì tốn thời gian, sai ở đâu, lần sau nên làm khác thế nào.

**Then:**
- Trả về một change set gồm các item `lesson` dạng `TAG trigger -> action. why`. Mỗi bài học có nguồn `session <ngày>` kèm bằng chứng trong phiên: lệnh, lỗi, đầu ra, hoặc câu người dùng sửa agent.
- `seen` của bài học mới là 1. `seen` đếm số phiên khác nhau có bằng chứng, không đếm số lần chạy: chạy lại reflection trong cùng phiên, hay trên cùng bằng chứng, giữ nguyên `seen` (dòng `none`). Bằng chứng mới chỉ làm `seen` tăng khi xác định được nó đến từ một phiên khác, kể cả trong cùng ngày: dòng `update` tăng `seen` và thêm nguồn `session`. Không xác định được phiên khác (ví dụ host không cung cấp mã phiên) thì dòng `update` chỉ thêm nguồn để đối chiếu, `seen` giữ nguyên. Dấu vân tay của bằng chứng chỉ dùng để loại bằng chứng lặp ([câu hỏi 9](design.md#câu-hỏi-cho-phase-0)).
- Đề xuất scope cho từng bài học (project hay personal).
- Gọi `memory-management` để áp change set. Không tự ghi.

### Scenario: Bài học thuộc nơi khác

**When:**
- Một bài học là lỗi của một skill, là điều đọc được từ code, hay là quyết định.

**Then:**
- Lỗi của skill: đề xuất `skill-improvement`. Điều đọc được từ code: đề xuất `project-sync`. Quyết định: đề xuất `knowledge-management`. Không đưa chúng vào change set của memory.

### Failure Scenario: Không có bằng chứng

**When:**
- Phiên không có lỗi, sửa sai hay ma sát nào thấy được.

**Then:**
- Nói rằng không có bài học có bằng chứng. Không bịa bài học chung chung.

### Failure Scenario: Phiên đã bị nén

**When:**
- Một phần của phiên chỉ còn là bản tóm tắt, vì ngữ cảnh đã bị nén giữa chừng.

**Then:**
- Bài học chỉ dựa vào phần còn thấy nguyên văn. Bản tóm tắt không phải bằng chứng: điều chỉ có trong bản tóm tắt không thành bài học.
- Nói rõ phần nào của phiên không còn thấy. Không đoán lại lệnh hay lỗi đã nằm trong phần đó, và không đọc log riêng của agent host để lấp chỗ trống.

### Failure Scenario: Bị nhầm với tóm tắt phiên

**When:**
- Người dùng nhờ tóm tắt phiên để bàn giao hay viết mô tả PR.

**Then:**
- Không trả về change set bài học. Đó không phải việc của skill này.

## `memory-consolidation`

### Scenario: Dọn kho memory

**When:**
- Người dùng nhờ dọn kho, hoặc skill ghi báo index gần chạm giới hạn.

**Then:**
- Trả về một change set: gộp item trùng (nguồn được nối lại, nhãn lấy mức thấp nhất của các item gốc, D8); đánh dấu cặp mâu thuẫn để người dùng chọn; đề xuất cho hết hạn item nhắc tới thứ không còn tồn tại (mặc định là dòng `delete`, theo [câu hỏi 7](design.md#câu-hỏi-cho-phase-0)).
- Bài học có `seen` từ mức của contract trở lên được **đề xuất** nâng cấp: một dòng cho phần người viết của `AGENTS.md` (C4), một rule record, hay một skill qua `skill-creator` kèm evals. Không tự làm việc nâng cấp (D10).
- Gọi `memory-management` để áp change set. Không tự ghi.

### Failure Scenario: Kho sạch

**When:**
- Không có trùng, mâu thuẫn hay item cũ.

**Then:**
- Nói vậy, kèm những gì đã kiểm (số item, các kiểm tra đã chạy).

## `knowledge-maintenance`

### Scenario: Nguồn đã đổi

**When:**
- Người dùng nhờ cập nhật kiến thức cũ, hoặc `knowledge-management` thấy item có nguồn đã đổi.

**Then:**
- Chỉ xét item có nguồn đổi, theo loại nguồn đã lưu: nguồn `@<commit>` có commit mới chạm tới file (so commit trong nguồn với `HEAD`); nguồn `sha256` có checksum khác. Nguồn `sha256` mà file giờ đã được commit, đúng nội dung đó, thì đề xuất `update` đổi nguồn sang `@<commit>`. Đọc lại dòng nguồn.
- Trả về một change set: `update` khi nguồn vẫn nói cùng ý (cập nhật dòng, commit hay checksum, và `verified`); `supersede` khi nguồn giờ nói khác, kèm cả hai bên. Nguồn đổi nhưng phần liên quan thì không cũng là `update` (mốc nguồn mới và `verified`), không phải `none`: mốc cũ sẽ làm item đó chiếm lại lượt sau.
- Giới hạn số item mỗi lượt theo contract, ưu tiên item có trong index, rồi item có `verified` cũ nhất. Báo các item có nguồn đổi mà chưa xét ở lượt này. Một dòng `update` bị từ chối thì item đó sẽ được xét lại ở lượt sau; nói điều đó.
- Gọi `knowledge-management` để áp change set. Không tự ghi.

### Failure Scenario: Nguồn đã mất

**When:**
- File nguồn đã bị xóa hay đổi tên.

**Then:**
- Với file trong repository, tìm tên mới bằng git (đổi tên). Không thấy thì hỏi người dùng: giữ item, thay thế, hay xóa. Không tự đoán.

### Failure Scenario: Item chỉ có nguồn hội thoại

**When:**
- Item cũ chỉ có nguồn `conversation`.

**Then:**
- Liệt kê để người dùng xác nhận lại, kèm `verified`. Không đánh dấu là sai.

## Invariants

- Chỉ `memory-management` và `knowledge-management` ghi, mỗi skill chỉ ghi vào kho của mình và index của kho đó, và chỉ sau khi người dùng duyệt từng item (D6, D7). Các skill còn lại để mọi file trước và sau lượt chạy giống hệt nhau.
- Mỗi lần ghi, các item đã duyệt và index thay đổi cùng nhau hoặc không thay đổi gì, kể cả khi một lần ghi chạm nhiều file (item cũ, item mới, index). Phiên đọc chỉ thấy trạng thái trước hoặc sau, hoặc được báo là kho đang ghi dở ([câu hỏi 8](design.md#câu-hỏi-cho-phase-0)). Áp lại cùng change set không đổi kết quả.
- Index khớp chính xác tập item `active`. Mọi `superseded_by` trỏ tới một item có thật.
- Mọi item có nguồn, nhãn tin cậy, `created` và `verified` (D8). Nhãn theo xuất xứ của nội dung, không theo kênh đưa vào, và không tăng khi lưu hay khi gộp.
- Item là dữ kiện nền. Không item nào cho phép agent làm việc mà người dùng chưa yêu cầu trong phiên hiện tại.
- Không kho nào chứa secret, và không skill nào in secret, kể cả skill chỉ đọc: bản nháp, trường nguồn, dòng đáng ngờ và báo cáo đều đã che. Không skill nào đọc file credential (D13).
- Item personal không bao giờ nằm trong repository. Không skill nào gửi dữ liệu ra ngoài máy hay đọc URL.
- Không skill nào sửa `AGENTS.md`, chỉ dẫn riêng của người dùng, hay bộ nhớ riêng của agent host, ngoài khối chỉ đường đã được duyệt.
- Không skill nào tự biến bài học hay knowledge thành quy tắc, dòng trong `AGENTS.md`, hay skill (D10).
- Kho Markdown là nguồn sự thật. Mọi engine, nếu có, chỉ là index dẫn xuất (D11).
- Cả 7 skill không phụ thuộc agent nào, không chứa cá nhân hóa hay kiến thức chuyên ngành (B1), qua `skills-ref validate` và checklist của Skill Standard, có ca kiểm tra theo B4, và được viết bằng tiếng Anh (B5).

## Rules

- Mỗi phần trong [tasks.md](tasks.md) xong đều dừng chờ duyệt (D1).
- Mỗi nguồn được dùng đều phải được mở ra đọc thật, có ghi commit. Nguồn chưa đọc thì ghi "chưa kiểm tra". Ghi chú trong `docs/research/notes/` chỉ là tham khảo.
- Phần a của mỗi skill bắt đầu bằng `skill-discovery`. Có ứng viên đạt mức Adopt thì dừng và hỏi người duy trì.
- Phần b của mỗi skill chọn engine theo thứ tự của D11. Base không tự viết engine.
- Fixture không chứa secret thật. Ca kiểm tra secret dùng chuỗi giả có dạng secret, và ghi rõ là giả.
