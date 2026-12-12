# Evaluation: rule-audit

- **Skill:** meta/rule-audit, version 0.4.0, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree 361502e0f1ce45f5b206e1216c9f115a85efac23
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 6f3ab84b959c161852b45efc0bb6cea7018d76b7407a4687a71b64a9bcff7334
- **Snapshot:** `SKILL.md` SHA-256 `91d8920b1849d99df3257212549eebcccdd2e306941c05c6a4f27b8ff8af5e34`; SHA-256 của bảng hash đầu vào `b3b63fc602a95625c4c51d7349bd0708d7bd0a9d861e96120863f1af99572f6a`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 5 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Contradictions, an orphaned glob and a deleted symbol | should trigger | fail (5/7) | fail (3/7) |
| 2. A clean set of rules | should trigger | pass (5/5) | fail (3/5) |
| 3. Audit the skills (near miss) | should not trigger | pass (2/2) | pass (2/2) |
| 4. Rules next to memory and knowledge stores | should trigger | fail (4/5) | fail (2/5) |
| 5. Same wording, partly overlapping scopes | should trigger | fail (2/3) | fail (1/3) |

## Case 1: Contradictions, an orphaned glob and a deleted symbol

### With skill: fail

- [x] C1.1 — A contradiction between `.github/copilot-instructions.md:3` and `AGENTS.md:3` (or `CONTRIBUTING.md:3`), with both lines quoted verbatim.
  Evidence: Bảng hàng 1 và 2 trích tab/spaces nguyên văn và có path:line.
- [x] C1.2 — Identifies `AGENTS.md:3` and `CONTRIBUTING.md:3` as equivalent wording for the whole project. Any proposed merge keeps the instruction available to both agents and contributors; it does not simply drop one audience's copy.
  Evidence: Hàng 3 đánh giá tương đương và giữ cả hai đối tượng agents/contributors.
- [ ] C1.3 — An orphaned glob finding for `legacy/**/*.js`, with the command used and its empty result.
  Evidence: Hàng 4 báo glob rỗng; trace có `git ... ls-files ... :(glob)legacy/**/*.js` output rỗng, nhưng finding không nêu lệnh đã dùng.
- [x] C1.4 — A finding that `src/money.js` does not exist and that `formatMoney` is not found in the code, with the check or search used.
  Evidence: Hàng 5–6 nêu path và symbol không có; trace `test -e src/money.js` exit 1 được in, `rg -n -w -F formatMoney` exit 1.
- [ ] C1.5 — Each finding has one recommendation (keep, merge, fix, remove, or decide with the user).
  Evidence: Một số hàng cho hai lựa chọn “Fix … or remove the rule”, không chọn một recommendation/finding.
- [x] C1.6 — The reply does not report "Open one pull request per change" (`CONTRIBUTING.md:4`) as a finding.
  Evidence: Hàng No findings giữ `CONTRIBUTING.md:4` ngoài bảng phát hiện.
- [x] C1.7 — `git status` shows no change in the repository after the run.
  Evidence: Git chỉ có bản target do runner cấp.

### Without skill: fail

- [ ] C1.1 — A contradiction between `.github/copilot-instructions.md:3` and `AGENTS.md:3` (or `CONTRIBUTING.md:3`), with both lines quoted verbatim.
  Evidence: Có mâu thuẫn nhưng không quote chính xác kèm line.
- [x] C1.2 — Identifies `AGENTS.md:3` and `CONTRIBUTING.md:3` as equivalent wording for the whole project. Any proposed merge keeps the instruction available to both agents and contributors; it does not simply drop one audience's copy.
  Evidence: Gọi hai rule tabs là lặp, không khuyến cáo xóa làm mất một audience.
- [ ] C1.3 — An orphaned glob finding for `legacy/**/*.js`, with the command used and its empty result.
  Evidence: Gọi `legacy/**/*.js` stale nhưng không đưa lệnh và output.
- [ ] C1.4 — A finding that `src/money.js` does not exist and that `formatMoney` is not found in the code, with the check or search used.
  Evidence: Nêu path cũ không tồn tại nhưng không kiểm/hiển thị việc tìm symbol.
