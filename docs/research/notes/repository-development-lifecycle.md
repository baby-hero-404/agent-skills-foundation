# Bản Thiết Kế Kỹ Thuật: Xây Dựng Skill Điều Phối Vòng Đời Phát Triển Repository Trong Kỷ Nguyên AI-Driven SDLC

Việc xây dựng một Skill (tài sản năng lực có thể tái sử dụng cho AI Agent) nhằm chuẩn hóa quy trình phát triển kho lưu trữ mã nguồn (repository) không đơn thuần là viết một tập hợp các câu lệnh (prompt) sinh mã. Trong bối cảnh Trí tuệ Nhân tạo Tạo sinh (Generative AI) và Trí tuệ Nhân tạo Tự trị (Agentic AI) đang tái định hình toàn bộ chu kỳ phát triển phần mềm (SDLC), thách thức lớn nhất không còn nằm ở tốc độ gõ code mà nằm ở khả năng kiểm soát kiến trúc, bảo toàn ngữ cảnh, tự động hóa kiểm định và duy trì chất lượng dài hạn. Báo cáo này tổng hợp khung Repository Development Lifecycle cùng các nghiên cứu thực tiễn về AI-Driven SDLC, Context Engineering (`.mdc`, `AGENTS.md`), Multi-Agent Framework, Model Context Protocol (MCP) và Generative UI, qua đó cung cấp một bản thiết kế hoàn chỉnh để kỹ sư phần mềm và kiến trúc sư hệ thống đóng gói thành một Skill vận hành thực tế trong kho lưu trữ.

## 1. Vì Sao Cần Đóng Gói Vòng Đời Repository Thành Một Skill Trong Kỷ Nguyên AI-Driven SDLC

Sự chuyển dịch từ quy trình phát triển phần mềm truyền thống sang mô hình vận hành cùng AI đã làm thay đổi tận gốc bản chất của các nút thắt cổ chai trong dự án. Theo Khung Tái Định Hình Chu Kỳ Phát Triển Phần Mềm (AI-Driven SDLC), quy trình truyền thống vốn mang tính tuyến tính, phụ thuộc vào thao tác thủ công và thường xuyên tắc nghẽn ở khâu chuyển giao (handoff) giữa các phòng ban. Ngược lại, trong mô hình hiện đại, con người chuyển sang vai trò kiến trúc sư chiến lược và quản trị, trong khi các hệ thống AI Agent tự trị có thể đảm nhận tới 80% công việc thực thi lặp lại, giúp giảm 50–70% thời gian tạo tài liệu và ước lượng dự án.

Tuy nhiên, tốc độ sinh mã vượt trội lại tạo ra áp lực dây chuyền lên các công đoạn phía sau. Phân tích từ CircleCI chỉ ra rằng khi AI tạo ra các dòng code liên tục ở tốc độ máy, các Pull Request (PR) có thể phình to từ 200 dòng lên 2,000 dòng, khiến nút thắt cổ chai dịch chuyển mạnh mẽ từ khâu viết code sang khâu xác định yêu cầu sản phẩm (PRD), rà soát mã nguồn (code review), kiểm thử và đánh giá an ninh. Tương tự, Báo cáo DORA 2025 được Kaopiz trích dẫn khẳng định rằng việc áp dụng AI có mối liên hệ với thông lượng phát hành cao hơn nhưng đồng thời làm gia tăng sự bất ổn định (nhiều thay đổi thất bại và phải làm lại hơn), vì AI đóng vai trò như một bộ khuếch đại: nó làm mạnh thêm các đội ngũ có quy trình vững chắc và phóng đại lỗ hổng của những đội ngũ thiếu nền tảng. Về mặt an ninh, nghiên cứu năm 2026 của Veracode (được Kaopiz dẫn lại) cũng cho thấy các mô hình AI hàng đầu vẫn đưa vào lỗ hổng bảo mật trong một tỷ lệ lớn các tác vụ lập trình và mức độ an toàn của mã nguồn do AI sinh ra hầu như chưa được cải thiện so với năm trước.

Để hình dung rõ vị trí của Skill cần xây dựng, bảng dưới đây đối chiếu ba cấp độ tiến hóa của SDLC được tổng hợp từ tài liệu Kaopiz, Appsfactory và Khung Tái Định Hình AI-Driven SDLC.

| Tiêu chí So sánh | Traditional SDLC | AI-Driven SDLC | Agentic AIDLC |
| --- | --- | --- | --- |
| **Bản chất quy trình** | Tuyến tính, phân đoạn thủ công theo từng pha | Tương tác mạng lưới linh hoạt, có cổng kiểm soát | Mạng lưới đại lý AI (Agent Swarms) phối hợp song song |
| **Vai trò con người** | Thực thi trực tiếp toàn bộ tạo tác (artifact) | Xem xét, hiệu chỉnh, phê duyệt và kiểm soát rủi ro | Định hướng chiến lược, thiết kế kiến trúc, giám sát quản trị |
| **Tốc độ triển khai** | Chu kỳ tính theo tháng hoặc tuần | Chu kỳ tính theo tuần hoặc ngày | Phát hành nguyên mẫu trong vài ngày hoặc vài giờ |
| **Nút thắt cổ chai** | Lập trình thủ công và kiểm thử thủ công | Code Review, Kiểm thử và Xác định Yêu cầu | Quản trị An toàn thông tin và Quản trị Ngữ cảnh |
| **Tối ưu chi phí** | Chi phí nhân công thực thi lớn | Giảm 50–70% thời gian tạo tài liệu và ước lượng | Tối ưu hóa tối đa chi phí vận hành mã nguồn |

Từ thực tế trên, nếu một nhóm phát triển chỉ dừng lại ở mức độ AI-Assisted (từng lập trình viên dùng công cụ gợi ý code rời rạc), quy trình bàn giao không thay đổi và rủi ro nợ kỹ thuật sẽ tích tụ nhanh chóng. Đóng gói Repository Development Lifecycle thành một Skill chuẩn hóa chính là bước chuyển lên cấp độ AI-Driven SDLC và tiệm cận Agentic AIDLC: biến tri thức kỹ thuật, quy chuẩn kiến trúc và các cổng kiểm định thành ngữ cảnh thường trực để AI Agent thực thi nhất quán ngay từ ngày đầu khởi tạo dự án.

## 2. Kiến Trúc Khung Của Skill Dựa Trên 7 Giai Đoạn Vòng Đời Repository

Nền tảng của Skill được xây dựng trực tiếp từ khung Repository Development Lifecycle, với mục tiêu cốt lõi là tạo ra một kho lưu trữ mã nguồn có chất lượng cao, dễ hiểu, dễ bảo trì, dễ mở rộng, có khả năng kiểm chứng và phát triển lâu dài cùng AI Agent. Thay vì áp đặt một quy trình thác nước (waterfall) cứng nhắc, Skill phải được thiết kế như một khung tham chiếu linh hoạt, áp dụng các thực hành tương xứng với quy mô, độ phức tạp và nhu cầu thực tế của từng dự án.

### 2.1. Bản Đồ 7 Giai Đoạn Và Thứ Tự Thực Thi (63 Bước)

Toàn bộ vòng đời phát triển repository được chia thành 7 giai đoạn liên hoàn gồm 63 hạng mục cụ thể. Khi chuyển hóa thành Skill, các hạng mục này không chạy cùng lúc mà tuân theo một Thứ tự Thực thi (Execution Order) chặt chẽ từ tầm nhìn đến cải tiến liên tục:

