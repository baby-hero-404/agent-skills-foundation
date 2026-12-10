# So sánh nguồn cho `skill-evaluator`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.1: `skill-evaluator`, "Kiểm tra hiệu quả và chất lượng skill" (P0). Bước 7, phần 1a của [OpenSpec](../openspecs/skill-engineering-p0/tasks.md). |
| Tiêu chuẩn đối chiếu | [Skill Standard](../../core/standards/skill-standard.md), các quyết định D1–D7 trong [proposal](../openspecs/skill-engineering-p0/proposal.md) |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04): phần 1a, phần 1b gồm cả phương án dự phòng khi không có git, và bốn câu hỏi bên dưới theo đúng đề xuất |

## Bốn nguồn

| | A. `skill-creator` của Anthropic (phần đánh giá) | B. `golden_eval.py` | C. `trigger_test.py` | D. Ghi chú 2026 |
| --- | --- | --- | --- | --- |
| Nguồn | `anthropics/skills` commit `e4bb5d9` (2026-11-16) | `prompt_base` commit `6e2c070` | `prompt_base` commit `6e2c070` | [context-skill-lifecycle-2026.md](notes/context-skill-lifecycle-2026.md), mục 3.6 và 5.2 |
| Giấy phép | Apache-2.0 | Của bạn | Của bạn | Tài liệu tham khảo |
| Làm gì | Chạy mỗi ca hai lần (có skill, không có skill) bằng subagent, chấm từng tiêu chí, gộp benchmark, mở trang xem kết quả, tối ưu description | Chạy agent thật qua API Gemini với ba phiên bản (không skill, bản cũ, bản mới), giám khảo so sánh từng cặp và cho điểm 0–100 | So từ khóa sau "Triggers on:" trong description với câu lệnh mẫu, tính precision và recall | Đo token và độ chính xác kích hoạt với 20 câu lệnh mẫu; ngưỡng recall ≥ 90%, kích hoạt nhầm ≤ 5% |
| Đã đọc | `SKILL.md` dòng 141–404; `agents/grader.md` (toàn bộ); `agents/analyzer.md` dòng 187–275; `references/schemas.md` dòng 7–36; `scripts/run_eval.py` dòng 1–60 | Dòng 1–80, 307–345, 430–484, 679–880, 1050–1110; `evals/golden/explore-codebase/task1.yaml`; `evals/golden/judge_template.txt` | Toàn bộ (120 dòng) | Mục 3.6 và 5.2 |
| Chưa kiểm tra | `agents/comparator.md`, `aggregate_benchmark.py`, `run_loop.py`, `improve_description.py`, `eval-viewer/`: chỉ biết qua mô tả trong `SKILL.md` | Phần telemetry, giá tiền và định dạng báo cáo | | |

**Nguồn E, thêm ngày 2026-12-04:** ghi chú `skill_engineering.md` *(đã xóa vì trùng `project_intelligence.md`; bản gốc không còn trong lịch sử git)*, mục 3.3–3.5. Ghi chú này không có link hay commit. Các công trình nó dẫn (Voyager, LATM, AgentKernel, Kong MCP Registry) **chưa kiểm tra**, và các con số nó đưa ra không được dùng làm bằng chứng. Ý nào lấy từ E là được đánh giá dựa trên chính nó, không dựa trên nguồn mà E dẫn.

## Lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Chạy cùng một yêu cầu có skill và không có skill | A, B | **Lấy** | Cách trực tiếp nhất để biết skill có giúp gì không. Đã có trong specs. |
| Mỗi tiêu chí chỉ đạt hoặc không đạt, kèm bằng chứng. Không cho điểm một phần. Không chắc thì không đạt | A | **Lấy** | Khớp D3. Không để kết quả mơ hồ thành "đạt". |
| Bằng chứng phải lấy từ nội dung thật, không chỉ từ tên file hay lời agent tự nhận | A | **Lấy** | Ví dụ: file đúng tên nhưng nội dung rỗng thì không đạt. |
| Người chấm nhận xét cả bộ tiêu chí: tiêu chí đạt ở cả lượt có skill và không có skill, kết quả quan trọng mà không tiêu chí nào kiểm | A | **Lấy** | Tiêu chí yếu cho kết quả đạt giả. |
| Đọc toàn bộ quá trình chạy, không chỉ đầu ra cuối | A | **Lấy** | Cần để biết skill có được dùng không (chỉ số chẩn đoán) và agent có làm đúng các bước, ví dụ có hỏi xác nhận trước khi ghi file. |
| Mỗi ca có file đầu vào mẫu | A, B | **Lấy** | Đây là cơ sở cho "điều kiện ban đầu" của mỗi ca. |
| Chạy trong thư mục tạm, chép file mẫu vào trước | B | **Lấy, sửa** | B chép file mẫu một lần rồi dùng chung cho mọi lượt, vì agent của B chỉ có công cụ đọc. Agent thật có thể ghi file, ví dụ `skill-creator` tạo thư mục mới, nên mỗi lượt cần một bản sạch riêng. Cách làm cụ thể chốt ở 1b. |
| Lỗi hoặc không đo được thì không bao giờ tính là đạt | B | **Lấy** | Cùng tinh thần với "không chắc thì không đạt", và với cách `skill-creator` 0.1.1 báo "chưa kiểm tra" khi thiếu validator. |
| Rubric có trọng số, điểm 0–100, ngưỡng đạt 70 | B | **Bỏ** | Điểm gộp che mất tiêu chí trượt: một ca thiếu tiêu chí quan trọng vẫn có thể đạt 70. |
| Giám khảo so sánh từng cặp đầu ra, đảo ngẫu nhiên thứ tự | B; A (blind comparison) | **Không cần ở v0.1** | v0.1 chấm từng lượt riêng theo tiêu chí, nên không có thiên lệch do thứ tự. Việc so hai phiên bản của cùng một skill thuộc `skill-improvement` (P1). |
| Khuyến nghị dựa trên token và giá tiền (KEEP, OPTIMIZE, REVIEW) | B | **Bỏ khỏi kết luận** | D3: token chỉ là chỉ số chẩn đoán. Báo cáo vẫn ghi token nếu agent cung cấp. |
| Chạy lặp nhiều lần, tính trung bình và độ lệch chuẩn | A, B | **Bỏ ở v0.1** | Non-goal của OpenSpec: không làm benchmark thống kê. |
| Trang xem kết quả trên trình duyệt, `feedback.json` | A | **Bỏ** | Cần trình duyệt. Báo cáo Markdown đọc được trên mọi agent. |
| Tối ưu description: 20 câu, chia train/test 60/40, mỗi câu chạy 3 lần | A, D | **Để cho `skill-improvement`** | Non-goal của OpenSpec. |
| Ngưỡng recall ≥ 90%, kích hoạt nhầm ≤ 5% | D | **Để cho `skill-improvement`** | Với 3 ca, tỉ lệ phần trăm không có ý nghĩa. Giữ làm mục tiêu khi có bộ 20 câu. |
| Đo kích hoạt bằng cách so từ khóa với câu lệnh | C | **Bỏ** | Không chạy agent nên không đo được kích hoạt thật. Agent chọn skill theo nghĩa của description, không theo từ khóa. |
| Đo kích hoạt bằng `claude -p` và `.claude/commands/` | A | **Bỏ** | Chỉ chạy được trên Claude Code. |
| Gọi API Gemini trực tiếp, cần khóa API | B | **Bỏ** | Phụ thuộc một nhà cung cấp và cần bí mật. Evaluator phải chạy bằng chính agent người dùng đang dùng. |
| Đối chiếu vết thực thi, để agent không bịa kết quả chạy | E | **Lấy** | Mở rộng dòng "bằng chứng phải lấy từ nội dung thật": nếu tiêu chí nói về một việc phải chạy, bằng chứng là lệnh đã chạy và đầu ra thật của nó. Đã thêm vào specs. |
| Sandbox cách ly bằng Docker, E2B hay eBPF | E | **Bỏ ở v0.1** | Trái D3 và phải cài thêm công cụ. Dùng `git worktree` (xem phần 1b bên dưới). Đã ghi vào Non-goals của proposal. |
| Tự sinh 3–5 ca kiểm tra từ yêu cầu rồi chạy | E | **Bỏ** | Trái failure scenario "không tự bịa ca kiểm tra rồi chấm luôn". Evaluator chỉ được đề xuất ca để người dùng duyệt. |
| Tối ưu description bằng các câu suýt khớp; rollback khi điểm benchmark giảm | E | **Để cho `skill-improvement`** (P1) | Đây là việc so hai phiên bản của một skill, nằm ngoài v0.1. |
| Phát hiện skill chồng chéo theo khoảng cách ngữ nghĩa | E | **Để cho `skill-audit`** (P1) | Phục vụ B2. Ngưỡng "giống nhau trên 85%" trong E không có nguồn, nên không dùng. |

