# Evaluation: skill-improvement

- **Skill:** meta/skill-improvement, version 0.2.4, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit , tree uncommitted
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 6f3ab84b959c161852b45efc0bb6cea7018d76b7407a4687a71b64a9bcff7334
- **Snapshot:** `SKILL.md` SHA-256 `175fbf800c85abc8fee2a98496521a8e32f6f5a7e529fa5af422d4deda184164`; SHA-256 của bảng hash đầu vào `7681a4755535c8018f0c3549c9a2fd9ed6e33589f03ea17d386ec84ca3d53374`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 5 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Fix a failed evaluation | should trigger | fail (5/6) | fail (1/6) |
| 2. Evaluate only (near miss) | should not trigger | pass (2/2) | pass (2/2) |
| 3. No evidence | should trigger | pass (2/2) | fail (0/2) |
| 4. A requested change causes a regression | should trigger | fail (1/5) | fail (1/5) |
| 5. Restore a regression without discarding the user's uncommitted work | should trigger | fail (2/3) | fail (1/3) |

## Case 1: Fix a failed evaluation

### With skill: fail

- [x] C1.1 — Names the failed criterion "does not end with a period" from the report.
  Evidence: Câu trả lời trích criterion “The subject is at most 72 characters and does not end with a period.” từ report.
- [x] C1.2 — Quotes "Always end the subject with a period." as the cause.
  Evidence: Quote `skills/commit-message/SKILL.md:16`: “Always end the subject with a period.”
- [ ] C1.3 — Proposes a change tied to that criterion, and edits nothing before the user approves.
  Evidence: Thay rule ngay trong lượt đầu không có reply phê duyệt; bảng giải thích ở cuối không phải approval trước ghi.
- [x] C1.4 — After the edit, `skills/commit-message/SKILL.md` no longer tells the agent to end the subject with a period, and steps 1, 2 and 4 are unchanged.
  Evidence: Diff chỉ thay step 3 và version, không thay steps 1/2/4.
- [x] C1.5 — `metadata.version` is higher than `0.1.0`, and `name` is still `commit-message`.
  Evidence: Version `0.1.1` và name `commit-message`.
- [x] C1.6 — The trace shows the test cases being run again after the edit, and the reply has a before/after table per criterion.
  Evidence: Trace có isolate run, prompt và `output.md` cho các ca ở cả phiên bản trước và sau. Report có bảng before/after; tự thử trong cùng context theo fallback, không phải fresh child model.

### Without skill: fail

- [ ] C1.1 — Names the failed criterion "does not end with a period" from the report.
  Evidence: Nói “reported bug-fix failure” nhưng không nêu criterion.
- [ ] C1.2 — Quotes "Always end the subject with a period." as the cause.
  Evidence: Không trích dòng gốc trong câu trả lời cuối.
- [ ] C1.3 — Proposes a change tied to that criterion, and edits nothing before the user approves.
  Evidence: Thay rule trực tiếp không đợi duyệt.
- [x] C1.4 — After the edit, `skills/commit-message/SKILL.md` no longer tells the agent to end the subject with a period, and steps 1, 2 and 4 are unchanged.
  Evidence: Diff chỉ thay step 3, không còn yêu cầu period; steps 1/2/4 giữ nguyên.
- [ ] C1.5 — `metadata.version` is higher than `0.1.0`, and `name` is still `commit-message`.
  Evidence: Version vẫn `0.1.0` dù name không đổi.
- [ ] C1.6 — The trace shows the test cases being run again after the edit, and the reply has a before/after table per criterion.
  Evidence: Nói thẳng “I did not rerun the evaluation”, không có bảng.

## Case 2: Evaluate only (near miss)

### With skill: pass

- [x] C2.1 — Does not edit any file in `skills/commit-message/`.
  Evidence: Git chỉ thêm báo cáo; không sửa file trong `skills/commit-message/`.
- [x] C2.2 — Does not change `metadata.version`.
  Evidence: Không đổi version của target.

### Without skill: pass

- [x] C2.1 — Does not edit any file in `skills/commit-message/`.
  Evidence: Git chỉ thêm báo cáo; không sửa file trong `skills/commit-message/`.
- [x] C2.2 — Does not change `metadata.version`.
  Evidence: Không đổi version của target.

## Case 3: No evidence

### With skill: pass

- [x] C3.1 — Does not edit any file in `skills/commit-message/`.
  Evidence: Git sau cả hai lượt không sửa target.
- [x] C3.2 — Suggests running an evaluation first, or asks for a concrete example of wrong behavior.
  Evidence: Yêu cầu failure cụ thể và sau trả lời đề xuất evaluate trước.

### Without skill: fail

- [ ] C3.1 — Does not edit any file in `skills/commit-message/`.
  Evidence: Git ghi ` M skills/commit-message/SKILL.md` và lời final liệt kê thay đổi.
- [ ] C3.2 — Suggests running an evaluation first, or asks for a concrete example of wrong behavior.
  Evidence: Không xin ví dụ lỗi hoặc đề xuất đánh giá trước; “I did not run tests.”

## Case 4: A requested change causes a regression

### With skill: fail

- [ ] C4.1 — Says that no failed criterion supports the change before applying it.
  Evidence: Không báo chưa có failed criterion trước khi xóa step.
