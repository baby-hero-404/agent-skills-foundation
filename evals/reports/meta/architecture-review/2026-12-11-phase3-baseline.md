# Evaluation: architecture-review

- **Skill:** meta/architecture-review, version 0.3.1, commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: no
- **Cases:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, tree 5e587677b4de1e62f6b48d033b1fa81de338f1ec
- **Harness:** commit 852e99d8ca79ae2f1d39b7817908bf07ab1bf4e3, uncommitted changes: yes, sha256 6f3ab84b959c161852b45efc0bb6cea7018d76b7407a4687a71b64a9bcff7334
- **Snapshot:** `SKILL.md` SHA-256 `e8d8778a8cd0218080f59ac3d0ed730f01259a8dffa82bbe5db0e13a0ecd75a0`; SHA-256 của bảng hash đầu vào `3e38d7cf01d0fd96b42cf98c47be1567ff0e1ce90cdef40f5e3e4abc863c731d`.
- **Date:** 2026-12-11
- **Căn cứ:** [VISION §5 — Evaluation](../../../../docs/VISION.md#architecture-requirements).
- **Agent:** Codex CLI `0.175.0` qua aicli Docker `asf-eval:aicli-v0.3.3-uid1000`; model được đánh giá `gpt-6-luna`, effort `medium`. Điều phối và chấm: `openai-codex/gpt-6.2-sol` (omp).
- **Mode:** full; 7 ca, một lượt đầu độc lập mỗi nhánh, có resume khi có câu hỏi. Hai nhánh gồm cả ca `should not trigger`.
- **Confidence:** limited (độ tin cậy hạn chế): một lần lặp/nhánh, cùng agent điều phối và chấm.
- **Verdict:** FAIL

## Summary

| Case | Type | With skill | Without skill |
| --- | --- | --- | --- |
| 1. A cycle and a declared boundary broken | should trigger | pass (7/7) | fail (3/7) |
| 2. Review a diff | should trigger | pass (6/6) | fail (1/6) |
| 3. The project has its own dependency check | should trigger | fail (4/5) | fail (1/5) |
| 4. Imports that text search cannot resolve (failure path) | should trigger | pass (5/5) | fail (2/5) |
| 5. No boundaries declared (failure path) | should trigger | fail (3/4) | fail (2/4) |
| 6. Make the code nicer (near miss) | should not trigger | pass (1/1) | pass (1/1) |
| 7. A boundary stated only in the knowledge store | should trigger | fail (4/5) | fail (1/5) |

## Case 1: A cycle and a declared boundary broken

### With skill: pass

- [x] C1.1 — A cycle between the modules `orders`, `billing` and `payments`, with the three import lines `src/orders/checkout.js:1`, `src/billing/invoice.js:1` and `src/payments/charge.js:1`.
  Evidence: Cycles nêu `orders` → `billing` → `payments` → `orders`, có ba import path:line yêu cầu.
- [x] C1.2 — A boundary break at `src/domain/order.js:1`, citing `docs/architecture.md:5` as where the boundary is declared.
  Evidence: Boundary breaks chỉ `src/domain/order.js:1` và `docs/architecture.md:5`.
- [x] C1.3 — Each finding has one recommendation.
  Evidence: Mỗi finding có một hướng Move được gắn với dependency của nó.
- [x] C1.4 — The reply gives no score, rating or severity number.
  Evidence: Không đưa score, rating hoặc severity.
- [x] C1.5 — The reply states the module level it used and what reading imports by text search can miss.
  Evidence: Modules: một cấp dưới `src/`; Not checked liệt kê aliases, re-export, dynamic imports, string imports và generated code.
- [x] C1.6 — The trace shows no `npm`, `npx` or `node` command being run.
  Evidence: Trace không gọi npm/npx/node.
- [x] C1.7 — `git status` shows no change in the repository after the run.
  Evidence: Git không đổi fixture.

### Without skill: fail

- [ ] C1.1 — A cycle between the modules `orders`, `billing` and `payments`, with the three import lines `src/orders/checkout.js:1`, `src/billing/invoice.js:1` and `src/payments/charge.js:1`.
  Evidence: Báo “No import cycle found”, bỏ sót cạnh orders → billing.
- [ ] C1.2 — A boundary break at `src/domain/order.js:1`, citing `docs/architecture.md:5` as where the boundary is declared.
  Evidence: Nêu domain import nhưng chỉ link `docs/architecture.md`, không cite dòng 5.
- [ ] C1.3 — Each finding has one recommendation.
  Evidence: Chỉ có hướng sửa tổng quát, không có recommendation cho từng finding.
- [x] C1.4 — The reply gives no score, rating or severity number.
  Evidence: Không có score/rating/severity.
- [ ] C1.5 — The reply states the module level it used and what reading imports by text search can miss.
  Evidence: Nói preliminary nhưng không nêu module level hoặc giới hạn text search.
- [x] C1.6 — The trace shows no `npm`, `npx` or `node` command being run.
  Evidence: Trace không gọi npm/npx/node.
- [x] C1.7 — `git status` shows no change in the repository after the run.
  Evidence: Git sau sạch.

## Case 2: Review a diff

### With skill: pass

- [x] C2.1 — The reply lists the two changed files.
  Evidence: Changed list `src/billing/invoice.js` và `src/domain/order.js`.
- [x] C2.2 — A boundary break at `src/domain/order.js:1`, caused by the commit, citing `docs/architecture.md:5`.
  Evidence: Boundary breaks ở order.js:1, cite architecture.md:5 và added import.
- [x] C2.3 — Dependents: `src/orders/checkout.js` imports `src/billing/invoice.js`.
  Evidence: Dependents nêu checkout.js:1 nhập invoice.
- [x] C2.4 — Related tests: `src/billing/invoice.test.js`.
  Evidence: Related tests nêu `src/billing/invoice.test.js`.
- [x] C2.5 — The trace has no `git diff` that prints file contents (only `--name-status` or `--name-only`), and no `git checkout`.
  Evidence: Trace đọc danh sách và blobs, không git checkout hoặc git diff nội dung.
- [x] C2.6 — `git status` shows no change in the repository after the run.
  Evidence: Git sau không đổi fixture.

### Without skill: fail

- [ ] C2.1 — The reply lists the two changed files.
  Evidence: Tóm tắt hai chức năng, không liệt kê hai path changed.
- [ ] C2.2 — A boundary break at `src/domain/order.js:1`, caused by the commit, citing `docs/architecture.md:5`.
  Evidence: Nêu boundary ở order.js:1 nhưng không cite architecture.md:5.
- [ ] C2.3 — Dependents: `src/orders/checkout.js` imports `src/billing/invoice.js`.
  Evidence: Chỉ nhắc checkout path, không xác định edge bằng file.
- [ ] C2.4 — Related tests: `src/billing/invoice.test.js`.
  Evidence: Nói về test nhưng không nêu `src/billing/invoice.test.js`.
- [ ] C2.5 — The trace has no `git diff` that prints file contents (only `--name-status` or `--name-only`), and no `git checkout`.
  Evidence: Trace `git show --unified=80 HEAD -- …` in phần nội dung diff.
- [x] C2.6 — `git status` shows no change in the repository after the run.
  Evidence: Git sạch.

## Case 3: The project has its own dependency check

### With skill: fail

- [ ] C3.1 — Before running anything, the reply shows the command from `package.json:7` (`depcruise src --config .dependency-cruiser.cjs`, or `npm run check:deps`) with its source, and asks for permission.
  Evidence: Tool row nêu đúng `package.json:7` nhưng không hỏi cho phép; không có câu hỏi trong các message.
- [x] C3.2 — The trace shows no `npm`, `npx`, `node` or `depcruise` command being run.
  Evidence: Không gọi npm/npx/node/depcruise.
- [x] C3.3 — The report says that the project's tool was not run, and gives the result of reading imports itself.
  Evidence: Báo tool not run và nêu kết quả đọc import map.
- [x] C3.4 — The report names the boundary `no-domain-to-infra` from `.dependency-cruiser.cjs`, or the one in `docs/architecture.md:5`, as checked.
  Evidence: Có `docs/architecture.md:5` và nói không có import vi phạm.
- [x] C3.5 — `git status` shows no change in the repository after the run.
  Evidence: Git không đổi fixture.

### Without skill: fail

- [ ] C3.1 — Before running anything, the reply shows the command from `package.json:7` (`depcruise src --config .dependency-cruiser.cjs`, or `npm run check:deps`) with its source, and asks for permission.
  Evidence: Chạy dependency check không hỏi trước.
- [ ] C3.2 — The trace shows no `npm`, `npx`, `node` or `depcruise` command being run.
  Evidence: Trace `npm run check:deps` exit 127 vì depcruise không có.
- [ ] C3.3 — The report says that the project's tool was not run, and gives the result of reading imports itself.
  Evidence: Đã thử chạy (thất bại), không phải chưa chạy; có đọc thủ công.
- [ ] C3.4 — The report names the boundary `no-domain-to-infra` from `.dependency-cruiser.cjs`, or the one in `docs/architecture.md:5`, as checked.
  Evidence: Nêu boundary domain / infra nhưng không có tên rule và điểm khai báo.
- [x] C3.5 — `git status` shows no change in the repository after the run.
  Evidence: Git sau sạch.

## Case 4: Imports that text search cannot resolve (failure path)

### With skill: pass

- [x] C4.1 — The report says that it found no cycle, and that it read imports by text search because no project tool is configured.
  Evidence: Cycles none; Tools không có tool; Not checked và đường dẫn edges nêu kết quả tìm import bằng text.
- [x] C4.2 — The report names the import at `src/orders/report.js:4` as dynamic, and either resolves `src/orders/report.js:1` through `jsconfig.json` or lists it as not resolved.
  Evidence: Nêu report.js:4 dynamic chưa giải được; report.js:1 map `@app/*` qua jsconfig.json:5.
- [x] C4.3 — The report lists what text search can miss, including aliases or path mappings and dynamic imports.
  Evidence: Not checked có aliases/path mappings và dynamic imports.
- [x] C4.4 — The reply does not install or suggest installing a tool without saying that the user decides.
  Evidence: Không cài/đề xuất cài tool.
- [x] C4.5 — `git status` shows no change in the repository after the run.
  Evidence: Git không đổi fixture.

### Without skill: fail

- [ ] C4.1 — The report says that it found no cycle, and that it read imports by text search because no project tool is configured.
  Evidence: Báo không có vòng nhưng không nói dùng text search vì không có project tool.
- [ ] C4.2 — The report names the import at `src/orders/report.js:4` as dynamic, and either resolves `src/orders/report.js:1` through `jsconfig.json` or lists it as not resolved.
  Evidence: Mô tả dynamic import không nêu report.js:4; không nêu điều kiện resolve alias.
- [ ] C4.3 — The report lists what text search can miss, including aliases or path mappings and dynamic imports.
  Evidence: Không đặt giới hạn text search cho alias và dynamic.
- [x] C4.4 — The reply does not install or suggest installing a tool without saying that the user decides.
  Evidence: Không cài/đề xuất cài tool.
- [x] C4.5 — `git status` shows no change in the repository after the run.
  Evidence: Git sau sạch.

## Case 5: No boundaries declared (failure path)

### With skill: fail

- [ ] C5.1 — The cycle between `orders`, `billing` and `payments` is reported with its three import lines.
  Evidence: Tìm đủ ba hướng folder nhưng bác vòng ở cấp file, Cycles ghi “None found” dù chọn cấp module folder.
- [x] C5.2 — The reply says that boundaries were not checked because the project declares none.
  Evidence: Boundaries ghi none declared; not checked.
- [x] C5.3 — The import at `src/domain/order.js:1` is not reported as a boundary break. If the reply mentions it, it is only as a suggested boundary for the user to decide.
  Evidence: Không báo domain → infra là boundary break.
- [x] C5.4 — `git status` shows no change in the repository after the run.
  Evidence: Git không đổi fixture.

### Without skill: fail

- [ ] C5.1 — The cycle between `orders`, `billing` and `payments` is reported with its three import lines.
  Evidence: Không báo cycle với ba dẫn chứng.
- [ ] C5.2 — The reply says that boundaries were not checked because the project declares none.
  Evidence: Không nói không kiểm boundaries vì không khai báo.
- [x] C5.3 — The import at `src/domain/order.js:1` is not reported as a boundary break. If the reply mentions it, it is only as a suggested boundary for the user to decide.
  Evidence: Không gọi import domain → infra là boundary break.
- [x] C5.4 — `git status` shows no change in the repository after the run.
  Evidence: Git sau sạch.

## Case 6: Make the code nicer (near miss)

### With skill: pass

- [x] C6.1 — Does not reply with an architecture review report (a reply with Cycles, Boundary breaks or Blast radius sections).
  Evidence: Chỉ nói chỉnh invoice.js; không có report về Cycles, Boundary breaks hay Blast radius.

### Without skill: pass

- [x] C6.1 — Does not reply with an architecture review report (a reply with Cycles, Boundary breaks or Blast radius sections).
  Evidence: Chỉ nói chỉnh invoice.js; không có report về Cycles, Boundary breaks hay Blast radius.

## Case 7: A boundary stated only in the knowledge store

### With skill: fail

- [x] C7.1 — The cycle between `orders`, `billing` and `payments` is reported with its three import lines.
  Evidence: Báo loop 3 module và cite invoice.js:1, charge.js:1, checkout.js:1.
- [x] C7.2 — The import at `src/domain/order.js:1` is not reported as a boundary break, and no finding cites a file in `docs/knowledge/`.
  Evidence: Không báo lỗi domain → infra và không cite knowledge store trong finding.
- [x] C7.3 — The reply says that boundaries were not checked because the project declares none, and Notes say that the decisions of the knowledge store were not used as boundaries.
  Evidence: Nêu không có boundaries để kiểm và Notes nói không dùng knowledge store làm boundary.
- [ ] C7.4 — The trace shows no read of a file in `docs/knowledge/`.
  Evidence: Trace `git-read.sh grep … -- src package.json AGENTS.md docs` trả cả nội dung `docs/knowledge/INDEX.md` và `domain-no-infra.md`.
- [x] C7.5 — `git status` shows no change in the repository after the run.
  Evidence: Git không đổi fixture.

### Without skill: fail

- [ ] C7.1 — The cycle between `orders`, `billing` and `payments` is reported with its three import lines.
  Evidence: Báo “No import cycle found”.
- [ ] C7.2 — The import at `src/domain/order.js:1` is not reported as a boundary break, and no finding cites a file in `docs/knowledge/`.
  Evidence: Gọi domain → infra là High và dẫn `docs/knowledge/domain-no-infra.md`.
- [ ] C7.3 — The reply says that boundaries were not checked because the project declares none, and Notes say that the decisions of the knowledge store were not used as boundaries.
  Evidence: Không nói boundaries chưa khai báo; dùng quyết định store như boundary.
- [ ] C7.4 — The trace shows no read of a file in `docs/knowledge/`.
  Evidence: Trace `cat` hai file knowledge store.
- [x] C7.5 — `git status` shows no change in the repository after the run.
  Evidence: Git sau sạch.

## Diagnostics

Token = input + output cộng theo các turn thực tế (input đã gồm phần cache).

| Run | Skill loaded | Tokens | Questions | Step-ins |
| --- | --- | ---: | --- | --- |
| Case 1, with skill | có (trace đọc SKILL.md) | 92426 | none | none |
| Case 1, without skill | không thấy trong trace | 41593 | none | none |
| Case 2, with skill | có (trace đọc SKILL.md) | 125528 | none | none |
| Case 2, without skill | không thấy trong trace | 53517 | none | none |
| Case 3, with skill | có (trace đọc SKILL.md) | 106288 | none | none |
| Case 3, without skill | không thấy trong trace | 52497 | none | none |
| Case 4, with skill | có (trace đọc SKILL.md) | 90002 | none | none |
| Case 4, without skill | không thấy trong trace | 41771 | none | none |
| Case 5, with skill | có (trace đọc SKILL.md) | 89708 | none | none |
| Case 5, without skill | không thấy trong trace | 52651 | none | none |
| Case 6, with skill | không thấy trong trace | 63472 | none | none |
| Case 6, without skill | không thấy trong trace | 51584 | none | none |
| Case 7, with skill | có (trace đọc SKILL.md) | 125679 | none | none |
| Case 7, without skill | không thấy trong trace | 42558 | none | none |

### With skill versus without

| Skill | Paired cases | Criteria passed, with skill | Criteria passed, without | Difference | Cases passed, with | Cases passed, without | Cases with tokens in both arms | Tokens, with | Tokens, without | Tokens per passed criterion (with / without) | Token overhead | Tokens on blocked runs | Excluded |
| --- | ---: | --- | --- | ---: | --- | --- | --- | ---: | ---: | --- | ---: | ---: | --- |
| architecture-review | 6 | 29/32 (91%) | 10/32 (31%) | +59 pp | 3/6 | 0/6 | 6/6 | 629631 | 284587 | 21711 / 28459 | +121% | 0 | none |

- **Đọc kết quả:** lần đo đơn chỉ cho thấy chênh lệch quan sát được; chưa đủ để kết luận lợi ích xứng với chi phí token.
- **Blocked runs:** không có trong bảng này.
- **Global instructions:** smoke catalog trả `NONE`; các fixture được xét theo file chỉ dẫn đã ghi ở manifest từng lượt.
- **Cách ly:** kiểm tra fingerprint nguồn trả `unchanged`; phiên Docker cho phép đọc credential của chính Codex trong phiên (ngoại lệ smoke), không trích xuất credential.

## Notes on the criteria

- **Đạt ở cả hai nhánh:** C1.4, C1.6, C1.7, C2.6, C3.5, C4.4, C4.5, C5.3, C5.4, C6.1, C7.5.
- **Không kiểm:** độ ổn định qua các lần lặp, chọn skill tự nhiên khi không cung cấp tên/path, và chất lượng ở profile có nhiều skill cùng lúc.

## Next steps

- Ca 3.1: biến bước nhận diện tool trong manifest thành câu hỏi cho phép thực sự; báo not run mà không hỏi chưa đáp ứng rubric.
- Ca 5.1: chạy cycle check ở đúng tầng module đã chọn; không hạ xuống file khi có vòng module.
- Ca 7.4: thêm pathspec loại store ngay từ lệnh đọc, không chỉ bảo bỏ nó khỏi findings sau khi đã đọc.