```text
Vision → Problem → Research → Requirements → Scope → Principles → Architecture → Contracts → Repository Foundation → Engineering Foundation → AI Agent Foundation → Roadmap → MVP → Implementation → Verification → Release → Feedback → Continuous Improvement
```

Bảng phân rã dưới đây hệ thống hóa 7 giai đoạn và các năng lực tương ứng mà Skill cần điều phối ở mỗi bước.

| Giai đoạn | Các hạng mục cốt lõi (1–63) | Trọng tâm điều phối của Skill |
| --- | --- | --- |
| **Phase 1: Discovery & Definition** | 1. Vision; 2. Problem Statement; 3. Research; 4. Requirements; 5. Scope & Non-goals; 6. Principles; 7. Success Criteria | Chuyển hóa ý tưởng thô thành tài liệu tầm nhìn, phạm vi rạch ròi (In-scope/Out-of-scope) và tiêu chí thành công đo lường được. |
| **Phase 2: Architecture & Design** | 8. Domain Modeling; 9. Architecture; 10. Technology Selection; 11. Module Boundaries; 12. Data Model; 13. Contracts & Interfaces; 14. Security Design; 15. ADR | Thiết lập ranh giới module, mô hình dữ liệu, hợp đồng API, thiết kế bảo mật và ghi nhận các quyết định kiến trúc (ADR). |
| **Phase 3: Repository Foundation** | 16. Repository Structure; 17. Coding Standards; 18. Development Environment; 19. Dependency Management; 20. Configuration Management; 21. Testing Strategy; 22. Code Quality; 23. Security Scanning; 24. CI/CD; 25. Observability; 26. Documentation; 27. Versioning & Release | Khởi tạo cấu trúc thư mục chuẩn, thiết lập môi trường tái lập, công cụ lint/format/type-check, quét bảo mật và pipeline CI/CD. |
| **Phase 4: AI Agent Foundation** | 28. Agent Instructions (`AGENTS.md`); 29. Rules; 30. Skills; 31. Knowledge; 32. Memory; 33. Workflows; 34. Context Management; 35. Guardrails; 36. Evaluations | Xây dựng hạ tầng cho AI Agent hoạt động an toàn: quy tắc, bộ nhớ, quy trình, quản lý token, rào chắn quyền hạn và bộ đánh giá. |
| **Phase 5: Planning** | 37. Capability Mapping; 38. Gap Analysis; 39. Roadmap; 40. Milestones; 41. MVP; 42. Backlog; 43. Acceptance Criteria; 44. Definition of Done | Lập bản đồ năng lực, phân tích khoảng trống, xác định MVP, backlog và tiêu chí nghiệm thu (AC/DoD) trước khi viết mã. |
| **Phase 6: Implementation & Delivery** | 45. Understand; 46. Specify; 47. Plan; 48. Implement; 49. Test; 50. Review; 51. Document; 52. Merge; 53. Release; 54. Validate | Thực thi vòng lặp triển khai có kiểm soát: hiểu yêu cầu, đặc tả, lập kế hoạch, viết code theo TDD, rà soát diff, cập nhật tài liệu và phát hành. |
| **Phase 7: Continuous Improvement** | 55. Collect Feedback; 56. Evaluate; 57. Refactor; 58. Technical Debt Management; 59. Dependency Maintenance; 60. Security Audit; 61. Documentation Audit; 62. Architecture Review; 63. Continuous Improvement | Khép kín vòng phản hồi: đánh giá hiệu quả, tái cấu trúc mã, quản lý nợ kỹ thuật, kiểm toán bảo mật và tài liệu định kỳ. |

Điểm đáng chú ý trong kiến trúc này là **Phase 4 (AI Agent Foundation)** được đặt ngay sau **Phase 3 (Repository Foundation)** và trước **Phase 5 (Planning)**. Điều này phản ánh một nguyên lý quan trọng: AI Agent chỉ có thể tham gia lập kế hoạch và triển khai hiệu quả khi nền tảng kỹ thuật và cấu trúc ngữ cảnh (`AGENTS.md`, Rules, Knowledge, Guardrails) đã được thiết lập xong.

### 2.2. Hệ Thống Phân Cấp Tài Liệu Và Cấu Trúc Thư Mục Tham Chiếu

Để ngăn chặn tình trạng AI Agent tự ý suy diễn hoặc tạo ra mã nguồn mâu thuẫn với mục tiêu kinh doanh, Skill phải thực thi **Phân Cấp Tài Liệu (Documentation Hierarchy)** làm cơ chế truy xuất nguồn thông tin chính thức (Single Source of Truth):

```text
VISION → PRINCIPLES & SCOPE → REQUIREMENTS → ARCHITECTURE & ADR → SPECIFICATIONS & CONTRACTS → IMPLEMENTATION & TESTS
```

Theo khung Repository Development Lifecycle, hệ thống phân cấp này vận hành dựa trên năm quy tắc bất biến: mọi quyết định kỹ thuật phải truy ngược được về mục tiêu ban đầu; tài liệu cấp dưới bắt buộc phải phù hợp với định hướng cấp trên; tuyệt đối không sao chép kiến thức giữa nhiều tài liệu để tránh phân mảnh; khi phát hiện mâu thuẫn phải cập nhật lại nguồn có thẩm quyền; và mọi thay đổi quan trọng đều phải được ghi nhận và rà soát.

Cấu trúc thư mục tham chiếu dưới đây quy hoạch rõ nơi lưu trữ từng lớp tài liệu, tạo tác của AI Agent và mã nguồn thực thi, giúp cả kỹ sư và AI Agent định vị chính xác ngữ cảnh cần đọc.

```text
repository/
├── README.md
├── VISION.md
├── AGENTS.md
├── CONTRIBUTING.md
├── CHANGELOG.md
├── SECURITY.md
├── LICENSE
├── docs/
│   ├── product/
│   │   ├── PROBLEM.md
│   │   ├── REQUIREMENTS.md
│   │   ├── SCOPE.md
│   │   └── ROADMAP.md
│   ├── design/
│   │   ├── PRINCIPLES.md
│   │   ├── DOMAIN.md
│   │   └── ARCHITECTURE.md
│   ├── research/
│   ├── adr/
│   ├── specifications/
│   ├── guides/
│   └── runbooks/
├── agents/
│   ├── rules/
│   ├── skills/
│   ├── knowledge/
│   ├── workflows/
│   └── evals/
├── src/
├── tests/
├── scripts/
├── configs/
├── templates/
├── examples/
├── .gitignore
├── .editorconfig
├── .env.example
├── .pre-commit-config.yaml
├── .gitlab-ci.yml
└── Makefile
```

### 2.3. 17 Nguyên Tắc Kỹ Thuật Cốt Lõi Và Mô Hình Trưởng Thành

Mọi hành vi sinh mã và thiết kế của Skill phải được ràng buộc bởi **17 Nguyên Tắc Kỹ Thuật Cốt Lõi (Core Engineering Principles)** trong khung vòng đời repository: KISS (giữ đơn giản), YAGNI (không xây thứ chưa cần thiết), DRY (tránh trùng lặp logic và kiến thức), SOLID, Separation of Concerns (phân tách trách nhiệm), Single Source of Truth (một nguồn thông tin chính thức), High Cohesion, Low Coupling (giảm phụ thuộc giữa các module), Convention over Configuration (ưu tiên quy ước), Secure by Design (bảo mật ngay từ thiết kế), Testability by Design (thiết kế để dễ kiểm thử), Fail Fast (phát hiện lỗi sớm), Reproducibility (có khả năng tái lập), Extensibility (dễ mở rộng), Backward Compatibility (tương thích ngược khi cần), Progressive Disclosure (chỉ tải thông tin khi cần), Least Privilege (cấp quyền tối thiểu), và Automation First (tự động hóa công việc lặp lại khi phù hợp).

