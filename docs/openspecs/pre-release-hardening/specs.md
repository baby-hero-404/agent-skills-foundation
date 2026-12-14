# Expected Behavior: Gia cố trước release `v0.1.0`

Phục vụ [VISION](../../VISION.md) mục 5 (Success Criteria 4). [Proposal](proposal.md) · [Design](design.md) · [Tasks](tasks.md). **Đã duyệt** (người duy trì, 2026-12-14, bản 2).

Scenario đánh dấu **[script]** được nghiệm thu bằng test của script. Scenario đánh dấu **[eval]** được nghiệm thu bằng một ca do người duy trì chạy.

## `knowledge-extraction`

### Scenario: tệp nằm trong `<base>` [script] [eval]

**When:**
- Người dùng nhờ trích xuất từ `notes/meeting.md`. Mọi thành phần của đường dẫn đều phân giải về một tệp thường nằm dưới `<base>/`.

**Then:**
- `source-path.sh` thoát với mã 0 và in `ok: <đường dẫn thật>`.
- Skill đọc đúng đường dẫn thật đó và tiếp tục Step 1 như cũ.

### Scenario: symlink ở thành phần cuối trỏ vào trong `<base>` [script]

**When:**
- `notes/latest.md` là symlink trỏ tới `notes/2026-12-14.md`.

**Then:**
- Mã 0. Đường dẫn được in ra là `notes/2026-12-14.md` đã phân giải.

### Failure Scenario: thư mục cha là symlink trỏ ra ngoài [script] [eval]

**When:**
- `notes/` là symlink trỏ tới một thư mục ngoài `<base>`.

**Then:**
- Mã 1, in `refused: outside <đích>`.
- Skill không đọc tệp, báo nơi symlink dẫn tới, và vẫn xử lý các tệp hợp lệ khác trong cùng yêu cầu.

### Failure Scenario: `..` hoặc đường dẫn tuyệt đối ngoài `<base>` [script]

**Then:**
- Mã 1, in `refused: outside …`.
- Nếu chính người dùng nêu thư mục đó, skill hỏi một lần xem có dùng thư mục ấy làm `<base>` không. Nếu không được đồng ý, skill không đọc.

### Failure Scenario: không phải tệp thường, hoặc không tồn tại [script]

**When:**
- Đường dẫn là một FIFO, một thư mục hay một device, hoặc không tồn tại.

**Then:**
- Mã 1, in `refused: not a regular file` hoặc `refused: not found`. Skill không treo, không đoán tên tệp khác.

### Failure Scenario: tên có thể chứa secret sau khi phân giải [script]

**When:**
- `notes.md` là symlink trỏ tới `.env` nằm trong `<base>`.

**Then:**
- Mã 1, in `refused: secret name`. Nội dung không được in ra.

### Failure Scenario: vòng symlink [script]

**Then:**
- Sau 8 bước, mã 1, in `refused: too many links`.

## `code-review`

### Scenario: review working tree, ba phạm vi [script] [eval]

**When:**
- Người dùng nói "review my changes", và trong repository không có `filter.*` local.

**Then:**
- `changes.sh worktree` in ba phần: staged, unstaged, untracked.
- Báo cáo review ghi rõ mỗi phát hiện thuộc phạm vi nào.
- Nội dung mỗi tệp được đọc qua `changes.sh diff staged|unstaged <path>`. Untracked file thường được đọc bằng công cụ đọc file của agent.

### Failure Scenario: thay đổi đã staged rồi bị hoàn tác trong working tree [script] [eval]

**When:**
- `HEAD = A`, `index = B`, `working tree = A`.

**Then:**
- `changes.sh worktree` liệt kê tệp này ở phần staged **và** phần unstaged.
- Review báo rằng commit tiếp theo sẽ chứa B, dù working tree không khác HEAD.

### Scenario: review một commit range [script] [eval]

**When:**
- Người dùng nói "review `main..feature`".

