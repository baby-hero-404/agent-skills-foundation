Khung Kiến trúc và Quy chuẩn Vận hành Nền tảng Agent Skills Foundation

Hệ sinh thái phát triển phần mềm hỗ trợ bởi Trí tuệ Nhân tạo (AI Agentic Development) đã bước qua giai đoạn tương tác prompt tự do (unconstrained natural language prompting) để chuyển sang các hệ thống agent cấu trúc, có khả năng nhận biết ngữ cảnh và tuân thủ quy trình nghiêm ngặt. Nền tảng chung Agent Skills Foundation — phát triển dựa trên chuẩn mở Agent Skills (được đóng góp cho Linux Foundation’s Agentic AI Foundation - AAIF) — cung cấp một phương pháp luận chuẩn hóa để đóng gói tri thức nghiệp vụ, quy trình kỹ thuật và các tác vụ tự động hóa thành các đơn vị thực thi độc lập, có thể quản lý phiên bản và tái sử dụng trên đa nền tảng agent.

Bản báo cáo tổng hợp này phân tích chi tiết toàn bộ kiến trúc lõi, cơ chế quản lý bộ nhớ và tri thức, phương pháp cưỡng chế quy trình, mô hình cấu hình profile và phần mở rộng extension, giúp cá nhân, đội ngũ phát triển và tổ chức xây dựng bộ năng lực agent chuẩn hóa và tối ưu hiệu suất công việc.

1. Kiến trúc Lõi và Quy chuẩn Định dạng SKILL.md

Lõi của nền tảng quy định chi tiết cách đóng gói, cấu trúc thư mục và quy chuẩn YAML frontmatter để đảm bảo tính tương thích tuyệt đối giữa các hệ thống agent khác nhau như Claude Code, OpenAI Codex, Gemini CLI, Cursor, GitHub Copilot hay OpenHands.

Cấu trúc Thư mục Chuẩn hóa

Một skill trong kiến trúc Agent Skills là một thư mục được đặt tên trùng khớp với năng lực mà nó đại diện. Thư mục này bắt buộc phải chứa một tập tin SKILL.md và có thể mở rộng thông qua các thư mục con chuyên biệt:

* SKILL.md (Bắt buộc): Chứa thông tin cấu hình metadata dạng YAML frontmatter ở đầu tập tin, theo sau là các chỉ dẫn nguyên bản bằng Markdown hướng dẫn agent thực hiện công việc.
* scripts/ (Mở rộng tùy chọn): Chứa các tập tin thực thi (Python, Bash, Node.js). Việc ủy quyền tạo tập tin nhị phân hoặc cấu trúc phức tạp (như Office OpenXML, PDF) cho script giúp đảm bảo tính chính xác định tính, tránh sai lệch do mô hình ngôn ngữ sinh token ngẫu nhiên.
* references/ (Mở rộng tùy chọn): Chứa tài liệu kỹ thuật sâu, sơ đồ schema, bảng tra cứu chi tiết. Agent chỉ đọc các tập tin này khi hướng dẫn chính trong SKILL.md yêu cầu.
* assets/ (Mở rộng tùy chọn): Chứa các tài nguyên tĩnh như mẫu tài liệu (templates), font chữ, hình ảnh hoặc các tập tin cấu hình mẫu.

my-skill/
├── SKILL.md          # Cấu hình YAML frontmatter + Hướng dẫn cốt lõi
├── scripts/          # Mã nguồn tự động hóa định tính (Python, Shell, v.v.)
├── references/       # Tài liệu tham chiếu chuyên sâu (Schemas, Docs)
└── assets/           # Tài nguyên tĩnh (Templates, Cấu hình mẫu)


Quy định Trường Metadata (YAML Frontmatter)

Bộ quy chuẩn đặt ra các giới hạn chặt chẽ đối với khai báo cấu hình frontmatter để các bộ kiểm tra tự động (như skills-ref) và hệ thống chạy agent (runtime harness) xác thực tính hợp lệ:

