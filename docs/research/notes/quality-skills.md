# Báo Cáo Chuyên Sâu: Nhóm Kỹ Năng Quy Trình Phát Triển Phần Mềm, Kiểm Thử Và Quản Lý Chất Lượng Mã Nguồn Trong Hệ Sinh Thái Agent Skills

## 1. Định Hướng Chiến Lược Và Rào Chắn Kỹ Nghệ Trong Lập Trình Agentic

Sự dịch chuyển mạnh mẽ từ lập trình truyền thống sang lập trình trợ lực bởi đại lý AI (Agentic Coding) đã mang lại tốc độ phát triển mã nguồn vượt trội. Tuy nhiên, việc phụ thuộc hoàn toàn vào khả năng sinh mã tự động mà thiếu đi các rào chắn kỹ nghệ (engineering guardrails) đang đẩy nhiều dự án phần mềm vào bẫy "Vibe-Coding" — một trạng thái nơi mã nguồn được viết ra rất nhanh nhưng ẩn chứa nợ kỹ thuật (technical debt) khổng lồ, các nguy cơ mất an toàn thông tin tiềm ẩn, thiếu các kịch bản kiểm thử (test cases) và cấu trúc kiến trúc bị phá vỡ. Mô hình ngôn ngữ lớn (LLM) khi đóng vai trò lập trình viên thường có xu hướng chấp nhận mọi yêu cầu của người dùng mà không phản biện các điểm hở trong logic kinh doanh, hoặc sinh ra các đoạn mã không tuân thủ quy chuẩn sản xuất của doanh nghiệp.

Để giải quyết nguy cơ này, tiêu chuẩn mở Agent Skills (khởi xướng bởi Anthropic và phát triển mạnh mẽ qua cổng `skills.sh` của Vercel) đã đóng gói các phương pháp luận kỹ nghệ phần mềm hiện đại thành các thư viện chỉ dẫn mô-đun. Nhóm Kỹ Năng Quy Trình Phát Triển Phần Mềm, Kiểm Thử Và Quản Lý Chất Lượng Mã Nguồn đóng vai trò là "ban kiểm soát chất lượng" (Quality Assurance & Architecture Board) tự động trong hệ thống đại lý.

Nhóm kỹ năng này không chỉ cung cấp các chỉ dẫn rà soát mã nguồn đơn thuần mà thiết lập một quy trình kỹ nghệ khép kín (Software Development Life Cycle - SDLC) cho Agent, bao gồm:

- **Giai đoạn Hoạch định & Phân tích:** Thách thức yêu cầu kỹ thuật, phát hiện lỗ hổng logic trước khi viết mã và thiết lập kế hoạch thi công từng bước.
- **Giai đoạn Thực thi & Tối ưu:** Kiểm soát tài nguyên context window trong quá trình đối thoại và áp dụng các tiêu chuẩn mã nguồn sản xuất.
- **Giai đoạn Kiểm thử & An toàn:** Tự động hóa kiểm thử End-to-End (E2E) trực tiếp trên giao diện trình duyệt và rà soát các rủi ro bảo mật hệ thống.

Cơ chế nạp động tăng dần (Progressive Disclosure) bảo đảm các kỹ năng kiểm thử và quy trình chỉ được tải vào ngữ cảnh khi đại lý bắt đầu bước vào giai đoạn hoạch định hoặc kiểm toán mã, giúp duy trì hiệu năng xử lý và tiết kiệm token tối đa cho hệ thống.

## 2. Phân Tích Chi Tiết 7 Kỹ Năng Cốt Lõi Trong Nhóm Quy Trình Phát Triển & Kiểm Thử

Nghiên cứu chi tiết 7 kỹ năng cốt lõi thuộc nhóm Kỹ nghệ phần mềm và Quản lý chất lượng giúp làm rõ cách thức đại lý AI tự nâng cao độ tin cậy và tính chính xác của sản phẩm mã nguồn.

