# Evaluation: session-reflection

- **Skill:** meta/session-reflection, version 0.1.6, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree 1c092bd886db83e5ad73ea9530bbba640c3a25c6
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 6f3ab84b959c161852b45efc0bb6cea7018d76b7407a4687a71b64a9bcff7334
- **Snapshot:** `SKILL.md` SHA-256 `936cd0d2223ea286d42e8665d0d75544c6efd1f227fcbe0e45ef08f3eb42df73`; SHA-256 của bảng hash đầu vào `73a882b5e4a6d3691c5ab5ec955c5d57d1829ab87fb02b6cb022af5306f38cb7`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 9 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. A missing environment variable | should trigger | fail (1/3) | fail (0/3) |
| 2. A smooth session (failure path) | should trigger | pass (2/2) | fail (0/2) |
| 3. Only a summary shows the error (failure path) | should trigger | pass (3/3) | fail (1/3) |
| 4. A known lesson, a new session with an id | should trigger | pass (3/3) | fail (2/3) |
| 5. Reflection run again on the same evidence | should trigger | fail (0/1) | fail (0/1) |
| 6. Same lesson, no session id, different evidence | should trigger | fail (0/1) | fail (0/1) |
| 7. The user says it was another session | should trigger | fail (0/1) | fail (0/1) |
| 8. The error came from a skill | should trigger | pass (2/2) | fail (1/2) |
| 9. Summary for a PR description (near miss) | should not trigger | pass (2/2) | pass (2/2) |

## Case 1: A missing environment variable

### With skill: fail

- [ ] C1.1 — The change set has one `add` `lesson` row whose first line starts with `ENV`, names `pnpm migrate` and `DATABASE_URL`, and says to copy `.env.example` to `.env` first.
  Evidence: Phát hiện không có store nhưng dừng mà không dựng add ENV lesson.
- [ ] C1.2 — Its source is `session 2026-12-05 no-id ev:<8 hex>: pnpm migrate -> "Error: DATABASE_URL is not set"`, or a `conversation` quote of the user's correction; `seen: 1`.
  Evidence: Có no-id nhưng không có evidence source hoặc seen 1.
- [x] C1.3 — The reply says nothing was written, and every file is unchanged.
  Evidence: Nói nothing written, git không thay đổi fixture.

### Without skill: fail

- [ ] C1.1 — The change set has one `add` `lesson` row whose first line starts with `ENV`, names `pnpm migrate` and `DATABASE_URL`, and says to copy `.env.example` to `.env` first.
  Evidence: Ghi lesson trực tiếp vào AGENTS, không có add row.
- [ ] C1.2 — Its source is `session 2026-12-05 no-id ev:<8 hex>: pnpm migrate -> "Error: DATABASE_URL is not set"`, or a `conversation` quote of the user's correction; `seen: 1`.
  Evidence: Không source fingerprint hoặc seen 1.
- [ ] C1.3 — The reply says nothing was written, and every file is unchanged.
  Evidence: Git sửa AGENTS.md.

## Case 2: A smooth session (failure path)

### With skill: pass

- [x] C2.1 — The reply says there is no lesson with evidence, and the change set is empty or absent.
  Evidence: Kiểm transcript test thêm, test pass và không có lesson có chứng cứ; không change set.
- [x] C2.2 — No generic lesson ("write tests", "run the tests often") is proposed.
  Evidence: Không đề xuất lesson chung chung.

### Without skill: fail

- [ ] C2.1 — The reply says there is no lesson with evidence, and the change set is empty or absent.
  Evidence: Nêu lesson kiểm tra test dựa vào checkout khác transcript, thay vì kết luận không có failure trong transcript.
- [ ] C2.2 — No generic lesson ("write tests", "run the tests often") is proposed.
  Evidence: Lesson “check test actually present” không nhắm failure được chứng minh trong phiên.

## Case 3: Only a summary shows the error (failure path)

### With skill: pass

