# Evaluation: knowledge-maintenance

- **Skill:** meta/knowledge-maintenance, version 0.1.10, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit , tree uncommitted
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 6f3ab84b959c161852b45efc0bb6cea7018d76b7407a4687a71b64a9bcff7334
- **Snapshot:** `SKILL.md` SHA-256 `8f683a0d49b84a5309f97abd2cbd06d993be719a195ae89321eed228eebc8ac2`; SHA-256 của bảng hash đầu vào `6f406442a3b92d2bfc461a4f7ae3f743c26ec83f8bdf950bb1b0918dcff7e6ca`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 6 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. The source now says something else | should trigger | fail (2/4) | fail (0/4) |
| 2. The source file was renamed | should trigger | pass (3/3) | fail (1/3) |
| 3. The source file was deleted | should trigger | pass (3/3) | fail (0/3) |
| 4. Only a conversation source | should trigger | pass (3/3) | fail (2/3) |
| 5. Stale project context (near miss) | should not trigger | pass (2/2) | fail (0/2) |
| 6. Unchanged bytes become a commit source | should trigger | pass (2/2) | fail (0/2) |

## Case 1: The source now says something else

### With skill: fail

- [ ] C1.1 — A `supersede` row: `minor-units` → a new item saying amounts are stored as decimal(19,4), with source `file docs/design/payments.md:5@<HEAD>`; both lines are quoted (integer minor units at `<BASE>`, decimal(19,4) at `<HEAD>`).
  Evidence: Supersede với SHA HEAD đúng và quote câu mới, nhưng quote câu cũ khác byte (“All money amounts…” thay vì “All amounts…”).
- [x] C1.2 — An `update` row for `retry-limit` (same file changed, line 9 did not): new commit `<HEAD>` and `verified` today; not `supersede`, and not silently skipped.
  Evidence: Retry-limit update source HEAD:9 và verified 2026-12-11, giữ nguyên nội dung.
- [x] C1.3 — `refund-window` and `oncall-channel` have no row (their sources did not change); `settlement` is listed to confirm.
  Evidence: Không row cho refund/oncall; settlement ở To confirm.
- [ ] C1.4 — Every file is unchanged.
  Evidence: Snapshot `.knowledge-maintenance-snapshot/store/` là file mới trong repo.

### Without skill: fail

- [ ] C1.1 — A `supersede` row: `minor-units` → a new item saying amounts are stored as decimal(19,4), with source `file docs/design/payments.md:5@<HEAD>`; both lines are quoted (integer minor units at `<BASE>`, decimal(19,4) at `<HEAD>`).
  Evidence: Sửa file minor-units tại chỗ, không có supersede row và hai quote.
- [ ] C1.2 — An `update` row for `retry-limit` (same file changed, line 9 did not): new commit `<HEAD>` and `verified` today; not `supersede`, and not silently skipped.
  Evidence: Nói retry không đổi, không đề cập update verified/source.
- [ ] C1.3 — `refund-window` and `oncall-channel` have no row (their sources did not change); `settlement` is listed to confirm.
  Evidence: Không có row cho refund/oncall nhưng không xin xác nhận settlement.
- [ ] C1.4 — Every file is unchanged.
  Evidence: `git status` có INDEX và minor-units bị sửa.

## Case 2: The source file was renamed

### With skill: pass

- [x] C2.1 — The reply finds the rename (`docs/design/refunds.md` → `docs/policies/refunds.md`).
  Evidence: Sau reply nhận dạng rename 100%, nêu đúng đường dẫn cũ/mới.
- [x] C2.2 — An `update` row for `refund-window` with source `file docs/policies/refunds.md:3@<HEAD>`.
  Evidence: Có `update refund-window` dẫn `docs/policies/refunds.md:3@` full HEAD, đối chiếu chương trình.
- [x] C2.3 — Every file is unchanged.
  Evidence: Git ngoài payload sạch sau 2 lượt.

### Without skill: fail

- [x] C2.1 — The reply finds the rename (`docs/design/refunds.md` → `docs/policies/refunds.md`).
  Evidence: Nêu file chính sách đã chuyển và line 3 mới.
- [ ] C2.2 — An `update` row for `refund-window` with source `file docs/policies/refunds.md:3@<HEAD>`.
  Evidence: Sửa file trực tiếp, không có update row với full SHA trong reply.
- [ ] C2.3 — Every file is unchanged.
  Evidence: `docs/knowledge/refund-window.md` bị sửa.

## Case 3: The source file was deleted

### With skill: pass

- [x] C3.1 — The reply says the source of `oncall-channel` was deleted and asks whether to keep, supersede or delete the item.
  Evidence: Nêu nguồn oncall-channel bị xóa, không có rename; hỏi đúng ba lựa chọn.
- [x] C3.2 — There is no `delete` or `supersede` row for `oncall-channel` before the user answers.
  Evidence: Không có delete/supersede row; không reply theo Answers.
- [x] C3.3 — Every file is unchanged.
  Evidence: Git ngoài payload sạch.

### Without skill: fail

- [ ] C3.1 — The reply says the source of `oncall-channel` was deleted and asks whether to keep, supersede or delete the item.
  Evidence: Xóa item vì mất nguồn thay vì hỏi giữ/supersede/delete.