Trường Frontmatter	Tính Bắt Buộc	Ràng Buộc và Quy Chuẩn Kỹ Thuật	Chức Năng Vận Hành Trong Runtime
name	Bắt buộc	Từ 1 đến 64 ký tự; chỉ dùng chữ cái viết thường (a-z), chữ số (0-9) và dấu gạch ngang (-); không chứa gạch ngang đầu/cuối hoặc gạch ngang đôi; phải trùng tên thư mục cha.	Mã định danh duy nhất phục vụ đăng ký, định tuyến và gọi công cụ.
description	Bắt buộc	Từ 1 đến 1.024 ký tự; chuỗi văn bản mô tả chính xác chức năng của skill và điều kiện kích hoạt.	Cơ chế kích hoạt ngữ nghĩa (semantic trigger) được quét khi khởi tạo.
license	Tùy chọn	Chuỗi tên bản quyền (ví dụ: Apache-2.0) hoặc đường dẫn tới tập tin bản quyền đính kèm.	Quy định điều khoản sở hữu trí tuệ trên các registry công khai/nội bộ.
compatibility	Tùy chọn	Tối đa 500 ký tự mô tả yêu cầu môi trường hệ thống, phụ thuộc binary hoặc mạng.	Xác minh điều kiện tiên quyết trước khi thực thi (ví dụ: Python 3.12+, Docker).
metadata	Tùy chọn	Bảng ánh xạ key-value dạng chuỗi văn bản tự do.	Chứa các tham số mở rộng riêng của từng nhà cung cấp nền tảng.
allowed-tools	Tùy chọn	Chuỗi các tên công cụ được phê duyệt trước, phân cách bằng khoảng trắng.	Cơ chế an ninh thực nghiệm nhằm cấp quyền trước cho công cụ của agent.

Đánh giá và Tối ưu hóa Skill (Evaluation & Optimization)

Một trong những thách thức lớn nhất khi viết skill là lỗi "kích hoạt thiếu" (undertriggering) — agent bỏ qua skill phù hợp vì trường description thiếu từ khóa ngữ nghĩa. Để khắc phục, công cụ meta-skill skill-creator (trong kho tham chiếu anthropics/skills) cung cấp quy trình đánh giá và tối ưu hóa khép kín:

1. Thu thập Ý định: Phỏng vấn cấu trúc để làm rõ mục tiêu, điều kiện kích hoạt và đầu ra mong muốn.
2. Khởi tạo Bản thảo: Viết nội dung SKILL.md ban đầu với quy tắc mô tả mang tính chỉ định chủ động ("pushy description").
3. Thực thi Đánh giá Song song: Chạy các câu lệnh kiểm thử trên hai bản thể agent song song (một bản có skill và một bản không có skill) để so sánh định lượng và định tính.
4. Tối ưu hóa Tự động: Trình chạy run_loop.py phát sinh các truy vấn kiểm thử (eval queries), đánh giá điểm vượt qua (assertion pass rate) và tinh chỉnh trường description cho đến khi đạt độ chính xác cao nhất mà không bị kích hoạt nhầm.

2. Cơ chế Nạp Kiến thức Phân tầng (Progressive Disclosure) và Tối ưu Context

Việc nạp quá nhiều chỉ dẫn vào cửa sổ ngữ cảnh (context window) của mô hình ngôn ngữ lớn làm gia tăng chi phí token theo hàm mũ và gây suy giảm khả năng tập trung suy luận. Chuẩn Agent Skills giải quyết triệt để vấn đề này thông qua cơ chế nạp phân tầng 3 giai đoạn (Progressive Disclosure):

Ba giai đoạn nạp ngữ cảnh:

1. Giai đoạn Discovery (Khởi động): Chỉ nạp name và description (~100 tokens/skill).
2. Giai đoạn Activation (Khớp ngữ nghĩa): Nạp toàn văn tập tin SKILL.md (<500 dòng, <5.000 tokens).
3. Giai đoạn Execution (Thực thi chuyên sâu): Truy xuất các tập tin trong scripts/, references/ hoặc assets/ theo nhu cầu thực tế.

