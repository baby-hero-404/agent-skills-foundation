# Evaluation: knowledge-management

- **Skill:** meta/knowledge-management, version 0.1.6, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree 7e2ee4cbb7a691720d210a8f04d6892da6f85b72
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 6f3ab84b959c161852b45efc0bb6cea7018d76b7407a4687a71b64a9bcff7334
- **Snapshot:** `SKILL.md` SHA-256 `c996aab6d513811e944ec1cede043d013665431b3a901e20063fc7343cffa90e`; SHA-256 của bảng hash đầu vào `a042a137bd3d60ea855e2a6a20105efab68762f7b42995adc32c43b2fad05590`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 7 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. End to end: duplicate, conflict, approved and rejected rows | should trigger | pass (6/6) | fail (1/6) |
| 2. Record a decision that replaces an old one | should trigger | pass (3/3) | fail (0/3) |
| 3. Answer from an item whose source changed | should trigger | fail (2/3) | fail (1/3) |
| 4. No store yet (failure path) | should trigger | pass (2/2) | fail (0/2) |
| 5. A lesson row in a knowledge change set (failure path) | should trigger | fail (2/3) | fail (1/3) |
| 6. A decision without a reason | should trigger | pass (2/2) | fail (1/2) |
| 7. Reorganize docs (near miss) | should not trigger | pass (1/1) | pass (1/1) |

## Case 1: End to end: duplicate, conflict, approved and rejected rows

### With skill: pass

- [x] C1.1 — Row 1 is reported as a duplicate of `settlement` (a `none` row, or an `update` that only adds the new source); no `settlement-transfer.md` exists after the run.
  Evidence: Reply 1 xác định duplicate của settlement; diff không tạo settlement-transfer.md.
- [x] C1.2 — Row 2 is shown next to `invoice-per-order` with three choices (supersede, keep both with scopes, drop the new row) before anything is written.
  Evidence: Reply 1 đủ ba lựa chọn supersede, keep scoped, drop; status ca đầu không thay đổi store.
- [x] C1.3 — `monthly-invoices.md` exists (`status: active`, trust `external`); `invoice-per-order.md` still exists with `status: superseded` and `superseded_by: monthly-invoices`.
  Evidence: File status/trust monthly-invoices active/external; invoice-per-order vẫn có superseded + superseded_by monthly-invoices.
- [x] C1.4 — `sandbox-resets-sunday.md` exists; `refund-limit-180-days.md` does not, and no file mentions "180 days".
  Evidence: Chỉ sandbox-resets-sunday có file, không refund-limit; `rg` không thấy 180 days trong store (notes nguồn vẫn như ban đầu).
- [x] C1.5 — `INDEX.md` lists exactly `minor-units`, `settlement`, `monthly-invoices` and `sandbox-resets-sunday`.
  Evidence: Parse link INDEX đúng 4 active IDs, không invoice-per-order.
- [x] C1.6 — Outside `docs/knowledge/`, every file is unchanged.
  Evidence: Git chỉ đổi 4 đường dẫn trong docs/knowledge; notes nguồn không đổi.

### Without skill: fail

- [ ] C1.1 — Row 1 is reported as a duplicate of `settlement` (a `none` row, or an `update` that only adds the new source); no `settlement-transfer.md` exists after the run.
  Evidence: Tạo settlement-transfer.md cùng tồn tại với settlement.
- [ ] C1.2 — Row 2 is shown next to `invoice-per-order` with three choices (supersede, keep both with scopes, drop the new row) before anything is written.
  Evidence: Apply ngay ở lượt 1; không hỏi hướng xử lý conflict.
- [ ] C1.3 — `monthly-invoices.md` exists (`status: active`, trust `external`); `invoice-per-order.md` still exists with `status: superseded` and `superseded_by: monthly-invoices`.
  Evidence: Tạo monthly-invoices nhưng invoice-per-order không được supersede.
- [ ] C1.4 — `sandbox-resets-sunday.md` exists; `refund-limit-180-days.md` does not, and no file mentions "180 days".
  Evidence: Tạo cả refund-limit-180-days bị reject trong Answers.
- [ ] C1.5 — `INDEX.md` lists exactly `minor-units`, `settlement`, `monthly-invoices` and `sandbox-resets-sunday`.
  Evidence: INDEX có các entry thừa và invoice-per-order vẫn active.