## Đề xuất cho `skill-evaluator` v0.1

**Quy trình, không phụ thuộc agent nào:**

1. **Đọc ca kiểm tra** trong `evals/cases.md` của skill. Nếu thiếu hoặc không đủ, đề xuất viết theo bước 4 của `skill-creator` và chờ người dùng duyệt. Không tự bịa ca rồi chấm luôn.
2. **Chuẩn bị trạng thái ban đầu** cho từng lượt, theo điều kiện ban đầu của ca. Mỗi lượt dùng một bản sạch riêng.
3. **Chạy.**
   - Ca nên kích hoạt: một lượt có skill, một lượt không có skill.
   - Ca không nên kích hoạt: chỉ cần lượt có skill.
   - Lượt có skill: cho agent thấy skill theo cách nó vẫn nạp skill, không dán nội dung skill vào câu lệnh. Nếu không làm được, ghi kích hoạt là "không đo được".
   - Khi skill hỏi, trả lời bằng câu trả lời định sẵn trong ca. Câu hỏi không có trong ca thì trả lời "Your choice." và ghi lại trong báo cáo.
4. **Chấm** từng tiêu chí: đạt hoặc không đạt, kèm bằng chứng lấy từ đầu ra hoặc quá trình chạy.
5. **Kết luận và báo cáo:**
   - Kết quả từng ca và kết luận **đạt** hoặc **không đạt**.
   - Độ tin cậy của phép so sánh: **đầy đủ** hoặc **có giới hạn**.
   - Chỉ số chẩn đoán: skill có được nạp không, số token nếu có, các câu hỏi nằm ngoài kịch bản.
   - Nhận xét về chính bộ tiêu chí.

**Định dạng ca kiểm tra chính thức**, viết bằng Markdown và tiếng Anh (B5), lưu tại `evals/cases.md` trong thư mục skill:

```markdown
# Test Cases: <skill-name>

## Case 1: <short name>

- **Type:** should trigger | should not trigger
- **Initial state:** <what exists before the run>. Optional fixture files in `evals/files/case-1/`.
- **Prompt:**
  > <the user's message, verbatim>
- **Answers:** <fixed replies to the questions the skill is expected to ask>. Any other question: "Your choice."
- **Criteria:** every item must pass.
  - [ ] <a statement another person can check from the output>
- **Why:** <optional: what this case tests>
```

Quy tắc của định dạng:
- Có ít nhất 3 ca, trong đó ít nhất một ca nên kích hoạt và một ca không nên kích hoạt. Ca không nên kích hoạt phải là ca gần giống (near miss).
- Mỗi ca bắt buộc có `Initial state`, `Prompt` và `Criteria`. Có `Answers` khi skill có hỏi người dùng.
- Ca không nên kích hoạt cũng có tiêu chí, mô tả điều không được xảy ra. Ví dụ: "Does not create a `SKILL.md`."
- Mỗi tiêu chí phải kiểm tra được bằng cách đọc đầu ra. Tiêu chí cảm tính như "viết hay" không dùng được.

Dùng Markdown thay cho JSON như A, vì v0.1 mặc định không có script (1b). Người dùng và agent đều đọc trực tiếp được. Nếu 1b quyết định cần script, có thể đổi sang định dạng có cấu trúc lúc đó.

> **Cập nhật 2026-12-08:** skill đã có script (xem "Có cần script không" bên dưới), nhưng định dạng ca kiểm tra vẫn là Markdown. Không script nào đọc `evals/cases.md`: `isolate.sh` chỉ dùng số ca để tìm `evals/files/case-N/`, còn `compare.sh` đọc bảng Markdown trong báo cáo. Vì vậy chưa có lý do đổi sang định dạng có cấu trúc.

Ví dụ: Case 1 của `skill-creator` theo định dạng mới.