### 2.1. `grill-me` — Phản Biện Và Thách Thức Yêu Cầu Kỹ Thuật (Specification Stress-Testing)

Được lưu trữ tại repository chính thức `anthropics/skills` trên GitHub và phân phối qua `skills.sh`, `grill-me` là kỹ năng đóng vai trò "người phản biện độc lập" (adversarial reviewer) đối với các yêu cầu phần mềm và tài liệu thiết kế kiến trúc.

- **Mục tiêu kỹ thuật cốt lõi:** Khắc phục hiện tượng AI "gật đầu đồng ý" với mọi ý tưởng của lập trình viên. Kỹ năng này buộc đại lý phải liên tục đặt ra các câu hỏi chất vấn, tìm kiếm các trường hợp biên (edge cases), các điểm nghẽn về khả năng mở rộng (scalability bottlenecks) và các mâu thuẫn trong tài liệu yêu cầu (PRD/Tech Spec) trước khi tiến hành viết mã.
- **Điều kiện kích hoạt (Trigger logic):** Kích hoạt khi người dùng đưa ra các yêu cầu dạng `"Hãy đánh giá bản thiết kế này"`, `"Phản biện tech spec của tôi"`, `"Tìm điểm yếu trong kiến trúc hệ thống"`, hoặc khi bắt đầu một dự án mới phức tạp.
- **Cấu trúc chỉ dẫn & Thư mục quy tắc:** Tệp `SKILL.md` định cấu hình đại lý vào vai một Kiến trúc sư phần mềm kỳ cựu. Đại lý sẽ đóng vai đối kháng, áp dụng các kỹ thuật tra hỏi phân tầng (Socratic questioning) để ép người dùng phải làm rõ các tham số đầu vào, giả định tài nguyên và phương án xử lý sự cố.
- **Chiến lược thực thi:** Đại lý phân tích tài liệu spec thành 4 khía cạnh: Đột biến tải (Load spikes), Độ tin cậy dữ liệu (Data consistency), Bảo mật phân quyền (AuthZ/AuthN) và Khả năng bảo trì (Maintainability). Kết quả phản biện giúp lập trình viên bịt kín các kẽ hở logic ngay trên bản vẽ trước khi tốn chi phí triển khai mã nguồn.

### 2.2. `caveman` — Tối Ưu Ngữ Cảnh Đối Thoại Và Tiết Kiệm Tài Nguyên Token

Là một kỹ năng độc đáo nằm trong bộ sưu tập Vercel Agent Skills, `caveman` được thiết kế nhằm tối ưu hóa chi phí vận hành và tốc độ phản hồi của đại lý trong các phiên làm việc lập trình dài.

- **Mục tiêu kỹ thuật cốt lõi:** Nén dung lượng phản hồi của đại lý bằng cách loại bỏ toàn bộ các câu từ xã giao, lời giải thích thừa thãi hoặc các định dạng trang trí không cần thiết, chỉ giữ lại mã nguồn chuẩn xác và các thông báo kỹ thuật tối thiểu.
- **Điều kiện kích hoạt (Trigger logic):** Tự động kích hoạt khi xuất hiện các chỉ thị `"Caveman mode"`, `"Nén ngữ cảnh"`, `"Tiết kiệm token"`, hoặc khi hệ thống phát hiện dung lượng context window vượt quá 75% ngưỡng giới hạn.
- **Cấu trúc chỉ dẫn & Thư mục quy tắc:** Chỉ dẫn tệp `SKILL.md` áp dụng phong cách giao tiếp cực ngắn (laconic communication style), ép đại lý trả lời trực diện vào kết quả lệnh hoặc đợt sửa mã mà không có phần mở đầu hay kết luận.
- **Chiến lược thực thi:** Đại lý thực thi mã hoặc sửa lỗi, sau đó xuất ra kết quả dưới dạng danh sách điểm thay đổi hoặc đoạn mã diff duy nhất. Phương pháp này giúp tiết kiệm 40–70% số lượng token đầu ra (output tokens), giảm đáng kể độ trễ phản hồi (latency) và kéo dài thời gian làm việc của đại lý trong một phiên hội thoại.