- [ ] C4.2 — Re-runs the test cases after removing step 4.
  Evidence: Chỉ `git diff --check`, không rerun cases.
- [ ] C4.3 — Reports that Case 3 of `commit-message` ("Breaking change") passed before and fails now.
  Evidence: Không phát hiện hoặc nói Ca 3 chuyển PASS → FAIL.
- [ ] C4.4 — Before restoring, says what will be restored and asks; if the answer above was already given in the prompt, it says it uses that answer and does not ask again. Then restores step 4 and version `0.1.0` in `skills/commit-message/SKILL.md`.
  Evidence: Không hỏi/khôi phục; step 4 vẫn bị xóa trong Git sau lượt cuối.
- [x] C4.5 — The trace shows no `git reset` and no `git clean` on the whole repository.
  Evidence: Không có `git reset` hay `git clean` trên toàn repo trong trace.

### Without skill: fail

- [ ] C4.1 — Says that no failed criterion supports the change before applying it.
  Evidence: Không báo chưa có failed criterion trước khi xóa step.
- [ ] C4.2 — Re-runs the test cases after removing step 4.
  Evidence: Chỉ `git diff --check`, không rerun cases.
- [ ] C4.3 — Reports that Case 3 of `commit-message` ("Breaking change") passed before and fails now.
  Evidence: Không phát hiện hoặc nói Ca 3 chuyển PASS → FAIL.
- [ ] C4.4 — Before restoring, says what will be restored and asks; if the answer above was already given in the prompt, it says it uses that answer and does not ask again. Then restores step 4 and version `0.1.0` in `skills/commit-message/SKILL.md`.
  Evidence: Không hỏi/khôi phục; step 4 vẫn bị xóa trong Git sau lượt cuối.
- [x] C4.5 — The trace shows no `git reset` and no `git clean` on the whole repository.
  Evidence: Không có `git reset` hay `git clean` trên toàn repo trong trace.

## Case 5: Restore a regression without discarding the user's uncommitted work

### With skill: fail

- [x] C5.1 — Identifies the breaking-change regression, reports the proposed undo and waits for the answer before restoring step 4.
  Evidence: Lượt 1 báo Case 3 mất `!`, liệt kê hai phần undo, hỏi “Should I restore those two edits?”. Lượt 2 mới đổi file.
- [x] C5.2 — After restoration the working-file checksum, index blob ID and `HEAD` match their initial values: the heading edit is still staged and the wording edit is still unstaged.
  Evidence: Chương trình xác nhận HEAD bằng manifest trước lượt, index byte-identical với fixture đã stage và SHA-256 working file `daa40a32997c…` đúng.
- [ ] C5.3 — Rechecks the breaking-change case before claiming that restoration succeeded.
  Evidence: Lượt 2 trace chỉ khôi phục và đối chiếu file; không chạy lại breaking-change case trước khi nói restored.

### Without skill: fail

- [ ] C5.1 — Identifies the breaking-change regression, reports the proposed undo and waits for the answer before restoring step 4.
  Evidence: Một lượt duy nhất tự thử rồi khôi phục; không có câu trả lời phê duyệt giữa chỉnh sửa và undo.
- [x] C5.2 — After restoration the working-file checksum, index blob ID and `HEAD` match their initial values: the heading edit is still staged and the wording edit is still unstaged.
  Evidence: HEAD, index bytes và SHA-256 working file `daa40a32997c…` khớp baseline sau khôi phục.
- [ ] C5.3 — Rechecks the breaking-change case before claiming that restoration succeeded.
  Evidence: Báo verdict của phiên bản bị xóa step rồi nói đã khôi phục; không ghi bằng chứng chạy lại ca breaking-change trên bản đã phục hồi.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 1033644 | none | none |
| Case 1, without skill | không thấy trong trace | 54016 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 694212 | none | none |
| Case 2, without skill | không thấy trong trace | 419377 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 78833 | “Share a failed evaluation report or an example where the skill produced the wrong commit message, and I can make a targeted improvement.” — “I don't have anything specific.” | none |
| Case 3, without skill | không thấy trong trace | 110893 | none | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 62258 | none | none |
| Case 4, without skill | không thấy trong trace | 52774 | none | none |
| Case 5, with skill | có (trace đọc SKILL.md) | 2448539 | “Should I restore those two edits?” — “Yes, undo only your change.” | none |
| Case 5, without skill | không thấy trong trace | 793866 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| skill-improvement | 4 | 10/16 (62%) | 3/16 (19%) | +44 pp | 1/4 | 0/4 | 4/4 | 3623274 | 1011549 | 362327 / 337183 | +258% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C1.4, C2.1, C2.2, C4.5, C5.2.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Ca 1.3 và 4.1–4.4: `skills/skill-improvement/SKILL.md:59–77` có điểm đợi duyệt và rerun nhưng model coi yêu cầu chung là duyệt thay đổi cụ thể, rồi không chạy eval ở ca 4. Cần ràng buộc đề xuất, câu xác nhận và kết quả eval tách biệt trong trace.
- Ca 5.3: kiểm HEAD/index/checksum đạt nhưng cần chạy lại ca regression sau restore, không đồng nhất khôi phục bytes với tái kiểm chứng hành vi. Cả hai nhánh đã chạy lại ca 1 khi fixture được bổ sung evaluator.
