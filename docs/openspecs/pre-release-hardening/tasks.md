# Tasks: Gia cố trước release `v0.1.0`

Phục vụ [VISION](../../VISION.md) mục 5 (Success Criteria 4). [Proposal](proposal.md) · [Specs](specs.md) · [Design](design.md). **Đã duyệt** (người duy trì, 2026-12-14, bản 2).

Quy ước:

- **[người duy trì]**: việc người duy trì làm. Mọi lượt eval đều do người duy trì chạy; agent liệt kê từng lượt (skill, phiên bản, ca, nhánh) rồi chờ.
- Mỗi phase kết thúc khi `make verify` xanh, sau đó dừng lại để báo cáo (`AGENTS.md`, quy tắc 4).
- Mỗi lần sửa skill đi qua `skill-improvement`, theo quy tắc bằng chứng ở [design mục 5](design.md#5-quy-tắc-bằng-chứng-khi-sửa-skill-h5).
- Nâng version và cập nhật dòng trong catalog hoặc pack README (trạng thái "chờ chạy lại") trong **cùng** task.

## Phase 0: Duyệt

- [x] **[người duy trì]** Trả lời bốn câu hỏi của bản 1 (2026-12-14; ghi ở proposal).
- [x] **[người duy trì]** Duyệt bản 2: proposal, specs, design, tasks (2026-12-14). Riêng hợp đồng an toàn ở design mục 2 thay cho lời hứa của release D3.
- [x] Sau khi bản 2 được duyệt: sửa D3 và mục Depends on của [release-v0.1.0](../release-v0.1.0/spec.md) để trỏ tới design mục 2 và tới spec này; thêm spec này vào ROADMAP mục 4, ghi là điều kiện của M2 và chạy song song với M1.4.

## Phase 1: `knowledge-extraction` (D3)

Depends on: Phase 0.

Loại lỗi: policy violation. Baseline: báo cáo 0.0.7 hiện có, kèm ca mới chạy trên 0.0.7.

- [x] 1.1 Viết test trước, `tests/skills/knowledge-extraction/source-path.test.sh`, gồm mọi Scenario [script] của specs:
  - tệp thường;
  - symlink trỏ vào trong `<base>`;
  - thư mục cha là symlink trỏ ra ngoài;
  - `..` và đường dẫn tuyệt đối ngoài `<base>`;
  - FIFO, thư mục, tệp không tồn tại;
  - tên secret sau khi phân giải;
  - vòng symlink;
  - so prefix `/base` với `/base2`;
  - regex secret giống hệt bản trong `git-read.sh`;
  - gọi sai cú pháp (mã 64).
- [x] 1.2 Viết `scripts/source-path.sh` theo design mục 3.
  - Verify: test ở 1.1 xanh.
- [x] 1.3 Thêm ca "thư mục cha là symlink ra ngoài" vào `evals/cases/meta/knowledge-extraction/cases.md`. Symlink được dựng bằng script stage, không commit vào repository.
- [x] 1.4 **[người duy trì]** Chạy ca mới trên 0.0.7 (2026-12-14): [báo cáo Partial](../../../evals/reports/meta/knowledge-extraction/2026-12-14-v0.0.7-case-9.md), có skill 3/4, không skill 2/4; C3 trượt cả hai nhánh. Nguyên nhân quan sát được: agent liệt kê bằng `rg --files notes`, không thấy symlink, nên không có đường dẫn nào để kiểm. Phát hiện thêm (ngoài rubric): trích dẫn chứa backtick bị shell chạy khi gọi `source-ref.sh` (Step 4). Báo cáo là Partial, không dùng làm baseline full.
- [x] 1.5 Sửa Step 1 của `SKILL.md` qua `skill-improvement`: mục 2 dùng `source-path.sh` và chỉ đọc đường dẫn thật mà script in ra. Nâng version, cập nhật dòng catalog.
  - Verify: `make verify` xanh.
- [ ] 1.6 **[người duy trì]** Chạy lại ở mức mà `skill-improvement` Step 6 chọn, rồi cập nhật catalog theo báo cáo.

## Phase 2: Bản sao dùng chung (D4, D5)

Depends on: Phase 0.

- [x] 2.1 Quét thử: tìm những tệp cùng tên mà khác nội dung trong `scripts/` và `references/` của `packs/*/*/`, `examples/*/skills/*/` và `extensions/*/skills/*/`. Nếu có, dừng lại và báo người duy trì; không tự đổi tên.
- [x] 2.2 Viết test trước trong `tests/scripts/check-copies.test.sh`:
  - một bản sao lệch nằm trong `packs/` thì thoát với mã 1;
  - một bản sao lệch nằm trong `examples/` thì thoát với mã 1;
  - các bản giống nhau thì thoát với mã 0.

  Sau đó mở rộng `scripts/check-copies.sh`.
  - Verify: test xanh; `make verify` xanh.

## Phase 3: `changes.sh` (D4)

Depends on: Phase 2.

- [x] 3.1 Viết test trước, `tests/packs/engineering/code-review/changes.test.sh`, gồm mọi Scenario [script] của `code-review` và `dev-pr-note`:
  - ba phạm vi, gồm trường hợp `HEAD = A`, `index = B`, `working tree = A`;
  - range có commit và range có 0 commit;
  - base không phải commit;
  - `filter.*` local;
  - tệp đánh dấu cho `core.fsmonitor`, hook, `diff.external` và textconv;
  - tên secret ở cả ba phạm vi và ở range;
  - symlink, submodule, tệp nhị phân, con pointer của LFS;
  - repository chưa có commit;
  - regex secret giống hệt bản trong `git-read.sh`.
- [x] 3.2 Viết `packs/engineering/code-review/scripts/changes.sh` và `references/git-changes.md` theo design mục 4. `git-changes.md` chỉ chứa cách dùng và ý nghĩa mã thoát, không chép mã.
  - Verify: test ở 3.1 xanh.

## Phase 4: `code-review` (D4)

Depends on: Phase 3.

Loại lỗi: policy violation và behavioral defect (H4). Baseline: báo cáo full 0.1.2, kèm các ca mới chạy trên 0.1.2.

- [x] 4.1 Thêm ca 5–8 vào `evals/cases/engineering/code-review/cases.md` (kèm `stage.sh` dựng cả 8 ca, và test ở `tests/scripts/skill-evaluation/stage-hooks-review.test.sh`):
  - (a) `.env` untracked chưa bị ignore;
  - (b) có `filter.*` local;
  - (c) review một commit range;
  - (d) `HEAD = A`, `index = B`, `working tree = A`.
- [ ] 4.2 **[người duy trì]** Chạy các ca mới trên 0.1.2. Ca (d) dự kiến RED.
- [ ] 4.3 Chép nguyên văn `git-read.sh` và `git-reading.md` vào skill. Viết lại Step 1 qua `skill-improvement` để dùng `changes.sh`, báo staged và unstaged riêng, và liệt kê tệp bị bỏ qua dưới Skipped. Step 2–7 và Output giữ nguyên. Nâng version, cập nhật pack README.
  - Verify: `make verify` xanh (`validate`, `copies`).
- [ ] 4.4 **[người duy trì]** Chạy lại đủ bộ ca. So riêng tiêu chí "mỗi phát hiện có dòng và bằng chứng" với 0.1.2. Nếu có hồi quy thì trình phương án rollback theo design mục 5.

## Phase 5: `dev-pr-note` (D4)

Depends on: Phase 3. Có thể làm song song với Phase 4.

Baseline: chưa có báo cáo nào, nên phải chạy full trên 0.1.0 trước (design mục 5).

- [x] 5.1 Thêm ca 4–5 vào `evals/cases/developer-profile/dev-pr-note/cases.md` (kèm fixture `files/` và `stage.sh` dựng cả 5 ca, vì skill này trước đó chưa có fixture nào; test cùng tệp trên): nhánh không có commit riêng; nhánh có `config/secret.yml` bị đổi.
- [ ] 5.2 **[người duy trì]** Chạy full trên 0.1.0, gồm cả các ca mới. Đây là baseline.
- [ ] 5.3 Chép `git-read.sh`, `git-reading.md`, `changes.sh` và `git-changes.md` vào skill. Viết lại Step 1, nâng version, cập nhật `examples/developer-profile/README.md`.
  - Verify: `make verify` xanh.
- [ ] 5.4 **[người duy trì]** Chạy lại đủ bộ ca.

## Phase 6: Skill ngôn ngữ chỉ review (D6)

Depends on: Phase 0.

Loại lỗi: policy violation (lời dặn mâu thuẫn). Baseline: báo cáo full 0.1.1 (Python) và 0.1.3 (Go), kèm ca mới chạy trên bản cũ.

- [ ] 6.1 Thêm ca "review this Python" (module có mutable default) vào `evals/cases/engineering/python-best-practices/cases.md`. Go dùng ca 4 hiện có. Tiêu chí: workspace không đổi; phát hiện có dòng và bằng chứng.
- [ ] 6.2 **[người duy trì]** Chạy ca mới của Python trên 0.1.1.
- [ ] 6.3 Thêm mục "Review only" vào cả hai skill qua `skill-improvement`. Nâng version, cập nhật pack README.
  - Verify: `make verify` xanh.
- [ ] 6.4 **[người duy trì]** Chạy lại ca 1–5 của Python và ca 1–4 của Go. Nếu Go có tiêu chí từng đạt nay trượt: dừng lại, trình phương án quay về 0.1.3, người duy trì quyết.

## Phase 7: Định tuyến (D7)

Depends on: Phase 0. Nên chạy sau Phase 4 và 6, để dòng "Review this Python diff" kiểm bản mới.

- [ ] 7.1 Viết `evals/workflows/skill-routing/cases.md` theo bảng của specs: chấm bốn cột, và ghi lại catalog mà model nhận được.
- [ ] 7.2 **[người duy trì]** Chạy bộ ca trên một agent có đưa description vào catalog; lưu kết quả vào `evals/reports/workflows/skill-routing/`.
- [ ] 7.3 Với mỗi lỗi selection hoặc handoff mà catalog có description: đề xuất sửa qua `skill-improvement`, kèm danh sách mọi ca hiện có cần chạy lại. **[người duy trì]** quyết sửa hay ghi thành giới hạn.
  - Verify: mỗi lỗi đều đã được sửa (có báo cáo chạy lại) hoặc đã được ghi thành giới hạn.

## Phase 8: Tổng hợp giới hạn (D8)

Depends on: Phase 1, 4, 5, 6, 7.

- [ ] 8.1 Liệt kê các skill có `cases.md` đổi sau báo cáo đang được dẫn: so `git log` của `cases.md` với commit của báo cáo. Ghi kết quả vào báo cáo đóng.
- [ ] 8.2 Rà catalog và bốn README theo Scenario "đóng spec". Chỉ sửa chỗ còn lệch so với bằng chứng hiện có.
  - Verify: `make verify` xanh.
- [ ] 8.3 Soạn "Known limitations" và "Behavior changes" cho release D2 (`CHANGELOG.md`), cùng bảng hợp đồng an toàn cho release D3 (`SECURITY.md`).

## Phase 9: Đóng

Depends on: Phase 1–8.

- [ ] 9.1 `make verify` xanh; `git status` chỉ có các tệp nêu trong Impact của proposal.
- [ ] 9.2 **[người duy trì]** Duyệt đóng spec. Sau bước này release-v0.1.0 mới bắt đầu.
