# So sánh nguồn cho `project-bootstrap`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.2: `project-bootstrap` (P0). Bước 10, phần 3a và 3b của [OpenSpec](../openspecs/project-intelligence/tasks.md#phase-3-project-bootstrap). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | Phần 3a và 3b: chờ duyệt |

**Nhu cầu** (bước 1 của `skill-discovery`): chốt một commit, gọi `project-analysis` và `rule-discovery` tại commit đó, ghép kết quả thành `docs/project-context.md` theo C1–C4 của [rule standard](../../core/standards/rule-standard.md#c1-where-the-project-context-lives), cho người dùng xem bản nháp và duyệt từng quy tắc `inferred`, rồi mới ghi. Khi tạo lại, giữ nguyên phần người dùng tự viết. Từ khóa tìm: "agents.md", "claude.md", "project rules", "sync context".

## Kết quả `skill-discovery`

**Searched:**

- Repository này: `project-analysis` và `rule-discovery` (phần thành phần), `skill-composition` (cách viết workflow skill). Không skill nào ghi project context.
- Skill đã nạp trong phiên: `init-context` và `init-memory` của `prompt_base`. Theo [audit ngày 2026-12-03](prompt-base-audit.md), chỉ lấy ý tưởng.
- skills.sh với 4 từ khóa trên: các kết quả viết `AGENTS.md` hoặc `CLAUDE.md` đã có ở [so sánh của `rule-discovery`](rule-discovery-comparison.md#kết-quả-skill-discovery). Mình mở thêm `claude-md-improver`.

**Ứng viên:**

| Skill | Nguồn và commit | Giấy phép | Khớp | Khuyến nghị |
| --- | --- | --- | --- | --- |
| `claude-md-improver` | [`anthropics/claude-plugins-official`](https://github.com/anthropics/claude-plugins-official/tree/e599fbcef8b361848e833ec5e3f5de10f450dac7/plugins/claude-md-management/skills/claude-md-improver) `e599fbc` | Apache-2.0 (`LICENSE` của plugin) | Báo cáo trước, hỏi rồi mới sửa, hiện từng thay đổi dạng diff. Nhưng nó sửa `CLAUDE.md` bằng tay theo điểm số, không có mốc commit, không tách phần sinh tự động | **Reference only**: gắn với một agent (B1) và làm việc khác |
| `agents-md` | `getsentry/skills` `a582c51` | Apache-2.0 | Kiểm tra đường dẫn và lệnh có thật trước khi ghi | **Reference only** (xem so sánh của `rule-discovery`) |
| `create-agentsmd` | `github/awesome-copilot` `43a1165` | MIT | Sinh `AGENTS.md` từ một mẫu | **Reference only** |

**Excluded:** không có. Không ứng viên nào có nội dung đáng ngờ.

**Conclusion:** không có skill phù hợp để Adopt. Tự viết `project-bootstrap` ở phần 3c, theo `skill-composition`.

## Các nguồn đã đọc

| | Nguồn | Commit | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | `init-memory` của `prompt_base` | `6e2c070` | Của người duy trì | `SKILL.md` (37 dòng) | `templates/` |
| B | `init-context` của `prompt_base` | `6e2c070` | Của người duy trì | `SKILL.md` (22 dòng) | `agents/openai.yaml` |
| C | `claude-md-improver` | `e599fbc` | Apache-2.0 | `SKILL.md` dòng 1–153 | `references/` |
| D | [Ghi chú project_intelligence.md](notes/project_intelligence.md), mục 3.1 | | Tài liệu tham khảo | Dòng 31–40 (`.context/`, SQLite FTS5, `.contextignore`, baseline SHA-256) | |
| E | `skill-composition` của repository này | bản 0.1.1 | | `SKILL.md`, `assets/workflow.template.md` | |

## Lấy gì, bỏ gì

| Ý | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Nói chính xác file nào sẽ được tạo, rồi hỏi trước khi ghi | A | **Lấy** | Đúng D8. Bootstrap liệt kê từng file và từng khối marker sẽ đổi |
| Chế độ làm mới: sửa tại chỗ, không tạo lại từ mẫu | A | **Lấy**, đổi cách | Thành luồng tạo lại: chỉ thay nội dung giữa marker (C3) |
| Báo cáo trước, hỏi xác nhận, rồi mới sửa; hiện thay đổi dạng diff | C | **Lấy** | Thành bước "bản nháp" và diff theo từng mục khi tạo lại (D16) |
| Đề xuất `CLAUDE.md` chứa `@AGENTS.md` khi chỉ có `AGENTS.md` | A, B | **Lấy**, chỉ đề xuất | C1: agent đọc file khác cần file đó trỏ tới `AGENTS.md`. Bootstrap không ghi `CLAUDE.md` (D8), chỉ nói với người dùng |
| Kiểm tra lệnh và đường dẫn có thật | `agents-md` (Workflow bước 4) | **Lấy** | Đã có: `project-analysis` ghi nguồn cho từng lệnh, và bootstrap kiểm marker và mốc sau khi ghi |
| Bật hook, tin cậy project, chạy script ngoài | A | **Bỏ** | Ngoài phạm vi; Invariant "không chạy script của repository" và R3 |
| Thư mục `.context/` với `docs/`, `skills/`, `agents/`, `plans/` | D | **Bỏ** | Phase 0 đã chốt `AGENTS.md` + `docs/project-context.md` |
| SQLite FTS5 | D | **Bỏ** | D2 (Markdown trước) và D14 |
| `.contextignore` sinh từ `.gitignore` | D | **Bỏ** | Đọc tại commit bằng `git ls-tree` chỉ thấy file đã commit; file bị ignore không có ở đó |
| Baseline SHA-256 và mtime của mọi file | D | **Bỏ** | Mốc commit làm việc này (D9, D15): `git diff --name-status <mốc> <sha>` cho biết file nào đổi |
| Điểm số chất lượng | C | **Bỏ** | Không phải việc của bootstrap; `context-audit` không dùng điểm số |

## Phần 3b: bản nháp, xác nhận và tạo lại

### Workflow theo `skill-composition`

| Bước | Skill | Vai trò | Đầu vào | Đầu ra | Nếu thiếu | Nếu lỗi |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | (bootstrap tự làm) | Kiểm repository, chốt SHA mục tiêu, tìm context đang có | Yêu cầu của người dùng | SHA mục tiêu, đường dẫn context, chế độ (mới hoặc tạo lại) | | Dừng, không ghi |
| 2 | `project-analysis` | Stack, Commands, Structure, Boundaries | SHA mục tiêu | Bốn mục có tên trong đầu ra của nó | Mục đó "not produced: needs a project analysis skill" | Dừng, không ghi |
| 3 | `rule-discovery` | Rules, đề xuất `inferred`, chỉ dẫn đáng ngờ | SHA mục tiêu | Các mục Rules, Proposed rules, Suspicious instructions | Mục Rules "not produced: needs a rule discovery skill" | Dừng, không ghi |
| 4 | (bootstrap tự làm) | Ghép bản nháp, hiện cho người dùng, xin duyệt | Đầu ra của bước 2–3 | Bản nháp trong file tạm ngoài repository | | |
| 5 | (bootstrap tự làm) | Ghi một lần, rồi kiểm | Bản nháp đã duyệt | `docs/project-context.md`, khối chỉ đường trong `AGENTS.md` | | Báo file nào đã ghi |

Hai skill thành phần là tham chiếu mềm (D2 của `skill-composition`). Cả hai cùng thiếu thì không có gì để làm: dừng và nêu tên cả hai.

### Thiếu một skill thành phần: không ghi gì

Spec nói: "làm phần việc của skill còn có, và nói rõ mục nào chưa được tạo". C3 nói: "nếu một phần không tạo được thì không ghi gì, mốc không đổi". Hai điều này khớp nhau nếu "làm phần việc" là **tạo bản nháp**, không phải ghi. Bootstrap hiện bản nháp các mục làm được, nêu mục nào thiếu vì thiếu skill nào, và không ghi file nào. Lý do: một context thiếu mục Rules nhưng có mốc sẽ khiến `project-sync` coi mục đó là đã khớp với mốc.

### Bản nháp và xác nhận

- Bản nháp được ghi vào một file tạm ngoài repository (`mktemp`), không vào repository. Bootstrap hiện cho người dùng:
  1. danh sách file sẽ tạo hoặc sửa, và với `AGENTS.md` là đúng ba dòng của khối chỉ đường;
  2. toàn bộ bản nháp `docs/project-context.md` (tối đa khoảng 250 dòng theo C2);
  3. **riêng** danh sách quy tắc `inferred`, đánh số, mỗi quy tắc chờ "yes" hoặc "no";
  4. các chỉ dẫn đáng ngờ mà `rule-discovery` đã trích, để người dùng biết chúng không được đưa vào;
  5. cảnh báo nếu working tree có thay đổi chưa commit: context chỉ mô tả commit mục tiêu.
- Bootstrap chỉ ghi khi người dùng duyệt rõ bản nháp. Một quy tắc `inferred` không được trả lời coi như bị từ chối. Duyệt bản nháp không duyệt quy tắc `inferred` nào (R4).
- Người dùng muốn sửa bản nháp: sửa, rồi chỉ hiện lại các mục đã đổi.

### Tạo lại (D16)

- **Khi nào:** người dùng yêu cầu rõ, hoặc `project-sync` chuyển sang vì mất mốc. Context đã có mà không có yêu cầu tạo lại thì không ghi đè.
- **Marker hỏng thì dừng** (C3): thiếu marker, begin không có end, marker trùng, end trước begin. Báo số dòng.
- **Diff theo từng mục:** với mỗi mục trong sáu mục, so nội dung giữa marker hiện tại với bản nháp bằng `diff -u` trên hai file tạm ngoài repository. Mục không đổi ghi "unchanged". Phần ngoài marker không nằm trong diff vì nó không đổi.
- **Giữ ID** (R1): record mới nói cùng quy tắc, cùng nguồn với một record đang có thì giữ ID cũ.
- **Quy tắc đã duyệt trước đó** (Origin "code, inferred and approved …"): giữ nếu bằng chứng còn đúng tại SHA mới. Sửa sau review 2026-12-04: trước đây chỉ kiểm mọi đường dẫn trong Evidence còn tồn tại (`git cat-file -e`), nên file còn mà code đã bỏ mẫu thì record vẫn được giữ. Giờ đọc lại nội dung ở từng vị trí (`git cat-file -p <sha>:<path>`), và mẫu phải còn đạt điều kiện của mức `inferred`. Không thì hiện nó trong diff như một record bị gỡ (R4), và chờ duyệt như mọi thay đổi khác. Nếu `rule-discovery` đề xuất lại đúng quy tắc đó như `inferred`, không hỏi lại.

### Ghi và kiểm sau khi ghi

- Ghi mọi khối của `docs/project-context.md` trong một lần ghi file, rồi thêm khối chỉ đường vào `AGENTS.md` (tạo `AGENTS.md` chỉ chứa khối đó nếu chưa có). Không ghi file nào khác.
- Kiểm sau khi ghi, bằng lệnh đọc: mỗi marker xuất hiện đúng một lần và đúng thứ tự; số dòng mỗi mục trong giới hạn C2; khối anchor chứa đúng SHA mục tiêu; khi tạo lại, phần ngoài marker trước và sau khi ghi giống hệt nhau (so bằng `diff` trên phần đã tách ra); `git status` chỉ cho thấy hai file đó đổi (chỉ chạy khi không có khóa `filter.*`, như trong `git-reading.md`).
- **Cập nhật 2026-12-08:** việc ghi và kiểm ở trên giờ do [`scripts/context.sh`](../../skills/project-bootstrap/scripts/context.sh) làm, qua các lệnh `markers`, `anchor`, `sizes`, `outside`, `splice`, `replace`, `verify` và các lệnh khác. Test ở [`evals/context.test.sh`](../../tests/skills/project-bootstrap/context.test.sh). Bản gốc ở `project-bootstrap`, chép giống hệt sang `project-sync` và `context-audit`. Người duy trì đã duyệt ngày 2026-12-08 theo B7 ([project-intelligence/tasks.md](../openspecs/project-intelligence/tasks.md), mục B7).
- **Định dạng khối anchor:** hai dòng, `Commit: \`<40 ký tự hex>\`` và `Written: <YYYY-MM-DD>`. `project-sync` và `context-audit` lấy SHA bằng cách tìm chuỗi 40 ký tự hex giữa hai marker, nên không phụ thuộc vào chữ "Commit:".

### Kiểm lại contract của Phase 0

tasks.md yêu cầu: nếu đây là lần dùng thật đầu tiên mà contract không ổn thì dừng và đề xuất sửa. Khi viết skill, mình thấy contract **đủ dùng**, với hai điểm cần ghi lại (không phải sửa C1–C4):

1. C2 không quy định cách viết khối anchor. Bootstrap định nghĩa nó trong mẫu (`assets/project-context.template.md`), và các skill đọc chỉ dựa vào chuỗi SHA, như trên.
2. Khi thiếu skill thành phần, spec của bootstrap và C3 có vẻ khác nhau. Cách hiểu ở trên (bản nháp, không ghi) làm hai bên khớp nhau, nên không cần sửa contract.

Lần dùng thật đầu tiên là khi người duy trì chạy các ca kiểm tra của phần 3c. Nếu khi đó contract không ổn, mục này được cập nhật.
