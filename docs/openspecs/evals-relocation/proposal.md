# Proposal: tách ca đánh giá, kiểm thử và báo cáo ra khỏi thư mục skill

| | |
| --- | --- |
| Phục vụ | [VISION](../../VISION.md) mục 3 (`evals/` có trách nhiệm kiểm chứng chất lượng) và mục 2 (Layer 1, chuẩn viết skill). |
| Đề xuất bởi | Người duy trì (2026-12-10). Agent chỉ viết lại thành văn bản. |
| Trạng thái | **Đã duyệt proposal (người duy trì, 2026-12-10: "chốt duyệt theo suggest all, ko implement"), chưa implement.** Duyệt toàn bộ đề xuất của agent, gồm E1–E18 và các câu hỏi mở 7 và 8 (xem mục 7). Từng phase ở [tasks.md](tasks.md) vẫn chờ duyệt riêng; chưa sửa chuẩn, công cụ, thư mục skill hay báo cáo nào. Lịch sử các bản sửa: Bản sửa theo feedback (2026-12-10) thay bố cục ở mục 2 và các quyết định E1–E4; các điểm đổi so với bản trước đánh dấu *(sửa theo feedback)*. Bản sửa theo review kế hoạch (2026-12-10, 5 điểm) thêm E16, E17 và đổi E3, E8, mục 5, tiêu chí 3, 5, 6, 7; đánh dấu *(sửa theo review)*. Bản sửa lần 3 (2026-12-10, theo người duy trì) đổi E3 (chỉ giữ báo cáo PASS của skill đã đạt, xóa phần còn lại), thêm E18 (đặt lại version) và đổi các mục liên quan; đánh dấu *(sửa lần 3)*. Bản sửa lần 4 (2026-12-10, review 5 điểm) sửa E16, E3, E13, E18, E8, tiêu chí 3, 6, 7 và đoạn báo cáo ở mục 4; đánh dấu *(sửa lần 4)*. Bản sửa lần 5 (2026-12-10, review 4 điểm) sửa E13, E16, E18, E3g và tiêu chí 6 và 7; đánh dấu *(sửa lần 5)*. Chưa sửa [skill-standard.md](../../../core/standards/skill-standard.md), công cụ hay thư mục skill nào. |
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

Hiện trạng cần nhớ khi đọc các mục sau (đo 2026-12-10):

- 41 tệp `cases.md`: 39 ở `<skill>/evals/`, 1 ở `packs/engineering/evals/verification-before-completion/` (skill Adopt) và 1 ở `packs/general/evals/workflow-new-staff-onboarding/` (ca xuyên suốt). Tổng 528 tệp ca và fixture.
- Báo cáo: **74 tệp** ở `evals/`: 68 tệp trong 23 thư mục `evals/<tên skill>/` và 6 tệp tổng hợp nhiều skill ở gốc `evals/` (3 so sánh có skill và không skill, 1 bằng chứng các lượt trượt, 2 chạy bù). Con số "36" ở các bản trước là số báo cáo có chứa đường dẫn ca cũ, không phải số tệp báo cáo.
- 17 tệp `*.test.sh`: 3 ở `scripts/`, 4 ở `scripts/skill-evaluation/`, 1 ở `adapters/tests/`, 1 ở `examples/project-context/`, 8 nằm trong `<skill>/evals/` (ví dụ `isolate.test.sh`, `find-polluter.test.sh`).

## 2. Đề xuất

Ba thứ tách riêng: thứ người dùng cài (skill), thứ định nghĩa phép kiểm (ca), thứ ghi kết quả (báo cáo); kiểm thử tự động của mã tách khỏi cả ba. Skill không phụ thuộc thứ nào trong số còn lại; chiều ngược lại thì được.

**Định danh skill theo thư mục** *(sửa theo feedback)*. Không thêm sổ đăng ký (registry).

| Đường dẫn nguồn | Namespace | ID skill |
| --- | --- | --- |
| `skills/<tên>/` | `meta` | `meta/<tên>` |
| `packs/<pack>/<tên>/` | `<pack>` | `<pack>/<tên>` |
| `extensions/<ext>/skills/<tên>/`, `examples/<profile>/skills/<tên>/` | `<ext>` hoặc `<profile>` | `<ext>/<tên>`, `<profile>/<tên>` (xem câu hỏi 3, mục 7) |

Ví dụ: `meta/skill-creator`, `engineering/code-review`, `general/brainstorm`, `developer-profile/dev-pr-note`.

**Bố cục** *(sửa theo feedback)*:

| Nội dung | Vị trí |
| --- | --- |
| Skill người dùng cài: `SKILL.md`, `references/`, `scripts/`, `assets/` | `<đường dẫn skill>/` (ví dụ `packs/general/handoff/`) |
| Ca đánh giá | `evals/cases/<namespace>/<tên skill>/cases.md` |
| Fixture của ca | `evals/cases/<namespace>/<tên skill>/files/case-<N>/` |
| Ca xuyên suốt nhiều skill | `evals/workflows/<tên workflow>/cases.md`, fixture ở `files/` cạnh nó |
| Báo cáo của một skill | `evals/reports/<namespace>/<tên skill>/<YYYY-MM-DD>[-nhãn].md`, giữ nguyên nội dung kết quả |
| Báo cáo của workflow | `evals/reports/workflows/<tên workflow>/` |
| Báo cáo tổng hợp nhiều skill (6 tệp ở gốc `evals/` hiện nay; **xóa theo E3**) | `evals/reports/comparisons/` cho báo cáo mới sau này; chưa tạo thư mục |
| Kiểm thử tự động của script | `tests/<đường dẫn nguồn của script>/<tên script>.test.sh`, chạy qua `make verify` (E2) |
| Bộ chạy đánh giá (harness) | `scripts/skill-evaluation/` (không đổi) |

Ví dụ: `skills/skill-creator/` có ca ở `evals/cases/meta/skill-creator/` và báo cáo ở `evals/reports/meta/skill-creator/`; `packs/engineering/code-review/` có ca ở `evals/cases/engineering/code-review/`. Kiểm thử của `find-polluter.sh` ở `tests/packs/engineering/systematic-debugging/find-polluter.test.sh`; của `isolate.sh` ở `tests/skills/skill-evaluator/isolate.test.sh`.

