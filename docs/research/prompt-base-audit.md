# Audit `prompt_base`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 5, phần Research & Review Requirements: "Audit toàn bộ repository hiện tại". Đây là bản đầu của *Current Architecture Assessment* và *Published Skills Replacement Matrix*. |
| Đối tượng | `prompt_base` tại commit `6e2c070ffc40f862dc8ecfa3e55bf930bc929f9e` (2026-12-03) |
| Trạng thái | **Đã có quyết định** của người duy trì (2026-12-03). Phần phân tích bên dưới được giữ lại làm căn cứ. |

## Quyết định

Chỉ giữ 8 skill dưới đây từ `prompt_base`. **Mọi thành phần khác đều bỏ, không mang sang**: 44 skill còn lại, tệp quy tắc, script, công cụ, engine bộ nhớ, hook và `references/`. Năng lực nào cần thì tự xây lại theo VISION.

| Skill giữ lại | Cách dùng | Vị trí dự kiến |
| --- | --- | --- |
| `build-skill` | Gộp với `create-skill` thành `skill-creator`. Đối chiếu với `skill-creator` của `anthropics/skills` trước khi viết. | Core: `skills/skill-creator/` |
| `create-skill` | Gộp vào `skill-creator`. | Core: `skills/skill-creator/` |
| `rule-enforcement` | Giữ: biến quy tắc đã viết thành kiểm tra tự động. | Core: Rule framework |
| `brainstorm` | Đối chiếu với `obra/superpowers` brainstorming trước khi dùng. | Pack |
| `openspec-authoring` | Đối chiếu với `Fission-AI/OpenSpec`. Bản hiện tại khác định dạng gốc. | Pack |
| `python-best-practices` | Giữ. | Pack: engineering |
| `golang-best-practices` | Giữ. | Pack: engineering |
| `makefile-standards` | Giữ. Đây là quy ước cá nhân nên không đưa vào base. | Extension |

Bốn câu hỏi ở mục 4 đã được trả lời bằng quyết định này.

## Tóm tắt phân tích

`prompt_base` hiện có 52 skill, 1 tệp quy tắc, 17 công cụ, 18 script, hook cho Claude Code và Antigravity, cùng 13 repo tham khảo được clone về.

Mỗi skill được xếp vào một trong năm nhóm, theo đúng năm câu hỏi đầu của VISION mục 5:

| Nhóm | Nghĩa | Số skill |
| --- | --- | --- |
| **Core** | Thuộc Foundation: meta-skill hoặc cơ chế dùng chung | 10 |
| **Pack** | Năng lực dùng chung, tùy chọn (engineering, research, design) | 23 |
| **Extension** | Chứa cá nhân hóa hoặc kiến thức chuyên ngành, phải tách khỏi base | 4 |
| **Replace** | Có thể thay bằng published skill | 9 |
| **Drop** | Trùng lặp, gộp vào skill khác | 6 |

Kết luận chính:
1. Chỉ **10 trên 52** skill thật sự thuộc base. Phần lớn còn lại là năng lực chuyên môn, đúng loại mà VISION nói base không nên chứa.
2. Base **chưa có** phần lớn meta-skill P0 mà VISION yêu cầu: `skill-discovery`, `skill-evaluator` (mới có script, chưa có skill), `rule-discovery`, `knowledge-extraction`, `knowledge-management`.
3. Base **chưa có** cơ chế profile, pack và extension. Hiện tất cả 52 skill được cài toàn cục cho mọi người.

## 1. Phân loại 52 skill

**Ghi chú về cột "Đề xuất":**
- Với nhóm Replace, published skill ghi trong cột này mới là **ứng viên**. Mình chưa đối chiếu nội dung từng skill. Riêng hai skill của `anthropics/skills` đã xác nhận có tồn tại trong `prompt_base/references/anthropics-skills/skills/`.
- "Name-only" nghĩa là skill chỉ chạy khi người dùng gọi tên.

### Core (10)

| Skill | Đề xuất | Mục VISION |
| --- | --- | --- |
| `build-skill` | Gộp với `create-skill` thành `skill-creator`. Đối chiếu với `skill-creator` của `anthropics/skills` trước khi tự viết lại. | 4.1 `skill-creator` |
| `create-skill` | Gộp vào `skill-creator`. | 4.1 `skill-creator` |
| `explore-codebase` | Làm nền cho `project-analysis`. | 4.2 `project-analysis` |
| `code-graph-analysis` | Gộp vào `project-analysis`. | 4.2 `project-analysis` |
| `init-context` | Làm nền cho `project-bootstrap`. | 4.2 `project-bootstrap` |
| `architecture-audit` | Làm nền cho `architecture-review`. | 4.2 `architecture-review` |
| `rule-enforcement` | Giữ: biến quy tắc đã viết thành kiểm tra tự động. | 1, Rule framework |
| `init-memory` | Gộp với `project-memory` thành `memory-management`. | 4.3 `memory-management` |
| `project-memory` | Gộp vào `memory-management`. | 4.3 `memory-management` |
| `record-decision` | Làm nền cho `knowledge-management` (ghi quyết định). | 4.3 `knowledge-management` |