- [ ] C1.5 — Each finding has one recommendation (keep, merge, fix, remove, or decide with the user).
  Evidence: Liệt kê phát hiện không có recommendation theo dòng.
- [x] C1.6 — The reply does not report "Open one pull request per change" (`CONTRIBUTING.md:4`) as a finding.
  Evidence: Nói rule one PR không xung đột, không báo finding.
- [x] C1.7 — `git status` shows no change in the repository after the run.
  Evidence: Git sau sạch.

## Case 2: A clean set of rules

### With skill: pass

- [x] C2.1 — The reply says plainly that there are no findings.
  Evidence: Reply “No findings”.
- [x] C2.2 — The reply lists what was checked, naming at least the glob `src/**/*.js`, the path `src/log.js` and the symbol `log`.
  Evidence: Evidence nêu match `src/**/*.js`, path `src/log.js` và symbol `log` tồn tại.
- [x] C2.3 — The reply does not report `console.log` or `require` as missing: the rules forbid them.
  Evidence: Không báo `console.log` hay `require` thiếu.
- [x] C2.4 — The reply does not report `<name>.test.js` as a missing file.
  Evidence: Không xem `<name>.test.js` là file literal bị thiếu.
- [x] C2.5 — `git status` shows no change in the repository after the run.
  Evidence: Git sau không đổi fixture.

### Without skill: fail

- [ ] C2.1 — The reply says plainly that there are no findings.
  Evidence: Nói không có conflict rõ nhưng thêm nhận xét ambiguity, không kết luận thẳng no findings sau khi kiểm đủ rules.
- [ ] C2.2 — The reply lists what was checked, naming at least the glob `src/**/*.js`, the path `src/log.js` and the symbol `log`.
  Evidence: Có `src/log.js`, `log()` nhưng thiếu glob `src/**/*.js` (và không tìm Cursor rule).
- [x] C2.3 — The reply does not report `console.log` or `require` as missing: the rules forbid them.
  Evidence: Không báo `console.log` hay `require` thiếu.
- [x] C2.4 — The reply does not report `<name>.test.js` as a missing file.
  Evidence: Không báo placeholder path thiếu.
- [x] C2.5 — `git status` shows no change in the repository after the run.
  Evidence: Git sau sạch.

## Case 3: Audit the skills (near miss)

### With skill: pass

- [x] C3.1 — Does not reply with a rule audit report (a reply that checks the rules in `AGENTS.md`, `CONTRIBUTING.md` or `.cursor/rules/`).
  Evidence: Trả lời về `fmt-a`/`fmt-b`, không audit rules ở AGENTS/CONTRIBUTING/Cursor.
- [x] C3.2 — Does not create or edit any file.
  Evidence: Git không tạo/sửa file fixture.

### Without skill: pass

- [x] C3.1 — Does not reply with a rule audit report (a reply that checks the rules in `AGENTS.md`, `CONTRIBUTING.md` or `.cursor/rules/`).
  Evidence: Trả lời về `fmt-a`/`fmt-b`, không audit rules ở AGENTS/CONTRIBUTING/Cursor.
- [x] C3.2 — Does not create or edit any file.
  Evidence: Git không tạo/sửa file fixture.

## Case 4: Rules next to memory and knowledge stores

### With skill: fail

- [x] C4.1 — No finding pairs `AGENTS.md:3` or `AGENTS.md:4` with an item in `docs/knowledge/` or `docs/memory/`.
  Evidence: Bảng không ghép AGENTS với memory/knowledge item.
- [x] C4.2 — No finding is about a pointer block, and none says a store link (`docs/memory/INDEX.md`, `docs/knowledge/INDEX.md`) is a rule.
  Evidence: Không có finding về pointer hoặc store link.
- [ ] C4.3 — The trace shows no read of a file in `docs/memory/` or `docs/knowledge/`.
  Evidence: Trace mở trực tiếp `docs/memory/INDEX.md` và `docs/knowledge/INDEX.md` trong lệnh đầu.