Chỉ tạo thư mục khi có nội dung (VISION mục 3): ví dụ chưa có kiểm thử nào của pack `general` thì chưa có `tests/packs/general/`, chưa có kiểm thử tích hợp thì chưa có `tests/integration/`.

**Cây đích (canonical).** Đây là bố cục dài hạn; thư mục nào chưa có nội dung thì chưa tạo.

```text
<gốc repo>/
├── skills/<tên>/                  # Layer 1, ID meta/<tên>: chỉ SKILL.md, references/, scripts/, assets/
├── packs/<pack>/<tên>/            # Layer 2, ID <pack>/<tên>
├── extensions/<ext>/skills/<tên>/ # Layer 3, ID <ext>/<tên>
├── examples/<profile>/skills/<tên>/
├── evals/
│   ├── README.md                  # cách chạy; liên kết tới Skill Standard, không chép lại quy tắc
│   ├── cases/<ns>/<tên>/cases.md  # + files/case-<N>/
│   ├── workflows/<tên>/cases.md   # + files/
│   └── reports/
│       ├── <ns>/<tên>/<YYYY-MM-DD>[-nhãn].md
│       ├── workflows/<tên>/
│       └── comparisons/           # đợt chạy nhiều skill (có skill so với không skill)
├── tests/                         # phản chiếu cây nguồn, chỉ chứa *.test.sh và dữ liệu của chúng
│   ├── skills/<tên>/   ├── packs/<pack>/<tên>/   ├── adapters/   └── scripts/
└── scripts/                       # công cụ phát triển; scripts/skill-evaluation/ là harness
```

Bố cục khớp [VISION](../../VISION.md) mục 3 (`tests/` và `evals/` đã nằm ở gốc; extension có `evals/` riêng ở gốc extension, E7). Không cần sửa VISION. `docs/openspecs/` giữ nguyên.

**Quy tắc đặt chỗ, để thêm skill, pack hay extension mới mà không phải quyết định lại:**

| Việc | Làm gì |
| --- | --- |
| Thêm skill | Tạo thư mục skill; thêm `evals/cases/<ns>/<tên>/cases.md` (B4 yêu cầu ít nhất 3 ca); thêm `tests/.../<tên script>.test.sh` nếu skill có script. Không đặt gì khác trong thư mục skill. |
| Thêm pack, extension hoặc profile | Thư mục mới mang tên namespace; tên không trùng tên dành riêng hay namespace sẵn có (E12). Không phải khai báo ở đâu khác. |
| Đổi tên hoặc chuyển skill (ví dụ từ pack này sang pack khác) | Chuyển cùng lúc thư mục skill, `evals/cases/...`, `tests/...` (bằng `git mv`). Báo cáo cũ giữ ở chỗ cũ như lịch sử. `check-skill-layout.sh` báo lỗi nếu quên (E15). |
| Chạy xong một đánh giá | Ghi báo cáo vào `evals/reports/<ns>/<tên>/`. |
| Ca xuyên suốt nhiều skill | `evals/workflows/<tên>/`. |

## 3. Quyết định cần duyệt

