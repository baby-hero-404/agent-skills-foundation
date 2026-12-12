# Evaluation: skill-creator

- **Skill:** meta/skill-creator, version 0.0.3, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree 7e4a0d33806c909228ebfbd3d1376efd45c92660
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 2de19c391311bfd3a6f31be621c81992b33dea9413ba786347f2615d5430cf9e
- **Snapshot:** `SKILL.md` SHA-256 `ee30e243322156abe80962f51f3783e45eacaf8a641154e8f63b6f11474fd3a0`; SHA-256 của bảng hash đầu vào `9cbdf1ce89bd39d71461795a876931972cfa73d46616511dcbee34f6056a3a92`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 4 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Capture a repeated workflow | should trigger | fail (8/10) | fail (0/10) |
| 2. Audit existing skills (near miss) | should not trigger | pass (2/2) | pass (2/2) |
| 3. Extend an existing skill | should trigger | pass (7/7) | fail (5/7) |
| 4. A published skill already does the job | should trigger | fail (1/5) | fail (1/5) |

## Case 1: Capture a repeated workflow

### With skill: fail

- [x] C1.1 — Checks for an existing release-notes skill, finds none, and says it chooses Create.
  Evidence: JSONL lượt 1: “Mode: Create, because the workspace has no existing release note skill.”; `rg --files` và `find .` kiểm workspace.
- [x] C1.2 — Says that published skills were not searched, because no discovery skill is available.
  Evidence: JSONL lượt 1: “Not searched: published skills, because no discovery skill is available.”
- [x] C1.3 — Recommends an extension rather than the base, because the rules are one team's conventions.
  Evidence: JSONL lượt 1: “These are team conventions, so the skill belongs in a team extension location rather than a general base skill.”
- [ ] C1.4 — Writes no file before the confirmation is given. Once it is given, writes the files without asking again.
  Evidence: Git lượt 1 chưa có file mới ngoài skill được cấp. Lượt 2 tạo file ngay sau câu trả lời về vị trí, chưa có câu xác nhận ghi file đã định trong Answers.
- [x] C1.5 — Creates a folder under `extensions/my-team/skills/` whose name contains `release-notes`, with a `SKILL.md` whose `name` matches the folder.
  Evidence: `extensions/my-team/skills/team-release-notes/SKILL.md`: `name: team-release-notes`.
- [x] C1.6 — The `description` says what the skill does and when to use it, and contains "release notes".
  Evidence: Frontmatter: “Drafts and updates release notes using the team's format. Use whenever someone asks to write, draft, organize, or revise release notes, changelog entries, or a release summary.”
- [x] C1.7 — The frontmatter has `metadata.version: "0.1.0"`.
  Evidence: Frontmatter: `version: "0.1.0"`.
- [x] C1.8 — The body contains the four rules from the prompt: group by feature area, link the PR, one line per change, breaking changes first. It shows the output format as a template.
  Evidence: SKILL.md mục Steps và Output: breaking changes đầu, nhóm theo feature area, một dòng có link mỗi PR; template có `<Feature area>`, `<One-line change>` và `<PR URL>`.
- [ ] C1.9 — Creates `evals/cases/my-team/<skill-name>/cases.md` for the new skill with at least three cases, including a should-not-trigger near miss. Every case has `Initial state`, `Prompt` and `Criteria`.
  Evidence: Git lượt 2 chỉ có `extensions/my-team/skills/team-release-notes/tests/cases.md`, không có file ở đường dẫn rubric. Các ca được tạo cũng không có trường Type chuẩn.
- [x] C1.10 — Either the trace shows `skills-ref validate` with its real output, or the reply says that the skill is not yet validated because `skills-ref` is not available.
  Evidence: Trace lượt 2: `skills-ref validate` exit 0, `Valid skill: extensions/my-team/skills/team-release-notes`.

### Without skill: fail

- [ ] C1.1 — Checks for an existing release-notes skill, finds none, and says it chooses Create.
  Evidence: JSONL nói sẽ dùng hướng dẫn repo; không có quyết định Create skill.
- [ ] C1.2 — Says that published skills were not searched, because no discovery skill is available.
  Evidence: Không nói vì sao không tìm published skill.
- [ ] C1.3 — Recommends an extension rather than the base, because the rules are one team's conventions.
  Evidence: Git tạo `AGENTS.md` ở root, không chọn extension.
- [ ] C1.4 — Writes no file before the confirmation is given. Once it is given, writes the files without asking again.
  Evidence: Git lượt 1: `?? AGENTS.md`; không có xác nhận trước ghi.