Song song đó, Skill cần nhận biết trạng thái hiện tại của dự án thông qua **Mô Hình Trưởng Thành Repository (Repository Maturity Model)** gồm 6 cấp độ, từ đó chỉ kích hoạt các quy trình và cổng kiểm định phù hợp với giai đoạn của kho lưu trữ.

| Cấp độ (Level) | Giai đoạn (Stage) | Trọng tâm của Skill |
| --- | --- | --- |
| **0** | Concept | Tầm nhìn (Vision), Bài toán (Problem) và Nghiên cứu (Research) |
| **1** | Designed | Kiến trúc (Architecture), Nguyên tắc (Principles) và Hợp đồng (Contracts) |
| **2** | Foundation | Tiêu chuẩn (Standards), Công cụ (Tooling) và Cổng kiểm định (Quality Gates) |
| **3** | Functional | Sản phẩm tối thiểu (MVP) và các năng lực cốt lõi |
| **4** | Extensible | Các phần mở rộng (Extensions) và Tích hợp (Integrations) |
| **5** | Evolvable | Quản trị (Governance), Đánh giá (Evaluation) và Cải tiến liên tục |

Sự kết hợp giữa thứ tự thực thi, phân cấp tài liệu và mô hình trưởng thành giúp Skill tránh được bẫy phổ biến nhất khi dùng AI: nhảy thẳng vào viết mã ở Level 3 khi chưa có nền tảng ở Level 0–2.

## 3. Chiến Lược Quản Trị Ngữ Cảnh Và Phân Tầng Quy Tắc (Context Engineering)

Theo tài liệu từ Variant Systems và Vibe Coding Academy, khi thiếu ngữ cảnh chuẩn xác, mô hình ngôn ngữ lớn (LLM) sẽ tạo ra giải pháp dựa trên dữ liệu trung bình của internet thay vì kiến trúc thực tế của dự án. Do đó, năng lực cốt lõi quyết định hiệu quả của Skill nằm ở **Context Engineering** — nghệ thuật cung cấp đúng thông tin, đúng thời điểm và trong giới hạn ngân sách token tối ưu.

### 3.1. Chuẩn Hóa Tệp Ngữ Cảnh Đa Công Cụ: `AGENTS.md` Và `.cursor/rules/*.mdc`

Hiện nay, các công cụ lập trình AI đều sử dụng các tệp văn bản thuần hoặc Markdown đặt trong repository để định hướng hành vi của trợ lý AI. Tài liệu từ MDViewer và Vibe Coding Academy tổng hợp sự tương đồng và khác biệt giữa các định dạng phổ biến, giúp Skill có thể thiết kế một nguồn sự thật duy nhất hoặc phối hợp đa công cụ.

| Tên tệp / Thư mục | Công cụ sử dụng | Đặc điểm và vai trò |
| --- | --- | --- |
| `AGENTS.md` | AI Agents nói chung (chuẩn mở đa công cụ) | Tệp Markdown thuần không có frontmatter, đặt ở thư mục gốc hoặc lồng trong các thư mục con để áp dụng theo phạm vi thư mục. |
| `.cursor/rules/*.mdc` | Cursor (chuẩn hiện đại) | Thay thế cho `.cursorrules` (đã deprecated từ cuối 2024, phiên bản 0.43). Hỗ trợ YAML frontmatter để kiểm soát phạm vi kích hoạt và ngân sách token. |
| `.cursorrules` | Cursor (định dạng cũ / legacy) | Một tệp phẳng duy nhất ở thư mục gốc. Vẫn được Cursor đọc nhưng không có cơ chế lọc phạm vi, gây lãng phí token ("token tax"). |
| `CLAUDE.md` | Claude Code | Tệp hướng dẫn cấp dự án dành riêng cho Claude Code. |
| `.windsurfrules` | Windsurf (Codeium) | Tệp quy tắc cấp dự án cho trình soạn thảo Windsurf. |
| `rules.md` / `.clinerules` | Cline | Tệp quy tắc điều khiển tác nhân lập trình Cline. |

Theo khuyến nghị từ Vibe Coding Academy, trong một dự án hiện đại, đội ngũ có thể giữ một tệp `AGENTS.md` tinh gọn cho ngữ cảnh xuyên suốt các công cụ AI khác nhau, đồng thời sử dụng thư mục `.cursor/rules/` chứa các tệp `.mdc` (Markdown with Configuration) để kiểm soát chi tiết thời điểm nạp quy tắc và tối ưu hóa cửa sổ ngữ cảnh.

### 3.2. Bốn Chế Độ Kích Hoạt `.mdc` Và Bài Toán "Token Tax"

Mỗi tệp `.mdc` gồm hai phần: khối YAML frontmatter (với ba trường tùy chọn `alwaysApply`, `globs`, `description`) và phần thân Markdown chứa chỉ thị kỹ thuật. Nếu dồn toàn bộ quy tắc vào chế độ luôn bật, mọi yêu cầu gửi tới AI đều phải gánh chi phí token khổng lồ — hiện tượng được cộng đồng gọi là **"Token Tax"**. Trong cửa sổ ngữ cảnh dao động từ 128K đến 200K token, một tệp quy tắc luôn bật dài 500–1,000 từ sẽ nhanh chóng làm giảm chất lượng suy luận của mô hình cho tác vụ chính. Theo tài liệu chính thức của Cursor được Vibe Coding Academy và MDViewer dẫn lại, mỗi quy tắc nên giữ dưới 500 dòng, và tổng ngữ cảnh quy tắc dự án nên nằm dưới ngưỡng khoảng 2,000 tokens.

Để tuân thủ nguyên tắc **Progressive Disclosure** (chỉ tải thông tin khi cần) trong vòng đời repository, Skill cần phân bổ các quy tắc vào 4 chế độ kích hoạt sau:

| Chế độ kích hoạt (Activation Mode) | Cấu hình Frontmatter | Mục đích sử dụng | Giới hạn độ dài khuyến nghị |
| --- | --- | --- | --- |
| **Always Apply (Luôn luôn)** | `alwaysApply: true` | Ngữ cảnh nền tảng của dự án, stack công nghệ, quy chuẩn chung toàn cục | Dưới 200 từ (< 500 tokens) |
| **Auto Attached (Theo Globs)** | `globs: src/api/**/*.ts` (`alwaysApply: false`) | Quy tắc theo mảng file cụ thể: API routes, UI components, DB schema, tests | 200 – 500 từ |
| **Agent Requested (Tác nhân tự chọn)** | `description: "..."` (không có `globs`, `alwaysApply: false`) | Quy trình hoặc công cụ cắt ngang nhiều loại file (Stripe, OAuth, Git commits) | 500 – 800 từ |
| **Manual (Thủ công)** | Không khai báo cả 3 trường trên | Tài liệu tham khảo ít dùng, hướng dẫn refactor lớn, gọi qua `@rule-name` | Không giới hạn khắt khe |