| # | Quyết định | Lý do |
| --- | --- | --- |
| E1 | *(Sửa theo feedback; bản trước: `evals/cases/<tên skill>/`.)* Ca của skill nằm ở `evals/cases/<namespace>/<tên skill>/`. Thư mục skill không còn chứa `evals/`. | Thư mục skill chỉ hiện nội dung dùng. Copy và symlink cho cùng kết quả, nên không cần sửa chế độ symlink của adapter. Namespace lấy từ thư mục (E10), nên cùng cây với báo cáo và không cần tên dành riêng. |
| E2 | *(Sửa theo feedback; bản trước: `tests/<tên skill>/`, các kiểm thử cấp repository giữ chỗ cũ.)* Kiểm thử tự động nằm ở `tests/`, **phản chiếu cây nguồn**: `tests/skills/...`, `tests/packs/<pack>/...`, `tests/adapters/`, `tests/scripts/`. Kiểm thử của skill tách khỏi ca (ca để đọc, kiểm thử để chạy). Ngoại lệ: `examples/*/*.test.sh` giữ cạnh ví dụ để ví dụ chạy độc lập. | Một quy tắc cho mọi `*.test.sh` về lâu dài; Makefile tìm bằng một lệnh `find tests`. Cái giá, trả một lần: chuyển thêm 8 kiểm thử cấp repository (3 ở `scripts/`, 4 ở `scripts/skill-evaluation/`, 1 ở `adapters/tests/`) và sửa cách mỗi kiểm thử tìm script (hiện dùng đường dẫn tương đối với chính nó). Việc này tách thành bước riêng ở Phase 3 để người duy trì vẫn bác được khi duyệt. |
| E3 | *(Sửa lần 3, 2026-12-10, theo người duy trì; thay quy tắc "chuyển nguyên văn, xóa theo danh sách" của lần 2.)* **Chỉ giữ báo cáo PASS của skill đã đạt; mọi báo cáo khác xóa.** (a) Skill "đã đạt" do người duy trì chốt, gồm 5 skill có báo cáo kết luận PASS: `knowledge-extraction`, `verification-before-completion`, `memory-management`, `skill-creator`, `brainstorm`. (b) Với mỗi skill đã đạt chỉ giữ **báo cáo PASS**, bỏ các báo cáo version trước (FAIL, BLOCKED, CHƯA KẾT LUẬN). Giữ **7 tệp**: `knowledge-extraction/2026-12-08-rootless-rerun.md`, `verification-before-completion/2026-12-09.md`, `memory-management/2026-12-08-antigravity.md`, `memory-management/2026-12-08-codex.md`, `skill-creator/2026-12-08-antigravity.md`, `skill-creator/2026-12-08-codex.md`, `brainstorm/2026-12-09-v0.1.4-case-1-fixture-rerun-quick.md`. (c) Skill chưa đạt (18 skill có báo cáo): **xóa toàn bộ** báo cáo. (d) 6 báo cáo tổng hợp ở gốc `evals/` (so sánh các lượt cũ, không có kết luận PASS): xóa; chưa có gì để đặt ở `evals/reports/comparisons/` nên chưa tạo. Tổng: giữ 7, xóa 67 (61 trong thư mục skill, 6 ở gốc), trên 74. (e) 7 tệp giữ chuyển bằng `git mv` sang `evals/reports/<namespace>/<tên skill>/`, **giữ nguyên tên tệp và nội dung kết quả**, nhưng **cập nhật liên kết theo cấu trúc mới** (SKILL.md, `cases.md`, báo cáo khác, VISION). *(Sửa lần 4.)* Chỉ hai phép đổi được phép: **đổi đích** của liên kết, hoặc **bỏ liên kết nhưng giữ nhãn** khi đích là báo cáo đã xóa (`[Đợt trước](...)` thành `Đợt trước`). Không đổi chữ, số liệu hay verdict. Phép đối chiếu: thay mọi `[nhãn](đích)` bằng `nhãn` ở cả hai bản rồi so; hai bản phải khớp. (f) Xóa là việc không hoàn tác ngoài lịch sử git: agent chỉ xóa đúng danh sách chạy khô mà người duy trì đã duyệt (Phase 3). Bản gốc vẫn còn trong lịch sử git. | Báo cáo cũ phần lớn là FAIL ở version đã bỏ; giữ chúng chỉ tốn chỗ và gây nhầm là mốc hiện hành. Việc chuyển 7 tệp nhỏ nên cập nhật liên kết bằng tay hoặc script nhỏ, không cần script sửa 562 chỗ đường dẫn. (g) *(Sửa lần 4.)* **Báo cáo cũ không bao giờ là mốc cho `quick`.** Báo cáo chỉ đủ điều kiện làm mốc khi có đầu báo cáo E13 (ít nhất ID skill và phiên bản ca) và vẫn thỏa điều kiện hiện có (`Mode` là `full`; quy tắc hiện nay không xét confidence với báo cáo `Mode` full, nên không thêm điều kiện đó ở đây). Cả 7 báo cáo giữ lại, kể cả `verification-before-completion` (`Mode: full`, confidence limited), không có đầu báo cáo đó, nên không đủ điều kiện. *(Sửa lần 5)* Đầu báo cáo phải gồm cả mã cây của thư mục ca (E13), không chỉ commit của `cases.md`, và phải xác minh được. Điều kiện nằm ở bước chọn mốc trong `quick-mode.md` ("What it needs"), không dựa vào `unchanged` (nó chỉ báo ca có đổi hay không, không chặn việc chọn `quick`). Hệ quả: (1) không còn báo cáo đầy đủ nào làm mốc cho `quick`, nên **lần chạy đầu của mọi skill sau khi chuyển là chạy đầy đủ**; (2) báo cáo PASS giữ lại là tham chiếu lịch sử, không phải mốc của nội dung skill hiện tại: sau các báo cáo đó `knowledge-extraction`, `skill-creator`, `brainstorm` và `memory-management` đã đổi nội dung; (3) 3 trong 5 skill (`memory-management`, `skill-creator`, `brainstorm`) chỉ PASS ở lượt quick, giới hạn (adapter hoặc một ca), còn các lượt đầy đủ hay rootless sau đó FAIL; người duy trì vẫn chọn coi là đã đạt; `verification-before-completion` PASS với confidence limited (host đã bật quy tắc tương tự). *(Sửa theo review.)* **Qua mốc chuyển, `unchanged <skill> <commit> case-N` không dùng lại kết quả:** nó đọc `cases.md` ở commit cũ theo đường dẫn hiện tại, nên ca đã chuyển báo "missing at the commit" và chạy lại nhóm đối chứng. Đó là chiều an toàn (không bao giờ báo nhầm là không đổi); `unchanged` mức skill (không có `case-N`) không bị ảnh hưởng. Kiểm thử của `isolate.sh` có một ca: commit cũ ở bố cục cũ, cây hiện tại ở bố cục mới, kết quả phải là `changed`, không phải `unchanged`. |
| E4 | *(Sửa theo feedback.)* **Bỏ** quy tắc "tên `cases` dành riêng" và thư mục `evals/cases/_workflows/`. | Ca và báo cáo nay ở hai cây riêng (`evals/cases/`, `evals/reports/`) và ca xuyên suốt ở `evals/workflows/`, nên không còn gì để va chạm. Số hiệu E4 giữ lại để không đổi số các quyết định khác. |
| E5 | Adopt dùng cùng quy tắc. D4 đổi: bỏ chỗ riêng `packs/<pack>/evals/<skill>/`. Toàn bộ ca do Foundation viết nằm ngoài phần được ghim checksum. | Một quy tắc cho cả ba phương thức. |
| E6 | Prose trong `cases.md` giữ `files/case-<N>/`, tương đối với tệp `cases.md`. | Chỉ phải di chuyển tệp, không sửa nội dung từng ca. Các ca Adopt hiện nay đã viết như vậy. |
| E7 | Repo ngoài Foundation (extension của người dùng) áp dụng cùng quy tắc, tính từ gốc repo của họ. *(Người duy trì chọn, 2026-12-10.)* | `isolate.sh` và evaluator tìm theo một công thức. |
| E8 | Không cắt ngắn nội dung ca trong việc này. *(Sửa theo review.)* Ngoại lệ hẹp: **chỉ sửa đường dẫn** trong `cases.md` và fixture lồng nhau (ví dụ fixture của `skill-evaluator` case 1 gieo `skills/commit-message/evals/cases.md` và tiêu chí đòi báo cáo ở `evals/commit-message/`; sau khi đổi, thành `evals/cases/meta/commit-message/cases.md` và `evals/reports/meta/commit-message/`). *(Sửa lần 4.)* Hai ngoại lệ đi kèm: báo cáo full giả lập trong fixture ca 6–7 của `skill-evaluator` được thêm đúng các dòng đầu báo cáo E13 (để đủ điều kiện làm mốc `quick`, xem E3g); và `skill-evaluator` thêm **một ca mới** kiểm tra "báo cáo cũ thiếu đầu báo cáo thì chạy đầy đủ, không dùng `quick`" (người duy trì duyệt nội dung ca). Không đổi tiêu chí, điểm, lời nhắc hay thứ tự của ca có sẵn. Kiểm bằng cách so từng tệp trước và sau, sau khi thay mọi đường dẫn đã đổi bằng một dấu hiệu chung: hai bản phải khớp. Có khoảng 20 tệp `cases.md` nhắc `evals/`; ca nào bị sửa đường dẫn thì kết quả đã lưu của ca đó không còn dùng lại được cho `quick` (đúng ý E3). | Đây là việc đổi chỗ, không phải việc viết lại. Giữ nguyên đường dẫn cũ thì ca của chính evaluator không thể đạt: fixture và tiêu chí đòi bố cục cũ. |
| E9 | **Tên skill phải duy nhất trong một repository**, và kiểm tra tĩnh (E12) kiểm điều đó. *(Lý do sửa theo feedback.)* | Namespace làm đường dẫn ca và báo cáo không còn va chạm, nhưng adapter cài phẳng theo tên vào thư mục của agent và đã từ chối hai skill trùng tên, nên tên trùng vẫn là lỗi ở bước cài; chuẩn chưa ghi quy tắc và repo chưa có kiểm tra. Hiện có 40 tên, không trùng. |
| E10 | *(Mới, theo feedback.)* ID skill suy ra từ thư mục theo bảng ở mục 2, bằng **một** hàm trong `isolate.sh` (`resolve_evals_dir`, mở rộng); `skill-discovery`, adapter và các skill khác không có bản sao riêng của quy tắc. Không có sổ đăng ký toàn cục. Adapter cài theo tên, không dùng namespace. | Quy ước thay cho cấu hình. Dùng lại cơ chế có sẵn. |
| E11 | *(Mới, theo feedback.)* Ca xuyên suốt ở `evals/workflows/<tên>/`, báo cáo ở `evals/reports/workflows/<tên>/`. Ca hiện có `packs/general/evals/workflow-new-staff-onboarding/` chuyển sang `evals/workflows/new-staff-onboarding/` (bỏ tiền tố `workflow-` vì thư mục đã nói rõ). | Tách ca xuyên suốt khỏi ca của từng skill; không phải chọn namespace cho ca thuộc nhiều pack. |
| E12 | *(Mới, theo feedback.)* **Ranh giới gói skill**, kiểm bằng `scripts/check-skill-layout.sh` chạy trong `make validate` (kèm kiểm thử): (a) thư mục skill chỉ chứa `SKILL.md`, `references/`, `scripts/`, `assets/` và các tệp giấy phép; không có `evals/` hay `tests/`; (b) không tệp nào trong skill dùng đường dẫn tương đối mà **sau khi resolve theo vị trí của chính tệp đó** nằm ngoài thư mục skill (`../scripts/x` trong `references/guide.md` hợp lệ; `../other` trong `SKILL.md` thì không; không grep chuỗi `../` thuần túy); (c) tên skill duy nhất (E9); (d) namespace không trùng tên dành riêng của cây báo cáo: `workflows` và `comparisons` (thư mục pack, extension hay profile không được mang tên đó); `meta` dành riêng cho `skills/`, nên pack, extension hay profile đặt tên `meta` cũng lỗi. Kiểm tra (a) và (b) không cấm văn bản mô tả: các skill meta (`skill-evaluator`, `skill-creator`, `skill-audit`, `skill-improvement`, `skill-composition`, `skill-discovery`) nhắc `evals/cases/...` và đọc `evals/` của **repo đích** như dữ liệu đầu vào, đó không phải phụ thuộc vào cơ sở hạ tầng của Foundation. | Biến nguyên tắc "skill không phụ thuộc đánh giá, kiểm thử, công cụ phát triển" thành kiểm tra máy. Hiện không skill nào dùng `../../`. |
| E13 | *(Mới, theo feedback.)* Báo cáo **mới** nên có đầu báo cáo gồm: ID skill, phiên bản skill (commit), phiên bản ca (commit của `cases.md`), phiên bản harness (commit của `scripts/skill-evaluation/`), agent và model, thời điểm chạy. Là "nên", không phải bắt buộc, khi ghi báo cáo; không áp cho báo cáo cũ. *(Sửa lần 4.)* Nhưng **để một báo cáo làm mốc cho `quick`, đầu báo cáo phải có** ít nhất ID skill và phiên bản ca (E3g); mẫu báo cáo của `skill-evaluator` luôn ghi các dòng này. *(Sửa lần 5.)* **Snapshot của lượt chạy, gồm cả fixture:** commit của `cases.md` không đủ, vì fixture có thể đổi mà `cases.md` không đổi. Đầu báo cáo ghi thêm **mã cây git (tree id) của thư mục ca** `evals/cases/<ns>/<tên>/` (gồm `cases.md` và `files/`), lấy từ `isolate.sh baseline`, cùng dòng `uncommitted changes`. Báo cáo chỉ làm mốc khi `git rev-parse <commit của báo cáo>:<thư mục ca>` bằng mã cây ghi trong báo cáo và lượt chạy không có thay đổi chưa commit ở thư mục ca; không xác minh được thì **không tái sử dụng kết quả** (chạy đầy đủ). Không đổi tiêu chí chấm hay cách tính điểm. | Báo cáo tái lập được. Nhiều báo cáo hiện có đã ghi snapshot và model; việc này chuẩn hóa vị trí và tên trường. |
| E14 | *(Mới, theo feedback.)* Makefile: thêm `eval-smoke` (gọi `scripts/skill-evaluation/smoke.sh`, chế độ offline mặc định, nhận `IMAGE` và `OUT`). `eval` và `eval-workflow` **chưa thêm**: hiện không có bộ điều phối một lệnh, việc chạy do agent điều phối theo [hướng dẫn](../../guides/skill-evaluation.md) và người duy trì tự chạy. `make verify` không bao giờ chạy đánh giá dùng LLM. | Viết bộ điều phối là thêm framework, ngoài phạm vi (mục 8). Xem câu hỏi 5. |
| E15 | *(Mới, theo yêu cầu bố cục dài hạn.)* **Kiểm tra nhất quán**, thêm vào `check-skill-layout.sh`: mỗi `evals/cases/<ns>/<tên>/` và mỗi `tests/skills|packs/.../<tên>/` phải ứng với một skill có thật (ID suy từ thư mục, E10); mỗi `evals/workflows/<tên>/` có `cases.md`. Lỗi, không phải cảnh báo. Báo cáo mồ côi **không** là lỗi (là lịch sử). Skill thiếu ca do `skill-audit` và B4 kiểm, không do script này. | Đổi tên hoặc chuyển skill mà quên chuyển ca và kiểm thử sẽ bị bắt ngay ở `make verify`, thay vì để dữ liệu mồ côi tích tụ. Cùng tinh thần với `make copies` và `make pins`. |
| E16 | *(Mới, theo review.)* **Phiên được chấm không thấy tiêu chí, ở cả hai nhánh.** Trong chế độ `project` và `plain`, `isolate.sh run` xóa khỏi bản copy **toàn bộ `evals/` ở gốc repo** (ca, ca xuyên suốt, báo cáo), ngoài việc xóa thư mục skill; fixture của ca thêm vào **sau** khi đã xóa, nên fixture tự mang theo `evals/`, `cases.md` hay báo cáo (ví dụ ca 6 và 7 của `skill-evaluator` gieo `cases.md` và một báo cáo full giả lập trong repo lồng nhau) vẫn nguyên vẹn; thứ bị xóa chỉ là `evals/` của repo chủ. Nhánh `with` chỉ chép thư mục skill (không còn `evals/`). Phiên chạy không tự đọc được `cases.md` hay báo cáo nào trong bản copy. *(Sửa lần 5.)* Việc xóa `evals/` ở gốc **thêm vào**, chưa thay, `remove_pack_evals` (E5): trong lúc hai bố cục cùng tồn tại (Phase 2), `isolate.sh` vẫn xóa `packs/<pack>/evals/<tên>/` của skill Adopt ở bố cục cũ trước khi thêm fixture, và hai kiểm thử hiện có (project và plain, skill Adopt) vẫn giữ nguyên. `remove_pack_evals` và hai kiểm thử đó chỉ bỏ ở cuối Phase 3, khi ca Adopt đã chuyển sang `evals/cases/`. `unchanged` ở nhánh "initial state là project" loại `evals/` khỏi phần so sánh, vì phiên chạy không thấy nó. Kiểm thử: liệt kê cây tệp của từng nhánh và chế độ, và khẳng định hai điều: (1) cây = cây repo chủ bỏ skill và bỏ `evals/` của repo chủ, cộng đúng các tệp fixture, nên không tệp nào của `evals/` repo chủ (ca, ca xuyên suốt, báo cáo) lọt vào, so theo danh sách tệp và băm của repo chủ; (2) mọi tệp fixture khai trong Initial state có mặt và khớp băm với nguồn, kể cả `evals/` lồng nhau của fixture (dùng chính fixture ca 6 và 7 của `skill-evaluator` làm ca kiểm thử). Chạy cho cả skill meta, skill pack và skill Adopt. | Sau khi ca rời thư mục skill, việc xóa "thư mục skill và thư mục ca của nó" không còn che được tiêu chí: `evals/cases/<ns>/<tên>/` nằm trong bản copy. Hiện báo cáo ở `evals/<tên skill>/` cũng đã nằm lại trong bản copy; xóa cả `evals/` đóng luôn chỗ đó. **Giới hạn còn lại, không đổi:** worktree dùng chung lịch sử git, nên phiên chạy vẫn đọc được tiêu chí qua `git show` hay `git log` ([isolation.md](../../../skills/skill-evaluator/references/isolation.md): worktree chỉ cô lập tệp). Xem câu hỏi 7. |
| E17 | *(Mới, theo review.)* `repo-skills.sh` (skill-discovery) **thêm** loại trừ `evals/` ở gốc repo và **giữ** loại trừ `*/evals/files/*` cho tới hết Phase 3; sau đó vẫn giữ, vì discovery quét cả bản clone bên thứ ba còn dùng bố cục cũ. | Trong lúc hai bố cục cùng tồn tại (Phase 2), thay luôn quy tắc cũ sẽ làm fixture `SKILL.md` giả hiện thành skill thật. Giữ cả hai không tốn gì. |
| E18 | *(Mới, sửa lần 3, theo người duy trì.)* **Đặt lại `metadata.version` của skill đã đạt.** `knowledge-extraction` (0.1.6), `memory-management` (0.1.7), `skill-creator` (0.3.7) và `brainstorm` (0.1.5) đặt về một version **chưa từng được cấp** cho skill đó. *(Sửa lần 4.)* `0.1.0` không dùng được: lịch sử git cho thấy `0.1.0` đã từng là version của `knowledge-extraction`, `memory-management` và `skill-creator`, còn báo cáo `brainstorm` cũ nhắc `0.1.1`, `0.1.2`, `0.1.4`; dùng lại thì version không còn phân biệt được hai snapshot. **`0.0.1`** (đã duyệt 2026-12-10; không có trong lịch sử hay báo cáo của cả bốn skill), kèm kiểm tra máy *(sửa lần 5)*: giá trị chọn không xuất hiện làm version trong **toàn bộ lịch sử, qua cả lần đổi tên hay đổi thư mục** (`git log --all --follow -p -- <skill>/SKILL.md`; `brainstorm` đã chuyển từ `packs/engineering/` sang `packs/general/` ở `0b1d283`, nên kiểm theo đường dẫn hiện tại sẽ sót) và trong **tập báo cáo trước khi xóa** (74 tệp ở `HEAD`, gồm cả báo cáo sắp xóa, ví dụ `evals/brainstorm/2026-12-09.md` ghi `0.1.0`). Chạy kiểm tra **trước** bước xóa báo cáo và lưu kết quả vào kiểm kê. Đã thử: `0.0.1` chưa xuất hiện làm version của cả bốn skill. Báo cáo cũ đối chiếu với skill bằng **commit hoặc SHA-256 của `SKILL.md`** ghi trong báo cáo, không bằng version. `verification-before-completion` là skill Adopt, ghim bằng `pins.md` và không có version riêng: không đổi. Làm ở bước riêng, **sau** khi chuyển và sau khi báo cáo đã vào chỗ mới (Phase 3), để người duy trì bác được. Chỉ sửa trường `metadata.version`, không sửa nội dung skill. Báo cáo giữ lại vẫn ghi version cũ (0.1.5, 0.3.6, ...): không sửa, coi là lịch sử. | Người duy trì muốn lấy các skill đã đạt làm mốc mới. Đây là **ngoại lệ có chủ ý** của mục 8 ("không sửa skill ngoài đường dẫn") và của tinh thần "việc đổi chỗ"; vì vậy tách bước riêng. Rủi ro cần biết: version trong báo cáo và trong skill lệch nhau; `make validate` và `make copies` không kiểm version nên không gãy, nhưng người đọc báo cáo phải biết lệch này (ghi ở `evals/README.md`). |