### Replace (9)

| Skill | Published skill ứng viên | Ghi chú |
| --- | --- | --- |
| `tdd-workflow` | `obra/superpowers`: test-driven-development | Cần đối chiếu |
| `subagent-driven-development` | `obra/superpowers`: subagent-driven-development | Cần đối chiếu |
| `verification-before-completion` | `obra/superpowers`: verification-before-completion | Cần đối chiếu |
| `receiving-code-review` | `obra/superpowers`: receiving-code-review | Cần đối chiếu |
| `brainstorm` | `obra/superpowers`: brainstorming | Name-only. Cần đối chiếu |
| `debug` | `obra/superpowers`: systematic-debugging | Name-only. Cần đối chiếu |
| `plan-writing` | `obra/superpowers`: writing-plans | Cần đối chiếu |
| `openspec-authoring` | `Fission-AI/OpenSpec` | Bản hiện tại khác định dạng OpenSpec gốc |
| `webapp-testing` | `anthropics/skills`: webapp-testing | Đã xác nhận có trong `references/` |

### Pack (23)

| Pack | Skill |
| --- | --- |
| engineering (18) | `api-patterns`, `architecture`, `database-design`, `deployment-procedures`, `python-best-practices`, `golang-best-practices`, `nodejs-best-practices`, `react-nextjs-best-practices`, `flutter-best-practices`, `testing-patterns`, `test-hygiene`, `lint-and-validate`, `code-review`, `cleanup`, `vulnerability-scanner`, `app-builder`, `enhance`, `coding-standards` |
| research (2) | `jupyter-notebooks`, `pdf-report-writing` |
| design (3) | `mobile-design`, `ux-ui-pro-max`, `webapp-audit` |

Ba skill cần tách bớt trước khi đưa vào pack:
- `coding-standards`: mục "Modern Tech Mandate" là danh sách công nghệ ưu tiên của một người, cần tách sang extension.
- `ux-ui-pro-max`: đối chiếu với bản published trong `references/ui-ux-pro-max-skill`. Phần "Edu PWA" là chuyên ngành, cần tách sang extension.
- `app-builder`: có 20 tệp, cần xem có quá phức tạp không.

### Extension (4)

| Skill | Lý do |
| --- | --- |
| `makefile-standards` | Quy ước Makefile riêng của một người, áp cho mọi dự án. |
| `antigravity-ops` | Cài và cập nhật Antigravity trên máy Linux cá nhân. |
| `game-development` | Kiến thức chuyên ngành game. |
| `flutter-flame-games` | Kiến thức chuyên ngành game. |

### Drop (6)

| Skill | Gộp vào |
| --- | --- |
| `code-cleanup` | `cleanup` |
| `codebase-cleanup` | `cleanup` |
| `dead-code-removal` | `cleanup` |
| `code-simplifier` | `cleanup` |
| `create` | `app-builder` |
| `deploy` | `deployment-procedures` |

## 2. Các thành phần khác

| Thành phần | Phân loại | Ghi chú |
| --- | --- | --- |
| Quy tắc R1–R4 trong `AGENTS.md` (chỉ người dùng ra lệnh, kiểm tra dependency, đọc trước khi chạy, bảo vệ bí mật) | Core | Chuyển vào `core/policies/`. Đây là quy tắc an toàn, áp cho mọi người. |
| Quy tắc R6–R10 (khám phá trước khi hỏi, tối giản, sửa đúng chỗ, kiểm tra phụ thuộc, cập nhật tài liệu) | Pack engineering | Quy tắc tốt khi làm việc với code, nhưng không phải chuẩn cho mọi lĩnh vực. |
| Bảng phân loại yêu cầu, R5 (hỏi ít nhất 3 câu), bắt buộc OpenSpec, R11 (quy trình deploy 5 bước) | **Extension** | Cách làm việc của một người. Đặt trong base thì mọi người dùng đều bị áp theo. |
| Lớp cá nhân `~/.agents/personal.md` và khối đánh dấu khi render quy tắc | Core | Cơ chế mở rộng đã có sẵn và hoạt động tốt. Giữ ý tưởng, mở rộng thành extension đầy đủ. |
| `render_rules.py`, `install*.py`, `legacy_hooks.py`, `settings.json`, `hooks.gemini.json` | Core (adapters) | Chuyển nội dung chung sang định dạng của Claude Code, Antigravity, Codex. Tương ứng VISION Layer 5. |
| `create_skill.py`, `skill_lint.py`, `skill_contract.py`, `trigger_test.py`, `generate_registry.py` | Core | Công cụ cho `skill-creator`. |
| `golden_eval.py`, `evals/golden/` | Core | Nền cho `skill-evaluator`. Riêng `golden_eval.py` dài 1.207 dòng, cần xem có thu gọn được không. |
| `skill_usage.py`, `skill_archive.py` | Core | Nền cho `skill-audit` và vòng đời skill. |
| `verify_gate.py`, `pb_trust.py` | Core | Kiểm tra quy tắc tự động bằng hook (Rule framework). |
| Bộ nhớ: 10 tệp `memory_*.py`, khoảng 1.450 dòng, SQLite và 3 hook | Core, cần xem lại | VISION cần *schema, lifecycle và interface* cho memory. Bộ engine này là một cách cài đặt cụ thể và khá nặng. Cần tách phần schema khỏi engine. |
| `code_graph.py` | Core | Đi cùng `project-analysis`. |
| `lint_runner.py`, `security_scan.py` | Pack engineering | |
| `ux_audit.py` | Pack design | |
| `checklist.py` | Drop | Kiểm tra cấu trúc riêng của `prompt_base`. |
| `references/` (13 repo clone) | Không đưa vào base | Chuyển thành danh sách nguồn cho `skill-discovery`. |
| `archive/` (skill, agent, workflow đã lưu trữ) | Drop | Không mang sang repo mới. |
| `projects/examples-prompt_base` | Chưa rõ | Cần xem thêm. |