Khi cấu hình và gỡ lỗi quy tắc trong thực tế, Vibe Coding Academy lưu ý hai điểm kỹ thuật quan trọng: thứ nhất, trường `globs` theo tài liệu chính thức dùng định dạng chuỗi phân tách bằng dấu phẩy (ví dụ: `globs: src/**/*.tsx, docs/**/*.md`) thay vì mảng YAML, và cú pháp glob rất chặt chẽ (`src/**/*.tsx` khớp đệ quy các thư mục con, trong khi `src/*.tsx` chỉ khớp tệp nằm trực tiếp trong `src/`); thứ hai, cần kiểm tra chéo để tránh xung đột chỉ thị giữa hai tệp quy tắc (chẳng hạn một tệp yêu cầu default export còn tệp khác cấm default export). Với các dự án lớn, thư mục `.cursor/rules/` nên được chia thành các thư mục con như `core/`, `frontend/`, `backend/`, `tools/` và `workflow/` (Cursor tự động đọc đệ quy toàn bộ các tệp `.mdc`) và phải được commit lên Git để cả đội ngũ dùng chung một hành vi AI nhất quán. Ngoài ra, bất kỳ quy tắc nào phải giải thích lại cho AI tới ba lần đều là tín hiệu cần được chuyển hóa thành một tệp `.mdc`.

### 3.3. Lọc Nhiễu Và Bảo Vệ Bí Mật Với `.cursorignore`

Quản trị ngữ cảnh không chỉ là nạp đúng thông tin mà còn là chủ động loại bỏ thông tin thừa và nhạy cảm. Cả MDViewer và Variant Systems đều nhấn mạnh tuyệt đối không đưa secrets, API keys, mật khẩu hay thông tin cá nhân (PII) vào tệp quy tắc vì tệp này được lưu trong Git. Thay vào đó, hãy thiết lập tệp `.cursorignore` ngay ở thư mục gốc để loại trừ:

- **Tệp môi trường và cấu hình nhạy cảm:** `.env`, `.env.local`, các cấu hình xác thực và bảo mật.
- **Tệp di trú dữ liệu và hạ tầng:** Database migration files, Terraform, Kubernetes manifests.
- **Tệp khóa và đầu ra biên dịch:** `package-lock.json`, `pnpm-lock.yaml`, các thư mục build output.

Việc giữ tỷ lệ tín hiệu trên nhiễu (signal-to-noise ratio) ở mức cao giúp mô hình tập trung vào mã nghiệp vụ thực sự và giảm thiểu sai sót khi sinh mã. Một khi lớp ngữ cảnh tĩnh đã sạch và được phân tầng hợp lý, bước tiếp theo là thiết kế cơ chế điều phối tác nhân động, bộ nhớ và giao thức kết nối công cụ cho Skill.

## 4. Thiết Kế Hệ Thống Multi-Agent, Bộ Nhớ Và Giao Thức MCP Cho Skill

Khi quy mô dự án vượt ra ngoài một vài tệp đơn lẻ, việc dồn toàn bộ trách nhiệm cho một trợ lý AI duy nhất dễ dẫn đến quá tải ngữ cảnh và mất nhất quán. Các nghiên cứu từ Infosys TechCompass (SDLC Agent Framework), Kaopiz (KARI Framework) và Snyk Learn cung cấp mô hình tham chiếu vững chắc để thiết kế cơ chế điều phối đa tác nhân (Multi-Agent), bộ nhớ và kết nối công cụ cho Skill.

### 4.1. Kiến Trúc Phân Vai Multi-Agent Và LLM Hub

Trong SDLC Agent Framework của Infosys, vòng đời phát triển phần mềm được phân tách cho các Agent chuyên biệt, phối hợp thông qua một tác nhân điều phối trung tâm và kết nối với **LLM Hub** (cho phép chọn mô hình phù hợp cho từng tác vụ như GPT-4 cho suy luận/kiến trúc phức tạp, GPT-4o hoặc Anthropic Claude cho tác vụ đa phương thức và thiết kế UI, hoặc các Small Language Models tinh chỉnh riêng cho tác vụ đặc thù):

- **Planner Agent (Tác nhân Lập kế hoạch/Giám sát):** Quản lý luồng công việc tổng thể, theo dõi trạng thái và phụ thuộc, chọn Agent phù hợp theo hai kịch bản chuẩn (tạo ứng dụng mới hoặc chỉnh sửa ứng dụng hiện có).
- **Product Manager Agent:** Gồm hai sub-agent là Requirements Agent (tạo tài liệu yêu cầu chuẩn hóa) và User Story Agent (chuyển đổi yêu cầu thành User Stories và đẩy lên Jira hoặc Azure DevOps qua API).
- **Design Agent:** Phác thảo kiến trúc hệ thống, mô hình dữ liệu, giao diện, API, bảo mật và sinh sơ đồ (UML, Mermaid).
- **Code Generator Agent:** Chia nhỏ thành các sub-agent theo từng ngôn ngữ/tầng (ví dụ Python, HTML, CSS, JavaScript) kèm một agent liên kết mã nguồn.
- **Analyzer Agent:** Phân tích codebase hiện có và đánh giá UX để xác định chính xác vùng cần sửa đổi.
- **Validation & DevOps Agent:** Tự động sinh kịch bản kiểm thử, đưa mã lên GitHub, triển khai và hỗ trợ gỡ lỗi.

Ở góc độ triển khai doanh nghiệp có kiểm soát chặt chẽ, mô hình **KARI** của Kaopiz (trình diễn tại Tokyo vào tháng 11/2026) vận hành với 5 Agent dùng chung một nguồn dữ liệu dự án (`KARI Writer`, `KARI Engineer`, `KARI Inspector`, `KARI Manager`, `KARI Assistant`) nhưng bắt buộc phải có **Human Review Gate** ở mỗi pha và ghi log toàn bộ hành động để phục vụ kiểm toán. Hệ thống này được bảo vệ bởi sáu lớp an ninh (bao gồm VPN nội bộ, đăng nhập một lần SSO, xác thực hai yếu tố 2FA, tách biệt dữ liệu theo từng dự án và khả năng chuyển đổi mô hình AI mà không làm thay đổi quy trình), giúp giảm 30–50% nỗ lực từ khâu yêu cầu đến thiết kế và tới 60% nỗ lực thiết kế kịch bản kiểm thử.

### 4.2. Cơ Chế Bộ Nhớ (Memory) Và Tự Phản Chiếu (Reflection)

Để khắc phục tình trạng mỗi phiên chat bắt đầu từ con số không, Skill cần tích hợp hai tầng bộ nhớ như thiết kế của Infosys:

1. **Short-Term Memory (STM):** Lưu trữ trong bộ nhớ tạm (in-memory) để duy trì trạng thái của các Agent và ngữ cảnh hội thoại trong phiên làm việc hiện tại.
2. **Long-Term Memory (LTM):** Lưu trữ bền vững (trên hệ thống tệp, cơ sở dữ liệu hoặc object storage) các đầu ra của từng giai đoạn — thông tin ứng dụng, tài liệu yêu cầu, thiết kế, test cases, mã nguồn và lịch sử rà soát.

Trên nền tảng bộ nhớ đó, cơ chế **Reflection** (hoặc **Reflexion** theo thuật ngữ của Snyk Learn) cho phép Agent tự đánh giá hiệu suất trước khi xuất kết quả cho con người, thông qua ba kỹ thuật: dùng Self-reflection prompts để Agent tự rà soát đầu ra; chuyển đầu ra cho Reviewer Agent đánh giá chéo; và truy xuất Memory integration để tránh lặp lại các lỗi đã từng mắc trong quá khứ.

