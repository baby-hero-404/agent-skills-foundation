# Proposal: đưa ca đánh giá ra khỏi thư mục skill

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 3 (`evals/` có trách nhiệm kiểm chứng chất lượng) và mục 2 (Layer 1, chuẩn viết skill). |
| Đề xuất bởi | Người duy trì (2026-12-10). Agent chỉ viết lại thành văn bản. |
| Trạng thái | **Chờ duyệt.** Chưa sửa [skill-standard.md](../../../core/standards/skill-standard.md), công cụ hay thư mục skill nào. |
| Liên quan | Skill Standard B4, B7 và checklist; D4 của [shared-capability-packs](../shared-capability-packs/proposal.md); [isolation.md](../../../skills/skill-evaluator/references/isolation.md) |

## 1. Vấn đề

**Mục tiêu:** nhìn vào một thư mục skill là thấy ngay phần dùng được và review được. Hiện evals chiếm quá nhiều chỗ.

Số đo ngày 2026-12-10 (đếm dòng và tệp trong từng thư mục skill):

- Toàn repo: khoảng 14.500 dòng ngoài `evals/`, khoảng 9.000 dòng trong `evals/`, 528 tệp evals.
- Ở các skill mới, evals dài hơn chính skill: `writing-for-agents` 58 dòng skill và 199 dòng evals; `code-review` 62 và 114; `evidence-evaluation` 62 và 112; `skill-improvement` 114 và 281.

Ba hệ quả kèm theo:

1. **Hai cách cài cho kết quả khác nhau.** Chế độ copy bỏ `evals/` ([manifest.py:255](../../../adapters/lib/manifest.py#L255)). Chế độ symlink trỏ cả thư mục nguồn, nên người dùng thấy ca, tiêu chí chấm và fixture.
2. **B4 mâu thuẫn với mã.** B4 viết "the adapter installs the whole skill folder, so `evals/` is installed with it". Chế độ copy không làm vậy.
3. **Fixture dễ nhầm với skill thật.** Hơn 10 fixture chứa `SKILL.md` giả trong `evals/files/`. `repo-skills.sh` đã loại `*/evals/files/*`, nhưng một agent đọc thư mục skill qua symlink vẫn thấy chúng.

Phiên agent được chấm **không** bị ảnh hưởng: `isolate.sh` đã bỏ `evals/` khỏi bản copy cho lượt chạy.

## 2. Đề xuất

Ca đánh giá đặt theo **tên skill** (tên trong frontmatter, trùng tên thư mục). Mọi phương thức (Adopt, Adapt, Build) dùng cùng quy tắc. Vì thế tên skill phải duy nhất trong một repository (E9).

| Nội dung | Vị trí |
| --- | --- |
| Skill người dùng cài: `SKILL.md`, `references/`, `scripts/`, `assets/` | `<đường dẫn skill>/` (ví dụ `packs/general/handoff/`) |
| Ca đánh giá | `evals/cases/<tên skill>/cases.md` |
| Fixture của ca | `evals/cases/<tên skill>/files/case-<N>/` |
| Kiểm thử tự động của script trong skill | `tests/<tên skill>/<tên script>.test.sh`, chạy qua `make verify` |
| Ca xuyên suốt nhiều skill | `evals/cases/_workflows/<tên>/cases.md` (dấu `_` không hợp lệ trong tên skill, nên không thể trùng) |
| Báo cáo đã chạy | `evals/<tên skill>/<YYYY-MM-DD>.md`, giữ nguyên |

Ví dụ: `skills/skill-creator/` có ca ở `evals/cases/skill-creator/`; `packs/engineering/code-review/` có ca ở `evals/cases/code-review/`; `examples/developer-profile/skills/dev-pr-note/` có ca ở `evals/cases/dev-pr-note/`. Kiểm thử của `find-polluter.sh` ở `tests/systematic-debugging/find-polluter.test.sh`.

## 3. Quyết định cần duyệt

| # | Quyết định | Lý do |
| --- | --- | --- |
| E1 | Ca của skill nằm ở `evals/cases/<tên skill>/`. Thư mục skill không còn chứa `evals/`. *(Người duy trì chọn dạng theo tên, 2026-12-10.)* | Thư mục skill chỉ hiện nội dung dùng. Copy và symlink cho cùng kết quả, nên không cần sửa chế độ symlink của adapter. Đường dẫn ngắn; báo cáo vốn đã đặt theo tên skill. |
| E2 | Kiểm thử của script nằm ở `tests/<tên skill>/`, không nằm cạnh ca. *(Người duy trì chọn `tests/`, 2026-12-10.)* | Tách thứ để đọc (ca) khỏi thứ để chạy (kiểm thử). Makefile có một glob `tests/*/*.test.sh`. Các kiểm thử cấp repository hiện có (`scripts/*.test.sh`, `adapters/tests/`) giữ nguyên. |
| E3 | Báo cáo giữ nguyên **vị trí** ở `evals/<tên skill>/`, nhưng **đường dẫn ca bên trong các báo cáo cũ được cập nhật theo bố cục mới**. *(Người duy trì chọn, 2026-12-10.)* Chỉ đổi chuỗi đường dẫn; kết quả, số liệu, kết luận và trích dẫn từ lượt chạy không đổi. Mỗi báo cáo bị đổi có thêm một dòng ghi chú ở đầu. | Liên kết và vị trí báo cáo vẫn dùng được, và đường dẫn trong báo cáo không trỏ vào chỗ không còn tồn tại. Hiện có 562 chỗ nhắc đường dẫn cũ trong 36 báo cáo. |
| E4 | `cases` là tên dành riêng: không skill nào được đặt tên `cases`. | Báo cáo của skill đó sẽ nằm ở `evals/cases/` lẫn với thư mục ca. |
| E5 | Adopt dùng cùng quy tắc. D4 đổi: bỏ chỗ riêng `packs/<pack>/evals/<skill>/`. Toàn bộ ca do Foundation viết nằm ngoài phần được ghim checksum. | Một quy tắc cho cả ba phương thức. |
| E6 | Prose trong `cases.md` giữ `files/case-<N>/`, tương đối với tệp `cases.md`. | Chỉ phải di chuyển tệp, không sửa nội dung từng ca. Các ca Adopt hiện nay đã viết như vậy. |
| E7 | Repo ngoài Foundation (extension của người dùng) áp dụng cùng quy tắc, tính từ gốc repo của họ. *(Người duy trì chọn, 2026-12-10.)* | `isolate.sh` và evaluator tìm theo một công thức. |
| E8 | Không cắt ngắn nội dung ca trong việc này. | Đây là việc đổi chỗ, không phải việc viết lại. |
| E9 | **Tên skill phải duy nhất trong một repository**, và `make validate` kiểm điều đó. | Ca, kiểm thử và báo cáo đều đặt theo tên. Hiện có 40 tên riêng, adapter đã từ chối cài hai skill trùng tên, nhưng chuẩn chưa ghi quy tắc và không có kiểm tra nào trong repo. |

## 4. Văn bản đề xuất cho Skill Standard

Các đoạn dưới đây thay các đoạn cùng vị trí trong [skill-standard.md](../../../core/standards/skill-standard.md) khi được duyệt.

**Hàng B4 (bảng quy tắc):**

> **Provide at least three test cases per skill**, in `evals/cases/<skill-name>/cases.md` from the repository root, outside the skill folder, in the [test case format](#b4-test-case-format). At least one case should trigger the skill and at least one should not. Every case has an initial state, a prompt and criteria for the expected output.

**Đoạn đầu mục "B4. Test case format":**

> The cases and their fixture files live outside the skill folder, in `evals/cases/<skill-name>/` from the repository root (for example the skill `handoff` has `evals/cases/handoff/`). Fixture files for a case, if any, live in `files/case-<N>/` next to `cases.md`. `skill-evaluator` ships a copy of this format in `references/case-format.md`; if the two differ, this section wins.

**Trong mẫu ca:** dòng `Initial state` đổi "Optional fixture files in `evals/files/case-1/`" thành "Optional fixture files in `files/case-1/`".

**Đoạn "`evals/` is a Foundation extension of A1…":**

> **Test cases are a Foundation extension of A1, not part of the specification.** The specification lists `scripts/`, `references/` and `assets/`. The cases and fixtures are kept out of the skill folder, in `evals/cases/<skill-name>/`, so that the folder holds only what a user installs and reviews, and so that an installed copy never contains the criteria. A copy install and a symlink install of the same skill therefore show the same content. Cases that cover several skills together live in `evals/cases/_workflows/<name>/`. The name `cases` is reserved: no skill may be named `cases`. The same layout applies to a skill in any repository, counted from that repository's root. If the specification later defines a place for evaluation files, move to it and update this section.

**Đoạn báo cáo:** thêm một câu vào cuối đoạn "A report is never overwritten":

> The only change allowed to a saved report is updating a path to a file that has moved. Such a change touches nothing else in the report and is recorded in a note at the top of the report, giving the date and the reason.

**Dòng "Every script has tests…" trong B7:**

> Every script has tests of its success and failure paths, in `tests/<skill-name>/<script-name>.test.sh` of the skill that holds the source copy, runnable with one command. They run in a temporary folder and find the script from the repository root.

**Hàng mới B8 (E9):**

> **Keep skill names unique within a repository.** Two skills in one repository must not have the same `name`. `make validate` checks this.

**Dòng checklist:**

> `evals/cases/<skill-name>/cases.md` has at least three cases in the B4 format, including a should-trigger case and a near-miss should-not-trigger case.

## 5. Thành phần bị ảnh hưởng

| Thành phần | Thay đổi |
| --- | --- |
| [skill-standard.md](../../../core/standards/skill-standard.md) | B4, B7, thêm B8, checklist, dòng Status (văn bản ở mục 4) |
| `make validate` | Kiểm tên skill duy nhất (E9), kèm kiểm thử; báo lỗi nếu có skill tên `cases` |
| [shared-capability-packs](../shared-capability-packs/proposal.md) D4 | Đã thêm ghi chú đề xuất đổi (xem D4) |
| `skills/skill-evaluator/scripts/isolate.sh` | `resolve_evals_dir` theo một công thức; `unchanged` so sánh cả thư mục ca; kiểm thử của nó |
| `skills/skill-evaluator/` (SKILL.md, `references/`) | Đường dẫn ca; bản sao `case-format.md` (kiểm `copies`) |
| `skills/skill-creator/`, `skills/skill-audit/` | Nơi đặt và nơi tìm `cases.md`; kiểm "không có ca" |
| `Makefile` | Glob `TESTS` thêm `tests/*/*.test.sh` và bỏ các mẫu `.../evals/*.test.sh` |
| `adapters/` | Không cần sửa chế độ symlink; kiểm thử thêm để chứng minh cả hai chế độ không hiện `evals/` |
| Mọi thư mục skill có `evals/` | Chuyển bằng một script (`git mv`, chạy khô được) |
| Tài liệu (README của pack, guide đánh giá, tasks của các OpenSpec) | Sửa đường dẫn |

Báo cáo đã chạy nằm ở `evals/<tên skill>/`; vị trí không đổi, nhưng đường dẫn ca bên trong 36 báo cáo được cập nhật bằng script (E3).

## 6. Tiêu chí nghiệm thu

1. Cùng một skill cài bằng copy và bằng symlink cho cùng một cây tệp, không có `evals/` và không có fixture.
2. `skill-evaluator` vẫn tìm đủ `cases.md` và fixture của mọi skill, kể cả skill Adopt, ở vị trí mới.
3. Phiên agent được chấm không đọc được tiêu chí và đáp án (giữ nguyên hành vi hiện tại).
4. `unchanged` vẫn phát hiện khi chỉ nội dung một ca đổi.
5. `make verify` xanh. Số `*.test.sh` được chạy không giảm sau khi chuyển.
6. Không còn đường dẫn `<skill>/evals/` hay `packs/<pack>/evals/<skill>/` trong tài liệu và công cụ (ngoài báo cáo đã chạy và lịch sử).
7. `make validate` thất bại khi hai skill trong repository trùng `name`, hoặc có skill tên `cases` (có kiểm thử cho hai trường hợp).

## 7. Đã chọn và câu hỏi còn mở

Người duy trì đã chọn (2026-12-10): ca theo tên skill (E1); kiểm thử script ở `tests/` (E2); áp dụng cho repo ngoài (E7).

Người duy trì cũng chọn (2026-12-10): đường dẫn ca trong báo cáo cũ đổi theo bố cục mới (E3).

Còn mở:

- Quy tắc "báo cáo không bao giờ bị ghi đè" cần ngoại lệ hẹp cho việc cập nhật đường dẫn (câu thêm ở mục 4). Chờ bạn xem câu chữ.
- Một số báo cáo trích văn bản từ lượt chạy, ví dụ nói rằng bản copy dùng cho lượt chạy không có thư mục `evals/`. Script chỉ đổi đường dẫn trỏ tới vị trí ca trong repo, không đổi các đoạn mô tả lượt chạy. Danh sách thay đổi được xem ở bước chạy khô (Phase 3) trước khi chạy thật.
- Trong repo có skill nào cần đổi tên để đáp ứng E9? Đã kiểm: 40 tên, không trùng.

## 8. Ngoài phạm vi

Cắt ngắn hay viết lại nội dung các ca (E8); đổi định dạng ca; đổi nơi lưu báo cáo; sửa quy trình đánh giá.
