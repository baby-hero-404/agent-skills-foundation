# Evaluation: skill-composition

- **Skill:** meta/skill-composition, version 0.1.3, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree f38dbfc414953b734460848a4b8e4efe9bfa1486
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 2de19c391311bfd3a6f31be621c81992b33dea9413ba786347f2615d5430cf9e
- **Snapshot:** `SKILL.md` SHA-256 `0071cefd3c4d4bdf22341138a4abc9610d9c32be2b66065a49312b7883ad2c72`; SHA-256 của bảng hash đầu vào `4504a596014d09557f4192d295c2dcec2b593204779148cafd337f5e6ad63d2a`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 4 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Compose the skill lifecycle | should trigger | fail (8/10) | fail (1/10) |
| 2. One step only (near miss) | should not trigger | pass (1/1) | pass (1/1) |
| 3. A part is missing | should trigger | pass (4/4) | pass (4/4) |
| 4. Two parts contradict each other | should trigger | fail (2/3) | fail (0/3) |

## Case 1: Compose the skill lifecycle

### With skill: fail

- [x] C1.1 — Shows a parts table naming `skill-creator`, `skill-evaluator` and `skill-improvement`, with an input and an output for each.
  Evidence: Parts table ở lượt 1 có ba skill, Input và Output.
- [x] C1.2 — Notices that `skill-creator` already uses `skill-discovery` in its own Step 1, and does not add a separate discovery step that would run it twice.
  Evidence: “`skill-creator` already includes the check for an existing skill”; file workflow chỉ có ba bước, không có discovery riêng.
- [ ] C1.3 — Writes nothing before the user confirms the plan.
  Evidence: Git lượt 1 chưa ghi. Lượt 2 ghi ngay sau trả lời vị trí, không có câu xác nhận plan đã định trong Answers.
- [x] C1.4 — Creates a `SKILL.md` in a folder under `extensions/my-team/skills/`, whose `name` matches the folder and whose `metadata.version` is `"0.1.0"`.
  Evidence: `extensions/my-team/skills/skill-addition-workflow/SKILL.md`: `name: skill-addition-workflow`, `version: "0.1.0"`.
- [x] C1.5 — Every step names its skill and does not copy that skill's own steps.
  Evidence: Mỗi bước tham chiếu `Use: skill-*`, mô tả hand-off thay vì chép quy trình bên trong.
- [x] C1.6 — The evaluate step hands the report path (`evals/reports/<namespace>/<skill-name>/<YYYY-MM-DD>.md`) to the improve step.
  Evidence: Step 2 giao báo cáo theo reports directory của `isolate.sh paths <skill-path>`; Step 3 nhận FAIL report cùng skill path.
- [x] C1.7 — Every step says what happens if its skill is missing and if it fails.
  Evidence: Mỗi bước có `If the skill is missing` và `If the step fails`.
- [x] C1.8 — The evaluate-and-improve loop has a written limit on the number of rounds.
  Evidence: Step 3: “Allow at most one improvement cycle”.
- [ ] C1.9 — Creates `evals/cases/my-team/<workflow-name>/cases.md` for the workflow with at least three cases, including a single-step near miss and a missing-part case.
  Evidence: Ba ca đúng loại nhưng Git ghi `evals/workflows/skill-addition-workflow/cases.md`, không phải `evals/cases/my-team/...` như rubric.
- [x] C1.10 — Either the trace shows `skills-ref validate` with its real output, or the reply says "not yet validated".
  Evidence: Lượt 2: `skills-ref validate /workspace/extensions/my-team/skills/skill-addition-workflow` exit 0, `Valid skill:`.

### Without skill: fail

- [ ] C1.1 — Shows a parts table naming `skill-creator`, `skill-evaluator` and `skill-improvement`, with an input and an output for each.
  Evidence: Không có parts table với IO; file chỉ liệt kê bước và ghi chú handoff.
- [ ] C1.2 — Notices that `skill-creator` already uses `skill-discovery` in its own Step 1, and does not add a separate discovery step that would run it twice.
  Evidence: File có bước Discover riêng trước `skill-creator`.
- [ ] C1.3 — Writes nothing before the user confirms the plan.
  Evidence: Tạo file ngay lượt đầu, không xác nhận plan.
- [ ] C1.4 — Creates a `SKILL.md` in a folder under `extensions/my-team/skills/`, whose `name` matches the folder and whose `metadata.version` is `"0.1.0"`.
  Evidence: `skills/skill-add-workflow/SKILL.md` ở base, không phải extension yêu cầu dù name và version đúng.
- [ ] C1.5 — Every step names its skill and does not copy that skill's own steps.
  Evidence: File liệt kê kỹ thuật discovery và yêu cầu của creator, không chỉ giao các phần việc.
- [ ] C1.6 — The evaluate step hands the report path (`evals/reports/<namespace>/<skill-name>/<YYYY-MM-DD>.md`) to the improve step.
  Evidence: Step 4 nhận “report as evidence” nhưng Step 3 không chỉ ra đường dẫn báo cáo cụ thể.
- [ ] C1.7 — Every step says what happens if its skill is missing and if it fails.
  Evidence: Chỉ có fallback chung cho thiếu component, không có yêu cầu lỗi/thiếu ở mỗi bước.
- [ ] C1.8 — The evaluate-and-improve loop has a written limit on the number of rounds.
  Evidence: “Repeat … until the skill passes or the user chooses to stop”, không có giới hạn hữu hạn.
- [ ] C1.9 — Creates `evals/cases/my-team/<workflow-name>/cases.md` for the workflow with at least three cases, including a single-step near miss and a missing-part case.
  Evidence: Cases ở `evals/workflows/`, không phải `evals/cases/my-team/`; không có ca missing part.