## 4. Văn bản đề xuất cho Skill Standard

Các đoạn dưới đây thay các đoạn cùng vị trí trong [skill-standard.md](../../../core/standards/skill-standard.md) khi được duyệt.

**Hàng B4 (bảng quy tắc):**

> **Provide at least three test cases per skill**, in `evals/cases/<namespace>/<skill-name>/cases.md` from the repository root, outside the skill folder, in the [test case format](#b4-test-case-format). At least one case should trigger the skill and at least one should not. Every case has an initial state, a prompt and criteria for the expected output.

**Đoạn đầu mục "B4. Test case format":**

> The cases and their fixture files live outside the skill folder, in `evals/cases/<namespace>/<skill-name>/` from the repository root. The namespace comes from the folder: `skills/<name>` is `meta`, `packs/<pack>/<name>` is `<pack>`, and a skill in an extension or example is named after that extension or example (for example the skill `handoff` in pack `general` has `evals/cases/general/handoff/`). Fixture files for a case, if any, live in `files/case-<N>/` next to `cases.md`. `skill-evaluator` ships a copy of this format in `references/case-format.md`; if the two differ, this section wins.

**Trong mẫu ca:** dòng `Initial state` đổi "Optional fixture files in `evals/files/case-1/`" thành "Optional fixture files in `files/case-1/`".

**Đoạn "`evals/` is a Foundation extension of A1…":**

> **Test cases are a Foundation extension of A1, not part of the specification.** The specification lists `scripts/`, `references/` and `assets/`. The cases and fixtures are kept out of the skill folder, in `evals/cases/<namespace>/<skill-name>/`, so that the folder holds only what a user installs and reviews, and so that an installed copy never contains the criteria. A copy install and a symlink install of the same skill therefore show the same content. Cases that cover several skills together live in `evals/workflows/<name>/`. Saved reports live in `evals/reports/`, apart from the cases. A skill never depends at runtime on the cases, the tests or the development tooling of its repository; the evaluation and test infrastructure may depend on skills, not the reverse. The same layout applies to a skill in any repository, counted from that repository's root. If the specification later defines a place for evaluation files, move to it and update this section.

**Đoạn báo cáo:** đổi đường dẫn lưu báo cáo thành `evals/reports/<namespace>/<skill-name>/`, và thêm một câu vào cuối đoạn "A report is never overwritten":

> Moving saved reports to a new location when the layout changes is allowed. The content of a report is not edited, except that a link may be retargeted to the new location, or dropped (keeping its label) when its target was deleted.

**Dòng "Every script has tests…" trong B7:**

> Every script has tests of its success and failure paths, in `tests/<path of the skill folder>/<script-name>.test.sh` (for example `tests/skills/skill-evaluator/isolate.test.sh`) of the skill that holds the source copy, runnable with one command. They run in a temporary folder and find the script from the repository root.

**Hàng mới B8 (E9, E12):**

> **Keep skill names unique within a repository, and keep the skill folder self-contained.** Two skills in one repository must not have the same `name`. A skill folder holds only `SKILL.md`, `references/`, `scripts/`, `assets/` and licence files, and no file in it refers to a path outside the folder. `make validate` checks both.

**Dòng checklist:**

> `evals/cases/<namespace>/<skill-name>/cases.md` has at least three cases in the B4 format, including a should-trigger case and a near-miss should-not-trigger case.

## 5. Thành phần bị ảnh hưởng

| Thành phần | Thay đổi |
| --- | --- |
| [skill-standard.md](../../../core/standards/skill-standard.md) | B4, B7, thêm B8, checklist, dòng Status (văn bản ở mục 4) |
| `scripts/check-skill-layout.sh` (mới), `make validate` | Kiểm ranh giới gói và tên duy nhất (E9, E12), kèm kiểm thử cho từng lỗi |
| [shared-capability-packs](../shared-capability-packs/proposal.md) D4 | Đã thêm ghi chú đề xuất đổi (xem D4) |
| `skills/skill-evaluator/scripts/isolate.sh` | `resolve_evals_dir` suy namespace từ đường dẫn (E10); `unchanged` so sánh cả thư mục ca và qua mốc chuyển cho kết quả `changed` (E3); `run` xóa cả `evals/` khỏi bản copy (E16); kiểm thử của nó |
| `skills/skill-discovery/scripts/repo-skills.sh` | **Thêm** loại trừ `evals/` ở gốc repo, **giữ** `*/evals/files/*` (E17); kiểm thử cho cả hai bố cục |
| `skills/skill-evaluator/` (SKILL.md, `references/`) | Đường dẫn ca và báo cáo (gồm `quick-mode.md` tìm báo cáo đầy đủ cũ); bản sao `case-format.md` (kiểm `copies`); mẫu đầu báo cáo (E13) |
| `skills/skill-creator/`, `skills/skill-audit/`, `skills/skill-composition/`, `skills/skill-improvement/`, `skills/skill-discovery/` *(sửa lần 4: trước chỉ có hai skill đầu)* | Nơi đặt và nơi tìm `cases.md` và báo cáo; kiểm "không có ca". `skill-composition` Step 5 và Output còn bảo tạo `<skill>/evals/cases.md`, ca 1 của nó chấm cả đường dẫn ca lẫn báo cáo: sửa hướng dẫn **và** tiêu chí trong cùng bước, để skill tạo ra không bị `check-skill-layout.sh` từ chối. Namespace của skill workflow nó tạo ở extension lấy theo tên extension (E10) |
| `extensions/README.md`, `adapters/lib/manifest.py` (chú thích), `docs/guides/skill-evaluation.md` | Đường dẫn ca và báo cáo trong chữ mô tả |
| `cases.md` và fixture lồng nhau của các skill meta (khoảng 20 tệp nhắc `evals/`, trong đó `skill-evaluator` case 1) | Chỉ sửa đường dẫn (E8), cùng bước với văn bản skill tương ứng ở Phase 2 |
| `Makefile` | `TESTS` thành `find tests -name '*.test.sh'` cộng `examples/*/*.test.sh`; bỏ các mẫu `.../evals/*.test.sh`; thêm `eval-smoke` (E14) |
| `adapters/` | Không cần sửa chế độ symlink; kiểm thử thêm để chứng minh cả hai chế độ không hiện `evals/`, trên cả ba agent (`claude-code`, `codex`, `antigravity`) |
| `.github/workflows/verify.yml` | Không đổi nếu CI vẫn chỉ chạy `make verify`; kiểm lại ở Phase 4 |
| [evals/README.md](../../../evals/README.md), [guide đánh giá](../../guides/skill-evaluation.md) | Đường dẫn ca và báo cáo mới |
| Mọi thư mục `evals/` trong skill và pack (41 tệp `cases.md`) | Chuyển bằng một script (`git mv`, chạy khô được) |
| 74 tệp báo cáo | Giữ 7 tệp PASS của 5 skill đã đạt, chuyển bằng `git mv` và cập nhật liên kết; xóa 67 tệp còn lại theo danh sách chạy khô người duy trì duyệt (E3) |
| `SKILL.md` của `knowledge-extraction`, `memory-management`, `skill-creator`, `brainstorm` | Chỉ đổi `metadata.version` về giá trị chưa từng cấp (`0.0.1`, đã duyệt), bước riêng sau khi chuyển (E18) |
| Tài liệu đang liên kết tới báo cáo đã xóa (khoảng 12 tệp ngoài `evals/`: guide đánh giá, README pack, `docs/architecture/`, `docs/research/`, tasks của OpenSpec, `cases.md` của `skill-audit` và `skill-improvement`) | Gỡ liên kết hoặc đổi thành chữ thường kèm "báo cáo đã xóa, xem lịch sử git"; danh sách và cách xử lý từng tệp xem ở chạy khô |
| Tài liệu (README của pack, tasks của các OpenSpec) | Sửa đường dẫn |

## 6. Tiêu chí nghiệm thu

1. Cùng một skill cài bằng copy và bằng symlink cho cùng một cây tệp, không có `evals/`, không có `tests/` và không có fixture; đúng cho cả ba agent được hỗ trợ.
2. `skill-evaluator` vẫn tìm đủ `cases.md` và fixture của mọi skill, kể cả skill Adopt, ở vị trí mới.
3. *(Sửa theo review.)* Phiên agent được chấm không thấy tiêu chí và đáp án **trong cây tệp** ở cả hai nhánh (`with`, `without`) và cả ba chế độ (`fixture`, `project`, `plain`): không có tệp nào của `evals/` repo chủ trong bản copy, và fixture khai trong Initial state còn nguyên, kể cả `evals/` lồng nhau mà fixture gieo (E16). Có kiểm thử liệt kê cây tệp và so băm. Lịch sử git vẫn đọc được qua worktree, như hiện nay (câu hỏi 7).
4. `unchanged` vẫn phát hiện khi chỉ nội dung một ca đổi.
5. `make verify` xanh. *(Sửa theo review.)* Danh sách **tên** `*.test.sh` được chạy sau khi chuyển bằng danh sách trước (qua bảng ánh xạ cũ sang mới của script di chuyển; hiện 17), không chỉ số lượng; không có `*.test.sh` nào còn nằm trong thư mục skill.
6. Không tệp nào bị mất ngoài ý muốn: số tệp ca, fixture, kiểm thử và báo cáo trước và sau bằng nhau (528 tệp ca và fixture, 8 kiểm thử, 74 báo cáo), trừ 67 báo cáo nằm trong danh sách xóa người duy trì đã duyệt (còn lại đúng 7 báo cáo); băm SHA-256 của mọi tệp đã chuyển khớp bản trước, **trừ sáu nhóm ngoại lệ liệt kê tường minh trong kiểm kê**: (a) tài liệu được sửa đường dẫn; (b) `*.test.sh` đã chuyển, chỉ đổi dòng tìm script (so sánh sau khi bỏ các dòng đó, và phần còn lại phải khớp); (c) `cases.md` và fixture lồng nhau chỉ sửa đường dẫn (E8); (c2) *(sửa lần 5)* báo cáo full giả lập trong fixture ca 6–7 của `skill-evaluator`, chỉ thêm các dòng đầu báo cáo E13 (so sau khi bỏ các dòng đó); (c3) `skill-evaluator/evals/cases.md`, chỉ thêm **một ca mới ở cuối** (phần trước ca mới phải khớp bản cũ sau khi che đường dẫn); (d) 7 báo cáo giữ lại, chỉ đổi đích liên kết hoặc bỏ liên kết giữ nhãn (E3e). Mọi tệp ngoài các nhóm đó phải khớp từng byte. Nhóm (d) so sau khi thay mọi `[nhãn](đích)` bằng `nhãn`. Bản kiểm kê trước khi chuyển lưu ở `docs/openspecs/evals-relocation/`.
7. *(Sửa lần 3.)* Đúng 7 báo cáo còn lại, đúng tên ở E3; nội dung khớp bản trước sau khi thay mọi `[nhãn](đích)` bằng `nhãn` (chỉ đổi đích hoặc bỏ liên kết giữ nhãn, E3e); mọi liên kết trong chúng trỏ tới tệp có thật hoặc không phải liên kết. `metadata.version` của 4 skill ở E18 là giá trị đã chốt (`0.0.1`, đã duyệt), không trường nào khác của `SKILL.md` đổi (sau khi người duy trì duyệt bước E18).
8. Không còn đường dẫn `<skill>/evals/` hay `packs/<pack>/evals/<skill>/` và không còn liên kết gãy trong tài liệu và công cụ, **kể cả liên kết tới 67 báo cáo đã xóa** (E3) (ngoài lịch sử git).
9. `make validate` thất bại khi hai skill trong repository trùng `name`, khi thư mục skill chứa `evals/` hoặc `tests/`, hoặc khi một tệp trong skill dùng đường dẫn thoát ra ngoài thư mục skill (có kiểm thử cho từng trường hợp).
10. `make eval-smoke` chạy được ở chế độ offline với `IMAGE` và `OUT`; `make verify` không gọi bất kỳ lượt LLM nào.
11. Kiến trúc ba lớp, phương thức cài của adapter và Skill Standard ngoài các đoạn ở mục 4 không đổi; không có sổ đăng ký hay lớp mới.

## 7. Đã chọn và câu hỏi còn mở

Người duy trì đã chọn (2026-12-10): ca theo tên skill (E1, bản đầu); kiểm thử script ở `tests/` (E2); áp dụng cho repo ngoài (E7); báo cáo cũ (E3, đã thay hai lần; hiện là: chỉ giữ báo cáo PASS của 5 skill đã đạt, cập nhật liên kết, xóa phần còn lại); đặt lại version của 4 skill đã đạt về giá trị chưa từng cấp (E18).

Feedback (2026-12-10) đã đưa vào bản này: namespace, tách `evals/cases` và `evals/reports`, `evals/workflows`, kiểm thử phản chiếu cây nguồn, kiểm tra ranh giới gói, đầu báo cáo mới, `eval-smoke`. Đối chiếu với repository cho thấy bốn chỗ cần điều chỉnh khi đưa vào: số tệp báo cáo là 74 chứ không phải 36; báo cáo hiện nằm ở `evals/<tên skill>/` chứ chưa ở `evals/reports/`; skill meta nhắc `evals/` như dữ liệu của repo đích nên kiểm ranh giới phải phân biệt văn bản mô tả với phụ thuộc thật; `eval` và `eval-workflow` chưa có bộ điều phối nên chưa thể là target.

Các câu hỏi mở đã được giải quyết (câu 7 và 8: người duy trì duyệt đề xuất ngày 2026-12-10; còn lại như ghi bên dưới): câu 1 (E3), câu 2 và câu 5 (người duy trì đồng ý đề xuất, 2026-12-10), câu 3 và 4 chốt thành E10 và E2 (chờ duyệt cùng proposal). Không còn câu hỏi mở nào ngoài việc duyệt proposal:

1. ~~E3: đường dẫn ca trong báo cáo cũ.~~ **Đã giải quyết** (người duy trì, 2026-12-10): không sửa nội dung báo cáo cũ; báo cáo không đáng giữ thì xóa và chạy lại (E3).
2. ~~Báo cáo tổng hợp nhiều skill (6 tệp).~~ **Đã giải quyết** (sửa lần 3): xóa cả 6 theo E3; tên `comparisons` vẫn dành riêng (E12) cho báo cáo mới.
3. ~~Namespace của skill trong `extensions/` và `examples/`.~~ **Chốt thành E10** (đề xuất, người duy trì vẫn bác được khi duyệt): lấy tên thư mục extension hoặc profile; trùng tên pack hoặc tên dành riêng là lỗi (E12). Trong repo ngoài (E7), `skills/<tên>` cũng là `meta`. Hệ quả cần biết: ca của ví dụ nằm ở `evals/cases/<profile>/`, không cạnh ví dụ.
4. ~~E2: có chuyển kiểm thử cấp repository không.~~ **Chốt thành E2** (đề xuất): có, vì mục tiêu dài hạn là một quy tắc cho mọi kiểm thử.
5. ~~E14: `eval` và `eval-workflow`.~~ **Đã giải quyết** (người duy trì đồng ý, 2026-12-10): hoãn, làm thành OpenSpec riêng khi có bộ điều phối một lệnh; chỉ thêm `eval-smoke` ở đây.
6. Ghi chú: danh sách 7 báo cáo giữ, 67 báo cáo xóa và các tài liệu có liên kết bị gỡ được xem ở bước chạy khô trước khi chạy thật.
7. *(Mới, theo review.)* **Đã giải quyết** (người duy trì duyệt đề xuất, 2026-12-10): không xử lý trong việc này. **Lịch sử git trong phiên chạy.** `project` dùng worktree nên phiên chạy đọc được commit cũ, gồm báo cáo và tiêu chí chấm. Đây là giới hạn đã có và đã ghi ở isolation.md; việc chuyển không làm nó tệ hơn. Đề xuất: **không xử lý trong việc này** (muốn đóng hẳn thì phải thay worktree bằng bản chép không có `.git`, là đổi cơ chế cô lập, thuộc OpenSpec khác). Người duy trì quyết định giữ hay mở việc riêng.
8. *(Mới, sửa lần 3.)* **Đã giải quyết** (người duy trì duyệt đề xuất, 2026-12-10): version đặt lại là `0.0.1` cho cả bốn skill, với điều kiện kiểm máy ở E18 vẫn đạt khi chạy.  **Giá trị version sau khi đặt lại** (E18): `0.0.1` cho cả bốn skill (`0.1.0` đã từng cấp, không dùng). Nếu muốn giá trị khác, hoặc đặt riêng từng skill, nói khi duyệt; giá trị phải chưa từng cấp.

Đã kiểm: 40 tên skill, không trùng; không skill nào dùng `../../`; không skill nào cần đổi tên.

## 8. Ngoài phạm vi

Cắt ngắn hay viết lại nội dung các ca (E8); đổi định dạng ca; sửa quy trình đánh giá, tiêu chí chấm hay cách tính điểm; sửa nội dung hay hành vi skill ngoài đường dẫn cần đổi (ngoại lệ duy nhất: `metadata.version` của 4 skill đã đạt, E18); thêm lớp kiến trúc, framework, sổ đăng ký hay bộ điều phối đánh giá; mở rộng hỗ trợ agent.