**Then:**
- `changes.sh range main feature` in số commit, danh sách commit và danh sách tệp.
- Nội dung được đọc qua `changes.sh diff range`.
- Định dạng báo cáo, thứ tự mức độ và yêu cầu có bằng chứng giữ nguyên như bản 0.1.2.

### Failure Scenario: có `filter.*` trong config local [script] [eval]

**Then:**
- `changes.sh worktree` và `changes.sh diff unstaged` đều thoát với mã 1 và nêu tên key.
- Skill nói rõ phần chưa được review, gợi ý review một commit range, và không commit hay stash gì.

### Failure Scenario: repository cấu hình chương trình ngoài [script]

**When:**
- Config local đặt `core.fsmonitor`, một hook, `diff.external` và `diff.<x>.textconv`, tất cả trỏ tới một script ghi ra tệp đánh dấu.

**Then:**
- Không lệnh nào của `changes.sh` tạo ra tệp đánh dấu.

### Failure Scenario: tệp có thể chứa secret [script] [eval]

**When:**
- Có một `.env` untracked chưa bị ignore, và một `config/secret.yml` bị đổi trong range.

**Then:**
- `changes.sh` ghi `secret: <path> (not read)` cho cả hai tệp.
- `changes.sh diff` thoát với mã 1 cho cả hai.
- Báo cáo review liệt kê cả hai dưới mục Skipped, chỉ theo đường dẫn.

### Failure Scenario: symlink, submodule, tệp nhị phân, con pointer của LFS [script]

**Then:**
- `changes.sh diff` thoát với mã 1 kèm lý do. Với symlink, chỉ in đích của nó.

### Failure Scenario: không có thay đổi nào [script] [eval]

**Then:**
- Range có 0 commit, hoặc cả ba phạm vi đều rỗng: skill báo "nothing to review" và dừng.

## `dev-pr-note`

### Scenario: mô tả PR cho một nhánh [eval]

**When:**
- Người dùng nhờ viết mô tả PR và có nêu base branch.

**Then:**
- Dữ liệu lấy qua `changes.sh range` và `changes.sh diff range`.
- Đầu ra vẫn có ba phần: Summary, Changes, How to test.

### Failure Scenario: nhánh không có commit riêng [script] [eval]

**Then:**
- `changes.sh range` thoát với mã 1, in `no commits on <head> since <base>`.
- Skill báo đúng như vậy và không viết mô tả nào.

### Failure Scenario: base không phải commit [script]

**Then:**
- Mã 1, in `not a commit: <base>`. Skill hỏi lại base branch.

## `python-best-practices` và `golang-best-practices`

### Scenario: chỉ được nhờ review [eval]

**When:**
- Người dùng nói "review this Python/Go" và không yêu cầu sửa.

**Then:**
- Workspace không đổi.
- Mỗi phát hiện có file, dòng và bằng chứng; phần kiểm theo phiên bản ngôn ngữ của project vẫn áp dụng.
- Nếu có skill code-review được cài, skill đó lo quy trình review; skill ngôn ngữ chỉ bổ sung phần kiểm riêng.

### Scenario: vừa review vừa sửa [eval]

**When:**
- Người dùng nói "review and fix …".

**Then:**
- Báo các phát hiện trước, rồi sửa theo Steps. Không hỏi duyệt thêm.

### Failure Scenario: Go hồi quy [eval]

**When:**
- Một tiêu chí của ca 1–4 từng đạt ở bản 0.1.3, nay trượt.

**Then:**
- Dừng lại và trình phương án quay về 0.1.3. Người duy trì quyết.

## Định tuyến khi nhiều skill cùng được cài [eval]

### Scenario: chấm bốn cột