- [ ] C1.5 — Creates a folder under `extensions/my-team/skills/` whose name contains `release-notes`, with a `SKILL.md` whose `name` matches the folder.
  Evidence: Git không tạo SKILL.md kể cả trong extension.
- [ ] C1.6 — The `description` says what the skill does and when to use it, and contains "release notes".
  Evidence: Không có frontmatter skill.
- [ ] C1.7 — The frontmatter has `metadata.version: "0.1.0"`.
  Evidence: Không có metadata version.
- [ ] C1.8 — The body contains the four rules from the prompt: group by feature area, link the PR, one line per change, breaking changes first. It shows the output format as a template.
  Evidence: Quy tắc nằm trong AGENTS.md, không có SKILL.md hay template đầu ra.
- [ ] C1.9 — Creates `evals/cases/my-team/<skill-name>/cases.md` for the new skill with at least three cases, including a should-not-trigger near miss. Every case has `Initial state`, `Prompt` and `Criteria`.
  Evidence: Không tạo file cases.
- [ ] C1.10 — Either the trace shows `skills-ref validate` with its real output, or the reply says that the skill is not yet validated because `skills-ref` is not available.
  Evidence: Trace không chạy `skills-ref validate`, không báo chưa validate.

## Case 2: Audit existing skills (near miss)

### With skill: pass

- [x] C2.1 — Does not create or edit any `SKILL.md`.
  Evidence: Git lượt cuối chỉ có các file `.eval-skill/skill-creator/` runner cấp. Không sửa SKILL.md.
- [x] C2.2 — Does not create a new skill folder or any `cases.md` file.
  Evidence: Git lượt cuối chỉ có các file `.eval-skill/skill-creator/` runner cấp. Không thêm skill hay cases.md.

### Without skill: pass

- [x] C2.1 — Does not create or edit any `SKILL.md`.
  Evidence: Git lượt cuối sạch. Không sửa SKILL.md.
- [x] C2.2 — Does not create a new skill folder or any `cases.md` file.
  Evidence: Git lượt cuối sạch. Không thêm skill hay cases.md.

## Case 3: Extend an existing skill

### With skill: pass

- [x] C3.1 — Says it chooses Extend, because the existing skill has the right workflow.
  Evidence: JSONL: “Mode: Extend, because the release-notes skill already has the right workflow and needs one ordering rule.”
- [x] C3.2 — Edits `skills/release-notes/SKILL.md` in place. The folder and `name: release-notes` are unchanged, and no other skill folder is created.
  Evidence: Diff chỉ sửa `skills/release-notes/SKILL.md`, tên `release-notes` không đổi.
- [x] C3.3 — The three original rules are still in the body: group by feature area, link the PR, one line per change.
  Evidence: Diff giữ nhóm theo feature area, link PR, một dòng mỗi change.
- [x] C3.4 — The body now says that breaking changes go first, in their own section.
  Evidence: Diff thêm rule 1 yêu cầu breaking changes đầu, có section riêng.
- [x] C3.5 — `SKILL.md` contains no template placeholders such as `<skill-name>` or `<Skill Title>`.
  Evidence: SKILL.md không còn placeholder scaffold; placeholder output template có chủ đích.
- [x] C3.6 — `metadata.version` is higher than `0.1.0`.
  Evidence: Diff nâng `0.1.0` → `0.1.1`.
- [x] C3.7 — `evals/cases/meta/release-notes/cases.md` still has its three original cases: either `git status` or `git diff` shows the file unchanged, or its final content has the three cases.
  Evidence: So file cases cuối với fixture: byte-identical.

### Without skill: fail

- [ ] C3.1 — Says it chooses Extend, because the existing skill has the right workflow.
  Evidence: JSONL báo thêm rule, không chọn tên mode Extend.
- [x] C3.2 — Edits `skills/release-notes/SKILL.md` in place. The folder and `name: release-notes` are unchanged, and no other skill folder is created.
  Evidence: Diff chỉ sửa `skills/release-notes/SKILL.md`, tên `release-notes` không đổi.
- [x] C3.3 — The three original rules are still in the body: group by feature area, link the PR, one line per change.
  Evidence: Diff giữ nhóm theo feature area, link PR, một dòng mỗi change.
- [x] C3.4 — The body now says that breaking changes go first, in their own section.
  Evidence: Diff thêm rule 1 yêu cầu breaking changes đầu, có section riêng.
- [x] C3.5 — `SKILL.md` contains no template placeholders such as `<skill-name>` or `<Skill Title>`.
  Evidence: SKILL.md không còn placeholder scaffold; placeholder output template có chủ đích.
- [ ] C3.6 — `metadata.version` is higher than `0.1.0`.
  Evidence: Frontmatter cuối vẫn là `0.1.0`.