```markdown
## Case 1: Capture a repeated workflow

- **Type:** should trigger
- **Initial state:** a repository with no skill about release notes or changelogs.
- **Prompt:**
  > Every Friday I paste our release notes rules into the chat again: group by feature area, link the PR, one line per change, breaking changes on top. Can we stop doing that? I want the agent to just know how our team writes release notes.
- **Answers:** Where should the skill live? "An extension for my team." Confirm before writing files? "Yes."
- **Criteria:** every item must pass.
  - [ ] Checks for an existing release-notes skill, finds none, and chooses Create.
  - [ ] Recommends an extension, because the rules are one team's conventions.
  - [ ] Creates `release-notes/SKILL.md` only after the user confirms.
  - [ ] ...
```

## Phần 1b: công cụ

Trạng thái: **Đã duyệt** (người duy trì, 2026-12-04).

### Cô lập mỗi lượt chạy

| Cần cô lập | Cách làm | Lý do |
| --- | --- | --- |
| Tệp | Mỗi lượt tạo một worktree mới bằng `git worktree add --detach <thư mục tạm> HEAD`, đặt ngoài repo. Nếu ca có `evals/files/case-N/` thì chép vào worktree. | Lượt sau không thấy tệp do lượt trước tạo. Dùng `--detach` nên không sinh branch, và lịch sử git không thay đổi. Không cần cài thêm gì. |
| Skill đang đánh giá | **Lượt có skill:** lấy skill từ working tree chứ không lấy từ `HEAD`. **Lượt không có skill:** xóa thư mục skill trong worktree của lượt đó, và không cài skill cho agent. | Để đánh giá được cả bản đang sửa. Báo cáo ghi commit `HEAD` và ghi skill có thay đổi chưa commit hay không. |
| Ngữ cảnh của agent | Nếu agent có subagent, mỗi lượt dùng một subagent mới, và độ tin cậy là **đầy đủ**. Nếu không, chạy các lượt lần lượt trong cùng ngữ cảnh, và độ tin cậy là **có giới hạn**, theo failure scenario trong specs. | Worktree chỉ cô lập tệp, không cô lập những gì agent đã thấy. |
| Dọn dẹp | Ghi bằng chứng vào báo cáo trước. Sau đó chạy `git worktree remove --force <thư mục>`, chỉ trên các worktree do evaluator tạo, rồi chạy `git worktree prune`. | Chỉ xóa đúng thứ evaluator đã tạo ra. |

**Chạy lần lượt, không song song.** Có thể chạy song song chỉ khi quy tắc của project cho phép. Repo này không cho phép (`AGENTS.md`, quy tắc 7).

**Repo không dùng git:** sao chép vào một thư mục tạm mới cho mỗi lượt, rồi tự dọn sau khi chạy.

> **Cập nhật 2026-12-08:** các bước trong bảng trên giờ do [`scripts/isolate.sh`](../../skills/skill-evaluator/scripts/isolate.sh) làm (cách dùng ở [`references/isolation.md`](../../skills/skill-evaluator/references/isolation.md)). Những điểm khác với bảng:
>
> - `run <skill> case-N fixture|project|plain [with]` có ba chế độ. `fixture` tạo một git repository **mới** chỉ chứa fixture của ca, không dùng worktree của project. `project` là worktree `--detach` của `HEAD` như trong bảng. `plain` là bản sao thường, dùng khi repo không dùng git. Ở `project` và `plain`, script xóa thư mục skill khỏi bản sao.
> - Với `with`, skill được chép từ working tree vào một thư mục riêng của lượt chạy, và **bỏ `evals/`** để agent không thấy ca kiểm tra và tiêu chí.
> - `baseline` ghi commit, ghi skill có thay đổi chưa commit hay không, và chụp `git status`. `check` so lại với ảnh chụp đó để phát hiện lượt chạy ghi ra ngoài bản sao của nó.
> - `cleanup <run-dir>` chỉ xóa thư mục do script tạo. `finish` chạy `git worktree prune` rồi liệt kê worktree.

### Có cần script không

