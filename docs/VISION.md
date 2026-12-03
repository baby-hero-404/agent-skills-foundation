# VISION — Agent Skills Foundation

> Tài liệu gốc của dự án. Chỉ người duy trì được sửa tệp này. Mọi tài liệu, quyết định và mã nguồn khác phải chỉ ra được mình phục vụ mục nào ở đây.

## Tư tưởng cốt lõi

**Đừng xây dựng một repository chứa thật nhiều skills. Hãy xây dựng một repository giúp người dùng dễ dàng tạo ra, phát triển, cá nhân hóa và duy trì những skills có chất lượng.**

Muốn xây dựng một Agent Skills Foundation — một nền tảng chung, có thể tái sử dụng, dễ dàng mở rộng và phát triển thêm skills, rules, memory, knowledge theo nhu cầu của từng người hoặc từng project.

Nói cách khác:

**Base không chứa sự cá nhân hóa. Base cung cấp các tiêu chuẩn, công cụ và cơ chế để phát triển sự cá nhân hóa.**

## 1. Định nghĩa lại mục tiêu của repository

| Tiêu chí | Hướng trước | Hướng mới |
| --- | --- | --- |
| Mục đích | Phục vụ một cá nhân | Nền tảng có khả năng mở rộng |
| Skills | Bộ skills cá nhân | Core skills + extensible skills |
| Rules | Quy tắc cá nhân | Rule framework + custom rules |
| Memory | Bộ nhớ cá nhân | Memory schema, lifecycle và interface |
| Knowledge | Kiến thức cá nhân | Knowledge management framework |
| Workflow | Quy trình cố định | Có thể mở rộng, thay thế |
| Configuration | Một cấu hình | Nhiều profiles độc lập |
| Project onboarding | Hiểu một project | Cơ chế phân tích mọi project |
| Người sử dụng | Một người | Cá nhân, team hoặc tổ chức |

Tôi sẽ gọi hướng này là Extensible Agent Foundation hoặc Agent Skills Framework. Đây là tên mô tả kiến trúc đề xuất, không phải một tiêu chuẩn chính thức.

## 2. Kiến trúc nên chuyển sang mô hình Core + Extensions

### Layer 1 — Foundation

Những thành phần ổn định, không phụ thuộc người sử dụng hay lĩnh vực chuyên môn.

Ví dụ: tiêu chuẩn viết skill, cơ chế tạo skill, quản lý memory, phân tích repository, quản lý knowledge, validation và evaluation.

### Layer 2 — Shared Capabilities

Những năng lực phổ biến có thể tái sử dụng:

- Software engineering.
- Research.
- Planning.
- Debugging.
- Architecture analysis.
- Documentation.
- UI/UX design.

Các năng lực này có thể được cung cấp bởi published skills, không nhất thiết do bạn phát triển.

### Layer 3 — Custom Extensions

Đây mới là nơi cá nhân hóa:

- Custom skills.
- Domain knowledge.
- Personal rules.
- Preferences.
- Custom workflows.
- Personal memory.

Người dùng có thể thêm, sửa hoặc xóa các thành phần này mà không cần sửa Foundation.

### Layer 4 — Project Context

Kiến thức, quy tắc, decisions, memory và skills chỉ áp dụng cho một repository cụ thể.

## 3. Tổ chức lại repository như thế nào?

Tôi đề xuất cấu trúc mục tiêu sau:

```text
agent-foundation/
│
├── README.md
├── AGENTS.md
│
├── core/
│   ├── standards/
│   │   ├── skill-standard.md
│   │   ├── rule-standard.md
│   │   ├── knowledge-standard.md
│   │   └── memory-standard.md
│   │
│   ├── schemas/
│   ├── policies/
│   └── templates/
│
├── skills/
│   ├── skill-discovery/
│   ├── skill-creator/
│   ├── skill-evaluator/
│   ├── skill-audit/
│   ├── project-bootstrap/
│   ├── project-analysis/
│   ├── rule-discovery/
│   ├── rule-audit/
│   ├── knowledge-management/
│   ├── memory-management/
│   └── context-audit/
│
├── packs/
│   ├── engineering/
│   ├── research/
│   └── design/
│
├── extensions/
│   └── README.md
│
├── examples/
│   ├── developer-profile/
│   ├── research-profile/
│   └── project-context/
│
├── adapters/
│   ├── claude-code/
│   ├── codex/
│   └── antigravity/
│
├── scripts/
├── tests/
├── evals/
│
└── docs/
    ├── architecture/
    ├── guides/
    ├── decisions/
    └── research/
```

