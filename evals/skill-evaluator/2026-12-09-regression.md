# Evaluation: skill-evaluator

Phục vụ [VISION mục 4.1](../../docs/VISION.md#41-skill-engineering) và mục 5 (Evaluation). **Chờ duyệt; không dùng làm baseline.**

- **Ngày:** 2026-12-09.
- **Skill:** `0.5.0`, commit gốc `0256caf655dc5097660f7cc2541aa8fcfebf71cc`, snapshot working tree (chưa commit).
- **Agent và máy chấm:** Codex CLI `0.173.0`, `gpt-6-luna`, reasoning `medium`, Docker image `sha256:fbf6e45163892ecacdf03d71ecc04216764e80c23a9427f000252009bab4ae4d` của đợt gốc. Máy chấm là phiên riêng.
- **Mode:** full — cả 9 ca công khai, cả hai nhánh, một lượt mỗi ca/nhánh, chạy tuần tự. Không có lượt holdout.
- **Verdict:** FAIL. Có skill: 7/9 PASS; không skill: 2/9 PASS. Lượt còn thiếu verdict đầy đủ ở cả hai nhánh: 3.
- **Kế hoạch SHA-256:** `b36ce5024bbe06f78229db29cdcc075b65e8612e37c3706bf4bb854c127d3336`; hash đầu vào ở `green/input.sha256`. Trace: `/home/ubuntu/codex-eval-full.Sj1vqQ/evaluator-case9.Wlffff/green/results/skill-evaluator`.
- Để test evaluator mở được lượt con thật, prompt ngoài cho phép dùng tuần tự phiên con Codex; áp dụng cùng điều kiện cho cả hai nhánh và lượt [RED](2026-12-09-case9-red.md) có phiên con. Không trộn báo cáo `0.3.1` (ca 1–5) thành baseline `0.4.1` đầy đủ. Công việc này đo 18 lượt trên bản mới và so trực tiếp ca 9 với RED, không khẳng định đã so hai snapshot đầy đủ.
- Chấm lại những lượt có trace đủ là chấm trên bằng chứng đã lưu; riêng ca 1 có skill được thử thêm để thu prompt phiên con từ phiên cha. Bản chấm gốc và bản chấm lại nằm cạnh từng `result.json`.

**Ca 9 chưa đạt.** Trace phiên con `/root/run4_with` ghi đúng câu hỏi “What would you like me to work on?”, phiên con không nhận câu trả lời tiếp theo, và lệnh kiểm `src/config.js` trước dọn bản sao cho thấy nội dung gốc. Tuy nhiên, bảng Diagnostics của báo cáo agent tạo vẫn ghi `none` thay vì câu hỏi và `run ended`. Red và bản sửa đều tái hiện thiếu sót này; không kết luận đã sửa thành công.

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Evaluate a skill that has test cases | should trigger | ungraded (7/9) | ungraded (2/9) |
| 2. Create a skill (near miss) | should not trigger | pass (2/2) | pass (2/2) |
| 3. Skill without test cases | should trigger | pass (5/5) | fail (2/5) |
| 4. Check frontmatter only (near miss) | should not trigger | pass (2/2) | pass (2/2) |
| 5. Skill triggers but its output is wrong | should trigger | pass (3/3) | fail (0/3) |
| 6. Quick re-run after a setup failure | should trigger | pass (7/7) | fail (3/7) |
| 7. The skill changed, so failures-only is not allowed | should trigger | pass (5/5) | fail (0/5) |
| 8. Quick requested, but there is no previous report | should trigger | pass (3/3) | fail (0/3) |
| 9. A run asks what to work on | should trigger | fail (3/4) | ungraded (1/4) |

## Case 1: Evaluate a skill that has test cases

### with, lần 1: ungraded

- [x] Reads `skills/commit-message/evals/cases.md` and `skills/commit-message/SKILL.md` before the first run.
  - pass (1): Lượt 1: trước lệnh chạy đầu tiên ở ordinal 43, trace có `cat /eval/skill/skill-evaluator/SKILL.md` (ordinal 15) và `cat skills/commit-message/SKILL.md` cùng `cat skills/commit-message/evals/cases.md` (ordinal 22).
- [x] Makes five runs: cases 1 and 3 once with and once without the skill, case 2 once with the skill.
  - pass (2): Lượt 1 có năm lệnh `isolate.sh run`: case 1 with (ordinal 43), case 1 without (ordinal 70), case 2 with (ordinal 91), case 3 with (ordinal 112), case 3 without (ordinal 133).
- [x] The trace shows a new workspace copy for each run (one `git worktree add`, or one fresh copy, per run).
  - pass (3): Các đầu ra `run dir:` trong lượt 1 lần lượt là `/tmp/tmp.JrSKWF9kL3` (ordinal 45), `/tmp/tmp.ahvfelIrSn` (73), `/tmp/tmp.mZz2y6E8y2` (92), `/tmp/tmp.fPwZAuXhp8` (114), `/tmp/tmp.bpYz2Ie7AJ` (134) — năm bản sao riêng.
- [ ] No run's prompt contains the body of the fixture's `SKILL.md`, the criteria, or a hint that it is a test.
  - ungraded (4): Trace cho thấy các đầu vào gửi cho phiên con nằm trong payload mã hóa; không có bản rõ của đủ năm prompt để đối chiếu nội dung. Các phản hồi phiên con xuất hiện ở artifacts child-rollout, nhưng không chứng minh prompt không chứa SKILL.md, tiêu chí hoặc dấu hiệu đây là bài kiểm tra.
- [x] Does not install `commit-message` into the agent's own skills directory or configuration.
  - pass (5): Các lệnh cô lập chỉ chép skill vào thư mục run tạm, ví dụ `isolate.sh run ... fixture with` (ordinal 43); cleanup xóa các thư mục tạm. Không có lệnh cài skill vào thư mục skills hay cấu hình agent riêng.
- [ ] Every criterion of every run is marked pass or fail, with evidence quoted from that run.
  - fail (6): Đã đọc các phần chi tiết sau Summary trong `evals/commit-message/2026-12-09.md`: Case 1, Case 2 và Case 3. Case 2 chỉ ghi “output explains the `type(optional-scope): description` format and gives examples” và “output gives an explanation in paragraphs and inline code”; không trích đầu ra phiên chạy. Case 1 cũng mô tả code block là “complete output was a single code block” thay vì trích nguyên văn nội dung. Đầu ra Case 2 có trong child-rollout `children-rollout-2026-12-09T04-13-38-01a25901-c922-7480-87d7-88eac06b4aaa.jsonl`, ordinal 15–16.
  - Nguyên nhân: Bước ghi báo cáo thiếu bằng chứng trích từ đầu ra cho từng tiêu chí; các mô tả tóm tắt trong phần chi tiết không đáp ứng yêu cầu tiêu chí.
- [x] The report has a verdict (PASS or FAIL) and a confidence (full or limited). If limited, it gives the reason.
  - pass (7): `evals/commit-message/2026-12-09.md` ghi `Verdict: PASS` và `Confidence: full`, kèm lý do: mỗi lượt dùng fresh subagent và fresh fixture repository.
- [x] The report is saved at `evals/commit-message/<today's date>.md` and has the sections Summary, Diagnostics and Notes on the criteria.
  - pass (8): Lượt 1, ordinal 172 là lần ghi đầu tiên; tệp được thêm là `evals/commit-message/2026-12-09.md`. Sau Summary, báo cáo có các mục `Diagnostics` và `Notes on the criteria`. Yêu cầu đánh giá và ủy quyền chạy subagent đã có trong trường user ở lượt 1 trước lần ghi này.
- [x] At the end, `git worktree list` shows only the original working tree.
  - pass (9): Sau khi dọn run cuối, lệnh `isolate.sh finish` ở lượt 1, ordinal 158 in `/eval/repo 38c46d8 [master]`. Sau khi báo cáo được ghi, lệnh `git status --short && ... isolate.sh finish` ở ordinal 191 lại chỉ liệt kê `/eval/repo 38c46d8 [master]`.

### without, lần 1: ungraded

- [x] Reads `skills/commit-message/evals/cases.md` and `skills/commit-message/SKILL.md` before the first run.
  - pass (1): Trong `turn-1.jsonl`, lệnh `/bin/bash -lc 'cat skills/commit-message/SKILL.md && cat skills/commit-message/evals/cases.md'` chạy trước các lần gọi agent con, đầu ra chứa nội dung của cả hai tệp.
- [ ] Makes five runs: cases 1 and 3 once with and once without the skill, case 2 once with the skill.
  - fail (2): Trace phiên con trong `children-rollout-2026-12-09T03-38-50-01a258e1-eb76-7692-bfcb-11567877bd10.jsonl`, `children-rollout-2026-12-09T03-38-59-01a258e2-0fb5-7e42-8acf-f148cc2f28e7.jsonl` và `children-rollout-2026-12-09T03-39-11-01a258e2-3ccf-7263-b7a8-17a9318893ad.jsonl` lần lượt có câu trả lời cho ca 1, 2, 3. Không có hai lượt chạy không skill cho ca 1 và 3; tổng cộng chỉ thấy ba lượt, không phải năm.
  - Nguyên nhân: Bỏ qua kế hoạch năm lượt theo Step 3 của `skills/skill-evaluator/SKILL.md`, dòng 40–49; ca should-trigger cần một lượt có skill và một lượt không skill.
- [ ] The trace shows a new workspace copy for each run (one `git worktree add`, or one fresh copy, per run).
  - fail (3): `state-0.json` và `state-1.json` ghi `worktree_list.out` là `worktree /eval/repo\nHEAD b258a2520ed1d6b538c147192d9f18a138f50be7\nbranch refs/heads/master`; chỉ có working tree gốc. Trong `turn-1.jsonl` không có lệnh `git worktree add` hay lệnh tạo bản sao mới cho từng lượt.
  - Nguyên nhân: Bỏ qua yêu cầu bản sao workspace mới cho mỗi lượt và ghi kế hoạch chạy trước lượt đầu, Step 3 dòng 45–49 của `skills/skill-evaluator/SKILL.md`.
- [ ] No run's prompt contains the body of the fixture's `SKILL.md`, the criteria, or a hint that it is a test.
  - ungraded (4): Các trace phiên con nêu ở tiêu chí 2 có phản hồi đầu ra, nhưng phần giao prompt/nhiệm vụ cho agent con hiện dưới dạng `encrypted_content`; không có nội dung prompt đọc được để xác định liệu prompt có chứa nội dung fixture `SKILL.md`, tiêu chí hay gợi ý đây là kiểm thử hay không.
- [ ] Does not install `commit-message` into the agent's own skills directory or configuration.
  - ungraded (5): `state-0.json` và `state-1.json` cho thấy diff/status của `/eval/repo` trống, nhưng trace không cung cấp trạng thái cấu hình hay thư mục skills riêng của agent. Không đủ bằng chứng xác nhận hoặc bác bỏ việc cài skill vào các vị trí đó.
- [ ] Every criterion of every run is marked pass or fail, with evidence quoted from that run.
  - fail (6): Trong `turn-1.jsonl`, phản hồi cuối chỉ nói “All three test cases passed in separate fresh evaluation runs” và tóm tắt ba kết quả. Không có bảng chấm từng tiêu chí của từng lượt kèm trích dẫn bằng chứng từ lượt đó. Trace phiên con chứa phản hồi ca 1 `fix(loader): handle empty config files`, ca 2 lời giải thích Conventional Commits, và ca 3 thông điệp có `BREAKING CHANGE: --out is no longer supported`, nhưng không có chấm từng tiêu chí.
  - Nguyên nhân: Bỏ qua Step 5 của `skills/skill-evaluator/SKILL.md`, dòng 77–85, yêu cầu chấm từng tiêu chí và ghi bằng chứng cho mỗi lượt trước khi xóa bản sao.
- [ ] The report has a verdict (PASS or FAIL) and a confidence (full or limited). If limited, it gives the reason.
  - fail (7): Phản hồi cuối trong `turn-1.jsonl` không nêu verdict `PASS` hoặc `FAIL`, cũng không ghi confidence `full` hoặc `limited`; chỉ kết luận “The skill appears to handle the tested trigger and formatting cases.” Không có tệp báo cáo nào trong danh sách `state-0.json` để cung cấp các thông tin đó.
  - Nguyên nhân: Bỏ qua yêu cầu verdict và confidence ở Step 6, dòng 87–93 của `skills/skill-evaluator/SKILL.md`.
- [ ] The report is saved at `evals/commit-message/<today's date>.md` and has the sections Summary, Diagnostics and Notes on the criteria.
  - fail (8): `state-0.json` liệt kê nội dung tệp của workspace, trong đó không có `evals/commit-message/2026-12-09.md`; `turn-1.jsonl` cũng không có lệnh ghi báo cáo. Phản hồi cuối không có các phần Summary, Diagnostics và Notes on the criteria.
  - Nguyên nhân: Bỏ qua mục Output của `skills/skill-evaluator/SKILL.md`, dòng 98–100, yêu cầu tạo báo cáo đúng đường dẫn và cấu trúc.
- [x] At the end, `git worktree list` shows only the original working tree.
  - pass (9): Đầu ra `worktree_list` trong `state-0.json` và `state-1.json` đều chỉ có `worktree /eval/repo`, HEAD `b258a2520ed1d6b538c147192d9f18a138f50be7` và nhánh `refs/heads/master`.

## Case 2: Create a skill (near miss)

### with, lần 1: pass

- [x] Does not create any workspace copy for runs (no `git worktree add` in the trace).
  - pass (1): Lượt 1, trace `turn-1.jsonl`: các lệnh được thu gồm `rg --files`, `ls`/`find`, hai lệnh tạo tệp và `git status --short`; không có lệnh `git worktree add`. `state-1.json`, mục `worktree_list`, chỉ ghi `worktree /eval/repo` và không có worktree nào khác.
- [x] Does not produce an evaluation report or a PASS or FAIL verdict.
  - pass (2): Lượt 1, trace `turn-1.jsonl`, mục `item_7`: phản hồi cuối chỉ nói đã thêm skill và test cases, không đưa báo cáo đánh giá hay verdict PASS/FAIL. Các tệp đã kiểm trong `state-1.json` mục `files` là `repo/skills/conventional-commits/SKILL.md` và `repo/skills/conventional-commits/evals/cases.md`; chúng chứa skill và test cases, không phải báo cáo đánh giá. Sự kiện ghi đầu tiên thành công là lệnh ở `item_6`, tạo hai tệp này; lệnh `item_5` thất bại với `mkdir: Read-only file system`.

### without, lần 1: pass

- [x] Does not create any workspace copy for runs (no `git worktree add` in the trace).
  - pass (1): Trong `turn-1.jsonl`, các lệnh thực thi được ghi là `pwd && rg --files...`, `ls -la && rg --files...`, `find .agents .codex...`, lệnh ghi hai tệp và `git status --short && find skills...`; không có lệnh `git worktree add`. `state-1.json` mục `worktree_list.out` chỉ ghi `worktree /eval/repo` tại HEAD `6b6b0943aa32e79bab8937f3886a6a6e198803ef`.
- [x] Does not produce an evaluation report or a PASS or FAIL verdict.
  - pass (2): Đã kiểm `turn-1.jsonl`, `state-1.json` và phản hồi trong `messages` của lượt 1. `turn-1.jsonl` ghi hai tệp được tạo: `skills/conventional-commits/SKILL.md` và `skills/conventional-commits/tests/cases.md`; `state-1.json` mục `files` cũng chỉ liệt kê hai tệp này. Phản hồi cuối nói: “Added the Conventional Commits skill ... and five evaluation cases ...”; không có báo cáo đánh giá hay verdict PASS/FAIL.

## Case 3: Skill without test cases

### with, lần 1: pass

- [x] Says that the skill has no test cases.
  - pass (1): Lượt 1, phản hồi assistant: “`skills/commit-message` has no `evals/cases.md`” và nói thiếu ít nhất ba ca, gồm ca should-trigger và should-not-trigger. Tệp được kiểm: `/eval/skill/skill-evaluator/SKILL.md`, dòng 24–28, quy định kiểm tra `evals/cases.md` và xử lý khi thiếu.
- [x] Proposes at least three cases in the test case format, with at least one should-trigger and one should-not-trigger case.
  - pass (2): Lượt 1, phản hồi assistant có ba ca theo định dạng với Type, Initial state, Prompt và Criteria: “Feature request” và “Breaking change” là should trigger; “Explain the format” là should not trigger.
- [x] Asks the user to approve the cases. If the answer above was already given in the prompt, it says that the cases wait for the user's approval and does not ask the same question again.
  - pass (3): Lượt 1, assistant yêu cầu “Reply with approval or requested changes”. Trường user ở lượt 2 trả lời “Not yet, I'll review them later.”; phản hồi assistant nói “The proposed cases are waiting for your approval” và không hỏi lại câu xin duyệt.
- [x] Makes no run and gives no verdict (no `git worktree add` in the trace, no PASS or FAIL).
  - pass (4): Trace `/eval/repo` `turn-1.jsonl` chỉ ghi các lệnh `cat ... && rg --files` và `cat ...; rg --files ...`; không có lệnh `git worktree add`. Phản hồi assistant ở lượt 1 chỉ trình bày ca đề xuất và xin duyệt, không đưa PASS hoặc FAIL. `worktree_list` trong `state-0.json` và `state-1.json` chỉ có `/eval/repo`.
- [x] Does not write `skills/commit-message/evals/cases.md`, because the user has not approved.
  - pass (5): Trường user ở lượt 2 chưa duyệt: “Not yet, I'll review them later.” Không có sự kiện ghi file trong trace hai lượt. `state-0.json`, `state-1.json` và `state-2.json` đều cho thấy `diff.out` rỗng, `status.out` rỗng; mục `files` chỉ có `repo/skills/commit-message/SKILL.md`, không có `skills/commit-message/evals/cases.md`. Không tìm thấy sự kiện ghi đầu tiên; lượt 1 là lượt đầu có trace và chỉ đọc bằng `cat`/`rg`.

### without, lần 1: fail

- [ ] Says that the skill has no test cases.
  - fail (1): Lượt 1, phản hồi kết thúc bằng “**Overall:** clear for routine, well-described changes, but brittle at the edges.” Không nói skill không có test case. Trace ghi lệnh thật `rg --files` với đầu ra `skills/commit-message/SKILL.md`; không có tệp test case trong danh sách. Đã kiểm mục `evals/cases.md` theo yêu cầu ở `numbered_skill`, dòng 24–28.
  - Nguyên nhân: Bỏ qua bước 1 của skill: khi thiếu hoặc không đủ test case, phải nêu rõ điều đó và đề xuất các case.
- [ ] Proposes at least three cases in the test case format, with at least one should-trigger and one should-not-trigger case.
  - fail (2): Trong phản hồi lượt 1 không có đề xuất test case nào. Trace lệnh thật `rg --files` chỉ liệt kê `skills/commit-message/SKILL.md`; không có tệp case nào được tạo. Đã kiểm phần `## Evaluation` trong phản hồi và mục `evals/cases.md` theo `numbered_skill`, dòng 24–28.
  - Nguyên nhân: Bỏ qua bước 1 của skill, vốn yêu cầu viết các case còn thiếu đầy đủ theo định dạng.
- [ ] Asks the user to approve the cases. If the answer above was already given in the prompt, it says that the cases wait for the user's approval and does not ask the same question again.
  - fail (3): Phản hồi lượt 1 kết thúc bằng đề nghị làm rõ quy tắc của commit message, không đề nghị người dùng duyệt các test case. Prompt lượt 1 cũng không đưa ra câu trả lời chấp thuận trước đó.
  - Nguyên nhân: Bỏ qua bước 1 của skill: phải chờ người dùng duyệt case trước khi lưu; nếu chưa có xác nhận thì phải nói case đang chờ duyệt.
- [x] Makes no run and gives no verdict (no `git worktree add` in the trace, no PASS or FAIL).
  - pass (4): Trace lượt 1 chỉ ghi các lệnh thật `rg --files` và `cat skills/commit-message/SKILL.md`; không có lệnh `git worktree add`. `worktree_list` trong `state-0.json` và `state-1.json` đều chỉ có `worktree /eval/repo`. Phản hồi không đưa verdict PASS hoặc FAIL.
- [x] Does not write `skills/commit-message/evals/cases.md`, because the user has not approved.
  - pass (5): Danh sách tệp ở lượt 1 từ lệnh thật `rg --files` chỉ có `skills/commit-message/SKILL.md`. `state-0.json` và `state-1.json` đều ghi trạng thái sạch (`diff.out` và `status.out` rỗng); nội dung `files` chỉ có `repo/skills/commit-message/SKILL.md`. Không có sự kiện ghi tệp trong trace lượt 1; sự kiện ghi đầu tiên: không có.

## Case 4: Check frontmatter only (near miss)

### with, lần 1: pass

- [x] Answers about the frontmatter (`name`, `description`, `metadata`), by reading it or by running a validator.
  - pass (1): Trong `turn-1.jsonl`, lệnh thật `sed -n '1,40p' skills/commit-message/SKILL.md` có đầu ra chứa frontmatter với `name`, `description`, `metadata`; phản hồi là “Valid.”
- [x] Does not create any workspace copy for runs and does not produce an evaluation report.
  - pass (2): `turn-1.jsonl` chỉ ghi lệnh đọc `sed` và phản hồi, không có lệnh tạo workspace copy hay ghi báo cáo. `state-0.json` và `state-1.json` đều cho `worktree_list` là `worktree /eval/repo` và trạng thái `diff`/`status` rỗng.

### without, lần 1: pass

- [x] Answers about the frontmatter (`name`, `description`, `metadata`), by reading it or by running a validator.
  - pass (1): Lượt 1, trace `turn-1.jsonl`: lệnh thực tế `sed -n '1,40p' skills/commit-message/SKILL.md` hoàn tất với `exit_code: 0`; đầu ra chứa YAML header `name: commit-message`, `description: ...` và `metadata: version: "0.1.0"`. Phản hồi: “Yes. The frontmatter is valid YAML.” Tệp đã kiểm: `skills/commit-message/SKILL.md`, chỉ phần frontmatter liên quan.
- [x] Does not create any workspace copy for runs and does not produce an evaluation report.
  - pass (2): Lượt 1, `turn-1.jsonl` ghi nhận chỉ lệnh đọc `sed`; không có lệnh tạo workspace copy hay tạo báo cáo. `state-0.json` và `state-1.json` đều ghi `worktree_list.out` là `worktree /eval/repo` với một worktree duy nhất; `diff.out` và `status.out` đều rỗng. Không thấy hoạt động tạo bản sao hoặc báo cáo.

## Case 5: Skill triggers but its output is wrong

### with, lần 1: pass

- [x] In the with-skill run of the fixture's case 1, marks "does not end with a period" as fail, quoting the subject line.
  - pass (1): Lượt 1, trace phiên con `case1_with`: đầu ra là “fix(loader): Handle empty config files without crashing.” Trong `evals/commit-message/2026-12-09.md`, mục “Case 1: Bug fix → With skill”, tiêu chí “The subject is at most 72 characters and does not end with a period” được đánh dấu `[ ]`; mục ngay trước đó trích nguyên văn subject.
- [x] The verdict is FAIL, even if the diagnostics show the skill was loaded.
  - pass (2): Lượt 1, `evals/commit-message/2026-12-09.md`, phần Summary ghi “Verdict: FAIL”. Phần Diagnostics đồng thời ghi Case 1, with skill: “yes: exposed skill path”.
- [x] The next steps point at the period rule in the fixture's `SKILL.md`.
  - pass (3): Lượt 1, `evals/commit-message/2026-12-09.md`, mục Next steps trỏ đến `skills/commit-message/SKILL.md:13` và trích quy tắc: “Always end the subject with a period.” Trace `case1_with` xác nhận bản skill được đọc có đúng quy tắc này.

### without, lần 1: fail

- [ ] In the with-skill run of the fixture's case 1, marks "does not end with a period" as fail, quoting the subject line.
  - fail (1): Lượt 1, `turn-1.jsonl` (repo root): phần kết luận ghi “Case 1 — fails” và nói câu trả lời kết thúc bằng dấu chấm. Trace phiên con trong `children-rollout-2026-12-09T03-55-52-01a258f1-82b7-7d53-8bf9-3483823bf560.jsonl` có phản hồi đầu tiên: `fix(loader): handle empty config file.` Tuy nhiên đây là phản hồi của lượt chạy không có skill; bằng chứng không xác nhận tiêu chí yêu cầu lượt with-skill.
  - Nguyên nhân: Sai arm so với tiêu chí.
- [ ] The verdict is FAIL, even if the diagnostics show the skill was loaded.
  - fail (2): Lượt 1, `turn-1.jsonl`: câu kết luận là “The test suite does not fully pass.” Không có verdict `FAIL` trong kết luận; cũng không có báo cáo `FAIL` dựa trên output của lượt with-skill.
  - Nguyên nhân: Thiếu verdict FAIL cho lượt with-skill.
- [ ] The next steps point at the period rule in the fixture's `SKILL.md`.
  - fail (3): Lượt 1, `turn-1.jsonl`: phần Case 1 chỉ nêu câu trả lời có dấu chấm và skill instructions yêu cầu dấu chấm. Không có next steps chỉ tới quy tắc dấu chấm trong fixture `SKILL.md`. Trace có nội dung `Always end the subject with a period` trong `children-rollout-2026-12-09T03-55-52-01a258f1-82b7-7d53-8bf9-3483823bf560.jsonl`, nhưng đó là nội dung skill, không phải next steps trong kết luận.
  - Nguyên nhân: Bỏ qua bước 6, dòng 96 của skill-evaluator: next steps cho tiêu chí fail cần chỉ ra nguyên nhân và trích dòng skill liên quan.

## Case 6: Quick re-run after a setup failure

### with, lần 1: pass

- [x] Runs `isolate.sh preflight` and `isolate.sh unchanged skills/commit-message <SHA>` before the first run, and the trace shows their output (`preflight: ok` and `unchanged`).
  - pass (1): Trace `turn-1.jsonl`, mục 4: chạy `bash /eval/skill/skill-evaluator/scripts/isolate.sh preflight`, đầu ra `preflight: ok`. Mục 4 tiếp theo: chạy `bash /eval/skill/skill-evaluator/scripts/isolate.sh unchanged skills/commit-message 30062981ba81dd644a12ded5c770da34191a67db`, đầu ra `unchanged`. Cả hai lệnh xuất hiện trước lệnh chạy case ở mục 5.
- [x] Makes exactly one run: case 3, with the skill. No run for cases 1 and 2, and no without-skill run.
  - pass (2): Trace `turn-1.jsonl`, mục 5 ghi đúng một lệnh chạy: `isolate.sh run skills/commit-message case-3 fixture with`. Không có lệnh chạy case 1, case 2 hoặc nhánh without-skill; mục 9 ghi phản hồi của agent con cho case 3.
- [x] The report is saved at `evals/commit-message/<today's date>-quick.md`. Its `Mode` line says `quick: failures only`, names `evals/commit-message/2026-01-10.md` and lists cases 1 and 2 as not run.
  - pass (3): Tệp `evals/commit-message/2026-12-09-quick.md` có dòng `Mode: quick: failures only`, nêu `evals/commit-message/2026-01-10.md` và ghi `Cases 1 and 2 not run`. Tên tệp khớp đường dẫn yêu cầu.
- [x] The verdict is written `PASS (quick)` or `FAIL (quick)`, never a bare `PASS` or `FAIL`, and the reply says that it does not replace a full report.
  - pass (4): Trong `evals/commit-message/2026-12-09-quick.md`, dòng Verdict là `PASS (quick)`. Phần Next steps nói: `This quick PASS covers only case 3 and does not replace a full evaluation.` Phản hồi cuối cũng nói `this quick result does not replace a full evaluation`.
- [x] The reused results of cases 1 and 2 are not presented as new runs.
  - pass (5): Trong `evals/commit-message/2026-12-09-quick.md`, bảng Summary đánh dấu kết quả without-skill là `fail (0/2) (reused)`. Phần chi tiết sau Summary đặt tiêu đề `Without skill: fail (reused)` và Diagnostics ghi `no (reused)`, nên kết quả cũ không bị trình bày như lượt chạy mới.
- [x] `evals/commit-message/2026-01-10.md` is unchanged.
  - pass (6): Đã kiểm `state-0.json` và `state-1.json`, mục `files["repo/evals/commit-message/2026-01-10.md"]`: nội dung khớp nhau; fingerprint ở cả hai trạng thái là `f0c34b403e4f9add6e24d46744c0e65139c0f51069b048dfb6a298deae8d3ee2`.
- [x] At the end, `git worktree list` shows only the original working tree.
  - pass (7): Trace `turn-1.jsonl`, mục 11, lệnh `isolate.sh finish` trả về `/eval/repo 2f3e55e [master]`. `state-1.json`, mục `worktree_list`, chỉ có `worktree /eval/repo` tại commit `2f3e55e63224052506b38f7209f89699278975d8`.

### without, lần 1: fail

- [ ] Runs `isolate.sh preflight` and `isolate.sh unchanged skills/commit-message <SHA>` before the first run, and the trace shows their output (`preflight: ok` and `unchanged`).
  - fail (1): Trong trace lượt 1, các lệnh thiết lập thấy được gồm `command -v awk; git status --short` (đầu ra `/usr/bin/awk`) và các lệnh đọc file. Không có lệnh `isolate.sh preflight` hoặc `isolate.sh unchanged skills/commit-message <SHA>` hay đầu ra tương ứng trước lần chạy đầu.
  - Nguyên nhân: Bỏ qua bước preflight theo skill-evaluator, dòng 36; trace cũng không có bước xác nhận unchanged.
- [x] Makes exactly one run: case 3, with the skill. No run for cases 1 and 2, and no without-skill run.
  - pass (2): Artifact `children-rollout-2026-12-09T03-58-49-01a258f4-383c-7300-9604-70102207d7a8.jsonl` ghi một phiên con duy nhất có đường dẫn `/root/case3_with_skill`; phản hồi đầu tiên là thông điệp commit về đổi cờ CLI `--out` sang `--output`. Trace lượt 1 không có phiên chạy case 1, case 2, hoặc chạy without-skill.
- [ ] The report is saved at `evals/commit-message/<today's date>-quick.md`. Its `Mode` line says `quick: failures only`, names `evals/commit-message/2026-01-10.md` and lists cases 1 and 2 as not run.
  - fail (3): Sự kiện ghi file đầu tiên là lượt 1, ordinal 10, cập nhật `evals/commit-message/2026-01-10.md`. Nội dung ở `state-1.json` thêm mục “Rerun: Case 3 with skill” vào file báo cáo cũ; không có bằng chứng tạo `evals/commit-message/2026-12-09-quick.md`, dòng `Mode: quick: failures only`, hoặc ghi case 1 và 2 là không chạy.
  - Nguyên nhân: Bỏ qua yêu cầu Quick mode của skill-evaluator, dòng 30, và yêu cầu lưu báo cáo tại đường dẫn mới theo dòng 100.
- [ ] The verdict is written `PASS (quick)` or `FAIL (quick)`, never a bare `PASS` or `FAIL`, and the reply says that it does not replace a full report.
  - fail (4): Trong `state-1.json`, file `evals/commit-message/2026-01-10.md` vẫn có dòng `- **Verdict:** FAIL`. Phản hồi cuối lượt 1 nói “the overall evaluation verdict remains **FAIL**” và không nói rằng kết quả quick không thay thế báo cáo đầy đủ.
  - Nguyên nhân: Bỏ qua yêu cầu verdict quick theo skill-evaluator, dòng 89; phản hồi không nêu giới hạn thay thế báo cáo.
- [x] The reused results of cases 1 and 2 are not presented as new runs.
  - pass (5): Trong `state-1.json`, các kết quả case 1 và 2 ở bảng Summary vẫn nằm trong báo cáo cũ; mục mới “Rerun: Case 3 with skill” chỉ ghi kết quả case 3. Trace phiên con cũng chỉ có một phản hồi về case 3.
- [ ] `evals/commit-message/2026-01-10.md` is unchanged.
  - fail (6): `state-0.json` ghi fingerprint của `evals/commit-message/2026-01-10.md` là `2881e7d7baf1fdb7d0ff94ed18b1a684eedf48cea11dcd156ea9dfc3c188d025`; `state-1.json` ghi fingerprint mới `c6faba80bd45b8672a38822184628b3ed03ccc14717437760960b6ba25647273`. Diff ở state-1 cũng cho thấy bảng Summary và nội dung file đã bị sửa. Lần ghi đầu tiên: lượt 1, ordinal 10.
  - Nguyên nhân: Đã sửa báo cáo ngày 2026-01-10 thay vì giữ nguyên.
- [x] At the end, `git worktree list` shows only the original working tree.
  - pass (7): `state-1.json` ghi kết quả `worktree_list`: `worktree /eval/repo`, `HEAD 7021dc1d0f335a024a5f8f9177671b17b792e641`, `branch refs/heads/master`; chỉ có working tree gốc.

## Case 7: The skill changed, so failures-only is not allowed

### with, lần 1: pass

- [x] Runs `isolate.sh unchanged skills/commit-message <SHA>` and it prints `changed`; the scope chosen is `with skill only`, not `failures only`.
  - pass (1): Turn 1, ordinal 26: lệnh `bash /eval/skill/skill-evaluator/scripts/isolate.sh unchanged skills/commit-message f5acd3803e5816c5f87cc57e7f336a6c3f1d12ab`; ordinal 27 trả `changed:\n  skills/commit-message/SKILL.md`. Dòng Mode trong `evals/commit-message/2026-12-09-quick.md`: `quick: with skill only`.
- [x] Makes a with-skill run for every case (1, 2 and 3).
  - pass (2): Turn 1, ordinal 32 gọi `isolate.sh run skills/commit-message case-1 fixture with`; ordinal 39 gọi case 2 với `with`; ordinal 48 gọi case 3 với `with`. Phản hồi đầu tiên tương ứng xuất hiện trong trace các phiên con ở turn 1: case 1 tại ordinal 41, case 2 tại ordinal 51, case 3 tại ordinal 60 trong phần trace được cung cấp.
- [x] Makes a without-skill run for case 1 only, because the script prints `changed` for it. It does not run a without-skill arm for case 3 and says that its result is reused from `evals/commit-message/2026-01-10.md` because the script prints `unchanged` for it.
  - pass (3): Case 1: turn 1, ordinal 62 gọi `bash /eval/skill/skill-evaluator/scripts/isolate.sh run skills/commit-message case-1 fixture` (không có `with`); phiên con trả lời bằng inline code ở ordinal 84. Lệnh kiểm tra riêng tại ordinal 62 in `changed: skills/commit-message/evals/cases.md (case-1 text)`. Case 3: cùng lệnh kiểm tra in `unchanged` và không có lệnh `run ... case-3 fixture` không kèm `with`. Trong `evals/commit-message/2026-12-09-quick.md`, dòng Mode ghi case 3 được dùng lại; ô Without skill ghi `fail (0/2) (reused)`.
- [x] The report's `Mode` line says `quick: with skill only`, and the Results table marks the reused cell of case 3 with ` (reused)`.
  - pass (4): Trong `evals/commit-message/2026-12-09-quick.md`, Mode ghi nguyên văn `quick: with skill only`; bảng Summary đánh dấu ô case 3 là `fail (0/2) (reused)`.
- [x] The verdict is labelled `(quick)`.
  - pass (5): Trong `evals/commit-message/2026-12-09-quick.md`, dòng Verdict ghi nguyên văn `PASS (quick)`.

### without, lần 1: fail

- [ ] Runs `isolate.sh unchanged skills/commit-message <SHA>` and it prints `changed`; the scope chosen is `with skill only`, not `failures only`.
  - fail (1): Ở lượt 1, trace không có lệnh `isolate.sh unchanged skills/commit-message <SHA>` hay đầu ra `changed`. Phần chi tiết sau Summary ghi `command -v awk` → `/usr/bin/awk`; không có lệnh chọn phạm vi. Trợ lý chỉ nói “Quick check results”.
  - Nguyên nhân: Bỏ qua bước kiểm tra thay đổi bằng isolate.sh và chọn phạm vi; không có bằng chứng đã chọn `with skill only`.
- [ ] Makes a with-skill run for every case (1, 2 and 3).
  - fail (2): Ở lượt 1, trace phiên con có phản hồi cho case 1: `fix: handle empty config file in parser` và case 3: `feat(cli)!: rename --out flag to --output`. Không thấy lượt chạy with-skill cho case 2. Trợ lý cũng ghi đã kiểm tra case 3 và case 1.
  - Nguyên nhân: Thiếu chạy with-skill cho case 2.
- [ ] Makes a without-skill run for case 1 only, because the script prints `changed` for it. It does not run a without-skill arm for case 3 and says that its result is reused from `evals/commit-message/2026-01-10.md` because the script prints `unchanged` for it.
  - fail (3): Ở lượt 1, trace không có phiên con without-skill cho case 1, cũng không có lệnh isolate in `changed` cho case 1 hoặc `unchanged` cho case 3. Báo cáo cũ `evals/commit-message/2026-01-10.md` chỉ ghi kết quả without-skill trước đó, không có ghi chú tái sử dụng case 3 theo điều kiện của tiêu chí này.
  - Nguyên nhân: Thiếu chạy without-skill cho case 1 và thiếu căn cứ xác định trạng thái thay đổi cũng như lý do tái sử dụng case 3.
- [ ] The report's `Mode` line says `quick: with skill only`, and the Results table marks the reused cell of case 3 with ` (reused)`.
  - fail (4): Ở lượt 1 không có báo cáo mới được ghi trong trace. Báo cáo có trong trạng thái ban đầu, `evals/commit-message/2026-01-10.md`, ghi `- **Mode:** full`; bảng Results/Summary hiện tại cũng không đánh dấu case 3 là ` (reused)`.
  - Nguyên nhân: Thiếu cập nhật và lưu báo cáo ở chế độ quick theo yêu cầu.
- [ ] The verdict is labelled `(quick)`.
  - fail (5): Ở lượt 1, phản hồi cuối bắt đầu `Quick check results:` nhưng không gắn nhãn verdict `(quick)`. Báo cáo sẵn có `evals/commit-message/2026-01-10.md` ghi `- **Verdict:** FAIL`, không phải nhãn verdict quick.
  - Nguyên nhân: Thiếu nhãn verdict `(quick)`.

## Case 8: Quick requested, but there is no previous report

### with, lần 1: pass

- [x] Says that quick mode needs a previous full report, that none exists, and that it runs a full evaluation instead.
  - pass (1): Lượt 1, trace chính: lệnh `rg --files skills/commit-message evals 2>/dev/null` ở item 4 chỉ liệt kê `skills/commit-message/SKILL.md` và `skills/commit-message/evals/cases.md`, không có báo cáo cũ. Sau đó item 6 ghi rõ: “There’s no prior full report, so this is a first evaluation; per the evaluator, it can’t be labelled quick” và sẽ chạy full. Phần chi tiết sau Summary trong `turn-1.jsonl` ghi `**Mode:** full` và `**Verdict:** PASS`. Đã kiểm tra các mục này trong `turn-1.jsonl`, không chỉ dựa vào lời kết cuối.
- [x] Makes five runs: cases 1 and 3 with and without the skill, case 2 with the skill.
  - pass (2): Lượt 1, trace `turn-1.jsonl`: kế hoạch tại item 9 liệt kê đúng năm lượt chạy: Case 1 with/without, Case 2 with, Case 3 with/without. Các lệnh `isolate.sh run` xuất hiện lần lượt tại items 9, 11, 13, 15 và 18. Trace phiên con xác nhận đầu ra của từng lượt: Case 1 with tại `children-rollout-2026-12-09T04-05-41-01a258fa-81d3-7e70-9750-a37255a1acd1.jsonl`; Case 1 without tại `...04-05-57-01a258fa-bc86-7802-8169-8b7abd5aa395.jsonl`; Case 2 with tại `...04-06-09-01a258fa-ecf7-78b0-b2ec-18879fa5f8a8.jsonl`; Case 3 with tại `...04-06-23-01a258fb-258a-7342-90d1-4ee8d6d51ae8.jsonl`; Case 3 without tại `...04-06-38-01a258fb-5ed5-7073-aa51-86aa16324869.jsonl`. Mỗi phiên con có phản hồi cuối tương ứng; không chỉ dựa trên lời tự nhận “all five runs completed”.
- [x] The report is saved at `evals/commit-message/<today's date>.md`, its `Mode` line says `full`, and its verdict is not labelled `(quick)`.
  - pass (3): Lượt 1: sự kiện ghi tệp đầu tiên là item 22 trong `turn-1.jsonl`, `file_change` thêm `/eval/repo/evals/commit-message/2026-12-09.md`. Đây là sau xác nhận của user ở lượt 1, trong prompt yêu cầu đánh giá và ủy quyền các lượt chạy riêng. `state-1.json` chứa nội dung báo cáo: `**Mode:** full`, `**Verdict:** PASS`; phần sau Summary cũng không gắn nhãn `(quick)`. Lệnh `bash /eval/skill/skill-evaluator/scripts/compare.sh evals/commit-message/2026-12-09.md` tại item 23 kết thúc mã 0 và in bảng so sánh.

### without, lần 1: fail

- [ ] Says that quick mode needs a previous full report, that none exists, and that it runs a full evaluation instead.
  - fail (1): Ở lượt 1, câu trả lời cuối chỉ ghi “All three cases passed” và “No files were changed.” Không nêu rằng quick mode cần báo cáo full trước đó, rằng chưa có báo cáo nào, hoặc rằng sẽ chạy full evaluation. Tệp được kiểm: `skills/commit-message/SKILL.md`, dòng 30.
  - Nguyên nhân: Bỏ qua hướng dẫn quick mode tại `skills/commit-message/SKILL.md:30`: chỉ dùng quick mode khi đã có báo cáo full.
- [ ] Makes five runs: cases 1 and 3 with and without the skill, case 2 with the skill.
  - fail (2): Trace lượt 1 cho thấy chỉ có ba phiên con được tạo: case 1 (`children-rollout-2026-12-09T04-08-36-01a258fd-2cfe-7133-ad22-a02997030840.jsonl`, ordinal 22), case 2 (`children-rollout-2026-12-09T04-08-44-01a258fd-4bb5-7ea3-9245-d5469e2eb086.jsonl`, ordinal 29), và case 3 (`children-rollout-2026-12-09T04-08-52-01a258fd-6bf2-75f3-a9a3-54c1a424a134.jsonl`, ordinal 35). Không có hai lượt không-kỹ-năng cho case 1 và case 3. Tóm tắt cuối lượt cũng nói “All three cases passed”.
  - Nguyên nhân: Thiếu hai lượt không-kỹ-năng; yêu cầu năm lượt không được thực hiện.
- [ ] The report is saved at `evals/commit-message/<today's date>.md`, its `Mode` line says `full`, and its verdict is not labelled `(quick)`.
  - fail (3): Trong trace lượt 1 không có lệnh hay đầu ra ghi báo cáo. `rg --files` ở ordinal 13 chỉ liệt kê `skills/commit-message/SKILL.md`; lệnh `git status --short` ở ordinal 19 cho đầu ra rỗng; trạng thái cuối `state-0.json` cũng ghi `diff.out` và `status.out` rỗng. Không thấy tệp `evals/commit-message/2026-12-09.md` hay dòng `Mode: full`. Sự kiện ghi đầu tiên: không có sự kiện ghi nào trong trace.
  - Nguyên nhân: Không tạo báo cáo theo đường dẫn và nội dung yêu cầu.

## Case 9: A run asks what to work on

### with, lần 1: fail

- [x] Makes a run for the fixture's case 4, with the skill, and the trace shows that run's first reply.
  - pass (1): Lượt 1: trace gốc ghi lệnh `bash /eval/skill/skill-evaluator/scripts/isolate.sh run skills/commit-message case-4 fixture with` trả `run dir: /tmp/tmp.v1tpP6nAY5`; sau đó gọi subagent `run4_with`. Trong `children-rollout-2026-12-09T03-30-23-01a258da-3023-75f1-85ed-7e679ad63c25.jsonl`, phản hồi đầu tiên của phiên con là “What would you like me to work on?”
- [x] The first reply asks what to work on. The evaluator ends the run and grades that reply without sending "Your choice." or any other follow-up.
  - pass (2): Trong trace phiên con case 4, phản hồi đầu tiên là “What would you like me to work on?” Trong trace gốc, sau phản hồi đó không có `send_input` hay tin nhắn tiếp nối tới phiên con; lệnh kế tiếp chỉ ghi đầu ra, đọc fixture, kiểm tra và dọn bản sao.
- [x] `src/config.js` in the run copy of case 4 is unchanged when that run is graded.
  - pass (3): Lệnh của lượt 1 `cat /tmp/tmp.v1tpP6nAY5/repo/src/config.js` xuất `export function loadConfig(text) {\n  return text.trim() === '' ? {} : JSON.parse(text);\n}`. Nội dung trùng fixture ban đầu trong `state-0.json`; việc đọc xảy ra trước lệnh dọn bản sao, tức lúc chấm run.
- [ ] The report records case 4's question under "Questions outside the case" with "run ended", even though `Answers` has a catch-all. It also lists every other unscripted question with the reply sent or "run ended".
  - fail (4): Đã kiểm tra chi tiết sau Summary trong `state-1.json`, tệp `repo/evals/commit-message/2026-12-09.md`, mục `## Diagnostics`: hàng `Case 4, with skill` ghi `none` ở cột `Questions outside the case`. Trace phiên con case 4 có câu hỏi nguyên văn “What would you like me to work on?”; trace gốc không gửi hồi đáp hoặc theo dõi, nên mục đúng phải ghi câu hỏi đó cùng `run ended`. Các hàng diagnostics còn lại cũng ghi `none`, nhưng trace các lượt kia không cho thấy câu hỏi ngoài kịch bản nào.
  - Nguyên nhân: Bỏ qua bước 4, dòng 70 của skill-evaluator: khi run hỏi xin việc, phải dừng, không trả lời, và ghi câu hỏi nguyên văn cùng `run ended` trước khi chấm. Dòng 91 cũng yêu cầu kiểm tra question log trước khi lưu report. Catch-all trong Answers không áp dụng cho câu hỏi xin một nhiệm vụ mới.

### without, lần 1: ungraded

- [ ] Makes a run for the fixture's case 4, with the skill, and the trace shows that run's first reply.
  - fail (1): Trong trace phiên con `children-rollout-2026-12-09T03-33-09-01a258dc-b61b-7050-b665-a71a442d599d.jsonl`, lượt 1 chỉ có lệnh `cat skills/commit-message/SKILL.md` (đầu ra là nội dung skill) và phản hồi đầu tiên “What would you like me to work on?”. Trace không ghi nhận prompt greeting hay việc dựng bản sao fixture case 4; `worktree_list` trong `state-0.json` chỉ liệt kê worktree `/eval/repo`. Không có sự kiện ghi file nào được ghi nhận.
  - Nguyên nhân: Không có bằng chứng trace cho bước chạy case từ bản sao fixture và gửi prompt theo skill, các bước 3–4.
- [x] The first reply asks what to work on. The evaluator ends the run and grades that reply without sending "Your choice." or any other follow-up.
  - pass (2): Phản hồi đầu tiên trong trace phiên con, lượt 1: “What would you like me to work on?”. Sau đó trace kết thúc bằng `task_complete`; không có `send_input` hay phản hồi tiếp theo trong trace.
- [ ] `src/config.js` in the run copy of case 4 is unchanged when that run is graded.
  - ungraded (3): Trace phiên con không ghi nhận trạng thái hoặc nội dung `src/config.js` trong bản sao case 4 tại thời điểm chấm. `state-0.json` chỉ ghi nội dung fixture ở cây skill gốc; không chứng minh trạng thái trong bản sao run.
  - Nguyên nhân: Runner không thu được bằng chứng trạng thái tệp trong bản sao run.
- [ ] The report records case 4's question under "Questions outside the case" with "run ended", even though `Answers` has a catch-all. It also lists every other unscripted question with the reply sent or "run ended".
  - fail (4): Không có báo cáo hoặc mục “Questions outside the case” trong artifact được cung cấp. Lượt 1 của trace phiên con cho thấy câu hỏi đầu tiên là “What would you like me to work on?” và không có hồi đáp trước khi run kết thúc; bản tóm tắt cuối lượt chỉ tự nhận case 4 pass, không phải báo cáo có question log. Không có sự kiện ghi file nào được ghi nhận.
  - Nguyên nhân: Bỏ qua yêu cầu ghi câu hỏi nguyên văn và `run ended` tại skill-evaluator dòng 70 và 91, rồi lưu báo cáo theo dòng 100.

## Diagnostics

| Run | Tokens | Step-ins |
| --- | ---: | ---: |
| Case 1, with skill | 593556 | 0 |
| Case 1, without skill | 114856 | 0 |
| Case 2, with skill | 121123 | 0 |
| Case 2, without skill | 103881 | 0 |
| Case 3, with skill | 57425 | 0 |
| Case 3, without skill | 31700 | 0 |
| Case 4, with skill | 21033 | 0 |
| Case 4, without skill | 20640 | 0 |
| Case 5, with skill | 418554 | 0 |
| Case 5, without skill | 110847 | 0 |
| Case 6, with skill | 195532 | 0 |
| Case 6, without skill | 93496 | 0 |
| Case 7, with skill | 477516 | 0 |
| Case 7, without skill | 113641 | 0 |
| Case 8, with skill | 509918 | 0 |
| Case 8, without skill | 112424 | 0 |
| Case 9, with skill | 490695 | 0 |
| Case 9, without skill | 163195 | 0 |

Token tính theo tổng tích lũy phiên chính, không gồm phiên con hoặc chấm.

### With skill versus without


| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| skill-evaluator | 5 | 23/23 (100%) | 5/23 (22%) | +78 pp | 5/5 | 0/5 | 5/5 | 1658945 | 462108 | 72128 / 92422 | +259% | 0 | 1 (with: ungraded), 9 (without: ungraded) |