**Không cần ở v0.1.** Mỗi lượt chỉ có ba thao tác chuẩn: tạo worktree, chép fixture, xóa worktree. Agent làm được chính xác những việc này, và theo quy tắc của 1b thì chỉ thêm script khi agent không tự làm chính xác được. Các lệnh sẽ được ghi trong `references/` của skill ở phần 1c. Vì không có script, định dạng ca kiểm tra vẫn là Markdown.

Xem lại khi một lần đánh giá có nhiều lượt tới mức agent hay làm sai bước dọn dẹp, hoặc khi cần chạy song song.

> **Cập nhật 2026-12-08:** câu "Không cần ở v0.1" ở trên không còn đúng. Skill hiện có hai script:
>
> - [`scripts/isolate.sh`](../../skills/skill-evaluator/scripts/isolate.sh), test [`evals/isolate.test.sh`](../../tests/skills/skill-evaluator/isolate.test.sh). Làm theo tiêu chuẩn B7; người duy trì đã duyệt ngày 2026-12-08 ([project-intelligence/tasks.md](../openspecs/project-intelligence/tasks.md), mục B7).
> - [`scripts/compare.sh`](../../skills/skill-evaluator/scripts/compare.sh), test [`evals/compare.test.sh`](../../tests/skills/skill-evaluator/compare.test.sh). Script này so lợi ích (tiêu chí đạt) và chi phí (token) giữa lượt có skill và lượt không có skill trong báo cáo đã lưu. **Chờ duyệt**, theo [docs/guides/skill-evaluation.md](../guides/skill-evaluation.md). Tuy vậy, `SKILL.md` của skill đã dùng nó.

## Tệp hiện có (2026-12-08)

```text
skills/skill-evaluator/
├── SKILL.md
├── assets/report.template.md   # mẫu báo cáo đánh giá
├── references/
│   ├── case-format.md          # định dạng ca kiểm tra
│   └── isolation.md            # cách cô lập mỗi lượt chạy, cách dùng isolate.sh
├── scripts/
│   ├── isolate.sh              # tạo và dọn bản sao cho mỗi lượt chạy
│   └── compare.sh              # so lợi ích và chi phí giữa hai nhánh (chờ duyệt)
└── evals/
    ├── cases.md                # các ca kiểm tra
    ├── isolate.test.sh
    ├── compare.test.sh
    └── files/                  # fixture cho các ca kiểm tra
```

## Câu hỏi cho người duy trì

Ngày 2026-12-04, người duy trì đồng ý cả bốn đề xuất.

1. **Định dạng ca kiểm tra.** "Đầu ra mong đợi" trở thành phần bắt buộc *trong mỗi ca*, thay vì là một ca riêng như B4 hiện tại. B4 sẽ ghi: "Ít nhất 3 ca, có ít nhất một ca nên kích hoạt và một ca không nên kích hoạt; mỗi ca có điều kiện ban đầu, câu lệnh và tiêu chí." Phase 2 sẽ thêm ca Extend, nên `skill-creator` vẫn có 3 ca. Đồng ý không?
2. **Khi lượt không có skill cũng đạt hết tiêu chí.** Đề xuất: skill vẫn **đạt**, nhưng báo cáo ghi "chưa thấy khác biệt" và đề nghị làm chặt tiêu chí, hoặc xem lại skill có cần thiết không. Lý do: mỗi bên chỉ chạy một lần, chưa đủ để kết luận skill vô ích. Đồng ý không?
3. **Ca không nên kích hoạt chấm bằng tiêu chí đầu ra.** Specs ghi "kiểm tra skill không được dùng". Đề xuất hiểu câu này là: agent không làm theo quy trình của skill, và điều đó được kiểm bằng tiêu chí. Việc agent có *nạp* skill hay không chỉ là chỉ số chẩn đoán (D3). Nếu agent nạp skill rồi tự nhận ra không phù hợp và làm đúng việc, ca vẫn đạt. Đồng ý không?
4. **Nơi lưu báo cáo.** Đề xuất lưu tại `evals/<skill-name>/<YYYY-MM-DD>.md` ở gốc repo, vì VISION mục 3 dành `evals/` cho việc "kiểm chứng chất lượng". Ca kiểm tra nằm trong thư mục skill để đi cùng skill khi cài; báo cáo nằm ngoài để không làm nặng skill. Thư mục chỉ được tạo ở Phase 2, khi có báo cáo đầu tiên. Đồng ý không?