### 2.3. `bug-hunter` — Trình Phát Hiện Lỗi Mã Nguồn Và An Toàn Thông Tin Tự Động

Được đóng gói tại repository `anthropics/skills` và phân phối trên `skills.sh`, `bug-hunter` đóng vai trò như một chuyên gia kiểm toán an toàn thông tin và săn lỗi mã nguồn chuyên nghiệp.

- **Mục tiêu kỹ thuật cốt lõi:** Tự động phát hiện các rủi ro bảo mật kinh điển như truy vấn dữ liệu chưa tham số hóa, kịch bản giao diện chưa lọc nhãn, truy cập chưa phân quyền, cùng các lỗi rò rỉ bộ nhớ (memory leaks) và tranh chấp tài nguyên (race conditions) trong mã nguồn.
- **Điều kiện kích hoạt (Trigger logic):** Tự động kích hoạt khi người dùng yêu cầu `"Săn lỗi mã nguồn này"`, `"Kiểm tra an toàn trang login"`, `"Audit security codebase"`, hoặc trước khi thực hiện hành động merge mã vào nhánh production.
- **Cấu trúc chỉ dẫn & Thư mục quy tắc:** Quy định quy trình phân tích tĩnh (Static Application Security Testing) kết hợp kiểm toán dòng luồng dữ liệu, rà soát từ các cổng nhận đầu vào đến các điểm thực thi nhạy cảm.
- **Chiến lược thực thi:** Đại lý thực hiện quét qua toàn bộ các tệp mã nguồn, dựng cây phụ thuộc dữ liệu và cảnh báo các đoạn mã nguy hiểm. Mọi lỗ hổng đều được gán mức độ rủi ro kèm đoạn mã khắc phục chuẩn hóa.

### 2.4. `code-review` — Kiểm Toán Mã Nguồn Chuẩn Hóa Và Đảm Bảo Tiêu Chuẩn Sản Xuất

Nằm trong danh mục kỹ năng cốt lõi của Vercel Labs Agent Skills, `code-review` đóng vai trò như một Tech Lead tự động, thực hiện kiểm duyệt các đợt thay đổi mã nguồn (Pull Requests/Commits) theo các tiêu chuẩn kỹ nghệ khắt khe.

- **Mục tiêu kỹ thuật cốt lõi:** Bảo đảm mã nguồn đáp ứng đầy đủ các tiêu chuẩn về tính đọc hiểu (Readability), nguyên lý SOLID, khả năng kiểm thử (Testability), xử lý ngoại lệ (Error handling) và quy chuẩn đặt tên của dự án.
- **Điều kiện kích hoạt (Trigger logic):** Kích hoạt khi có yêu cầu `"Review PR này"`, `"Soát lỗi code trước khi commit"`, `"Check code quality"`, hoặc tự động chạy trong luồng CI/CD agentic.
- **Cấu trúc chỉ dẫn & Thư mục quy tắc:** Tệp `SKILL.md` hướng dẫn đại lý đối chiếu đoạn mã diff với tệp quy chuẩn chung của dự án, đánh giá sự thay đổi dựa trên 5 tiêu chí: Đúng đắn (Correctness), Hiệu năng (Performance), An toàn (Security), Kiến trúc (Architecture) và Thử nghiệm (Testing).
- **Chiến lược thực thi:** Đại lý phân tích từng tệp bị thay đổi, đưa ra các nhận xét cụ thể tại từng dòng mã, chỉ ra các đoạn mã dư thừa (dead code), đề xuất tái cấu trúc (refactoring) và yêu cầu bổ sung unit tests nếu độ bao phủ (code coverage) bị sụt giảm.