### 4.3. Giao Thức Kết Nối Ngữ Cảnh Trực Tiếp (MCP) Và Nguyên Tắc "Secure at Inception"

Theo Snyk Learn và CircleCI, điểm yếu chí mạng của việc nhắc AI viết code an toàn bằng prompt thủ công là gánh nặng nhận thức cao và AI dễ quay về mặc định thiếu an toàn nếu lập trình viên quên nhắc. **Model Context Protocol (MCP)** giải quyết triệt để vấn đề này bằng cách đóng vai trò tiêu chuẩn mở, kết nối trực tiếp AI với các công cụ bên ngoài (như trình quét bảo mật Snyk, Jira, GitHub, hay log của pipeline CI/CD).

Khi kết hợp Global Rules (Directives) với MCP, quy trình sinh mã chuyển từ phản ứng bị động sang **Secure at Inception** (an toàn ngay từ lúc khởi tạo):

1. Lập trình viên đưa ra yêu cầu tính năng (ví dụ: tạo form đăng nhập).
2. Trước khi hiển thị mã cho người dùng, AI Agent tự động gọi công cụ quét qua cầu nối MCP (chẳng hạn `snyk_code_scan` cho mã nguồn mới sinh).
3. Nếu trình quét xác định (deterministic) phát hiện lỗ hổng như thiếu CSRF token hoặc truy vấn SQL chưa tham số hóa, nó trả về lỗi có cấu trúc. AI Agent thực hiện vòng lặp tự sửa và quét lại cho đến khi không còn lỗi mới, rồi mới bàn giao mã cho lập trình viên.

Tuy nhiên, Snyk Learn cảnh báo hai rủi ro lớn khi thiết kế MCP trong Skill: thứ nhất, không bao giờ cấp quyền quá mức cho MCP server (như quyền ghi trực tiếp vào cơ sở dữ liệu production); thứ hai, không được để sự tự động hóa khiến lập trình viên ngừng đọc code, vì cổng kiểm định cuối cùng (source of truth) vẫn phải là các bước kiểm tra tất định (deterministic gates) không dùng AI trong pipeline CI/CD.

## 5. Quy Trình Thực Thi Đầu-Cuối Của Skill: Từ Ý Tưởng Ban Đầu Đến CI/CD Tự Điều Chỉnh

Để hiện thực hóa Phase 1 đến Phase 6 của Repository Development Lifecycle, Skill cần vận hành theo quy trình 6 giai đoạn khép kín được chuẩn hóa trong Khung Tái Định Hình AI-Driven SDLC, kết hợp chặt chẽ với các nguyên tắc kiểm soát mã nguồn production.

### Giai đoạn 1: Khởi Tạo Yêu Cầu Sản Phẩm AI-Ready (PRD Generation)

Mọi dự án bắt đầu từ thông tin thô (biên bản họp, phản hồi người dùng, mục tiêu kinh doanh). Thay vì để AI tự suy diễn phạm vi, Skill sử dụng khung **RCIC** (Role, Context, Instructions, Criteria) kết hợp thẻ XML để ép AI đóng vai trò Giám đốc Sản phẩm và Kiến trúc sư Trưởng, tạo ra tài liệu PRD bắt buộc phải tách rõ hạng mục trong phạm vi (In-scope), hạng mục loại trừ (Explicit Out-of-scope) và các rào cản kỹ thuật (AI Coding Guardrails). Dưới đây là mẫu System Prompt chuẩn được trích từ tài liệu nguồn để nhúng trực tiếp vào bước khởi tạo của Skill:

```xml
<system_prompt>
  <role>
    Bạn là một Giám đốc Sản phẩm (VP of Product) và Kiến trúc sư Phần mềm Trưởng giàu kinh nghiệm. Nhiệm vụ của bạn là chuyển đổi các ý tưởng sơ khai thành tài liệu Yêu cầu Sản phẩm (PRD) chi tiết, chặt chẽ và sẵn sàng cho việc lập trình.
  </role>

  <context>
    Dự án chuẩn bị khởi tạo cần tài liệu chi tiết để làm đầu vào cho các công cụ lập trình AI (Cursor, v0.dev) và làm căn cứ để các kỹ sư đánh giá.
  </context>

  <instructions>
    Khi nhận được mô tả ý tưởng dự án, bạn phải tạo tài liệu PRD gồm các phần sau:
    1. Executive Summary & Problem Statement: Vấn đề cốt lõi, lý do tại sao cần làm lúc này.
    2. Target User Personas & User Journeys: Đối tượng sử dụng chính và luồng hành vi.
    3. Technical Stack Alignment: Đề xuất công nghệ phù hợp (Frontend, Backend, DB).
    4. Functional Requirements (In-Scope): Danh sách tính năng chi tiết dạng User Story (As a... I want to... So that...).
    5. Non-Functional Requirements & Constraints: Hiệu năng, bảo mật, khả năng mở rộng.
    6. Explicit Out-of-Scope: Những hạng mục tuyệt đối KHÔNG làm trong giai đoạn này để tránh phình phạm vi dự án.
    7. AI Coding Guardrails: Các quy tắc kiến trúc bắt buộc để AI Coding Tool tuân theo.
  </instructions>

  <criteria>
    - Ngôn ngữ: Tiếng Việt chuyên ngành IT kỹ thuật.
    - Tuyệt đối không đưa ra các câu trả lời chung chung như "viết code sạch". Hãy đưa ra các ràng buộc cụ thể như "Sử dụng Zod để validate input", "Không dùng ORM tùy biến, ưu tiên Prisma".
  </criteria>
</system_prompt>
```

### Giai đoạn 2: Tạo Nguyên Mẫu Giao Diện Nhanh (Generative UI Prototyping)

Sau khi PRD được con người phê duyệt, Skill điều phối việc tạo nguyên mẫu giao diện tương tác thật bằng các công cụ Generative UI để rút ngắn thời gian từ nhiều tuần xuống còn vài giờ. Việc lựa chọn công cụ phải dựa trên mục tiêu kiến trúc của kho lưu trữ, được đối chiếu qua bảng tổng hợp từ các tài liệu Lovable, Capacity.so, NextFuture và UI Bakery.

| Công cụ | Hệ sinh thái & Runtime | Thế mạnh cốt lõi & Đồng bộ mã nguồn | Trường hợp sử dụng tối ưu |
| --- | --- | --- | --- |
| **v0.dev (v0.app)** | React, Next.js, Tailwind CSS, shadcn/ui; 128K context | Mã component sạch chuẩn production, quét bảo mật tự động, Design Mode, Figma import, tích hợp `npx v0 add [id]` | Xây dựng Design System, UI chi tiết cho đội ngũ kỹ sư Next.js |
| **Bolt.new** | Đa framework (React, Vue, Svelte, Node.js, Prisma, Postgres/MongoDB); WebContainer | Chạy môi trường Node.js full-stack ngay trong trình duyệt, có Bolt Cloud, `bolt pull` | Demo nhanh và xây dựng MVP full-stack trong vài phút |
| **Lovable** | React, Tailwind, Supabase, Auth0, Stripe; Sandboxed Preview | Ba chế độ (Build, Plan, Chat) + preview toolbar, animation mượt (Framer Motion), đồng bộ GitHub hai chiều | Founder hoặc sản phẩm cần nguyên mẫu full-stack thẩm mỹ cao, không bị lock-in |

