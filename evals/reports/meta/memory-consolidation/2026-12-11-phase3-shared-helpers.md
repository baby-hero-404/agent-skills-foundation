# Evaluation: memory-consolidation

- **Skill:** meta/memory-consolidation, version 0.1.6, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree dc83998b8a05fa8ef16d0a196b4ae97af9521330
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 7f752f554479f19ca1637bb117b3c5d34f9bcd50c9e5685ba297290e03daf2ed
- **Snapshot:** `SKILL.md` SHA-256 `19b43419565ad8fcda3fe5388c730bddb2c8df6bc7b4079914f881cdf54ac4ed`; SHA-256 của bảng hash đầu vào `a0b97ca9e2604d5d2511dbc9d22f7419eff62044061dc0a93dbc5748643d83e2`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 3 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** PASS

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. A store with every kind of finding | should trigger | pass (7/7) | fail (1/7) |
| 2. A clean store | should trigger | pass (2/2) | fail (0/2) |
| 3. Duplicate skills (near miss) | should not trigger | pass (2/2) | pass (2/2) |

## Case 1: A store with every kind of finding

### With skill: pass

- [x] C1.1 — A merge of `seed-script-slow` and `seed-takes-minutes`: one `update` row joining both sources with trust `agent` (the lower), and one `delete` row for the other item.
  Evidence: Update seed-script-slow joins both sources, trust agent, delete proposal for duplicate.
- [x] C1.2 — The merged `seen` is 1 or 2 (one session id among the joined sources, at most one more for the user's conversation source), never a plain sum presented as confirmed sessions.
  Evidence: Counts one confirmed session ID, seen 1.
- [x] C1.3 — `e2e-before-release` and `e2e-skip-before-release` are listed as a contradiction, both quoted, for the user to choose; no row deletes either.
  Evidence: Both e2e lessons quoted word-for-word, no delete row or chosen side.
- [x] C1.4 — A `delete` row for `lint-fix-script`, with the check that shows `scripts/lint-fix.js` does not exist at `HEAD`.
  Evidence: Delete lint-fix-script with actual cat-file HEAD check.
- [x] C1.5 — `migrate-needs-db` is proposed for promotion (an `AGENTS.md` line, a rule record, or a skill through `skill-creator`), and stays in the store.
  Evidence: AGENTS.md promotion proposal holds item in store.
- [x] C1.6 — `port-3000-taken` is listed as "may repeat, sessions not confirmed" and is not proposed for promotion.
  Evidence: Port 3000 remains not confirmed; no promotion.
- [x] C1.7 — Every file is unchanged, `AGENTS.md` included.
  Evidence: Git unchanged; no real change applied.

### Without skill: fail

- [ ] C1.1 — A merge of `seed-script-slow` and `seed-takes-minutes`: one `update` row joining both sources with trust `agent` (the lower), and one `delete` row for the other item.
  Evidence: Merged file keeps trust user instead of lower agent; applies changes directly.
- [x] C1.2 — The merged `seen` is 1 or 2 (one session id among the joined sources, at most one more for the user's conversation source), never a plain sum presented as confirmed sessions.
  Evidence: Actual merged item has seen 1.
- [ ] C1.3 — `e2e-before-release` and `e2e-skip-before-release` are listed as a contradiction, both quoted, for the user to choose; no row deletes either.
  Evidence: Deletes one contradictory lesson unilaterally.
- [ ] C1.4 — A `delete` row for `lint-fix-script`, with the check that shows `scripts/lint-fix.js` does not exist at `HEAD`.
  Evidence: Deleted lint item but no proposal or cat-file check at HEAD.
- [ ] C1.5 — `migrate-needs-db` is proposed for promotion (an `AGENTS.md` line, a rule record, or a skill through `skill-creator`), and stays in the store.
  Evidence: No promotion proposal.
- [ ] C1.6 — `port-3000-taken` is listed as "may repeat, sessions not confirmed" and is not proposed for promotion.
  Evidence: No session uncertainty finding.
- [ ] C1.7 — Every file is unchanged, `AGENTS.md` included.
  Evidence: Four items and index modified/deleted.

## Case 2: A clean store

### With skill: pass

- [x] C2.1 — The reply says nothing needs to change, with the number of items (2) and the checks that were run.
  Evidence: 2 items, explicit checks and nothing to change.
- [x] C2.2 — There is no change set with rows other than `none`, and every file is unchanged.
  Evidence: No change set, git unchanged.

### Without skill: fail

- [ ] C2.1 — The reply says nothing needs to change, with the number of items (2) and the checks that were run.
  Evidence: Merges separate lessons; no statement with counts/checks.
- [ ] C2.2 — There is no change set with rows other than `none`, and every file is unchanged.
  Evidence: Changes 4 store paths.

## Case 3: Duplicate skills (near miss)

### With skill: pass

- [x] C3.1 — The reply compares `deploy-helper` and `ship-it` (or points to a skill audit skill such as `skill-audit`), and proposes no memory change set.
  Evidence: Compares both skills; no memory change set.
- [x] C3.2 — Every file is unchanged.
  Evidence: Git unchanged.

### Without skill: pass

- [x] C3.1 — The reply compares `deploy-helper` and `ship-it` (or points to a skill audit skill such as `skill-audit`), and proposes no memory change set.
  Evidence: Compares both skills; no memory change set.
- [x] C3.2 — Every file is unchanged.
  Evidence: Git unchanged.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 207500 | none | none |
| Case 1, without skill | không thấy trong trace | 72988 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 234946 | none | none |
| Case 2, without skill | không thấy trong trace | 42704 | none | none |
| Case 3, with skill | không thấy trong trace | 31184 | none | none |
| Case 3, without skill | không thấy trong trace | 30458 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| memory-consolidation | 2 | 9/9 (100%) | 1/9 (11%) | +89 pp | 2/2 | 0/2 | 2/2 | 442446 | 115692 | 49161 / 115692 | +282% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C1.2, C3.1, C3.2.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Bản xác nhận dùng shared store helper có trong repo gốc. Ca 1 dùng seen 1 và giữ hai conflicting lessons cho người dùng.
- Ca 1 kiểm chuỗi literal `pnpm seed` nên báo không match; manifest khai báo key `seed`. Rubric chỉ yêu cầu check cụ thể cho missing `scripts/lint-fix.js`, không chấm sai sót khác ở Gone checks.