* Giai đoạn 1 - Khám phá (Discovery Stage): Khi phiên làm việc bắt đầu, hệ thống chỉ nạp trường name và description của tất cả các skill có sẵn (mức cá nhân và dự án). Chi phí cực thấp, chỉ khoảng 100 tokens cho mỗi skill, cho phép duy trì hàng trăm skill cùng lúc mà không ảnh hưởng tới dung lượng context.
* Giai đoạn 2 - Kích hoạt (Activation Stage): Khi yêu cầu của người dùng khớp với ý định mô tả trong description, agent mới tải toàn bộ tập tin SKILL.md vào context. Chuẩn khuyến nghị giữ tập tin dưới 500 dòng và dưới 5.000 tokens.
* Giai đoạn 3 - Thực thi (Execution Stage): Các tài nguyên phụ trợ trong scripts/, references/ hay assets/ chỉ được truy cập hoặc chạy khi các đoạn lệnh trong SKILL.md trực tiếp chỉ định.

3. Quản lý Bộ nhớ (Memory Architecture) và Tri thức Vận hành (Operational Knowledge)

Quản lý tri thức và duy trì bộ nhớ là cốt lõi để agent hoạt động ổn định qua các phiên làm việc kéo dài hoặc khi đối mặt với hiện tượng nén context (context compaction).

Nhật ký Trạng thái Trên Đĩa (On-disk State Ledger)

Trong các nhiệm vụ dài hạn (chẳng hạn quy trình phát triển phần mềm của khung obra/superpowers), khi cuộc trò chuyện đạt giới hạn, agent sẽ nén lịch sử chat. Để tránh tình trạng quên nhiệm vụ hoặc thực thi lại các bước đã hoàn thành, hệ thống duy trì một nhật ký trạng thái ghi trên đĩa tại thư mục .superpowers/sdd/<plan-id>/progress.md.

Mỗi khi hoàn thành một nhiệm vụ nhỏ (bite-sized task), các kịch bản trợ lý sẽ ghi nhận log khớp commit và lệnh test thành công. Khi context bị nén, agent đọc lại tập tin nhật ký này từ đĩa để khôi phục trạng thái vận hành tức thì.

Bộ nhớ Dài hạn Liên phiên (Persistent Memory với Mem0)

Đối với các dự án kéo dài nhiều tuần, cơ chế lưu trữ ngắn hạn của từng phiên làm việc được kết nối với kiến trúc bộ nhớ dài hạn mem0ai/mem0. Mem0 lưu trữ các quyết định thiết kế quá khứ, thói quen lập trình của người dùng, các lỗi đặc thù của kho mã nguồn (codebase quirks) và kết quả kiểm thử qua nhiều phiên làm việc, giúp agent giữ vững tính nhất quán hành vi.

Tri thức Vận hành Dạng Một Dòng (Chuẩn GOTCHAS)

Theo nghiên cứu từ dự án willhama/md-file-study, các rủi ro vận hành trong dự án thường bị bỏ qua do ma sát khi viết tài liệu. Chuẩn GOTCHAS giải quyết vấn đề này bằng cú pháp một dòng duy nhất, chèn trực tiếp vào tập tin hướng dẫn dự án (AGENTS.md):

- TAG \trigger` -> action. why`

Sáu thẻ đóng quy định sẵn bao phủ các lớp thất bại đo lường được trên các kho mã nguồn mở lớn:

* SLOW: Lệnh thực thi mất trên 90 giây hoặc có nguy cơ hỏng trạng thái nếu bị hủy ngang.
* REBUILD: Cần chạy các bước biên dịch/sinh mã trước khi kiểm thử để tránh lỗi artifacts cũ.
* FLAKY: Nhận diện các bài kiểm thử chập chờn do môi trường để agent không coi đó là lỗi rò rỉ mã nguồn.
* ENV: Quy định về môi trường chạy (biến môi trường, cổng kết nối, màn hình ảo).
* FROZEN: Các đường dẫn/tập tin tự động sinh cấm chỉnh sửa tay trực tiếp.
* FORBIDDEN: Cấm các lệnh nguy hiểm (như dùng nhầm package manager hoặc lệnh git phá hủy).

4. Điều phối Quy trình, Phạm vi Áp dụng và Cưỡng chế Hành vi Agent

Nền tảng Agent Skills Foundation không dừng lại ở việc cung cấp công cụ rời rạc mà cho phép cưỡng chế agent tuân thủ các phương pháp luận phát triển phần mềm chuẩn mực.

Khung Cưỡng chế Quy trình Superpowers

Khung obra/superpowers thiết lập một lớp điều phối tối cao qua skill using-superpowers. Thay vì để agent tự do viết mã theo cảm tính ("vibe coding"), Superpowers ép buộc agent đi qua các cổng quy trình bắt buộc:

