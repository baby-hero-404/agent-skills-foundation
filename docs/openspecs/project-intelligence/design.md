# Design: Project Intelligence

Quyết định D1–D16 nằm trong [proposal.md](proposal.md). File này giải thích cách 7 skill khớp với nhau và contract mà chúng dùng chung. **Đã duyệt** (người duy trì, 2026-12-04). Các thay đổi sau review ngày 2026-12-04 (đánh dấu "sửa sau review") **chờ duyệt**.

## Key Decisions

- **Decision:** Các skill trao đổi với nhau qua file project context và rule record, không qua lịch sử hội thoại.
- **Reason:** Ngữ cảnh hội thoại có thể bị nén giữa chừng (D3 của `skill-composition`). Một phiên mới phải dùng lại được kết quả.

- **Decision:** `project-bootstrap` là một workflow skill. Nó gọi `project-analysis` và `rule-discovery` bằng tham chiếu mềm.
- **Reason:** Theo D1 và D2 của `skill-composition`. Thiếu một skill thành phần thì bootstrap làm phần còn lại và nói rõ phần nào chưa làm, giống `skill-creator` khi không có `skill-discovery`.

- **Decision:** `project-sync` cũng gọi `project-analysis` và `rule-discovery` bằng tham chiếu mềm, cho những mục mà diff chọn ra. Việc ghi là **all-or-nothing**: thiếu một skill thì không ghi gì, và người dùng chỉ nhận bản nháp các mục đã làm được (D9).
- **Reason:** Mốc là lời khẳng định "context khớp với commit này" ở mọi mục. Ghi một phần thì giữ mốc cũ cũng sai (vì Stack đã mô tả commit mới), mà dời mốc cũng sai (vì Quy tắc vẫn mô tả commit cũ).

- **Decision:** Bootstrap và sync chốt một SHA mục tiêu ngay đầu lượt chạy, rồi truyền nó cho `project-analysis` và `rule-discovery`. Hai skill này chỉ đọc tại SHA đó (D15).
- **Reason:** So hai commit không đủ, nếu nội dung vẫn được đọc từ working tree. SHA đi kèm mỗi lần gọi skill thành phần, giống một hand-off có tên (D3 của `skill-composition`).

- **Decision:** `project-analysis` liệt kê ranh giới mà project đã khai báo. `architecture-review` kiểm tra code có vi phạm các ranh giới đó không.
- **Reason:** Giữ mỗi skill một việc (B2), để description và mục "When not to use" của hai skill tách nhau rõ ràng.

## Approach

Các skill chia làm ba vai:

| Vai | Skill | Ghi file? |
| --- | --- | --- |
| Tạo ra | `project-analysis`, `rule-discovery` | Không. Trả về một mục có tên trong đầu ra. |
| Ghi và giữ tươi | `project-bootstrap`, `project-sync` | Chỉ ghi file project context, sau khi người dùng duyệt (D8). |
| Soi và báo cáo | `rule-audit`, `architecture-review`, `context-audit` | Không. Chỉ báo cáo và đề xuất. |

Cách tách này giữ cho chỉ hai skill có quyền ghi, nên dễ kiểm tra hơn trong `skill-evaluator`: các skill còn lại phải để manifest file trước và sau lượt chạy giống hệt nhau.

## Alternatives Considered

| Phương án | Vì sao không chọn cho v0.1 |
| --- | --- |
| Hạ tầng của ghi chú: Tree-sitter, SQLite FTS5, PageRank, MCP server | Nhiều dependency, cần cài đặt riêng cho mỗi máy, và gắn với các agent hỗ trợ MCP. Người duy trì đã chọn Markdown trước (D2). Ý tưởng Repo Map vẫn được xem ở phần 1a, và có thể Adopt một published tool (ví dụ repomap của Aider) nếu phần 1b chỉ ra cần. |
| Tự viết engine trong base (parser import đa ngôn ngữ, phát hiện vòng, đồ thị symbol) | Đã loại theo D14. Mỗi ngôn ngữ đã có tool chuyên dụng, và base không thể theo kịp chúng. |
| Mỗi skill tự quyết nơi ghi context | Sáu skill sẽ không tìm được kết quả của nhau. |
| FS watcher chạy nền để sync | Đã loại theo D9. |
| Một skill lớn `project-intelligence` thay cho 7 skill | Trái B2 (mỗi skill một việc). VISION mục 4 cho phép gộp ở phiên bản đầu. Phase 0 có thể đề xuất gộp nếu thấy hai skill quá mỏng, nhưng mặc định là tách. |