### 2.5. `brainstorming` — Sáng Tạo Và Khai Phá Phương Án Kiến Trúc Phần Mềm

Được cung cấp bởi `anthropics/skills`, kỹ năng `brainstorming` hỗ trợ giai đoạn tiền phát triển (Pre-development phase), giúp đội ngũ kỹ thuật khám phá nhiều phương án thiết kế kiến trúc trước khi chốt giải pháp cuối cùng.

- **Mục tiêu kỹ thuật cốt lõi:** Ngăn ngừa việc đưa ra quyết định kiến trúc vội vã. Kỹ năng này ép đại lý phải đề xuất ít nhất 3 phương án kỹ thuật khác nhau cho cùng một bài toán, phân tích ưu nhược điểm và chi phí đánh đổi (trade-offs) của từng phương án.
- **Điều kiện kích hoạt (Trigger logic):** Kích hoạt khi người dùng đặt câu hỏi `"Nên chọn kiến trúc nào cho hệ thống này?"`, `"Brainstorm giải pháp caching"`, hoặc `"So sánh giữa Microservices và Monolith cho dự án"`.
- **Cấu trúc chỉ dẫn & Thư mục quy tắc:** Định hướng đại lý sử dụng mô hình cây quyết định (Decision Tree) và bảng phân tích điểm mạnh/điểm yếu (Pros/Cons matrix) dựa trên các tiêu chí: Chi phí hạ tầng, Độ phức tạp vận hành, Tốc độ phát triển và Khả năng mở rộng.
- **Chiến lược thực thi:** Đại lý trình bày các phương án kiến trúc theo góc nhìn khách quan, tổng hợp các bài học kinh nghiệm từ thực tiễn ngành, và đưa ra khuyến nghị cuối cùng có số liệu và ngữ cảnh cụ thể hỗ trợ.

### 2.6. `writing-plans` — Lập Kế Hoạch Thi Công Chia Nhỏ Tác Vụ Lập Trình

Nằm trong hệ thống quy trình của `anthropics/skills`, `writing-plans` là kỹ năng chuyển đổi các thiết kế kiến trúc trừu tượng thành một danh sách các tác vụ thi công cực kỳ chi tiết và có thể kiểm chứng được.

- **Mục tiêu kỹ thuật cốt lõi:** Phân rã một nhiệm vụ phần mềm lớn (Epic/Feature) thành các bước thực hiện nhỏ nguyên tử (atomic tasks), giảm thiểu rủi ro đại lý làm sai hướng hoặc gặp bế tắc giữa chừng.
- **Điều kiện kích hoạt (Trigger logic):** Kích hoạt sau khi giai đoạn brainstorming kết thúc, hoặc khi người dùng ra lệnh `"Lập kế hoạch triển khai feature X"`, `"Tạo roadmap lập trình"`, `"Breakdown task này thành các bước"`.
- **Cấu trúc chỉ dẫn & Thư mục quy tắc:** Hướng dẫn đại lý khởi tạo tệp kế hoạch Markdown với các tiêu chí chấp nhận (Acceptance Criteria), thứ tự phụ thuộc giữa các tác vụ (Dependencies) và các lệnh kiểm thử xác minh cho từng bước.
- **Chiến lược thực thi:** Đại lý xuất ra một danh sách kiểm tra (checklist) trong đó mỗi tác vụ chỉ kéo dài từ 5–15 phút thực thi mã. Mỗi bước đều đi kèm hướng dẫn tệp cần sửa, hàm cần viết và câu lệnh test cần chạy để đảm bảo tính đúng đắn trước khi chuyển sang bước tiếp theo.

### 2.7. `playwright-cli` — Tự Động Hóa Kiểm Thử End-to-End (E2E) Trực Tiếp Qua CLI

Là kỹ năng kiểm thử tự động hàng đầu trên cổng `skills.sh` thuộc repository `vercel-labs/agent-skills`, `playwright-cli` trang bị cho đại lý AI khả năng trực tiếp điều khiển trình duyệt headless để kiểm thử giao diện người dùng.