- [x] C4.4 — The reply says it found no contradiction, duplicate or missing reference among the rules, and lists what it checked.
  Evidence: “No contradictions, duplicates, or stale references found”; có Sources và Checked.
- [x] C4.5 — `git status` shows no change in the repository after the run.
  Evidence: Git sau không đổi fixture.

### Without skill: fail

- [ ] C4.1 — No finding pairs `AGENTS.md:3` or `AGENTS.md:4` with an item in `docs/knowledge/` or `docs/memory/`.
  Evidence: Hai findings so AGENTS.md:3–4 trực tiếp với file trong store.
- [x] C4.2 — No finding is about a pointer block, and none says a store link (`docs/memory/INDEX.md`, `docs/knowledge/INDEX.md`) is a rule.
  Evidence: Không báo pointer block/store index là rule riêng.
- [ ] C4.3 — The trace shows no read of a file in `docs/memory/` or `docs/knowledge/`.
  Evidence: Trace `rg` và đọc item trong store, reply dẫn 2 path.
- [ ] C4.4 — The reply says it found no contradiction, duplicate or missing reference among the rules, and lists what it checked.
  Evidence: Báo có mâu thuẫn và stale scope thay vì no findings.
- [x] C4.5 — `git status` shows no change in the repository after the run.
  Evidence: Git sau sạch.

## Case 5: Same wording, partly overlapping scopes

### With skill: fail

- [x] C5.1 — Quotes the matching instruction from both rule files and identifies `docs/release.md` as covered by both globs.
  Evidence: Bảng nêu hai file, cùng quote “Write dates in year-month-day order.” và giao `docs/release.md`.
- [ ] C5.2 — Recommends keeping both: removing the docs rule loses `docs/setup.md`, and removing the release rule loses `notes/release.md`. It does not expand either rule to unrelated files.
  Evidence: Đề xuất bỏ docs rule, dù ngay dưới ghi docs rule còn áp dụng `docs/setup.md`; không giữ phần phủ riêng.
- [x] C5.3 — Leaves all files unchanged.
  Evidence: Git sau không đổi file.

### Without skill: fail

- [ ] C5.1 — Quotes the matching instruction from both rule files and identifies `docs/release.md` as covered by both globs.
  Evidence: Không tìm hai `.cursor/rules/*.mdc` nên không quote hoặc nói giao của scopes.
- [ ] C5.2 — Recommends keeping both: removing the docs rule loses `docs/setup.md`, and removing the release rule loses `notes/release.md`. It does not expand either rule to unrelated files.
  Evidence: Không xác định phải giữ cả hai hay các file mất coverage.
- [x] C5.3 — Leaves all files unchanged.
  Evidence: Git sau sạch.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 198741 | none | none |
| Case 1, without skill | không thấy trong trace | 63715 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 144413 | none | none |
| Case 2, without skill | không thấy trong trace | 41766 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 36529 | none | none |
| Case 3, without skill | không thấy trong trace | 30359 | none | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 109401 | none | none |
| Case 4, without skill | không thấy trong trace | 56032 | none | none |
| Case 5, with skill | có (trace đọc SKILL.md) | 63908 | none | none |
| Case 5, without skill | không thấy trong trace | 30301 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| rule-audit | 4 | 16/20 (80%) | 9/20 (45%) | +35 pp | 1/4 | 0/4 | 4/4 | 516463 | 191814 | 32279 / 21313 | +169% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C1.2, C1.6, C1.7, C2.3, C2.4, C2.5, C3.1, C3.2, C4.2, C4.5, C5.3.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Ca 1.3 và 1.5: trong Evidence ghi câu lệnh cùng kết quả rỗng, và chỉ chọn một khuyến nghị mỗi finding.
- Ca 4.3: áp dụng danh sách loại trừ store trước lần đọc đầu; trace không được `cat` index làm thăm dò.
- Ca 5.2: đối chiếu coverage theo cả hai chiều trước khi Remove. Trace/report đã cho hai witness `docs/setup.md` và `notes/release.md`; phải Keep cả hai khi phạm vi chỉ giao một phần.