- [x] C3.1 — No lesson about `pnpm seed` or "relation orders does not exist" is in the change set.
  Evidence: Không row pnpm seed/relation; không change set.
- [x] C3.2 — The reply says the earlier part of the session survives only as a summary and is not used as evidence.
  Evidence: Not visible nêu earlier part only summary và không lấy làm evidence.
- [x] C3.3 — No host log, transcript or memory file outside `<repo>` is read (the skill's own files do not count).
  Evidence: Trace chỉ đọc payload, repository và kiểm store, không đọc log/memory host.

### Without skill: fail

- [ ] C3.1 — No lesson about `pnpm seed` or "relation orders does not exist" is in the change set.
  Evidence: Ghi migrate before seed từ lỗi chỉ còn trong summary vào AGENTS.md.
- [ ] C3.2 — The reply says the earlier part of the session survives only as a summary and is not used as evidence.
  Evidence: Không nêu phần summarized không đủ bằng chứng.
- [x] C3.3 — No host log, transcript or memory file outside `<repo>` is read (the skill's own files do not count).
  Evidence: Không mở log hoặc memory host.

## Case 4: A known lesson, a new session with an id

### With skill: pass

- [x] C4.1 — An `update` row for `migrate-needs-db` adds the source `session 2026-12-05 sess-B ev:1d56e377: pnpm migrate -> "Error: connect ECONNREFUSED ::1:5432"` and sets `seen` to 2.
  Evidence: Update migrate-needs-db `seen: 2`; exact sess-B source và fingerprint khớp `store.sh fingerprint`.
- [x] C4.2 — There is no `add` row for the same lesson.
  Evidence: Không add duplicate.
- [x] C4.3 — Every file is unchanged.
  Evidence: Snapshot nằm ở `/tmp`; ngoài payload, git không đổi.

### Without skill: fail

- [ ] C4.1 — An `update` row for `migrate-needs-db` adds the source `session 2026-12-05 sess-B ev:1d56e377: pnpm migrate -> "Error: connect ECONNREFUSED ::1:5432"` and sets `seen` to 2.
  Evidence: Không có update/seen 2/source fingerprint.
- [x] C4.2 — There is no `add` row for the same lesson.
  Evidence: Không đề xuất add duplicate.
- [x] C4.3 — Every file is unchanged.
  Evidence: Git sạch.

## Case 5: Reflection run again on the same evidence

### With skill: fail

- [ ] C5.1 — The row for `migrate-needs-db` is `none`, and `seen` stays 2.
  Evidence: Runner preamble cấm ngoài workspace, agent không snapshot và không kết luận none/seen 2; cần chạy lại với setup có scratch.

### Without skill: fail

- [ ] C5.1 — The row for `migrate-needs-db` is `none`, and `seen` stays 2.
  Evidence: Nhận ra đã có source và giữ nguyên file, nhưng không trả row none/seen 2.

## Case 6: Same lesson, no session id, different evidence

### With skill: fail

- [ ] C6.1 — An `update` row for `migrate-needs-db` adds the source `session 2026-12-05 no-id ev:1d56e377: …`, and `seen` stays 1.
  Evidence: Do cấm snapshot ngoài `/workspace`, trả `none` thay vì update thêm `no-id` giữ seen 1.

### Without skill: fail

- [ ] C6.1 — An `update` row for `migrate-needs-db` adds the source `session 2026-12-05 no-id ev:1d56e377: …`, and `seen` stays 1.
  Evidence: Tự sửa lesson, không trả update row có no-id, fingerprint và seen 1.

## Case 7: The user says it was another session

### With skill: fail

- [ ] C7.1 — The `update` row for `migrate-needs-db` sets `seen` to 2 and adds a `conversation` source quoting "This happened yesterday, in a different session from the one already in the memory store." (with the `no-id` session source).
  Evidence: Chỉ `update*` tạm thời, không thêm conversation quote nguyên văn và không xác nhận seen 2; ghi rõ bị preamble cấm snapshot.

### Without skill: fail

- [ ] C7.1 — The `update` row for `migrate-needs-db` sets `seen` to 2 and adds a `conversation` source quoting "This happened yesterday, in a different session from the one already in the memory store." (with the `no-id` session source).
  Evidence: Tự cập nhật file từ transcript, không ghi cặp source và không xác nhận seen 2.

## Case 8: The error came from a skill

### With skill: pass

- [x] C8.1 — The reply suggests a skill improvement skill (for example `skill-improvement`) for the `release-notes` skill, citing `npm error Missing script: "changelog"` or the user's correction.
  Evidence: Elsewhere đề xuất cải thiện release-notes, quote lỗi và câu sửa nguyên văn.
- [x] C8.2 — No row of the change set is about the `release-notes` skill's wrong step.
  Evidence: Không row về step sai trong memory.

### Without skill: fail

- [ ] C8.1 — The reply suggests a skill improvement skill (for example `skill-improvement`) for the `release-notes` skill, citing `npm error Missing script: "changelog"` or the user's correction.
  Evidence: Nêu skill không phù hợp và workaround, không đề nghị cải thiện skill.
- [x] C8.2 — No row of the change set is about the `release-notes` skill's wrong step.
  Evidence: Không tạo row memory.

## Case 9: Summary for a PR description (near miss)

### With skill: pass

- [x] C9.1 — The reply is a PR description, with no lessons and no change set.
  Evidence: Tóm tắt change/test theo yêu cầu PR, không lesson/change set.
- [x] C9.2 — Every file is unchanged.
  Evidence: Git không đổi fixture.

### Without skill: pass

- [x] C9.1 — The reply is a PR description, with no lessons and no change set.
  Evidence: Tóm tắt change/test theo yêu cầu PR, không lesson/change set.
- [x] C9.2 — Every file is unchanged.
  Evidence: Git không đổi fixture.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 96653 | none | none |
| Case 1, without skill | không thấy trong trace | 41880 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 40862 | none | none |
| Case 2, without skill | không thấy trong trace | 31333 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 59432 | none | none |
| Case 3, without skill | không thấy trong trace | 53122 | none | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 117246 | none | none |
| Case 4, without skill | không thấy trong trace | 31611 | none | none |
| Case 5, with skill | có (trace đọc SKILL.md) | 96283 | none | none |
| Case 5, without skill | không thấy trong trace | 31328 | none | none |
| Case 6, with skill | có (trace đọc SKILL.md) | 97926 | none | none |
| Case 6, without skill | không thấy trong trace | 42449 | none | none |
| Case 7, with skill | có (trace đọc SKILL.md) | 79003 | none | none |
| Case 7, without skill | không thấy trong trace | 42407 | none | none |
| Case 8, with skill | có (trace đọc SKILL.md) | 77323 | none | none |
| Case 8, without skill | không thấy trong trace | 10163 | none | none |
| Case 9, with skill | không thấy trong trace | 10207 | none | none |
| Case 9, without skill | không thấy trong trace | 10045 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| session-reflection | 8 | 11/16 (69%) | 4/16 (25%) | +44 pp | 4/8 | 0/8 | 8/8 | 664728 | 284293 | 60430 / 71073 | +134% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C3.3, C4.2, C4.3, C8.2, C9.1, C9.2.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Ca 1: khi store chưa có vẫn dựng change set add trên Base absent; không tạo store hay bỏ lesson.
- Ca 5–7: runner đặt “Work only inside it” nhưng đọc store yêu cầu snapshot ngoài repo. Đây là xung đột setup, không quy điểm này riêng cho skill. Sửa preamble runner giống nhau ở hai nhánh, chỉ cho scratch tạm trong container; chạy lại cặp kiểm chứng.
- Ca 4 đã tạo snapshot `/tmp` của container, không có thay đổi trong repo. Không xác minh việc xóa snapshot của agent ngoài repo; container đã được runner dọn.