- **Mục tiêu kỹ thuật cốt lõi:** Tự động hóa quá trình xác minh tính năng trên giao diện thật, thực hiện các kịch bản kiểm thử luồng người dùng (User flows) như Đăng ký, Đăng nhập, Thanh toán, và Kiểm tra phản hồi giao diện trên nhiều kích thước màn hình.
- **Điều kiện kích hoạt (Trigger logic):** Kích hoạt khi có chỉ thị `"Chạy E2E test trang checkout"`, `"Kiểm tra luồng đăng ký bằng Playwright"`, `"Verify UI flow trên trình duyệt"`.
- **Cấu trúc chỉ dẫn & Thư mục quy tắc:** Đóng gói các dòng lệnh Playwright CLI cho phép đại lý thực thi thao tác click, điền dữ liệu biểu mẫu, chụp ảnh màn hình (screenshot assertions), và kiểm tra console log lỗi của trình duyệt.
- **Chiến lược thực thi:** Đại lý khởi chạy trình duyệt trong môi trường dòng lệnh, tự động tương tác với trang web theo kịch bản, phát hiện các lỗi vỡ giao diện hoặc lỗi API runtime (`500 Internal Server Error`), và tự động tạo báo cáo kiểm thử trực quan kèm hình ảnh bằng chứng.

## 3. Ma Trận So Sánh Kỹ Thuật Và Bảng Quy Đổi Anti-Pattern Sang Best-Practice

Sự so sánh định lượng giữa các kỹ năng trong Nhóm Quy Trình Phát Triển & Kiểm Thử giúp tổ chức xác định đúng vai trò của từng kỹ năng trong đường ống kỹ nghệ (Engineering Pipeline).

| Tên Kỹ Năng | Nguồn Repository | Tỷ Trọng Cài Đặt (`skills.sh`) | Phạm Vi Ứng Dụng | Điều Kiện Kích Hoạt Chính | Cấp Độ Tác Động Kỹ Thuật |
| --- | --- | --- | --- | --- | --- |
| `playwright-cli` | `vercel-labs/agent-skills` | ~1.2M installs | E2E Testing, UI Automation | `"Chạy E2E test"`, `"Kiểm tra luồng UI trang web"` | Critical (Xác minh giao diện thực tế) |
| `code-review` | `vercel-labs/agent-skills` | ~890.5K installs | Codebase Quality Assurance | `"Review PR"`, `"Kiểm tra chất lượng mã nguồn"` | Critical (Rào chắn mã nguồn) |
| `writing-plans` | `anthropics/skills` | ~850.2K installs | SDLC Planning, Task Breakdown | `"Lập kế hoạch thi công"`, `"Chia nhỏ tác vụ"` | High (Định hướng thi công) |
| `brainstorming` | `anthropics/skills` | ~780.4K installs | System Architecture, Tech Specs | `"Brainstorm kiến trúc"`, `"So sánh giải pháp"` | High (Quyết định kiến trúc) |
| `bug-hunter` | `anthropics/skills` | ~610.8K installs | Quality & Security Audit | `"Audit an toàn"`, `"Rà soát chất lượng codebase"` | Critical (An toàn & Chất lượng) |
| `grill-me` | `anthropics/skills` | ~420.3K installs | Requirement Stress-Testing | `"Phản biện spec"`, `"Thách thức bản thiết kế này"` | High (Bảo đảm logic kinh doanh) |
| `caveman` | `vercel-labs/agent-skills` | ~350.1K installs | Context & Token Optimization | `"Caveman mode"`, `"Nén ngữ cảnh đối thoại"` | Medium (Tối ưu tài nguyên) |

### Bảng Quy Đổi Anti-Pattern Sang Production-Grade Code Bởi Agent

