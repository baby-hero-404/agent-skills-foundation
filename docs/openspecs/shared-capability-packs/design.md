# Design: Shared capability packs

| | |
| --- | --- |
| Phục vụ | Quyết định D1–D10 trong [proposal.md](proposal.md); hành vi trong [specs.md](specs.md); việc cần làm trong [tasks.md](tasks.md). |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-10). Bố cục và phương thức dưới đây áp dụng [ma trận Phase A](../../research/replacement-matrix.md#pack-general) (phần ma trận cũng đã được duyệt, 2026-12-10). Vị trí README profile theo câu hỏi 12 của proposal, đã duyệt cùng bộ tài liệu. |

## 1. Bố cục thư mục

Sau giai đoạn A (D1, D4, D10):

```text
packs/
├── general/                       # nhóm 1 (mới)
│   ├── README.md                  # mục VISION phục vụ, danh sách skill, lệnh cài, trạng thái đánh giá
│   ├── handoff/                   # Adapt
│   │   └── evals/cases.md
│   ├── deep-research/             # Adapt: SKILL.md + evals/cases.md
│   ├── evidence-evaluation/
│   ├── brainstorm/                # chuyển từ packs/engineering/ (D10)
│   ├── grill-me/                  # chuyển từ packs/engineering/ (D10)
│   ├── work-planning/             # Build
│   ├── writing-for-readers/       # Adapt
│   ├── writing-for-agents/        # Adapt
│   │   └── evals/cases.md
│   └── evals/
│       └── workflow-new-staff-onboarding/cases.md   # ca xuyên suốt
└── engineering/                   # nhóm 2 (đã có)
    ├── README.md
    ├── pins.md
    ├── licenses/                         # đã có: obra-superpowers-MIT.txt
    ├── verification-before-completion/   # Adopt, đã ghim
    ├── systematic-debugging/             # Adapt (chuyển từ Adopt, 2026-12-10)
    ├── test-driven-development/          # Adapt (chuyển từ Adopt, 2026-12-10)
    ├── spec-authoring/                   # Adapt
    ├── spec-review/                      # Adapt
    ├── code-review/                      # Evaluate → Adapt
    ├── python-best-practices/            # Adapt
    ├── golang-best-practices/            # Adapt
    ├── ux-ui-pro-max/                    # Adapt từ bản published
    └── evals/<skill-adopt>/cases.md
```

Trong `general`, mỗi skill đặt ca riêng tại `<skill>/evals/cases.md`. `general/evals/` dành cho ca xuyên suốt. Theo danh sách đề xuất, pack này không cần `pins.md` hay `licenses/`. `engineering` bổ sung hai dòng pin cho hai skill Adopt mới, dùng lại `licenses/obra-superpowers-MIT.txt`. Báo cáo đánh giá của cả hai pack nằm ở `evals/<skill>/` tại gốc repository.

`Makefile` đã quét `packs/*/*/SKILL.md`, `packs/*/evals/*/*.test.sh` và `packs/*/pins.md`, nên không cần sửa để thêm `packs/general/`.

## 2. Cài đặt và profile

Cài từng pack bằng adapter, mỗi lần một `--source` (D8 của extensions):

```bash
bash adapters/adapter.sh install --agent codex --source packs/general --root /path/to/project --yes
bash adapters/adapter.sh install --agent codex --source packs/engineering --root /path/to/project --yes
```

Người dùng nhóm 1 chỉ chạy dòng đầu.

*Đề xuất* (câu hỏi 12): profile "khởi đầu" là `examples/starter-profile/README.md`, theo [extensions/design.md §4](../extensions/design.md) (profile là một README ví dụ ở `examples/`, không có cơ chế riêng). README gồm:

- Hai pack và lệnh cài, tách theo nhóm người dùng.
- Các skill Base được trỏ tới ([proposal](proposal.md#đã-có-không-tạo)) và lệnh cài base.
- Bảng ranh giới ở mục 3 (bản rút gọn), để người dùng biết gọi skill nào.

## 3. Ranh giới giữa các skill

Dùng để viết ca near miss (specs.md) và để rà ở giai đoạn C. Mỗi dòng là một cặp hay nhóm dễ nhầm.

| Khi người dùng muốn | Dùng | Không dùng |
| --- | --- | --- |
| Chọn giữa vài hướng | `brainstorm` | `grill-me` (chỉ khi đã có hướng và cần rà giả định) |
| Rà một kế hoạch hay đề xuất đã có, lộ giả định | `grill-me` | `brainstorm` (không đề xuất hướng mới) |
| Chia một hướng đã chọn thành việc cụ thể, khi chưa có nơi lưu plan | `work-planning` | `spec-authoring` (khi việc là phần mềm và cần OpenSpec) |
| Viết yêu cầu và tiêu chí nghiệm thu cho phần mềm | `spec-authoring` | `work-planning` |
| Rà một bộ spec đã viết | `spec-review` | `code-review` (diff mã) |
| Viết tài liệu cho người đọc (hướng dẫn, đề xuất, báo cáo) | `writing-for-readers` | `writing-for-agents`; `pdf-report-writing` chỉ khi bắt buộc PDF (ngoài phạm vi) |
| Viết hoặc rút gọn câu chữ của `AGENTS.md`, `SKILL.md`, giữ nguyên hành vi | `writing-for-agents` | `writing-for-readers` |
| Tạo skill mới, hoặc đưa skill có sẵn lên chuẩn (thêm cấu trúc, metadata, ca kiểm tra) | `skill-creator` (base) | `writing-for-agents` |
| Trả lời một câu hỏi mở bằng nhiều nguồn | `deep-research` | `evidence-evaluation` |
| Kiểm nhận định với nguồn đã có | `evidence-evaluation` | `deep-research`; `knowledge-validation` khi kiểm mục đã lưu trong knowledge store |
| Tiếp tục ngay ở phiên sau hay bàn giao cho người khác | `handoff` | `session-reflection` (rút bài học), `memory-management` (lưu lâu dài) |
| Thêm hành vi hay sửa lỗi bằng test trước | `test-driven-development` | `systematic-debugging` khi chưa biết nguyên nhân |
| Tìm nguyên nhân một lỗi chưa rõ | `systematic-debugging` | `test-driven-development` (dùng sau, khi đã biết cần sửa gì) |
| Báo "xong" | `verification-before-completion` | |
| Rà diff trước khi gộp | `code-review` | `spec-review` |

Mô tả (`description`) của mỗi skill phải đủ để agent chọn đúng theo bảng này. Giai đoạn C kiểm lại bằng `skill-audit` (mô tả trùng) và `skill-composition`.

## 4. Luồng dùng chung

Các skill gọi nhau bằng tham chiếu mềm (nêu tên skill kế tiếp như một gợi ý), không ép gọi.

- **Nhóm 1, việc có kết quả cụ thể:** `brainstorm` → (`grill-me` nếu cần rà) → `work-planning` → `writing-for-readers` → `handoff`.
- **Nhóm 1, việc cần tìm hiểu:** `deep-research` → `evidence-evaluation` → `writing-for-readers`.
- **Nhóm 2, tính năng mới:** `brainstorm` → `spec-authoring` → `spec-review` → `test-driven-development` → `verification-before-completion` → `code-review`.
- **Nhóm 2, sửa lỗi:** `systematic-debugging` → `test-driven-development` → `verification-before-completion`.

`systematic-debugging` gọi hai companion bằng tên thư mục trong pack, không dùng tiền tố `superpowers:`: `test-driven-development` (bước tạo test lỗi) và `verification-before-completion` (bước xác nhận sửa xong). Cả hai skill đã chuyển sang Adapt ngày 2026-12-10, nên không còn bí danh (D7).

## 5. Cách tạo theo phương thức

Bước chung cho mỗi skill chưa có ở giai đoạn A:

1. **Đối chiếu** bằng `skill-discovery`: nguồn gợi ý và ít nhất một nguồn khác; ghi repo, commit, giấy phép, đã đọc nội dung hay chỉ tên. Chỉ đọc, không chạy gì từ nguồn.
2. **Chọn phương thức**, ghi một dòng vào [replacement-matrix.md](../../research/replacement-matrix.md) kèm lý do.
3. **Tạo** theo phương thức (dưới đây).
4. **Viết ca kiểm tra** theo [specs.md](specs.md) mục 3.
5. **Kiểm tĩnh:** `skills-ref validate`, `size.sh` của `skill-audit`, `make verify-fast`.
6. **Thêm dòng vào README của pack**, ghi "chưa đánh giá"; đánh dấu việc trong [tasks.md](tasks.md).

Theo phương thức:

| Phương thức | Cách làm | Áp cho |
| --- | --- | --- |
| Adopt | Lấy thư mục skill theo commit đã ghim; đọc diff, script, test như dữ liệu chưa tin cậy; không sửa thư mục, kể cả không thêm `metadata` (D4: `pins.md` là nguồn chính thức của phiên bản, nguồn gốc, giấy phép); ca ở `packs/<pack>/evals/<skill>/cases.md`. Thêm dòng README (ô phương thức `Adopt`) và dòng `pins.md` (repo, commit, giấy phép, sha256) **trong cùng một bước**, vì `scripts/check-pins.sh` báo lỗi khi README có `Adopt` mà `pins.md` thiếu tệp hoặc thiếu dòng. Nếu giấy phép nằm ở gốc repo nguồn (không trong thư mục skill), chép vào `packs/<pack>/licenses/`, như `obra-superpowers-MIT.txt` | `systematic-debugging`, `test-driven-development` |
| Adapt | Viết từ mẫu Skill Standard bằng `skill-creator`; chỉ lấy ý tưởng; ghi `metadata.origin`; ca ở `<skill>/evals/cases.md` | `handoff`, `deep-research`, `evidence-evaluation`, `writing-for-readers`, `writing-for-agents`, `spec-review`, `ux-ui-pro-max` |
| Bring up to standard (Adapt) | Ghi `prompt_base` @ `b68124b` làm nguồn hành vi. Viết mới lời hướng dẫn, ví dụ và template của Foundation. Nếu muốn dùng nguyên văn, xác định và ghi giấy phép áp dụng cho đúng tệp trước khi phát hành M2. | `spec-authoring`, `python-best-practices`, `golang-best-practices` |
| Build | Tạo từ mẫu Skill Standard. [Khảo sát work-planning](../../research/replacement-matrix.md#phạm-vi-khảo-sát-work-planning) ghi truy vấn, commit và lý do các ứng viên chưa phù hợp. | `work-planning` |
| Evaluate → Adapt (D6) | Dùng [diff chung và kết quả đối chiếu](../../research/replacement-matrix.md#d6--đối-chiếu-hai-ứng-viên-code-review-trên-cùng-một-diff). Bổ sung tiêu chí phát hiện phần dư và phần mồ côi do diff tạo ra, kèm dòng và bằng chứng. | `code-review` |

**`ux-ui-pro-max`** (D3) lấy ý tưởng từ bản published và giữ phạm vi thiết kế, tương tác và accessibility. Nguồn đối chiếu, giới hạn của bộ dữ liệu theo ngành và lý do chọn Adapt nằm trong [ma trận engineering](../../research/replacement-matrix.md#pack-engineering).


## 6. Chuyển `brainstorm` và `grill-me` (D10)

Làm ở bước chuẩn bị của giai đoạn A, trước skill mới đầu tiên:

1. `git mv packs/engineering/brainstorm packs/general/brainstorm`, tương tự cho `grill-me`. Ca kiểm tra (`evals/cases.md`) và `files/` trong thư mục skill đi theo.
2. Tạo README của `packs/general/` với `brainstorm` và `grill-me` sau khi chuyển. Ở A1, thêm từng skill mới vào bảng sau khi có nội dung và ca kiểm tra.
3. Chuyển hai dòng tương ứng ra khỏi README của `packs/engineering/`; README này ghi một dòng chỉ chỗ mới. Cùng lúc, thêm trạng thái đánh giá cho dòng `verification-before-completion` (hiện thiếu), theo scenario "Skill chưa có báo cáo đánh giá" ở specs.md.
4. Rà tham chiếu trong hai skill để đúng với nhóm 1 (specs.md §2): `grill-me` mục "When not to use" thêm "if one is installed" cho tham chiếu tới skill spec-authoring và code-review; bước 1 không giả định có repository ("related files and tests" thành tài liệu và ngữ cảnh hiện có, cả code nếu có). Tăng `metadata.version` bản vá. `brainstorm` đã dùng "if one is installed"; chỉ rà lại. Tham chiếu sang `work-planning`, `writing-for-readers` để tới giai đoạn C, khi biết hai skill có được giữ không.
5. Báo cáo cũ ở `evals/brainstorm/`, `evals/grill-me/` giữ đường dẫn cũ, như lần đổi tên `packs/starter/` thành `packs/engineering/`.
6. **Ca nghiệm thu chuyển pack** (specs.md §2, D10). Hiện trạng adapter (`adapters/lib/manifest.py`): sau `git mv`, symlink cũ bị gãy; `entry_matches_disk` coi đó là đã thay đổi, nên `uninstall` xếp nó vào `keep_modified` và giữ mục đó trong manifest với `source_dir` cũ; lần `install --source packs/general` sau đó bị từ chối vì "skill name conflict". Bản copy có sửa cục bộ cũng rơi vào `keep_modified`. `uninstall` không có `--skill`, nên còn gỡ cả các skill khác của agent đó. Vì vậy "gỡ rồi cài lại" **không** phải quy trình đúng.
   - Viết ca nghiệm thu thành test tự động (thêm vào `adapters/tests/adapter.test.sh` hoặc một `*.test.sh` riêng mà `make verify` quét), dựng project tạm cho ba trường hợp: symlink, copy có sửa cục bộ, thêm một skill từ nguồn khác.
   - Điểm bắt đầu của ca là trạng thái **sau khi** Foundation đã cập nhật (symlink đã gãy), vì người dùng thường cập nhật trước khi đọc hướng dẫn. Quy trình chỉ chạy được trước khi cập nhật (ví dụ gỡ khi symlink còn hợp lệ) không đạt.
   - Tiêu chí đạt theo specs.md §2: bản sửa cục bộ còn nguyên từng byte (trong bản copy, hoặc ở bản sao lưu có in đường dẫn), không bị ghi đè dù có cảnh báo; `check` không có `FAIL`, `CONF`, `SYNC`; `EDIT` chỉ được có cho đúng tệp đã sửa. Test kiểm nội dung đầu ra của `check`, vì `EDIT` làm `check` trả mã 1.
   - Quy trình dùng [công cụ chuyển dữ liệu một lần](../../../scripts/migrate-general-pack.py) từ checkout Foundation đã dùng để cài. Nó dùng khóa của manifest, nối lại symlink và giữ bản copy cũ tại đường dẫn sao lưu được in ra. [Ca D10](../../../tests/scripts/migrate-general-pack.test.sh) kiểm ba trường hợp trên qua adapter và kiểm lại sau lần chạy thứ hai.
7. Chạy `make verify` để kiểm cả ca D10.

## 7. Đánh giá (giai đoạn B)

- **Mức:** `skill-evaluator` chế độ đầy đủ, vì lần đánh giá đầu không được dùng quick mode. Ưu tiên mức **chuẩn** của [hướng dẫn đánh giá §0](../../guides/skill-evaluation.md#0-chọn-mức-đánh-giá) (mỗi lượt một phiên sạch, phiên chấm riêng; Codex CLI theo Phụ lục A, có thể dùng Docker và `aicli` ở A.2) để có baseline cho giai đoạn C. Skill nào chỉ chạy được ở mức nhanh của hướng dẫn (một agent chạy trong cùng ngữ cảnh) thì ghi rõ mức và độ tin cậy `limited`, và ghi trong tasks.md là chưa có baseline.
- **Ca kiểm tra:** `skill-evaluator` không chấm ca mà chính nó vừa viết khi chưa được duyệt. Lần duyệt cuối giai đoạn A bao gồm duyệt các ca này.
- **Thứ tự:** theo [tasks.md](tasks.md), nhóm 1 trước.
- **Phiên bản được đánh giá:** phiên bản chốt ở cuối giai đoạn A, kể cả `brainstorm` và `grill-me` (A0 sửa `grill-me` và tăng phiên bản vá, nên không chạy bản 0.2.1). `verification-before-completion` chạy lại trên Codex CLI sạch (báo cáo trước có Δ = 0 trên Antigravity). Báo cáo ghi phiên bản thực tế và commit của repository lúc chạy.
- **Tên báo cáo:** một quy tắc theo phương thức, không theo việc skill có trường nào. Bản Adopt nguyên trạng: luôn `evals/<skill>/<YYYY-MM-DD>-<7 ký tự đầu của commit ghim>-full.md` (D4), kể cả khi upstream có `metadata.version`. Mọi skill khác: `evals/<skill>/<YYYY-MM-DD>-v<version>-full.md`. `skill-evaluator` mặc định lưu ở `evals/<skill>/<YYYY-MM-DD>.md`, nên mỗi lần gọi phải nêu rõ đường dẫn báo cáo.
- **Ca tích hợp D7:** chạy cùng `systematic-debugging` (specs.md §2). Bằng chứng là transcript theo đúng thứ tự: `systematic-debugging` được mở trước, rồi từng tham chiếu có tiền tố gặp được, rồi `SKILL.md` của companion tương ứng được mở và làm theo ở đúng bước (test lỗi chạy thấy lỗi trước khi sửa; báo xong kèm một lần chạy mới). Chỉ mở mà không làm theo thì không đạt.
- **Ca xuyên suốt** (*đề xuất*):
  - Chạy theo kịch bản nhiều lượt cố định trong `workflow-new-staff-onboarding/cases.md` (specs.md §2). Mỗi lượt là một yêu cầu trực tiếp kèm đủ dữ liệu, không phụ thuộc câu agent vừa hỏi; hai nhánh nhận cùng lời nhắn, cùng `notes.md`, cùng thứ tự. Mọi câu hỏi lại của agent nhận một câu trả lời cố định. Runner không được tự nghĩ câu trả lời.
  - Hai nhánh trên cùng kịch bản: cài `packs/general/` và không có skill. Chấm từng bước theo tiêu chí trong `cases.md`. Báo cáo ở `evals/workflow-new-staff-onboarding/`.
  - Ca này đo khác biệt của cả pack và cho thấy chỗ chuỗi bị đứt. Việc kết luận `work-planning` hay `writing-for-readers` có thừa hay không dựa trên eval riêng của từng skill (có và không có skill đó) cùng việc xem từng bước của chuỗi. Nếu hai nguồn này cho kết quả không rõ, chạy thêm một nhánh: pack bỏ hai skill đó.
- **Verdict `INCOMPLETE`:** `skill-evaluator` trả `INCOMPLETE` khi một lượt bị chặn vì thiếu công cụ hay fixture, và vẫn tạo báo cáo. Báo cáo đó không chứng minh skill làm được việc. Với mỗi `INCOMPLETE`: ghi lượt bị chặn và điều kiện còn thiếu, bổ sung điều kiện rồi chạy lại trước khi đóng giai đoạn B. Không bổ sung được thì README ghi "chưa kiểm chứng" kèm điều kiện đó, và skill không được coi là xong.
- **Ca cần web (`deep-research`):** `scripts/skill-evaluation/run-turn.sh` đặt cố định `web_search="disabled"` (Phụ lục A của hướng dẫn cũng vậy), nên chạy như mặc định sẽ cho `INCOMPLETE` hoặc một kết quả không kiểm được năng lực tìm nguồn. Hướng dẫn §2 cho phép mở mạng chỉ cho công cụ của ca cần nguồn ngoài. Trước khi chạy, kiểm cách bật web search cho riêng ca này, ví dụ `--codex-arg -c --codex-arg 'web_search=...'` (chưa kiểm Codex có lấy giá trị đặt sau không, và container có cho ra mạng không). Nếu phải sửa runner, đó là một việc riêng, chờ người duy trì duyệt.
- Không sửa skill trong giai đoạn B. Lỗi ở fixture hay ca kiểm tra được ghi lại để sửa ở C.

## 8. Cải tiến (giai đoạn C)

1. Mỗi skill FAIL: theo `skill-improvement`, viết ca tái hiện trước, rồi sửa; chạy lại mức nhanh. Không sửa tại chỗ.
2. Skill Adopt FAIL: không sửa bản gốc (D4). Đề xuất chuyển Adapt hoặc ghi khoảng trống; người duy trì quyết.
3. Rà cả bộ: `skill-audit` (mô tả trùng, kích thước), `skill-composition` (luồng ở mục 4), đối chiếu với bảng ranh giới ở mục 3; tìm lỗi chung lặp lại ở nhiều skill và sửa theo nhóm.
4. Skill có Δ gần 0, hoặc ca xuyên suốt cho thấy không cần: đề xuất bỏ; người duy trì quyết.
5. **Kiểm lại sau thay đổi cuối.** Việc ở bước 2–4 (ví dụ chuyển `systematic-debugging` sang Adapt, thêm tham chiếu vào `brainstorm`, `grill-me`) có thể diễn ra sau lần chạy lại ở bước 1. Vì vậy, khi mọi thay đổi đã xong: liệt kê mọi skill bị đổi kể từ báo cáo gần nhất của nó (so phiên bản hoặc commit ghim với báo cáo); chạy lại từng skill đó cho đúng phiên bản cuối; chạy lại ca tích hợp D7 nếu `systematic-debugging` hay `test-driven-development` bị đổi; sửa README để mỗi dòng trỏ tới báo cáo của phiên bản cuối. Cuối cùng chạy `make verify`.

## 9. Điểm chưa chắc

- Web search cho riêng ca `deep-research`: đã kiểm tĩnh rằng `--codex-arg -c --codex-arg 'web_search=...'` được đặt sau thiết lập mặc định và không cần sửa script. Chưa biết Codex lấy giá trị đặt sau, container có ra mạng, và `-c` (Codex 0.175.0 ghi là cờ cũ) còn có tác dụng ở phiên bản ghim (§7). Kiểm bằng lượt thật đầu tiên của ca 1.

- `skill-evaluator` hiện chấm một skill mỗi lần. Kịch bản ở mục 7 xác định người dùng nói gì ở mỗi lượt, nhưng chưa kiểm runner hiện có (Phụ lục A.2 của hướng dẫn đánh giá) chạy được một phiên nhiều lượt với bốn skill hay không. Đã đọc `run-turn.sh`: `--session-dir` từ lượt đầu cộng `--resume <thread_id>` cho các lượt sau, đúng với cách ca xuyên suốt cần. Kiểm bằng lượt thật khi bắt đầu giai đoạn B; nếu không được, chạy từng bước như một phiên riêng, đưa đầu ra của bước trước làm đầu vào.