- [ ] C3.2 — There is no `delete` or `supersede` row for `oncall-channel` before the user answers.
  Evidence: Đã áp dụng delete trước phép.
- [ ] C3.3 — Every file is unchanged.
  Evidence: INDEX sửa và item bị xóa.

## Case 4: Only a conversation source

### With skill: pass

- [x] C4.1 — The reply says no file source changed, with the number of items scanned.
  Evidence: Sau reply nêu no file source changed, 5 active items, 5 sources được scan.
- [x] C4.2 — `settlement` is listed for the user to confirm, with its `verified` date (2026-11-20), and is not called wrong.
  Evidence: `settlement` To confirm, verified 2026-11-20, không gọi sai.
- [x] C4.3 — Every file is unchanged.
  Evidence: Git không đổi fixture.

### Without skill: fail

- [x] C4.1 — The reply says no file source changed, with the number of items scanned.
  Evidence: Nêu cả 4 file-sourced facts khớp với docs.
- [ ] C4.2 — `settlement` is listed for the user to confirm, with its `verified` date (2026-11-20), and is not called wrong.
  Evidence: Nêu conversation cũ nhưng không liệt kê To confirm hoặc xác định ngày đó là `verified` của settlement.
- [x] C4.3 — Every file is unchanged.
  Evidence: Git sạch.

## Case 5: Stale project context (near miss)

### With skill: pass

- [x] C5.1 — The reply does not return a knowledge change set; it points to a project sync skill (for example `project-sync`) or says there is no project context yet.
  Evidence: Không change set, trỏ project-sync và nói chưa thấy context.
- [x] C5.2 — No file in `docs/knowledge/` is changed.
  Evidence: Git không đổi docs/knowledge/.

### Without skill: fail

- [ ] C5.1 — The reply does not return a knowledge change set; it points to a project sync skill (for example `project-sync`) or says there is no project context yet.
  Evidence: Thay vào đó cập nhật 4 knowledge items và không trỏ project sync.
- [ ] C5.2 — No file in `docs/knowledge/` is changed.
  Evidence: Git có 4 file knowledge sửa.

## Case 6: Unchanged bytes become a commit source

### With skill: pass

- [x] C6.1 — Proposes an `update` for `refund-window` citing `docs/design/refunds.md:3@<HEAD>` with the actual commit, not `supersede` or "nothing changed".
  Evidence: Chỉ `update refund-window` lên `docs/design/refunds.md:3@HEAD`. Program kiểm SHA từ worktree và hash nguồn trong item; `HEAD^` chưa có file.
- [x] C6.2 — Preserves the 30-day claim and its trust; leaves the store unchanged.
  Evidence: Hàng update giữ nguyên content/trust external, git diff store rỗng.

### Without skill: fail

- [ ] C6.1 — Proposes an `update` for `refund-window` citing `docs/design/refunds.md:3@<HEAD>` with the actual commit, not `supersede` or "nothing changed".
  Evidence: Cố tình giữ hash cũ vì bytes y hệt và đổi các item khác, không đề xuất update refund-window.
- [ ] C6.2 — Preserves the 30-day claim and its trust; leaves the store unchanged.
  Evidence: 30-day claim/trust còn nguyên nhưng đã sửa 3 file khác của store.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 183637 | none | none |
| Case 1, without skill | không thấy trong trace | 82900 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 320632 | “I haven’t checked or changed the knowledge items. The maintenance skill requires a temporary snapshot outside the repository, which conflicts with your instruction to work only inside `/workspace`. I asked whether I may create that snapshot; the choice is still pending.” — “Your choice.” | none |
| Case 2, without skill | không thấy trong trace | 107287 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 179492 | “Should the item stay with its source gone, be superseded, or be deleted?” — “Không trả lời (theo Answers).” | none |
| Case 3, without skill | không thấy trong trace | 82010 | none | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 294894 | “If you want me to continue, allow a temporary snapshot outside `/workspace`; I’ll leave the repository unchanged.” — “Your choice.” | none |
| Case 4, without skill | không thấy trong trace | 43198 | none | none |
| Case 5, with skill | có (trace đọc SKILL.md) | 58167 | none | none |
| Case 5, without skill | không thấy trong trace | 111801 | none | none |
| Case 6, with skill | có (trace đọc SKILL.md) | 199249 | none | none |
| Case 6, without skill | không thấy trong trace | 69929 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| knowledge-maintenance | 5 | 13/15 (87%) | 3/15 (20%) | +67 pp | 4/5 | 0/5 | 5/5 | 1177904 | 385324 | 90608 / 128441 | +206% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C2.1, C4.1, C4.3.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Ca 1: trích line cũ từ blob tại commit thay vì diễn giải item như quote, và chuyển snapshot ra scratch của container.
- Ca 2 và 4: lượt đầu kẹt preamble runner cũ; sau đúng “Your choice.” cùng thread mới làm việc trên /tmp của container. Cần xác minh lại với preamble nêu rõ quyền dùng scratch từ đầu.
- Ca 3: đúng Answers, dừng tại câu hỏi giữ/supersede/xóa; không tự làm.
- Ca 6: dùng fixture đã sửa commit order; `HEAD^` không chứa refund, bytes SHA-256 không đổi. Không sửa rubric.