## Architecture

```mermaid
flowchart TD
    R["Repository<br/>(code, manifest, config, AGENTS.md, ...)"]
    PA["project-analysis"]
    RD["rule-discovery"]
    PB["project-bootstrap"]
    PS["project-sync"]
    PC[("Project context<br/>vị trí chốt ở Phase 0")]
    RA["rule-audit"]
    AR["architecture-review"]
    CA["context-audit"]

    R -- "đọc tại SHA mục tiêu" --> PA
    R -- "đọc tại SHA mục tiêu" --> RD
    PB -- "SHA mục tiêu" --> PA
    PB -- "SHA mục tiêu" --> RD
    PA --> PB
    RD --> PB
    PB -- "ghi hoặc tạo lại sau khi duyệt" --> PC
    R -- "git diff mốc..SHA mục tiêu" --> PS
    PS -- "ghi all-or-nothing sau khi duyệt" --> PC
    PS -. "SHA mục tiêu, mục đã chọn" .-> PA
    PS -. "SHA mục tiêu, mục đã chọn" .-> RD
    PS -. "mất mốc: tạo lại" .-> PB
    PC --> RA
    PC --> AR
    PC --> CA
    R --> RA
    R --> AR
    R --> CA
```

Ba skill soi và báo cáo đọc cả context lẫn repository. Đối chiếu hai thứ đó chính là việc của chúng.

## Interfaces & Contracts

Phase 0 chốt chi tiết. Phần dưới đây là **mức tối thiểu** mà mọi phương án ở Phase 0 phải đáp ứng.

### Project context