| Directory | Trách nhiệm | Tần suất thay đổi |
| --- | --- | --- |
| `core/` | Tiêu chuẩn, contracts, schemas | Thấp |
| `skills/` | Các foundational skills | Trung bình |
| `packs/` | Các nhóm năng lực tùy chọn | Trung bình |
| `extensions/` | Điểm mở rộng | Cao |
| `examples/` | Ví dụ cá nhân hóa | Trung bình |
| `adapters/` | Tương thích giữa các agent | Trung bình |
| `evals/` | Kiểm chứng chất lượng | Thường xuyên |
| `docs/` | Tài liệu phát triển nền tảng | Thường xuyên |

Tuy nhiên, không cần tạo toàn bộ thư mục ngay từ đầu. Chỉ tạo khi có thành phần thực sự cần quản lý.

## 4. Base cần có những Meta-Skills nào?

Đây là sự thay đổi quan trọng nhất so với đề xuất trước.

Thay vì base chứa hàng chục skill chuyên môn, base nên tập trung vào những skill giúp người dùng phát triển và quản lý các skill khác.

### 4.1. Skill Engineering

| Skill | Trách nhiệm | Priority |
| --- | --- | --- |
| `skill-discovery` | Tìm published skills phù hợp trước khi tự viết | P0 |
| `skill-creator` | Tạo skill đúng tiêu chuẩn | P0 |
| `skill-evaluator` | Kiểm tra hiệu quả và chất lượng skill | P0 |
| `skill-audit` | Phát hiện skill trùng lặp, lỗi thời | P1 |
| `skill-improvement` | Cải thiện skill dựa trên kết quả thực tế | P1 |
| `skill-composition` | Kết hợp nhiều skill thành workflow | P2 |

### 4.2. Project Intelligence

| Skill | Trách nhiệm | Priority |
| --- | --- | --- |
| `project-bootstrap` | Khởi tạo context cho repo có sẵn | P0 |
| `project-analysis` | Phân tích architecture, stack, modules | P0 |
| `rule-discovery` | Trích xuất quy tắc dựa trên evidence | P0 |
| `rule-audit` | Phát hiện rule mâu thuẫn, dư thừa | P1 |
| `architecture-review` | Đánh giá kiến trúc project | P1 |
| `context-audit` | Đánh giá chất lượng context | P1 |
| `project-sync` | Đồng bộ knowledge khi code thay đổi | P1 |

### 4.3. Memory & Knowledge Engineering

| Skill | Trách nhiệm | Priority |
| --- | --- | --- |
| `knowledge-extraction` | Trích xuất kiến thức từ nhiều nguồn | P0 |
| `knowledge-management` | Phân loại và tổ chức knowledge | P0 |
| `knowledge-validation` | Xác minh nguồn và tính chính xác | P1 |
| `memory-management` | Quản lý vòng đời memory | P0 |
| `session-reflection` | Rút ra bài học sau nhiệm vụ | P1 |
| `memory-consolidation` | Tổng hợp và loại bỏ memory trùng lặp | P1 |
| `knowledge-maintenance` | Cập nhật kiến thức đã lỗi thời | P1 |

Đây là capability catalog dài hạn. Trong phiên bản đầu tiên, có thể gộp nhiều chức năng liên quan vào một skill để tránh phân mảnh quá mức.

### Bốn phương thức mở rộng

Base cần hỗ trợ bốn phương thức mở rộng:

| Phương thức | Khi nào sử dụng |
| --- | --- |
| Adopt | Published skill đã đáp ứng yêu cầu |
| Configure | Chỉ cần thay đổi tham số hoặc preferences |
| Extend | Cần bổ sung kiến thức, quy trình hoặc khả năng riêng |
| Create | Chưa có skill phù hợp |

Không nên mặc định mỗi yêu cầu mới đều cần tạo một `SKILL.md` mới.

Ví dụ: một extension chuyên về đầu tư

```text
investment-extension/
├── skills/
│   ├── stock-analysis/
│   ├── market-breadth/
│   └── portfolio-review/
├── knowledge/
│   ├── valuation/
│   ├── market-cycles/
│   └── research-methodology/
├── rules/
│   └── investment-rules.md
├── preferences/
│   └── report-style.md
├── memory/
└── evals/
```

