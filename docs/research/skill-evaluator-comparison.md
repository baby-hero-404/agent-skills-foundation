# So sánh nguồn cho `skill-evaluator`

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 4.1: `skill-evaluator`, "Kiểm tra hiệu quả và chất lượng skill" (P0). Bước 7, phần 1a của [OpenSpec](../openspecs/skill-engineering-p0/tasks.md). |
| Tiêu chuẩn đối chiếu | [Skill Standard](../../core/standards/skill-standard.md), các quyết định D1–D7 trong [proposal](../openspecs/skill-engineering-p0/proposal.md) |
| Trạng thái | **Chờ duyệt** |

## Bốn nguồn

| | A. `skill-creator` của Anthropic (phần đánh giá) | B. `golden_eval.py` | C. `trigger_test.py` | D. Ghi chú 2026 |
| --- | --- | --- | --- | --- |
| Nguồn | `anthropics/skills` commit `e4bb5d9` (2026-11-16) | `prompt_base` commit `6e2c070` | `prompt_base` commit `6e2c070` | [context-skill-lifecycle-2026.md](notes/context-skill-lifecycle-2026.md), mục 3.6 và 5.2 |
| Giấy phép | Apache-2.0 | Của bạn | Của bạn | Tài liệu tham khảo |
| Làm gì | Chạy mỗi ca hai lần (có skill, không có skill) bằng subagent, chấm từng tiêu chí, gộp benchmark, mở trang xem kết quả, tối ưu description | Chạy agent thật qua API Gemini với ba phiên bản (không skill, bản cũ, bản mới), giám khảo so sánh từng cặp và cho điểm 0–100 | So từ khóa sau "Triggers on:" trong description với câu lệnh mẫu, tính precision và recall | Đo token và độ chính xác kích hoạt với 20 câu lệnh mẫu; ngưỡng recall ≥ 90%, kích hoạt nhầm ≤ 5% |
| Đã đọc | `SKILL.md` dòng 141–404; `agents/grader.md` (toàn bộ); `agents/analyzer.md` dòng 187–275; `references/schemas.md` dòng 7–36; `scripts/run_eval.py` dòng 1–60 | Dòng 1–80, 307–345, 430–484, 679–880, 1050–1110; `evals/golden/explore-codebase/task1.yaml`; `evals/golden/judge_template.txt` | Toàn bộ (120 dòng) | Mục 3.6 và 5.2 |
| Chưa kiểm tra | `agents/comparator.md`, `aggregate_benchmark.py`, `run_loop.py`, `improve_description.py`, `eval-viewer/`: chỉ biết qua mô tả trong `SKILL.md` | Phần telemetry, giá tiền và định dạng báo cáo | | |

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

## Câu hỏi cho người duy trì

1. **Định dạng ca kiểm tra.** "Đầu ra mong đợi" trở thành phần bắt buộc *trong mỗi ca*, thay vì là một ca riêng như B4 hiện tại. B4 sẽ ghi: "Ít nhất 3 ca, có ít nhất một ca nên kích hoạt và một ca không nên kích hoạt; mỗi ca có điều kiện ban đầu, câu lệnh và tiêu chí." Phase 2 sẽ thêm ca Extend, nên `skill-creator` vẫn có 3 ca. Đồng ý không?
2. **Khi lượt không có skill cũng đạt hết tiêu chí.** Đề xuất: skill vẫn **đạt**, nhưng báo cáo ghi "chưa thấy khác biệt" và đề nghị làm chặt tiêu chí, hoặc xem lại skill có cần thiết không. Lý do: mỗi bên chỉ chạy một lần, chưa đủ để kết luận skill vô ích. Đồng ý không?
3. **Ca không nên kích hoạt chấm bằng tiêu chí đầu ra.** Specs ghi "kiểm tra skill không được dùng". Đề xuất hiểu câu này là: agent không làm theo quy trình của skill, và điều đó được kiểm bằng tiêu chí. Việc agent có *nạp* skill hay không chỉ là chỉ số chẩn đoán (D3). Nếu agent nạp skill rồi tự nhận ra không phù hợp và làm đúng việc, ca vẫn đạt. Đồng ý không?
4. **Nơi lưu báo cáo.** Đề xuất lưu tại `evals/<skill-name>/<YYYY-MM-DD>-v<version>.md` ở gốc repo. Tên tệp có thêm phiên bản vì một ngày có thể đánh giá nhiều phiên bản. Lý do chọn chỗ này: vì VISION mục 3 dành `evals/` cho việc "kiểm chứng chất lượng". Ca kiểm tra nằm trong thư mục skill để đi cùng skill khi cài; báo cáo nằm ngoài để không làm nặng skill. Thư mục chỉ được tạo ở Phase 2, khi có báo cáo đầu tiên. Đồng ý không?

Ngày 2026-12-03, người duy trì yêu cầu làm tiếp toàn bộ spec. Bốn câu trên được áp dụng theo đề xuất và vẫn **chờ duyệt**.

## 1b. Công cụ

**Quyết định: không viết script ở v0.1.**

| Việc | Ai làm | Lý do không cần script |
| --- | --- | --- |
| Tạo trạng thái ban đầu | Agent: tạo một thư mục tạm mới ngoài project, chép file mẫu hoặc tạo các file mà ca mô tả | Chỉ là tạo thư mục và chép file. Mỗi lượt dùng một thư mục mới, không dùng lại, nên không cần bước "dọn" riêng. |
| Tách ngữ cảnh giữa các lượt | Agent: dùng subagent hoặc phiên mới nếu có | Cách tách khác nhau theo từng agent, nên một script chung không làm được mà vẫn giữ được tính không phụ thuộc agent. |
| Chấm tiêu chí | Agent: đọc đầu ra và trích bằng chứng | Cần phán đoán. Script chỉ kiểm được một phần nhỏ, ví dụ file có tồn tại không. |
| Kiểm tra frontmatter | `skills-ref validate` | Đã có từ bước 6b. |

**Khi không tách được ngữ cảnh:** chạy mọi lượt *không có skill* trước khi đọc nội dung skill. Nếu agent đã đọc skill rồi, ví dụ chính nó viết skill, lượt không có skill không còn sạch. Khi đó bỏ lượt này, ghi rõ lý do và ghi độ tin cậy **có giới hạn**.

Sẽ xem lại quyết định này khi `skill-improvement` (P1) cần chạy hàng chục câu lệnh mẫu: lúc đó chạy bằng tay quá chậm.