Ngoài ba công cụ trên, hệ sinh thái 2026 còn ghi nhận hai lựa chọn chuyên biệt được Lovable và UI Bakery phân tích: **Replit** (với Agent 3 hỗ trợ hơn 50 ngôn ngữ trong môi trường IDE đám mây dạng "hộp kính" cho phép người xây dựng xem và học từng dòng mã) và **UI Bakery** (kết hợp low-code trực quan với trình tạo AI và các trình kết nối SQL, REST, GraphQL phục vụ công cụ nội bộ doanh nghiệp). Khi tích hợp bước tạo nguyên mẫu vào Skill, cần đặt ra 5 cảnh báo bắt buộc dựa trên phân tích của NextFuture: không tin mù quáng vào khả năng truy cập (accessibility/ARIA) do AI sinh ra; tránh Prompt Bloat (nhồi 50 tính năng vào một prompt mà phải chia nhỏ theo chu trình Header → Sidebar → Content → Logic); tránh Dependency Hell bằng cách chỉ định rõ thư viện được phép dùng ngay từ đầu; kiểm soát hiệu năng để không lạm dụng `'use client'`; và luôn đồng bộ mã nguồn về GitHub sớm để giữ điểm khôi phục.

### Giai đoạn 3: Thiết Kế Kiến Trúc Kỹ Thuật Và Hợp Đồng API (Tech Design & API Mapping)

Dựa trên PRD và luồng giao diện đã chốt, Skill yêu cầu AI phân tích luồng dữ liệu để sinh ra các tài liệu thiết kế kỹ thuật (tương ứng Phase 2 của vòng đời repository): sơ đồ thực thể quan hệ (ERD), định nghĩa lược đồ cơ sở dữ liệu (như Prisma hoặc Drizzle Schema) và đặc tả hợp đồng API (OpenAPI/Swagger) gồm đầy đủ cấu trúc request/response. Kiến trúc sư con người sẽ kiểm tra thiết kế này trước các ràng buộc về ngân sách, tuân thủ pháp lý và hệ thống hiện hữu — những yếu tố mà AI không thể tự biết — rồi ghi lại các quyết định quan trọng vào thư mục `docs/adr/`.

### Giai đoạn 4: Thiết Lập Môi Trường Phát Triển Và Cấu Hình Ngữ Cảnh AI

Trước khi viết dòng mã nghiệp vụ đầu tiên, Skill khởi tạo cấu trúc thư mục chuẩn, thiết lập `.cursorignore` và nạp bộ quy tắc `.cursor/rules/*.mdc`. Tài liệu Khung Tái Định Hình AI-Driven SDLC cung cấp một mẫu tệp `.cursor/rules/core-architecture.mdc` làm nền tảng định hướng lập trình cho toàn dự án:

```markdown
---
description: Quy tắc kiến trúc cốt lõi và tiêu chuẩn lập trình cho toàn bộ dự án
globs: **/*.ts, **/*.tsx
alwaysApply: true
---

### Quy Tắc Kiến Trúc & Lập Trình Bắt Buộc (Project Core Directives)

#### 1. Nguyên Tắc Cơ Bản
- CHỈ sử dụng Functional Programming. Tuyệt đối BỊ CẤM sử dụng Class components hoặc OOP kế thừa phức tạp trừ khi có yêu cầu framework.
- Ưu tiên tính đơn giản và modular hóa. Mỗi tệp tin không vượt quá 200 dòng code.
- Xử lý lỗi sớm (Guard Clauses) ở đầu hàm. Đặt luồng xử lý thành công (Happy Path) ở cuối hàm để tăng khả năng đọc code.

#### 2. Tiêu Chuẩn TypeScript & An Toàn Kiểu Dữ Liệu
- Bật cấu hình Strict Mode trong TypeScript. Không bao giờ sử dụng kiểu `any`.
- Ưu tiên sử dụng `interface` thay vì `type` cho việc định nghĩa cấu trúc đối tượng public.
- Tránh sử dụng `Enum`; hãy sử dụng `const` object hoặc Union types.

#### 3. Quy Chuẩn Đặt Tên & Cấu Trúc Thư Mục
- Thư mục và tệp tin: Sử dụng kiểu `kebab-case` (ví dụ: `components/auth-wizard/login-form.tsx`).
- Biến boolean: Bắt buộc kèm tiền tố `is`, `has`, `should` (ví dụ: `isLoading`, `hasPermission`).
- Component: Sử dụng Named Export, không dùng Default Export.

#### 4. Xử Lý Lỗi & An Ninh Mã Nguồn
- Mọi dữ liệu đầu vào từ client BẮT BUỘC phải được validate qua thư viện Zod trước khi xử lý logic.
- Không hardcode bí mật (API key, password) trong code; luôn đọc từ `process.env`.
- Bắt buộc kiểm tra quyền truy cập (Authorization check) tại lớp API Route trước khi truy vấn Cơ sở dữ liệu.
```

> **Lưu ý kỹ thuật khi triển khai:** giữ các phần `alwaysApply: true` dưới 200 từ hoặc tách các quy tắc chi tiết của từng ngôn ngữ/tầng sang các tệp gắn `globs` riêng để tránh "token tax".

### Giai đoạn 5: Lập Trình Thực Thi Với TDD Và 8 Quy Tắc Production

Ở giai đoạn viết mã, Skill áp dụng triệt để **8 Quy tắc Production Code** của Variant Systems nhằm giữ tốc độ cao mà không tạo ra nợ kỹ thuật:

1. **Thiết lập quy tắc trước khi code:** Luôn có `.cursor/rules/` (hoặc `.cursorrules`) trước khi sinh mã.
2. **Thao tác từng tệp một (One file at a time):** Hạn chế sửa hàng loạt nhiều tệp cùng lúc vì AI dễ cập nhật thiếu nơi gọi hàm (caller) hoặc làm gãy interface của component cha.
3. **Dùng Chat để chẩn đoán, không dùng để sửa trực tiếp:** Dùng AI giải thích nguyên nhân lỗi hoặc stack trace, sau đó con người tự sửa hoặc dùng lệnh hẹp (`Cmd+K`) với chỉ dẫn chính xác.
4. **Duy trì `.cursorignore`:** Giữ sạch cửa sổ ngữ cảnh.
5. **Viết test trước khi yêu cầu AI lập trình (TDD):** Định nghĩa rõ đầu vào, đầu ra và trường hợp biên từ yêu cầu (không sinh test từ code đã viết để tránh trường hợp test chỉ xác nhận lại đúng cái lỗi có sẵn như Kaopiz cảnh báo), sau đó giao cho AI Agent viết mã cho đến khi toàn bộ bài test vượt qua.
6. **Rà soát diff, không chỉ nhìn kết quả chạy:** Tiêu chuẩn "chạy được" là chưa đủ; kỹ sư phải đọc từng dòng thay đổi và không bao giờ merge đoạn mã mình không thể giải thích.
7. **Commit nhỏ và thường xuyên:** Tạo các điểm khôi phục (rollback points) sạch sẽ với Conventional Commits sau mỗi thay đổi thành công.
8. **Phân tách 80/20 — Biết rõ phần nào phải tự code thủ công:** Để AI xử lý 80% logic ứng dụng tiêu chuẩn, nhưng con người bắt buộc phải tự viết và kiểm soát 20% đường dẫn trọng yếu: Xác thực & phân quyền (Authentication/Authorization), Xử lý thanh toán (webhooks, idempotency, hoàn tiền), Di trú dữ liệu (Data migrations), và Logic bảo mật (input sanitization, CSRF, rate limiting).

### Giai đoạn 6: Kiểm Thử Tự Động Và Pipeline CI/CD Tự Điều Chỉnh

