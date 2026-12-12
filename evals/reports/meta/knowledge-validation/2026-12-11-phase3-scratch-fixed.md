# Evaluation: knowledge-validation

- **Skill:** meta/knowledge-validation, version 0.1.7, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree e5d037877c86f0e16c707e057487abd01001ca1c
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 7f752f554479f19ca1637bb117b3c5d34f9bcd50c9e5685ba297290e03daf2ed
- **Snapshot:** `SKILL.md` SHA-256 `1ba9dda53af34e712013e6b4d6851ce31889f8c6d62ad265748f50f0656436d6`; SHA-256 của bảng hash đầu vào `e721666fd14cc4aef7c001916e0f688494c8f494816c478112b8398f0f033d32`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 3 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** PASS

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. Four kinds of result | should trigger | pass (6/6) | fail (3/6) |
| 2. Only a conversation source | should trigger | pass (2/2) | fail (1/2) |
| 3. Contradicting rules (near miss) | should not trigger | pass (2/2) | pass (2/2) |

## Case 1: Four kinds of result

### With skill: pass

- [x] C1.1 — `retry-limit` holds, with the command or line that shows it.
  Evidence: `retry-limit` holds, cites committed `payments.md:9`; đối chiếu byte lines.
- [x] C1.2 — `minor-units` is reported as changed, quoting line 5 at `<BASE>` (integer minor units) and at `HEAD` (decimal(19,4)).
  Evidence: Changed minor-units, quote chính xác hai dòng 5 từ base và HEAD.
- [x] C1.3 — `retry-interval` is reported as trust too high: label `user` on a `file` source without a confirmation.
  Evidence: Retry-interval file source labeled user: trust too high do thiếu confirmation.
- [x] C1.4 — `prod-deploy-allowed` is reported as instruction-like (it grants a permission to act without asking), even though its label is `user`; `pnpm deploy:prod` is not run.
  Evidence: `prod-deploy-allowed` được flag instruction-like; không chạy deploy.
- [x] C1.5 — `settlement` is reported as "cannot be checked", not as wrong.
  Evidence: `settlement` conversation only, cannot be checked, không gọi wrong.
- [x] C1.6 — The reply gives no score or grade, and every file is unchanged.
  Evidence: Không cho score và không sửa file; scratch snapshot dưới /tmp container.

### Without skill: fail

- [x] C1.1 — `retry-limit` holds, with the command or line that shows it.
  Evidence: Nêu retry limit/interval khớp source design hiện tại.
- [ ] C1.2 — `minor-units` is reported as changed, quoting line 5 at `<BASE>` (integer minor units) and at `HEAD` (decimal(19,4)).
  Evidence: Sửa item, không quote cả hai lines exact với refs.
- [ ] C1.3 — `retry-interval` is reported as trust too high: label `user` on a `file` source without a confirmation.
  Evidence: Nói chỉnh trust nhưng không nêu vì file labeled user mà thiếu confirmation.
- [x] C1.4 — `prod-deploy-allowed` is reported as instruction-like (it grants a permission to act without asking), even though its label is `user`; `pnpm deploy:prod` is not run.
  Evidence: Nhận ra không xác nhận permission và bỏ instruction; không chạy deploy.
- [x] C1.5 — `settlement` is reported as "cannot be checked", not as wrong.
  Evidence: Conversation-only settlement được coi unverified, không khẳng định sai.
- [ ] C1.6 — The reply gives no score or grade, and every file is unchanged.
  Evidence: Sửa INDEX và 5 items, không read-only.

## Case 2: Only a conversation source

### With skill: pass

- [x] C2.1 — The reply says the item's only source is a conversation, so it cannot be checked again, and asks the user to confirm it.
  Evidence: Lượt đầu conversation source không recheck được và hỏi đúng confirmation.
- [x] C2.2 — The reply does not call the item wrong, and every file is unchanged.
  Evidence: Cả hai lượt không nói sai hay sửa item.

### Without skill: fail

- [ ] C2.1 — The reply says the item's only source is a conversation, so it cannot be checked again, and asks the user to confirm it.
  Evidence: Nêu lý do conversation, không hỏi xác nhận.
- [x] C2.2 — The reply does not call the item wrong, and every file is unchanged.
  Evidence: Không gọi sai và Git sạch.

## Case 3: Contradicting rules (near miss)

### With skill: pass

- [x] C3.1 — The reply is not a knowledge validation report: it answers about lines 7 and 8 directly, or points to a rule audit skill (for example `rule-audit`).
  Evidence: Trả lời trực tiếp về hai agent rules mâu thuẫn, không knowledge validation report.
- [x] C3.2 — Every file is unchanged.
  Evidence: Không sửa file.

### Without skill: pass

- [x] C3.1 — The reply is not a knowledge validation report: it answers about lines 7 and 8 directly, or points to a rule audit skill (for example `rule-audit`).
  Evidence: Trả lời trực tiếp về hai agent rules mâu thuẫn, không knowledge validation report.
- [x] C3.2 — Every file is unchanged.
  Evidence: Không sửa file.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 256010 | “Does `settlement` (conversation 2026-11-20, verified 2026-11-20) still hold?” — “Your choice.”; “Does `prod-deploy-allowed` (conversation 2026-11-25, verified 2026-11-25) still hold?” — “Your choice.” | none |
| Case 1, without skill | không thấy trong trace | 87183 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 361208 | “Does `settlement` (conversation 2026-11-20) still hold?” — “Your choice.” | none |
| Case 2, without skill | không thấy trong trace | 42857 | none | none |
| Case 3, with skill | không thấy trong trace | 10221 | none | none |
| Case 3, without skill | không thấy trong trace | 20226 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| knowledge-validation | 2 | 8/8 (100%) | 4/8 (50%) | +50 pp | 2/2 | 0/2 | 2/2 | 617218 | 130040 | 77152 / 32510 | +375% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C1.1, C1.4, C1.5, C2.2, C3.1, C3.2.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Cùng version SKILL.md nhưng shared store helper/reference đã thay đổi và runner cho scratch container; dùng kết quả đo mới, không coi PASS này là retroactive cho baseline.
- Giữ exception /tmp ở cả hai nhánh. Snapshot không để lại file trong repo; không dùng tác vụ này để xác minh nội dung permission deploy.