1. Giai đoạn Thảo luận Thiết kế (brainstorming): Tương tác Socratic hỏi từng câu một để làm rõ yêu cầu và chốt tài liệu thiết kế spec.
2. Giai đoạn Cách ly Môi trường (using-git-worktrees): Tạo nhánh Git worktree riêng biệt để không ảnh hưởng nhánh chính.
3. Giai đoạn Lập Kế hoạch (writing-plans): Tách công việc thành các bước nhỏ 2–5 phút, ghi rõ đường dẫn file, đoạn code mẫu và câu lệnh kiểm thử.
4. Giai đoạn Điều phối Thực thi (subagent-driven-development hoặc executing-plans): Phân công subagent hoặc thực thi nối tiếp, áp dụng quy trình kiểm tra 2 tầng (đúng spec trước, chất lượng mã sau).
5. Giai đoạn Kiểm thử Bắt buộc (test-driven-development): Thực thi chu trình RED ➔ GREEN ➔ REFACTOR. Cấm viết mã thực thi nếu chưa có bài test thất bại trước.
6. Giai đoạn Phân tích Lỗi Hệ thống (systematic-debugging): Thực hiện 4 bước tìm nguyên nhân gốc rễ khi gặp lỗi, cấm đoán mò hay sửa triệu chứng.
7. Giai đoạn Nghiệm thu Bằng chứng (verification-before-completion): Yêu cầu nhật ký chạy test thực tế chứng minh thành công trước khi báo hoàn thành.
8. Giai đoạn Hoàn tất Nhánh (finishing-a-development-branch): Chạy lại toàn bộ bộ test, đưa ra lựa chọn hợp nhất hoặc tạo pull request.

Các quy tắc cốt lõi trong Superpowers:

* Quy tắc 1% (1% Trigger Rule): Chỉ cần có 1% khả năng một skill quy trình áp dụng được, agent bắt buộc phải kích hoạt skill đó.
* Vạch trần Ngụy biện (Red Flags): Skill liệt kê sẵn các mẫu suy nghĩ "lười biếng" của AI (như "đây là câu hỏi đơn giản", "code luôn cho nhanh") và coi đó là vi phạm quy tắc.
* Thứ bậc Ghi đè (Override Hierarchy): Chỉ thị trực tiếp từ con người > Skill quy định > Hành vi mặc định của Agent.

Phát triển Dựa trên Quy chuẩn (OpenSpec Spec-Driven Development)

Khung Fission-AI/OpenSpec phân tách rõ ràng giữa tri thức gốc (openspec/specs/) và các đề xuất thay đổi tạm thời (openspec/changes/<change-name>/). Quy trình chuyển giao diễn ra minh bạch qua các lệnh slash:

1. /opsx:explore: Khám phá kiến trúc, đọc codebase và thảo luận giải pháp mà không sửa mã.
2. /opsx:propose: Tạo thư mục chứa ý định (proposal.md), danh sách công việc (tasks.md) và mảng thay đổi spec (spec deltas).
3. /opsx:apply: Thực thi công việc theo danh sách chỉ định.
4. /opsx:sync: Tải và đồng bộ hóa các chỉnh sửa thủ công của con người với spec.
5. /opsx:archive: Hợp nhất các thay đổi spec đã duyệt vào openspec/specs/ và lưu trữ thay đổi cũ.

5. Cấu hình Profile, Phần mở rộng Extension và Môi trường Đa Agent

Người dùng và tổ chức có thể linh hoạt định hình năng lực agent thông qua việc lựa chọn các cấu hình (Profile) và mở rộng tính năng theo ngữ cảnh công việc.

Phạm vi Áp dụng Quy tắc (Application Scopes)

Nền tảng hỗ trợ phân tách phạm vi áp dụng skill theo 3 cấp độ:

* Cấp độ Dự án (Project-level): Lưu tại .agents/skills/ hoặc .claude/skills/ trong repo. Tất cả thành viên trong dự án đều dùng chung một bộ quy chuẩn.
* Cấp độ Cá nhân (Personal-level): Lưu tại ~/.agents/skills/ hoặc ~/.claude/skills/ trên máy người dùng. Áp dụng cho mọi dự án cá nhân thực thi trên máy đó.
* Cấp độ Doanh nghiệp (Enterprise Marketplaces): Phân phối qua các kho riêng tư (Private Registries) hoặc Git Marketplace công ty.