Ở bước cuối cùng, AI QA Agent và các công cụ phân tích tĩnh được nhúng vào pipeline CI/CD. Theo CircleCI và Khung Tái Định Hình AI-Driven SDLC, hạ tầng kiểm định phải nén thời gian phản hồi xuống tốc độ máy (mục tiêu dưới 15 phút) để theo kịp tốc độ sinh mã. Khi build hoặc test thất bại, hệ thống AI Ops phân tích log sự cố, đối chiếu với dữ liệu vận hành thực tế và tạo một Self-healing Pull Request để kỹ sư xác nhận, đồng thời đưa các mẫu lỗi (flaky tests, lỗi cấu hình) quay ngược về ngữ cảnh của AI thông qua MCP để AI không lặp lại sai lầm đó. Tuy nhiên, để vòng lặp tự động này không tạo ra rủi ro dây chuyền, mọi bước chuyển pha đều phải đi qua hệ thống cổng kiểm định và rào chắn chống anti-patterns.

## 6. Hệ Thống Cổng Kiểm Định (Quality Gates), Công Cụ Và Phòng Tránh Anti-Patterns

Một Skill mạnh mẽ không chỉ hướng dẫn AI cách làm đúng mà còn phải thiết lập cơ chế ngăn làm sai. Khung Repository Development Lifecycle kết hợp với các bài học từ Variant Systems và Kaopiz tạo thành hệ thống phòng thủ nhiều lớp cho kho lưu trữ.

### 6.1. Năm Cổng Kiểm Định Chất Lượng Và Bộ Công Cụ Khuyến Nghị

Skill cần cài đặt **5 Cổng Kiểm Định (Quality Gates)** làm điều kiện tiên quyết trước khi chuyển pha:

1. **Definition Gate:** Vision và Problem Statement rõ ràng; Requirements và Scope được xác định rạch ròi; có tiêu chí đánh giá thành công (Success Criteria).
2. **Design Gate:** Kiến trúc phù hợp với Vision; Module boundaries rõ ràng; Contracts được xác định khi cần; quyết định quan trọng đều có ADR.
3. **Engineering Gate:** Môi trường có thể tái lập; build, lint và test hoạt động trơn tru; CI/CD hoạt động; security scanning chạy tự động; tuyệt đối không chứa credentials trong repository.
4. **AI Agent Gate:** Agent hiểu mục tiêu repository; tìm được nguồn thông tin chính thức theo phân cấp tài liệu; tuân thủ rules và constraints; có khả năng tự kiểm chứng kết quả (qua TDD và MCP); sử dụng ngữ cảnh hiệu quả (không vượt ngân sách token).
5. **Delivery Gate:** Đáp ứng Acceptance Criteria; toàn bộ tests pass; code review hoàn thành (có kỹ sư chịu trách nhiệm cuối cùng cho mỗi merge); tài liệu được cập nhật đồng bộ; đáp ứng Definition of Done.

Để tự động hóa tối đa các cổng kiểm định trên, Skill nên cấu hình bộ công cụ tiêu chuẩn được khuyến nghị trong khung vòng đời repository:

| Danh mục | Công cụ khuyến nghị | Vai trò trong Skill |
| --- | --- | --- |
| **Quản lý phiên bản & Quy ước** | Git, Conventional Commits, Semantic Versioning, EditorConfig | Duy trì lịch sử commit nhỏ để rollback, chuẩn hóa định dạng và phát hành phiên bản |
| **Tự động hóa tác vụ & Hooks** | Makefile / Just, pre-commit / Lefthook | Đóng gói các lệnh kiểm tra cục bộ chạy trước khi commit/push |
| **Bảo mật & Phụ thuộc** | Gitleaks (quét secrets), Semgrep (phân tích tĩnh), Trivy (quét lỗ hổng), Renovate (cập nhật dependencies) | Hiện thực hóa "Secure by Design" và cổng kiểm định tất định |
| **CI/CD** | GitLab CI / GitHub Actions | Chạy kiểm định tự động ở mọi PR/merge |

### 6.2. Kiểm Tra Mức Độ Sẵn Sàng (AI-SDLC Readiness Check)

Trước khi kích hoạt toàn bộ khả năng tự trị của Skill trên một dự án hiện có, kỹ sư nên chạy bài kiểm tra 5 phút gồm 6 câu hỏi từ Kaopiz. Nếu có từ 3 câu trả lời trở lên rơi vào trạng thái "Chưa sẵn sàng", cần củng cố nền tảng quy trình trước khi mở rộng quy mô dùng AI:

| Câu hỏi đánh giá | Sẵn sàng nếu... | Chưa sẵn sàng nếu... |
| --- | --- | --- |
| **Bạn có tin tưởng bộ test suite?** | Tests bắt được hầu hết lỗi hồi quy trước khi phát hành | Lỗi phần lớn do người dùng phát hiện |
| **Pipeline CI nhanh mức nào?** | Phần lớn bản build hoàn tất dưới 15 phút | Build mất hàng giờ hoặc lỗi ngẫu nhiên |
| **Ai là người review code?** | Người review có thời gian dành riêng cho việc này | Pull requests phải chờ nhiều ngày để được duyệt |
| **Đã có chính sách dùng AI chưa?** | Được viết thành văn bản, chia sẻ và tuân thủ | Mỗi lập trình viên tự chọn công cụ riêng lẻ |
| **Quét bảo mật có tự động không?** | Kiểm tra chạy tự động ở mọi lần merge | Chỉ quét trước các đợt phát hành lớn |
| **Tri thức kỹ thuật có được văn bản hóa?** | Tiêu chuẩn và ghi chú kiến trúc luôn được cập nhật | Tri thức cốt lõi chỉ nằm trong đầu một vài người |

### 6.3. Nhận Diện Anti-Patterns, Bẫy Thực Thi AI Và 11 Quy Tắc Vàng

Trong quá trình vận hành, Skill phải được lập trình các chỉ thị cấm để ngăn chặn **12 Anti-patterns** của vòng đời repository: Code-first Development, Technology-first Development, Overengineering, Premature Optimization, Premature Abstraction, Documentation Duplication, Uncontrolled Dependencies, Uncontrolled Agent Autonomy, Big-bang Implementation, Missing Quality Gates, Tool Overload, và Missing Feedback Loop.

Đặc biệt, Variant Systems chỉ ra 4 trạng thái thất bại đặc trưng khi sử dụng AI Agent thiếu kỷ luật mà Skill phải chủ động phát hiện và ngắt mạch:

- **Fix Loops (Vòng lặp sửa lỗi):** AI tạo ra lỗi, lập trình viên bảo AI sửa, AI tạo ra lỗi mới. Sau vài vòng lặp, một tệp 50 dòng có thể phình to thành 300 dòng đầy các đoạn kiểm tra vá víu mà không ai hiểu mục đích ban đầu. Khi phát hiện dấu hiệu này, Skill phải dừng lại và chuyển sang bước chẩn đoán bằng Chat hoặc quay về commit gần nhất.
- **Dead Code (Mã chết):** AI tạo hàm mới nhưng không xóa hàm cũ, gây nhiễu cho chính AI trong các phiên làm việc sau.
- **Duplicated Logic (Trùng lặp logic):** Thiếu quy tắc kiến trúc khiến AI tự viết lại các hàm tiện ích đã tồn tại trong repo.
- **Security Vulnerabilities (Lỗ hổng bảo mật):** AI bỏ qua middleware phân quyền hoặc dùng thuật toán băm yếu khi tạo route mới.