**Phase 0 đã chốt** (người duy trì chọn ngày 2026-12-04, [so sánh](../../research/project-context-comparison.md)): `AGENTS.md` giữ phần người viết, và chỉ thêm một khối marker chỉ đường. Phần sinh tự động nằm ở `docs/project-context.md`, mỗi mục trong một khối marker có giới hạn số dòng. Chi tiết nằm ở [rule-standard.md](../../../core/standards/rule-standard.md#c1-where-the-project-context-lives), mục C1–C4. Mức tối thiểu ban đầu:

| Mục | Nội dung | Ai ghi |
| --- | --- | --- |
| Mốc | Commit mà context mô tả (là SHA mục tiêu của lần ghi gần nhất), và ngày ghi. Luôn là một commit có thật, không bao giờ gồm thay đổi chưa commit. Mốc và các mục chỉ thay đổi cùng nhau (D9, D15) | bootstrap, sync |
| Stack | Ngôn ngữ, package manager, framework chính. Mỗi mục có nguồn (file manifest) | analysis |
| Lệnh | Build, test, lint, chạy app. Mỗi lệnh ghi nguồn đọc được (ví dụ `Makefile:12`, `package.json` scripts). **Chưa chạy thử** cho tới khi người dùng cho phép | analysis |
| Cấu trúc | Các thư mục chính và trách nhiệm của từng thư mục, các entry point | analysis |
| Quy tắc | Danh sách rule record, hoặc một liên kết tới nơi lưu chúng | rule-discovery |
| Ranh giới | Chỉ liệt kê các ranh giới module do project khai báo (nếu có), kèm nơi khai báo. Không ghi kết quả kiểm tra vi phạm: đó là báo cáo của `architecture-review`, không phải context | analysis, rule-discovery |

Một agent không có skill nào vẫn phải đọc hiểu được context (văn bản thuần, không cần công cụ).

**Phần thủ công và phần sinh tự động (bắt buộc, D16):** contract phải tách được phần người dùng tự viết khỏi phần do bootstrap và sync sinh ra. Ví dụ: hai file riêng, hoặc các khối có dấu đánh dấu đầu và cuối. Sync và luồng tạo lại chỉ được thay phần sinh tự động. Phase 0 chọn cách đánh dấu.

### Rule record

Ghi vào `core/standards/rule-standard.md` (D4). Tối thiểu gồm:

| Trường | Nghĩa |
| --- | --- |
| Quy tắc | Một câu, dạng mệnh lệnh |
| Phạm vi | Toàn project, hoặc glob đường dẫn |
| Mức | `enforced` (có công cụ thực thi), `written` (chỉ được viết ra), `inferred` (suy ra từ code, chờ người dùng duyệt) (D7) |
| Thực thi bởi | Chỉ dành cho `enforced`: tên công cụ, file cấu hình, và **nơi công cụ được gọi** (bước CI, pre-commit hook, script). Có cấu hình mà không thấy nơi gọi thì không phải `enforced` |
| Phạm vi hiệu lực | Chỉ dành cho `enforced`: glob mà công cụ thực sự áp rule, đã trừ các override và các package tắt rule. Rule viết tay chỉ được gộp vào record `enforced` khi Phạm vi của nó nằm trong phạm vi này. Phần còn lại tách thành một record `written` |
| Bằng chứng | File và dòng, khóa cấu hình, hoặc ít nhất hai vị trí trong code cho mức `inferred` |
| Nguồn gốc | File mà quy tắc được lấy ra từ đó |

**Phase 0 đã chốt** (người duy trì duyệt ngày 2026-12-04) ([rule-standard.md](../../../core/standards/rule-standard.md#r1-fields)): một trường ID ổn định, và một trường "Conflicts with" cho kịch bản hai nguồn mâu thuẫn.

**Vòng đời của mức `inferred` sau khi được duyệt: Phase 0 đã chốt** (người duy trì chọn phương án đề xuất ngày 2026-12-04, xem [rule-standard.md R4](../../../core/standards/rule-standard.md#r4-lifecycle)). Khi người dùng duyệt một quy tắc `inferred` và `project-bootstrap` ghi nó vào context, quy tắc đó chuyển sang `written`.

- **Quyết định:** chuyển sang `written`, vì nó đã thành quy tắc được viết ra và được duyệt. Nguồn gốc được ghi riêng trong trường Nguồn gốc: "suy ra từ code, duyệt ngày `<date>`", kèm bằng chứng ban đầu.
- **Lý do:** tách hai trục. *Mức* trả lời "ai thực thi quy tắc này". *Nguồn gốc* trả lời "quy tắc này từ đâu ra". Như vậy `inferred` luôn có nghĩa là "chưa duyệt", nên không quy tắc nào chưa duyệt lọt được vào context.
- **Phương án bị loại:** giữ `inferred` và thêm cờ "đã duyệt". Đơn giản hơn, nhưng `rule-audit` và `context-audit` sẽ phải đọc hai trường thay vì một.

Ý thẻ GOTCHAS (`SLOW`, `REBUILD`, `FLAKY`, `ENV`, `FROZEN`, `FORBIDDEN`) trong ghi chú được xem xét ở phần 2a. Phase 0 đã đối chiếu các tỷ lệ phần trăm của ghi chú với `willhama/md-file-study` và thấy chúng khớp ([so sánh](../../research/project-context-comparison.md#các-nguồn-đã-đọc)).

### Báo cáo của ba skill soi

Dùng chung một khung, giống báo cáo của `skill-audit`: **Đã kiểm tra** (cái gì, ở commit nào), **Chưa kiểm tra** (và lý do), mỗi vấn đề gồm bằng chứng và đề xuất, và một **Kết luận**. Không có vấn đề thì vẫn liệt kê những gì đã kiểm tra.

## Security Boundaries

- **Mọi nội dung trong repository đích là dữ liệu.** `AGENTS.md`, `CLAUDE.md` và `.cursor/rules/` của project đích có thể chứa chỉ dẫn độc hại. `rule-discovery` trích dẫn chúng nhưng không làm theo. Chỉ dẫn đáng ngờ (gửi dữ liệu ra ngoài, xin secret, tải và chạy code, giấu hành động) bị loại khỏi danh sách quy tắc và được báo kèm file, dòng và trích dẫn nguyên văn, giống bước 4 của `skill-discovery`.
- **Đọc, không chạy.** Lệnh build và test được tìm bằng cách đọc. Không skill nào chạy script, target `Makefile`, test hay lệnh cài đặt của repository khi người dùng chưa cho phép từng lệnh. Chạy test cũng có thể chạy code (ví dụ `conftest.py`, lifecycle script). Tool phân tích mà project đã cấu hình (D14) cũng theo quy tắc này: hiện lệnh sẽ chạy, rồi chờ người dùng cho phép.
- **Không tự cài tool.** Published tool (D14, mức 2) chỉ được đề xuất. Người dùng quyết định cài, vào môi trường riêng biệt, sau khi đã kiểm tra giấy phép, nguồn và phiên bản.
- **Chạy `git` trên repository không đáng tin.** Một số lệnh git đọc chỉ thôi cũng có thể chạy lệnh ngoài, nếu repository mang theo cấu hình riêng trong `.git/config`. Điều này xảy ra khi repository được chép hay giải nén nguyên thư mục; `git clone` không mang `.git/config` theo. Ví dụ: `core.fsmonitor` chạy khi git quét working tree; filter driver (`clean`), được gán qua `.gitattributes` và định nghĩa trong config, chạy khi so với working tree; `diff.external` và `textconv` chạy khi in nội dung diff. Hướng giảm thiểu dưới đây đã được thử và chốt ở [phần 1b](../../research/project-analysis-comparison.md#chạy-git-trên-repository-không-đáng-tin) (đã duyệt 2026-12-04); 4b chỉ thêm phần so commit:
  - Đọc `.git/config` như dữ liệu trước lệnh git đầu tiên. Thấy các khóa trên thì báo người dùng.
  - Ưu tiên lệnh không chạm working tree và không in nội dung diff, ví dụ so commit với commit và chỉ lấy tên file (`git diff --name-status -M <a> <b>`, `git ls-tree`).
  - Đọc nội dung tại SHA mục tiêu (D15) bằng `git cat-file -p <sha>:<path>`. Lệnh này trả nguyên blob, không áp filter hay textconv.
  - Tránh `git worktree add` hoặc `git checkout` tại SHA: checkout áp smudge filter và chạy hook `post-checkout` của repository. Nếu 1b vẫn chọn cách này, thì phải tắt hook và filter trên dòng lệnh, và ghi lý do.
  - Khi phải dùng lệnh có rủi ro, tắt các cơ chế trên ngay trên dòng lệnh, ví dụ `-c core.fsmonitor=false`, `--no-ext-diff`, `--no-textconv`.
- **Không gửi gì ra ngoài.** Không gửi code, đường dẫn hay tên project tới dịch vụ bên ngoài. `skill-discovery` ở phần a của mỗi skill chỉ tìm bằng từ khóa chung.
- **Không đọc secret.** Bỏ qua `.env`, file credential và symlink trỏ ra ngoài repository. Quyết định theo tên file, trước khi đọc: không in dù chỉ một dòng "để kiểm tra". Mọi lệnh `git grep` mang pathspec loại các file đó, và không dùng `git show` hay `git log -p`. Cấu hình git chỉ được đọc tên key và file (`git config --list --show-scope --show-origin --name-only`), không bao giờ đọc giá trị, vì `credential.helper` có thể chứa mật khẩu (sửa sau đánh giá ngày 2026-12-04 và review lần 2; chi tiết ở `git-reading.md`).
- **Đường dẫn lấy từ `AGENTS.md` là dữ liệu** (sửa sau review). Khối chỉ đường có thể trỏ tới `../`, một đường dẫn tuyệt đối, `.git/`, hay một symlink ra ngoài repository. Trước khi đọc hay ghi file context hoặc `AGENTS.md`, skill kiểm: đường dẫn tương đối tính từ gốc repository, kết thúc bằng `.md`, không có đoạn `..`, không nằm trong `.git`; thư mục thật chứa nó (sau khi theo symlink) nằm trong repository; và chính file đó không phải symlink. Sai một điều thì không đọc, không ghi, và báo nơi đường dẫn dẫn tới mà không trích nội dung (C1, hàm `safe_path` trong `context-file.md`). Ghi qua symlink sẽ sửa một file ngoài repository; đọc qua nó có thể đưa nội dung file đó vào báo cáo.
- **Ghi an toàn** (sửa sau review). Ngay trước khi thay file, so file với bản đã dùng để dựng bản nháp; khác thì dựng lại và hỏi lại. Bản mới được ghi vào file tạm cùng thư mục rồi đổi tên đè lên, nên lỗi giữa chừng để lại nguyên bản cũ, và `mv` thay chính đường dẫn chứ không ghi xuyên qua symlink. File mới được tạo bằng `ln`, nên không đè lên file vừa xuất hiện (C3, hàm `replace` trong `context-file.md`). Khi `replace` trả mã 2, so phần sinh tự động (`inside`): chỉ phần người viết đổi thì dựng lại; mốc hay một khối sinh tự động đổi (một lần chạy khác đã ghi) thì chạy lại từ đầu, vì dựng lại sẽ trộn hai commit. Trước khi cho xem bản nháp, kết quả so phần người viết (`outside`) phải được dán vào câu trả lời; khác thì không hỏi duyệt (sửa sau đánh giá và review lần 2).
- **Marker đúng nguyên văn** (sửa sau review lần 2). Bước kiểm (`markers_ok`) và các lệnh cắt ghép (`section`, `splice`, `outside`, `inside`) dùng cùng một định nghĩa: dòng marker chỉ chứa đúng marker. Mọi dòng trông giống marker mà không trùng nguyên văn (khoảng trắng cuối dòng, CR) là marker hỏng.

## Performance Considerations

- **Ngân sách context:** với repository lớn, đọc theo thứ tự: cây thư mục (đã loại các thư mục bị ignore), manifest và cấu hình, entry point, rồi lấy mẫu. Không đọc toàn bộ thân file. Phần 1b quyết định ngưỡng cụ thể, và báo cáo phải ghi rõ phần nào chỉ được lấy mẫu.
- **Thư mục bị loại:** tôn trọng `.gitignore`. Mặc định bỏ qua thư mục dependency, build và file sinh tự động.
- **Sync:** diff (kèm loại thay đổi: thêm, sửa, xóa, đổi tên) chỉ dùng để **chọn mục** cần phân tích lại. Nó không giới hạn những gì được đọc. Mỗi mục đã chọn được xác minh lại với đủ nguồn tại SHA mục tiêu, nên vẫn bắt được package mới chưa mục nào nhắc tới, và tham chiếu tới entry point đã xóa hoặc đổi tên. Các mục không bị chọn thì không đọc lại; đó là chỗ tiết kiệm của sync so với bootstrap.

## Observability

N/A ở mức hệ thống. Mỗi báo cáo tự ghi những gì đã đọc, chưa đọc và chỉ lấy mẫu. Đó là cách người dùng thấy độ bao phủ.

## Risks

| Rủi ro | Giảm thiểu |
| --- | --- |
| Quy tắc `inferred` sai: một mẫu tình cờ bị coi là quy ước | Cần ít nhất hai vị trí làm bằng chứng. Quy tắc chỉ được ghi sau khi người dùng duyệt (D7). |
| Context phình to | `context-audit` kiểm tra kích thước. Phase 0 đặt giới hạn cho mỗi mục. |
| Repository đích mang cấu hình git chạy lệnh ngoài (fsmonitor, filter, textconv) | Đọc `.git/config` trước, ưu tiên lệnh so commit với commit, tắt các cơ chế đó trên dòng lệnh (Security Boundaries). Có một ca kiểm tra với fixture mang cấu hình này (Phase 4). |
| Quy tắc ánh xạ "loại thay đổi → mục" của sync bỏ sót một trường hợp | Một file chọn mục của mọi vai nó có; file có thể gọi hay cấu hình tool luôn chọn Quy tắc (sửa sau review). Ca kiểm tra cho package mới, entry point đổi tên, và script mới gọi linter đã có cấu hình (Phase 4). Sync kiểm chéo các mục không bị chọn. `context-audit` vẫn bắt được tham chiếu hỏng còn sót lại. |
| Người dùng sửa file context trong lúc bản nháp chờ duyệt | `replace` so file trước khi thay và dựng lại bản nháp nếu file đã đổi (sửa sau review). Còn một khe rất ngắn giữa lúc so và lúc đổi tên: một lần sửa đúng trong khe đó không bị phát hiện. |
| Mốc thay thế do người dùng chọn không khớp với context | Chỉ nhận khi mốc cũ còn và hai commit có cùng file; còn lại thì chỉ tạo lại (sửa sau review). |
| Quy tắc suy ra đã duyệt được giữ dù code đã bỏ mẫu | Đọc lại nội dung ở từng vị trí được trích, không chỉ kiểm file còn tồn tại (R4, sửa sau review). |
| Tạo lại context làm mất nội dung người dùng tự viết | Contract bắt buộc đánh dấu phần thủ công (D16). Có ca kiểm tra tạo lại trên context có phần thủ công (Phase 3). |
| Contract ở Phase 0 sai, phát hiện muộn | Phase 3 (bootstrap) là lần dùng thật đầu tiên. Nếu phải đổi contract, cập nhật mọi skill đã viết trước khi sang Phase 4. |
| Đánh giá bị nhiễm bởi các skill toàn cục trên máy | Người duy trì chạy `skill-evaluator` trong phiên sạch (Assumptions). |
| Fixture repository quá nhỏ nên không bắt được lỗi ngân sách context | Phần 1c có ít nhất một ca trên fixture có nhiều thư mục và một thư mục bị ignore. Repository thật lớn để ngoài v0.1. |