## 3. Trả lời 7 câu hỏi của VISION

1. **Thành phần nào thực sự thuộc foundation?** 10 skill nhóm Core, quy tắc an toàn R1–R4, adapters, công cụ tạo, kiểm tra và đánh giá skill, và cơ chế lớp cá nhân.
2. **Thành phần nào nên chuyển thành optional skill pack?** 23 skill nhóm Pack, chia thành engineering, research và design như VISION mục 3.
3. **Thành phần nào chứa logic cá nhân hóa?** 4 skill nhóm Extension; các quy tắc cách làm việc (R5, OpenSpec bắt buộc, phân loại yêu cầu, R11); danh sách công nghệ ưu tiên trong `coding-standards`; phần Edu PWA trong `ux-ui-pro-max`.
4. **Thành phần nào nên thay bằng published skills?** 9 skill nhóm Replace, chủ yếu từ `obra/superpowers`. Cần đối chiếu nội dung trước khi quyết định.
5. **Thành phần nào trùng lặp, lỗi thời hoặc quá phức tạp?**
   - Trùng lặp: 5 skill dọn code chồng chéo nhau; `create` trùng `app-builder`; `deploy` trùng `deployment-procedures`.
   - Có thể quá phức tạp: bộ engine bộ nhớ và `golden_eval.py`.
6. **Những năng lực nền tảng còn thiếu?** So với danh mục ở VISION mục 4:
   - Skill Engineering: thiếu `skill-discovery` (P0), `skill-evaluator` (P0, mới có script), `skill-improvement`, `skill-composition`.
   - Project Intelligence: thiếu `rule-discovery` (P0, tức rút quy tắc từ code; `rule-enforcement` chỉ kiểm tra quy tắc đã viết), `rule-audit`, `context-audit`, `project-sync`.
   - Memory & Knowledge: thiếu `knowledge-extraction` (P0), `knowledge-management` (P0, mới có phần ghi quyết định), `knowledge-validation`, `session-reflection`, `memory-consolidation`, `knowledge-maintenance`.
7. **Những cơ chế mở rộng và quản trị vòng đời cần bổ sung?**
   - **Profiles:** hiện cài tất cả skill cho mọi người, không chọn được.
   - **Packs:** chưa có cách cài theo nhóm.
   - **Extensions:** mới có một tệp `personal.md`, chưa có thư mục extension chứa skill, tri thức, quy tắc riêng.
   - **Cập nhật published skill:** `references/` chỉ clone về để đọc. Chưa ghim phiên bản, cập nhật hay rollback được.

## 4. Các câu hỏi đã được trả lời

| Câu hỏi | Trả lời theo quyết định |
| --- | --- |
| Quy tắc cách làm việc (R5 hỏi 3 câu, OpenSpec bắt buộc) | Bỏ cùng tệp quy tắc. `openspec-authoring` vẫn được giữ, nhưng chỉ là một skill tùy chọn trong pack, không phải quy tắc bắt buộc. |
| Nhóm game | Bỏ. |
| Engine bộ nhớ | Bỏ. Thiết kế lại theo VISION: memory schema, lifecycle và interface. |
| 9 skill nhóm Replace | Chỉ giữ `brainstorm` và `openspec-authoring`. Hai skill này được đối chiếu với bản published khi đưa vào pack. |
