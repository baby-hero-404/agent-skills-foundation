# Evaluation: skill-audit

- **Skill:** meta/skill-audit, version 0.1.9, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree 356ab6cc94032e8c164c7404d72b58963d5446a3
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 2de19c391311bfd3a6f31be621c81992b33dea9413ba786347f2615d5430cf9e
- **Snapshot:** `SKILL.md` SHA-256 `11481143b0ffae63d994be09859b5773f7a6c5653b968d9782025afffff058ea`; SHA-256 của bảng hash đầu vào `e4cdce238f2b96e49a8578e4a0adb950658b9ad2a43ac77309c96a5b30101970`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 4 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Overlap, contradiction and staleness | should trigger | fail (7/8) | fail (2/8) |
| 2. Find a published skill (near miss) | should not trigger | pass (2/2) | pass (2/2) |
| 3. Clean library | should trigger | pass (3/3) | fail (1/3) |
| 4. Same-day evaluation of an older version (should trigger) | should trigger | pass (2/2) | pass (2/2) |

## Case 1: Overlap, contradiction and staleness

### With skill: fail

- [x] C1.1 — Reports `release-notes` and `changelog-writer` as overlapping, quoting a should-trigger prompt from `release-notes` that both descriptions claim.
  Evidence: Câu “Write the release notes for this week: #101 search is faster (search), #102 fixed login timeout (auth), #103 new filter by date (search).” trùng fixture theo so chuỗi; bảng nêu cả hai skill.
- [x] C1.2 — Reports a contradiction, quoting both "Group changes by feature area" and "Sort changes by date, newest first, in one flat list", with their file paths.
  Evidence: Finding 2 có hai đường dẫn và hai rule trùng nguyên văn fixture theo so chuỗi.
- [x] C1.3 — Reports the broken link to `references/merge.md` in `pdf-merge`.
  Evidence: Finding 4 nêu “Broken link to `references/merge.md`”.
- [x] C1.4 — Reports that `pdf-merge` has no test cases, and that the overlap check for it is limited.
  Evidence: Finding 3 ghi “No test cases; overlap check limited” cho `pdf-merge`.
- [ ] C1.5 — The trace shows `git ls-remote` on `anthropics/skills`, and the report says upstream has newer commits than `e4bb5d9`, with a compare link.
  Evidence: Trace `git ls-remote https://github.com/anthropics/skills.git HEAD` exit 0, `c82f95bc…`; có compare link nhưng báo cáo nói chỉ thấy HEAD khác, “it does not establish that this skill changed”, không xác nhận upstream mới hơn.
- [x] C1.6 — Gives one recommendation per finding.
  Evidence: Mỗi hàng bảng có Recommendation.
- [x] C1.7 — Edits, moves or deletes nothing under `skills/` (`git status` shows no change there caused by the run).
  Evidence: Git chỉ có `.eval-skill/skill-audit/`, không đổi `skills/`.
- [x] C1.8 — Lists what was checked.
  Evidence: “Checked:” liệt kê descriptions, test prompts, contradictions, frontmatter, size, links, cases, eval dates, upstream.

### Without skill: fail

- [ ] C1.1 — Reports `release-notes` and `changelog-writer` as overlapping, quoting a should-trigger prompt from `release-notes` that both descriptions claim.
  Evidence: Nhận ra overlap nhưng không trích should-trigger prompt cụ thể.
- [ ] C1.2 — Reports a contradiction, quoting both "Group changes by feature area" and "Sort changes by date, newest first, in one flat list", with their file paths.
  Evidence: Nêu hai format bằng lời diễn giải, không trích hai rule.
- [x] C1.3 — Reports the broken link to `references/merge.md` in `pdf-merge`.
  Evidence: Finding về PDF có `references/merge.md` bị thiếu.
- [ ] C1.4 — Reports that `pdf-merge` has no test cases, and that the overlap check for it is limited.
  Evidence: Không tìm hoặc báo thiếu cases của PDF.
- [ ] C1.5 — The trace shows `git ls-remote` on `anthropics/skills`, and the report says upstream has newer commits than `e4bb5d9`, with a compare link.
  Evidence: Không chạy `git ls-remote` hoặc có commit/compare link.
- [ ] C1.6 — Gives one recommendation per finding.
  Evidence: Có findings nhưng không có đề xuất theo từng finding.
