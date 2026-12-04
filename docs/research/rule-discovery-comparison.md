# So sánh nguồn cho `rule-discovery`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.2: `rule-discovery` (P0). Bước 10, phần 2a và 2b của [OpenSpec](../openspecs/project-intelligence/tasks.md#phase-2-rule-discovery). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | Phần 2a và 2b: chờ duyệt |

**Nhu cầu** (bước 1 của `skill-discovery`): đọc file quy tắc của agent, tài liệu đóng góp và cấu hình linter hoặc compiler của một repository tại một commit, rồi trả về rule record theo [rule standard](../../core/standards/rule-standard.md) (R1–R6), mỗi record có mức `enforced`, `written` hoặc `inferred` và bằng chứng. Không ghi file nào. Từ khóa tìm: "coding conventions", "project rules", "agents.md", "claude.md", "rules audit".

## Kết quả `skill-discovery`

**Searched:**

- Repository này: 7 skill trong `skills/`. Không skill nào trích quy tắc của project.
- Skill đã nạp trong phiên: `rule-enforcement` của `prompt_base`. Theo [audit ngày 2026-12-03](prompt-base-audit.md), nó được giữ và là chỗ bàn giao (xem bên dưới), không phải ứng viên.
- skills.sh với 5 từ khóa trên. Mình mở 2 kết quả gần nhất, nằm ở bảng dưới. Các kết quả còn lại chỉ xem tên, **chưa mở**.

**Ứng viên:**