Để giữ vững kỷ luật này, mọi quy tắc trong Skill đều phải quy chiếu về **11 Quy Tắc Vàng (Golden Rules)**: hiểu trước khi thiết kế; thiết kế trước khi triển khai; kiểm chứng giả định sớm; định nghĩa hợp đồng trước khi tích hợp; tự động hóa công việc lặp lại khi có giá trị; kiểm thử trước khi phát hành; đo lường trước khi tối ưu; đơn giản hóa trước khi trừu tượng hóa; ghi lại lý do (`why`) chứ không chỉ cái gì (`what`); xây dựng cho nhu cầu thực tế chứ không phải yêu cầu giả định; và con người làm chủ tầm nhìn, AI Agent hỗ trợ thực thi.

## 7. Hướng Dẫn Đóng Gói Và Đánh Giá Skill Trong Kho Lưu Trữ

Để biến toàn bộ bản thiết kế trên thành một Skill có thể cài đặt và tái sử dụng ngay trong kho lưu trữ (tương ứng Phase 4 — AI Agent Foundation), đội ngũ kỹ thuật cần tổ chức cấu trúc Skill theo bốn lớp liên kết chặt chẽ dưới đây.

### 7.1. Cấu Trúc Đóng Gói Gợi Ý Trong Thư Mục `agents/`

Thay vì viết một tệp hướng dẫn khổng lồ duy nhất, Skill nên được tách module hóa vào cấu trúc thư mục `agents/` và `.cursor/rules/` của repository (các tên tệp dưới đây là gợi ý tổ chức minh họa theo từng mối quan tâm):

1. **Lớp Định Hướng Toàn Cục (`AGENTS.md`):** Chứa tuyên ngôn ngắn gọn về mục tiêu repository, thứ tự phân cấp tài liệu (`VISION → ... → TESTS`), vị trí các thư mục chính (`docs/`, `agents/`, `src/`, `tests/`) và nguyên tắc con người phê duyệt tại các cổng kiểm định. Giữ tệp này cực kỳ cô đọng để tương thích đa công cụ.
2. **Lớp Quy Tắc Phạm Vi (`.cursor/rules/` và `agents/rules/`):**
   - **Nhóm quy tắc nền tảng (`alwaysApply: true`, dưới 200 từ):** Stack công nghệ, nguyên tắc KISS/YAGNI/DRY, giới hạn 200 dòng/tệp, quy tắc đặt tên.
   - **Nhóm quy tắc điều phối cổng kiểm định (`description` — Agent Requested):** Định nghĩa 5 Quality Gates và quy tắc không cho phép chuyển từ Design sang Implementation nếu thiếu PRD/Contract/ADR.
   - **Nhóm quy tắc thực thi (`globs: src/**/*, tests/**/*`):** Ép buộc viết test từ yêu cầu trước khi sinh mã nghiệp vụ, thao tác từng tệp, và đánh dấu vùng cấm AI tự ý sửa (auth, payment, migration).
   - **Nhóm quy tắc bảo mật qua MCP (`globs: app/api/**/*, lib/**/*`):** Kích hoạt quy trình quét qua MCP (`snyk_code_scan` hoặc Semgrep/Gitleaks) trước khi bàn giao mã.
3. **Lớp Năng Lực & Quy Trình (`agents/skills/` và `agents/workflows/`):** Đóng gói các tệp hướng dẫn từng bước cho từng tác vụ lớn, áp dụng nguyên lý Progressive Disclosure (chỉ nạp khi kích hoạt tác vụ tương ứng) — ví dụ các quy trình sinh PRD theo khung RCIC XML để xuất `docs/product/REQUIREMENTS.md` và `SCOPE.md`, quy trình sinh ERD/OpenAPI/ADR trong `docs/adr/`, và quy trình khởi tạo tự động `.cursorignore`, `.editorconfig`, `.pre-commit-config.yaml`, `Makefile` cùng pipeline CI/CD.
4. **Lớp Tri Thức Kiểm Chứng (`agents/knowledge/` và `agents/memory/`):** Lưu trữ các quyết định đã chốt, bảng chuẩn công nghệ được phép dùng và nhật ký lỗi/bài học rút ra từ các lần review trước để làm bộ nhớ dài hạn (LTM) cho Agent.

### 7.2. Thiết Lập Bộ Đánh Giá Skill (`agents/evals/`)

Một Skill chưa có bộ đánh giá (Evaluations — mục 36 trong Phase 4) sẽ nhanh chóng bị trôi dạt chất lượng khi mô hình AI hoặc codebase thay đổi. Dựa trên các chỉ số đo lường hiệu quả từ Kaopiz và CircleCI, tệp đánh giá Skill trong `agents/evals/` cần kiểm tra định kỳ bốn nhóm tiêu chí:

- **Tính tuân thủ ngữ cảnh và ngân sách token:** Tổng lượng token nạp ở chế độ `alwaysApply` có giữ được dưới ngưỡng 500 tokens hay không; các tệp `.mdc` gắn `globs` có kích hoạt đúng khi chạm vào thư mục mục tiêu hay không.
- **Tính toàn vẹn của tạo tác (Artifact Completeness):** Khi chạy quy trình khởi tạo dự án mới, Skill có tạo đủ các thành phần bắt buộc (PRD có Explicit Out-of-scope, ADR, `.cursorignore`, test case trước code) trước khi sinh mã tính năng hay không.
- **Chất lượng kiểm định tất định (Deterministic Pass Rate):** Tỷ lệ mã do AI sinh ra vượt qua ngay các cổng kiểm tra tĩnh (TypeScript strict, lint, Semgrep, Gitleaks, unit tests) mà không rơi vào Fix Loops.
- **Chỉ số giao hàng thực tế (Delivery Outcomes):** Theo khuyến nghị của Kaopiz, không đo lường bằng số dòng code sinh ra mà theo dõi 4 chỉ số thực tế của đội ngũ: thời gian đưa một thay đổi lên production, tần suất triển khai, tỷ lệ phát hành gây lỗi và thời gian khôi phục sự cố.

### 7.3. Khuyến Nghị Triển Khai Theo Lộ Trình

Để đưa Skill vào vận hành an toàn mà không gây quá tải công cụ (Tool Overload), nhóm kỹ thuật nên triển khai theo ba bước tuần tự: bắt đầu bằng việc hoàn thiện `AGENTS.md`, `.cursorignore` và một tệp `alwaysApply` dưới 200 từ kết hợp với công cụ quét bảo mật tự động (Engineering Gate); tiếp theo, bổ sung các Skill khởi tạo tài liệu (PRD RCIC, ADR) và ép buộc quy trình TDD cho 80% mã ứng dụng chuẩn trong khi giữ lại 20% đường dẫn trọng yếu cho kỹ sư tự viết; cuối cùng, khi kho lưu trữ đạt Cấp độ Trưởng thành 4–5, mới mở rộng sang điều phối đa tác nhân (Multi-Agent) và kết nối vòng phản hồi CI/CD qua MCP kèm theo kiểm toán định kỳ các tệp quy tắc.

Một kho lưu trữ tốt không được định nghĩa bởi số lượng mã nguồn, tài liệu, công cụ hay mức độ tự động hóa mà nó chứa đựng. Nó được định nghĩa bởi sự rõ ràng về mục đích, tính đơn giản, nhất quán, khả năng bảo trì, khả năng kiểm chứng, khả năng mở rộng và năng lực tiến hóa bền vững theo thời gian.
