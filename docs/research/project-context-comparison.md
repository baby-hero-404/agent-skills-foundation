# So sánh nguồn cho contract project context

| | |
| --- | --- |
| Phục vụ | [VISION](../VISION.md) mục 2, Layer 4 (Project Context), và mục 4.2 (Project Intelligence). Bước 10, Phase 0 của [OpenSpec](../openspecs/project-intelligence/tasks.md#phase-0-contract-chung) (D3, D4, D7, D16). |
| Ngày đọc | 2026-12-04 |
| Trạng thái | **Đã duyệt** (người duy trì, 2026-12-04) |

## Các nguồn đã đọc

Mỗi nguồn được clone nông vào thư mục tạm, chỉ đọc file, không chạy gì bên trong.

| | Nguồn | Commit | Giấy phép | Đã đọc | Chưa kiểm tra |
| --- | --- | --- | --- | --- | --- |
| A | [`agentsmd/agents.md`](https://github.com/agentsmd/agents.md) | `d001185` | MIT | `README.md`; `components/FAQSection.tsx` dòng 13–20 (không có trường bắt buộc, file gần nhất thắng); `components/HowToUseSection.tsx` dòng 19–38 (các mục hay dùng, `AGENTS.md` lồng nhau) | Danh sách agent hỗ trợ trên website |
| B | [`Fission-AI/OpenSpec`](https://github.com/Fission-AI/OpenSpec) | `7413e41` | MIT | `src/core/config.ts` dòng 22–25 (marker); `src/utils/file-system.ts` dòng 349–390 (thay khối giữa marker, dừng khi marker hỏng); `docs/migration-guide.md` dòng 15, 61–80 (bỏ `project.md`); `openspec/config.yaml` | Luồng `init` đầy đủ |
| C | [`dyoshikawa/rulesync`](https://github.com/dyoshikawa/rulesync) | `d996ef6` | MIT | `docs/reference/file-formats.md` dòng 21–50 (frontmatter `root`, `targets`, `description`, `globs`) và 167–169 (ghi chú Cursor); `.rulesync/rules/*.md` | `src/` (cách chuyển đổi), để phần 2a |
| D | Định dạng `.cursor/rules/*.mdc` | | | Qua tài liệu của C, dòng 167–169: `alwaysApply`, `globs`, `description` quyết định bốn kiểu áp dụng | Tài liệu gốc của Cursor: **chưa kiểm tra** trực tiếp |
| E | [`willhama/md-file-study`](https://github.com/willhama/md-file-study) | `c19de1e` | **Không có file giấy phép**: chỉ lấy ý tưởng, không chép chữ | `README.md` dòng 9–35; `BEST_PRACTICES.md` Rule 1 (dòng 25–60), Rule 2 (82–101), Rule 7 (189–205), Rule 9 (258–282), Rule 12 (315–339); `skills/init-agents-md/references/GOTCHAS.md` dòng 21–70 | `corpus/`, `scripts/`, `ANALYSIS_FULL.md` |
| F | `docs/ai/` và `skills/init-memory/` của `prompt_base` | `6e2c070` (bản clone trên máy) | Của người duy trì | `templates/PROFILE.md`, `templates/DOMAIN.md`, `templates/rules/README.md` dòng 5–32 | Hook nạp lại invariant (chỉ chạy được trên Claude Code) |
| G | [Ghi chú project_intelligence.md](notes/project_intelligence.md), mục 3.1 và 6.2 | | Tài liệu tham khảo | `.context/` (dòng 37–40), bảng GOTCHAS (dòng 137–146) | |

Các số liệu GOTCHAS trong ghi chú G (`SLOW` 36%, `REBUILD` 68%, `FLAKY` 12%, `ENV` 48%, `FROZEN` 26%, `FORBIDDEN` 78%) **khớp** với E (`GOTCHAS.md` dòng 42–49). Đây là tỷ lệ trên 50 repository nhiều sao nhất, ngày thu thập 2026-08-03. E tự ghi rằng 56% số file trong mẫu chưa tồn tại chín tháng trước đó, nên các số này cũ đi nhanh.

## Điều các nguồn cho thấy

1. **`AGENTS.md` là quy ước chung.** 44/50 repository dẫn đầu có `AGENTS.md`; trong toàn bộ 289 repository là 72% (E, `README.md` dòng 56–58). Không có trường bắt buộc, và file gần nhất với file đang sửa thắng (A). Claude Code đọc `CLAUDE.md`, nên E khuyên dùng một `CLAUDE.md` hai dòng chứa `@AGENTS.md` (E, Rule 1). Repository này cũng làm đúng như vậy.
2. **Một file nằm riêng mà không được nạp tự động thì agent hay bỏ qua.** OpenSpec bỏ `openspec/project.md` vì "agents might read it, might not" (B, `migration-guide.md` dòng 69). Họ chuyển sang để công cụ của mình tự chèn context vào từng yêu cầu. `docs/ai/` của F cũng cần hook để nạp. Base làm Markdown trước (D2), không có công cụ hay hook. Vì vậy file context phải được trỏ tới từ file mà agent tự nạp.
3. **File luôn được nạp phải ngắn.** Trung vị 1.062 token, 68% dưới 2.000 (E, Rule 2). Phần chi tiết của từng phần con nên tách ra file lồng nhau, và file gốc chỉ chỉ đường (E, Rule 9). Quy tắc mà linter đã thực thi thì không cần viết lại trong file chỉ dẫn (E, Rule 12).
4. **Khối có marker tách được phần máy sinh khỏi phần người viết.** OpenSpec thay đúng phần giữa `<!-- OPENSPEC:START -->` và `<!-- OPENSPEC:END -->` và giữ nguyên phần còn lại. Khi chỉ có một marker, hoặc marker kết thúc đứng trước marker bắt đầu, nó dừng và báo lỗi, không đoán (B, `file-system.ts` dòng 365–383).
5. **Phạm vi của một quy tắc được viết bằng glob.** rulesync dùng `globs`; Cursor dùng `globs`, `alwaysApply` và `description` (C, D). Đây đều là định dạng của *file* quy tắc, mỗi file chứa nhiều quy tắc. Không nguồn nào ghi từng quy tắc kèm bằng chứng và mức thực thi như rule record (D4, D7).

## Nơi ghi project context

Các tiêu chí lấy từ [tasks.md](../openspecs/project-intelligence/tasks.md#phase-0-contract-chung): agent nào cũng đọc được, không tạo quy ước mới khi đã có quy ước chung, và tách được phần thủ công khỏi phần sinh tự động (D16).

| Phương án | Agent nào cũng đọc được | Không tạo quy ước mới | Tách thủ công / sinh tự động | Quyết định |
| --- | --- | --- | --- | --- |
| 1. Toàn bộ context nằm trong `AGENTS.md`, phần máy sinh đặt trong khối có marker | Có: được nạp ở mọi phiên | Có | Có (marker) | **Bỏ.** Stack, Cấu trúc và Quy tắc kèm bằng chứng sẽ đẩy file luôn nạp quá 2.000 token (điểm 3). Nội dung suy ra từ repository sẽ thành chỉ dẫn ở mọi phiên, nên một dòng độc hại lọt qua sẽ có tác dụng lâu dài. |
| 2. `AGENTS.md` giữ phần người viết, cộng một file context sinh tự động, được trỏ tới từ một khối marker nhỏ trong `AGENTS.md` | Có: qua dòng chỉ đường trong file luôn nạp (điểm 2) | Có: `AGENTS.md` là quy ước chung, và việc chỉ đường sang file khác là cách E khuyên dùng | Có, hai lớp: file riêng, và marker theo từng mục bên trong file | **Đề xuất** |
| 3. `.context/` của ghi chú G | Không: thư mục ẩn, không agent nào tự nạp | Không: quy ước mới, kèm SQLite và `.contextignore` | Không nói tới | **Bỏ** |
| 4. `openspec/` của B | Chỉ khi cài OpenSpec | Là quy ước của một công cụ | Có (marker) | **Bỏ làm nơi ghi.** **Lấy** cách dùng marker và bài học ở điểm 2 |
| 5. `docs/ai/` của F | Chỉ khi có hook | Quy ước riêng của người duy trì | Không | **Bỏ làm nơi ghi.** **Lấy** ý ID ổn định cho quy tắc (xem bên dưới) |

## Contract đề xuất (phương án 2)

**Hai file:**

- `AGENTS.md` ở gốc là của người dùng. Skill chỉ thêm, sau khi người dùng duyệt, một khối chỉ đường. Đường dẫn trong khối này là nơi các skill tìm file context. Khi chưa có `AGENTS.md`, bootstrap đề xuất tạo file chỉ chứa khối đó (Phase 3).

  ```markdown
  <!-- project-context begin -->
  Project context (generated, read before changing structure, commands or rules): [docs/project-context.md](docs/project-context.md)
  <!-- project-context end -->
  ```

- `docs/project-context.md` (đường dẫn mặc định) chứa sáu mục. Mỗi mục là một khối có marker. Mọi chữ nằm ngoài marker là của người dùng và được giữ nguyên từng byte khi sync hay tạo lại.

**Mục, marker và giới hạn.** Giới hạn tính bằng số dòng giữa hai marker, vì agent nào cũng đếm được dòng mà không cần công cụ. `context-audit` sẽ dùng chính các giới hạn này (Phase 7).

| Mục | Marker | Giới hạn | Nội dung |
| --- | --- | --- | --- |
| Mốc | `context:anchor` | 2 dòng | SHA đầy đủ của commit mục tiêu, và ngày ghi |
| Stack | `context:stack` | 15 dòng | Ngôn ngữ, package manager, framework, kèm file manifest làm nguồn |
| Lệnh | `context:commands` | 25 dòng | Build, test, test một ca, lint, chạy app; mỗi lệnh có nguồn `file:dòng` và ghi "chưa chạy" cho tới khi người dùng cho phép |
| Cấu trúc | `context:structure` | 40 dòng | Cây thư mục có chú thích và các entry point. Phần con lớn thì trỏ tới `AGENTS.md` lồng nhau của nó, không liệt kê sâu hơn |
| Quy tắc | `context:rules` | 120 dòng | Rule record theo `core/standards/rule-standard.md` |
| Ranh giới | `context:boundaries` | 20 dòng | Ranh giới module do project khai báo, kèm nơi khai báo |

Cả file, gồm phần người viết, nên dưới 250 dòng. Đó là khoảng ba trang, mức trần mà E khuyên cho một file chỉ dẫn. Marker viết dạng `<!-- context:stack begin -->` và `<!-- context:stack end -->`, là comment HTML nên không hiện khi xem Markdown.

**Quy tắc ghi** (cho bootstrap và sync):

- Mốc và các mục đã chọn được ghi trong một lần (D9). Nếu thiếu marker, chỉ có một marker, marker trùng lặp, hoặc marker kết thúc đứng trước marker bắt đầu: dừng, không ghi gì, và báo dòng có vấn đề (theo cách của B).
- Chỉ thay nội dung giữa marker của các mục đã chọn. Tạo lại (D16) thay tất cả khối có marker và không đụng phần ngoài marker.
- Mục nào vượt giới hạn thì tóm lại, ví dụ chỉ giữ thư mục cấp một, chứ không vượt quá giới hạn.

**Phần chỉ người viết được.** Các bẫy khi chạy lệnh (test hỏng do môi trường, lệnh chậm, file không được sửa tay) là loại dòng có ích nhất mà E tìm thấy, nhưng máy không suy ra được từ code. Chúng nằm trong `AGENTS.md`, hoặc trong file context nhưng ngoài marker.

**Rủi ro còn lại:** agent có thể không đi theo dòng chỉ đường. Cách giảm rủi ro là một câu nói rõ khi nào cần đọc file. `context-audit` kiểm tra khối chỉ đường còn đó và còn trỏ đúng file.

## Định dạng quy tắc: lấy gì, bỏ gì

| Ý tưởng | Nguồn | Quyết định | Lý do |
| --- | --- | --- | --- |
| Phạm vi viết bằng glob | C, D | **Lấy** | Trường Phạm vi và Phạm vi hiệu lực dùng glob, giống cách các agent đã đọc quy tắc. |
| Ghi phạm vi ở frontmatter YAML | C, D | **Bỏ** | Rule record nằm giữa văn bản Markdown, không phải một file riêng. E cũng thấy file chỉ dẫn gốc gần như không dùng frontmatter (0/50). |
| `alwaysApply`, `description` làm điều kiện áp dụng | D | **Để phần 2a** | Đây là cách đọc file quy tắc của Cursor. `rule-discovery` cần biết nó để đọc đúng Phạm vi, nhưng nó không phải một trường của record. |
| ID ổn định, không bao giờ đánh số lại | F | **Lấy** | `project-sync`, luồng tạo lại và `rule-audit` cần gọi tên đúng một record qua nhiều lần ghi. |
| Mức `MUST`, `MUST NOT`, `SHOULD` | F | **Bỏ ở v0.1** | Trường Quy tắc đã là câu mệnh lệnh. Một trục mức độ thứ hai làm `rule-audit` phải so thêm một trường. |
| Thẻ thực thi `[hook]`, `[lint]`, `[test]`, `[review]` | F | **Lấy, sửa** | Ý "cái gì chặn vi phạm" đã có trong Mức `enforced` cùng trường Thực thi bởi, kèm nơi công cụ được gọi (D7), nên chặt hơn một thẻ. |
| Quy tắc đã được linter thực thi thì không viết lại trong file chỉ dẫn | E, Rule 12 | **Lấy** | Record `enforced` được ghi ngắn, chủ yếu để làm bằng chứng cho `rule-audit`. Chúng nằm trong file context, không nằm trong `AGENTS.md`. |
| Dòng GOTCHAS `- TAG \`trigger\` -> action. why` | E, G | **Để phần 2a**, như tasks.md đã định | `FROZEN` và `FORBIDDEN` gần với rule record. `SLOW`, `REBUILD`, `FLAKY` và `ENV` là thông tin về môi trường, thuộc phần người viết. E không có giấy phép nên chỉ lấy ý, không chép chữ. |

## Vòng đời của mức `inferred`

Câu hỏi mở trong [design.md](../openspecs/project-intelligence/design.md#rule-record):

| Phương án | Ưu | Nhược |
| --- | --- | --- |
| **a. Sau khi duyệt thì chuyển sang `written`**, và ghi vào Nguồn gốc: "suy ra từ code, duyệt ngày `<date>`" | `inferred` luôn có nghĩa là chưa duyệt, nên một quy tắc chưa duyệt không thể lọt vào context: `context-audit` chỉ cần tìm chữ `inferred`. Mức trả lời "ai thực thi", còn Nguồn gốc trả lời "từ đâu ra". | Phải đọc Nguồn gốc mới biết quy tắc này do máy suy ra |
| b. Giữ `inferred` và thêm cờ "đã duyệt" | Nhìn Mức là biết quy tắc do máy suy ra | `rule-audit` và `context-audit` phải đọc hai trường. Thiếu cờ thì một quy tắc chưa duyệt trông giống quy tắc đã duyệt. |

**Đề xuất a.** Quy tắc bị từ chối thì không được ghi. Việc có nhớ quy tắc bị từ chối để lần sync sau không đề xuất lại hay không sẽ được quyết ở phần 2b và 3b.

## Quyết định của người duy trì

Người duy trì chọn ngày 2026-12-04:

- Nơi ghi project context: **phương án 2**. `AGENTS.md` giữ phần người viết, cộng thêm `docs/project-context.md` sinh tự động, được trỏ tới từ một khối marker trong `AGENTS.md`.
- Vòng đời `inferred`: **phương án a**. Sau khi duyệt, quy tắc chuyển sang `written`, và Nguồn gốc ghi rằng nó được suy ra từ code và duyệt vào ngày nào.

Contract được ghi vào [design.md](../openspecs/project-intelligence/design.md#project-context). Rule record được ghi vào [`core/standards/rule-standard.md`](../../core/standards/rule-standard.md).