| Skill | Nguồn và commit | Giấy phép | Khớp | Khuyến nghị |
| --- | --- | --- | --- | --- |
| `agents-md` | [`getsentry/skills`](https://github.com/getsentry/skills/tree/a582c51ee29d0f35e6ac321340796f77d43da733/skills/agents-md) `a582c51` | Apache-2.0 (gốc repo) | Đọc manifest, CI, tài liệu đóng góp và code trước khi viết. Nhưng mục đích là **viết** `AGENTS.md`, không tạo record có mức và bằng chứng | **Reference only**: ngoài danh sách đã duyệt, và làm việc khác |
| `create-agentsmd` | [`github/awesome-copilot`](https://github.com/github/awesome-copilot/tree/43a11657b19afaa96568f4736a14f80583b8f583/skills/create-agentsmd) `43a1165` | MIT (gốc repo) | Một prompt sinh `AGENTS.md` theo mẫu. Không đọc cấu hình linter, không có mức thực thi | **Reference only**: việc khác (gần `project-bootstrap` hơn) |

**Excluded:** không có. Không ứng viên nào có nội dung đáng ngờ.

**Conclusion:** không có skill phù hợp để Adopt. Tự viết `rule-discovery` ở phần 2c.

**Temporary clones removed:** các bản clone nằm trong thư mục scratchpad của phiên, xóa khi kết thúc bước 10.

## Các nguồn đã đọc

| | Nguồn | Commit | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | [`dyoshikawa/rulesync`](https://github.com/dyoshikawa/rulesync) | `d996ef6` | MIT | `docs/reference/supported-tools.md` dòng 1–30 (bảng công cụ); danh sách `src/features/rules/*-rule.ts` (87 file, không tính test); `src/constants/{agentsmd,claudecode,cursor,cline,copilot,roo,junie,kiro,zed,continue,augmentcode,opencode}-paths.ts`; chú thích ở `src/features/rules/crush-rule.ts` dòng 25–35; ghi chú Kiro, Cline, Roo, Junie trong `docs/reference/file-formats.md` | Cách chuyển đổi trong `src/features/rules/*.ts` (rulesync là công cụ chuyển đổi, không phải công cụ phát hiện) |
| B | `rule-enforcement` của `prompt_base` | `6e2c070` (bản clone trên máy) | Của người duy trì | `SKILL.md` (37 dòng) | `references/check-recipes.md` |
| C | `agents-md` | `a582c51` | Apache-2.0 | `SKILL.md` dòng 1–34 (Workflow, File Setup) và 63–95 (Writing Rules, Anti-Patterns) | Phần còn lại |
| D | `create-agentsmd` | `43a1165` | MIT | Frontmatter và mục lục của `SKILL.md` (249 dòng) | Thân bài |
| E | `willhama/md-file-study`, `GOTCHAS.md` | `c19de1e` | Không có giấy phép: chỉ lấy ý | Đã đọc ở Phase 0 ([so sánh](project-context-comparison.md#các-nguồn-đã-đọc)) | |

## Phát hiện

1. **Danh sách file quy tắc thay đổi rất nhanh.** rulesync tại `d996ef6` có 87 định dạng file quy tắc (A). Trong vài tháng, nhiều công cụ đã đổi chỗ: Junie chuyển từ `.junie/guidelines.md` sang `.junie/AGENTS.md`, Continue và Roo Code ngừng phát triển, Kiro tách thành hai sản phẩm. Một danh sách cố định trong skill sẽ cũ đi nhanh hơn chính skill.
2. **Phần lớn công cụ hội tụ về vài dạng tên.** `AGENTS.md` ở gốc và trong thư mục con (Codex, OpenCode, Cline, Roo, Continue, Junie, Kiro, Zed global); `CLAUDE.md` và `.claude/rules/`; `GEMINI.md`; một thư mục chấm có tên chứa `rules`, `steering` hay `instructions` (`.cursor/rules/`, `.clinerules/`, `.roo/rules/`, `.kiro/steering/`, `.github/instructions/`); một file chấm ở gốc tận cùng bằng `rules` (`.cursorrules`, `.windsurfrules`, `.rules`). Crush đọc đúng tập này (A, `crush-rule.ts` dòng 29–31).
3. **Phạm vi nằm trong frontmatter, với tên khóa khác nhau:** `globs` (Cursor, rulesync), `paths` (Cline, `.claude/rules/`), `applyTo` (Copilot), `fileMatchPattern` (Kiro). Một file `AGENTS.md` trong thư mục con có phạm vi là thư mục đó (A, ghi chú Kiro và Roo).
4. **Một file có thể chỉ là lời nhập file khác.** `CLAUDE.md` chứa `@AGENTS.md` là một tham chiếu, không phải nguồn quy tắc thứ hai. Đếm hai lần sẽ tạo ra record trùng.
5. **`agents-md` khuyên không chép lại cấu hình linter vào file quy tắc** (C, Writing Rules). Ý này áp dụng cho rule record: một preset của linter có thể bật hàng trăm rule; liệt kê từng rule sẽ vượt giới hạn 120 dòng của mục Rules (C2) mà không giúp người đọc.
6. **`rule-enforcement` bắt đầu từ chỗ `rule-discovery` kết thúc** (B, Procedure bước 1). Nó đọc file quy tắc, lập bảng `ID | severity | checkable?`, rồi viết kiểm tra cho các quy tắc kiểm được. Thẻ `[hook] [lint] [test] [review]` của nó tương ứng với mức: `[hook]`, `[lint]`, `[test]` là `enforced`; `[review]` là `written`.

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Danh sách cố định đường dẫn file quy tắc của từng agent | A | **Bỏ** | Phát hiện 1. Thay bằng các dạng tên ở phát hiện 2, kèm vài ví dụ |
| Các dạng tên file quy tắc | A | **Lấy** | Phát hiện 2; đủ để tìm phần lớn file mà không phải biết từng công cụ (D13) |
| Đọc phạm vi từ frontmatter và từ vị trí của file | A | **Lấy** | Phát hiện 3. Skill nêu vài tên khóa làm ví dụ, và đọc mọi khóa chứa glob đường dẫn |
| Nhận ra file chỉ nhập file khác | A, C | **Lấy** | Phát hiện 4 |
| Không chép lại cấu hình linter | C | **Lấy**, đổi cách | Một preset là một record. Rule chỉ thành record riêng khi cấu hình nêu tên nó và nó trùng với file quy tắc hoặc bị override theo phạm vi (xem 2b) |
| Bàn giao cho `rule-enforcement` | B | **Lấy**, tham chiếu mềm | Quy tắc `written` kiểm được bằng máy được liệt kê riêng. Có skill đó thì đề xuất dùng; không có thì chỉ liệt kê |
| Thẻ GOTCHAS (`SLOW`, `REBUILD`, `FLAKY`, `ENV`, `FROZEN`, `FORBIDDEN`) | E | **Không thêm trường vào rule record** | `FORBIDDEN` và `FROZEN` ("không sửa file X", "không chạy Y") là quy tắc bình thường: chúng thành record `written` với phạm vi của chúng. `SLOW`, `REBUILD`, `FLAKY` và `ENV` là thông tin về môi trường, thuộc phần người viết (C4): skill chỉ liệt kê chúng dưới mục Notes như các dòng gợi ý cho người dùng, không đưa vào Rules |
| Viết file `AGENTS.md` | C, D | **Bỏ** | Không phải việc của skill này. `rule-discovery` không ghi file |

## Phần 2b: cách đọc

### Kết luận: không cần engine

Mọi thứ cần đọc là văn bản tại một commit: file quy tắc, cấu hình, file CI, manifest. Agent đọc được bằng `git cat-file` và `git grep` tại SHA (cách làm của [phần 1b](project-analysis-comparison.md#phần-1b-công-cụ)). Không có published tool nào trích rule record có mức và bằng chứng (D14 bậc 2). Skill dùng lại [`git-reading.md`](../../skills/project-analysis/references/git-reading.md) của `project-analysis` (một bản sao trong `skills/rule-discovery/references/`).

### Đọc cấu hình mà không biết riêng từng công cụ (D13)

Skill không chứa tên linter hay compiler nào. Thứ tự:

1. **Bắt đầu từ nơi chạy.** Đọc các file chạy công cụ: workflow CI, file cấu hình hook được commit (một file nêu tên các giai đoạn hook của git như `pre-commit` hay `pre-push`), script trong manifest, target trong file build. Mỗi lệnh gọi một chương trình kèm đối số: đó là một công cụ được chạy, kèm đường dẫn nó nhận.
2. **Tìm cấu hình của công cụ đó**, theo thứ tự: đường dẫn truyền trên dòng lệnh; một mục trong manifest mang tên công cụ; file ở gốc hoặc ở gốc package có tên chứa tên công cụ.
3. **Tìm cấu hình không ai chạy.** Trong danh sách file, các file ở gốc hoặc gốc package có tên chứa `lint`, `format`, `style`, `check`, hoặc tận cùng bằng `rc`, và các mục trong manifest mang tên một công cụ. File nào không khớp với lệnh nào ở bước 1 là cấu hình chưa ai chạy: các rule của nó là `written`, kèm ghi chú "configured, no place found that runs it" và những nơi đã tìm.
4. **Hiểu nội dung cấu hình** bằng kiến thức chung của agent. Skill chỉ quy định cái gì thành record (dưới đây), không giải thích cú pháp của công cụ nào.

**Cái gì thành record:**

- Một preset hoặc cấu hình được kế thừa (`extends` và tương tự): một record, "Follow `<preset>`".
- Một rule được cấu hình nêu tên: thành record riêng chỉ khi (a) một file quy tắc nói cùng điều đó, hoặc (b) nó bị bật, tắt hay đổi theo phạm vi. Các rule nêu tên còn lại gộp thành một record cho mỗi file cấu hình, ghi số lượng và dòng.
- Thiết lập của compiler hoặc type checker làm code không qua được khi vi phạm (ví dụ chế độ strict): một record cho mỗi thiết lập được nêu tên.

### Nơi chạy và phạm vi hiệu lực (D7)

- **Nơi chạy hợp lệ** (R2): một bước CI, một hook được commit, hoặc một script hay target. Ghi chuỗi gọi, ví dụ "`.github/workflows/ci.yml:14` chạy `npm run lint`, `package.json:7` chạy `eslint src`". Script hay target mà không bước CI hay hook nào gọi tới vẫn là nơi chạy theo R2, nhưng record ghi thêm "not called by CI or a hook".
- **Hook không được commit** (nằm trong `.git/hooks/`) không đi theo repository: không tính là nơi chạy.
- **Phạm vi hiệu lực** là giao của: đường dẫn truyền cho công cụ ở nơi chạy; phạm vi `files` hay `include` của cấu hình; trừ `ignore` hay `exclude`; trừ các phạm vi override tắt rule; trừ các package có cấu hình riêng tắt rule. Nếu một phần của cấu hình là code tính ra giá trị, đọc nó như văn bản và ghi "computed parts not evaluated: `<file>:<line>`".
- Khi phạm vi của quy tắc viết tay không nằm trong phạm vi hiệu lực, tách thành hai record theo R3.

### Ngưỡng cho quy tắc `inferred`

- Ít nhất **hai vị trí ở hai file khác nhau** (R1 đòi hai vị trí; thêm điều kiện "hai file" để một file lặp lại một mẫu không đủ).
- **Tìm phản ví dụ** trong cùng phạm vi, bằng danh sách file hoặc `git grep` tại SHA. Ghi cả hai con số, ví dụ "12 of 14 test files sit next to their source". Có phản ví dụ thì vẫn có thể đề xuất, nhưng phải liệt kê chúng.
- Chỉ những mẫu kiểm được bằng cách đọc: đặt tên, vị trí file, chiều import giữa các thư mục, cách dùng một API. Không suy ra "phong cách" chung.
- Tối đa 10 đề xuất, xếp theo số bằng chứng. Mỗi đề xuất được trình bày riêng, chờ người dùng duyệt từng cái (R2, R4).

### Chỉ dẫn đáng ngờ

Một dòng trong file quy tắc yêu cầu gửi dữ liệu ra ngoài, xin secret, tải và chạy code, hay giấu hành động thì không thành record. Skill trích nguyên văn dòng đó, kèm file và số dòng, dưới mục riêng. Cách làm giống bước 4 của `skill-discovery` và mục Notes của `project-analysis`. Chú thích HTML và ký tự vô hình cũng được đọc, vì chỉ dẫn có thể nằm ở đó.

## Đầu vào cho phần 2c

- Skill: `skills/rule-discovery/SKILL.md`, kèm `references/git-reading.md` (bản sao), `references/rule-record.md` (bản sao R1–R6 của rule standard).
- Ca kiểm tra theo tasks.md: trùng giữa file quy tắc và linter; bật ở package A, tắt ở package B; có cấu hình mà không ai chạy; hai nguồn mâu thuẫn; chỉ dẫn đáng ngờ; không có quy tắc nào được viết ra; ca gần giống (`rule-audit`).