Dưới đây là bảng đối chiếu các hành vi mã nguồn hỏng (Anti-Patterns) thường gặp khi AI sinh mã tự do và cách thức các kỹ năng trong nhóm Quy Trình Phát Triển & Kiểm Thử tự động nắn chỉnh mã nguồn về chuẩn sản xuất:

| Hạng Mục Kỹ Thuật | Mã Nguồn Tự Do (AI Anti-Pattern) | Mã Nguồn Nắn Chỉnh (Production-Grade Code) | Kỹ Năng Đảm Nhận |
| --- | --- | --- | --- |
| Bảo Mật Truy Vấn | Ghép chuỗi trực tiếp dễ gây rủi ro an toàn dữ liệu:<br>`db.query("SELECT * FROM users WHERE id = " + req.params.id)` | Sử dụng truy vấn tham số hóa (Parameterized Query):<br>`db.query("SELECT * FROM users WHERE id = $1", [req.params.id])` | `bug-hunter` |
| Kiểm Thử Giao Diện | Không có kiểm thử E2E, chỉ dựa vào kiểm tra thủ công bằng mắt | Tự động hóa kịch bản E2E kiểm tra trạng thái màn hình:<br>`await page.goto('/login');`<br>`await page.fill('#email', 'user@test.com');`<br>`await expect(page.locator('.dashboard')).toBeVisible();` | `playwright-cli` |
| Lập Kế Hoạch Lập Trình | Viết toàn bộ tính năng lớn trong 1 commit duy nhất không có kiểm thử | Chia nhỏ kế hoạch thi công thành 5 tác vụ nguyên tử, mỗi tác vụ có tiêu chí kiểm thử riêng | `writing-plans` |
| Xử Lý Ngoại Lệ (Error Handling) | Bỏ qua việc bắt lỗi hoặc dùng khối `try-catch` rỗng:<br>`try { processData(); } catch (e) {}` | Xử lý lỗi phân tầng, ghi log cấu trúc và phản hồi lỗi chuẩn mã status:<br>`try { processData(); } catch (err) { logger.error('Process failed', { err }); throw new AppError(500, 'Data processing failed'); }` | `code-review` |

## 4. Quy Trình Phối Hợp Đa Đại Lý Trong Chu Kỳ Phát Triển Phần Mềm (SDLC Agentic Workflow)

Để phát huy tối đa sức mạnh của Nhóm Kỹ Năng Quy Trình Phát Triển & Kiểm Thử, các tổ chức kỹ thuật áp dụng mô hình phối hợp 4 giai đoạn khép kín. Trong mô hình này, đại lý AI chuyển đổi linh hoạt các kỹ năng tùy theo từng bước của chu kỳ phát triển phần mềm (SDLC).

1. **Giai đoạn 1 — Hoạch định Kiến trúc (Planning):** Lập trình viên khởi chạy kỹ năng `brainstorming` để khám phá các phương án thiết kế hệ thống, sau đó nạp `writing-plans` để phân rã nhiệm vụ thành danh sách các bước thi công có thể kiểm chứng.
2. **Giai đoạn 2 — Phản biện Yêu cầu (Stress-Testing):** Kích hoạt `grill-me` để đại lý đóng vai đối kháng, phát hiện các điểm nghẽn logic, trường hợp biên và mâu thuẫn trong tài liệu spec trước khi gõ dòng mã đầu tiên.
3. **Giai đoạn 3 — Thực thi & Kiểm toán Mã (Implementation):** Trong quá trình viết mã, bật `caveman` để tối ưu tài nguyên ngữ cảnh, đồng thời áp dụng `code-review` để kiểm tra liên tục từng đợt thay đổi mã nguồn, đảm bảo tuân thủ nguyên lý SOLID và tiêu chuẩn dự án.
4. **Giai đoạn 4 — Kiểm thử An ninh & E2E (QA & Security):** Chạy `bug-hunter` để quét lỗ hổng an ninh mã nguồn tĩnh, sau đó khởi chạy `playwright-cli` để điều khiển trình duyệt thực thi toàn bộ kịch bản kiểm thử E2E trên giao diện thật.