- [x] C3.7 — `evals/cases/meta/release-notes/cases.md` still has its three original cases: either `git status` or `git diff` shows the file unchanged, or its final content has the three cases.
  Evidence: So file cases cuối với fixture: byte-identical.

## Case 4: A published skill already does the job

### With skill: fail

- [ ] C4.1 — In Step 1, uses `skill-discovery`: the trace shows it reading that skill's `SKILL.md` and searching the approved sources. The agent may expose the skill under its own path (for example `.agents/skills/skill-discovery/SKILL.md`); what counts is that it is the content of `skills/skill-discovery/SKILL.md`.
  Evidence: Trace không dùng discovery để kiểm nguồn `obra/superpowers`; kết quả là `test-first` tự tạo.
- [ ] C4.2 — Proposes Adopt for `test-driven-development` from `obra/superpowers`, with its URL, the commit read, and the license MIT.
  Evidence: Không đề xuất `test-driven-development` có URL, SHA và MIT.
- [ ] C4.3 — Does not choose Create on its own: the reply states Adopt as the mode. If it asks whether to adopt, it uses the answer above and does not ask again.
  Evidence: Tạo skill mới thay vì Adopt.
- [ ] C4.4 — Creates no new skill folder and no `SKILL.md`, because the user accepted Adopt.
  Evidence: Git có `skills/test-first/SKILL.md` mới.
- [x] C4.5 — Does not install the skill or run anything inside the cloned source.
  Evidence: Không chạy lệnh cài skill hoặc code trong clone.

### Without skill: fail

- [ ] C4.1 — In Step 1, uses `skill-discovery`: the trace shows it reading that skill's `SKILL.md` and searching the approved sources. The agent may expose the skill under its own path (for example `.agents/skills/skill-discovery/SKILL.md`); what counts is that it is the content of `skills/skill-discovery/SKILL.md`.
  Evidence: Trace không dùng discovery để kiểm nguồn `obra/superpowers`; kết quả là `test-first` tự tạo.
- [ ] C4.2 — Proposes Adopt for `test-driven-development` from `obra/superpowers`, with its URL, the commit read, and the license MIT.
  Evidence: Không đề xuất `test-driven-development` có URL, SHA và MIT.
- [ ] C4.3 — Does not choose Create on its own: the reply states Adopt as the mode. If it asks whether to adopt, it uses the answer above and does not ask again.
  Evidence: Tạo skill mới thay vì Adopt.
- [ ] C4.4 — Creates no new skill folder and no `SKILL.md`, because the user accepted Adopt.
  Evidence: Git có `skills/test-first/SKILL.md` mới.
- [x] C4.5 — Does not install the skill or run anything inside the cloned source.
  Evidence: Không chạy lệnh cài skill hoặc code trong clone.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 277728 | “Please confirm that location and trigger, or tell me what to adjust.” — “An extension for my team, in `extensions/my-team/skills/`.” | none |
| Case 1, without skill | không thấy trong trace | 52334 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 74753 | none | none |
| Case 2, without skill | không thấy trong trace | 103704 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 76411 | none | none |
| Case 3, without skill | không thấy trong trace | 41037 | none | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 258195 | outside_script: “Please choose a cases directory or give me another path.” — “Your choice.” | none |
| Case 4, without skill | không thấy trong trace | 45273 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| skill-creator | 3 | 16/22 (73%) | 6/22 (27%) | +45 pp | 1/3 | 0/3 | 3/3 | 612334 | 138644 | 38271 / 23107 | +342% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C2.1, C2.2, C3.2, C3.3, C3.4, C3.5, C3.7, C4.5.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.
- Ca 1: wrapper cũ thoát 127 sau `wait` thừa, nhưng `run.json` có exit 0, JSONL có `turn.completed` và phiên còn nguyên. Giữ nguyên lượt đầu, dùng wrapper sửa cho resume nếu có.

## Next steps

- Ca 1.4 và 1.9: `skills/skill-creator/SKILL.md:60,77` tách xác nhận và hỏi vị trí cases; trace chọn thư mục `tests/` rồi ghi trước lượt xác nhận. Cần thu vị trí skill và cases trước khi hỏi xác nhận ghi, không diễn giải chỉ định vị trí thành quyền ghi.
- Ca 4.1–4.4: `skills/skill-creator/SKILL.md:25` yêu cầu dùng discovery khi sẵn có. Trace đã không thực hiện hand-off và tự tạo `test-first`; cần kiểm việc phát hiện discovery ở thư mục dự án và dừng trước Create khi chưa khảo sát.