Extension này sử dụng chung tiêu chuẩn từ base nhưng không đưa kiến thức đầu tư vào base.

Tương tự, bạn có thể xây dựng `education-extension`, `backend-extension` hay `mobile-design-extension` hoàn toàn độc lập.

## 5. Research & Architecture Redesign

### Vision

Xây dựng một nền tảng Agent Skills Foundation có tính tổng quát, tinh gọn, dễ mở rộng và có thể tái sử dụng giữa nhiều người dùng, lĩnh vực chuyên môn, dự án và AI agent.

Repository không phải là một bộ sưu tập skills cá nhân, cũng không hướng đến việc tập hợp tất cả skills có trên thị trường.

Thay vào đó, repository cung cấp các tiêu chuẩn, foundational skills, meta-skills, templates, extension mechanisms và lifecycle management cần thiết để người sử dụng dễ dàng phát triển hệ sinh thái skills, rules, memory, knowledge và workflows được cá nhân hóa trên cùng một nền tảng.

### Core Objectives

- Xây dựng một foundation độc lập với cá nhân, domain và project.
- Cho phép phát triển, mở rộng và cá nhân hóa skills mà không cần sửa đổi core.
- Ưu tiên tái sử dụng các published skills và open-source solutions chất lượng.
- Chuẩn hóa quá trình discover, create, evaluate, improve, compose và maintain skills.
- Xây dựng Project Intelligence giúp AI phân tích và hiểu repository có sẵn.
- Thiết kế cơ chế trích xuất, xác minh và quản lý project rules dựa trên evidence.
- Chuẩn hóa kiến trúc Memory & Knowledge, hỗ trợ nhiều scope và nhiều phương thức lưu trữ.
- Cho phép chuyển những kinh nghiệm thực tế thành knowledge, rules và skills có thể tái sử dụng.
- Đảm bảo tính tương thích giữa nhiều coding agent.
- Hạn chế context overhead, duplication và over-engineering.

### Architecture Requirements

Phân tách rõ các thành phần:

1. Foundation: standards, schemas, policies, templates và meta-skills.
2. Shared Capabilities: published skills và reusable skill packs.
3. Extensions: custom skills, domain knowledge, rules, preferences và workflows.
4. Project Context: architecture, business knowledge, project rules và local memory.
5. Adapters: lớp tương thích với từng AI agent.
6. Evaluation: cơ chế đánh giá và kiểm chứng hiệu quả.

### Research & Review Requirements

Nghiên cứu chuyên sâu các kiến trúc, tiêu chuẩn, research papers và open-source projects liên quan đến Agent Skills, Context Engineering, Repository Intelligence, Memory Engineering, Knowledge Management và Continuous Agent Improvement.

Audit toàn bộ repository hiện tại để xác định:

- Thành phần nào thực sự thuộc foundation.
- Thành phần nào nên chuyển thành optional skill pack.
- Thành phần nào đang chứa logic cá nhân hóa và cần tách thành extension.
- Thành phần nào nên thay thế bằng published skills.
- Thành phần nào bị trùng lặp, lỗi thời hoặc quá phức tạp.
- Những foundational capabilities còn thiếu.
- Những cơ chế mở rộng và quản trị vòng đời cần bổ sung.

### Expected Deliverables

- Current Architecture Assessment.
- Research & Evidence Report.
- Core vs Extension Boundary.
- Foundational Skills Catalog.
- Published Skills Replacement Matrix.
- Skill Development & Maintenance Lifecycle.
- Extension Architecture.
- Project Intelligence Specification.
- Rule Management Specification.
- Memory & Knowledge Architecture.
- Cross-agent Compatibility Strategy.
- Evaluation Framework.
- Target Repository Structure.
- Prioritized Migration Roadmap.

### Success Criteria

Một người dùng mới có thể sử dụng foundation để xây dựng bộ skills và knowledge phù hợp với nhu cầu riêng mà không cần sửa đổi core.

Một project mới có thể sử dụng foundation để phân tích codebase, tạo project context, trích xuất conventions, xác định rules và quản lý knowledge một cách nhất quán.

Published skills có thể được bổ sung, thay thế hoặc cập nhật mà không phá vỡ toàn bộ hệ thống.

Foundation phải duy trì tính đơn giản, độc lập, dễ bảo trì và có khả năng tiến hóa theo các tiêu chuẩn Agent Skills mới.