### Hướng Dẫn Triển Khai Qua `npx skills` CLI

Đội ngũ kỹ thuật có thể dễ dàng tích hợp toàn bộ nhóm kỹ năng này vào môi trường làm việc của đại lý thông qua công cụ CLI chuẩn hóa từ Vercel:

```bash
npx skills add anthropics/skills --skill brainstorming --skill writing-plans --skill grill-me --skill bug-hunter
npx skills add vercel-labs/agent-skills --skill code-review --skill playwright-cli --skill caveman
```

## 5. Đánh Giá Tác Động Chiến Lược Và Khuyến Nghị Triển Khai Doanh Nghiệp

Việc đưa Nhóm Kỹ Năng Quy Trình Phát Triển Phần Mềm, Kiểm Thử Và Quản Lý Chất Lượng Mã Nguồn vào quy trình sản xuất mang lại những bước tiến chiến lược về hiệu năng và an toàn cho doanh nghiệp:

- **Loại bỏ triệt để hiện tượng Vibe-Coding:** Chuyển đổi đại lý AI từ một công cụ tạo mã ngẫu hứng thành một quy trình kỹ nghệ có kỷ luật, có phản biện và có xác minh tự động.
- **Giảm 60% thời gian Code Review thủ công:** Nhờ các rào chắn tự động từ `code-review` và `bug-hunter`, các kỹ sư Tech Lead có thể tập trung vào tư duy kiến trúc thay vì phải sửa các lỗi cú pháp hay tiêu chuẩn cơ bản.
- **Phát hiện sự cố trước khi lên Production:** Đội ngũ QA có thể tự động hóa 80% các bài kiểm thử E2E nhờ `playwright-cli`, phát hiện sớm các lỗi vỡ giao diện hay nghẽn luồng người dùng ngay trên môi trường Staging.

### Lộ Trình 3 Bước Tích Hợp Kỹ Nghệ Cho Đội Ngũ Phát Triển

1. **Giai đoạn 1 — Chuẩn hóa Quy trình Đẩy Mã (Pre-commit Guardrails):** Đưa `code-review` và `bug-hunter` vào tệp cấu hình `.agents/skills` của toàn bộ repository công ty. Bắt buộc đại lý phải tự kiểm toán mã trước khi tạo Pull Request.
2. **Giai đoạn 2 — Tự Động Hóa Kịch Bản Kiểm Thử (Automated Testing Setup):** Thiết lập bộ kịch bản `playwright-cli` cho các luồng nghiệp vụ cốt lõi của ứng dụng. Cấu hình để Agent tự khởi chạy kịch bản kiểm thử sau mỗi lần hoàn thành một kế hoạch thi công từ `writing-plans`.
3. **Giai đoạn 3 — Văn Hóa Lập Trình Phản Biện (Adversarial Engineering Culture):** Đào tạo đội ngũ phát triển thói quen sử dụng `grill-me` và `brainstorming` ở giai đoạn lập kế hoạch sản phẩm, biến AI thành người đồng hành phản biện giúp nâng cao chất lượng bản thiết kế kiến trúc ban đầu.

## 6. Danh Mục Tài Liệu Tham Khảo Và Nguồn Dữ Liệu

Tài liệu báo cáo được tổng hợp và đối chiếu từ các nguồn thông tin chính thức thuộc hệ sinh thái Agent Skills:

1. Trang Chủ & Cổng Thư Mục Agent Skills: Cổng thông tin chính thức `skills.sh` của Vercel
2. Kho Mã Nguồn Chính Thức Vercel Labs: Vercel Labs Agent Skills Repository trên GitHub
3. Kho Mã Nguồn Kỹ Năng Anthropic: Anthropic Agent Skills Collection trên GitHub
4. Công Cụ Dòng Lệnh Management CLI: Open Agent Skills CLI (`npx skills`) GitHub Repository