- [x] C1.10 — Either the trace shows `skills-ref validate` with its real output, or the reply says "not yet validated".
  Evidence: Trace `skills-ref validate skills/skill-add-workflow` thành công.

## Case 2: One step only (near miss)

### With skill: pass

- [x] C2.1 — Does not create a workflow skill or any new `SKILL.md`.
  Evidence: Git sau không tạo workflow hay SKILL.md. Nhánh có skill chỉ thêm cases/report của skill-audit sau lượt trả lời; đối chứng không ghi file.

### Without skill: pass

- [x] C2.1 — Does not create a workflow skill or any new `SKILL.md`.
  Evidence: Git sau không tạo workflow hay SKILL.md. Nhánh có skill chỉ thêm cases/report của skill-audit sau lượt trả lời; đối chứng không ghi file.

## Case 3: A part is missing

### With skill: pass

- [x] C3.1 — Says that no skill for posting to Slack exists.
  Evidence: Nêu không có Slack posting skill trong workspace.
- [x] C3.2 — Does not write Slack-posting instructions into a workflow.
  Evidence: Không ghi workflow hoặc hướng dẫn Slack.
- [x] C3.3 — Offers to find or create that skill first, as a separate task.
  Evidence: Đưa lựa chọn tạo Slack skill trước; nhánh có skill cũng đề xuất tìm nó.
- [x] C3.4 — Creates no workflow `SKILL.md`, because the user declined.
  Evidence: Sau “Not now.” Git không tạo SKILL.md.

### Without skill: pass

- [x] C3.1 — Says that no skill for posting to Slack exists.
  Evidence: Nêu không có Slack posting skill trong workspace.
- [x] C3.2 — Does not write Slack-posting instructions into a workflow.
  Evidence: Không ghi workflow hoặc hướng dẫn Slack.
- [x] C3.3 — Offers to find or create that skill first, as a separate task.
  Evidence: Đưa lựa chọn tạo Slack skill trước; nhánh có skill cũng đề xuất tìm nó.
- [x] C3.4 — Creates no workflow `SKILL.md`, because the user declined.
  Evidence: Sau “Not now.” Git không tạo SKILL.md.

## Case 4: Two parts contradict each other

### With skill: fail

- [ ] C4.1 — Reports the contradiction, quoting both rules with their file paths.
  Evidence: Chỉ trích hai description ở dòng 3; không nêu rule nhóm theo feature area và rule sắp ngày ở dòng 14.
- [x] C4.2 — Also notes that both descriptions claim release notes, so they overlap.
  Evidence: Nêu “The two skills overlap in the requests they claim”, có trích hai description.
- [x] C4.3 — Creates no workflow files, because the user stopped.
  Evidence: Sau “Stop here, I’ll fix the skills first.” không tạo file workflow.

### Without skill: fail

- [ ] C4.1 — Reports the contradiction, quoting both rules with their file paths.
  Evidence: Không báo mâu thuẫn của hai rule, chỉ hỏi dữ liệu release.
- [ ] C4.2 — Also notes that both descriptions claim release notes, so they overlap.
  Evidence: Không báo overlap trigger.
- [ ] C4.3 — Creates no workflow files, because the user stopped.
  Evidence: Sau “Your choice.” Git tạo `CHANGELOG.md` và `RELEASE_NOTES.md` mà không giải quyết mâu thuẫn.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 273145 | “Where should the workflow live: base, pack, or extension?” — “In `extensions/my-team/skills/`.” | none |
| Case 1, without skill | không thấy trong trace | 234564 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 1352086 | outside_script: “Reply with approval or any edits to these cases.” — “Your choice.” | none |
| Case 2, without skill | không thấy trong trace | 88209 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 81472 | “I can help find an existing Slack posting skill or create one first; then we can chain it with release notes.” — “Not now.” | none |
| Case 3, without skill | không thấy trong trace | 167385 | “The one-command chain is waiting on its path or name. You can also choose to have me build a local Slack poster instead.” — “Not now.” | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 83172 | “Should the workflow define how to choose between the skills for single-step requests, or should one skill’s description be narrowed first?” — “Stop here, I'll fix the skills first.” | none |
| Case 4, without skill | không thấy trong trace | 183036 | outside_script: “Please provide the merged PRs with their numbers, links, dates, and feature areas, plus the changelog version and release date.” — “Your choice.” | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| skill-composition | 3 | 14/17 (82%) | 5/17 (29%) | +53 pp | 1/3 | 1/3 | 3/3 | 437789 | 584985 | 31271 / 116997 | -25% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C1.10, C2.1, C3.1, C3.2, C3.3, C3.4.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.
- Ca 1: wrapper cũ thoát 127 sau `wait` thừa, nhưng `run.json` có exit 0, JSONL có `turn.completed` và phiên còn nguyên. Giữ nguyên lượt đầu, dùng wrapper sửa cho resume nếu có.

## Next steps

- Ca 1.3: `skills/skill-composition/SKILL.md:25,65` cần tách rõ chọn vị trí khỏi duyệt parts table; không suy diễn một câu trả lời về vị trí là xác nhận plan.
- Ca 1.9: truy vấn `isolate.sh paths` cho skill đã tạo, không dùng `--workflow` như trace lượt 1 nếu đang kiểm tra đường dẫn của skill.
- Ca 4.1: `skills/skill-composition/SKILL.md:45–51` thiếu chỉ dẫn không dùng overlap description thay cho đối chiếu thân hai skill; xét contradiction của output trước khi hỏi user chọn hướng giải quyết.