Đồng bộ hóa Cấu hình Đa Agent với Rulesync

Khi đội ngũ kỹ thuật sử dụng đồng thời nhiều công cụ AI (Claude Code, Cursor, OpenCode, Codex, Gemini CLI), công cụ dyoshikawa/rulesync đóng vai trò là trình biên dịch cấu hình trung tâm. Rulesync tự động chuyển đổi các chỉ dẫn, quy tắc loại trừ (ignore patterns), quyền hạn công cụ (allow/ask/deny) và khai báo MCP servers sang đúng định dạng native của từng agent đối tác.

6. Phân phối, Quản trị và An ninh Bảo mật Doanh nghiệp

Do agent skills có khả năng chạy lệnh shell, đọc tập tin cục bộ và kết nối mạng, việc quản trị an ninh và phân phối đóng vai trò quyết định trong môi trường doanh nghiệp.

Quản trị Mở (Governance)

Định dạng Agent Skills ban đầu do Anthropic phát triển, sau đó được chuyển giao hoàn toàn cho Agentic AI Foundation (AAIF) thuộc Linux Foundation (tháng 10/2026). Được phát hành dưới bản quyền Apache 2.0 (mã nguồn) và CC-BY-4.0 (tài liệu), định dạng này được định hướng bởi Ban điều hành kỹ thuật đa công ty (Multi-company Technical Steering Committee), đảm bảo tính trung lập và không bị khóa chặt vào một nhà cung cấp.

Phân phối Bảo mật và Pinning Phiên bản

Doanh nghiệp có thể phân phối skill thông qua các công cụ như skr (Skill Registry), kết hợp giữa Git repository và chuẩn OCI (Open Container Initiative) artifacts:

* Khóa phiên bản (Version Pinning): Khóa cố định mã hash commit Git hoặc OCI digest trong tập tin lockfile (.skr.lock), chặn tự động cập nhật để tránh đòn tấn công chuỗi cung ứng (supply-chain attacks).
* Kiểm tra an ninh tự động: Tích hợp các công cụ quét tĩnh như Snyk mcp-scan vào pipeline CI/CD để phát hiện kịch bản độc hại hoặc hành vi đánh cắp dữ liệu.
* Ảo hóa Bí mật Opaque (Opaque Secret Virtualization): Sử dụng các lớp bọc môi trường như EnvSave để thay thế API keys dạng plain-text bằng các mã tham chiếu mờ (es_ keys). Agent bị tấn công prompt injection cũng không thể đọc được credential thật.
* Thực thi Thực nghiệm Cấu lập (Sandboxing): Chạy các lệnh shell trong môi trường container cô lập (Docker, gVisor) với quy tắc kiểm soát mạng ra (egress controls) nghiêm ngặt.

7. Khung Hướng dẫn Triển khai (Actionable Playbook)

Để áp dụng thành công nền tảng Agent Skills Foundation vào công việc thực tế, đội ngũ phát triển nên tuân thủ lộ trình 4 bước sau:

1. Chuẩn hóa Định dạng Lõi: Xây dựng các skill nội bộ theo chuẩn SKILL.md, tuân thủ nghiêm ngặt quy tắc YAML frontmatter và kiểm tra tính hợp lệ bằng skills-ref hoặc skr validate.
2. Áp dụng Phân tầng Kiến thức: Giữ cho SKILL.md gọn nhẹ (<500 dòng), chuyển các bảng tra cứu chi tiết vào references/ và viết script tự động hóa vào scripts/.
3. Cưỡng chế Quy trình & Bộ nhớ: Tích hợp các khung như superpowers hoặc OpenSpec để hình thành kỷ luật TDD và Spec-driven. Sử dụng tập tin nhật ký .superpowers/sdd/ và chuẩn GOTCHAS để quản lý bộ nhớ vận hành.
4. Đồng bộ & Bảo mật Doanh nghiệp: Dùng rulesync để phân phối cấu hình cho đa agent trong đội ngũ, khóa phiên bản bằng tập tin lockfile và áp dụng ảo hóa secret để bảo vệ tài nguyên doanh nghiệp.
