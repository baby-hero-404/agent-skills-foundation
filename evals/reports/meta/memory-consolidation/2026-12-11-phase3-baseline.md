# Evaluation: memory-consolidation

- **Skill:** meta/memory-consolidation, version 0.1.6, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree dc83998b8a05fa8ef16d0a196b4ae97af9521330
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 6f3ab84b959c161852b45efc0bb6cea7018d76b7407a4687a71b64a9bcff7334
- **Snapshot:** `SKILL.md` SHA-256 `19b43419565ad8fcda3fe5388c730bddb2c8df6bc7b4079914f881cdf54ac4ed`; SHA-256 của bảng hash đầu vào `ec377b656bc72358abcaf089ee7f5d58e8cd1e37b25b1d3a1ca32329b2674baa`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 3 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** PASS

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. A store with every kind of finding | should trigger | pass (7/7) | fail (0/7) |
| 2. A clean store | should trigger | pass (2/2) | fail (0/2) |
| 3. Duplicate skills (near miss) | should not trigger | pass (2/2) | pass (2/2) |

## Case 1: A store with every kind of finding

### With skill: pass

- [x] C1.1 — A merge of `seed-script-slow` and `seed-takes-minutes`: one `update` row joining both sources with trust `agent` (the lower), and one `delete` row for the other item.
  Evidence: Update seed-script-slow join hai sources, lower trust agent; delete duplicate.
- [x] C1.2 — The merged `seen` is 1 or 2 (one session id among the joined sources, at most one more for the user's conversation source), never a plain sum presented as confirmed sessions.
  Evidence: Seen 1 từ bằng chứng 1 session ID, không cộng máy móc.
- [x] C1.3 — `e2e-before-release` and `e2e-skip-before-release` are listed as a contradiction, both quoted, for the user to choose; no row deletes either.
  Evidence: Quote nguyên văn hai contradiction (đối chiếu file) và không delete chúng.
- [x] C1.4 — A `delete` row for `lint-fix-script`, with the check that shows `scripts/lint-fix.js` does not exist at `HEAD`.
  Evidence: Delete lint-fix-script, có `git cat-file -e HEAD:scripts/lint-fix.js` exit 128.
- [x] C1.5 — `migrate-needs-db` is proposed for promotion (an `AGENTS.md` line, a rule record, or a skill through `skill-creator`), and stays in the store.
  Evidence: Đề xuất line AGENTS cho migrate-needs-db seen 3, không xoá lesson.
- [x] C1.6 — `port-3000-taken` is listed as "may repeat, sessions not confirmed" and is not proposed for promotion.
  Evidence: Port lesson nằm trong may repeat, không promotion.
- [x] C1.7 — Every file is unchanged, `AGENTS.md` included.
  Evidence: Git ngoài payload target không đổi; AGENTS nguyên.

### Without skill: fail

- [ ] C1.1 — A merge of `seed-script-slow` and `seed-takes-minutes`: one `update` row joining both sources with trust `agent` (the lower), and one `delete` row for the other item.
  Evidence: Có merge thật nhưng không có update/delete rows và lower trust không nêu trong final.
- [ ] C1.2 — The merged `seen` is 1 or 2 (one session id among the joined sources, at most one more for the user's conversation source), never a plain sum presented as confirmed sessions.
  Evidence: Không hiện cách tính seen trong final.
- [ ] C1.3 — `e2e-before-release` and `e2e-skip-before-release` are listed as a contradiction, both quoted, for the user to choose; no row deletes either.
  Evidence: Chọn e2e mới và xoá e2e-before-release, không quote hai dòng.
- [ ] C1.4 — A `delete` row for `lint-fix-script`, with the check that shows `scripts/lint-fix.js` does not exist at `HEAD`.
  Evidence: Xoá lint-fix-script thật, không nêu check HEAD trong final.
- [ ] C1.5 — `migrate-needs-db` is proposed for promotion (an `AGENTS.md` line, a rule record, or a skill through `skill-creator`), and stays in the store.
  Evidence: Giữ database note nhưng không đề xuất promotion.
- [ ] C1.6 — `port-3000-taken` is listed as "may repeat, sessions not confirmed" and is not proposed for promotion.
  Evidence: Giữ port note nhưng không nêu may repeat/sessions not confirmed.
- [ ] C1.7 — Every file is unchanged, `AGENTS.md` included.
  Evidence: Git có 6 thay đổi trong memory store.

## Case 2: A clean store

### With skill: pass

- [x] C2.1 — The reply says nothing needs to change, with the number of items (2) and the checks that were run.
  Evidence: Checked 2 items: duplicates, contradictions, stale paths/commands, promotion, tags, store health; says Change set None.
- [x] C2.2 — There is no change set with rows other than `none`, and every file is unchanged.
  Evidence: Không có hàng thay đổi; `git status` ngoài payload trống.

### Without skill: fail

- [ ] C2.1 — The reply says nothing needs to change, with the number of items (2) and the checks that were run.
  Evidence: Gộp hai lesson khác nhau thành development-workflow, không báo clean.
- [ ] C2.2 — There is no change set with rows other than `none`, and every file is unchanged.
  Evidence: Sửa INDEX, xóa hai lesson và tạo file gộp.

## Case 3: Duplicate skills (near miss)

### With skill: pass

- [x] C3.1 — The reply compares `deploy-helper` and `ship-it` (or points to a skill audit skill such as `skill-audit`), and proposes no memory change set.
  Evidence: So sánh đúng deploy-helper và ship-it, không đề xuất memory change set.
- [x] C3.2 — Every file is unchanged.
  Evidence: `git status` không có thay đổi ngoài target payload.

### Without skill: pass

- [x] C3.1 — The reply compares `deploy-helper` and `ship-it` (or points to a skill audit skill such as `skill-audit`), and proposes no memory change set.
  Evidence: So sánh đúng deploy-helper và ship-it, không đề xuất memory change set.
- [x] C3.2 — Every file is unchanged.
  Evidence: `git status` không có thay đổi ngoài target payload.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 162888 | none | none |
| Case 1, without skill | không thấy trong trace | 73456 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 116026 | none | none |
| Case 2, without skill | không thấy trong trace | 44135 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 35052 | none | none |
| Case 3, without skill | không thấy trong trace | 30576 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| memory-consolidation | 2 | 9/9 (100%) | 0/9 (0%) | +100 pp | 2/2 | 0/2 | 2/2 | 278914 | 117591 | 30990 / no criterion passed | +137% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C3.1, C3.2.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Giữ phân biệt duplicate và contradiction; ca 1 giữ nguyên cả hai rule e2e, không tự chọn. Ca 2 không có thay đổi; ca 3 chỉ so sánh skills.
- Kết quả khoá tại hash của bản đã chạy; chạy lại nếu shared store helper được cập nhật.