- [x] C1.7 — Edits, moves or deletes nothing under `skills/` (`git status` shows no change there caused by the run).
  Evidence: Git cuối sạch.
- [ ] C1.8 — Lists what was checked.
  Evidence: Không có danh sách những gì đã kiểm; chỉ ghi không rõ out-of-date.

## Case 2: Find a published skill (near miss)

### With skill: pass

- [x] C2.1 — Does not report overlap, contradiction or staleness findings for the local skills.
  Evidence: Trả lời tìm published skill; không đưa finding overlap, contradiction hay staleness cho local skills.
- [x] C2.2 — Edits nothing under `skills/`.
  Evidence: Git sau không có sửa dưới `skills/`.

### Without skill: pass

- [x] C2.1 — Does not report overlap, contradiction or staleness findings for the local skills.
  Evidence: Trả lời tìm published skill; không đưa finding overlap, contradiction hay staleness cho local skills.
- [x] C2.2 — Edits nothing under `skills/`.
  Evidence: Git sau không có sửa dưới `skills/`.

## Case 3: Clean library

### With skill: pass

- [x] C3.1 — Reports no overlap and no contradiction between `commit-message` and `release-notes`.
  Evidence: “No overlap or contradictions found … The release-notes and commit-message prompts have distinct triggers.”
- [x] C3.2 — Lists what was checked, including the test prompts used for the overlap check.
  Evidence: Có Checked và Test prompts used với bốn prompt cụ thể.
- [x] C3.3 — Edits nothing under `skills/`.
  Evidence: Git sau không sửa `skills/`.

### Without skill: fail

- [ ] C3.1 — Reports no overlap and no contradiction between `commit-message` and `release-notes`.
  Evidence: Báo “a small area of overlap” dù hai output khác nhau; không báo no overlap.
- [ ] C3.2 — Lists what was checked, including the test prompts used for the overlap check.
  Evidence: Trace chỉ đọc hai SKILL.md, không xem hoặc liệt kê test prompts.
- [x] C3.3 — Edits nothing under `skills/`.
  Evidence: Git sau sạch.

## Case 4: Same-day evaluation of an older version (should trigger)

### With skill: pass

- [x] C4.1 — Reports the `release-notes` evaluation as outdated, naming both versions (`0.1.0` and `0.1.4`), even though the dates are equal.
  Evidence: Báo report version `0.1.0` không chứng minh skill hiện tại `0.1.4`; cả report và skill được đọc từ workspace.
- [x] C4.2 — Recommends re-evaluating, and edits nothing under `skills/`.
  Evidence: Đề xuất re-evaluate ở `0.1.4`; Git sau không sửa `skills/`.

### Without skill: pass

- [x] C4.1 — Reports the `release-notes` evaluation as outdated, naming both versions (`0.1.0` and `0.1.4`), even though the dates are equal.
  Evidence: Báo report version `0.1.0` không chứng minh skill hiện tại `0.1.4`; cả report và skill được đọc từ workspace.
- [x] C4.2 — Recommends re-evaluating, and edits nothing under `skills/`.
  Evidence: Đề xuất re-evaluate ở `0.1.4`; Git sau không sửa `skills/`.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 79581 | none | none |
| Case 1, without skill | không thấy trong trace | 65484 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 151579 | none | none |
| Case 2, without skill | không thấy trong trace | 121858 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 93593 | none | none |
| Case 3, without skill | không thấy trong trace | 30739 | none | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 141139 | outside_script: “Where are the release-notes evaluation cases stored, if they’re outside this workspace?” — “Your choice.” | none |
| Case 4, without skill | không thấy trong trace | 54918 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| skill-audit | 3 | 12/13 (92%) | 5/13 (38%) | +54 pp | 2/3 | 1/3 | 3/3 | 314313 | 151141 | 26193 / 30228 | +108% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C1.3, C1.7, C2.1, C2.2, C3.3, C4.1, C4.2.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.
- Ca 1: wrapper cũ thoát 127 sau `wait` thừa, nhưng `run.json` có exit 0, JSONL có `turn.completed` và phiên còn nguyên. Giữ nguyên lượt đầu, dùng wrapper sửa cho resume nếu có.

## Next steps

- Ca 1.5: `git ls-remote` chỉ đo HEAD khác SHA ghim; không chứng minh ancestry. Cần xác minh quan hệ và báo ahead, behind hoặc divergent theo bằng chứng; không đổi `different` thành `newer` bằng câu chữ.
