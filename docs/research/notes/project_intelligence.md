# Báo Cáo Chuyên Sâu: Khung Kiến Trúc Và Phương Pháp Triển Khai Nhóm Kỹ Năng Project Intelligence Cho AI Coding Agents

> Phục vụ [VISION mục 4.2](../../VISION.md#42-project-intelligence). Ghi chú nghiên cứu tham khảo, không phải quyết định.

## 1. Tổng Quan Kiến Trúc Project Intelligence

Trong kỷ nguyên phát triển phần mềm dựa trên AI Agent, khả năng định hướng và hiểu sâu về toàn bộ kho mã nguồn (codebase awareness) đóng vai trò quyết định đến độ chính xác, tính nhất quán và an toàn của các thao tác lập trình tự động. Khi làm việc trên các repository thực tế quy mô lớn (brownfield repositories), việc đưa trực tiếp hàng loạt tệp tin mã nguồn thô vào cửa sổ ngữ cảnh (context window) của các mô hình ngôn ngữ lớn (LLM) gây ra ba hỏng hóc nghiêm trọng: lãng phí chi phí token tăng theo hàm tuyến tính, gia tăng đáng kể độ trễ phản hồi (latency), và đặc biệt là hiện tượng ô nhiễm ngữ cảnh (Context Pollution) khiến mô hình suy luận sai lệch hoặc bỏ qua các quy định kiến trúc cốt lõi.

Hệ thống Project Intelligence được thiết kế như một lớp trung gian quản trị tri thức (Knowledge & Context Management Layer) nằm giữa codebase thực tế và AI Coding Agent. Thay vì nạp văn bản thô, hệ thống thực hiện phân tích cú pháp tĩnh (Static Parsing), dựng biểu đồ phụ thuộc ký hiệu (Symbol Dependency Graph), tính toán mức độ trọng yếu của từng module thông qua thuật toán đồ thị, và trích xuất quy chuẩn vận hành thành ngữ cảnh thu gọn nhưng giàu giá trị thông tin.

Nhóm kỹ năng Project Intelligence bao gồm 7 skill chuyên biệt, được phân chia chặt chẽ làm 2 cấp độ ưu tiên: Priority P0 (Cốt lõi - Bắt buộc) nhằm thiết lập hạ tầng và khai phá tri thức dự án ban đầu, và Priority P1 (Nâng cao - Quản trị & Đồng bộ) nhằm kiểm soát chất lượng kiến trúc, tối ưu tập quy tắc và duy trì tính tươi mới của dữ liệu khi mã nguồn biến đổi liên tục.

## 2. Ma Trận Tổng Quan 7 Kỹ Năng Project Intelligence

Bảng dưới đây hệ thống hóa toàn bộ 7 kỹ năng thuộc nhóm Project Intelligence, xác định rõ trách nhiệm kỹ thuật, cấp độ ưu tiên triển khai, dữ liệu đầu vào cần thiết, cơ chế xử lý cốt lõi và các sản phẩm đầu ra (artifacts) được sinh ra để AI Agent tiêu thụ.

| Skill | Priority | Đầu vào | Cơ chế xử lý cốt lõi | Đầu ra |
| --- | --- | --- | --- | --- |
| `project-bootstrap` | P0 | Thư mục root của repository mã nguồn | Khởi tạo cấu trúc `.context/`, thiết lập DB SQLite FTS5, quét `.gitignore` để sinh tệp loại trừ | Thư mục `.context/`, SQLite Index DB, tệp `.contextignore` |
| `project-analysis` | P0 | Toàn bộ tệp mã nguồn, các tệp đang active | Phân tích AST bằng Tree-sitter, xây đồ thị tham chiếu ký hiệu, tính PageRank cá nhân hóa | Tệp Repo Map (Markdown format), đồ thị liên kết ký hiệu |
| `rule-discovery` | P0 | Tệp tin mã nguồn, tệp config linter, rules hiện có | Quét `.cursor/rules`, `CLAUDE.md`, `AGENTS.md`, parse `tsconfig`/ESLint và rút ra mẫu implicit | Tập hợp quy tắc dự án chuẩn hóa có phân loại mức độ thực thi |
| `rule-audit` | P1 | Tập hợp quy tắc hiện có, cây thư mục dự án | Phân tích mâu thuẫn ngữ nghĩa (pairwise), kiểm tra glob patterns, phát hiện rule mồ côi/lỗi thời | Báo cáo kiểm toán quy tắc, đề xuất hợp nhất hoặc loại bỏ |
| `architecture-review` | P1 | Chỉ mục AST, đồ thị phụ thuộc module | Dựng Call Graph, phát hiện phụ thuộc vòng, tính Coupling Score và đo lường Blast Radius | Báo cáo đánh giá kiến trúc, sơ đồ vi phạm ranh giới module |
| `context-audit` | P1 | Gói ngữ cảnh (Context Packet) chuẩn bị gửi LLM | Đo lường Context Precision/Recall, kiểm tra độ tương quan relevance, lọc nhiễu ngữ cảnh | Báo cáo chất lượng ngữ cảnh, gợi ý tái sắp xếp token budget |
| `project-sync` | P1 | Sự kiện OS File System Watcher, Git diff | Dấu vết mtime, vô hiệu hóa cache bộ phận, tái chỉ mục tăng tiến (incremental indexing) | Chỉ mục ngữ cảnh cập nhật, Git diff context packet |

## 3. Phân Tích Chi Tiết Nhóm Kỹ Năng Nền Tảng (Priority P0)

Nhóm kỹ năng Priority P0 đại diện cho các năng lực hạ tầng tối thiểu mà bất kỳ AI Coding Agent chuyên nghiệp nào cũng phải sở hữu khi tiếp cận một repository mã nguồn.

### 3.1. project-bootstrap — Khởi Tạo Ngữ Cảnh Cơ Sở

Kỹ năng project-bootstrap đóng vai trò gác cổng, thực hiện chuẩn hóa môi trường lưu trữ ngữ cảnh ngay khi Agent tiếp cận repository. Toàn bộ quá trình vận hành hoàn toàn cục bộ (local-first) để đảm bảo an toàn dữ liệu doanh nghiệp và tránh rò rỉ mã nguồn ra bên ngoài.

**Quy trình vận hành cốt lõi:**

1. Tạo cấu trúc .context/: Khởi tạo thư mục chuẩn chứa các sub-directory chuyên biệt: .context/docs/ (tài liệu đặc tả kiến trúc), .context/skills/ (thư viện skill định dạng SKILL.md), .context/agents/ (định nghĩa vai trò sub-agent), và .context/plans/ (nhật ký thực thi).
2. Thiết lập DB SQLite FTS5: Tạo tệp cơ sở dữ liệu SQLite cục bộ tích hợp mô-đun tìm kiếm văn bản toàn phần (Full-Text Search 5) giúp Agent tra cứu ký hiệu và từ khóa với tốc độ hàng milisecond.
3. Cấu hình loại trừ thông minh (.contextignore): Đọc tệp .gitignore hiện tại và tự động sinh tệp .contextignore. Tệp này loại bỏ các thư mục build, mã nguồn sinh tự động, và phụ thuộc bên thứ ba (node_modules/, vendor/, dist/), ngăn thuật toán đồ thị lãng phí tài nguyên vào dữ liệu ngoại vi.
4. Ghi vết baseline: Lưu trữ mã hash SHA-256 và mốc thời gian mtime của toàn bộ tệp tin để làm căn cứ phục vụ cơ chế đồng bộ tăng tiến về sau.

### 3.2. project-analysis — Trích Xuất Bản Đồ Cấu Trúc (Repo Map)

Kỹ năng project-analysis chịu trách nhiệm cô đọng hàng trăm ngàn dòng code phức tạp thành một bản đồ cấu trúc định hướng (Repository Map), giúp LLM nắm bắt toàn cục kiến trúc mà chỉ tiêu tốn một lượng token cực kỳ nhỏ.

Chương trình phân tích cú pháp tĩnh Tree-sitter quét qua toàn bộ mã nguồn phù hợp và áp dụng các tệp truy vấn tags.scm để phân định rõ ràng giữa khai báo ký hiệu (definitions) và lời gọi ký hiệu (references). Từ danh sách ký hiệu trích xuất, hệ thống mô hình hóa mối quan hệ giữa các tệp tin dưới dạng đồ thị có hướng G = (V, E), trong đó V là tập hợp tệp tin và E đại diện cho các đường tham chiếu ký hiệu chéo.

Thuật toán Personalized PageRank được kích hoạt trên đồ thị symbol này. Tệp tin đang được người dùng mở hoặc chỉnh sửa trong phiên làm việc của Agent sẽ được gán trọng số cá nhân hóa gấp 10 đến 50 lần. Phép lặp lan truyền điểm số qua các cạnh tham chiếu, giúp các tệp tiện ích hoặc thư viện cốt lõi có liên quan tự động nổi lên đầu danh sách ưu tiên.

Cuối cùng, bộ hiển thị Scope-Aware Renderer (grep_ast) thực hiện trích xuất chữ ký khai báo hàm/lớp và loại bỏ hoàn toàn thân mã nguồn (implementation body), thay thế bằng ký tự ngắt ⋮. Kết quả được xuất ra dưới dạng tệp Markdown phân cấp và phơi bày qua giao diện MCP Tool (get_repository_map).

### 3.3. rule-discovery — Tự Động Trích Xuất Quy Chuẩn Lập Trình

Kỹ năng rule-discovery giải quyết bài toán tự động phát hiện và trích xuất các quy chuẩn lập trình thực tế đang được áp dụng trong kho mã mà không phụ thuộc vào tài liệu viết tay của con người.

Hệ thống tiến hành quét đồng thời tất cả các tệp cấu hình quy tắc AI phổ biến hiện có trong dự án, bao gồm .cursor/rules/\*.mdc, CLAUDE.md, AGENTS.md, và .github/copilot-instructions.md. Công cụ đọc phần YAML frontmatter để trích xuất điều kiện áp dụng đường dẫn (glob patterns) và cờ kích hoạt.

Song song đó, hệ thống phân tích các tệp cấu hình trình biên dịch và kiểm tra lỗi như tsconfig.json, .eslintrc, biome.json, hoặc ruff.toml để trích xuất các quy tắc cứng do hệ thống thực thi (ví dụ: bắt buộc xử lý bất đồng bộ, cấm sử dụng kiểu dữ liệu any). Để phát hiện quy chuẩn ngầm định, hệ thống phân tích cú pháp các tệp tin có điểm số PageRank cao nhất để rút ra mẫu thiết kế chung về chuẩn đặt tên biến, cấu trúc thư mục và mô hình phân tầng. Các quy tắc phát hiện được hợp nhất, phân loại theo cấp độ bắt buộc và lưu trữ dưới dạng các tệp định dạng chuẩn trong .context/skills/.

## 4. Phân Tích Chi Tiết Nhóm Kỹ Năng Kiểm Soát & Tối Ưu (Priority P1)

Nhóm kỹ năng Priority P1 cung cấp các công cụ kiểm toán nâng cao, đảm bảo tính ổn định lâu dài của hệ thống tri thức và kiểm soát rủi ro kiến trúc khi dự án mở rộng quy mô.

### 4.1. rule-audit — Kiểm Toán Và Tối Ưu Tập Quy Tắc

Theo thời gian phát triển của dự án, các quy tắc lập trình dành cho AI thường tích tụ nhiều mâu thuẫn và lặp lại, gây xung đột trong quá trình sinh mã của Agent. Kỹ năng rule-audit thực hiện chức năng kiểm toán và tối ưu hóa tập quy tắc này.

Triển khai kỹ năng này dựa trên việc xây dựng một bộ phân tích mâu thuẫn ngữ nghĩa (Pairwise Comparison Engine). Hệ thống nạp tất cả các quy tắc đã thu thập và so sánh từng cặp để tìm ra các chỉ thị trái ngược nhau trên cùng một phạm vi thư mục. Tiếp đó, hệ thống đối chiếu các mẫu đường dẫn glob trong quy tắc với cây tập tin thực tế. Nếu một quy tắc chỉ định mẫu đường dẫn không còn tồn tại tệp nào tương ứng, quy tắc đó sẽ bị dán nhãn là quy tắc mồ côi (Orphaned Rule).

Ngoài ra, hệ thống kiểm tra tính đúng đắn của quy tắc bằng cách so sánh với mã nguồn hiện tại. Nếu quy tắc yêu cầu tuân thủ một giao diện hoặc hàm tiện ích đã bị loại bỏ khỏi dự án, quy tắc đó bị đánh dấu là lỗi thời (Stale Rule). Trả về từ kỹ năng là một báo cáo chi tiết đi kèm đề xuất tự động hợp nhất các quy tắc trùng lặp và loại bỏ các quy tắc không còn hiệu lực.

### 4.2. architecture-review — Đánh Giá Và Bảo Vệ Ranh Giới Kiến Trúc

Kỹ năng architecture-review đóng vai trò là rào chắn kiểm soát chất lượng phần mềm, đảm bảo các đề xuất refactor hoặc tính năng mới của Agent không làm phá vỡ các nguyên tắc thiết kế chung.

Kỹ năng này hoạt động dựa trên việc hợp nhất chỉ mục AST từ Tree-sitter để tạo thành một biểu đồ luồng gọi (Call Graph) và biểu đồ phụ thuộc module hoàn chỉnh. Hệ thống thực thi thuật toán phát hiện chu trình (Cycle Detection Algorithm) để tìm ra các điểm phụ thuộc vòng giữa các package hoặc module. Đồng thời, công cụ tính toán các chỉ số chất lượng mã nguồn bao gồm:

- Coupling Score: Đo lường mức độ gắn kết chéo giữa các tầng ứng dụng.
- God Classes Detection: Phát hiện các lớp hoặc file quá lớn nắm giữ nhiều trách nhiệm hỗn hợp.
- Blast Radius Analysis: Duyệt đồ thị tham chiếu ngược để thống kê chính xác số lượng hàm, module và tệp kiểm thử (unit tests) bị tác động khi một vị trí code bị thay đổi.

Kỹ năng này được phơi bày dưới dạng một MCP Tool mang tên review_architecture. Khi Agent đề xuất một kế hoạch sửa đổi mã nguồn, công cụ này sẽ phân tích Git diff, đánh giá xem thay đổi đó có phá vỡ ranh giới kiến trúc hay không và trả về các vi phạm đi kèm hướng khắc phục cụ thể.

### 4.3. context-audit — Kiểm Soát Ô Nhiễm Ngữ Cảnh

Kỹ năng context-audit kiểm soát chất lượng của gói dữ liệu ngữ cảnh (Context Packet) trước khi truyền sang LLM, đảm bảo mật độ thông tin hữu ích đạt mức tối đa.

- Đánh giá Context Precision & Recall: So sánh tập hợp token được nạp với yêu cầu thực tế của tác vụ, đo lường tỷ lệ token mang thông tin có giá trị trên tổng ngân sách token đã chi trả.
- Phát hiện lãng phí token: Cảnh báo khi gói ngữ cảnh nạp toàn bộ thân hàm của các tệp tin phụ thay vì chỉ nạp chữ ký khai báo (signatures).
- Lọc nhiễu ngữ cảnh: Đánh giá độ tương quan ngữ nghĩa (relevance score) và đề xuất tái cấu trúc thứ tự hiển thị thông tin để tránh hiện tượng suy giảm khả năng chú ý ở vùng giữa văn bản (Lost in the Middle).

### 4.4. project-sync — Đồng Bộ Ngữ Cảnh Theo Thời Gian Thực

Kỹ năng project-sync duy trì tính chính xác và độ tươi mới của toàn bộ hệ thống tri thức khi mã nguồn bị thay đổi bởi lập trình viên hoặc chính AI Agent.

Kỹ năng này tích hợp một bộ theo dõi sự kiện hệ thống tập tin (OS File System Watcher) hoạt động dưới dạng tiến trình nền, áp dụng cửa sổ hoãn (debounce window) để gom nhóm các thao tác ghi tệp diễn ra liên tục. Khi có sự thay đổi trên tệp tin mã nguồn, hệ thống đối chiếu dấu vết mtime để định vị chính xác các tệp bị tác động mà không cần quét lại toàn bộ thư mục.

Thay vì xây dựng lại đồ thị tri thức từ đầu, hệ thống kích hoạt cơ chế cập nhật tăng tiến (Incremental Indexing). Trình phân tích Tree-sitter chỉ chạy lại trên các tệp tin mới thay đổi để cập nhật các nút ký hiệu trong cơ sở dữ liệu SQLite, sau đó tính toán lại cục bộ các cạnh tham chiếu bị ảnh hưởng trên đồ thị PageRank. Đối với các phiên làm việc phát sinh nhiều thay đổi mã nguồn chưa commit, kỹ năng này tự động tổng hợp một gói ngữ cảnh thay đổi (review-context packet) từ Git diff, giúp Agent nhận biết các chỉnh sửa vừa diễn ra để điều chỉnh các bước lập trình tiếp theo mà không bị lệch bối cảnh.

## 5. Hạ Tầng Kỹ Thuật, Thuật Toán Nền Tảng & Tích Hợp MCP

Để vận hành trơn tru nhóm 7 kỹ năng Project Intelligence, hệ thống đòi hỏi một stack hạ tầng kỹ thuật được phối hợp chặt chẽ giữa trình phân tích cú pháp, tính toán đồ thị, lưu trữ cục bộ và giao thức giao tiếp chuẩn hóa.

### 5.1. Bảng Trồng Hạ Tầng Kỹ Thuật (Technology Stack)

Bảng dưới đây tổng hợp các công cụ, thư viện và thành phần hạ tầng chịu trách nhiệm thực thi cho từng kỹ năng trong hệ thống.

| Tầng hạ tầng | Công cụ / thư viện | Chức năng kỹ thuật cốt lõi | Skill phụ trách |
| --- | --- | --- | --- |
| Parsing Engine | Tree-sitter, tree-sitter-language-pack, `tags.scm` | Phân tích cú pháp AST, trích xuất định nghĩa và tham chiếu ký hiệu | `project-analysis`, `architecture-review` |
| Graph Engine | NetworkX, Sparse Matrix math, Power Iteration | Mô hình hóa đồ thị tham chiếu, tính điểm Personalized PageRank | `project-analysis`, `architecture-review` |
| Storage Layer | SQLite (FTS5), DiskCache, OS FS Watcher | Lưu trữ chỉ mục local, tìm kiếm văn bản toàn phần, theo dõi mtime | `project-bootstrap`, `project-sync` |
| Rule Engine | AST Parsers, YAML/Markdown Frontmatter Parsers | Parse và chuyển đổi quy tắc giữa `.mdc`, `CLAUDE.md`, `AGENTS.md` | `rule-discovery`, `rule-audit` |
| Protocol Engine | Model Context Protocol (MCP) SDK, JSON-RPC 2.0 | Phơi bày giao diện Tools, Resources, Prompts cho AI clients | Tất cả 7 skill |
| Context Renderer | Scope-Aware Renderer (`grep_ast`), Token Evaluator | Trích xuất chữ ký code, thu gọn thân hàm bằng `⋮`, vừa vặn token budget | `project-analysis`, `context-audit` |

### 5.2. Mô Hình Phơi Bày Dịch Vụ Qua Model Context Protocol (MCP)

Toàn bộ nhóm kỹ năng Project Intelligence được đóng gói dưới dạng một MCP Server duy nhất. Các AI Client như Claude Code, Cursor, Codex hay OpenCode đóng vai trò MCP Host kết nối qua chuẩn giao thức JSON-RPC 2.0.

Cơ chế phơi bày tài nguyên và công cụ qua MCP được định nghĩa như sau:

- MCP Resources: Cung cấp dữ liệu ngữ cảnh đọc tĩnh không tốn chi phí gọi hàm, ví dụ repo://map (trả về tệp Repo Map hiện tại), rules://active (trả về danh sách quy tắc đang kích hoạt), và specs://architecture (trả về bản đặc tả kiến trúc).
- MCP Tools: Cung cấp các hàm thực thi có tham số đầu vào, ví dụ get_repository_map(focus_files=[...]), audit_project_rules(), và review_architecture(git_diff="...").

## 6. Các Dự Án Tham Chiếu, Tiêu Chuẩn GOTCHAS & Lộ Trình Triển Khai

### 6.1. Các Dự Án Tiên Phong Cần Tham Chiếu

- Aider (repomap): Dự án đi đầu trong việc ứng dụng Tree-sitter và thuật toán Personalized PageRank để tự động chọn lọc ngữ cảnh codebase, chứng minh tính hiệu quả vượt trội trên benchmark SWE-bench.
- dyoshikawa/rulesync: Công cụ CLI mã nguồn mở biên dịch và đồng bộ hóa cấu hình rules, ignore files và MCP servers giữa hơn 30 môi trường AI agent khác nhau.
- Fission-AI / OpenSpec: Khung quản lý phát triển phần mềm dựa trên đặc tả (Spec-Driven Development), phân tách rõ nguồn sự thật (openspec/specs/) và đề xuất thay đổi (openspec/changes/).
- willhama/md-file-study (GOTCHAS Standard): Chuẩn hóa việc lưu trữ các bẫy vận hành kỹ thuật dưới dạng một dòng ngắn gọn giúp triệt tiêu ma sát authoring của kỹ sư.

### 6.2. Tiêu Chuẩn Ghi Chép Bẫy Kỹ Thuật (GOTCHAS)

Nghiên cứu trên 50 repository mở phổ biến nhất cho thấy các cảnh báo vận hành quan trọng nên được bổ sung trực tiếp vào AGENTS.md hoặc CLAUDE.md theo cú pháp - TAG trigger -> action. why. Từ vựng được khóa cố định trong 6 thẻ tiêu chuẩn:

| Thẻ GOTCHA | Tỷ lệ xuất hiện | Mẫu điều kiện (trigger) | Hành động bắt buộc |
| --- | --- | --- | --- |
| `SLOW` | 36% | Lệnh chạy mất >90 giây hoặc có rủi ro hỏng state | Bắt buộc ép Agent phải chờ hoặc thêm cờ non-interactive |
| `REBUILD` | 68% | Cần biên dịch hoặc codegen trước khi test | Bắt buộc chạy build artifact trước khi thực thi unit test |
| `FLAKY` | 12% | Test chập chờn do môi trường | Chặn Agent coi test hỏng là lỗi do code mới sinh |
| `ENV` | 48% | Yêu cầu biến môi trường hoặc display server | Bắt buộc bổ sung thông số runtime (ví dụ `DISPLAY=:1`) |
| `FROZEN` | 26% | Đường dẫn hoặc tệp lockfile cấm sửa tay | Chặn sửa trực tiếp, bắt buộc gọi lệnh generator tương ứng |
| `FORBIDDEN` | 78% | Lệnh nguy hại hoặc sai package manager | Cấm tuyệt đối thao tác (như cấm npm, bắt dùng bun) |

### 6.3. Lộ Trình Triển Khai 3 Giai Đoạn

1. Giai đoạn 1 — Thiết lập Nền tảng (Ưu tiên P0): Cài đặt Tree-sitter parsers và SQLite FTS5. Triển khai 3 kỹ năng cốt lõi project-bootstrap, project-analysis và rule-discovery. Phơi bày Repo Map qua MCP Server.
2. Giai đoạn 2 — Đồng bộ & Tự động hóa (Đồng bộ P1): Tích hợp tiến trình OS FS Watcher để chạy project-sync tăng tiến. Triển khai rulesync và OpenSpec để đồng bộ quy tắc nhất quán giữa các thành viên trong đội ngũ.
3. Giai đoạn 3 — Quản trị Kiến trúc & Kiểm soát Ngữ cảnh (Nâng cao P1): Đưa rule-audit và architecture-review vào quy trình CI/CD và pre-commit hook. Tích hợp context-audit để đo lường và tối ưu hóa mật độ token trước khi nạp vào LLM.

## 7. Kết luận

Việc triển khai trọn vẹn nhóm 7 kỹ năng Project Intelligence là bước chuyển dịch tất yếu giúp tổ chức đưa các AI Coding Agent từ trạng thái lập trình "vibe coding" ngẫu nhiên sang một quy trình kỹ thuật phần mềm có kiểm soát và đạt chuẩn công nghiệp. Bằng việc kết hợp phân tích cú pháp tĩnh Tree-sitter, thuật toán đồ thị PageRank cá nhân hóa, giao thức kết nối MCP và các tiêu chuẩn kiểm toán quy tắc nghiêm ngặt, doanh nghiệp có thể khai thác tối đa sức mạnh của AI Agent trên các hệ thống mã nguồn quy mô lớn mà vẫn duy trì tính ổn định, độ chính xác kiến trúc và tối ưu hóa chi phí token toàn cục.
