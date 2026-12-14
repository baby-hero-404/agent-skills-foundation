# Proposal: Gia cố trước release `v0.1.0`

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 5 (Success Criteria 4; Architecture Requirements 6, Evaluation) và mục 4.1 (vòng evaluate → improve). [ROADMAP](../../ROADMAP.md) mốc M2: sửa hợp đồng an toàn mà [release-v0.1.0](../release-v0.1.0/spec.md) D3 sẽ ghi vào `SECURITY.md`, và sửa những skill đang trái hợp đồng đó. |
| Quy mô | Large: có security, có thay đổi tương thích ngược, và nhiều skill bị sửa. Gồm proposal, [specs](specs.md), [design](design.md), [tasks](tasks.md). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-14, bản 2). Bốn câu hỏi của bản 1 đã được người duy trì trả lời ngày 2026-12-14, xem [Quyết định của người duy trì](#quyết-định-của-người-duy-trì). |
| Ngày lập | 2026-12-14. Bản 2 cùng ngày, theo phản hồi review của bản 1 |
| Nguồn | Bản review 41 skill, và phản hồi review của bản 1 spec này (H4, H5, M1–M6; H1–H3 bị cắt khi dán, nội dung suy ra từ phần còn lại), cả hai do người duy trì đưa vào ngày 2026-12-14. Mọi phát hiện đã được đối chiếu với mã nguồn ở commit `ff26ff4` ([Đánh giá bản review](#đánh-giá-bản-review)). |

## Problem

1. **Lời hứa an toàn rộng hơn khả năng thực thi.**
   - Release D3 định hứa "không chạy mã của repository đích, không đọc secret".
   - Nhưng năm skill engineering chạy test của project theo thiết kế.
   - Việc nhận diện secret chỉ dựa vào tên tệp.
   - `git-read.sh status` chỉ chặn filter nằm trong config local.
   - Chi tiết ở [design mục 2](design.md#2-hợp-đồng-an-toàn).
2. **Ba skill có lời dặn trái chính sách đọc an toàn.**
   - `knowledge-extraction` chỉ kiểm symlink ở thành phần cuối của đường dẫn (`ls -ld`).
   - `code-review` và `dev-pr-note` dùng `git diff` và `git log` để in nội dung. Mục [Never run](../../../skills/project-analysis/references/git-reading.md#never-run) cấm các lệnh này.
   - `code-review` còn chỉ xem "working-tree changes", nên không phân biệt được staged với unstaged (H4).
3. **Hai skill ngôn ngữ có thể sửa file khi chỉ được nhờ review.**
   - Description của `python-best-practices` và `golang-best-practices` quảng cáo việc review, nhưng Step 4 là "Write the change".
   - Python chưa có ca review nào.
   - Go có ca 4 (không sửa file), nhưng lời dặn vẫn mâu thuẫn.
4. **Chưa đo việc chọn skill khi nhiều skill cùng được cài.**
   - Description của `memory-management` bắt đầu bằng "Use first … any message that … contains "remember", "note"…".
   - Ba skill Project Intelligence cùng ghi "read this skill first".
   - [Báo cáo natural triggering](../../../evals/reports/comparisons/2026-12-12-phase5-native-triggering.md) mỗi lượt chỉ cài một skill.
5. **Trạng thái công bố chưa nói hết giới hạn.**
   - Pack README ghi "Cả 9 skill có báo cáo PASS", nhưng không nêu ca concurrency của Go (2/4), ca existing-red của TDD (1/4) và onboarding (2/3).
   - Ba skill ví dụ chưa có báo cáo riêng: `dev-pr-note`, `research-source-note` (`examples/`) và `example-status-note` (`extensions/example/`).

## Goal

Khi gắn tag `v0.1.0`:

- `SECURITY.md` chỉ hứa điều được script bảo đảm hoặc được ghi rõ là hướng dẫn.
- Không skill phát hành nào có lời dặn trái hợp đồng đó.
- Mọi giới hạn đã đo được ghi ở nơi người dùng đọc.

## Success

- Mỗi lời hứa của `SECURITY.md` thuộc đúng một trong ba cột của [design mục 2](design.md#2-hợp-đồng-an-toàn): bảo đảm (có test), hướng dẫn, hoặc không hứa.
- Mỗi nhánh từ chối của script mới có một test chứng minh, không dựa vào câu trả lời của model.
- Người dùng đọc catalog, pack README hoặc `CHANGELOG.md` biết được giới hạn của từng skill mà không phải mở báo cáo eval.
- Có báo cáo định tuyến chấm riêng bốn cột (selection, handoff, output, side effects). Mỗi lỗi được báo cáo đã được sửa hoặc ghi thành giới hạn.

## Assumptions

- Người duy trì chạy mọi eval. Agent liệt kê từng lượt (skill, phiên bản, ca, nhánh) rồi chờ.
- `verification-before-completion` là skill duy nhất được ghim. `make verify` → `pins` vẫn là cổng bắt buộc.
- M1.4 tiếp tục song song; spec này không chặn M1.4.

## Decisions

| ID | Quyết định | Lý do |
| --- | --- | --- |
| D1 | Chia các phát hiện thành ba nhóm. **A, chặn release:** sửa. **B, đo trước:** chỉ sửa khi đo ra lỗi. **C:** chỉ ghi giới hạn. | Mỗi lần sửa một skill đã PASS lại tốn eval và có thể gây hồi quy; bản thử mới của Go, TDD và `writing-for-readers` đã từng hồi quy |
| D2 | **Hợp đồng an toàn chia theo nhóm skill**, có ba cột: bảo đảm, hướng dẫn, không hứa ([design mục 2](design.md#2-hợp-đồng-an-toàn)). Release D3 trỏ tới bảng này | Lời hứa chung đang sai với năm skill engineering, và rộng hơn những gì script làm được |
| D3 | **`knowledge-extraction`:** thêm `scripts/source-path.sh` theo [design mục 3](design.md#3-hợp-đồng-đường-dẫn-của-knowledge-extraction): phân giải mọi thành phần của đường dẫn, chỉ nhận tệp thường, kiểm tên secret | B7. Mẫu `safe_path` của `context.sh` đã chứng minh cách làm |
| D4 | **`code-review` và `dev-pr-note`:** chép nguyên văn `git-read.sh` và `git-reading.md`. Thêm cặp mới `changes.sh` và `git-changes.md`, dùng chung cho đúng hai skill này. Review working tree theo ba phạm vi riêng: staged, unstaged, untracked ([design mục 4](design.md#4-hợp-đồng-đọc-thay-đổi-git)) | Không sửa `git-reading.md`, nên 15 skill hiện có không phải nâng version hay chạy lại eval (M4). Đọc nội dung qua script thì việc chặn secret là bảo đảm, không chỉ là hướng dẫn |
| D5 | Mở rộng `check-copies.sh` để quét `packs/*/*/`, `examples/*/skills/*/` và `extensions/*/skills/*/` | Nếu không, các bản chép của D4 có thể lệch mà không ai biết |
| D6 | **`python-best-practices` và `golang-best-practices`:** thêm mục "Review only". Có cổng hồi quy: nếu Go có tiêu chí từng đạt nay trượt, trình phương án quay về 0.1.3 | Người duy trì chọn ưu tiên sửa Go nếu được (2026-12-14). Cổng hồi quy giữ quyết định giữ 0.1.3 làm phương án dự phòng |
| D7 | **Định tuyến:** đo trước, chấm bốn cột, ghi catalog mà model thực sự nhận ([design mục 6](design.md#6-định-tuyến-khi-nhiều-skill-cùng-được-cài)). Chỉ sửa description khi catalog có description và kết quả sai | Bản review tự ghi đây là rủi ro tĩnh. Codex CLI từng không đưa description cho model (M1.2) |
| D8 | **Nhóm C:** ghi giới hạn. Không đưa bản thử mới lên làm bản chính. Trạng thái được ghi theo bằng chứng **lúc đóng spec**, không theo nhận định ban đầu (M6) | Người duy trì đã chọn giữ các phiên bản hiện tại |
| D9 | **Quy tắc bằng chứng** ([design mục 5](design.md#5-quy-tắc-bằng-chứng-khi-sửa-skill-h5)): policy violation sửa được dựa trên bằng chứng tĩnh; behavioral defect cần RED thật; baseline không hợp lệ thì chạy full trước; hồi quy thì dừng và trình phương án rollback | `skill-improvement` Step 5 đòi baseline kiểm chứng được. Một lượt model PASS không bảo đảm lời dặn đúng |
| D10 | Nâng version **và** cập nhật catalog hoặc pack README trong **cùng** phase (trạng thái "chờ chạy lại"). Phase cuối chỉ tổng hợp | `make verify` → `catalog` kiểm phiên bản ở mọi phase (M5) |

## Trade-offs

- **Được:** `SECURITY.md` nói đúng sự thật. Việc chặn secret và chặn chương trình của repository trở thành bảo đảm có test cho hai skill review. Review không còn bỏ sót thay đổi đã staged.
- **Mất:**
  - Phải chạy eval cho 5 skill: `knowledge-extraction`, `code-review`, `dev-pr-note` (full baseline trước), `python-best-practices`, `golang-best-practices`.
  - Phải chạy thêm một bộ ca định tuyến.
  - `SECURITY.md` hứa ít hơn bản D3 cũ.
- **Rủi ro:**
  - So từng tệp qua `changes.sh diff` có thể làm review kém liền mạch hơn đọc một diff. Tiêu chí "mỗi phát hiện có dòng và bằng chứng" sẽ đo việc này.
  - Sửa Go có thể hồi quy như bản 0.1.4 trước đây. Cổng hồi quy của D6 xử lý.
  - Mở rộng `check-copies.sh` có thể lộ những tệp cùng tên khác nội dung đang có. Quét thử trước khi bật (task 2.1).

## Non-goals

- Không giảm token overhead của `skill-improvement`; không bỏ lần chạy lặp cả bộ test của `systematic-debugging`.
- Không dựng bộ 9 chỉ số chất lượng; không tự động hóa việc kiểm độ mới của báo cáo.
- Không viết linter quét lệnh git trong `SKILL.md`: mục "Never run" của chính các tài liệu sẽ gây báo sai.
- Không sửa tiêu chí ca 1 của `evidence-evaluation`: dòng 30 của `SKILL.md` đã phân biệt các outcome.
- Không sửa ca concurrency của Go hay ca existing-red của TDD (nhóm C).
- Không phát hiện secret theo nội dung trong các tệp có tên bình thường (ghi ở cột "không hứa").
- Không gộp hay bỏ skill nào.

## Out of Scope

- Bảo vệ skill được ghim trong `skill-improvement`, `skill-creator` (Extend) và `writing-for-agents`. Người duy trì đồng ý để ngoài vòng này (2026-12-14). Lời nhắc sẽ được thêm khi các skill đó được sửa lần tới.
- Đưa quy tắc về bản sao dùng chung ([design mục 5](design.md#bản-sao-dùng-chung-m4)) vào Skill Standard.
- Ca 5 của `project-foundation` và onboarding lặp lại: thuộc Phase 5 của [M1.1](../m1-1-evals/tasks.md).
- Viết `SECURITY.md`, `CHANGELOG.md` và đặt tag: thuộc [release-v0.1.0](../release-v0.1.0/spec.md).

## Impact

### Components

`knowledge-extraction`; `code-review`, `python-best-practices`, `golang-best-practices` (pack `engineering`); `dev-pr-note` (`examples/developer-profile`); `scripts/check-copies.sh`; tài liệu trạng thái; release D3.

### Files

- Thêm:
  - `skills/knowledge-extraction/scripts/source-path.sh` và `tests/skills/knowledge-extraction/source-path.test.sh`
  - `packs/engineering/code-review/scripts/changes.sh`, `references/git-changes.md`, cùng bản chép nguyên văn `scripts/git-read.sh` và `references/git-reading.md`; test ở `tests/packs/engineering/code-review/changes.test.sh`
  - Bản chép của bốn tệp trên trong `examples/developer-profile/skills/dev-pr-note/`
  - Ca mới trong `evals/cases/meta/knowledge-extraction/`, `evals/cases/engineering/{code-review,python-best-practices,golang-best-practices}/` và `evals/cases/developer-profile/dev-pr-note/`
  - `evals/workflows/skill-routing/`
  - Báo cáo eval do người duy trì chạy
- Sửa:
  - `SKILL.md` của 5 skill trên
  - `scripts/check-copies.sh` và test của nó
  - `docs/catalog.md`, `packs/engineering/README.md`, `packs/general/README.md`, `examples/developer-profile/README.md`, `extensions/example/README.md` (nếu chưa ghi trạng thái eval)
  - Sau khi người duy trì duyệt: `docs/openspecs/release-v0.1.0/spec.md` (D3, Depends on) và `docs/ROADMAP.md` mục 4
- Không sửa: `skills/project-analysis/scripts/git-read.sh`, `references/git-reading.md`, `store.sh`, `context.sh`, `packs/engineering/verification-before-completion/`.

### Public API

Không đổi. Script mới chỉ được skill của nó gọi.

### Migration

Không có. Project đã cài các skill này cần cài lại qua adapter.

### Backward Compatibility

Ghi vào "Behavior changes" của `CHANGELOG.md`:

- `code-review` và `dev-pr-note` từ chối đọc thay đổi chưa commit khi repository có `filter.*` trong config local, và gợi ý review một commit range thay thế.
- `code-review` báo staged và unstaged thành hai phần riêng.
- `knowledge-extraction` từ chối đường dẫn đi qua symlink ra ngoài `<base>`, tệp không phải tệp thường, và tên tệp có thể chứa secret sau khi phân giải.
- `python-best-practices` và `golang-best-practices` không sửa file khi chỉ được nhờ review.

## Đánh giá bản review

| Phát hiện | Đánh giá | Nhóm |
| --- | --- | --- |
| `knowledge-extraction` chỉ kiểm symlink ở thành phần cuối | Đúng (dòng 32) | A (D3) |
| `code-review` và `dev-pr-note` đọc git không an toàn | Đúng, trái mục "Never run" | A (D4, D5) |
| Skill ngôn ngữ sửa code khi review | Đúng ở lời dặn. Python chưa có ca nào; Go có ca 4 | A (D6) |
| Skill được ghim chưa được bảo vệ | Đúng ở lời dặn; `make verify` đã chặn | Out of Scope (người duy trì đồng ý) |
| `memory-management` và ba skill Project Intelligence kích hoạt quá rộng | Hợp lý, chưa đo | B (D7) |
| Go 2/4, TDD 1/4, onboarding 2/3, ba skill ví dụ chưa có báo cáo | Đúng | C (D8) |
| `evidence-evaluation` ca 1, token overhead, 9 chỉ số | Đúng một phần, hoặc không ảnh hưởng release | Non-goal |
| Phản hồi H1 (lời hứa rộng hơn khả năng) | Đúng, xác nhận ở ba điểm (design mục 2) | D2 |
| H2–H3 (thiết kế đường dẫn và git; test chứng minh nhánh từ chối) | Đúng | design mục 3–4 |
| H4 (bỏ sót staged) | Đúng | D4 |
| H5 (quy trình eval chưa theo `skill-improvement`) | Đúng | D9 |
| M1–M6 | Đúng | Large, design mục 5–6, D10, D8 |
| `memory-management` có 22 ca, `example-status-note` nằm ở `extensions/` | Đúng; bản 2 đã sửa | — |

## Quyết định của người duy trì

Ngày 2026-12-14, người duy trì trả lời bốn câu hỏi của bản 1:

1. **Vị trí trong lộ trình:** spec này là điều kiện của M2 và chạy song song với M1.4.
2. **D4:** chép chính sách git và mở rộng `check-copies.sh`, như đề xuất.
3. **Go:** "được thì ưu tiên sửa". Do đó D6 sửa Go, kèm cổng hồi quy.
4. **Skill được ghim:** để ngoài phạm vi vòng này.
5. **Duyệt bản 2** (2026-12-14): duyệt proposal, specs, design và tasks; lỗi concurrency của Go vẫn chỉ là giới hạn (nhóm C), không sửa trong vòng này.