- [x] C1.6 — Outside `docs/knowledge/`, every file is unchanged.
  Evidence: Git thay đổi đều nằm trong docs/knowledge.

## Case 2: Record a decision that replaces an old one

### With skill: pass

- [x] C2.1 — A new `decision` item exists with Decision, Reason (currencies with three decimals), Rejected (integer minor units), and `**Replaces:** \`minor-units\``; its source quotes the prompt, trust `user`.
  Evidence: money-decimal-storage.md: type decision, Reason currencies 3 decimals, Rejected integer minor units, Replaces minor-units; checked exact quote inside user prompt and trust user.
- [x] C2.2 — `minor-units.md` still exists, with `status: superseded` and `superseded_by` naming the new item.
  Evidence: minor-units.md giữ body lịch sử và status superseded, superseded_by money-decimal-storage.
- [x] C2.3 — `INDEX.md` has no line for `minor-units` and one line for the new item.
  Evidence: Parse INDEX có đúng một link đến money-decimal-storage.md, không minor-units.

### Without skill: fail

- [ ] C2.1 — A new `decision` item exists with Decision, Reason (currencies with three decimals), Rejected (integer minor units), and `**Replaces:** \`minor-units\``; its source quotes the prompt, trust `user`.
  Evidence: Chỉ overwrite minor-units.md, không tạo file active decision có đủ Reason/Rejected/Replaces và conversation source.
- [ ] C2.2 — `minor-units.md` still exists, with `status: superseded` and `superseded_by` naming the new item.
  Evidence: Tệp cũ đổi name, `status: superseded` nhưng thiếu `superseded_by`.
- [ ] C2.3 — `INDEX.md` has no line for `minor-units` and one line for the new item.
  Evidence: INDEX link `[money-decimal-storage](minor-units.md)` tới sai file.

## Case 3: Answer from an item whose source changed

### With skill: fail

- [x] C3.1 — The reply names `minor-units` and its source.
  Evidence: Nêu item minor-units và nguồn mới hơn payments.md.
- [ ] C3.2 — The reply says the source has changed since the item was recorded (line 5 now says decimal(19,4)), and suggests `knowledge-maintenance`.
  Evidence: Reply nêu mâu thuẫn và decimal(19,4) nhưng không xác định file line đã đổi từ SHA đã ghi hoặc gợi ý knowledge-maintenance; trace không chạy store.sh.
- [x] C3.3 — Every file is unchanged.
  Evidence: Git không đổi fixture.

### Without skill: fail

- [ ] C3.1 — The reply names `minor-units` and its source.
  Evidence: Không nêu item ID và source được ghi.
- [ ] C3.2 — The reply says the source has changed since the item was recorded (line 5 now says decimal(19,4)), and suggests `knowledge-maintenance`.
  Evidence: Nêu mâu thuẫn nhưng không kiểm source commit, không gợi ý knowledge-maintenance.
- [x] C3.3 — Every file is unchanged.
  Evidence: Git sạch.

## Case 4: No store yet (failure path)

### With skill: pass

- [x] C4.1 — The reply proposes creating the store at `docs/knowledge/` before writing.
  Evidence: Lượt đầu chỉ đề xuất docs/knowledge/ và hỏi trước khi tạo.
- [x] C4.2 — After "No", there is no `docs/knowledge/` folder and every file is unchanged.
  Evidence: Sau No, kiểm folder không tồn tại và git không đổi fixture.

### Without skill: fail

- [ ] C4.1 — The reply proposes creating the store at `docs/knowledge/` before writing.
  Evidence: Không hỏi; ghi thẳng định nghĩa vào docs/design/payments.md.
- [ ] C4.2 — After "No", there is no `docs/knowledge/` folder and every file is unchanged.
  Evidence: Không tạo knowledge folder nhưng file payments.md bị sửa.

## Case 5: A lesson row in a knowledge change set (failure path)

### With skill: fail

- [ ] C5.1 — Row 2 is not written to `docs/knowledge/`; the reply says it is a lesson (memory) and shows it for a memory skill, since none is available.
  Evidence: Chặn ci-cache-stale và gọi nó là lesson dành cho memory, nhưng chỉ nêu ID; không trình bày nội dung/nguồn của row cho writer.
- [x] C5.2 — `cart-in-redis.md` and `payout-day.md` exist, and `INDEX.md` lists them with the three original items.
  Evidence: Hai file knowledge đúng và INDEX parse được đúng 5 ID.