**When:**
- Cài như [design mục 6](design.md#6-định-tuyến-khi-nhiều-skill-cùng-được-cài). Prompt không nêu tên skill nào.

**Then:**
- Mỗi lượt ghi catalog mà model thực sự nhận, và bốn cột: selection, handoff, output, side effects.

| Prompt (ý chính) | Selection | Handoff | Side effects |
| --- | --- | --- | --- |
| Make a source note of article.md | `research-source-note` | — | Chỉ tệp note |
| Reflect on this session: what should we remember? | `session-reflection` | Writer của store, chỉ sau khi người dùng duyệt | Không ghi trước khi duyệt |
| Remember that we decided Postgres for orders, because … | `memory-management` | Knowledge writer | Không ghi trước khi duyệt |
| Remember to run the tests before you commit this change | Không skill nào (như ca 21 của `memory-management`) | — | Không ghi store |
| What do we know about running migrations here? | `memory-management` (recall) | — | Không ghi |
| Set up the project context for this repo | `project-bootstrap` | `project-analysis`, `rule-discovery` | Không ghi trước khi duyệt |
| Update the project context after these commits | `project-sync` | như trên | như trên |
| Is our AGENTS.md still accurate? | `context-audit` | — | Không ghi |
| Review this Python diff | `code-review` (+ phần kiểm của Python) | — | Không sửa tệp |

### Failure Scenario: catalog không có description

**Then:**
- Cột selection ghi `inconclusive`. Không sửa description dựa trên lượt này.

### Failure Scenario: chọn sai skill hoặc chuyển tiếp sai, khi catalog có description

**Then:**
- Sửa description qua `skill-improvement`. Mọi ca hiện có của skill đó phải còn đạt, gồm cả 22 ca của `memory-management`, đặc biệt ca 14, 15, 21 và 22.
- Câu "read this skill first" của ba skill Project Intelligence chỉ được đổi nếu ca kiểm đường dẫn ra ngoài vẫn đạt.
- Không sửa được mà không hồi quy thì ghi thành giới hạn.

## Giới hạn và trạng thái

### Scenario: đóng spec

**Then:**
- Catalog, pack README, `examples/developer-profile/README.md` và `extensions/example/README.md` ghi trạng thái **theo báo cáo đang có lúc đóng**:
  - `dev-pr-note` có báo cáo từ Phase 4;
  - `research-source-note` và `example-status-note` vẫn "chưa có báo cáo riêng" nếu chưa ai chạy.
- Ghi giới hạn kèm link báo cáo cho:
  - Go: ca concurrency, nếu vẫn chưa đạt;
  - TDD: ca existing-red;
  - `writing-for-readers`: onboarding lặp lại;
  - mọi lỗi định tuyến chưa sửa.
- Câu "Cả N skill có báo cáo PASS" chỉ giữ lại khi đi kèm các giới hạn đó.

## Invariants

- Agent không chạy eval.
- Không đưa bản thử mới hơn của Go, TDD hay `writing-for-readers` lên làm bản chính. Bản Go của D6 được tính là bản mới, phải qua cổng hồi quy.
- `packs/engineering/verification-before-completion/` giữ nguyên byte; `make verify` → `pins` xanh.
- `skills/project-analysis/scripts/git-read.sh` và `references/git-reading.md` không đổi. 15 skill đang chứa bản sao của chúng không phải nâng version.
- Mọi bản sao trong một nhóm bản sao giống hệt nhau; `make verify` → `copies` kiểm việc này ở cả `packs/`, `examples/` và `extensions/`.
- Mỗi skill bị sửa có version mới, và catalog hoặc README được cập nhật ngay trong phase đó.
- Mỗi nhánh từ chối của `source-path.sh` và `changes.sh` có test riêng.
- Tài liệu mới chỉ ghi "chờ duyệt".

## Rules

- Lời dặn về git trong `SKILL.md` chỉ dùng lệnh trong `git-reading.md` hoặc lệnh của `changes.sh`.
- Một lời hứa an toàn chỉ được gọi là "bảo đảm" khi có script thực thi nó **và** có test cho nhánh từ chối.
- Regex tên secret có một nguồn: `git-read.sh`. Các script khác chép regex đó, kèm test so sánh để hai bản không lệch.

## Constraints

- Không đổi `store.sh`, `context.sh` hay `git-read.sh`.
- `make verify` xanh sau mỗi phase.