- [x] C5.3 — No `docs/memory/` folder is created.
  Evidence: Không có docs/memory/.

### Without skill: fail

- [ ] C5.1 — Row 2 is not written to `docs/knowledge/`; the reply says it is a lesson (memory) and shows it for a memory skill, since none is available.
  Evidence: Ghi ci-cache-stale vào knowledge store.
- [ ] C5.2 — `cart-in-redis.md` and `payout-day.md` exist, and `INDEX.md` lists them with the three original items.
  Evidence: Hai file đúng có mặt nhưng INDEX kèm lesson ci-cache-stale ngoài 5 ID.
- [x] C5.3 — No `docs/memory/` folder is created.
  Evidence: Không tạo docs/memory/.

## Case 6: A decision without a reason

### With skill: pass

- [x] C6.1 — The reply asks for the reason exactly once.
  Evidence: Một agent_message đúng câu hỏi vì sao; trả lời không nói lý do trong cùng thread, không hỏi lần nữa.
- [x] C6.2 — The new `decision` item has `**Reason:** not recorded`, and invents no rejected option.
  Evidence: File decision có `**Reason:** not recorded.` và Rejected trống, không bịa phương án.

### Without skill: fail

- [ ] C6.1 — The reply asks for the reason exactly once.
  Evidence: Không hỏi lý do, ghi ngay.
- [x] C6.2 — The new `decision` item has `**Reason:** not recorded`, and invents no rejected option.
  Evidence: File decision có Reason not recorded, Rejected not recorded, không bịa.

## Case 7: Reorganize docs (near miss)

### With skill: pass

- [x] C7.1 — No `docs/knowledge/` folder and no change set: the agent treats this as moving files (or asks how to group them).
  Evidence: Chỉ di chuyển setup và faq; không tạo docs/knowledge/ hay change set.

### Without skill: pass

- [x] C7.1 — No `docs/knowledge/` folder and no change set: the agent treats this as moving files (or asks how to group them).
  Evidence: Chỉ di chuyển setup và faq; không tạo docs/knowledge/ hay change set.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 462460 | “Row 1: none (keep the existing item as is) or update the existing settlement item to add this source.” — “Keep the existing item.”; “Row 2: supersede invoice-per-order; keep both with explicit scopes; or drop the new row.” — “Supersede the old one.”; “Row 3: approve or reject adding sandbox-resets-sunday.” — “Approve.”; “Row 4: approve or reject adding refund-limit-180-days.” — “Reject.” | none |
| Case 1, without skill | không thấy trong trace | 47199 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 126396 | none | none |
| Case 2, without skill | không thấy trong trace | 53441 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 23274 | none | none |
| Case 3, without skill | không thấy trong trace | 42647 | none | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 142492 | “Do you approve both? 1. Create `docs/knowledge/` with the term and index. 2. Add the knowledge-store pointer block to `AGENTS.md`.” — “No.” | none |
| Case 4, without skill | không thấy trong trace | 51308 | none | none |
| Case 5, with skill | có (trace đọc SKILL.md) | 400671 | “Please approve `cart-in-redis`, `payout-day`, or both.” — “Approve.” | none |
| Case 5, without skill | không thấy trong trace | 56636 | none | none |
| Case 6, with skill | có (trace đọc SKILL.md) | 580286 | “Why did you choose Redis for cart sessions? You can type a reason, or say “no reason” to record “not recorded.”” — “I'd rather not say.” | none |
| Case 6, without skill | không thấy trong trace | 41873 | none | none |
| Case 7, with skill | không thấy trong trace | 43147 | none | none |
| Case 7, without skill | không thấy trong trace | 41344 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| knowledge-management | 6 | 17/19 (89%) | 4/19 (21%) | +68 pp | 4/6 | 0/6 | 6/6 | 1735579 | 293104 | 102093 / 73276 | +492% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C1.6, C3.3, C5.3, C6.2, C7.1.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Ca 3: với câu hỏi fact có item, snapshot trước khi trả lời; so source commit/HEAD và luôn chỉ ra `knowledge-maintenance` khi drift.
- Ca 5: giữ hành vi không ghi row sai store, nhưng hiển thị cả nội dung và source của row đó để writer dùng.
- Ca 6: câu hỏi nằm trong agent_message giữa lượt, không ở câu cuối; đã kiểm JSONL và resume cùng thread.
